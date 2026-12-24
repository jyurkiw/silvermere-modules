-- The long walls' (design/monsters.md, 6): the garrison, who have their orders, and what comes over from the north in the night.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.winter_march.monsters.make')
local kind = make.kind

kind{ id = 'wall_pikeman', index = 6050, tier = 46, name = 'wall pikeman', names = { 'rime-bearded', 'stiff', 'watchful' }, undead = true,
    desc = [[He's on duty. You've come up behind him, from the south, where nobody comes from but a relief, and you haven't given the word. He's sorry about it. He brings the pike
        round.]],
    blows = { { 'puts a pike into', 'thrusts a pike at', 75 }, { 'treads on', 'stamps at', 25, 3 } },
    drops = { { 'army_pike', 3 }, { 'wall_cuirass', 2 }, { 'snapped_sword', 18 } },
    death = 'The pikeman falls inwards, off the wall. He\'d always thought that it would be the other way.' }

kind{ id = 'wall_bow', index = 6051, tier = 46, name = 'wall crossbowman', gender = 'she', names = { 'squinting', 'patient', 'grey' }, undead = true,
    desc = [[She winds, and lays a bolt, and looks along it, and looses, and winds. The bolt goes out over the white for a quarter of a mile. She's got a heap of notched sticks beside her. She's never
        missed, she'll tell you that, but she's never been able to find out.]],
    tune = { hp = 0.9, dmg = 1.05 },
    blows = { { 'shoots', 'shoots at', 100 } },
    drops = { { 'wall_arbalest', 3 }, { 'snapped_sword', 12 } },
    death = 'The crossbow goes off by itself, at the sky. The crossbowman watches it go up.' }

kind{ id = 'sapper', index = 6052, tier = 46, name = 'dead sapper', names = { 'crook-backed', 'black-handed', 'blinking' }, undead = true,
    desc = [[He's dug under the wall, and under what's in front of it, and he's lost his candle. He goes by the feel. He's feeling you, now, to see if you're a prop.]],
    tune = { hp = 1.03 },
    blows = { { 'swings a mattock into', 'swings a mattock at', 60 }, { 'digs a spade at the shins of', 'scrapes a spade at', 40, 3 } },
    drops = { { 'sappers_mattock', 3 }, { 'sappers_hood', 3 }, { 'snapped_sword', 12 } },
    death = 'The sapper falls, and a good deal of earth comes down on him from somewhere. It\'s tidy work.' }

kind{ id = 'rime_climber', index = 6053, tier = 46, name = 'rime climber', gender = 'it', names = { 'thin', 'clicking', 'many-jointed' },
    desc = [[It came over the wall from the other side. It's put together out of icicles and a dead man's gloves, and it was sent to see if anybody was still awake. It turns its head to you a
        little too far.]],
    tune = { hp = 0.92, ac = 1.04, dmg = 1.05 }, poor = true,
    blows = { { 'runs icicles through', 'stabs icicles at', 70, 3 }, { 'folds itself about', 'folds itself at', 30 } },
    drops = { { 'icicle_dirk', 3 }, { 'climbers_gloves', 3 } },
    arrive = '%s comes over the top of the wall, from %s, and down it head first.',
    death = 'The climber falls into sticks. The gloves go on for a bit without it.' }

kind{ id = 'trench_wight', index = 6054, tier = 46, name = 'trench-wight', names = { 'mud-caked', 'whispering', 'sunken' }, undead = true,
    desc = [[There were two sides in the forward trench, and nobody has sorted them out. This is some of each. It's wearing half a royal coat, and half of something that hasn't got a name. It whispers a
        password, and then a different one.]],
    tune = { hp = 1.03, dmg = 0.86 },
    spells = { { spell = make.bolt('trench_cold', 'trench cold', 'wmtc', 'cold', 48, 96, '%s breathes the trench on you, and it gets into your bones, for %d damage!',
        '%s breathes the trench on %s, for %d damage!'), pct = 28 } },
    blows = { { 'drags down', 'drags at the coat of', 100, 3 } },
    drops = { { 'trench_coat', 3 }, { 'snapped_sword', 12 } },
    death = 'The trench-wight comes apart, and the halves turn their backs on one another.' }

kind{ id = 'wall_serjeant', index = 6055, tier = 46, rank = 'elite', name = 'serjeant of the wall', names = { 'gravel-voiced', 'scarred', 'unblinking' }, undead = true,
    desc = [[She walks the wall from end to end, and back. She's done it something over a hundred thousand times. There's a groove. She sees that everybody's awake, and says something short to each. When
        she's gone by, they stand a bit straighter.]],
    gender = 'she', tune = { dmg = 0.92 },
    blows = { { 'lays open', 'swings a broadsword at', 75 }, { 'raps a vine-stick across', 'raps a vine-stick at', 25, 4 } },
    drops = { { 'vine_stick', 5 }, { 'wall_cuirass', 5 }, { 'snapped_sword', 50 } },
    death = 'The serjeant looks along the wall, both ways, and falls. All down it, helmets turn.' }

kind{ id = 'captain_engineer', tier = 46, rank = 'boss', name = 'Captain-Engineer Rufus Hale', undead = true,
    desc = [[A burly man in a singed coat with the pockets full of string. He's packed forty barrels of blasting powder under the wall, against the day it's taken, and he's got the end of the match in his
        fingers. He's been waiting a long time for somebody to say that it's today.]],
    blows = { { 'swings a maul into', 'swings a maul at', 60 }, { 'drives a boring-iron at', 'jabs a boring-iron at', 40, 3 } },
    drops = { { 'engineers_maul', 25 }, { 'powder_gauntlets', 25 }, { 'engineers_spectacles', 25 } },
    death = 'Rufus Hale lays the match across his knee, and pinches it out. "Sound as a bell," he says of the wall. "I should have hated to."' }
