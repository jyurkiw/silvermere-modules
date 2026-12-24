-- The burners' quests (design/quests.md): Hob Tarrant's three, which begin the wood's story, and what Mother Pym and Big Nell want.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.west_wood.story.book')
local zone = sm.require('packs.west_wood.zone')
local rides = sm.require('packs.west_wood.monsters.rides')
local ROOKER = sm.require('packs.west_wood.monsters.rooker')
local things = sm.require('packs.west_wood.items.things')
local gear = sm.require('packs.west_wood.items.gear')
local STUMPS = sm.require('packs.west_wood.areas.rides').STUMPS
sm.require('packs.west_wood.areas.camp')
local story, here = book.story, book.here

local SERIES = 'The Shut Wood'

story:quest{
    key = 'stack', name = 'The Cold Hearth', short = 'Cold hearth', series = SERIES, step = 1, level = 15,
    description = 'Something is putting Tarrant\'s hearths out. Hob wants two of them looked at, and what did it cut back.',
    not_yet = '"Not yet, eh?" says Hob, looking you up and down. "Get some weight on you first. It\'d have you for a hedge."',
    ask = {
        'Hob points with the rake. "There\'s a hearth south of here, was my best. It\'s out. There\'s one past the beck, it\'s out too.',
        'Go and LOOK at them. It isn\'t rain does that. And there\'s THORNLINGS about in the coppice, that I never used to see',
        'inside of a mile. You might thin them. Don\'t cut anything that isn\'t trying to cut you."' },
    waiting = '"Seen both hearths?" says Hob. "One\'s south of the camp, and the other\'s past that, by the beck. And I can still hear those thornlings."',
    objectives = { { id = 'thorns', kind = 'kill', count = 12, monsters = { rides.THORNLING }, text = 'Thornlings cut back' } },
    places = { { id = 'cold', room = zone:room('hearth_3'), text = 'The Cold Hearth seen' },
        { id = 'jack', room = zone:room('hearth_4'), text = 'Jack-by-the-Beck seen' } },
    done = {
        '"Planted," says Hob. "In a row? And patted down." He rakes the turf for a while where it doesn\'t need it.',
        '"I thought it was only growing. It never crossed my mind that it was being ASKED to."' },
    pay = { exp = 20000, gold = 60 },
}

story:quest{
    key = 'burners', name = 'Three Who Went for Wood', short = 'Three brothers', series = SERIES, step = 2, level = 15, after = { 'stack' },
    description = 'Amos, Dickon and Wilkin Marl went out for wood by the sled way and never came back. Hob wants to know.',
    ask = {
        '"I\'ve three empty beds that I mind about," says Hob. "The Marls. AMOS, DICKON, and young WILKIN. They went out along the',
        'sled way with a sled, and none of them came home. Amos would have gone up GALLOWS Ride, for the oak. If anybody\'s got',
        'Dickon it\'s those men in the BLIND Ride, that goes nowhere. Bring me something of Amos\'s, if it\'s that. I\'d know it."' },
    waiting = '"Gallows Ride for Amos," says Hob, "and if Dickon\'s alive somebody has him. That Blind Ride\'s got too many boots going in."',
    deeds = { { id = 'dickon', text = 'Dickon Marl found' } },
    bring = { { item = things.NOTCHED_HATCHET, text = 'Amos\'s hatchet' } },
    done = {
        'Hob takes the hatchet, and runs his thumb over the notches, and stops at the fourth.',
        '"He\'d just asked Joan Pym to marry him," he says. "That\'d be what that was." He hangs it on the post by the smoke.',
        '"So Dickon\'s alive. And Wilkin went after a chimney. If you\'re ever that far WEST, you\'ll look, won\'t you? He had a red wool',
        'thread on his wrist. They all did. Their mother tied them."' },
    pay = { exp = 30000, gold = 80 },
}

story:quest{
    key = 'rooker', name = 'The Toll', short = 'The toll', series = SERIES, step = 3, level = 16, after = { 'burners' },
    description = 'Gib Rooker holds the Blind Ride, and has a map of the wood that isn\'t his. It belongs to the verderer.',
    ask = {
        '"Forty years I\'ve paid a toll to somebody," says Hob, "but ROOKER takes people. I want him gone. Take friends. He\'s a horn, and he',
        'isn\'t shy of blowing it. And he\'s got a MAP, Dickon says. That\'s off the verderer\'s wall. If old Maud Verrill\'s living,',
        'and I\'d not bet against her, she\'s at the lodge, up Verderer\'s Ride to the north. Take it to her. She\'ll know what\'s moved."' },
    waiting = '"Rooker," says Hob. "Behind the blackthorn, end of the Blind Ride. And the map goes to Maud, up north at the lodge. Not to me. I can\'t read it."',
    objectives = { { id = 'rooker', kind = 'kill', count = 1, monsters = { ROOKER }, text = 'Gib Rooker dead' } },
    bring = { { item = things.VERDERERS_MAP, text = 'the verderer\'s map' } },
    done = {
        'Maud Verrill spreads the map on the table and puts the cup on one corner. She looks at the charcoal for a long time.',
        '"He was good at this," she says. "He\'s got it moving. See, every ride\'s gone round the same way, like cream in a churn, and here\'s',
        'the middle that it goes round." She puts her finger there. There\'s nothing drawn in it. "I\'ve walked this wood since I was',
        'nine, and I never knew that it had one."' },
    pay = { exp = 45000, gold = 100 },
}

