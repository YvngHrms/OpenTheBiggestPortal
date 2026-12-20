--!strict
local Layout = require("../src/client/Layout")

local viewports = {
	{ 320, 568 }, { 390, 844 }, { 568, 320 }, { 844, 390 },
	{ 1024, 768 }, { 1366, 768 }, { 1920, 1080 }, { 2560, 1080 },
}
for _, size in viewports do
	local w, h = size[1], size[2]
	local inset = 58
	local scale = Layout.scale(w, h - inset)
	assert(480 * scale <= w - 23.99, "HUD too wide")
	assert(80 * scale >= 48, "buttons too small")
	assert(218 * scale + 20 < h - inset, "HUD overlap")
	local fov, focus = Layout.camera(w, h, inset)
	local vertical = 50 * math.tan(math.rad(fov / 2))
	assert(vertical * w / h >= 17.79 and vertical >= 14.99, "camera framing")
	-- Perspective projection of the two extremes of the upgraded stabilizer.
	local function screenY(y: number): number
		local dy = y - focus
		return h / 2 - dy * math.sqrt(600) / (25 - dy * 0.2) * h / vertical
	end
	assert(screenY(9.2) > inset + 10 + 82 * scale, "top panel obscures portal")
	assert(screenY(1.7) < h - 10 - 136 * scale, "controls obscure portal")
end
print("PASS layout: HUD size, button height and camera span in 8 simulated viewports")
