-- The heart of the wood, for 20 to 22 and past it: the alder carr, those who stand round her, and Mother Alder.
--
-- genindex 2600 alder ward, 2601 carr-wife, 2602 heron-man.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.WARD = kind{
    id = 'alder_ward', name = 'alder ward', genindex = 2600,
    desc = [[An alder that stands like somebody at a door. Where it's been cut the wood has gone from white to red, as alder
        does, and it has been cut a good deal.]],
    pays = 2200, maxhp = 290, ac = 50, dr = 5, magicres = 58, followpct = 10,
    attacks = { blow('limb', 'strikes', 'swings a limb at', 98, 17, 43) },
    items = { { item = gear.ALDER_SHIELD, pct = 4 }, { item = things.RED_CHIP, pct = 25 } },
    death = 'The alder ward splits, red as meat inside, and is only a tree somebody has cut down.',
    names = { before = { 'tall', 'dripping', 'scarred' }, keep = true },
}

M.CARR_WIFE = kind{
    id = 'carr_wife', name = 'carr-wife', genindex = 2601, gender = 'she',
    desc = [[She's up to the waist in black water with her hair spread out on it. She has something wrapped in rushes in her
        arms and she's rocking it. It's a log.]],
    pays = 2350, maxhp = 240, ac = 48, dr = 2, magicres = 64, alignment = 'evil',
    attacks = { blow('hands', 'claws', 'reaches for', 96, 10, 28) },
    spells = { { spell = spells.MARSH_LIGHT, pct = 60 }, { spell = spells.ROOT_HOLD, pct = 6 } },
    cash = { silver = 60, gold = 12 },
    items = { { item = gear.RUSH_GOWN, pct = 3 }, { item = gear.WATER_PEARL, pct = 3 } },
    death = 'The carr-wife goes under with the log held up over her head.',
    names = { before = { 'crooning', 'drowned', 'green' }, keep = true },
}

M.HERON = kind{
    id = 'heron_man', name = 'heron-man', genindex = 2602, gender = 'he',
    desc = [[Grey, narrow, hunched, and taller than you, standing on one leg in the shallows. It could be a man in a cloak, until
        he turns to look at you with the side of his head.]],
    pays = 2300, maxhp = 235, ac = 56, dr = 2, magicres = 58, followpct = 20,
    attacks = { blow('beak', 'stabs', 'stabs at', 102, 32, 80, 1) },
    items = { { item = gear.HERON_SPEAR, pct = 4 }, { item = gear.HERON_CLOAK, pct = 3 } },
    death = 'The heron-man folds up like something put away for the winter.',
    names = { before = { 'grey', 'patient', 'one-eyed' }, keep = true },
}

M.ELDEST = kind{
    id = 'eldest_asker', name = 'eldest asker', gender = 'she',
    desc = [[She came in with Mother Alder, the first night. She's rooted to the knee, and she has no voice left at all. Her lips
        still move, exactly in time with something you can feel through the ground.]],
    pays = 4800, maxhp = 400, ac = 50, dr = 4, magicres = 68, charmlvl = 30, followpct = 0,
    attacks = { blow('staff', 'strikes', 'swings a staff at', 102, 14, 34) },
    spells = { { spell = spells.BARBED_WORD, pct = 60 } },
    cash = { gold = 35 },
    items = { { item = gear.ASKERS_ROBE, pct = 8 }, { item = gear.HAWTHORN_CIRCLET, pct = 8 }, { item = things.OAK_TOKEN, pct = 100 } },
    death = 'The eldest asker shuts her mouth. She looks as though it\'s the nicest thing that has ever happened to her.',
}

-- hers, in the last fight (bosses/alder.lua)
M.SUCKER = kind{
    id = 'alder_sucker', name = 'alder sucker',
    desc = [[A straight young shoot, out of the floor and up to your chin while you've been looking at it.]],
    pays = 600, maxhp = 120, ac = 44, dr = 2, magicres = 55, followpct = 0,
    attacks = { blow('switch', 'switches', 'switches at', 96, 9, 21) },
    death = 'The alder sucker is snapped off at the ground.',
}

M.ALDER = make.boss{
    id = 'mother_alder', name = 'Mother Alder', gender = 'she', hours = 2,
    desc = [[She's in the wood of the wall, up to the breastbone, with her arms out, and it's hard to see where her hair stops. A
        broad old woman with a plain, tired face. Her eyes are open. She's in the middle of asking.]],
    pays = 95000, maxhp = 3000, ac = 54, dr = 6, magicres = 70,
    attacks = { blow('boughs', 'strikes', 'brings the boughs down at', 110, 24, 60) },
    spells = { { spell = spells.SAP_SCALD, pct = 40 } },
    cash = { gold = 200 },
    death = 'The boughs come down, and stay down. In the wall the old woman has stopped, in the middle of a word.',
}

return M
