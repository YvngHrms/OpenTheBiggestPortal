--!strict
-- Nonnegative amounts. Native values in the ordinary range, otherwise
-- a canonical 15-digit integer coefficient times 10^(e-14).
local A = {}
local LOW, HIGH, UNIT = 1e-6, 1e15, 1e14
A.MAX_EXP = 100000000
export type Value = number | {read m: number, read e: number}

local function integer(n: any): boolean
	return type(n) == "number" and n % 1 == 0
end

function A.valid(x: any): boolean
	if type(x) == "number" then
		return x == 0 or (x >= LOW and x < HIGH)
	end
	if type(x) ~= "table" or getmetatable(x) ~= nil then return false end
	if not integer(x.m) or x.m < UNIT or x.m >= HIGH or not integer(x.e) then return false end
	if math.abs(x.e) > A.MAX_EXP or (x.e >= -6 and x.e < 15) then return false end
	for k in x do
		if k ~= "m" and k ~= "e" then return false end
	end
	return true
end

-- Wire/storage values contain only finite numbers and two named fields.
function A.deserialize(x: any): Value
	assert(A.valid(x), "noncanonical amount")
	if type(x) == "number" then return x end
	return table.freeze({m = x.m, e = x.e})
end

function A.serialize(x: Value): Value
	return A.deserialize(x)
end

local function pack(n: number, shift: number): Value
	assert(n >= 0 and n < math.huge, "invalid mantissa")
	if n == 0 then return 0 end
	if shift == 0 and n >= LOW and n < HIGH then return n end
	-- Keep intermediate powers in the native exponent range even for subnormals.
	if n < 1e-200 then n *= 1e200; shift -= 200 end
	local order = math.floor(math.log10(n))
	if n < 10^order then order -= 1 end
	local e = order + shift
	local m = math.round(n * 10^(14-order))
	if m >= HIGH then m = UNIT; e += 1 end
	if m < UNIT then m *= 10; e -= 1 end
	assert(math.abs(e) <= A.MAX_EXP, "amount outside supported range")
	if e >= -6 and e < 15 then return m / 10^(14-e) end
	return table.freeze({m = m, e = e})
end

function A.new(n: number, exponent: number?): Value
	local e = if exponent == nil then 0 else exponent
	assert(integer(e) and math.abs(e) <= A.MAX_EXP, "invalid exponent")
	return pack(n, e)
end

-- Ordinary numbers are already canonical. Arithmetic only accepts canonical inputs.
local function check(x: Value)
	assert(A.valid(x), "invalid amount")
end

local function parts(x: Value): (number, number)
	if type(x) ~= "number" then return x.m, x.e end
	if x == 0 then return 0, 0 end
	local order = math.floor(math.log10(x))
	if x < 10^order then order -= 1 end
	return x * 10^(14-order), order
end

function A.compare(a: Value, b: Value): number
	check(a)
	check(b)
	if type(a) == "number" and type(b) == "number" then
		return if a == b then 0 elseif a < b then -1 else 1
	end
	if a == 0 then return -1 end
	if b == 0 then return 1 end
	local x, i = parts(a)
	local y, j = parts(b)
	if i ~= j then return if i < j then -1 else 1 end
	return if x == y then 0 elseif x < y then -1 else 1
end

function A.equal(a: Value, b: Value): boolean return A.compare(a,b) == 0 end
function A.min(a: Value, b: Value): Value return if A.compare(a,b) <= 0 then a else b end
function A.max(a: Value, b: Value): Value return if A.compare(a,b) >= 0 then a else b end

local function combine(a: Value, b: Value, sign: number): Value
	if b == 0 then return a end
	if a == 0 then return b end
	if type(a) == "number" and type(b) == "number" then return pack(a + sign*b, 0) end
	local x, i = parts(a)
	local y, j = parts(b)
	if math.abs(i-j) > 16 then return if i > j then a else b end
	if i < j then x, y, i, j = y, x, j, i end
	-- Align adjacent decades without losing units to cancellation at the boundary.
	if i-j == 1 then return pack(x*10 + sign*y, j-14) end
	return pack(x + sign*y / 10^(i-j), i-14)
end

function A.add(a: Value, b: Value): Value
	check(a)
	check(b)
	return combine(a,b,1)
end

function A.sub(a: Value, b: Value): Value
	assert(A.compare(a,b) >= 0, "negative balance")
	return combine(a,b,-1)
end

function A.mul(a: Value, b: Value): Value
	check(a)
	check(b)
	if type(a) == "number" and type(b) == "number" then return pack(a*b,0) end
	local x, i = parts(a)
	local y, j = parts(b)
	return pack((x/UNIT)*(y/UNIT), i+j)
end

function A.div(a: Value, b: Value): Value
	check(a)
	check(b)
	assert(b ~= 0, "division by zero")
	if type(a) == "number" and type(b) == "number" then return pack(a/b,0) end
	local x, i = parts(a)
	local y, j = parts(b)
	return pack(x/y, i-j)
end

function A.pow(base: Value, power: number): Value
	check(base)
	assert(integer(power) and math.abs(power) <= A.MAX_EXP, "invalid power")
	local factor = if power < 0 then A.div(1, base) else base
	local n = math.abs(power)
	local result: Value = 1
	while n > 0 do
		if n % 2 == 1 then result = A.mul(result, factor) end
		n = math.floor(n / 2)
		if n > 0 then factor = A.mul(factor, factor) end
	end
	return result
end

function A.isWhole(x: Value): boolean
	return A.valid(x) and (if type(x) == "number" then x % 1 == 0 else x.e >= 15)
end

local suffix = {"K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc","Ud","Dd","Td","Qad","Qid"}
local function trim(value: number, digits: number): string
	local s = string.format("%." .. digits .. "f", value)
	if digits > 0 then s = s:gsub("0+$",""):gsub("%.$","") end
	return s
end

function A.format(amount: Value, detailed: boolean?): string
	check(amount)
	if amount == 0 then return "0" end
	local m, e = parts(amount)
	if detailed then
		if type(amount) == "number" then return string.format("%.15g",amount) end
		return trim(m/UNIT,14) .. "e" .. e
	end
	if e >= -2 and e < 3 then
		if e == 2 and m >= 999995000000000 then return "1K" end
		return trim(m/UNIT*10^e, 2)
	end
	local group = math.floor(e/3)
	if group >= 1 and group <= #suffix then
		local value = m / UNIT * 10^(e % 3)
		local places = if value >= 100 then 0 elseif value >= 10 then 1 else 2
		if value < 999.5 then return trim(value, places) .. suffix[group] end
		if suffix[group+1] then return "1" .. suffix[group+1] end
		e += 1
		m = UNIT
	end
	if m >= 9.995*UNIT then m = UNIT; e += 1 end
	return trim(m/UNIT,2) .. "e" .. e
end

return table.freeze(A)
