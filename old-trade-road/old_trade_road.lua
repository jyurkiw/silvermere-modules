-- The Old Trade Road (design/old-trade-road.md): a new map west of Silvermere.
--
--   * room 1/47, the intersection of Westwall St. and Crown St., becomes the Western Gate,
--     with a new exit west
--   * west of the gate the Old Trade Road starts, on a map of its own (18, the first map
--     the game doesn't use)
--
-- Only the gate and the road's first room so far. The rest of the road comes later.

local M = {}

-- the new map: its number is given the first time and kept in ids.lock
M.MAP = sm.id.map('old_trade_road')
M.GATE = { map = 1, room = 47 }

-- A description is one paragraph: the definition wraps it to the room's lines, and the
-- game indents it when it shows it.
sm.define.room{ change = M.GATE, name = 'Western Gate',
  desc = 'Before you stands the Western Gates of Silvermere. Smaller than the Main gates '
      .. 'across the city, they stand over ten feet high, and are made of three foot thick, '
      .. 'steel-banded hardwood. A guard tower stands north of the gate, manned by a lone '
      .. 'sentry. Westwall St. continues to the north and south, while Crown street angles '
      .. 'off to the east.',
  -- the stock exits north, south and east stay
  exits = { west = 'trade_road_1' } }

sm.define.room{ id = 'trade_road_1', map = M.MAP, name = 'The Old Trade Road',
  desc = 'The old trade road runs west from the Western Gates of Silvermere, its paving '
      .. 'stones worn smooth by generations of wagon wheels. To the east the gates stand '
      .. 'open, and the city wall stretches away to the north and south.',
  exits = { east = M.GATE } }

return M
