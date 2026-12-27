-- The supply wagon, who goes with it, and who waits for it (design/army_camp.md, section 5), by number. Each is a
-- JSON file in monsters/wagon/. wagon.lua sends them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.WAGON = sm.id.monster('supply_wagon')
M.DRIVER = sm.id.monster('supply_wagoner')
M.ESCORT = sm.id.monster('raid_soldier')     -- the raid's, monsters/raid/
M.ARCHER = sm.id.monster('supply_archer')
M.AMBUSHER = sm.id.monster('goblin_ambusher')

return M
