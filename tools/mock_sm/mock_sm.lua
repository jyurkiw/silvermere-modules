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
-- given.
-- sm.require('packs.<pack>.<file>') runs the pack's file from the repository, so a pack can
-- load commons under the mock. Any other sm call prints its name and arguments, marked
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
  return function(name)
    if given[name] == nil then
      given[name] = next_n
      next_n = next_n + 1
      print(('sm.id.%s(%s) -> %d'):format(kind, show(name), given[name]))
    end
    return given[name]
  end
end

-- sm.id.room(name, map): a room number on `map`, from 1 on each map.
local rooms_on = {}
local function id_room(name, map)
  local key = tostring(map)
  rooms_on[key] = rooms_on[key] or numberer('room', 1)
  return rooms_on[key](name)
end

local function definer(what)
  return function(t)
    print(what .. ' ' .. show(t))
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
  id = area('sm.id', {
    map = numberer('map', 18),
    room = id_room,
    monster = numberer('monster', 9000),
    message = numberer('message', 20000),
    text = numberer('text', 20000),
  }),
  define = area('sm.define', {
    room = definer('sm.define.room'),
    monster = definer('sm.define.monster'),
    message = definer('sm.define.message'),
    text = definer('sm.define.text'),
  }),
  mock = M,
})

-- The mock is the global `sm` too, so the files sm.require runs (which use the global) see it.
if sm == nil then sm = mock end
return mock
