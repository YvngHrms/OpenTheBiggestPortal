--!strict
local A = require("../src/server/Rules/Amount")
local P = require("../src/server/Rules/Pricing")
local E = require("../src/server/Economy")

local function setup(balance: A.Value)
	local s = E.new()
	s.stage, s.energy, s.charge = 2, balance, 7
	return s
end

local function assertClose(a: A.Value, b: A.Value)
	local ratio = A.div(a,b)
	assert(type(ratio)=="number" and math.abs(ratio-1) < 1e-12)
end

for id in P.items do
	local state = E.new()
	state.energy = 50000
	assert(not E.request(state, 1, id, "MAX"))
	assert(not P.quote(id,0,1,"10",state.energy,0).enabled)
	for _,mode in ({"", "max", "01", "5", 10, math.huge, 0/0, true, {}} :: {any}) do
		assert(not E.request(setup(1e6),1,id,mode))
	end
	assert(not E.request(setup(1e6),1,id))
	assert(not E.request(setup(1e6),1,id,"1", 0))
	for _,level in {-1,1.5,0/0,math.huge,P.LIMIT+1} do
		local invalid = setup(10000)
		invalid.levels[id] = level
		assert(not E.request(invalid,1,id,"MAX") and invalid.energy==10000)
	end
	assert(P.cost(id,0,10)==(if id=="Power" then 9146 else 15765))
	assert(P.cost(id,0,50)==(if id=="Power" then 4606211183010 else 26164396289488))
	assertClose(P.cost(id,0,100), if id=="Power" then A.new(3.44779198771351,23) else A.new(8.71278078613473,24))

	-- Exact rational prices where a binary floating power can round down.
	if id == "Power" then assert(P.cost(id,57,1) == 99688442671201)
	else assert(P.cost(id,56,1) == 442081444547548) end
	for _,start in {3,9,11,45,50,55,59,61,65,79,80,92,93,94,108,690,4152,999999,P.LIMIT-101} do
		for _,n in {2,10,35,100} do
			local total = P.cost(id,start,n)
			local sum: A.Value = 0
			for i = 0,n-1 do sum = A.add(sum,P.cost(id,start+i,1)) end
			if type(total) == "number" then assert(total == sum) else assertClose(total,sum) end
			-- One representable step short. MAX followed by x1 must still fail.
			local unit = if type(total) == "number" then 1 else A.new(1,total.e-14)
			local almost = setup(A.sub(total,unit))
			almost.levels[id] = start
			assert(E.request(almost,0,id,"MAX") and almost.levels[id] == start+n-1)
			assert(P.validSnapshot(E.snapshot(almost)))
			assert(not E.request(almost,1,id,"1"))
			local exact = setup(total)
			exact.levels[id] = start
			assert(E.request(exact,0,id,"MAX") and exact.levels[id] == start+n and exact.energy == 0)
		end
	end

	for _,count in {1,10,100} do
		local mode = tostring(count)
		local cost = P.cost(id,0,count)
		local short = A.sub(cost, if count==100 then A.new(1,11) else 1)
		local poor = setup(short)
		assert(not E.request(poor,0,id,mode))
		assert(poor.levels[id]==0 and poor.charge==7 and A.equal(poor.energy,short))
		local exact = setup(cost)
		assert(E.request(exact,0,id,mode) and exact.energy==0)
		assert(exact.levels[id]==count and exact.charge==7 and exact.matter==0)
		assert(not E.request(exact,0,id,mode))
		local batch, singles = setup(A.mul(cost,3)),setup(A.mul(cost,3))
		assert(E.request(batch,0,id,mode))
		for i=1,count do
			singles.lastAuto=i
			assert(E.request(singles,i,id,"1"))
		end
		if count<=10 then assert(batch.energy==singles.energy) else assertClose(batch.energy,singles.energy) end
		assert(singles.levels[id]==batch.levels[id])
	end

	for _,count in {0,1,10,100,5000,1000000,P.LIMIT} do
		local cost = P.cost(id,0,count)
		local q = P.quote(id,0,2,"MAX",cost,0)
		assert(q.count==count and A.equal(q.cost,cost))
		local s = setup(cost)
		assert(E.request(s,0,id,"MAX")== (count>0))
		assert(s.levels[id]==count and s.energy==0 and s.charge==7)
		assert(not E.request(s,1,id,"1"))
	end
	for _,exponent in {15,30,100,300,1000,10000,1000000} do
		local s = setup(A.new(3.52,exponent))
		assert(E.request(s,0,id,"MAX"))
		assert(A.compare(s.energy,0)>=0 and not E.request(s,1,id,"1"))
		assert(A.compare(s.energy,P.cost(id,s.levels[id],1))<0)
	end

	local cap = setup(A.new(1,A.MAX_EXP))
	cap.levels[id] = P.LIMIT-2
	assert(not E.request(cap,1,id,"10") and not E.request(cap,1,id,"100"))
	assert(E.request(cap,1,id,"MAX") and cap.levels[id]==P.LIMIT)
	assert(not E.request(cap,2,id,"1"))
end
local s = setup(A.new(1,1000))
assert(E.request(s,1,"Power","1"))
assert(s.debit==40 and not E.request(s,1,"Power","MAX"))
assert(not P.affords(s.energy,s.debit,s.energy))
assert(E.request(s,2,"Pulse"))
assert(s.charge==3 and s.matter==1 and s.awarded==1)
local snap: any = E.snapshot(s)
assert(P.validSnapshot(snap))
snap.rate = s.energy
assert(not P.validSnapshot(snap))
snap.rate, snap.energy = 2, {m = 0, e = 30}
assert(not P.validSnapshot(snap))
local saved = E.serialize(s)
local restored = E.deserialize(saved,30)
assert(A.equal(restored.energy,s.energy) and restored.debit==40 and restored.charge==3)
assert(restored.matter==1 and not E.advance(restored,30))
assert(E.advance(restored,31) and restored.charge==5)
saved.levels.Power=-1
assert(not pcall(E.deserialize,saved,0))
assert(restored.levels.Power==1 and s.levels.Power==1)
local corrupt: any = E.serialize(restored)
corrupt.energy = {m=0/0,e=42}
assert(not pcall(E.deserialize,corrupt,0))
corrupt.energy, corrupt.charge = 20, -1
assert(not pcall(E.deserialize,corrupt,0))
local s2 = setup(100000)
assert(E.request(s2,1,"Power","10") and not E.request(s2,1,"Output","10"))
assert(s2.energy==90854 and s2.levels.Output==0)
assert(not E.request(s2,2,"Ghost","MAX"))
print("PASS bulk: modes, strict payment, MAX to technical limit, deferred charges and state validation")
