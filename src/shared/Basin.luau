-- The shoreline is physical. Distant scenery is local to each plot.
local G = require(script.Parent:WaitForChild("Geometry"))
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local rgb, mat = Color3.fromRGB, Enum.Material
local stone, turf = rgb(101,125,133), rgb(107,173,110)
local chalk, slate = rgb(225,234,225), rgb(45,69,86)
local Basin = { radius = 60 }

local function tree(parent, x, z, s, warm)
	local trunk = G.solid(G.part(parent, "Trunk", v(1.3,8,1.3)*s, cf(x,3.8*s,z)*rot(0,0,0.12), rgb(99,80,68),mat.Wood))
	trunk.CastShadow = true
	local leaf = if warm then rgb(232,142,88) else rgb(40,139,112)
	for i, offset in {v(-2,7,0),v(2,8,0.6),v(0,10,-1)} do
		local crown = G.part(parent,"Foliage",v(7,4.7,6)*s,cf(v(x,0,z)+offset*s)*rot(0.14,i*1.6,0.22-i*0.1),
			leaf:Lerp(rgb(204,225,101),i*0.17),mat.SmoothPlastic,Enum.PartType.Ball)
		crown.CastShadow = true
	end
end

function Basin.ground(parent)
	local r = Basin.radius
	G.solid(G.disc(parent,"Strata",cf(0,-5,0),r+1,8,stone,mat.Slate))
	G.solid(G.disc(parent,"Meadow",cf(0,-1.15,0),r,1.7,turf,mat.Grass))
	for i=1,24 do
		local edge = rot(0,i*math.pi/12,0)*cf(0,0,-r+1)
		local fence = G.solid(G.part(parent,"ShoreLimit",v(r*0.28,18,1),edge*cf(0,8,0),stone))
		fence.Transparency = 1
		if i ~= 12 then
			local h = 2 + (i*7)%5
			-- The grass follows the same slope as its rock foundation.
			local bank = edge*cf(0,-1.4,-0.6)*rot(0.16,0,0.055*math.sin(i))
			G.solid(G.part(parent,"Bank",v(16.5,h+3,10),bank,stone,mat.Slate))
			G.solid(G.part(parent,"Moss",v(16.3,0.6,9.9),bank*cf(0,(h+3)/2+0.28,0),turf,mat.Grass))
		end
	end
	for _,p in {{-26,-15,1.4},{-34,-10,1},{-19,-29,1.15,true},{21,-26,1.45},{32,-18,1},
		{26,12,1,true},{33,16,1.35},{-27,19,1.3},{-22,25,0.85},{-13,42,1,true},{16,41,1.5}} do
		tree(parent,table.unpack(p))
	end
	for _,side in {-1,1} do
		for i=1,4 do
			local x,z=side*(15+i*3),-32+i
			G.solid(G.part(parent,"Outcrop",v(6,4+i,6),cf(x,0,z)*rot(0.3,i,0.4),stone,mat.Slate))
		end
		local pad = cf(32*side,-0.22,-1)
		G.solid(G.disc(parent,"Expansion",pad,10,0.36,slate,mat.Concrete))
		G.disc(parent,"Inset",pad*cf(0,0.2,0),9.5,0.08,rgb(166,187,190),mat.Concrete)
		for j=-1,1 do
			G.part(parent,"Socket",v(1,0.14,3),pad*cf(7*side,0.27,j*4),slate)
		end
		G.solid(G.part(parent,"Link",v(11,0.32,6),cf(19*side,-0.16,-1),chalk,mat.Concrete))
		local gate=cf(side*7,0,32)
		G.solid(G.part(parent,"Gate",v(1.6,12,3),gate*cf(0,5.6,0)*rot(0,0,-side*0.14),chalk))
		G.solid(G.part(parent,"Eave",v(6,1,3.4),gate*cf(-side,11.72,0)*rot(0,0,side*0.12),slate))
		for j=1,3 do
			local foot = cf(side*5.7,0,16+j*7)
			G.solid(G.part(parent,"Waylight",v(0.8,2,0.8),foot*cf(0,0.65,0),slate))
			G.part(parent,"Cap",v(0.9,0.3,0.9),foot*cf(0,1.75,0),chalk,mat.Neon)
		end
	end
	for j=1,8 do
		G.solid(G.part(parent,"Walkway",v(9,0.38,5.92),cf(0,-0.18,7+j*6),chalk,mat.Concrete))
	end
end

function Basin.horizon(parent,origin)
	G.disc(parent,"Lake",origin*cf(0,-4,0),224,1,rgb(65,160,174),mat.SmoothPlastic)
	for i=1,21 do
		local h = 24 + i*19%46
		local frame=origin*rot(0,i*2*math.pi/21,0)*cf(0,-6,-164-i%3*15)
		G.part(parent,"Peak",v(68,h*1.65,57),frame*rot(0.18,0.45,0.48),rgb(83,131,145),mat.Slate)
		G.part(parent,"Foothill",v(62,h*0.84,52),frame*cf(0,0,23)*rot(0.2,0.6,-0.26),rgb(66,132,110),mat.Grass,Enum.PartType.Ball)
	end
	for _,x in {-1,1} do
		local tower=origin*cf(62*x,0,-73)
		for i=1,3 do
			local h = 28+i*8
			G.part(parent,"Spire",v(5,h,7),tower*cf(i*6,h/2-5,0)*rot(0,0,-0.09),chalk)
		end
		G.disc(parent,"Crown",tower*cf(15,39,0),12,2,slate)
	end
end

return Basin
