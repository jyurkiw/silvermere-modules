-- The Temple Quarter's and the catacombs' (design/monsters.md, section 6): four thousand graves were dug for the marshal's
-- army, and there's nobody in them. The dead who do lie here were turned out to make room.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'grave_robber', index = 4500, tier = 30, name = 'grave robber', names = { 'muddy', 'puzzled', 'gaunt' },
    desc = [[He has a spade, a sack and a dark lantern. He's dug up nineteen this month, and there's been nothing in any of them but stones. It's preying on
        his mind.]],
    blows = { { 'chops a spade into', 'swings a spade at', 100 } },
    drops = { { 'coffin_plate', 40 } },
    death = 'The grave robber falls into his own hole. It fits.' }

kind{ id = 'hollow_mourner', index = 4501, tier = 30, name = 'hollow mourner', gender = 'she', names = { 'veiled', 'weeping', 'rain-soaked' }, undead = true,
    desc = [[A widow, in black to the ground. She was told to weep at a grave, and did it until there was nothing left inside the dress. There's still the
        weeping.]],
    tune = { hp = 0.92, ac = 1.04 },
    spells = { { spell = make.bolt('mourners_wail', 'thin wail', 'wail', 'Cold', 26, 58, '%s wails at you, thin and cold, for %d damage!',
        '%s wails at %s, thin and cold, for %d damage!'), pct = 30 } },
    blows = { { 'claws', 'claws at', 100, 3 } }, poor = true,
    arrive = '%s drifts in from %s.', death = 'The mourner\'s veil settles on the grass, quite empty, and dry.' }

kind{ id = 'false_penitent', index = 4502, tier = 30, name = 'false penitent', names = { 'barefoot', 'hooded', 'groaning' },
    desc = [[He goes on his knees from shrine to shrine, whipping himself, and misses every time. The whip has lead in it. He gets his takings from people who stop to
        be sorry for him.]],
    tune = { dmg = 1.15 },
    blows = { { 'whips', 'cracks a leaded whip at', 80, 3 }, { 'headbutts', 'jerks his head at', 20, 1, 0.8 } },
    drops = { { 'penitents_robe', 4 } },
    death = 'The penitent falls on his face, and for once he means it.' }

kind{ id = 'temple_gargoyle', index = 4503, tier = 30, name = 'gargoyle', gender = 'it', names = { 'lead-spouted', 'mossy', 'dog-faced' },
    desc = [[It was carved to frighten off evil, and it was good at it. Then it looked down at what went on in the cloister, and got off the roof.]],
    tune = { hp = 1.05, dr = 1.4, dmg = 0.95 }, poor = true,
    blows = { { 'rakes stone claws over', 'swipes stone claws at', 70 }, { 'drops on', 'drops at', 30, 1 } },
    arrive = '%s drops down from %s.', death = 'The gargoyle hardens, with a crack, in the middle of a snarl.' }

