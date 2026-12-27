-- The goblin war-shaman, in the heart of the corn maze (design/corn_maze.md, section 9): the orc
-- war-shaman's fight without the chain lightning, for the party that has beaten the Bull. His fight,
-- his room and the way in are maze/heart.lua, and he is monsters/maze/goblin_war_shaman.json.
--
-- Returns { WAR_SHAMAN, ATHAME, CHEST }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

-- a stock iron key, for one use: it opens the heart's door and is gone
local IRON_KEY = 338
-- the alder chest of the bandit keep's treasure room: opened, it gives what that one gives
local ALDER_CHEST = 974

sm.define.item {
    id = 'goblin_athame', like = IRON_KEY, name = 'goblin athame',
    desc = {
        'A long, narrow knife with a hilt of plaited corn silk and a blade of black',
        'glass. It is still warm from the bull, and it tugs in your hand like a dowsing',
        'rod, always toward the same part of the field.',
    },
}

sm.define.item {
    id = 'thorn_bound_chest', like = ALDER_CHEST, name = 'thorn-bound chest',
    desc = {
        'A farmhouse blanket chest, bound shut with dried thorn stems as thick as a',
        'thumb. The goblins have scratched teeth all along the lid. It is nearly too',
        'heavy to move, and something rattles about in it.',
    },
}

M.ATHAME = sm.id.item('goblin_athame')
M.CHEST = sm.id.item('thorn_bound_chest')

M.WAR_SHAMAN = sm.id.monster('goblin_war_shaman')

return M
