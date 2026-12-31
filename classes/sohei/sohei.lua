-- The Sohei, the Warrior Monk (design/sohei.md): the temple guard who wears scale, swings a
-- great two-handed staff or club, and gathers Kai to spend on the Ways of its order.
--
--   * classes/sohei.json: 7-11 HP a level, 180% experience, Kai-1, fighting 4, scalemail
--   * Critical 10 (the Ninja's), and no stealth, dodge or martial arts
--   * two-handed blunt weapons only, and no shield
--   * Kai powers of its own, the forms (forms.lua), learned only by the Sohei; it learns no
--     other class's Kai powers

local forms = sm.require('packs.sohei.forms')

local M = {}

M.CLASS = forms.CLASS
M.WEAPONS_ONLY = 'Sohei fight with two-handed staves and clubs.'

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
