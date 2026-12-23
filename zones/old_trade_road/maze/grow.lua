-- The corn maze's generator (design/corn_maze.md, section 4): a seed in, a maze out. It makes no
-- game calls, so plain Lua can run it:
--
--   local grow = require('zones.old_trade_road.maze.grow')
--   local maze = grow.maze(7)             -- all at once
--   local g = grow.start(7)               -- or a slice at a time, for a hook's budget:
--   while not g.maze and not g.failed do grow.step(g) end
--
-- A maze is { seed, heart, rooms, secrets }:
--   heart    the section the heart is in: 'SW', 'SE', 'NW' or 'NE'
--   rooms    every room in use but the lane's: { x, y, section, kind, exits, camp }
--     kind   'main' (a section's path to its centre cell), 'branch', 'centre' or 'heart'
--     exits  its open ways inside the maze, as 'n,e'
--     camp   0 none, 1 a goblin camp, 2 a camp with a warlock
--   secrets  { x, y, direction ('n' or 'e'), section_a, section_b }: from section_a's room
--            at x,y that way into section_b's
--
-- The same seed gives the same maze on every machine: the random numbers are its own, and
-- nothing is done in the order of a table's keys.

local M = {}

M.SIZE = 20
M.SECTIONS = { 'SW', 'SE', 'NW', 'NE' }
-- each section's way in, beside the lane's corner, and its centre cell
M.ENTRANCE = { SW = { 1, 1 }, SE = { 18, 1 }, NW = { 1, 18 }, NE = { 18, 18 } }
M.CENTRE = { SW = { 9, 9 }, SE = { 10, 9 }, NW = { 9, 10 }, NE = { 10, 10 } }
-- the sections side by side
M.NEIGHBOURS = { { 'NW', 'NE' }, { 'NE', 'SE' }, { 'SE', 'SW' }, { 'SW', 'NW' } }

local TRIES = 60                          -- whole mazes begun before giving up
local PATH_TRIES = 200                    -- for one main path
local PATH_MIN, PATH_MAX = 24, 40         -- its rooms
local LEG_MIN, LEG_MAX = 2, 5             -- the steps of a leg, drunk or sober
local BRANCH_MIN, BRANCH_MAX = 3, 9       -- a false branch's rooms
local BRANCHES_MIN, BRANCHES_MAX = 4, 5   -- how many a section wants
local BRANCHES_LEAST = 3                  -- and does with
local STRAY = 2                           -- cells a path may stray over the line
local STRAY_COST = 4                      -- what each costs the sober walker
local SECRET_PCT, SECRETS_MAX = 25, 4     -- for each two neighbouring sections
local CAMPS_MIN, CAMPS_MAX = 27, 30
local ENDS_MIN = 9                        -- dead ends a maze must have

local N = M.SIZE
-- a cell is one number, y * N + x. The four ways, and each one's way back
local WAYS = { { 'n', N, 's' }, { 's', -N, 'n' }, { 'e', 1, 'w' }, { 'w', -1, 'e' } }
M.STEP = { n = { 0, 1 }, s = { 0, -1 }, e = { 1, 0 }, w = { -1, 0 } }
M.BACK = { n = 's', s = 'n', e = 'w', w = 'e' }

local function cell(at) return at[2] * N + at[1] end
local function xy(c) return c % N, c // N end
M.cell = function(x, y) return y * N + x end

local ENTRANCES, CENTRES = {}, {}
for _, q in ipairs(M.SECTIONS) do
  ENTRANCES[cell(M.ENTRANCE[q])] = true
  CENTRES[cell(M.CENTRE[q])] = true
end

-- ---------------------------------------------------------------- random numbers

-- splitmix64, so a seed means the same maze everywhere and the game's own dice aren't touched
local function dice(seed)
  local s = seed
  return function(lo, hi)
    s = s + 0x9E3779B97F4A7C15
    local z = s
    z = (z ~ (z >> 30)) * 0xBF58476D1CE4E5B9
    z = (z ~ (z >> 27)) * 0x94D049BB133111EB
    z = z ~ (z >> 31)
    return lo + (z >> 1) % (hi - lo + 1)
  end
end

local function shuffle(roll, list)
  for i = #list, 2, -1 do
    local j = roll(1, i)
    list[i], list[j] = list[j], list[i]
  end
  return list
end

-- ---------------------------------------------------------------- the cells a path may use

-- How many cells `c` is over the line of section `q`.
local function over(q, c)
  local x, y = xy(c)
  local ox = q:sub(2, 2) == 'W' and x - 9 or 10 - x
  local oy = q:sub(1, 1) == 'S' and y - 9 or 10 - y
  return math.max(0, ox) + math.max(0, oy)
end

-- For each section, its cost by cell: nil where it may never go. The lane is never used, and
-- nobody's centre cell but as the end of its own path (or one that came early walls it in).
local STRAYS = {}
for _, q in ipairs(M.SECTIONS) do
  local t = {}
  for y = 1, N - 2 do
    for x = 1, N - 2 do
      local c = y * N + x
      local o = over(q, c)
      if o <= STRAY and not CENTRES[c] then t[c] = o end
    end
  end
  STRAYS[q] = t
end

-- ---------------------------------------------------------------- the sober leg: A*

-- The way from `from` to `goal` through cells `may` allows and `used` hasn't, or nil. The
-- queue is a binary heap of one number an entry: the estimate, the cost so far, the cell.
local function sober(may, used, extra, from, goal)
  local gx, gy = xy(goal)
  local heap, size = {}, 0
  local function push(v)
    size = size + 1
    local i = size
    while i > 1 do
      local up = i // 2
      if heap[up] <= v then break end
      heap[i] = heap[up]
      i = up
    end
    heap[i] = v
  end
  local function pop()
    local top, v = heap[1], heap[size]
    size = size - 1
    local i = 1
    while true do
      local kid = i * 2
      if kid > size then break end
      if kid < size and heap[kid + 1] < heap[kid] then kid = kid + 1 end
      if heap[kid] >= v then break end
      heap[i] = heap[kid]
      i = kid
    end
    heap[i] = v
    return top
  end
  local function entry(d, c)
    local x, y = xy(c)
    return ((d + math.abs(x - gx) + math.abs(y - gy)) << 32) | (d << 16) | c
  end
  local best, came = { [from] = 0 }, {}
  push(entry(0, from))
  while size > 0 do
    local top = pop()
    local d, c = (top >> 16) & 0xFFFF, top & 0xFFFF
    if c == goal then
      local way = {}
      while c ~= from do
        table.insert(way, 1, c)
        c = came[c]
      end
      return way
    end
    if d == best[c] then
      for i = 1, 4 do
        local n = c + WAYS[i][2]
        local stray = n == goal and 0 or may[n]
        if stray and not used[n] then
          local nd = d + 1 + extra[n] + STRAY_COST * stray
          if best[n] == nil or nd < best[n] then
            best[n], came[n] = nd, c
            push(entry(nd, n))
          end
        end
      end
    end
  end
end

-- ---------------------------------------------------------------- the paths

-- One try at section `q`'s main path: a list of cells, or nil.
local function main_path(roll, q, taken)
  local may, goal = STRAYS[q], cell(M.CENTRE[q])
  -- 0 to 3 more a cell, so even the sober legs wander
  local extra = { [goal] = 0 }
  for c = 0, N * N - 1 do
    if may[c] then extra[c] = roll(0, 3) end
  end
  local here = cell(M.ENTRANCE[q])
  local path = { here }
  local used = {}
  for c in pairs(taken) do used[c] = true end
  used[here] = true
  local function step(c)
    here = c
    path[#path + 1] = c
    used[c] = true
  end
  while #path <= PATH_MAX do
    -- drunk: anywhere unused, less gladly over the line
    for _ = 1, roll(LEG_MIN, LEG_MAX) do
      local open, total = {}, 0
      for i = 1, 4 do
        local n = here + WAYS[i][2]
        if may[n] and not used[n] then
          -- 1, 1/4 or 1/7
          local w = 28 // (1 + 3 * may[n])
          open[#open + 1] = { n, w }
          total = total + w
        end
      end
      if total == 0 then break end
      local r = roll(1, total)
      for _, o in ipairs(open) do
        r = r - o[2]
        if r <= 0 then
          step(o[1])
          break
        end
      end
    end
    -- sober: the first steps of the best way there
    local way = sober(may, used, extra, here, goal)
    if not way then return nil end
    for i = 1, math.min(#way, roll(LEG_MIN, LEG_MAX)) do step(way[i]) end
    if here == goal then break end
  end
  if here == goal and #path >= PATH_MIN and #path <= PATH_MAX then return path end
end

local function join(ways, a, b)
  for i = 1, 4 do
    if a + WAYS[i][2] == b then
      ways[a] = ways[a] or {}
      ways[b] = ways[b] or {}
      ways[a][WAYS[i][1]], ways[b][WAYS[i][3]] = true, true
    end
  end
end

-- Section `q`'s false branches, from its main path. Returns their ends, or nil with too few.
local function branches(roll, q, g)
  local may, main = STRAYS[q], g.mains[q]
  local want, ends = roll(BRANCHES_MIN, BRANCHES_MAX), {}
  for _ = 1, 80 do
    if #ends == want then break end
    -- not from the way in, nor from beside the centre
    local here = main[roll(3, #main - 2)]
    local branch, mine = { here }, {}
    local long = roll(BRANCH_MIN, BRANCH_MAX)
    while #branch <= long do
      local open = {}
      for i = 1, 4 do
        local n = here + WAYS[i][2]
        if may[n] and not g.owner[n] and not mine[n] then open[#open + 1] = n end
      end
      if #open == 0 then break end
      here = open[roll(1, #open)]
      branch[#branch + 1] = here
      mine[here] = true
    end
    if #branch > BRANCH_MIN then
      for i = 2, #branch do
        g.owner[branch[i]], g.kind[branch[i]] = q, 'branch'
        join(g.ways, branch[i - 1], branch[i])
      end
      ends[#ends + 1] = here
    end
  end
  return #ends >= BRANCHES_LEAST and ends or nil
end

-- ---------------------------------------------------------------- what's put in it

-- The secret paths: where rooms of two neighbouring sections lie side by side. Nil when a pair
-- has no such place, since the Bull must be able to cross.
local function secrets(roll, g)
  local out = {}
  for _, pair in ipairs(M.NEIGHBOURS) do
    local a, b = pair[1], pair[2]
    local places = {}
    for c = 0, N * N - 1 do
      local mine = g.owner[c]
      if (mine == a or mine == b) and not ENTRANCES[c] and not CENTRES[c] then
        for _, way in ipairs({ WAYS[1], WAYS[3] }) do
          local n = c + way[2]
          local other = g.owner[n]
          if (other == a or other == b) and other ~= mine and not ENTRANCES[n] and not CENTRES[n] then
            local x, y = xy(c)
            places[#places + 1] = { x = x, y = y, direction = way[1], section_a = mine, section_b = other }
          end
        end
      end
    end
    if #places == 0 then return nil end
    local chosen = {}
    for _, p in ipairs(places) do
      if roll(1, 100) <= SECRET_PCT then chosen[#chosen + 1] = p end
    end
    if #chosen == 0 then chosen[1] = places[roll(1, #places)] end
    -- too many: any of them, not the ones furthest south
    shuffle(roll, chosen)
    for i = 1, math.min(#chosen, SECRETS_MAX) do out[#out + 1] = chosen[i] end
  end
  return out
end

-- The camps, shared out evenly among the sections: first in the dead ends of the false branches,
-- then anywhere on a branch or a main path. No open way joins two camps, and none is in a section's
-- way in or its centre, or one step from either.
-- Returns camp by cell, 1 or, for one in three of them, 2 (a warlock's).
local function camps(roll, g)
  local places, no = {}, {}
  -- calls f with each cell an open way joins to `c`
  local function beside(c, f)
    for i = 1, 4 do
      if g.ways[c][WAYS[i][1]] then f(c + WAYS[i][2]) end
    end
  end
  local function shut(c) no[c] = true end
  for i, q in ipairs(M.SECTIONS) do
    for _, c in ipairs({ cell(M.ENTRANCE[q]), cell(M.CENTRE[q]) }) do
      shut(c)
      beside(c, shut)
    end
    local ends, rest, is_end = shuffle(roll, g.ends[q]), {}, {}
    for _, c in ipairs(ends) do is_end[c] = true end
    for c = 0, N * N - 1 do
      if g.owner[c] == q and not is_end[c] then rest[#rest + 1] = c end
    end
    shuffle(roll, rest)
    places[i] = table.move(rest, 1, #rest, #ends + 1, ends)
  end
  local want, list, at = roll(CAMPS_MIN, CAMPS_MAX), {}, { 1, 1, 1, 1 }
  -- a camp a section, round and round, in a random order so none always has the odd ones
  local order, placed = shuffle(roll, { 1, 2, 3, 4 }), true
  while #list < want and placed do
    placed = false
    for _, i in ipairs(order) do
      while places[i][at[i]] and no[places[i][at[i]]] do at[i] = at[i] + 1 end
      local c = places[i][at[i]]
      if c and #list < want then
        list[#list + 1], placed = c, true
        shut(c)
        beside(c, shut)
      end
    end
  end
  if #list < CAMPS_MIN then return nil end
  shuffle(roll, list)
  local out = {}
  for i, c in ipairs(list) do out[c] = i <= (#list + 1) // 3 and 2 or 1 end
  return out
end

local function finish(g)
  local hidden = secrets(g.roll, g)
  local camp = hidden and camps(g.roll, g)
  if not camp then return nil end
  local heart = M.SECTIONS[g.roll(1, 4)]
  local maze = { seed = g.seed, heart = heart, rooms = {}, secrets = hidden }
  for c = 0, N * N - 1 do
    local q = g.owner[c]
    if q then
      local x, y = xy(c)
      local exits = {}
      for i = 1, 4 do
        if g.ways[c][WAYS[i][1]] then exits[#exits + 1] = WAYS[i][1] end
      end
      maze.rooms[#maze.rooms + 1] = { x = x, y = y, section = q,
        kind = CENTRES[c] and (q == heart and 'heart' or 'centre') or g.kind[c],
        exits = table.concat(exits, ','), camp = camp[c] or 0 }
    end
  end
  return maze
end

-- ---------------------------------------------------------------- a maze that holds up

-- Whether a maze can be used, grown or read back from the pack's tables: true, or false and
-- what's wrong with it.
function M.check(maze)
  local at, first, count = {}, {}, {}
  for _, r in ipairs(maze.rooms) do
    local c = M.cell(r.x, r.y)
    if at[c] then return false, ('%d,%d is there twice'):format(r.x, r.y) end
    if r.x < 1 or r.y < 1 or r.x > N - 2 or r.y > N - 2 then
      return false, ('%d,%d is not inside'):format(r.x, r.y)
    end
    if not M.ENTRANCE[r.section] then return false, ('no section %s'):format(r.section) end
    at[c] = r
    count[r.section] = (count[r.section] or 0) + 1
  end
  -- every room reached from its section's way in, once: a tree
  local ends, hearts, camp_count = 0, 0, 0
  for _, q in ipairs(M.SECTIONS) do
    local start = cell(M.ENTRANCE[q])
    if not at[start] or at[start].section ~= q then return false, q .. ' has no way in' end
    local centre = at[cell(M.CENTRE[q])]
    local kind = q == maze.heart and 'heart' or 'centre'
    if not centre or centre.section ~= q or centre.kind ~= kind then
      return false, ('%s has no %s'):format(q, kind)
    end
    local seen, list, joins = { [start] = true }, { start }, 0
    local i = 1
    while list[i] do
      local c = list[i]
      local ways = 0
      for way in at[c].exits:gmatch('%a') do
        local step, there = M.STEP[way], nil
        if step then there = c + step[2] * N + step[1] end
        local o = there and at[there]
        if not o or not o.exits:find(M.BACK[way], 1, true) then
          return false, ('%d,%d has no way %s'):format(at[c].x, at[c].y, way)
        end
        if o.section ~= q then return false, ('%s and %s are joined'):format(q, o.section) end
        ways = ways + 1
        joins = joins + 1
        if not seen[there] then
          seen[there] = true
          list[#list + 1] = there
        end
      end
      if ways == 1 and at[c].kind == 'branch' then ends = ends + 1 end
      if at[c].kind == 'heart' then
        hearts = hearts + 1
        if ways ~= 1 then return false, 'the heart has more than one way in' end
      end
      if at[c].camp > 0 then camp_count = camp_count + 1 end
      i = i + 1
    end
    if #list ~= count[q] then return false, ('part of %s is cut off'):format(q) end
    if joins // 2 ~= #list - 1 then return false, ('%s has a loop'):format(q) end
    first[q] = true
  end
  if hearts ~= 1 then return false, 'there is one heart' end
  if ends < ENDS_MIN then return false, ('only %d dead ends'):format(ends) end
  if camp_count < CAMPS_MIN then return false, ('only %d camps'):format(camp_count) end
  -- a way for the Bull between each two neighbours
  local joined = {}
  for _, s in ipairs(maze.secrets) do
    local step = M.STEP[s.direction]
    local a = at[M.cell(s.x, s.y)]
    local b = step and at[M.cell(s.x + step[1], s.y + step[2])]
    if not a or not b or a.section ~= s.section_a or b.section ~= s.section_b then
      return false, ('the secret path at %d,%d joins nothing'):format(s.x, s.y)
    end
    joined[s.section_a .. s.section_b], joined[s.section_b .. s.section_a] = true, true
  end
  for _, pair in ipairs(M.NEIGHBOURS) do
    if not joined[pair[1] .. pair[2]] then
      return false, ('no secret path between %s and %s'):format(pair[1], pair[2])
    end
  end
  return true
end

-- ---------------------------------------------------------------- a slice at a time

local function begin(g)
  g.tries = g.tries + 1
  if g.tries > TRIES then
    g.failed = true
    return
  end
  g.owner, g.kind, g.ways, g.mains, g.ends = {}, {}, {}, {}, {}
  g.order = shuffle(g.roll, { table.unpack(M.SECTIONS) })
  g.at, g.phase, g.path_tries = 1, 'main', 0
end

-- A maze begun from `seed`, a whole number. grow.step does the work.
function M.start(seed)
  if math.type(seed) ~= 'integer' then error('grow.start(seed): a whole number', 2) end
  local g = { seed = seed, roll = dice(seed), tries = 0 }
  begin(g)
  return g
end

-- One slice: a try at one path, one section's branches, or the finish. When it's done,
-- `g.maze` is the maze, or `g.failed` is true. Small enough for one hook's budget.
function M.step(g)
  if g.maze or g.failed then return end
  local q = g.order[g.at]
  if g.phase == 'main' then
    local path = main_path(g.roll, q, g.owner)
    if not path then
      g.path_tries = g.path_tries + 1
      if g.path_tries >= PATH_TRIES then begin(g) end
      return
    end
    g.mains[q], g.path_tries = path, 0
    for i, c in ipairs(path) do
      g.owner[c], g.kind[c] = q, 'main'
      if i > 1 then join(g.ways, path[i - 1], c) end
    end
    g.at = g.at + 1
    if g.at > 4 then g.at, g.phase = 1, 'branches' end
  elseif g.phase == 'branches' then
    g.ends[q] = branches(g.roll, q, g)
    if not g.ends[q] then return begin(g) end
    g.at = g.at + 1
    if g.at > 4 then g.phase = 'finish' end
  else
    local maze = finish(g)
    if maze and M.check(maze) then
      maze.tries = g.tries
      g.maze = maze
    else
      begin(g)
    end
  end
end

-- A maze from `seed` all at once, or nil if 60 tries give none.
function M.maze(seed)
  local g = M.start(seed)
  while not g.maze and not g.failed do M.step(g) end
  return g.maze
end

-- ---------------------------------------------------------------- the map, for a sysop

-- The maze as lines of text, 39 wide. `marks` puts a letter of the caller's on a cell
-- ({ [grow.cell(x, y)] = 'B' }), and `active(secret)` says which secret paths show as open.
--   + the lane   # a main path   . a false branch   o a centre cell   H the heart
--   E a way in   C a camp   W a camp with a warlock   ~ a secret path   = an active one
function M.draw(maze, marks, active)
  marks = marks or {}
  local mark, east, north = {}, {}, {}
  local shown = { main = '#', branch = '.', centre = 'o', heart = 'H' }
  for _, r in ipairs(maze.rooms) do
    local c = M.cell(r.x, r.y)
    mark[c] = ENTRANCES[c] and 'E' or r.camp == 2 and 'W' or r.camp == 1 and 'C' or shown[r.kind]
    if r.exits:find('e', 1, true) then east[c] = '-' end
    if r.exits:find('n', 1, true) then north[c] = '|' end
  end
  for _, s in ipairs(maze.secrets) do
    local c = M.cell(s.x, s.y)
    local sign = active and active(s) and '=' or '~'
    if s.direction == 'e' then east[c] = sign else north[c] = sign end
  end
  for i = 0, N - 1 do
    for _, c in ipairs({ i, (N - 1) * N + i, i * N, i * N + N - 1 }) do mark[c] = '+' end
    if i < N - 1 then
      east[i], east[(N - 1) * N + i] = '-', '-'
      north[i * N], north[i * N + N - 1] = '|', '|'
    end
  end
  local lines = {}
  for y = N - 1, 0, -1 do
    local row, below = {}, {}
    for x = 0, N - 1 do
      local c = y * N + x
      row[#row + 1] = marks[c] or mark[c] or ' '
      if x < N - 1 then row[#row + 1] = east[c] or ' ' end
      if y > 0 then
        below[#below + 1] = north[c - N] or ' '
        if x < N - 1 then below[#below + 1] = ' ' end
      end
    end
    lines[#lines + 1] = table.concat(row)
    if y > 0 then lines[#lines + 1] = table.concat(below) end
  end
  return lines
end

return M
