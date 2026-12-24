-- Tib Reel's quests (design/quests.md): what the thread is for, and the one who's pulling the other end of it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.west_wood.story.book')
local kinds = sm.require('packs.west_wood.monsters.hollows')
local things = sm.require('packs.west_wood.items.things')
local gear = sm.require('packs.west_wood.items.gear')
local zone = sm.require('packs.west_wood.zone')
sm.require('packs.west_wood.areas.hollows')
sm.require('packs.west_wood.story.wolf')
local story = book.story

story:quest{
    key = 'thread', name = 'What the Thread Is For', short = 'The thread', series = 'The Shut Wood', step = 5, level = 18, after = { 'wolves' },
    description = 'Tib Reel wants grey thread out of the silk wood, and to know who is in the larder at the bottom of the web.',
    not_yet = '"Who sent you?" shouts Tib. "Nobody? Then I\'ve got to finish this row."',
    ask = {
        '"Maud? Is she alive? I can\'t hear her, she mumbles," says Tib. "HOLLINBY! I used to go up the hollow way and there it was. Now I go up the',
        'hollow way and I come back here. It\'s the THREAD. She\'s tied the lanes together, look, so that they only go to HER. If I had some of',
        'her own, I could make you a clew that went the other way. Cut a few of the SPINNERS, they carry it. And go down. There\'s a LARDER at',
        'the bottom. I had a sister. I\'d like to know if she\'s there. You needn\'t tell me how she looks."' },
    waiting = '"Her THREAD!" shouts Tib. "Off the spinners. And you\'ve got to go down the hole, and round to the larder, at the north end."',
    objectives = { { id = 'spinners', kind = 'kill', count = 10, monsters = { kinds.SPINNER }, text = 'Spinners cut down' } },
    places = { { id = 'larder', room = zone:room('the_larder'), text = 'The Larder seen' } },
    bring = { { item = things.GREY_THREAD, count = 3, text = 'hanks of grey thread' } },
    done = {
        'Tib watches your mouth, and you tell her. The shuttle stops. It\'s the first time that it has, and the whole cottage seems to lean in.',
        '"Tucked in, though," she says. "And dusted. Well." She winds your thread round her hand and starts to knot. "Take this. It\'s Tuesday,',
        'more or less. Hold on to it, and go up the lane to the NORTH, and don\'t let it tell you where you\'re going. If they\'re all right in',
        'Hollinby, say I\'m sorry about the curtains."' },
    pay = { exp = 65000, gold = 120 },
}

story:quest{
    key = 'thrum', name = 'The Other Weaver', short = 'The other weaver', level = 18, after = { 'thread' },
    description = 'Tib Reel wants the shuttle of the Thrum, who sits at the middle of the web under the hollows.',
    ask = {
        '"I\'ve been thinking about her," says Tib. "The THRUM. I admire her, you know. But she\'s put people in it. You don\'t put people in cloth.',
        'They call out." She\'s watching your mouth to see if you\'re laughing. "Get me her SHUTTLE. Take a friend, and see that he\'s got something',
        'sharp. If she winds you up you\'ll never get out by yourself, it only pulls tighter. He\'ll have to CUT you."' },
    waiting = '"The SHUTTLE," says Tib. "She\'ll be at the loom. Down, and west, and then south. And keep something sharp by you."',
    objectives = { { id = 'thrum', kind = 'kill', count = 1, monsters = { kinds.THRUM }, text = 'The Thrum dead' } },
    bring = { { item = things.THRUM_SHUTTLE, text = 'her shuttle' } },
    done = {
        'Tib fits the shuttle to her palm. It fits. "Bone," she says. "I wondered how she got the run of it."',
        'She doesn\'t put it down again. She takes the shawl off her own back, and gives it to you.' },
    pay = { exp = 45000, gold = 120, items = { gear.REELS_SHAWL } },
}

story:giver{ clause = 'west_wood_tib', quests = { 'thread', 'thrum' }, idle = book.news{
    { 'west_wood:alder', '"It\'s gone SLACK!" shouts Tib, holding up the thread. "What did you do?"' },
    { 'west_wood:hollinby', '"All of them? In their beds?" says Tib. She starts another row. "I\'ll do them a blanket," she says. "A big one."' },
    { '"I can\'t hear you!" says Tib. "Is it Tuesday?"' },
} }

return true
