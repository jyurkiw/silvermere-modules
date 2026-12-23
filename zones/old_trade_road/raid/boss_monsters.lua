-- The raid's boss and the runts he calls (design/raid.md, section 2). He's a plain fight with a great many
-- hit points; getting to him is the hard part. boss.lua calls the runts.
--
-- Returns { WARCHIEF, RUNT }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local CHEST = sm.require('packs.old_trade_road.raid.spoils').CHEST

local M = {}

M.WARCHIEF = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'orc_warchief', name = 'orc warchief',
    desc = [[He's the biggest orc you have ever seen, in plate taken from three different knights. He leans on
        a long-hafted axe beneath the black horse, and he isn't going anywhere.]],
    gender = 'he', alignment = 'chaotic evil',
    level = 1, exp = 3000, maxhp = 1500, hpregen = 15, energy = 1000,
    ac = 35, dr = 3, magicres = 60, bsdefense = 20,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
    attacks = {
        { name = 'axe', verb = 'hews', miss_verb = 'swings a great axe at',
          pct = 80, accuracy = 85, min = 5, max = 18, energy = 500 },
        { name = 'cleave', verb = 'cleaves', miss_verb = 'brings a great axe down at',
          pct = 20, accuracy = 80, min = 10, max = 28, energy = 500 },
    },
    items = { { item = CHEST, pct = 100 } },
    arrive = '%s strides in from %s.',
    death = 'The orc warchief sinks to his knees beneath his banner, and the camp falls silent.',
}

M.RUNT = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'orc_runt', name = 'orc runt',
    desc = [[A skinny young orc with a borrowed spear, who came because he was shouted for.]],
    gender = 'he', alignment = 'chaotic evil',
    level = 1, exp = 15, maxhp = 25, hpregen = 2, energy = 1000,
    ac = 10, dr = 0, magicres = 20, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 5, charmres = 40,
    attacks = {
        { name = 'spear', verb = 'pokes', miss_verb = 'pokes a spear at',
          pct = 100, accuracy = 45, min = 2, max = 8, energy = 1000 },
    },
    arrive = '%s runs in from %s.',
    death = 'The orc runt drops his spear and dies.',
}

return M
