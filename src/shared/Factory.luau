-- Geometry is cosmetic. Only the server creates sockets, inspection points and machines.
local G=require(script.Parent:WaitForChild("Geometry"))
local I=require(game:GetService("ReplicatedStorage"):WaitForChild("PortalRules"):WaitForChild("Industry"))
local part,disc,solid=G.part,G.disc,G.solid
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local white,ink,metal=rgb(230,239,235),rgb(27,48,74),rgb(112,139,160)
local blue,mint,purple=rgb(45,180,255),rgb(50,224,195),rgb(184,103,248)
local neon,glass=Enum.Material.Neon,Enum.Material.Glass
local tau=2*math.pi
local Factory={}
local pads={A=cf(-37,0,-2),B=cf(-28,0,-5),C=cf(-30,0,5)}

local function model(parent,name,pivot)
	local m=Instance.new("Model")
	m.Name=name
	m.WorldPivot=pivot
	m.Parent=parent
	return m
end

local function rotating(parent,name,pivot)
	local rotor=model(parent,name,pivot)
	-- PrimaryPart keeps the rotation center stable after replication.
	local axle=part(rotor,"Axle",v(0.1,0.1,0.1),pivot,ink)
	axle.Transparency=1
	rotor.PrimaryPart=axle
	return rotor
end

local function span(parent,name,a,b,width,height,color,material)
	local pivot=CFrame.lookAt((a+b)/2,b)
	return part(parent,name,v(width,height,(a-b).Magnitude),pivot,color,material)
end

local function sign(parent,axis,key)
	local plate=part(parent,"Plate",v(1.7,1,0.22),axis,ink)
	local face=Instance.new("SurfaceGui")
	face.Face=Enum.NormalId.Back
	face.CanvasSize=Vector2.new(170,100)
	face.Parent=plate
	local letter=Instance.new("TextLabel")
	letter.BackgroundTransparency=1
	letter.Size=UDim2.fromScale(1,1)
	letter.TextColor3=white
	letter.Text=key
	letter.Font=Enum.Font.GothamBold
	letter.TextScaled=true
	letter.Parent=face
end

function Factory.expand(lab)
	if lab:FindFirstChild("WestWing") then return end
	local origin=lab:GetPivot()
	local wing=model(lab,"WestWing",origin)
	local hub=origin*cf(-32,0,-1)
	for _,side in {-1,1} do
		part(wing,"Rail",v(14,0.15,0.28),origin*cf(-19,0.09,-1+side*2.7),ink)
		part(wing,"Runway",v(11,0.07,0.12),origin*cf(-19,0.19,-1+side*2.7),mint,neon)
	end
	for key,offset in pads do
		local axis=origin*offset
		span(wing,"Walk",hub.Position+v(0,0.09,0),axis.Position+v(0,0.09,0),3,0.09,metal)
		solid(disc(wing,"Dock"..key,axis*cf(0,0.2,0),3.25,0.27,ink))
		disc(wing,"Insert",axis*cf(0,0.35,0),3,0.08,metal)
		disc(wing,"Socket",axis*cf(0,0.42,0),2.1,0.1,ink)
		for j=0,3 do
			local arm=axis*rot(0,j*tau/4+0.78,0)*cf(0,0.53,2.7)
			part(wing,"Clamp",v(1.42,0.45,0.8),arm,white)
			part(wing,"Index",v(0.7,0.06,0.28),arm*cf(0,0.25,0),mint,neon)
		end
		local post=axis*cf(0,1.3,2.62)
		part(wing,"Stand",v(0.55,1.8,0.45),post,metal)
		sign(wing,post*cf(0,0.75,0.28)*rot(-0.25,0,0),key)
	end
	local inspect=part(lab.Extractor,"Inspect",v(1.2,0.45,0.5),origin*cf(34.15,2.4,0),mint,neon)
	inspect.CanQuery=true
end

