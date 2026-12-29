-- How the corn maze's scarecrows behave (design/corn_maze.md, section 10).
--
-- Each combat round there's fighting in a room of the maze, there's a 5% chance that one joins in:
-- a scarecrow from the next room, or else a new one out of the corn. It's one roll a room, however
-- many are fighting, and none where a scarecrow is already.
--
-- A scarecrow fights players, and with goblins there it swings at one of them a quarter of the
-- rounds. The one it swings at hits back half the time. It and the Bull leave each other alone,
-- which needs no code: a wild monster only fights the monsters a script sets it on.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local maze = sm.require('packs.old_trade_road.maze.maze')
local goblins = sm.require('packs.old_trade_road.maze.goblins')
local SCARECROW = sm.require('packs.old_trade_road_monsters.monsters.scarecrow')

local JOIN_PCT = 5        -- each round of a fight, that one turns up
local GOBLIN_PCT = 25     -- each round with goblins there, that it goes for one
local BACK_PCT = 50       -- that the goblin it goes for turns on it

local AT_WAR = { wild = true, exp = false }
local MAP = maze.MAP

local fought = {}         -- [room number] = true: a blow was struck there this round

-- Whether a scarecrow may join a fight in this room: on a path, not in the lane or the heart.
local function joins(room)
  local here = maze.at[maze.cell_of[room]]
  return here ~= nil and here.kind ~= 'heart'
end

sm.on('hit_roll', function(attacker, defender)
  if defender.map == MAP and joins(defender.room) then
    fought[defender.room] = true
  elseif attacker.map == MAP and joins(attacker.room) then
    fought[attacker.room] = true
  end
end)

local function scarecrow_in(room)
  for _, m in ipairs(sm.room.monsters(MAP, room)) do
    if m.number == SCARECROW then return m end
  end
end

-- One from the next room, if there's nobody for it there. `fights` is the rooms fought in this
-- round.
local function walks_in(room, fights)
  for _, exit in pairs(sm.room.exits(MAP, room)) do
    if exit.map == MAP and joins(exit.room) and not fights[exit.room] then
      local s = scarecrow_in(exit.room)
      if s and #sm.room.players(MAP, exit.room) == 0 then
        for dir, back in pairs(sm.room.exits(MAP, exit.room)) do
          if back.map == MAP and back.room == room and s:walk(dir, { forced = true }) then return true end
        end
      end
    end
  end
  return false
end

-- A room of the maze takes two monsters, and there may well be two in the fight: crowd lets it in
-- all the same.
local function out_of_the_corn(room)
  sm.room.spawn(MAP, room, { monster = SCARECROW, no_delay = true, crowd = true })
end

sm.room.on('before_spawn', { map = MAP }, function(ctx)
  if ctx.monster == SCARECROW and ctx.reason == 'script' then
    ctx.arrive = 'The corn rustles, and a %s lurches out of it!'
  end
end)

-- Whom a scarecrow and the goblins around it fight next round.
local function take_sides(room, s)
  local foes = goblins.goblins(room)
  local target
  if #foes > 0 and math.random(100) <= GOBLIN_PCT then
    target = foes[math.random(#foes)]
    s:attack(target, AT_WAR)
  elseif s:target() then
    s:stop()
  end
  for _, g in ipairs(foes) do
    local its = g:target()
    if target and g.id == target.id and math.random(100) <= BACK_PCT then
      g:attack(s, AT_WAR)
    elseif its and its.number == SCARECROW then
      g:stop()
    end
  end
end

sm.on('round_tick', function()
  local now = fought
  fought = {}
  for room in pairs(now) do
    if math.random(100) <= JOIN_PCT and not scarecrow_in(room) then
      if not walks_in(room, now) then out_of_the_corn(room) end
    end
  end
  for cell in pairs(maze.at) do
    local room = maze.number[cell]
    local s = scarecrow_in(room)
    if s then take_sides(room, s) end
  end
end)
