-- The near half of the mere's monsters, for 20 to 24: the hay doles, the reeds and the Stilts' waters.
--
-- genindex 3000 ditch eel, 3001 bog bullock, 3002 mudlark; 3100 lantern-man, 3101 butterbump, 3102 eft spearman, 3103 eft netter; 3200 mud wels,
-- 3201 elver knot, 3202 eft raider.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local kind = sm.require('packs.sallow_mere.monsters.make').kind
local spells = sm.require('packs.sallow_mere.spells')
local gear = sm.require('packs.sallow_mere.items.gear')
local things = sm.require('packs.sallow_mere.items.things')

local M = {}

-- ---------------------------------------------------------------- the hay doles, 20 and 21

M.EEL = kind{ id = 'ditch_eel', name = 'ditch eel', index = 3000, tier = 20, tune = { exp = 0.9, hp = 0.9 }, poor = true,
    desc = [[An eel as thick as your thigh, crossing the grass from one ditch to another with its head up. It has stopped to see what you are.]],
    blows = { { 'bites', 'snaps at' } },
    drops = { { things.EEL_SKIN, 22 }, { gear.EEL_BELT, 4 } }, names = { 'black', 'long', 'silver-bellied' },
    death = 'The ditch eel ties itself in a knot, and the knot goes loose.' }

M.BULLOCK = kind{ id = 'bog_bullock', name = 'bog bullock', index = 3001, tier = 20, gender = 'he', tune = { exp = 1.05, hp = 1.2, ac = 0.9 }, poor = true,
    desc = [[A red bullock, wet to the shoulder, with moss in his coat and one horn grown round into his eye. Nobody has called him in for twenty-two winters.
        He has stopped expecting it.]],
    blows = { { 'gores', 'charges at', 100, 1 } },
    drops = { { things.BOG_HORN, 20 }, { gear.BULLOCK_HIDE, 4 } }, names = { 'red', 'shaggy', 'one-eyed' },
    death = 'The bog bullock goes down on his knees, and then the rest of him does.' }

M.MUDLARK = kind{ id = 'mudlark', name = 'mudlark', index = 3002, tier = 20, gender = 'he', alignment = 'evil', tune = { exp = 1.05, gold = 1.6 },
    desc = [[He's grey to the hair with mud, and he goes along bent over, feeling with his feet. There's a sack on his back that clinks. He has found that things come out of
        the living a good deal easier than out of the ground.]],
    blows = { { 'stabs', 'jabs at', 100, 3 } },
    drops = { { things.WET_SPOONS, 15 }, { gear.MUDLARK_GLOVES, 4 }, { gear.FOUND_RING, 2 } }, names = { 'thin', 'whistling', 'barefoot' },
    death = 'The mudlark goes face down, and his sack rings like a dropped tray.' }