local WEST = book.news{
    { 'winter_march:answer', '"You\'ve been up there," says Hob, "and told them they could stop. Well. I\'ve been a burner all my life, and I never put anything out as big as that."' },
    { 'west_wood:alder', '"It came in half a yard this week," says Hob. "Half a yard! And there\'s a primrose come up on the Cold Hearth. I don\'t know what you said to her."' },
    { '"I\'ve my eye on it," says Hob, and he has. "Go careful. If you\'re off NORTH, mind the wolves. If you\'re off SOUTH, mind the thread."' },
}
story:giver{ clause = 'west_wood_hob', quests = { 'stack', 'burners' }, starts = { 'rooker' }, idle = WEST }

sm.clause('west_wood_dickon', function(p) story:deed(p, 'burners', 'dickon') end)

-- Amos sits under the Gallows Oak with his axe on his knees, and the notched hatchet at his belt
book.act{ words = { { 'take', 3 }, { 'get', 1 } }, things = { hatchet = true, axe = true }, rooms = { 'gallows_oak' }, run = function(p, thing)
    if thing == 'axe' then
        p:tell('It doesn\'t move. The oak has the handle. There\'s a HATCHET at his belt that it hasn\'t got to yet.')
        return
    end
    for _, i in ipairs(p:carries()) do if i == things.NOTCHED_HATCHET then p:tell('You\'ve got it already.') return end end
    if story:state(p, 'burners') ~= 'active' then
        p:tell('You put your hand out, and find that you don\'t like to. It\'s his.')
        return
    end
    p:give(things.NOTCHED_HATCHET)
    p:tell('You ease the hatchet out of his belt. There are notches in the helve. Above you, the long bough creaks, and thinks better of it.')
    p:say_room(p.name .. ' takes a hatchet from the dead man\'s belt.')
end }

-- ---------------------------------------------------------------- Mother Pym's ears

story:quest{
    key = 'ears', name = 'Something to Listen With', short = 'Lady\'s ears', level = 15,
    description = 'Mother Pym wants lady\'s ears, the fungus, off elder stumps in the bramble rides.',
    not_yet = '"You\'d not know an elder from an ash," says Mother Pym. "Come back when you\'ve been scratched a bit."',
    ask = {
        '"Lady\'s ear," says Mother Pym. "It\'s a fungus. It grows on ELDER, and only on elder that somebody was fool enough to cut. Brown, and',
        'cold, and just like yours. There are stumps out among the rides. TAKE the EARS off for me, and don\'t say anything over them that',
        'you wouldn\'t want repeated."' },
    waiting = '"Elder stumps," says Mother Pym. "In the tangle, between the rides. They\'ll be listening for you."',
    bring = { { item = things.LADYS_EAR, count = 4, text = 'lady\'s ears' } },
    done = {
        'Mother Pym holds one up against her own, with her eyes shut, and the tent is very quiet.',
        '"It isn\'t a wood, that noise," she says at last. "Woods don\'t say please." She puts them in a jar, and screws the lid down.' },
    pay = { exp = 15000, gold = 40 },
    again = { exp = 400, gold = 4, done = '"More? Good," says Mother Pym. "The last lot heard something, and went off."' },
}
story:giver{ clause = 'west_wood_pym', quests = { 'ears' }, idle = '"I\'ve ears enough for now," says Mother Pym, "but I always want more by the week\'s end."' }

local GROWS = 600       -- seconds till a stump that a player has picked has another for them
book.act{ words = { { 'take', 3 }, { 'get', 1 }, { 'pick', 3 } }, things = { ear = true, ears = true, fungus = true, ladys = true }, rooms = STUMPS,
    run = function(p, _, room)
        for _, i in ipairs(sm.room.monsters(p.map, p.room)) do
            if i then p:tell('Not with company.') return end
        end
        local picked = sm.session(p)
        local key = 'ears_' .. room
        if picked[key] and sm.now() < picked[key] then
            p:tell('You\'ve had the good ones off this stump. The rest are no bigger than a mouse\'s.')
            return
        end
        picked[key] = sm.now() + GROWS
        p:give(things.LADYS_EAR)
        p:tell('It comes away with a small cold kiss. It\'s exactly like an ear. You find you\'ve lowered your voice.')
        p:say_room(p.name .. ' picks something off the stump.')
    end }

-- ---------------------------------------------------------------- Big Nell's bacon

story:quest{
    key = 'sow', name = 'Bacon', short = 'Bacon', level = 16,
    description = 'Big Nell wants the Old Sow of Sow\'s Ride, or at any rate a tusk to show for her.',
    not_yet = '"Bacon," says Big Nell. "Have some stew. You\'ll need it before I\'d send you after bacon."',
    ask = {
        '"There\'s a sow," says Big Nell. "She\'s older than I am, and she\'s got her own ride. She\'s had two dogs and a good copper pan off me. I\'d',
        'like to see her in it. SOW\'S RIDE, southwest off the fingerpost, down in the wallow. Go in a crowd. I don\'t expect you\'ll be able to',
        'carry her, so bring me a TUSK, and I\'ll know, and I\'ll put it over the fire."' },
    waiting = '"I can hear her from here some nights," says Big Nell. "Southwest off the fingerpost. Mind the mud."',
    objectives = { { id = 'sow', kind = 'kill', count = 1, monsters = { rides.OLD_SOW }, text = 'The Old Sow dead' } },
    bring = { { item = things.SOW_TUSK, text = 'her tusk' } },
    done = {
        'Big Nell turns the tusk over and over. "Eleven little ones, you said? All in a row?" She looks at the pot.',
        '"I\'ll tell you what," she says. "It\'ll be rabbit tonight. And nobody\'s to go down that ride till the spring."' },
    pay = { exp = 20000, gold = 70, items = { gear.TUSK_CHARM } },
}
story:giver{ clause = 'west_wood_nell', quests = { 'sow' }, idle = '"It\'s rabbit," says Big Nell. "Don\'t ask me about bacon. I\'ve gone off it."' }

return { here = here }
