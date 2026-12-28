-- The orc shrine (design/orc_shrine.md): GO HOLE from the orc hole leads down to the dark entrance, and north of it is
-- the war-shaman's shrine. Its rooms are areas/orc_shrine.json, and his fight is war_shaman_fight.lua.
--
-- Returns { arrive }: how he and his bodyguards come into it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local WAR_SHAMAN = sm.id.monster('orc_war_shaman')

local M = {}

function M.arrive(texts, ctx) ctx.arrive = ctx.monster == WAR_SHAMAN and texts.shaman or texts.guard end

return M
