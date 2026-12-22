-- Goblin Huntsman: one of the bull hunters in Olgam's fenced field (bull_yard.lua). A step up
-- from the tribesman. It spawns only in the field's goblin camps, and stays in its camp.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_huntsman', name = 'goblin huntsman',
    desc = [[A lean goblin with a boar spear and a coil of rope, its hide jerkin splashed with cattle blood. It
        watches the tall grass as much as it watches you.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 4, exp = 25, maxhp = 58, hpregen = 4, energy = 1000,
    ac = 17, dr = 1, bsdefense = 0,
    montype = 'Lair',
    attacks = {
        { name = 'spear', verb = 'spears', miss_verb = 'jabs a boar spear at',
          pct = 75, accuracy = 42, min = 3, max = 11, energy = 350 },
        { name = 'javelin', verb = 'hurls a javelin into', miss_verb = 'hurls a javelin at',
          pct = 25, accuracy = 36, min = 4, max = 9, energy = 300 },
    },
    cash = { copper = 30, silver = 4 },
    arrive = '%s arrives from %s.',
    death = 'The goblin huntsman drops its spear and falls into the trampled grass!',
    names = { before = { 'lean', 'scarred', 'watchful' }, keep = true },
    greeting = 'The goblin huntsman hisses, "Quiet! It hears you!"',
}
