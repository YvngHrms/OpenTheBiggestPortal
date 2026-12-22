--!strict
-- All values and clocks in this module are supplied by the server.
local A = require("./Rules/Amount")
local Pricing = require("./Rules/Pricing")
local I = require("./Rules/Industry")
local Survey=require("./Rules/Survey")
local Harvest=require("./Harvest")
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
		slots = {} :: I.Map, ranks = {} :: I.Ranks,
		energyPart = 0, matterPart = 0,
		energy = 0 :: A.Value,
		debit = 0 :: A.Value,
		matter = 0 :: A.Value,
		awarded = 0 :: A.Value,
		charge = 0,
		stage = 1, installed = false, lastExtraction = 0,
		matterDebit = 0 :: A.Value, direct = 0 :: A.Value,
		levels = levels,
		lastAuto = 0, observed = 0,
		portable=false, discovered=false, field=Harvest.new(),
		nextPulse = 0,
		nextUpgrade = 0,
		nextSync = 0,
	}
end

type Session = typeof(Economy.new())

-- All production arithmetic below is in twentieths of energy or tenths of
-- matter. Only integral awards enter Amount. Refinement is a single pass.
local function pulseUnits(s:Session):number
	return (stages[s.stage].pulse+s.levels.Power*upgrades.Power.bonus)*I.factor(s.ranks,"Stabilizer")
end
local function autoUnits(s:Session):number
	local rank=s.ranks["Generator"]
	local extra=if rank~=nil then I.units("Generator",rank) else 0
	return (stages[s.stage].rate+s.levels.Output*upgrades.Output.bonus+extra)*I.factor(s.ranks,"Stabilizer")
end
local function directUnits(s:Session):number
	return math.round(I.direct(s.stage,s.ranks)*10)
end
local function creditMatter(s:Session, units:number):number
	local total=s.matterPart+units
	assert(total>=0 and total<1e15 and total%1==0)
	local whole=math.floor(total/10)
	s.matterPart=total%10
	s.matter=A.add(s.matter,whole)
	return whole
end
local function generate(s:Session, units:number)
	local total=s.energyPart+units
	assert(total>=0 and total<1e15 and total%1==0)
	local energy=math.floor(total/20)
	s.energyPart=total%20
	s.energy=A.add(s.energy,energy)
	local gross=s.charge+energy
	s.charge=gross%EXTRACTION_COST
	s.awarded=creditMatter(s,math.floor(gross/EXTRACTION_COST)*I.factor(s.ranks,"Refinery"))
	s.direct=0
end

function Economy.serialize(state: Session)
	local at=state.observed
	return {
		version = 4, portable=state.portable, discovered=state.discovered,
		cooldowns=Harvest.remaining(state.field,at), depart=state.field.depart,
		 slots=table.clone(state.slots), ranks=table.clone(state.ranks),
		energyPart=state.energyPart, matterPart=state.matterPart,
		autoPhase=if state.stage>=2 then math.max(0,at-state.lastAuto) else 0,
		extractPhase=if state.installed then math.max(0,at-state.lastExtraction) else 0,
		stage = state.stage, installed = state.installed,
		matterDebit = A.serialize(state.matterDebit), levels = table.clone(state.levels),
		energy = A.serialize(state.energy), debit = A.serialize(state.debit),
		matter = A.serialize(state.matter), charge = state.charge,
	}
end

-- Trusted storage boundary only. No clock, client offers or offline income.
function Economy.deserialize(data: any, now: number): Session
	assert(type(data) == "table" and (data.version == 1 or data.version == 2 or data.version == 3 or data.version == 4))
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
	state.observed=now
	state.charge, state.lastAuto, state.lastExtraction = data.charge, now, now
	if data.version>=3 then
		assert(I.valid(state.stage,state.installed,data.slots,data.ranks))
		state.slots,state.ranks=table.clone(data.slots),table.clone(data.ranks)
		local function bounded(value:any, limit:number, integral:boolean):number
			assert(type(value)=="number" and value>=0 and value<limit and (not integral or value%1==0))
			return value
		end
		state.energyPart=bounded(data.energyPart,20,true)
		state.matterPart=bounded(data.matterPart,10,true)
		assert(state.energyPart==0 or state.ranks.Stabilizer)
		assert(state.matterPart==0 or state.ranks.Refinery)
		state.lastAuto=now-bounded(data.autoPhase,1,false)
		state.lastExtraction=now-bounded(data.extractPhase,recipe.interval,false)
		assert((state.stage>=2 or data.autoPhase==0) and (state.installed or data.extractPhase==0))
	elseif state.installed then
		state.slots.Auxiliary,state.ranks.Auxiliary="East",0
	end
	if data.version==4 then
		assert(type(data.portable)=="boolean" and type(data.discovered)=="boolean")
		assert(not data.portable or state.stage>=Survey.tool.requires)
		assert(not data.discovered or data.portable)
		assert(data.depart==0 or (data.discovered and Survey.valid(data.depart)))
		assert(type(data.cooldowns)=="table" and getmetatable(data.cooldowns)==nil)
		for key in data.cooldowns do assert(Survey.valid(key)) end
		for i,p in Survey.sites do
			local t=data.cooldowns[i]
			assert(type(t)=="number" and t>=0 and t<=Survey.types[p.kind].regen and (data.discovered or t==0))
			state.field.ready[i]=now+t
		end
		state.portable,state.discovered,state.field.depart=data.portable,data.discovered,data.depart
	end
	return state
