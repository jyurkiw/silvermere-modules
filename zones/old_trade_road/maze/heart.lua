-- The heart of the corn maze (design/corn_maze.md, section 9): the room at the end of one section's
-- main path, behind a door of woven thorns that only the goblin athame opens. The Bull has the
-- athame stuck in him (monsters/olgam_bulls.lua).
--
-- Opening the door puts the goblin war-shaman in the heart, one an opening. The door stays unlocked
-- for about 5 minutes, for the whole party. The way out is no door, so it's never shut.
--
-- maze.lua asks this file for the two rooms' definitions: heart.door(to) is the exit into it, and
-- heart.room_def(d) makes `d` the heart itself.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local shamans = sm.require('packs.old_trade_road.shaman_fights')
local G = sm.require('packs.old_trade_road.monsters.maze_goblins')
local S = sm.require('packs.old_trade_road.monsters.goblin_war_shaman')

local MAP = sm.id.map('old_trade_road')

local M = {}

local function log(line) sm.debug_write('maze', line) end

-- what's seen of the door in the room before it
M.DOOR_TEXT = [[Across one way out hangs a door of living thorns, woven as tight as a basket, with a
  slit in the middle just wide enough for a knife.]]

M.TEXT = [[A round floor of beaten earth, ringed by corn that has been plaited together while it grew, higher
  than any ladder. Bones of cattle are set in it in rings, and a fire of green cobs smokes in the
  middle and gives no heat.]]

local room            -- the heart's number, once the rooms have theirs
function M.settle(number) room = number end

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

function M.room_def(def)
  -- Lair's own group with no band: nothing spawns here by itself, and nothing wanders in
  def.mongroup, def.minlevel, def.maxlevel = rb.GROUPS.Lair, 0, 0
  def.maxmonsters, def.regendelay = 8, 0
  def.on = {
    before_spawn = function(ctx)
      ctx.arrive = ctx.monster == S.WAR_SHAMAN and 'The %s unfolds himself from beside the fire.'
        or 'A %s cuts its way in through the corn!'
    end,
  }
end

-- His fight: the orc war-shaman's without the lightning, and the bolt at anyone.
shamans.new {
  shaman = S.WAR_SHAMAN, room = function() return room end,
  guards = { G.HUNTSMAN, G.HUNTSMAN, G.RUSTLER },
  call = 'The goblin war-shaman shrieks, and something answers from the corn!',
  casts = {
    { spell = shamans.BOLT, when = ('every %d rounds, at one player in his room'):format(shamans.WAIT) },
    { spell = shamans.VENOM, when = shamans.VENOM_WHEN },
  },
  cast = function(_, m, here) shamans.poison_bolt(m, shamans.pick(here)) end,
}

return M
