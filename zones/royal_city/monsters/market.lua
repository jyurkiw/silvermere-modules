-- The Market's (design/monsters.md, section 2): people who live by a shortage, and those who see that it lasts.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'cutpurse', index = 4100, tier = 26, name = 'market cutpurse', gender = 'she', names = { 'slight', 'smiling', 'quick' },
    desc = [[She has a basket with a cloth on it, like everybody else, and a third hand coming out from under the cloth. The other
        two are holding knives.]],
    tune = { hp = 0.9, dmg = 1.25, ac = 1.04 },
    blows = { { 'cuts', 'flicks a knife at', 80, 3 }, { 'stabs', 'lunges at', 20, 2 } },
    drops = { { 'cutpurse_gloves', 4 } },
    death = 'The cutpurse drops, and eleven purses drop with her.' }

kind{ id = 'measure_man', index = 4101, tier = 26, name = 'short-measure man', names = { 'smooth', 'oily', 'stout' },
    desc = [[He sells by the pound, and there's a thumb in every one of them. The scales on his belt have been sharpened along the
        edge of the pan.]],
    blows = { { 'swings his scales across', 'swings his scales at', 65 }, { 'drops a pound weight on', 'throws a pound weight at', 35, 2 } },
    drops = { { 'false_weight', 45 }, { 'bailiffs_flail', 3 } },
    death = 'The short-measure man goes down, and weighs less than you\'d have thought.' }

kind{ id = 'bread_runner', index = 4102, tier = 26, name = 'bread runner', names = { 'white-dusted', 'wiry', 'winded' },
    desc = [[Flour in his hair, flour on his boots, and a sack over his shoulder with a lion on it. He isn't a baker. Bakers don't
        carry a hatchet.]],
    blows = { { 'chops', 'swings a hatchet at', 75 }, { 'butts', 'puts his head down at', 25, 2, 0.8 } },
    drops = { { 'flour_sack', 45 }, { 'runners_boots', 4 } },
    death = 'The runner falls in a white cloud. Pigeons come down at once.' }

kind{ id = 'granary_rats', index = 4103, tier = 26, name = 'knot of rats', gender = 'it', names = { 'squealing', 'sleek', 'boiling' },
    desc = [[Twenty rats, or perhaps thirty, all grown together at the tail, and fat as butter. They move like a carpet being
        shaken. Nobody else in the city is fat.]],
    tune = { hp = 1.05, dmg = 0.95 }, poor = true,
    blows = { { 'swarms over', 'swarms at', 100, 2 } },
    arrive = '%s comes pouring in from %s.', death = 'The knot comes undone, and the rats that are left go off in twenty directions.' }

kind{ id = 'granary_bailiff', index = 4104, tier = 28, rank = 'elite', name = 'granary bailiff', names = { 'red-faced', 'well-fed', 'grim' },
    desc = [[He guards an empty granary with a flail and a mastiff's temper. That's a good deal of guarding for nothing at
        all.]],
    blows = { { 'threshes', 'swings a flail at', 80 }, { 'kicks', 'kicks at', 20, 2, 0.8 } },
    drops = { { 'bailiffs_flail', 6 }, { 'flour_sack', 60 } },
    death = 'The bailiff falls, and grain runs out of his sleeves.' }

