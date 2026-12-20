--!strict
-- All values and clocks in this module are supplied by the server.
local Economy = {}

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
		lastAuto = 0,
		nextPulse = 0,
		nextUpgrade = 0,
		nextSync = 0,
	}
end

type Session = typeof(Economy.new())

local function pulseValue(state: Session): number
	return if state.upgraded then 4 else 2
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
		rate = if state.upgraded then AUTO_PER_SECOND else 0,
	}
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
		state.nextUpgrade = now + 0.25
		if state.energy < UPGRADE_COST then
			return false
		end
		state.energy -= UPGRADE_COST
		state.upgraded = true
		state.lastAuto = now
		return true
	elseif action == "Sync" and now >= state.nextSync then
		state.nextSync = now + 1
		return true
	end
	return false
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
	generate(state, seconds * AUTO_PER_SECOND)
	return true
end

return Economy
