--!strict
local Economy = require("../src/server/Economy")

local first = Economy.new()
local second = Economy.new()
assert(Economy.request(first, 0, "Sync"))
assert(not Economy.request(first, 0.01, "Sync"))
assert(Economy.request(first, 1, "Sync"))
assert(not Economy.advance(first, 30))
assert(not Economy.request(first, 31, "Upgrade"))
assert(not Economy.request(first, 32, { "Pulse" }))
assert(not Economy.request(first, 32, nil))
assert(not Economy.request(first, 32, "Auto"))
assert(not Economy.request(first, 32, "Pulse", 100000))
assert(not Economy.request(first, 32, "Pulse", nil))
assert(first.energy == 0 and first.matter == 0)

for i = 1, 10 do
	local now = 32 + i * 0.25
	assert(Economy.request(first, now, "Pulse"))
	assert(not Economy.request(first, now + 0.24, "Pulse"))
	assert(first.energy == i * 2 and first.matter == math.floor(i / 5))
end
assert(second.energy == 0 and second.matter == 0)
assert(not Economy.request(first, 35, "Upgrade", -1))
assert(Economy.request(first, 35, "Upgrade"))
local snapshot = Economy.snapshot(first)
assert(snapshot.energy == 0 and snapshot.matter == 2 and snapshot.charge == 0)
assert(snapshot.level == 2 and snapshot.pulse == 4 and snapshot.rate == 2)
snapshot.energy = 5000
assert(first.energy == 0)

assert(not Economy.advance(first, 35.99))
assert(Economy.advance(first, 36.1))
assert(not Economy.advance(first, 36.9))
assert(Economy.request(first, 37, "Pulse"))
assert(Economy.advance(first, 48.5))
assert(first.energy == 30 and first.matter == 5 and first.charge == 0)
assert(not Economy.request(first, 49, "Upgrade"))
assert(first.energy == 30)
assert(Economy.advance(first, 49))
assert(first.energy == 32 and first.charge == 2)

for i = 1, 11 do
	assert(Economy.request(second, i, "Pulse"))
end
assert(Economy.request(second, 12, "Upgrade"))
assert(second.energy == 2 and second.charge == 2 and second.matter == 2)
assert(Economy.new().energy == 0)
print("PASS economy: validation, limits, extraction, purchase, automatic production and isolation")
