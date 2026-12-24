-- Under the ice (design/monsters.md, 5): what swims in it, who's lodging in it, and whom they pay.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.winter_march.monsters.make')
local kind = make.kind

kind{ id = 'glass_pike', index = 6040, tier = 44, name = 'glass pike', gender = 'it', names = { 'long', 'clear', 'needle-toothed' },
    desc = [[It swims in the ice as other fish do in water. You see a crooked place in the wall go by, with teeth at one end of it. You can see right through it to its breakfast, which had a
        hat.]],
    tune = { hp = 0.9, ac = 1.05, dmg = 1.05 }, poor = true,
    blows = { { 'comes out of the wall and bites', 'comes out of the wall at', 100 } },
    drops = { { 'pike_tooth_knife', 3 }, { 'heart_of_ice', 25 } },
    arrive = '%s swims in through the ice, from %s.',
    death = 'The pike goes to pieces on the floor, like a dropped decanter.' }

kind{ id = 'ice_lodger', index = 6041, tier = 44, name = 'lodger in the ice', names = { 'ancient', 'tattooed', 'yellow' }, undead = true,
    desc = [[He walked out on the ice with a stone axe, before there were kings, and it took him in. He has blue dots on his shins and a bag of sloes. He's cross at being woken, and thinks that it was
        you.]],
    tune = { hp = 1.05 },
    blows = { { 'chops at', 'swings a stone axe at', 65 }, { 'batters', 'batters at', 35, 4 } },
    drops = { { 'lodgers_axe', 3 }, { 'heart_of_ice', 25 } },
    death = 'The lodger lies back in the wall, and it freezes over him, and he looks a good deal more comfortable.' }

kind{ id = 'hoar_spider', index = 6042, tier = 44, name = 'hoar spider', gender = 'she', names = { 'white', 'glittering', 'delicate' },
    desc = [[She's the size of a pony, and made mostly of rime. What you took for frost along the walls is what she's hung there. She has eight eyes like drops of water, and the lamp's in each of them, upside
        down.]],
    tune = { hp = 0.9, dmg = 0.85 }, poor = true,
    spells = { { spell = make.bolt('rime_thread', 'rime thread', 'wmrt', 'cold', 44, 90, '%s flings a loop of rime about you, and it closes, for %d damage!',
        '%s flings a loop of rime about %s, and it closes, for %d damage!'), pct = 30 } },
    blows = { { 'stabs a foot through', 'stabs a foot at', 100, 3 } },
    drops = { { 'rime_silk_slippers', 3 }, { 'heart_of_ice', 25 } },
    death = 'The spider draws in her legs, one at a time, and is a snowflake, a big one, with a crack in it.' }

kind{ id = 'cold_drake', index = 6043, tier = 46, name = 'cold drake', gender = 'it', names = { 'young', 'milk-white', 'quarrelsome' },
    desc = [[One of this century's brood: twelve feet from nose to tail, and no wings, for there's nowhere down here to use them. Its breath falls out of its mouth and goes along the
        floor.]],
    tune = { hp = 1.02, dmg = 0.92 }, poor = true,
    spells = { { spell = make.bolt('drake_breath', 'cold breath', 'wmdb', 'cold', 50, 100, '%s breathes on you, and your coat goes white, for %d damage!',
        '%s breathes on %s, and their coat goes white, for %d damage!'), pct = 28 } },
    blows = { { 'mauls', 'lunges at', 60 }, { 'lashes', 'lashes its tail at', 40, 3 } },
    drops = { { 'drakescale_gauntlets', 3 }, { 'heart_of_ice', 35 } },
    death = 'The drake lets its breath go, all of it, and the floor smokes for some time.' }

kind{ id = 'frozen_pontooneer', index = 6044, tier = 46, name = 'frozen pontooneer', names = { 'blue', 'bearded', 'heavy-handed' }, undead = true,
    desc = [[A boatman of the bridging train, in a tarred coat, up to the knees in the floor. He gets his legs out one after another to come at you. He thinks that you've come about the
        boats. He's been told that nobody's to touch the boats.]],
    blows = { { 'brings a boathook down on', 'swings a boathook at', 70 }, { 'cuffs', 'cuffs at', 30, 3 } },
    drops = { { 'tarred_coat', 3 }, { 'blue_salt', 20 } },
    death = 'The pontooneer sits down on the ice, and takes up an oar that isn\'t there, and pulls.' }

kind{ id = 'old_guard', index = 6045, tier = 46, rank = 'elite', name = 'bronze-helmed lodger', names = { 'huge', 'silent', 'gold-ringed' }, undead = true,
    desc = [[He went with his king into the ice, and he was proud to. He has a bronze helm with boars on the cheeks and a sword with rings in the hilt, one for every man who asked to serve with him. There's no
        king here now. He'd like a word with whoever took him.]],
    blows = { { 'cuts at', 'swings a ringed sword at', 75, 2 }, { 'rams a bronze brow into', 'rams his head at', 25, 3 } },
    drops = { { 'ringed_sword', 5 }, { 'boar_helm', 5 }, { 'heart_of_ice', 50 } },
    death = 'The rings chime on the hilt, all together. The old guard goes down on one knee, and stays like that.' }

kind{ id = 'the_landlady', tier = 46, rank = 'boss', name = 'the Landlady', gender = 'she',
    desc = [[An ice wyrm, as long as a street, and older than the hills on top of her. You could walk past her for some time before you noticed that the wall was breathing. An eye opens. It's as big as a
        cartwheel, and has a man in it, very small. It's you.]],
    tune = { hp = 1.2, dmg = 1.05, exp = 1.2 }, poor = true,
    blows = { { 'closes her jaws on', 'snaps her jaws at', 50 }, { 'rakes', 'rakes at', 50, 3 } },
    drops = { { 'wyrmscale_plate', 25 }, { 'wyrm_tooth_spear', 25 }, { 'eye_of_the_wyrm', 25 }, { 'wyrmskin_robe', 25 } },
    death = 'The Landlady puts her great head down along the floor, sighs, and is part of the mountain. All through the ice you can hear people turning over in their beds.' }
