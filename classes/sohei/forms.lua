-- The Sohei's forms (design/sohei.md, "Kai and forms" and "Suggested forms"): Kai powers
-- the pack defines, invoked with INVOKE and paid in Kai, learned only by the Sohei.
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

-- the stock spells the forms copy
M.SWAN = 36       -- way of the swan: a Kai self heal
M.MANTIS = 106    -- way of the mantis: a lasting Kai self buff, no level scaling
M.PURIFY = 1268   -- purify: the Mystic's cure

-- the "next hit" charges (Ringing Staff, Typhoon) fall off unused after 30 seconds: a
-- spent charge still listed, or one a relog gives back, lasts only that long
M.CHARGE = 10

M.CLASS = 19

-- the stock spell Still Water takes off the Sohei besides poison: slow. A defined spell
-- holds each ability once (sm.define.spell merges repeats), so the other slows and the
-- confusions and stuns can't be listed beside it.
M.STILL_REMOVES = 59

M.NEED_WEAPON = 'You need a staff or club for that.'

-- each form: its record, its lines, and what it copies
local forms = {
  { id = 'bull', name = 'way of the bull', short = 'bull', level = 2, kai = 1,
    like = M.MANTIS, lasts = 60,
    desc = { 'The strength of the bull: harder blows, and', 'crits rolled twice, the best kept.' },
    cast = { 'You lower your head and call upon the strength of the bull!',
      '%s lowers their head, breathing like a charging bull.' },
    off = 'The strength of the bull leaves you.' },
  { id = 'lotus', name = 'way of the lotus', short = 'lotu', level = 3, kai = 2,
    like = M.SWAN,
    desc = { 'A moment of still meditation closes a few', 'of your wounds.' },
    cast = { 'You sink into a moment of meditation, and your wounds begin to close.',
      '%s sinks into a moment of meditation.' } },
  { id = 'ox', name = 'way of the ox', short = 'ox', level = 5, kai = 3,
    like = M.MANTIS, lasts = 60,
    abilities = { { name = 'Strength', value = 10 } },
    desc = { 'The strength of the ox: +10 Strength, for', 'the heaviest staves.' },
    cast = { 'You plant your feet and draw in the strength of the ox!',
      '%s plants their feet, as steady as an ox.' },
    off = 'The strength of the ox leaves you.' },
  { id = 'ringing_staff', name = 'way of the ringing staff', short = 'ring', level = 7,
    kai = 3, like = M.MANTIS, lasts = M.CHARGE, attack = true,
    desc = { 'Your next blow that lands rings out and', 'dazes the foe: it loses its next attack.' },
    cast = { 'The rings of your weapon begin to hum.',
      'The rings of %s\'s weapon begin to hum.' },
    off = 'The humming of your weapon fades.' },
  { id = 'mountain', name = 'way of the mountain', short = 'moun', level = 9, kai = 4,
    like = M.MANTIS, lasts = 45,
    abilities = {
      { name = 'Defence', value = 10 },
      { name = 'DamageResist', value = 2 },
      { name = 'EnergyUse', value = 110 },
    },
    desc = { 'A rooted stance: harder to hurt, but your', 'blows come slower.' },
    cast = { 'You sink into a stance as rooted as the mountain.',
      '%s sinks into a deep, rooted stance.' },
    off = 'You rise from your rooted stance.' },
  { id = 'crane', name = 'way of the crane', short = 'cran', level = 12, kai = 4,
    like = M.MANTIS, lasts = 20, attack = true,
    desc = { 'Wide, sweeping strikes: each blow that lands', 'clips a second foe for half.' },
    cast = { 'You spread your arms wide, like a crane.',
      '%s spreads their arms wide, like a crane.' },
    off = 'Your strikes narrow again.' },
  { id = 'meteor', name = 'way of the meteor', short = 'metr', level = 15, kai = 6,
    like = M.SWAN, energy = 1000, attack = true, abilities = {},
    desc = { 'You smash the ground, and shards of stone', 'strike every foe in the room.' },
    -- the lines are the cast_done hook's, one for each foe
    cast = { '', '' } },
  { id = 'iron_skin', name = 'way of the iron skin', short = 'iskn', level = 18, kai = 6,
    like = M.MANTIS, lasts = 40,
    abilities = { { name = 'DamageResist', value = 5 } },
    desc = { 'Skin like iron: +5 damage resistance, and', 'the first hit each round does half.' },
    cast = { 'Your skin hardens like iron.', '%s\'s skin takes on a dull iron sheen.' },
    off = 'Your skin softens again.' },
  { id = 'hungry_ghost', name = 'way of the hungry ghost', short = 'ghst', level = 21,
    kai = 20, like = M.SWAN, energy = 1000, attack = true, abilities = {},
    desc = { 'One blow that feeds on your foe: it takes', 'a quarter, and you heal four times that.' },
    cast = { '', '' } },
  { id = 'typhoon', name = 'way of the typhoon', short = 'typh', level = 24, kai = 6,
    like = M.MANTIS, lasts = M.CHARGE, attack = true,
    desc = { 'Your next blow that lands hurls the foe', 'out of the room.' },
    cast = { 'The wind rises around you as you wind up like a typhoon.',
      'The wind rises around %s.' },
    off = 'The wind around you dies away.' },
  { id = 'golden_bell', name = 'way of the golden bell', short = 'bell', level = 27, kai = 8,
    like = M.MANTIS, lasts = 28,
    desc = { 'A ringing ward: the next three blows that', 'land on you do half their damage.' },
    cast = { 'A golden bell rings out, and its note settles around you.',
      'A golden bell rings out around %s.' },
    off = 'The golden bell falls silent.' },
  { id = 'shaking_heavens', name = 'way of the shaking heavens', short = 'heav', level = 30,
    kai = 12, like = M.MANTIS, lasts = 28,
    desc = { 'Your crits come often, and find the worst', 'of the wound.' },
    cast = { 'You raise your weapon, and the heavens shake!',
      '%s raises their weapon, and the heavens shake!' },
    off = 'The heavens grow still.' },
  { id = 'still_water', name = 'way of the still water', short = 'stil', level = 35,
    kai = 15, like = M.PURIFY,
    desc = { 'Your mind grows still as water, and poison', 'and slowness leave you.' },
    cast = { 'Your mind grows as still as water, and your body clears.',
      '%s grows as still as water.' } },
}

