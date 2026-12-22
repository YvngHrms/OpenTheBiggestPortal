local Players=game:GetService("Players")
local Gui=game:GetService("GuiService")
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local rules=game:GetService("ReplicatedStorage"):WaitForChild("PortalRules")
local A=require(rules:WaitForChild("Amount"))
local I=require(rules:WaitForChild("Industry"))
local P=require(rules:WaitForChild("Pricing"))
local R=require(rules:WaitForChild("Progression"))
local copy={
	es={title="Taller industrial", energy="energía", matter="materia", rank="Nv.", fixed="Base fija durante esta sesión", busy="Ocupada",
		build="Fabricar", tune="Mejorar", locked="Bloqueada", poor="Faltan recursos", full="Sin espacio", done="Instalada", limit="Límite",
		positions={"A · Oeste","B · Norte","C · Sur"}},
	en={title="Industrial workshop", energy="energy", matter="matter", rank="Lv.", fixed="Fixed location for this session", busy="Occupied",
		build="Build", tune="Upgrade", locked="Locked", poor="Need resources", full="No space", done="Installed", limit="Limit",
		positions={"A · West","B · North","C · South"}},
}
local function effect(id,n,state,c)
	local d=I.items[id]
	local units=I.units(id,n)
	if id=="Auxiliary" then
		return "+"..A.format(units*I.factor(state.ranks,"Refinery")/10).." "..c.matter.."/"..R.extractor.interval.."s"
	elseif id=="Generator" then
		return "+"..A.format(units*I.factor(state.ranks,"Stabilizer")/20).." "..c.energy.."/s"
	end
	return "×"..A.format(units/d.scale).." "..(if id=="Refinery" then c.matter else c.energy)
end

