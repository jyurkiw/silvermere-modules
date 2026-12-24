-- Those who only come with an event (events/): the reivers, the one who sings the storm in, and what it lights as it goes over.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'giant_reiver', tier = 35, script = true, name = 'giant reiver', names = { 'blackened', 'grinning', 'shin-wrapped' },
    desc = [[He's put soot on his face, and sacking on his boots, and he's still fourteen feet tall. There's a rope over his shoulder with a loop at each end, cow size.]],
    tune = { exp = 0.8, hp = 0.9, dmg = 0.9 },
    blows = { { 'clubs', 'swings a gatepost at', 100 } },
    drops = { { 'giants_buckle', 20 } },
    arrive = '%s comes over the rise from %s.', death = 'The reiver drops the rope, and then himself.' }

kind{ id = 'reiver_captain', tier = 35, rank = 'elite', script = true, name = 'reiver captain', names = { 'whispering' },
    desc = [[It's he who does the shushing. He has a cow bell round his neck with a sock in it, as an example to the others, and a list, and he can't read it.]],
    blows = { { 'clubs', 'swings a yoke at', 80 }, { 'kicks', 'aims a boot at', 20, 1, 0.9 } },
    drops = { { 'giants_buckle', 100 }, { 'drovers_goad', 7 } },
    arrive = '%s comes over the rise from %s.', death = 'The captain says "Shh," and takes his own advice.' }

kind{ id = 'storm_singer', tier = 37, rank = 'elite', script = true, name = 'storm-singer', gender = 'she',
    desc = [[She's standing in the ring with her hair straight up and her arms out, and it's coming down to her from every side, like dogs to a whistle. She's a very old giantess and she's having a lovely time.]],
    tune = { dmg = 0.9 },
    spells = { { spell = make.bolt('storm_stroke', 'stroke of lightning', 'hfsl', 'Lightning', 48, 100, '%s hands you a %s, for %d damage!', '%s hands a %s to %s, for %s damage!'), pct = 40 } },
    blows = { { 'strikes', 'swings a singing-staff at', 100 } },
    drops = { { 'singing_staff', 15 }, { 'stormglass_pendant', 12 } },
    death = 'The storm-singer brings her arms down, slowly, and the wind goes down with them. "Well," she says. "That was a good one."' }

kind{ id = 'cinder_thing', tier = 33, script = true, name = 'cinder thing', gender = 'it', names = { 'crackling', 'small', 'leaping' },
    desc = [[It's a bit of the heather that hasn't been told it's dead. It has a middle, and some legs, and they're all on fire. It's looking for more heather.]],
    tune = { exp = 0.6, hp = 0.6, dmg = 0.7 }, poor = true,
    blows = { { 'burns', 'jumps at', 100, 3 } },
    arrive = '%s jumps the path from %s.', death = 'You stamp on it until it\'s only black.' }
