-- The animated bloods of the children's room (design/farm.md), and what they make of themselves when they
-- can. What the greater one does is farm/bloods.lua.
--
-- Returns { BLOOD, GREATER, MERGE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local M = {}

M.GREATER = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'greater_animated_blood', name = 'greater animated blood',
    desc = [[All the blood in the room, standing up. It is as tall as the ceiling and it can't hold any one
        shape: an arm, a horse, a row of small faces. It is coming apart, and it wants you first.]],
    gender = 'it', alignment = 'chaotic evil', undead = true,
    -- four bloods' hit points in one, and it's gone in 6 rounds
    level = 1, exp = 1000, maxhp = 200, hpregen = 0, energy = 1000,
    ac = 5, dr = 0, magicres = 40, bsdefense = 0,
    -- monsters keep to rooms of their own group, but one of the Quest group goes anywhere: it can follow you
    -- to the road. With a followpct of 100 it never wanders.
    montype = 'Quest', genindex = 0, followpct = 100, charmlvl = 999, charmres = 100,
    abilities = { { name = 'NonLiving', value = 0 } },
    attacks = {
        { name = 'crash', verb = 'crashes down on', miss_verb = 'crashes down beside',
          pct = 100, accuracy = 45, min = 20, max = 45, energy = 1000 },
    },
    arrive = '%s comes flooding in from %s!',
    death = 'The greater animated blood bursts, and it rains red. Then it is only a stain.',
    names = { before = { 'towering', 'churning', 'shuddering' }, keep = true },
}

-- Cast by a blood as it dies, on itself: a Summon there passes over whatever limits the room has. A spell's
-- target is the one of the spell it's like, and the raptor's own summoning (stock 198) is cast on itself.
local RAPTOR_SUMMON = 198
sm.define.message { id = 'merge_blood_lines', texts = {
    '', 'The %s runs together with all the others, and rises!', 'The %s runs together with all the others, and rises!',
} }
sm.define.spell {
    id = 'merge_blood', like = RAPTOR_SUMMON, name = 'merge blood', short = 'mblo',
    magic = 'Mon-0', element = 'normal', msgnum = sm.id.message('merge_blood_lines'),
    duration = 0, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Summon', value = M.GREATER } },
}
M.MERGE = sm.id.spell('merge_blood')

M.BLOOD = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'animated_blood', name = 'animated blood',
    desc = [[A puddle that has got up. It is about as high as a small child, and it walks the way one
        does when it's learning to.]],
    gender = 'it', alignment = 'chaotic evil', undead = true,
    level = 1, exp = 40, maxhp = 50, hpregen = 2, energy = 1000,
    ac = 5, dr = 0, magicres = 40, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 8, charmres = 50,
    abilities = { { name = 'NonLiving', value = 0 } },
    deathspell = M.MERGE,
    attacks = {
        { name = 'lash', verb = 'lashes', miss_verb = 'splashes at',
          pct = 100, accuracy = 35, min = 2, max = 8, energy = 500 },
    },
    arrive = '%s trickles in from %s.',
    death = 'The animated blood loses hold of itself and splashes across the boards.',
    names = { before = { 'dark', 'dripping', 'clotted' }, keep = true },
}

return M
