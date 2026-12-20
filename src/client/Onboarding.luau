--!strict
-- Presentation only. Snapshots can arrive before an earlier hint has faded.
local Onboarding = {}

export type Snapshot = {
	read energy: number, read matter: number, read charge: number, read threshold: number,
	read price: number, read pulse: number, read rate: number,
}

export type Objective = {
	key: string, station: string?, current: number?, required: number?,
	completed: boolean, evolved: boolean?, discovery: boolean?,
}

function Onboarding.new()
	return { hidden = false, discovered = false, automatic = false }
end

type Guide = typeof(Onboarding.new())

function Onboarding.finish(guide: Guide)
	if guide.automatic then guide.hidden = true end
end

function Onboarding.update(guide: Guide, state: Snapshot, action: string): Objective?
	if guide.hidden then return nil end
	local discovery = not guide.discovered and state.matter > 0
	guide.discovered = state.matter > 0
	if state.rate > 0 then
		if action == "Auto" then guide.automatic = true end
		return {
			key = "automatic", station = "AutoCore", completed = guide.automatic,
			evolved = action == "Upgrade",
		}
	elseif state.energy >= state.price then
		return {key = "upgrade", station = "Upgrade", completed = false, discovery = discovery}
	elseif state.matter > 0 then
		return {
			key = "save", station = "Pulse", current = state.energy, required = state.price,
			completed = false, discovery = discovery,
		}
	end
	return {
		key = if state.charge == 0 then "welcome" else "charge",
		station = "Pulse", current = state.charge, required = state.threshold, completed = false,
	}
end

return Onboarding
