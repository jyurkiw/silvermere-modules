-- Murder of ravens (design/farm.md): something is wrong with the farm's ravens. The whole flock is one
-- monster, in the farmhouse's attic and the barn's loft. It has a lot of hit points and nothing to protect
-- them, hardly ever misses, and does little when it hits: it's there for their eyes (farm/afflictions.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local BLIND = sm.require('packs.old_trade_road.farm.afflictions').BLIND

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'murder_of_ravens', name = 'murder of ravens',
    desc = [[A dozen ravens that move as one, wheeling and settling without a sound. Their eyes are filmed
        over white. Every one of them is looking at yours.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 200, maxhp = 110, hpregen = 5, energy = 1000,
    ac = 5, dr = 0, magicres = 45, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 25, charmlvl = 14, charmres = 60,
    attacks = {
        -- 300 of 1000 a round, and what's left over is kept: 3 attacks, 3, and then 4
        { name = 'peck', verb = 'pecks', miss_verb = 'swirls around',
          pct = 60, accuracy = 130, min = 2, max = 5, energy = 300, hitspell = BLIND },
        { name = 'claw', verb = 'claws', miss_verb = 'flaps at',
          pct = 40, accuracy = 130, min = 2, max = 5, energy = 300, hitspell = BLIND },
    },
    arrive = '%s pours in from %s in a rush of black wings.',
    death = 'The last few ravens scatter, and the air is full of slowly falling feathers.',
    names = { before = { 'silent', 'white-eyed', 'ragged' }, keep = true },
}
