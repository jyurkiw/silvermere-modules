-- The Heights' (design/monsters.md, section 9): what people with everything do when there's nothing coming in. Its servants wear masks, so
-- that nobody need remember which of them went hungry.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'masked_footman', index = 4700, tier = 32, name = 'masked footman', names = { 'powdered', 'silver-masked', 'stiff' },
    desc = [[White gloves, a white wig, and a white face that's been painted on tin. It's got a smile. He's carrying a covered dish. There's a mace under the cover.]],
    blows = { { 'clubs', 'swings a silver mace at', 100 } },
    drops = { { 'footmans_coif', 4 } },
    death = 'The footman folds up, as he was taught, without a noise. The tin face goes on smiling.' }

kind{ id = 'hired_duellist', index = 4701, tier = 32, name = 'hired duellist', gender = 'she', names = { 'scented', 'bored', 'scar-lipped' },
    desc = [[She kills people for a purse and a supper. Lately it's mostly for the supper. A silver rose is pinned to her collar, and she keeps touching it, to see if it's still
        paid for.]],
    tune = { hp = 0.94, ac = 1.05, dmg = 1.04 },
    blows = { { 'runs through', 'lunges at', 60 }, { 'flicks a cut across', 'flicks a cut at', 40, 4 } },
    drops = { { 'duellists_rapier', 4 } },
    death = 'The duellist salutes, and gets it nearly right.' }

kind{ id = 'hunting_cat', index = 4702, tier = 32, name = 'hunting cat', gender = 'it', names = { 'spotted', 'jewelled', 'starved' },
    desc = [[A spotted cat as long as a sofa, with emeralds in its collar and its ribs showing. The family can't afford to feed it. They haven't said so to anyone but the
        cat.]],
    tune = { hp = 0.92, dmg = 1.06 }, poor = true, follow = 70,
    blows = { { 'rakes', 'swipes at', 70, 3 }, { 'bites', 'springs at', 30, 1 } },
    arrive = '%s slips in from %s, low to the ground.', death = 'The cat stretches out on its side, as if there were sun.' }

kind{ id = 'topiary_beast', index = 4703, tier = 32, name = 'topiary beast', gender = 'it', names = { 'box', 'yew', 'holly' },
    desc = [[It was a bear, and then a new gardener thought it would look better as a lion, and there's some swan left at the back. It's been clipped every week for eighty
        years. It's got hold of the shears.]],
    tune = { hp = 1.08, dr = 1.2 }, poor = true,
    blows = { { 'snips at', 'snaps a pair of shears at', 60, 3 }, { 'drags thorns over', 'swings a thorny paw at', 40, 2 } },
    arrive = '%s rustles in from %s.', death = 'The beast lets its shape go. It\'s a bush, and rather an untidy one.' }

kind{ id = 'house_champion', index = 4704, tier = 32, rank = 'elite', name = 'house champion', names = { 'golden', 'undefeated', 'melancholy' },
    desc = [[Each great house keeps one, to be insulted in place of the family. He's in gilt plate, with a lady's glove on his helm. He hasn't met the lady. He's met the
        glove.]],
    blows = { { 'cleaves', 'swings a gilded axe at', 75 }, { 'shoulders', 'puts a shoulder to', 25, 1, 0.8 } },
    drops = { { 'champions_helm', 7 }, { 'verrel_book', 30 } },
    death = 'The champion goes down on one knee, and says the family\'s motto. It\'s "Not Us."' }

kind{ id = 'maud_verrel', tier = 32, rank = 'boss', name = 'Lady Maud Verrel', gender = 'she',
    desc = [[The Lady Treasurer is dressed for a ball that's been going on for twenty-two years. She has two masks, and a rapier with every petal on it. With the gold face on,
        steel slides off her. With the silver, she stops being polite.]],
    blows = { { 'pinks', 'lunges at', 70, 4 }, { 'slaps a fan of razors across', 'flutters a fan of razors at', 30, 1 } },
    drops = { { 'verrel_book', 100 }, { 'verrels_mask', 20 }, { 'rose_rapier', 18 } },
    greeting = '"One can\'t simply tell people," says Lady Verrel. "They\'d want their money."',
    death = 'Both masks fall off. What\'s under them looks tired, and quite ordinary, and surprised.' }

person{ id = 'isaura_penhallow', name = 'Lady Isaura Penhallow', gender = 'she',
    desc = [[She's eighty, as thin as a poker, and about as easy to bend. Her chair's by the window. She has an ear trumpet and she uses it to hit people with.]],
    greeting = '"Speak up," says Lady Isaura. "And don\'t bow, you\'ll only have to come back up again. Is it the PETITION? High time. I\'ve had the SEAL out since I was '
        .. 'sixty."',
    death = 'Lady Isaura falls. She doesn\'t bend, even then.',
    answers = {
        { 'SEAL', 'Lady Isaura puts the trumpet to her ear, and then takes it down again, and looks at you.', clause = 'royal_city_isaura' },
        { 'PETITION', '"The last one was my grandfather\'s. It was about geese. It toppled a duke."' },
        { 'VERREL', '"Maud Verrel, across the way. She gives a ball every night. There\'s nobody left to ask, so she\'s got the servants to come as guests."',
            clause = 'royal_city_isaura_verrel' },
        { 'KING', '"Aldric? A nice boy. He believes what he\'s told, if it\'s said slowly. That\'s been the whole trouble with him." She taps the glass. "He used to come and look out '
            .. 'of this window. You can see the road from here. They told him he\'d catch cold."' },
        { 'GATE', '"Because they were frightened," says Lady Isaura. "Of a bill. It\'s always a bill."' },
    } }

person{ id = 'silas_thorne', name = 'Silas Thorne',
    desc = [[The head gardener, in a leather coat that's been cut to ribbons. He's got a ladder, and he's sitting at the top, and he's pulled it up as far as it'll go.]],
    greeting = '"Are you taller than a HEDGE?" says Silas Thorne. "They go for the tall ones."',
    death = 'Silas Thorne falls into a flower bed. He\'d have minded that.',
    answers = {
        { 'HEDGE', 'He leans down from the ladder.', clause = 'royal_city_silas' },
        { 'GATE', '"I\'ll tell you what I\'ve seen," says Silas. "Swallows. They come over that wall every spring. They\'re fat. You don\'t get fat on nothing."' },
    } }

person{ id = 'butler_grice', name = 'Grice the Butler',
    desc = [[Lady Isaura's butler is nearly as old as she is, and deafer. He's holding a tray with a card on it. It's been twenty years since there was anything else.]],
    greeting = '"Her ladyship is at HOME," says Grice, to a coat stand.', death = 'Grice falls, and saves the tray.',
    answers = { { 'HOME', '"Up the steps, and through," says Grice. "She\'ll say not to bow. Bow."' } } }
