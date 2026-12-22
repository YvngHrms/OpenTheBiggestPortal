--!strict
local E=require("../src/server/Economy")
local H=require("../src/server/Harvest")
local S=require("../src/server/Rules/Survey")
local R=require("../src/server/Rules/Progression")
local I=require("../src/server/Rules/Industry")
local P=require("../src/server/Rules/Pricing")
local checks:{[number]:boolean}={[300]=true,[600]=true,[900]=true,[1800]=true,[3600]=true}
local orders={"234","234","243","324","234","234"}
local cycles={"1234","","22431","33124","1234","1234"}
local ok={alive=true,equipped=true,connected=true,distance=4}
local blue,terminal,bench={x=-6,z=2},{x=6,z=2},{x=27,z=1}
type Point={read x:number,read z:number}
local function dist(a:Point,b:Point):number return math.sqrt((a.x-b.x)^2+(a.z-b.z)^2) end
for route=1,6 do
	local s=E.new()
	local tick,walk,spentE,spentM,fieldE,fieldM=0,0,0,0,0,0
	local portal,forged,first,complete,repaid=0,0,0,0,0
	local counts={Shard=0,Crystal=0,Flux=0} :: {[string]:number}
	local pos:Point={x=0,z=16}
	local function waitFor(seconds:number,moving:boolean?)
		for _=1,math.ceil(seconds*6) do
			tick+=1
			if moving then walk+=1 end
			local t=tick/6
			E.advance(s,t)
			if checks[t] then
				local n=E.snapshot(s)
				local ranks={}
				for _,key in I.order do table.insert(ranks,tostring(s.ranks[key] or "-")) end
				print(string.format("| %d | %d | %d/%d/%d | %.0f | %d/%d | %d/%d | %d/%d | %s | %.2f | %.2f |",
					route,t/60,counts.Shard,counts.Crystal,counts.Flux,walk/6,fieldE,fieldM,
					(s.energy :: number)+spentE,(s.matter :: number)+spentM,spentE,spentM,table.concat(ranks,"/"),n.rate,
					n.rate*I.factor(s.ranks,"Refinery")/100+I.direct(s.stage,s.ranks)/R.extractor.interval))
			end
		end
	end
	local function go(p:Point)
		if pos~=p then
			waitFor(dist(pos,p)*1.2/12,true)
			pos=p
			local id=s.field.depart
			if id>0 then H.step(s,tick/6,{alive=true,equipped=true,connected=true,distance=dist(pos,S.sites[id])}) end
		end
	end
	local function buy(p:Point,action:string,...:string)
		go(p)
		waitFor(2)
		local e,m=s.energy :: number,s.matter :: number
		assert(E.request(s,tick/6,action,...))
		spentE+=e-(s.energy :: number)
		spentM+=m-(s.matter :: number)
	end
	local function scan()
		local best,score=0,math.huge
		for i,p in S.sites do
			if H.available(s.field,i,tick/6) then
				local d=dist(pos,p)
				if route==3 and p.kind=="Shard" or route==4 and p.kind=="Crystal" then d*=0.32 end
				if d<score then score,best=d,i end
			end
		end
		if best==0 then
			waitFor(1)
			return
		end
		local p=S.sites[best]
		go(p)
		waitFor(1.5)
		assert(H.start(s,best,tick/6,ok))
		waitFor(S.types[p.kind].duration+0.1)
		local event,e,m=H.step(s,tick/6,ok)
		assert(event=="Harvest" and e and m)
		counts[p.kind]+=1
		fieldE+=e
		fieldM+=m
		if first==0 then first=tick/6 end
		if repaid==0 and fieldE>=S.tool.energy and fieldM>=S.tool.matter then repaid=tick/6 end
	end
	local placed,nextTune=0,1
	local function can(e:number,m:number):boolean return (s.energy :: number)>=e and (s.matter :: number)>=m end
	local function invest():boolean
		if s.stage==1 then
			if not can(R.stages[2].cost.energy,0) then return false end
			buy(terminal,"Upgrade")
			waitFor(8)
		elseif s.stage==2 then
			local key=if s.levels.Power<=s.levels.Output then "Power" else "Output"
			if not s.installed and can(0,R.extractor.cost.matter) then buy(bench,"Craft","Auxiliary")
			elseif route~=6 and s.levels.Output<2 and can(P.cost(key,s.levels[key],1)::number,0) then buy(terminal,key,"1")
			elseif s.installed and can(R.stages[3].cost.energy,R.stages[3].cost.matter) then
				buy(terminal,"Evolve","Experimental")
				portal=tick/6
			else return false end
		elseif route>=2 and route<=5 and not s.portable and (route~=5 or placed>=1) then
			if not can(S.tool.energy,S.tool.matter) then return false end
			buy(bench,"Forge")
			forged=tick/6
		elseif placed<3 then
			local id=I.order[tonumber(orders[route]:sub(placed+1,placed+1)) :: number]
			local d=I.items[id]
			if not can(d.energy,d.matter) then return false end
			placed+=1
			buy(bench,"Install",id,I.slots[placed])
			if placed==3 then complete=tick/6 end
		elseif cycles[route]~="" then
			local id=I.order[tonumber(cycles[route]:sub(nextTune,nextTune)) :: number]
			local funds=(if I.items[id].resource=="energy" then s.energy else s.matter) :: number
			if funds < (P.cost(id,s.ranks[id],1) :: number) then return false end
			buy(bench,"Tune",id,"1")
			nextTune=nextTune%#cycles[route]+1
		else return false end
		return true
	end
	while tick<3600*6 do
		if invest() then continue end
		if s.portable then scan()
		elseif route==6 and s.stage>=2 then waitFor(1/3)
		else
			go(blue)
			waitFor(2/3)
			assert(E.request(s,tick/6,"Pulse"))
		end
	end
	assert(complete>0 and (not s.portable or repaid>0))
	print(string.format("Times | %d | %.1f | %.1f | %.1f | %.1f | %.1f |",route,portal,forged,first,complete,repaid-forged))
end
