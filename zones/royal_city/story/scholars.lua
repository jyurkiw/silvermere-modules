-- The Scholars' quests (design/quests.md): the Archive's seal, the Index, and a thesis.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see, item = book.story, book.kill, book.see, book.item
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_sch', name = 'The Cut Page', short = 'The cut page', series = 'The Seals of Highcrown', step = 6, level = 30, after = { 'seal_tmp' },
    description = 'Somebody has cut a page from the King\'s Chronicle, for the month that the gate was shut. Piers Lorimer wants it back, and thinks that it\'s somewhere in '
        .. 'the library.',
    not_yet = '"I\'ve nothing to show you but a gap," says the Archivist. "Sister Ebba has a gap, as well. In a manner of speaking. See to hers, and then we\'ll compare."',
    ask = {
        '"There," says the Archivist. The page has been cut out close to the stitching. "The last month of the war. He wrote it himself, Edric did, he was King\'s Chronicler. '
            .. 'And then he came back in the night, and took it out."',
        '"He can\'t burn them. I taught him. He\'ll cut, and he\'ll hide, but he can\'t burn. It\'s in the library. It\'ll be with whatever\'s taken it up. Go to his study, too, '
            .. 'behind the shelves on the left hand. I want to know what he\'s writing now."',
    },
    waiting = '"The librarians have some," says the Archivist, "or it may be in something that rustles. Do be polite. It won\'t help."',
    objectives = { kill('shelves', 16, 'Things in the library shelved', 'royal_city_monsters:bound_librarian', 'royal_city_monsters:ink_familiar', 'royal_city_monsters:page_wight') },
    places = { see('study', 'provosts_study', 'The Provost\'s study') },
    bring = { item('royal_city_monsters:cut_page', 1, 'the cut page', false) },
    done = {
        'The Archivist fits the page to its stub. It goes in as if it had never been away. He reads it, and his spectacles fall off, one pair after another.',
        '"Nineteen letters," he says. "He asked for bread. And they had it written down that he\'d turned." He blots the seal with his own handkerchief. "Keep the page with you. '
            .. 'The King will know the hand."',
        '"You\'ll want the Warrens\' seal, if you haven\'t got it. Mother Rook. And then Lady Isaura, on the Heights. I taught her too. She used to argue."',
    },
    pay = { exp = 300000, gold = 130, items = { sm.id.item('seal_scholars') } }, mark = 'page',
}
M.piers = story:giver{ quests = { 'seal_sch' }, idle = '"I\'m writing this year\'s," says the Archivist. "It\'s going to be a thick one."' }

story:quest{
    key = 'index', name = 'See Under: Shut', short = 'See under: Shut', level = 31, after = { 'seal_sch' },
    description = 'The library\'s Index has been told so many lies that it has begun to correct people. Piers Lorimer would like it to rest.',
    not_yet = '"Let\'s have the page first," says the Archivist. "I should like to have something true to tell it."',
    ask = '"It calls out a name," says the Archivist. "It\'s only checking. But if you\'re the one that it\'s called, then you\'re overdue, and it\'ll take it out of you. The '
        .. 'thing to do is to get out of the room till it\'s lost its place. The others can go on arguing with it."',
    waiting = '"All the way down, and to the left," says the Archivist. "Under I."',
    objectives = { kill('index', 1, 'The Index', 'the_index') },
    done = '"It said what?" says the Archivist. He laughs, and it turns into a cough. "See under: Shut. Oh, it knew. It\'d been trying to tell us. It was a very good index."',
    pay = { exp = 210000, gold = 200 }, mark = 'index',
}
M.piers_index = story:giver{ quests = { 'index' }, idle = '"I\'ve started on the A\'s," says the Archivist. "By hand."' }

story:quest{
    key = 'thesis', name = 'Partly by Cats', short = 'Partly by cats', level = 29,
    description = 'Tib Warrender\'s thesis on bees has been shared out among the failed students and eaten by drawings of cats.',
    ask = '"The ones who\'ve failed took it for the footnotes," says Tib. "They burn, do footnotes. And I left the window open, and the cats got in. Could you find me some '
        .. 'pages? Any pages. Nobody\'s going to read it. It only has to weigh enough."',
    waiting = '"It\'s about bees," says Tib. "They\'re a sort of outside thing. With stripes."',
    objectives = { kill('students', 8, 'Failed students failed', 'royal_city_monsters:failed_student'), kill('cats', 8, 'Ink familiars blotted', 'royal_city_monsters:ink_familiar') },
    bring = { item('royal_city_monsters:thesis_page', 6, 'a page of the thesis') },
    done = 'Tib squares the pages up and weighs them in his hand. "That\'s a pass," he says. He takes the crust from behind his ear, breaks it, and gives you half.',
    pay = { exp = 130000, gold = 10 },
}
M.tib = story:giver{ quests = { 'thesis' }, idle = '"I\'m a doctor," says Tib Warrender. "Of bees. Have you got a bee?"' }

return M
