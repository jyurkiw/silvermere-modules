-- The Docks' (design/monsters.md, section 3): the river's chained at the water gate, and still somebody has barges out at night.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'night_lighterman', index = 4300, tier = 28, name = 'night lighterman', names = { 'muffled', 'black-gloved', 'tarry' },
    desc = [[His oars have rags round them, and so has his lantern. He has a barge hook over his shoulder, and there's orange peel in
        his beard.]],
    blows = { { 'gaffs', 'swings a barge hook at', 70 }, { 'cracks an oar across', 'swings an oar at', 30, 1, 0.9 } },
    drops = { { 'bill_of_lading', 30 }, { 'lightermans_hook', 4 } },
    death = 'The lighterman goes down, and his lantern hisses out.' }

kind{ id = 'drowned_man', index = 4301, tier = 28, name = 'drowned man', names = { 'swollen', 'weed-hung', 'pale' }, undead = true,
    desc = [[He went into the river with his hands tied, and has worked one of them loose. There's a penny in one eye. Water runs out of his
        sleeves, and doesn't stop.]],
    tune = { hp = 1.08, ac = 0.95 },
    blows = { { 'clamps cold hands on', 'reaches for', 60 }, { 'retches river water over', 'retches river water at', 40, 1, 0.9 } },
    drops = { { 'river_penny', 50 }, { 'drowners_ring', 3 } },
    arrive = '%s comes in from %s, dripping.', death = 'The drowned man lets go his breath, twenty years late, and it bubbles.' }

kind{ id = 'quay_reaver', index = 4302, tier = 28, name = 'quay reaver', gender = 'she', names = { 'tattooed', 'scarred', 'laughing' },
    desc = [[She has a boarding axe, and a map of the river on her arms, with crosses on it. She was a pilot. There's nowhere to pilot
        to.]],
    blows = { { 'hews', 'swings a boarding axe at', 100 } },
    drops = { { 'reavers_coat', 4 } },
    death = 'The reaver sits down on a bollard, as if she were waiting for a boat.' }

kind{ id = 'chain_eel', index = 4303, tier = 28, name = 'chain eel', gender = 'it', names = { 'black', 'whiskered', 'slithering' },
    desc = [[An eel as thick as your leg, and it doesn't trouble to stay in the water. It has rust round its mouth, from living on the
        chain.]],
    tune = { hp = 0.9, dmg = 1.08 }, poor = true,
    blows = { { 'bites', 'snaps at', 70, 3 }, { 'coils round', 'whips a coil at', 30, 1 } },
    arrive = '%s pours over the edge from %s.', death = 'The eel ties itself in a knot, and is still.' }

kind{ id = 'bargemaster', index = 4304, tier = 28, rank = 'elite', name = 'bargemaster', names = { 'grey', 'one-armed', 'barrel-chested' },
    desc = [[A captain with no sea. He carries his own anchor, a small one, on six feet of chain. The Harbourmaster's fish is on his
        cap.]],
    blows = { { 'swings his anchor into', 'swings his anchor at', 60 }, { 'lashes a chain over', 'lashes a chain at', 40, 3 } },
    drops = { { 'bill_of_lading', 80 }, { 'lightermans_hook', 6 } },
    death = 'The bargemaster drops, and his anchor holds.' }

kind{ id = 'old_chain', tier = 28, rank = 'boss', name = 'Old Chain', gender = 'it',
    desc = [[It was put in the river small, to eat rats. Now the river chain goes in at one side of its jaw and out of the other, and
        it's grown round that. When it moves, the water gate moves.]],
    blows = { { 'bites', 'strikes at', 55, 2 }, { 'whips a length of chain across', 'whips a length of chain at', 45, 2 } },
    poor = true, drops = { { 'chain_link_shield', 20 }, { 'serpent_bow', 18 } },
    death = 'Old Chain goes slack, link by link. The water gate sinks an inch, and sighs.' }

person{ id = 'moll_carver', name = 'Moll Carver', gender = 'she',
    desc = [[The Harbour Reeve is brown and square, and has a brass telescope under her arm. The end of the river that she can see through it is four hundred
        yards off.]],
    greeting = '"Harbour Reeve," says Moll Carver. "Under the HARBOURMASTER, who\'s a lady and never gets her feet wet. If it\'s the SEAL, I\'ll want something '
        .. 'for it."',
    death = 'Moll Carver falls, with her telescope to her eye.',
    answers = {
        { 'SEAL', 'She looks up and down the quay, and lowers her voice.', clause = 'royal_city_moll' },
        { 'HARBOURMASTER', '"Dorcas Pyke. She\'s on the council. She told us that the river was poisoned past the gate. Then she had oysters sent '
            .. 'up."' },
        { 'CHAIN', '"Across the water gate, to keep ships out. They put a thing in to keep swimmers in, too. It was about so long." She holds her '
            .. 'hands a foot apart, and looks at them.' },
        { 'GATE', '"The water gate? It\'s got a door in it. Barges go out light, and come back heavy. If there\'s nothing out there, who\'s packing '
            .. 'them?"' },
    } }

person{ id = 'nell_strand', name = 'Nell Strand', gender = 'she',
    desc = [[She's sitting at a table by the window with two cups on it. She has sat there every evening since the river was
        shut.]],
    greeting = '"Did you come by the river?" says Nell Strand. "No. My three did. They tried to swim out under the CHAIN."',
    death = 'Nell Strand falls, and the second cup with her.',
    answers = {
        { 'CHAIN', '"They were tied, after, and put back in, so that people would see," she says. "There\'s a great many of them down there now. They come up. '
            .. 'They want their PENNIES."' },
        { 'PENNIES', 'Nell looks at the window, and not through it.', clause = 'royal_city_nell' },
        { 'GATE', '"I don\'t care why," says Nell.' },
    } }

person{ id = 'abel_reed', name = 'Abel Reed',
    desc = [[An old fisherman, mending a net that has a hole in it the size of a cow. He measures the hole with his arms, and shakes his
        head.]],
    greeting = '"That was one BITE," says Abel Reed.',
    death = 'Abel Reed falls into his net.',
    answers = {
        { 'BITE', 'The old man looks towards the water gate.', clause = 'royal_city_abel' },
        { 'GATE', '"It\'s the sea out there, by now," says Abel. "Stands to reason. It was coming up when I was a boy." He sniffs. "You can\'t smell it, '
            .. 'though. I do wonder about that."' },
    } }

person{ id = 'chandler_oakes', name = 'Chandler Oakes',
    desc = [[His shop has everything for a long voyage. He's been on short ones all his life, from the counter to the shelf.]],
    greeting = '"Rope, lamps, biscuit," says the chandler. "Bows. You\'re not going anywhere? No. Nobody is."', death = 'The chandler falls against the shelf, and biscuit comes down like tiles.' }
person{ id = 'low_tide_kate', name = 'Kate of the Low Tide', gender = 'she',
    desc = [[The landlady has a cork leg, and a cork in it. She pours from the leg for people that she likes.]],
    greeting = '"Sit by the stove," says Kate. "There\'s no fighting in here. There was one, and I won it. If you want to know what comes by at NIGHT, ask '
        .. 'Moll Carver."',
    death = 'Kate falls, and leaks a little.',
    answers = { { 'NIGHT', '"Seven barges, on a moonless one, with no lights. I counted the splashes."' },
        { 'GATE', '"The dead are out there," says Kate. "I know, because they\'re in here as well, and they had to come from somewhere."' } } }
