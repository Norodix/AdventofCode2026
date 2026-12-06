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

local function test_buttons(n)
	-- n is the number so far
	for i = 1, #buttons do
		local m = buttons[i](n)
		if m > 9999 then
			-- number too large ignore it
			goto continue
		end
		if not results[m] then
			-- if this number has not been tested, go deeper into the recursion
			results[m] = 1
			test_buttons(m)
		end
		::continue::
	end
end

test_buttons(0)

local sum = 0
for k, _ in pairs(results) do
	-- print(k)
	sum = sum + k
end
print(sum)
