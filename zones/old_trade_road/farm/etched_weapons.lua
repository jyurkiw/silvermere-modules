-- What the toad has swallowed (design/farm.md): six fine weapons, magical, one of which the monstrous cane toad
-- leaves behind (farm/toad_rider.lua). They're JSON files in items/etched/.
--
-- Returns the items' numbers, in a list.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}
for i, weapon in ipairs({ 'broadsword', 'longsword', 'mace', 'battle_hammer', 'battle_axe', 'handaxe' }) do
    M[i] = sm.id.item('etched_' .. weapon)
end
return M
