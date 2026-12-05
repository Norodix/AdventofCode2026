if #arg < 1 then
	print("Pass input file as arg1")
	os.exit(-1)
end

-- append m to n
-- This assumes that m is never multi-digit
local function button_append(m)
	return function(n)
		return n * 10 + m
	end
end

-- multiply m and n
local function button_mult(m)
	return function(n)
		return n * m
	end
end

local function button_div(m)
	return function(n)
		return math.floor(n / m)
	end
end

-- replace digits "a" in n with "b"
local function button_replace(a, b)
	return function(n)
		local s = tostring(n)
		s = string.gsub(s, a, b)
		return tonumber(s)
	end
end

local function oct(n)
	local s = string.format("%o", n)
	return tonumber(s)
end

local function bksp(n)
	return math.floor(n / 10)
end

io.input(arg[1])

local buttons = {}

for line in io.lines() do
	for match in line:gmatch("%[%d%]") do
		local m = tonumber(match:match("%d"))
		-- print(#buttons + 1 .. " is append " .. m)
		buttons[#buttons + 1] = button_append(m)
	end
	for match in line:gmatch("%[%*%d%]") do
		local m = tonumber(match:match("%d"))
		-- print(#buttons + 1 .. " is multiply " .. m)
		buttons[#buttons + 1] = button_mult(m)
	end
	for match in line:gmatch("%[/%d%]") do
		local m = tonumber(match:match("%d"))
		-- print(#buttons + 1 .. " is divide " .. m)
		buttons[#buttons + 1] = button_div(m)
	end
	for match in line:gmatch("%[%d%->%d%]") do
		local a, b = match:match("(%d)%->(%d)")
		a = tonumber(a)
		b = tonumber(b)
		-- print(#buttons + 1 .. " is replace " .. a .. " -> " .. b)
		buttons[#buttons + 1] = button_replace(a, b)
	end
	for _ in line:gmatch("%[oct%]") do
		-- print(#buttons + 1 .. " is oct")
		buttons[#buttons + 1] = oct
	end
	for _ in line:gmatch("%[bksp%]") do
		-- print(#buttons + 1 .. " is bksp")
		buttons[#buttons + 1] = bksp
	end
end

local results = {}
for i = 1, #buttons do
	for j = 1, #buttons do
		for k = 1, #buttons do
			local n = 0
			-- print(i, j, k)
			n = buttons[i](n)
			n = buttons[j](n)
			n = buttons[k](n)
			results[n] = 1
		end
	end
end

local sum = 0
for k, _ in pairs(results) do
	print(k)
	sum = sum + k
end
print(sum)
