-- Local presentation, driven by the existing portal render connection.
local I=require(game:GetService("ReplicatedStorage"):WaitForChild("PortalRules"):WaitForChild("Industry"))
local cf,rot=CFrame.new,CFrame.Angles
local v=Vector3.new
local function attach(m)
	local rails={}
	for _,child in m:GetChildren() do
		if child.Name=="Conduit" and child:FindFirstChild("Flow") then table.insert(rails,child) end
	end
	return {m=m, rails=rails, origin=cf(m.Foot.Position-v(0,1,0)), lamp=m.Inspect:FindFirstChildOfClass("PointLight")}
end

return function(lab)
	local machines,boost,building={},{},{}
	local function assemble(data,dt)
		data.phase=math.min(1,data.phase+dt/0.85)
		for piece,delay in data.parts do
			if piece.Parent then piece.LocalTransparencyModifier=1-math.clamp((data.phase-delay)*3,0,1) end
		end
		if data.phase==1 then data.parts=nil end
	end
	local ranks={}
	local elapsed=0
	local function update(state,action,id)
		if action=="Install" and id and not ranks[id] then building[id]=true end
		ranks=state.ranks
		if id and (action=="Install" or action=="Tune") then boost[id]=1 end
	end
	local function step(dt)
		elapsed+=dt
		for id,rank in ranks do
			if id=="Auxiliary" then continue end
			local data=machines[id]
			if not data or not data.m.Parent then
				local m=lab:FindFirstChild(I.items[id].model)
				if not m or not m:FindFirstChild("Inspect") or not m:FindFirstChild("Foot") then continue end
				data=attach(m)
				machines[id]=data
			end
			if building[id] then
				building[id]=nil
				data.parts,data.phase={},0
				for _,piece in data.m:GetDescendants() do
					if piece:IsA("BasePart") then
						local conduit=piece.Name=="Conduit" or piece.Name=="Flow"
						data.parts[piece]=if conduit then 0.65 else math.clamp((piece.Position.Y-data.origin.Position.Y)*0.09,0,0.6)
					end
				end
			end
			if data.parts then assemble(data,dt) end
			local m,p=data.m,data.origin
			local flash=boost[id] or 0
			boost[id]=math.max(0,flash-dt*0.84)
			local cam=workspace.CurrentCamera
			if (not cam or (cam.CFrame.Position-p.Position).Magnitude>100) and not data.flashing then continue end
			local t=elapsed*(1+0.03*math.min(rank,10))
			if data.lamp then data.lamp.Brightness=0.65+math.min(rank,10)*0.06+flash*4 end
			m.Bus.Transparency=0.21+math.sin(5*t)*0.17
			if flash>0 or data.flashing then
				local wave=math.sin(math.pi*flash)
				m.Bus.Size=v(0.19+0.28*wave,4.26+1.6*wave,4.26+1.6*wave)
				data.flashing=flash>0
			end
			if id=="Generator" then
				m.Rotor:PivotTo(p*cf(0,3.55,0)*rot(0,0,t*2.7))
			elseif id=="Refinery" then
				local y=1.6-3.2*(t*0.45%1)
				m.Raw.Transparency=if y>0 then 0 else 1
				m.Pure.Transparency=if y<=0 then 0 else 1
				local crystal=p*cf(0,3.5+y,0)*rot(0,t*2,0.68)
				m.Raw.CFrame=crystal
				m.Pure.CFrame=crystal
			else
				local pivot=p*cf(0,3.88,0)
				m.Inner:PivotTo(pivot*rot(t*1.3,0.5,t))
				m.Outer:PivotTo(pivot*rot(0.35,-t*0.83,-t))
			end
			for _,rail in data.rails do
				rail.Flow.CFrame=rail.CFrame*cf(0,0.15,rail.Size.Z*(0.5-t*0.54%1))
			end
		end
	end
	return update,step
end
