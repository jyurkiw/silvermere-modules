-- The goblin war-shaman, in the heart of the corn maze (design/corn_maze.md, section 9): the orc
-- war-shaman's fight without the chain lightning, for the party that has beaten the Bull. His fight,
-- his room and the way in are maze/heart.lua.
--
-- Returns { WAR_SHAMAN, ATHAME, CHEST }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- the druids' stock elemental chaos: cast at one player it's at level 0, 7 to 13
local ELEMENTAL_CHAOS = 30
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

M.WAR_SHAMAN = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_war_shaman', name = 'goblin war-shaman',
    desc = [[An ancient goblin, thin as a rake handle, in a cloak of corn husks and bull hide. Beetles walk in
        and out of the sleeves. An empty sheath hangs at his belt.]],
    gender = 'he', alignment = 'chaotic evil',
    level = 12, exp = 250, maxhp = 240, hpregen = 25, energy = 1000,
    ac = 30, dr = 2, magicres = 55, bsdefense = 0,
    -- made as the door opens, and he keeps to his room. Nobody charms him
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
    attacks = {
        { name = 'sickle', verb = 'slashes', miss_verb = 'swings a sickle at',
          pct = 100, accuracy = 85, min = 5, max = 14, energy = 500 },
    },
    spells = { { spell = ELEMENTAL_CHAOS, pct = 35 } },
    items = { { item = M.CHEST, pct = 100, uses = 1 } },
    -- no name list, so the game gives the direction first, then his name
    arrive = 'From %s, the %s creeps in, muttering.',
    death = 'The goblin war-shaman folds up like a dropped cloak, and the beetles run out of it.',
}

return M
