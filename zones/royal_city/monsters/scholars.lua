-- The Scholars' (design/monsters.md, section 8): what has got out of the books since the Provost began to cut them.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'ink_familiar', index = 4600, tier = 32, name = 'ink familiar', gender = 'it', names = { 'blotted', 'spidery', 'dripping' },
    desc = [[It was a cat, in the margin of a book of hours. The page was cut and the cat got away. It's still only got one side. When it turns to face you, it's a line.]],
    tune = { hp = 0.88, ac = 1.06 }, poor = true,
    blows = { { 'scratches', 'scratches at', 100 } },
    arrive = '%s runs in from %s, like something spilt.', death = 'The familiar\'s a blot, with a tail.' }

kind{ id = 'failed_student', index = 4601, tier = 32, name = 'failed student', names = { 'unshaven', 'muttering', 'burning-eyed' },
    desc = [[He has sat his last examination eleven times. He knows one spell. It wasn't on the paper. He's going to show somebody that he knows it.]],
    tune = { hp = 0.93, dmg = 0.95 },
    spells = { { spell = make.bolt('students_bolt', 'wrong answer', 'wrng', 'Lightning', 24, 54, '%s gives you the wrong answer, in lightning, for %d damage!',
        '%s gives %s the wrong answer, in lightning, for %d damage!'), pct = 30 } },
    blows = { { 'beats', 'swings a dictionary at', 100 } },
    drops = { { 'inkstained_gloves', 4 }, { 'thesis_page', 40 } },
    death = 'The student says, "Is that the time?" and drops his pen.' }

kind{ id = 'empty_armour', index = 4602, tier = 32, name = 'empty armour', gender = 'it', names = { 'creaking', 'polished', 'dented' },
    desc = [[The Academy had forty suits of armour to stand in corners and look learned. A second-year taught them to walk, for a bet. Nobody has won the other half of it, which
        was to make them stop.]],
    tune = { dr = 1.5, hp = 1.05, dmg = 0.96 }, poor = true, drops = { { 'warders_plate', 4 } },
    blows = { { 'cuts at', 'swings a long sword at', 100 } },
    arrive = '%s clanks in from %s.', death = 'The armour falls down in the right order, and the visor shuts.' }

kind{ id = 'bound_librarian', index = 4603, tier = 32, name = 'bound librarian', gender = 'she', names = { 'leather-backed', 'gilt-edged', 'whispering' }, undead = true,
    tune = { dmg = 1.2 },
    desc = [[She gave her life to the Library, and it was accepted. She's bound in calf down to the ankle, with her name on the spine. She puts a finger to her lips. It's paper.
        It has an edge.]],
    blows = { { 'slices', 'draws a paper finger across the air by', 80, 3 }, { 'slams shut on', 'opens wide at', 20, 1 } },
    drops = { { 'cut_page', 30 }, { 'inkstained_gloves', 3 } },
    death = 'The librarian closes. There\'s a ribbon in her, about halfway.' }

kind{ id = 'page_wight', index = 4604, tier = 32, rank = 'elite', name = 'page-wight', gender = 'it', names = { 'rustling', 'tattered', 'many-leaved' }, undead = true,
    desc = [[All the pages that the Provost cut out were put in one box. In the dark they've come together into a tall man made of leaves, and he has things to say, and can't get
        them in order.]],
    blows = { { 'flays', 'whirls round', 100, 3 } },
    drops = { { 'cut_page', 60 }, { 'thesis_page', 60 } },
    death = 'The wight blows apart, and it\'s snowing words.' }

kind{ id = 'the_index', tier = 32, rank = 'boss', name = 'the Index', gender = 'it',
    desc = [[It was made to know where everything is. Then they started taking things out of it. It's a tower of small drawers on brass legs, and it has a card with your name on.
        It's reading it.]],
    poor = true, blows = { { 'slams a hundred drawers on', 'snaps a hundred drawers at', 60 }, { 'files', 'reaches a brass hand for', 40, 2, 0.9 } },
    drops = { { 'index_hood', 20 }, { 'index_staff', 20 } },
    death = 'All the drawers slide out at once. Every card is blank but one, and it says SEE UNDER: SHUT.' }

person{ id = 'piers_lorimer', name = 'Archivist Piers Lorimer',
    desc = [[He's bent nearly double, and has spectacles on his nose, his forehead and a string. He goes round the Archive with a feather, dusting books, and saying good morning
        to them.]],
    greeting = '"Hush," says the Archivist, to a shelf. "We\'ve a visitor. Is it the PAGE? You\'ll have come about the page, or the SEAL. It\'s the same thing."',
    death = 'The Archivist falls. All along the shelves, books slide out an inch, to look.',
    answers = {
        { 'PAGE', 'The Archivist takes down a big blue chronicle, and opens it where it opens by itself.', clause = 'royal_city_piers' },
        { 'SEAL', 'The Archivist takes down a big blue chronicle, and opens it where it opens by itself.', clause = 'royal_city_piers' },
        { 'PROVOST', '"Edric Sallis. He was my best pupil. He has a little knife, with a pearl handle. I gave it to him." He takes off one pair of spectacles. "For his '
            .. 'pencils."' },
        { 'INDEX', '"Don\'t go to it," says the Archivist. "It was a very good index. It\'s been told so many lies that it has started to check."',
            clause = 'royal_city_piers_index' },
        { 'GATE', '"I\'ve eleven books that say why," says the Archivist, "and they\'re all by the same man."' },
    } }

person{ id = 'tib_warrender', name = 'Tib Warrender',
    desc = [[A young man in a gown with a great many burns in it, and a crust behind his ear. He's holding the door shut with his back. Something on the other side of it's
        purring.]],
    greeting = '"Can you do Bees?" says Tib Warrender. "It\'s my THESIS. It\'s been eaten. Partly by cats."',
    death = 'Tib Warrender falls. It\'d have got a second.',
    answers = {
        { 'THESIS', 'He counts on his fingers, and goes pale.', clause = 'royal_city_tib' },
        { 'GATE', '"Oh, that\'s easy," says Tib. "It isn\'t shut. It\'s only that nobody\'s asked. I put it in a paper. They put me on nights."' },
    } }

person{ id = 'academy_master', name = 'Master Corin Hale',
    desc = [[A lean old swordsman in a doctor's gown, with a chalk in one hand and a foil in the other. He's teaching both. The king himself learned here, he says. He could
        nearly spell.]],
    greeting = '"Any calling," says the Master. "I don\'t mind which end of it you hold. TRAIN, or sit down. We take people up to a standard that nobody\'s asked us for in '
        .. 'twenty years."',
    death = 'The Master says, "Good," and falls.' }
person{ id = 'bursar_quince', name = 'Bursar Quince', gender = 'she',
    desc = [[She has a list of what everybody owes, and she knows it by heart, and she's looking to see if you're on it.]],
    greeting = '"Gowns, staffs," says the Bursar. "Cash."', death = 'The Bursar falls. Somewhere, a cheer goes up.' }
person{ id = 'scroll_man', name = 'Old Pettibone',
    desc = [[A dealer in second-hand spells. His eyebrows have been drawn on.]],
    greeting = '"One careful owner," says Pettibone, and holds up a scroll. It\'s got a hole burnt through the middle. "Well. One owner."',
    death = 'Pettibone goes off, like one of his own scrolls.' }
