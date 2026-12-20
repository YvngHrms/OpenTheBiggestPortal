local Lighting = game:GetService("Lighting")
local Geometry = require(script.Parent:WaitForChild("Geometry"))
local solid = Geometry.solid
local part, disc = Geometry.part, Geometry.disc
local vec, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local neon = Enum.Material.Neon
local navy = Color3.fromRGB(17, 24, 46)
local steel = Color3.fromRGB(63, 81, 115)
local ice = Color3.fromRGB(162, 193, 221)
local cyan = Color3.fromRGB(49, 227, 255)
local violet = Color3.fromRGB(190, 112, 255)

local Lab = { reach = 7 }

local function space(parent, origin)
	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	sky.StarCount = 3000
	sky.Parent = Lighting
	local planet = origin * cf(32, 24, -65)
	part(parent, "GasGiant", vec(22, 22, 22), planet, Color3.fromRGB(79, 56, 160), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	local orbit = planet * angles(0, 0, 0.32) * angles(-0.15, 0, 0)
	disc(parent, "Orbit", orbit, 18, 0.09, violet, neon).Transparency = 0.5
	disc(parent, "Orbit", orbit * cf(0, 0.6, 0), 16, 0.08, ice, neon).Transparency = 0.8
end

local function deck(parent)
	-- Half-extent 20 studs. Flush deck stripes leave both outer lanes clear.
	solid(part(parent, "Deck", vec(40, 1, 40), cf(0, -0.5, 5), navy))
	for i = -3, 3 do
		part(parent, "Tile", vec(4.96, 0.06, 37), cf(i * 5, 0, 5), steel)
	end
	for i = 0, 3 do
		local edge = cf(0, 0, 5) * angles(0, i * math.pi / 2, 0) * cf(0, 0, -19.55)
		solid(part(parent, "Rail", vec(40, 1.4, 0.8), edge * cf(0, 0.7, 0), navy))
		part(parent, "RailLight", vec(40, 0.1, 0.22), edge * cf(0, 1.42, 0), cyan, neon)
		local glass = solid(part(parent, "Shield", vec(40, 6, 0.2), edge * cf(0, 4.4, 0), cyan, Enum.Material.Glass))
		glass.Transparency = 0.88
	end

	for _, side in { -1, 1 } do
		local x = side * 6.2
		local bay = cf(side * 13, 0.055, 13)
		disc(parent, "ExpansionBay", bay, 4.1, 0.07, navy)
		disc(parent, "Outline", bay * cf(0, 0.05, 0), 3.86, 0.05, violet, neon)
		disc(parent, "Surface", bay * cf(0, 0.09, 0), 3.75, 0.05, steel)
		part(parent, "Runway", vec(0.13, 0.04, 12), cf(side * 3.6, 0.05, 14), cyan, neon)
		part(parent, "Guide", vec(0.08, 0.03, 17), cf(x, 0.05, 1), cyan, neon)
		part(parent, "Sill", vec(17, 0.6, 1), cf(side * 8.5, 0.3, -7), navy)
		part(parent, "SillLight", vec(17, 0.07, 0.12), cf(side * 8.5, 0.61, -6.55), cyan, neon)

		local arch = cf(side * 11.6, 6, -6) * angles(0, 0, -side * 0.22)
		solid(part(parent, "Support", vec(1.7, 17, 2), arch, navy))
		part(parent, "Facing", vec(1.36, 15, 0.2), arch * cf(0, 0, 1), steel)
		part(parent, "Edge", vec(0.09, 14, 0.1), arch * cf(-side * 0.52, 0, 1.12), cyan, neon)
		for j = 0, 4 do
			part(parent, "Marker", vec(0.8, 0.04, 0.16), cf(side * 5.2, 0.06, 3 + j * 0.54), ice)
		end
	end
end

local function machine(parent)
	solid(disc(parent, "Dais", cf(0, 0.22, 0), 4.65, 0.44, navy))
	disc(parent, "PowerBand", cf(0, 0.49, 0), 4.36, 0.1, cyan, neon)
	solid(disc(parent, "Plate", cf(0, 0.65, 0), 4.24, 0.24, steel))
	disc(parent, "Socket", cf(0, 0.82, 0), 3.68, 0.12, navy)
	disc(parent, "Lens", cf(0, 0.92, 0), 1.58, 0.12, cyan, neon)
	disc(parent, "LensCover", cf(0, 0.99, 0), 1.38, 0.06, navy)

	local coils = Instance.new("Folder")
	coils.Name = "Meter"
	coils.Parent = parent
	for _, side in { -1, 1 } do
		local x = 5.8 * side
		local tint = if side < 0 then cyan else violet
		local column = cf(x, 0, 0.6)
		part(parent, "Conduit", vec(3.1, 0.38, 0.85), cf(side * 4.55, 0.33, 0.6), navy)
		part(parent, "Feed", vec(3.1, 0.08, 0.24), cf(side * 4.55, 0.56, 0.6), tint, neon)
		solid(disc(parent, "Pedestal", column * cf(0, 0.48, 0), 1.24, 0.95, navy))
		disc(parent, "Terminal", column * cf(0, 1.03, 0), 1.05, 0.2, ice)
		solid(disc(parent, "Cell", column * cf(0, 1.96, 0), 0.65, 1.7, tint, neon))
		for j = 0, 3 do
			disc(parent, "Fin", column * cf(0, 1.36 + j * 0.4, 0), 0.77, 0.15, steel)
		end
		solid(disc(parent, "Cap", column * cf(0, 2.88, 0), 1.04, 0.33, navy))
		local action = if side < 0 then "Pulse" else "Upgrade"
		local console = solid(part(parent, action, vec(2.5, 0.46, 1.35),
			column * cf(0, 2.92, 1.12) * angles(0.32, 0, 0), navy))
		part(parent, "Display", vec(2.18, 0.05, 0.94), console.CFrame * cf(0, 0.25, 0), tint, neon)
		Geometry.light(console, tint, 1.1, 7)

		local brace = cf(side * 3.63, 2.28, 0) * angles(0, 0, -side * 0.21)
		solid(part(parent, "Clamp", vec(0.83, 3.55, 1.36), brace, steel))
		part(parent, "Trim", vec(0.24, 2.96, 0.08), brace * cf(0, 0, 0.7), tint, neon)
		solid(part(parent, "Jaw", vec(1, 0.58, 1.54), brace * cf(0, 1.76, 0), navy))
	end

	part(parent, "Indicator", vec(3.84, 0.43, 0.48), cf(0, 0.22, 4.4), navy)
	for i = 1, 5 do
		part(coils, tostring(i), vec(0.54, 0.18, 0.12), cf((i - 3) * 0.72, 0.22, 4.64), steel, neon)
	end
	-- The rift is sealed until travel exists. Keep collisions off the rotating pieces.
	local seal = solid(disc(parent, "Seal", cf(0, 5.45, 0), 2.8, 0.9, navy, nil, true))
	seal.Transparency = 1
end

function Lab.build(player, slot)
	local lab = Instance.new("Model")
	lab.Name = "Lab_" .. player.UserId
	lab.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	lab.WorldPivot = CFrame.identity
	deck(lab)
	machine(lab)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Arrival"
	spawn.Size = vec(5, 0.18, 5)
	spawn.CFrame = cf(0, 0.1, 16)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Material = Enum.Material.Metal
	spawn.Color = navy
	spawn.Parent = lab
	disc(lab, "ArrivalBand", cf(0, 0.09, 16), 3.1, 0.08, cyan, neon)
	disc(lab, "ArrivalPad", cf(0, 0.15, 16), 2.97, 0.06, navy)

	lab:PivotTo(cf(slot * 512, 0, 0))
	lab.Parent = workspace
	player.RespawnLocation = spawn
	return lab
end

function Lab.decorate(lab)
	Lighting.ClockTime = 0
	Lighting.Brightness = 1.6
	Lighting.Ambient = Color3.fromRGB(91, 103, 148)
	Lighting.OutdoorAmbient = Color3.fromRGB(109, 124, 170)
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.35
	bloom.Size = 24
	bloom.Threshold = 0.95
	bloom.Parent = Lighting

	Lighting.FogColor = Color3.fromRGB(28, 22, 65)
	Lighting.FogStart = 85
	Lighting.FogEnd = 240
	local effects = Instance.new("Folder")
	effects.Name = "LabEffects"
	effects.Parent = workspace
	space(effects, cf(lab.Seal.Position - vec(0, 5.45, 0)))
	local coils = lab.Meter:GetChildren()

	local function showCharge(fraction)
		for _, coil in coils do
			coil.Color = if tonumber(coil.Name) <= math.floor(fraction * #coils) then violet else steel
		end
	end

	return effects, showCharge
end

return Lab
