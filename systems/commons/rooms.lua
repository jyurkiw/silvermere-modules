-- commons.rooms: a zone's rooms as a graph. The builders only add rooms and exits to a
-- graph (a plain table); `define` walks it and makes each room with sm.define.room. So paths
-- can branch off each other, loop back and meet at junctions before anything is defined, and
-- each description names the exits its room ends up with.
--
--   local rooms = sm.require('packs.commons.commons').rooms
--
--   local g = rooms.graph()
--   rooms.existing(g, 'gate', { map = 1, room = 47 })                     -- a stock room
--   rooms.path(g, { path = { rooms.W, rooms.W, rooms.NW }, origin = 'gate',
--     path_id_base = 'trade_road_%d', path_map_name = 'The Old Trade Road',
--     path_addendum_list = { [2] = 'Flies swarm ...' }, room_blueprints = { ... },
--     path_handler_list = { [3] = { before_enter = function(ctx, p) ... end } } })
--   rooms.path(g, { path = { rooms.N, rooms.N }, origin = 'trade_road_2',   -- a branch
--     path_id_base = 'farm_track_%d', ... })
--   rooms.path(g, { path = { rooms.N, rooms.W, rooms.SW }, origin = 'trade_road_1',
--     to = 'trade_road_3', path_id_base = 'lane_%d', ... })      -- a loop: two rooms
--   rooms.link(g, 'farm_track_2', rooms.W, 'trade_road_3')                  -- a link
--   rooms.room(g, { id = 'shed', name = 'A Shed', desc = '...', maxlevel = 0 })
--   rooms.side_room(g, 'trade_road_3', rooms.W, { id = 'orc_hole_1', ... })  -- one room off
--   rooms.grid(g, { width = 3, height = 2, origin = 'farm_track_2', direction = rooms.N,
--     entry = { x = 1, y = 0 }, grid_id_base = 'field_%d_%d', ... })   -- a field of rooms
--   rooms.polygon(g, { vertices = { { 2, 0 }, { 5, 1 }, { 6, 4 }, { 1, 5 } }, holes = { '3,3' },
--     origin = 'field_0_1', direction = rooms.N, entry = { x = 2, y = 0 },
--     grid_id_base = 'pond_%d_%d', ... })                -- an area of any shape
--   -- one room in the middle of a path: path_room_list = { [17] = { id = 'bridge', ... } },
--   -- or two paths meeting it (`to`, then `origin`, the second with path_id_start = 18)
--   rooms.define(g, { pack = 'old_trade_road', map = M.MAP })
--
--   rooms.spawn_group{ group = 'Wanderer', minlevel = 1, maxlevel = 4 }   -- stock spawning
--   rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 5, maxmonsters = 3 }  -- a stock lair
--   rooms.lair{ type = 'arena-spawn', monsters = { 50, 6 }, min = 2, max = 5 }   -- an arena
--   rooms.lair{ type = 'budget', monsters = { 50, 6 }, most = 3 }                -- more for more characters
--   rooms.lair{ type = 'den', monsters = { 50, 6 }, count = { [2] = 1, [3] = 2 }, delay = 5 }
--   -- either one as `spawn` on a room, on rooms.existing, on rooms.side_room, or on a path
--   -- (and by step, in its path_spawn_list)
--
--   -- a door or gate, the same door from both rooms: on a link, a path or a side room
--   rooms.link(g, 'yard', rooms.N, 'shed', { exit = rooms.door{ lock = 'locked', bonus = -20 } })
--   path_exit_list = { [5] = rooms.door{ gate = true, lock = 'locked' } }   -- into room 5
--   rooms.side_room(g, 'yard', rooms.D, { id = 'cellar', ..., via = rooms.door{} })
--   -- a command exit, never listed, taken by its words: the Darkwood's GO PATH
--   rooms.link(g, 'clearing', rooms.SW, 'camp', { exit = rooms.command_exit{
--     words = { 'go path', 'enter path' }, you = '...', leave = '%s ...', arrive = '%s ...' } })
--
--   -- one found with SEARCH
--   rooms.link(g, 'road_17', rooms.W, 'path_18', { exit = rooms.hidden_exit{ bonus = -10 } })
--
--   -- a room's own commands, in its spec: JUMP EAST to one of two rooms, by weight
--   commands = { jump = { usage = 'Jump which way?', ways = { east = {
--     to = { { map = 1, room = 2377, weight = 40 }, { map = 1, room = 2378, weight = 60 } },
--     you = 'You leap!', room = '%s leaps!', arrive = '%s splashes down!' } } } }
--
--   rooms.build_room_desc(opts)          -- one room's description, with its exits sentence
--   rooms.room_blueprint_factory(base)   -- a fresh opts table for build_room_desc
--
-- README.md beside this file has each function's fields.

local spawns = sm.require('packs.commons.spawns')
local lairs = sm.require('packs.commons.lairs')

local M = {}

M.N = 'north'
M.NE = 'northeast'
M.E = 'east'
M.SE = 'southeast'
M.S = 'south'
M.SW = 'southwest'
M.W = 'west'
M.NW = 'northwest'
M.U = 'up'
M.D = 'down'

-- The opposite of each direction: the way back out of a room entered going `dir`.
M.BACK = {
  [M.N] = M.S, [M.S] = M.N, [M.E] = M.W, [M.W] = M.E,
  [M.NE] = M.SW, [M.SW] = M.NE, [M.NW] = M.SE, [M.SE] = M.NW,
  [M.U] = M.D, [M.D] = M.U,
}

-- The directions in a fixed order, for exits given together in one table.
local DIRS = { M.N, M.NE, M.E, M.SE, M.S, M.SW, M.W, M.NW, M.U, M.D }

-- The fields of a room spec the graph keeps itself; any other goes to sm.define.room.
local SPEC_FIELDS = {
  id = true, exits = true, room_blueprint = true, adder_detail = true, spawn = true,
  commands = true, via = true,
}

-- The room fields a spawn group or lair sets, which a room giving `spawn` can't also give.
local SPAWN_FIELDS = {
  mongroup = true, minlevel = true, maxlevel = true, maxmonsters = true, regendelay = true,
  genmonster = true, room_type = true,
}

-- Monster types by name, as a room's `mongroup` and a monster's `montype` number them.
M.GROUPS = { Lair = 0, Wanderer = 1, NPC = 2, Living = 3, Random = 4, Guard = 5,
  Arena = 36, Angel = 37, Quest = 38 }
for n = 1, 30 do M.GROUPS['Group' .. n] = 5 + n end

-- The kinds of lair rooms.lair makes.
M.LAIR_TYPES = { basic = true, ['arena-spawn'] = true, den = true, budget = true }

-- `name` in `pack`'s namespace; a name that already has one is left as it is.
local function qualify(pack, name)
  if type(name) ~= 'string' or name:find(':', 1, true) then return name end
  return pack .. ':' .. name
end

-- Errors. Inside the module a mistake is raised as a table; each public function (made with
-- `public`) raises it again at its own caller's line, however deep it was found, so the
-- error names the pack's file and line.
local function fail(fn, what)
  error({ commons_rooms = ('commons.rooms.%s: %s'):format(fn, what) })
end

local function public(f)
  return function(...)
    local r = table.pack(pcall(f, ...))
    if r[1] then return table.unpack(r, 2, r.n) end
    local err = r[2]
    if type(err) == 'table' and err.commons_rooms then error(err.commons_rooms, 2) end
    error(err, 0)
  end
end

