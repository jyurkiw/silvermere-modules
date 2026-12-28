-- The pond of the ruined farmstead (design/farm.md): a track north from the farm's path, just before the barn,
-- along the outside of the pasture's west fence, and at the end of it an old cattle pond, northwest of the
-- pasture. In the middle of it is the goblin bog warlock (farm/toad_rider.lua).
--
-- The outline and the cells are drawn below, north up. The track comes in at 6,0. That cell lies 6 rooms east
-- of the pond's west edge and 5 north of the farm's path, so the pond passes over the pasture's northwest corner
-- (its top row is 8 north of the path) without touching it: nothing east of 7 is lower than y 4.
--
--   y 10  . . . . . o . . . .
--   y 9   . . o o o o o o . .
--   y 8   o o o ~ ~ o o o o .      ~ a hole: open water, too deep
--   y 7   o o o o o o ~ o o o      W the warlock
--   y 6   o o ~ o o o o ~ o o
--   y 5   o ~ o o W o o o o o
--   y 4   o o o o o o ~ o . .
--   y 3   o o ~ o o o o . . .
--   y 2   . o o o o ~ o . . .
--   y 1   . . o o o o o . . .
--   y 0   . . . o o o o . . .
--
-- The rooms are areas/pond.json. Water is a place with no room.
--
-- Returns { TOADS, ready(), no_fight() }: the cells of the dens of toads, and whether the warlock may come, for the
-- JSON.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local rider = sm.require('packs.old_trade_road.farm.toad_rider')

local MAP = sm.id.map('old_trade_road')
local ID = 'olgam_pond_%d_%d'

local M = {}

-- where the poison toads live
M.TOADS = { '5,1', '1,3', '8,7', '3,9' }

function M.no_fight() return not rider.busy() end

function M.ready() rider.ready(sm.id.room(ID:format(4, 5), MAP)) end

return M
