local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Audio = require(script.Parent:WaitForChild("Audio"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Lab = require(ReplicatedStorage:WaitForChild("PortalShared"):WaitForChild("Lab"))
local Portal = require(script.Parent:WaitForChild("Portal"))

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("PortalEvent")
local lab = workspace:WaitForChild("Lab_" .. player.UserId)
-- The model can replicate one frame ahead of its children.
for _, name in {"Seal", "Meter", "Pulse", "Upgrade", "AutoCore", "AutoLens", "PulseLens", "Receiver", "UpgradeCore"} do
	lab:WaitForChild(name)
end
local effects, showCharge = Lab.decorate(lab)
local updatePortal, animate = Portal.create(effects, lab)
local render = Hud.create(player:WaitForChild("PlayerGui"), lab, Lab.reach, function(action)
	remote:FireServer(action)
end)

-- Camera and locomotion stay under Roblox's native player scripts.
RunService.PreRender:Connect(animate)

task.spawn(Audio.start, lab)
script.Destroying:Connect(Audio.stop)
local previous
remote.OnClientEvent:Connect(function(state, action)
	local extracted = previous ~= nil and state.matter > previous.matter
	previous = state
	render(state, action)
	showCharge(state.charge / state.threshold)
	updatePortal(state.level, extracted, action == "Pulse")
	local purchase = action == "Power" or action == "Output"
	Audio.confirm(state.level, extracted and not purchase, if purchase then "Upgrade" else action)
end)

-- Retry only during startup if the server is still waiting for player presence.
repeat
	remote:FireServer("Sync")
	task.wait(1.5)
until previous
