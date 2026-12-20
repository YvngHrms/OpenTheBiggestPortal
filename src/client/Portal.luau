local Geometry = require(game:GetService("ReplicatedStorage"):WaitForChild("PortalShared"):WaitForChild("Geometry"))
local part, disc = Geometry.part, Geometry.disc
local vec, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local neon = Enum.Material.Neon
local cyan = Color3.fromRGB(28, 207, 255)
local ice = Color3.fromRGB(183, 250, 255)
local pink = Color3.fromRGB(237, 145, 255)
local violet = Color3.fromRGB(144, 74, 255)
local tau = math.pi * 2

local Portal = {}

local function rotor(parent, name, center)
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = center
	model.Parent = parent
	return model
end

local function buildRift(parent, center)
	local rift = rotor(parent, "Rift", center)
	disc(rift, "Housing", center, 2.45, 0.59, Color3.fromRGB(30, 43, 79), Enum.Material.Metal, true)
	disc(rift, "Halo", center * cf(0, 0, 0.31), 2.23, 0.09, cyan, neon, true)
	disc(rift, "Lining", center * cf(0, 0, 0.37), 2.13, 0.08, ice, neon, true)
	disc(rift, "Horizon", center * cf(0, 0, 0.42), 2.05, 0.08, Color3.fromRGB(32, 54, 166), neon, true)
	disc(rift, "Depth", center * cf(0, 0, 0.48), 1.65, 0.06, Color3.fromRGB(62, 33, 151), neon, true)
	disc(rift, "Void", center * cf(0, 0, 0.52), 1.15, 0.06, Color3.fromRGB(16, 11, 64), neon, true)

	local ring = rotor(rift, "Stabilizer", center)
	for i = 1, 16 do
		local radial = center * angles(0, 0, tau * i / 16)
		local major = i % 4 == 0
		local color = if major then ice else Color3.fromRGB(82, 110, 155)
		part(ring, "Segment", vec(0.82, if major then 0.62 else 0.38, 0.74), radial * cf(0, 2.52, 0), color)
		part(ring, "Diode", vec(0.48, 0.09, 0.05), radial * cf(0, 2.54, 0.39), if major then violet else cyan, neon)
	end

	local swirl = rotor(rift, "Vortex", center)
	for arm = 1, 3 do
		for i = 1, 9 do
			local radial = center * angles(0, 0, arm * tau / 3 + i * 0.21)
			local frame = radial * cf(0, 0.4 + i * 0.16, 0.59) * angles(0, 0, -0.5)
			local color = if i < 4 then pink elseif i < 7 then violet else cyan
			part(swirl, "Stream", vec(0.14 + i * 0.026, 0.14 - i * 0.01, 0.05), frame, color, neon)
		end
	end
	local core = part(swirl, "Seed", vec(0.49, 0.49, 0.49), center * cf(0, 0, 0.7), ice, neon)
	local glow = Geometry.light(core, cyan, 1.4, 12)
	return rift, ring, swirl, glow
end

function Portal.create(parent, lab)
	local center = cf(lab.Seal.Position)
	local rift, ring, swirl, glow = buildRift(parent, center)
	local crystal = part(parent, "Matter", vec(0.72, 0.72, 0.72), center, pink, neon)
	crystal.Transparency = 1
	local receiver = lab.Upgrade.Position + vec(0, 0.75, -1.12)
	local pickup = Geometry.light(crystal, violet, 0, 7)
	local elapsed, spin, flash = 0, 0, 0
	local flight = 1
	local scale, target = 1, 1

	local function update(level, extracted, pulse)
		if level == 2 and target == 1 then
			target = 1.32
			glow.Color = violet
			flash = 1
		elseif pulse then
			flash = 0.65
		end
		if extracted then
			flight = 0
		end
	end

	local function step(dt)
		elapsed += dt
		flash = math.max(0, flash - dt * 2.5)
		if scale < target then
			scale = math.min(target, scale + dt * 0.55)
			rift:ScaleTo(scale)
		end
		spin += dt * (0.32 * scale + flash)
		ring:PivotTo(center * angles(0, 0, spin))
		swirl:PivotTo(center * angles(0, 0, -spin * 2.7))
		glow.Brightness = 1.6 + 0.32 * math.sin(elapsed * 2.3) + flash * 5

		if flight < 1 then
			flight = math.min(1, flight + dt / 0.72)
			local pos = (center.Position + vec(0, 0, 1.4)):Lerp(receiver, flight)
			local arc = math.sin(flight * math.pi)
			crystal.CFrame = cf(pos + vec(0, 1.7, 1.1) * arc) * angles(0.76, elapsed * 5, 0.78)
			crystal.Transparency = math.max(0, (flight - 0.83) / 0.17)
			pickup.Brightness = (1 - crystal.Transparency) * 3
		end
	end

	return update, step
end

return Portal
