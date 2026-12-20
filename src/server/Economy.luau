--!strict
-- All values and clocks in this module are supplied by the server.
local A = require("./Rules/Amount")
local Pricing = require("./Rules/Pricing")
local Economy = {}

local Rules = require("./Rules/Progression")
local stages, recipe = Rules.stages, Rules.extractor
local PURCHASE_INTERVAL = 0.25
local upgrades = Pricing.items

function Economy.isRepeatable(action: unknown): boolean
	return type(action) == "string" and upgrades[action] ~= nil
end

local UPGRADE_COST = stages[2].cost.energy :: number
local EXTRACTION_COST = 10
local AUTO_PER_SECOND = stages[2].rate
local PULSE_INTERVAL = 0.25

function Economy.new()
	local levels: {[string]: number} = {}
	for id, item in upgrades do levels[id] = item.initial end
	return {
		energy = 0 :: A.Value,
		debit = 0 :: A.Value,
		matter = 0 :: A.Value,
		awarded = 0,
		charge = 0,
		stage = 1, installed = false, lastExtraction = 0,
		matterDebit = 0 :: A.Value, direct = 0,
		levels = levels,
		lastAuto = 0,
		nextPulse = 0,
		nextUpgrade = 0,
		nextSync = 0,
	}
end

type Session = typeof(Economy.new())

local function pulseValue(state: Session): number
	return stages[state.stage].pulse + state.levels.Power * upgrades.Power.bonus
end

local function rate(state: Session): number
	return stages[state.stage].rate + state.levels.Output * upgrades.Output.bonus
end

-- Production per action is bounded by the level guard. Split the exact
-- incoming delta before touching the (possibly rounded) running balances.
local function generate(state: Session, amount: number)
	local total = state.charge + amount
	assert(total >= 0 and total < 1e15 and total % 1 == 0, "invalid production delta")
	local earned = math.floor(total / EXTRACTION_COST)
	local energy = A.add(state.energy, amount)
	local matter = A.add(state.matter, earned)
	state.energy, state.matter = energy, matter
	state.awarded, state.direct = earned, 0
	state.charge = total % EXTRACTION_COST
end

function Economy.serialize(state: Session)
	return {
		version = 2, stage = state.stage, installed = state.installed,
		matterDebit = A.serialize(state.matterDebit), levels = table.clone(state.levels),
		energy = A.serialize(state.energy), debit = A.serialize(state.debit),
		matter = A.serialize(state.matter), charge = state.charge,
	}
end

-- Trusted storage boundary only. No clock, client offers or offline income.
function Economy.deserialize(data: any, now: number): Session
	assert(type(data) == "table" and (data.version == 1 or data.version == 2))
	assert(now >= 0 and now < math.huge)
	local state = Economy.new()
	if data.version == 1 then
		assert(type(data.upgraded) == "boolean")
		state.stage = if data.upgraded then 2 else 1
	else
		assert(Rules.valid(data.stage,data.installed))
		state.stage, state.installed = data.stage,data.installed
		state.matterDebit = A.deserialize(data.matterDebit)
	end
	assert(type(data.levels) == "table" and getmetatable(data.levels) == nil)
	for id in data.levels do assert(upgrades[id] ~= nil) end
	for id, item in upgrades do
		local level = data.levels[id]
		assert(Pricing.validLevel(id, level) and (state.stage >= 2 or level == item.initial))
		state.levels[id] = level
	end
	state.energy = A.deserialize(data.energy)
	state.matter = A.deserialize(data.matter)
	state.debit = A.deserialize(data.debit)
	assert(A.isWhole(state.energy) and A.isWhole(state.matter) and A.isWhole(state.debit))
	assert(A.compare(state.debit, state.energy) <= 0 and (state.stage >= 2 or state.debit == 0))
	assert(A.equal(A.sub(state.energy, state.debit), state.energy), "noncanonical deferred charge")
	assert(type(data.charge) == "number" and data.charge % 1 == 0 and data.charge >= 0 and data.charge < EXTRACTION_COST)
	assert(A.isWhole(state.matterDebit) and (state.installed or state.matterDebit == 0))
	assert(A.equal(A.sub(state.matter,state.matterDebit),state.matter))
	state.charge, state.lastAuto, state.lastExtraction = data.charge, now, now
	return state
end

function Economy.snapshot(state: Session)
	return {
		energy = A.serialize(state.energy), matter = A.serialize(state.matter),
		debit = A.serialize(state.debit), levels = table.clone(state.levels),
		charge = state.charge, threshold = EXTRACTION_COST, awarded = state.awarded,
		level = state.stage, installed = state.installed, direct = state.direct,
		matterDebit = A.serialize(state.matterDebit),
		pulse = pulseValue(state), price = UPGRADE_COST,
		autoRate = AUTO_PER_SECOND, rate = rate(state),
	}
end

