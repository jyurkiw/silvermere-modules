-- commons.combat: lucky crits and sure blows, on silvermere's roll hooks.
--
--   local combat = sm.require('packs.commons.commons').combat
--
--   -- at load: how many times a critical's damage is rolled for this blow, the best kept
--   combat.lucky_crits(function(attacker, defender, r) return 3 end)
--   -- at load: a flat chance to land (0-100) for this blow, and no dodge; nil leaves it
--   combat.sure_blows(function(attacker, defender, r) return 95 end)
--   -- in a command or hook: one extra blow, sure and lucky as asked
--   combat.extra_blow(p, { target = m, hit_chance = 95, crit_rolls = 2, dealt_pct = 25 })
--
-- The answers are asked for every blow (a player's, a monster's, a script's extra blow),
-- with the roll hook's attacker, defender and `r` (`r.move`, `r.extra`), so an answer
-- picks its own blows: return nil (or 1 for lucky crits) to leave a blow alone. They run at
-- the blow tier: read, and answer.
--
-- The hooks go in the first time a pack registers an answer or calls `use()`, at load; with
-- none, commons hooks into nothing. Re-rolls draw from `math.random`: the game's stream, or
-- the scripts' own with the rng_guard pack.

local M = {}

-- the most rolls of a critical's damage
M.MAX_CRIT_ROLLS = 5

local lucky, sure = {}, {}
local hooked = false
-- the extra blow being made by M.extra_blow, if any: its own sure and lucky asks
local pending = nil
-- whether the blow being rolled is a sure one, from its hit roll to its dodge roll
local sure_now = false

local function whole(v, lo, hi)
  return math.type(v) == 'integer' and v >= lo and v <= hi
end

local function hook(level)
  if hooked then return end
  if sm.__file == nil then
    error('commons.combat: register lucky crits and sure blows, or call use(), at load', level)
  end
  hooked = true
  sm.on('hit_roll', function(a, d, r)
    sure_now = false
    local chance = r.extra and pending and pending.hit_chance or nil
    if chance == nil then
      for _, f in ipairs(sure) do
        local c = f(a, d, r)
        if c ~= nil then
          if not whole(c, 0, 100) then error('a sure blow answers 0-100 or nil', 0) end
          if chance == nil or c > chance then chance = c end
        end
      end
    end
    if chance ~= nil then
      r.chance = chance
      sure_now = true
    end
  end)
  sm.on('dodge_roll', function(a, d, r)
    if sure_now then r.dodged = false end
    sure_now = false
  end)
  sm.on('damage_roll', function(a, d, r)
    if not r.critical then return end
    local n = r.extra and pending and pending.crit_rolls or 1
    for _, f in ipairs(lucky) do
      local k = f(a, d, r)
      if k ~= nil then
        if math.type(k) ~= 'integer' then error('lucky crits answer a whole number or nil', 0) end
        if k > n then n = k end
      end
    end
    for _ = 2, math.min(n, M.MAX_CRIT_ROLLS) do
      r.damage = math.max(r.damage, math.random(r.min, r.max))
    end
  end)
end

-- The roll hooks in place without an answer of the pack's own, for a pack that only makes
-- sure or lucky extra blows. At load.
function M.use()
  hook(3)
  return M
end

-- `f(attacker, defender, r)`: how many rolls of this blow's critical damage, the best
-- kept (1 as the game rolls, at most MAX_CRIT_ROLLS); nil leaves it. The most any answer
-- gives counts. At load.
function M.lucky_crits(f)
  if type(f) ~= 'function' then error('commons.combat.lucky_crits(function)', 2) end
  hook(3)
  lucky[#lucky + 1] = f
end

-- `f(attacker, defender, r)`: a flat chance to land (0-100) in place of the game's, and no
-- dodge; nil leaves the blow alone. The highest answer counts. At load.
function M.sure_blows(f)
  if type(f) ~= 'function' then error('commons.combat.sure_blows(function)', 2) end
  hook(3)
  sure[#sure + 1] = f
end

-- `p:extra_blow(opts)` with two more options: `hit_chance` (0-100), a sure blow, and
-- `crit_rolls` (1-5), lucky crits. They need the hooks in place: call use() (or register
-- an answer) at load.
function M.extra_blow(p, opts)
  if type(opts) ~= 'table' then error('commons.combat.extra_blow(p, { target = m, ... })', 2) end
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  local ask = { hit_chance = o.hit_chance, crit_rolls = o.crit_rolls }
  o.hit_chance, o.crit_rolls = nil, nil
  if ask.hit_chance ~= nil and not whole(ask.hit_chance, 0, 100) then
    error('hit_chance: a whole number from 0 to 100', 2)
  end
  if ask.crit_rolls ~= nil and not whole(ask.crit_rolls, 1, M.MAX_CRIT_ROLLS) then
    error('crit_rolls: a whole number from 1 to ' .. M.MAX_CRIT_ROLLS, 2)
  end
  if (ask.hit_chance or ask.crit_rolls) and not hooked then
    error('commons.combat.extra_blow: hit_chance and crit_rolls need commons.combat.use() at load', 2)
  end
  local outer = pending
  pending = ask
  local ok, r = pcall(p.extra_blow, p, o)
  pending = outer
  if not ok then error(r, 2) end
  return r
end

return M
