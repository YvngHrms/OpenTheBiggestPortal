local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local rules = game:GetService("ReplicatedStorage"):WaitForChild("PortalRules")
local A = require(rules:WaitForChild("Amount"))
local Pricing = require(rules:WaitForChild("Pricing"))
local I = require(rules:WaitForChild("Industry"))
local Rules = require(rules:WaitForChild("Progression"))
local recipe, target = Rules.extractor, Rules.stages[3]
local Layout = require(script.Parent:WaitForChild("Layout"))

local english = {
	title = "Lab upgrades", unit = "energy", buy = "Buy", poor = "Need energy",
	max = "Limit", locked = "Locked", level = "Lv.", single = "+1 level · %s", bought = "+%s levels · %s",
}
local spanish = {
	title = "Mejoras del laboratorio", unit = "energía", buy = "Comprar", poor = "Falta energía",
	max = "Límite", locked = "Bloqueado", level = "Nv.", single = "+1 nivel · %s", bought = "+%s niveles · %s",
}

local Panel = {}

local Signs=require(script.Parent:WaitForChild("Signs"))

function Panel.create(screen, upgradePrompt, request, box, label, colors)
	local root = box(screen, "Upgrades", 0, 0, 500, 376, colors.ink, 18)
	root.Visible = false
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local prompt, crafting = upgradePrompt, false
	local list = box(root,"List",0,0,500,376,colors.ink,0)
	list.BackgroundTransparency = 1
	local function fit()
		local size = screen.AbsoluteSize
		local height = root.Size.Y.Offset
		scale.Scale = math.min(Layout.panelScale(size.X, math.max(392,size.Y)), math.max(0,(size.Y-16)/height))
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	local left = Enum.TextXAlignment.Left
	local title = label(root, "Title", "", 16, 8, 262, 48, colors.white, 21, left)
	local balance = label(root, "Balance", "", 282, 8, 146, 48, colors.cyan, 18)
	local close = box(root, "Close", 434, 4, 60, 56, colors.panel, 12, true)
	label(close, "Cross", "×", 0, 0, 60, 56, colors.white, 30)
	local rows, selectors = {}, {}
	local mode = "1"
	local current, spanishActive
	local render
	for i, key in Pricing.modes do
		local tab = box(list, "Mode"..key, 10+(i-1)*122, 64, 114, 68, colors.panel, 11, true)
		label(tab, "Caption", if key == "MAX" then key else "×"..key, 4, 4, 106, 60, colors.white, 21)
		selectors[i] = tab
		tab.Activated:Connect(function()
			if root.Visible and mode ~= key then
				mode = key
				render(current, spanishActive)
			end
		end)
		if i > 1 then
			tab.NextSelectionLeft = selectors[i-1]
			selectors[i-1].NextSelectionRight = tab
		end
	end
	local recipeCard = box(root,"Blueprint",10,66,480,134,colors.panel,12)
	Signs.icon(recipeCard,14,9,29)("Build",colors.cyan)
	Signs.icon(recipeCard,14,92,24)("Matter",colors.purple)
	local desc = label(recipeCard,"Description","",54,6,410,34,colors.white,19,left)
	local requires = label(recipeCard,"Requirement","",12,46,456,32,colors.muted,17,left)
	local yields = label(recipeCard,"Yield","",54,86,410,36,colors.purple,20,left)
	local unique = box(root,"Unique",10,376,480,80,colors.panel,12,true)
	local actionIcon=Signs.icon(unique,12,10,24)
	local intent = label(unique,"Action","",42,5,424,34,colors.white,20)
	local coinE=Signs.icon(unique,18,46,22)
	local coinM=Signs.icon(unique,250,46,22)
	local energyCost=label(unique,"Energy","",44,41,188,31,colors.white,17)
	local cost = label(unique,"Cost","",276,41,194,31,colors.white,17)
	local available = false
	unique.Activated:Connect(function()
		if not root.Visible or not available then return end
		if crafting then request("Craft",recipe.id) else request("Evolve",target.id) end
	end)
	local confirmation = 0
	local confirming = false
	local buys = {}
	local connection
	local function hide()
		if not root.Visible then return end
		root.Visible = false
		confirming = false
		confirmation += 1
		connection:Disconnect()
		prompt.Enabled = true
		local focus = GuiService.SelectedObject
		if focus and focus:IsDescendantOf(root) then GuiService.SelectedObject = nil end
	end
	close.Activated:Connect(hide)
	for id, item in Pricing.items do
		local manual = item.category == "manual"
		local tint = if manual then colors.cyan else colors.purple
		local row = box(list, id, 10, 140+(item.order-1)*116, 480, 108, colors.panel, 12)
		Signs.icon(row,10,8,23)(if manual then "Power" else "Output",tint)
		local name = label(row, "Name", "", 40, 6, 254, 28, colors.white, 19, left)
		local info = label(row, "Effect", "", 12, 38, 282, 27, colors.muted, 17, left)
		local value = label(row, "Value", "", 12, 68, 282, 31, tint, 20, left)
		local button = box(row, "Buy", 302, 8, 170, 92, colors.ink, 12, true)
		buys[item.order] = button
		local caption = label(button, "State", "", 4, 8, 162, 34, colors.white, 18)
		local coin=Signs.icon(button,10,53,20)
		local price = label(button, "Price", "", 32, 46, 130, 34, tint, 17)
		local enabled = false
		local quote, lastMode, lastLevel, lastStage, lastBalance, lastDebit
		button.Activated:Connect(function()
			if root.Visible and not crafting and enabled then request(id, mode) end
		end)
		rows[id] = function(state, copy, count)
			local names = if spanishActive then item.es else item.en
			local level = state.levels[id]
			local amount = if manual then state.pulse else state.rate
			-- Fixed batches keep the same price when only the balance changes.
			if mode ~= lastMode or level ~= lastLevel or state.level ~= lastStage
				or (mode == "MAX" and (not A.equal(state.energy, lastBalance) or not A.equal(state.debit, lastDebit))) then
				quote = Pricing.quote(id, level, state.level, mode, state.energy, state.debit)
				lastMode, lastLevel, lastStage = mode, level, state.level
				lastBalance, lastDebit = state.energy, state.debit
			end
			enabled = quote.count > 0 and Pricing.payable(state.energy, state.debit, quote.cost)
			name.Text = names[1]
			info.Text = names[2] .. "  " .. A.format(amount, true) .. " → " .. A.format(A.add(amount, quote.bonus*I.factor(state.ranks,"Stabilizer")/20), true)
			value.Text = copy.level .. " " .. A.format(level, true) .. " → " .. A.format(quote.level, true)
			caption.Text = if not quote.unlocked then copy.locked elseif quote.limited then copy.max
				elseif enabled then copy.buy .. " +" .. A.format(quote.count, true) else copy.poor
			price.Text = if quote.count > 0 then A.format(quote.cost) .. " " .. copy.unit
				elseif mode == "MAX" then "+0  ·  0 " .. copy.unit else "—"
			coin("Power",if enabled then colors.ink else colors.cyan)
			button.AutoButtonColor = enabled
			caption.TextColor3 = if enabled then colors.ink else colors.white
			price.TextColor3 = if enabled then colors.ink else tint
			button.BackgroundColor3 = if enabled then tint else colors.ink
			if count > 0 then
				confirmation += 1
				local stamp = confirmation
				confirming = true
				title.Text = if count == 1 then copy.single:format(names[1])
					else copy.bought:format(A.format(count, true), names[1])
				button.BackgroundTransparency = 0.55
				TweenService:Create(button, TweenInfo.new(0.28), {BackgroundTransparency = 0}):Play()
				task.delay(1.35, function()
					if confirmation == stamp then
						confirming = false
						title.Text = if spanishActive then spanish.title else english.title
					end
				end)
			end
		end
	end

	for _, tab in selectors do
		tab.NextSelectionUp = close
		tab.NextSelectionDown = buys[1]
	end
	close.NextSelectionDown = selectors[4]
	buys[1].NextSelectionDown = buys[2]
	buys[2].NextSelectionUp = buys[1]
	buys[2].NextSelectionDown = close

	render = function(state, es, action, previous)
		if not root.Visible then return end
		local copy = if es then spanish else english
		if not confirming or es ~= spanishActive then title.Text = copy.title end
		current, spanishActive = state, es
		if action=="Craft" or action=="Evolve" then hide() return end
		local lang = if es then "es" else "en"
		local mat = if es then "materia" else "matter"
		local price = if crafting then recipe.cost else target.cost
		local unlocked = if crafting then state.level>=recipe.requires else state.installed
		local owned = if crafting then state.installed else state.level>=target.order
		available = unlocked and not owned and Rules.canPay(state.matter,state.matterDebit,price.matter)
			and Rules.canPay(state.energy,state.debit,price.energy or 0)
		list.Visible, recipeCard.Visible = not crafting, crafting
		unique.Visible = crafting or not owned
		root.Size = UDim2.fromOffset(500,if crafting then 300 elseif owned then 376 else 466)
		unique.Position = UDim2.fromOffset(10,if crafting then 210 else 376)
		fit()
		buys[2].NextSelectionDown = if owned then close else unique
		unique.NextSelectionUp = if crafting then close else buys[2]
		unique.NextSelectionDown = close
		close.NextSelectionDown = if crafting then unique else selectors[4]
		actionIcon(if owned then "Check" elseif not unlocked then "Lock" elseif crafting then "Build" else "Portal",if available then colors.ink else colors.white)
		unique.AutoButtonColor = available
		unique.BackgroundColor3 = if available then colors.purple else colors.panel
		intent.TextColor3 = if available then colors.ink else colors.white
		cost.TextColor3 = if available then colors.ink else colors.muted
		energyCost.TextColor3=cost.TextColor3
		energyCost.Visible=not crafting
		coinE(if not crafting then "Power" else nil,if available then colors.ink else colors.cyan)
		coinM(if not crafting then "Matter" else nil,if available then colors.ink else colors.purple)
		cost.Position=UDim2.fromOffset(if crafting then 8 else 276,41)
		cost.Size=UDim2.fromOffset(if crafting then 464 else 194,31)
		local amounts = A.format(state.matter) .. "/" .. A.format(price.matter) .. " " .. mat
		if crafting then
			title.Text = recipe[lang][1]
			balance.Text = A.format(state.matter) .. " " .. mat
			desc.Text = recipe[lang][2]
			requires.Text = (if es then "Requiere " else "Requires ") .. Rules.stages[recipe.requires][lang]
			yields.Text = "+" .. A.format(recipe.output[math.max(state.level,recipe.requires)]) .. " " .. mat .. " / " .. recipe.interval .. " s"
			intent.Text = if owned then (if es then "Instalado" else "Installed") elseif not unlocked then copy.locked
				elseif available then (if es then "Fabricar" else "Craft") else (if es then "Falta materia" else "Need matter")
			cost.Text = if owned then recipe[lang][1] else amounts
			return
		end
		intent.Text = if not unlocked then (if es then "Requiere " else "Requires ") .. recipe[lang][1]
			else (if available then (if es then "Evolucionar · " else "Evolve · ") else (if es then "Reúne recursos · " else "Gather resources · ")) .. target[lang]
		energyCost.Text=A.format(state.energy).."/"..A.format(price.energy).." "..copy.unit
		cost.Text=amounts
		balance.Text = A.format(state.energy) .. " " .. copy.unit
		for i, key in Pricing.modes do
			local tab = selectors[i]
			tab.BackgroundColor3 = if key == mode then colors.cyan else colors.panel
			tab.Caption.TextColor3 = if key == mode then colors.ink else colors.white
			if key == mode then buys[1].NextSelectionUp = tab end
		end
		for id, update in rows do
			local count = if action == id and previous then state.levels[id] - previous.levels[id] else 0
			update(state, copy, count)
		end
	end
	local function show(state, es, craftPrompt)
		if root.Visible then return end
		prompt, crafting = craftPrompt or upgradePrompt, craftPrompt ~= nil
		root.Visible = true
		prompt.Enabled = false
		render(state, es)
		if Input.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = if crafting then unique else buys[1].NextSelectionUp
		end
		connection = RunService.Heartbeat:Connect(function()
			local character = Players.LocalPlayer.Character
			local part = character and character:FindFirstChild("HumanoidRootPart")
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			if not part or not hum or hum.Health <= 0 or not prompt.Parent
				or (part.Position - prompt.Parent.Position).Magnitude > prompt.MaxActivationDistance then
				hide()
			end
		end)
	end
	screen.Destroying:Connect(hide)
	return show, render
end

return Panel
