-- The Kensei, the Sword Saint (design/kensei.md): a duelist who fights with one blade and
-- spends Kai on jutsu, the sword forms of its school. This file is the class, its weapons,
-- its HELP topics, who learns which Kai powers, and the JUTSU list; the jutsu are in
-- jutsu.lua, the Mongoose's dart in mongoose.lua, the new swords and their shop in swords.lua.
--
--   * class 18: 4-8 HP a level, 200% experience, Kai-1, fighting 5, Critical 10, Dodge 25
--   * weapons: one-handed blades (tagged 'blade'), and the Newhaven club
--   * armour: leather, by the class record (studded rigid leather and lighter)

local H = sm.require('packs.help-format.help_format')
local commons = sm.require('packs.commons.commons').at_least(1)

local M = {}

M.CLASS = 18
-- the club sold in the Newhaven Weapon Shop: a new Kensei's free weapon
M.CLUB = 90

sm.define.class{
  id = 'kensei', number = M.CLASS, name = 'Kensei',
  hp = '4-8', exp = 200, magic = 'Kai-1', fighting = 5,
  -- stock refuses two-handers and shields; can_use below narrows it to blades
  weapons = 'AnyOneHand', armour = 'StuddedRigidLeather',
  abilities = {
    { name = 'Critical', value = 10 }, { name = 'Dodge', value = 25 }, { name = 'Bash', value = 0 },
  },
  titles = {
    { from = 1, title = 'Deshi' }, { from = 2, title = 'Novice Blade' },
    { from = 5, title = 'Swordsman' }, { from = 10, title = 'Kenshi' },
    { from = 15, title = 'Duelist' }, { from = 20, title = 'Blade Adept' },
    { from = 25, title = 'Iai Adept' }, { from = 30, title = 'Wandering Blade' },
    { from = 35, title = 'Blademaster' }, { from = 40, title = 'Kengo' },
    { from = 45, title = 'Sword Sage' }, { from = 50, title = 'Master of the Draw' },
    { from = 55, title = 'Edge of Heaven' }, { from = 60, title = 'Grand Kengo' },
    { from = 65, title = 'Living Blade' }, { from = 70, title = 'Sword Saint' },
  },
}

sm.define.help{
  words = 'Kensei Sword Saints',
  text = H.class_help{
    name = 'Kensei', exp = 200,
    text = {
      'Kensei are swordsmen who have given their lives to a single blade. They carry no '
        .. 'shield and want none, and they scorn the axe and the mace. Through long '
        .. 'discipline they gather Kai and spend it on jutsu, the sword forms of their '
        .. 'school, striking first and striking true.',
    },
    stats = {
      { 'HP/Level', '4-8' }, { 'Magic', 'Kai' }, { 'Combat', 'Excellent' },
      { 'Weapons', 'One-handed blades' }, { 'Armour', 'Leather' },
    },
    abilities = 'Jutsu, critical hits, dodge. (HELP JUTSU)',
  },
}

-- ---------------------------------------------------------------- who is a Kensei

function M.is_kensei(p) return p ~= nil and p.class ~= nil and p.class == M.CLASS end

-- ---------------------------------------------------------------- weapons

sm.on('can_use', function(p, item, how)
  if how ~= 'wield' or not M.is_kensei(p) then return end
  if item == M.CLUB or sm.item(item):has_tag('blade') then return end
  return 'Kensei fight with a single blade.'
end)

--- Whether `p` holds a blade (the club isn't one).
function M.has_blade(p)
  local w = p.weapon
  return w ~= nil and w ~= 0 and sm.item(w):has_tag('blade')
end

-- ---------------------------------------------------------------- the jutsu

-- Every jutsu's record name, in level order. jutsu.lua defines them; the list is here so
-- learns_power can keep them apart whichever file loads first.
M.JUTSU = {
  'quick_draw', 'lingering_mind', 'spirit_shout', 'returning_blade', 'flowing_water',
  'swallows_return', 'eight_directions', 'striking_mongoose', 'steady_breath',
  'foreseeing_eye', 'sundering_cut', 'finishing_stroke', 'no_mind', 'dancing_mongoose',
  'peerless_blade',
}

local jutsu_set = nil
--- Whether spell `n` is one of the Kensei's jutsu.
function M.is_jutsu(n)
  if jutsu_set == nil then
    jutsu_set = {}
    for _, id in ipairs(M.JUTSU) do jutsu_set[sm.id.spell(id)] = true end
  end
  return jutsu_set[n] == true
end

--- Whether `p` has spell `n` in its book.
function M.knows(p, n)
  for _, row in ipairs(p:book()) do
    if row.spell == n then return true end
  end
  return false
end

-- A Kensei learns only jutsu, and nobody else learns them.
sm.on('learns_power', function(p, spell)
  local jutsu = M.is_jutsu(spell)
  if M.is_kensei(p) then
    if not jutsu then return false end
  elseif jutsu then
    return false
  end
end)

-- JUTSU (or JUT): the powers list under the Kensei's name for it
sm.command{
  word = 'jutsu', min = 3,
  allow = M.is_kensei,
  run = function(p) commons.powers.show(p, 'jutsu') end,
}

-- ---------------------------------------------------------------- a blow's lines

--- Tells the Kensei and its room what a blow outside the round did (`p:extra_blow`'s or a
--- counter's answer) against monster `name`.
function M.blow_lines(p, name, outcome, damage, critical)
  if outcome == 'hit' then
    if critical then
      p:tell('You critically cut the ' .. name .. ' for ' .. damage .. ' damage!', 'red')
      p:say_room(p.name .. ' critically cuts the ' .. name .. ' for ' .. damage .. ' damage!')
    else
      p:tell('You cut the ' .. name .. ' for ' .. damage .. ' damage!', 'red')
      p:say_room(p.name .. ' cuts the ' .. name .. ' for ' .. damage .. ' damage!')
    end
  elseif outcome == 'dodged' then
    p:tell('The ' .. name .. ' dodges your blade!')
  elseif outcome == 'nodamage' then
    p:tell('Your blade glances off the ' .. name .. '.')
  else
    p:tell('You cut at the ' .. name .. ', but miss.')
  end
end

return M
