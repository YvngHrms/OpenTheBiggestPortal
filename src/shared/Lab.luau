local Lighting = game:GetService("Lighting")
local Geometry = require(script.Parent:WaitForChild("Geometry"))
local solid = Geometry.solid
local part, disc = Geometry.part, Geometry.disc
local vec, cf, angles = Vector3.new, CFrame.new, CFrame.Angles
local neon = Enum.Material.Neon
local Basin = require(script.Parent:WaitForChild("Basin"))
local navy = Color3.fromRGB(28,48,72)
local steel = Color3.fromRGB(110,139,157)
local ice = Color3.fromRGB(230,239,235)
local cyan = Color3.fromRGB(44,176,255)
local violet = Color3.fromRGB(169,97,239)
local jade = Color3.fromRGB(42,214,177)
local Rules = require(game:GetService("ReplicatedStorage"):WaitForChild("PortalRules"):WaitForChild("Progression"))
local Lab = { reach = 7 }
local sites = { Pulse = cf(-5.8,0,1.72), Upgrade = cf(5.8,0,1.72), Collector = cf(4.4,0,-2.5), Auto = cf(-4.4,0,-2.5) }

local function deck(parent)
	Basin.ground(parent)
	solid(disc(parent,"Deck",cf(0,-0.23,0),16,0.6,navy))
	disc(parent,"Inlay",cf(0,0.08,0),15.6,0.08,ice,Enum.Material.Concrete)
	disc(parent,"Workshop",cf(0,0.14,0),10.4,0.08,steel,Enum.Material.Concrete)
	for _,side in {-1,1} do
		for i=0,1 do
			local post = cf(side*(13-i*3),0,5-i*14)
			local beam = solid(part(parent,"Rib",vec(1.7,13,2.4),post*cf(0,6.35,0)*angles(0,0,side*0.19),ice))
			beam.CastShadow = true
			part(parent,"Spine",vec(0.65,11,0.25),beam.CFrame*cf(0,0,1.21),navy)
			part(parent,"Foot",vec(2.6,2,3),post*cf(side*0.95,1,0),navy)
		end
		local roof = cf(side*10,12.6,-2)*angles(0,side*0.21,side*0.08)
		local wing = solid(part(parent,"Canopy",vec(7,1,19),roof,ice))
		wing.CastShadow=true
		part(parent,"Soffit",vec(6,0.32,18),roof*cf(0,-0.6,0),navy)
		part(parent,"Light",vec(0.27,0.08,14),roof*cf(-side*2,-0.8,0),ice,neon)
		local wall=cf(side*6.4,0,-10)*angles(0,-side*0.23,0)
		solid(part(parent,"Panel",vec(7.5,3.8,1),wall*cf(0,1.9,0),ice))
		local glass=solid(part(parent,"Window",vec(7.5,6.8,0.3),wall*cf(0,7.2,0),cyan,Enum.Material.Glass))
		glass.Transparency=0.68
		part(parent,"Header",vec(7.8,0.7,1.4),wall*cf(0,10.8,0),navy)
		for j=1,3 do
			part(parent,"Chevron",vec(0.55,0.06,2.3),cf(side*1,0.2,6+j*1.35)*angles(0,side*1.12,0),ice)
		end
	end
end

