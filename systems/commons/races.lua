-- commons.races: help for packs that add a race.
--
--   local races = sm.require('packs.commons.commons').races
--
--   -- at load: where the game's own text scripts ask for a Dwarf, a Gnome passes too
--   races.counts_as(sm.id.race('gnome'), sm.stock.race('dwarf'))
--
-- Some stock text scripts have a line for each race they let through (the Mystics' fighting
-- forms name every race but the Half-Ogre), so a race a pack adds is turned away by all of
-- them. Counting it as a stock race lets it through the lines for that race. Nothing else
-- changes: not its stats, abilities or name, and not which items or exits it may use.
--
-- One stock race each: a script with a line for each race could otherwise act twice.
--
-- The hook goes in the first time a pack calls it; with none, commons hooks into nothing.
-- It needs silvermere's `text_race` hook, which came in with `sm.define.race`.

local M = {}

-- a race's number to the stock race it counts as
local as = {}
local hooked = false

local function number(v) return math.type(v) == 'integer' and v > 0 end

--- Race `race` passes the text scripts' checks for race `like`. Both are numbers.
function M.counts_as(race, like)
  if not number(race) or not number(like) then
    error('commons.races.counts_as(race, like): two race numbers', 2)
  end
  if race == like then
    error('commons.races.counts_as: a race counts as itself already', 2)
  end
  if as[race] and as[race] ~= like then
    error(('commons.races.counts_as: race %d counts as race %d already'):format(
      race, as[race]), 2)
  end
  if not hooked then
    if sm.__file == nil then
      error('commons.races.counts_as: call it at load', 2)
    end
    hooked = true
    sm.on('text_race', function(p, wanted)
      if as[p.race] == wanted then return true end
    end)
  end
  as[race] = like
end

return M
