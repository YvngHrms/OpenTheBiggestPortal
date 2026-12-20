--!strict
local Layout = {}

function Layout.scale(width: number, height: number): number
	return math.min(math.max(0, width - 24) / 480, math.clamp(height / 560, 0.62, 1.24))
end

-- Center the portal slightly above the middle of the visible lab to show its base.
-- The camera is 25 studs from its focus. Reserve space for both terminals in portrait.
function Layout.camera(width: number, height: number, inset: number): (number, number)
	local scale = Layout.scale(width, height - inset)
	local top = inset + 10 + 82 * scale
	local bottom = height - 10 - 136 * scale
	local free = math.max(bottom - top, 1)
	local span = math.max(16, 17.8 * height / math.max(width, 1), 10.2 * height / free)
	local offset = (top + free * 0.42) / math.max(height, 1) - 0.5
	local fov = math.clamp(math.deg(2 * math.atan(span / 50)), 1, 120)
	return fov, 5.45 + offset * span
end

return Layout
