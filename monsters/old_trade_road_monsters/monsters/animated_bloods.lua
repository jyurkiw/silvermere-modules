-- The animated bloods of the children's room (zones/old_trade_road/design/farm.md), and what they make of themselves when they
-- can. What the greater one does is farm/bloods.lua. They're JSON files in monsters/farm/, and
-- the spell is spells/farm/merge_blood.json.
--
-- Returns { BLOOD, GREATER, MERGE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local M = {}

M.GREATER = sm.id.monster('greater_animated_blood')
M.MERGE = sm.id.spell('merge_blood')
M.BLOOD = sm.id.monster('animated_blood')

return M
