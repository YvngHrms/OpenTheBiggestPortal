--!strict
local E=require("../src/server/Economy")
local P=require("../src/server/Rules/Pricing")
local R=require("../src/server/Rules/Progression")
local recipe, target = R.extractor,R.stages[3]
local plans: {{string}}={{"Power","Output"},{"Power","Power","Power","Output"},{"Output","Output","Output","Power"},{"Power","Output"},{},{}}
for i,plan in plans do
	local s=E.new()
	local first,craft,spent,direct,bought,wait,longest=0,0,0,0,0,0,0
	for tick=1,7200 do
		local t=tick/3
		if E.advance(s,t) then direct+=s.direct :: number end
		if tick%2==0 and (i~=6 or s.stage==1) then assert(E.request(s,t,"Pulse")) end
		local e,m=s.energy :: number,s.matter :: number
		if s.stage==1 then
			if e>=(R.stages[2].cost.energy :: number) then
				assert(E.request(s,t,"Upgrade"))
				first,spent=t,e
			end
			continue
		end
		local affordable=false
		for id in P.items do
			if e>=(P.cost(id,s.levels[id],1) :: number) then affordable=true end
		end
		if not s.installed and m>=recipe.cost.matter then
			assert(E.request(s,t,"Craft",recipe.id))
			craft=t
			affordable=true
		elseif s.installed and m>=(target.cost.matter :: number) and e>=(target.cost.energy :: number) then
			assert(E.request(s,t,"Evolve",target.id))
			spent+=target.cost.energy :: number
			local gross=spent+(s.energy :: number)
			local costM=recipe.cost.matter+(target.cost.matter :: number)
			local matter=costM+(s.matter :: number)
			assert(matter==math.floor(gross/10)+direct and gross%10==s.charge)
			local a=E.snapshot(s)
			print(string.format("| %d | %.1f | %.1f | %.1f | %d/%d | %d/%d | %d | %d/%d | %.1f | %.1f/%d |",
				i,first,craft,t,gross,spent,matter,costM,direct,s.levels.Power,s.levels.Output,longest/3,
				a.pulse*1.5+a.rate,a.rate))
			break
		elseif #plan>0 and (i~=1 or bought<4) then
			local id=plan[bought%#plan+1]
			local price=P.cost(id,s.levels[id],1) :: number
			if e>=price then
				assert(E.request(s,t,id,"1"))
				bought+=1
				spent+=price
			end
		end
		wait=if affordable then 0 else wait+1
		longest=math.max(longest,wait)
	end
	assert(s.stage==3)
end
