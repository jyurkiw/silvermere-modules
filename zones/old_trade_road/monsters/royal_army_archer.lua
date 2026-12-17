-- Royal Army Archer: one of the squad guarding the Western Bridge. A stock Guard, Lawful Good,
-- as the soldier is (royal_army_soldier.lua), with the soldier's numbers but a bow: its attack
-- lines fire arrows.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'royal_army_archer', name = 'royal army archer',
    desc = [[A royal army archer in a leather jerkin, a longbow in hand and a quiver at the hip.]],
    gender = 'she', alignment = 'lawful good',
    level = 1, exp = 35, maxhp = 46, hpregen = 4, energy = 1000,
    ac = 15, dr = 1, magicres = 40, bsdefense = 0,
    montype = 'Guard', genindex = 0, followpct = 0,
    attacks = {
        { name = 'arrow', verb = 'fires an arrow into', miss_verb = 'fires an arrow at',
          pct = 80, accuracy = 50, min = 2, max = 12, energy = 750 },
        { name = 'volley', verb = 'looses two arrows into', miss_verb = 'looses two arrows at',
          pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000 },
    },
    arrive = '%s strides in from %s, bow in hand.',
    death = 'The royal army archer crumples, her bow falling from her hands.',
    names = { before = { 'keen-eyed', 'young', 'steady' }, keep = true },
    greeting = 'The archer glances up from her bowstring. "Mind the loose planks."',
}
