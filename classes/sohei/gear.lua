-- The Sohei's weapons and the two shops that sell them (design/sohei.md, "The Jade Ring
-- Armoury" and "The Traveling Wagon"). Every weapon is two-handed blunt, with no class list
-- and no backstab, a copy of the stock quarterstaff. The weapons and the shops are JSON files
-- (items/, shops/); this is the two shops' rooms, on the game's own map, where a JSON area can't
-- make one.
--
--   * the Jade Ring Armoury: a new room up from Colin's Maces (1/354), 100% markup, five
--     weapons just above Colin's own two-handers
--   * the Traveling Wagon: a new room north of the Darkwood clearing (1/2326), on the way
--     to the Blue Tower, at the Tower's 275%: eight weapons from level 10 to 30

local M = {}

M.COLINS = { map = 1, room = 354 }     -- Colin's Maces
M.CLEARING = { map = 1, room = 2326 }  -- Darkwood Forest, Small Clearing

-- the rooms: descriptions cut to the 7 lines a room shows
sm.define.room{
  id = 'jade_ring', map = M.COLINS.map, name = 'Colin\'s Maces, Upper Floor',
  desc = 'A steep stair opens into a long room under the eaves, lit by red paper lanterns. '
    .. 'Two crimson pillars hold up the roof beam, and between them a bronze incense '
    .. 'burner shaped like a crouching lion sends up a thin grey thread of smoke. Racks of '
    .. 'dark wood hold iron-shod staves, chained rods and studded clubs beneath a silk '
    .. 'banner of flowing black characters. An old merchant in a quilted blue coat works '
    .. 'the beads of a counting frame behind the counter. The stair leads back down.',
  room_type = 'Shop', shopnum = sm.id.shop('jade_ring'),
  exits = { down = M.COLINS },
}
sm.define.room{ change = M.COLINS, exits = { up = 'jade_ring' } }

sm.define.room{
  id = 'wagon', map = M.CLEARING.map, name = 'Darkwood Forest, Traveling Wagon',
  desc = 'A brightly painted wagon stands at the edge of the trees, its tall red wheels '
    .. 'sunk in the soft earth while two shaggy ponies graze nearby. Bells and strings of '
    .. 'brass coins hang from its eaves, and its side is let down on chains to make a '
    .. 'counter. Behind it, racks of staves, hammers and clubs gleam in the dim light, many '
    .. 'hung with rings of iron and bronze. A weathered merchant in a wide straw hat leans '
    .. 'on the counter, smoking a slender pipe. The clearing lies back to the south.',
  room_type = 'Shop', shopnum = sm.id.shop('wagon'),
  exits = { south = M.CLEARING },
}
sm.define.room{ change = M.CLEARING, exits = { north = 'wagon' } }

return M
