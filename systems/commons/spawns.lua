-- commons.spawns: a room's own list of monsters, spawned on the room's tick, over
-- silvermere's sm.room.on('tick'), sm.room.spawn and sm.room.monsters.
--
--   local spawns = sm.require('packs.commons.commons').spawns
--
--   spawns.room{ map = M.MAP, room = M.ORC_HOLE,     -- or rooms = { ... }
--     monsters = { 50, 6, 48, { 18, weight = 3 } },  -- a number, or { number, weight = n }
--     always = { 30 },                               -- each kept in the room: spawned first
--     max = 5,                                       -- the most wild monsters it fills to
--     per_player = true, min = 2,                    -- or fill to one a player, min to max
--     per_round = 2,                                 -- the most it spawns in a round
--     chance = 100,                                  -- percent a round spawns at all
--     delay = false }                                -- true: wait out the room's regendelay
--
--   spawns.pick(list)   -- one monster number from a list like `monsters`, by weight
--   spawns.check(t)     -- t's fields but map and room checked: the spec, or nil and why
--
-- Each combat round, while a player is in the room, it spawns from the list until the room
-- holds `max` wild monsters (or one a player, from `min` to `max`, with `per_player`). It
-- counts every wild monster in the room, the list's or not, as the room's own limit does.
-- `always` (optional) names monsters the room keeps one of each: while the room has room for
-- more, each kind of `always` with none in it is spawned first, then the list's at random. An
-- engineer among soldiers: `always = { ENGINEER }, monsters = { SOLDIER, ARCHER }`.
-- A room nobody is in doesn't tick, so it fills when someone walks in, not before.
--
-- It spawns through the game's generator, so the room's `maxmonsters`, its area limit and a
-- kind's alive limit still hold. A room that spawns only from its list sets `maxlevel = 0`
-- (no stock spawns) and `maxmonsters` to at least `max`:
--
--   sm.define.room{ id = 'orc_hole_1', ..., maxlevel = 0, maxmonsters = 5 }
--
-- Call it at load, as a pack's hooks are registered.

local M = {}

local usage = 'commons.spawns.room{ map, room or rooms, monsters, always, max, per_player, min, '
  .. 'per_round, chance, delay }'

local function whole(v, low)
  return math.type(v) == 'integer' and v >= low
end

local function bad(what)
  error(usage .. ': ' .. what, 3)
end

-- The list as { { number, weight }, ... } and its total weight, or nil and what's wrong.
local function weighted(list)
  if type(list) ~= 'table' or #list == 0 then return nil, 'monsters is a list of monster numbers' end
  local out, total = {}, 0
  for i, entry in ipairs(list) do
    local n, w = entry, 1
    if type(entry) == 'table' then n, w = entry[1], entry.weight or 1 end
    if not whole(n, 1) then
      return nil, ('monsters[%d]: a monster number, or { number, weight = n }'):format(i)
    end
    if not whole(w, 1) then
      return nil, ('monsters[%d]: weight is a whole number, 1 or more'):format(i)
    end
    out[#out + 1] = { n, w }
    total = total + w
  end
  return out, total
end

-- One number from a list made by `weighted`.
local function roll(list, total)
  local r = math.random(total)
  for _, entry in ipairs(list) do
    r = r - entry[2]
    if r <= 0 then return entry[1] end
  end
  return list[#list][1]
end

-- One monster number from `list` (numbers, or { number, weight = n }), by weight.
function M.pick(list)
  local entries, total = weighted(list)
  if not entries then error('commons.spawns.pick(list): ' .. total, 2) end
  return roll(entries, total)
end

-- How many wild monsters the room should hold, with `players` in it.
local function wanted(spec, players)
  if not spec.per_player then return spec.max end
  return math.max(spec.min, math.min(spec.max, players))
end

-- Spawns `room` up to what it should hold, at most `per_round` monsters.
local function fill(spec, map, room)
  if spec.chance < 100 and math.random(100) > spec.chance then return end
  local here = sm.room.monsters(map, room)
  local need = math.min(wanted(spec, #sm.room.players(map, room)) - #here, spec.per_round)
  -- the kinds the room keeps one of, each it has none of first
  local first = {}
  for _, kind in ipairs(spec.always) do
    local has = false
    for _, m in ipairs(here) do
      if m.number == kind then has = true break end
    end
    if not has then first[#first + 1] = kind end
  end
  for i = 1, need do
    local kind = first[i] or roll(spec.monsters, spec.total)
    -- nil when the generator refuses (a limit is full): try again next round
    if not sm.room.spawn(map, room, { monster = kind, no_delay = not spec.delay }) then return end
  end
end

-- The spawn list's fields but `map` and `room` (monsters, always, max, per_player, min,
-- per_round, chance, delay) checked: the spec spawns.room keeps, or nil and what's wrong. For a builder
-- that checks a list where it's written and registers it later (commons.rooms' lairs).
function M.check(t)
  if type(t) ~= 'table' then return nil, 'the fields are a table' end
  local monsters, total = weighted(t.monsters)
  if not monsters then return nil, total end
  if not whole(t.max, 1) then return nil, 'max is a whole number, 1 or more' end
  local always = t.always or {}
  if type(always) ~= 'table' then return nil, 'always is a list of monster numbers' end
  for i, n in ipairs(always) do
    if not whole(n, 1) then return nil, ('always[%d]: a monster number'):format(i) end
  end
  if #always > t.max then return nil, 'always names more monsters than max' end
  if t.per_player ~= nil and type(t.per_player) ~= 'boolean' then
    return nil, 'per_player is true or false'
  end
  if t.min ~= nil and not t.per_player then return nil, 'min goes with per_player = true' end
  local min = t.min or 1
  if not whole(min, 0) or min > t.max then return nil, 'min is a whole number from 0 to max' end
  local per_round = t.per_round or 1
  if not whole(per_round, 1) then return nil, 'per_round is a whole number, 1 or more' end
  local chance = t.chance or 100
  if not whole(chance, 0) or chance > 100 then
    return nil, 'chance is a whole number from 0 to 100'
  end
  if t.delay ~= nil and type(t.delay) ~= 'boolean' then return nil, 'delay is true or false' end
  return {
    monsters = monsters, total = total, always = always, max = t.max,
    per_player = t.per_player == true,
    min = min, per_round = per_round, chance = chance, delay = t.delay == true,
  }
end

-- Registers the room's spawn list (see the top of the file).
function M.room(t)
  if type(t) ~= 'table' then error(usage, 2) end
  if not whole(t.map, 1) then bad('map is a map number') end
  local rooms = t.rooms
  if t.room ~= nil then
    if rooms ~= nil then bad('give room or rooms, not both') end
    rooms = { t.room }
  end
  if type(rooms) ~= 'table' or #rooms == 0 then bad('room is a room number, or rooms a list') end
  for i, r in ipairs(rooms) do
    if not whole(r, 1) then bad(('rooms[%d] is a room number'):format(i)) end
  end
  local spec, why = M.check(t)
  if not spec then bad(why) end
  sm.room.on('tick', { map = t.map, rooms = rooms, who = 'player' }, function(ctx)
    fill(spec, ctx.room.map, ctx.room.room)
  end)
end

return M
