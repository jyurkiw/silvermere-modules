-- The orc war-shaman: the boss of the shadowy shrine (design/orc_shrine.md), for 4 to 5
-- characters of about level 12. Built on par with the stock kobold king (#406): his hit
-- points, his damage a round and his 2250 experience (`exp` times `level`). His fight, the
-- chain lightning and the bodyguards, is war_shaman_fight.lua.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

-- the druids' stock elemental chaos: cast at one player it's at level 0, 7 to 13
local ELEMENTAL_CHAOS = 30

-- his head: Captain Janus pays for it (janus_head.lua)
sm.define.item {
    id = 'war_shaman_head', like = 486,  -- a plain thing to carry, as a hide is
    name = 'head of the orc war-shaman',
    desc = {
        'The heavy grey head of an orc, its cheeks cut with ritual scars and its tusks',
        'capped in copper. The braids still give off a faint smell of storms.',
    },
    weight = 75, cost = 0,
}

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'orc_war_shaman', name = 'orc war-shaman',
    desc = [[A huge old orc hung with bones and copper charms, his scars painted in fresh blood.
        Sparks crawl along the club in his fist.]],
    gender = 'he', alignment = 'chaotic evil',
    level = 10, exp = 225, maxhp = 250, hpregen = 25, energy = 1000,
    ac = 30, dr = 2, magicres = 55, bsdefense = 0,
    -- one of him, back an hour after he dies; he keeps to his shrine, and nobody charms him
    maxalive = 1, regenhrs = 1, followpct = 0, charmlvl = 999, charmres = 100,
    montype = 'Wanderer', genindex = 0,
    -- the macana is only his attack's name: he carries no weapon to drop
    attacks = {
        { name = 'macana', verb = 'clubs', miss_verb = 'swings his macana at',
          pct = 100, accuracy = 75, min = 5, max = 14, energy = 500 },
    },
    spells = { { spell = ELEMENTAL_CHAOS, pct = 35 } },
    items = { { item = sm.id.item('war_shaman_head'), pct = 25 } },
    -- no name list, so the game gives the direction first, then his name
    arrive = 'From %s, the %s strides in, sparks spitting from his charms.',
    death = 'The orc war-shaman crashes down across his altar, and the runes go dull.',
}
