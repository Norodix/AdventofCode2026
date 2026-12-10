local inspect = require("inspect")
local serpent = require("serpent/src/serpent")

if #arg < 1 then
	print("Pass input file as arg1")
	os.exit(-1)
end
io.input(arg[1])

local maps = {}
maps[1] = {}

local row = 1
for line in io.lines() do
	-- Empty line means new map
	if line == "" then
		row = 1
		maps[#maps + 1] = {}
	end
	local m = maps[#maps]
	m.tiles = m.tiles or {}
	m.robots = m.robots or {}
	m.goals = m.goals or {}
	m.tiles[row] = {}
	for c = 1, #line do
		local char = line:sub(c, c)
		if char == "@" then
			m.robots[#m.robots + 1] = { row, c }
			m.tiles[row][c] = "."
		elseif char == "S" then
			m.goals[#m.goals + 1] = { row, c }
			m.tiles[row][c] = "."
		else
			m.tiles[row][c] = char
		end
	end
	row = row + 1
end

local function append_queue(queue, distances, state, dist)
	local k = serpent.dump(state)
	if distances[k] == nil then
		-- print("Appending ", k)
		queue[#queue + 1] = k
		distances[k] = dist + 1
	else
		-- print("Not appending ", k)
	end
end

local function bfs(map)
	local queue = {}
	local distances = {}
	local key = serpent.dump(map.robots)
	distances[key] = 0
	queue[#queue + 1] = key
	local index = 1
	local goal = serpent.dump(map.goals)
	while true do
		print(index, "/", #queue)
		local state = queue[index]
		local dist = distances[state]
		if state == goal then
			return dist
		else
			-- print(state, " vs ", goal)
		end
		local k, start

		-- step right
		_, start = serpent.load(state)
		for _, robot in ipairs(start) do
			if map.tiles[robot[1]][robot[2] + 1] == "." then
				robot[2] = robot[2] + 1
			end
		end
		append_queue(queue, distances, start, dist)

		-- step left
		_, start = serpent.load(state)
		for _, robot in ipairs(start) do
			if map.tiles[robot[1]][robot[2] - 1] == "." then
				robot[2] = robot[2] - 1
			end
		end
		append_queue(queue, distances, start, dist)

		-- step up
		_, start = serpent.load(state)
		for _, robot in ipairs(start) do
			if map.tiles[robot[1] - 1][robot[2]] == "." then
				robot[1] = robot[1] - 1
			end
		end
		append_queue(queue, distances, start, dist)

		-- step down
		_, start = serpent.load(state)
		for _, robot in ipairs(start) do
			if map.tiles[robot[1] + 1][robot[2]] == "." then
				robot[1] = robot[1] + 1
			end
		end
		append_queue(queue, distances, start, dist)

		index = index + 1
	end
end


for i = 1, #maps do
	print(bfs(maps[i]))
end
