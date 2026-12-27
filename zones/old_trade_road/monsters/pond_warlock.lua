-- The boss of the pond (design/farm.md): a goblin warlock on a giant cane toad. The two of them are one
-- monster, WARLOCK, until it's beaten. Then the toad throws him, and there are two: TOAD, which is what's left
-- to kill, and THROWN, who has about a round to live. How that goes is farm/toad_rider.lua.
--
-- They're JSON files in monsters/farm/.
--
-- Returns { WARLOCK, TOAD, THROWN, BOLT }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

-- Plain damage, and a lot of it for somebody of level 8. Most of the time it fizzles (farm/toad_rider.lua).
sm.define.spell {
    id = 'pond_lightning_bolt', like = 30, name = 'lightning bolt', short = 'plbt',
    magic = 'Mon-0', element = 'lightning', minval = 25, maxval = 45, mana = 0,
    abilities = { { name = 'DamageNoArmour', value = 0 } },
}
M.BOLT = sm.id.spell('pond_lightning_bolt')

M.WARLOCK = sm.id.monster('pond_warlock')
M.TOAD = sm.id.monster('pond_toad')
M.THROWN = sm.id.monster('thrown_warlock')

return M
