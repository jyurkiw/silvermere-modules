-- The townspeople of no particular name (design/monsters.md, section 11): some in the quiet streets, some at home.
-- Everybody has a reason why the gate is shut, and there are more reasons than people.

local sm = sm or require('tools.mock_sm.mock_sm')
local person = sm.require('packs.royal_city.monsters.make').person

person{ id = 'citizen', name = 'citizen', genindex = 4990, names = { 'thin', 'neat', 'tired' },
    desc = [[His coat has been turned, and turned back, and the elbows are somebody else's coat. He has a ration ticket pinned to
        the front of it, where he can keep an eye on it.]],
    death = 'The citizen\'s ration ticket goes into the gutter, and three people look at it.',
    greeting = '"Is that a new HAT?" says the citizen. "It isn\'t one of ours. Where did you get a new hat?"',
    answers = { { 'HAT', 'He looks at the road behind you, and up at the wall, and hurries off without moving his arms.' },
        { 'GATE', '"Plague," says the citizen, very quietly. "Everybody knows that. Don\'t breathe on me."' } } }

person{ id = 'ration_wife', name = 'woman with a basket', gender = 'she', genindex = 4991, names = { 'brisk', 'elderly', 'sharp-eyed' },
    desc = [[There's a cloth over the basket, and she's holding it down at the corners. It can't be for the sake of the bread. There
        isn't enough of it to fly away.]],
    death = 'The basket goes over. There was one turnip in it.',
    greeting = '"There\'s a QUEUE at the Bread Hall," says the woman. "I don\'t know what it\'s for. I was in it an hour before I asked."',
    answers = { { 'QUEUE', '"You always join it. If it isn\'t bread, you can swap it."' },
        { 'GATE', '"The king\'s dead, and they daren\'t say so. They wheel a dummy past the window on feast days. My sister saw the wheels."' } } }

person{ id = 'householder', name = 'householder', genindex = 4992, names = { 'grey', 'polite', 'startled' },
    desc = [[He stands up when you come in, and puts his hand over the lid of the pot. He'd offer you something. You can see him
        working out what it would be.]],
    death = 'The householder falls against the table, and the pot comes down after him.',
    greeting = '"If it\'s about the TICKETS, we\'ve handed them in," says the householder.',
    answers = { { 'TICKETS', '"Bread is blue, coal\'s black, and lamp oil\'s green. We\'ve not had a green one since the spring."' },
        { 'GATE', '"It\'s the dead. They walk about out there, by the thousand, and they\'ve all got our faces." He looks into the pot. '
            .. '"It\'s in the prayers, if you listen."' } } }

person{ id = 'goodwife', name = 'goodwife', gender = 'she', genindex = 4993, names = { 'worn', 'cheerful', 'floury' },
    desc = [[She's cutting a loaf so thin that you can see the window through it. She doesn't stop. She only turns the knife a little,
        so that the point is towards you.]],
    death = 'The goodwife falls, and the slice of bread floats down after her.',
    greeting = '"You\'ll wipe your feet," says the goodwife, "whoever you are."',
    answers = { { 'GATE', '"It was a tax thing. It\'s always a tax thing. They shut it to count us, and they lost count."' } } }

person{ id = 'old_soul', name = 'old man by the fire', genindex = 4994, names = { 'deaf', 'toothless', 'nodding' },
    desc = [[He's wrapped in a horse blanket with an inn's name on it. The fire's out. He's holding his hands to it out of
        politeness.]],
    death = 'The old man goes on looking at the fire.',
    greeting = '"Has the CARRIER been?" says the old man.',
    answers = { { 'CARRIER', '"Every other Tuesday, with the sea fish. He\'s late," says the old man. "I said to her, he\'ll have lost a wheel."' },
        { 'GATE', '"What gate?" says the old man.' } } }

person{ id = 'wall_born', name = 'wall-born child', gender = 'it', genindex = 4995, maxhp = 60, names = { 'barefoot', 'solemn', 'freckled' },
    desc = [[It's about nine, with a wooden horse in one hand. The horse has five legs. Nobody who made it, or bought it, had
        anything to go by.]],
    death = 'The child falls. The horse stays standing up.',
    greeting = '"Are you from the SKY?" says the child. "Gran says there\'s nothing past the wall but sky."',
    answers = { { 'SKY', 'The child looks at your feet for a long time, to see if they touch the floor.' },
        { 'GATE', '"It\'s only painted on," says the child. "I\'ve touched it."' } } }
