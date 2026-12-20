--!strict
local E = require("../src/server/Economy")
-- Equal starting capital after evolution. Acquire the indicated levels before timing.
for _, strategy in {{0,0},{5,0},{0,5},{3,3}} do
	local s = E.new()
	s.energy = 2020
	assert(E.request(s, 0, "Upgrade"))
	local time = 0
	for index, branch in {"Power","Output"} do
		for _ = 1, strategy[index] do
			time += 0.3
			s.lastAuto = time -- No production in the setup fixture.
			assert(E.request(s, time, branch, "1"))
		end
	end
	time = 3
	s.lastAuto = time
	local state = E.snapshot(s)
	local cost = 2000-(s.energy :: number)
	local manual = 1.5*state.pulse
	local gain = manual + state.rate - 8
	for tick = 1, 180 do
		local now = time + tick * 2/3
		E.advance(s, now)
		assert(E.request(s, now, "Pulse"))
	end
	local gross = (s.energy :: number)-(state.energy :: number)
	assert(gross == 120*(manual+state.rate))
	print(string.format("%d/%d manual %.1f auto %d cost %d gross %d net %d payback %.2fs",
		strategy[1],strategy[2],manual,state.rate,cost,gross,gross-cost,if gain>0 then cost/gain else 0))
end
