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
--     path_addendum_list = { [2] = 'Flies swarm ...' }, room_blueprints = { ... } })
--   rooms.path(g, { path = { rooms.N, rooms.N }, origin = 'trade_road_2',   -- a branch
--     path_id_base = 'farm_track_%d', ... })
--   rooms.path(g, { path = { rooms.N, rooms.W, rooms.SW }, origin = 'trade_road_1',
--     to = 'trade_road_3', path_id_base = 'lane_%d', ... })      -- a loop: two rooms
--   rooms.link(g, 'farm_track_2', rooms.W, 'trade_road_3')                  -- a link
--   rooms.room(g, { id = 'orc_hole_1', name = 'A Sinkhole', desc = '...', maxlevel = 0 })
--   rooms.define(g, { pack = 'old_trade_road', map = M.MAP })
--
--   rooms.spawn_group{ group = 'Wanderer', minlevel = 1, maxlevel = 4 }   -- stock spawning
--   rooms.lair{ group = 'Group3', minlevel = 2, maxlevel = 5, maxmonsters = 3 }  -- a stock lair
--   -- either one as `spawn` on a room, on rooms.existing, or on a path (and by step, in its
--   -- path_spawn_list)
--
--   rooms.build_room_desc(opts)          -- one room's description, with its exits sentence
--   rooms.room_blueprint_factory(base)   -- a fresh opts table for build_room_desc
--
-- README.md beside this file has each function's fields.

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

-- `name` in `pack`'s namespace; a name that already has one is left as it is.
local function qualify(pack, name)
  if type(name) ~= 'string' or name:find(':', 1, true) then return name end
  return pack .. ':' .. name
end

-- An error at the caller of the public function `fn` (`level` 4 from a helper it calls).
local function bad(fn, what, level)
  error(('commons.rooms.%s: %s'):format(fn, what), level or 3)
end

