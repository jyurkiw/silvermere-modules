-- The palace's (design/monsters.md, section 10): the council's servants, some of whom are pictures; and the king.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'council_halberdier', index = 4800, tier = 34, name = 'council halberdier', names = { 'black-sashed', 'straight-backed', 'hard-faced' },
    desc = [[He's in the king's blue, with a black sash on over it, and the sash is the part that pays. He's got orders to say that the king's not at home. He's got a halberd to say it
        with.]],
    blows = { { 'hews', 'swings a halberd at', 75 }, { 'jabs', 'jabs a halberd at', 25, 3 } },
    drops = { { 'council_halberd', 4 } },
    death = 'The halberdier falls to attention.' }

kind{ id = 'silent_page', index = 4801, tier = 34, name = 'silent page', names = { 'pale', 'velvet-shod', 'soft-handed' },
    desc = [[He brings the wine, and hears what's said over it. He hasn't any tongue. The council had it out, so that he'd be able to swear to that. There's a wire round his
        wrist.]],
    tune = { hp = 0.88, ac = 1.05, dmg = 1.06 },
    blows = { { 'draws a wire across', 'throws a loop of wire at', 50 }, { 'stabs', 'slides a needle at', 50, 4 } },
    drops = { { 'pages_slippers', 4 }, { 'poison_vial', 35 } },
    death = 'The page falls on the carpet, and it makes no more noise than he ever did.' }

kind{ id = 'portrait_shade', index = 4802, tier = 34, name = 'portrait shade', gender = 'it', names = { 'cracked', 'varnished', 'oil-dark' }, undead = true,
    desc = [[One of the king's great-uncles, out of his frame. He's magnificent from in front. From the side you can see the canvas. He's never forgiven whoever it was that hung him on
        the stairs.]],
    tune = { hp = 1.03, dmg = 0.98 }, poor = true,
    blows = { { 'smears', 'swings a painted sword at', 100 } },
    arrive = '%s steps down from the wall, from %s.', death = 'The paint runs. There\'s a great-uncle-shaped gap on the wall, and a nail.' }

kind{ id = 'court_conjuror', index = 4803, tier = 34, name = 'court conjuror', names = { 'mincing', 'starry-gowned', 'grey-bearded' },
    desc = [[He does tricks at dinner, and the king laughs. He's done one trick for the council every night for twenty-two years. It's the one with a voice in the next room, saying that all's
        well.]],
    tune = { hp = 0.88 },
    spells = { { spell = make.bolt('conjurors_doves', 'flight of doves', 'dovs', 'Hot', 36, 76, '%s throws a handkerchief at you, and it\'s burning doves, for %d damage!',
        '%s throws a handkerchief at %s, and it\'s burning doves, for %d damage!'), pct = 32 } },
    blows = { { 'raps a wand on', 'waves a wand at', 100 } },
    drops = { { 'conjurors_hose', 4 } },
    death = 'The conjuror says, "And now, my last," and falls. A dove looks out of his sleeve.' }

