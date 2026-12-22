--!strict
-- The same pure modules are mounted in PortalServer and ReplicatedStorage.
local A = require("./Amount")
type Value = A.Value
local Rules = require("./Progression")
local I = require("./Industry")
local Pricing = {}

export type Upgrade = {
	base: number, growth: number, bonus: number, initial: number, limit: number?,
	requires: number, resource: string, category: string, order: number,
	en: {string}, es: {string},
}

Pricing.LIMIT = 100000000
Pricing.modes = {"1", "10", "100", "MAX"}
Pricing.items = {
	Power = {
		base = 40, growth = 1.65, bonus = 2, initial = 0, requires = 2,
		resource = "energy", category = "manual", order = 1,
		en = {"Energy Power", "Energy per pulse"}, es = {"Potencia energética", "Energía por pulso"},
	},
	Output = {
		base = 55, growth = 1.70, bonus = 1, initial = 0, requires = 2,
		resource = "energy", category = "passive", order = 2,
		en = {"Generator Output", "Energy per second"}, es = {"Producción del generador", "Energía por segundo"},
	},
} :: {[string]: Upgrade}

-- Keep the original terminal's list separate from machine-only curves.
local curvesConfig = table.clone(Pricing.items)
for order,id in I.order do
	local def=I.items[id]
	curvesConfig[id]={base=def.base,growth=def.growth,bonus=def.bonus/def.scale,initial=0,limit=I.limit,
		requires=3,resource=def.resource,category="machine",order=order,en=def.en,es=def.es}
end

local fixed: {[string]: number} = {["1"] = 1, ["10"] = 10, ["100"] = 100}
function Pricing.validMode(mode: unknown): boolean
	return type(mode) == "string" and (mode == "MAX" or fixed[mode] ~= nil)
end

function Pricing.validLevel(id: string, level: number): boolean
	local item = curvesConfig[id]
	return item ~= nil and type(level) == "number" and level % 1 == 0
		and level >= item.initial and level <= (item.limit or Pricing.LIMIT)
end

-- Cache prices while unit rounding matters. The small prefix fits exactly;
-- at most a few remaining prices straddle the precision boundary.
-- At initialization only: base-100 digits keep the configured two-decimal
-- factors exact. Direct floating powers can put ceil one unit below the
-- mathematical price even before the balance reaches the large range.
local function nextPrice(item: Upgrade)
	local factor = math.round(item.growth * 100)
	assert(factor / 100 == item.growth and item.base % 1 == 0)
	local digits, places = {item.base}, 0
	return function(): number
		local whole: number = 0
		local carry: number = 0
		for i = #digits, places + 1, -1 do whole = whole * 100 + digits[i] end
		for i = 1, places do
			if digits[i] ~= 0 then whole += 1; break end
		end
		for i, digit in digits do
			local product = digit * factor + carry
			digits[i] = product % 100
			carry = math.floor(product / 100)
		end
		while carry > 0 do
			table.insert(digits, carry % 100)
			carry = math.floor(carry / 100)
		end
		places += 1
		return whole
	end
end

