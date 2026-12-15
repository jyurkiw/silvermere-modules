-- The War Mage: the Battle-Mage corps' soldiers who drive a spell through the weapon in hand
-- instead of keeping a hand free to throw it (design/war-mage.md).
--
--   * class 16: 5-9 HP a level, 220% experience, Mage-1, fighting 4, any weapon, chainmail
--   * no shield
--   * Spellstrike: armed, a single-target attack spell in auto-combat against a monster is
--     cast first, in place of the round's first blow, then the round's blows follow

local H = sm.require('packs.help-format.help_format')

local M = {}

-- debug feeds, when the debugger pack is installed (book: The debugger); without it these
-- calls do nothing
local dbg
do
  local ok, d = pcall(sm.require, 'packs.debugger.debugger')
  if ok and type(d) == 'table' then dbg = d end
end
if dbg then
  dbg.register('war-mage', { feeds = {
    spellstrike = 'Spellstrike: triggered or refused, and the cast numbers it sets',
    gear = 'gear refused to War Mages (no shield)',
    round = 'per-round state: the critical chance cut on the blows after a cast',
  } })
end
local function log(feed, level, fmt, ...)
  if dbg then dbg.log('war-mage', feed, level, fmt, ...) end
end
local function wanted(feed) return dbg ~= nil and dbg.wanted('war-mage', feed) end

-- Spellstrike's numbers: the cast costs one blow's energy, less this much (percent)
M.SUCCESS_OFF = 10
M.FAIL_OFF = 70
-- the cast chance never goes past this
M.CAST_CAP = 98

sm.define.class{
  id = 'war_mage', number = 16, name = 'War Mage',
  hp = '5-9', exp = 220, magic = 'Mage-1', fighting = 4,
  weapons = 'All', armour = 'Chainmail',
  abilities = { { name = 'Bash', value = 0 } },
  titles = {
    { from = 1, title = 'Apprentice Recruit' },
    { from = 2, title = 'Apprentice Soldat' },
    { from = 5, title = 'Arcane Brigadier' },
    { from = 10, title = 'Runic Brigadier' },
    { from = 15, title = 'Runic Corporal' },
    { from = 20, title = 'Arcane Sergeant' },
    { from = 25, title = 'Chief Sergeant' },
    { from = 30, title = 'Arcane Adjutant' },
    { from = 35, title = 'Major Artilerist' },
    { from = 40, title = 'Arcane Aspirant' },
    { from = 45, title = 'Sub-Lieutenant' },
    { from = 50, title = 'Lieutenant' },
    { from = 55, title = 'Arcane Captain' },
    { from = 60, title = 'Commandant' },
    { from = 65, title = 'Colonel Arcane' },
    { from = 70, title = 'Arch-Colonel' },
  },
}

sm.define.help{
  words = 'War Mages',
  text = H.class_help{
    name = 'War Mages', exp = 220,
    text = {
      'The King\'s Battle-Mage corps has two halves. Warlocks keep a hand free to throw '
        .. 'their spells; War Mages hold a blade, or a greatsword in both hands, and drive the '
        .. 'spell through it at close range. They can\'t carry a shield, and their magic is '
        .. 'weaker than a warlock\'s, but they fight as well as any soldier.',
      'Spellstrike: wielding a weapon, cast a single-target attack spell at a monster in '
        .. 'combat and it goes first, in place of your first blow, costing about one blow\'s '
        .. 'energy; the rest of the round you swing as usual.',
    },
    stats = {
      { 'HP/Level', '5-9' }, { 'Magic', 'Mage-1' }, { 'Combat', 'Good' },
      { 'Weapons', 'Any' }, { 'Armour', 'Chain' },
    },
    abilities = 'Spellstrike.',
  },
}

local function is_war_mage(p)
  return p.class == sm.id.class('war_mage')
end

-- what one blow costs as a cast: a success 90% of it, a failure 30%, rounded down
function M.cast_cost(blow, success)
  local off = success and M.SUCCESS_OFF or M.FAIL_OFF
  return blow * (100 - off) // 100
end

-- a fast blow's critical bonus goes to the cast first, up to the cap; the blows keep the rest
function M.split_bonus(chance, bonus)
  local room = math.max(0, M.CAST_CAP - chance)
  local to_cast = math.min(bonus, room)
  return to_cast, bonus - to_cast
