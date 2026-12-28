-- commons.lairs: lairs with a budget. Each character who walks in brings monsters of their own, once, until
-- the lair's budget is spent, and a harder monster takes more of it. So a lair has more in it for a party
-- than for one, and never looks at anybody's level. design/lairs/README.md has the why.
--
--   local lairs = sm.require('packs.commons.commons').lairs
--
--   lairs.lair{ map = M.MAP, room = M.HOLE,
--     monsters = { { GOBLIN, weight = 3 }, { SHAMAN, cost = 60, most = 1 } },
--     budget = 120,          -- what all its monsters may cost together
--     min = 1, most = 2,     -- how many come for each character
--     cooldown = 5,          -- minutes from the first that came until it all starts again
--     window = 9,            -- seconds from the first in which others bring theirs. false: all the cooldown
--     auto = 35,             -- percent it fills around those still in it when a cooldown is over
--     limit = 15,            -- the most at once, whatever the budget
--     always = { CHIEF },    -- one of each of these comes before any other
--     when = function() return not RAID end,   -- it brings monsters only while this is true
--     formula = { damage = 25 } }              -- numbers of the sum below, for this lair
--
-- In place of `monsters`, `band = { group = 18, minlevel = 2000, maxlevel = 2002 }` is what a room with
-- that `mongroup` and that band of genindex would draw from.
--
-- What's left out comes from the pack's own pack.toml, then from the one of commons, then from DEFAULTS:
--
--   [settings.lair]
--   cooldown = 8
--   [settings.lair.formula]
--   damage = 25
--
-- What a monster costs is what it would do to one fighter, always the same one, before that fighter had
-- killed it: how many rounds it lasts, by its hit points, AC and DR, times what it does in a round, by the
-- damage its attacks do for their energy and how often they hit. FORMULA is that fighter. `power` 0.5 is a
-- square root, so a monster twice as tough that hits twice as hard costs twice as much.

local M = {}

M.DEFAULTS = { min = 1, most = 2, cooldown = 5, window = 9, auto = 35, limit = 15 }

M.FORMULA = {
  attack = 90,    -- the fighter's attack value
  damage = 25,    -- what one of their rounds does when it all lands
  ac = 25,        -- their armour class
  dr = 1,         -- what each blow at them loses
  least = 1,      -- the least a monster counts as doing in a round
  power = 0.5,
  scale = 10,     -- only makes the numbers fine enough: a goblin tribesman costs 22
}

local USAGE = 'commons.lairs.lair{ map, room, monsters or band, budget, min, most, cooldown, window, auto, limit, '
  .. 'always, when, formula }'

local FIELDS = { map = true, room = true, monsters = true, band = true, always = true, when = true, formula = true,
  budget = true, min = true, most = true, cooldown = true, window = true, auto = true, limit = true }

local function whole(v, low, high)
  return math.type(v) == 'integer' and v >= low and (high == nil or v <= high)
end

-- The [settings.lair] of the pack whose file is loading, and commons's under it.
local function settings()
  local out, formula = {}, {}
  local pack = sm.__file and sm.__file:match('^packs/([^/]+)/')
  for _, from in ipairs{ 'commons', pack } do
    local s = sm.settings and sm.settings(from).lair or {}
    for k, v in pairs(s) do
      if k ~= 'formula' then out[k] = v end
    end
    for k, v in pairs(s.formula or {}) do formula[k] = v end
  end
  return out, formula
end

local function check_formula(...)
  local f = {}
  for k, v in pairs(M.FORMULA) do f[k] = v end
  for _, given in ipairs{ ... } do
    if type(given) ~= 'table' then return nil, 'formula is a table of numbers' end
    for k, v in pairs(given) do
      if M.FORMULA[k] == nil then return nil, ('formula has no `%s`'):format(tostring(k)) end
      -- the dr of somebody who has none is 0, and so is their ac
      local low = (k == 'dr' or k == 'ac') and v == 0
      if type(v) ~= 'number' or not (v > 0 or low) or v == math.huge then
        return nil, ('formula.%s is a number above 0'):format(k)
      end
      f[k] = v
    end
  end
  return f
end

