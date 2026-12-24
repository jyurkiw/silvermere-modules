-- Hollinby, for 18 to 20: the village the wood grew through, and the people it grew through.
--
-- genindex 2300 rooted neighbour, 2301 ivied goodwife, 2302 hollin hound.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.NEIGHBOUR = kind{
    id = 'rooted_neighbour', name = 'rooted neighbour', genindex = 2300, gender = 'he',
    desc = [[A man in his nightshirt, with a holly tree. It went in at the foot and it's come out at the shoulder, and it's in
        berry. His eyes are shut. He nods to you, as one does.]],
    pays = 1450, maxhp = 250, ac = 44, dr = 4, magicres = 52, followpct = 10,
    attacks = { blow('limb', 'clubs', 'swings a limb at', 100, 28, 68, 1) },
    cash = { silver = 50, gold = 8 },
    items = { { item = things.HOLLIN_KEY, pct = 20 }, { item = gear.HOLLY_CUDGEL, pct = 4 } },
    death = 'The rooted neighbour lies down, turns over, and pulls the leaves up to his chin.',
    names = { before = { 'nodding', 'stout', 'barefoot' }, keep = true },
}

M.GOODWIFE = kind{
    id = 'ivied_goodwife', name = 'ivied goodwife', genindex = 2301, gender = 'she',
    desc = [[An old woman in a nightcap, sweeping. There's no broom. The ivy has her by both wrists and does the
        sweeping, and she's gone along with it for twenty-two years.]],
    pays = 1500, maxhp = 215, ac = 42, dr = 2, magicres = 58, followpct = 10,
    attacks = { blow('ivy', 'whips', 'flails at', 88, 8, 24) },
    spells = { { spell = spells.SAP_SCALD, pct = 50 }, { spell = spells.ROOT_HOLD, pct = 5 } },
    cash = { silver = 50, gold = 8 },
    items = { { item = things.HOLLIN_KEY, pct = 20 }, { item = gear.HOLLIN_SHAWL, pct = 4 } },
    death = 'The ivy lets go. The goodwife looks at her two hands, surprised, and falls.',
    names = { before = { 'humming', 'bent', 'tidy' }, keep = true },
}

M.HOUND = kind{
    id = 'hollin_hound', name = 'hollin hound', genindex = 2302,
    desc = [[It was a sheepdog. Now it's mostly holly. It's going round and round you, close in, and always the same way, as
        though there were a gate somewhere it meant you to go through.]],
    pays = 1250, maxhp = 190, ac = 50, dr = 3, magicres = 52, followpct = 70,
    attacks = { blow('bite', 'bites', 'snaps at', 100, 22, 58, 1) },
    items = { { item = gear.HOUND_COLLAR, pct = 4 } },
    death = 'The hollin hound lies down with its chin on its paws, and looks up the street.',
    names = { before = { 'prickly', 'panting', 'old' }, keep = true },
}

M.CHURCHWARDEN = kind{
    id = 'churchwarden', name = 'churchwarden', gender = 'he',
    desc = [[A long man in a long coat, bark to the chin, with a collecting plate. He's moving along the pew towards you,
        and there's nothing in the plate.]],
    pays = 3200, maxhp = 400, ac = 50, dr = 5, magicres = 56, charmlvl = 27, followpct = 0,
    attacks = { blow('staff', 'cracks a staff across', 'swings a staff at', 98, 18, 44) },
    cash = { gold = 25 },
    items = { { item = things.CHURCH_KEY, pct = 100 }, { item = gear.WARDENS_COAT, pct = 9 } },
    death = 'The churchwarden sets down the plate, and folds himself up beside it.',
}

M.REEVE = make.boss{
    id = 'reeve', name = 'the Reeve of Hollinby', gender = 'he',
    desc = [[He's sitting behind his table with a pen, and the oak has grown up through the chair, and through him, and through
        the roof. He's counting the village. He's been one short for twenty-two years, and he looks up at you.]],
    pays = 42000, maxhp = 1700, ac = 58, dr = 9, magicres = 60,
    attacks = { blow('bough', 'brings a bough down on', 'brings a bough down at', 104, 22, 54) },
    items = { { item = things.REEVES_BOOK, pct = 100 }, { item = gear.REEVES_STAFF, pct = 35 }, { item = gear.OAK_PLATE, pct = 35 } },
    cash = { gold = 110 },
    death = 'The Reeve writes down one more, looks at the sum, and puts the cap on the ink.',
}

return M
