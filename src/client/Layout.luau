--!strict
local Layout = {}

function Layout.scale(width: number, height: number): number
	return math.min(math.max(0, width - 24) / 480, math.clamp(height / 700, 0.62, 0.92))
end

function Layout.paceY(width: number, scale: number): number
	-- On narrow screens the pace control sits below the short onboarding message.
	return if width - 480 * scale >= 244 then 8 else 16 + 124 * scale
end

return Layout