local function machine(parent)
	solid(disc(parent,"Dais",cf(0,0.34,0),3.7,0.55,navy))
	disc(parent,"Collar",cf(0,0.68,0),3.4,0.16,ice)
	disc(parent,"Lens",cf(0,0.81,0),2.6,0.14,navy)
	for _,side in {-1,1} do
		local arm = cf(side*2.35,2.1,0)*angles(0,0,-side*0.23)
		solid(part(parent,"Pincer",vec(0.68,3.2,1.2),arm,steel))
		part(parent,"Tip",vec(0.88,0.8,1.35),arm*cf(0,1.6,0),ice)
		part(parent,"Field",vec(0.14,0.48,1),arm*cf(-side*0.47,1.6,0),violet,neon)
	end
	for name,site in sites do
		local tint = if name=="Pulse" then cyan elseif name=="Auto" then jade else violet
		local link = cf(site.Position/2)*angles(0,math.atan2(site.X,site.Z),0)
		part(parent,"Cable",vec(0.5,0.15,site.Position.Magnitude),link*cf(0,0.27,0),navy)
		local base=solid(disc(parent,name.."Base",site*cf(0,0.51,0),1.37,0.72,navy))
		disc(parent,"Rim",site*cf(0,0.95,0),1.2,0.2,ice)
		local cell=solid(disc(parent,name.."Core",site*cf(0,1.92,0),0.84,1.8,tint,Enum.Material.SmoothPlastic))
		if name=="Collector" then
			cell.Material=Enum.Material.Glass
			cell.Transparency=0.55
			disc(parent,"Funnel",site*cf(0,2.94,0),1.36,0.38,ice)
			disc(parent,"Receiver",site*cf(0,3.16,0),1.13,0.12,violet,neon)
		elseif name=="Upgrade" then
			solid(part(parent,name,vec(2.9,2,0.52),site*cf(0,3.12,0)*angles(-0.4,0,0),navy))
			for j=-1,1 do
				part(parent,"Glyph",vec(0.41,0.41,0.09),site*cf(0,3.12,0)*angles(-0.4,0,0)*cf(j*0.64,0,0.3)*angles(0,0,0.785),violet,neon)
			end
		else
			for i=1,4 do
				disc(parent,"Coil",site*cf(0,1+i*0.4,0),1,0.14,navy)
			end
			solid(disc(parent,name,site*cf(0,2.94,0),1.15,0.28,ice))
			disc(parent,name.."Lens",site*cf(0,3.13,0),0.76,0.12,tint)
			cell.Material=if name=="Pulse" then neon else Enum.Material.Metal
			if name=="Auto" then cell.Color=steel end
		end
		Geometry.light(base,tint,0.45,5)
	end
	local coils=Instance.new("Folder")
	coils.Name="Meter"
	coils.Parent=parent
	for i=1,5 do
		part(coils,tostring(i),vec(0.45,0.12,0.15),cf((i-3)*0.55,0.48,3.67),steel,neon)
	end
	local seal = solid(disc(parent,"Seal",cf(0,4.6,0),1.53,1.1,navy,nil,true))
	seal.Transparency=1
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
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Material = Enum.Material.Metal
	spawn.Color = ice
	spawn.Parent = lab
	disc(lab, "ArrivalBand", cf(0, 0.12, 16), 3.1, 0.06, steel)
	disc(lab, "ArrivalPad", cf(0, 0.17, 16), 2.97, 0.04, navy)

	lab:PivotTo(cf(slot * 512, 0, 0))
	lab.Parent = workspace
	player.RespawnLocation = spawn
	return lab
end

-- Reserved east bay. All coordinates remain relative to this owner's plot.
local bay = cf(32,0,-1)
function Lab.workshop(lab)
	if lab:FindFirstChild("Craft") then return end
	local pad = lab:GetPivot()*bay
	local desk = pad*cf(-4.6,0,2.2)*angles(0,-0.75,0)
	disc(lab,"Assembly",pad,3.8,0.22,navy)
	disc(lab,"Mount",pad*cf(0,0.14,0),3.48,0.09,steel)
	solid(part(lab,"Bench",vec(2.4,2.6,1.3),desk*cf(0,1.3,0),ice))
	local screen = desk*cf(0,2.9,0)*angles(-0.56,0,0)
	solid(part(lab,"Craft",vec(3,1.65,0.4),screen,navy))
	for i=0,2 do
		part(lab,"Trace",vec(2-i*0.4,0.12,0.06),screen*cf(-i*0.2,0.35-i*0.35,0.22),jade,neon)
	end
end

