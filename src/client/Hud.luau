local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GroundGuide = require(script.Parent:WaitForChild("GroundGuide"))
local Onboarding = require(script.Parent:WaitForChild("Onboarding"))
local rules = ReplicatedStorage:WaitForChild("PortalRules")
local A = require(rules:WaitForChild("Amount"))
local Pricing = require(rules:WaitForChild("Pricing"))
local Rules = require(rules:WaitForChild("Progression"))
local recipe, target = Rules.extractor, Rules.stages[3]
local fmt = A.format
local Signs=require(script.Parent:WaitForChild("Signs"))
local Layout = require(script.Parent:WaitForChild("Layout"))

local english = {
	energy = "ENERGY", matter = "DIMENSIONAL MATTER", pulse = "PULSE", upgrade = "EXPAND",
	walk = "WALK", run = "RUN",
	welcome = {"Power the rift", "Follow the arrows · Pulse"},
	charge = {"First crystal", "Pulse to fill the bar"},
	found = {"Dimensional matter discovered", "Build machines with crystals"},
	save = {"Next · Distortion", "Pulse for energy"},
	upgradeGoal = {"Upgrade for %s energy", "Expand at the portal symbol"},
	evolved = {"Upgrade purchased · Distortion", "+%s per pulse and +%s/s automatically."},
	automatic = {"Generator online · +%s/s", "Keep pulsing for an extra +%s each time."},
	done = {"First experiment complete", "Your lab now produces energy on its own."}, auto = "LV. 2   •   AUTO ONLINE", price = "%s energy  ·  Auto +%s/s",
	gain = "+%s energy", need = "Need %s more energy", extracted = "+%s MATTER", loading = "Connecting…",
}
local spanish = {
	energy = "ENERGÍA", matter = "MATERIA DIMENSIONAL", pulse = "PULSO", upgrade = "AMPLIAR",
	walk = "ANDAR", run = "CORRER",
	welcome = {"Activa la grieta", "Sigue las flechas y usa Pulso"},
	charge = {"Primer cristal", "Usa Pulso para llenar la barra"},
	found = {"Descubriste materia dimensional", "Los cristales sirven para fabricar máquinas"},
	save = {"Siguiente · Distorsión", "Usa Pulso para reunir energía"},
	upgradeGoal = {"Mejora por %s de energía", "Amplía en el símbolo del portal"},
	evolved = {"Mejora comprada · Distorsión", "+%s por pulso y +%s/s en automático."},
	automatic = {"Generador activo · +%s/s", "Cada pulso manual suma otros %s de energía."},
	done = {"Primer experimento completado", "Tu laboratorio ya produce energía por sí solo."}, auto = "NV. 2   •   AUTO ACTIVO", price = "%s energía  ·  Auto +%s/s",
	gain = "+%s energía", need = "Faltan %s de energía", extracted = "+%s MATERIA", loading = "Conectando…",
}
local function language()
	local locale = Players.LocalPlayer.LocaleId
	if locale == "" then locale = LocalizationService.RobloxLocaleId end
	return if locale:sub(1, 2) == "es" then spanish else english
end
local text = language()

local ink = Color3.fromRGB(20, 39, 59)
local panel = Color3.fromRGB(40, 64, 82)
local muted = Color3.fromRGB(180, 199, 222)
local white = Color3.fromRGB(244, 249, 255)
local cyan = Color3.fromRGB(92, 224, 214)
local purple = Color3.fromRGB(211, 166, 255)
local offset = UDim2.fromOffset

local Audio = require(script.Parent:WaitForChild("Audio"))
local SurveyView = require(script.Parent:WaitForChild("SurveyView"))
local IndustryPanel = require(script.Parent:WaitForChild("IndustryPanel"))
local I = require(rules:WaitForChild("Industry"))
local UpgradePanel = require(script.Parent:WaitForChild("UpgradePanel"))
local Hud = {}

