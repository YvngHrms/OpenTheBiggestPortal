-- Local 2D cues. Leave AudioPlayer.Asset empty to disable each sound.
local SoundService = game:GetService("SoundService")
local Audio = {}
local output
local wired = {}

function Audio.play(name)
	local bank = SoundService:FindFirstChild("PortalAudio")
	local player = bank and bank:FindFirstChild(name)
	if not player or not player:IsA("AudioPlayer") or player.Asset == "" then
		return
	end

	if not output then
		output = Instance.new("AudioDeviceOutput")
		output.Parent = SoundService
	end
	if not wired[player] then
		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = output
		wire.Parent = player
		wired[player] = wire
	end
	player.TimePosition = 0
	player:Play()
end

return Audio
