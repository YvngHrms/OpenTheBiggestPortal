local Lighting = game:GetService("Lighting")
local Geometry = require(script.Parent:WaitForChild("Geometry"))
local part, disc = Geometry.part, Geometry.disc
local vec, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local neon = Enum.Material.Neon
local navy = Color3.fromRGB(17, 24, 46)
local steel = Color3.fromRGB(63, 81, 115)
local ice = Color3.fromRGB(162, 193, 221)
local cyan = Color3.fromRGB(49, 227, 255)
local violet = Color3.fromRGB(190, 112, 255)

local Lab = {}

local function space(parent)
	part(parent, "Void", vec(200, 150, 1), cf(0, 0, -55), Color3.fromRGB(12, 12, 36), Enum.Material.SmoothPlastic)
	local random = Random.new(47)
	for _ = 1, 84 do
		local size = random:NextNumber(0.06, 0.18)
		local x, y = random:NextNumber(-45, 45), random:NextNumber(-8, 29)
		part(parent, "Star", vec(size, size, size), cf(x, y, -50), ice, neon)
	end

	local planet = cf(12.8, 10.3, -20)
	part(parent, "GasGiant", vec(9, 9, 9), planet, Color3.fromRGB(79, 56, 160), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	local orbit = planet * angles(0, 0, 0.32) * angles(-0.15, 0, 0)
	disc(parent, "Orbit", orbit, 7.3, 0.09, violet, neon).Transparency = 0.5
	disc(parent, "Orbit", orbit * cf(0, 0.36, 0), 6.7, 0.08, ice, neon).Transparency = 0.8
end

local function deck(parent)
	part(parent, "Foundation", vec(80, 1, 64), cf(0, -0.65, 3), navy)
	for i = -4, 4 do
		part(parent, "Deck", vec(4.94, 0.2, 30), cf(i * 5, -0.1, 3), steel)
	end
	for _, side in { -1, 1 } do
		local x = side * 6.2
		part(parent, "Guide", vec(0.08, 0.03, 17), cf(x, 0.02, 1), cyan, neon)
		part(parent, "Sill", vec(17, 0.6, 1), cf(side * 8.5, 0.3, -7), navy)
		part(parent, "SillLight", vec(17, 0.07, 0.12), cf(side * 8.5, 0.61, -6.55), cyan, neon)

		local arch = cf(side * 11.6, 6, -6) * angles(0, 0, -side * 0.22)
		part(parent, "Support", vec(1.7, 17, 2), arch, navy)
		part(parent, "Facing", vec(1.36, 15, 0.2), arch * cf(0, 0, 1), steel)
		part(parent, "Edge", vec(0.09, 14, 0.1), arch * cf(-side * 0.52, 0, 1.12), cyan, neon)
		for j = 0, 4 do
			part(parent, "Marker", vec(0.8, 0.04, 0.16), cf(side * 5.2, 0.03, 3 + j * 0.54), ice)
		end
	end
end

local function machine(parent)
	disc(parent, "Dais", cf(0, 0.22, 0), 4.65, 0.44, navy)
	disc(parent, "PowerBand", cf(0, 0.49, 0), 4.36, 0.1, cyan, neon)
	disc(parent, "Plate", cf(0, 0.65, 0), 4.24, 0.24, steel)
	disc(parent, "Socket", cf(0, 0.82, 0), 3.68, 0.12, navy)
	disc(parent, "Lens", cf(0, 0.92, 0), 1.58, 0.12, cyan, neon)
	disc(parent, "LensCover", cf(0, 0.99, 0), 1.38, 0.06, navy)

	local coils = {}
	for _, side in { -1, 1 } do
		local x = 5.8 * side
		local tint = if side < 0 then cyan else violet
		local column = cf(x, 0, 0.6)
		part(parent, "Conduit", vec(3.1, 0.38, 0.85), cf(side * 4.55, 0.33, 0.6), navy)
		part(parent, "Feed", vec(3.1, 0.08, 0.24), cf(side * 4.55, 0.56, 0.6), tint, neon)
		disc(parent, "Pedestal", column * cf(0, 0.48, 0), 1.24, 0.95, navy)
		disc(parent, "Terminal", column * cf(0, 1.03, 0), 1.05, 0.2, ice)
		disc(parent, "Cell", column * cf(0, 1.96, 0), 0.65, 1.7, tint, neon)
		for j = 0, 3 do
			disc(parent, "Fin", column * cf(0, 1.36 + j * 0.4, 0), 0.77, 0.15, steel)
		end
		disc(parent, "Cap", column * cf(0, 2.88, 0), 1.04, 0.33, navy)
		disc(parent, "Contact", column * cf(0, 3.08, 0), 0.82, 0.09, tint, neon)

		local brace = cf(side * 3.63, 2.28, 0) * angles(0, 0, -side * 0.21)
		part(parent, "Clamp", vec(0.83, 3.55, 1.36), brace, steel)
		part(parent, "Trim", vec(0.24, 2.96, 0.08), brace * cf(0, 0, 0.7), tint, neon)
		part(parent, "Jaw", vec(1, 0.58, 1.54), brace * cf(0, 1.76, 0), navy)
	end

	part(parent, "Indicator", vec(3.84, 0.43, 0.48), cf(0, 0.22, 4.4), navy)
	for i = 1, 5 do
		coils[i] = part(parent, "Charge", vec(0.54, 0.18, 0.12), cf((i - 3) * 0.72, 0.22, 4.64), steel, neon)
	end
	return coils
end

function Lab.build()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1.6
	Lighting.Ambient = Color3.fromRGB(91, 103, 148)
	Lighting.OutdoorAmbient = Color3.fromRGB(109, 124, 170)
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.35
	bloom.Size = 24
	bloom.Threshold = 0.95
	bloom.Parent = Lighting

	local lab = Instance.new("Model")
	lab.Name = "PortalLab"
	space(lab)
	deck(lab)
	local coils = machine(lab)
	lab.Parent = workspace

	local function showCharge(fraction)
		for i, coil in coils do
			coil.Color = if i <= math.floor(fraction * #coils) then violet else steel
		end
	end

	return lab, showCharge
end

return Lab
