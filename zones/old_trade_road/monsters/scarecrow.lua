-- The scarecrow of the corn maze (design/corn_maze.md, section 10): a pile of hit points that
-- walks into other people's fights. How it does that is maze/scarecrows.lua.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local GROUP = sm.require('packs.old_trade_road.monsters.maze_goblins').GROUP
local CROWS = sm.require('packs.old_trade_road.monsters.murder_of_crows')

-- As the stock half-orc sentry shouts for an orc warrior (spell 593): one round in 10 the scarecrow calls the
-- crows down on whoever it's fighting, however full the room is, but not while a murder of them is there.
local CALL_PCT = 10
sm.define.message { id = 'call_crows_lines', texts = {
    '', 'The %s throws up its arms, and the sky answers!', 'The %s throws up its arms, and the sky answers!',
} }
sm.define.spell {
    id = 'call_crows', like = 30, name = 'call crows', short = 'crow',
    magic = 'Mon-0', element = 'normal', msgnum = sm.id.message('call_crows_lines'),
    minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Summon', value = CROWS }, { name = 'NonMagical', value = 0 } },
}
local CALL = sm.id.spell('call_crows')
sm.on('monster_cast', function(m, _, spell)
    if spell ~= CALL then return end
    for _, other in ipairs(sm.room.monsters(m.map, m.room)) do
        if other.number == CROWS then return false end
    end
end)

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
    spells = { { spell = CALL, pct = CALL_PCT } },
    arrive = '%s lurches in from %s, shedding straw.',
    death = 'The scarecrow bursts, and there is nothing inside the coat but straw and beetles.',
    names = { before = { 'rotten', 'sagging', 'moth-eaten' }, keep = true },
}

sm.on('fighter', function(attacker, _, a)
    if attacker.number == SCARECROW then a.crit = CRIT_PCT end
end)

return SCARECROW
