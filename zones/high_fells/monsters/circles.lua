-- The moor's (section 4): stones that aren't, the peat's, and those who sing to both.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'walking_stone', index = 5300, tier = 37, name = 'walking stone', gender = 'it', names = { 'leaning', 'white-topped', 'weathered' },
    desc = [[It's a standing stone, with the grass worn away at its foot like all the rest. It's only that it was over there. There's lichen on it in the shape of somebody's beard.]],
    tune = { hp = 1.08, ac = 1.08, dr = 1.4, dmg = 0.96 }, poor = true, follow = 20,
    blows = { { 'falls on', 'falls past', 60, 1, 0.95 }, { 'grinds against', 'leans on', 40 } },
    drops = { { 'heart_flint', 30 } },
    arrive = '%s is suddenly here, from %s.', death = 'The stone cracks from top to bottom, and there\'s a hollow in it the shape of a man sitting.' }

kind{ id = 'peat_man', index = 5301, tier = 37, name = 'peat man', names = { 'brown', 'plaited', 'smiling' }, undead = true,
    desc = [[He's brown, and well preserved, and there's a cord round his neck that he's forgotten to take off. He's polite. He'd like somebody to stand where he's been standing.]],
    tune = { hp = 1.02 },
    blows = { { 'takes by the wrists and pulls at', 'reaches both hands to', 60 }, { 'chokes', 'throws a loop of cord at', 40, 2, 1.1 } },
    drops = { { 'braided_cord', 3 }, { 'peat_torc', 3 } },
    arrive = '%s gets up out of the ground, by way of %s.', death = 'The peat man bows, and goes on bowing until he\'s flat.' }

kind{ id = 'stone_singer', index = 5302, tier = 37, name = 'stone-singer', gender = 'she', names = { 'grey-haired', 'barefoot', 'droning' },
    desc = [[A giantess, very old, as thin as they come, with her eyes shut and one hand flat on a stone. She holds one note. It's the one that the stone's made of, and you've some of it in you.]],
    tune = { hp = 0.88, dmg = 0.72, ac = 0.96 },
    spells = { { spell = make.bolt('stone_note', 'low note', 'hfln', 'Stone', 34, 76, '%s finds a %s in your bones, and it breaks %d out of you!', '%s finds a %s in the bones of %s, and it breaks %s out of them!'), pct = 45 } },
    blows = { { 'strikes', 'swings a singing-staff at', 100 } },
    drops = { { 'singing_staff', 3 }, { 'moorgrass_slippers', 3 } },
    arrive = '%s comes in from %s, and the stones turn.', death = 'The note stops. It\'s some time before you can hear the wind.' }

kind{ id = 'lintel', index = 5309, tier = 37, rank = 'elite', name = 'lintel', gender = 'it', names = { 'striding' },
    desc = [[Two uprights and one across the top. It was a door for something, once, and it has gone to look for it. It walks like a man carrying a table by himself.]],
    tune = { ac = 1.05, dr = 1.3 }, poor = true,
    blows = { { 'stamps on', 'brings a leg down by', 70 }, { 'shuts on', 'steps over', 30, 1, 1 } },
    drops = { { 'heart_flint', 100 }, { 'lintel_greaves', 7 } },
    arrive = '%s walks over the wall from %s.', death = 'The lintel gets one leg over the other, and that\'s that.' }

kind{ id = 'the_thirteenth', tier = 37, rank = 'boss', name = 'the Thirteenth', gender = 'it',
    desc = [[There are twelve in the ring. There have always been twelve. You've counted them three times now, and this is the one you keep getting to last. It has no lichen on it at all.]],
    tune = { dr = 1.3 },
    blows = { { 'falls on', 'falls past', 60, 1, 0.95 }, { 'closes on', 'closes in on', 40 } },
    drops = { { 'heart_flint', 100 }, { 'thirteenth_helm', 20 }, { 'still_ring', 18 }, { 'counting_rod', 18 } },
    death = 'The Thirteenth falls outward, and breaks. You count. Twelve. You count them again, for the pleasure of it.' }
