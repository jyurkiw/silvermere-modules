-- The goblin war-shaman, in the heart of the corn maze (design/corn_maze.md, section 9): the orc
-- war-shaman's fight without the chain lightning, for the party that has beaten the Bull. His fight,
-- his room and the way in are maze/heart.lua, and he is monsters/maze/goblin_war_shaman.json.
--
-- Returns { WAR_SHAMAN, ATHAME, CHEST }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.ATHAME = sm.id.item('goblin_athame')
M.CHEST = sm.id.item('thorn_bound_chest')
M.WAR_SHAMAN = sm.id.monster('goblin_war_shaman')

return M
