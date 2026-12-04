-- Invisibility and Mercy (design/invisibility.md): a Mage fades from view, or a Priest is
-- granted divine mercy, and monsters are half as likely to pick them when someone else is
-- there to take the hits.
--
--   * level 14, 8 mana, 3 minutes; Invisibility for the Mage class, Mercy for the Priest
--     class (magic level 3)
--   * the scrolls are free: Invisibility at Aiken in Silvermere, Mercy at the Holy Spell
--     Shop
--   * a monster's roll to attack the caster is halved (under 25, not 50). When no roll
--     succeeds the monster still attacks the last player it saw, so a caster alone is
--     still attacked

local M = {}

local S = (sm.settings() or {})
if math.type(S.draw) ~= 'integer' or S.draw < 0 or S.draw > 1000 then
  error('invisibility: settings.draw must be a whole number from 0 to 1000', 0)
end

-- the stock records copied and the shops
M.BLUR = 129          -- spell: the self buff the spells copy
M.BLUR_SCROLL = 373   -- item: the scroll the scrolls copy
M.AIKEN = 9           -- Mage Spell Shop, Silvermere
M.HOLY = 32           -- Holy Spell Shop

--- A self spell whose work is in the hook below, its scroll and its shop.
local function define(s)
  local lines = s.id .. '_lines'
  sm.define.message{ id = lines, texts = { s.off, '', s.on } }
  sm.define.spell{
    id = s.id, like = M.BLUR, name = s.name, short = s.short, desc = s.desc,
    level = 14, mana = 8, duration = 60, magery = s.magery, magelvl = 3,
    -- blur's dodge, of nothing, only holds the slot
    minval = 0, maxval = 0,
    abilities = { { name = 'Dodge' }, { name = 'DescMsg', value = sm.id.message(lines) } },
  }
  local scroll = s.id .. '_scroll'
  sm.define.item{
    id = scroll, like = M.BLUR_SCROLL, name = 'scroll of ' .. s.name, cost = 0,
    currency = 'Gold', abilities = { { name = 'LinkSpell', value = sm.id.spell(s.id) } },
  }
  sm.define.shop{ change = s.shop, items = { sm.id.item(scroll) } }
end

define{
  id = 'invisibility', name = 'invisibility', short = 'invi', magery = 'Mage', shop = M.AIKEN,
  desc = { 'You fade from view, and monsters look past', 'you to your companions.' },
  on = 'You fade from view.', off = 'You fade back into view.',
}

define{
  id = 'mercy', name = 'mercy', short = 'mrcy', magery = 'Priest', shop = M.HOLY,
  desc = { 'Your god shields you, and monsters turn', 'to your companions instead.' },
  on = 'You are granted divine mercy.', off = 'The divine mercy leaves you.',
}

local INVISIBILITY, MERCY = sm.id.spell('invisibility'), sm.id.spell('mercy')

--- Whether the player is under either spell.
function M.unseen(p)
  return p:has_spell(INVISIBILITY) ~= nil or p:has_spell(MERCY) ~= nil
end

sm.on('monster_choice', function(m, p)
  if M.unseen(p) then return -S.draw end
  return 0
end)

return M
