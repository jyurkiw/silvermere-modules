-- The quests on the side (design/quests.md), the undelivered letter, and what four people have to say to whoever brings the marshal's answer.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local story = sm.require('packs.red_valley.story.main')
local digs = sm.require('packs.red_valley.monsters.diggings')
local redford = sm.require('packs.red_valley.monsters.redford')
local orchards = sm.require('packs.red_valley.monsters.orchards')
local pits = sm.require('packs.red_valley.monsters.pits')
local manor = sm.require('packs.red_valley.monsters.manor')

local function item(id) return sm.id.item(id) end

story:quest{
    key = 'hounds', name = 'Bet\'s Bacon', short = 'The bacon', level = 10,
    description = 'The dogs on the slip have had Bet Sorrel\'s bacon. She wants eight of them told, in terms that a dog understands.',
    not_yet = '"You\'d be a mouthful," says Bet.',
    ask = { '"Farm dogs," says Bet. "They were good dogs. They rode down on the hill when their farm went, and they\'ve been waiting for somebody to come and feed them, and now they\'ve found out how to do '
            .. 'it themselves."', '"Up the ladder. Eight of them. I\'ll do you something with an onion in it."' },
    waiting = '"Eight," says Bet. "Mind the big hollows. They sleep three to a bed."',
    objectives = { { id = 'hounds', kind = 'kill', count = 8, monsters = { digs.HOUND }, text = 'Slip hounds killed' } },
    done = '"That\'s quieter," says Bet. She gives you a bowl. There\'s an onion in it. You don\'t ask about the rest.',
    pay = { exp = 2500, gold = 20 },
}
story:giver{ clause = 'red_valley_cook', quests = { 'hounds' }, idle = '"There\'s seconds," says Bet.' }

story:quest{
    key = 'cellars', name = 'Goody Hale\'s Neighbours', short = 'The neighbours', level = 11,
    description = 'The people under Redford are up all hours, and Goody Hale can\'t sleep for them. She wants ten put back to bed.',
    not_yet = '"You run along, dear," says Goody Hale. "They\'d only want you to stay."',
    ask = { '"It\'s the visiting," says Goody Hale. "Up and down, up and down, borrowing things. The Pyms never could settle. I\'ve banged and banged."',
        '"You go down, dear, and put them back to bed. Ten or so. Be firm. You needn\'t mind my Walter. He only wants to know if I\'ve locked up."' },
    waiting = '"I can still hear the Pyms," says Goody Hale.',
    objectives = { { id = 'buried', kind = 'kill', count = 10, monsters = { redford.BURIED, redford.SEXTON }, text = 'The buried put back to bed' } },
    done = '"Listen to that," says Goody Hale. You listen. There\'s nothing. She raps on the floor with her stick, and waits, and something raps back, very softly, twice. "Night, Walter," she says.',
    pay = { exp = 5000, gold = 30 },
}
story:giver{ clause = 'red_valley_hale', quests = { 'cellars' }, idle = '"It\'s much better, dear," says Goody Hale. "He\'s got the fire in nicely."' }

story:quest{
    key = 'wasps', name = 'The Wasp Tree', short = 'The wasps', level = 11,
    description = 'Hanna Quince\'s wasps have been drunk for twenty-two years and have opinions. Their queen lives in the papered tree at the bottom of the apples.',
    not_yet = '"You\'d swell," says Hanna.',
    ask = '"They\'re on my cider from the day they hatch," says Hanna. "Every one of them\'s drunk and every one of them\'s looking for you. There\'s a QUEEN. Dead tree, south and west of the gate, done up like a wedding. '
        .. 'If she went I could open a window."',
    waiting = '"The papered tree," says Hanna. "You\'ll feel it in your teeth."',
    objectives = { { id = 'queen', kind = 'kill', count = 1, monsters = { orchards.QUEEN }, text = 'The queen of the wasp tree killed' } },
    done = 'Hanna opens the window. She stands at it for some time. "Apples," she says. "I\'d forgotten that they smell of apples."',
    pay = { exp = 7000, gold = 40, items = { item('amber_drop') } },
}
story:giver{ clause = 'red_valley_quince_wasps', quests = { 'wasps' }, idle = '"I\'ve had the window open all week," says Hanna.' }

