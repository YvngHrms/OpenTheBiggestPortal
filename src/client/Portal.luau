local Geometry = require(game:GetService("ReplicatedStorage"):WaitForChild("PortalShared"):WaitForChild("Geometry"))
local part = Geometry.part
local vec, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local neon = Enum.Material.Neon
local cyan = Color3.fromRGB(54,199,255)
local ice = Color3.fromRGB(197,251,255)
local pink = Color3.fromRGB(245,165,255)
local jade = Color3.fromRGB(42,214,177)
local violet = Color3.fromRGB(143,66,253)
local ink = Color3.fromRGB(30,16,80)
local tau = math.pi*2
local Rules = require(game:GetService("ReplicatedStorage"):WaitForChild("PortalRules"):WaitForChild("Progression"))
local Portal = {}
local stages = {
	{width=0.38, height=2.62, depth=0.4, radius=1.14, spin=0.7, fragments=5},
	{width=1.85, height=3.85, depth=1.54, radius=2.14, spin=1.1, fragments=10},
	{width=4.18,height=4.48,depth=2.3,radius=2.66,spin=1.36,fragments=12},
}

local function model(parent,name,pivot)
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = pivot
	m.Parent = parent
	return m
end

-- Two unequal tips and alternating cut faces give the drop a mineral silhouette.
local function gem(parent,name,pivot,size)
	local m = model(parent,name,pivot)
	for _,sign in {-1,1} do
		local height = if sign==1 then 0.88 else 0.58
		for i=1,4 do
			local shade = if i%2==0 then violet else pink
			local frame = pivot*angles(0,i*tau/4,0)*angles(0,0,if sign==1 then 0 else math.pi)
			part(m,"Facet",vec(0.52,height,0.34)*size,frame*cf(0,height*size/2,-0.17*size),shade,
				if i%2==0 then Enum.Material.Glass else neon,Enum.PartType.Wedge)
		end
	end
	return m
end

