--!strict
local Rules = require("./Progression")
local R = Rules.extractor
local I = {}
I.order = {"Auxiliary","Generator","Refinery","Stabilizer"}
I.slots = {"A","B","C"}
I.limit = 10000 -- protects exact fixed-point deltas even at the legacy level limit
export type Map = {[string]:string}
export type Ranks = {[string]:number}
export type Definition = {
	model:string, slots:{string}, requires:number, limit:number, energy:number, matter:number,
	resource:string, base:number, growth:number, initial:number, bonus:number, scale:number,
	es:{string}, en:{string}, sound:string,
}
I.items = {
	Auxiliary={model=R.machine, slots={"East"}, requires=R.requires, limit=R.limit, energy=0, matter=R.cost.matter,
		resource="matter", base=80, growth=1.65, initial=R.output[3], bonus=1, scale=1,
		es=R.es, en=R.en, sound="Upgrade"},
	Generator={model="Turbine", slots=I.slots, requires=3, limit=1, energy=1500, matter=100,
		resource="energy", base=300, growth=1.65, initial=15, bonus=5, scale=1,
		es={"Generador avanzado","Añade energía automática a la red."},
		en={"Advanced Generator","Adds automatic energy to the grid."}, sound="Upgrade"},
	Refinery={model="Chamber", slots=I.slots, requires=3, limit=1, energy=2500, matter=180,
		resource="matter", base=150, growth=1.70, initial=15, bonus=1, scale=10,
		es={"Refinería dimensional","Refina la materia del portal y del extractor."},
		en={"Dimensional Refinery","Refines matter from the portal and extractor."}, sound="Upgrade"},
	Stabilizer={model="Gyroscope", slots=I.slots, requires=3, limit=1, energy=5000, matter=350,
		resource="energy", base=1000, growth=1.75, initial=25, bonus=1, scale=20,
		es={"Estabilizador dimensional","Amplifica los pulsos y toda la energía automática."},
		en={"Dimensional Stabilizer","Boosts pulses and all automatic energy."}, sound="Upgrade"},
} :: {[string]:Definition}

function I.free(slots:Map, id:string, slot:string):boolean
	local def=I.items[id]
	if not def or slots[id] or not table.find(def.slots,slot) then return false end
	for _,used in slots do if used==slot then return false end end
	return true
end

function I.valid(stage:number, installed:boolean, slots:any, ranks:any):boolean
	if type(slots)~="table" or type(ranks)~="table" or getmetatable(slots) or getmetatable(ranks) then return false end
	if (slots.Auxiliary~=nil)~=installed then return false end
	local used:{[string]:boolean}={}
	for id,slot in slots do
		local item=I.items[id]
		local n=ranks[id]
		if not item or stage<item.requires or not table.find(item.slots,slot) or used[slot] then return false end
		if type(n)~="number" or n%1~=0 or n<0 or n>I.limit or (stage<3 and n~=0) then return false end
		used[slot]=true
	end
	for id in ranks do if not slots[id] then return false end end
	return true
end

function I.units(id:string, rank:number):number
	local d=I.items[id]
	return d.initial+d.bonus*rank
end

function I.factor(ranks:Ranks,id:string):number
	return if ranks[id] then I.units(id,ranks[id]) else I.items[id].scale
end

function I.direct(stage:number,ranks:Ranks):number
	if not ranks.Auxiliary then return 0 end
	return (R.output[stage]+ranks.Auxiliary*I.items.Auxiliary.bonus)*I.factor(ranks,"Refinery")/10
end
return I
