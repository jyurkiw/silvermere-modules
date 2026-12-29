-- commons.lairs: lairs with a budget. Each character who walks in brings monsters of their own, once, until
-- the lair's budget is spent, and a harder monster takes more of it. So a lair has more in it for a party
-- than for one, and never looks at anybody's level. design/lairs/README.md has the why.
--
--   local lairs = sm.require('packs.commons.commons').lairs
--
--   lairs.lair{ map = M.MAP, room = M.HOLE,
--     monsters = { { GOBLIN, weight = 3 }, { SHAMAN, cost = 60, most = 1 } },
--     budget = 200,          -- what all its monsters may cost together. Left out, it's worked out: see below
--     min = 1, most = 3,     -- how many come for the first character
--     shares = { 33, 50, 67, 83, 100 },   -- percent of the budget open to the first, second, ... character
--     miss = { 0, 25, 0, 25, 0 },         -- percent that the first, second, ... brings none
--     spend = 40,            -- percent that a character brings all that their share pays for
--     cooldown = 5,          -- minutes from the first that came until it all starts again
--     window = 9,            -- seconds from the first in which others bring theirs. false: all the cooldown
--     auto = 35,             -- percent it fills around those still in it when a cooldown is over
--     limit = 15,            -- the most at once, whatever the budget
--     always = { CHIEF },    -- one of each of these comes before any other
--     when = function() return not RAID end,   -- it brings monsters only while this is true
--     formula = { damage = 25 } }              -- numbers of the sum below, for this lair
--
-- The first character finds from `min` to `most`. Each one after that rolls for one monster, which may take any
-- of what's left of the budget; and `spend` times in 100, more until their share of it is used. A monster that
-- costs more than there is gives way to the next cheaper one.
--
-- A budget that's left out is the one of which the first character's monsters are, on average, shares[1] percent.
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
-- square root, so a monster twice as tough that hits twice as hard costs twice as much. What a record doesn't
-- tell, such as poison, summoning and what scripts do, a pack says with M.worth and M.spell.

local M = {}

M.DEFAULTS = { min = 1, most = 3, cooldown = 5, window = 9, auto = 35, limit = 15,
  shares = { 33, 50, 67, 83, 100 }, miss = { 0, 25, 0, 25, 0 }, spend = 40 }

M.FORMULA = {
  attack = 90,    -- the fighter's attack value
  damage = 25,    -- what one of their rounds does when it all lands
  ac = 25,        -- their armour class
  dr = 1,         -- what each blow at them loses
  least = 1,      -- the least a monster counts as doing in a round
  power = 0.5,
  scale = 10,     -- only makes the numbers fine enough: a goblin tribesman costs 22
}

local USAGE = 'commons.lairs.lair{ map, room, monsters or band, budget, min, most, shares, miss, spend, cooldown, '
  .. 'window, auto, limit, always, when, formula }'

local FIELDS = { map = true, room = true, monsters = true, band = true, always = true, when = true, formula = true,
  budget = true, min = true, most = true, cooldown = true, window = true, auto = true, limit = true,
  shares = true, miss = true, spend = true }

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

