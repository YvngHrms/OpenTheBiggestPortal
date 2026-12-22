-- Local scenery for the owner's basin. Only confirmed server events start a draw or pay it.
local Players=game:GetService("Players")
local storage=game:GetService("ReplicatedStorage")
local S=require(storage.PortalRules:WaitForChild("Survey"))
local A=require(storage.PortalRules:WaitForChild("Amount"))
local G=require(storage.PortalShared:WaitForChild("Geometry"))
local Signs=require(script.Parent:WaitForChild("Signs"))
local Layout=require(script.Parent:WaitForChild("Layout"))
local Audio=require(script.Parent:WaitForChild("Audio"))
local player=Players.LocalPlayer
local cf,v,rot=CFrame.new,Vector3.new,CFrame.Angles
local rgb,neon=Color3.fromRGB,Enum.Material.Neon
local mint,violet,ice=rgb(55,238,218),rgb(167,77,248),rgb(186,239,255)
local tint={Shard=mint,Crystal=violet,Flux=rgb(66,160,255)}
local tau=2*math.pi

local function create(folder,origin,i,p)
	local axis=origin*cf(p.x,S.height,p.z)
	local model=Instance.new("Model")
	model.Name="Site"..i
	local kind=p.kind
	local anchor=G.part(folder,"Center",v(0.1,0.1,0.1),axis,mint)
	anchor.Transparency=1
	local socket=Instance.new("Attachment")
	socket.Parent=anchor
	local shards={}
	local function add(at,size,color,shape,material)
		local part=G.part(model,"Facet",size,axis*at,color,material or neon,shape)
		table.insert(shards,{part=part,at=at})
	end
	if kind=="Shard" then
		for j=-1,1 do
			add(cf(j*0.66,-0.36*math.abs(j),0)*rot(0,0,-0.4*j),v(0.32,1.45,0.47),if j==0 then ice else mint,Enum.PartType.Wedge)
		end
	elseif kind=="Crystal" then
		for j=0,3 do
			add(rot(0,j*tau/4,0)*cf(0,0,-0.32),v(0.72,2.95,0.66),if j%2==0 then violet else rgb(222,144,255),Enum.PartType.Wedge)
			add(rot(0,j*tau/4,0)*cf(1.25,math.sin(j)*0.63,0)*rot(0,0,0.67),v(0.3,0.52,0.32),violet)
		end
	else
		add(CFrame.identity,v(1.6,1.6,1.6),ice,Enum.PartType.Ball)
		for j=1,10 do
			add(rot(0,0,j*tau/10)*cf(0,1.58,math.sin(j*2)*0.61)*rot(0.32,0,-0.48),
				v(0.76,0.55,0.77),if j%2==1 then violet else tint.Flux,Enum.PartType.Wedge)
		end
	end
	for j=1,3 do
		G.part(folder,"Basalt",v(1.3,0.68,1.24),axis*rot(0,j*tau/3,0)*cf(0,-1.87,0.74)*rot(0.17,0,0.24),rgb(82,104,121),Enum.Material.Slate)
	end
	model.Parent=folder
	return {index=i,kind=kind,axis=axis,anchor=anchor,model=model,shards=shards,socket=socket,ready=0,leave=false}
end

