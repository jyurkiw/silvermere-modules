-- The heart of the corn maze (design/corn_maze.md, section 9): the room at the end of one section's
-- main path, behind a door of woven thorns that only the goblin athame opens, and the pit under it,
-- down a ladder. The Bull has the athame stuck in him (monsters/maze/young_bull.json).
--
-- Opening the door puts the goblin war-shaman in the pit, one an opening. The door stays unlocked
-- for about 5 minutes, for the whole party. The way out is no door, so it's never shut.
--
-- maze.lua asks this file for the rooms' definitions: heart.door(to) is the exit into the heart,
-- heart.room_def(d) makes `d` the heart itself, and heart.define_pit() defines the pit. The pit is the
-- same room in every maze: only the ladder's top moves, with the heart.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local shamans = sm.require('packs.old_trade_road.shaman_fights')
local G = sm.require('packs.old_trade_road_monsters.monsters.maze_goblins')
local S = sm.require('packs.old_trade_road.monsters.goblin_war_shaman')

local MAP = sm.id.map('old_trade_road')

local M = {}

local function log(line) sm.debug_write('maze', line) end

-- what's seen of the door in the room before it
M.DOOR_TEXT = [[Across one way out hangs a door of living thorns, woven as tight as a basket, with a
  slit in the middle just wide enough for a knife.]]

M.TEXT = [[A round floor of beaten earth, ringed by corn that has been plaited together while it grew. Furrows
  cross it from every side, in pairs, as heels leave them, and a farmer's boot stands upright in one. They
  all end at a hole in the middle, where a ladder goes down into smoke.]]

local PIT = 'olgam_cornfield_pit'
-- those the war-shaman calls
local GUARDS = { G.HUNTSMAN, G.HUNTSMAN, G.RUSTLER }
local PIT_TEXT = [[Corn roots hang from the roof of this pit, thick as fingers and wet, and every one of them bends
  toward the middle. Straw hats and work boots are piled against the wall, enough for all the farms
  hereabouts. Bones are set in the black floor in rings, cattle's and then men's, and the last ring isn't
  finished. A fire of green cobs smokes at the centre and gives no heat. Whatever all this was for, it
  wasn't meat. The ladder leads back up.]]

local top             -- the heart's number, once the rooms have theirs
local room            -- the pit's
function M.settle(number) top = number end

-- whether a room is the pit, for those who log off in it
function M.is_pit(number) return number == room end

-- Nothing lives at the top of the ladder: anyone there at a start is from the time when the war-shaman's
-- fire was up here, or came up after somebody.
function M.sweep()
  for _, m in ipairs(sm.room.monsters(MAP, top)) do m:despawn('nobody stays at the top of the ladder') end
end

-- Whoever is left of the last opening goes, if nobody is in there with them, and he comes. With
-- somebody in there he comes only if the last one is dead.
local function rise()
  local empty = #sm.room.players(MAP, room) == 0
  for _, m in ipairs(sm.room.monsters(MAP, room)) do
    if empty then
      m:despawn('the heart is opened again')
    elseif m.number == S.WAR_SHAMAN then
      return
    end
  end
  sm.room.spawn(MAP, room, { monster = S.WAR_SHAMAN, no_delay = true, crowd = true })
end

function M.door(to)
  return { to = to, type = 'door', key = S.ATHAME, lock = 'locked',
    open_steps = 1,    -- one step of the game's exits is about 5 minutes
    on = {
      before_open = function(ctx)
        if ctx.how == 'pick' then return 'There\'s no lock to pick, only thorns.' end
        if ctx.how == 'bash' then return 'You throw yourself at the thorns, and they throw you back.' end
      end,
      unlocked = function()
        rise()
        log('the heart is open: the goblin war-shaman is there')
      end,
    } }
end

-- a room where nothing spawns by itself
local function empty(def)
  -- Lair's own group with no band: nothing spawns here by itself, and nothing wanders in
  def.mongroup, def.minlevel, def.maxlevel = rb.GROUPS.Lair, 0, 0
  def.maxmonsters, def.regendelay = 8, 0
end

-- the heart: the top of the ladder
function M.room_def(def)
  empty(def)
  def.exits[rb.D] = PIT
end

-- `above` is the heart's name
function M.define_pit(above)
  local def = { id = PIT, map = MAP, name = 'Under the Cornfield', desc = PIT_TEXT, exits = { [rb.U] = above } }
  empty(def)
  def.on = {
    before_spawn = function(ctx)
      ctx.arrive = ctx.monster == S.WAR_SHAMAN and 'The %s unfolds himself from beside the fire.'
        or 'A %s comes sliding down the ladder!'
    end,
  }
  sm.define.room(def)
  room = sm.id.room(PIT, MAP)
  -- he and those he calls, for tools that draw the world: the room's record shows none of them
  if sm.define.lair then
    sm.define.lair{ map = MAP, room = room, monsters = { S.WAR_SHAMAN, G.HUNTSMAN, G.RUSTLER }, max = 1 + #GUARDS }
  end
end

-- His fight: the orc war-shaman's without the lightning, and the bolt at anyone.
shamans.new {
  shaman = S.WAR_SHAMAN, room = function() return room end,
  guards = GUARDS,
  call = 'The goblin war-shaman shrieks, and something answers from above!',
  casts = {
    { spell = shamans.BOLT, when = ('every %d rounds, at one player in his room'):format(shamans.WAIT) },
    { spell = shamans.VENOM, when = shamans.VENOM_WHEN },
  },
  cast = function(_, m, here) shamans.poison_bolt(m, shamans.pick(here)) end,
}

return M
