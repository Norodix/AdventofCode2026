local inspect = require("inspect")

if #arg < 1 then
	print("Pass input file as arg1")
	os.exit(-1)
end
io.input(arg[1])
io.output("coords.svg")

io.write([[<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg
   width="2000px"
   height="2000px">
  <sodipodi:namedview
     pagecolor="#ffffff"
     bordercolor="#000000"
     borderopacity="0.25"
/>
]])

local coords = {}

local instructions = {}

for line in io.lines() do
	instructions[#instructions + 1] = line
end

local index = 1
while #instructions > 0 do
	local instruction = instructions[index]

	local a, x, y = instruction:match("(%a+) is at (%d+),(%d+)")
	if y then
		x = tonumber(x)
		y = tonumber(y)
		print(string.format("%s -> %d, %d", a, x, y))
		coords[a] = { x, y }
		table.remove(instructions, index)
		index = 1
		goto continue
	end

	local a, x, y, b = instruction:match("(%a+) is (%+?%-?%d+),(%+?%-?%d+) from (%a+)")
	if y then
		if coords[b] ~= nil then
			x = tonumber(x) + coords[b][1]
			y = tonumber(y) + coords[b][2]
			print(string.format("%s -> %d, %d", a, x, y))
			coords[a] = { x, y }
			table.remove(instructions, index)
			index = 1
			goto continue
		end
		-- otherwise just keep going, this is not resolvable at the moment
	end

	local a, b, c = instruction:match("(%a+) is between (%a+) and (%a+)")
	if c then
		if coords[b] ~= nil and coords[c] ~= nil then
			local x = math.floor((coords[b][1] + coords[c][1]) / 2)
			local y = math.floor((coords[b][2] + coords[c][2]) / 2)
			print(string.format("%s -> %d, %d", a, x, y))
			coords[a] = { x, y }
			table.remove(instructions, index)
			index = 1
			goto continue
		end
		-- otherwise just keep going, this is not resolvable at the moment
	end

	index = index + 1
	if index > #instructions then break end
	::continue::
end

print(inspect(coords))
print(inspect(coords.SHOVEL))

print("Instructions")
for k, v in pairs(instructions) do
	print(v)
end

for k, v in pairs(coords) do
	io.write(string.format([[<circle style="fill:#ff0000" cx="%d" cy="%d" r="10"/>]], v[1], v[2]))
end

io.write("</svg>")
