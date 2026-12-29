-- The Heights' quests (design/quests.md): the last seal, the Lady Treasurer, and the hedge.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, item, see = book.story, book.kill, book.item, book.see
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_hgt', name = 'What the Treasurer Paid', short = 'What the Treasurer paid', series = 'The Seals of Highcrown', step = 8, level = 31,
    after = { 'seal_war', 'seal_sch' },
    description = 'Lady Isaura Penhallow has the last seal, and an old score. She wants Lady Verrel\'s private accounts.',
    not_yet = '"You\'ve gaps," says Lady Isaura, looking at your ribbons. "I shall be last, or not at all. It\'s a question of precedence. The Archive, and that dreadful old woman who used to '
        .. 'starch my collars."',
    ask = {
        '"Everyone up here knows," says Lady Isaura. "That\'s what I want you to understand. Not the whole of it. A corner each. Nobody\'s so ill-bred as to put the corners together."',
        '"Maud Verrel can\'t bear not to write a sum down. She\'ll have a book. Her champions carry it about for her, in turns, like a baby. Get it. You\'ll have to go through a good many '
            .. 'footmen. Don\'t tip them."',
    },
    waiting = '"Across the avenue, to the south," says Lady Isaura. "You\'ll hear the music. White book, gold lock."',
    objectives = { kill('footmen', 18, 'Masked footmen put down', 'royal_city_monsters:masked_footman', 'royal_city_monsters:house_champion') },
    places = { see('hall', 'verrel_hall', 'The House of Verrel') },
    bring = { item('royal_city_monsters:verrel_book', 1, 'the Treasurer\'s book') },
    done = {
        'She reads it right through, with a finger under the line. "To the Almoner, for finding the plague. To the Provost, for writing it down." The finger stops. "Twelve oranges," says '
            .. 'Lady Isaura. "They sold four thousand men, and she\'s put in the oranges."',
        'She leans on the seal till the chair creaks. "That\'s all of them. Take it to Tobias Venn, at the palace. He\'s a fool. But he\'s got a trumpet."',
    },
    pay = { exp = 360000, gold = 150, items = { sm.id.item('seal_heights') } }, mark = 'treasurer',
}
M.isaura = story:giver{ quests = { 'seal_hgt' }, idle = '"I\'ve had the window cleaned," says Lady Isaura. "One would like to see it."' }

story:quest{
    key = 'verrel', name = 'The Last Dance', short = 'The last dance', level = 32, after = { 'seal_hgt' },
    description = 'Lady Verrel\'s ball has been going on for twenty-two years, and the guests can\'t leave till she does. Lady Isaura would like some quiet.',
    not_yet = '"The book, first," says Lady Isaura. "Then we needn\'t feel sorry for her."',
    ask = '"She has two faces, and she shows you one at a time," says Lady Isaura. "It was all the thing, when she was a girl. When it\'s the gold one, you may as well hit a clock. Let the '
        .. 'clever ones talk to her. When it\'s the silver, stand back, or get in first. I always got in first."',
    waiting = '"They\'re still at it," says Lady Isaura. "It\'s the same gavotte."',
    objectives = { kill('verrel', 1, 'Lady Maud Verrel', 'maud_verrel') },
    done = 'Lady Isaura holds up a hand. You listen. It\'s quiet. After a bit there\'s a sound of doors, and slow feet, dozens of them, going home. "There," she says. She takes a brooch off her '
        .. 'collar. "My grandmother wore this to be rude to a king. I\'ve never had the chance."',
    pay = { exp = 230000, gold = 250, items = { sm.id.item('penhallow_fan') } }, mark = 'verrel',
}
M.isaura_verrel = story:giver{ quests = { 'verrel' }, idle = '"I sleep like a child," says Lady Isaura. "Badly, and with a great many questions."' }

story:quest{
    key = 'topiary', name = 'A Light Trim', short = 'A light trim', level = 31,
    description = 'The topiary of the Heights has got hold of the shears. Silas Thorne would like to come down his ladder.',
    ask = '"It was my father\'s bear," says Silas. "I made it a lion. I\'d no business to. It\'s been wrong in its head ever since, and it\'s told the rest. Cut them right back. They\'ll come '
        .. 'again in the spring, and I\'ll let them say what they want to be. And look in where the giants stand, and see if they\'ve got my tools."',
    waiting = '"All up through the gardens," says Silas. "If a bush goes quiet, that\'s the one."',
    objectives = { kill('beasts', 14, 'Topiary beasts cut back', 'royal_city_monsters:topiary_beast') },
    places = { see('tools', 'hedge_heart', 'Where the giants stand') },
    done = 'Silas comes down the ladder, one rung at a time. He puts a foot on the grass, and nothing happens to it. "I\'ve one here says it\'d like to be a pear tree," he says. He looks '
        .. 'moved. "Well, why not?"',
    pay = { exp = 150000, gold = 90 },
}
M.silas = story:giver{ quests = { 'topiary' }, idle = '"I\'m not cutting anything today," says Silas Thorne. "I\'m asking."' }

return M
