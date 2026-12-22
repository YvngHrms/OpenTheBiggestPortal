--!strict
local E=require("../src/server/Economy")
local I=require("../src/server/Rules/Industry")
local P=require("../src/server/Rules/Pricing")
local R=require("../src/server/Rules/Progression")
local checkpoints:{[number]:boolean}={[300]=true,[600]=true,[900]=true,[1800]=true,[3600]=true}
local ids={"Power","Output","Auxiliary","Generator","Refinery","Stabilizer"}
local function machine(code:string):string
	return ids[tonumber(code) :: number]
end
-- First investment sequence, construction order, repeating reinvestment plan.
local plans={
	{"111211","645","116345"},
	{"222122","465","244635"},
	{"1212","546","535416"},
	{"121212","456","123456"},
	{"","456",""},
	{"","456","24356"},
	{"1212","456","424356"},
}
for index,plan in plans do
	local s=E.new()
	local spentE,spentM,wait,longest,beforeComplete=0,0,0,0,0
	local nextBuy,placed,round=1,0,1
	local stamps:{[string]:number}={}
	local paybacks:{[string]:number}={}
	local function passive():boolean return index==6 and s.stage>=2 or index==7 and s.ranks.Generator~=nil end
	local function rates(): (number,number)
		local snap=E.snapshot(s)
		local energy=snap.rate+(if passive() then 0 else snap.pulse*1.5)
		return energy,(energy/snap.threshold*I.factor(s.ranks,"Refinery")/10+I.direct(s.stage,s.ranks)/R.extractor.interval)
	end
	for tick=1,10800 do
		local t=tick/3
		E.advance(s,t)
		local e,m=s.energy :: number,s.matter :: number
		local any=false
		local function fits(a:number,b:number):boolean
			if e<a or m<b then return false end
			any=true
			return true
		end
		local function price(id:string):(number,number)
			local d=I.items[id]
			local value=P.cost(id,s.levels[id] or s.ranks[id],1) :: number
			if d and d.resource=="matter" then return 0,value end
			return value,0
		end
		local paid=false
		local function buy(action:string,...:string)
			assert(E.request(s,t,action,...))
			spentE+=e-(s.energy :: number)
			spentM+=m-(s.matter :: number)
			paid=true
		end
		if s.stage==1 then
			if fits(R.stages[2].cost.energy,0) then buy("Upgrade") end
		else
			for id in s.levels do fits(price(id)) end
			if s.stage==3 then
				for id,d in I.items do
					if s.ranks[id] then fits(price(id)) else fits(d.energy,d.matter) end
				end
			end
			if not s.installed and fits(0,R.extractor.cost.matter) then
				buy("Craft","Auxiliary")
				stamps.Auxiliary=t
			elseif s.stage==2 and s.installed and fits(R.stages[3].cost.energy,R.stages[3].cost.matter) then
				buy("Evolve","Experimental")
				stamps.Portal=t
			elseif nextBuy<=#plan[1] then
				local id=machine(plan[1]:sub(nextBuy,nextBuy))
				if fits(price(id)) then
					buy(id,"1")
					nextBuy+=1
				end
			elseif s.stage==3 and placed<3 then
				local id=machine(plan[2]:sub(placed+1,placed+1))
				local d=I.items[id]
				if fits(d.energy,d.matter) then
					local oldE,oldM=rates()
					placed+=1
					buy("Install",id,I.slots[placed])
					stamps[id]=t
					local newE,newM=rates()
					if index==7 and id=="Generator" then
						-- Isolate the investment at equal passive cadence.
						oldE-=E.snapshot(s).pulse*1.5
						oldM-=E.snapshot(s).pulse*1.5/10
					end
					paybacks[id]=if newE>oldE then math.max(d.energy/(newE-oldE),d.matter/(newM-oldM)) else d.matter/(newM-oldM)
				end
			elseif placed==3 and #plan[3]>0 then
				local id=machine(plan[3]:sub(round,round))
				if fits(price(id)) then
					local oldE,oldM=rates()
					local a,b=price(id)
					if P.items[id] then buy(id,"1") else buy("Tune",id,"1") end
					local newE,newM=rates()
					if not paybacks["u"..id] then
						paybacks["u"..id]=if b>0 then b/(newM-oldM) else a/(newE-oldE)
					end
					round=round%#plan[3]+1
				end
			end
		end
		wait=if any then 0 else wait+1
		longest=math.max(longest,wait)
		if placed<3 then beforeComplete=longest end
		if not paid and tick%2==0 and not passive() then assert(E.request(s,t,"Pulse")) end
		if checkpoints[t] then
			local snap=E.snapshot(s)
			local _,flow=rates()
			local levels={}
			for _,id in ids do table.insert(levels,tostring(s.levels[id] or s.ranks[id] or "-")) end
			print(string.format("| %d | %d | %s | %d/%d | %d/%d | %.2f/%.2f | %.2f | %.1f |",
				index,t/60,table.concat(levels,"/"),(s.energy :: number)+spentE,spentE,(s.matter :: number)+spentM,spentM,
				snap.pulse,snap.rate,flow,longest/3))
		end
	end
	local row={tostring(index)}
	for _,id in {"Auxiliary","Portal","Generator","Refinery","Stabilizer"} do
		table.insert(row,string.format("%.1f",stamps[id]))
	end
	table.insert(row,string.format("%.1f",beforeComplete/3))
	for _,id in {"Generator","Refinery","Stabilizer","uAuxiliary","uGenerator","uRefinery","uStabilizer"} do
		table.insert(row,if paybacks[id] then string.format("%.1f",paybacks[id]) else "—")
	end
	print("Milestone | "..table.concat(row," | ").." |")
end
