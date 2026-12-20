--!strict
local Layout = require("../src/client/Layout")

local viewports = {
	{ 320, 568 }, { 390, 844 }, { 568, 320 }, { 844, 390 },
	{ 1024, 768 }, { 1366, 768 }, { 1920, 1080 }, { 2560, 1080 },
}
for _, size in viewports do
	local w, h = size[1], size[2]
	local inset = 58
	local panel = Layout.panelScale(w, h-inset)
	assert(panel * 500 <= w-15.99 and panel * 376 <= h-inset-15.99)
	assert(panel * 68 >= 40 and panel * 92 >= 48, "purchase targets too small")
	local scale = Layout.scale(w, h - inset)
	assert(480 * scale <= w - 23.99, "HUD too wide")
	local guidedY = Layout.paceY(w, scale, true)
	assert(guidedY == 8 or guidedY > 8 + 166 * scale, "controls overlap guide")
	assert(guidedY + 48 < (h - inset) * 0.6, "guide displaces controls")
	local paceY = Layout.paceY(w, scale)
	if paceY == 8 then
		assert((w - 480 * scale) / 2 >= 114, "pace overlaps resources")
	else
		assert(paceY >= 8 + 124 * scale, "pace overlaps hint")
	end
	assert(paceY + 48 < (h - inset) * 0.6, "lower screen reserved for native controls")
end
print("PASS layout: compact HUD, hint and pace button in 8 simulated viewports")