-- A room's description: `room_desc`, then `adder_detail` when given, then a sentence naming
-- the exits in `directions_out`, in that order.
function M.build_room_desc(opts)
  local adder_detail = opts.adder_detail and (' ' .. opts.adder_detail) or ''
  local dirs = opts.directions_out
  -- no obvious exits: no exits sentence
  if #dirs == 0 then return opts.room_desc .. adder_detail end

  local verb = opts.verb_list[1]
  local exits
  if #dirs == 1 then
    exits = dirs[1]
  else
    -- three or more exits: the crossroads verb
    if #dirs > 2 then verb = opts.verb_list[2] end
    exits = dirs[1]
    -- the middle exits, then the last with its 'and'
    for i = 2, #dirs - 1 do
      exits = exits .. opts.room_exit_addt:format(dirs[i])
    end
    exits = exits .. opts.room_exit_addt_final:format(dirs[#dirs])
  end
  return opts.room_desc .. adder_detail .. opts.room_exit_desc:format(verb, exits)
end

-- A fresh opts table for build_room_desc with base's description fields. Set
-- `directions_out` (and `adder_detail`, which may stay nil) for each room.
function M.room_blueprint_factory(base)
  return {
    directions_out = nil,
    room_desc = base.room_desc,
    verb_list = base.verb_list,
    room_exit_desc = base.room_exit_desc,
    room_exit_addt = base.room_exit_addt,
    room_exit_addt_final = base.room_exit_addt_final,
    adder_detail = nil,
  }
end

-- The fields of a spawn group, checked, for rooms.spawn_group and rooms.lair (`fn`).
local function spawn_fields(fn, opts)
  if type(opts) ~= 'table' then bad(fn, ('%s{ group = ..., minlevel = ..., maxlevel = ... }'):format(fn)) end
  for k in pairs(opts) do
    if k ~= 'group' and k ~= 'minlevel' and k ~= 'maxlevel' and k ~= 'maxmonsters'
      and k ~= 'regendelay' and k ~= 'genmonster' then
      bad(fn, ('%s is not a field of a spawn group'):format(tostring(k)), 4)
    end
  end
  local group = opts.group
  if type(group) == 'string' then group = M.GROUPS[group] end
  if math.type(group) ~= 'integer' or group < 0 or group > 38 then
    bad(fn, ("group is a monster type, by name ('Wanderer', 'Group3') or number: not %s")
      :format(tostring(opts.group)), 4)
  end
  local function int(name, lo, hi, need)
    local v = opts[name]
    if v == nil and not need then return nil end
    if math.type(v) ~= 'integer' or v < lo or (hi and v > hi) then
      bad(fn, ('%s is a whole number from %d%s: not %s'):format(name, lo,
        hi and (' to ' .. hi) or '', tostring(v)), 5)
    end
    return v
  end
  if (opts.minlevel == nil) ~= (opts.maxlevel == nil) then
    bad(fn, 'give minlevel and maxlevel together, or neither', 4)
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
    bad(fn, ('minlevel %d is above maxlevel %d'):format(f.minlevel, f.maxlevel), 4)
  end
  return f
end

-- The room fields the stock spawner reads: monsters of type `group` (a name in M.GROUPS, or
-- its number) whose genindex is from `minlevel` to `maxlevel` (both or neither), or the
-- room's `genmonster`, up to `maxmonsters`, `regendelay` minutes after a kill. For a room's
-- `spawn`. With only `group`, it's the type whose monsters may wander in.
function M.spawn_group(opts)
  local f = spawn_fields('spawn_group', opts)
  f.spawn = 'group'
  return f
end

-- A stock lair: rooms.spawn_group's fields, `maxmonsters` required (the lair's size), and the
-- room type Lair. It fills up to maxmonsters when a player walks in and no other player is
-- there. For a room's `spawn`.
function M.lair(opts)
  local f = spawn_fields('lair', opts)
  f.room_type = 'Lair'
  f.spawn = 'lair'
  return f
end

-- Checks `spawn`, a room's spawn group or lair, for `fn`; `fields` are the room's others.
local function check_spawn(fn, key, spawn, fields)
  if spawn == nil then return end
  if type(spawn) ~= 'table' or (spawn.spawn ~= 'group' and spawn.spawn ~= 'lair') then
    bad(fn, ('room %s: spawn is rooms.spawn_group{...} or rooms.lair{...}'):format(key), 4)
  end
  for k in pairs(fields or {}) do
    if SPAWN_FIELDS[k] then
      bad(fn, ('room %s: give spawn or %s, not both'):format(key, k), 4)
    end
  end
end

-- Adds a spawn group's fields to `def`, a room's sm.define.room fields.
local function add_spawn(def, spawn)
  if spawn == nil then return end
  for k, v in pairs(spawn) do
    if k ~= 'spawn' then def[k] = v end
  end
end

-- An empty graph: its rooms by id, and the order they were added in.
function M.graph()
  return { rooms = {}, order = {} }
end

local function is_graph(g)
  return type(g) == 'table' and type(g.rooms) == 'table' and type(g.order) == 'table'
end

-- Sets room `from`'s exit `dir` to `to`. The same exit twice is fine; a different room
-- through an exit already used is an error.
local function set_exit(g, from, dir, to, fn)
  local r = g.rooms[from]
  local had = r.exits[dir]
  if had ~= nil then
    local same = had == to or (type(had) == 'table' and type(to) == 'table'
      and had.map == to.map and had.room == to.room)
    if not same then bad(fn, ('room %s already has an exit %s'):format(from, dir), 4) end
    return
  end
  r.exits[dir] = to
  r.exit_order[#r.exit_order + 1] = dir
end

-- Adds a room of the world (a stock room) to the graph, under the name `key`, so paths can
-- start or end at it and links reach it both ways. `ref` is the room, { map = m, room = r }.
-- define doesn't make it: it changes it with sm.define.room{ change = ref, ... }, adding the
-- exits the graph gives it (its own exits in other directions stay) and `fields`, other
-- sm.define.room fields to change (`name`, `desc`, ...), when given; `spawn` in them is a
-- rooms.spawn_group or rooms.lair to give it. Returns key.
function M.existing(g, key, ref, fields)
  if not is_graph(g) then bad('existing', 'the first argument is a graph from rooms.graph()') end
  if type(key) ~= 'string' or key == '' then
    bad('existing', "existing(g, key, { map = m, room = r }): key is the room's name in the graph")
  end
  if g.rooms[key] then bad('existing', ('there is already a room %s'):format(key)) end
  if type(ref) ~= 'table' or math.type(ref.map) ~= 'integer' or math.type(ref.room) ~= 'integer' then
    bad('existing', ('room %s: the room is { map = m, room = r }, by number'):format(key))
  end
  if fields ~= nil and type(fields) ~= 'table' then
    bad('existing', 'fields is a table of sm.define.room fields')
  end
  local copy = {}
  for k, v in pairs(fields or {}) do
    if k == 'id' or k == 'change' or k == 'exits' or k == 'map' then
      bad('existing', ('room %s: fields can\'t give `%s`'):format(key, k))
    end
    if k ~= 'spawn' then copy[k] = v end
  end
  local spawn = fields and fields.spawn
  check_spawn('existing', key, spawn, copy)
  g.rooms[key] = { id = key, existing = ref, fields = copy, exits = {}, exit_order = {},
    spawn = spawn }
  g.order[#g.order + 1] = key
  return key
end

-- Adds a room to the graph. `spec` holds sm.define.room's fields (`name`, `desc`, `map`,
-- `mongroup`, ...), passed on as they are, and:
--   id              its name (required), unique in the graph
--   exits           exits of its own, { west = 'other_room' } or { east = { map, room } },
--                   one way: link both ways with M.link
--   room_blueprint  description fields for build_room_desc, in place of `desc`: the
--                   description is written at define time, naming the room's exits then
--   adder_detail    a sentence for the blueprint's description, after its base
--   spawn           rooms.spawn_group{...} or rooms.lair{...}, in place of the spawn fields
-- Returns the id.
function M.room(g, spec)
  if not is_graph(g) then bad('room', 'the first argument is a graph from rooms.graph()') end
  if type(spec) ~= 'table' or type(spec.id) ~= 'string' or spec.id == '' then
    bad('room', 'a room needs an `id`')
  end
  local id = spec.id
  if g.rooms[id] then bad('room', ('there is already a room %s'):format(id)) end
  local fields = {}
  for k, v in pairs(spec) do
    if not SPEC_FIELDS[k] then fields[k] = v end
  end
  check_spawn('room', id, spec.spawn, fields)
  g.rooms[id] = {
    id = id, fields = fields, exits = {}, exit_order = {},
    room_blueprint = spec.room_blueprint, adder_detail = spec.adder_detail, spawn = spec.spawn,
  }
  g.order[#g.order + 1] = id
  if spec.exits ~= nil then
    if type(spec.exits) ~= 'table' then bad('room', 'exits is a table of direction = room') end
    for _, dir in ipairs(DIRS) do
      if spec.exits[dir] ~= nil then set_exit(g, id, dir, spec.exits[dir], 'room') end
    end
  end
  return id
end

-- An exit from room `from` (in the graph) through `dir` to `to`, and the way back from `to`
-- through the opposite direction when `to` is a room of the graph. `to` may also be a room
-- outside it, by name or `{ map = m, room = r }`: that room's own exit back is given in its
-- own definition. `opts.one_way = true` leaves out the way back.
function M.link(g, from, dir, to, opts)
  if not is_graph(g) then bad('link', 'the first argument is a graph from rooms.graph()') end
  if not g.rooms[from] then bad('link', ('no room %s in the graph'):format(tostring(from))) end
  if not M.BACK[dir] then bad('link', ('%s is not a direction'):format(tostring(dir))) end
  if to == nil then bad('link', 'link(g, from, direction, to)') end
  set_exit(g, from, dir, to, 'link')
  local inside = type(to) == 'string' and g.rooms[to] ~= nil
  if inside and not (opts and opts.one_way) then
    set_exit(g, to, M.BACK[dir], from, 'link')
  end
end

-- Adds one room for each step of `opts.path`, each linked both ways to the one before (the
-- first to `opts.origin`) and the one after. With `opts.to`, the last step leads into that
-- room instead of a new one. Returns the new rooms' ids, in order.
--   path                the direction each room is reached in from the one before
--   origin              where the path starts: a room of the graph (a branch off it, linked
--                       both ways), or one outside it, by name or { map, room } (only the
--                       first room's way back is made)
--   to                  where the path ends, or nil: the last direction is the step into it,
--                       so the path adds one room fewer. A room of the graph is joined both
--                       ways (a loop, or two paths meeting); one outside it gets only the
--                       exit to it
--   path_id_base        the rooms' ids, with one %d for the step: 'trade_road_%d'
--   path_map_name       the name every room is shown by
--   path_addendum_list  extra details by step, { [2] = '...' }, or nil
--   room_blueprints     the description fields of build_room_desc
--   spawn               rooms.spawn_group{...} or rooms.lair{...} for every room, or nil
--   path_spawn_list     a spawn group or lair by step, in place of `spawn` there:
--                       { [17] = rooms.lair{...} }
--   fields              other sm.define.room fields for every room (light, map, ...)
function M.path(g, opts)
  if not is_graph(g) then bad('path', 'the first argument is a graph from rooms.graph()') end
  if type(opts) ~= 'table' or type(opts.path) ~= 'table' or #opts.path == 0 then
    bad('path', 'path is a list of directions')
  end
  if type(opts.path_id_base) ~= 'string' or not opts.path_id_base:find('%d', 1, true) then
    bad('path', "path_id_base is the rooms' ids with a %d for the step: 'trade_road_%d'")
  end
  for i, dir in ipairs(opts.path) do
    if not M.BACK[dir] then bad('path', ('path[%d]: %s is not a direction'):format(i, tostring(dir))) end
  end
  local steps = #opts.path
  if opts.to ~= nil then
    steps = steps - 1
    if steps == 0 and not (type(opts.origin) == 'string' and g.rooms[opts.origin]) then
      bad('path', 'a one-step path with `to` joins origin to it: origin must be in the graph')
    end
  end
  local addenda = opts.path_addendum_list or {}
  local spawns = opts.path_spawn_list or {}
  if type(spawns) ~= 'table' then bad('path', 'path_spawn_list is a table of spawn groups by step') end
  for step, spawn in pairs(spawns) do
    if math.type(step) ~= 'integer' or step < 1 or step > steps then
      bad('path', ('path_spawn_list[%s]: the path has no room %s'):format(tostring(step), tostring(step)))
    end
    check_spawn('path', opts.path_id_base:format(step), spawn, opts.fields)
  end
  if opts.spawn ~= nil then check_spawn('path', opts.path_id_base:format(1), opts.spawn, opts.fields) end
  local ids = {}
  for i = 1, steps do
    local dir = opts.path[i]
    local spec = { id = opts.path_id_base:format(i), name = opts.path_map_name,
      room_blueprint = opts.room_blueprints, adder_detail = addenda[i],
      spawn = spawns[i] or opts.spawn }
    for k, v in pairs(opts.fields or {}) do spec[k] = v end
    local id = M.room(g, spec)
    if i == 1 then
      if opts.origin ~= nil then
        if type(opts.origin) == 'string' and g.rooms[opts.origin] then
          M.link(g, opts.origin, dir, id)
        else
          M.link(g, id, M.BACK[dir], opts.origin)
        end
      end
    else
      M.link(g, ids[i - 1], dir, id)
    end
    ids[i] = id
  end
  if opts.to ~= nil then
    local last = ids[steps] or opts.origin
    M.link(g, last, opts.path[#opts.path], opts.to)
  end
  return ids
end

-- Defines every room of the graph with sm.define.room, in the order they were added; a room
-- from M.existing is changed instead, and exits to it name it by its map and number.
--   pack  the calling pack's name (required): the server names a record by the pack of the
--         file calling sm.define, here commons, so each name is written in full
--         (`old_trade_road:trade_road_1`) to make the rooms the calling pack's own
--   map   the map of every room that doesn't give its own
function M.define(g, opts)
  if not is_graph(g) then bad('define', 'the first argument is a graph from rooms.graph()') end
  local pack = opts and opts.pack
  if type(pack) ~= 'string' or pack == '' then
    bad('define', "pack is the calling pack's name, so the rooms are its own")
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
    for dir, to in pairs(r.exits) do def.exits[dir] = target(to) end
    add_spawn(def, r.spawn)
    if r.existing then
      def.change = { map = r.existing.map, room = r.existing.room }
    else
      def.id = qualify(pack, id)
      def.map = def.map or opts.map
      if def.map == nil then bad('define', ('room %s has no map: give define a map'):format(id)) end
      if r.room_blueprint and def.desc == nil then
        local bp = M.room_blueprint_factory(r.room_blueprint)
        bp.directions_out = r.exit_order
        bp.adder_detail = r.adder_detail
        def.desc = M.build_room_desc(bp)
      end
    end
    sm.define.room(def)
  end
end

return M
