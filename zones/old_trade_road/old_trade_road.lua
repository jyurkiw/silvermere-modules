-- The Old Trade Road (design/old_trade_road.md): a new map west of Silvermere.
--
--   * room 1/47, the intersection of Westwall St. and Crown St., becomes the Western Gate,
--     with a new exit west
--   * west of the gate the Old Trade Road starts, on a map of its own (18, the first map
--     the game doesn't use)
--
-- Only the gate and the road's first room so far. The rest of the road comes later.

-- local f-str implementation
local function f(str, vars)
  return (str:gsub("{(.-)}", function(k) return vars[k] or "{"..k.."}" end))
end

-- local M data table for this module, returned at the end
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
  mongroup = 1,
  -- the stock exits north, south and east stay
  exits = { west = 'trade_road_1' } }

local N = 'north'
local NW = 'northwest'
local W = 'west'
local SW = 'southwest'
local S = 'south'
local SE = 'southeast'
local E = 'east'
local NE = 'northeast'
local U = 'up'
local D = 'down'

local BACK = { [N] = S, [S] = N, [E] = W, [W] = E,
    [NE] = SW, [SW] = NE, [NW] = SE, [SE] = NW,
    [U] = D, [D] = U
}

local road_path = { W, W, W, W,
    NW, N, N, NW, NW, W, NW,
    N, N, N, N, N, N, N, N, N,
    NW, W, W, W, NW,
    N, N, N,
    W, W, W,
    NW, NW
}

local base_room_desc = 
    ([[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the east lies the road back to the city of Silvermere and
    open fields spread out around you.]]):gsub("%s+", " ")
local base_room_exit_desc =
    ([[The road {verb} off in the distance to the {direction_out} and the {direction_in}]]):gsub("%s+", " ")

for i, direction_in in ipairs(road_path) do
    local exits = { [BACK[direction_in]] = 'trade_road_'..(i) }
    local direction_in = BACK[direction_in]
    local direction_out = direction_in
    local verb = 'stretches'

    if road_path[i + 1] then
        exits[road_path[i + 1]] = 'trade_road_'..(i + 2)
        if direction_in == road_path[i + 1] then
            verb = 'continues'
        else
            direction_out = road_path[i + 1]
            verb = 'bends'
        end
    end
    sm.define.room { id = 'trade_road_' .. (i + 1), map = M.MAP, name = 'The Old Trade Road',
        desc = base_room_desc
            ..f(
                base_room_exit_desc,
                {
                    verb = verb,
                    direction_out = direction_out,
                    direction_in = direction_in
                }
            ),
        exits = exits
    }
end