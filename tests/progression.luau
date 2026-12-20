--!strict
-- Continuous play from a newly evolved portal. Thirds of a second avoid clock drift.
local E = require("../src/server/Economy")
local Pricing = require("../src/server/Rules/Pricing")
local horizons = {[300]=true,[900]=true,[1800]=true,[3600]=true,[18000]=true,[86400]=true} :: {[number]: boolean}
local plans: {{string}} = {
	{"Power","Power","Power","Output"},
	{"Output","Output","Output","Power"},
	{"Power","Output"},
	{},
}

for index, plan in plans do
	local tag = string.char(64+index)
	local s = E.new()
	s.energy = 20
	assert(E.request(s,0,"Upgrade"))
	local spent, made, purchases, last = 0,0,0,0
	local stall: number? = nil
	local branch = plan[1]
	local nextCost = if branch then Pricing.cost(branch,0,1) :: number else math.huge
	for tick = 1, 86400*3 do
		local t = tick/3
		local before = s.energy :: number
		if tick%3 == 0 then assert(E.advance(s,t)) end
		if tick%2 == 0 then assert(E.request(s,t,"Pulse")) end
		made += (s.energy :: number) - before
		if #plan > 0 and not stall and t-last >= 300 then stall = t end
		if (s.energy :: number) >= nextCost then
			assert(E.request(s,t,branch,"1"))
			spent += nextCost
			purchases += 1
			last = t
			branch = plan[purchases % #plan + 1]
			nextCost = Pricing.cost(branch,s.levels[branch],1) :: number
		end
		if horizons[t] then
			assert(made-spent == s.energy and s.matter==math.floor(made/10) and s.charge==made%10)
			local state = E.snapshot(s)
			local power, output = s.levels.Power, s.levels.Output
			local p = Pricing.cost("Power",power,1) :: number
			local g = Pricing.cost("Output",output,1) :: number
			local manual = state.pulse*1.5
			print(string.format("| %s | %d | %d | %d | %d | %d/%d | %.0f + %d | %d | %d/%d | %.1f/%.1f |",
				tag, t/60, made, spent, s.energy :: number, power, output, manual, state.rate, s.matter :: number,
				p, g, p/(Pricing.items.Power.bonus*1.5), g/Pricing.items.Output.bonus))
		end
	end
	print("Wait",tag,stall or "N/A")
end