end

local SINGLE = { Single = true, Monster = true, MonsterOrSingle = true }

function M.is_spellstrike_spell(s)
  return s.name ~= nil and s.type == 'Autocombat' and SINGLE[s.target] and s.energy > 0
    and s.damages
end

-- no shield
sm.on('can_use', function(p, item, how)
  if not is_war_mage(p) then return end
  local worn = sm.item(item).worn
  if how == 'wear' and worn == 'OffHand' then
    log('gear', 'info', '%s refused %s: no shield', p.name, tostring(sm.item(item).name))
    return false
  end
  log('gear', 'trace', '%s may %s item %d (%s)', p.name, how, item, tostring(worn))
end)

-- out of mana, the fight stays melee until the player casts again
sm.command{
  word = 'cast', min = 1,
  allow = function(p)
    if is_war_mage(p) then
      if sm.session(p).melee_only then
        log('spellstrike', 'info', '%s typed CAST: Spellstrike is back', p.name)
      end
      sm.session(p).melee_only = nil
    end
    return false
  end,
  run = function() return false end,
}

-- the round's blows don't keep the part of the fast-blow bonus the cast took
sm.on('fighter', function(att, def, a, d, mv)
  local cut = att.class ~= nil and sm.session(att).crit_cut
  if cut then
    local before = a.crit
    a.crit = math.max(0, a.crit - cut)
    log('round', 'trace', '%s blow: crit %d - %d = %d (the cast took that much)', att.name, before, cut, a.crit)
  end
end)

-- Spellstrike: the auto-combat cast at a monster costs one weapon blow's energy (less a
-- tenth, or most of it for a failed cast), takes the speed bonus a fast blow would have
-- added to the critical chance, and the round goes on with the weapon on what's left
sm.on('cast', function(p, m, spell, c)
  if not is_war_mage(p) then return end
  if not c.auto or c.at ~= 'monster' or p.weapon == 0 then
    log('spellstrike', 'trace', '%s cast %d: stock (auto %s, at %s, weapon %d)', p.name, spell,
      tostring(c.auto), tostring(c.at), p.weapon)
    return
  end
  local s = sm.spell(spell)
  if not M.is_spellstrike_spell(s) then
    log('spellstrike', 'trace', '%s cast %s: stock, not a single-target attack spell', p.name,
      tostring(s.name))
    return
  end
  local st = sm.session(p)
  -- the round is melee: after a shortage, until the player casts again
  if st.melee_only then
    log('spellstrike', 'info', '%s: no Spellstrike, melee until CAST is typed', p.name)
    return false
  end
  if p.mana < s.mana then
    p:tell('You do not have enough mana to cast that spell.')
    st.melee_only = true
    log('spellstrike', 'info', '%s: mana %d < %d for %s, melee from now', p.name, p.mana, s.mana, s.name)
    return false
  end

  local to_cast = M.split_bonus(p.spellcast + s.diff, c.fast_bonus)
  local weapon = sm.item(p.weapon).name or 'weapon'
  p:tell('You channel ' .. s.name .. ' through your ' .. weapon .. '!')
  p:say_room(p.name .. ' channels ' .. s.name .. ' through ' .. p.his .. ' ' .. weapon .. '!')

  c.chance_add = c.chance_add + to_cast
  c.energy = M.cast_cost(c.blow_energy, true)
  c.energy_if_failed = M.cast_cost(c.blow_energy, false)
  c.then_melee = true
  -- the bonus the cast took doesn't also go on the blows after it
  st.crit_cut = to_cast > 0 and to_cast or nil
  log('spellstrike', 'info', '%s channels %s at %s: energy %d (failed %d) of a %d blow', p.name,
    s.name, tostring(m and m.name), c.energy, c.energy_if_failed, c.blow_energy)
  if wanted('spellstrike') then
    log('spellstrike', 'trace', 'chance %d + diff %d, fast bonus %d: %d to the cast, %d to the blows',
      p.spellcast, s.diff, c.fast_bonus, to_cast, c.fast_bonus - to_cast)
  end
end)

-- the crit cut lasts the round of the cast
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if is_war_mage(p) and sm.session(p).crit_cut then
      log('round', 'trace', '%s: crit cut of %d cleared', p.name, sm.session(p).crit_cut)
      sm.session(p).crit_cut = nil
    end
  end
end)

return M
