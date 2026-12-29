-- The Market's quests (design/quests.md): the first of the seven seals to be fetched, the baker's and the clerk's.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see, item = book.story, book.kill, book.see, book.item
local SERIES = 'The Seals of Highcrown'
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_mkt', name = 'A Pound Is a Pound', short = 'A pound is a pound', series = SERIES, step = 2, level = 26, after = { 'post' },
    description = 'Joan Tully keeps the seal of the Market. She\'ll put it to a petition when somebody has shown her what\'s in the empty granary.',
    not_yet = '"A petition starts at the gate," says Joan Tully. "It always did. Has the porter sealed it?"',
    ask = {
        '"So Quill\'s got his sorting house," says Joan Tully. "Well. I\'d put the Market\'s seal on that. But I don\'t seal what I haven\'t weighed."',
        '"There are men about in the lanes with weights that are lighter than mine. I\'d like to see some. And somebody ought to go and stand in the '
            .. 'royal granary, that\'s been empty for six years, and tell me what they\'re standing on."',
    },
    waiting = '"The lanes, for the weights," says Joan Tully. "And the threshing floor. It\'s in the middle. Take a good look down."',
    objectives = { kill('measure', 12, 'Short-measure men stopped', 'royal_city_monsters:measure_man', 'royal_city_monsters:granary_bailiff') },
    places = { see('granary', 'granary_floor', 'The threshing floor') },
    bring = { item('royal_city_monsters:false_weight', 4, 'a false weight') },
    done = {
        'She puts your weights in one pan and her own in the other. You both watch it go down. Then you tell her about the wheat.',
        '"Six years," she says. "I\'ve stood here and told people it was the weather." She melts the wax herself, and bears down on it with all her weight.',
        '"The Crafts next. Hild Arkwright, at the Guildhall, straight up the street. And the Docks. Moll Carver\'s Reeve there. Ask her what comes in by night."',
    },
    pay = { exp = 170000, gold = 80, items = { sm.id.item('seal_market') } }, mark = 'granary',
}
M.joan = story:giver{ quests = { 'seal_mkt' }, idle = '"Level," says Joan Tully, looking at the scales. She sounds surprised, every time."' }

story:quest{
    key = 'bread', name = 'The Baker\'s Dozen', short = 'The baker\'s dozen', level = 26,
    description = 'Wat Oddie has four ovens and no flour. It goes by his back door every night, on somebody\'s shoulder.',
    ask = '"They run it down the lanes behind me," says the baker. "I can smell it. It\'s good white flour, with the King\'s lion on it, and it goes up to '
        .. 'the Heights for pastry. If a few sacks fell off somebody..."',
    waiting = '"Lion on the sack," says the baker. "It\'ll be a man with a hatchet, running."',
    objectives = { kill('runners', 10, 'Bread runners stopped', 'royal_city_monsters:bread_runner') },
    bring = { item('royal_city_monsters:flour_sack', 5, 'a sack of flour') },
    done = 'The baker puts both arms in up to the elbow, and stands there. "Come back Thursday," he says at last. "No. Come back tonight. I\'m not telling '
        .. 'them till it\'s baked."',
    pay = { exp = 100000, gold = 40 },
}
M.oddie = story:giver{ quests = { 'bread' }, idle = '"Two ovens," says the baker. "Two! I\'ve a boy on the bellows."' }

story:quest{
    key = 'mould', name = 'Stock in Hand', short = 'Stock in hand', level = 27, after = { 'seal_mkt' },
    description = 'The Clerk of the Market has written out a fine for the corn factor. He\'d like it served.',
    not_yet = '"It isn\'t the moment," says the clerk, and looks at the door. "If somebody respectable were to say it first. Miss Tully, for instance."',
    ask = '"Six years\' false entry, at a crown a bushel," says the clerk. "It comes to more than there is. So he may go to prison, or he may resist. I '
        .. 'should think that he\'ll resist. He throws sacks."',
    waiting = '"The counting room, behind the granary," says the clerk. "I\'ll be here. Under the desk."',
    objectives = { kill('mould', 1, 'Factor Mould', 'factor_mould') },
    done = '"Resisted," writes the clerk, in the very small book, and blots it. "Oh, that\'s good," he says. He tries on his chain, let out a link.',
    pay = { exp = 130000, gold = 150 }, mark = 'mould',
}
M.rudge = story:giver{ quests = { 'mould' }, idle = '"I\'ve fined two people today," says the clerk. "They paid."' }

return M
