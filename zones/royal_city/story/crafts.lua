-- The Crafts' quests (design/quests.md): the Guildhall's seal, and the toymaker's two regrets.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, item = book.story, book.kill, book.item
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_crf', name = 'Forty-One Aprons', short = 'Forty-one aprons', series = 'The Seals of Highcrown', step = 3, level = 27,
    after = { 'seal_mkt' },
    description = 'The press-gangs have taken forty-one of the guilds\' people for the "Works under the Hill". Hild Arkwright wants the gangs off her streets, '
        .. 'and their list.',
    not_yet = '"Weigh House first," says Hild Arkwright. "Joan Tully doesn\'t seal things for nothing. If hers is on it, I\'ll read it."',
    ask = {
        '"A petition," says Hild Arkwright. She reads it under the loupe. "I\'d thought we\'d all forgotten how. Then I\'ll tell you what I want put to him."',
        '"Forty-one. They\'re told that it\'s for the king. I don\'t believe that he knows. Get those gangs out of the rows, and find me the list. There\'ll be a '
            .. 'name at the bottom of it. There\'s always somebody who can\'t help signing."',
    },
    waiting = '"They\'ve houses of their own, with chains on the wall," says Hild Arkwright. "One of them will have the list."',
    objectives = { kill('press', 14, 'Press-gangers stopped', 'royal_city_monsters:press_ganger', 'royal_city_monsters:press_master') },
    bring = { item('royal_city_monsters:press_list', 1, 'the press list') },
    done = {
        'She reads the list from top to bottom, with her lips moving, and at the end she says it aloud. "O.T. Osric Thane. That\'s the Chancellor himself."',
        '"My father\'s on here," she says. "From before. LOCKSMITH, it says, HANDLE, and a tick." She sets the seal down as though it might break.',
    },
    pay = { exp = 200000, gold = 90, items = { sm.id.item('seal_crafts') } }, mark = 'press',
}
M.hild = story:giver{ quests = { 'seal_crf' }, idle = '"I\'ve moved the aprons nearer the fire," says Hild Arkwright. "They\'ll want them warm."' }

story:quest{
    key = 'golem', name = 'The Wrong Word', short = 'The wrong word', level = 27,
    description = 'The clay journeymen were made to carry hods. Something has gone wrong with the word on their tongues, and Ned Fettle wrote a seventh of '
        .. 'them.',
    ask = '"It\'s a word on the tongue that makes them go," says Ned Fettle. "We were short of men, so we wrote a lot, fast. It should say CARRY. Bring me some '
        .. 'tongues, and I\'ll see what I did. You\'ll have to break them. They won\'t mind. I shall."',
    waiting = '"In the foundry, mostly," says Ned. "They go where it\'s warm."',
    objectives = { kill('clay', 12, 'Clay journeymen broken', 'royal_city_monsters:clay_journeyman') },
    bring = { item('royal_city_monsters:clay_tongue', 5, 'a clay tongue') },
    done = '"CARRY," reads Ned. "CARRY. CARRY. And look, there. The kiln\'s taken off the end of it. It says CARR. That\'s nothing at all. They\'ve been trying to do '
        .. 'nothing at all, as hard as they could, for years."',
    pay = { exp = 110000, gold = 60, items = { sm.id.item('guild_bracers') } },
}
M.ned = story:giver{ quests = { 'golem' }, idle = '"I\'m writing toys, now," says Ned. "PLAY. It\'s harder to get wrong."' }

story:quest{
    key = 'piece', name = 'The Master\'s Piece', short = 'The master\'s piece', level = 28, after = { 'golem' },
    description = 'The guilds\' masterpiece is an iron man with a furnace in it, and it has been hammering at nothing since the guildmaster was taken.',
    not_yet = '"The clay ones first," says Ned. "I\'d like to get used to it."',
    ask = '"It was made to work with a gang round it," says Ned. "So it\'ll want a gang to stop it. Watch the seams. I can\'t say it often enough. If you\'re standing '
        .. 'in there swinging when they\'re white, you\'ll be cooked."',
    waiting = '"I can hear it from here," says Ned. "Thump. That\'s the left foot."',
    objectives = { kill('piece', 1, 'The Master\'s Piece', 'masters_piece') },
    done = 'Ned doesn\'t say anything for a bit. "Did it kneel?" he says. "It was meant to kneel, at the end. That was my part."',
    pay = { exp = 160000, gold = 150 }, mark = 'piece',
}
M.ned_piece = story:giver{ quests = { 'piece' }, idle = '"It\'s very quiet," says Ned.' }

return M
