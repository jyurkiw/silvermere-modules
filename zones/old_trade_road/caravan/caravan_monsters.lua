-- Who goes with a trade caravan, and the gnolls and hobgoblins that come out at it (design/trade_town.md,
-- section 4), by number. Each is a JSON file in monsters/caravan/. caravan.lua sends them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
-- first: this folder comes before the road's own file, and what was there already keeps its numbers
sm.require('packs.old_trade_road.old_trade_road')

local M = {}

-- what a guard wears: the stock longsword and chainmail hauberk
M.GEAR = { sword = 64, mail = 14 }

M.WAGON = sm.id.monster('trade_wagon')
M.CROSSBOW = sm.id.monster('caravan_merchant')
M.MAGE = sm.id.monster('caravan_mage_merchant')
M.MERCHANTS = { M.CROSSBOW, M.MAGE }
M.GUARD = sm.id.monster('caravan_guard')
M.SCOUT = sm.id.monster('raiding_gnoll_scout')
M.AXEMAN = sm.id.monster('raiding_gnoll_axeman')
M.HOBGOBLIN = sm.id.monster('raiding_hobgoblin')

return M
