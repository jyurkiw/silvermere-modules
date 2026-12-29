-- The corn maze's goblins (zones/old_trade_road/design/corn_maze.md, section 10), for characters of level 10 to 12. The
-- tribesman, huntsman and rustler have the farm's names and are monsters of their own: the farm's
-- keep their strength and their coins. The warlock is only here.
--
-- They're a monster group of their own, which no stock monster or room uses, so none of them
-- turns up anywhere else and none wanders out onto the farm. The huntsman and the rustler spawn
-- all over the maze (genindex 1); the tribesman and the warlock only in the camps.
--
-- They're JSON files in monsters/maze/, which name the group too.
--
-- Returns { TRIBESMAN, HUNTSMAN, RUSTLER, WARLOCK, CROWS, GROUP }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = { GROUP = 'Group30' }

M.TRIBESMAN = sm.id.monster('maze_goblin_tribesman')
M.HUNTSMAN = sm.id.monster('maze_goblin_huntsman')
M.RUSTLER = sm.id.monster('maze_goblin_rustler')
M.WARLOCK = sm.id.monster('goblin_warlock')
-- what a scarecrow calls (spells/maze/call_crows.json)
M.CROWS = sm.id.monster('murder_of_crows')

return M
