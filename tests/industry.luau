--!strict
local A=require("../src/server/Rules/Amount")
local I=require("../src/server/Rules/Industry")
local E=require("../src/server/Economy")
local P=require("../src/server/Rules/Pricing")
local function experiment()
	local s=E.new()
	s.stage,s.installed=3,true
	s.slots.Auxiliary,s.ranks.Auxiliary="East",0
	return s
end
local function install(s:typeof(E.new()),id:string,slot:string)
	s.energy,s.matter=I.items[id].energy,I.items[id].matter
	s.nextUpgrade=0
	assert(E.request(s,0,"Install",id,slot))
	assert(s.energy==0 and s.matter==0 and s.slots[id]==slot)
end
local first=experiment()
first.stage=2
first.energy,first.matter=5000,350
assert(not E.request(first,0,"Install","Refinery","A"))
assert(not E.request(first,0,"Tune","Auxiliary","1"))
first.stage=3
for _,bad in ({"East","a","A1","Other/A",1,{},false,0/0}::{any}) do
	assert(not E.request(first,0,"Install","Generator",bad))
	assert(not E.request(first,0,"Tune","Auxiliary",bad))
end
assert(not E.request(first,0,"Install","Unknown","C"))
assert(not E.request(first,0,"Install","Generator","B",0))
assert(not E.request(first,0,"Tune","Generator","1"))
assert(not E.request(first,0,"Tune","Auxiliary","1",100))
assert(first.energy==5000 and first.matter==350)
for _,order in {"GRS","GSR","RGS","RSG","SGR","SRG"} do
	local s=experiment()
	local names:{[string]:string}={G="Generator",R="Refinery",S="Stabilizer"}
	for n=1,3 do
		local id=names[order:sub(n,n)]
		local d=I.items[id]
		s.nextUpgrade=0
		for _,missing in {"energy","matter"} do
			local a=d.energy-(if missing=="energy" then 1 else 0)
			local b=d.matter-(if missing=="matter" then 1 else 0)
			s.energy,s.matter=a,b
			assert(not E.request(s,0,"Install",id,I.slots[n]))
			assert(s.energy==a and s.matter==b and not s.slots[id])
		end
		if n>1 then
			s.energy,s.matter=d.energy,d.matter
			assert(not E.request(s,0,"Install",id,"A"))
			assert(s.energy==d.energy and s.matter==d.matter)
		end
		install(s,id,I.slots[n])
		s.energy,s.matter=1e5,1e5
		assert(not E.request(s,0,"Tune",id,"1"))
		assert(not E.request(s,1,"Install",id,"C"))
	end
	s.energy,s.matter=0,0
	local snap=E.snapshot(s)
	assert(P.validSnapshot(snap) and snap.rate==25 and snap.pulse==10)
	assert(E.advance(s,10))
	assert(s.energy==250 and s.matter==43 and s.direct==6 and s.awarded==37 and s.matterPart==5)
	assert(E.request(s,10,"Pulse") and s.energy==260 and s.matter==45 and s.matterPart==0)
	assert(not E.advance(s,10))
end
assert(not first.slots.Generator)
local g=experiment()
assert(E.advance(g,0.6)==false)
g.energy,g.matter=1500,100
assert(E.request(g,0.6,"Install","Generator","A"))
assert(not E.advance(g,1.44))
assert(E.advance(g,1.46) and g.energy==20 and g.matter==2)
g.energy=300
assert(E.request(g,1.95,"Tune","Generator","1"))
assert(not E.advance(g,2.54) and E.advance(g,2.56) and g.energy==25)
local r=experiment()
r.energy,r.matter=2500,180
assert(E.request(r,3,"Install","Refinery","C"))
assert(E.advance(r,5) and r.direct==0)
assert(E.advance(r,6) and r.direct==3)
local f=experiment()
install(f,"Stabilizer","B")
install(f,"Refinery","C")
f.levels.Power=1
assert(E.advance(f,1.5) and f.energy==6 and f.energyPart==5)
assert(E.request(f,1.5,"Pulse") and f.energy==18 and f.energyPart==15 and f.matterPart==5)
local saved=E.serialize(f)
local restored=E.deserialize(saved,20)
assert(restored.energyPart==15 and restored.matterPart==5 and restored.slots.Refinery=="C")
assert(not E.advance(restored,20.49) and E.advance(restored,20.5) and restored.energy==25)
assert(E.advance(restored,23.5) and restored.direct==3)
assert(f.energy==18)
for _,field in {"slots","ranks","energyPart","matterPart","autoPhase","extractPhase"} do
	local bad:any=E.serialize(f)
	bad[field]=-1
	assert(not pcall(E.deserialize,bad,0))
