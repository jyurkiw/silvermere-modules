-- The Docks' quests (design/quests.md): the Reeve's seal, Nell's pennies, and what bit the net.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see, item = book.story, book.kill, book.see, book.item
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'seal_dck', name = 'Entered as Ballast', short = 'Entered as ballast', series = 'The Seals of Highcrown', step = 4, level = 27,
    after = { 'seal_mkt' },
    description = 'Moll Carver, the Harbour Reeve, sees barges go out at night by a river that\'s said to be shut. She wants to know what\'s on them, in '
        .. 'writing.',
    not_yet = '"I\'ll not be the first name on it," says Moll Carver. "Is Joan Tully\'s seal on? No? Then come back when it is."',
    ask = {
        '"The river\'s shut," says Moll Carver. "I shut it. I\'ve a certificate. And on a dark night seven barges go down to the water gate, and '
            .. 'it lets them out."',
        '"I can\'t ask. She\'s my mistress. You could. The lightermen will have a bill for the cargo, they always do. And look at the chain house, up by '
            .. 'the gate, and tell me if that chain\'s been let down."',
    },
    waiting = '"Lightermen, on the quays and the barges," says Moll Carver. "And the chain house. Don\'t stand on the ledge past it."',
    objectives = { kill('lighters', 14, 'Night lightermen stopped', 'royal_city_monsters:night_lighterman', 'royal_city_monsters:bargemaster') },
    places = { see('chain', 'chain_house', 'The chain house') },
    bring = { item('royal_city_monsters:bill_of_lading', 1, 'a bill of lading') },
    done = {
        'She reads the bill at arm\'s length, and then again, up close. "Oranges," she says. "I told a dying man there weren\'t any oranges."',
        '"There\'s somebody out there, selling to us. There\'s farms. There\'s trees with fruit on." She gets the seal out of a sock. "Take it, before I start to '
            .. 'shout."',
        '"The Temple Quarter\'s up the hill from here. There\'s a sister there who looks after graves. She came to me once and asked what a coffin weighs."',
    },
    pay = { exp = 230000, gold = 100, items = { sm.id.item('seal_docks') } }, mark = 'barges',
}
M.moll = story:giver{ quests = { 'seal_dck' }, idle = '"I\'ve put them on the board," says Moll Carver. "Arrivals: seven. Let her come down and rub it out."' }

story:quest{
    key = 'drown', name = 'Pennies for Three', short = 'Pennies for three', level = 27,
    description = 'Nell Strand\'s three sons are in the river, with a good many others. The drowned can\'t lie still without the pennies on their eyes.',
    ask = '"They were robbed of them," says Nell. "People take them, off the quay. So they get up. Put them down for me, and bring me what pennies they\'ve got. I\'ll '
        .. 'see that they get back to somebody."',
    waiting = '"They come up by the piers," says Nell. "I leave the lamp."',
    objectives = { kill('drowned', 12, 'Drowned laid down', 'royal_city_monsters:drowned_man') },
    bring = { item('royal_city_monsters:river_penny', 6, 'a river penny') },
    done = 'She counts them out on the table, two and two and two. "That\'s mine seen to," she says. Then she gets up and turns down the lamp, and sits in the other '
        .. 'chair.',
    pay = { exp = 110000, gold = 20 },
}
M.nell = story:giver{ quests = { 'drown' }, idle = '"I slept," says Nell Strand. "All night. I didn\'t know what it was."' }

story:quest{
    key = 'chain', name = 'One Bite', short = 'One bite', level = 28,
    description = 'Something lives on the river chain, at the water gate. Abel Reed has lost a net to it, and wants it dead.',
    ask = '"I\'ve fished that pool for sixty years," says Abel Reed. "They put a snake in it to stop folk swimming. It\'s grown up on the chain, like a tree on a '
        .. 'fence. It takes hold of one, and goes under. Then it\'s the rest of you that have to make it let go. So don\'t you go with fewer than you\'d like."',
    waiting = '"It\'s still there," says Abel. "The floats keep nodding."',
    objectives = { kill('chain', 1, 'Old Chain', 'old_chain') },
    done = '"Is it, though?" says Abel. He puts down the net, and picks up the end of it, and starts to pull the hole together. "Then I\'d best get on," he says.',
    pay = { exp = 170000, gold = 150 }, mark = 'chain',
}
M.abel = story:giver{ quests = { 'chain' }, idle = '"Two bream," says Abel Reed. "And a boot. It\'s coming back."' }

return M
