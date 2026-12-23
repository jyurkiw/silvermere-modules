-- Goblin stalker (design/goatpath.md, section 4): the one that roams the goatpath. stalkers.lua walks it
-- about and gives it its backstab.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_stalker', name = 'goblin stalker',
    desc = [[A long, thin goblin in rags the colour of the rocks, with pitch on its knives so that they don't
        shine. You could swear that it wasn't there a moment ago.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 155, maxhp = 70, hpregen = 7, energy = 1000,
    ac = 25, dr = 1, magicres = 45, bsdefense = 0,
    -- Lair: only stalkers.lua moves it, but for following someone who runs
    montype = 'Lair', genindex = 0, followpct = 50, charmlvl = 13, charmres = 65,
    attacks = {
        { name = 'knives', verb = 'cuts', miss_verb = 'cuts at',
          pct = 100, accuracy = 70, min = 3, max = 11, energy = 500 },
    },
    cash = { silver = 25, gold = 3 },
    arrive = '%s slips in from %s.',
    death = 'The goblin stalker folds up without a sound.',
    names = { before = { 'thin', 'grey', 'silent' }, keep = true },
}
