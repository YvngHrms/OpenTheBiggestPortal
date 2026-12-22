--!strict
local Layout = {}

function Layout.scale(width: number, height: number): number
	return math.min(math.max(0, width - 24) / 480, math.clamp(height / 700, 0.62, 0.92))
end

function Layout.paceY(width: number, scale: number, guiding: boolean?): number
	-- On narrow screens the pace control sits below the short onboarding message.
	return if width - 480 * scale >= 228 then 8 else 16 + (if guiding then 166 else 124) * scale
end

function Layout.panelScale(width: number, height: number): number
	return math.max(0, math.min(1, (width - 16)/500, (height - 16)/376))
end

function Layout.surveyScale(width:number,height:number):(number,boolean)
	local wide=math.min((width-16)/752,(height-16)/326)
	local normal=math.min((width-16)/500,(height-16)/442)
	return math.clamp(math.max(normal,wide),0,1),wide>normal and normal<1
end

-- Only called for small recipe prices. Never cast giant balances to numbers.
function Layout.requirement(balance:number,price:number,paid:boolean):number
	return if paid then 1 else math.clamp(balance/price,0,0.99)
end

function Layout.regen(seconds:number,interval:number):number
	return math.clamp(1-seconds/interval,0,1)
end

return Layout
