--!strict
-- Observational microbenchmarks, never use absolute times as correctness gates.
local A = require("../src/server/Rules/Amount")
local P = require("../src/server/Rules/Pricing")
local E = require("../src/server/Economy")
local big = A.new(8.75,10000)
local lower = A.new(2.5,9999)
local function measure(name: string, count: number, fn: (number) -> ())
	for i=1,10 do fn(i) end
	local elapsed = {}
	for round=1,3 do
		local start = os.clock()
		for i=1,count do fn(i) end
		elapsed[round] = (os.clock()-start)*1000
	end
	table.sort(elapsed)
	print(string.format("%s x%d median %.3f ms",name,count,elapsed[2]))
end
measure("add/sub",50000,function() assert(A.equal(A.sub(A.add(big,lower),lower),big)) end)
measure("compare",100000,function() assert(A.compare(big,lower)>0) end)
measure("cost",10000,function(i) assert(A.compare(P.cost("Power",i+10000,100),0)>0) end)
measure("MAX",200,function() assert(P.maximum("Power",0,big,0)>10000) end)
measure("MAX transaction",200,function()
	local state = E.new()
	state.stage, state.energy = 2, big
	assert(E.request(state,0,"Power","MAX") and state.levels.Power>10000)
end)
measure("format",50000,function() assert(A.format(big)=="8.75e10000") end)
