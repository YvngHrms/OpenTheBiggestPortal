local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lab = require(ReplicatedStorage:WaitForChild("PortalShared"):WaitForChild("Lab"))

local Factory = require(ReplicatedStorage.PortalShared.Factory)
local Industry = require(script.Parent.Rules.Industry)
local Economy = require(script.Parent.Economy)
local remote = ReplicatedStorage:WaitForChild("PortalEvent")
local S=require(script.Parent.Rules.Survey)
local H=require(script.Parent.Harvest)
local makeInstrument=require(script.Parent.Instrument)
local sessions = {}
local instruments={}
local nextSurvey={}

local function stop(player,state)
	local id=state.field.active
	if H.cancel(state.field,id) then remote:FireClient(player,nil,"Cancel",id) end
end

-- Backpack is recreated on respawn. Ownership belongs to the session.
local function provision(player,state)
	if not state.portable then return end
	local char=player.Character
	local pack=player:FindFirstChildOfClass("Backpack")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not pack or not hum or hum.Health<=0 then return end
	local old=instruments[player]
	if old and (old.Parent==char or old.Parent==pack) then return end
	if old then old:Destroy() end
	local tool=makeInstrument()
	instruments[player]=tool
	tool.Unequipped:Connect(function()
		if sessions[player]==state then stop(player,state) end
	end)
	tool.Parent=pack
end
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

local function access(player,id)
	local lab,tool=labs[player],instruments[player]
	local char=player.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local p=S.sites[id]
	local distance=math.huge
	if root and lab and lab.Parent==workspace and p then
		local origin=lab.Seal.Position-Vector3.new(0,4.6,0)
		distance=(root.Position-origin-Vector3.new(p.x,S.height,p.z)).Magnitude
	end
	return {connected=player.Parent==Players and player.Presence==Enum.PlayerPresence.Connected,
		alive=hum~=nil and hum.Health>0, equipped=char~=nil and tool~=nil and tool.Parent==char, distance=distance}
end

local function canOperate(player, action, id)
	if action=="Forge" then action="Craft" end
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

	if action=="Scan" or action=="Cancel" then
		local s,id=sessions[player],...
		if not s or not s.portable or select("#",...)~=1 or not S.valid(id) then return end
		if action=="Cancel" then
			if s.field.active==id then stop(player,s) end
			return
		end
		local now=os.clock()
		if now<(nextSurvey[player] or 0) or s.field.active~=0 then return end
		nextSurvey[player]=now+0.25
		local ok=H.start(s,id,now,access(player,id))
		remote:FireClient(player,nil,if ok then "Scan" else "Rejected",id)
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
	if action=="Forge" or Economy.isRepeatable(action) or action == "Craft" or action == "Evolve" or action=="Install" or action=="Tune" then
		-- Rate-limit unsuccessful expensive requests as well as successful buys.
		if now < (nextQuote[player] or 0) then return end
		nextQuote[player] = now + 0.1
	end
	if Economy.request(state, now, action, ...) then
		if action=="Forge" then
			provision(player,state)
		elseif action == "Upgrade" then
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
		remote:FireClient(player, Economy.snapshot(state), action, if action=="Install" or action=="Tune" then (...) else nil,
			if action=="Sync" and state.portable then H.remaining(state.field,now) else nil)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
	if instruments[player] then instruments[player]:Destroy() end
	instruments[player],nextSurvey[player]=nil,nil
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
		if state.portable then
			provision(player,state)
			local f=state.field
			if f.active~=0 or f.depart~=0 then
				local id=if f.active~=0 then f.active else f.depart
				local event,e,m=H.step(state,now,access(player,id))
				if event=="Harvest" then
					remote:FireClient(player,Economy.snapshot(state),event,id,e,m)
				elseif event then remote:FireClient(player,nil,event,id) end
			end
		end
	end
end
