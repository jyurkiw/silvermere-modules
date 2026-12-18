-- The quest tracker (design: systems/quests/design/quests.md, design/tables.md): quests that
-- other packs define, their objectives counted as players play, a line to the player as each
-- one moves, all kept in the tracker's own tables.
--
--   local tracker = sm.require('packs.quest_tracker.tracker')
--   local quests = tracker.for_pack('warmage_camp')    -- your pack's name, from its pack.toml
--
--   quests.define{
--     key = 'orchole1',                   -- 1-8 of a-z, 0-9 and _; changing it loses progress
--     name = 'The orc hole',
--     description = 'Captain Janus wants the orcs at the hole east of camp thinned out.',
--     objectives = {
--       { id = 'orcs', kind = 'kill', count = 10, monsters = { ORC, ORC_ROGUE },
--         where = { map = MAP, rooms = { HOLE_1, HOLE_2 } }, text = 'Orcs slain at the orc hole' },
--     },
--   }
--
--   quests.start(p, 'orchole1')     -- from the giver's lua clause
--   quests.done(p, 'orchole1')      -- every objective met?
--   quests.finish(p, 'orchole1')    -- marks it complete; the pack gives the reward
--
-- A quest is the pack's: the tracker never starts, finishes or rewards one on its own. It
-- counts kills for the players a quest's `credit` names (the killer, by default) and tells
-- them their progress. The rest of a character's progress, `flags` and `data`, is the
-- pack's to use as it likes.

local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

local packs = sm.store('packs')
local quests = sm.store('quests')
local progress = sm.store('quest_character_data')

-- ---------------------------------------------------------------- definitions

local defs = {}         -- defs[pack][key]: a quest as its pack defined it, checked
local by_monster = {}   -- kill objectives by monster kind, `any` for kills of any kind
local synced = false    -- the tables match the definitions (`sync`)
local pack_ids = {}     -- a pack's pack_id, after the sync

local KEY = '^[a-z0-9_]+$'

local function fail(level, msg) error('quest_tracker: ' .. msg, level + 1) end

local function is_int(v) return math.type(v) == 'integer' end

local function int_list(v, what, level)
  if is_int(v) then return { v } end
  if type(v) ~= 'table' or #v == 0 then
    fail(level + 1, what .. ' is a number or a list of numbers')
  end
  for i, n in ipairs(v) do
    if not is_int(n) then fail(level + 1, what .. '[' .. i .. '] is a number') end
  end
  return v
end

-- An objective, checked; `at` names it in errors.
local function objective(o, at, level)
  if type(o) ~= 'table' then fail(level + 1, at .. ': an objective is a table') end
  if type(o.id) ~= 'string' or not o.id:match(KEY) or #o.id > 24 then
    fail(level + 1, at .. ': id is 1-24 of a-z, 0-9 and _ (orcs)')
  end
  if type(o.text) ~= 'string' or o.text == '' then
    fail(level + 1, at .. ': text is the line the player sees ("Orcs slain at the orc hole")')
  end
  local out = { id = o.id, kind = o.kind, text = o.text }
  if o.kind == 'kill' then
    if not is_int(o.count) or o.count < 1 then
      fail(level + 1, at .. ': a kill objective has a count, 1 or more')
    end
    out.count = o.count
    if o.monsters ~= nil then out.monsters = int_list(o.monsters, at .. ': monsters', level + 1) end
  elseif o.kind == 'kill_named' then
    if not is_int(o.monster) then
      fail(level + 1, at .. ': a kill_named objective names its monster: monster = <kind number>')
    end
    out.count, out.monsters = 1, { o.monster }
  else
    fail(level + 1, at .. ": kind is 'kill' or 'kill_named'")
  end
  if o.where ~= nil then
    local w = o.where
    if type(w) ~= 'table' or not is_int(w.map) then
      fail(level + 1, at .. ': where = { map = n, room = n } or { map = n, rooms = { ... } }')
    end
    local rooms = w.rooms or w.room
    out.where = { map = w.map, rooms = rooms and int_list(rooms, at .. ': where.rooms', level + 1) }
  end
  return out
end

