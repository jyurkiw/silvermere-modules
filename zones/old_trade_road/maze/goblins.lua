-- The corn maze's goblins at home: its camps, and their feud with the Bull (goblin_feud.lua). What
-- they are is the JSON files in monsters/maze/. Nobody gains experience from what they and the Bull do to
-- each other: a player's own last blow is what pays.
--
-- Returns the feud, with:
--   spawn        the fields of a room where the maze's own monsters spawn by themselves
--   camp_def(d)  makes the room definition `d` a camp's
--   settle(room, warlock)  a camp in that room, once the rooms have their numbers

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local commons = sm.require('packs.commons.commons').at_least(2)
local rb, spawns = commons.rooms, commons.spawns
local feuds = sm.require('packs.old_trade_road.goblin_feud')
local G = sm.require('packs.old_trade_road_monsters.monsters.maze_goblins')

-- mostly tribesmen, few rustlers
local CAMP = { { G.TRIBESMAN, weight = 3 }, { G.HUNTSMAN, weight = 2 }, { G.RUSTLER, weight = 1 } }

local M = feuds.new{ map = sm.id.map('old_trade_road'), exp = false,
  goblins = { G.TRIBESMAN, G.HUNTSMAN, G.RUSTLER, G.WARLOCK },
  arrive = '%s jumps up from beside the cookfire!' }

-- Two at most, 3 minutes after a kill, from the maze's own (genindex 1).
M.spawn = { mongroup = rb.GROUPS[G.GROUP], minlevel = 1, maxlevel = 1, maxmonsters = 2, regendelay = 3 }

function M.camp_def(def)
  -- no level band: only what the feud sends. Room for a few who have wandered in, besides the 4
  def.mongroup, def.minlevel, def.maxlevel = rb.GROUPS[G.GROUP], 0, 0
  def.maxmonsters, def.regendelay = 6, feuds.CAMP_WAIT
  def.on = M.camp_hooks()
end

function M.settle(room, warlock)
  M.camp(room, function(n, here)
    local out, has = {}, {}
    for _, m in ipairs(here) do has[m.number] = true end
    -- one warlock, never two, and a tribesman to stand in front of it
    if warlock and not has[G.WARLOCK] then out[1] = G.WARLOCK end
    if warlock and not has[G.TRIBESMAN] and #out < n then out[#out + 1] = G.TRIBESMAN end
    while #out < n do out[#out + 1] = spawns.pick(CAMP) end
    return out
  end, { G.TRIBESMAN, G.HUNTSMAN, G.RUSTLER, warlock and G.WARLOCK or nil })
end

return M
