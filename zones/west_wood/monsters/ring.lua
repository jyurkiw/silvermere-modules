-- The druids' ring, for 19 to 21: those who ask, and what has come to be asked with them.
--
-- genindex 2500 asker, 2501 hawthorn stag, 2502 mistletoe sprite.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.ASKER = kind{
    id = 'asker', name = 'asker', genindex = 2500, gender = 'he',
    desc = [[A druid in a robe gone green at the hem. His lips are moving. He's been saying the same thing under his breath
        for so long that his beard has grown round the shape of it.]],
    pays = 1850, maxhp = 225, ac = 46, dr = 2, magicres = 62, alignment = 'neutral evil',
    attacks = { blow('sickle', 'cuts', 'swings a sickle at', 90, 8, 24) },
    spells = { { spell = spells.BARBED_WORD, pct = 55 }, { spell = spells.ROOT_HOLD, pct = 6 } },
    cash = { silver = 40, gold = 10 },
    items = { { item = things.OAK_TOKEN, pct = 25 }, { item = gear.ASKERS_ROBE, pct = 3 }, { item = gear.HAWTHORN_CIRCLET, pct = 3 } },
    death = 'The asker stops in the middle of a word. For a moment the whole wood seems to be waiting for the rest.',
    names = { before = { 'hoarse', 'swaying', 'grey' }, keep = true },
}

M.STAG = kind{
    id = 'hawthorn_stag', name = 'hawthorn stag', genindex = 2501, gender = 'he', alignment = 'neutral',
    desc = [[A stag of fourteen points, and every point is in flower. Petals come off when he shakes his head. He was here first,
        and he's prepared to discuss it.]],
    pays = 1900, maxhp = 265, ac = 50, dr = 3, magicres = 55,
    attacks = { blow('antlers', 'catches you with his antlers and gores', 'sweeps his antlers at', 100, 30, 80, 1) },
    items = { { item = gear.ANTLER_KNIFE, pct = 4 }, { item = things.HAWTHORN_SPRAY, pct = 30 } },
    death = 'The hawthorn stag goes down on his knees in the petals.',
    names = { before = { 'white', 'watchful', 'scarred' }, keep = true },
}

M.MISTLETOE = kind{
    id = 'mistletoe_sprite', name = 'mistletoe sprite', genindex = 2502,
    desc = [[It's hung upside down in the branches, yellow-green, as thin as a twig, with one white berry in each eye. It's never
        touched the ground, and doesn't think much of those who have.]],
    pays = 1750, maxhp = 175, ac = 54, dr = 1, magicres = 64,
    attacks = { blow('twig', 'stabs', 'swings down at', 92, 9, 25) },
    spells = { { spell = spells.SAP_SCALD, pct = 60 } },
    items = { { item = gear.MISTLETOE_PIN, pct = 3 } },
    cash = { silver = 30, gold = 6 },
    death = 'The mistletoe sprite lets go at last, and falls, and seems surprised to land.',
    names = { before = { 'thin', 'pale', 'laughing' }, keep = true },
}

M.WALKING_OAK = kind{
    id = 'walking_oak', name = 'walking oak',
    desc = [[It isn't a big oak. It takes a step while you're looking at the one next to it. There's a rope swing on the lowest
        bough.]],
    pays = 3800, maxhp = 400, ac = 52, dr = 7, magicres = 55, charmlvl = 28, followpct = 0,
    attacks = { blow('bough', 'brings a bough down on', 'swings a bough at', 100, 34, 84, 1) },
    items = { { item = gear.OAKHEART_MAUL, pct = 7 }, { item = gear.BARK_GREAVES, pct = 8 } },
    death = 'The walking oak puts down its roots where it stands, and it\'s a tree.',
}

M.FATHER_YEW = make.boss{
    id = 'father_yew', name = 'Father Yew', gender = 'he',
    desc = [[A very old druid with a very straight back, in a robe the red of yew wood. He's done the listening for all of them
        for twenty-two years, and there's a root in his ear. "Hush," he says, not to you.]],
    pays = 52000, maxhp = 1750, ac = 54, dr = 4, magicres = 70,
    attacks = {
        { name = 'staff', verb = 'strikes', miss_verb = 'swings a staff at', pct = 85, accuracy = 106, min = 18, max = 46, energy = 500 },
        { name = 'needles', verb = 'drives a fistful of needles into', miss_verb = 'swings a staff at', pct = 15, accuracy = 106,
          min = 18, max = 46, energy = 500, hitspell = spells.YEW_STING },
    },
    spells = { { spell = spells.BARBED_WORD, pct = 45 } },
    items = { { item = things.YEW_CUP, pct = 100 }, { item = gear.YEW_BOW, pct = 30 }, { item = gear.YEW_SICKLE, pct = 30 } },
    cash = { gold = 100 },
    death = 'Father Yew puts up a hand for quiet. It is quiet. "There," he says.',
}

return M
