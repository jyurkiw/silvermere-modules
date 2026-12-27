-- The scarecrow of the corn maze (design/corn_maze.md, section 10): a pile of hit points that
-- walks into other people's fights. How it does that is maze/scarecrows.lua, and what it is
-- monsters/maze/scarecrow.json. Here are its call and its critical hits.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local CROWS = sm.id.monster('murder_of_crows')

-- As the stock half-orc sentry shouts for an orc warrior (spell 593): one round in 10 (its JSON file's
-- `spells`) the scarecrow calls the crows down on whoever it's fighting, however full the room is, but not while a murder
-- of them is there.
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

local SCARECROW = sm.id.monster('scarecrow')

sm.on('fighter', function(attacker, _, a)
    if attacker.number == SCARECROW then a.crit = CRIT_PCT end
end)

return SCARECROW