-- The fields of a lair but `map` and `room` checked, and what's left out filled in: what M.lair keeps, or nil
-- and what's wrong. Called while the pack loads, for its settings.
function M.check(t)
  if type(t) ~= 'table' then return nil, 'the fields are a table' end
  for k in pairs(t) do
    if not FIELDS[k] then return nil, ('%s is not a field of a lair with a budget'):format(tostring(k)) end
  end
  local set, set_formula = settings()
  local l = { when = t.when }
  for _, k in ipairs{ 'budget', 'min', 'most', 'cooldown', 'window', 'auto', 'limit' } do
    local v = t[k]
    if v == nil then v = set[k] end
    if v == nil then v = M.DEFAULTS[k] end
    l[k] = v
  end
  -- a lair that says how few and not how many means that many
  if t.min ~= nil and t.most == nil and whole(t.min, 1) and whole(l.most, 1) and l.most < t.min then l.most = t.min end
  if t.most ~= nil and t.min == nil and whole(t.most, 1) and whole(l.min, 1) and l.min > t.most then l.min = t.most end

  if (t.monsters == nil) == (t.band == nil) then return nil, 'give monsters or band' end
  if t.band ~= nil then
    local b = t.band
    if type(b) ~= 'table' or not whole(b.group, 0) or not whole(b.minlevel, 0) or not whole(b.maxlevel, 1)
      or b.minlevel > b.maxlevel then
      return nil, 'band is { group = number, minlevel = n, maxlevel = n }'
    end
    l.band = { b.group, b.minlevel, b.maxlevel }
  else
    if type(t.monsters) ~= 'table' or #t.monsters == 0 then return nil, 'monsters is a list of monster numbers' end
    l.list = {}
    for i, e in ipairs(t.monsters) do
      if type(e) ~= 'table' then e = { e } end
      if not whole(e[1], 1) then
        return nil, ('monsters[%d]: a monster number, or { number, weight = n, cost = n, most = n }'):format(i)
      end
      for k, v in pairs(e) do
        if k ~= 1 and k ~= 'weight' and k ~= 'cost' and k ~= 'most' then
          return nil, ('monsters[%d]: no field %s'):format(i, tostring(k))
        end
        if k ~= 1 and not whole(v, 1) then return nil, ('monsters[%d]: %s is a whole number, 1 or more'):format(i, k) end
      end
      l.list[i] = { kind = e[1], weight = e.weight or 1, cost = e.cost, most = e.most }
    end
  end
  l.always = {}
  if t.always ~= nil and type(t.always) ~= 'table' then return nil, 'always is a list of monster numbers' end
  for i, n in ipairs(t.always or {}) do
    if not whole(n, 1) then return nil, ('always[%d]: a monster number'):format(i) end
    l.always[i] = n
  end
  if not whole(l.budget, 1) then return nil, 'budget is a whole number, 1 or more' end
  if not whole(l.limit, 1, 15) then return nil, 'limit is a whole number from 1 to 15' end
  if not whole(l.min, 1, l.limit) then return nil, 'min is a whole number from 1 to limit' end
  if not whole(l.most, l.min, l.limit) then return nil, 'most is a whole number from min to limit' end
  if #l.always > l.limit then return nil, 'always names more monsters than limit' end
  if not whole(l.cooldown, 1) then return nil, 'cooldown is a whole number of minutes, 1 or more' end
  if l.window ~= false and not whole(l.window, 0) then return nil, 'window is a whole number of seconds, or false' end
  if not whole(l.auto, 0, 100) then return nil, 'auto is a whole number from 0 to 100' end
  if t.when ~= nil and type(t.when) ~= 'function' then return nil, 'when is a function' end
  local f, why = check_formula(set_formula, t.formula or {})
  if not f then return nil, why end
  l.formula = f
  return l
end

-- ---------------------------------------------------------------- what a monster costs

-- how often a blow lands, as the game works it out
local function lands(attack, defence)
  local power = attack * attack // 140
  local chance = power == 0 and 10 or 100 - defence * defence / power
  return math.max(10, math.min(99, chance)) / 100
end

-- What a kind of monster costs by its record, with `formula` in place of any of FORMULA's numbers; nil for a
-- kind there isn't. Second, its rounds alive and its damage a round. Only in a hook.
function M.cost(kind, formula)
  local f, why = check_formula(formula or {})
  if not f then error('commons.lairs.cost(kind, formula): ' .. why, 2) end
  local k = sm.monster_kind(kind)
  if not k then return nil end
  local rounds = k.maxhp / (lands(f.attack, k.ac) * math.max(1, f.damage - k.dr))
  local harm, energy = 0, 0
  for _, a in ipairs(k.attacks) do
    local blow = (a.min + a.max) / 2
    if a.type == 'spell' then
      blow = blow * a.chance / 100
    else
      blow = math.max(0, blow - f.dr) * lands(a.accuracy, f.ac)
    end
    harm = harm + a.pct / 100 * blow
    energy = energy + a.pct / 100 * a.energy
  end
  -- as many blows as its energy pays for
  local round = energy > 0 and harm * math.max(1, k.energy / energy) or harm
  for _, s in ipairs(k.spells) do round = round + s.pct / 100 * (s.min + s.max) / 2 end
  round = math.max(f.least, round)
  return math.max(1, math.floor(f.scale * (rounds * round) ^ f.power + 0.5)), rounds, round
