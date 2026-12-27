-- The people of Fourways (design/trade_town.md, section 3), by number. Each is a JSON file in monsters/fourways/.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.GUARD = sm.id.monster('fourways_guard')
M.CAPTAIN = sm.id.monster('fourways_captain')
M.TOWNSMAN = sm.id.monster('fourways_townsman')
M.TOWNSWOMAN = sm.id.monster('fourways_townswoman')
M.OSTLER = sm.id.monster('fourways_ostler')
M.CHANDLER = sm.id.monster('fourways_chandler')
M.WIZARD = sm.id.monster('fourways_wizard')
M.INNKEEPER = sm.id.monster('fourways_innkeeper')
M.BANKER = sm.id.monster('fourways_banker')
M.HEALER = sm.id.monster('fourways_healer')
M.TANNER = sm.id.monster('fourways_tanner')
M.SMITH = sm.id.monster('fourways_smith')
M.STOREKEEPER = sm.id.monster('fourways_storekeeper')
M.GUILDMASTER = sm.id.monster('fourways_guildmaster')
M.YARDMASTER = sm.id.monster('fourways_yardmaster')

return M
