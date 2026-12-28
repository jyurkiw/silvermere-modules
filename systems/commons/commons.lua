-- commons: shared helpers for packs (silvermere-lua's design/script-library.md).
--
--   local commons = sm.require('packs.commons.commons')
--   commons.at_least(1)   -- an error unless this commons has what the pack was written for
--
-- A pack that uses it lists it in its pack.toml:
--   depends = [{ name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" }]
--
-- What lives here: the friendly API over the engine's hooks and calls (walks with their
-- options, lucky crits and sure blows on the roll hooks, the power list's layout), so the
-- engine keeps only the ways in and each pack doesn't write its own. Each area is a file of
-- its own under commons/, required here and reached as commons.<area>:
--
--   commons.combat   lucky crits and sure blows, on the roll hooks (combat.lua)
--   commons.walk     walks with 'random', on_done and the blow's hand-over; way_back (walk.lua)
--   commons.powers   the spellbook listed as the stock list, under a pack's name (powers.lua)
--   commons.spawns   a room's own list of monsters, spawned on its tick (spawns.lua)
--   commons.lairs    lairs with a budget, that grow with the characters who walk in (lairs.lua)
--   commons.rooms    a zone's rooms as a graph of paths, branches and loops (rooms.lua)
--   commons.monsters a basic monster and its messages and texts in one call (monsters.lua)
--   commons.races    a pack's race counts as a stock one in the game's text scripts (races.lua)
--
-- A helper only does something when a pack calls it: commons registers no hook of its own
-- at load, so installing it changes nothing in the game.

local M = {}

-- Raised when a helper changes in a way that breaks the packs calling it; adding a helper
-- doesn't raise it.
M.VERSION = 2

M.combat = sm.require('packs.commons.combat')
M.walk = sm.require('packs.commons.walk')
M.powers = sm.require('packs.commons.powers')
M.spawns = sm.require('packs.commons.spawns')
M.lairs = sm.require('packs.commons.lairs')
M.rooms = sm.require('packs.commons.rooms')
M.monsters = sm.require('packs.commons.monsters')
M.races = sm.require('packs.commons.races')

-- An error, at the caller, unless this commons is at least `version`.
function M.at_least(version)
  if math.type(version) ~= 'integer' then
    error('commons.at_least(version): a whole number', 2)
  end
  if M.VERSION < version then
    error(('this pack needs commons %d or later; the server has commons %d'):format(
      version, M.VERSION), 2)
  end
  return M
end

return M
