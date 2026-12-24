-- The Warrens' and the Rookery's (design/monsters.md, section 5): the Crows, who run the alleys, and whoever is left after them.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'crow_boy', index = 4400, tier = 30, name = 'crow boy', names = { 'lanky', 'sharp', 'grinning' },
    desc = [[He's seventeen, in a cloak of black feathers, with a sling and a razor. He was born after the wall was shut. He thinks that the wall's a good
        thing, on the whole. It keeps the customers in.]],
    tune = { hp = 0.92, ac = 1.04, dmg = 1.18 },
    blows = { { 'slashes', 'flicks a razor at', 75, 3 }, { 'slings a stone into', 'slings a stone at', 25, 1, 0.9 } },
    drops = { { 'crow_cloak', 4 } },
    death = 'The crow boy falls in a heap of feathers, and looks about twelve.' }

kind{ id = 'knife_sister', index = 4401, tier = 30, name = 'knife-sister', gender = 'she', names = { 'veiled', 'left-handed', 'silent' },
    desc = [[There are always two of them, and you've seen one. She has a thin knife in her left hand. The other sister has the right one.]],
    tune = { hp = 0.95, dmg = 1.06 },
    blows = { { 'stabs', 'darts a knife at', 85, 3 }, { 'opens a long cut on', 'draws a knife across the air at', 15, 1, 1.1 } },
    drops = { { 'knife_sisters_blade', 4 } },
    death = 'The knife-sister falls. Somewhere over your head, somebody says a name.' }

kind{ id = 'bone_picker', index = 4402, tier = 30, name = 'bone-picker', gender = 'it', names = { 'stooped', 'sniffing', 'long-fingered' },
    desc = [[It goes through what's thrown out. It's been doing it for so long, on its hands, in the dark, that its nails have grown into scoops and it doesn't
        stand up any more.]],
    tune = { dmg = 1.15 },
    blows = { { 'rakes', 'rakes at', 70, 3 }, { 'bites', 'snaps at', 30, 2 } }, undead = true,
    drops = { { 'marrow_gland', 40 } }, poor = true,
    death = 'The bone-picker curls up on its side. Something small has started on it at once.' }

kind{ id = 'gin_bruiser', index = 4403, tier = 30, name = 'gin bruiser', names = { 'swaying', 'purple', 'enormous' },
    desc = [[Nineteen stone of doorman, with a jug on a string round his neck. He doesn't feel much. He's mistaken you for somebody who owes him
        money.]],
    tune = { hp = 1.15, ac = 0.93 },
    blows = { { 'clouts', 'swings a fist like a ham at', 80 }, { 'smashes a jug on', 'swings a jug at', 20, 1, 1.1 } },
    drops = { { 'bruisers_belt', 4 } },
    death = 'The bruiser says "Hang on," quite clearly, and falls on his back.' }

kind{ id = 'crow_lieutenant', index = 4404, tier = 30, rank = 'elite', name = 'crow lieutenant', names = { 'hook-nosed', 'white-haired', 'elegant' },
    desc = [[The feathers on this one's cloak are real raven, and oiled. He has a ledger, and a cane, and there's a yard of steel in the cane. He bows
        first.]],
    tune = { dmg = 1.15 },
    blows = { { 'runs a sword-cane into', 'lunges with a sword-cane at', 70, 3 }, { 'raps a cane across', 'swings a cane at', 30, 2, 0.8 } },
    drops = { { 'crow_ledger', 40 }, { 'crow_cloak', 8 } },
    death = 'The lieutenant falls, and tries to do it gracefully.' }

kind{ id = 'jack_halter', tier = 30, rank = 'boss', name = 'Jack Halter',
    desc = [[He was the city's hangman, till the council found that it was cheaper to have him as king of the Crows. He's tall and mild, with a rope over his
        shoulder. He's looking at your neck, and doing a sum.]],
    blows = { { 'flicks a noose at the throat of', 'flicks a noose at', 40, 1, 0.9 }, { 'cuts', 'slashes a hooked knife at', 60, 3 } },
    drops = { { 'halters_knife', 20 }, { 'crow_kings_jack', 18 } },
    greeting = '"Five foot nine," says Jack Halter. "Or are those heels?"',
    death = 'Jack Halter\'s own rope catches on a beam as he falls. He\'d have been pleased with the drop.' }

person{ id = 'mother_rook', name = 'Mother Rook', gender = 'she',
    desc = [[She's very old and very small, in a chair by a very big stove, with a baby on each knee and another in the coal scuttle. There isn't a door in the Warrens
        that she hasn't had somebody out of by the ear.]],
    greeting = '"Wipe your nose," says Mother Rook. "Now. You\'re the one with the SEALS. Sit. Not there, that\'s Alfred."',
    death = 'Mother Rook falls, and every baby in the Warrens starts to cry.',
    answers = {
        { 'SEALS', '"I\'ve got one," says Mother Rook. "They forgot that we\'d ever had it. I didn\'t."', clause = 'royal_city_mother_rook' },
        { 'CROWS', '"I wiped all their noses. Now they come round with a cane, and ask for a penny a door." She shifts a baby. "They\'re not bad. '
            .. 'They\'re paid to be."' },
        { 'HALTER', '"He hanged my eldest," says Mother Rook. "For climbing the wall. He was very civil about it. If you mean to do something, ask at the STOVE."' },
        { 'STOVE', 'Mother Rook opens the stove door and shuts it again, so that nobody will hear what she says next.', clause = 'royal_city_mother_halter' },
        { 'TANSY', '"My grand-daughter. She\'s in Lamp Court. She keeps one lit, for a boy that went with the army. You\'ll not say anything clever to her."' },
        { 'GATE', '"I\'ll tell you why," says Mother Rook. "Somebody did something, and he\'s ashamed of it. It\'s always that."' },
    } }

person{ id = 'tansy_rook', name = 'Tansy Rook', gender = 'she',
    desc = [[A woman of forty, trimming a lamp in a window. There are forty windows on the court, and it's the only one with the shutters
        open.]],
    greeting = '"It\'s not for reading by," says Tansy Rook. "It\'s so he can see the DRAIN."',
    death = 'Tansy Rook falls, and the lamp burns on.',
    answers = {
        { 'DRAIN', 'She wipes the glass with her sleeve.', clause = 'royal_city_tansy' },
        { 'LETTER', 'Tansy Rook looks at your hands.', clause = 'royal_city_tansy' },
        { 'COL', '"Col Barrow. He was in the Marshal\'s Own. He\'s got my gloves." She turns the flame down a hair. "They\'ll be past wearing, by now."' },
        { 'GATE', '"People tell me things about it," says Tansy. "I say, well, then he\'ll be late."' },
    } }

person{ id = 'herbalist_fen', name = 'Doctor Fen',
    desc = [[He isn't a doctor. He's told everybody so. He's got a bag, though, and clean hands, and he comes when he's called.]],
    greeting = '"It\'s the COUGH that I\'m after," says Doctor Fen.', death = 'Doctor Fen falls. He makes a note of where it hurts.',
    answers = {
        { 'COUGH', 'He unrolls a cloth with four little knives in it.', clause = 'royal_city_fen' },
        { 'GATE', '"It isn\'t plague," says Doctor Fen. "I\'ve been waiting for it for twenty-two years. I\'ve got a chart. There\'s been nobody with so much as a '
            .. 'spot."' },
    } }

person{ id = 'fence_nib', name = 'Nib', gender = 'she',
    desc = [[There's a pair of eyes under the stair, and a hand, palm up. That's all you'll see of her, and all she'll let you see of the stock.]],
    greeting = '"It fell off," says somebody under the stair.', death = 'There\'s a sigh under the stair, and a clink.' }
person{ id = 'soup_sister', name = 'Sister Hob', gender = 'she',
    desc = [[A large nun with a ladle and a black eye. You ought to see the other fellow, she says. He's third in the queue.]],
    greeting = '"One each," says Sister Hob, "and no biting. If you\'re bleeding, it\'s the other table."', death = 'Sister Hob falls, and the queue takes its hats off.' }