kind{ id = 'black_rod', index = 4804, tier = 34, rank = 'elite', name = 'black-rod usher', names = { 'towering', 'icy', 'immaculate' },
    desc = [[He decides who's announced. The rod is six feet of ebony, with a shut hand on the end. He taps the floor with it, once, and waits for you to be ashamed.]],
    blows = { { 'brings a black rod down on', 'swings a black rod at', 80 }, { 'raps the knuckles of', 'flicks a black rod at', 20, 4 } },
    drops = { { 'council_halberd', 6 }, { 'poison_vial', 40 } },
    death = 'The usher announces himself, and is gone.' }

-- ---------------------------------------------------------------- the king, who can be fought. Nobody would thank you.

local KINGS_BLOWS = {
    { name = 'blow1', verb = 'swings the sword of state into', miss_verb = 'swings the sword of state at', pct = 70, accuracy = 125, min = 45, max = 110, energy = 333 },
    { name = 'blow2', verb = 'strikes', miss_verb = 'strikes at', pct = 30, accuracy = 125, min = 25, max = 70, energy = 250 },
}

person{ id = 'king_aldric', name = 'King Aldric', level = 50, exp = 6000, maxhp = 9000, hpregen = 100, ac = 75, dr = 9, magicres = 85, bsdefense = 80, regenhrs = 3,
    attacks = KINGS_BLOWS,
    desc = [[A big, fair man gone grey, with a kind, slow face. The crown's a little too tight. A sword as long as a door leans on the arm of the throne, and he was good with it, once. He looks
        as if he's been listening for something.]],
    death = 'The King falls down the seven steps of his throne. All over the city, a moment later, the bells begin.',
    greeting = '"You\'re not from the Council," says King Aldric. He sits forward. "You\'ve got mud on you. That\'s, forgive me, that\'s real MUD?"',
    answers = {
        { 'MUD', 'The King looks at the seven seals, and then for a long time at your boots.', clause = 'royal_city_king' },
        { 'MARSHAL', '"Corvane turned," says the King. "He took my army over to the other side. He was at my wedding." He\'s told it so many times that it\'s gone smooth. "He never wrote. '
            .. 'I\'d have thought that he\'d WRITE."' },
        { 'WRITE', '"I asked every morning, for a year," says the King. "Osric always said no. He was very kind about it."' },
        { 'GATE', '"To keep them safe," says the King. "There\'s a plague out there, and a traitor, and the sea\'s come up, I believe. It\'s all been explained to me." He stops. "It does sound a '
            .. 'good deal, doesn\'t it? When you put it all together."' },
        { 'COUNCIL', 'The King lowers his voice.', clause = 'royal_city_king_council' },
        { 'THANE', 'The King lowers his voice.', clause = 'royal_city_king_council' },
        { 'ANSWER', 'The King puts a hand inside his coat.', clause = 'royal_city_king_answer' },
        { 'SWORD', 'The King puts a hand inside his coat.', clause = 'royal_city_king_answer' },
    } }

person{ id = 'kings_lion', name = 'King\'s Lion', level = 40, exp = 1500, maxhp = 1400, hpregen = 40, ac = 70, dr = 8, magicres = 75, names = { 'grizzled', 'scarred', 'huge' },
    attacks = { { name = 'blow1', verb = 'swings a greatsword into', miss_verb = 'swings a greatsword at', pct = 100, accuracy = 118, min = 30, max = 85, energy = 500 } },
    desc = [[The Lions are the king's own guard. There were forty. The council let them die off, and didn't replace them. This one's sixty, in white plate, with both hands on his sword.]],
    death = 'The Lion falls at the foot of the door. He\'d always meant to.',
    greeting = '"Seals?" says the Lion. He looks at them. He looks at you, and moves his feet an inch apart. It\'s a salute.' }

-- ---------------------------------------------------------------- the court

person{ id = 'tobias_venn', name = 'Herald Tobias Venn',
    desc = [[The King's Herald is a tubby man in a tabard with a lion on the front and egg on the lion. He has a trumpet. He's stuffed a sock in it, by order.]],
    greeting = '"I announce people," says Tobias Venn. "There\'s been nobody to announce. If you want the king, it\'s by APPOINTMENT, and that\'s the council\'s book. Unless it was a '
        .. 'PETITION." He laughs, and then he sees your face.',
    death = 'The herald falls on his trumpet. It says something rude.',
    answers = {
        { 'PETITION', 'The herald takes the sock out of his trumpet, very slowly.', clause = 'royal_city_venn' },
        { 'APPOINTMENT', '"There\'s a gap in the spring," says the herald. "Not this one."' },
        { 'GATE', '"The council\'s word is that it\'s temporary," says the herald. "I\'ve got it here. It\'s been framed."' },
    } }

person{ id = 'agnes_lisle', name = 'Agnes Lisle', gender = 'she',
    desc = [[The keeper of the king's pictures has a brush in her hair and another in her teeth. She's painting a nail on to a wall, where a picture ought to be hanging.]],
    greeting = '"If you see an uncle," says Agnes Lisle, "don\'t catch his eye. They\'ve got out, all the ones on the STAIRS."',
    death = 'Agnes Lisle falls, and leaves a very good line down the wall.',
    answers = {
        { 'STAIRS', 'She takes the brush out of her teeth.', clause = 'royal_city_agnes' },
        { 'QUEEN', '"Queen Maren? She\'s upstairs. She never got out. She\'s the only one of them who liked it where she was." Agnes smiles. "It\'s of her on a road. She\'s laughing at '
            .. 'somebody\'s hat."' },
        { 'GATE', '"I was told to paint it out," says Agnes, "of all of them. Every landscape. I did it in water-colour. It\'ll come off with a sponge."' },
    } }

person{ id = 'martha_dunn', name = 'Martha Dunn', gender = 'she',
    desc = [[The king's cook is built like her own oven. She's tasting the soup. She waits. She looks at the clock. She tastes it again.]],
    greeting = '"Don\'t touch the SOUP," says Martha Dunn. "It\'s not you I mind. It\'s it."',
    death = 'Martha Dunn falls, and the soup boils over.',
    answers = {
        { 'SOUP', 'She puts a lid on it, and sits on the lid.', clause = 'royal_city_martha' },
        { 'GATE', '"Things come in," says Martha. "I cook them. Fresh trout, on a Friday. I said to the page, where\'s that swum from? He only looked at me."' },
    } }