local function build(parent,center,level)
	local config=stages[level]
	local body=model(parent,"Rift",center)
	local core=part(body,"Depth",vec(config.width,config.height,config.depth),center,ink,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	local glow=Geometry.light(core,violet,2,9)
	for i=1,7 do
		local t=(i-4)/3
		local x=(if i%2==0 then -0.13 else 0.11) + t*0.22
		local frame=center*cf(x,t*config.height*0.45,0)*angles(0,0,if i%2==0 then -0.42 else 0.41)
		local size=vec(0.17,0.66,config.depth+0.12)
		part(body,"Fracture",size,frame,if i%2==0 then ice else pink,neon,Enum.PartType.Wedge)
	end
	local orbit=model(body,"Orbit",center)
	for i=1,config.fragments do
		local angle=i*tau/config.fragments
		local frame=center*angles(0,0,angle)*cf(0,config.radius,math.sin(angle*3)*0.46)*angles(0.5,0,0.7)
		part(orbit,"Shard",vec(0.14,0.29,0.19)*level,frame,if i%2==0 then violet else cyan,neon,Enum.PartType.Wedge)
	end
	-- Free sparks follow the orbit without emitters or texture assets.
	for i=1,6 do
		local size=0.045+level*0.024
		local frame=center*angles(0,0,i*tau/6)*cf(0,config.radius+0.22,0.28*math.sin(i))
		part(orbit,"Spark",vec(size,size,size),frame,ice,neon,Enum.PartType.Ball)
	end
	if Rules.stages[level].model=="Frame" then
		for i=0,17 do
			local axis=center*angles(0,0,i*tau/18)
			local z=math.sin(i*tau/6)*0.46
			part(orbit,"Rotor",vec(0.94,0.22,0.52),axis*cf(0,3.04,z),if i%3==0 then ice else cyan,neon)
			part(body,"Vortex",vec(0.8,0.19,0.56),axis*cf(0,2.1,-z)*angles(0.4,0,0.45),violet,neon,Enum.PartType.Wedge)
		end
	elseif level==2 then
		for i=1,3 do
			local axis=center*angles(0,0,i*tau/3)
			for j=-2,2 do
				local frame=axis*angles(0,0,j*0.24)*cf(0,2.38,0)
				part(body,"Stabilizer",vec(0.56,0.26,0.55),frame,Color3.fromRGB(58,78,109))
				part(body,"Edge",vec(0.54,0.06,0.48),frame*cf(0,-0.15,0),cyan,neon)
			end
		end
	end
	return body,orbit,glow
end

function Portal.create(parent,lab)
	local center=cf(lab.Seal.Position)
	local level=1
	local body,orbit,glow=build(parent,center,1)
	-- One reusable train of sparks and a segmented wave, never one per reward.
	local sparks,wave={},{}
	local transfer=1
	for i=1,3 do
		sparks[i]=part(parent,"Transfer",vec(0.23,0.23,0.48),center,if i==1 then ice else cyan,neon)
		sparks[i].Transparency=1
	end
	for i=1,12 do
		wave[i]=part(parent,"Ripple",vec(1,0.08,0.14),center,if i%3==0 then ice else jade,neon)
		wave[i].Transparency=1
	end
	local receiver=lab.Receiver
	local crystal=gem(parent,"Matter",center,1)
	local trail=Instance.new("Trail")
	local facet=crystal:FindFirstChild("Facet")
	for index=0,1 do
		local attachment=Instance.new("Attachment")
		attachment.Position=vec(0,index*0.36-0.18,0)
		attachment.Parent=facet
		trail["Attachment"..index]=attachment
	end
	trail.Lifetime=0.19
	trail.Color=ColorSequence.new(pink,violet)
	trail.Transparency=NumberSequence.new(0.24,1)
	trail.LightEmission=0.68
	trail.Parent=facet
	crystal.Parent=nil
	local lamp=Geometry.light(receiver,violet,0.4,7)
	local pulse=Geometry.light(lab.PulseLens,cyan,0.6,6)
	local motor=lab.AutoLens
	local rotor=model(parent,"Dynamo",cf(motor.Position))
	for i=1,3 do
		local frame=cf(motor.Position)*angles(0,i*tau/3,0)*cf(0,0.16,0.72)
		part(rotor,"Vane",vec(0.72,0.18,0.32),frame,Color3.fromRGB(58,92,103))
	end
	local elapsed,flash,flight,arrival,opening=0,0,1,0,1
	local activation,draw,installed=1,1,false
	local assembly
	local extractorRank=0
	local function update(nextLevel,extracted,pressed,state,action)
		installed=state.installed
		extractorRank=state.ranks.Auxiliary or 0
		if action=="Craft" then activation=0 end
		if state.direct~=0 then draw=0 end
		if nextLevel>level then
			level=nextLevel
			body:Destroy()
			body,orbit,glow=build(parent,center,level)
			opening=if action=="Sync" then 1 else 0
			crystal:ScaleTo(Rules.stages[level].fragment)
			motor.Material=neon
			lab.AutoCore.Material=neon
			lab.AutoCore.Color=motor.Color
			lab.UpgradeCore.Material=neon
			for _,blade in rotor:GetChildren() do blade.Color=motor.Color end
		end
		if pressed then transfer=0 end
		if pressed or extracted then flash=1 end
		if extracted and (level<3 or flight==1) then
			flight=0
			crystal:PivotTo(center)
			trail:Clear()
			crystal.Parent=parent
		end
	end
	local function step(dt)
		elapsed+=dt
		local config=stages[level]
		flash=math.max(0,flash-dt*3)
		arrival=math.max(0,arrival-dt*2.7)
		if opening<1 then
			opening=math.min(1,opening+dt/0.85)
			body:ScaleTo(0.35+0.65*(1-(1-opening)^3))
			for i,arc in wave do
				local radius=config.radius*(0.62+1.5*opening)
				arc.CFrame=center*angles(0,0,i*tau/#wave+opening*0.52)*cf(0,radius,0.6)
				arc.Size=vec(radius*0.41,0.11,0.14)
				arc.Transparency=1-0.74*math.sin(math.pi*opening)
			end
			lab.Upgrade.Color=ink:Lerp(pink,math.sin(opening*math.pi))
		end
		local camera=workspace.CurrentCamera
		local close=camera and (camera.CFrame.Position-center.Position).Magnitude<65
		if transfer<1 then
			transfer=math.min(1,transfer+dt*2.9)
			for i,spark in sparks do
				local t=math.clamp(transfer*1.25-(i-1)*0.125,0,1)
				local pos=lab.PulseLens.Position:Lerp(center.Position,t)+vec(0,1.4,0.7)*math.sin(t*math.pi)
				spark.Transparency=if close then 1-math.sin(math.pi*t) else 1
				if t<1 then spark.CFrame=CFrame.lookAt(pos,center.Position) end
			end
		end
		if close then
			local spin=elapsed*config.spin
			if level==3 then
				body:PivotTo(center*angles(0,0,-spin*0.36))
				orbit:PivotTo(center*angles(0.13*math.sin(spin),0,spin))
			else
				body:PivotTo(center*cf(0,0.13*math.sin(elapsed*2),0)*angles(0,spin*0.62,0.09*math.sin(spin)))
				orbit:PivotTo(body:GetPivot()*angles(0.38,spin,-spin))
			end
			if installed and not assembly then assembly=lab:FindFirstChild(Rules.extractor.machine) end
			local machine=assembly
			if machine and machine:FindFirstChild("Core") and machine:FindFirstChild("Stream") and machine:FindFirstChild("Plinth") then
				if activation<1 then
					activation=math.min(1,activation+dt/0.8)
					machine:ScaleTo(0.12+0.88*(1-(1-activation)^3))
				end
				draw=math.min(1,draw+dt/0.85)
				local power=Rules.extractor.output[level]+math.min(1,extractorRank*0.08)
				local wavelet=math.sin(draw*math.pi)
				local scale=machine:GetScale()
				local axis=cf(machine.Plinth.Position-vec(0,0.51*scale,0))
				machine.Core.CFrame=axis*cf(0,(5.86+0.18*math.sin(elapsed*3)-2.5*wavelet)*scale,0)*angles(0,elapsed*power,0.78)
				machine.Core.Size=vec(1,1.42,1)*scale*(1+0.26*(power-1))
				local width=(0.11*power+0.36*wavelet)*scale
				machine.Stream.Size=vec(width,3*scale,width)
				machine.Stream.Color=jade:Lerp(ice,wavelet)
				for i=1,3 do
					local grain=machine:FindFirstChild("Grain"..i)
					if grain then
						local t=(elapsed*0.36*power+i/3)%1
						grain.CFrame=axis*angles(0,elapsed*2+i*tau/3,0)*cf((1-t)*scale,(5.8-2.85*t)*scale,0)*angles(0,0,0.78)
					end
				end
			end
			local wave=1+0.1*math.sin(4*elapsed)+flash*0.32
			local depth=body.Depth
			depth.Size=vec(config.width*wave,config.height,config.depth*wave)*body:GetScale()
			if level>=2 then
				rotor:PivotTo(cf(motor.Position)*angles(0,elapsed*2.5,0))
				lab.AutoCore.Transparency=0.16+0.13*math.sin(elapsed*4)
			end
		end
		glow.Brightness=1.2*level+flash*4+(1-opening)*6+0.4*math.sin(elapsed*3)
		pulse.Brightness=0.85+0.38*math.sin(elapsed*3)+flash*4
		lab.PulseLens.Color=cyan:Lerp(ice,math.max(flash,0.14+0.14*math.sin(elapsed*3)))
		if flight<1 then
			flight=math.min(1,flight+dt/0.92)
			local t=flight*flight
			local arc=math.sin(math.pi*flight)
			local position=center.Position:Lerp(receiver.Position,t)+ (if level==3 then vec(0,2.75,-2.5) else vec(0,1.9,1.6))*arc
			crystal:PivotTo(cf(position)*angles(0,flight*tau,0.28*arc))
			if flight==1 then
				crystal.Parent=nil
				arrival=1
			end
		end
		lamp.Brightness=0.4+arrival*6
		receiver.Color=violet:Lerp(ice,arrival)
	end
	return update,step
end

return Portal
