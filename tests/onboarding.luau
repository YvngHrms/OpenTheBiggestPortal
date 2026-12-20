--!strict
local Guide = require("../src/client/Onboarding")
local Economy = require("../src/server/Economy")
local session = Economy.new()
local guide = Guide.new()
Guide.finish(guide) -- Cannot dismiss before the first automatic tick.

local function confirm(action: string)
	local state = table.freeze(Economy.snapshot(session))
	local goal = assert(Guide.update(guide, state, action))
	for k, value in Economy.snapshot(session) :: any do
		if k ~= "offers" then assert((state :: any)[k] == value) end
	end
	return goal
end

local first = confirm("Sync")
assert(first.key == "welcome" and first.station == "Pulse")
local now = 0
local function pulse()
	now += 1
	assert(Economy.request(session, now, "Pulse"))
	return confirm("Pulse")
end
local goal = pulse()
assert(goal.key == "charge" and goal.current == session.charge)
assert(goal.required == Economy.snapshot(session).threshold)
while session.matter == 0 do goal = pulse() end
assert(goal.discovery and goal.key == "save")
assert(not confirm("Sync").discovery)
assert(goal.required == Economy.snapshot(session).price)
while session.energy < Economy.snapshot(session).price do goal = pulse() end
assert(goal.key == "upgrade" and goal.station == "Upgrade")
local ready = Economy.snapshot(session)
assert(assert(Guide.update(Guide.new(), ready, "Sync")).key == "upgrade")
assert(Economy.request(session, now, "Upgrade"))
local active = confirm("Upgrade")
assert(active.evolved and not active.completed and active.station == "AutoCore")
assert(not confirm("Sync").completed)
assert(Economy.advance(session, now + 1))
assert(confirm("Auto").completed)
assert(confirm("Sync").completed)
Guide.finish(guide)
assert(Guide.update(guide, Economy.snapshot(session), "Pulse") == nil)
local extra = table.clone(ready)
extra.energy += extra.pulse
assert(assert(Guide.update(Guide.new(), extra, "Pulse")).key == "upgrade")
print("PASS onboarding: snapshots, discovery, early actions, excess, purchase, auto, cleanup, frozen economy")
