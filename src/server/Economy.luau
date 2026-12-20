--!strict
-- All values and clocks in this module are supplied by the server.
local Economy = {}

local INITIAL_PULSE = 2
local EVOLVED_PULSE = 4
local PURCHASE_INTERVAL = 0.25
local upgrades: {[string]: {base: number, growth: number, bonus: number, limit: number}} = {
	Power = {base = 40, growth = 1.65, bonus = 2, limit = 5},
	Output = {base = 55, growth = 1.70, bonus = 1, limit = 5},
}

type Branch = "Power" | "Output"

function Economy.isRepeatable(action: unknown): boolean
	return action == "Power" or action == "Output"
end

local UPGRADE_COST = 20
local EXTRACTION_COST = 10
local AUTO_PER_SECOND = 2
local PULSE_INTERVAL = 0.25

function Economy.new()
	return {
		energy = 0,
		matter = 0,
		charge = 0,
		upgraded = false,
		levels = {Power = 0, Output = 0} :: {[string]: number},
		lastAuto = 0,
		nextPulse = 0,
		nextUpgrade = 0,
		nextSync = 0,
	}
end

type Session = typeof(Economy.new())

local function pulseValue(state: Session): number
	return if state.upgraded then EVOLVED_PULSE + state.levels.Power * upgrades.Power.bonus else INITIAL_PULSE
end

local function rate(state: Session): number
	return if state.upgraded then AUTO_PER_SECOND + state.levels.Output * upgrades.Output.bonus else 0
end

local function offer(state: Session, branch: Branch)
	local config = upgrades[branch]
	local level = state.levels[branch]
	local value = if branch == "Power" then pulseValue(state) else rate(state)
	local available = state.upgraded and level < config.limit
	return {
		level = level, limit = config.limit, unlocked = state.upgraded,
		value = value, nextValue = if available then value + config.bonus else nil,
		cost = if available then math.ceil(config.base * config.growth ^ level) else nil,
	}
end

local function generate(state: Session, amount: number)
	state.energy += amount
	-- Extraction counts gross production. Spending energy never resets the meter.
	local total = state.charge + amount
	state.matter += math.floor(total / EXTRACTION_COST)
	state.charge = total % EXTRACTION_COST
end

function Economy.snapshot(state: Session)
	return {
		energy = state.energy,
		matter = state.matter,
		charge = state.charge,
		threshold = EXTRACTION_COST,
		level = if state.upgraded then 2 else 1,
		pulse = pulseValue(state),
		price = UPGRADE_COST,
		autoRate = AUTO_PER_SECOND,
		rate = rate(state),
		offers = {Power = offer(state, "Power"), Output = offer(state, "Output")},
	}
end

function Economy.advance(state: Session, now: number): boolean
	if not state.upgraded then
		return false
	end
	local seconds = math.floor(now - state.lastAuto)
	if seconds < 1 then
		return false
	end
	state.lastAuto += seconds
	generate(state, seconds * rate(state))
	return true
end

-- No balances, targets, timestamps or quantities are accepted over the remote.
function Economy.request(state: Session, now: number, action: unknown, ...: unknown): boolean
	if select("#", ...) ~= 0 then
		return false
	end
	if action == "Pulse" and now >= state.nextPulse then
		state.nextPulse = now + PULSE_INTERVAL
		generate(state, pulseValue(state))
		return true
	elseif action == "Upgrade" and not state.upgraded and now >= state.nextUpgrade then
		state.nextUpgrade = now + PURCHASE_INTERVAL
		if state.energy < UPGRADE_COST then
			return false
		end
		state.energy -= UPGRADE_COST
		state.upgraded = true
		state.lastAuto = now
		return true
	elseif (action == "Power" or action == "Output") and state.upgraded and now >= state.nextUpgrade then
		local branch = action :: Branch
		local cost = offer(state, branch).cost
		if not cost or state.energy < cost then return false end
		-- Credit elapsed whole seconds at the previous rate only on a valid purchase.
		if branch == "Output" then Economy.advance(state, now) end
		state.nextUpgrade = now + PURCHASE_INTERVAL
		state.energy -= cost
		state.levels[branch] += 1
		return true
	elseif action == "Sync" and now >= state.nextSync then
		state.nextSync = now + 1
		return true
	end
	return false
end

return Economy
