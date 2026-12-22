--!strict
local A=require("./Rules/Amount")
local S=require("./Rules/Survey")
local H={}
function H.new()
	return {ready={} :: {[number]:number},active=0,finish=0,nextStart=0,depart=0}
end
type Field=typeof(H.new())
type Session={
	stage:number, portable:boolean, discovered:boolean, field:Field,
	energy:A.Value,matter:A.Value,awarded:A.Value,direct:A.Value,
	levels:{[string]:number},ranks:{[string]:number},
}
export type Access={alive:boolean,equipped:boolean,connected:boolean,distance:number}
function H.remaining(f:Field,now:number):{number}
	local result={}
	for i,p in S.sites do
		result[i]=math.clamp((f.ready[i] or 0)-now,0,S.types[p.kind].regen)
	end
	return result
end
local function allowed(s:Session,access:Access):boolean
	return s.stage>=S.tool.requires and s.portable and access.connected and access.alive and access.equipped
		and access.distance>=0 and access.distance<=S.tool.reach
end
function H.available(f:Field,id:number,now:number):boolean
	return now>=0 and now<math.huge and S.valid(id) and f.depart~=id and now>=(f.ready[id] or 0)
end
function H.start(s:Session,id:number,now:number,access:Access):boolean
	local f=s.field
	if f.active~=0 or now<f.nextStart or not allowed(s,access) or not H.available(f,id,now) then return false end
	f.active=id
	f.finish=now+S.types[S.sites[id].kind].duration
	f.nextStart=now+0.35
	return true
end
function H.cancel(f:Field,id:number):boolean
	if id==0 or f.active~=id then return false end
	f.active,f.finish=0,0
	return true
end
-- Single claim boundary. No industrial multipliers or portal charge on field loot.
local function collect(s:Session,id:number,now:number):(number,number)
	local f=s.field
	local e,m=S.reward(s.stage,s.levels,s.ranks,id)
	local energy,matter=A.add(s.energy,e),A.add(s.matter,m)
	f.active,f.finish,f.depart=0,0,id
	f.ready[id]=now+S.types[S.sites[id].kind].regen
	s.energy,s.matter,s.discovered=energy,matter,true
	s.direct,s.awarded=0,0
	return e,m
end
function H.step(s:Session,now:number,access:Access):(string?,number?,number?)
	local f=s.field
	local id=f.active
	if id==0 then
		if access.distance>S.tool.reach then f.depart=0 end
		return nil,nil,nil
	end
	if not allowed(s,access) or not H.available(f,id,now) then
		H.cancel(f,id)
		return "Cancel",nil,nil
	end
	if now<f.finish then return nil,nil,nil end
	local e,m=collect(s,id,now)
	return "Harvest",e,m
end
return H
