-- The raid's boss and the runts he calls (design/raid.md, section 2), by number: monsters/raid/. boss.lua calls
-- the runts.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.WARCHIEF = sm.id.monster('orc_warchief')
M.RUNT = sm.id.monster('orc_runt')

return M
