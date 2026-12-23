-- The corn maze east of Olgam's farm (design/corn_maze.md): its rooms, the tables it's kept in,
-- when it's grown again, `sys otr`, and characters who logged off inside. maze/grow.lua grows it.
--
-- The rooms' exits come from the pack's own tables, read as they were at the server's start
-- (sm.store(...):at_start()), so they stay put for a whole run. The next maze is grown and stored
-- while the game runs, a slice a tick, and is laid out at the next start.
--
-- Returns the maze in play and define(), which old_trade_road.lua calls once the road's rooms
-- are defined. (Asking for a room's number before then would give the maze the map's lowest
-- numbers, the road's own.)

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local grow = sm.require('packs.old_trade_road.maze.grow')
local goblins = sm.require('packs.old_trade_road.maze.goblins')
local secrets = sm.require('packs.old_trade_road.maze.secrets')
local heart = sm.require('packs.old_trade_road.maze.heart')

local S = sm.settings()
if type(S) ~= 'table' then S = { maze_rebuild_starts = 6 } end  -- mock_sm has no settings
local EVERY = S.maze_rebuild_starts
if math.type(EVERY) ~= 'integer' or EVERY < 0 then
  error('old_trade_road: settings.maze_rebuild_starts must be a whole number, 0 (never) or more', 0)
end

local M = {}

M.MAP = sm.id.map('old_trade_road')
M.NAME = 'The Cornfield Maze'
local ROOM_ID = 'olgam_cornfield_maze_%d_%d'
local OUTSIDE = 'olgam_farmstead_cornfield_entrance'
-- the very first maze, before any is stored
local FIRST_SEED = 7
-- the slices of growing done in one medium tick: each is under 100,000 instructions
local SLICES = 6

local mazes, maze_rooms, maze_secrets = sm.store('maze'), sm.store('maze_rooms'), sm.store('maze_secrets')
local starts = sm.store('maze_starts')

-- ---------------------------------------------------------------- the maze in play

-- The rows of maze `id` as grow.lua's maze, or nil and what's wrong. `rooms` and `secrets` are
-- lists of rows, any maze's.
local function assemble(row, rooms, secrets)
  local maze = { id = row.id, seed = row.seed, heart = row.heart, grown_at = row.grown_at,
    rooms = {}, secrets = {} }
  for _, r in ipairs(rooms) do
    if r.maze == row.id then maze.rooms[#maze.rooms + 1] = r end
  end
  for _, s in ipairs(secrets) do
    if s.maze == row.id then maze.secrets[#maze.secrets + 1] = s end
  end
  if #maze.rooms ~= row.rooms or #maze.secrets ~= row.secrets then
    return nil, 'some of its rows are missing'
  end
  local ok, why = grow.check(maze)
  if not ok then return nil, why end
  return maze
end

local function lay()
  local rows = mazes:at_start()
  local rooms, secrets = maze_rooms:at_start(), maze_secrets:at_start()
  -- the next one if it's waiting, else the present one; the newest first, should there be two
  table.sort(rows, function(a, b) return a.id > b.id end)
  local bad = {}
  for _, state in ipairs({ 'next', 'now' }) do
    for _, row in ipairs(rows) do
      if row.state == state then
        local maze, why = assemble(row, rooms, secrets)
        if maze then return maze, state, bad end
        bad[#bad + 1] = ('maze %d (%s) not used: %s'):format(row.id, state, why)
      end
    end
  end
  local maze = grow.maze(FIRST_SEED)
  maze.id = rows[1] and rows[1].id + 1 or 1
  return maze, 'first', bad
end

local at_start = starts:at_start()[1] or { start_no = 0, present = 0 }
-- This start's number, the same however often the scripts are loaded again in one run.
M.START = at_start.start_no + 1
local came, trouble
M.maze, came, trouble = lay()

-- The room of a cell: its name, and once define() has run its number, and the cell of a number.
function M.id(x, y) return ROOM_ID:format(x, y) end
M.number = {}
M.cell_of = {}
-- The maze's rooms by cell (grow.cell), but the lane's.
M.at = {}
for _, r in ipairs(M.maze.rooms) do M.at[grow.cell(r.x, r.y)] = r end

-- ---------------------------------------------------------------- the rooms

local FIELD = {
  [[Corn stands on every side, half again as tall as a man, its dead leaves hissing against each
    other. The ground is trodden to dust, and the sky is a pale strip overhead.]],
  [[The rows have closed in here until the stalks brush both your shoulders. Something heavy has
    come this way: the stems are snapped at the height of a man's chest.]],
  [[Rotten cobs squash underfoot, and the reek of them, sweet and sour like spilled beer, is enough
    to make your eyes water. Flies crawl over everything.]],
  [[The corn leans together overhead and shuts out most of the light. Crows shift about in it
    somewhere close, but you can't see one.]],
  [[Hoofprints as wide as a dinner plate wander from one side of the way to the other, as if whatever
    made them could hardly stand. The corn is flattened where it fell.]],
  [[A scarecrow's post leans out of the corn here with nothing on it but a twist of wire. The stalks
    rustle, though there isn't any wind.]],
}
local LANE = {
  [[A strip of bare ground as wide as a cart runs along the edge of the field. On one side is a fence
    of split rails, and on the other the corn, thick as a hedge.]],
  [[Cart ruts run between the field's rail fence and the corn, baked hard and grown over with weeds.
    Now and then something moves among the stalks, keeping pace with you.]],
}
local CAMP = [[The stalks have been hacked down around a cold cookfire, and gnawed bones and cow
  hide lie about.]]
local WALL = [[Corn grows here as thick as a wall.]]

-- the exits' sentence for each
local WAYS = { inside = ' The way %s to the %s.', lane = ' The lane %s to the %s.' }
local LONG = { n = rb.N, s = rb.S, e = rb.E, w = rb.W }

local function describe(text, detail, sentence, exits)
  return rb.build_room_desc{ room_desc = text, adder_detail = detail, directions_out = exits,
    verb_list = { 'leads', 'splits, going' }, room_exit_desc = sentence,
    room_exit_addt_final = ' and the %s' }
end

-- Which of `list` a room is given: the seed's doing, so a maze reads the same every start.
local function dealt(list, x, y)
  local h = (M.maze.seed + 1) * 2654435761 + grow.cell(x, y) * 40503
  return list[(h ~ (h >> 13)) % #list + 1]
end

-- What the lane's room at x,y leads to: { direction = room }, and the directions in order.
local function lane_exits(x, y)
  local last = grow.SIZE - 1
  local exits, order = {}, {}
  local function add(dir, to)
    exits[dir] = to
    order[#order + 1] = dir
  end
  if (x == 0 or x == last) and y < last then add(rb.N, M.id(x, y + 1)) end
  if (x == 0 or x == last) and y > 0 then add(rb.S, M.id(x, y - 1)) end
  if (y == 0 or y == last) and x < last then add(rb.E, M.id(x + 1, y)) end
  if (y == 0 or y == last) and x > 0 then add(rb.W, M.id(x - 1, y)) end
  -- the corners: the gaps into the corn, and the way out to the farm
  for _, corner in ipairs({ { 0, 0, rb.NE, 'SW' }, { last, 0, rb.NW, 'SE' }, { 0, last, rb.SE, 'NW' },
      { last, last, rb.SW, 'NE' } }) do
    if x == corner[1] and y == corner[2] then add(corner[3], M.id(table.unpack(grow.ENTRANCE[corner[4]]))) end
  end
  if x == 0 and y == 0 then add(rb.W, OUTSIDE) end
  return exits, order
end

-- What the maze's room `r` leads to.
local function inside_exits(r)
  local exits, order = {}, {}
  for way in r.exits:gmatch('%a') do
    local step = grow.STEP[way]
    exits[LONG[way]] = M.id(r.x + step[1], r.y + step[2])
    order[#order + 1] = LONG[way]
  end
  local entrance = grow.ENTRANCE[r.section]
  if r.x == entrance[1] and r.y == entrance[2] then
    -- back to the lane's corner
    local last = grow.SIZE - 1
    local dir = (r.section:sub(1, 1) == 'S' and 'south' or 'north')
      .. (r.section:sub(2, 2) == 'W' and 'west' or 'east')
    exits[dir] = M.id(r.x == 1 and 0 or last, r.y == 1 and 0 or last)
    order[#order + 1] = dir
  end
  return exits, order
end

-- The way from room `r` into the heart, if it has one: { [direction] = room }.
local function ways_to_heart(r)
  local out = {}
  for way in r.exits:gmatch('%a') do
    local x, y = r.x + grow.STEP[way][1], r.y + grow.STEP[way][2]
    if M.at[grow.cell(x, y)].kind == 'heart' then out[LONG[way]] = M.id(x, y) end
  end
  return out
end

-- [cell] = { [direction] = { to, secret } }: both sides of each secret path.
local secret_ways = {}
for _, s in ipairs(M.maze.secrets) do
  local step = grow.STEP[s.direction]
  local x, y = s.x + step[1], s.y + step[2]
  local a, b = grow.cell(s.x, s.y), grow.cell(x, y)
  secret_ways[a], secret_ways[b] = secret_ways[a] or {}, secret_ways[b] or {}
  secret_ways[a][LONG[s.direction]] = { to = M.id(x, y), secret = s }
  secret_ways[b][LONG[grow.BACK[s.direction]]] = { to = M.id(s.x, s.y), secret = s }
end

-- One cell's room. A cell the maze doesn't use is a room all the same, so the rooms' numbers
-- never change: nothing leads to it, and nothing spawns in it.
local function room_def(x, y)
  local def = { id = M.id(x, y), map = M.MAP, name = M.NAME, exits = {} }
  local r, last = M.at[grow.cell(x, y)], grow.SIZE - 1
  local lane = x == 0 or y == 0 or x == last or y == last
  if not r and not lane then
    def.desc = WALL
    return def
  end
  local order
  if lane then
    def.exits, order = lane_exits(x, y)
    def.desc = describe(dealt(LANE, x, y), nil, WAYS.lane, order)
  else
    def.exits, order = inside_exits(r)
    local text, detail = dealt(FIELD, x, y), r.camp > 0 and CAMP or nil
    if r.kind == 'heart' then text = heart.TEXT end
    for dir, to in pairs(ways_to_heart(r)) do
      def.exits[dir], detail = heart.door(to), heart.DOOR_TEXT
    end
    def.desc = describe(text, detail, WAYS.inside, order)
  end
  for k, v in pairs(goblins.spawn) do def[k] = v end
  if r and r.camp > 0 then goblins.camp_def(def) end
  if r and r.kind == 'heart' then heart.room_def(def) end
  for dir, way in pairs(secret_ways[grow.cell(x, y)] or {}) do
    -- the description says nothing of them
    def.exits[dir] = { to = way.to, type = 'hidden', search = true, on = secrets.hooks(way.secret) }
  end
  return def
end

function M.define()
  for y = 0, grow.SIZE - 1 do
    for x = 0, grow.SIZE - 1 do
      sm.define.room(room_def(x, y))
      local c = grow.cell(x, y)
      M.number[c] = sm.id.room(M.id(x, y), M.MAP)
      M.cell_of[M.number[c]] = c
      if M.at[c] and M.at[c].kind == 'heart' then heart.settle(M.number[c]) end
      if M.at[c] and M.at[c].camp > 0 then goblins.settle(M.number[c], M.at[c].camp == 2) end
    end
  end
  for _, r in ipairs(M.maze.rooms) do
    if r.kind == 'heart' then heart.define_pit(M.id(r.x, r.y)) end
  end
end

-- ---------------------------------------------------------------- the next maze

local growing      -- grow.lua's slice-at-a-time maze, while the next is being grown

local function log(line, ...) sm.debug_write('maze', line:format(...)) end

local function count() return starts:get(1) end

local function change_count(fields)
  local row = count()
  for k, v in pairs(fields) do row[k] = v end
  starts:put(row)
end

-- The row of the maze waiting for a restart, or nil.
local function waiting()
  for id, row in mazes:rows() do
    if row.state == 'next' and id ~= M.maze.id then return row end
  end
end

local function store(maze, id, state)
  for _, r in ipairs(maze.rooms) do
    maze_rooms:put{ maze = id, x = r.x, y = r.y, section = r.section, kind = r.kind,
      exits = r.exits, camp = r.camp }
  end
  for _, s in ipairs(maze.secrets) do
    maze_secrets:put{ maze = id, x = s.x, y = s.y, direction = s.direction,
      section_a = s.section_a, section_b = s.section_b }
  end
  mazes:put{ id = id, state = state, seed = maze.seed, grown_at = maze.grown_at or sm.now(),
    heart = maze.heart, rooms = #maze.rooms, secrets = #maze.secrets }
end

-- Forgets every maze but those in `keep`, and any rows left without one.
local function forget_but(keep)
  for _, s in ipairs({ mazes, maze_rooms, maze_secrets }) do
    local gone = {}
    for key in s:rows() do
      local id = type(key) == 'table' and key[1] or key
      if not keep[id] then gone[#gone + 1] = key end
    end
    for _, key in ipairs(gone) do
      if type(key) == 'table' then s:delete(table.unpack(key)) else s:delete(key) end
    end
  end
end

-- The starts the present maze has left before a new one is grown, or nil for never.
local function starts_left()
  if EVERY == 0 then return nil end
  return math.max(0, EVERY - count().present)
end

local function begin_growing()
  local seed = math.random(1, 0x7FFFFFFF)
  growing = grow.start(seed)
  log('growing the next maze from seed %d', seed)
end

-- What stood in the old maze where the new one has only corn, and in its heart. The Bull is his own
-- file's concern.
local function clear_the_corn()
  for cell, room in pairs(M.number) do
    local x, y = cell % grow.SIZE, cell // grow.SIZE
    local lane = x == 0 or y == 0 or x == grow.SIZE - 1 or y == grow.SIZE - 1
    -- a centre too: the old maze may have had its heart there, with the war-shaman in it
    local r = M.at[cell]
    if (not r and not lane) or (r and r.kind == 'centre') then
      for _, m in ipairs(sm.room.monsters(M.MAP, room)) do m:despawn('the maze has grown over it') end
    end
  end
end

-- Once a start, and again after a script reload, when it finds its work done.
local function begin_run()
  for _, line in ipairs(trouble) do log('%s', line) end
  local row = count()
  if not row or row.start_no ~= M.START then
    -- a sysop's wish the last run had no time for is kept
    starts:put{ id = 1, start_no = M.START, present = came == 'now' and at_start.present + 1 or 1,
      wanted = came ~= 'next' and at_start.wanted or false, held = at_start.held or 0 }
    log('start %d: maze %d (%s), seed %d', M.START, M.maze.id, came, M.maze.seed)
  end
  local mine = mazes:get(M.maze.id)
  if not mine then
    store(M.maze, M.maze.id, 'now')
  elseif mine.state ~= 'now' then
    mine.state = 'now'
    mazes:put(mine)
  end
  -- 'first' too: it may take the place of one that wasn't fit to use
  if came ~= 'now' then clear_the_corn() end
  heart.sweep()
  M.maze.grown_at = mazes:get(M.maze.id).grown_at
  -- what was there at the start and isn't this maze has had its day; one grown since stays
  local keep, old = { [M.maze.id] = true }, {}
  for _, r in ipairs(mazes:at_start()) do old[r.id] = true end
  for id in mazes:rows() do
    if not old[id] then keep[id] = true end
  end
  forget_but(keep)
  row = count()
  if not waiting() and (row.wanted or (starts_left() == 0 and row.held ~= M.START)) then begin_growing() end
end

local function go_on_growing()
  for _ = 1, SLICES do
    grow.step(growing)
    if growing.failed then
      log('no maze from seed %d in 60 tries: the present one stays', growing.seed)
      growing = nil
      change_count{ wanted = false }
      return
    end
    if growing.maze then
      local id = M.maze.id
      for other in mazes:rows() do id = math.max(id, other) end
      store(growing.maze, id + 1, 'next')
      change_count{ wanted = false }
      log('maze %d is waiting for the next start: seed %d, %d rooms', id + 1, growing.seed,
        #growing.maze.rooms)
      growing = nil
      return
    end
  end
end

local begun = false
sm.on('medium_tick', function()
  if not begun then
    begun = true
    begin_run()
  elseif growing then
    go_on_growing()
  end
end)

-- ---------------------------------------------------------------- sys otr

-- What other files add to the map: marks(cells) puts letters on it, and lines(tell) tells more.
M.on_map = {}

local function show(p, maze)
  local marks, active = {}, nil
  if maze == M.maze then
    for _, part in ipairs(M.on_map) do
      if part.marks then part.marks(marks) end
      active = active or part.active
    end
  end
  for _, line in ipairs(grow.draw(maze, marks, active)) do p:tell(line) end
  p:tell('+ lane  E way in  # main path  . false branch  o centre  H heart')
  p:tell('C camp  W camp with a warlock  ~ secret path  = active secret path  B the Bull')
  p:tell(('Maze %d, seed %d, grown %d days ago: %d rooms, %d secret paths, the heart is %s.'):format(
    maze.id, maze.seed, (sm.now() - maze.grown_at) // 86400, #maze.rooms, #maze.secrets, maze.heart))
end

local function when()
  if waiting() then return 'A new maze is waiting: it comes at the next restart.' end
  if growing or count().wanted then return 'A new maze is being grown for the next restart.' end
  local left = starts_left()
  if left == nil then return 'It stays until SYS OTR REBUILD CORN-MAZE (maze_rebuild_starts is 0).' end
  -- grown during the last of them, and laid out at the one after
  return ('This is start %d of the %d it gets before a new maze.'):format(count().present, EVERY)
end

local function rebuild(p)
  if waiting() then return p:tell('There\'s a new maze waiting for the next restart already.') end
  if growing then return p:tell('A new maze is being grown already.') end
  change_count{ wanted = true, held = 0 }
  begin_growing()
  p:tell('A new corn maze is being grown. It comes at the next restart.')
  p:tell('SYS OTR CORN-MAZE NEXT shows it, and SYS OTR REBUILD CORN-MAZE CANCEL calls it off.')
end

local function cancel(p)
  if not (growing or waiting() or count().wanted) then
    return p:tell('There\'s no new corn maze to call off.')
  end
  growing = nil
  -- the present one starts over: a due maze would only be grown again
  change_count{ wanted = false, held = M.START, present = 0 }
  forget_but{ [M.maze.id] = true }
  p:tell('The new corn maze is called off. The present one stays, and its starts count from here.')
end

local function next_maze(p)
  local row = waiting()
  if not row then return p:tell(growing and 'It\'s still being grown.' or 'There\'s no new maze waiting.') end
  local rooms, secrets = {}, {}
  for _, r in maze_rooms:rows() do rooms[#rooms + 1] = r end
  for _, s in maze_secrets:rows() do secrets[#secrets + 1] = s end
  local maze, why = assemble(row, rooms, secrets)
  if not maze then return p:tell('The waiting maze can\'t be used: ' .. why) end
  show(p, maze)
end

local USAGE = { 'SYS OTR CORN-MAZE [NEXT]', 'SYS OTR REBUILD CORN-MAZE [CANCEL]' }

sm.command {
  word = 'sys', min = 3,
  allow = function(p) return p.sysop end,
  run = function(p, words)
    -- every other SYS command is the game's
    if (words[1] or ''):lower() ~= 'otr' then return false end
    local said = table.concat(words, ' ', 2):lower()
    if not begun then return p:tell('The corn maze isn\'t ready yet: try again in a moment.') end
    if said == 'corn-maze' then
      show(p, M.maze)
      for _, part in ipairs(M.on_map) do
        if part.lines then part.lines(p) end
      end
      p:tell(when())
    elseif said == 'corn-maze next' then
      next_maze(p)
    elseif said == 'rebuild corn-maze' then
      rebuild(p)
    elseif said == 'rebuild corn-maze cancel' then
      cancel(p)
    else
      for _, line in ipairs(USAGE) do p:tell(line) end
    end
  end,
}

-- ---------------------------------------------------------------- characters who logged off inside

-- A server start empties the maze: whoever logged off inside, the lane and the pit included, comes back
-- outside it. The mark they leave with says which start they were last here in. A crash leaves
-- no mark, or an old one, which means the same.
local function inside(p) return p.map == M.MAP and (M.cell_of[p.room] ~= nil or heart.is_pit(p.room)) end

sm.on('logout', function(p)
  if inside(p) then sm.saved(p).maze_start = M.START end
end)

sm.on('login', function(p)
  if not inside(p) or sm.saved(p).maze_start == M.START then return end
  if sm.room.move(M.MAP, sm.id.room(OUTSIDE, M.MAP), p) then
    p:tell('The corn has closed over the place where you slept. You find your way out to the edge of the field.')
  end
end)

return M