M.BELLWETHER = kind{ id = 'bell_bullock', name = 'bell bullock', tier = 20, rank = 'elite', gender = 'he',
    desc = [[The biggest of the bullocks. There's a cracked bell round his neck on a chain, and wherever he goes, the rest come after. He has learned to stand quite still,
        so that it doesn't ring.]],
    blows = { { 'gores', 'charges at', 100, 1 } },
    drops = { { things.BOG_HORN, 100 }, { gear.BULLOCK_HIDE, 10 }, { gear.EEL_BELT, 8 } },
    death = 'The bell rings once, and the bell bullock lies on it.' }

-- ---------------------------------------------------------------- the reeds, 20 to 23

M.LANTERN = kind{ id = 'lantern_man', name = 'lantern-man', index = 3100, tier = 22, tune = { hp = 0.75, ac = 1.08, dmg = 0.75, exp = 0.95 }, poor = true, follow = 15,
    desc = [[A yellow light, at about the height that a man would carry one. It dips, politely, and moves off a little, and waits for you. There isn't anybody
        holding it.]],
    blows = { { 'burns', 'swings at' } }, spells = { { spell = spells.FALSE_DAWN, pct = 40 } },
    drops = { { gear.WICK_CHARM, 3 }, { gear.GLOW_ROBE, 3 } }, names = { 'small', 'friendly', 'blue' },
    death = 'The lantern-man goes out, and it\'s darker than it was before.' }

M.BUMP = kind{ id = 'butterbump', name = 'butterbump', index = 3101, tier = 22, tune = { exp = 0.9, dmg = 1.05 }, poor = true, follow = 10,
    desc = [[A bird the height of a tall man, streaked brown and yellow, with its beak pointed at the sky, so that it should look like reeds. It does. Both its eyes are
        looking at you round the sides of its neck.]],
    blows = { { 'spears', 'stabs at', 100, 1 } },
    drops = { { things.BUMP_QUILL, 22 }, { gear.BUMP_FEATHER, 4 } },
    death = 'The butterbump folds up like a dropped umbrella, and booms.' }

M.SPEARMAN = kind{ id = 'eft_spearman', name = 'eft spearman', index = 3102, tier = 22, gender = 'he',
    desc = [[A newt as tall as you, on his hind legs, black with an orange belly and a ragged crest from nose to tail. He has a spear set with pike's teeth. His lips move:
        he's counting you.]],
    blows = { { 'spears', 'jabs at' } },
    drops = { { things.EFT_CREST, 16 }, { gear.EFT_SPEAR, 3 }, { gear.EFT_MITTS, 3 } }, names = { 'young', 'crested', 'spotted' },
    death = 'The eft spearman says a number, and falls back into the water.' }

M.NETTER = kind{ id = 'eft_netter', name = 'eft netter', index = 3103, tier = 22, gender = 'she', tune = { hp = 1.08, dmg = 0.95 },
    desc = [[An eft with a net over her arm, weighted with six stones. She swings it round her head a turn or two, for the look of the thing. The stones hum.]],
    blows = { { 'swings six stones into', 'casts her net at', 100, 2 } },
    drops = { { things.EFT_CREST, 16 }, { gear.EFT_NET, 4 } }, names = { 'broad', 'patient', 'striped' },
    death = 'The eft netter goes down in her own net.' }

M.CALLER = kind{ id = 'eft_caller', name = 'eft caller', tier = 22, rank = 'elite', gender = 'she', tune = { dmg = 0.8 },
    desc = [[She's old, and nearly white, with a string of snail shells down to her knees. She's up to the chin in a pool, singing to it, all on two notes. Something in there
        has begun to answer.]],
    blows = { { 'strikes', 'strikes at' } }, spells = { { spell = spells.SPAWN_SONG, pct = 45 } },
    drops = { { things.EFT_CREST, 100 }, { gear.CALLER_DRUM, 9 }, { gear.EFT_NET, 8 } },
    death = 'The eft caller stops, on the lower note. It goes on for a while without her.' }

M.LAMPLIGHTER = kind{ id = 'the_lamplighter', name = 'the Lamplighter', tier = 22, rank = 'boss', gender = 'he', undead = true, tune = { hp = 0.9 },
    desc = [[He lit the lamps in Sallow, dusk by dusk, from the ferry to the abbey steps. He goes on, in a long coat, with his pole on his shoulder. There are no lamps
        out here. He reaches up, and there's one.]],
    blows = { { 'burns', 'reaches his pole towards' } }, spells = { { spell = spells.FALSE_DAWN, pct = 35 } },
    drops = { { things.LAMP_WICK, 100 }, { gear.LAMPLIGHTER_POLE, 35 }, { gear.LAMPLIGHTER_COAT, 35 } },
    death = 'The Lamplighter puts up his hand to shade the flame, and it goes out, and so does he.' }

-- ---------------------------------------------------------------- the Stilts' waters, 21 to 24

M.WELS = kind{ id = 'mud_wels', name = 'mud wels', index = 3200, tier = 24, tune = { exp = 0.95, hp = 1.1, ac = 0.92 }, poor = true,
    desc = [[A catfish as long as a rowing boat. It has come up on the mud on its elbows, if those are elbows. The mouth goes all the way across. There's a
        waistcoat button in the corner of it.]],
    blows = { { 'gulps at', 'gapes at', 80, 1 }, { 'bites deep into', 'gapes at', 20, 1, spell = spells.MERE_FEVER } },
    drops = { { things.WELS_OIL, 20 }, { gear.WELS_WHISKER, 3 }, { gear.WELS_HIDE, 3 } }, names = { 'old', 'slate-grey', 'yawning' },
    death = 'The mud wels shuts its mouth. It takes some time.' }

M.ELVERS = kind{ id = 'elver_knot', name = 'elver knot', index = 3201, tier = 24, tune = { exp = 0.85, hp = 0.8, ac = 1.1, dmg = 0.95 }, poor = true, follow = 20,
    desc = [[Ten thousand glass eels, each no longer than a needle, all going the same way. It's as high as your chest. You can see the far bank through it, bent.]],
    blows = { { 'pours over', 'pours past', 100, 4 } },
    drops = { { gear.ELVER_RING, 3 } },
    death = 'The elver knot falls, all at once, with a noise like rain, and is only wet.' }

M.RAIDER = kind{ id = 'eft_raider', name = 'eft raider', index = 3202, tier = 24, gender = 'he', tune = { exp = 0.95 },
    desc = [[An eft with a stolen lid for a shield, and THIS SIDE UP on it. He has marks down his arm in sixes. He's been told that these are the people who want the
        lake back.]],
    blows = { { 'spears', 'jabs at' } },
    drops = { { things.EFT_CREST, 20 }, { gear.EFT_SPEAR, 4 }, { gear.EFT_MITTS, 3 } }, names = { 'scarred', 'crested', 'broad' },
    death = 'The eft raider drops the lid, and it floats, the right way up.' }

M.DOWAGER = kind{ id = 'the_dowager', name = 'the Dowager', tier = 24, rank = 'boss', gender = 'she', tune = { hp = 0.95 }, poor = true,
    desc = [[A pike, thirty feet from her chin to her tail, green and gold. She hangs under the boards without moving a fin. Spears are stuck in her back, so old that
        there's weed on them. One of her eyes is on you, and it isn't in a hurry.]],
    blows = { { 'bites', 'snaps at', 100, 1 } },
    drops = { { things.SILVER_BRIDLE, 100 }, { gear.PIKE_HELM, 35 }, { gear.DOWAGER_SCALES, 30 }, { gear.DOWAGER_PEARL, 35 } },
    death = 'The Dowager turns on her side, a little at a time, like a barge going over, and the whole village drops an inch.' }

return M
