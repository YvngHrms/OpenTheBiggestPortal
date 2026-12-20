--!strict
local A = require("./Amount")
local Rules = {}
Rules.extractor = {
	id="Auxiliary", machine="Extractor", requires=2, limit=1, interval=5,
	cost={matter=60} :: {[string]:number}, output={0,1,2},
	es={"Extractor auxiliar","Extrae materia sin consumir energía."},
	en={"Auxiliary Extractor","Draws matter without consuming energy."},
}
Rules.stages = {
	{id="Rift", order=1, requires=0, es="Grieta dimensional", en="Dimensional Rift",
		cost={} :: {[string]:number}, pulse=2, rate=0, model="Slit", fragment=1, capability="Pulse"},
	{id="Distortion", order=2, requires=1, es="Distorsión", en="Distortion",
		cost={energy=20} :: {[string]:number}, pulse=4, rate=2, model="Arcs", fragment=1, capability="Workshop"},
	{id="Experimental", order=3, requires=2, machine=Rules.extractor.machine,
		es="Portal experimental", en="Experimental Portal", cost={energy=1000,matter=250} :: {[string]:number},
		pulse=8, rate=5, model="Frame", diameter=8, fragment=1.65, capability="DoubleExtraction"},
}
function Rules.valid(stage: any, installed: any): boolean
	return type(stage)=="number" and Rules.stages[stage]~=nil and type(installed)=="boolean"
		and (not installed or stage>=Rules.extractor.requires) and (stage~=3 or installed)
end
function Rules.canPay(balance: A.Value, debt: A.Value, price: number): boolean
	return A.isWhole(balance) and A.isWhole(debt) and A.isWhole(price)
		and A.compare(balance,price)>=0 and A.compare(A.sub(balance,price),debt)>=0
end
return Rules
