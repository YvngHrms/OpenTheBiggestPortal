-- Anchored scenery is decorative unless explicitly made solid. Cylinders use the X axis for their thickness.
local Geometry = {}
local rotateUp = CFrame.Angles(0, 0, math.pi / 2)
local rotateForward = CFrame.Angles(0, math.pi / 2, 0)

function Geometry.part(parent, name, size, frame, color, material, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material or Enum.Material.Metal
	part.Parent = parent
	return part
end

function Geometry.disc(parent, name, frame, radius, depth, color, material, vertical)
	local axis = if vertical then rotateForward else rotateUp
	return Geometry.part(parent, name, Vector3.new(depth, radius * 2, radius * 2),
		frame * axis, color, material, Enum.PartType.Cylinder)
end

function Geometry.solid(part)
	part.CanQuery = true
	part.CanCollide = true
	return part
end

function Geometry.light(parent, color, brightness, range)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Parent = parent
	return light
end

return Geometry
