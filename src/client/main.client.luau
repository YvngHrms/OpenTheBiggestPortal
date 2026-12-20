local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Audio = require(script.Parent:WaitForChild("Audio"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Lab = require(script.Parent:WaitForChild("Lab"))
local Layout = require(script.Parent:WaitForChild("Layout"))
local Portal = require(script.Parent:WaitForChild("Portal"))

local remote = ReplicatedStorage:WaitForChild("PortalEvent")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local lab, showCharge = Lab.build()
local updatePortal, animate = Portal.create(lab)
local activate, render = Hud.create(playerGui, function(action)
	remote:FireServer(action)
end)

local focus
local lastCamera, lastSize
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
	lastSize = nil
end)
RunService:BindToRenderStep("PortalView", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local camera = workspace.CurrentCamera
	if camera then
		local size = camera.ViewportSize
		if camera ~= lastCamera or size ~= lastSize or camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
			local fov, y = Layout.camera(size.X, size.Y, GuiService:GetGuiInset().Y)
			focus = Vector3.new(0, y, 0)
			camera.FieldOfView = fov
			camera.CFrame = CFrame.lookAt(focus + Vector3.new(0, 5, math.sqrt(600)), focus)
			lastCamera, lastSize = camera, size
		end
		camera.Focus = CFrame.new(focus)
	end
	animate(dt)
end)

local inputs = Instance.new("InputContext")
inputs.Name = "PortalInputs"
inputs.Parent = ReplicatedStorage
local function bind(name, keyboard, gamepad)
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	action.Parent = inputs
	for _, key in { keyboard, gamepad } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Pressed:Connect(function()
		activate(name)
	end)
end
bind("Pulse", Enum.KeyCode.E, Enum.KeyCode.ButtonX)
bind("Upgrade", Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
inputs.Enabled = true

local previous
remote.OnClientEvent:Connect(function(state, action)
	local extracted = previous ~= nil and state.matter > previous.matter
	previous = state
	render(state, action)
	showCharge(state.charge / state.threshold)
	updatePortal(state.level, extracted, action == "Pulse")
	if extracted then
		Audio.play("Extract")
	elseif action == "Pulse" or action == "Upgrade" then
		Audio.play(action)
	end
end)

-- Retry only during startup if the server is still waiting for player presence.
repeat
	remote:FireServer("Sync")
	task.wait(1.5)
until previous
