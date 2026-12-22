-- The scarecrow of the corn maze (design/corn_maze.md, section 10): a pile of hit points that
-- walks into other people's fights. How it does that is maze/scarecrows.lua.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local GROUP = sm.require('packs.old_trade_road.monsters.maze_goblins').GROUP

-- Its chance of a critical hit on each blow. Every monster's is 0 in the stock game.
local CRIT_PCT = 25

local SCARECROW = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'scarecrow', name = 'scarecrow',
    desc = [[A man of rotten straw in a dead farmer's coat, hung on nothing. It turns its sacking face to
        you, and lurches.]],
    gender = 'it', alignment = 'neutral evil',
    level = 9, exp = 50, maxhp = 200, hpregen = 5, energy = 1000,
    ac = 10, dr = 0, bsdefense = 0,
    -- spawns all over the maze with the huntsman and the rustler
    montype = GROUP, genindex = 1, followpct = 0,
    -- as golems have: nothing alive to poison or charm, and nothing undead to turn
    abilities = { { name = 'NonLiving', value = 0 } },
    attacks = {
        { name = 'claw', verb = 'rakes', miss_verb = 'flails a sleeve at',
          pct = 60, accuracy = 75, min = 3, max = 9, energy = 300 },
        { name = 'pole', verb = 'bludgeons', miss_verb = 'swings its broken pole at',
          pct = 40, accuracy = 75, min = 4, max = 10, energy = 600 },
    },
    arrive = '%s lurches in from %s, shedding straw.',
    death = 'The scarecrow bursts, and there is nothing inside the coat but straw and beetles.',
    names = { before = { 'rotten', 'sagging', 'moth-eaten' }, keep = true },
}

sm.on('fighter', function(attacker, _, a)
    if attacker.number == SCARECROW then a.crit = CRIT_PCT end
end)

return SCARECROW
