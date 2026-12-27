-- The royal army's patrols round Fourways (design/trade_town.md, section 2), by number:
-- monsters/fourways/fourways_patrol.json.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.PATROL = sm.id.monster('fourways_patrol')

return M
