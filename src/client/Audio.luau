-- Assets live in SoundService.PortalAudio (default.project.json).
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Audio = {}
local mix = {
	Prime = {source="Pulse",volume=0.25,region=NumberRange.new(0,0.18)},
	Draw = {source="Generator",volume=0.14,loop=true},
	Absorb = {source="Extract",volume=0.44,region=NumberRange.new(0.13,0.91)},
	Music = {volume = 0.20, loop = true},
	Portal = {volume = 0.15, loop = true, anchor = "Seal", range = 32},
	Generator = {volume = 0.12, loop = true, anchor = "AutoCore", range = 22},
	Pulse = {volume = 0.35, region = NumberRange.new(0, 0.18)},
	Extract = {volume = 0.45, region = NumberRange.new(0.13, 0.91)},
	Upgrade = {volume = 0.60, region = NumberRange.new(0.34, 1.83)},
}
local levels = {Music = 1, Effects = 1}
local players, emitters, started = {}, {}, {}
local output, listener, characterConnection

local function wire(source, target)
	local link = Instance.new("Wire")
	link.SourceInstance = source
	link.TargetInstance = target
	link.Parent = output
end

function Audio.setVolume(channel, value)
	levels[channel] = math.clamp(value, 0, 1)
	for name, player in players do
		local group = if name == "Music" then "Music" else "Effects"
		player.Volume = mix[name].volume * levels[group]
	end
end

function Audio.play(name)
	local player = players[name]
	if not player or started[name] then return end
	local config = mix[name]
	if config.loop then
		started[name] = true
	elseif not player.IsReady or player.Volume == 0 then
		return -- Never queue stale rewards while loading.
	end
	player.TimePosition = if config.region then config.region.Min else 0
	player:Play()
end

function Audio.scan(phase,speed)
	for _,name in {"Prime","Draw"} do
		if players[name] then players[name]:Stop() end
		started[name]=nil
	end
	if phase=="Cancel" then return end
	for _,name in {"Prime","Draw","Absorb"} do
		if players[name] then players[name].PlaybackSpeed=speed end
	end
	if phase=="Scan" then
		Audio.play("Prime")
		Audio.play("Draw")
	elseif phase=="Harvest" then Audio.play("Absorb") end
end

function Audio.stop()
	if characterConnection then characterConnection:Disconnect() end
	for _, player in players do player:Stop() end
	for _, emitter in emitters do emitter:Destroy() end
	if listener then listener:Destroy() end
	if output then output:Destroy() end
	output, listener, characterConnection = nil, nil, nil
	table.clear(players)
	table.clear(emitters)
	table.clear(started)
end

function Audio.start(lab)
	if output then return end
	local bank = SoundService:WaitForChild("PortalAudio", 5)
	if not bank then return end
	output = Instance.new("AudioDeviceOutput")
	output.Name = "LabOutput"
	output.Parent = SoundService
	-- Only the owner's two emitters share this listener.
	local owner = Players.LocalPlayer
	local group = "Lab_" .. owner.UserId
	local function attach(character)
		local head = character:WaitForChild("Head", 5)
		if not head or not output or character ~= owner.Character then return end
		if listener then listener:Destroy() end
		listener = Instance.new("AudioListener")
		listener.AudioInteractionGroup = group
		listener.Parent = head
		local link = Instance.new("Wire")
		link.SourceInstance = listener
		link.TargetInstance = output
		link.Parent = listener
	end
	characterConnection = owner.CharacterAdded:Connect(attach)
	if owner.Character then task.spawn(attach, owner.Character) end
	for name, config in mix do
		local player = bank:FindFirstChild(config.source or name)
		if not player or not player:IsA("AudioPlayer") or player.Asset == "" then continue end
		if config.source then
			player=player:Clone()
			player.Name=name
			player.Parent=output
		end
		player.Looping = config.loop == true
		if config.region then player.PlaybackRegion = config.region end
		if config.anchor then
			local emitter = Instance.new("AudioEmitter")
			emitter.AudioInteractionGroup = group
			emitter:SetDistanceAttenuation({[0] = 1, [4] = 1, [config.range * 0.55] = 0.32, [config.range] = 0})
			emitter.Parent = lab[config.anchor]
			table.insert(emitters, emitter)
			wire(player, emitter)
		else
			wire(player, output)
		end
		players[name] = player
	end
	Audio.setVolume("Music", levels.Music)
	Audio.play("Music")
	Audio.play("Portal")
end

function Audio.confirm(level, extracted, action)
	if level >= 2 then Audio.play("Generator") end
	if extracted then
		Audio.play("Extract")
	elseif action == "Pulse" or action == "Upgrade" then
		Audio.play(action)
	end
end

return Audio
