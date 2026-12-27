-- The corn maze's goblins (design/corn_maze.md, section 10), for characters of level 10 to 12. The
-- tribesman, huntsman and rustler have the farm's names and are monsters of their own: the farm's
-- keep their strength and their coins. The warlock is only here.
--
-- They're a monster group of their own, which no stock monster or room uses, so none of them
-- turns up anywhere else and none wanders out onto the farm. The huntsman and the rustler spawn
-- all over the maze (genindex 1); the tribesman and the warlock only in the camps.
--
-- They're JSON files in monsters/maze/, which name the group too.
--
-- Returns { TRIBESMAN, HUNTSMAN, RUSTLER, WARLOCK, GROUP }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = { GROUP = 'Group30' }

M.TRIBESMAN = sm.id.monster('maze_goblin_tribesman')
M.HUNTSMAN = sm.id.monster('maze_goblin_huntsman')
M.RUSTLER = sm.id.monster('maze_goblin_rustler')

-- The mage's stock lightning bolt at about level 10. A monster's listed spell is cast at one player
-- at level 0, which would make the stock one much weaker, so this is a copy with the damage in it:
-- 16 to 32, changed by the target's magic resistance (DamageArmour) as the stock one is.
local MAGIC_MISSILE = 1
sm.define.spell {
    id = 'warlock_lightning_bolt', like = MAGIC_MISSILE, name = 'lightning bolt', short = 'wlbt',
    magic = 'Mon-0', element = 'lightning', minval = 16, maxval = 32, mana = 0,
    abilities = { { name = 'DamageArmour', value = 0 } },
}

M.WARLOCK = sm.id.monster('goblin_warlock')

return M
