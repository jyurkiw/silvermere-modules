-- mock_sm: a stand-in for the server's `sm`, so a pack's file runs in a plain Lua and prints
-- what it would define. Not a pack (no pack.toml): the server never loads it.
--
-- At the top of a pack's file:
--
--   local sm = sm or require('tools.mock_sm.mock_sm')
--
-- On the server `sm` already exists, so `require` never runs (the server has no `require`:
-- a line without the `sm or` stops the pack at load). In a plain Lua `sm` is nil, and the
-- mock is loaded, once for the whole run. Lua finds it through `./?.lua`, so run from the
-- repository's root:
--
--   lua54 zones/old_trade_road/old_trade_road.lua
--
-- Mocked: sm.id.map, .room, .monster, .message and .text, each giving a number and printing
-- it the first time; sm.define.room, .monster, .message and .text, each printing what it was
-- given. sm.room.on keeps the hook; sm.room.spawn, .players and .monsters work on a mock
-- room; sm.mock.tick plays combat rounds through the tick hooks (tools/mock_sm/run.lua).
-- sm.require('packs.<pack>.<file>') runs the pack's file from the repository, so a pack can
-- load commons under the mock. sm.store keeps a pack's store rows in memory (keys from the
-- pack's pack.toml), and sm.tier answers 'action'. Any other sm call prints its name and arguments, marked
-- "(no mock)", and gives back a placeholder string, so a file runs to the end.

local M = {}

-- Keys a definition shows first, in this order; the rest follow by name.
local FIRST = { 'id', 'change', 'map', 'room', 'name' }
local RANK = {}
for i, k in ipairs(FIRST) do RANK[k] = i end

local function quote(s)
  if s:find('\n') then return '[[' .. s .. ']]' end
  if s:find("'") and not s:find('"') then return '"' .. s .. '"' end
  return ("'%s'"):format((s:gsub('\\', '\\\\'):gsub("'", "\\'")))
end

local function key_text(k)
  if type(k) == 'string' and k:match('^[%a_][%w_]*$') then return k end
  if type(k) == 'string' then return '[' .. quote(k) .. ']' end
  return '[' .. tostring(k) .. ']'
end