local function box(parent, name, x, y, w, h, color, radius, isButton)
	local frame = Instance.new(if isButton then "TextButton" else "Frame")
	frame.Name = name
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Position = offset(x, y)
	frame.Size = offset(w, h)
	if isButton then
		frame.Text = ""
	end
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = frame
	end
	frame.Parent = parent
	return frame
end

local function label(parent, name, value, x, y, w, h, color, size, align)
	local line = Instance.new("TextLabel")
	line.Name = name
	line.Position = offset(x, y)
	line.Size = offset(w, h)
	line.BackgroundTransparency = 1
	line.TextColor3 = color
	line.Text = value
	line.TextXAlignment = align or Enum.TextXAlignment.Center
	line.Font = Enum.Font.GothamBold
	line.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 8
	limit.MaxTextSize = size
	limit.Parent = line
	line.Parent = parent
	return line
end

local function station(part, key, button, onTrigger)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Enabled = false
	prompt.KeyboardKeyCode = key
	prompt.GamepadKeyCode = button
	prompt.RequiresLineOfSight = false
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally
	prompt.Triggered:Connect(onTrigger)
	prompt.Parent = part
	return prompt
end

-- Toggle the speed cap only. Roblox still handles steering, analog input and jumping.
local function addAudioControls(screen, top)
	local toggle = box(screen, "Audio", 8, 8, 96, 48, panel, 12, true)
	label(toggle, "Title", "Audio", 4, 4, 88, 40, white, 15)
	local controls = box(screen, "Mix", 0, 8, 480, 82, ink, 18)
	controls.AnchorPoint = top.AnchorPoint
	controls.Position = top.Position
	controls.Visible = false
	local size = Instance.new("UIScale")
	size.Parent = controls
	for index, channel in {"Music", "Effects"} do
		local function channelTitle()
			return if text == spanish then (if index == 1 then "Música" else "Efectos") else channel
		end
		local button = box(controls, channel, 6 + (index-1)*188, 2, 182, 78, panel, 14, true)
		local value = label(button, "Value", channelTitle() .. " 100%", 5, 5, 172, 68, cyan, 21)
		local volume = 100
		screen:GetAttributeChangedSignal("Language"):Connect(function()
			value.Text = channelTitle() .. " " .. volume .. "%"
		end)
		button.Activated:Connect(function()
			volume = (volume + 100) % 125
			value.Text = channelTitle() .. " " .. volume .. "%"
			Audio.setVolume(channel, volume / 100)
		end)
	end
	local close = box(controls, "Close", 384, 2, 90, 78, panel, 14, true)
	label(close, "Title", "×", 0, 0, 90, 78, white, 32)
	local guiService = game:GetService("GuiService")
	local function show(open)
		controls.Visible = open
		top.Visible = not open
		toggle.Visible = not open
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			guiService.SelectedObject = if open then controls.Music else toggle
		end
	end
	toggle.Activated:Connect(function() show(true) end)
	close.Activated:Connect(function() show(false) end)
	return toggle, size
end

local function addPaceControl(screen)
	local button = box(screen, "Pace", 0, 0, 106, 48, panel, 12, true)
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -8, 0, 8)
	local title = label(button, "Title", "", 4, 4, 98, 40, white, 13)
	local walking = false
	local function refresh()
		local input = UserInputService.PreferredInput
		local suffix = if input == Enum.PreferredInput.Touch then "" elseif input == Enum.PreferredInput.Gamepad then " [L3]" else " [Ctrl]"
		title.Text = (if walking then text.run else text.walk) .. suffix
	end
	local function toggle()
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			walking = not walking
			humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed * (if walking then 0.5 else 1)
			refresh()
		end
	end
	local context = Instance.new("InputContext")
	context.Name = "LabMovement"
	local pace = Instance.new("InputAction")
	pace.Name = "TogglePace"
	pace.Type = Enum.InputActionType.Bool
	pace.Parent = context
	for _, key in { Enum.KeyCode.LeftControl, Enum.KeyCode.ButtonL3 } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = pace
	end
	pace.Pressed:Connect(toggle)
	context.Parent = ReplicatedStorage
	context.Enabled = true
	button.Activated:Connect(toggle)
	screen:GetAttributeChangedSignal("Language"):Connect(refresh)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
	Players.LocalPlayer.CharacterAdded:Connect(function()
		walking = false
		refresh()
	end)
	refresh()
	return button
