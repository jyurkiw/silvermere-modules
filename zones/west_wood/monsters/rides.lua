-- The camp's woods and the bramble rides, for 15 to 17: what the wood sends against the burners, and the woodkerns, who
-- were only ever hungry.
--
-- genindex 2000 thornling, 2001 hedge boar, 2002 bramble sprite; 2010 woodkern, 2011 kern archer.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local spells = sm.require('packs.west_wood.spells')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')
local kind, blow = make.kind, make.blow

local M = {}

M.THORNLING = kind{
    id = 'thornling', name = 'thornling', genindex = 2000,
    desc = [[A knot of bramble as high as your belt that has got up on four of its own stems. It has no face. It turns
        its thickest side towards you, and that does.]],
    pays = 600, maxhp = 130, ac = 34, dr = 2, magicres = 48,
    attacks = { blow('rake', 'rakes', 'rakes at', 82, 18, 46, 1) },
    items = { { item = gear.THORN_BRACERS, pct = 4 } },
    death = 'The thornling comes undone, and it\'s only a heap of bramble.',
    names = { before = { 'ragged', 'flowering', 'thick' }, keep = true },
}

M.HEDGE_BOAR = kind{
    id = 'hedge_boar', name = 'hedge boar', genindex = 2001,
    desc = [[A boar with ivy grown into the bristles of its back, and burrs, and a robin's nest. Its tusks are brown to the
        root. It scrapes one along a tree, and thinks about you.]],
    pays = 850, maxhp = 175, ac = 38, dr = 3, magicres = 45,
    attacks = { blow('gore', 'gores', 'charges at', 82, 20, 52, 1) },
    items = { { item = things.BOAR_HIDE, pct = 25 }, { item = gear.TUSK_CHARM, pct = 4 } },
    death = 'The hedge boar\'s legs go on running for a little, on its side.',
    names = { before = { 'old', 'one-eyed', 'muddy' }, keep = true },
}

M.BRAMBLE_SPRITE = kind{
    id = 'bramble_sprite', name = 'bramble sprite', genindex = 2002,
    desc = [[It's a foot high, and brown, and it has buttons on. They aren't its own. It sits just out of reach with a
        thorn laid across its thumb, and one eye shut.]],
    pays = 700, maxhp = 115, ac = 42, dr = 1, magicres = 58,
    attacks = { blow('scratch', 'scratches', 'jumps at', 76, 5, 17) },
    spells = { { spell = spells.THORN_DART, pct = 60 } },
    cash = { silver = 30, gold = 4 },
    items = { { item = things.BUTTON, pct = 30 }, { item = gear.SPRITE_RING, pct = 2 } },
    death = 'The bramble sprite says something very rude, and is a dead leaf.',
    names = { before = { 'small', 'sniggering', 'freckled' }, keep = true },
}

M.WOODKERN = kind{
    id = 'woodkern', name = 'woodkern', genindex = 2010, gender = 'he',
    desc = [[A lean man in green rags with leaves sewn on them. He's been in here so long that he looks at your boots
        first, then your pack, and only then at your face.]],
    pays = 900, maxhp = 180, ac = 42, dr = 3, magicres = 46, alignment = 'evil',
    attacks = { blow('bill', 'hooks', 'swings a billhook at', 82, 10, 30) },
    cash = { silver = 40, gold = 6 },
    items = { { item = gear.KERN_HOOD, pct = 4 }, { item = gear.WOODKERN_BILL, pct = 3 } },
    death = 'The woodkern sits down against a tree as if he were tired, and he was.',
    names = { before = { 'hungry', 'grinning', 'scarred' }, keep = true },
    greeting = '"Toll," says the woodkern.',
}

M.KERN_ARCHER = kind{
    id = 'kern_archer', name = 'kern archer', genindex = 2011, gender = 'she',
    desc = [[A young woman with a yew bow and four arrows. She was born in here. She has never seen a field, and she's
        never missed a dinner either.]],
    pays = 850, maxhp = 145, ac = 40, dr = 2, magicres = 48, alignment = 'evil',
    attacks = { blow('arrow', 'puts an arrow into', 'looses an arrow at', 90, 20, 54, 1) },
    cash = { silver = 40, gold = 5 },
    items = { { item = gear.KERN_BOW, pct = 3 }, { item = gear.KERN_BOOTS, pct = 4 } },
    death = 'The kern archer looks at the sky, what there is of it.',
    names = { before = { 'thin', 'quick', 'whistling' }, keep = true },
}

M.KERN_REEVE = kind{
    id = 'kern_sergeant', name = 'kern sergeant', gender = 'he',
    desc = [[A big man in a royal army coat. It was blue once. There's a hole in the back of it with a neat darn, and he
        didn't do the darning, or the hole.]],
    pays = 1800, maxhp = 290, ac = 46, dr = 4, magicres = 50, alignment = 'evil', charmlvl = 25,
    attacks = { blow('axe', 'hews', 'swings an axe at', 88, 14, 36) },
    cash = { silver = 60, gold = 14 },
    items = { { item = gear.KERN_JERKIN, pct = 10 }, { item = gear.WOODKERN_BILL, pct = 5 } },
    death = 'The kern sergeant says "Fall in," quite clearly, and does.',
}

M.OLD_SOW = kind{
    id = 'old_sow', name = 'the Old Sow', gender = 'she',
    desc = [[She's the size of a hay wagon, with moss on her and a young birch. It isn't clear that she knows about the
        birch. Eleven striped piglets are looking at you from behind her, and that's what this is about.]],
    pays = 6500, maxhp = 620, ac = 45, dr = 5, magicres = 50, charmlvl = 999, charmres = 100, regenhrs = 1, maxalive = 1,
    followpct = 0,
    attacks = { blow('toss', 'tosses', 'comes at', 92, 26, 60, 1), },
    items = { { item = things.SOW_TUSK, pct = 100 } },
    death = 'The Old Sow lies down slowly, so as not to squash anybody.',
}

return M