function Lab.install(lab)
	if lab:FindFirstChild(Rules.extractor.machine) then return end
	local pad = lab:GetPivot()*bay
	local m = Instance.new("Model")
	m.Name = Rules.extractor.machine
	m.WorldPivot = pad
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	solid(disc(m,"Plinth",pad*cf(0,0.51,0),3.25,0.68,ice))
	disc(m,"Socket",pad*cf(0,0.92,0),2.88,0.22,navy)
	solid(disc(m,"Chamber",pad*cf(0,1.8,0),1.25,1.6,violet,Enum.Material.Glass)).Transparency=0.46
	disc(m,"Intake",pad*cf(0,2.66,0),1.48,0.24,ice)
	disc(m,"Collector",pad*cf(0,2.82,0),1.1,0.12,violet,neon)
	for _,side in {-1,1} do
		local axis=pad*cf(side*2.35,3.02,0)
		solid(part(m,"Fork",vec(0.82,4.2,1.24),axis,navy))
		disc(m,"Joint",axis*cf(0,2,0),0.68,1.54,steel,nil,true)
		part(m,"Jaw",vec(0.82,2.35,1.1),axis*cf(-side*0.52,2.86,0)*angles(0,0,side*0.56),ice)
		part(m,"Magnet",vec(0.55,0.75,1.22),axis*cf(-side*1.14,3.72,0),cyan,neon)
		part(m,"Conduit",vec(16,0.12,0.21),pad*cf(-10,0.12,side*0.48),steel)
	end
	local core = part(m,"Core",vec(1,1.42,1),pad*cf(0,5.86,0)*angles(0,0,0.78),violet,neon)
	Geometry.light(core,violet,1,7)
	part(m,"Stream",vec(0.11,3,0.11),pad*cf(0,4.35,0),jade,neon)
	for i=1,3 do
		part(m,"Grain"..i,vec(0.13,0.23,0.13),pad*cf(0,4+i*0.32,0),ice,neon)
	end
	m.Parent=lab
end

function Lab.frame(lab)
	if lab:FindFirstChild("Stabilizers") then return end
	local frame=Instance.new("Folder")
	frame.Name="Stabilizers"
	local center=cf(lab.Seal.Position)
	for i=0,15 do
		local axis=center*angles(0,0,i*math.pi/8)
		part(frame,"Arc",vec(1.45,0.72,1.38),axis*cf(0,3.62,0),navy)
		part(frame,"Shell",vec(1.48,0.37,1.52),axis*cf(0,3.97,0),if i%4==0 then steel else ice)
		for _,side in {-1,1} do
			part(frame,"Inlay",vec(1.08,0.1,0.07),axis*cf(0,3.57,0.71*side),if i%4==0 then jade else cyan,neon)
		end
	end
	for _,side in {-1,1} do
		part(frame,"Brace",vec(0.68,3.85,1.75),center*cf(side*3.35,-2.36,0)*angles(0,0,-side*0.16),steel)
	end
	local diameter = Rules.stages[3].diameter
	lab.Seal.Size=vec(1.58,diameter,diameter)
	frame.Parent=lab
end

function Lab.decorate(lab)
	Lighting.ClockTime = 15.4
	Lighting.Brightness = 2.4
	Lighting.GlobalShadows = true
	Lighting.Ambient = Color3.fromRGB(109,120,146)
	Lighting.OutdoorAmbient = Color3.fromRGB(139,150,161)
	local haze = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	haze.Density = 0.32
	haze.Color = Color3.fromRGB(192,225,247)
	haze.Haze = 1.65
	haze.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.17
	bloom.Size = 16
	bloom.Threshold = 1.14
	bloom.Parent = Lighting
	local effects = Instance.new("Folder")
	effects.Name = "LabEffects"
	effects.Parent = workspace
	Basin.horizon(effects, cf(lab.Seal.Position - vec(0, 4.6, 0)))
	local coils = lab.Meter:GetChildren()

	local function showCharge(fraction)
		for _, coil in coils do
			coil.Color = if tonumber(coil.Name) <= math.floor(fraction * #coils) then violet else steel
		end
	end

	return effects, showCharge
end

return Lab
