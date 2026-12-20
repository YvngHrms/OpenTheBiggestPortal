--!strict
local P = require("../src/server/Rules/Pricing")
local E = require("../src/server/Economy")
local prices: {[string]: {number}} = {Power = {40,66,109,180,297}, Output = {55,94,159,271,460}}
local other = E.new()
for branch, costs in prices do
	local s = E.new()
	s.energy = 5000
	assert(not E.request(s, 1, branch, "1"))
	assert(E.request(s, 2, "Upgrade"))
	assert(not E.request(s, 3, "Missing"))
	assert(not E.request(s, 3, branch, -1))
	assert(not E.request(s, 3, {branch}))
	assert(not E.request(s, 3, 0/0))
	assert(s.energy == 4980)
	for i, cost in costs do
		local now = 2 + i * 0.3
		s.lastAuto = now -- Isolate the purchase from unrelated production.
		local item = P.quote(branch, s.levels[branch], 2, "1", s.energy, s.debit)
		assert(item.level == i and item.cost == cost)
		s.energy = cost-1
		assert(not E.request(s, now, branch, "1") and s.energy == cost-1)
		s.energy = cost
		assert(E.request(s, now, branch, "1") and s.energy == 0)
		s.energy = 5000
		assert(not E.request(s, now, branch, "1") and s.energy == 5000)
		local state = E.snapshot(s)
		assert(state.pulse == (if branch == "Power" then 4+2*i else 4))
		assert(state.rate == (if branch == "Output" then 2+i else 2))
		assert(state.level == 2 and state.matter == 0)
	end
	assert(P.quote(branch, 5, 2, "1", s.energy, 0).enabled)
	assert(s.levels[branch] == 5 and other.levels[branch] == 0)
	local state = E.snapshot(s)
	assert(E.request(s, 21, "Pulse"))
	s.lastAuto = 21 -- Begin a fresh measurement after the purchase fixture.
	assert(E.advance(s, 22))
	local produced = state.pulse + state.rate
	assert(s.energy == 5000+produced and s.matter == math.floor(produced/10) and s.charge == produced%10)
end
local delayed = E.new()
delayed.energy = 75
assert(E.request(delayed, 0, "Upgrade"))
assert(not E.request(delayed, 3, "Output", 0) and delayed.energy == 55)
assert(E.request(delayed, 3, "Output", "1") and delayed.energy == 6)
assert(E.advance(delayed, 4) and delayed.energy == 9)
assert(delayed.charge == 9 and delayed.matter == 0)
assert(E.request(delayed, 4, "Pulse"))
print("PASS repeatables: prices, validation, atomic purchases, unlocked progression, isolation, output and extraction")
