-- The rotten corn of the maze (design/ghost_quest.md): a tall, rotten cornstalk stands in a few of the
-- maze's rooms, other rooms every time. HARVEST CORN with a sickle cuts it down and gives a stalk of
-- defiled corn. Anybody may.
--
-- Whoever carries any leaves tracks. The Bull (maze/bull.lua) follows them once he comes across them, and
-- goes for whoever carries it before anybody else.
--
-- Returns { CORN, SICKLE, SICKLES, stalks, carries(p), carrier(room), follow(cell, ways), chased(cell, on) }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local maze = sm.require('packs.old_trade_road.maze.maze')

local M = {}

M.CORN = sm.id.item('defiled_corn')
M.SICKLE = sm.id.item('rusty_sickle')
-- the stock sickle and the golden one cut as well
M.SICKLES = { [M.SICKLE] = true, [74] = true, [460] = true }
M.STALKS = 12               -- in the maze at a time
M.FRESH = 10 * 60           -- seconds until he can't make a track out any more

local MAP = maze.MAP

sm.define.item {
  id = 'defiled_corn', like = 486,  -- a plain thing to carry, as a hide is
  name = 'defiled corn',
  desc = {
    'A stalk of corn as long as you are, black to the tip and soft as fruit. It drips.',
    'Whatever comes out of it doesn\'t soak into the ground.',
  },
  weight = 10, cost = 0,
}

sm.define.item {
  id = 'rusty_sickle', like = 74,
  name = 'rusty sickle',
  desc = {
    'A small sickle, more rust than iron. Somebody had started to put an edge back on',
    'it, and got as far as the middle.',
  },
  cost = 0,
}

function M.carries(p)
  for _, n in ipairs(p:carries()) do
    if n == M.CORN then return true end
  end
  return false
end

-- somebody on their feet in a room of the maze who carries some, or nil
function M.carrier(room)
  for _, p in ipairs(sm.room.players(MAP, room)) do
    if p.hp > 0 and M.carries(p) then return p end
  end
end

-- ---------------------------------------------------------------- the stalks

local free = {}      -- the cells one may stand in
M.stalks = {}        -- [cell] = true

for cell, r in pairs(maze.at) do
  -- (he never sets foot in the lane)
  if r.kind ~= 'heart' and r.kind ~= 'lane' then free[#free + 1] = cell end
end
table.sort(free)

-- `loading`: nobody is in the game yet, and nobody can be asked for
local function grow_one(loading)
  for _ = 1, 100 do
    local cell = free[math.random(#free)]
    if not M.stalks[cell] and (loading or #sm.room.players(MAP, maze.number[cell]) == 0) then
      M.stalks[cell] = true
      return
    end
  end
end

for _ = 1, M.STALKS do grow_one(true) end

-- ---------------------------------------------------------------- the tracks

local tracks = {}    -- [cell] = { who, n, at }: whose, the how manieth, and when
local steps = 0
local after          -- whose tracks he's on

local function tread(p, cell)
  steps = steps + 1
  tracks[cell] = { who = p.name, n = steps, at = sm.now() }
end

local function forget(who)
  for cell, t in pairs(tracks) do
    if t.who == who then tracks[cell] = nil end
  end
end

local function fresh(cell)
  local t = tracks[cell]
  if t and sm.now() - t.at < M.FRESH then return t end
end

-- The way on from `cell` along the tracks in it, or nil: `ways` is { { direction, cell }, ... }. Tracks that
-- lead nowhere any more are forgotten, or he'd go round them all day.
function M.follow(cell, ways)
  local t = fresh(cell)
  if not t then
    after = nil
    return
  end
  local best, dir = t.n, nil
  for _, way in ipairs(ways) do
    local to = fresh(way[2])
    if to and to.who == t.who and to.n > best then best, dir = to.n, way[1] end
  end
  if not dir then
    forget(t.who)
    after = nil
    return
  end
  if after ~= t.who then
    after = t.who
    for _, p in ipairs(sm.players()) do
      if p.name == t.who and p.map == MAP and maze.cell_of[p.room] then
        p:tell('Somewhere behind you in the corn, something stops, snuffles at the ground, and bellows.', 'red')
      end
    end
  end
  return dir
end

local rooms = {}
for _, cell in ipairs(free) do rooms[#rooms + 1] = maze.number[cell] end

sm.room.on('after_enter', { map = MAP, rooms = rooms, who = 'player' }, function(ctx, p)
  local cell = maze.cell_of[ctx.room.room]
  if M.carries(p) then tread(p, cell) end
  if M.stalks[cell] then
    p:tell('A tall, rotten cornstalk stands here, black to the tip and dripping.', 'green')
  end
end)

-- ---------------------------------------------------------------- HARVEST CORN

local STALK = { ['corn'] = true, ['stalk'] = true, ['cornstalk'] = true, ['rotten cornstalk'] = true,
  ['tall rotten cornstalk'] = true, ['tall, rotten cornstalk'] = true, ['defiled corn'] = true }

-- a sickle of their own, or one in the hand of somebody of their party beside them
local function has_sickle(p)
  for _, n in ipairs(p:carries()) do
    if M.SICKLES[n] then return true end
  end
  for _, o in ipairs(p:group()) do
    if o.map == p.map and o.room == p.room and M.SICKLES[o.weapon] then return true end
  end
  return false
end

sm.command {
  word = 'harvest', min = 4,
  allow = function(p) return p.map == MAP and maze.cell_of[p.room] ~= nil end,
  run = function(p, words)
    if not STALK[table.concat(words, ' '):lower()] then
      p:tell('Harvest what? CORN is all there is.')
      return
    end
    if p.hp <= 0 then return false end
    local cell = maze.cell_of[p.room]
    if not M.stalks[cell] then return p:tell('None of the corn here is worth the trouble.') end
    if not has_sickle(p) then return p:tell('It\'s as thick as your wrist. You\'d need a sickle.') end
    M.stalks[cell] = nil
    grow_one()
    p:tell('You cut the rotten stalk through. It comes down with a wet slap.')
    p:say_room(p.name .. ' cuts down the rotten cornstalk.')
    if p:give(M.CORN) == 'floor' then
      p:tell('You can\'t carry the defiled corn, and it falls at your feet.', 'yellow')
    else
      p:tell('You have a stalk of defiled corn. It drips.', 'yellow')
      tread(p, cell)
    end
  end,
}

sm.command {
  word = 'look', min = 1,
  allow = function(p) return p.map == MAP and M.stalks[maze.cell_of[p.room] or -1] == true end,
  run = function(p, words)
    if not STALK[table.concat(words, ' '):lower()] then return false end
    p:tell('It\'s half as tall again as the rest, and black, and the ears on it have split and gone to slime. '
      .. 'With a sickle you could HARVEST CORN.')
  end,
}

return M
