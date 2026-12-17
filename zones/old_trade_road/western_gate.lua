-- The Western Gate (design/old_trade_road.md): room 1/47, the intersection of Westwall St. and
-- Crown St., becomes Silvermere's Western Gate, and the Old Trade Road starts west of it. A
-- squad of the royal army holds it.
--
-- Returns add(road): adds the gate to the road's graph, as 'gate'. old_trade_road.lua calls it
-- before the road, which starts from the gate.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local SOLDIER = sm.require('packs.old_trade_road.monsters.royal_army_soldier')
local ARCHER = sm.require('packs.old_trade_road.monsters.royal_army_archer')
local ENGINEER = sm.require('packs.old_trade_road.monsters.royal_army_engineer')
local WITCHUNTER = sm.require('packs.old_trade_road.monsters.royal_army_witchunter')

return function(road)
    -- The gate is a stock room, so it joins the graph by its map and number, and define changes
    -- it (its name, its description, its new exit west) rather than making it. Its stock exits
    -- north, south and east stay.
    --
    -- A description is one paragraph, written as a long string ([[...]]): its line breaks
    -- count as spaces, so the lines here needn't match the room's. The definition wraps it to
    -- the room's lines, and the game indents it when it shows it.
    rb.existing(road, 'gate', { map = 1, room = 47 }, { name = 'Western Gate',
        desc = [[Before you stands the Western Gates of Silvermere. Smaller than the Main gates
            across the city, they stand over ten feet high, and are made of three foot thick,
            steel-banded hardwood. A guard tower stands north of the gate, manned by a lone
            sentry. Westwall St. continues to the north and south, while Crown street angles
            off to the east.]],
        -- six of the royal army while a player is here, all in the first round
        spawn = rb.lair{
            type = 'arena-spawn',
            group = 'Wanderer',
            monsters = { SOLDIER, ARCHER, ENGINEER, WITCHUNTER },
            min = 6, max = 6, per_round = 6,
            regendelay = 10 }
        })
end
