-- The Marshal's hall's (design/monsters.md, 7): his own regiment, his staff and his horses, kept to the minute by his adjutant.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.winter_march.monsters.make')
local kind = make.kind

kind{ id = 'marshals_own', index = 6060, tier = 48, name = 'guardsman of the Own', names = { 'tall', 'immaculate', 'frost-plumed' }, undead = true,
    desc = [[The Marshal's Own were picked for height, and drilled till they cast one shadow. His buttons are bright. He does them every night with snow and a bit of his sleeve. There isn't much left of the
        sleeve.]],
    blows = { { 'cuts at', 'swings a guard sword at', 70 }, { 'drives a shield-rim into', 'drives a shield-rim at', 30, 3 } },
    drops = { { 'guard_sword', 3 }, { 'guard_greaves', 2 } },
    death = 'The guardsman falls at full length, without bending, as he\'d been taught.' }

kind{ id = 'horse_lancer', index = 6061, tier = 48, name = 'black horse lancer', gender = 'she', names = { 'spurred', 'cloaked', 'scar-lipped' }, undead = true,
    desc = [[One of those who ride out. There's goat hair on her boots, and a purse at her belt with foreign coins in it, and she smells of campfires. She's the only thing in this place with mud on
        it.]],
    tune = { dmg = 1.04 },
    blows = { { 'runs a lance into', 'runs a lance at', 65 }, { 'spurs', 'kicks at', 35, 3 } },
    drops = { { 'black_lance', 3 }, { 'riders_boots', 3 }, { 'black_horse_purse', 10 } },
    death = 'The lancer\'s purse bursts on the floor. It\'s all orc money.' }

kind{ id = 'staff_clerk', index = 6062, tier = 48, name = 'staff clerk', names = { 'ink-stiffened', 'narrow', 'whispering' }, undead = true,
    desc = [[He copies out the orders of the day, in triplicate. There've been no orders. He copies out that. The ink froze years ago, and he scratches it on with a nail, and it bleeds a little.]],
    tune = { hp = 0.88, dmg = 0.8 },
    spells = { { spell = make.bolt('reprimand', 'written reprimand', 'wmwr', 'cold', 54, 108, '%s reads out what\'s on your record, and it goes in like a nail, for %d damage!',
        '%s reads out what\'s on the record of %s, for %d damage!'), pct = 34 } },
    blows = { { 'drives a pen into', 'stabs a pen at', 100, 3 } },
    drops = { { 'clerks_sleeves', 3 }, { 'army_wand', 3 } },
    death = 'The clerk falls on his desk. "In triplicate," he says, and you hear it twice more, from under it.' }

kind{ id = 'black_charger', index = 6063, tier = 48, name = 'black charger', gender = 'it', names = { 'red-eyed', 'high-stepping', 'iron-shod' }, undead = true,
    desc = [[Seventeen hands, and black all over but for the frost on its lashes. It's been over the goat tracks and back more often than any goat. It'll stand to be patted by nobody but him, and
        he hasn't been down in years.]],
    tune = { hp = 1.08 }, poor = true,
    blows = { { 'comes down with both feet on', 'comes down at', 60 }, { 'savages', 'bites at', 40, 3 } },
    drops = { { 'charger_barding', 3 } },
    arrive = '%s comes in from %s, picking up its feet.',
    death = 'The black charger goes over sideways, and shakes dust out of the roof.' }

kind{ id = 'colour_serjeant', index = 6064, tier = 48, rank = 'elite', name = 'colour-serjeant', names = { 'grizzled', 'enormous', 'hoarse' }, undead = true,
    desc = [[He has the black horse on a pole, and he's never let it touch the ground. He's holding it in the crook of one arm to leave the other free. You get the impression that he does this
        a good deal.]],
    tune = { dmg = 0.94 },
    blows = { { 'splits', 'swings a poleaxe at', 70 }, { 'jabs the ferrule of the colours into', 'jabs the ferrule of the colours at', 30, 3 } },
    drops = { { 'colour_poleaxe', 5 }, { 'guard_greaves', 6 }, { 'black_horse_purse', 30 } },
    death = 'The colour-serjeant goes down by degrees, so as to lay the banner on a chair.' }

kind{ id = 'adjutant', tier = 48, rank = 'boss', name = 'Adjutant Sefton Grey', undead = true,
    desc = [[A slight, neat, grey man with a book under his arm. He looks after everything. He looks after the Marshal most of all. He'd have you know that the Marshal isn't to be disturbed, and he
        has a little crossbow in the hand under the book.]],
    blows = { { 'shoots a bolt into', 'shoots a bolt at', 45 }, { 'opens the arm of', 'flicks a paper-knife at', 55, 4 } },
    drops = { { 'adjutants_knife', 25 }, { 'adjutants_coat', 25 }, { 'adjutants_robe', 25 }, { 'adjutants_plate', 25 } },
    death = '"He\'ll want his fire made up at six," says Sefton Grey. He tries to write it down.' }
