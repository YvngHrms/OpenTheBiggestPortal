local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lab = require(ReplicatedStorage:WaitForChild("PortalShared"):WaitForChild("Lab"))

local Factory = require(ReplicatedStorage.PortalShared.Factory)
local Industry = require(script.Parent.Rules.Industry)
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

local function canOperate(player, action, id)
	local lab = labs[player]
	if Economy.isRepeatable(action) or action == "Evolve" then action = "Upgrade" end
	if not lab then return false end
	local character=player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health<=0 then return false end
	local function near(station)
		return station and (root.Position-station.Position).Magnitude<=Lab.reach+1
	end
	if action=="Install" or action=="Tune" then
		if type(id)~="string" or not Industry.items[id] then return false end
		if near(lab:FindFirstChild("Craft")) then return true end
		local machine=lab:FindFirstChild(Industry.items[id].model)
		return action=="Tune" and machine and near(machine:FindFirstChild("Inspect"))
	end
	return (action=="Pulse" or action=="Upgrade" or action=="Craft") and near(lab:FindFirstChild(action))
end

remote.OnServerEvent:Connect(function(player, action, ...)
	if player.Parent ~= Players or player.Presence ~= Enum.PlayerPresence.Connected then
		return
	end

	if action ~= "Sync" and not canOperate(player, action, ...) then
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
	if Economy.isRepeatable(action) or action == "Craft" or action == "Evolve" or action=="Install" or action=="Tune" then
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
			Factory.expand(labs[player])
		elseif action=="Install" then
			local id=...
			Factory.mount(labs[player], id, state.slots[id])
		end
		remote:FireClient(player, Economy.snapshot(state), action, if action=="Install" or action=="Tune" then (...) else nil)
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
