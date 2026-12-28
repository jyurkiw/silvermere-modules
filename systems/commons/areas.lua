-- commons.areas: what an area's JSON file (`areas/<id>.json`) says of its rooms that the server leaves to a
-- library: who is in them and the commands of their own. The server calls these as it loads the file, once each
-- room is made. A pack's Lua has commons.spawns and commons.rooms.
--
--   areas.arena{ map, room, monsters, always, min, max, per_round, delay }   -- a room's `arena`
--   areas.den{ map, room, monsters, always, few, count, delay, chance, when }   -- its `den`
--   areas.room_commands{ map, room, commands }   -- its `commands`
--
-- `monsters` is { { monster = n, weight = w }, ... } and `count` { { how_many, weight }, ... }, as JSON can say them.

local spawns = sm.require('packs.commons.spawns')
local rooms = sm.require('packs.commons.rooms')

local M = {}

local function draws(list)
  local out = {}
  for i, e in ipairs(list) do out[i] = { e.monster, weight = e.weight } end
  return out
end

function M.arena(d)
  spawns.room { map = d.map, room = d.room, monsters = draws(d.monsters), always = d.always, per_player = true,
    min = d.min, max = d.max, per_round = d.per_round, delay = d.delay }
end

function M.den(d)
  local count = {}
  for _, c in ipairs(d.count) do count[c[1]] = c[2] end
  spawns.den { map = d.map, room = d.room, monsters = draws(d.monsters), always = d.always, few = d.few,
    count = count, delay = d.delay, chance = d.chance, when = d.when }
end

function M.room_commands(d) rooms.commands(d.map, d.room, d.commands) end

return M
