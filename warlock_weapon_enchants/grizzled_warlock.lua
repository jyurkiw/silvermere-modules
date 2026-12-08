-- The grizzled warlock (design/enchants.md): a spell shop of his own in the Arena Entrance
-- (1/203), selling the scroll of every warlock weapon enchant.
--
--   * Aiken, Silvermere's Mage Spell Shop (9), has too few free slots for the enchants'
--     scrolls beside other packs' (a full shop stops the server's start), so the enchants
--     sell here instead of there
--   * the other shops that sell them (Newhaven, the Blue Tower, the aged titan) still do

local E = sm.require('packs.warlock_weapon_enchants.enchants')

local items = {}
for _, id in ipairs(E.ALL) do items[#items + 1] = sm.id.item(id .. '_scroll') end

-- like Aiken: its prices and kind, none of its stock
sm.define.shop{ id = 'grizzled_warlock', like = E.AIKEN, name = 'The Grizzled Warlock',
  items = items }

sm.define.room{ change = E.GRIZZLED_ROOM, room_type = 'Shop',
  shopnum = sm.id.shop('grizzled_warlock'),
  -- a safe room: no fighting in the shop (Patrol was its stock flag, kept)
  flags = { 'Protected', 'Patrol' },
  desc = 'Fighters pass through this hall on their way into the arena. A grizzled warlock '
      .. 'has claimed the corner by the door, behind a battered table stacked with scrolls '
      .. 'whose seals flicker with flame, frost and lightning. He studies every weapon that '
      .. 'goes by, and offers to make it a little more dangerous, for a price.' }
