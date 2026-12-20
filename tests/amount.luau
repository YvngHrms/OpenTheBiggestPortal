--!strict
local A = require("../src/server/Rules/Amount")

local function fails(fn: () -> ())
	assert(not pcall(fn), "accepted invalid arithmetic")
end

local function near(a: A.Value, b: A.Value)
	local ratio = A.div(a,b)
	assert(type(ratio) == "number" and math.abs(ratio-1) < 1e-12)
end

assert(A.new(0) == 0 and A.format(0) == "0")
assert(A.add(999999999999998,1) == 999999999999999)
assert(A.sub(A.new(1,15),999999999999999) == 1)
assert(A.sub(A.new(1,15),1) == 999999999999999)
assert(A.add(0.25,0.5) == 0.75 and A.div(1,8) == 0.125)
near(A.add(0.1,0.2),0.3)
assert(A.mul(0.5,12) == 6 and A.pow(2,10) == 1024 and A.pow(2,-3) == 0.125)
assert(A.pow(7,0) == 1 and A.pow(0,4) == 0)
assert(A.min(2,3) == 2 and A.max(2,3) == 3)
for _, exponent in {0,3,15,30,100,300,500,1000,10000,1000000,A.MAX_EXP} do
	local n = A.new(1,exponent)
	assert(A.equal(n, A.new(100,exponent-2)))
	assert(A.equal(n, A.pow(10,exponent)))
	assert(A.valid(n) and A.equal(n,A.deserialize(A.serialize(n))))
	assert(A.div(n,n)==1 and A.sub(n,n)==0)
	assert(A.compare(n,0)==1 and A.compare(0,n)==-1)
	assert(A.equal(A.add(n,n),A.new(2,exponent)))
	assert(A.equal(A.sub(A.new(2,exponent),n),n))
	assert(A.equal(A.mul(n,0.5), A.new(5,exponent-1)))
	assert(A.equal(A.mul(n,A.new(1,-exponent)),1))
end
local high, tiny = A.new(1,1000), A.new(1,-1000)
assert(A.equal(A.add(high,1),high) and A.equal(A.sub(high,1),high))
assert(A.add(1,tiny)==1 and A.add(tiny,1)==1 and A.sub(1,tiny)==1)
assert(A.compare(high,A.new(1.00000000000001,1000))<0)
near(A.div(A.new(3,500),A.new(7,400)), A.new(3/7,100))
near(A.pow(A.new(1.5,100),3),A.new(3.375,300))
assert(A.equal(A.new(1,-7),A.div(1,10000000)))
assert(A.isWhole(high) and not A.isWhole(tiny) and not A.isWhole(1.5))
for _, pair in {{999,"999"},{999.999,"1K"},{1000,"1K"},{1250,"1.25K"},{15800,"15.8K"},{999999,"1M"},
	{1400000,"1.4M"},{25600000000,"25.6B"},{4200000000000,"4.2T"}} do
	assert(A.format(pair[1] :: number)==pair[2])
end
assert(A.format(A.new(1.8,15))=="1.8Qa" and A.format(A.new(7.3,18))=="7.3Qi")
assert(A.format(A.new(1.25,100))=="1.25e100")
assert(A.format(A.new(5.42,250))=="5.42e250")
assert(A.format(A.new(8.75,1000))=="8.75e1000")
assert(A.format(A.new(9.999,9999))=="1e10000")
assert(A.format(123456,true)=="123456")
for _,bad in ({-1,math.huge,0/0,false,{},1e30,"1e30",{m=0,e=0},{m=1e14,e=1.5},
	{m=1e14,e=0},{m=1e14,e=1e10},{m=1e14,e=100,extra=1},{m=math.huge,e=20}} :: {any}) do
	assert(not A.valid(bad))
	fails(function() A.deserialize(bad) end)
end
fails(function() A.new(0/0) end)
fails(function() A.new(math.huge) end)
fails(function() A.new(1,0.5) end)
fails(function() A.new(1,-A.MAX_EXP-1) end)
fails(function() A.sub(1,2) end)
fails(function() A.div(high,0) end)
fails(function() A.pow(0,-1) end)
fails(function() A.pow(2,0.5) end)
fails(function() A.mul(A.new(1,A.MAX_EXP),10) end)
fails(function() A.div(A.new(1,-A.MAX_EXP),10) end)
print("PASS amounts: canonical form, arithmetic, domains, formats and round trips")
