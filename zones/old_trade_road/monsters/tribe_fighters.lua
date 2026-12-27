-- The tribes' fighters on the goatpath (design/goatpath.md, section 4), by number. Each is a JSON file in monsters/tribes/.
-- janus_emblems.lua goes through this table: everyone in it wears a black horse emblem.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.GOBLIN_WARRIOR = sm.id.monster('goblin_warrior')
M.ORC_WARRIOR = sm.id.monster('orc_warrior')
M.ORC_BERSERKER = sm.id.monster('orc_berserker')

return M
