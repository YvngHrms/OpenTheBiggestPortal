-- Local -Z is the open end. All pieces share the native RightGrip through Handle.
local G=require(game:GetService("ReplicatedStorage").PortalShared.Geometry)
local S=require(script.Parent.Rules.Survey)
local cf,v,rot=CFrame.new,Vector3.new,CFrame.Angles
local rgb=Color3.fromRGB
local white,ink,mint,violet=rgb(231,241,245),rgb(26,48,74),rgb(39,246,211),rgb(175,96,255)
local neon=Enum.Material.Neon

return function()
	local tool=Instance.new("Tool")
	tool.Name=S.tool.en
	tool:SetAttribute("Instrument",S.tool.id)
	tool.CanBeDropped=false
	tool.ManualActivationOnly=true
	tool.Grip=cf(0,-0.05,0)*rot(-0.15,0,0)
	local handle=G.part(tool,"Handle",v(0.33,1.08,0.4),CFrame.identity,ink)
	local axis=cf(0,0.57,-0.52)
	G.part(tool,"Bridge",v(0.9,0.24,0.95),axis*cf(0,0,0.33),white)
	G.disc(tool,"Chamber",axis*cf(0,0.47,0),0.38,1.16,violet,neon,true)
	for j=-1,1,2 do
		G.part(tool,"Yoke",v(0.18,0.58,1.06),axis*cf(j*0.52,0.25,0),white)
		G.part(tool,"Rail",v(0.08,0.13,0.84),axis*cf(j*0.62,0.26,0),mint,neon)
		G.disc(tool,"Collar",axis*cf(0,0.47,0.46*j),0.54,0.16,ink,nil,true)
	end
	G.disc(tool,"Core",axis*cf(0,0.47,0.59),0.32,0.12,mint,neon,true)
	local muzzle=axis*cf(0,0.47,-0.81)
	local tip=G.disc(tool,"Emitter",muzzle,0.19,0.2,mint,neon,true)
	local output=Instance.new("Attachment")
	output.Name="Output"
	output.Position=v(0.12,0,0)
	output.Parent=tip
	for i=1,6 do
		local arm=muzzle*rot(0,0,i*math.pi/3)*cf(0,0.59,0)
		G.part(tool,"Crown",v(0.53,0.18,0.62),arm,white)
		G.part(tool,"Coil",v(0.37,0.08,0.23),arm*cf(0,-0.13,-0.15),mint,neon)
	end
	for _,p in tool:GetChildren() do
		p.Massless=true
		p.Anchored=false
		if p~=handle then
			local joint=Instance.new("WeldConstraint")
			joint.Part0,joint.Part1=handle,p
			joint.Parent=p
		end
	end
	return tool
end
