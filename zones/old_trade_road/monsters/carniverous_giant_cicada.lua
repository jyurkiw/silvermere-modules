-- carniverous giant cicada: roams the old trade road and surrounding grasslands
-- and pastures. Basic low-level monster.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'carniverous_giant_cicada', name = 'carniverous giant cicada',
    desc = [[A massive cicada the size of a wild dog with thick mottled chitin
    protecting it's innards, and sharp mandables capable of piercing mail armor.
    Aggressive and hungry, they are a known danger in the hills west of
    Silvermere.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 25, maxhp = 32, hpregen = 2, energy = 800,
    ac = 12, dr = 1, magicres = 20, bsdefense = 0,
    montype = 'Living', genindex = 5, folowpct = 45,
    attacks = {
        {
            name = 'bite',
            verb = 'bites',
            miss_verb = 'tries to bite',
            pct = '80',
            accuracy = 20,
            min = 1,
            max = 4,
            energy = 400
        },
        {
            name = 'pounce',
            verb = 'pounces',
            miss_verb = 'tries to pounce on',
            pct = '20',
            accuracy = 22,
            min = 4,
            max = 16,
            energy = 800
        }
    },
    arrive = "%s leaps in from %s, singing and chirping with hunger!",
    death = "The giant cicada crumples to the ground!",
    names = { before = { 'mean', 'lean', 'lank' }, keep = true }
}