-- Olgam's two bulls, by number: the Old Bull in the fenced field, which bull_yard.lua moves
-- (monsters/farm/old_bull.json), and the Bull in the corn maze, maze/bull.lua's (monsters/maze/young_bull.json).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.bull = sm.id.monster('old_bull')
M.drunk_bull = sm.id.monster('young_bull')

return M