-- A list of percents, each from `low` to `high`.
local function percents(v, low, high)
  if type(v) ~= 'table' or #v == 0 then return false end
  for k, n in pairs(v) do
    if not whole(k, 1, #v) or not whole(n, low, high) then return false end
  end
  return true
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
  for _, k in ipairs{ 'budget', 'min', 'most', 'cooldown', 'window', 'auto', 'limit', 'shares', 'miss', 'spend' } do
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
  if l.budget ~= nil and not whole(l.budget, 1) then return nil, 'budget is a whole number, 1 or more' end
  if not percents(l.shares, 1, 100) then return nil, 'shares is a list of percents, from 1 to 100' end
  for i = 2, #l.shares do
    if l.shares[i] < l.shares[i - 1] then return nil, 'shares never go down from one character to the next' end
  end
  if not percents(l.miss, 0, 100) then return nil, 'miss is a list of percents, from 0 to 100' end
  if l.miss[1] ~= 0 then return nil, 'miss starts with 0: the first character always brings some' end
  if not whole(l.spend, 0, 100) then return nil, 'spend is a whole number from 0 to 100' end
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

local worths = {}    -- by kind: what M.worth was told
local spells = {}    -- by spell: what M.spell was told

-- What a spell does by its pack, on average a cast and a round at the most; nil when no pack said.
local function told(spell, level)
  local f = spells[spell]
  if not f then return nil end
  local low, high, rounds = f(level)
  high, rounds = high or low, rounds or 1
  if type(low) ~= 'number' or type(high) ~= 'number' or type(rounds) ~= 'number' or low < 0 or high < low or rounds < 1 then
    error(('commons.lairs.spell: spell %d at level %d gives least, most and rounds: %s, %s, %s'):format(spell, level,
      tostring(low), tostring(high), tostring(rounds)), 0)
  end
  return (low + high) / 2, (low + high) / 2 / rounds, rounds > 1
end

-- What a spell does in a round when it's cast `rate` times in one: one that lasts does no more for being cast again.
local function spell_harm(spell, level, min, max, rate)
  local cast, round, lasts = told(spell, level)
  if not cast then return rate * (min + max) / 2 end
  return lasts and math.min(rate * cast, round) or rate * cast
end

-- What a kind of monster costs by its record and by what M.worth and M.spell say, with `formula` in place of any
-- of FORMULA's numbers; nil for a kind there isn't. Second, its rounds alive and its damage a round. Only in a hook.
function M.cost(kind, formula, _above)
  local f, why = check_formula(formula or {})
  if not f then error('commons.lairs.cost(kind, formula): ' .. why, 2) end
  local k = sm.monster_kind(kind)
  if not k then return nil end
  local w = worths[kind] or {}
  local rounds = (k.maxhp + (w.hp or 0)) / (lands(f.attack, k.ac) * math.max(1, f.damage - k.dr))
  local energy = 0
  for _, a in ipairs(k.attacks) do energy = energy + a.pct / 100 * a.energy end
  -- as many blows as its energy pays for
  local blows = energy > 0 and math.max(1, k.energy / energy) or 1
  local round = w.harm or 0
  for _, a in ipairs(k.attacks) do
    local rate = blows * a.pct / 100
    if a.type == 'spell' then
      round = round + spell_harm(a.spell, a.level, a.min, a.max, rate * a.chance / 100)
    else
      local hits = rate * lands(a.accuracy, f.ac)
      round = round + hits * math.max(0, (a.min + a.max) / 2 - f.dr)
      if a.hitspell then round = round + spell_harm(a.hitspell, k.level, 0, 0, hits) end
    end
  end
  for _, s in ipairs(k.spells) do round = round + spell_harm(s.spell, s.level, s.min, s.max, s.pct / 100) end
  round = math.max(f.least, round)
  local cost = w.cost or f.scale * (rounds * round) ^ f.power
  -- those it calls are paid for with it. One that calls its own kind, or its caller, isn't counted for ever
  local above = { [kind] = true }
  for n in pairs(_above or {}) do above[n] = true end
  for _, s in ipairs(w.summons or {}) do
    if not above[s[1]] then cost = cost + (s[2] or 1) * (M.cost(s[1], formula, above) or 0) end
  end
  return math.max(1, math.floor(cost + 0.5)), rounds, round
end

-- What a kind of monster is worth beyond its record. While a pack loads, once for a kind:
--
--   lairs.worth(SHAMAN, { harm = 12 })                  -- damage a round its script does, on average
--   lairs.worth(TROLL, { hp = 80 })                     -- hit points it heals back in a fight
--   lairs.worth(CALLER, { summons = { { IMP, 2 } } })   -- the kinds it calls, and how many of each in a fight
--   lairs.worth(GHOST, { cost = 150 })                  -- its cost, in place of the sum
function M.worth(kind, t)
  local usage = 'commons.lairs.worth(kind, { harm, hp, cost, summons = { { kind, n }, ... } }): '
  if not whole(kind, 1) or type(t) ~= 'table' then error(usage .. 'a monster number and a table', 2) end
  for k, v in pairs(t) do
    if k == 'summons' then
      if type(v) ~= 'table' then error(usage .. 'summons is a list', 2) end
      for i, e in ipairs(v) do
        if type(e) ~= 'table' or not whole(e[1], 1) or not (e[2] == nil or type(e[2]) == 'number' and e[2] > 0) then
          error(usage .. ('summons[%d] is { monster number, how many }'):format(i), 2)
        end
      end
    elseif k ~= 'harm' and k ~= 'hp' and k ~= 'cost' then
      error(usage .. ('no field %s'):format(tostring(k)), 2)
    elseif type(v) ~= 'number' or v < (k == 'cost' and 1 or 0) then
      error(usage .. k .. ' is a number', 2)
    end
  end
  if worths[kind] then error(usage .. ('monster %d has one already'):format(kind), 2) end
  worths[kind] = t
end

-- What a spell does to one it's cast at, by the pack's own sum. While a pack loads, once for a spell:
--
--   lairs.spell(BOLT, function(level) return 4 + level, 10 + 2 * level end)   -- least and most, of one cast
--   lairs.spell(VENOM, function() return 15, 15, 5 end)    -- 15 in all, over 5 rounds
--   lairs.spell(SLOW, function() return 0 end)             -- nothing that counts
function M.spell(spell, range)
  local usage = 'commons.lairs.spell(spell, function(level) return least, most, rounds end): '
  if not whole(spell, 1) or type(range) ~= 'function' then error(usage .. 'a spell number and a function', 2) end
  if spells[spell] then error(usage .. ('spell %d has one already'):format(spell), 2) end
  spells[spell] = range
end

-- ---------------------------------------------------------------- the lairs

local at = {}       -- by map, by room
local unchecked = {}

local function name(l) return ('the lair in room %d/%d'):format(l.map, l.room) end

-- What's been worked out, by formula and kind: a zone's lairs share their kinds, and mostly their formula
local known = {}

local function price(l, kind)
  local c = l.costs[kind]
  if not c then
    if not l.known then
      local parts = {}
      for k, v in pairs(l.formula) do parts[#parts + 1] = k .. '=' .. v end
      table.sort(parts)
      local key = table.concat(parts, ' ')
      known[key] = known[key] or {}
      l.known = known[key]
    end
    c = l.known[kind] or M.cost(kind, l.formula) or 1
    l.known[kind], l.costs[kind] = c, c
  end
  return c
end

-- What the budget has to pay for at the least: the kinds of `always`, and the cheapest up to `min`.
local function least(l)
  -- the first character's `min` counts those of `always`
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

-- The budget of which the first character's monsters are, on average, shares[1] percent.
local function sized(l)
  local sum, weights = 0, 0
  for _, e in ipairs(l.list) do sum, weights = sum + e.weight * price(l, e.kind), weights + e.weight end
  local count = l.spend / 100 * l.most + (1 - l.spend / 100) * (l.min + l.most) / 2
  local first = math.max(0, count - #l.always) * sum / weights
  for _, kind in ipairs(l.always) do first = first + price(l, kind) end
  -- never less than its dearest, so that each of its kinds can come
  return math.max(math.ceil(first * 100 / l.shares[1]), price(l, l.list[1].kind), (least(l)))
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
  -- from the dearest down, for a monster that costs too much gives way to the next one
  for i, e in ipairs(l.list) do e.at = i end
  table.sort(l.list, function(a, b)
    local x, y = price(l, a.kind), price(l, b.kind)
    if x ~= y then return x > y end
    return a.at < b.at
  end)
  local need, enough = least(l)
  if not enough then return wrong('the `most` of its monsters come to fewer than its `min`') end
  l.budget = l.budget or sized(l)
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

-- What a character brings, the `n`th to come in the cycle `c`. How many came.
local function bring(l, c, n)
  local alive, _, of = living(l)
  local made, refused = 0, {}
  local last = #l.shares
  -- what later characters' shares hold back from this one
  local back = l.budget - l.budget * l.shares[math.min(n, last)] // 100

  local function make(kind)
    local cost = price(l, kind)
    if cost > c.left or alive >= l.limit or refused[kind] then return false end
    -- nil when the kind's own limits refuse: a boss who isn't back yet
    local m = sm.room.spawn(l.map, l.room, { monster = kind, no_delay = true, crowd = true })
    if not m then
      refused[kind] = true
      return false
    end
    l.mine[m.id] = m.number
    c.left, alive, made, of[kind] = c.left - cost, alive + 1, made + 1, (of[kind] or 0) + 1
    return true
  end

  -- One of the list by its weights, or the next cheaper that `open` pays for. false when there's none.
  local function roll(open)
    while alive < l.limit do
      local can, total = {}, 0
      for _, e in ipairs(l.list) do
        if not refused[e.kind] and (e.most == nil or (of[e.kind] or 0) < e.most) then
          can[#can + 1], total = e, total + e.weight
        end
      end
      if total == 0 then return false end
      local r, i = math.random(total), 0
      repeat
        i = i + 1
        r = r - can[i].weight
      until r <= 0
      while can[i] and price(l, can[i].kind) > open do i = i + 1 end
      if not can[i] then return false end
      if make(can[i].kind) then return true end
    end
    return false
  end

  local all = math.random(100) <= l.spend
  if n == 1 then
    for _, kind in ipairs(l.always) do
      if not of[kind] then make(kind) end
    end
    local want = all and l.most or math.random(l.min, l.most)
    while made < want and roll(c.left) do end
    return made
  end
  if math.random(100) <= (l.miss[math.min(n, #l.miss)] or 0) then return 0 end
  -- the first may be any that's left of the budget pays for, so that somebody who's to bring one does
  if roll(c.left) and all then
    while roll(c.left - back) do end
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
    c.seen[who], c.n = true, c.n + 1
    bring(l, c, c.n)
    return
  end
  -- those who lived through the last one are paid for out of the new budget
  local _, cost = living(l)
  c = { left = l.budget - cost, n = 1, seen = { [who] = true }, over = now + l.cooldown * 60,
    shut = l.window and now + l.window or nil }
  if bring(l, c, 1) > 0 then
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
  -- tools that draw the world are told, for the room's record doesn't say
  if sm.define.lair then
    local kinds = {}
    for i, n in ipairs(l.always) do kinds[i] = n end
    for _, e in ipairs(l.list or {}) do kinds[#kinds + 1] = e.kind end
    local b = l.band
    sm.define.lair{ map = l.map, room = l.room, monsters = kinds, max = l.limit,
      band = b and { group = b[1], minlevel = b[2], maxlevel = b[3] } or nil }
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

-- The spells that lairs' monsters cast and that count for nothing, for neither their records nor M.spell say what
-- they do: lines, for a pack's tests, and only in a hook. A spell that does no harm is told so, with a 0.
function M.untold()
  local out, seen, done = {}, {}, {}
  local function look(k, spell, max)
    if not spell or max > 0 or spells[spell] or seen[spell] or (worths[k.number] or {}).cost then return end
    seen[spell] = true
    out[#out + 1] = ('spell %d (%s) of %s does no harm that its record tells: say what it does with lairs.spell'):format(
      spell, sm.spell(spell).name or '?', k.name)
  end
  for _, rooms in pairs(at) do
    for _, l in pairs(rooms) do
      if ready(l) then
        local kinds = { table.unpack(l.always) }
        for _, e in ipairs(l.list) do
          if not e.cost then kinds[#kinds + 1] = e.kind end
        end
        for _, kind in ipairs(kinds) do
          local k = not done[kind] and sm.monster_kind(kind) or { attacks = {}, spells = {} }
          done[kind] = true
          for _, a in ipairs(k.attacks) do look(k, a.spell or a.hitspell, a.spell and a.max or 0) end
          for _, s in ipairs(k.spells) do look(k, s.spell, s.max) end
        end
      end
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
