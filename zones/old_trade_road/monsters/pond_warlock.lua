-- The boss of the pond (design/farm.md): a goblin warlock on a giant cane toad. The two of them are one
-- monster, WARLOCK, until it's beaten. Then the toad throws him, and there are two: TOAD, which is what's left
-- to kill, and THROWN, who has about a round to live. How that goes is farm/toad_rider.lua.
--
-- They're JSON files in monsters/farm/, and his bolt is in spells/farm/.
--
-- Returns { WARLOCK, TOAD, THROWN, BOLT }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.BOLT = sm.id.spell('pond_lightning_bolt')

M.WARLOCK = sm.id.monster('pond_warlock')
M.TOAD = sm.id.monster('pond_toad')
M.THROWN = sm.id.monster('thrown_warlock')

return M
