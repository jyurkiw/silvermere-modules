-- The mines' (section 7): what comes in when the lamps go out.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'blind_crawler', index = 5600, tier = 39, name = 'blind crawler', gender = 'it', names = { 'pallid', 'tapping', 'damp' },
    desc = [[It's a thing like a prawn, as long as a cart, and it's never needed eyes. It taps. It tapped the wall, and the roof, and a boot, and now it's tapping quicker.]],
    tune = { hp = 0.96, ac = 1.05, dmg = 1.15 }, poor = true, follow = 55,
    blows = { { 'nips', 'snaps a claw at', 70, 3 }, { 'spears', 'jabs a feeler at', 30, 2, 1.1 } },
    drops = { { 'crawler_shell', 30 }, { 'crawlershell_greaves', 3 } },
    arrive = '%s taps its way in from %s.', death = 'The crawler taps once or twice more, slower, and gets no answer.' }

kind{ id = 'deep_troll', index = 5601, tier = 39, name = 'deep troll', names = { 'coal-black', 'ore-crusted', 'muttering' },
    desc = [[He's never seen the sky, and has been told about it, and doesn't believe a word. There's good ore grown into his back. Dwarves used to come and chip at it, and he misses the company.]],
    tune = { hp = 1.1, ac = 0.97 },
    blows = { { 'pounds', 'swings a pit prop at', 75 }, { 'bites', 'snaps at', 25, 2, 1.1 } },
    drops = { { 'raw_ore', 35 }, { 'pit_maul', 3 } },
    arrive = '%s shoulders in from %s.', death = 'The troll leans on the wall and becomes some of it.' }

kind{ id = 'iron_eater', index = 5602, tier = 39, name = 'iron-eater', gender = 'it', names = { 'rust-red', 'clinking', 'greedy' },
    desc = [[A beetle the size of an anvil, and it has eaten the anvil. It ate forty yards of rail this week. It doesn't want you at all. It wants your buckles.]],
    tune = { hp = 0.94, ac = 1.1, dr = 1.6, dmg = 0.96 }, poor = true, follow = 30,
    blows = { { 'shears at', 'shuts its jaws by', 100 } },
    drops = { { 'fell_steel', 2 }, { 'raw_ore', 20 }, { 'beetle_plate', 3 } },
    arrive = '%s clanks in from %s.', death = 'The iron-eater tips over on its back, and nails fall out of it for some time.' }

kind{ id = 'snuffer', index = 5603, tier = 39, name = 'snuffer', gender = 'it', names = { 'soft', 'fluttering' },
    desc = [[It's grey, and soft, and as wide as a bed, and it has no edges. It comes to a light as a moth does, only it's the light that dies of it. Yours has gone down by half.]],
    tune = { hp = 0.86, dmg = 0.7 }, poor = true, follow = 60,
    spells = { { spell = make.bolt('snuffers_dark', 'patch of dark', 'hfdk', 'Cold', 38, 84, '%s wraps you in a %s, for %d damage!', '%s wraps a %s round %s, for %s damage!'), pct = 50 } },
    blows = { { 'brushes', 'flutters at', 100, 3 } },
    drops = { { 'snuffer_down', 3 }, { 'miners_lamp', 20 } },
    arrive = '%s settles in from %s, and it gets darker.', death = 'The snuffer comes apart like a cobweb, and eleven small lights go up out of it.' }

kind{ id = 'gallery_worm', index = 5609, tier = 39, rank = 'elite', name = 'gallery worm', gender = 'it', names = { 'ringed' },
    desc = [[A good many of these galleries weren't dug by dwarves. They only put the props in after. It has a mouth like the business end of a drain, and it's come back for the props.]],
    tune = { hp = 1.08 }, poor = true,
    blows = { { 'grinds', 'closes its mouth on where you were, and not on', 65 }, { 'rolls over', 'heaves past', 35, 1, 1 } },
    drops = { { 'raw_ore', 100 }, { 'wormtooth_pick', 7 }, { 'fell_steel', 10 } },
    arrive = '%s comes through the wall, near %s.', death = 'The worm stops, all along its length, one ring after another.' }

kind{ id = 'lamp_eater', tier = 39, rank = 'boss', name = 'the Lamp-Eater', gender = 'it',
    desc = [[You can see where it is, because there's nothing there. It has eaten four hundred lamps, and the men's names for them. Round the edge of it, a long way in, they're all still burning.]],
    blows = { { 'folds over', 'spreads itself over', 60 }, { 'puts cold fingers into', 'puts cold fingers past', 40, 3 } },
    drops = { { 'miners_lamp', 100 }, { 'fell_steel', 40 }, { 'lampeater_hood', 20 }, { 'swallowed_lantern', 18 }, { 'dark_robe', 18 } },
    death = 'It\'s like a door opening. Four hundred small yellow flames come out of the Lamp-Eater, and go off down the galleries, each to its own hook.' }