function Economy.advance(state: Session, now: number): boolean
	if state.stage == 1 then return false end
	local seconds = math.floor(now - state.lastAuto)
	local cycles = if state.installed then math.floor((now-state.lastExtraction)/recipe.interval) else 0
	if seconds < 1 and cycles < 1 then return false end
	state.awarded, state.direct = 0, 0
	if seconds > 0 then
		seconds = math.min(seconds, math.floor((1e15 - EXTRACTION_COST) / rate(state)))
		generate(state, seconds * rate(state))
		state.lastAuto += seconds
	end
	if cycles > 0 then
		local output = recipe.output[state.stage]
		cycles = math.min(cycles,math.floor((1e15-1)/output))
		state.direct = cycles*output
		state.matter = A.add(state.matter,state.direct)
		state.lastExtraction += cycles*recipe.interval
	end
	return true
end

local function spend(balance: A.Value, debt: A.Value, price: number): (A.Value,A.Value)
	if price == 0 then return balance,debt end
	local charge = A.add(price,debt)
	local rest = A.sub(balance,charge)
	return rest, if A.equal(rest,balance) then charge else 0
end

local function unlock(state: Session, now: number, crafting: boolean): boolean
	local target = stages[3]
	if now < state.nextUpgrade or not Rules.valid(state.stage,state.installed) then return false end
	if crafting then
		local owned = if state.installed then 1 else 0
		if state.stage < recipe.requires or owned >= recipe.limit then return false end
	elseif state.stage ~= target.requires or not state.installed then return false end
	for id in upgrades do
		if not Pricing.validLevel(id,state.levels[id]) then return false end
	end
	if now < state.lastAuto or now < state.lastExtraction then return false end
	local cost: {[string]:number} = if crafting then recipe.cost else target.cost
	local energy, matter = cost.energy or 0, cost.matter or 0
	if not Rules.canPay(state.energy,state.debit,energy)
		or not Rules.canPay(state.matter,state.matterDebit,matter) then return false end
	-- Stage the whole transaction, including any due production, before commit.
	local nextState = table.clone(state)
	nextState.direct,nextState.awarded = 0,0
	Economy.advance(nextState,now)
	nextState.energy,nextState.debit = spend(nextState.energy,state.debit,energy)
	nextState.matter,nextState.matterDebit = spend(nextState.matter,state.matterDebit,matter)
	if crafting then
		nextState.installed,nextState.lastExtraction = true,now
	else
		-- Carry unfinished work at its old value, not at the higher rate.
		local oldRate = rate(state)
		nextState.stage = target.order
		nextState.lastAuto = now-(now-nextState.lastAuto)*oldRate/rate(nextState)
		nextState.lastExtraction = now-(now-nextState.lastExtraction)*recipe.output[state.stage]/recipe.output[nextState.stage]
	end
	state.energy,state.debit = nextState.energy,nextState.debit
	state.matter,state.matterDebit = nextState.matter,nextState.matterDebit
	state.lastAuto,state.lastExtraction = nextState.lastAuto,nextState.lastExtraction
	state.direct,state.awarded,state.charge = nextState.direct,nextState.awarded,nextState.charge
	state.installed,state.stage = nextState.installed,nextState.stage
	state.nextUpgrade = now + PURCHASE_INTERVAL
	return true
end

-- No balances, targets, timestamps or quantities are accepted over the remote.
function Economy.request(state: Session, now: number, action: unknown, ...: unknown): boolean
	if type(action) ~= "string" or not (now >= 0 and now < math.huge) then return false end
	if action == "Craft" or action == "Evolve" then
		local id = ...
		if select("#",...) ~= 1 or id ~= (if action=="Craft" then recipe.id else stages[3].id) then return false end
		return unlock(state,now,action=="Craft")
	end
	if Economy.isRepeatable(action) then
		local mode = ...
		if select("#", ...) ~= 1 or not Pricing.validMode(mode) or now < state.nextUpgrade then return false end
		local level = state.levels[action]
		if state.stage == 1 or not Pricing.validLevel(action, level) then return false end
		local quote = Pricing.quote(action, level, state.stage, mode :: string, state.energy, state.debit)
		if not quote.enabled then return false end

		-- No yield: quote, charge and level change form one server transaction.
		local remaining, carry = Pricing.pay(action, level, quote, state.energy, state.debit)
		state.awarded, state.direct = 0, 0
		state.energy, state.debit = remaining, carry
		-- Whole seconds already elapsed still use the old generator.
		if action == "Output" then Economy.advance(state, now) end
		state.levels[action] = quote.level
		state.nextUpgrade = now + PURCHASE_INTERVAL
		return true
	end
	if select("#", ...) ~= 0 then return false end
	if action == "Pulse" and now >= state.nextPulse then
		state.nextPulse = now + PULSE_INTERVAL
		generate(state, pulseValue(state))
		return true
	elseif action == "Upgrade" and state.stage == 1 and now >= state.nextUpgrade then
		state.nextUpgrade = now + PURCHASE_INTERVAL
		if A.compare(state.energy, UPGRADE_COST) < 0 then
			return false
		end
		state.energy = A.sub(state.energy, UPGRADE_COST)
		state.awarded, state.direct = 0, 0
		state.stage = 2
		state.lastAuto = now
		return true
	elseif action == "Sync" and now >= state.nextSync then
		state.awarded, state.direct = 0, 0
		state.nextSync = now + 1
		return true
	end
	return false
end

return Economy
