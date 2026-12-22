-- Olgam's two bulls: the Old Bull in the fenced field, and the Bull in the corn maze. bull_yard.lua
-- moves the first and maze/bull.lua the second, so their type is Lair, which never wanders by itself.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local ATHAME = sm.require('packs.old_trade_road.monsters.goblin_war_shaman').ATHAME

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
    desc = [[A hulk of muscle and rage, his hide matted with mud, blood and fermented corn. The ground
        trembles as he stumbles about, bloodshot and bellowing. The hilt of a goblin athame juts from his
        hindquarters, and every step makes him madder.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 10000, maxhp = 800, hpregen = 10, energy = 1000,
    ac = 20, dr = 1, magicres = 40, bsdefense = 0,
    -- one of him: maze/bull.lua makes him, moves him and brings him back about 8 hours after he dies
    montype = 'Lair', maxalive = 1, regenhrs = 8, followpct = 0,
    attacks = {
        { name = 'gore', verb = 'gores', miss_verb = 'lunges at',
          pct = 30, accuracy = 120, min = 6, max = 26, energy = 350,
        },
        { name = 'charge', verb = 'tramples', miss_verb = 'charges at',
          pct = 40, accuracy = 130, min = 25, max = 85, energy = 800,
        },
        { name = 'kick', verb = 'kicks', miss_verb = 'kicks out at',
          pct = 30, accuracy = 110, min = 5, max = 20, energy = 250,
        },
    },
    -- whoever kills him: it opens the heart of the maze (maze/heart.lua)
    items = { { item = ATHAME, pct = 100, uses = 1 } },
    arrive = '%s drunkenly stomps in from %s.',
    death = '',
    names = { before = { 'pissed', 'belligerant', 'riled', 'fuming' }, keep = true },
}

return M