-- A table's keys: the array part in order, then FIRST, then the rest by name.
local function keys(t)
  local n = #t
  local out = {}
  for k in pairs(t) do
    if not (type(k) == 'number' and k >= 1 and k <= n and k % 1 == 0) then
      out[#out + 1] = k
    end
  end
  table.sort(out, function(a, b)
    local ra, rb = RANK[a] or #FIRST + 1, RANK[b] or #FIRST + 1
    if ra ~= rb then return ra < rb end
    if type(a) ~= type(b) then return type(a) < type(b) end
    return a < b
  end)
  return n, out
end

local show

-- A table on one line, or nil when it holds a table or is too long.
local function inline(t)
  local n, ks = keys(t)
  local parts = {}
  for i = 1, n do
    if type(t[i]) == 'table' then return nil end
    parts[#parts + 1] = show(t[i])
  end
  for _, k in ipairs(ks) do
    if type(t[k]) == 'table' then return nil end
    parts[#parts + 1] = key_text(k) .. ' = ' .. show(t[k])
  end
  if #parts == 0 then return '{}' end
  local s = '{ ' .. table.concat(parts, ', ') .. ' }'
  if #s > 72 or s:find('\n') then return nil end
  return s
end

-- A value as Lua-looking text; a table spreads over lines when it's long.
function show(v, indent)
  indent = indent or ''
  if type(v) == 'string' then return quote(v) end
  if type(v) ~= 'table' then return tostring(v) end
  local one = inline(v)
  if one then return one end
  local inner = indent .. '  '
  local n, ks = keys(v)
  local lines = { '{' }
  for i = 1, n do
    lines[#lines + 1] = inner .. show(v[i], inner) .. ','
  end
  for _, k in ipairs(ks) do
    lines[#lines + 1] = inner .. key_text(k) .. ' = ' .. show(v[k], inner) .. ','
  end
  lines[#lines + 1] = indent .. '}'
  return table.concat(lines, '\n')
end
M.show = show

local function args_text(...)
  local parts = {}
  for i = 1, select('#', ...) do parts[i] = show((select(i, ...))) end
  return table.concat(parts, ', ')
end

-- sm.id.<kind>(name): a number, the same for the same name, counted from where a new server
-- starts that kind. Printed the first time a name gets its number.
local function numberer(kind, first)
  local given, next_n = {}, first
  -- quiet: the mock's own lookups, which print nothing
  return function(name, quiet)
    if given[name] == nil then
      given[name] = next_n
      next_n = next_n + 1
      if not quiet then print(('sm.id.%s(%s) -> %d'):format(kind, show(name), given[name])) end
    end
    return given[name]
  end
end

-- sm.id.room(name, map): a room number on `map`, from 1 on each map.
local rooms_on = {}
local function id_room(name, map, quiet)
  local key = tostring(map)
  rooms_on[key] = rooms_on[key] or numberer('room', 1)
  return rooms_on[key](name, quiet)
end

local function definer(what, after)
  return function(t)
    print(what .. ' ' .. show(t))
    print('')
    if after then after(t) end
  end
end

-- The mock rooms, by 'map/room': their fields from sm.define.room, the players and monsters
-- in them, and their own hooks (`on`).
local rooms = {}
local function mock_room(map, room)
  local key = ('%s/%s'):format(tostring(map), tostring(room))
  rooms[key] = rooms[key] or { map = map, room = room, fields = {}, players = {}, monsters = {} }
  return rooms[key]
end

-- A defined room's fields kept, so spawns see its maxmonsters and ticks its own hooks.
local function keep_room(t)
  local map, room
  if type(t.change) == 'table' then
    map, room = t.change.map, t.change.room
  elseif t.id ~= nil and t.map ~= nil then
    map, room = t.map, id_room(t.id, t.map, true)
  end
  if map == nil then return end
  local r = mock_room(map, room)
  r.name = t.id or r.name
  for k, v in pairs(t) do r.fields[k] = v end
end

-- sm.room.on(event, filter, fn): kept for sm.mock.tick.
local hooks = {}
local function room_on(event, filter, fn)
  print(('sm.room.on(%s, %s, %s)'):format(show(event), show(filter), tostring(fn)))
  print('')
  hooks[#hooks + 1] = { event = event, filter = filter, fn = fn }
end

local function room_players(map, room) return mock_room(map, room).players end
local function room_monsters(map, room) return mock_room(map, room).monsters end

-- sm.room.spawn(map, room, opts): a mock monster in the mock room, or nil when the room's
-- maxmonsters is full.
local spawned = 0
local function room_spawn(map, room, opts)
  local r = mock_room(map, room)
  local call = ('sm.room.spawn(%s, %s, %s)'):format(show(map), show(room), show(opts))
  local cap = r.fields.maxmonsters
  if cap and #r.monsters >= cap then
    print(call .. ' -> nil (the room holds its maxmonsters, ' .. cap .. ')')
    return nil
  end
  spawned = spawned + 1
  -- `number` is its kind's number, as a real monster handle's is (nil for a group's spawn)
  local m = { id = spawned, kind = opts and (opts.monster or opts.group),
    number = opts and opts.monster, map = map, room = room }
  r.monsters[#r.monsters + 1] = m
  print(('%s -> monster %d (the room holds %d)'):format(call, spawned, #r.monsters))
  return m
end

-- Whether a room hook's filter takes the room.
local function takes(filter, r)
  if type(filter) ~= 'table' then return false end
  if filter.map ~= nil and filter.map ~= r.map then return false end
  if filter.maps ~= nil then
    local ok = false
    for _, m in ipairs(filter.maps) do ok = ok or m == r.map end
    if not ok then return false end
  end
  if filter.rooms ~= nil then
    local ok = false
    for _, n in ipairs(filter.rooms) do ok = ok or n == r.room end
    if not ok then return false end
  end
  if filter.who == 'player' and #r.players == 0 then return false end
  return true
end

-- sm.mock.tick{ players = n, rounds = n, map = m, room = r }: plays combat rounds in every
-- room a tick hook takes (or the one room given), with n mock players in it, running the
-- room hooks' and the room's own tick handlers, which print what they spawn.
function M.tick(opts)
  opts = opts or {}
  local players, rounds = opts.players or 1, opts.rounds or 3
  -- the rooms to play: those a tick hook names, and those with their own
  local list, seen = {}, {}
  local function add(map, room)
    local key = ('%s/%s'):format(tostring(map), tostring(room))
    if seen[key] then return end
    if opts.map and (opts.map ~= map or opts.room ~= room) then return end
    seen[key] = true
    list[#list + 1] = mock_room(map, room)
  end
  for _, h in ipairs(hooks) do
    if h.event == 'tick' and type(h.filter) == 'table' and h.filter.rooms then
      for _, n in ipairs(h.filter.rooms) do add(h.filter.map, n) end
    end
  end
  for _, r in pairs(rooms) do
    if type(r.fields.on) == 'table' and r.fields.on.tick then add(r.map, r.room) end
  end
  if opts.map then add(opts.map, opts.room) end
  if #list == 0 then print('sm.mock.tick: no room has a tick hook') return end
  for _, r in ipairs(list) do
    r.players = {}
    for i = 1, players do r.players[i] = { name = 'player ' .. i } end
    print(('-- room %s/%s%s, %d player(s), %d round(s)'):format(tostring(r.map), tostring(r.room),
      r.name and (' (' .. tostring(r.name) .. ')') or '', players, rounds))
    for round = 1, rounds do
      print(('-- round %d: %d monster(s) in the room'):format(round, #r.monsters))
      local ctx = { room = { map = r.map, room = r.room } }
      for _, h in ipairs(hooks) do
        if h.event == 'tick' and takes(h.filter, r) then h.fn(ctx) end
      end
      if type(r.fields.on) == 'table' and r.fields.on.tick then r.fields.on.tick(ctx) end
    end
    print(('-- after %d round(s): %d monster(s)'):format(rounds, #r.monsters))
    print('')
  end
end

-- Any other call: prints it and gives back a placeholder.
local function unmocked(path)
  return setmetatable({}, {
    __index = function(_, k) return unmocked(path .. '.' .. k) end,
    __call = function(_, ...)
      local call = ('%s(%s)'):format(path, args_text(...))
      print(call .. ' (no mock)')
      return '<' .. call .. '>'
    end,
  })
end

-- sm.store(name): a pack's store, in memory. Its key columns come from the pack's pack.toml
-- ([data.stores], read when sm.require loads the pack) or from sm.mock.stores.<name> =
-- { key = { 'a', 'b' }, character = true }. Rows are copies, as on the server; put and delete
-- print. Nothing checks the columns: the server's tests do.
M.stores = {}     -- a store's spec, by name
local store_rows = {}  -- a store's rows: store_rows[name][who][key text] = row

local function copy(v)
  if type(v) ~= 'table' then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = copy(x) end
  return out
end

-- The [data.stores] entries of a pack.toml's text, as specs.
local function read_stores(text)
  local section = text:match('%[data%.stores%]\n(.-)\n%[') or text:match('%[data%.stores%]\n(.*)$')
  if not section then return end
  for line in section:gmatch('[^\n]+') do
    local name, body = line:match('^%s*([%w_]+)%s*=%s*(%b{})')
    if name then
      local key = {}
      local list = body:match('key%s*=%s*(%b[])')
      if list then
        for k in list:gmatch('"([^"]+)"') do key[#key + 1] = k end
      else
        key[1] = body:match('key%s*=%s*"([^"]+)"')
      end
      M.stores[name] = M.stores[name] or { key = key, character = body:find('character%s*=') ~= nil }
    end
  end
end

local function store_handle(name)
  local function spec()
    local s = M.stores[name]
    if not s or not s.key or #s.key == 0 then
      error(("sm.store('%s'): the mock doesn't know its key; it reads [data.stores] from a pack "
        .. "sm.require loads, or set sm.mock.stores.%s = { key = { ... } }"):format(name, name), 3)
    end
    return s
  end
  local function who_and_rest(s, ...)
    if not s.character then return 'world', { ... } end
    local p = ...
    if type(p) ~= 'table' then
      error(("sm.store('%s'): it's kept by character, so a player comes first"):format(name), 3)
    end
    return tostring(p.id or p.name), { select(2, ...) }
  end
  local function key_text(values)
    local parts = {}
    for i, v in ipairs(values) do parts[i] = tostring(v) end
    return table.concat(parts, '\0')
  end
  local function rows_of(who)
    store_rows[name] = store_rows[name] or {}
    store_rows[name][who] = store_rows[name][who] or {}
    return store_rows[name][who]
  end
  local h = {}
  function h:get(...)
    local s = spec()
    local who, key = who_and_rest(s, ...)
    return copy(rows_of(who)[key_text(key)])
  end
  function h:put(...)
    local s = spec()
    local who, rest = who_and_rest(s, ...)
    local row = rest[1]
    local key = {}
    for i, col in ipairs(s.key) do
      if row[col] == nil then
        error(("sm.store('%s'):put: key column %s has no value"):format(name, col), 2)
      end
      key[i] = row[col]
    end
    rows_of(who)[key_text(key)] = copy(row)
    print(('sm.store(%s):put %s'):format(quote(name), show(row)))
  end
  function h:delete(...)
    local s = spec()
    local who, key = who_and_rest(s, ...)
    local t = rows_of(who)
    local k = key_text(key)
    local had = t[k] ~= nil
    t[k] = nil
    print(('sm.store(%s):delete(%s) -> %s'):format(quote(name), args_text(table.unpack(key)), tostring(had)))
    return had
  end
  -- the rows at the server's start: a mock starts with an empty table
  function h:at_start() return {} end
  function h:rows(...)
    local s = spec()
    local who = who_and_rest(s, ...)
    local list = {}
    for _, row in pairs(rows_of(who)) do list[#list + 1] = row end
    local function k(row)
      local out = {}
      for i, col in ipairs(s.key) do out[i] = row[col] end
      return out
    end
    table.sort(list, function(a, b) return key_text(k(a)) < key_text(k(b)) end)
    local i = 0
    return function()
      i = i + 1
      local row = list[i]
      if row == nil then return nil end
      local key = k(row)
      return (#key == 1 and key[1] or key), copy(row)
    end
  end
  return h
end

-- sm.require('packs.<pack>.<file>'): the pack's file, found under the repository's category
-- folders by its pack.toml, run once and its answer kept, as the server's sm.require does.
local CATEGORIES = { 'systems', 'tools', 'zones', 'classes', 'items', 'monsters', 'quests',
  'races', 'abilities', 'abilities/spells' }
M.pack_paths = {}  -- a pack's folder, by name, where the search above doesn't find it

local function pack_dir(name)
  if M.pack_paths[name] then return M.pack_paths[name] end
  for _, category in ipairs(CATEGORIES) do
    local dir = category .. '/' .. name
    local f = io.open(dir .. '/pack.toml')
    if f then
      f:close()
      M.pack_paths[name] = dir
      return dir
    end
  end
end

local required = {}
local function sm_require(name)
  local pack, file = tostring(name):match('^packs%.([%w_]+)%.(.+)$')
  if not pack then
    error(("sm.require(%s): the mock only knows 'packs.<pack>.<file>'"):format(show(name)), 2)
  end
  local dir = pack_dir(pack)
  if not dir then
    error(("sm.require(%s): no pack %s under %s; set sm.mock.pack_paths.%s"):format(
      show(name), pack, table.concat(CATEGORIES, ', '), pack), 2)
  end
  local path = dir .. '/' .. file:gsub('%.', '/') .. '.lua'
  if required[path] == nil then
    local toml = io.open(dir .. '/pack.toml')
    if toml then
      read_stores(toml:read('a'))
      toml:close()
    end
    local value = dofile(path)
    if value == nil then value = true end
    required[path] = value
  end
  return required[path]
end

local function area(path, fields)
  return setmetatable(fields, {
    __index = function(_, k) return unmocked(path .. '.' .. k) end,
  })
end

local mock = area('sm', {
  require = sm_require,
  store = store_handle,
  tier = function() return 'action' end,
  settings = function() return {} end,
  id = area('sm.id', {
    map = numberer('map', 18),
    room = function(name, map) return id_room(name, map) end,
    monster = numberer('monster', 9000),
    message = numberer('message', 20000),
    text = numberer('text', 20000),
  }),
  room = area('sm.room', {
    on = room_on,
    spawn = room_spawn,
    players = room_players,
    monsters = room_monsters,
  }),
  define = area('sm.define', {
    room = definer('sm.define.room', keep_room),
    monster = definer('sm.define.monster'),
    message = definer('sm.define.message'),
    text = definer('sm.define.text'),
    lair = definer('sm.define.lair'),
    cast = definer('sm.define.cast'),
    map = definer('sm.define.map'),
  }),
  mock = M,
})

-- The mock is the global `sm` too, so the files sm.require runs (which use the global) see it.
if sm == nil then sm = mock end
return mock