end

function Hud.create(playerGui, lab, reach, request)
	local screen = Instance.new("ScreenGui")
	screen.Name = "PortalHUD"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.AutoLocalize = false
	screen.Parent = playerGui

	local top = box(screen, "Resources", 0, 0, 480, 82, ink, 18)
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.new(0.5, 0, 0, 8)
	local topScale = Instance.new("UIScale")
	topScale.Parent = top
	local pace = addPaceControl(screen)
	local audioButton, audioScale = addAudioControls(screen, top)
	local left, right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	box(top, "Divider", 219, 14, 2, 54, panel)
	local energyTitle = label(top, "Title", text.energy, 44, 10, 76, 20, cyan, 15, left)
	local energy = label(top, "Energy", "0", 20, 30, 115, 44, white, 36, left)
	local rate = label(top, "Rate", "", 136, 39, 70, 25, cyan, 19, right)
	local matterTitle = label(top, "Title", text.matter, 265, 10, 197, 20, purple, 15, left)
	local matter = label(top, "Matter", "0", 241, 30, 94, 44, white, 36, left)
	local charge = label(top, "Charge", "", 337, 30, 121, 24, muted, 16, right)
	Signs.icon(top,17,8,23)("Power",Color3.fromRGB(90,202,255))
	Signs.icon(top,239,8,22)("Matter",purple)
	local autoIcon=Signs.icon(top,175,9,20)
	local known
	local function titles(s,force)
		local discovered=s.level>1 or A.compare(s.matter,0)>0
		matter.Visible=discovered
		if known~=discovered or force then
			matterTitle.Text=if discovered then text.matter elseif text==spanish then "PRIMER CRISTAL" else "FIRST CRYSTAL"
			known=discovered
		end
		rate.Visible=s.level>1
		autoIcon(if rate.Visible then "Output" else nil,cyan)
	end
	local track = box(top, "Track", 338, 58, 120, 7, panel, 4)
	local fill = box(track, "Fill", 0, 0, 0, 7, purple, 4)

	local badge = box(top, "Status", 75, 88, 330, 36, ink, 12)
	local status = label(badge, "Message", text.loading, 6, 2, 318, 32, white, 18)

	local card = box(top, "Objective", 0, 88, 480, 78, ink, 14)
	card.Visible = false
	local heading = label(card, "Heading", "", 14, 5, 452, 28, cyan, 20, left)
	local detail = label(card, "Detail", "", 14, 34, 452, 26, white, 17, left)
	local progress = box(card, "Progress", 14, 66, 0, 5, cyan, 3)
	local signal,symbol=Signs.beacon(lab,64)
	local function point(part,kind,color)
		signal.Adornee=part
		signal.Enabled=part~=nil
		symbol(kind,color)
	end
	local function meter(x,kind,color)
		local line=box(card,kind,x,35,216,36,ink)
		local icon=Signs.icon(line,0,1,20)
		local value=label(line,"Requirement","",26,0,188,23,white,17,left)
		local rail=box(line,"Rail",0,28,216,6,panel,3)
		local bar=box(rail,"Fill",0,0,0,6,color,3)
		local check=Signs.icon(line,194,0,19)
		icon(kind,color)
		return function(balance,debt,price)
			line.Visible=price~=nil
			if not price then return end
			local paid=Rules.canPay(balance,debt,price)
			check(if paid then "Check" else nil,white)
			value.Text=fmt(balance).." / "..fmt(price)
			bar.Size=UDim2.fromScale(Layout.requirement(if type(balance)=="number" then balance else 0,price,paid),1)
			return paid
		end
	end
	local energyGoal=meter(14,"Power",cyan)
	local matterGoal=meter(250,"Matter",purple)
	energyGoal()
	matterGoal()
	local marker = Instance.new("Highlight")
	marker.DepthMode = Enum.HighlightDepthMode.Occluded
	marker.FillTransparency = 0.8
	marker.OutlineTransparency = 0.12
	marker.Enabled = false
	marker.Parent = lab

	local function resize()
		local size = screen.AbsoluteSize
		local scale = Layout.scale(size.X, size.Y)
		topScale.Scale = scale
		pace.Position = UDim2.new(1, -8, 0, Layout.paceY(size.X, scale, card.Visible))
		audioButton.Position = offset(8, pace.Position.Y.Offset)
		audioScale.Scale = scale
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()

	local current
	local guide = Onboarding.new()
	local trail = GroundGuide.new(lab)
	screen.Destroying:Connect(trail.destroy)
	lab.Destroying:Connect(function() screen:Destroy() end)
	local goal, notice
	local finishing = false
	local noticeId = 0
	local messageId = 0
	local function message(value, color)
		if card.Visible then return end
		messageId += 1
		local id = messageId
		badge.Visible = true
		status.Text = value
		status.TextColor3 = color
		task.delay(1.4, function()
			if id == messageId then
				badge.Visible = false
				status.TextColor3 = white
			end
		end)
	end

	local pulse = station(lab.Pulse, Enum.KeyCode.E, Enum.KeyCode.ButtonX, function()
		request("Pulse")
	end)
	local openPanel
	local upgrade = station(lab.Upgrade, Enum.KeyCode.Q, Enum.KeyCode.ButtonY, function()
		if current.level > 1 then
			if guide.hidden then openPanel(current, text == spanish) end
		elseif A.compare(current.energy, current.price) < 0 then
			if card.Visible then
				local prior = detail.Text
				local hint = text.need:format(fmt(A.sub(current.price, current.energy)))
				if prior == hint then return end
				detail.Text = hint
				task.delay(1.4, function()
					if detail.Text == hint then detail.Text = prior end
				end)
			else
				message(text.need:format(fmt(A.sub(current.price, current.energy))), muted)
			end
		else
			request("Upgrade")
		end
	end)
	pulse.MaxActivationDistance = reach
	upgrade.MaxActivationDistance = reach

	local colors = {
		ink = ink, panel = panel, white = white, cyan = cyan, purple = purple, muted = muted,
	}
	local renderPanel
	openPanel, renderPanel = UpgradePanel.create(screen, upgrade, request, box, label, colors)
	local showFactory,renderFactory=IndustryPanel(screen,request,box,label,colors)
	local function updateTitles(state)
		pulse.ActionText = text.pulse
		pulse.ObjectText = text.gain:format(fmt(state.pulse))
		titles(state)
		rate.Text = ("+%s/s"):format(fmt(state.rate))
		if state.level == 1 then
			upgrade.ActionText = text.upgrade
			upgrade.ObjectText = text.price:format(fmt(state.price), fmt(state.autoRate))
		else
			upgrade.ActionText = if text == spanish then "MEJORAS" else "UPGRADES"
			upgrade.ObjectText = if text == spanish then "Laboratorio" else "Laboratory"
		end
	end

	local craft
	local inspections={}
	local visited=false
	local confirmation,untilTime=nil,0
	local function industryGoal(s,es,lang,desk)
		local count,upgraded,ready=0,false,nil
		local check
		for _,key in I.order do
			local def=I.items[key]
			local rank=s.ranks[key]
			if rank then
				count+=1
				upgraded=upgraded or rank>0
				local model=lab:FindFirstChild(def.model)
				local dock=model and model:FindFirstChild("Inspect")
				if dock and not inspections[key] then
					local prompt
					prompt=station(dock,Enum.KeyCode.F,Enum.KeyCode.ButtonX,function()
						showFactory(current,text==spanish,prompt,key)
					end)
					prompt.MaxActivationDistance,prompt.Enabled=reach,true
					inspections[key]=prompt
				end
				local prompt=inspections[key]
				if prompt then
					prompt.ObjectText=def[lang][1].." · "..rank
					local debt=if def.resource=="matter" then s.matterDebit else s.debit
					local afford=Pricing.validLevel(key,rank+1) and Pricing.payable(s[def.resource],debt,Pricing.cost(key,rank,1))
					prompt.ActionText=if afford then (if es then "MEJORAR" else "UPGRADE") else (if es then "INSPECCIONAR" else "INSPECT")
				end
				if key~="Auxiliary" and dock and not check then
					local debt=if def.resource=="matter" then s.matterDebit else s.debit
					if Pricing.payable(s[def.resource],debt,def.base) then check=dock end
				end
			elseif Pricing.payable(s.energy,s.debit,def.energy) and Pricing.payable(s.matter,s.matterDebit,def.matter) then
				ready=ready or key
			end
		end
		local prefix=(count-1).."/3 · "
		if count==#I.order then
			detail.Text=if es then "Instalación completa · Mejora las máquinas en el taller" else "Plant complete · Upgrade machines at the workshop"
		elseif ready then
			detail.Text=prefix..(if es then "Taller · Puedes fabricar " else "Workshop · Build ")..I.items[ready][lang][1]
			return desk
		elseif check and not upgraded then
			detail.Text=prefix..(if es then "Inspecciona y mejora tu máquina" else "Inspect and upgrade your machine")
			return check
		else
			detail.Text=prefix..(if es then "Taller · Amplía la energía o refina la materia" else "Workshop · Expand energy or refine matter")
			if count==1 and not visited then return desk end
		end
		return nil
	end
	local nextGoal
	local syncSurvey,surveyEvent,surveyStep,hint=SurveyView(lab,request,function() nextGoal() end,progress)
	nextGoal=function()
		if not guide.hidden then return end
		local s, es = current, text == spanish
		local lang = if es then "es" else "en"
		local desk = lab:FindFirstChild("Craft")
		if not craft and desk then
			craft = station(desk, Enum.KeyCode.F, Enum.KeyCode.ButtonX, function()
				if current.level==3 then
					visited=true
					trail.set(nil,cyan,Vector3.zero)
					showFactory(current,text==spanish,craft)
				else openPanel(current,text==spanish,craft) end
			end)
			craft.MaxActivationDistance,craft.Enabled = reach,true
		end
		if craft then
			craft.ActionText = if es then "FABRICACIÓN" else "CRAFTING"
			craft.ObjectText = if s.level==3 then (if es then "Taller industrial" else "Industrial workshop") else recipe[lang][1]
		end
		local stage = Rules.stages[s.level]
		heading.Text = stage[lang]
		detail.Visible=true
		energyGoal()
		matterGoal()
		heading.TextColor3 = cyan
		local destination
		if s.level == target.order then
			destination=industryGoal(s,es,lang,desk)
			local instruction,targetSite,exploring=hint()
			if confirmation and os.clock()<untilTime and not s.discovered and targetSite then
				detail.Text=confirmation
				destination=targetSite
			elseif instruction then
				detail.Text=instruction
				destination=targetSite
			elseif confirmation and os.clock()<untilTime then
				detail.Text=confirmation
				destination=nil
			elseif exploring then
				destination=nil
			elseif not s.portable and not visited then
				detail.Text=if es then "Taller · Extractor portátil o máquinas" else "Workshop · Portable extractor or machines"
				destination=desk
			end
		elseif not s.installed then
			local ready=matterGoal(s.matter,s.matterDebit,recipe.cost.matter)
			destination=if ready then desk else lab.Pulse
			heading.Text=stage[lang].."  ·  "..recipe[lang][1]
			detail.Size=offset(210,26)
			detail.Text=if ready then (if es then "Fabricar en el taller" else "Build at workshop") else (if es then "Pulso o mejoras" else "Pulse or upgrade")
		else
			local e=energyGoal(s.energy,s.debit,target.cost.energy)
			local m=matterGoal(s.matter,s.matterDebit,target.cost.matter)
			destination=if e and m then lab.Upgrade else lab.Pulse
			heading.Text=stage[lang].."  →  "..(if e and m then (if es then "Evolucionar" else "Evolve") else target[lang])
			detail.Visible=false
		end
		if s.level==target.order then detail.Size=offset(452,26) end
		local stationKind=if destination==lab.Pulse then "Power" elseif destination==lab.Upgrade then "Portal" elseif destination==desk then "Build" else "Upgrade"
		point(if destination and destination.Name~="Center" then destination else nil,stationKind,if destination==lab.Pulse then cyan else purple)
		trail.set(destination,if destination==lab.Pulse then cyan else purple,Vector3.new(0,0,3.8))
		progress.Visible=false
		if not card.Visible then card.Visible=true resize() end
	end

	local function hideGuide()
		Onboarding.finish(guide)
		upgrade.Enabled = guide.hidden
		nextGoal()
		marker.Enabled = false
		marker.Adornee = nil
		resize()
	end

	local function draw()
		if not goal or guide.hidden then return end
		local key = notice or goal.key
		local copy = text[if key == "upgrade" then "upgradeGoal" else key]
		local title, description = copy[1], copy[2]
		if key == "upgrade" then title = title:format(fmt(current.price))
		elseif key == "evolved" then description = description:format(fmt(current.pulse), fmt(current.rate))
		elseif key == "automatic" then
			title = title:format(fmt(current.rate))
			description = description:format(fmt(current.pulse))
		end
		local color = if key == "found" or key == "upgrade" or key == "evolved" then purple else cyan
		local showProgress = not notice and goal.required ~= nil
		if showProgress then
			title ..= ("   %s/%s"):format(fmt(goal.current), fmt(goal.required))
			TweenService:Create(progress, TweenInfo.new(0.18), {
				Size = offset(452 * math.clamp(goal.current / goal.required, 0, 1), 5),
			}):Play()
		end
		progress.Visible = showProgress
		heading.Text, heading.TextColor3 = title, color
		detail.Text = description
		marker.FillColor, marker.OutlineColor = color, color
		marker.Adornee = if goal.station then lab:FindFirstChild(goal.station) else nil
		point(if key=="done" or key=="found" then nil else marker.Adornee,
			if goal.station=="Upgrade" then "Portal" elseif goal.station=="AutoCore" then "Output" else "Power",color)
		marker.Enabled = marker.Adornee ~= nil and key ~= "done" and key ~= "found"
		badge.Visible = false
		local destination = if key ~= "done" and goal.station ~= "AutoCore" then marker.Adornee else nil
		trail.set(destination, if goal.station == "Upgrade" then purple else cyan, Vector3.new(0, 0, 3.8))
		if not card.Visible then
			card.Visible = true
			resize()
		end
	end

	local function temporary(key, duration, after)
		noticeId += 1
		local id = noticeId
		notice = key
		task.delay(duration, function()
			if guide.hidden or id ~= noticeId then return end
			notice = nil
			if after then after() end
			draw()
		end)
	end

	local function updateGuide(state, action)
		if guide.hidden then return end
		goal = Onboarding.update(guide, Pricing.progress(state), action)
		if not goal then return end
		if goal.evolved then
			temporary("evolved", 2.6)
		elseif goal.discovery then
			temporary("found", 2.8)
			task.defer(function()
				local effects = workspace:FindFirstChild("LabEffects")
				local crystal = effects and effects:FindFirstChild("Matter")
				if not crystal or guide.hidden then return end
				local glow = marker:Clone()
				glow.Adornee, glow.Enabled, glow.Parent = crystal, true, crystal
				task.delay(0.85, function() glow:Destroy() end)
			end)
		elseif goal.key == "upgrade" and notice == "found" then
			noticeId += 1
			notice = nil
		end
		if goal.completed and not finishing then
			finishing = true
			task.delay(4.5, function()
				if guide.hidden then return end
				temporary("done", 2.4, hideGuide)
				draw()
			end)
		end
		draw()
	end

	-- Coalesce frequent rewards without replaying purchase effects.
	local lift=label(top,"PulseGain","",120,10,50,20,cyan,17,right)
	lift.AnchorPoint=Vector2.new(0,0)
	local liftTween
	local function gain(amount)
		if liftTween then liftTween:Cancel() end
		lift.Text="+"..fmt(amount)
		lift.TextColor3=white
		lift.Position=offset(120,15)
		lift.TextTransparency=0
		liftTween=TweenService:Create(lift,TweenInfo.new(0.55),{Position=offset(120,2),TextTransparency=1})
		liftTween:Play()
	end
	local queuedMatter = 0
	local waiting = false
	local rewardId = 0
	local function notifyMatter(delta)
		if not guide.hidden then return end
		queuedMatter = A.add(queuedMatter, delta)
		if waiting then return end
		waiting = true
		task.delay(0.35, function()
			waiting = false
			rewardId += 1
			local id = rewardId
			matterTitle.Text = text.matter.."   +"..fmt(queuedMatter)
			task.delay(0.9,function()
				if rewardId==id then matterTitle.Text=text.matter end
			end)
			queuedMatter = 0
		end)
	end

	local function render(state, action, id, extra, reward)
		local previous = current
		current = state
		if action == "Sync" and state.installed and not previous then guide.hidden=true end
		if not previous or previous.level ~= state.level then
			upgrade.Enabled = state.level == 1 or guide.hidden
			pulse.Enabled = true
			badge.Visible = false
		end
		updateTitles(state)
		renderPanel(state, text == spanish, action, previous)
		renderFactory(state,text==spanish,action,id)
		if action=="Install" then
			local lang=if text==spanish then "es" else "en"
			confirmation=I.items[id][lang][1]..(if lang=="es" then " · Instalación en base " else " · Installed at dock ")..state.slots[id].."  ·  "..(if id=="Refinery" then "×"..fmt(I.factor(state.ranks,id)/10).." "..text.matter else "+"..fmt(state.rate).."/s")
			untilTime=os.clock()+2.5
		elseif action=="Evolve" then
			confirmation=(if text==spanish then "Marco activo · " else "Frame online · ")..target.diameter.." studs  ·  +"..fmt(state.rate).."/s"
			untilTime=os.clock()+2.5
		end
		syncSurvey(state,if text==spanish then 'es' else 'en',if action=='Sync' then extra else nil)
		if action=='Harvest' then surveyEvent(action,id,extra,reward) end
		updateGuide(state, action)
		nextGoal()
		energy.Text = fmt(state.energy)
		if action=="Pulse" and previous and A.compare(state.energy,previous.energy)>0 then gain(A.sub(state.energy,previous.energy)) end
		if previous and A.compare(state.energy, previous.energy) > 0 then
			energy.TextColor3 = cyan
			TweenService:Create(energy, TweenInfo.new(0.32), {TextColor3 = white}):Play()
		end
		matter.Text = fmt(state.matter)
		charge.Text = ("%s / %s"):format(fmt(state.charge), fmt(state.threshold))
		fill.Size = UDim2.fromScale(state.charge / state.threshold, 1)
		if action=="Harvest" and reward>0 then
			matter.TextColor3=purple
			TweenService:Create(matter,TweenInfo.new(0.5),{TextColor3=white}):Play()
		elseif previous and (state.awarded~=0 or state.direct~=0) then
			matter.TextColor3 = purple
			TweenService:Create(matter, TweenInfo.new(0.65), {TextColor3 = white}):Play()
			notifyMatter(A.add(state.awarded,state.direct))
		elseif action == "Upgrade" then
			message(text.auto, cyan)
		end
	end

	Players.LocalPlayer:GetPropertyChangedSignal("LocaleId"):Connect(function()
		text = language()
		screen:SetAttribute("Language", Players.LocalPlayer.LocaleId)
		energyTitle.Text, matterTitle.Text = text.energy, text.matter
		badge.Visible = false
		if current then
			updateTitles(current)
			titles(current,true)
			renderPanel(current, text == spanish)
			renderFactory(current,text==spanish)
			syncSurvey(current,if text==spanish then "es" else "en")
			nextGoal()
			draw()
		end
	end)
	return render,surveyEvent,surveyStep
end

return Hud