end

-- ---------------------------------------------------------------- the lairs

local at = {}       -- by map, by room
local unchecked = {}

local function name(l) return ('the lair in room %d/%d'):format(l.map, l.room) end

local function price(l, kind)
  local c = l.costs[kind]
  if not c then
    c = M.cost(kind, l.formula) or 1
    l.costs[kind] = c
  end
  return c
end

-- What the budget has to pay for at the least: the kinds of `always`, and the cheapest up to `min`.
local function least(l)
  local sum, left, have = 0, l.min, {}
  for _, kind in ipairs(l.always) do
    sum, left = sum + price(l, kind), left - 1
    have[kind] = (have[kind] or 0) + 1
  end
  local list = {}
  for i, e in ipairs(l.list) do list[i] = e end
  table.sort(list, function(a, b) return price(l, a.kind) < price(l, b.kind) end)
  for _, e in ipairs(list) do
    if left <= 0 then break end
    local n = math.min(left, e.most and math.max(0, e.most - (have[e.kind] or 0)) or left)
    sum, left = sum + n * price(l, e.kind), left - n
  end
  return sum, left <= 0
end

-- The kinds and their costs, worked out the first time they're needed: while packs load there are no monsters
-- to look at yet. false for a lair that can't be, which says so once and stays empty.
local function ready(l)
  if l.ok ~= nil then return l.ok end
  l.ok, l.costs = false, {}
  local function wrong(why)
    l.why = name(l) .. ' stays empty: ' .. why
    sm.log('error', l.why)
    return false
  end
  if l.band then
    l.list = {}
    for i, kind in ipairs(sm.monster_pool(l.band[1], l.band[2], l.band[3])) do l.list[i] = { kind = kind, weight = 1 } end
    if #l.list == 0 then return wrong('no monster is in its band') end
  end
  for _, e in ipairs(l.list) do
    if not sm.monster_kind(e.kind) then return wrong(('there is no monster %d'):format(e.kind)) end
    if e.cost then l.costs[e.kind] = e.cost end
  end
  for _, kind in ipairs(l.always) do
    if not sm.monster_kind(kind) then return wrong(('there is no monster %d'):format(kind)) end
  end
  local need, enough = least(l)
  if not enough then return wrong('the `most` of its monsters come to fewer than its `min`') end
  if need > l.budget then
    return wrong(('its budget is %d, and the fewest it may bring cost %d'):format(l.budget, need))
  end
  l.ok = true
  return true
end

-- Its monsters that are alive, wherever they are: how many, what they cost, and how many of each kind.
local function living(l)
  if not l.mine then
    -- the server's just started: those it left here are still its own
    l.mine = {}
    local kinds = {}
    for _, e in ipairs(l.list) do kinds[e.kind] = true end
    for _, kind in ipairs(l.always) do kinds[kind] = true end
    for _, m in ipairs(sm.room.monsters(l.map, l.room)) do
      if kinds[m.number] and m.spawn_room == l.room then l.mine[m.id] = m.number end
    end
  end
  local n, cost, of = 0, 0, {}
  for id, kind in pairs(l.mine) do
    local m = sm.monster(id)
    -- dead and gone, and its id may be another's by now
    if m.number ~= kind or m.spawn_room ~= l.room then
      l.mine[id] = nil
    else
      n, cost, of[kind] = n + 1, cost + price(l, kind), (of[kind] or 0) + 1
    end
  end
  return n, cost, of
end

-- What one character brings, from what's left of the budget in the cycle `c`. How many came.
local function bring(l, c)
  local alive, _, of = living(l)
  local want, made, refused = math.random(l.min, l.most), 0, {}

  local function make(kind)
    local cost = price(l, kind)
    if cost > c.left or alive >= l.limit or refused[kind] then return end
    -- nil when the kind's own limits refuse: a boss who isn't back yet
    local m = sm.room.spawn(l.map, l.room, { monster = kind, no_delay = true, crowd = true })
    if not m then
      refused[kind] = true
      return
    end
    l.mine[m.id] = m.number
    c.left, alive, made, of[kind] = c.left - cost, alive + 1, made + 1, (of[kind] or 0) + 1
  end

  if c.new then
    for _, kind in ipairs(l.always) do
      if not of[kind] then make(kind) end
    end
  end
  while made < want and alive < l.limit do
    local total = 0
    local function may(e)
      return not refused[e.kind] and price(l, e.kind) <= c.left and (e.most == nil or (of[e.kind] or 0) < e.most)
    end
    for _, e in ipairs(l.list) do
      if may(e) then total = total + e.weight end
    end
    if total == 0 then break end
    local r = math.random(total)
    for _, e in ipairs(l.list) do
      if may(e) then
        r = r - e.weight
        if r <= 0 then
          make(e.kind)
          break
        end
      end
    end
  end
  return made