local curves: {[string]: {prefix: {number}, prices: {number}}} = {}
for id, item in curvesConfig do
	local prefix, prices = {0}, {}
	assert(item.growth > 1 and item.base > 0 and item.growth < 9)
	local nextCost = nextPrice(item)
	for _ = 1, 512 do
		local price = nextCost()
		if price >= 1e15 then break end
		table.insert(prices, price)
		local total = prefix[#prefix] + price
		if total < 1e15 then table.insert(prefix, total) end
	end
	assert(#prices < 512, "Review the exact-price range for this curve")
	curves[id] = {prefix = prefix, prices = prices}
end

-- F(b)-F(a) telescopes even when a batch is split. Neither exponent is
-- converted to an overflowing native power. Only used above the exact range.
local function boundary(item: Upgrade, level: number): Value
	return A.mul(item.base / (item.growth - 1), A.pow(item.growth, level))
end

function Pricing.cost(id: string, level: number, count: number): Value
	assert(Pricing.validLevel(id, level) and count >= 0 and Pricing.validLevel(id, level + count), "bad level range")
	local curve = curves[id]
	local stop = level + count
	local total: Value = 0
	local last = math.min(stop, #curve.prefix - 1)
	if level < last then
		total = curve.prefix[last+1] - curve.prefix[level+1]
		level = last
	end
	while level < math.min(stop, #curve.prices) do
		total = A.add(total, curve.prices[level+1])
		level += 1
	end
	if level < stop then
		local item = curvesConfig[id]
		total = A.add(total, A.sub(boundary(item, stop), boundary(item, level)))
	end
	return total
end

-- Deferred debits preserve charges smaller than one unit of the balance's
-- current precision. In particular a pending charge rules out an exact tie.
function Pricing.affords(balance: Value, debit: Value, cost: Value): boolean
	if A.compare(balance, cost) < 0 then return false end
	return debit == 0 or (A.compare(A.sub(balance, cost), debit) >= 0
		and A.compare(A.add(debit, cost), balance) <= 0)
end

-- Keep binary search monotone, then refuse any final charge too small
-- even for the pending debit. Never authorize a transaction without a trace.
function Pricing.payable(balance:Value,debit:Value,cost:Value):boolean
	return Pricing.affords(balance,debit,cost) and (debit==0 or A.compare(A.add(debit,cost),debit)>0)
end

function Pricing.maximum(id: string, level: number, balance: Value, debit: Value): (number, Value)
	assert(Pricing.validLevel(id, level))
	local room = (curvesConfig[id].limit or Pricing.LIMIT) - level
	local low, high = 0, math.min(1, room)
	local best: Value = 0
	while high > low do
		local cost = Pricing.cost(id, level, high)
		if not Pricing.affords(balance, debit, cost) then break end
		low, best = high, cost
		high = math.min(room, 2 * high)
	end
	while high - low > 1 do
		local mid = math.floor((high + low)/2)
		local cost = Pricing.cost(id, level, mid)
		if Pricing.affords(balance, debit, cost) then
			low, best = mid, cost
		else
			high = mid
		end
	end
	return low, best
end

function Pricing.quote(id: string, level: number, stage: number, mode: string, balance: Value, debit: Value)
	local item = curvesConfig[id]
	assert(Pricing.validLevel(id, level) and Pricing.validMode(mode))
	local unlocked = stage >= item.requires
	local room = (item.limit or Pricing.LIMIT) - level
	local count, cost = fixed[mode] or 0, 0 :: Value
	if not unlocked or count > room then
		count = 0
	elseif mode == "MAX" then
		count, cost = Pricing.maximum(id, level, balance, debit)
	else
		cost = Pricing.cost(id, level, count)
	end
	return {
		count = count, cost = cost, level = level + count, bonus = count * item.bonus,
		unlocked = unlocked, limited = room == 0 or (fixed[mode] or 0) > room,
		enabled = count > 0 and Pricing.payable(balance, debit, cost),
	}
end

-- Server settlement. At very large magnitudes, independent rounding of a
-- batch and its final level can turn a shortfall into an apparent exact tie.
-- In that case recover the remainder from the price through the next level.
function Pricing.pay(id: string, level: number, quote: {read enabled: boolean, read cost: Value, read level: number},
	balance: Value, debit: Value): (Value, Value)
	assert(quote.enabled)
	local charge = A.add(debit, quote.cost)
	local remaining = A.sub(balance, charge)
	if A.equal(remaining, balance) then return balance, charge end
	if type(balance) ~= "number" and Pricing.validLevel(id, quote.level + 1) then
		local nextPrice = Pricing.cost(id, quote.level, 1)
		if A.compare(remaining, nextPrice) >= 0 then
			local throughNext = Pricing.cost(id, level, quote.level + 1 - level)
			if not Pricing.affords(balance, debit, throughNext) then
				local gap = if A.compare(throughNext, balance) >= 0 then A.add(A.sub(throughNext, balance), debit)
					else A.sub(debit, A.sub(balance, throughNext))
				remaining = A.sub(nextPrice, gap)
				if A.equal(remaining, nextPrice) then return remaining, gap end
			end
		end
	end
	return remaining, 0
end

-- The first experiment only needs bounded progress and a discovery flag.
function Pricing.progress(state: {
	read energy: Value, read price: number, read matter: Value, read charge: number,
	read threshold: number, read pulse: number, read rate: number,
})
	return {
		energy = A.min(state.energy, state.price) :: number,
		matter = if A.compare(state.matter, 0) > 0 then 1 else 0,
		price = state.price, charge = state.charge, threshold = state.threshold,
		pulse = state.pulse, rate = state.rate,
	}
end

function Pricing.validSnapshot(state: any): boolean
	if type(state) ~= "table" or type(state.levels) ~= "table" then return false end
	if type(state.portable)~="boolean" or type(state.discovered)~="boolean"
		or (state.discovered and not state.portable) or (state.portable and state.level~=3) then return false end
	if not Rules.valid(state.level,state.installed) or not I.valid(state.level,state.installed,state.slots,state.ranks) then return false end
	if type(state.rate)~="number" or not A.valid(state.rate) or type(state.pulse)~="number" or not A.valid(state.pulse) then return false end
	for _, key in {"energy","matter","debit","matterDebit","awarded","direct"} do
		if not A.isWhole(state[key]) then return false end
	end
	for _, key in {"threshold","charge","price","autoRate"} do
		if type(state[key]) ~= "number" or not A.isWhole(state[key]) then return false end
	end
	if state.charge >= state.threshold or state.pulse == 0 or state.price == 0 then return false end
	for id in Pricing.items do
		if not Pricing.validLevel(id, state.levels[id]) then return false end
	end
	return A.compare(state.debit, state.energy) <= 0 and A.compare(state.matterDebit,state.matter)<=0
end

return Pricing
