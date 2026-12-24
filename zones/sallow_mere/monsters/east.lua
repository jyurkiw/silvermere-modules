-- The far end of the mere's monsters, for 25 to 28: Saint Orrin's on the Rock, and the works under the sluice house.
--
-- genindex 3600 tallow brother, 3601 choir shade, 3602 stone saint; 3700 wheel-bound man, 3701 weed hag, 3702 blind crab.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local kind = sm.require('packs.sallow_mere.monsters.make').kind
local spells = sm.require('packs.sallow_mere.spells')
local gear = sm.require('packs.sallow_mere.items.gear')
local things = sm.require('packs.sallow_mere.items.things')

local M = {}

-- ---------------------------------------------------------------- Saint Orrin's, 25 to 27

M.TALLOW = kind{ id = 'tallow_brother', name = 'tallow brother', index = 3600, tier = 26, gender = 'he', undead = true, tune = { exp = 1.05, hp = 1.1, ac = 0.95 },
    desc = [[A monk, and there's a good deal of candle in him. By the third winter that was all there was to eat. His hands have run, and set again. There's a wick at the top of
        his head, and he's lit.]],
    blows = { { 'drips on', 'reaches a hot hand at' } },
    drops = { { things.CHURCH_CANDLE, 16 }, { gear.TALLOW_HABIT, 3 }, { gear.TALLOW_MITTS, 3 } }, names = { 'guttering', 'stout', 'yellow' },
    death = 'The tallow brother burns down, very fast, to a pair of sandals.' }

M.SHADE = kind{ id = 'choir_shade', name = 'choir shade', index = 3601, tier = 26, undead = true, tune = { exp = 1.05, hp = 0.85, ac = 1.05, dmg = 0.65 }, poor = true, follow = 15,
    desc = [[A white surplice with a ruff, and a voice where you'd look for a face. It's singing the office for those in peril on the water, and has been since the night they
        might have done something else about it.]],
    blows = { { 'passes through', 'drifts at' } }, spells = { { spell = spells.LOW_VERSE, pct = 45 } },
    drops = { { gear.CHOIR_COLLAR, 4 } }, names = { 'thin', 'small', 'flat' },
    death = 'The choir shade reaches the Amen.' }

M.SAINT = kind{ id = 'stone_saint', name = 'stone saint', index = 3602, tier = 26, tune = { exp = 1.12, hp = 1.05, dr = 2, mr = 0.85, dmg = 1.05 }, poor = true, follow = 10,
    desc = [[It stood in a niche for three hundred years with one hand up. On that night it saw the people on the causeway, and it got down to let them in. It was too slow. It
        doesn't know what else to be angry with.]],
    blows = { { 'brings a stone hand down on', 'swings a stone hand at', 100, 1 } },
    drops = { { gear.SAINTS_HAND, 3 }, { gear.SAINTS_FOOT, 3 } }, names = { 'noseless', 'crowned', 'weathered' },
    death = 'The stone saint goes back to being stone, in several places.' }

M.CELLARER = kind{ id = 'the_cellarer', name = 'the cellarer', tier = 26, rank = 'elite', gender = 'he', undead = true,
    desc = [[He's enormous, and he shines. He had the keys to the stores, and when it came down to him and the others, he had the keys. He's burning at both ends.]],
    blows = { { 'smothers', 'rolls at', 50, 2 }, { 'beats, with a bunch of keys,', 'swings his keys at', 50, 2 } },
    drops = { { things.CHURCH_CANDLE, 100 }, { gear.CELLARERS_KEYS, 10 }, { gear.TALLOW_HABIT, 10 } },
    death = 'The cellarer goes over, and sets, and there\'s a door in the shape of him.' }

M.ABBOT = kind{ id = 'abbot_sewell', name = 'Abbot Sewell', tier = 26, rank = 'boss', gender = 'he', undead = true, tune = { exp = 1.1, hp = 1.05, mr = 1.05 },
    desc = [[A tall, sweet-faced old man in cloth of gold. He's made of wax to the elbows. He has three hundred crowns in the hem of his cope, for beds, and he looks at you as
        he looked at the causeway. He's so sorry. He has only the sixty.]],
    blows = { { 'swings his crook into', 'swings his crook at' } }, spells = { { spell = spells.LOW_VERSE, pct = 30 } },
    drops = { { things.SLUICE_KEY, 100 }, { gear.ABBOTS_CROOK, 35 }, { gear.ABBOTS_COPE, 35 }, { gear.ABBOTS_MORNINGSTAR, 30 } },
    death = 'Abbot Sewell holds up one hand, for quiet. "There was somebody at the door," he says, and he goes to see.' }

-- ---------------------------------------------------------------- the works, 26 to 28

M.WHEELBOUND = kind{ id = 'wheel_bound', name = 'wheel-bound man', index = 3700, tier = 28, gender = 'he', undead = true,
    desc = [[He went to help. A good many did, over the years: they heard the wheel, and thought that somebody ought to stop it. He's walked round so long that he leans. There's
        a length of gate chain through his belt.]],
    blows = { { 'swings a chain into', 'swings a chain at' } },
    drops = { { things.APPLE_COG, 16 }, { gear.WHEEL_CHAIN, 3 }, { gear.COG_SHIELD, 3 } }, names = { 'leaning', 'broken-handed', 'tall' },
    death = 'The wheel-bound man takes two more steps, in a curve.' }

M.HAG = kind{ id = 'weed_hag', name = 'weed hag', index = 3701, tier = 28, gender = 'she', tune = { hp = 0.85, dmg = 0.7 }, poor = true,
    desc = [[A heap of green weed that has got hold of the idea of an old woman, from the ones who've gone by. It has the shawl nearly right. The face it leaves for you
        to fill in.]],
    blows = { { 'wraps', 'trails at' } }, spells = { { spell = spells.WEED_CAST, pct = 42 } },
    drops = { { gear.HAG_WEED, 3 } }, names = { 'long', 'green', 'whispering' },
    death = 'The weed hag lies down all one way, and somebody might have left it there to dry.' }

M.BLIND_CRAB = kind{ id = 'blind_crab', name = 'blind crab', index = 3702, tier = 28, tune = { exp = 1.05, hp = 1.05, dr = 1.6, mr = 0.9 }, poor = true, follow = 20,
    desc = [[It's a crayfish, the size of a bull calf, and it's as white as a candle. It hasn't got eyes. It has feelers as long as whips, and has just put one of them, very
        lightly, on your face.]],
    blows = { { 'shuts a claw on', 'clacks at', 100, 2 } },
    drops = { { gear.BLIND_CLAW, 4 }, { things.CRAB_MEAT, 20 } }, names = { 'white', 'long-clawed', 'dripping' },
    death = 'The blind crab feels all round itself for whatever it was, and stops.' }

M.WARDEN = kind{ id = 'gate_warden', name = 'gate warden', tier = 28, rank = 'elite', gender = 'he', undead = true,
    desc = [[He's one of the three that Adam Cogg trained to keep the gates. He was told that they were only to be opened together, on the mayor's word, and shut the same way. Nobody's
        given him the second word. He has a maul, and the pin.]],
    blows = { { 'swings a maul into', 'swings a maul at', 100, 1 } },
    drops = { { things.GATE_PIN, 100 }, { gear.WARDENS_MAUL, 10 }, { gear.COG_SHIELD, 9 } },
    death = 'The gate warden hands over, to nobody, and goes off watch.' }

M.UNDERSHOT = kind{ id = 'the_undershot', name = 'the Undershot', tier = 28, rank = 'boss', tune = { hp = 1.05, dr = 1.4 }, poor = true,
    desc = [[When they built the wheel pit there was something in it already, about as long as your hand. It's had two hundred years of whatever comes down a mill race. It fills the pit from wall
        to wall now, blue-black, and the wheel turns over the top of it. It's got used to the noise.]],
    blows = { { 'closes a claw on', 'snaps a claw at', 60, 1 }, { 'sweeps its tail through', 'sweeps its tail at', 40, 1 } },
    drops = { { gear.UNDERSHOT_SHELL, 30 }, { gear.UNDERSHOT_CLAW, 35 }, { gear.UNDERSHOT_EYE, 35 } },
    death = 'The Undershot settles, and goes on settling, and the wheel comes down on it, and stops, and then turns again.' }

M.WAT = kind{ id = 'wat_sallow', name = 'Wat Sallow', tier = 28, rank = 'lord', gender = 'he', undead = true,
    desc = [[A big man in a ferryman's coat, with a mayor's chain on over it. The water runs out of him and doesn't stop. He has both hands on a wheel three times his height. He won't
        look round. If he lets go, they'll all be drowned.]],
    blows = { { 'strikes, with one hand,', 'swings an arm at', 60, 2 }, { 'throws his whole weight on', 'throws his weight at', 40, 2 } },
    drops = { { gear.WATS_BOOTS, 40 }, { gear.WATS_GAUNTLETS, 40 }, { gear.MAYORS_CHAIN, 40 }, { things.FERRY_LETTER, 100 } },
    death = 'The wheel stops. It\'s so quiet that you can hear the river, a long way up, being a river. Wat Sallow looks at his hands.' }

return M