end
local bad:any=E.serialize(f)
bad.slots.Stabilizer="C"
assert(not pcall(E.deserialize,bad,0))
bad.slots.Stabilizer="B"
bad.slots.Other="A"
assert(not pcall(E.deserialize,bad,0))
bad.slots.Other=nil
for _,n in {-1,1.5,0/0,I.limit+1} do
	bad.ranks.Stabilizer=n
	assert(not pcall(E.deserialize,bad,0))
end
local legacy:any={version=2,stage=3,installed=true,levels={Power=3,Output=2},energy=500,matter=70,charge=5,matterDebit=0,debit=0}
local migrated=E.deserialize(legacy,100)
assert(migrated.slots.Auxiliary=="East" and migrated.ranks.Auxiliary==0 and not migrated.slots.Generator)
assert(migrated.levels.Power==3 and migrated.energy==500 and migrated.matter==70 and migrated.charge==5)
for id,d in I.items do
	for _,count in {1,10,100,1000} do
		local s=experiment()
		if id~="Auxiliary" then install(s,id,"C") end
		local mode=if count==1000 then "MAX" else tostring(count)
		local cost=P.cost(id,0,count)
		if count==1 then assert(cost==d.base) end
		s.nextUpgrade=0
		if d.resource=="matter" then s.matter=cost else s.energy=cost end
		assert(E.request(s,0,"Tune",id,mode) and s.ranks[id]==count)
		assert(s.matter==0 and s.energy==0 and P.validSnapshot(E.snapshot(s)))
		assert(not E.request(s,0.3,"Tune",id,"1"))
		if count==1 then
			local t=E.snapshot(s)
			if id=="Refinery" then assert(I.direct(3,s.ranks)==3.2)
			elseif id=="Auxiliary" then assert(I.direct(3,s.ranks)==3)
			elseif id=="Generator" then assert(t.rate==25)
			else assert(t.pulse==10.4 and t.rate==6.5) end
		end
	end
end
local huge=experiment()
huge.energy,huge.matter=A.new(1,10000),A.new(1,10000)
assert(E.request(huge,0,"Install","Refinery","C"))
assert(E.request(huge,0.3,"Tune","Refinery","10"))
assert(huge.matterDebit==A.add(180,P.cost("Refinery",0,10)) and huge.debit==2500)
assert(E.request(huge,0.6,"Tune","Refinery","MAX") and huge.ranks.Refinery==I.limit)
assert(not E.request(huge,1,"Tune","Refinery","MAX"))
local unrecordable=experiment()
unrecordable.matter=A.new(1,1000)
unrecordable.matterDebit=A.new(1,500)
assert(not E.request(unrecordable,0,"Tune","Auxiliary","1"))
assert(E.request(unrecordable,0,"Tune","Auxiliary","MAX"))
local peak=experiment()
for j,id in {"Generator","Stabilizer","Refinery"} do install(peak,id,I.slots[j]) end
for id in peak.ranks do peak.ranks[id]=I.limit end
peak.levels.Output,peak.levels.Power=P.LIMIT,P.LIMIT
assert(E.advance(peak,60) and E.request(peak,60,"Pulse") and P.validSnapshot(E.snapshot(peak)))
local hour=E.deserialize(E.serialize(peak),0)
assert(E.advance(hour,3600) and hour.lastAuto==3600 and hour.lastExtraction==3600)
assert(P.validSnapshot(E.snapshot(hour)))
local ticks=E.deserialize(E.serialize(peak),0)
for i=1,3600 do assert(E.advance(ticks,i)) end
assert(ticks.energyPart==hour.energyPart and ticks.matterPart==hour.matterPart and ticks.charge==hour.charge)
for _,ratio in {A.div(ticks.energy,hour.energy),A.div(ticks.matter,hour.matter)} do
	assert(type(ratio)=="number" and math.abs(ratio-1)<1e-10)
end
local start=os.clock()
for i=61,10060 do assert(E.advance(peak,i)) end
print(string.format("PASS industry: orders, rates, debt, v2/v3, 10k peak steps %.2f ms",(os.clock()-start)*1000))
