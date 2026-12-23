-- Half-orc mercenary: hired by the tribes for coin, on the road past the orc hole and on the goatpath
-- (design/goatpath.md, section 4). The slums' mercenary, tougher: on a par with a dark cultist.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'half_orc_mercenary', name = 'half-orc mercenary',
    desc = [[A broad half-orc in mismatched mail, with a notched axe and a purse tied where he can
        keep a hand on it. A black horse has been painted on his shield, over something else.]],
    gender = 'he', alignment = 'chaotic evil',
    level = 1, exp = 50, maxhp = 60, hpregen = 6, energy = 1000,
    ac = 20, dr = 1, magicres = 40, bsdefense = 0,
    -- Lair: he stays where he's put, and only a script walks him anywhere
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 10, charmres = 60,
    attacks = {
        { name = 'axe', verb = 'chops at', miss_verb = 'swings an axe at',
          pct = 100, accuracy = 55, min = 3, max = 12, energy = 600 },
    },
    cash = { silver = 10 },
    arrive = '%s strides in from %s.',
    death = 'The half-orc mercenary drops to his knees, looks at his purse, and falls on it.',
    names = { before = { 'scarred', 'burly', 'grinning' }, keep = true },
}