-- Defines a quest of `pack`.
local function define(pack, q, level)
  if synced then
    fail(level + 1, 'define quests when your pack loads, at its top level, not in a hook')
  end
  if type(q) ~= 'table' then fail(level + 1, 'define{ key = ..., name = ..., ... }') end
  if type(q.key) ~= 'string' or #q.key < 1 or #q.key > 8 or not q.key:match(KEY) then
    fail(level + 1, 'quest key ' .. tostring(q.key) .. ': 1 to 8 of a-z, 0-9 and _ (orchole1)')
  end
  local at = pack .. ':' .. q.key
  defs[pack] = defs[pack] or {}
  if defs[pack][q.key] then fail(level + 1, at .. ' is defined twice') end
  if type(q.name) ~= 'string' or q.name == '' then fail(level + 1, at .. ': name is the quest\'s name') end
  local short = q.short_name or q.name
  if type(short) ~= 'string' or #short > 27 then
    fail(level + 1, at .. ': short_name is at most 27 characters (the name is longer, so give one)')
  end
  if type(q.description) ~= 'string' then
    fail(level + 1, at .. ': description is what the quest is about, for the player')
  end
  if q.series ~= nil and (type(q.series) ~= 'string' or #q.series > 24 or q.series == '') then
    fail(level + 1, at .. ': series is 1-24 characters')
  end
  local step = q.step or 0
  if not is_int(step) or step < 0 then fail(level + 1, at .. ': step is a whole number, 0 or more') end
  if q.general ~= nil and type(q.general) ~= 'table' then
    fail(level + 1, at .. ': general is a table of your own data about the quest')
  end
  if q.renamed_from ~= nil then
    fail(level + 1, at .. ': renamed_from is not supported yet (pack tables have no rename); '
      .. 'keep the old key for now')
  end
  local opt_out = false
  if q.ui_tracking ~= nil then
    if type(q.ui_tracking) ~= 'table' or (q.ui_tracking.opt_out ~= nil
        and type(q.ui_tracking.opt_out) ~= 'boolean') then
      fail(level + 1, at .. ': ui_tracking = { opt_out = true } leaves it out of the tracker\'s display')
    end
    opt_out = q.ui_tracking.opt_out == true
  end
  if q.credit ~= nil and type(q.credit) ~= 'function' then
    fail(level + 1, at .. ': credit is function(m, killer, pet) returning the players to count for')
  end
  local objectives, seen = {}, {}
  for i, o in ipairs(q.objectives or {}) do
    local obj = objective(o, at .. ' objective ' .. i, level + 1)
    if seen[obj.id] then fail(level + 1, at .. ': objective ' .. obj.id .. ' is there twice') end
    seen[obj.id] = true
    objectives[#objectives + 1] = obj
  end
  local def = {
    pack = pack, key = q.key, name = q.name, short_name = short, description = q.description,
    series = q.series, step = step, general = q.general, opt_out = opt_out,
    credit = q.credit, objectives = objectives,
  }
  defs[pack][q.key] = def
  for _, obj in ipairs(objectives) do
    for _, kind in ipairs(obj.monsters or { 'any' }) do
      by_monster[kind] = by_monster[kind] or {}
      table.insert(by_monster[kind], { def = def, obj = obj })
    end
  end
end

-- ---------------------------------------------------------------- the sync

local function sorted_keys(t)
  local out = {}
  for k in pairs(t) do out[#out + 1] = k end
  table.sort(out)
  return out
end

local function same(a, b)
  if type(a) ~= type(b) then return false end
  if type(a) ~= 'table' then return a == b end
  for k, v in pairs(a) do if not same(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end

local function quest_row(pack_id, def)
  return {
    pack_id = pack_id, quest_key = def.key, quest_name = def.name,
    quest_short_name = def.short_name, quest_description = def.description,
    quest_series = def.series, quest_step = def.step, general = def.general,
    ui_opt_out = def.opt_out, retired = false,
  }
end

-- Brings the tables in step with the definitions, once, at the first call in play: every
-- pack has loaded by then. Packs get a number, quests are added or updated, and quests no
-- pack defines any more are retired, their progress kept (design/tables.md, "The sync").
local function sync()
  if synced then return end
  if sm.tier() == 'load' then
    fail(3, 'call this from a hook, not while packs load (every quest must be defined first)')
  end
  synced = true
  local last = 0
  local names = {}
  for id, row in packs:rows() do
    pack_ids[row.pack_name], names[id] = id, row.pack_name
    if id > last then last = id end
  end
  for _, pack in ipairs(sorted_keys(defs)) do
    if not pack_ids[pack] then
      last = last + 1
      packs:put({ pack_id = last, pack_name = pack })
      pack_ids[pack], names[last] = last, pack
      sm.debug_write('sync', ('pack %s is number %d'):format(pack, last))
    end
  end
  for _, pack in ipairs(sorted_keys(defs)) do
    for _, key in ipairs(sorted_keys(defs[pack])) do
      local want = quest_row(pack_ids[pack], defs[pack][key])
      local have = quests:get(want.pack_id, key)
      if not same(have, want) then
        quests:put(want)
        sm.debug_write('sync', ('%s %s:%s'):format(have and 'updated' or 'added', pack, key))
      end
    end
  end
  for k, row in quests:rows() do
    local pack = names[k[1]]
    if not row.retired and not (defs[pack] and defs[pack][k[2]]) then
      row.retired = true
      quests:put(row)
      sm.debug_write('sync', ('retired %s:%s, no pack defines it; its progress is kept')
        :format(pack or ('pack ' .. k[1]), k[2]))
    end
  end
end

sm.on('login', function() sync() end)

-- ---------------------------------------------------------------- a character's progress

-- The quest `key` of `pack`, after the sync; errors name the call.
local function quest_of(pack, key, what)
  sync()
  local def = defs[pack] and defs[pack][key]
  if not def then
    fail(3, what .. ": pack " .. pack .. " has no quest '" .. tostring(key) .. "' (define it first)")
  end
  return def, pack_ids[pack]
end

local function player_of(p, what)
  if type(p) ~= 'table' or p.id == nil then fail(3, what .. ': the player comes first') end
  return p
end

local function objectives_of(row)
  local sj = row.status_json or {}
  return sj.objectives or {}
end

-- Adds one to `obj` for `p` on `def`, and tells them.
local function count(p, def, obj)
  local row = progress:get(p, pack_ids[def.pack], def.key)
  if row == nil or row.complete then return end
  local sj = row.status_json or {}
  sj.objectives = sj.objectives or {}
  local n = sj.objectives[obj.id] or 0
  if n >= obj.count then return end
  n = n + 1
  sj.objectives[obj.id] = n
  row.status_json = sj
  progress:put(p, row)
  if n >= obj.count then
    p:tell(obj.text .. ': done', 'yellow')
  else
    p:tell(('%s: %d/%d'):format(obj.text, n, obj.count), 'yellow')
  end
end

local function where_fits(where, m)
  if where == nil then return true end
  if m.map ~= where.map then return false end
  if where.rooms == nil then return true end
  for _, r in ipairs(where.rooms) do if r == m.room then return true end end
  return false
end

-- The players a kill counts for: the quest's `credit`, or the killer.
local function credited(def, m, killer, pet)
  if def.credit == nil then return killer and { killer } or {} end
  local who = def.credit(m, killer, pet)
  if who == nil then return {} end
  if type(who) ~= 'table' then
    fail(2, def.pack .. ':' .. def.key .. ': credit returns a list of players')
  end
  return who
end

sm.on('monster_loot', function(m, killer, pet)
  local here, any = by_monster[m.number], by_monster.any
  if here == nil and any == nil then return end
  sync()
  local credit = {}  -- each quest's credit, asked once a kill
  for _, list in ipairs({ here or {}, any or {} }) do
    for _, e in ipairs(list) do
      if where_fits(e.obj.where, m) then
        credit[e.def] = credit[e.def] or credited(e.def, m, killer, pet)
        for _, p in ipairs(credit[e.def]) do count(p, e.def, e.obj) end
      end
    end
  end
end)

-- ---------------------------------------------------------------- the quests command

-- The lines QUESTS shows `p`: each quest they're on and haven't finished, by name, with its
-- objectives' counts. Quests that opt out of the display (`ui_tracking`), and quests no pack
-- defines any more, aren't shown.
function M.lines(p)
  sync()
  local names = {}
  for name, id in pairs(pack_ids) do names[id] = name end
  local shown = {}
  for k, row in progress:rows(p) do
    local pack = names[k[1]]
    local def = pack and defs[pack] and defs[pack][k[2]]
    if def and not def.opt_out and not row.complete then
      shown[#shown + 1] = { def = def, got = objectives_of(row) }
    end
  end
  if #shown == 0 then return { 'You have no quests in progress.' } end
  table.sort(shown, function(a, b)
    if a.def.name ~= b.def.name then return a.def.name < b.def.name end
    return a.def.pack .. ':' .. a.def.key < b.def.pack .. ':' .. b.def.key
  end)
  local out = { 'Your quests:' }
  for _, s in ipairs(shown) do
    out[#out + 1] = '  ' .. s.def.name
    for _, obj in ipairs(s.def.objectives) do
      out[#out + 1] = ('    %s: %d/%d'):format(obj.text, math.min(s.got[obj.id] or 0, obj.count), obj.count)
    end
  end
  return out
end

sm.command{ word = 'quests', min = 5,
  run = function(p)
    for i, line in ipairs(M.lines(p)) do
      if i == 1 then p:tell(line, 'cyan') else p:tell(line) end
    end
  end }

-- ---------------------------------------------------------------- a pack's handle

-- The calls a quest pack makes, for its own quests.
local function handle(pack)
  local h = {}

  function h.define(q) define(pack, q, 2) end

  -- Starts the quest for p: false when p has already started or finished it.
  function h.start(p, key)
    player_of(p, 'start')
    local _, pack_id = quest_of(pack, key, 'start')
    if progress:get(p, pack_id, key) ~= nil then return false end
    progress:put(p, { pack_id = pack_id, quest_key = key, status_json = { objectives = {} } })
    return true
  end

  -- nil (never started), 'active' or 'complete'.
  function h.state(p, key)
    player_of(p, 'state')
    local _, pack_id = quest_of(pack, key, 'state')
    local row = progress:get(p, pack_id, key)
    if row == nil then return nil end
    return row.complete and 'complete' or 'active'
  end

  -- How far p is on objective `id`: the count so far and the count needed.
  function h.progress(p, key, id)
    player_of(p, 'progress')
    local def, pack_id = quest_of(pack, key, 'progress')
    for _, obj in ipairs(def.objectives) do
      if obj.id == id then
        local row = progress:get(p, pack_id, key)
        return row and (objectives_of(row)[id] or 0) or 0, obj.count
      end
    end
    fail(2, "progress: quest " .. key .. " has no objective '" .. tostring(id) .. "'")
  end

  -- Whether p is on the quest with every objective met.
  function h.done(p, key)
    player_of(p, 'done')
    local def, pack_id = quest_of(pack, key, 'done')
    local row = progress:get(p, pack_id, key)
    if row == nil or row.complete then return false end
    local got = objectives_of(row)
    for _, obj in ipairs(def.objectives) do
      if (got[obj.id] or 0) < obj.count then return false end
    end
    return true
  end

  -- Marks the quest complete for p: false when p isn't on it. The reward is the pack's.
  function h.finish(p, key)
    player_of(p, 'finish')
    local _, pack_id = quest_of(pack, key, 'finish')
    local row = progress:get(p, pack_id, key)
    if row == nil or row.complete then return false end
    row.complete = true
    progress:put(p, row)
    return true
  end

  -- The quest's 64 flags for p (an integer), 0 before it starts.
  function h.flags(p, key)
    player_of(p, 'flags')
    local _, pack_id = quest_of(pack, key, 'flags')
    local row = progress:get(p, pack_id, key)
    return row and row.status_flags or 0
  end

  function h.set_flags(p, key, flags)
    player_of(p, 'set_flags')
    local _, pack_id = quest_of(pack, key, 'set_flags')
    if not is_int(flags) then fail(2, 'set_flags: flags is an integer (64 bits)') end
    local row = progress:get(p, pack_id, key)
    if row == nil then fail(2, 'set_flags: ' .. key .. ' is not started for this player') end
    row.status_flags = flags
    progress:put(p, row)
  end

  -- The pack's own data on the quest for p: a copy, or nil before it starts.
  function h.data(p, key)
    player_of(p, 'data')
    local _, pack_id = quest_of(pack, key, 'data')
    local row = progress:get(p, pack_id, key)
    if row == nil then return nil end
    local out = {}
    for k, v in pairs(row.status_json or {}) do
      if k ~= 'objectives' then out[k] = v end
    end
    return out
  end

  -- Replaces the pack's own data on the quest for p; the objectives' counts are kept.
  function h.set_data(p, key, data)
    player_of(p, 'set_data')
    local _, pack_id = quest_of(pack, key, 'set_data')
    if type(data) ~= 'table' then fail(2, 'set_data: data is a table') end
    if data.objectives ~= nil then
      fail(2, "set_data: 'objectives' is the tracker's own; name your data something else")
    end
    local row = progress:get(p, pack_id, key)
    if row == nil then fail(2, 'set_data: ' .. key .. ' is not started for this player') end
    local sj = { objectives = objectives_of(row) }
    for k, v in pairs(data) do sj[k] = v end
    row.status_json = sj
    progress:put(p, row)
  end

  return h
end

local handles = {}

-- The handle a quest pack uses, by its pack's name (as its pack.toml has it).
function M.for_pack(pack)
  if type(pack) ~= 'string' or not pack:match('^[a-z][a-z0-9_%-]*$') or #pack > 48 then
    fail(2, "for_pack: your pack's name, as its pack.toml has it ('warmage_camp')")
  end
  handles[pack] = handles[pack] or handle(pack)
  return handles[pack]
end

return M
