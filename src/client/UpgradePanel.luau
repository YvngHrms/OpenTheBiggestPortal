local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local english = {
	title = "Lab upgrades", unit = "energy", buy = "Buy", poor = "Need energy",
	max = "Max level", locked = "Locked", level = "Lv.", bought = "Upgraded",
	Power = {"Energy Power", "Energy per pulse"},
	Output = {"Generator Output", "Energy per second"},
}
local spanish = {
	title = "Mejoras del laboratorio", unit = "energía", buy = "Comprar", poor = "Falta energía",
	max = "Nivel máximo", locked = "Bloqueado", level = "Nv.", bought = "Mejora aplicada",
	Power = {"Potencia energética", "Energía por pulso"},
	Output = {"Producción del generador", "Energía por segundo"},
}

local Panel = {}

function Panel.create(screen, prompt, request, box, label, colors)
	local root = box(screen, "Upgrades", 0, 0, 500, 300, colors.ink, 18)
	root.Visible = false
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.54)
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local function fit()
		local size = screen.AbsoluteSize
		scale.Scale = math.min(1, (size.X-16)/500, (size.Y-16)/324)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	local left = Enum.TextXAlignment.Left
	local title = label(root, "Title", "", 16, 8, 262, 48, colors.white, 21, left)
	local balance = label(root, "Balance", "", 282, 8, 146, 48, colors.cyan, 18)
	local close = box(root, "Close", 434, 4, 60, 56, colors.panel, 12, true)
	label(close, "Cross", "×", 0, 0, 60, 56, colors.white, 30)
	local rows = {}
	local connection
	local function hide()
		if not root.Visible then return end
		root.Visible = false
		connection:Disconnect()
		prompt.Enabled = true
		local focus = GuiService.SelectedObject
		if focus and focus:IsDescendantOf(root) then GuiService.SelectedObject = nil end
	end
	close.Activated:Connect(hide)
	for index, id in {"Power", "Output"} do
		local tint = if id == "Power" then colors.cyan else colors.purple
		local row = box(root, id, 10, 64+(index-1)*116, 480, 108, colors.panel, 12)
		local name = label(row, "Name", "", 12, 8, 292, 27, colors.white, 20, left)
		local info = label(row, "Effect", "", 12, 37, 292, 24, colors.muted, 17, left)
		local value = label(row, "Value", "", 12, 65, 292, 32, tint, 22, left)
		local button = box(row, "Buy", 308, 10, 162, 88, colors.ink, 12, true)
		local caption = label(button, "State", "", 4, 9, 154, 34, colors.white, 19)
		local price = label(button, "Price", "", 4, 46, 154, 30, tint, 17)
		local enabled = false
		button.Activated:Connect(function()
			if root.Visible and enabled then request(id) end
		end)
		rows[id] = function(state, copy, confirmed)
			local item = state.offers[id]
			enabled = item.unlocked and item.cost ~= nil and state.energy >= item.cost
			name.Text = (if id == "Power" then "↯  " else "⚙  ") .. copy[id][1]
			info.Text = copy[id][2]
			value.Text = ("%s %d/%d    %d"):format(copy.level, item.level, item.limit, item.value)
				.. (if item.nextValue then " → " .. item.nextValue else "")
			caption.Text = if not item.unlocked then copy.locked elseif not item.cost then copy.max
				elseif enabled then copy.buy else copy.poor
			price.Text = if item.cost then item.cost .. " " .. copy.unit else "—"
			button.AutoButtonColor = enabled
			caption.TextColor3 = if enabled then colors.ink else colors.white
			price.TextColor3 = if enabled then colors.ink else tint
			button.BackgroundColor3 = if enabled then tint else colors.ink
			if confirmed then
				title.Text = "✓ " .. copy.bought
				button.BackgroundTransparency = 0.55
				TweenService:Create(button, TweenInfo.new(0.28), {BackgroundTransparency = 0}):Play()
			end
		end
	end

	local function render(state, es, action)
		if not root.Visible then return end
		local copy = if es then spanish else english
		title.Text = copy.title
		balance.Text = state.energy .. " " .. copy.unit
		for id, update in rows do update(state, copy, action == id) end
	end
	local function show(state, es)
		if root.Visible then return end
		root.Visible = true
		prompt.Enabled = false
		render(state, es)
		if Input.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = root.Power.Buy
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
