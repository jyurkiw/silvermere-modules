-- Goblin Tribesman: a wandering monster on the Old Trade Road. It has a chance to spawn in the
-- road's rooms, and in the orc hole.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_tribesman', name = 'goblin tribesman',
    desc = [[A wiry goblin in patchwork hide armor, armed with a crude spear.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 3, exp = 25, maxhp = 45, hpregen = 3, energy = 1000,
    ac = 14, dr = 1, bsdefense = 0,
    montype = 'Wanderer', genindex = 4, followpct = 40,
    attacks = {
        { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
          pct = 80, accuracy = 35, min = 2, max = 9, energy = 350 },
        { name = 'throw', verb = 'throws offal at',
          pct = 20, accuracy = 25, min = 1, max = 5, energy = 200 },
    },
    cash = { copper = 25, silver = 3 },
    arrive = '%s arrives from %s.',
    death = 'The goblin tribesman collapses into a heap and expires!',
    names = { before = { 'small', 'cowardly', 'greasy' }, keep = true },
    greeting = 'The goblin tribesman grins at you and says, "I\'ll take your coin, and your life!"',
}
