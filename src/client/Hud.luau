local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local Layout = require(script.Parent:WaitForChild("Layout"))

local english = {
	energy = "ENERGY", matter = "DIMENSIONAL MATTER", pulse = "PULSE", upgrade = "EXPAND",
	walk = "WALK", run = "RUN", guide = "Approach the cyan console", auto = "LV. 2   •   AUTO ONLINE", price = "%d energy  ·  Auto +%d/s",
	gain = "+%d energy", need = "Need %d more energy", extracted = "+%d MATTER", loading = "Connecting…",
}
local spanish = {
	energy = "ENERGÍA", matter = "MATERIA DIMENSIONAL", pulse = "PULSO", upgrade = "AMPLIAR",
	walk = "ANDAR", run = "CORRER", guide = "Acércate a la consola azul", auto = "NV. 2   •   AUTO ACTIVO", price = "%d energía  ·  Auto +%d/s",
	gain = "+%d energía", need = "Faltan %d de energía", extracted = "+%d MATERIA", loading = "Conectando…",
}
local text = if string.sub(LocalizationService.RobloxLocaleId, 1, 2) == "es" then spanish else english

local ink = Color3.fromRGB(9, 15, 33)
local panel = Color3.fromRGB(22, 32, 57)
local muted = Color3.fromRGB(180, 199, 222)
local white = Color3.fromRGB(244, 249, 255)
local cyan = Color3.fromRGB(82, 231, 251)
local purple = Color3.fromRGB(211, 166, 255)
local offset = UDim2.fromOffset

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
	local left, right = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	box(top, "Divider", 219, 14, 2, 54, panel)
	label(top, "Title", text.energy, 20, 10, 175, 20, cyan, 15, left)
	local energy = label(top, "Energy", "0", 20, 30, 115, 44, white, 36, left)
	local rate = label(top, "Rate", "", 134, 39, 67, 25, cyan, 19, right)
	label(top, "Title", text.matter, 241, 10, 222, 20, purple, 15, left)
	local matter = label(top, "Matter", "0", 241, 30, 94, 44, white, 36, left)
	local charge = label(top, "Charge", "", 337, 30, 121, 24, muted, 16, right)
	local track = box(top, "Track", 338, 58, 120, 7, panel, 4)
	local fill = box(track, "Fill", 0, 0, 0, 7, purple, 4)

	local badge = box(top, "Status", 75, 88, 330, 36, ink, 12)
	local status = label(badge, "Message", text.loading, 6, 2, 318, 32, white, 18)

	local function resize()
		local size = screen.AbsoluteSize
		local scale = Layout.scale(size.X, size.Y)
		topScale.Scale = scale
		pace.Position = UDim2.new(1, -8, 0, Layout.paceY(size.X, scale))
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()

	local current
	local messageId = 0
	local function message(value, color)
		messageId += 1
		local id = messageId
		badge.Visible = true
		status.Text = value
		status.TextColor3 = color
		task.delay(if value == text.guide then 5 else 1.4, function()
			if id == messageId then
				badge.Visible = false
				status.TextColor3 = white
			end
		end)
	end

	local pulse = station(lab.Pulse, Enum.KeyCode.E, Enum.KeyCode.ButtonX, function()
		request("Pulse")
	end)
	local upgrade = station(lab.Upgrade, Enum.KeyCode.Q, Enum.KeyCode.ButtonY, function()
		if current.energy < current.price then
			message(text.need:format(current.price - current.energy), muted)
		else
			request("Upgrade")
		end
	end)
	pulse.MaxActivationDistance = reach
	upgrade.MaxActivationDistance = reach

	local function render(state, action)
		local previous = current
		current = state
		if not previous or previous.level ~= state.level then
			pulse.ActionText = text.pulse
			pulse.ObjectText = text.gain:format(state.pulse)
			upgrade.ActionText = text.upgrade
			upgrade.ObjectText = text.price:format(state.price, state.autoRate)
			upgrade.Enabled = state.level == 1
			pulse.Enabled = true
			rate.Text = ("+%d/s"):format(state.rate)
			if not previous then
				message(text.guide, cyan)
			end
		end
		energy.Text = tostring(state.energy)
		matter.Text = tostring(state.matter)
		charge.Text = ("%d / %d"):format(state.charge, state.threshold)
		fill.Size = UDim2.fromScale(state.charge / state.threshold, 1)
		if previous and state.matter > previous.matter then
			message(text.extracted:format(state.matter - previous.matter), purple)
		elseif action == "Upgrade" then
			message(text.auto, cyan)
		end
	end

	return render
end

return Hud