return function(screen,request,box,label,colors)
	local root=box(screen,"Factory",0,0,500,442,colors.ink,18)
	root.Visible=false
	root.AnchorPoint=Vector2.new(0.5,0.5)
	root.Position=UDim2.fromScale(0.5,0.5)
	local scale=Instance.new("UIScale")
	scale.Parent=root
	local function fit()
		local size=screen.AbsoluteSize
		scale.Scale=math.clamp(math.min((size.X-16)/500,(size.Y-16)/root.Size.Y.Offset),0,1)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local function button(parent,key,x,y,w,h)
		local b=box(parent,key,x,y,w,h,colors.panel,10,true)
		label(b,"Caption","",6,4,w-12,h-8,colors.white,18)
		return b
	end
	local function style(b,txt,selected)
		b.Caption.Text=txt
		b.BackgroundColor3=if selected then colors.cyan else colors.panel
		b.Caption.TextColor3=if selected then colors.ink else colors.white
	end
	local title=label(root,"Title","",16,6,412,48,colors.white,21,Enum.TextXAlignment.Left)
	local close=button(root,"Close",434,5,58,50)
	close.Caption.Text="×"
	local body=box(root,"Details",10,176,480,256,colors.panel,12)
	body.BackgroundTransparency=1
	local desc=label(body,"Function","",4,0,472,26,colors.muted,17)
	local benefit=label(body,"Effect","",0,28,480,32,colors.cyan,20)
	local status=label(body,"Requirement","",2,61,476,25,colors.white,16)
	local cost=label(body,"Cost","",2,152,476,32,colors.purple,18)
	local buy=button(body,"Buy",0,190,480,66)
	local tabs,choices={},{}
	local source,inspection,id,slot,state,lang,watch
	local mode="1"
	local enabled=false
	local draw
	local function hide()
		if not root.Visible then return end
		root.Visible=false
		if watch then watch:Disconnect() end
		if source.Parent then source.Enabled=true end
		local focus=Gui.SelectedObject
		if focus and focus:IsDescendantOf(root) then Gui.SelectedObject=nil end
	end
	close.Activated:Connect(hide)
	screen.Destroying:Connect(hide)
	for i,key in I.order do
		local b=button(root,key,10+244*((i-1)%2),60+57*math.floor((i-1)/2),236,52)
		tabs[i]=b
		b.Activated:Connect(function()
			if not inspection then
				id,slot,mode=key,nil,"1"
				draw()
			end
		end)
		b.NextSelectionUp=if i<=2 then close else tabs[i-2]
		if i>2 then tabs[i-2].NextSelectionDown=b end
	end
	for i,key in P.modes do
		local b=button(body,key,0,91,114,56)
		choices[i]=b
		b.NextSelectionDown=buy
		b.Activated:Connect(function()
			if state.slots[id] then mode=key
			elseif I.free(state.slots,id,I.slots[i]) then slot=I.slots[i] end
			draw()
		end)
	end
	buy.NextSelectionDown=close
	buy.Activated:Connect(function()
		if not root.Visible or not enabled then return end
		if state.slots[id] then request("Tune",id,mode) else request("Install",id,slot) end
	end)
	local cache
	draw=function()
		local c,d=copy[lang],I.items[id]
		local owned=state.slots[id]
		local rank=state.ranks[id]
		for i,key in I.order do
			local b=tabs[i]
			b.Visible=not inspection
			style(b,I.items[key][lang][1]..(if state.slots[key] then " · "..(if key=="Auxiliary" then c.done else state.slots[key]) else ""),id==key)
		end
		title.Text=if inspection then d[lang][1] else c.title
		desc.Text=d[lang][2]
		local unlocked=state.level>=math.max(3,d.requires)
		local first
		if not owned and (not slot or not I.free(state.slots,id,slot)) then
			slot=nil
			for _,key in I.slots do if I.free(state.slots,id,key) then slot=key break end end
		end
		for i,b in choices do
			b.Visible=owned~=nil or i<=3
			if not b.Visible then continue end
			local key=if owned then P.modes[i] else I.slots[i]
			local free=owned~=nil or I.free(state.slots,id,key)
			local width=if owned then 122 else 162
			b.Position=UDim2.fromOffset((i-1)*width,91)
			b.Size=UDim2.fromOffset(width-6,56)
			b.Caption.Size=UDim2.fromOffset(width-18,48)
			local text=if owned then (if key=="MAX" then key else "×"..key)
				elseif free then c.positions[i] else key.." · "..c.busy
			style(b,text,if owned then key==mode else key==slot)
			b.Selectable,b.Active,b.AutoButtonColor=free,free,free
			b.Caption.TextTransparency=if free then 0 else 0.5
			if free then first=first or b end
			b.NextSelectionUp=if inspection then close else tabs[table.find(I.order,id)]
		end
		close.NextSelectionDown=if inspection then first else tabs[1]
		for i=3,4 do tabs[i].NextSelectionDown=first or buy end
		buy.NextSelectionUp=first or close
		local action
		if owned then
			local balance=state[d.resource]
			local debt=if d.resource=="energy" then state.debit else state.matterDebit
			if not cache or cache.id~=id or cache.rank~=rank or cache.mode~=mode or cache.stage~=state.level
				or (mode=="MAX" and (not A.equal(balance,cache.balance) or not A.equal(debt,cache.debt))) then
				cache={id=id,rank=rank,mode=mode,stage=state.level,balance=balance,debt=debt,
					q=P.quote(id,rank,state.level,mode,balance,debt)}
			end
			local q=cache.q
			enabled=unlocked and q.count>0 and P.payable(balance,debt,q.cost)
			benefit.Text=effect(id,rank,state,c).." → "..effect(id,q.level,state,c)
			status.Text=c.done.." · "..(if id=="Auxiliary" then "" else owned.." · ")..c.rank.." "..rank.." → "..q.level
			local price=if q.count>0 then q.cost elseif not q.limited then P.cost(id,rank,1) else 0
			cost.Text=A.format(balance).." / "..A.format(price).." "..c[d.resource]
			action=if q.limited then c.limit elseif enabled then c.tune.." +"..q.count else c.poor
		else
			benefit.Text=effect(id,0,state,c)
			status.Text=R.stages[d.requires][lang].." · "..c.fixed
			enabled=unlocked and slot~=nil and P.payable(state.energy,state.debit,d.energy) and P.payable(state.matter,state.matterDebit,d.matter)
			cost.Text=A.format(state.energy).."/"..A.format(d.energy).." "..c.energy.."   ·   "..A.format(state.matter).."/"..A.format(d.matter).." "..c.matter
			action=if not slot then c.full elseif enabled then c.build.." · "..slot else c.poor
		end
		style(buy,if unlocked then action else c.locked,enabled)
		buy.AutoButtonColor=enabled
	end
	local function show(s,es,prompt,machine)
		if root.Visible then return end
		source,inspection,state,lang=prompt,machine~=nil,s,if es then "es" else "en"
		id,mode,slot=machine or "Generator","1",nil
		if not machine then
			for _,key in I.order do if not s.slots[key] then id=key break end end
		end
		root.Size=UDim2.fromOffset(500,if inspection then 326 else 442)
		body.Position=UDim2.fromOffset(10,if inspection then 60 else 176)
		fit()
		root.Visible=true
		source.Enabled=false
		draw()
		if Input.PreferredInput==Enum.PreferredInput.Gamepad then
			Gui.SelectedObject=if inspection then choices[1] else tabs[table.find(I.order,id)]
		end
		watch=Run.Heartbeat:Connect(function()
			local char=Players.LocalPlayer.Character
			local part=char and char:FindFirstChild("HumanoidRootPart")
			local hum=char and char:FindFirstChildOfClass("Humanoid")
			if not part or not hum or hum.Health<=0 or not source.Parent
				or (part.Position-source.Parent.Position).Magnitude>source.MaxActivationDistance then hide() end
		end)
	end
	local function render(s,es,action,key)
		if not root.Visible then return end
		if s.level<3 or (inspection and not s.slots[id]) then hide() return end
		local previous=state
		state,lang=s,if es then "es" else "en"
		if action=="Install" then hide() return end
		draw()
		if action=="Tune" and id==key then
			status.Text="+"..(s.ranks[id]-previous.ranks[id]).." · "..I.items[id][lang][1].." · "..copy[lang].rank.." "..s.ranks[id]
			buy.BackgroundTransparency=0.6
			Tween:Create(buy,TweenInfo.new(0.3),{BackgroundTransparency=0}):Play()
		end
	end
	return show,render
end