return function(lab,request,redraw,progress)
	local folder=Instance.new("Folder")
	folder.Name="BasinSurvey"
	folder.Parent=lab
	local active
	local sites={}
	local badge,glyph=Signs.beacon(folder,48)
	local firstIcon=badge.Frame.Symbol
	local second=Signs.icon(badge.Frame,22,10,19)
	local track=Instance.new("Frame")
	track.BorderSizePixel=0
	track.BackgroundColor3=rgb(33,53,74)
	track.Size=UDim2.fromOffset(42,5)
	track.Position=UDim2.fromOffset(0,43)
	track.Parent=badge
	local bar=Instance.new("Frame")
	bar.BorderSizePixel=0
	bar.BackgroundColor3=mint
	bar.Parent=track
	local function signal(site,now)
		badge.Enabled=site~=nil and not active
		if not badge.Enabled then return end
		badge.Adornee=site.anchor
		local both=site.kind=="Flux"
		local depleted=not site.model.Parent or site.leave
		local pair=both and not depleted
		local icon=firstIcon
		icon.Size=if pair then UDim2.fromOffset(19,19) else UDim2.fromOffset(28,28)
		icon.Position=if pair then UDim2.fromOffset(1,10) else UDim2.fromOffset(7,7)
		glyph(if depleted then "Lock" elseif site.kind=="Crystal" then "Matter" else "Power",if depleted then ice else tint[site.kind])
		second(if pair then "Matter" else nil,violet)
		track.Visible=not site.model.Parent
		if track.Visible then bar.Size=UDim2.fromScale(Layout.regen(site.ready-now,S.types[site.kind].regen),1) end
	end
	local prompt=Instance.new("ProximityPrompt")
	prompt.KeyboardKeyCode=Enum.KeyCode.R
	prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
	prompt.RequiresLineOfSight=false
	prompt.MaxActivationDistance=S.tool.reach
	prompt.ClickablePrompt=true
	prompt.Exclusivity=Enum.ProximityPromptExclusivity.OneGlobally
	prompt.Enabled=false
	local beam=Instance.new("Beam")
	beam.FaceCamera=true
	beam.LightEmission=1
	beam.Enabled=false
	beam.Width0,beam.Width1=0.16,0.42
	beam.Parent=folder
	local owned,learned=false,false
	local lang="en"
	local nearest,tool,waiting
	local started,refresh,lastInput,nextBar=0,0,0,0
	local notice,expires=nil,0
	local function message(text)
		notice,expires=text,os.clock()+2
	end
	local function stop()
		if active then
			for _,piece in active.shards do piece.part.CFrame=active.axis*piece.at end
		end
		beam.Enabled=false
		beam.Attachment0,beam.Attachment1=nil,nil
		Audio.scan("Cancel")
		if tool and tool:FindFirstChild("Core") then tool.Core.Color=mint end
		active=nil
		progress.Visible=false
	end
	local function event(action,id,e,m)
		local site=sites[id]
		if not site then return end
		local d=S.types[site.kind]
		local es=lang=="es"
		if action=="Scan" then
			badge.Enabled=false
			active,started,notice=site,os.clock(),nil
			beam.Attachment1=site.socket
			beam.Color=ColorSequence.new(mint,tint[site.kind])
			Audio.scan(action,d.speed)
		elseif action=="Harvest" then
			stop()
			site.ready,site.leave=os.clock()+d.regen,true
			site.model.Parent=nil
			Audio.scan(action,d.speed)
			local rewards={}
			if e>0 then table.insert(rewards,"+"..A.format(e)..(if es then " energía" else " energy")) end
			if m>0 then table.insert(rewards,"+"..A.format(m)..(if es then " materia" else " matter")) end
			message(d[lang].." · "..table.concat(rewards,"  "))
		elseif action=="Cancel" or action=="Rejected" then
			stop()
			message(if es then "Extracción cancelada · Comprueba el alcance y la herramienta" else "Cancelled · Check your reach and equipment")
		end
		refresh=0
		redraw()
	end
	prompt.Triggered:Connect(function()
		local site=active or nearest
		local now=os.clock()
		if not site or not tool or (not active and now-lastInput<0.4) then return end
		lastInput=now
		request(if active then "Cancel" else "Scan",site.index)
	end)

	local function sync(state,language,remaining)
		owned,learned,lang=state.portable,state.discovered,language
		if state.level<S.tool.requires then return end
		if #sites==0 then
			local origin=cf(lab.Seal.Position-v(0,4.6,0))
			for i,p in S.sites do sites[i]=create(folder,origin,i,p) end
		end
		if remaining then
			for i,seconds in remaining do
				local site=sites[i]
				site.leave=state.depart==i
				site.ready=os.clock()+seconds
				site.model.Parent=if seconds>0 then nil else folder
			end
		end
	end
	local function hint()
		local es=lang=="es"
		if active then
			return S.types[active.kind][lang]..(if es then " · Extrayendo…" else " · Extracting…")
		end
		if notice then return notice end
		if waiting and tool then
			return if es then "Aléjate y vuelve para extraer de nuevo" else "Move away and return to extract again"
		end
		if nearest and owned then
			return S.types[nearest.kind][lang]..(if tool then (if es then " · Extraer" else " · Extract")
				else (if es then " · Equipa el extractor portátil" else " · Equip the portable extractor"))
		end
		if owned and not learned and sites[1] then
			return if es then "Equipa el extractor y busca el fragmento azul" else "Equip the extractor and find the blue shard",sites[1].anchor
		end
		return nil,nil,tool~=nil
	end
	local function step(dt)
		if not sites[1] then return end
		local now=os.clock()
		refresh-=dt
		local sample=refresh<=0
		if sample then
			refresh=0.12
			local char=player.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local hum=char and char:FindFirstChildOfClass("Humanoid")
			local live=root and hum and hum.Health>0
			local held=live and char:FindFirstChildOfClass("Tool")
			local equipped=if held and held:GetAttribute("Instrument")==S.tool.id then held else nil
			local changed=equipped~=tool
			if active and (not equipped or not live or (root.Position-active.axis.Position).Magnitude>S.tool.reach) then
				request("Cancel",active.index)
				stop()
				changed=true
			end
			tool=equipped
			if owned then
				local pack=player:FindFirstChildOfClass("Backpack")
				local instrument=tool or (pack and (pack:FindFirstChild(S.tool.en) or pack:FindFirstChild(S.tool.es)))
				if instrument and instrument.Name~=S.tool[lang] then instrument.Name=S.tool[lang] end
			end
			local focus,radius=nil,26
			local best,dist,blocked=nil,S.tool.reach,false
			for _,site in sites do
				local range=if live then (root.Position-site.axis.Position).Magnitude else math.huge
				if range>S.tool.reach then site.leave=false end
				if owned and range<radius then focus,radius=site,range end
				if not site.model.Parent and now>=site.ready then site.model.Parent=folder end
				if site.model.Parent and range<=dist then
					if site.leave then blocked=true else best,dist=site,range end
				end
			end
			signal(focus,now)
			if best~=nearest or blocked~=waiting then changed=true end
			nearest,waiting=best,blocked
			local target=active or nearest
			prompt.Enabled=target~=nil and tool~=nil
			if target then
				prompt.Parent=target.anchor
				prompt.ObjectText=S.types[target.kind][lang]
				prompt.ActionText=if active then (if lang=="es" then "Cancelar" else "Cancel") else (if lang=="es" then "Extraer" else "Extract")
			end
			if notice and now>=expires then notice,changed=nil,true end
			if changed then redraw() end
		end
		local fraction=0
		if active and tool then
			local emitter=tool:FindFirstChild("Emitter")
			local tip=emitter and emitter:FindFirstChild("Output")
			if tip and tool:FindFirstChild("Core") then
				beam.Attachment0=tip
				beam.Enabled=true
				beam.Width1=0.48+0.16*math.sin(now*12)
				tool.Core.Color=mint:Lerp(ice,0.55+0.45*math.sin(now*17))
			end
			fraction=math.clamp((now-started)/S.types[active.kind].duration,0,0.98)
			if now>=nextBar or not progress.Visible then
				nextBar=now+0.05
				progress.Visible=true
				progress.Size=UDim2.fromOffset(452*fraction,5)
			end
		end
		local camera=workspace.CurrentCamera
		if not camera then return end
		for _,site in sites do
			if not site.model.Parent then continue end
			local drawing=site==active and beam.Enabled and beam.Attachment0~=nil
			local distance=(camera.CFrame.Position-site.axis.Position).Magnitude
			if not drawing and (distance>65 or (distance>30 and not sample)) then continue end
			local t=now+site.index
			local a=if drawing then fraction else 0
			local pivot=site.axis*cf(0,0.21*math.sin(t*2),0)
			if site.kind=="Flux" then pivot*=rot(0,t,t*1.6)
			elseif site.kind=="Crystal" then pivot*=rot(0,t*0.53,0)
			else pivot*=rot(0,t*1.3,0.18*math.sin(t*4)) end
			for j,piece in site.shards do
				local frame=pivot*piece.at
				if drawing then
					local pull=math.clamp((a-0.18-0.1*(j%3))/0.6,0,1)
					local spread=math.sin(math.pi*a)*1.38
					frame*=cf(spread*math.cos(j*2),spread*math.sin(j*2),0)
					frame=frame:Lerp(beam.Attachment0.WorldCFrame,pull*pull)
				end
				piece.part.CFrame=frame
			end
		end
	end
	lab.Destroying:Connect(function()
		stop()
		prompt:Destroy()
		for _,site in sites do if not site.model.Parent then site.model:Destroy() end end
	end)
	return sync,event,step,hint
end
