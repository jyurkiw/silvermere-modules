-- The drowned roots, for 18 to 20: the honey fungus, those it has got hold of, and what lives in the water.
--
-- genindex 2400 bootlace, 2401 cap-man, 2402 blind lamprey, 2403 drowned drover.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.BOOTLACE = kind{
    id = 'bootlace', name = 'black bootlace', genindex = 2400,
    desc = [[A flat black cord as thick as your wrist, yards of it, feeling its way over the floor. It finds a root, stops, and
        goes in. Then it finds you.]],
    pays = 1350, maxhp = 200, ac = 48, dr = 3, magicres = 52, followpct = 30,
    attacks = { blow('lash', 'lashes', 'lashes at', 100, 24, 62, 1) },
    items = { { item = gear.BOOTLACE_BELT, pct = 4 } },
    death = 'The black bootlace goes stiff, and snaps like a stick of liquorice.',
    names = { before = { 'long', 'glistening', 'thick' }, keep = true },
}

M.CAP_MAN = kind{
    id = 'cap_man', name = 'cap-man', genindex = 2401,
    desc = [[It has the shape of a man, soft, the colour of honey, with a wide cap where the head goes. It stands very still. They
        all lean the same way, and it isn't towards the light.]],
    pays = 1500, maxhp = 260, ac = 42, dr = 4, magicres = 54, followpct = 20,
    attacks = { blow('fist', 'thumps', 'leans over at', 98, 26, 68, 1) },
    items = { { item = things.HONEY_CAP, pct = 30 }, { item = gear.CAP_SHIELD, pct = 4 } },
    death = 'The cap-man breaks across the middle. It\'s white inside, and quite dry.',
    names = { before = { 'pale', 'leaning', 'broad' }, keep = true },
}

M.LAMPREY = kind{
    id = 'blind_lamprey', name = 'blind lamprey', genindex = 2402,
    desc = [[A white thing, longer than a man, with no eyes and no jaw. The mouth is round, and the teeth go all the way back.]],
    pays = 1300, maxhp = 190, ac = 50, dr = 2, magicres = 52, followpct = 10,
    attacks = { blow('rasp', 'fastens onto', 'strikes at', 102, 32, 70, 1) },
    items = { { item = gear.LAMPREY_RING, pct = 2 } },
    death = 'The blind lamprey lets go, one row of teeth at a time.',
    names = { before = { 'white', 'thrashing', 'scarred' }, keep = true },
}

M.DROVER = kind{
    id = 'drowned_drover', name = 'drowned drover', genindex = 2403, gender = 'he', undead = true,
    desc = [[He was on the road when it went down. His hat is still on. He walks as you'd walk behind a team, with one hand
        out to the side, and there's a rope in the hand, and nothing on the rope.]],
    pays = 1600, maxhp = 235, ac = 46, dr = 3, magicres = 54, followpct = 15,
    attacks = { blow('goad', 'drives a goad into', 'jabs a goad at', 100, 28, 74, 1) },
    cash = { silver = 60, gold = 10 },
    items = { { item = things.ARMY_TOKEN, pct = 25 }, { item = gear.DROVERS_HAT, pct = 4 } },
    death = 'The drowned drover stops, and listens, and says "Whoa."',
    names = { before = { 'dripping', 'patient', 'eyeless' }, keep = true },
}

M.CAP_ELDER = kind{
    id = 'cap_elder', name = 'crowned cap-man',
    desc = [[Taller than the rest, with a cap like a table and a second one growing out of it. The others lean towards this
        one.]],
    pays = 3400, maxhp = 410, ac = 46, dr = 5, magicres = 58, charmlvl = 27, followpct = 0,
    attacks = { blow('fist', 'pounds', 'swings at', 98, 18, 46) },
    items = { { item = things.HONEY_CAP, pct = 100 }, { item = gear.CAP_SHIELD, pct = 10 }, { item = gear.FOXFIRE_ROD, pct = 8 } },
    death = 'The crowned cap-man leans a little further, and further, and goes over.',
}

M.LACE_KING = make.boss{
    id = 'bootlace_king', name = 'the Bootlace King',
    desc = [[There must have been a man in it to begin with, for there's a chair. The caps go up over it in tiers, honey and
        brown, to the roof, and black cords run from it through every wall. It's all one thing. It has been one thing since before
        the king was born.]],
    pays = 46000, maxhp = 1800, ac = 48, dr = 6, magicres = 62,
    attacks = { blow('cords', 'lashes', 'lashes at', 104, 15, 38, 3) },
    items = { { item = things.HEARTROT, pct = 100 }, { item = gear.KINGS_CAP, pct = 35 }, { item = gear.LACE_WHIP, pct = 35 } },
    cash = { gold = 90 },
    death = 'The light goes out of the caps from the top down. In the walls, the cords let go of whatever they had.',
}

return M