story:quest{
    key = 'sow', name = 'First Prize', short = 'The Duchess', level = 12,
    description = 'The Duchess took first prize at Redford fair twenty-three years ago, and has gone on growing. She has eaten two of Hanna\'s doors. She\'ll be in her wallow, southeast of the cider house.',
    not_yet = '"You\'ve seen the door," says Hanna. "That was a good door."',
    ask = { '"She was my father\'s," says Hanna. "The Duchess. First prize, the last fair we had. She used to sit on my feet. She was the size of a sofa then."',
        '"She\'s had two of my doors and a crossbow. I can\'t do it myself, she knows my voice. Take a few with you. She\'ll come at you with her head down, and there\'s no stopping that, but a pig can\'t '
            .. 'look UP."' },
    waiting = '"Southeast, where it\'s all trodden," says Hanna. "Don\'t go on your own."',
    objectives = { { id = 'sow', kind = 'kill', count = 1, monsters = { orchards.DUCHESS }, text = 'The Duchess brought down' } },
    done = { 'Hanna doesn\'t say anything. She pours two mugs, and a third, and puts the third one down on the floor by the door.',
        'Then she says, "They always tell you that it can\'t be done," and she gives you a purse.' },
    pay = { exp = 12000, gold = 80, items = { item('sows_ear_purse') } },
}
story:giver{ clause = 'red_valley_quince_sow', quests = { 'sow' }, idle = '"First prize," says Hanna. "Twenty-three years running."' }

story:quest{
    key = 'kiln', name = 'Isobel\'s Kiln', short = 'The kiln', level = 13,
    description = 'Ned Garrow\'s wife built the great kiln, and talked to it, and died of the cold in the second winter, thirty yards from it. It has gone on talking. Ned wants it let go out.',
    not_yet = '"Never mind," says Ned. "It\'s hot. You\'d not like it."',
    ask = { '"Isobel built her," says Ned. "The great kiln. She used to talk to her, evenings. There wasn\'t anybody else, I\'m not a talker. And then Isobel took cold, and went, and the kiln went on '
            .. 'with it. It\'s her voice. It\'s all the same things she used to say."',
        '"It asks me if I\'ve eaten." He gets up and sits down again. "She breathes in before she breathes out. Get something between you and the door. I\'d want her put out. I can\'t."' },
    waiting = '"She\'ll be down in her place, past the arch," says Ned. "She\'s always in, evenings."',
    objectives = { { id = 'kiln', kind = 'kill', count = 1, monsters = { pits.KILNWIFE }, text = 'The great kiln put out' } },
    done = { '"I heard it stop," says Ned. He\'s got a jug on the wheel, and there\'s a handle on it.',
        '"She made this. It was the first one that came out green. She was that pleased, she wore it to bed."' },
    pay = { exp = 15000, gold = 120, items = { item('glazed_ring') } },
}
story:giver{ clause = 'red_valley_garrow_kiln', quests = { 'kiln' }, idle = '"I\'ve eaten," says Ned, to nobody.' }

story:quest{
    key = 'roses', name = 'Cutting Back', short = 'The hedge', level = 13,
    description = 'The box hedge has walked off the edge of the plan and is coming for Amery\'s roses. He wants ten of the green dogs cut back.',
    not_yet = '"You\'d want longer arms," says Amery.',
    ask = '"It\'s the box," says Amery. "I cut it into dogs for Miss Hesper when she was six. It\'s only that nobody told it to stop. Ten of them, off at the root, in a dry week. I keep taking up the shears, and '
        .. 'I don\'t seem to get hold of them."',
    waiting = '"Ten," says Amery. "On the slant."',
    objectives = { { id = 'box', kind = 'kill', count = 10, monsters = { manor.TOPIARY }, text = 'Topiary hounds cut back' } },
    done = '"That\'s let the light in," says Amery. He holds something out, and there\'s nothing in his hand. You find it later, in your buttonhole.',
    pay = { exp = 10000, gold = 60, items = { item('rose_cutting') } },
}
story:giver{ clause = 'red_valley_amery', quests = { 'roses' }, idle = '"It\'ll want doing again in the spring," says Amery.' }

