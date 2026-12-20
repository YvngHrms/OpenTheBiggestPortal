-- Local, reusable trail. A tutorial supplies its floor geometry and active target.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GroundGuide = {}
local MAX_ARROWS = 32
local SPACING = 2.4
local SPEED = 4.2
local offsets = {}
for _, side in {-1, 1} do
	offsets[side] = CFrame.new(side * 0.29, 0, 0) * CFrame.Angles(0, side * 0.82, 0)
end

local function chevron(folder)
	local pair = {}
	for _, side in {-1, 1} do
		local bar = Instance.new("Part")
		bar.Name = "Chevron"
		bar.Anchored = true
		bar.CanCollide = false
		bar.CanTouch = false
		bar.CanQuery = false
		bar.CastShadow = false
		bar.Material = Enum.Material.Neon
		bar.Size = Vector3.new(0.18, 0.045, 0.86)
		bar.Transparency = 1
		bar.Parent = folder
		pair[side] = bar
	end
	return pair
end

function GroundGuide.new(surface)
	local folder = Instance.new("Folder")
	folder.Name = "GuideArrows"
	folder.Parent = workspace
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {surface}
	local arrows = {}
	local target, color, approach
	local phase = 0
	local visible = 0

	local function hideFrom(index)
		for i = index, visible do
			for _, bar in arrows[i] do bar.Transparency = 1 end
		end
		visible = index - 1
	end

	local function refresh()
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0 or not target or not target.Parent then
			hideFrom(1)
			return
		end
		local start = root.Position
		local finish = target.Position
		local flat = Vector3.new(1, 0, 1)
		local distance = ((finish - start) * flat).Magnitude
		if distance <= 4 then
			if visible > 0 then hideFrom(1) end
			return
		end
		-- Blend into the front aisle instead of snapping at its boundary.
		if approach and approach.Magnitude > 0 then
			local across = math.clamp((math.abs(start.X - finish.X) - 3) / 4, 0, 1)
			local inset = math.clamp(approach.Magnitude - (start - finish):Dot(approach.Unit), 0, approach.Magnitude)
			finish += approach.Unit * (across * inset)
		end
		local delta = (finish - start) * flat
		local length = delta.Magnitude
		if length < 1 then hideFrom(1) return end
		local direction = delta.Unit
		local used = 0
		-- Fixed spacing relative to the destination prevents the entire line
		-- jumping whenever an arrow enters or leaves the trail.
		for i = 1, MAX_ARROWS do
			local remaining = i * SPACING - phase
			local travel = length - remaining
			if travel <= 0.65 then break end
			local fade = math.clamp(math.min(remaining - 0.65, travel - 0.65, distance - 4) / 1.15, 0, 1)
			if fade <= 0 then continue end
			local point = start + direction * travel
			local hit = workspace:Raycast(point + Vector3.yAxis * 2, -Vector3.yAxis * 40, params)
			if not hit or hit.Normal.Y < 0.8 or hit.Position.Y > start.Y - 1 then continue end
			local up = hit.Normal
			local forward = delta - up * delta:Dot(up)
			local frame = CFrame.lookAlong(hit.Position + up * 0.22, forward, up)
			used += 1
			local pair = arrows[used] or chevron(folder)
			arrows[used] = pair
			for side, bar in pair do
				bar.CFrame = frame * offsets[side]
				bar.Color = color
				bar.Transparency = 1 - 0.82 * fade
			end
		end
		hideFrom(used + 1)
	end

	local connection = RunService.PreRender:Connect(function(dt)
		if not target then return end
		phase = (phase + SPEED * dt) % SPACING
		refresh()
	end)
	local guide = {}
	function guide.set(station, tint, offset)
		if target == station and color == tint and approach == offset then return end
		target, color, approach = station, tint, offset
		refresh()
	end
	function guide.destroy()
		connection:Disconnect()
		folder:Destroy()
	end
	return guide
end

return GroundGuide
