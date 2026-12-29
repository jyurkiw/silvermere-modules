-- The nightman's quests (design/quests.md): the fat, and the mother of it.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see = book.story, book.kill, book.see
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'suet', name = 'What the Heights Throw Out', short = 'What the Heights throw out', level = 28,
    description = 'The sewers are choked with fat from the kitchens of the Heights, and it has begun to walk about. Gil Sparrow has a drain to clear.',
    ask = '"It never used to get up," says Gil. "I\'d six men, and a cart. Now it comes at you. Take a few of them out of the side drains, would you? And look at the old '
        .. 'sluice. If that\'s jammed, then I know why nothing moves."',
    waiting = '"Side drains for the walking ones," says Gil. "The sluice is a bit south of here, over the big drain."',
    objectives = { kill('ghasts', 14, 'Suet ghasts rendered', 'royal_city_monsters:suet_ghast') },
    places = { see('sluice', 'broken_sluice', 'The broken sluice') },
    done = '"A tree," says Gil. "In a sewer. How would you even?" He thinks about it. "There aren\'t any trees in the city. That\'s come in from outside, that has. On the '
        .. 'river." He\'s quiet for a bit. "What sort?" he says.',
    pay = { exp = 130000, gold = 60 },
}
M.gil = story:giver{ quests = { 'suet' }, idle = '"It\'s flowing," says Gil. "Hark at it. Lovely."' }

story:quest{
    key = 'mother', name = 'Mother Suet', short = 'Mother Suet', level = 28, after = { 'suet' },
    description = 'Mother Suet has blocked the drain where it bends. Gil Sparrow wants her out of it.',
    not_yet = '"Start small," says Gil. "Do the ones that come off her, first."',
    ask = '"She\'s where the drain bends, away west," says Gil. "Cut her, and the bits get up. Leave the bits, and they crawl back in, and she\'s as good as new. So somebody\'s '
        .. 'got to see to the bits. We never had enough men for the bits."',
    waiting = '"You can smell her from here," says Gil. "Gravy."',
    objectives = { kill('mother', 1, 'Mother Suet', 'mother_suet') },
    done = 'There\'s a noise, a long way off, like a giant pulling his foot out of a bog, and then a roar. Gil takes his hat off. "That," he says, "is a hundred years, going '
        .. 'down."',
    pay = { exp = 180000, gold = 150 }, mark = 'suet',
}
M.gil_suet = story:giver{ quests = { 'mother' }, idle = '"The wells are coming clear," says Gil. "Nobody\'ll thank you. They\'ll say it was the weather."' }

return M
