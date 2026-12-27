-- The animated bloods of the children's room (design/farm.md), and what they make of themselves when they
-- can. What the greater one does is farm/bloods.lua. They're JSON files in monsters/farm/.
--
-- Returns { BLOOD, GREATER, MERGE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local M = {}

M.GREATER = sm.id.monster('greater_animated_blood')

-- Cast by a blood as it dies, on itself: a Summon there passes over whatever limits the room has. A spell's
-- target is the one of the spell it's like, and the raptor's own summoning (stock 198) is cast on itself.
local RAPTOR_SUMMON = 198
sm.define.message { id = 'merge_blood_lines', texts = {
    '', 'The %s runs together with all the others, and rises!', 'The %s runs together with all the others, and rises!',
} }
sm.define.spell {
    id = 'merge_blood', like = RAPTOR_SUMMON, name = 'merge blood', short = 'mblo',
    magic = 'Mon-0', element = 'normal', msgnum = sm.id.message('merge_blood_lines'),
    duration = 0, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Summon', value = M.GREATER } },
}
M.MERGE = sm.id.spell('merge_blood')

M.BLOOD = sm.id.monster('animated_blood')

return M
