-- Olgam Bull: the Olgam's old bull, in the fenced field (the other one wanders around the corn
-- maze). bull_yard.lua moves him, so his type is Lair, which never wanders by itself.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

M.bull = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'old_bull', name = 'Old Bull',
    desc = [[A hulking mass of muscle and rage, its hide matted with mud and blood. Its eyes burn like embers, and the air
        thrums with the low growl of a beast deeply angered. The ground trembles faintly where it stamps, its horns jagged
        as broken glass.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 1200, maxhp = 240, hpregen = 30, energy = 1000,
    ac = 45, dr = 2, magicres = 60, bsdefense = 0,
    montype = 'Lair', followpct = 0,
    attacks = {
        { name = 'gore', verb = 'gores', miss_verb = 'lunges at',
          pct = 40, accuracy = 140, min = 4, max = 16, energy = 350,
        },
        { name = 'charge', verb = 'tramples', miss_verb = 'charges at',
          pct = 40, accuracy = 170, min = 12, max = 70, energy = 800,
        },
        { name = 'kick', verb = 'kicks', miss_verb = 'kicks out at',
          pct = 20, accuracy = 110, min = 4, max = 12, energy = 200,
        },
    },
    arrive = '%s stomps in from %s.',
    death = '',
    names = { before = { 'angry', 'furious', 'irate', 'enraged', 'wrathful' }, keep = true },
}

M.drunk_bull = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'young_bull', name = 'Bull',
    desc = [[A hulking mass of muscle and rage, its hide matted with mud, blood, and the reminants of fermented corn. Its eyes burn
        bloodshot, and the air thrums with the low growl of a beast deeply angered. The ground trembles faintly as it stumbles about,
        imppervious to pain.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 1500, maxhp = 275, hpregen = 30, energy = 1000,
    ac = 35, dr = 6, magicres = 40, bsdefense = 0,
    montype = 'Wanderer',
    attacks = {
        { name = 'gore', verb = 'gores', miss_verb = 'lunges at',
          pct = 20, accuracy = 110, min = 4, max = 22, energy = 350,
        },
        { name = 'charge', verb = 'tramples', miss_verb = 'charges at',
          pct = 50, accuracy = 60, min = 40, max = 120, energy = 800,
        },
        { name = 'kick', verb = 'kicks', miss_verb = 'kicks out at',
          pct = 30, accuracy = 90, min = 4, max = 18, energy = 200,
        },
    },
    arrive = '%s drunkenly stomps in from %s.',
    death = '',
    names = { before = { 'pissed', 'belligerant', 'riled', 'fuming' }, keep = true },
}

return M