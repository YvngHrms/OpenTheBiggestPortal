local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lab = require(ReplicatedStorage:WaitForChild("PortalShared"):WaitForChild("Lab"))

local Economy = require(script.Parent.Economy)
local remote = ReplicatedStorage:WaitForChild("PortalEvent")
local sessions = {}
local labs = {}
local slots = {}
local nextQuote = {}

local function join(player)
	if labs[player] then
		return
	end
	local slot = 0
	while slots[slot] do
		slot += 1
	end
	slots[slot] = player
	labs[player] = Lab.build(player, slot)
end

Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

local function canOperate(player, action)
	local lab = labs[player]
	if Economy.isRepeatable(action) or action == "Evolve" then action = "Upgrade" end
	if not lab or (action ~= "Pulse" and action ~= "Upgrade" and action ~= "Craft") or not lab:FindFirstChild(action) then
		return false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return root and humanoid and humanoid.Health > 0
		and (root.Position - lab[action].Position).Magnitude <= Lab.reach + 1
end

remote.OnServerEvent:Connect(function(player, action, ...)
	if player.Parent ~= Players or player.Presence ~= Enum.PlayerPresence.Connected then
		return
	end

	if action ~= "Sync" and not canOperate(player, action) then
		return
	end
	local state = sessions[player]
	if not state then
		if action ~= "Sync" or select("#", ...) ~= 0 then
			return
		end
		state = Economy.new()
		sessions[player] = state
	end

	local now = os.clock()
	if Economy.isRepeatable(action) or action == "Craft" or action == "Evolve" then
		-- Rate-limit unsuccessful expensive requests as well as successful buys.
		if now < (nextQuote[player] or 0) then return end
		nextQuote[player] = now + 0.1
	end
	if Economy.request(state, now, action, ...) then
		if action == "Upgrade" then
			labs[player].Seal.Size = Vector3.new(1.65, 4.5, 4.5)
			Lab.workshop(labs[player])
		elseif action == "Craft" then
			Lab.install(labs[player])
		elseif action == "Evolve" then
			Lab.frame(labs[player])
		end
		remote:FireClient(player, Economy.snapshot(state), action)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
	nextQuote[player] = nil
	if labs[player] then
		labs[player]:Destroy()
		labs[player] = nil
	end
	for slot, owner in slots do
		if owner == player then
			slots[slot] = nil
			break
		end
	end
end)

while task.wait(0.2) do
	local now = os.clock()
	for player, state in sessions do
		if Economy.advance(state, now) then
			remote:FireClient(player, Economy.snapshot(state), "Auto")
		end
	end
end