local function turbine(m,p)
	local axis=p*cf(0,3.55,0)
	disc(m,"Housing",axis*cf(0,0,-0.75),2.18,1.22,white,nil,true)
	disc(m,"Motor",axis,1.94,0.58,ink,nil,true)
	for j=-1,1 do
		disc(m,"Coil",axis*cf(0,0,-0.74+j*0.36),2.24,0.1,blue,neon,true)
	end
	local wheel=rotating(m,"Rotor",axis)
	for j=1,8 do
		local blade=axis*rot(0,0,j*tau/8)*cf(0,1.13,0.44)*rot(0,0,0.4)
		part(wheel,"Vane",v(0.53,1.27,0.31),blade,metal)
		part(wheel,"Fin",v(0.18,1.13,0.12),blade*cf(0.17,0,0.2),blue,neon)
	end
	disc(wheel,"Hub",axis*cf(0,0,0.66),0.66,0.38,white,nil,true)
	disc(wheel,"Flux",axis*cf(0,0,0.89),0.47,0.12,mint,neon,true)
end

local function chamber(m,p)
	local axis=p*cf(0,3.5,0)
	disc(m,"Vat",axis,1.36,3.9,purple,glass).Transparency=0.72
	for _,side in {-1,1} do
		disc(m,"Lid",axis*cf(0,side*1.95,0),1.63,0.4,white)
		part(m,"Piston",v(0.52,4.2,1.14),axis*cf(side*1.8,0,0),ink)
		part(m,"Press",v(1.45,0.64,1.3),axis*cf(side*1.4,1.68,0),metal)
		disc(m,"Filter",axis*cf(0,side*0.25,0),1.5,0.12,purple,neon)
		part(m,if side==1 then "Raw" else "Pure",v(0.62,1,0.62),axis*cf(0,side,0),if side==1 then purple else mint,neon)
	end
	disc(m,"Crown",axis*cf(0,2.3,0),0.9,0.48,ink)
end

local function gyroscope(m,p)
	local axis=p*cf(0,3.88,0)
	part(m,"Field",v(1.9,1.9,1.9),axis,mint,glass,Enum.PartType.Ball).Transparency=0.5
	part(m,"Star",v(0.91,0.91,0.91),axis*rot(0.6,0.7,0.6),blue,neon)
	for j=1,2 do
		local ring=rotating(m,if j==1 then "Inner" else "Outer",axis)
		local radius=if j==1 then 1.46 else 2.12
		for i=1,12 do
			local edge=axis*rot(0,0,i*tau/12)*cf(0,radius,0)
			part(ring,"Band",v(radius*0.5,0.23,0.46),edge,if i%3==0 then white else ink)
			if i%2==0 then part(ring,"Field",v(radius*0.44,0.09,0.48),edge*cf(0,-0.16,0),if j==1 then blue else mint,neon) end
		end
	end
end

local builders={Turbine=turbine,Chamber=chamber,Gyroscope=gyroscope}
local function conduit(m,a,b,color)
	local from=v(a.X,0.46,a.Z)
	local to=v(b.X,0.46,b.Z)
	local rail=span(m,"Conduit",from,to,0.36,0.16,ink)
	span(m,"Channel",from+v(0,0.09,0),to+v(0,0.09,0),0.1,0.05,color,neon)
	part(rail,"Flow",v(0.19,0.09,1.65),rail.CFrame*cf(0,0.15,0),white,neon)
end

function Factory.mount(lab,id,slot)
	local key=I.items[id].model
	if lab:FindFirstChild(key) then return end
	local p=lab:GetPivot()*pads[slot]
	local m=model(nil,key,p)
	m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
	local tint=if id=="Generator" then blue elseif id=="Refinery" then purple else mint
	solid(disc(m,"Foot",p*cf(0,1,0),2.26,1.1,white))
	disc(m,"Bus",p*cf(0,1.49,0),2.13,0.19,tint,neon)
	for _,side in {-1,1} do
		part(m,"Brace",v(0.5,1.95,1.2),p*cf(side*1.5,1.94,0)*rot(0,0,side*0.24),ink)
	end
	local guard=solid(disc(m,"Guard",p*cf(0,3.35,0),1.87,4.1,ink))
	guard.Transparency=1
	local dock=part(m,"Inspect",v(1.6,0.34,0.46),p*cf(0,2.65,2.6),tint,neon)
	dock.CanQuery=true
	G.light(dock,tint,0.65,6)
	builders[key](m,p)
	if id=="Refinery" then
		conduit(m,lab.Extractor.Plinth.Position,p.Position,purple)
		conduit(m,lab.Receiver.Position,p.Position,mint)
	else
		conduit(m,p.Position,if id=="Generator" then lab.Auto.Position else lab.Seal.Position,tint)
	end
	m.Parent=lab
end
return Factory
