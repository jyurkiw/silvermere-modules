-- The Bull of the corn maze (design/corn_maze.md, section 7). There's one of him. He wanders one
-- section of the maze, fights for 5 to 9 combat rounds, and then staggers off to another, through a
-- secret path that his going opens.
--
-- He's always doing one of four things:
--
--   wandering     every medium tick, half the time, a step along the open paths. Every 5 to 10
--                 minutes he moves house: as staggering off, but he fights whoever he meets
--   fighting      a blow by him or at him keeps him where he is for a few seconds. Each combat round
--                 with one counts, and at the number he drew he staggers off
--   following     the tracks of somebody who carries rotten corn, once he comes across them: a step every
--                 medium tick, until he has caught them up (maze/corn.lua)
--   staggering    a step every medium tick towards a random room of a neighbouring section. He
--                 attacks nobody and stops for nobody

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local grow = sm.require('packs.old_trade_road.maze.grow')
local maze = sm.require('packs.old_trade_road.maze.maze')
local secrets = sm.require('packs.old_trade_road.maze.secrets')
local feud = sm.require('packs.old_trade_road.maze.goblins')
local corn = sm.require('packs.old_trade_road.maze.corn')
local BULL = sm.require('packs.old_trade_road.monsters.olgam_bulls').drunk_bull

local S = sm.settings()
if type(S) ~= 'table' then S = { bull_rounds_min = 5, bull_rounds_max = 9 } end  -- mock_sm has none
local ROUNDS_MIN, ROUNDS_MAX = S.bull_rounds_min, S.bull_rounds_max
if math.type(ROUNDS_MIN) ~= 'integer' or math.type(ROUNDS_MAX) ~= 'integer'
    or ROUNDS_MIN < 1 or ROUNDS_MAX < ROUNDS_MIN then
  error('old_trade_road: settings.bull_rounds_min and bull_rounds_max must be whole numbers, 1 or more, the min no more than the max', 0)
end

local MAP = maze.MAP
local STEP_PCT = 50                                 -- a step when he wanders, each medium tick
local HOLD = 2                                      -- medium ticks he stands after a blow
local HOUSE_MIN, HOUSE_MAX = 5 * 60, 10 * 60        -- seconds between moves of house
local BACK_MIN, BACK_MAX = 7 * 3600, 9 * 3600       -- seconds until he's back after his death
local WALK = { any_area = true, forced = true }     -- whatever is in the way

local bull_id        -- his id while he's alive and known
local look = true    -- look for him: a restart leaves him where he was
local going          -- { to = cell, staggering = bool }: where he's off to, or nil
local hold = 0       -- medium ticks he still stands his ground
local hit = false    -- a blow by him or at him since the last round
local last_hp        -- his hit points at the last round: a spell's damage is a blow too
local dazed = false  -- he still has a stun of his staggering to lose a round to
local fought, enough = 0, nil   -- the rounds of this fight, and how many he'll stand
local house_at = 0   -- when he next moves house

local function log(line, ...) sm.debug_write('maze', line:format(...)) end

-- ---------------------------------------------------------------- his paths

-- [cell] = { { dir, cell, secret or nil }, ... }: the ways out of each room that he may take.
-- Never the heart, and never the lane, which isn't one of maze.at's.
local ways = {}
local cells = {}     -- [section] = the cells he may be in

local function his(cell)
  local r = maze.at[cell]
  return r ~= nil and r.kind ~= 'heart'
end

for cell, r in pairs(maze.at) do
  if his(cell) then
    ways[cell] = {}
    cells[r.section] = cells[r.section] or {}
    table.insert(cells[r.section], cell)
    for dir in r.exits:gmatch('%a') do
      local to = grow.cell(r.x + grow.STEP[dir][1], r.y + grow.STEP[dir][2])
      if his(to) then table.insert(ways[cell], { dir, to }) end
    end
  end
