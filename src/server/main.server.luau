local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The prototype is operated from a personal console, without an avatar.
Players.CharacterAutoLoads = false

local Economy = require(script.Parent.Economy)
local remote = ReplicatedStorage:WaitForChild("PortalEvent")
local sessions = {}

remote.OnServerEvent:Connect(function(player, action, ...)
	if player.Parent ~= Players or player.Presence ~= Enum.PlayerPresence.Connected then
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

	if Economy.request(state, os.clock(), action, ...) then
		remote:FireClient(player, Economy.snapshot(state), action)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
end)

while task.wait(0.2) do
	local now = os.clock()
	for player, state in sessions do
		if Economy.advance(state, now) then
			remote:FireClient(player, Economy.snapshot(state), "Auto")
		end
	end
end