kind{ id = 'almoners_bailiff', index = 4504, tier = 30, rank = 'elite', name = 'almoner\'s bailiff', names = { 'shaven', 'pious', 'bull-necked' },
    desc = [[He collects for the poor. He has a mace with a bowl on the end of it, and he's never had to ask twice.]],
    blows = { { 'brings an alms-mace down on', 'swings an alms-mace at', 80 }, { 'kicks', 'kicks at', 20, 2, 0.8 } },
    drops = { { 'bailiffs_mace', 6 }, { 'coffin_plate', 40 } },
    death = 'The bailiff falls, and coins go all over the flags. Nobody picks them up. They\'re waiting till you\'ve gone.' }

kind{ id = 'almoner_crewe', tier = 30, rank = 'boss', name = 'Almoner Crewe',
    desc = [[Anselm Crewe buried four thousand men in a week, and drew their pensions. He's round and pink and kindly, in cloth of silver. Bags of money are sewn along the
        hem, and he moves like a bell.]],
    blows = { { 'swings his hem of coin into', 'swings his hem of coin at', 50, 2 }, { 'lays a burning hand on', 'reaches a burning hand to', 50, 2 } },
    drops = { { 'almoners_vestment', 20 }, { 'bell_of_alms', 18 } },
    greeting = '"They did die," says the Almoner. "It was only a matter of when. I was a little previous."',
    death = 'The Almoner\'s hem splits. It goes on ringing for a long time, down between the stones.' }

-- ---------------------------------------------------------------- the catacombs, z -1

kind{ id = 'restless_conscript', index = 4510, tier = 32, name = 'restless conscript', names = { 'nameless', 'jawless', 'dusty' }, undead = true,
    desc = [[He lay under his own name for a hundred years. They took the stone for somebody who isn't dead. He's got up to look for it.]],
    blows = { { 'hacks at', 'swings a rusted blade at', 100 } },
    drops = { { 'conscripts_shield', 4 } },
    death = 'The conscript lies down where he is, and puts his hands together.' }

kind{ id = 'ossuary_crawler', index = 4511, tier = 32, name = 'ossuary crawler', gender = 'it', names = { 'rattling', 'many-handed', 'skull-backed' }, undead = true,
    desc = [[The bones on the shelves were sorted by kind. Something has gone along and helped itself: a great many hands, for feet, and a long back made of
        jaws.]],
    tune = { hp = 1.08 }, poor = true,
    blows = { { 'snatches at', 'snatches at the air by', 100 } },
    arrive = '%s comes rattling in from %s.', death = 'The crawler falls into its parts. Some of the hands go on a little way.' }

kind{ id = 'pall_wraith', index = 4512, tier = 32, name = 'pall wraith', gender = 'it', names = { 'black', 'cold', 'billowing' }, undead = true,
    desc = [[A velvet cloth that's lain on a coffin, and got up with the shape of it still in it. There's a crown worked on it, in silver thread. It smells of
        lilies.]],
    tune = { hp = 0.9, ac = 1.05 },
    spells = { { spell = make.bolt('pall_cold', 'breath of the vault', 'vlt', 'Cold', 34, 74, '%s folds over you, and the cold goes in for %d damage!',
        '%s folds over %s, and the cold goes in for %d damage!'), pct = 40 } },
    blows = { { 'smothers', 'billows at', 100 } }, poor = true, drops = { { 'pall_robe', 4 } },
    arrive = '%s slides in from %s, along the floor.', death = 'The cloth falls, and it\'s only a cloth.' }

kind{ id = 'bell_knight', index = 4514, tier = 32, rank = 'elite', name = 'bell-bound knight', names = { 'kneeling', 'crowned', 'headless' }, undead = true,
    desc = [[A stone knight off the top of a tomb, with his feet still on a small stone dog. He gets up whenever the bell goes. It went, once, all night, and nobody told him
        to stop.]],
    blows = { { 'hews', 'swings a stone sword at', 100 } },
    drops = { { 'conscripts_shield', 8 } }, tune = { dr = 1.4 },
    death = 'The knight lies down again, with his hands on his sword. The small stone dog puts its head on his feet.' }

kind{ id = 'the_unnamed', tier = 32, rank = 'boss', name = 'the Unnamed', gender = 'it', undead = true,
    desc = [[When they chiselled the names off, the names had to go somewhere. This is all of them, in the shape of a tall man in a hood made out of small torn sounds. It'd like
        one more.]],
    poor = true, blows = { { 'reaps', 'sweeps a scythe at', 70 }, { 'whispers to', 'whispers at', 30, 1, 0.9 } },
    drops = { { 'unnamed_scythe', 25 } },
    death = 'The Unnamed says a name, and then another. It goes on for some time. When it\'s finished there\'s nobody there.' }

person{ id = 'sister_ebba', name = 'Sister Ebba', gender = 'she',
    desc = [[The sexton's a tall nun in gumboots, with earth to the elbows. She's leaning on a spade, and she's angry, and has been for years, and it's kept her
        warm.]],
    greeting = '"Are you burying, or visiting?" says Sister Ebba. "If it\'s one of the MARSHAL\'s, there\'s no need to take your hat off."',
    death = 'Sister Ebba falls. She\'d dug one for herself, and it has people in it.',
    answers = {
        { 'MARSHAL', '"Four thousand graves, in seven days," she says. "Plague. No opening the lids. I was a novice, and I was on the ropes. I weigh nine stone. I let one down by '
            .. 'myself." She looks at you. "It\'s about the SEAL?"' },
        { 'SEAL', 'She puts the spade into the ground, and leaves it standing there.', clause = 'royal_city_ebba' },
        { 'ALMONER', '"He read the service over them. All four thousand. Then he went and signed for the pensions." She spits. "He\'s in the chapter house, off the cloister, '
            .. 'counting."', clause = 'royal_city_ebba_almoner' },
        { 'GATE', '"I don\'t know why it was shut. I know what I buried," says Sister Ebba. "It was turnips."' },
    } }

person{ id = 'luke_amory', name = 'Verger Luke Amory',
    desc = [[A little old verger with a long pole for lighting candles. He keeps glancing up into the roof, as you do in a room with a wasp.]],
    greeting = '"Eleven came down off the roof on Tuesday," whispers the verger. "There\'s a lot of ROOF."',
    death = 'The verger falls, and his pole puts out a candle as it goes.',
    answers = {
        { 'ROOF', 'He draws you behind a pillar.', clause = 'royal_city_luke' },
        { 'BELLS', '"We rang all night, when they marched, to call them HOME," says the verger. "It\'s in the ringing book, up the tower. The council had them stopped at dawn. '
            .. 'Nobody ever rang them down. You\'re supposed to ring down."' },
        { 'HOME', '"There\'s a peal for it. And there\'s a peal to say that they\'ve come, and may stand down. Some nights the ropes start up by themselves. Then '
            .. 'there\'s somebody walking about downstairs."' },
        { 'GATE', '"It\'s the end of the world," says the verger. "It happened out there first. We\'ll get it later on. Things reach us late."' },
    } }

person{ id = 'mother_alys', name = 'Mother Alys', gender = 'she',
    desc = [[She runs the hospice with four nuns and a bucket. She has very kind eyes, and a grip like a farrier.]],
    greeting = '"Lie down," says Mother Alys. "You\'re not well. Nobody is."', death = 'Mother Alys lies down.' }