end

-- A character has come, or is still here when the lair fills by itself.
local function come(l, who)
  if not ready(l) then return end
  local now = sm.now()
  local c = l.cycle
  if c and now >= c.over then c, l.cycle = nil, nil end
  if l.when and not l.when() then return end
  if c then
    if c.seen[who] then return end
    if c.shut and now >= c.shut then c.left = 0 end
    if c.left <= 0 then return end
    c.seen[who] = true
    bring(l, c)
    return
  end
  -- those who lived through the last one are paid for out of the new budget
  local _, cost = living(l)
  c = { left = l.budget - cost, seen = { [who] = true }, over = now + l.cooldown * 60, new = true,
    shut = l.window and now + l.window or nil }
  if bring(l, c) > 0 then
    c.new = nil
    l.cycle, l.roll = c, c.over
  end
end

-- A round with characters in the room: when a cooldown is over, it may fill around them.
local function wait(l)
  if l.auto == 0 or not ready(l) then return end
  local now = sm.now()
  if l.cycle and now < l.cycle.over then return end
  l.cycle = nil
  -- somebody who's here and never walked in: they've just logged in
  if not l.roll then l.roll = now + l.cooldown * 60 end
  if now < l.roll then return end
  l.roll = now + l.cooldown * 60
  if math.random(100) > l.auto then return end
  for _, p in ipairs(sm.room.players(l.map, l.room)) do come(l, p.name) end
end

-- Makes the room a lair (see the top of the file). While a pack loads.
function M.lair(t)
  if type(t) ~= 'table' or not whole(t.map, 1) or not whole(t.room, 1) then
    error(USAGE .. ': map and room are numbers', 2)
  end
  local l, why = M.check(t)
  if not l then error(USAGE .. ': ' .. why, 2) end
  l.map, l.room = t.map, t.room
  if at[l.map] and at[l.map][l.room] then error(USAGE .. ': ' .. name(l) .. ' is there already', 2) end
  -- tools that draw the world are told, for the room's record doesn't say. What's in a band isn't known yet
  if l.list and sm.define.lair then
    local kinds = {}
    for i, n in ipairs(l.always) do kinds[i] = n end
    for _, e in ipairs(l.list) do kinds[#kinds + 1] = e.kind end
    sm.define.lair{ map = l.map, room = l.room, monsters = kinds, max = l.limit }
  end
  if not at[l.map] then
    -- one hook for all of a map's lairs, not one for each
    local rooms = {}
    at[l.map] = rooms
    sm.room.on('before_enter', { map = l.map, who = 'player' }, function(ctx, p)
      local here = rooms[ctx.room.room]
      if here then come(here, p.name) end
    end)
    sm.room.on('tick', { map = l.map, who = 'player' }, function(ctx)
      local here = rooms[ctx.room.room]
      if here then wait(here) end
    end)
  end
  if #unchecked == 0 then
    -- a few each round, so that a lair that can't be is in the log before anybody finds it
    sm.on('round_tick', function()
      for _ = 1, 10 do
        local one = table.remove(unchecked)
        if not one then return end
        ready(one)
      end
    end)
  end
  unchecked[#unchecked + 1] = l
  at[l.map][l.room] = l
end

-- What's wrong with the lairs of every pack, as lines; an empty list when nothing is. For a pack's tests, and
-- only in a hook.
function M.problems()
  local out = {}
  for _, rooms in pairs(at) do
    for _, l in pairs(rooms) do
      if not ready(l) then out[#out + 1] = l.why end
    end
  end
  table.sort(out)
  return out
end

-- How a room's lair stands, for a sysop's command or a test: { budget, least, costs = { [kind] = n },
-- alive, left, over }. nil for a room that isn't one. `left` and `over` are nil when it's ready to fill.
function M.look(map, room)
  local l = at[map] and at[map][room]
  if not l then return nil end
  if not ready(l) then return { budget = l.budget, why = l.why } end
  local out = { budget = l.budget, least = least(l), alive = living(l), costs = {} }
  for _, e in ipairs(l.list) do out.costs[e.kind] = price(l, e.kind) end
  for _, kind in ipairs(l.always) do out.costs[kind] = price(l, kind) end
  local c, now = l.cycle, sm.now()
  if c and now < c.over then
    out.over, out.left = c.over, (c.shut and now >= c.shut) and 0 or c.left
  end
  return out
end

return M