kind{ id = 'factor_mould', tier = 28, rank = 'boss', name = 'Factor Mould',
    desc = [[A long, damp man in a gilded shirt of mail with an apron over it. One arm is a good deal thicker than the other, from the
        steelyard. He's licking a finger, and turning a page.]],
    blows = { { 'brings the steelyard down on', 'swings the steelyard at', 60 }, { 'slings a sack of wheat into', 'slings a sack at', 40, 1, 0.8 } },
    drops = { { 'factors_steelyard', 20 }, { 'golden_apron', 18 } },
    greeting = '"There is no grain," says Factor Mould, with his boots in it.',
    death = 'Factor Mould slides down a hill of wheat, and it closes over him like water.' }

-- ---------------------------------------------------------------- people

person{ id = 'joan_tully', name = 'Joan Tully', gender = 'she',
    desc = [[The keeper of the Weigh House is broad and slow, and looks at you as if she were reading you off a scale. Her own scales
        hang behind her. They're level.]],
    death = 'Joan Tully falls, and the great scales swing.',
    greeting = '"Weights are true in here," says Joan Tully. "It\'s the only place in the Market where they are. Did QUILL send you? About the '
        .. 'SEAL?"',
    answers = {
        { 'SEAL', 'She puts a hand flat on the counter, and thinks.', clause = 'royal_city_joan' },
        { 'QUILL', '"I was ten. He used to let me stamp the parcels."' },
        { 'MOULD', '"He\'s corn factor to the council. He writes down what\'s in the GRANARY. He writes down that it\'s nothing."' },
        { 'GRANARY', '"North side of the square, with the big bins. It\'s been empty for six years." She looks at the scales. "I weighed one of the '
            .. 'bailiffs, for a bet. He\'d put on two stone."' },
        { 'GATE', '"I don\'t say why, because I don\'t know. I do know that they\'re all selling something."' },
    } }

person{ id = 'wat_oddie', name = 'Wat Oddie',
    desc = [[A big sad baker with nothing to do with his hands. He's kneading the edge of the table.]],
    greeting = '"No bread," says the baker, before you\'ve opened your mouth. "There\'s an oven. There\'s a baker. It\'s the FLOUR."',
    death = 'The baker falls, and a little flour goes up. He\'d been saving it.',
    answers = {
        { 'FLOUR', 'The baker stops kneading the table.', clause = 'royal_city_oddie' },
        { 'BREAD', '"It\'s a third sawdust, now. I tell them that it\'s rye."' },
        { 'GATE', '"There\'s been a battle, and we won it," says the baker. "They won\'t say so, or we\'d want the bread we were promised."' },
    } }

person{ id = 'percival_rudge', name = 'Percival Rudge',
    desc = [[The Clerk of the Market wears a chain, a sash and a hat with a feather, and all three have been taken in. He's writing, with great
        care, in a very small book.]],
    greeting = '"The Clerk of the Market," says the Clerk of the Market. "I\'m empowered to FINE anybody. Nobody has any money. It\'s a '
        .. 'position of great difficulty."',
    death = 'The Clerk of the Market falls, and his feather stays up a moment longer.',
    answers = {
        { 'FINE', '"There\'s one man that I should like to," says the clerk, very low. "I\'ve written it out."', clause = 'royal_city_rudge' },
        { 'MOULD', '"Hush," says the clerk. "He\'s at the back of the granary, in the counting room. He counts out loud."' },
        { 'GATE', '"It\'s shut for a survey," says the clerk. "I have a copy of the order. It\'s for three days."' },
    } }

person{ id = 'kit_larkin', name = 'Kit Larkin',
    desc = [[A thin boy of twenty on a box, with a sheaf of broadsheets under his arm. He's selling yesterday's news, and the
        day before's, and it's the same news.]],
    greeting = '"All six, a penny!" shouts Kit Larkin. "All the reasons why the GATE\'s shut! Choose your favourite! PLAGUE, DEAD, FLOOD, KING, VICTORY, or '
        .. 'TAX!"',
    death = 'Kit Larkin falls off his box, and the news goes all over the square.',
    answers = {
        { 'GATE', '"I sell all six," says Kit. "I used to print one that said I didn\'t know. Nobody bought it."' },
        { 'PLAGUE', '"Oldest and best! The marshal\'s men came back with it, and were let in one by one, and buried. Ask at the TEMPLE. They\'ve got the '
            .. 'graves."' },
        { 'TEMPLE', '"Thousands of graves, all in a week," says Kit. He frowns. "Only, my uncle dug there. He said that the boxes were very light."' },
        { 'DEAD', '"Four thousand of them, on the hills, with frost on! They\'re the marshal\'s. You can hear them drill, if the wind\'s right. I never '
            .. 'have."' },
        { 'FLOOD', '"Water up to the gate, and whales in it. The schools like that one."' },
        { 'KING', '"Dead, or mad, or a waxwork. That\'s a penny extra. It\'s against the law."' },
        { 'VICTORY', '"We won! They\'re keeping it for the king\'s birthday."' },
        { 'TAX', '"It\'s to count us. That\'s what clever people think." He grins. "You\'d be surprised how glum it makes them."' },
        { 'OUTSIDE', 'He looks at your boots, and comes down off the box. "Don\'t tell me," he says. "If there\'s only the one, I\'m out of '
            .. 'work." Then: "Is it true about the sea?"' },
    } }

person{ id = 'market_banker', name = 'Teller Amabel Shaw', gender = 'she',
    desc = [[A tiny, upright woman on a high stool. The money in front of her is stacked in towers, and she's looking over the top of them like
        somebody on a battlement.]],
    greeting = '"The King\'s Counters," says the teller. "We have never lost a penny. We\'ve nowhere to lose it."', death = 'The towers fall, one after another.' }
person{ id = 'cutler_harl', name = 'Harl the Cutler',
    desc = [[A silent man with nine fingers. He puts each blade away as if it were asleep.]],
    greeting = '"They\'re for looking at, mostly," says Harl. "I\'d like to see one go somewhere."', death = 'Harl falls without a sound.' }
person{ id = 'armourer_vane', name = 'Mistress Vane', gender = 'she',
    desc = [[She's a girl of nineteen in a smith's apron, and she has been running the shop since she was twelve. Her father sits in the corner, and
        nods when she's right.]],
    greeting = '"Watch pattern," says Mistress Vane, and slaps a mail shirt. "The watch can\'t afford it."', death = 'Mistress Vane falls, and the old man stops nodding.' }
person{ id = 'apothecary_moss', name = 'Apothecary Moss', gender = 'she',
    desc = [[A woman the colour of her own dried roots, with a different spoon for everything, and all of them on her belt.]],
    greeting = '"For the blood, or for the poison?" says the apothecary. "I don\'t have one for the hunger."', death = 'All the spoons ring at once.' }
person{ id = 'mercer_pim', name = 'Mercer Pim',
    desc = [[He has pins in his mouth, and a tape round his neck, and has measured you before you're through the door.]],
    greeting = '"Thcholarth\' thingth," says the mercer, through the pins.', death = 'The mercer falls, and swallows nothing, luckily.' }
person{ id = 'cook_bet', name = 'Bet Sallow', gender = 'she',
    desc = [[A cook with arms like a wrestler and a pot like a well. There's steam. You can't see what's making it.]],
    greeting = '"It\'s stew," says Bet. "Don\'t ask it any questions."', death = 'Bet goes over, and the pot with her.' }
