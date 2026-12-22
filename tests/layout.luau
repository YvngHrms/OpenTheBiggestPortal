--!strict
local Layout = require("../src/client/Layout")

local viewports = {
	{ 320, 568 }, { 390, 844 }, { 568, 320 }, { 844, 390 },
	{ 1024, 768 }, { 1366, 768 }, { 1920, 1080 }, { 2560, 1080 },
}
for _, size in viewports do
	local w, h = size[1], size[2]
	local inset = 58
	local workshop,wide=Layout.surveyScale(w,h-inset)
	assert(workshop*(if wide then 752 else 500)<=w-15.99 and workshop*(if wide then 326 else 442)<=h-inset-15.99)
	assert(226+200<434 and 200*workshop>=100 and 50*workshop>=30)
	if wide then assert(246<262 and 262+480<=752 and 60+3*66+52<=326) end
	local panel = Layout.panelScale(w, h-inset)
	assert(panel * 500 <= w-15.99 and panel * 376 <= h-inset-15.99)
	assert(panel * 68 >= 40 and panel * 92 >= 48, "purchase targets too small")
	local scale = Layout.scale(w, h - inset)
	assert(480 * scale <= w - 23.99, "HUD too wide")
	assert(452*scale<=w-24 and 8+166*scale<=h-inset)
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
-- Each resource has an independent completion mark. A rounded total cannot unlock it.
assert(Layout.requirement(0,60,false)==0 and Layout.requirement(30,60,false)==0.5)
assert(Layout.requirement(60,60,true)==1 and Layout.requirement(60,60,false)<1)
assert(Layout.requirement(1000,1000,true)==1 and Layout.requirement(249,250,false)<1)
assert(Layout.regen(20,20)==0 and Layout.regen(16,32)==0.5 and Layout.regen(-1,75)==1)
assert(14+216<250 and 250+216<=480 and 35+36<=78)
assert(8+26+196<250 and 250+26+196<=480)
