-- The Sohei's forms (design/sohei.md, "Kai and forms" and "Suggested forms"): Kai powers
-- the pack defines (spells/*.json), invoked with INVOKE and paid in Kai, learned only by the Sohei.
--
--   level  form                      short  Kai  lasts (rounds of 3 s)
--     2    way of the bull           bull    1   60   +2 to +5 max damage, lucky crits
--     3    way of the lotus          lotu    2    -   heals a little, as the Swan
--     5    way of the ox             ox      3   60   +10 Strength
--     7    way of the ringing staff  ring    3   10   the next hit dazes the foe
--     9    way of the mountain       moun    4   45   +10 AC, +2 DR, 10% slower blows
--    12    way of the crane          cran    4   20   each hit clips a second foe for half
--    15    way of the meteor         metr    6    -   every foe in the room, its own roll
--    18    way of the iron skin      iskn    6   40   +5 DR, the first hit a round halved
--    21    way of the hungry ghost   ghst   20    -   one sure crit; the foe takes a quarter,
--                                                     the Sohei heals 4 times that
--    24    way of the typhoon        typh    6   10   the next hit hurls the foe out
--    27    way of the golden bell    bell    8   28   the next three hits on it halved
--    30    way of the shaking heavens heav  12   28   +15 crit, crits rolled three times
--    35    way of the still water    stil   15    -   clears poison and slow
--
-- The lasting forms are copies of Way of the Mantis (no level scaling), holding their slot
-- with a stock ability; what isn't a stock ability is in the hooks below. The instant ones
-- copy Way of the Swan (and Still Water, Purify). Attack forms need a two-handed blunt
-- weapon in hand.

local commons = sm.require('packs.commons.commons')
local walk = commons.walk

local M = {}

M.CLASS = sm.id.class('sohei')

M.NEED_WEAPON = 'You need a staff or club for that.'

-- [form] = its spell's number: spells/*.json
M.ids = {}
for _, id in ipairs{
  'bull', 'lotus', 'ox', 'ringing_staff', 'mountain',
  'crane', 'meteor', 'iron_skin', 'hungry_ghost', 'typhoon',
  'golden_bell', 'shaking_heavens', 'still_water',
} do
  M.ids[id] = sm.id.spell(id)
end

local BULL, RING, CRANE = M.ids.bull, M.ids.ringing_staff, M.ids.crane
local METEOR, IRON, GHOST = M.ids.meteor, M.ids.iron_skin, M.ids.hungry_ghost
local TYPHOON, BELL, HEAVENS = M.ids.typhoon, M.ids.golden_bell, M.ids.shaking_heavens

-- the forms that need a two-handed blunt weapon in hand
M.ATTACK = {}
for _, id in ipairs{ 'ringing_staff', 'crane', 'meteor', 'hungry_ghost', 'typhoon' } do
  M.ATTACK[M.ids[id]] = true
end

-- whether `who` (a player or monster handle) is a Sohei
local function is_sohei(who)
  return who ~= nil and who.kind_name == nil and who.class == M.CLASS
end
M.is_sohei = is_sohei

-- whether the Sohei has a two-handed blunt weapon in hand
function M.armed(p)
  return p.weapon ~= 0 and sm.item(p.weapon).weapon_type == 'TwoHandBlunt'
end

-- "a giant rat", "an orc"
local function a_name(name)
  local art = name:match('^[AEIOUaeiou]') and 'An ' or 'A '
  return art .. name
end

---------------------------------------------------------------------------------------
-- Way of the Bull: +2 maximum damage at level 2, +1 every 6 levels after, +5 from level 20
---------------------------------------------------------------------------------------

function M.bull_bonus(level)
  local l = math.min(level, 20)
  return 2 + math.max(0, l - 2) // 6
end

M.HEAVENS_CRIT = 15

sm.on('fighter', function(att, def, a, d, mv)
  if not is_sohei(att) then return end
  if att:has_spell(BULL) then a.maxdmg = a.maxdmg + M.bull_bonus(att.level) end
  if att:has_spell(HEAVENS) then a.crit = a.crit + M.HEAVENS_CRIT end
end)

-- lucky crits: twice with the Bull, three times with the Shaking Heavens. Not on the
-- Hungry Ghost's blow, a script's extra blow, which is a crit already.
commons.combat.lucky_crits(function(a, d, r)
  if r.extra or not is_sohei(a) then return nil end
  if a:has_spell(HEAVENS) then return 3 end
  if a:has_spell(BULL) then return 2 end
end)

---------------------------------------------------------------------------------------
-- The charges: Ringing Staff and Typhoon fire on the next hit while they last, once
---------------------------------------------------------------------------------------

local function charged(p, spell)
  local c = sm.session(p).charged
  return c ~= nil and c[spell] and p:has_spell(spell) ~= nil
end

local function spend(p, spell)
  local c = sm.session(p).charged
  if c then c[spell] = nil end
end

-- Typhoon: never on a pet or a boss. A boss is a monster whose kind waits more than 5
-- minutes to come back; the engine keeps that wait in whole hours (`regenhrs`), so any
-- wait at all (an hour or more) counts. A stationary monster is refused by the walk itself.
function M.unmovable(m)
  return m:owner() ~= nil or (m.regenhrs or 0) > 0
end

local TO = {
  north = 'to the north', south = 'to the south', east = 'to the east', west = 'to the west',
  northeast = 'to the northeast', northwest = 'to the northwest',
  southeast = 'to the southeast', southwest = 'to the southwest',
  up = 'upward', down = 'downward',
}
local FROM = {
  north = 'from the south', south = 'from the north', east = 'from the west',
  west = 'from the east', northeast = 'from the southwest', northwest = 'from the southeast',
  southeast = 'from the northwest', southwest = 'from the northeast',
  up = 'from below', down = 'from above',
}

-- a line to the Sohei and one to the others in the room
local function both(p, mine, theirs)
  p:tell(mine)
  p:say_room(theirs)
end

local function holds(p, name)
  local line = ('The %s staggers, but holds its ground.'):format(name)
  both(p, line, line)
end

local function hurl(p, m)
  local name = m.name
  if M.unmovable(m) then return holds(p, name) end
  walk.monster(m, 'random', { forced = true, quiet = true, on_done = function(ok, why)
    if ok then
      both(p, ('You swing like a typhoon, hurling the %s out of the room %s!'):format(
          name, TO[why] or 'away'),
        ('%s swings like a typhoon, hurling the %s out of the room %s!'):format(
          p.name, name, TO[why] or 'away'))
      if m.map ~= nil then
        sm.room.tell(m.map, m.room, ('%s comes flying in %s and crashes to the ground!'):format(
          a_name(name), FROM[why] or 'from nowhere'))
        m:knock_down(1)
      end
    elseif why == 'stationary' then
      holds(p, name)
    elseif why ~= 'gone' then
      local line = ('The %s slams into the wall and crumples to the ground!'):format(name)
      both(p, line, line)
      m:knock_down(2)
    end
  end })
end

---------------------------------------------------------------------------------------
-- The Sohei's hits: the Ringing Staff, the Crane and the Typhoon
---------------------------------------------------------------------------------------

local function second_foe(p, m)
  for _, o in ipairs(p:monsters_here()) do
    if o ~= m and o:owner() == nil and o.hp ~= nil and o.hp > 0 then return o end
  end
end

sm.on('blow', function(att, def, b, mv)
  if b.outcome ~= 'hit' then return end
  -- a hit on the Sohei: the Golden Bell, then Iron Skin
  if is_sohei(def) and att.kind_name ~= nil then
    return M.struck_by(def, att, b)
  end
  if not is_sohei(att) or def.kind_name == nil then return end
  local p, m = att, def
  if charged(p, RING) then
    spend(p, RING)
    m:stun(1)
    local name = m.name
    sm.after_blow(function()
      both(p, ('Your weapon rings like a temple bell, and the %s reels, dazed!'):format(name),
        ('%s\'s weapon rings like a temple bell, and the %s reels, dazed!'):format(p.name, name))
    end)
  end
  if p:has_spell(CRANE) and b.damage > 1 then
    local o = second_foe(p, m)
    if o then
      local half = b.damage // 2
      sm.after_blow(function()
        if o.hp == nil or p.hp == nil then return end
        local dealt = o:damage{ amount = half, by = p }
        both(p, ('Your sweeping strike clips the %s for %d damage!'):format(o.name, dealt),
          ('%s\'s sweeping strike clips the %s!'):format(p.name, o.name))
      end)
    end
  end
  if charged(p, TYPHOON) then
    spend(p, TYPHOON)
    hurl(p, m)
  end
end)

---------------------------------------------------------------------------------------
-- Hits on the Sohei: the Golden Bell (the next three halved) and Iron Skin (the first a
-- round halved)
---------------------------------------------------------------------------------------

local ROUND = 0
sm.on('round_tick', function() ROUND = ROUND + 1 end)

local function halve(n)
  return math.max(1, n // 2)
end

function M.struck_by(p, m, b)
  local s = sm.session(p)
  if p:has_spell(BELL) and (s.bell or 0) > 0 then
    b.damage = halve(b.damage)
    s.bell = s.bell - 1
    if s.bell == 0 then
      p:tell('The golden bell rings one last time, and falls silent.')
    else
      p:tell('The golden bell rings, and the blow lands softly.')
    end
  end
  if p:has_spell(IRON) and s.iron_round ~= ROUND then
    s.iron_round = ROUND
    b.damage = halve(b.damage)
  end
end

---------------------------------------------------------------------------------------
-- Invoking: the weapon check, the Hungry Ghost's foe, and what's done once a form is cast
---------------------------------------------------------------------------------------

-- the foe the Sohei was fighting when it typed INVOKE: the stock cast ends auto-combat
-- before the cast hook runs, so it's kept here first
sm.command{
  word = 'invoke', min = 3,
  allow = function(p)
    if is_sohei(p) then sm.session(p).foe = p.target end
    return false
  end,
  run = function() return false end,
}

local function foe(p)
  local n = sm.session(p).foe
  local m = n and sm.monster(n)
  if m == nil or m.map ~= p.map or m.room ~= p.room or m:owner() ~= nil then return nil end
  return m
end

-- a typed INVOKE of a form leaves the Sohei's fight going, as the Kensei's jutsu do
M.FORM = {}
for _, n in pairs(M.ids) do M.FORM[n] = true end
sm.on('keeps_combat', function(p, spell)
  if is_sohei(p) and M.FORM[spell] then return true end
end)

sm.on('cast', function(p, target, spell, c)
  if not is_sohei(p) or not M.ATTACK[spell] then return end
  if not M.armed(p) then
    p:tell(M.NEED_WEAPON)
    return false
  end
  if spell == GHOST and foe(p) == nil then
    p:tell('There is no one here for the hungry ghost to feed on.')
    return false
  end
end)

-- Way of the Meteor's damage at a level: 8-20 at 15, +1 min and +2 max every 5 levels after
function M.meteor_range(level)
  local steps = math.max(0, level - 15) // 5
  return 8 + steps, 20 + 2 * steps
end

local function meteor(p)
  local foes = sm.room.monsters(p.map, p.room)
  if #foes == 0 then
    both(p, 'You smash the ground like a meteor, but there is nothing to hit.',
      p.name .. ' smashes the ground like a meteor!')
    return
  end
  both(p, 'You smash the ground like a meteor!', p.name .. ' smashes the ground like a meteor!')
  local lo, hi = M.meteor_range(p.level)
  for _, m in ipairs(foes) do
    local name = m.name
    local dealt, died = m:damage{ amount = math.random(lo, hi), armour = true, by = p }
    local line
    if dealt > 0 then
      line = ('Sharp stone shards shred the %s for %d damage!'):format(name, dealt)
    else
      line = ('Sharp stone shards glance off the %s\'s armour.'):format(name)
    end
    both(p, line, line)
    if not died then m:anger(p) end
  end
end

-- the Hungry Ghost's blow: 95% to land, always a crit from doubled damage, the foe takes a
-- quarter, the Sohei heals four times what it took
M.GHOST = { damage_pct = 100, crit_add = 1000, hit_chance = 95, dealt_pct = 25, heal = 4 }

local function hungry_ghost(p)
  local m = foe(p)
  if m == nil then
    p:tell('The hungry ghost finds no one to feed on, and fades.')
    return
  end
  local name = m.name
  local g = M.GHOST
  local r = commons.combat.extra_blow(p, {
    target = m, damage_pct = g.damage_pct, crit_add = g.crit_add,
    hit_chance = g.hit_chance, dealt_pct = g.dealt_pct,
  })
  if r.outcome == 'hit' then
    local healed = p:heal(g.heal * r.damage)
    p:tell(('A hungry ghost howls through your weapon as it falls on the %s for %d damage! '
      .. 'You drink in %d hit points.'):format(name, r.damage, healed))
    p:say_room(('A ghostly howl rises from %s\'s weapon as it falls on the %s!'):format(
      p.name, name))
  else
    p:tell(('Your weapon falls with a hungry howl, but misses the %s.'):format(name))
    p:say_room(('%s\'s weapon falls with a hungry howl, but misses the %s.'):format(
      p.name, name))
  end
end

sm.on('cast_done', function(p, target, spell, r)
  if not is_sohei(p) or r.outcome ~= 'success' then return end
  local s = sm.session(p)
  if spell == RING or spell == TYPHOON then
    s.charged = s.charged or {}
    s.charged[spell] = true
  elseif spell == BELL then
    s.bell = 3
  elseif spell == METEOR then
    meteor(p)
  elseif spell == GHOST then
    hungry_ghost(p)
  end
end)

return M
