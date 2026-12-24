-- Underfell's (section 6): giants who've come in for the spoons, and dwarves who were woken wrong.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'hall_looter', index = 5500, tier = 39, name = 'giant looter', names = { 'stooping', 'dusty', 'clanking' },
    desc = [[He's bent double under a ceiling that wasn't made for him, and he's wearing four saucepans and a chandelier. He's bumped his head a hundred times today and you're going to pay for it.]],
    tune = { hp = 1.05 },
    blows = { { 'clubs', 'swings a table leg at', 70 }, { 'butts', 'lowers his head at', 30, 1, 0.9 } },
    drops = { { 'giants_buckle', 35 }, { 'hold_silver', 25 }, { 'dwarf_mail_leggings', 3 } },
    arrive = '%s squeezes in from %s.', death = 'The looter falls on his face, and all the saucepans ring.' }

kind{ id = 'broken_sleeper', index = 5501, tier = 39, name = 'broken sleeper', gender = 'it', names = { 'cracked', 'grey', 'staring' },
    desc = [[It's a dwarf, sitting. No: it was sitting. Somebody hit it with a hammer to see if there was gold inside, and it has got up. The face is stone, and there's nobody in it.]],
    tune = { hp = 1.02, ac = 1.06, dr = 1.5, dmg = 0.98 }, poor = true, follow = 20,
    blows = { { 'strikes', 'swings a stone fist at', 75 }, { 'embraces', 'puts out its arms to', 25, 1, 0.95 } },
    drops = { { 'beard_bead', 30 }, { 'sleepers_gauntlets', 3 } },
    arrive = '%s walks in from %s, knees bent, as it sat.', death = 'The sleeper sits down again. It puts its hands on its knees.' }

kind{ id = 'door_dog', index = 5502, tier = 39, name = 'door dog', gender = 'it', names = { 'granite', 'basalt', 'worn-nosed' },
    desc = [[Dwarves like a dog by the door and don't like the hair. This one was carved, and told. They meant it to stop giants, and nobody has told it that you aren't one.]],
    tune = { hp = 0.95, ac = 1.05, dr = 1.4, dmg = 1.02 }, poor = true, follow = 60,
    blows = { { 'bites', 'snaps at', 100, 3 } },
    drops = { { 'dog_collar_iron', 3 } },
    arrive = '%s comes in from %s, clicking.', death = 'The door dog lies down across the threshold, in two pieces, and is a good dog.' }

kind{ id = 'hearth_ghast', index = 5503, tier = 39, name = 'hearth ghast', gender = 'it', names = { 'guttering', 'soot-winged' }, undead = true,
    desc = [[When three hundred fires are let go out in a week, something's left in the chimneys. It has a warm red middle and long black sleeves. It would like to be lit. You'd burn.]],
    tune = { hp = 0.88, dmg = 0.74 }, poor = true,
    spells = { { spell = make.bolt('ghasts_breath', 'back-draught', 'hfbd', 'Hot', 36, 82, '%s breathes a %s over you, for %d damage!', '%s breathes a %s over %s, for %s damage!'), pct = 45 } },
    blows = { { 'smothers', 'reaches its sleeves for', 100 } },
    drops = { { 'soot_robe', 3 }, { 'cold_ember', 25 } },
    arrive = '%s comes down the chimney, from %s.', death = 'The red goes out of the ghast, and there\'s a drift of soot, and a cricket starts.' }

kind{ id = 'stone_thane', index = 5509, tier = 39, rank = 'elite', name = 'stone thane', gender = 'it', names = { 'crowned', 'long-bearded' },
    desc = [[This one sat a hundred years before the rest of them, on a chair with a canopy, and it was woken with a pickaxe. It has the pickaxe now. It has the chair as well.]],
    tune = { dr = 1.4 },
    blows = { { 'picks', 'swings a pickaxe at', 70 }, { 'throws a chair at', 'throws a chair past', 30, 1, 1 } },
    drops = { { 'beard_bead', 100 }, { 'thanes_helm', 7 }, { 'fell_steel', 8 } },
    arrive = '%s walks in from %s, and dust comes down.', death = 'The thane goes back to its chair, or to where it was, and sits, and cracks across.' }

kind{ id = 'warden_kettil', tier = 39, rank = 'boss', name = 'Warden Kettil', gender = 'he',
    desc = [[He sat down facing the door, with his axe across his knees and his helmet on, in case. It was the giants' hammers that woke him. He's stone to the eyes, and he's still on watch.]],
    tune = { dr = 1.3 },
    blows = { { 'hews', 'swings a doorward\'s axe at', 70 }, { 'shuts his shield on', 'rams a stone shield at', 30, 1, 1 } },
    drops = { { 'beard_bead', 100 }, { 'wardens_axe', 20 }, { 'watch_plate', 18 }, { 'fell_steel', 40 } },
    greeting = '"WORD," says Warden Kettil.',
    death = 'Kettil grounds his axe. "Relieved?" he says. He looks past you at the door, and there\'s nobody else to say it. He sits down, and he doesn\'t get up.' }