end

function Economy.snapshot(state: Session)
	return {
		portable=state.portable, discovered=state.discovered, depart=state.field.depart,
		energy = A.serialize(state.energy), matter = A.serialize(state.matter),
		debit = A.serialize(state.debit), levels = table.clone(state.levels),
		charge = state.charge, threshold = EXTRACTION_COST, awarded = state.awarded,
		level = state.stage, installed = state.installed, direct = state.direct,
		matterDebit = A.serialize(state.matterDebit),
		slots=table.clone(state.slots), ranks=table.clone(state.ranks),
		pulse = pulseUnits(state)/20, price = UPGRADE_COST,
		autoRate = AUTO_PER_SECOND, rate = autoUnits(state)/20,
	}
end

function Economy.advance(state: Session, now: number): boolean
	if state.stage == 1 or not (now>=0 and now<math.huge) then return false end
	local seconds = math.floor(now - state.lastAuto)
	local cycles = if state.installed then math.floor((now-state.lastExtraction)/recipe.interval) else 0
	state.observed=now
	if seconds < 1 and cycles < 1 then return false end
	state.awarded, state.direct = 0, 0
	if seconds > 0 then
		local units=autoUnits(state)
		local cap=math.min(1e15-20,math.floor(9.9e14/I.factor(state.ranks,"Refinery"))*EXTRACTION_COST*20)
		local batch=math.floor(cap/units)
		assert(batch>=1, "production exceeds exact single-tick range")
		if seconds<=batch then
			generate(state,seconds*units)
		else
			-- A complete block leaves every residue unchanged: 20 energy
			-- parts × threshold × 10 matter parts. Only the tail needs splitting.
			local block=20*EXTRACTION_COST*10
			local tail=seconds%block
			local blocks=A.new(math.floor(seconds/block))
			local energy=A.mul(blocks,units*EXTRACTION_COST*10)
			local total=A.mul(A.mul(blocks,units),I.factor(state.ranks,"Refinery"))
			state.energy=A.add(state.energy,energy)
			state.matter=A.add(state.matter,total)
			while tail>0 do
				local n=math.min(tail,batch)
				generate(state,n*units)
				total=A.add(total,state.awarded)
				tail-=n
			end
			state.awarded=total
		end
		state.lastAuto += seconds
	end
	if cycles > 0 then
		local output=directUnits(state)
		if cycles<=math.floor((1e15-10)/output) then
			state.direct=creditMatter(state,cycles*output)
		else
			local whole=A.mul(A.new(math.floor(cycles/10)),output)
			state.matter=A.add(state.matter,whole)
			state.direct=A.add(whole,creditMatter(state,(cycles%10)*output))
		end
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
		local oldRate = autoUnits(state)
		nextState.stage = target.order
		nextState.lastAuto = now-(now-nextState.lastAuto)*oldRate/autoUnits(nextState)
		nextState.lastExtraction = now-(now-nextState.lastExtraction)*recipe.output[state.stage]/recipe.output[nextState.stage]
	end
	state.energy,state.debit = nextState.energy,nextState.debit
	state.matter,state.matterDebit = nextState.matter,nextState.matterDebit
	state.lastAuto,state.lastExtraction = nextState.lastAuto,nextState.lastExtraction
	state.observed=now
	state.direct,state.awarded,state.charge = nextState.direct,nextState.awarded,nextState.charge
	state.installed,state.stage = nextState.installed,nextState.stage
	if crafting then state.slots.Auxiliary,state.ranks.Auxiliary="East",0 end
	state.nextUpgrade = now + PURCHASE_INTERVAL
	return true
end

