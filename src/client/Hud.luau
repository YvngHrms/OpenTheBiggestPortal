local LocalizationService = game:GetService("LocalizationService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Layout = require(script.Parent:WaitForChild("Layout"))

local english = {
	energy = "ENERGY", matter = "DIMENSIONAL MATTER", pulse = "PULSE", upgrade = "EXPAND",
	level = "PORTAL  •  LV. %d", auto = "AUTO ONLINE", price = "%d energy  ·  Auto +%d/s",
	gain = "+%d energy", need = "Need %d more energy", extracted = "+%d MATTER", loading = "Connecting…",
}
local spanish = {
	energy = "ENERGÍA", matter = "MATERIA DIMENSIONAL", pulse = "PULSO", upgrade = "AMPLIAR",
	level = "PORTAL  •  NV. %d", auto = "AUTO ACTIVO", price = "%d energía  ·  Auto +%d/s",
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

local function panelAt(screen, name, height, bottom)
	local group = box(screen, name, 0, 0, 480, height, ink, 18)
	local edge = if bottom then 1 else 0
	group.AnchorPoint = Vector2.new(0.5, edge)
	group.Position = UDim2.new(0.5, 0, edge, if bottom then -10 else 10)
	local scaling = Instance.new("UIScale")
	scaling.Parent = group
	return group, scaling
end

local function hint(key, gamepad)
	local input = UserInputService.PreferredInput
	if input == Enum.PreferredInput.Touch then
		return ""
	end
	local code = if input == Enum.PreferredInput.Gamepad then gamepad else key
	local name = UserInputService:GetStringForKeyCode(code):gsub("^Button", "")
	return "  [" .. name .. "]"
end

function Hud.create(playerGui, request)
	local screen = Instance.new("ScreenGui")
	screen.Name = "PortalHUD"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.AutoLocalize = false
	screen.Parent = playerGui

	local top, topScale = panelAt(screen, "Resources", 82, false)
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

	local bottom, bottomScale = panelAt(screen, "Controls", 96, true)
	local badge = box(bottom, "Status", 111, -40, 258, 32, ink, 12)
	local status = label(badge, "Message", text.loading, 6, 2, 246, 28, white, 16)
	local pulse = box(bottom, "Pulse", 8, 8, 226, 80, cyan, 13, true)
	local pulseTitle = label(pulse, "Title", "", 6, 10, 214, 33, ink, 24)
	local gain = label(pulse, "Gain", "", 6, 45, 214, 24, ink, 18)
	local upgrade = box(bottom, "Upgrade", 242, 8, 230, 80, panel, 13, true)
	local buyTitle = label(upgrade, "Title", "", 6, 10, 218, 33, purple, 24)
	local price = label(upgrade, "Price", "", 6, 45, 218, 24, white, 17)

	local function resize()
		local size = screen.AbsoluteSize
		local scale = Layout.scale(size.X, size.Y)
		topScale.Scale = scale
		bottomScale.Scale = scale
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()

	local current
	local messageId = 0
	local function message(value, color)
		messageId += 1
		local id = messageId
		status.Text = value
		status.TextColor3 = color
		task.delay(1.15, function()
			if id == messageId then
				status.Text = text.level:format(current.level)
				status.TextColor3 = white
			end
		end)
	end

	local function titles()
		pulseTitle.Text = text.pulse .. hint(Enum.KeyCode.E, Enum.KeyCode.ButtonX)
		buyTitle.Text = if current and current.level == 2 then text.auto
			else text.upgrade .. hint(Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(titles)
	titles()

	local function activate(action)
		if not current then
			return
		end
		if action == "Upgrade" then
			if current.level == 2 then
				return
			elseif current.energy < current.price then
				message(text.need:format(current.price - current.energy), muted)
				return
			end
		end
		request(action)
	end
	pulse.Activated:Connect(function() activate("Pulse") end)
	upgrade.Activated:Connect(function() activate("Upgrade") end)

	local function render(state, action)
		local previous = current
		current = state
		if not previous or previous.level ~= state.level then
			titles()
			status.Text = text.level:format(state.level)
			gain.Text = text.gain:format(state.pulse)
			rate.Text = ("+%d/s"):format(state.rate)
			price.Text = if state.level == 2 then ("+%d/s"):format(state.rate)
				else text.price:format(state.price, state.autoRate)
			upgrade.Selectable = state.level == 1
			upgrade.AutoButtonColor = state.level == 1
		end
		local canBuy = state.level == 1 and state.energy >= state.price
		upgrade.BackgroundColor3 = if canBuy then purple else panel
		buyTitle.TextColor3 = if canBuy then ink else purple
		price.TextColor3 = if canBuy then ink else white
		energy.Text = tostring(state.energy)
		matter.Text = tostring(state.matter)
		charge.Text = ("%d / %d"):format(state.charge, state.threshold)
		fill.Size = UDim2.fromScale(state.charge / state.threshold, 1)
		if previous and state.matter > previous.matter then
			message(text.extracted:format(state.matter - previous.matter), purple)
		elseif action == "Upgrade" then
			message(text.auto, cyan)
		end
		if action == "Pulse" then
			pulse.BackgroundColor3 = white
			TweenService:Create(pulse, TweenInfo.new(0.2), { BackgroundColor3 = cyan }):Play()
		end
	end

	return activate, render
end

return Hud
