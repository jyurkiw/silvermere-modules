-- The wolf country, for 16 to 18.
--
-- genindex 2100 grey wolf, 2101 heath cat, 2102 wolf-wife. Group 1200 is a pack leader's.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.GREY_WOLF = kind{
    id = 'grey_wolf', name = 'grey wolf', genindex = 2100,
    desc = [[A long-legged wolf, thin in the flank and thick in the neck. It isn't looking at you. It's looking at where
        you'd run to.]],
    pays = 900, maxhp = 170, ac = 42, dr = 2, magicres = 48, followpct = 80, group = 1200, grouprole = 'Follower', maxfollow = 4,
    attacks = { blow('bite', 'bites', 'snaps at', 88, 18, 48, 1) },
    items = { { item = things.WOLF_PELT, pct = 25 }, { item = gear.WOLFSKIN, pct = 3 } },
    death = 'The grey wolf turns to go home, and gets a yard.',
    names = { before = { 'lean', 'limping', 'yellow-eyed' }, keep = true },
}

M.HEATH_CAT = kind{
    id = 'heath_cat', name = 'heath cat', genindex = 2101,
    desc = [[A cat as long as you are, the colour of dead bracken, with tufts on its ears. The tail twitches at the tip.
        Nothing else does.]],
    pays = 1050, maxhp = 165, ac = 48, dr = 2, magicres = 50, followpct = 20,
    attacks = { blow('claw', 'claws', 'springs at', 94, 14, 32, 2) },
    items = { { item = gear.CATSKIN_GLOVES, pct = 4 } },
    death = 'The heath cat lies stretched out as if there were sun.',
    names = { before = { 'tawny', 'torn-eared', 'silent' }, keep = true },
}

M.WOLF_WIFE = kind{
    id = 'wolf_wife', name = 'wolf-wife', genindex = 2102, gender = 'she',
    desc = [[A tall woman in a wolfskin, barefoot. When she turns her head the skin's head turns, and it's hard to say
        which of them started it.]],
    pays = 1300, maxhp = 180, ac = 44, dr = 2, magicres = 56, alignment = 'evil',
    attacks = { blow('nails', 'tears at', 'claws at', 84, 7, 21) },
    spells = { { spell = spells.COLD_MOON, pct = 60 } },
    cash = { silver = 30, gold = 5 },
    items = { { item = gear.MOON_BEADS, pct = 4 }, { item = gear.WOLFSKIN, pct = 4 } },
    death = 'There\'s a dead wolf on the ground, and a woman\'s cloak, and nobody in it.',
    names = { before = { 'grey', 'barefoot', 'humming' }, keep = true },
}

M.PACK_LEADER = kind{
    id = 'pack_leader', name = 'pack leader', group = 1200, grouprole = 'Leader', maxfollow = 4,
    desc = [[A big dog-wolf with a white muzzle and half an ear. The others watch him, and he watches you, and nobody
        does anything until he's finished.]],
    pays = 2100, maxhp = 300, ac = 48, dr = 3, magicres = 50, charmlvl = 25,
    attacks = { blow('bite', 'savages', 'goes for', 92, 14, 36) },
    items = { { item = things.WOLF_PELT, pct = 60 }, { item = gear.WOLFSKIN, pct = 8 } },
    death = 'The pack leader goes down, and somewhere off in the heather one of the others howls.',
}

-- the Grey Dam's (bosses/dam.lua)
M.WHELP = kind{
    id = 'dam_whelp', name = 'half-grown whelp',
    desc = [[All feet and teeth. It has its mother's eyes, and it's looking at her to see what to do.]],
    pays = 500, maxhp = 110, ac = 38, dr = 1, magicres = 45, followpct = 0,
    attacks = { blow('nip', 'bites', 'snaps at', 84, 6, 16) },
    death = 'The whelp yelps, once.',
}

M.GREY_DAM = make.boss{
    id = 'grey_dam', name = 'the Grey Dam', gender = 'she',
    desc = [[A she-wolf as tall as a pony, and old, with a grey face and a coat full of scars that have been licked clean. She
        has whelps behind her. She's never far from them, and they're never far from her.]],
    pays = 26000, maxhp = 1150, ac = 50, dr = 4, magicres = 55,
    attacks = { blow('bite', 'closes her jaws on', 'lunges at', 100, 18, 46) },
    items = { { item = things.DAM_COLLAR, pct = 100 }, { item = gear.DAMS_TOOTH, pct = 35 }, { item = gear.GREY_MANTLE, pct = 35 } },
    cash = { gold = 60 },
    death = 'The Grey Dam lies down across the mouth of the den, as she always has.',
}

-- the wolf moon's (events/moon.lua)
M.MOON_WOLF = kind{
    id = 'moon_wolf', name = 'moon-wolf',
    desc = [[A wolf with no shadow under it, and the moon is very bright.]],
    pays = 1100, maxhp = 170, ac = 42, dr = 2, magicres = 50, followpct = 0,
    attacks = { blow('bite', 'bites', 'snaps at', 88, 10, 26) },
    death = 'The moon-wolf goes out.',
}

M.WHITE_HUNGER = kind{
    id = 'white_hunger', name = 'the White Hunger', charmlvl = 999, charmres = 100, maxalive = 1,
    desc = [[It's white, and you can count its ribs from here. Some hard winter a long time ago it was the last thing a
        good many people saw. It has come to see whether this is another.]],
    pays = 14000, maxhp = 850, ac = 50, dr = 4, magicres = 60, followpct = 0,
    attacks = { blow('jaws', 'tears at', 'leaps at', 100, 18, 46) },
    items = { { item = gear.HUNGER_FANG, pct = 100 } },
    death = 'The White Hunger opens its mouth to howl, and the cloud goes over the moon.',
}

return M
