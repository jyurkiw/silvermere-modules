-- What lives at the bottom of the gorge (design/monsters.md, section 1): it was a good place for trolls, while there was a bridge.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'gorge_troll', index = 5000, tier = 33, name = 'gorge troll', names = { 'mossy', 'dripping', 'homesick' },
    desc = [[Nine feet of wet slate with a face. He used to have a place under the bridge, and now there's nothing to be under. He holds a flat stone over his own head while he thinks.]],
    tune = { hp = 1.1, ac = 0.96 },
    blows = { { 'clouts', 'swings a flat stone at', 75 }, { 'bites', 'snaps at', 25, 2, 1.1 } },
    drops = { { 'troll_slate', 45 }, { 'river_iron_mace', 3 } },
    arrive = '%s wades in from %s.', death = 'The troll sits down in the water, and is a rock with a sad expression.' }

kind{ id = 'cliff_hag', index = 5001, tier = 33, name = 'cliff hag', gender = 'she', names = { 'ragged', 'shrieking', 'long-toed' },
    desc = [[She's a thin old woman as far as the waist, and after that she's mostly feathers. She collects what falls off the road. She doesn't care to wait for it to fall.]],
    tune = { hp = 0.86, dmg = 0.8 },
    spells = { { spell = make.bolt('hags_shriek', 'shriek', 'hfsk', 'Normal', 26, 58, '%s lets go a %s in your ear, and it does you %d damage!', '%s lets go a %s at %s, for %s damage!'), pct = 35 } },
    blows = { { 'rakes', 'drops feet first at', 100 } },
    drops = { { 'hagfeather_boots', 3 } },
    arrive = '%s drops in from %s.', death = 'The hag folds up small. A great many buttons roll out of her.' }

kind{ id = 'ice_adder', index = 5002, tier = 33, name = 'ice adder', gender = 'it', names = { 'grey', 'blue-lipped', 'patient' },
    desc = [[It's as long as a rope and as cold as the river, and it lies in the shallows with its back out, being stepping stones.]],
    tune = { hp = 0.92, ac = 1.05, dmg = 1.03 }, poor = true, follow = 60,
    blows = { { 'strikes', 'strikes at', 65, 3 }, { 'winds round and squeezes', 'throws a coil at', 35, 2, 1.1 } },
    drops = { { 'adder_skin', 35 }, { 'adderskin_gloves', 3 } },
    arrive = '%s pours in from %s.', death = 'The adder lets go of itself, a loop at a time, and the river takes it.' }

kind{ id = 'troll_dam', index = 5009, tier = 33, rank = 'elite', name = 'troll dam', gender = 'she', names = { 'broad', 'lichened' },
    desc = [[She has brought up five on this river and not one of them has a bridge of his own. She's carrying the parapet of the last one, with the lamp bracket on, for a club.]],
    blows = { { 'flattens', 'swings a length of parapet at', 80 }, { 'treads on', 'lifts a foot over', 20, 1, 0.9 } },
    drops = { { 'troll_slate', 100 }, { 'parapet_club', 7 } },
    arrive = '%s wades in from %s.', death = 'The troll dam lies down across the river, and for a moment it has a bridge.' }

kind{ id = 'under_toll', tier = 33, rank = 'boss', name = 'Old Underneath',
    desc = [[He lived under the best bridge in the realm for sixty years and never paid a penny. Then it fell on him. He has the ninth stone of it across his knees, and won't be parted from it.]],
    blows = { { 'brings a fist down on', 'swings a fist at', 65 }, { 'throws half a lamp post at', 'throws half a lamp post past', 35, 1, 1 } },
    drops = { { 'troll_slate', 100 }, { 'parapet_club', 22 }, { 'underneath_shield', 20 }, { 'drowned_lamp', 16 } },
    greeting = '"It was dry," says Old Underneath. "You wouldn\'t know what that\'s like. It was DRY."',
    death = 'Old Underneath lies back in the pool, and it closes over him. It\'s a sort of roof.' }
