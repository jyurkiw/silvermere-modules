-- The burned halls' (design/monsters.md, 4): the hillmen, living and dead, and what goes with them.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.winter_march.monsters.make')
local kind = make.kind

kind{ id = 'hill_reaver', index = 6030, tier = 44, name = 'hill reaver', names = { 'soot-faced', 'scarred', 'long-haired' },
    desc = [[He has soot rubbed into his cheeks, in two lines, and he puts it on fresh every morning out of what was his grandmother's roof. He's twenty-five. He's never slept in a
        house. He sees the royal make of your belt.]],
    blows = { { 'hews at', 'swings a bearded axe at', 70 }, { 'drives a knee into', 'grabs for', 30, 3 } },
    drops = { { 'bearded_axe', 3 } },
    death = 'The reaver falls, and there\'s nothing written on his face at all, under the soot.' }

kind{ id = 'hill_bowwoman', index = 6031, tier = 44, name = 'hill bowwoman', gender = 'she', names = { 'grey-eyed', 'wolf-cloaked', 'lean' },
    desc = [[A tall woman with a bow of yew and horn, and a coat of soot-wolf. She lets you see her. It's manners, in the hills: you ought to know who it was.]],
    tune = { hp = 0.9, dmg = 1.05 },
    blows = { { 'sends an arrow through', 'sends an arrow past', 100, 3 } },
    drops = { { 'horn_bow', 3 }, { 'wolf_cloak', 3 } },
    death = 'The bowwoman nods, as if you\'d said something sensible, and falls.' }

kind{ id = 'hearth_wight', index = 6032, tier = 44, name = 'hearth-wight', names = { 'charred', 'crouching', 'cold' }, undead = true,
    desc = [[One of the hillmen's grandfathers, burned black, sitting on his heels in front of a hearth that's gone out. He holds his hands out to it. When you come between them and the ashes he looks up,
        and you see how cold he is.]],
    tune = { hp = 1.06 },
    blows = { { 'takes hold of', 'reaches both hands to', 60, 3 }, { 'drags a burnt roof-tree across', 'swings a burnt roof-tree at', 40 } },
    drops = { { 'wights_torc', 3 } },
    death = 'The hearth-wight folds up small. There\'s a little warmth in the ash where he was sitting.' }

kind{ id = 'soot_wolf', index = 6033, tier = 44, name = 'soot-wolf', gender = 'she', names = { 'black', 'ember-eyed', 'mangy' },
    desc = [[They were white once. They've denned in the ashes for eleven generations and the cubs are born black. She leaves prints like burnt paper on the snow. She used to sleep across somebody's
        feet.]],
    tune = { hp = 0.92, dmg = 1.3, exp = 0.92 }, poor = true,
    blows = { { 'tears at', 'springs at', 70, 3 }, { 'hamstrings', 'circles behind', 30 } },
    drops = { { 'wolfskin_leggings', 3 } },
    death = 'The soot-wolf rolls over on her side, and leaves a black shape on the snow, like a door.' }

kind{ id = 'ash_wife', index = 6034, tier = 44, name = 'ash-wife', gender = 'she', names = { 'keening', 'grey', 'barefoot' },
    desc = [[She keens for the three halls. She does it properly, a verse for each room and who slept there, and it takes from dusk to dawn. She carries the ashes in her apron. When she throws them, they
        remember what they were.]],
    tune = { hp = 0.88, dmg = 0.8 },
    spells = { { spell = make.bolt('thrown_ash', 'thrown ash', 'wmta', 'hot', 46, 96, '%s throws a handful of ash at you, and it\'s burning again, for %d damage!',
        '%s throws a handful of ash at %s, and it\'s burning again, for %d damage!'), pct = 36 } },
    blows = { { 'claws', 'claws at', 100, 3 } },
    drops = { { 'ash_apron', 3 } },
    death = 'The ash-wife stops in the middle of a line. Somebody else, a long way off, takes it up.' }

kind{ id = 'hall_warden', index = 6035, tier = 44, rank = 'elite', name = 'hall-warden', names = { 'silver-haired', 'broad', 'grim' },
    desc = [[Each hall had a warden, to stand at the door and ask people their names. There isn't any door. He stands where it was. You can see the hinge-post beside him, and he puts his hand on it,
        sometimes, to lean.]],
    blows = { { 'brings a two-handed axe down on', 'swings a two-handed axe at', 75 }, { 'slams a shield into', 'shoves a shield at', 25, 3 } },
    drops = { { 'wardens_shield', 5 }, { 'bearded_axe', 6 } },
    death = 'The warden goes down across the threshold. You\'ll have to step over him. He\'d thought of that.' }

kind{ id = 'skarde', tier = 44, rank = 'boss', name = 'Skarde Halfburned',
    desc = [[He went back in for his sister. That was twenty-two years ago, and he was sixteen, and he's burned down one whole side of him. He sits in the one chair with an axe across his knees and
        a torch in his hand, and he's quite calm.]],
    blows = { { 'cleaves', 'swings a great axe at', 65 }, { 'thrusts a torch into the face of', 'thrusts a torch at', 35, 3 } },
    drops = { { 'halfburned_axe', 25 }, { 'halfburned_coat', 25 }, { 'halfburned_mask', 25 } },
    death = '"There," says Skarde. "I\'m coming out." He looks past you, at a door that isn\'t there, and somebody seems to be in it.' }