M.FORMS = forms
M.ids = {}

for _, f in ipairs(forms) do
  local cast = f.id .. '_cast'
  -- a self spell's texts: the caster's, a target's, the room's
  sm.define.message{ id = cast, texts = { f.cast[1], '', f.cast[2] } }
  local abilities = {}
  for _, a in ipairs(f.abilities or {}) do abilities[#abilities + 1] = a end
  local def = {
    id = f.id, like = f.like, name = f.name, short = f.short, desc = f.desc,
    level = f.level, mana = f.kai, msgnum = sm.id.message(cast), magery = 'Kai',
  }
  if f.energy then def.energy = f.energy end
  if f.lasts then
    local off = f.id .. '_off'
    sm.define.message{ id = off, texts = { f.off, '', '' } }
    -- a form whose work is all in the hooks holds its slot with a dodge of nothing
    if #abilities == 0 then abilities[1] = { name = 'Dodge', value = 0 } end
    abilities[#abilities + 1] = { name = 'DescMsg', value = sm.id.message(off) }
    def.duration = f.lasts
    def.minval, def.maxval = 0, 0
    def.abilities = abilities
  elseif f.id == 'still_water' then
    def.abilities = {
      { name = 'CurePoison', value = 0 },
      { name = 'RemoveSpell', value = M.STILL_REMOVES },
    }
  elseif f.abilities then
    def.abilities = abilities
  end
  sm.define.spell(def)
  M.ids[f.id] = sm.id.spell(f.id)
end

local BULL, RING, CRANE = M.ids.bull, M.ids.ringing_staff, M.ids.crane
local METEOR, IRON, GHOST = M.ids.meteor, M.ids.iron_skin, M.ids.hungry_ghost
local TYPHOON, BELL, HEAVENS = M.ids.typhoon, M.ids.golden_bell, M.ids.shaking_heavens

M.ATTACK = {}
for _, f in ipairs(forms) do
  if f.attack then M.ATTACK[M.ids[f.id]] = true end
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