story:quest{
    key = 'silver', name = 'Two Hundred and Four Spoons', short = 'The spoons', level = 14,
    description = 'Corbet Lisle signed for the silver. He would like it back, six spoons at a time, from whoever in the house is holding it.',
    not_yet = '"I\'m responsible for the silver," says Lisle. "I shouldn\'t like to be responsible for you."',
    ask = '"I signed for it," says Lisle. "Two hundred and four spoons, silver, table. Mrs Harbottle\'s people carry them about. If you were to come by any, I should take them in sixes, and count them, and '
        .. 'I\'d be more obliged than you\'d think."',
    waiting = '"In sixes, if you please," says Lisle.',
    bring = { { item = item('vail_spoon'), count = 6, text = 'silver spoons' } },
    done = 'Lisle breathes on each spoon, wipes it, and makes six small ticks. "Thank you," he says. "One hundred and ninety-eight."',
    pay = { exp = 14000, gold = 60 },
    again = { exp = 2500, gold = 30, done = 'Lisle breathes on each spoon, wipes it, and makes six small ticks. He doesn\'t say how many are left. They seem to go back.' },
}
story:giver{ clause = 'red_valley_lisle_silver', quests = { 'silver' }, idle = '"In sixes," says Lisle, "when you happen on them."' }

story:quest{
    key = 'torcs', name = 'Trade', short = 'The torcs', level = 15,
    description = 'Sib Crake robs barrows, and has rules about it. She\'ll buy red gold torcs, three at a time, from anybody who takes them off somebody who\'s standing up.',
    not_yet = '"Go home," says Sib Crake.',
    ask = '"I don\'t dig up what\'s lying down," says Sib Crake. "It\'s a rule. What\'s up and walking about is fair. They\'ve torcs on, red gold, the old lads with the axes. Three\'s a load. I pay on the '
        .. 'nail, and I don\'t say where I got them."',
    waiting = '"Three," says Sib Crake.',
    bring = { { item = item('red_torc'), count = 3, text = 'red gold torcs' } },
    done = 'Sib Crake bites one, and nods, and wipes it, and says sorry to it. "That\'s good red. You\'ve a trade, if you want one. It doesn\'t keep you warm."',
    pay = { exp = 18000, gold = 150 },
    again = { exp = 4000, gold = 60, done = 'Sib Crake bites one, and nods. "Same again," she says.' },
}
story:giver{ clause = 'red_valley_crake', quests = { 'torcs' }, idle = '"In threes," says Sib Crake.' }

-- ---------------------------------------------------------------- the undelivered letter, which is royal_city's

-- found by its tag, so this does nothing without that pack
local LETTER, POST = 'post_red_valley', 'red_valley:post'

sm.clause('red_valley_letter', function(p)
    if realm.has(p, POST) then
        return p:tell('There\'s a red kite nailed up over the tunnel. The tail moves, now and then. "He was always going to be late," says Corrie.')
    end
    for _, i in ipairs(p:carries()) do
        if sm.item(i):has_tag(LETTER) then
            if not p:add_exp(3000) then
                return p:tell('"You\'ve something in your hand," says Corrie, "and you\'re dead on your feet. Go and train, and then come and give it to me."')
            end
            p:take(i)
            p:tell('Corrie turns the letter over. He knows the writing. He takes it round behind the barrows, and he\'s gone for some time.')
            p:tell('"He\'d got me a kite," he says, when he comes back. His face is cleaner in two places. "He said he\'d be home by this road. I was sat up on the wall, waiting. I saw it come down. I never knew that he was '
                .. 'in it. I thought that he\'d forgotten."')
            realm.mark(p, POST)
            return
        end
    end
    p:tell('"My brother Jem was a carter," says Corrie. "He\'d the first of the twelve. He used to write, when he was held up. He never could spell \'Wednesday\'."')
end)

-- ---------------------------------------------------------------- winter_march's answer

local ANSWER = 'winter_march:answer'
local function answer(who, heard, not_heard)
    sm.clause('red_valley_answer_' .. who, function(p) p:tell(realm.has(p, ANSWER) and heard or not_heard) end)
end
answer('corrie', '"So that\'s who was behind it," says Corrie. "And they never came. Twelve wagons of nails for them, and they were stood there the whole time, waiting on a word." He looks at his props. "I\'ll keep it '
    .. 'open. Somebody might want to come home."', '"To what?" says Corrie.')
answer('marl', '"Then they have been relieved," says Marl. "One says that at gravesides. I never had it mean anything so exact." He writes it down, on the back of the hymn.', '"I\'ve only questions," says Marl.')
answer('lisle', '"So he did write back," says Lisle. "In the end. I shall put it in the book, next to the other one." He finds the page. "I\'ve left a space."', '"To which letter?" says Lisle. "There was one that wanted '
    .. 'none."')

return story
