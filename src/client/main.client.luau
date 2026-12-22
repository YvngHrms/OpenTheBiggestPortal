local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local rules = ReplicatedStorage:WaitForChild("PortalRules")
local A = require(rules:WaitForChild("Amount"))
local Pricing = require(rules:WaitForChild("Pricing"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Lab = require(ReplicatedStorage:WaitForChild("PortalShared"):WaitForChild("Lab"))
local Industry = require(rules:WaitForChild("Industry"))
local industrialUpdate,industrialStep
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
local render,surveyEvent,surveyStep = Hud.create(player:WaitForChild("PlayerGui"), lab, Lab.reach, function(action, ...)
	remote:FireServer(action, ...)
end)

-- Camera and locomotion stay under Roblox's native player scripts.
industrialUpdate,industrialStep=require(script.Parent:WaitForChild("IndustryEffects"))(lab)
local animation=RunService.PreRender:Connect(function(dt)
	animate(dt)
	industrialStep(dt)
	surveyStep(dt)
end)
lab.Destroying:Connect(function()
	animation:Disconnect()
	effects:Destroy()
end)

task.spawn(Audio.start, lab)
script.Destroying:Connect(Audio.stop)
local previous
remote.OnClientEvent:Connect(function(state, action, id, extra, reward)
	if action=='Scan' or action=='Cancel' or action=='Rejected' then
		surveyEvent(action,id)
		return
	end
	if not Pricing.validSnapshot(state) then return end
	local extracted = previous ~= nil and A.compare(state.awarded, 0) > 0
	if action=="Evolve" and (not previous or previous.level>=state.level) then return end
	if action=="Craft" and (not previous or previous.installed) then return end
	local machine=if id then Industry.items[id] else nil
	if machine and (not previous or state.ranks[id]==previous.ranks[id]) then return end
	industrialUpdate(state,action,id)
	previous = state
	render(state, action, id, extra, reward)
	showCharge(state.charge / state.threshold)
	updatePortal(state.level, extracted, action == "Pulse",state,action)
	local purchase = action=="Forge" or Pricing.items[action] ~= nil or action == "Craft" or action == "Evolve"
	Audio.confirm(state.level, extracted and not purchase and not machine, if machine then machine.sound elseif purchase then "Upgrade" else action)
end)

-- Retry only during startup if the server is still waiting for player presence.
repeat
	remote:FireServer("Sync")
	task.wait(1.5)
until previous
