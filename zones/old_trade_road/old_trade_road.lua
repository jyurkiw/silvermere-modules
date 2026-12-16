-- The Old Trade Road (design/old_trade_road.md): a new map west of Silvermere.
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

-- A description is one paragraph, written as a long string ([[...]]): its line breaks
-- count as spaces, so the lines here needn't match the room's. The definition wraps it to
-- the room's lines, and the game indents it when it shows it.
sm.define.room{ change = M.GATE, name = 'Western Gate',
  desc = [[Before you stands the Western Gates of Silvermere. Smaller than the Main gates
    across the city, they stand over ten feet high, and are made of three foot thick,
    steel-banded hardwood. A guard tower stands north of the gate, manned by a lone
    sentry. Westwall St. continues to the north and south, while Crown street angles
    off to the east.]],
  -- the stock exits north, south and east stay
  exits = { west = 'trade_road_1' } }

sm.define.room{ id = 'trade_road_1', map = M.MAP, name = 'The Old Trade Road',
  desc = [[The old trade road runs west from the Western Gates of Silvermere, its paving
    stones worn smooth by generations of wagon wheels. To the east the gates stand
    open, and the city wall stretches away to the north and south.]],
  exits = { east = M.GATE, west = 'trade_road_2' } }

sm.define.room{ id = 'trade_road_2', map = M.MAP, name = 'The Old Trade Road',
  desc = [[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the east lies the road back to the city of Silvermere and
    open fields spread out around you. The road spreads to the east and west.]],
  room_type = 'Lair', genmonster = 50, maxmonsters = 2, regendelay = 3,
  exits = { east = 'trade_road_1', west = 'trade_road_3' } }

sm.define.room{ id = 'trade_road_3', map = M.MAP, name = 'The Old Trade Road',
  desc = [[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the east lies the road back to the city of Silvermere and
    open fields spread out around you. The road spreads to the east and west.]],
  exits = { east = 'trade_road_2', west = 'trade_road_4' } }

sm.define.room{ id = 'trade_road_4', map = M.MAP, name = 'The Old Trade Road',
  desc = [[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the east lies the road back to the city of Silvermere and
    open fields spread out around you. The road spreads to the east and west.]],
  exits = { east = 'trade_road_3', west = 'trade_road_5' } }

sm.define.room{ id = 'trade_road_5', map = M.MAP, name = 'The Old Trade Road',
  desc = [[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the east lies the road back to the city of Silvermere and
    open fields spread out around you. The road spreads to the east and west.]],
  exits = { east = 'trade_road_4', northwest = 'trade_road_6' } }

sm.define.room{ id = 'trade_road_6', map = M.MAP, name = 'The Old Trade Road',
  desc = [[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the southeast lies the road back to the city of Silvermere and
    open fields spread out around you. The road spreads to the southeast and north.]],
  exits = { southeast = 'trade_road_5', north = 'orc_hole_1' } }

-- The orc hole: an arena in the Newhaven style. Each round (5 seconds) it spawns up to
-- 2 monsters, until it holds one per player in the room (at least 2, at most 5).
M.ORC_HOLE = sm.id.room('orc_hole_1', M.MAP)
M.ORC_HOLE_MONSTERS = { 50, 6, 48, 18, 479 }  -- wild dog, orc rogue, dark goblin archer, orc sentry, half-orc sentry
M.ORC_HOLE_MIN, M.ORC_HOLE_MAX = 2, 5
M.ORC_HOLE_PER_ROUND = 2

sm.define.room{ id = 'orc_hole_1', map = M.MAP, name = 'The Old Trade Road',
  desc = [[A large sinkhole has opened up beside the road, and a small cave leads down. The
    sound of war chants echoes from within. The road returns to the south.]],
  minlevel = 0,
  maxlevel = 0, -- no stock spawns: the hook does them all
  maxmonsters = M.ORC_HOLE_MAX, -- the hook spawns up to this many
  exits = { south = 'trade_road_6' } }

-- Arena-style spawn handler: each round, spawn up to M.ORC_HOLE_PER_ROUND monsters, until the room has one per player (at least M.ORC_HOLE_MIN, at most M.ORC_HOLE_MAX).
sm.room.on('tick', { map = M.MAP, rooms = { M.ORC_HOLE }, who = 'player' }, function(ctx)
  local map, room = ctx.room.map, ctx.room.room
  local players = #sm.room.players(map, room)
  local want = math.max(M.ORC_HOLE_MIN, math.min(M.ORC_HOLE_MAX, players))
  local need = want - #sm.room.monsters(map, room)
  for _ = 1, math.min(need, M.ORC_HOLE_PER_ROUND) do
    local kind = M.ORC_HOLE_MONSTERS[math.random(#M.ORC_HOLE_MONSTERS)]
    sm.room.spawn(map, room, { monster = kind, no_delay = true })
  end
end)

return M