local function carryWork(s:Session, now:number, energy:number, matter:number)
	if energy~=autoUnits(s) then s.lastAuto=now-(now-s.lastAuto)*energy/autoUnits(s) end
	if matter~=directUnits(s) then s.lastExtraction=now-(now-s.lastExtraction)*matter/directUnits(s) end
end

local function industrial(s:Session, now:number, install:boolean, id:unknown, choice:unknown):boolean
	if type(id)~="string" or type(choice)~="string" or not I.items[id] then return false end
	if s.stage~=3 or not s.installed or now<s.nextUpgrade or now<s.lastAuto or now<s.lastExtraction then return false end
	if not I.valid(s.stage,s.installed,s.slots,s.ranks) then return false end
	for branch in upgrades do if not Pricing.validLevel(branch,s.levels[branch]) then return false end end
	if not A.isWhole(s.energy) or not A.isWhole(s.matter) or not A.isWhole(s.debit) or not A.isWhole(s.matterDebit) then return false end
	local def=I.items[id]
	local nextRank=0
	local energy,debit,matter,matterDebit=s.energy,s.debit,s.matter,s.matterDebit
	if install then
		if not I.free(s.slots,id,choice) or s.stage<def.requires then return false end
		if not Pricing.payable(energy,debit,def.energy) or not Pricing.payable(matter,matterDebit,def.matter) then return false end
		energy,debit=spend(energy,debit,def.energy)
		matter,matterDebit=spend(matter,matterDebit,def.matter)
	else
		local rank=s.ranks[id]
		if not rank or not Pricing.validMode(choice) then return false end
		local useMatter=def.resource=="matter"
		local balance=if useMatter then matter else energy
		local debt=if useMatter then matterDebit else debit
		local q=Pricing.quote(id,rank,s.stage,choice,balance,debt)
		if not q.enabled then return false end
		nextRank=q.level
		local remaining,carry=Pricing.pay(id,rank,q,balance,debt)
		if useMatter then matter,matterDebit=remaining,carry else energy,debit=remaining,carry end
	end
	local prevEnergy,prevMatter=autoUnits(s),directUnits(s)
	-- Price and both debits have been checked. Settle due cycles before changing rates.
	s.energy,s.debit,s.matter,s.matterDebit=energy,debit,matter,matterDebit
	s.awarded,s.direct=0,0
	Economy.advance(s,now)
	if install then s.slots[id]=choice end
	s.ranks[id]=nextRank
	carryWork(s,now,prevEnergy,prevMatter)
	s.nextUpgrade=now+PURCHASE_INTERVAL
	return true
end

-- No balances, targets, timestamps or quantities are accepted over the remote.
function Economy.request(state: Session, now: number, action: unknown, ...: unknown): boolean
	if type(action) ~= "string" or not (now >= 0 and now < math.huge) then return false end
	if action=="Forge" then
		local tool=Survey.tool
		if select("#",...)~=0 or state.portable or state.stage~=tool.requires or not state.installed
			or now<state.nextUpgrade or not I.valid(state.stage,state.installed,state.slots,state.ranks)
			or not Pricing.payable(state.energy,state.debit,tool.energy)
			or not Pricing.payable(state.matter,state.matterDebit,tool.matter) then return false end
		local e,d=spend(state.energy,state.debit,tool.energy)
		local m,md=spend(state.matter,state.matterDebit,tool.matter)
		state.energy,state.debit,state.matter,state.matterDebit=e,d,m,md
		state.portable,state.awarded,state.direct=true,0,0
		state.nextUpgrade=now+PURCHASE_INTERVAL
		return true
	end
	if action=="Install" or action=="Tune" then
		if select("#",...)~=2 then return false end
		local id,choice=...
		return industrial(state,now,action=="Install",id,choice)
	end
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
		local oldRate=autoUnits(state)
		local quote = Pricing.quote(action, level, state.stage, mode :: string, state.energy, state.debit)
		if not quote.enabled then return false end

		-- No yield: quote, charge and level change form one server transaction.
		local remaining, carry = Pricing.pay(action, level, quote, state.energy, state.debit)
		state.awarded, state.direct = 0, 0
		state.energy, state.debit = remaining, carry
		-- Whole seconds already elapsed still use the old generator.
		if action == "Output" then Economy.advance(state, now) end
		state.levels[action] = quote.level
		if state.stage==3 and action=="Output" then carryWork(state,now,oldRate,directUnits(state)) end
		state.nextUpgrade = now + PURCHASE_INTERVAL
		return true
	end
	if select("#", ...) ~= 0 then return false end
	if action == "Pulse" and now >= state.nextPulse then
		state.nextPulse = now + PULSE_INTERVAL
		generate(state, pulseUnits(state))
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
