--!strict
local E=require("../src/server/Economy")
local A=require("../src/server/Rules/Amount")
local P=require("../src/server/Rules/Pricing")
local function create()
	local s=E.new()
	s.energy=20
	assert(E.request(s,0,"Upgrade"))
	return s
end
local s,other=create(),E.new()
other.matter=60
assert(not E.request(other,1,"Craft","Auxiliary"))
s.matter=59
assert(not E.request(s,0.3,"Craft","Auxiliary") and s.matter==59)
s.matter=60
assert(not E.request(s,0.3,"Craft","Unknown"))
assert(not E.request(s,0.3,"Craft","Auxiliary",1))
assert(E.request(s,0.5,"Craft","Auxiliary") and s.installed and s.matter==0 and s.energy==0)
assert(not E.request(s,0.5,"Craft","Auxiliary"))
assert(E.advance(s,5) and s.direct==0 and s.matter==1)
assert(E.advance(s,5.5) and s.direct==1 and s.energy==10 and s.matter==2)
assert(E.advance(s,20.5) and s.direct==3 and s.matter==8 and s.energy==40 and s.charge==0)
assert(not E.advance(s,20.5))
s.energy,s.matter=1000,250
assert(not E.request(s,20.5,"Craft","Auxiliary") and s.matter==250)
local unloaded=create()
unloaded.energy,unloaded.matter=1000,250
assert(not E.request(unloaded,1,"Evolve","Experimental"))
for _,balances in {{999,250},{1000,249}} do
	s.energy,s.matter=balances[1],balances[2]
	assert(not E.request(s,21,"Evolve","Experimental"))
	assert(s.energy==balances[1] and s.matter==balances[2] and s.stage==2)
end
s.energy,s.matter=1000,250
s.levels.Power,s.levels.Output=3,2
s.charge=7
assert(not E.request(s,20.5,"Evolve","Other"))
assert(not E.request(s,20.5,"Evolve","Experimental",1000))
assert(E.request(s,20.5,"Evolve","Experimental"))
assert(s.stage==3 and s.installed and s.charge==7 and s.energy==0 and s.matter==0)
assert(not E.request(s,21,"Evolve","Experimental"))
local snap=E.snapshot(s)
assert(P.validSnapshot(snap) and snap.rate==7 and snap.pulse==14)
assert(snap.levels.Power==3 and snap.levels.Output==2)
assert(not E.advance(s,21)) -- half a second at 4/s and half at 7/s cannot yield 7
assert(E.advance(s,21.3) and s.energy==7 and s.charge==4)
assert(E.advance(s,25.5) and s.direct==2 and s.energy==35 and s.matter==6)
assert(other.matter==60 and other.stage==1 and not other.installed)
local t=create()
t.matter=310
assert(E.request(t,1,"Craft","Auxiliary"))
t.energy=1000
assert(E.request(t,13,"Evolve","Experimental"))
assert(t.energy==24 and t.direct==2 and t.matter==4 and t.charge==6)
assert(E.advance(t,16.9) and t.direct==0)
assert(E.advance(t,17) and t.direct==2)
for _,mode in {"1","10","100","MAX"} do
	local restored=E.deserialize(E.serialize(t),100)
	assert(not E.advance(restored,100) and restored.stage==3 and restored.installed)
	restored.energy=A.new(1,30)
	assert(E.request(restored,101,"Power",mode))
	assert(restored.levels.Power>0 and t.levels.Power==0)
end
local giant=create()
giant.energy,giant.matter=A.new(1,100),A.new(1,100)
assert(E.request(giant,1,"Power","1"))
assert(E.request(giant,2,"Craft","Auxiliary"))
assert(E.request(giant,3,"Evolve","Experimental"))
assert(giant.debit==1040 and giant.matterDebit==310)
assert(E.deserialize(E.serialize(giant),1).matterDebit==310)
local v1:any={version=1,levels={Power=0,Output=0},upgraded=false,energy=3,matter=1,charge=3,debit=0}
assert(E.deserialize(v1,10).stage==1)
v1.upgraded=true
assert(E.deserialize(v1,10).stage==2)
v1.upgraded=1
assert(not pcall(E.deserialize,v1,10))
local bad:any=E.serialize(t)
bad.installed=false
assert(not pcall(E.deserialize,bad,10))
bad.installed=true
for _,stage in {1,2.4,4,0/0} do
	bad.stage=stage
	assert(not pcall(E.deserialize,bad,10))
end
print("PASS crafting, stage 3, accrual, ownership, atomic purchases, debts and v1/v2")
