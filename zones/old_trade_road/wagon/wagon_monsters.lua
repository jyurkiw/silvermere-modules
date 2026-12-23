-- The supply wagon, who goes with it, and who waits for it (design/army_camp.md, section 5). wagon.lua sends them.
--
-- Returns { WAGON, DRIVER, ESCORT, ARCHER, AMBUSHER }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local people = sm.require('packs.old_trade_road.raid.city_monsters')

local M = {}

-- a thing to be stood in front of: it hits nobody, and nothing mends it on the way
M.WAGON = people.defender {
    id = 'supply_wagon', name = 'supply wagon',
    desc = [[A high-sided army wagon behind four mules, roped down under canvas. Flour, nails, bandages. It
        creaks like a ship, and every goblin for a mile can hear it.]],
    gender = 'it', exp = 1, maxhp = 210, ac = 10, dr = 2, magicres = 80,
    arrive = '%s rolls in from %s.',
    death = 'The supply wagon goes over on its side with a crack. The mules are off down the road before the wheels stop.',
}

M.DRIVER = people.defender {
    id = 'supply_wagoner', name = 'wagon driver',
    desc = [[A woman in a waxed coat with the reins in one hand and a club in the other. She doesn't like bushes.]],
    gender = 'she', exp = 20, maxhp = 40, ac = 12, dr = 1, magicres = 30,
    attacks = {
        { name = 'club', verb = 'clubs', miss_verb = 'swings a club at',
          pct = 100, accuracy = 45, min = 2, max = 8, energy = 750 },
    },
    arrive = '%s walks in from %s.',
    death = 'The wagon driver drops the reins.',
}

M.ESCORT = people.SOLDIER

M.ARCHER = people.defender {
    id = 'supply_archer', name = 'royal army archer',
    desc = [[An archer riding on top of the load, with an arrow on the string and an eye on the bushes.]],
    gender = 'he', exp = 35, maxhp = 40, ac = 12, dr = 1, magicres = 40,
    attacks = {
        { name = 'arrow', verb = 'shoots', miss_verb = 'shoots at',
          pct = 100, accuracy = 55, min = 3, max = 12, energy = 750 },
    },
    arrive = '%s walks in from %s.',
    death = 'The archer topples off the load.',
    names = { before = { 'keen-eyed', 'whistling', 'lanky' }, keep = true },
}

-- The road's own goblin tribesmen, but for staying where they've been put
M.AMBUSHER = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_ambusher', name = 'goblin ambusher',
    desc = [[A goblin with half a bush tied to its head, armed with a crude spear and very pleased with itself.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 3, exp = 35, maxhp = 45, hpregen = 3, energy = 1000,
    ac = 14, dr = 1, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 40, charmlvl = 5, charmres = 40,
    attacks = {
        { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
          pct = 80, accuracy = 35, min = 2, max = 9, energy = 350 },
        { name = 'throw', verb = 'throws offal at',
          pct = 20, accuracy = 25, min = 1, max = 5, energy = 200 },
    },
    cash = { copper = 25, silver = 3 },
    arrive = '%s springs in from %s.',
    death = 'The goblin ambusher falls over, bush and all.',
    names = { before = { 'leafy', 'giggling', 'thorny' }, keep = true },
}

return M