-- A room's description: `room_desc`, then `adder_detail` when given, then a sentence naming
-- the exits in `directions_out`, in that order. The sentence is `room_exit_desc` (two %s: the
-- verb, then the exits), or, when that is left out, ' The <room_exit_noun> %s to the %s.'
-- ('road' gives ' The road runs to the east.'). `verb_list` defaults to { 'runs', 'spreads
-- out' }, `room_exit_addt` to ', the %s' and `room_exit_addt_final` to ', and the %s'. The
-- opts table is never changed.
function M.build_room_desc(opts)
  local adder_detail = opts.adder_detail and (' ' .. opts.adder_detail) or ''
  local dirs = opts.directions_out
  -- no obvious exits: no exits sentence
  if #dirs == 0 then return opts.room_desc .. adder_detail end

  local sentence = opts.room_exit_desc
  if sentence == nil and opts.room_exit_noun ~= nil then
    if type(opts.room_exit_noun) ~= 'string' or opts.room_exit_noun == '' then
      error('commons.rooms.build_room_desc: room_exit_noun is a word, as "road"', 2)
    end
    -- a % in the noun is text, not a format slot
    sentence = (' The %s %%s to the %%s.'):format((opts.room_exit_noun:gsub('%%', '%%%%')))
  end
  if sentence == nil then
    error('commons.rooms.build_room_desc: give room_exit_desc (the exits sentence, with two '
      .. '%s: the verb, then the exits) or room_exit_noun (the word, as "road")', 2)
  end
  local verb_list = opts.verb_list or { 'runs', 'spreads out' }
  local addt = opts.room_exit_addt or ', the %s'
  local addt_final = opts.room_exit_addt_final or ', and the %s'

  local verb = verb_list[1]
  local exits
  if #dirs == 1 then
    exits = dirs[1]
  else
    -- three or more exits: the crossroads verb
    if #dirs > 2 then verb = verb_list[2] end
    exits = dirs[1]
    -- the middle exits, then the last with its 'and'
    for i = 2, #dirs - 1 do
      exits = exits .. addt:format(dirs[i])
    end
    exits = exits .. addt_final:format(dirs[#dirs])
  end
  return opts.room_desc .. adder_detail .. sentence:format(verb, exits)
end

-- A fresh opts table for build_room_desc with base's description fields. Set
-- `directions_out` (and `adder_detail`, which may stay nil) for each room.
function M.room_blueprint_factory(base)
  return {
    directions_out = nil,
    room_desc = base.room_desc,
    verb_list = base.verb_list,
    room_exit_desc = base.room_exit_desc,
    room_exit_noun = base.room_exit_noun,
    room_exit_addt = base.room_exit_addt,
    room_exit_addt_final = base.room_exit_addt_final,
    adder_detail = nil,
  }
end

-- `group` as a monster type number: a name in M.GROUPS, or the number.
local function group_number(fn, group)
  local n = group
  if type(n) == 'string' then n = M.GROUPS[n] end
  if math.type(n) ~= 'integer' or n < 0 or n > 38 then
    fail(fn, ("group is a monster type, by name ('Wanderer', 'Group3') or number: not %s")
      :format(tostring(group)))
  end
  return n
end

-- Several monsters given to a spawn group or a basic lair, which take one: a list as
-- `genmonster`, the arena-spawn lair's `monsters`, or numbers loose in the table (as when
-- the braces around a list are left out). Says what to write instead.
local function one_genmonster(fn, opts)
  if type(opts.genmonster) == 'table' or opts.monsters ~= nil or opts[1] ~= nil then
    fail(fn, "genmonster is one monster; for several, use "
      .. (fn == 'lair' and "type = 'arena-spawn'" or "rooms.lair{ type = 'arena-spawn', ... }")
      .. " with monsters = { ... } and max = n")
  end
end

-- The fields of a spawn group, checked, for rooms.spawn_group and a basic rooms.lair (`fn`).
local function spawn_fields(fn, opts)
  one_genmonster(fn, opts)
  for k in pairs(opts) do
    if k ~= 'group' and k ~= 'minlevel' and k ~= 'maxlevel' and k ~= 'maxmonsters'
      and k ~= 'regendelay' and k ~= 'genmonster' and k ~= 'type' then
      fail(fn, ('%s is not a field of a spawn group'):format(tostring(k)))
    end
  end
  local group = group_number(fn, opts.group)
  local function int(name, lo, hi, need)
    local v = opts[name]
    if v == nil and not need then return nil end
    if math.type(v) ~= 'integer' or v < lo or (hi and v > hi) then
      fail(fn, ('%s is a whole number from %d%s: not %s'):format(name, lo,
        hi and (' to ' .. hi) or '', tostring(v)))
    end
    return v
  end
  if (opts.minlevel == nil) ~= (opts.maxlevel == nil) then
    fail(fn, 'give minlevel and maxlevel together, or neither')
  end
  local f = {
    mongroup = group,
    minlevel = int('minlevel', 0),
    maxlevel = int('maxlevel', 0),
    maxmonsters = int('maxmonsters', 1, 15, fn == 'lair'),
    regendelay = int('regendelay', 0),
    genmonster = int('genmonster', 1),
  }
  if f.minlevel and f.minlevel > f.maxlevel then
    fail(fn, ('minlevel %d is above maxlevel %d'):format(f.minlevel, f.maxlevel))
  end
  return f
end

-- The room fields the stock spawner reads: monsters of type `group` (a name in M.GROUPS, or
-- its number) whose genindex is from `minlevel` to `maxlevel` (both or neither), or the
-- room's `genmonster`, up to `maxmonsters`, `regendelay` minutes after a kill. For a room's
-- `spawn`. With only `group`, it's the type whose monsters may wander in.
M.spawn_group = public(function(opts)
  if type(opts) ~= 'table' then fail('spawn_group', 'spawn_group{ group = ..., ... }') end
  if opts.type ~= nil then fail('spawn_group', 'type is a field of rooms.lair') end
  local f = spawn_fields('spawn_group', opts)
  f.spawn = 'group'
  return f
end)

-- The fields of a den.
local DEN_FIELDS = { type = true, group = true, monsters = true, count = true, always = true, few = true,
  delay = true, chance = true, when = true }

-- The fields of an arena-spawn lair.
local ARENA_FIELDS = { type = true, group = true, monsters = true, min = true, max = true,
  per_round = true, chance = true, delay = true, regendelay = true, always = true }

-- A lair. `type` says which kind:
--   'basic' (left out): a stock lair, rooms.spawn_group's fields, `maxmonsters` required (the
--     lair's size), and the room type Lair. It fills up to maxmonsters when a player walks
--     in and no other player is there.
--   'arena-spawn': fills from a list of monsters, as an arena does: each combat round while
--     players are in it, up to `per_round` (1) monsters, until it holds one a player, at
--     least `min` (1) and at most `max` (required, up to 15). `monsters` is a list of numbers,
--     or { number, weight = n }; `chance` (100) the percent a round spawns, `delay` (false)
--     waits out the room's regendelay; `regendelay` sets it, in minutes after a kill, and
--     turns `delay` on. `always` (optional) lists monsters the room keeps one of each,
--     spawned before the list's. `group` (optional) is the room's type for wanderers. The room
--     spawns nothing on its own (no level band) and holds `max`; commons.spawns does the rest.
--   'budget': the first character finds up to `most`, and each one after brings more. The fields of
--     commons.lairs.lair but the room, and `group` as above.
-- For a room's `spawn`.
M.lair = public(function(opts)
  if type(opts) ~= 'table' then fail('lair', 'lair{ group = ..., ... }') end
  local kind = opts.type or 'basic'
  if not M.LAIR_TYPES[kind] then
    fail('lair', ("type is 'basic', 'budget', 'arena-spawn' or 'den': not %s"):format(tostring(opts.type)))
  end
  if kind == 'basic' then
    local f = spawn_fields('lair', opts)
    f.room_type = 'Lair'
    f.spawn = 'lair'
    f.lair_type = 'basic'
    return f
  end
  if kind == 'budget' then
    local own = {}
    for k, v in pairs(opts) do
      if k ~= 'type' and k ~= 'group' then own[k] = v end
    end
    if own.map ~= nil or own.room ~= nil then fail('lair', 'budget: the room is the one it is given to') end
    if own.band ~= nil and type(own.band) == 'table' and type(own.band.group) == 'string' then
      own.band = { group = group_number('lair', own.band.group), minlevel = own.band.minlevel,
        maxlevel = own.band.maxlevel }
    end
    local l, why = lairs.check(own)
    if not l then fail('lair', 'budget: ' .. why) end
    return {
      spawn = 'lair', lair_type = 'budget', budget = own,
      mongroup = opts.group ~= nil and group_number('lair', opts.group) or nil,
      minlevel = 0, maxlevel = 0, maxmonsters = l.limit,
    }
  end
  if kind == 'den' then
    for k in pairs(opts) do
      if not DEN_FIELDS[k] then fail('lair', ('%s is not a field of a den'):format(tostring(k))) end
    end
    local spec, why = spawns.check_den(opts)
    if not spec then fail('lair', 'den: ' .. why) end
    return {
      spawn = 'lair', lair_type = 'den',
      den = { monsters = opts.monsters, count = opts.count, always = opts.always,
        few = opts.few, delay = opts.delay,
        chance = opts.chance, when = opts.when },
      mongroup = opts.group ~= nil and group_number('lair', opts.group) or nil,
      minlevel = 0, maxlevel = 0, maxmonsters = spec.most,
    }
  end
  if opts.genmonster ~= nil or opts[1] ~= nil then
    fail('lair', 'an arena-spawn lair takes its monsters as a list: monsters = { ... }')
  end
  for k in pairs(opts) do
    if not ARENA_FIELDS[k] then
      fail('lair', ('%s is not a field of an arena-spawn lair'):format(tostring(k)))
    end
  end
  local regendelay = opts.regendelay
  if regendelay ~= nil then
    if math.type(regendelay) ~= 'integer' or regendelay < 1 then
      fail('lair', ('arena-spawn: regendelay is a whole number of minutes, 1 or more: not %s')
        :format(tostring(regendelay)))
    end
    if opts.delay == false then
      fail('lair', 'arena-spawn: regendelay waits after a kill, so it needs delay: leave delay out')
    end
  end
  local arena = { monsters = opts.monsters, max = opts.max, per_player = true, min = opts.min,
    per_round = opts.per_round, chance = opts.chance, always = opts.always,
    delay = opts.delay or (regendelay ~= nil or nil) }
  local ok, why = spawns.check(arena)
  if not ok then fail('lair', 'arena-spawn: ' .. why) end
  if opts.max > 15 then fail('lair', ('arena-spawn: max is at most 15: not %d'):format(opts.max)) end
  return {
    spawn = 'lair', lair_type = 'arena-spawn', arena = arena,
    mongroup = opts.group ~= nil and group_number('lair', opts.group) or nil,
    minlevel = 0, maxlevel = 0, maxmonsters = opts.max, regendelay = regendelay,
  }
end)

-- Checks `spawn`, a room's spawn group or lair, for `fn`; `fields` are the room's others.
local function check_spawn(fn, key, spawn, fields)
  if spawn == nil then return end
  if type(spawn) ~= 'table' or (spawn.spawn ~= 'group' and spawn.spawn ~= 'lair') then
    fail(fn, ('room %s: spawn is rooms.spawn_group{...} or rooms.lair{...}'):format(key))
  end
  for k in pairs(fields or {}) do
    -- an arena-spawn lair is filled by script in a room of any type: a shop, say, with its keeper
    if SPAWN_FIELDS[k] and not (k == 'room_type' and spawn.lair_type == 'arena-spawn') then
      fail(fn, ('room %s: give spawn or %s, not both'):format(key, k))
    end
  end
end

-- Checks `on`, a room's own hooks: { event = function, ... }.
local function check_on(fn, key, on)
  if on == nil then return end
  if type(on) ~= 'table' then
    fail(fn, ('room %s: on is a table of hooks, { tick = function(ctx) ... end }'):format(key))
  end
  for event, f in pairs(on) do
    if type(event) ~= 'string' or type(f) ~= 'function' then
      fail(fn, ('room %s: on.%s is a function'):format(key, tostring(event)))
    end
  end
end

-- The short names of the directions, for a command's ways named after them ('jump e').
local SHORT_DIRS = { north = 'n', south = 's', east = 'e', west = 'w', northeast = 'ne',
  northwest = 'nw', southeast = 'se', southwest = 'sw', up = 'u', down = 'd' }

local WAY_FIELDS = { to = true, you = true, room = true, arrive = true, land = true, damage = true }

-- Checks `commands`, a room's own commands, and returns them checked:
--   { word = { usage = '...', min = n, ways = { way = { to, you, room, arrive, land, damage } } } }
-- `to` is a room (a name in the graph, or { map = m, room = r }) or a list of them, each
-- with `weight` (1); `you` the player's line; `room` and `arrive` the lines the room left and
-- the room arrived in see, `%s` the player's name. `land` is the player's line once they're there,
-- and `damage`, { least, most }, what landing costs them.
local function check_commands(fn, key, commands)
  if commands == nil then return nil end
  local function bad(what) fail(fn, ('room %s: %s'):format(key, what)) end
  if type(commands) ~= 'table' then bad('commands is a table, { word = { ways = { ... } } }') end
  local out = {}
  for word, c in pairs(commands) do
    if type(word) ~= 'string' or not word:match('^%a[%w_]*$') then
      bad(('commands: %s is not a command word (letters, digits and _)'):format(tostring(word)))
    end
    local at = 'commands.' .. word
    if type(c) ~= 'table' or type(c.ways) ~= 'table' or next(c.ways) == nil then
      bad(at .. ' needs ways = { way = { to = ..., you = ... } }')
    end
    for k in pairs(c) do
      if k ~= 'ways' and k ~= 'usage' and k ~= 'min' then
        bad(('%s.%s is not a field of a command (ways, usage, min)'):format(at, tostring(k)))
      end
    end
    if c.usage ~= nil and type(c.usage) ~= 'string' then bad(at .. '.usage is a line') end
    local min = c.min or #word
    if math.type(min) ~= 'integer' or min < 1 or min > #word then
      bad(('%s.min is a whole number from 1 to %d'):format(at, #word))
    end
    local ways = {}
    for way, w in pairs(c.ways) do
      local wat = ('%s.ways.%s'):format(at, tostring(way))
      if type(way) ~= 'string' or not way:match('^%a[%w_]*$') then
        bad(wat .. ' is not a word')
      end
      if type(w) ~= 'table' then bad(wat .. ' is { to = ..., you = ... }') end
      for k in pairs(w) do
        if not WAY_FIELDS[k] then
          bad(('%s.%s is not a field of a way (to, you, room, arrive, land, damage)'):format(wat, tostring(k)))
        end
      end
      -- the player's line, or lines: a list is told a line at a time
      local you = w.you
      if type(you) == 'table' then
        if #you == 0 then bad(wat .. ".you is the player's line, or a list of lines") end
        for i, l in pairs(you) do
          if math.type(i) ~= 'integer' or type(l) ~= 'string' then
            bad(wat .. ".you is the player's line, or a list of lines")
          end
        end
      elseif type(you) ~= 'string' then
        bad(wat .. ".you is the player's line, or a list of lines")
      end
      for _, k in ipairs({ 'room', 'arrive', 'land' }) do
        if w[k] ~= nil and type(w[k]) ~= 'string' then bad(('%s.%s is a line'):format(wat, k)) end
      end
      local hurt = w.damage
      if hurt ~= nil and (type(hurt) ~= 'table' or math.type(hurt[1]) ~= 'integer'
          or math.type(hurt[2]) ~= 'integer' or hurt[1] < 1 or hurt[2] < hurt[1]) then
        bad(wat .. '.damage is { least, most }, whole numbers from 1')
      end
      -- a way with no `to` only tells: READ MAP, LOOK UNDER BED
      if w.to == nil then
        if w.arrive ~= nil then bad(wat .. ".arrive is the room reached's line: give `to`") end
        if w.land ~= nil or hurt ~= nil then bad(wat .. ': land and damage come with `to`') end
        ways[way:lower()] = { you = w.you, room = w.room }
        goto next_way
      end
      -- one room, or a list by weight
      local list = w.to
      if type(list) == 'string' or (type(list) == 'table' and list.map ~= nil) then
        list = { list }
      end
      if type(list) ~= 'table' or #list == 0 then
        bad(wat .. '.to is a room, or a list of rooms with weights')
      end
      local to = {}
      for i, dest in ipairs(list) do
        local weight = type(dest) == 'table' and dest.weight or 1
        if math.type(weight) ~= 'integer' or weight < 1 then
          bad(('%s.to[%d]: weight is a whole number, 1 or more'):format(wat, i))
        end
        if type(dest) == 'table' then
          if math.type(dest.map) ~= 'integer' or math.type(dest.room) ~= 'integer' then
            bad(('%s.to[%d] is a room: its name, or { map = m, room = r }'):format(wat, i))
          end
          to[i] = { map = dest.map, room = dest.room, weight = weight }
        elseif type(dest) == 'string' and dest ~= '' then
          to[i] = { name = dest, weight = weight }
        else
          bad(('%s.to[%d] is a room: its name, or { map = m, room = r }'):format(wat, i))
        end
      end
      ways[way:lower()] = { to = to, you = w.you, room = w.room, arrive = w.arrive,
        land = w.land, damage = hurt }
      ::next_way::
    end
    out[word:lower()] = { usage = c.usage, min = min, ways = ways }
  end
  return out
end

-- Registers a room's commands, once its number is known: each is a script command that takes
-- the line only in that room. `where(name)` gives a graph room's { map, room }.
-- A way's `you`: one line, or a list told a line at a time.
local function tell_lines(p, you)
  if type(you) == 'table' then
    for _, l in ipairs(you) do p:tell(l) end
  else
    p:tell(you)
  end
end

local function register_commands(map, number, commands, where)
  for word, c in pairs(commands) do
    -- the ways by every word they answer to: their own, and a direction's short name
    local by = {}
    for way, w in pairs(c.ways) do
      local to, total = nil, 0
      for i, dest in ipairs(w.to or {}) do
        to = to or {}
        local at = dest.name and where(dest.name) or dest
        to[i] = { map = at.map, room = at.room, weight = dest.weight }
        total = total + dest.weight
      end
      local entry = { to = to, total = total, you = w.you, room = w.room, arrive = w.arrive,
        land = w.land, damage = w.damage }
      by[way] = entry
      if SHORT_DIRS[way] then by[SHORT_DIRS[way]] = entry end
    end
    sm.command {
      word = word, min = c.min,
      run = function(p, words)
        if p.map ~= map or p.room ~= number then return false end
        local w = by[(words[1] or ''):lower()]
        if w == nil then
          if c.usage then p:tell(c.usage) return end
          return false
        end
        if w.to == nil then
          -- only told: nobody moves
          tell_lines(p, w.you)
          if w.room then p:say_room(w.room:format(p.name)) end
          return
        end
        local r = math.random(w.total)
        local dest = w.to[#w.to]
        for _, d in ipairs(w.to) do
          r = r - d.weight
          if r <= 0 then dest = d break end
        end
        tell_lines(p, w.you)
        if w.room then p:say_room(w.room:format(p.name)) end
        if not sm.room.move(dest.map, dest.room, p) then return end
        if w.arrive then
          sm.room.tell(dest.map, dest.room, w.arrive:format(p.name), nil, { except = p })
        end
        if w.land then p:tell(w.land) end
        -- last: it may kill them
        if w.damage then p:damage(math.random(w.damage[1], w.damage[2])) end
      end,
    }
  end
end

-- Gives a room commands of its own, as a spec's `commands` does (check_commands), once it has its number. Each
-- `to` is a room by map and number.
M.commands = public(function(map, room, commands)
  if math.type(map) ~= 'integer' or math.type(room) ~= 'integer' then
    fail('commands', 'commands(map, room, commands): the room by map and number')
  end
  local at = ('%d/%d'):format(map, room)
  register_commands(map, room, check_commands('commands', at, commands) or {}, function(name)
    fail('commands', ('room %s: `to` is { map = m, room = r }, not %s'):format(at, name))
  end)
end)

-- Adds a spawn group's room fields to `def`, a room's sm.define.room fields.
local function add_spawn(def, spawn)
  if spawn == nil then return end
  for k, v in pairs(spawn) do
    if k ~= 'spawn' and k ~= 'lair_type' and k ~= 'arena' and k ~= 'den' and k ~= 'budget' then def[k] = v end
  end
end

-- An empty graph: its rooms by id, and the order they were added in.
function M.graph()
  return { rooms = {}, order = {} }
end

local function is_graph(g)
  return type(g) == 'table' and type(g.rooms) == 'table' and type(g.order) == 'table'
end

local function need_graph(fn, g)
  if not is_graph(g) then fail(fn, 'the first argument is a graph from rooms.graph()') end
end

-- Sets room `from`'s exit `dir` to `to`. The same exit twice is fine; a different room
-- through an exit already used is an error.
-- The exit builders' kinds, as `exit_kind` names them.
local EXIT_KINDS = { door = true, command = true, hidden = true }

-- A door or a gate, for an exit: `rooms.link(g, from, dir, to, { exit = rooms.door{...} })`,
-- a path's `path_exit_list`, or a side room's `via`. One door seen from both rooms: the way
-- back is the same door, as the server needs for opening, locking and picking to change both.
--   gate        true: a Gate rather than a Door (they play alike)
--   lock        'open', 'closed' (left out) or 'locked'
--   bonus       added to the bash and pick-lock chances: -20 is harder, -250 near hopeless;
--               above 0 it never locks
--   open_steps  steps it stays open or unlocked once opened, 0 by default
--   key         the item that unlocks it: a number, or an sm.id name; nil for none
local DOOR_FIELDS = { gate = true, lock = true, bonus = true, open_steps = true, key = true }
local LOCKS = { open = true, closed = true, locked = true }
M.door = public(function(opts)
  opts = opts or {}
  if type(opts) ~= 'table' then fail('door', 'door{ lock = ..., bonus = ..., ... }') end
  for k in pairs(opts) do
    if not DOOR_FIELDS[k] then
      fail('door', ('%s is not a field of a door (gate, lock, bonus, open_steps, key)')
        :format(tostring(k)))
    end
  end
  if opts.gate ~= nil and type(opts.gate) ~= 'boolean' then fail('door', 'gate is true or false') end
  local lock = opts.lock or 'closed'
  if not LOCKS[lock] then
    fail('door', ("lock is 'open', 'closed' or 'locked': not %s"):format(tostring(lock)))
  end
  local bonus = opts.bonus or 0
  if math.type(bonus) ~= 'integer' or bonus < -32768 or bonus > 32767 then
    fail('door', ('bonus is a whole number: not %s'):format(tostring(bonus)))
  end
  if bonus > 0 and lock == 'locked' then
    fail('door', 'a door with a bonus above 0 never locks: give lock or the bonus, not both')
  end
  local steps = opts.open_steps or 0
  if math.type(steps) ~= 'integer' or steps < 0 then
    fail('door', ('open_steps is a whole number, 0 or more: not %s'):format(tostring(steps)))
  end
  local key = opts.key
  if key ~= nil and not ((math.type(key) == 'integer' and key > 0)
      or (type(key) == 'string' and key ~= '')) then
    fail('door', ('key is an item: a number, or an sm.id name: not %s'):format(tostring(key)))
  end
  return { exit_kind = 'door', both = true, type = opts.gate and 'gate' or 'door',
    settings = { lock = lock, bonus = bonus, open_steps = steps, key = key } }
end)

-- A command exit, a Text exit: one never listed among the room's exits, taken by typing its
-- words rather than its direction, as the Darkwood's GO PATH (1/1398) is. It takes a direction
-- slot of the room all the same. Give it where the graph makes an exit, as rooms.door is.
--   words   1 to 3 lines that take it: { 'go path', 'enter path', 'walk path' }
--   you     what the player sees going through
--   leave   what the room left sees, %s the player
--   arrive  what the room reached sees, %s the player
--   back    the way back: a plain exit when left out (listed, taken by its direction), or
--           rooms.command_exit{...} for words of its own
-- define writes the words and the three lines as the pack's messages, named for the room and
-- the direction: '<room>_<dir>_words' and '<room>_<dir>_way'.
local COMMAND_FIELDS = { words = true, you = true, leave = true, arrive = true, back = true }
M.command_exit = public(function(opts)
  if type(opts) ~= 'table' then
    fail('command_exit', "command_exit{ words = { 'go path' }, you = ..., leave = ..., arrive = ... }")
  end
  for k in pairs(opts) do
    if not COMMAND_FIELDS[k] then
      fail('command_exit', ('%s is not a field of a command exit (words, you, leave, arrive, back)')
        :format(tostring(k)))
    end
  end
  local words = opts.words
  if type(words) == 'string' then words = { words } end
  if type(words) ~= 'table' or #words < 1 or #words > 3 then
    fail('command_exit', "words is 1 to 3 lines that take the exit: { 'go path', 'enter path' }")
  end
  for k, w in pairs(words) do
    if math.type(k) ~= 'integer' or type(w) ~= 'string' or not w:find('%S') then
      fail('command_exit', ('words[%s] is a line to type: not %s'):format(tostring(k), tostring(w)))
    end
  end
  for _, k in ipairs({ 'you', 'leave', 'arrive' }) do
    if type(opts[k]) ~= 'string' or opts[k] == '' then
      fail('command_exit', ('%s is a line of text: what %s'):format(k, ({
        you = 'the player sees going through', leave = 'the room left sees, %s the player',
        arrive = 'the room reached sees, %s the player' })[k]))
    end
  end
  local back = opts.back
  if back ~= nil and not (type(back) == 'table' and back.exit_kind == 'command') then
    fail('command_exit', 'back is left out (a plain way back) or rooms.command_exit{...}')
  end
  if back and back.back then
    fail('command_exit', "back's own `back` is this exit: leave it out")
  end
  local list = {}
  for i, w in ipairs(words) do list[i] = w end
  return { exit_kind = 'command', type = 'text', unlisted = true, back = back,
    words = list, lines = { opts.you, opts.leave, opts.arrive } }
end)

-- A hidden exit: one a player finds with SEARCH, and then takes by its direction. The way back is
-- a plain exit, so nobody is stuck on the other side. Give it where the graph makes an exit, as
-- rooms.door is.
--   bonus   added to the chance a search finds it, -100 to 100
--   on      the exit's hooks, { before_search = fn, found = fn, before_pass = fn, ... }: a
--           before_pass that answers true for a monster lets it through, which no monster
--           otherwise goes
local HIDDEN_FIELDS = { bonus = true, on = true }
M.hidden_exit = public(function(opts)
  opts = opts or {}
  if type(opts) ~= 'table' then fail('hidden_exit', 'hidden_exit{ bonus = n, on = { ... } }') end
  for k in pairs(opts) do
    if not HIDDEN_FIELDS[k] then
      fail('hidden_exit', ('%s is not a field of a hidden exit (bonus, on)'):format(tostring(k)))
    end
  end
  local bonus = opts.bonus
  if bonus ~= nil and (math.type(bonus) ~= 'integer' or bonus < -100 or bonus > 100) then
    fail('hidden_exit', ('bonus is a whole number from -100 to 100: not %s'):format(tostring(bonus)))
  end
  for event, f in pairs(opts.on or {}) do
    if type(event) ~= 'string' or type(f) ~= 'function' then
      fail('hidden_exit', ('on.%s is a function'):format(tostring(event)))
    end
  end
  return { exit_kind = 'hidden', type = 'hidden', unlisted = true,
    settings = { search = true, search_bonus = bonus, on = opts.on } }
end)

local function set_exit(g, from, dir, to, fn, kind, why)
  local r = g.rooms[from]
  local had = r.exits[dir]
  if had ~= nil then
    local same = (had == to or (type(had) == 'table' and type(to) == 'table'
      and had.map == to.map and had.room == to.room)) and r.exit_kinds[dir] == kind
    if not same then fail(fn, ('room %s already has an exit %s%s'):format(from, dir, why or '')) end
    return
  end
  r.exits[dir] = to
  r.exit_kinds[dir] = kind
  r.exit_order[#r.exit_order + 1] = dir
end

-- Adds a room of the world (a stock room) to the graph, under the name `key`, so paths can
-- start or end at it and links reach it both ways. `ref` is the room, { map = m, room = r }.
-- define doesn't make it: it changes it with sm.define.room{ change = ref, ... }, adding the
-- exits the graph gives it (its own exits in other directions stay) and `fields`, other
-- sm.define.room fields to change (`name`, `desc`, `on`, ...), when given; `spawn` in them is
-- a rooms.spawn_group or rooms.lair to give it. Returns key.
M.existing = public(function(g, key, ref, fields)
  need_graph('existing', g)
  if type(key) ~= 'string' or key == '' then
    fail('existing', "existing(g, key, { map = m, room = r }): key is the room's name in the graph")
  end
  if g.rooms[key] then fail('existing', ('there is already a room %s'):format(key)) end
  if type(ref) ~= 'table' or math.type(ref.map) ~= 'integer' or math.type(ref.room) ~= 'integer' then
    fail('existing', ('room %s: the room is { map = m, room = r }, by number'):format(key))
  end
  if fields ~= nil and type(fields) ~= 'table' then
    fail('existing', 'fields is a table of sm.define.room fields')
  end
  local copy = {}
  for k, v in pairs(fields or {}) do
    if k == 'id' or k == 'change' or k == 'exits' or k == 'map' then
      fail('existing', ('room %s: fields can\'t give `%s`'):format(key, k))
    end
    if k ~= 'spawn' and k ~= 'commands' then copy[k] = v end
  end
  local spawn = fields and fields.spawn
  check_spawn('existing', key, spawn, copy)
  check_on('existing', key, copy.on)
  g.rooms[key] = { id = key, existing = ref, fields = copy, exits = {}, exit_kinds = {},
    exit_order = {},
    spawn = spawn, commands = check_commands('existing', key, fields and fields.commands) }
  g.order[#g.order + 1] = key
  return key
end)

-- Adds a room to the graph (see M.room); `fn` names the public function for errors.
local function add_room(fn, g, spec)
  need_graph(fn, g)
  if type(spec) ~= 'table' or type(spec.id) ~= 'string' or spec.id == '' then
    fail(fn, 'a room needs an `id`')
  end
  local id = spec.id
  if g.rooms[id] then fail(fn, ('there is already a room %s'):format(id)) end
  local fields = {}
  for k, v in pairs(spec) do
    if not SPEC_FIELDS[k] then fields[k] = v end
  end
  check_spawn(fn, id, spec.spawn, fields)
  check_on(fn, id, fields.on)
  g.rooms[id] = {
    id = id, fields = fields, exits = {}, exit_kinds = {}, exit_order = {},
    room_blueprint = spec.room_blueprint, adder_detail = spec.adder_detail, spawn = spec.spawn,
    commands = check_commands(fn, id, spec.commands),
  }
  g.order[#g.order + 1] = id
  if spec.exits ~= nil then
    if type(spec.exits) ~= 'table' then fail(fn, 'exits is a table of direction = room') end
    for _, dir in ipairs(DIRS) do
      if spec.exits[dir] ~= nil then set_exit(g, id, dir, spec.exits[dir], fn) end
    end
  end
  return id
end

-- Adds a room to the graph. `spec` holds sm.define.room's fields (`name`, `desc`, `map`,
-- `on`, ...), passed on as they are, and:
--   id              its name (required), unique in the graph
--   exits           exits of its own, { west = 'other_room' } or { east = { map, room } },
--                   one way: link both ways with M.link
--   room_blueprint  description fields for build_room_desc, in place of `desc`: the
--                   description is written at define time, naming the room's exits then
--   adder_detail    a sentence for the blueprint's description, after its base
--   spawn           rooms.spawn_group{...} or rooms.lair{...}, in place of the spawn fields
--   on              the room's own hooks, { tick = function(ctx) ... end, ... }
-- Returns the id.
M.room = public(function(g, spec) return add_room('room', g, spec) end)

-- Links that name a room not yet in the graph, finished by define (finish_links) once every
-- room is in: so the order a pack adds its rooms and paths in doesn't matter.
local function later(g, link)
  g.pending = g.pending or {}
  g.pending[#g.pending + 1] = link
end

-- The exit and its way back (see M.link); `fn` names the public function for errors. A link
-- naming a room not yet in the graph waits for define, unless `final` (define finishing it):
-- `from` not there waits whole; `to` not there gets its way back then, if it has come by then
-- (a name still missing is a room outside the graph, which gives its own way back).
local function add_link(fn, g, from, dir, to, opts, final)
  need_graph(fn, g)
  if type(from) ~= 'string' or (final and not g.rooms[from]) then
    fail(fn, ('no room %s in the graph'):format(tostring(from)))
  end
  if not M.BACK[dir] then fail(fn, ('%s is not a direction'):format(tostring(dir))) end
  if to == nil then fail(fn, 'link(g, from, direction, to)') end
  if opts ~= nil and type(opts) ~= 'table' then fail(fn, 'opts is { one_way = true, exit = ... }') end
  for k in pairs(opts or {}) do
    if k ~= 'one_way' and k ~= 'exit' then
      fail(fn, ('%s is not a link option (one_way, exit)'):format(tostring(k)))
    end
  end
  local kind = opts and opts.exit
  if kind ~= nil and not (type(kind) == 'table' and EXIT_KINDS[kind.exit_kind]) then
    fail(fn, 'exit is an exit builder\'s: rooms.door{ ... }, rooms.command_exit{ ... } or rooms.hidden_exit{ ... }')
  end
  if not g.rooms[from] then
    later(g, { fn = fn, from = from, dir = dir, to = to, opts = opts })
    return
  end
  local one_way = opts and opts.one_way
  local inside = type(to) == 'string' and g.rooms[to] ~= nil
  -- `to` named, but not added yet: it may come before define
  local coming = not final and not inside and not one_way and type(to) == 'string'
  if kind and (kind.both or kind.back) and coming then
    -- one door, or words both ways: made whole once `to` is in
    later(g, { fn = fn, from = from, dir = dir, to = to, opts = opts })
    return
  end
  if kind and kind.both and not (inside and not opts.one_way) then
    fail(fn, ('a %s from %s %s is one door seen from both rooms: %s must be a room of the graph, '
      .. 'and the link both ways'):format(kind.type, from, dir, tostring(to)))
  end
  if kind and kind.back and not (inside and not opts.one_way) then
    fail(fn, ('a command exit from %s %s has a `back`: %s must be a room of the graph, and the link '
      .. 'both ways'):format(from, dir, tostring(to)))
  end
  -- a link define finishes says so, since the error is raised at define's line
  local why = final and (': the link from %s %s, made once both rooms were added'):format(from, dir)
    or nil
  set_exit(g, from, dir, to, fn, kind, why)
  if inside and not one_way then
    set_exit(g, to, M.BACK[dir], from, fn, kind and (kind.both and kind or kind.back) or nil, why)
  elseif coming then
    later(g, { fn = fn, back = true, room = to, dir = M.BACK[dir], target = from })
  end
end

-- Finishes the links that waited for a room (see `later`), in the order they were made.
local function finish_links(g)
  local list = g.pending or {}
  g.pending = {}
  for _, l in ipairs(list) do
    if l.back then
      if g.rooms[l.room] then
        set_exit(g, l.room, l.dir, l.target, l.fn, nil,
          (': it would be the way back to %s, which leads into it'):format(l.target))
      end
    else
      add_link(l.fn, g, l.from, l.dir, l.to, l.opts, true)
    end
  end
end

-- An exit from room `from` through `dir` to `to`, and the way back from `to` through the
-- opposite direction when `to` is a room of the graph. Either room may be added before or
-- after the link: define finishes it. `to` may also be a room outside the graph, by name or
-- `{ map = m, room = r }`: that room's own exit back is given in its own definition.
-- `opts.one_way = true` leaves out the way back.
M.link = public(function(g, from, dir, to, opts) add_link('link', g, from, dir, to, opts) end)

-- One room off room `from`, a room of the graph (added before or after): `from` gets the exit
-- `dir` into it, and it gets the way back. `spec` is M.room's (`id`, `name`, `desc` or `room_blueprint`, `spawn`,
-- `on`, ...). `from` already having an exit `dir` is an error, as is `spec.exits` giving
-- the way back. Returns the id.
M.side_room = public(function(g, from, dir, spec)
  need_graph('side_room', g)
  if type(from) ~= 'string' or from == '' then
    fail('side_room', ('side_room(g, from, direction, spec): from is a room\'s name, not %s')
      :format(tostring(from)))
  end
  if not M.BACK[dir] then fail('side_room', ('%s is not a direction'):format(tostring(dir))) end
  if g.rooms[from] and g.rooms[from].exits[dir] ~= nil then
    fail('side_room', ('room %s already has an exit %s'):format(from, dir))
  end
  if type(spec) == 'table' and type(spec.exits) == 'table' and spec.exits[M.BACK[dir]] ~= nil then
    fail('side_room', ('room %s: its way back, %s, is made for it'):format(
      tostring(spec.id), M.BACK[dir]))
  end
  local id = add_room('side_room', g, spec)
  add_link('side_room', g, from, dir, id, spec.via ~= nil and { exit = spec.via } or nil)
  return id
end)

-- Adds one room for each step of `opts.path`, each linked both ways to the one before (the
-- first to `opts.origin`) and the one after. With `opts.to`, the last step leads into that
-- room instead of a new one. Returns the new rooms' ids, in order.
--   path                the direction each room is reached in from the one before
--   origin              where the path starts: a room of the graph, added before or after (a
--                       branch off it, linked both ways), or one outside it, by name or
--                       { map, room } (only the first room's way back is made)
--   to                  where the path ends, or nil: the last direction is the step into it,
--                       so the path adds one room fewer. A room of the graph, added before or
--                       after, is joined both ways (a loop, or two paths meeting); one outside
--                       it gets only the exit to it
--   path_id_base        the rooms' ids, with one %d for the room's number: 'trade_road_%d'
--   path_id_start       the first room's number, 1 when left out: a path that carries on
--                       another's numbering (after a single room between them) starts higher
--   path_map_name       the name every room is shown by
--   path_room_list      single rooms by number, in place of the path's own there:
--                       { [17] = { id = 'western_bridge', name = ..., desc = ..., ... } },
--                       M.room's spec; they take nothing of the path's (name, blueprint,
--                       spawn, fields), so the lists below can't name them
--   path_addendum_list  extra details by number, { [2] = '...' }, or nil
--   room_blueprints     the description fields of build_room_desc
--   spawn               rooms.spawn_group{...} or rooms.lair{...} for every room, or nil
--   path_spawn_list     a spawn group or lair by number, in place of `spawn` there:
--                       { [17] = rooms.lair{...} }
--   path_handler_list   a room's own hooks by number: { [5] = { tick = function(ctx) ... end } }
--   fields              other sm.define.room fields for every room (light, map, ...)
-- The lists are keyed by the room's number, the %d of its id: the step, counted from
-- path_id_start.
M.path = public(function(g, opts)
  need_graph('path', g)
  if type(opts) ~= 'table' or type(opts.path) ~= 'table' or #opts.path == 0 then
    fail('path', 'path is a list of directions')
  end
  if type(opts.path_id_base) ~= 'string' or not opts.path_id_base:find('%d', 1, true) then
    fail('path', "path_id_base is the rooms' ids with a %d for the step: 'trade_road_%d'")
  end
  for i, dir in ipairs(opts.path) do
    if not M.BACK[dir] then fail('path', ('path[%d]: %s is not a direction'):format(i, tostring(dir))) end
  end
  local steps = #opts.path
  if opts.to ~= nil then
    steps = steps - 1
    if steps == 0 and type(opts.origin) ~= 'string' then
      fail('path', 'a one-step path with `to` joins origin to it: origin must be a room of the graph')
    end
  end
  local first = opts.path_id_start or 1
  if math.type(first) ~= 'integer' or first < 1 then
    fail('path', ('path_id_start is a whole number, 1 or more: not %s'):format(tostring(first)))
  end
  local last = first + steps - 1
  -- the lists by number: each a number of a room the path makes
  local function by_number(name)
    local list = opts[name] or {}
    if type(list) ~= 'table' then fail('path', ('%s is a table by room number'):format(name)) end
    for n in pairs(list) do
      if math.type(n) ~= 'integer' or n < first or n > last then
        fail('path', ('%s[%s]: the path has no room %s (its rooms are %d to %d)'):format(
          name, tostring(n), tostring(n), first, last))
      end
    end
    return list
  end
  local singles = by_number('path_room_list')
  local addenda = by_number('path_addendum_list')
  local spawn_list = by_number('path_spawn_list')
  local handlers = by_number('path_handler_list')
  -- the exit into each room by number, and into `to` (one past the last) when there is one
  local exit_list = opts.path_exit_list or {}
  if type(exit_list) ~= 'table' then fail('path', 'path_exit_list is a table by room number') end
  local into_to = opts.to ~= nil and last + 1 or nil
  for n in pairs(exit_list) do
    if math.type(n) ~= 'integer' or n < first or (n > last and n ~= into_to) then
      fail('path', ('path_exit_list[%s]: the path has no exit into room %s (its rooms are %d to %d%s)')
        :format(tostring(n), tostring(n), first, last, into_to and (', and %d its `to`'):format(into_to) or ''))
    end
  end
  local function exit_into(n)
    return exit_list[n] ~= nil and { exit = exit_list[n] } or nil
  end
  if next(handlers) and opts.fields and opts.fields.on ~= nil then
    fail('path', 'give path_handler_list or fields.on, not both')
  end
  -- a single room takes only its own spec: a list naming its number is a mistake
  for n, spec in pairs(singles) do
    if type(spec) ~= 'table' or type(spec.id) ~= 'string' or spec.id == '' then
      fail('path', ('path_room_list[%d] is a room spec with its own id'):format(n))
    end
    for _, name in ipairs({ 'path_addendum_list', 'path_spawn_list', 'path_handler_list' }) do
      if opts[name] and opts[name][n] ~= nil then
        fail('path', ('%s[%d]: room %d is the single room %s, which takes only its own spec')
          :format(name, n, n, spec.id))
      end
    end
  end
  local ids = {}
  for i = 1, steps do
    local dir = opts.path[i]
    local n = first + i - 1
    local spec = singles[n]
    if spec == nil then
      spec = { id = opts.path_id_base:format(n), name = opts.path_map_name,
        room_blueprint = opts.room_blueprints, adder_detail = addenda[n],
        spawn = spawn_list[n] or opts.spawn }
      for k, v in pairs(opts.fields or {}) do spec[k] = v end
      if handlers[n] ~= nil then spec.on = handlers[n] end
    end
    local id = add_room('path', g, spec)
    if i == 1 then
      if opts.origin ~= nil then
        if type(opts.origin) == 'string' and g.rooms[opts.origin] then
          add_link('path', g, opts.origin, dir, id, exit_into(n))
        elseif exit_list[n] ~= nil then
          if type(opts.origin) ~= 'string' then
            fail('path', ('path_exit_list[%d]: a door into the first room joins it to origin, '
              .. 'so origin must be a room of the graph'):format(n))
          end
          -- an origin not added yet: define makes the door once it is
          add_link('path', g, opts.origin, dir, id, exit_into(n))
        else
          -- the way back; an origin added later gets its exit into the path then
          add_link('path', g, id, M.BACK[dir], opts.origin)
        end
      elseif exit_list[n] ~= nil then
        fail('path', ('path_exit_list[%d]: the first room has no way in without an origin'):format(n))
      end
    else
      add_link('path', g, ids[i - 1], dir, id, exit_into(n))
    end
    ids[i] = id
  end
  if opts.to ~= nil then
    add_link('path', g, ids[steps] or opts.origin, opts.path[#opts.path], opts.to,
      into_to and exit_into(into_to))
  end
  return ids
end)

-- The edges of a grid that a way in going `dir` may reach, and how an error names them.
local GRID_EDGES = {
  [M.N] = { 'bottom' }, [M.S] = { 'top' }, [M.E] = { 'left' }, [M.W] = { 'right' },
  [M.NE] = { 'bottom', 'left' }, [M.NW] = { 'bottom', 'right' },
  [M.SE] = { 'top', 'left' }, [M.SW] = { 'top', 'right' },
}

local function on_edge(edge, x, y, width, height)
  if edge == 'bottom' then return y == 0 end
  if edge == 'top' then return y == height - 1 end
  if edge == 'left' then return x == 0 end
  return x == width - 1
end

local function edge_text(edge, width, height)
  if edge == 'bottom' then return 'the bottom row (y = 0)' end
  if edge == 'top' then return ('the top row (y = %d)'):format(height - 1) end
  if edge == 'left' then return 'the left column (x = 0)' end
  return ('the right column (x = %d)'):format(width - 1)
end

-- The fields rooms.grid and rooms.polygon share, and each one's own, so a path's field name given by
-- habit is caught.
local AREA_FIELDS = {
  origin = true, direction = true, entry = true,
  grid_id_base = true, grid_map_name = true, grid_room_list = true, grid_addendum_list = true,
  grid_spawn_list = true, grid_handler_list = true, grid_wall_list = true, spawn = true,
  room_blueprints = true, fields = true,
}
local GRID_FIELDS = { width = true, height = true }
local POLYGON_FIELDS = { vertices = true, holes = true }

local function cell_key(x, y) return ('%d,%d'):format(x, y) end

-- A cell written 'x,y' as its x and y, or nil.
local function read_cell(k)
  if type(k) ~= 'string' then return nil end
  local x, y = k:match('^%s*(%d+)%s*,%s*(%d+)%s*$')
  if x then return tonumber(x), tonumber(y) end
end

-- `opts` is a table, with no field but the shared ones and `own`.
local function check_area_fields(fn, opts, own, usage)
  if type(opts) ~= 'table' then fail(fn, usage) end
  for k in pairs(opts) do
    if not AREA_FIELDS[k] and not own[k] then
      local hint = type(k) == 'string' and k:match('^path_(.+)$')
      fail(fn, ('%s is not a field of a %s%s'):format(tostring(k), fn,
        hint and AREA_FIELDS['grid_' .. hint] and (' (a %s has grid_%s)'):format(fn, hint) or ''))
    end
  end
end

-- Adds the rooms of an area laid on the square grid, for rooms.grid and rooms.polygon (`fn`):
--   cells        its cells in order, { { x = 0, y = 0 }, ... }
--   has          the same by key, { ['0,0'] = true }
--   span         where its cells are, for errors
--   check_entry  check_entry(entry, dir) fails when origin can't lead into that cell
local function add_area(fn, g, opts, cells, has, span, check_entry)
  local base = opts.grid_id_base
  if type(base) ~= 'string' or select(2, base:gsub('%%d', '')) ~= 2 then
    fail(fn, "grid_id_base is the rooms' ids with two %d, for x and y: 'farm_field_%d_%d'")
  end
  -- the lists by cell, each key turned to its 'x,y'
  local function by_cell(name)
    local list = opts[name] or {}
    if type(list) ~= 'table' then fail(fn, ("%s is a table by cell, { ['2,3'] = ... }"):format(name)) end
    local out = {}
    for k, v in pairs(list) do
      local x, y = read_cell(k)
      if not x then
        fail(fn, ("%s[%s]: a cell is written 'x,y', as '2,3'"):format(name, tostring(k)))
      end
      local cell = cell_key(x, y)
      if not has[cell] then
        fail(fn, ('%s[%s]: the %s has no cell %s (%s)'):format(name, k, fn, cell, span))
      end
      if out[cell] ~= nil then fail(fn, ('%s names cell %s twice'):format(name, cell)) end
      out[cell] = v
    end
    return out
  end
  local singles = by_cell('grid_room_list')
  local addenda = by_cell('grid_addendum_list')
  local spawn_list = by_cell('grid_spawn_list')
  local handlers = by_cell('grid_handler_list')
  if next(handlers) and opts.fields and opts.fields.on ~= nil then
    fail(fn, 'give grid_handler_list or fields.on, not both')
  end
  for k, spec in pairs(singles) do
    if type(spec) ~= 'table' or type(spec.id) ~= 'string' or spec.id == '' then
      fail(fn, ("grid_room_list['%s'] is a room spec with its own id"):format(k))
    end
    for _, name in ipairs({ { 'grid_addendum_list', addenda }, { 'grid_spawn_list', spawn_list },
        { 'grid_handler_list', handlers } }) do
      if name[2][k] ~= nil then
        fail(fn, ("%s['%s']: cell %s is the single room %s, which takes only its own spec")
          :format(name[1], k, k, spec.id))
      end
    end
  end
  -- [cell] = { [direction] = true }: the sides with a wall
  local walls = {}
  for k, sides in pairs(by_cell('grid_wall_list')) do
    if type(sides) ~= 'table' or #sides == 0 then
      fail(fn, ("grid_wall_list['%s'] is a list of the cell's walled sides, { rooms.E, rooms.W }"):format(k))
    end
    walls[k] = {}
    for _, dir in ipairs(sides) do
      if dir ~= M.N and dir ~= M.S and dir ~= M.E and dir ~= M.W then
        fail(fn, ("grid_wall_list['%s']: a side is north, south, east or west: not %s"):format(k, tostring(dir)))
      end
      walls[k][dir] = true
    end
  end
  -- the way in
  local origin, dir, entry = opts.origin, opts.direction, opts.entry
  if origin == nil then
    if dir ~= nil or entry ~= nil then
      fail(fn, ('direction and entry join the %s to its origin: give origin too'):format(fn))
    end
  else
    if not M.BACK[dir] then
      fail(fn, ('direction is the way from origin into the %s: not %s'):format(fn, tostring(dir)))
    end
    if type(entry) ~= 'table' or math.type(entry.x) ~= 'integer' or math.type(entry.y) ~= 'integer' then
      fail(fn, 'entry is the cell origin leads into, { x = 0, y = 0 }')
    end
    if not has[cell_key(entry.x, entry.y)] then
      fail(fn, ('entry: the %s has no cell %s (%s)'):format(fn, cell_key(entry.x, entry.y), span))
    end
    check_entry(entry, dir)
  end
  local ids = {}
  for _, c in ipairs(cells) do
    local k = cell_key(c.x, c.y)
    local spec = singles[k]
    if spec == nil then
      spec = { id = base:format(c.x, c.y), name = opts.grid_map_name,
        room_blueprint = opts.room_blueprints, adder_detail = addenda[k],
        spawn = spawn_list[k] or opts.spawn }
      for f, v in pairs(opts.fields or {}) do spec[f] = v end
      if handlers[k] ~= nil then spec.on = handlers[k] end
    end
    ids[k] = add_room(fn, g, spec)
  end
  if origin ~= nil then
    local into = ids[cell_key(entry.x, entry.y)]
    if type(origin) == 'string' and g.rooms[origin] then
      add_link(fn, g, origin, dir, into)
    else
      add_link(fn, g, into, M.BACK[dir], origin)
    end
  end
  for _, c in ipairs(cells) do
    local k = cell_key(c.x, c.y)
    for _, way in ipairs({ { M.E, 1, 0 }, { M.N, 0, 1 } }) do
      local to = cell_key(c.x + way[2], c.y + way[3])
      local walled = (walls[k] and walls[k][way[1]]) or (walls[to] and walls[to][M.BACK[way[1]]])
      if has[to] and not walled then add_link(fn, g, ids[k], way[1], ids[to]) end
    end
  end
  return ids
end

-- Adds a grid of `width` by `height` rooms, each joined both ways to its neighbours north,
-- south, east and west (never diagonally), and the entry room to `origin`. Cells count from
-- 0,0 at the lower left: x grows east, y grows north. Returns the ids by cell, '2,3' = id.
--   width, height       the grid's size in rooms, 1 or more each
--   origin              the room the grid joins, as a path's origin: a room of the graph is
--                       joined both ways, one outside it gets only the way back; or nil for
--                       a grid on its own (join it later with rooms.link)
--   direction           the way from origin into the grid
--   entry               the cell origin leads into, { x = 0, y = 0 }. It must be on the edge
--                       facing origin: going north, the bottom row; south, the top row; east,
--                       the left column; west, the right column; a diagonal, either of its
--                       two edges (northeast: the bottom row or the left column). Up and down
--                       reach any cell
--   grid_id_base        the rooms' ids, with two %d for x and y: 'farm_field_%d_%d'
--   grid_map_name       the name every room is shown by
--   grid_room_list      single rooms by cell, { ['2,3'] = { id = 'well', ... } }: M.room's
--                       spec, in place of the grid's own room there. It keeps the grid's
--                       exits, but takes nothing else of the grid's
--   grid_addendum_list  extra details by cell, { ['0,1'] = '...' }, or nil
--   grid_wall_list      walled sides by cell, { ['0,1'] = { rooms.E, rooms.W } }: no exit there,
--                       from either room. A side with no neighbour may be named too
--   room_blueprints     the description fields of build_room_desc
--   spawn               rooms.spawn_group{...} or rooms.lair{...} for every room, or nil
--   grid_spawn_list     a spawn group or lair by cell, in place of `spawn` there
--   grid_handler_list   a room's own hooks by cell: { ['1,1'] = { tick = function(ctx) end } }
--   fields              other sm.define.room fields for every room (light, map, ...)
-- The lists are keyed 'x,y', each a cell of the grid.
M.grid = public(function(g, opts)
  need_graph('grid', g)
  check_area_fields('grid', opts, GRID_FIELDS,
    "grid(g, { width = w, height = h, grid_id_base = 'field_%d_%d', ... })")
  local width, height = opts.width, opts.height
  for _, f in ipairs({ { 'width', width }, { 'height', height } }) do
    if math.type(f[2]) ~= 'integer' or f[2] < 1 then
      fail('grid', ('%s is a whole number of rooms, 1 or more: not %s'):format(f[1], tostring(f[2])))
    end
  end
  -- row by row from the bottom
  local cells, has = {}, {}
  for y = 0, height - 1 do
    for x = 0, width - 1 do
      cells[#cells + 1] = { x = x, y = y }
      has[cell_key(x, y)] = true
    end
  end
  local span = ('x is 0 to %d, y is 0 to %d'):format(width - 1, height - 1)
  return add_area('grid', g, opts, cells, has, span, function(entry, dir)
    local edges = GRID_EDGES[dir]
    if not edges then return end
    local names = {}
    for i, e in ipairs(edges) do
      if on_edge(e, entry.x, entry.y, width, height) then return end
      names[i] = edge_text(e, width, height)
    end
    fail('grid', ('entry %s: going %s into the grid, the entry is on %s'):format(
      cell_key(entry.x, entry.y), dir, table.concat(names, ' or ')))
  end)
end)

-- Which side of the line a-b the point c is on: 1, -1, or 0 on the line.
local function side(a, b, c)
  local n = (b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1])
  return n > 0 and 1 or n < 0 and -1 or 0
end

-- Whether c, on the line a-b, is between a and b.
local function between(a, b, c)
  return c[1] >= math.min(a[1], b[1]) and c[1] <= math.max(a[1], b[1])
    and c[2] >= math.min(a[2], b[2]) and c[2] <= math.max(a[2], b[2])
end

-- Whether the sides a-b and c-d meet.
local function sides_meet(a, b, c, d)
  local s1, s2, s3, s4 = side(a, b, c), side(a, b, d), side(c, d, a), side(c, d, b)
  return (s1 ~= s2 and s3 ~= s4) or (s1 == 0 and between(a, b, c)) or (s2 == 0 and between(a, b, d))
    or (s3 == 0 and between(c, d, a)) or (s4 == 0 and between(c, d, b))
end

-- Whether the cell x,y is inside the polygon or on one of its sides.
local function in_polygon(corners, x, y)
  local p, inside = { x, y }, false
  for i, a in ipairs(corners) do
    local b = corners[i % #corners + 1]
    if side(a, b, p) == 0 and between(a, b, p) then return true end
    if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then
      inside = not inside
    end
  end
  return inside
end

-- The step to the cell a way comes in from.
local STEP_FROM = {
  [M.N] = { 0, -1 }, [M.S] = { 0, 1 }, [M.E] = { -1, 0 }, [M.W] = { 1, 0 },
  [M.NE] = { -1, -1 }, [M.NW] = { 1, -1 }, [M.SE] = { -1, 1 }, [M.SW] = { 1, 1 },
}

-- Adds an area of any shape: the cells of the square grid inside a polygon or on its sides, but
-- its `holes`. In everything else it's a grid (M.grid): the rooms are joined and named by their
-- cells the same way, and it takes the same fields but width and height. Returns the ids by cell.
--   vertices  the corners in order round the edge, either way, 3 or more: { { 2, 0 }, { 5, 1 }, ... },
--             x then y, each a number 0 or more. The sides mustn't cross
--   holes     cells left out, { '3,4', '3,5' }: each inside the polygon. Or nil
--   entry     as a grid's, but the edge facing origin is any cell with no room on that side
-- Every room must be reachable from every other (grid_wall_list aside).
M.polygon = public(function(g, opts)
  need_graph('polygon', g)
  check_area_fields('polygon', opts, POLYGON_FIELDS,
    "polygon(g, { vertices = { { 2, 0 }, { 5, 1 }, { 3, 4 } }, grid_id_base = 'pond_%d_%d', ... })")
  local corners = opts.vertices
  if type(corners) ~= 'table' or #corners < 3 then
    fail('polygon', 'vertices is a list of 3 corners or more, { { 2, 0 }, { 5, 1 }, { 3, 4 } }')
  end
  local x0, y0, x1, y1 = math.huge, math.huge, 0, 0
  for i, c in ipairs(corners) do
    for n = 1, 2 do
      local v = type(c) == 'table' and c[n]
      if not math.type(v) or not (v >= 0 and v < math.huge) then
        fail('polygon', ('vertices[%d] is a corner, { x, y }, each 0 or more'):format(i))
      end
    end
    x0, x1 = math.min(x0, c[1]), math.max(x1, c[1])
    y0, y1 = math.min(y0, c[2]), math.max(y1, c[2])
  end
  local n = #corners
  for i = 1, n do
    local a, b = corners[i], corners[i % n + 1]
    if a[1] == b[1] and a[2] == b[2] then
      fail('polygon', ('vertices: corners %d and %d are the same'):format(i, i % n + 1))
    end
    -- the sides beside it share a corner with it
    for j = i + 2, n do
      if not (i == 1 and j == n) and sides_meet(a, b, corners[j], corners[j % n + 1]) then
        fail('polygon', ('vertices: the side from corner %d crosses the side from corner %d'):format(i, j))
      end
    end
  end
  local span = ('x is %d to %d, y is %d to %d, inside the corners and not a hole'):format(
    math.ceil(x0), math.floor(x1), math.ceil(y0), math.floor(y1))
  local hole = {}
  if opts.holes ~= nil and type(opts.holes) ~= 'table' then
    fail('polygon', "holes is a list of cells, { '3,4' }")
  end
  for i, k in ipairs(opts.holes or {}) do
    local x, y = read_cell(k)
    if not x then fail('polygon', ("holes[%d]: a cell is written 'x,y', as '2,3'"):format(i)) end
    if not in_polygon(corners, x, y) then
      fail('polygon', ('holes[%d]: %s is outside the polygon already'):format(i, cell_key(x, y)))
    end
    hole[cell_key(x, y)] = true
  end
  -- row by row from the bottom
  local cells, has = {}, {}
  for y = math.ceil(y0), math.floor(y1) do
    for x = math.ceil(x0), math.floor(x1) do
      local k = cell_key(x, y)
      if not hole[k] and in_polygon(corners, x, y) then
        cells[#cells + 1] = { x = x, y = y }
        has[k] = true
      end
    end
  end
  if #cells == 0 then fail('polygon', 'there is no cell in it') end
  -- all in one piece
  local seen, queue, head = { [cell_key(cells[1].x, cells[1].y)] = true }, { cells[1] }, 1
  while queue[head] do
    local c = queue[head]
    head = head + 1
    for _, d in ipairs({ M.N, M.S, M.E, M.W }) do
      local x, y = c.x + STEP_FROM[d][1], c.y + STEP_FROM[d][2]
      local k = cell_key(x, y)
      if has[k] and not seen[k] then
        seen[k] = true
        queue[#queue + 1] = { x = x, y = y }
      end
    end
  end
  for _, c in ipairs(cells) do
    if not seen[cell_key(c.x, c.y)] then
      fail('polygon', ('cell %s is cut off from cell %s'):format(cell_key(c.x, c.y),
        cell_key(cells[1].x, cells[1].y)))
    end
  end
  return add_area('polygon', g, opts, cells, has, span, function(entry, dir)
    local step = STEP_FROM[dir]
    if not step then return end
    local before = cell_key(entry.x + step[1], entry.y + step[2])
    if has[before] then
      fail('polygon', ('entry %s: going %s into the polygon, the entry has no room %s of it, and %s is one')
        :format(cell_key(entry.x, entry.y), dir, M.BACK[dir], before))
    end
  end)
end)

-- Defines every room of the graph with sm.define.room, in the order they were added; a room
-- from M.existing is changed instead, and exits to it name it by its map and number. An
-- arena-spawn lair's spawn list is registered (commons.spawns.room) once its room is made.
--   pack  the calling pack's name (required): the server names a record by the pack of the
--         file calling sm.define, here commons, so each name is written in full
--         (`old_trade_road:trade_road_1`) to make the rooms the calling pack's own
--   map   the map of every room that doesn't give its own
M.define = public(function(g, opts)
  need_graph('define', g)
  -- the links that waited for a room added after them
  finish_links(g)
  local pack = opts and opts.pack
  if type(pack) ~= 'string' or pack == '' then
    fail('define', "pack is the calling pack's name, so the rooms are its own")
  end
  -- where an exit to `to` leads: a stock room by number, any other by its full name
  local function target(to)
    local node = type(to) == 'string' and g.rooms[to]
    if node and node.existing then return { map = node.existing.map, room = node.existing.room } end
    return qualify(pack, to)
  end
  for _, id in ipairs(g.order) do
    local r = g.rooms[id]
    local def = {}
    for k, v in pairs(r.fields) do def[k] = v end
    def.exits = {}
    for dir, to in pairs(r.exits) do
      local kind = r.exit_kinds[dir]
      if kind == nil then
        def.exits[dir] = target(to)
      else
        local e = { to = target(to), type = kind.type }
        for k, v in pairs(kind.settings or {}) do e[k] = v end
        if type(e.key) == 'string' then e.key = sm.id.item(qualify(pack, e.key)) end
        if kind.exit_kind == 'command' then
          local base = qualify(pack, ('%s_%s'):format(id, dir))
          sm.define.message { id = base .. '_words', texts = kind.words }
          sm.define.message { id = base .. '_way', texts = kind.lines }
          e.words, e.message = sm.id.message(base .. '_words'), sm.id.message(base .. '_way')
        end
        def.exits[dir] = e
      end
    end
    add_spawn(def, r.spawn)
    local map, number
    if r.existing then
      def.change = { map = r.existing.map, room = r.existing.room }
      map, number = r.existing.map, r.existing.room
    else
      def.id = qualify(pack, id)
      def.map = def.map or opts.map
      if def.map == nil then fail('define', ('room %s has no map: give define a map'):format(id)) end
      if r.room_blueprint and def.desc == nil then
        local bp = M.room_blueprint_factory(r.room_blueprint)
        -- the exits sentence names the listed exits only: a command exit is found by its words
        local listed = {}
        for _, dir in ipairs(r.exit_order) do
          local kind = r.exit_kinds[dir]
          if not (kind and kind.unlisted) then listed[#listed + 1] = dir end
        end
        bp.directions_out = listed
        bp.adder_detail = r.adder_detail
        def.desc = M.build_room_desc(bp)
      end
    end
    sm.define.room(def)
    if number == nil and ((r.spawn and (r.spawn.arena or r.spawn.den or r.spawn.budget)) or r.commands) then
      map, number = def.map, sm.id.room(def.id, def.map)
    end
    if r.commands then
      register_commands(map, number, r.commands, function(name)
        local node = g.rooms[name]
        if node == nil then
          fail('define', ('room %s: a command leads to %s, which is not in the graph'):format(id, name))
        end
        if node.existing then return node.existing end
        local m = node.fields.map or opts.map
        return { map = m, room = sm.id.room(qualify(pack, name), m) }
      end)
    end
    if r.spawn and r.spawn.arena then
      local a = r.spawn.arena
      spawns.room { map = map, room = number, monsters = a.monsters, max = a.max,
        per_player = true, min = a.min, per_round = a.per_round, chance = a.chance,
        delay = a.delay, always = a.always }
    end
    if r.spawn and r.spawn.budget then
      local own = {}
      for k, v in pairs(r.spawn.budget) do own[k] = v end
      own.map, own.room = map, number
      lairs.lair(own)
    end
    if r.spawn and r.spawn.den then
      local d = r.spawn.den
      spawns.den { map = map, room = number, monsters = d.monsters, count = d.count, always = d.always, few = d.few,
        delay = d.delay, chance = d.chance, when = d.when }
    end
  end
end)

return M
