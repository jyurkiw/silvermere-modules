-- The Sohei, the Warrior Monk (design/sohei.md): the temple guard who wears scale, swings a
-- great two-handed staff or club, and gathers Kai to spend on the Ways of its order.
--
--   * class 19: 7-11 HP a level, 180% experience, Kai-1, fighting 4, scalemail
--   * Critical 10 (the Ninja's), and no stealth, dodge or martial arts
--   * two-handed blunt weapons only, and no shield
--   * Kai powers of its own, the forms (forms.lua), learned only by the Sohei; it learns no
--     other class's Kai powers

local H = sm.require('packs.help-format.help_format')
local forms = sm.require('packs.sohei.forms')

local M = {}

M.CLASS = forms.CLASS
M.WEAPONS_ONLY = 'Sohei fight with two-handed staves and clubs.'

sm.define.class{
  id = 'sohei', number = M.CLASS, name = 'Sohei',
  hp = '7-11', exp = 180, magic = 'Kai-1', fighting = 4,
  weapons = 'All', armour = 'Scalemail',
  abilities = { { name = 'Critical', value = 10 }, { name = 'Bash', value = 0 } },
  titles = {
    { from = 1, title = 'Acolyte' },
    { from = 2, title = 'Temple Guard' },
    { from = 5, title = 'Gate Warden' },
    { from = 10, title = 'Iron Novice' },
    { from = 15, title = 'Warrior Monk' },
    { from = 20, title = 'Staff Brother' },
    { from = 25, title = 'Temple Defender' },
    { from = 30, title = 'Mountain Guard' },
    { from = 35, title = 'Iron Monk' },
    { from = 40, title = 'Temple Champion' },
    { from = 45, title = 'Abbot\'s Fist' },
    { from = 50, title = 'Warden of the Gate' },
    { from = 55, title = 'Mountain Abbot' },
    { from = 60, title = 'Iron Abbot' },
    { from = 65, title = 'Grand Sohei' },
    { from = 70, title = 'Warrior Saint' },
  },
}

sm.define.help{
  -- not "Warrior Monk": HELP WARRIOR is the stock Warrior's
  words = 'Sohei',
  text = H.class_help{
    name = 'Sohei', exp = 180,
    text = {
      'Sohei are the warrior monks of the mountain temples, sworn to guard their gates '
        .. 'with staff and club. They wear heavy scale beneath their robes and fight with '
        .. 'great two-handed weapons, and through meditation they gather Kai and spend it '
        .. 'on the Ways of their order. A Sohei\'s blows are few but terrible.',
    },
    stats = {
      { 'HP/Level', '7-11' }, { 'Magic', 'Kai' }, { 'Combat', 'Good' },
      { 'Weapons', 'Two-handed blunt' }, { 'Armour', 'Scale' },
    },
    abilities = 'Kai powers, critical hits.',
  },
}

local is_sohei = forms.is_sohei

-- two-handed blunt weapons only, and no shield beside them
sm.on('can_use', function(p, item, how)
  if not is_sohei(p) then return end
  local it = sm.item(item)
  if how == 'wield' and it.weapon_type ~= 'TwoHandBlunt' then return M.WEAPONS_ONLY end
  if how == 'wear' and it.worn == 'OffHand' then return false end
end)

-- the forms are the Sohei's alone, and the Sohei learns no other Kai power
local OWN = {}
for _, n in pairs(forms.ids) do OWN[n] = true end

sm.on('learns_power', function(p, spell)
  if is_sohei(p) then
    if not OWN[spell] then return false end
  elseif OWN[spell] then
    return false
  end
end)

return M
