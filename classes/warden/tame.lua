-- The Warden's taming (design/warden.md, "Taming"):
--
--   TAME <monster>    make a beast your pet, in place of your attacks this round
--
-- Only a listed beast at or below your level can be tamed; one above it, or not on the list,
-- ignores you and isn't angered. The attempt is rolled: success makes it your pet through
-- the pets pack (any pet you had leaves), failure angers it. The list and the odds are
-- pack.toml's [settings]. An attempt takes the round, as a spell does: no swings, and no
-- cast by hand, in the same round.

local pets = sm.require('packs.pets.pets')
local warden = sm.require('packs.warden.warden')

local M = {}

local S = sm.settings()

M.TAMEABLE = {}
for i, name in ipairs(S.tameable or {}) do
  if type(name) ~= 'string' then
    error('warden: settings.tameable entry ' .. i .. ' must be a monster name', 0)
  end
  M.TAMEABLE[name:lower()] = true
end

M.ODDS = S.odds or {}
for _, k in ipairs({ 'base_pct', 'per_level_pct', 'max_pct' }) do
  local v = M.ODDS[k]
  if math.type(v) ~= 'integer' or v < 0 or v > 100 then
    error('warden: settings.odds.' .. k .. ' must be a whole number from 0 to 100', 0)
  end
end

-- charm level 999 and above: the stock rules say never
M.NEVER_CHARMED = 999

sm.define.help{
  words = 'Taming',
  text = table.concat({
    'TAME <monster> offers a beast your friendship, in place of your attacks this round.',
    'Only some beasts can be tamed, and only at or below your level. The further below',
    'you it is, the likelier it accepts. One that accepts becomes your companion, and',
    'any companion you had leaves you. One that refuses attacks you.',
    '',
    'See HELP COMPANION for what a companion does.',
  }, '\n'),
}

--- The chance, in percent, that a monster of `monster_level` accepts a Warden of `level`;
--- nil above the Warden's level.
function M.chance(level, monster_level)
  if monster_level > level then return nil end
  local pct = M.ODDS.base_pct + M.ODDS.per_level_pct * (level - monster_level)
  return math.min(pct, M.ODDS.max_pct)
end

--- Whether the monster is a beast a Warden may tame at all.
function M.tameable(m)
  return M.TAMEABLE[m.kind_name:lower()] == true and (m.charm_level or 0) < M.NEVER_CHARMED
end

local function id_of(h) return h and rawget(h, 'id') end

--- Whether the monster is in someone else's fight: a pet, a player other than `p` fighting
--- it, or a fight with another player's pet.
function M.busy(p, m)
  if m:owner() ~= nil then return true end
  local mid = id_of(m)
  for _, q in ipairs(sm.players()) do
    if id_of(q) ~= id_of(p) and q.target == mid then return true end
  end
  local t = m:target()
  if t ~= nil and t:owner() ~= nil then return true end
  for _, x in ipairs(p:monsters_here()) do
    if id_of(x:target()) == mid and x:owner() ~= nil and id_of(x:owner()) ~= id_of(p) then
      return true
    end
  end
  return false
end

local function matches(m, word)
  local name = (m.name or ''):lower()
  if name:sub(1, #word) == word then return true end
  for w in name:gmatch('%S+') do
    if w:sub(1, #word) == word then return true end
  end
  return false
end

--- The monster here whose name, or a word of it, starts with `word`: a wild one first, as
--- ATTACK passes over pets, else a pet (which is in no state to listen).
local function find_here(p, word)
  word = word:lower()
  local pet
  for _, m in ipairs(p:monsters_here()) do
    if matches(m, word) then
      if m:owner() == nil then return m end
      pet = pet or m
    end
  end
  return pet
end

local function the(m) return 'The ' .. m.name end

-- a tame takes the round: the swings of the round after it are skipped
local function tried(p) return sm.session(p).tamed end

sm.on('swing', function(p, m, n)
  if n == 1 and warden.is_warden(p) and tried(p) then return false end
end)

-- a spell takes the round too: no cast after a tame, and no tame after a cast by hand
sm.on('cast', function(p, m, spell, c)
  if not warden.is_warden(p) then return end
  if tried(p) then
    if not c.auto then p:tell('You have already spent this round taming.') end
    return false
  end
  if not c.auto then sm.session(p).cast = true end
end)

sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if warden.is_warden(p) then
      local st = sm.session(p)
      st.tamed, st.cast = nil, nil
    end
  end
end)

sm.command{
  word = 'tame', min = 4,
  allow = warden.is_warden,
  run = function(p, words, rest)
    if rest == '' then p:tell('Tame what?') return true end
    local m = find_here(p, rest)
    if m == nil then p:tell("You don't see " .. rest .. ' here.') return true end
    if tried(p) then
      p:tell('You have already tried this round.')
      return true
    end
    if sm.session(p).cast then
      p:tell('You have already cast a spell this round.')
      return true
    end
    if M.busy(p, m) then
      p:tell(the(m) .. ' is in no state to listen.')
      return true
    end
    local chance = M.tameable(m) and M.chance(p.level, pets.level_of(m))
    if not chance then
      -- costs nothing, and it isn't angered
      p:tell(the(m) .. ' ignores your offer of friendship.', 'red')
      return true
    end
    sm.session(p).tamed = true
    local name = m.name
    if math.random(1, 100) <= chance and pets.adopt(p, m) then
      p:tell('The ' .. name .. ' accepts your friendship.')
      p:say_room('The ' .. name .. ' accepts ' .. p.name .. "'s friendship.")
    else
      p:tell('The ' .. name .. ' snarls and attacks you!')
      p:say_room('The ' .. name .. ' snarls and attacks ' .. p.name .. '!')
      m:anger(p)
    end
    return true
  end,
}

return M
