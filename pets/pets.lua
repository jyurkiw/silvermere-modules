-- Pets (design/pets.md): what a pet does once it's yours, however you got it. The Warden's
-- taming, and later leashes and summoned pets, give a player a pet through this pack:
--
--   local pets = sm.require('packs.pets.pets')
--   pets.adopt(p, m)          -- m becomes p's pet; any pet p had leaves
--
-- A pet is the actual monster, owned (silvermere-lua's owned monsters): it follows its owner,
-- carries nothing, and is worth nothing killed. One pet at a time. It's kept with the
-- character (sm.saved) and comes back at the next login. A pet weaker than its owner gets a
-- bonus that grows with the level gap, up to a cap; the numbers are pack.toml's [settings].

local M = {}

-- ---------------------------------------------------------------- settings

local S = sm.settings()

-- the level table, checked once: rows of { exp, level }, both rising
M.LEVELS = S.levels or { { exp = 0, level = 1 } }
do
  local last_exp, last_level = -1, 0
  for i, row in ipairs(M.LEVELS) do
    if math.type(row.exp) ~= 'integer' or math.type(row.level) ~= 'integer'
      or row.exp <= last_exp or row.level < last_level then
      error('pets: settings.levels row ' .. i .. ' needs a whole exp and level, both rising', 0)
    end
    last_exp, last_level = row.exp, row.level
  end
end

M.BONUS = S.bonus or {}
for _, k in ipairs({ 'per_level_pct', 'accuracy_per_level', 'max_levels' }) do
  local v = M.BONUS[k] or 0
  if math.type(v) ~= 'integer' or v < 0 then
    error('pets: settings.bonus.' .. k .. ' must be a whole number, 0 or more', 0)
  end
  M.BONUS[k] = v
end

-- ---------------------------------------------------------------- levels and the bonus

--- A monster's level, from its kind's experience value through the level table.
function M.level_of(m)
  local exp = m:level_value() or 0
  local level = M.LEVELS[1] and M.LEVELS[1].level or 1
  for _, row in ipairs(M.LEVELS) do
    if exp >= row.exp then level = row.level end
  end
  return level
end

--- The bonus a pet of `pet_level` gets with an owner of `owner_level`: nil at or above it.
function M.bonus_for(owner_level, pet_level)
  local gap = math.min(owner_level - pet_level, M.BONUS.max_levels)
  if gap <= 0 then return nil end
  local pct = gap * M.BONUS.per_level_pct
  return { hp_pct = pct, damage_pct = pct, accuracy = gap * M.BONUS.accuracy_per_level }
end

--- Works the pet's bonus out again from its owner's level (hit points keep their proportion).
function M.apply_bonus(p, m)
  m:set_bonus(M.bonus_for(p.level, M.level_of(m)))
end

-- ---------------------------------------------------------------- having a pet

--- The player's pet, or nil.
function M.pet_of(p)
  return p:pets()[1]
end

local function record(p) return sm.saved(p).pet end
local function keep(p, rec) sm.saved(p).pet = rec end

--- The pet's hit points without its bonus, as kept: its share of the maximum it had when it
--- became a pet.
local function base_hp(m, rec)
  if m.maxhp <= 0 then return m.hp end
  return math.max(1, (m.hp * rec.maxhp + m.maxhp // 2) // m.maxhp)
end

--- The pet leaves its owner and the world: "Your pet Fang leaves you."
local function leaves(p, m)
  p:tell('Your pet ' .. m.name .. ' leaves you.')
  m:despawn('left')
  keep(p, nil)
end
M.leaves = leaves

--- Makes the monster `m` the player's pet. A pet the player had leaves. False for a monster
--- someone already owns.
function M.adopt(p, m)
  if m:owner() ~= nil then return false end
  local old = M.pet_of(p)
  if old then leaves(p, old) end
  if not m:set_owner(p) then return false end
  keep(p, { monster = m.number, maxhp = m.maxhp, hp = m.hp, kills = 0, since = p.level })
  M.apply_bonus(p, m)
  return true
end

--- The kept record of the player's pet (a copy): monster, name, hp, maxhp, kills, since.
function M.record(p)
  return record(p)
end

--- Changes the kept record with `f(rec)` (nothing without a pet).
function M.update(p, f)
  if record(p) == nil then return end
  sm.saved(p):update('pet', function(rec) f(rec); return rec end)
end

-- ---------------------------------------------------------------- coming and going

-- at logoff the engine takes the pet out of the world: its hit points are kept first
sm.on('logout', function(p)
  local m = M.pet_of(p)
  if m then M.update(p, function(rec) rec.hp = base_hp(m, rec) end) end
end)

-- and at the next login it comes back beside its owner; with no room for it, the login after
sm.on('login', function(p)
  local rec = record(p)
  if rec == nil or M.pet_of(p) then return end
  local m = sm.spawn{ monster = rec.monster, owner = p, hp = rec.hp }
  if m == nil then return end
  if rec.name then m:set_display_name(rec.name) end
  M.apply_bonus(p, m)
end)

-- a pet that dies is gone for good
sm.on('pet_died', function(m, killer)
  local p = m:owner()
  if p == nil then return end
  p:tell('Your pet ' .. m.name .. ' has died.')
  keep(p, nil)
end)

-- one that outlives its owner wanders off
sm.on('owner_died', function(p, list)
  for _, m in ipairs(list) do leaves(p, m) end
end)

-- the bonus follows its owner's level
sm.on('level_changed', function(p)
  local m = M.pet_of(p)
  if m then M.apply_bonus(p, m) end
end)

-- a pet that can't follow (no room) stays where it is and catches up later
sm.on('pet_left_behind', function(m, p)
  return p ~= nil
end)

-- ---------------------------------------------------------------- fighting
--
-- A pet has no will of its own. It attacks what its owner attacks; when nothing its owner is
-- attacking is in the room, a monster attacking its owner; and when it's fighting nothing,
-- a monster attacking it. A monster it attacks may fight back: that's how a pet gets hurt.

local function here(a, b) return a.room == b.room and a.map == b.map end
local function same(a, b) return a ~= nil and b ~= nil and rawget(a, 'id') == rawget(b, 'id') end

--- A monster still in the world and in the pet's room, or nil.
local function beside(m, t)
  if t == nil or t.hp == nil or not here(t, m) then return nil end
  return t
end

--- The monster the owner is fighting, when it's beside the pet.
local function owners_target(p, m)
  local n = p.target
  return n and beside(m, sm.monster(n))
end

--- Sets the pet on `t`, unless it's on it already.
local function set_on(m, t)
  if not same(m:target(), t) then m:attack(t) end
end

-- what its owner attacks
sm.on('owner_attacks', function(p, target)
  local m = M.pet_of(p)
  if m and beside(m, target) then set_on(m, target) end
end)

-- each round its owner is attacked: the owner's own target first, else the attacker when
-- the pet is fighting nothing here
sm.on('owner_attacked', function(p, attacker)
  local m = M.pet_of(p)
  if m == nil then return end
  local t = owners_target(p, m)
  if t then
    set_on(m, t)
  elseif beside(m, m:target()) == nil and beside(m, attacker) then
    m:attack(attacker)
  end
end)

-- what attacks it, when it's fighting nothing else
sm.on('pet_attacked', function(m, attacker)
  if beside(m, m:target()) == nil and beside(m, attacker) then m:attack(attacker) end
end)

-- it turns on no player by itself: no free swing at someone walking out of the room (an evil
-- pet would bite its own owner), and it doesn't count as a monster watching a player hide
sm.on('monster_may_attack', function(m, p, why)
  if m:owner() ~= nil then return false end
end)

-- its kills are its owner's, and count on its sheet
sm.on('monster_loot', function(dead, killer, pet)
  if pet == nil or killer == nil then return end
  M.update(killer, function(rec) rec.kills = (rec.kills or 0) + 1 end)
end)

return M
