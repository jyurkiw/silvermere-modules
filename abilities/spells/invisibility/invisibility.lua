-- Invisibility and Mercy (design/invisibility.md): a Mage fades from view, or a Priest is
-- granted divine mercy, and monsters are half as likely to pick them when someone else is
-- there to take the hits.
--
--   * level 14, 8 mana, 3 minutes; Invisibility for the Mage class, Mercy for the Priest
--     class (magic level 3)
--   * the scrolls are free, both in the Blue Tower: Invisibility at Jorah's Mage Spells, Mercy
--     at Jorah's Priest Spells. Silvermere's own spell shops (9 and 32) have no free slot,
--     and a full shop stops the server's start
--   * a monster's roll to attack the caster is halved (under 25, not 50). When no roll
--     succeeds the monster still attacks the last player it saw, so a caster alone is
--     still attacked

local M = {}

local S = (sm.settings() or {})
if math.type(S.draw) ~= 'integer' or S.draw < 0 or S.draw > 1000 then
  error('invisibility: settings.draw must be a whole number from 0 to 1000', 0)
end

M.JORAH_MAGE = 174    -- Jorah's Mage Spells, Blue Tower
M.JORAH_PRIEST = 173  -- Jorah's Priest Spells, Blue Tower

-- the spells and their scrolls are JSON files (spells/, items/); the shops of the game's own
-- that sell them are changed here
sm.define.shop{ change = M.JORAH_MAGE, items = { sm.id.item('invisibility_scroll') } }
sm.define.shop{ change = M.JORAH_PRIEST, items = { sm.id.item('mercy_scroll') } }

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
