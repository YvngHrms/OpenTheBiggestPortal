--!strict
-- Plot-relative addresses. The authoritative position is reconstructed on the server.
local S={}
S.tool={id="Portable",es="Extractor dimensional portátil",en="Portable Dimensional Extractor",
	requires=3,energy=800,matter=100,reach=12}
S.types={
	Shard={es="Fragmento energético",en="Energy shard",duration=1.5,regen=20,speed=1.38,energy=135,matter=0},
	Crystal={es="Cristal dimensional",en="Dimensional crystal",duration=2.5,regen=32,speed=1,energy=0,matter=34},
	Flux={es="Anomalía inestable",en="Unstable anomaly",duration=4,regen=75,speed=0.72,energy=260,matter=48},
} :: {[string]:{es:string,en:string,duration:number,regen:number,speed:number,energy:number,matter:number}}
S.sites={
	{x=18,z=17,kind="Shard"}, {x=39,z=30,kind="Crystal"},
	{x=47,z=5,kind="Shard"}, {x=40,z=-20,kind="Crystal"},
	{x=13,z=-39,kind="Shard"}, {x=-13,z=-39,kind="Flux"},
	{x=-40,z=-20,kind="Shard"}, {x=-47,z=5,kind="Crystal"},
	{x=-32,z=33,kind="Shard"}, {x=-8,z=46,kind="Crystal"},
}
S.height=1.6
S.scales={[3]={level=12,machine=70,cap=1500}} :: {[number]:{level:number,machine:number,cap:number}}
function S.valid(id:unknown):boolean
	return type(id)=="number" and id%1==0 and id>=1 and id<=#S.sites
end
function S.reward(stage:number,levels:{[string]:number},ranks:{[string]:number},id:number):(number,number)
	local rule=S.scales[stage]
	local d=S.types[S.sites[id].kind]
	local pct=100+rule.level*(levels.Power+levels.Output)
	for key,n in ranks do pct+=n*rule.level+(if key=="Auxiliary" then 0 else rule.machine) end
	pct=math.min(pct,rule.cap)
	return math.floor(d.energy*pct/100),math.floor(d.matter*pct/100)
end
return S
