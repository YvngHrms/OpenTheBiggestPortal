--!strict
local E=require("../src/server/Economy")
local H=require("../src/server/Harvest")
local S=require("../src/server/Rules/Survey")
local A=require("../src/server/Rules/Amount")
local P=require("../src/server/Rules/Pricing")
local function lab()
	local s=E.new()
	s.stage,s.installed=3,true
	s.slots.Auxiliary,s.ranks.Auxiliary="East",0
	s.energy,s.matter=800,100
	return s
end
local function owner()
	local s=lab()
	assert(E.request(s,0,"Forge") and s.portable and not s.discovered)
	assert(s.energy==0 and s.matter==0 and P.validSnapshot(E.snapshot(s)))
	return s
end
local ok={alive=true,equipped=true,connected=true,distance=12}
local far={alive=true,equipped=true,connected=true,distance=12.01}
for _,case in {{2,800,100},{3,799,100},{3,800,99}} do
	local s=lab()
	s.stage,s.energy,s.matter=case[1],case[2],case[3]
	assert(not E.request(s,0,"Forge") and not s.portable and not H.start(s,1,1,ok))
	assert(s.energy==case[2] and s.matter==case[3])
end
local rich=lab()
rich.energy,rich.matter=A.new(1,1000),A.new(1,999)
assert(not E.request(rich,0,"Forge",1))
assert(E.request(rich,0,"Forge") and not E.request(rich,1,"Forge"))
assert(H.start(rich,6,1,ok) and H.step(rich,5,ok)=="Harvest")
assert(rich.debit==800 and rich.matterDebit==100 and A.equal(rich.energy,A.new(1,1000)))
assert(A.equal(rich.matter,A.new(1,999)) and P.validSnapshot(E.snapshot(rich)))

local s,other=owner(),owner()
for _,invalid in {0,-1,1.2,11,0/0,math.huge} do assert(not H.start(s,invalid,0,ok)) end
assert(not S.valid("1") and not S.valid({}) and not S.valid(nil))
assert(H.start(s,1,0,ok) and H.start(other,1,0,ok))
assert(not H.start(s,1,1,ok) and not H.start(s,2,1,ok) and not H.cancel(s.field,2))
assert(H.cancel(other.field,1) and not H.start(other,1,0.1,ok))
assert(H.step(other,2,ok)==nil and not other.discovered and other.energy==0)
assert(E.advance(s,1) and H.step(s,1.49,ok)==nil)
E.advance(s,1.5)
assert(H.step(s,1.5,ok)=="Harvest" and s.energy==140 and s.charge==5 and s.matter==0)
assert(s.discovered and H.step(s,1.5,ok)==nil and not H.cancel(s.field,1))
assert(not H.start(s,1,2,ok) and H.available(other.field,1,2))
local saved=E.serialize(s)
local back=E.deserialize(saved,100)
assert(back.portable and back.discovered and back.field.ready[1]==120 and not H.available(back.field,1,120))
H.step(back,120,far)
assert(H.start(back,1,120,ok))
H.step(s,2,far)
assert(not H.start(s,1,21.49,ok) and H.start(s,1,21.5,ok))

for _,bad in {far,{alive=false,equipped=true,connected=true,distance=0},
	{alive=true,equipped=false,connected=true,distance=0},
	{alive=true,equipped=true,connected=false,distance=0},
	{alive=true,equipped=true,connected=true,distance=0/0}} do
	local t=owner()
	assert(not H.start(t,1,0,bad))
	assert(H.start(t,1,0,ok) and H.step(t,1.5,bad)=="Cancel")
	assert(H.step(t,2,ok)==nil and t.energy==0 and not t.discovered)
end
for _,case in {{1,1.5,135,0,20},{2,2.5,0,34,32},{6,4,260,48,75}} do
	local a,b=owner(),owner()
	local id,dt=case[1],case[2]
	assert(H.start(a,id,2,ok) and H.step(a,2+dt-0.01,ok)==nil)
	E.advance(a,2+dt)
	E.advance(b,2+dt)
	local action,e,m=H.step(a,2+dt,ok)
	assert(action=="Harvest" and e and m and e==case[3] and m==case[4])
	assert(A.equal(a.energy,A.add(b.energy,e)) and A.equal(a.matter,A.add(b.matter,m)))
	assert(a.charge==b.charge and a.lastExtraction==b.lastExtraction and a.field.ready[id]==2+dt+case[5])
	assert(H.step(a,2+dt,ok)==nil and a.direct==0 and a.awarded==0)
end
local boosted=owner()
boosted.levels.Power=100000
local e,m=S.reward(3,boosted.levels,boosted.ranks,6)
assert(e==3900 and m==720)
for version=1,3 do
	local data:any=table.clone(saved)
	data.version,data.upgraded=version,true
	local legacy=E.deserialize(data,100)
	assert(not legacy.portable and not legacy.discovered and not H.start(legacy,1,100,ok))
end
local function corrupt(key:string,value:any)
	local data:any=table.clone(saved)
	data[key]=value
	assert(not pcall(E.deserialize,data,1))
end
corrupt("portable",false)
corrupt("discovered",1)
corrupt("depart",11)
corrupt("cooldowns",{})
corrupt("cooldowns",table.create(#S.sites,0/0))
corrupt("cooldowns",table.create(#S.sites,80))
local early=E.serialize(E.new())
early.portable=true
assert(not pcall(E.deserialize,early,0))
for i,p in S.sites do
	assert(p.x^2+p.z^2<50^2)
	assert((math.abs(p.x)-32)^2+(p.z+1)^2>10^2)
	for j,q in S.sites do
		assert(i==j or (p.x-q.x)^2+(p.z-q.z)^2>(2*S.tool.reach)^2)
	end
end
print("Harvest OK: crafting, timing, access, independent production, isolation, migration and sites")