end
-- pairs() may give them in another order next time
for _, list in pairs(cells) do table.sort(list) end
for _, s in ipairs(maze.maze.secrets) do
  local a = grow.cell(s.x, s.y)
  local b = grow.cell(s.x + grow.STEP[s.direction][1], s.y + grow.STEP[s.direction][2])
  table.insert(ways[a], { s.direction, b, s })
  table.insert(ways[b], { grow.BACK[s.direction], a, s })
end

local function cell_of(b) return b.map == MAP and maze.cell_of[b.room] or nil end

-- The first step of a shortest way from `from` to `to`: a direction, or nil. Searched from the
-- far end, so the step is there as soon as `from` is reached.
local function step_towards(from, to)
  local seen, queue, head = { [to] = true }, { to }, 1
  while queue[head] do
    local at = queue[head]
    head = head + 1
    for _, way in ipairs(ways[at]) do
      local c = way[2]
      if c == from then return grow.BACK[way[1]] end
      if not seen[c] then
        seen[c] = true
        queue[#queue + 1] = c
      end
    end
  end
end

local function pick(list) return list[math.random(#list)] end

-- A random room of a section beside the one he's in. The sections never openly meet, so any way
-- there goes through a secret path.
local function another_section(from)
  local mine, others = maze.at[from].section, {}
  for _, pair in ipairs(grow.NEIGHBOURS) do
    if pair[1] == mine then others[#others + 1] = pair[2] end
    if pair[2] == mine then others[#others + 1] = pair[1] end
  end
  return pick(cells[pick(others)])
end

-- ---------------------------------------------------------------- the bull himself

local function new_fight() fought, enough = 0, nil end

local function next_house() house_at = sm.now() + math.random(HOUSE_MIN, HOUSE_MAX) end

local function arrived()
  going = nil
  new_fight()
  next_house()
end

local function set_off(b, staggering)
  going = { to = another_section(cell_of(b)), staggering = staggering }
  new_fight()
  hold = 0
end

local function met(b)
  bull_id = b.id
  last_hp = b.hp
  -- he goes on wandering with nobody near
  b:pin()
  arrived()
end

local function find()
  look = false
  for cell, room in pairs(maze.number) do
    for _, m in ipairs(sm.room.monsters(MAP, room)) do
      if m.number == BULL then
        if his(cell) and not bull_id then
          met(m)
        else
          -- the corn has grown over him since the last start
          m:despawn('not on a path of the maze')
        end
      end
    end
  end
end

local function bull()
  local b = bull_id and sm.monster(bull_id)
  if b and b.number == BULL and cell_of(b) then return b end
  bull_id = nil
end

-- He's back 7 to 9 hours after he died, in a random room of a random section.
local function come_back()
  if sm.now() < (sm.saved_world().bull_back_at or 0) then return end
  local cell = pick(cells[pick(grow.SECTIONS)])
  local b = sm.room.spawn(MAP, maze.number[cell], { monster = BULL, no_delay = true, crowd = true })
  if b then
    met(b)
    log('the Bull is in the maze, at %d,%d', cell % grow.SIZE, cell // grow.SIZE)
  end
end

sm.on('monster_loot', function(m)
  if m.number ~= BULL then return end
  bull_id, going = nil, nil
  sm.saved_world().bull_back_at = sm.now() + math.random(BACK_MIN, BACK_MAX)
  log('the Bull is dead, back in %d minutes', (sm.saved_world().bull_back_at - sm.now()) // 60)
end)

-- The feud of the goblins with him (goblin_feud.lua). While he's staggering they hit him and he
-- doesn't answer.
feud.bull = bull
feud.meek = function() return going ~= nil and going.staggering end
-- whoever carries the maze's rotten corn, before any goblin and before anybody else
feud.prey = function(b) return corn.carrier(b.room) end

sm.on('monster_choice', function(m, p)
  if m.number == BULL and corn.carries(p) then return 1000 end
end)

-- ---------------------------------------------------------------- the clock

sm.on('hit_roll', function(attacker, defender)
  if attacker.number == BULL or defender.number == BULL then
    hit = true
    hold = HOLD
  end
end)

-- A free swing at somebody walking out is an attack like any other.
sm.on('monster_may_attack', function(m)
  if m.number == BULL and feud.meek() then return false end
end)

local function walk(b, dir)
  if b:walk(dir, WALK) then feud.bull_enters(b) end
end

local function wander(b)
  if math.random(100) > STEP_PCT then return end
  local open = {}
  for _, way in ipairs(ways[cell_of(b)]) do
    -- the secret paths are for when he's going somewhere
    if not way[3] then open[#open + 1] = way[1] end
  end
  if #open > 0 then walk(b, pick(open)) end
end

sm.on('medium_tick', function()
  if look then find() end
  local b = bull()
  if not b then return come_back() end
  if going and going.staggering then
    -- nothing stops him
  elseif hold > 0 then
    hold = hold - 1
    return
  elseif corn.carrier(b.room) then
    return
  end
  -- on the tracks of somebody with rotten corn he takes a step every tick, and forgets where he was going
  local after = not (going and going.staggering) and corn.follow(cell_of(b), ways[cell_of(b)])
  if after then
    if going then arrived() end
    return walk(b, after)
  end
  if not going and sm.now() >= house_at then
    set_off(b, false)
  end
  if not going then return wander(b) end
  local dir = step_towards(cell_of(b), going.to)
  if dir then walk(b, dir) end
  if cell_of(b) == going.to then arrived() end
end)

sm.on('round_tick', function()
  local b = bull()
  if not b then return end
  if last_hp and b.hp < last_hp then
    -- burnt or frozen: he stands and fights that too
    if not hit then hold = HOLD end
    hit = true
  end
  last_hp = b.hp
  if dazed and not feud.meek() and #sm.room.players(MAP, b.room) > 0 then
    -- the round he lost to it is one of the fight's
    dazed, hit = false, true
  end
  if hit and not feud.meek() then
    enough = enough or math.random(ROUNDS_MIN, ROUNDS_MAX)
    fought = fought + 1
    if fought >= enough then
      set_off(b, true)
      sm.room.tell(MAP, b.room, 'The Bull bellows, swings round, and staggers off through the corn!',
        'yellow')
    end
  end
  hit = false
  if feud.meek() then
    -- a stunned monster loses its next attack
    b:stun(1)
    dazed = true
  end
  feud.take_sides(b)
end)

-- ---------------------------------------------------------------- sys otr corn-maze

local function where(cell)
  return ('%d,%d in the %s'):format(cell % grow.SIZE, cell // grow.SIZE, maze.at[cell].section)
end

table.insert(maze.on_map, {
  active = secrets.active,
  marks = function(marks)
    local b = bull()
    if b then marks[cell_of(b)] = 'B' end
  end,
  lines = function(p)
    local b = bull()
    if not b then
      local back = (sm.saved_world().bull_back_at or 0) - sm.now()
      p:tell(('B the Bull is dead, back in %d minutes.'):format(math.max(0, back // 60)))
    elseif going then
      p:tell(('B the Bull is at %s, %s to %s, with %d of %d hit points.'):format(where(cell_of(b)),
        going.staggering and 'staggering' or 'on his way', where(going.to), b.hp, b.maxhp))
    else
      p:tell(('B the Bull is at %s, with %d of %d hit points.'):format(where(cell_of(b)), b.hp, b.maxhp))
    end
    for _, s in ipairs(maze.maze.secrets) do
      if secrets.active(s) then
        p:tell(('= the path %s of %d,%d is active for %d minutes more.'):format(
          s.direction == 'n' and 'north' or 'east', s.x, s.y, secrets.minutes(s)))
      end
    end
  end,
})
