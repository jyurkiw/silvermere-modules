-- Everybody's own troubles (design/quests.md): the Relief's, the hillwoman's, the philosopher's under the ice, the smith's, and a coat's.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.winter_march.story.book')
local cold = sm.require('packs.winter_march.cold')
for _, f in ipairs{ 'b_people', 'c_field', 'd_halls', 'e_ice', 'f_walls', 'h_country' } do sm.require('packs.winter_march.monsters.' .. f) end
local story, kill, item, kit, realm = book.story, book.kill, book.item, book.kit, book.realm

-- ---------------------------------------------------------------- the Relief

story:quest{
    key = 'ladle', name = 'The Cook\'s Ladle', short = 'The cook\'s ladle', level = 41,
    description = 'Marget Sloe\'s husband Abel was cook to the third battalion. He\'s in the field kitchens, on the west side of the second line. She has his hook on the wall, and nothing to hang on it.',
    not_yet = '"You\'re all bones," says Marget. "Get some more dinners in you, and then I\'ll ask you."',
    ask = { 'She looks at the empty hook. "He took it with him. I said, the army\'s got ladles. He said, not like that one." She stirs for a bit. "I went to see him, the first week. He\'s got his head in a pot. I couldn\'t get at his face."',
        '"I\'d not disturb him. But if you were out by the KITCHENS, and you could TAKE that LADLE out of his belt? He\'d want somebody to be using it."' },
    waiting = '"It\'ll be in his belt," says Marget. "He was never without."',
    bring = { item('cooks_ladle', 1, 'Abel Sloe\'s ladle') },
    done = { 'She turns it round to see the letters. She doesn\'t cry. She puts it in the kettle, and gives a stir, and looks into it.', '"He was right, you know," says Marget Sloe. "The other one never did get into the corners."' },
    pay = { exp = 500000, gold = 150 },
}
story:giver{ clause = 'winter_march_marget', quests = { 'ladle' }, idle = '"A quart, that holds," says Marget. "He used to say that you could tell a mean cook by his spoon."' }
kit.find{ room = 'field_kitchens', what = { 'ladle' }, item = 'cooks_ladle', may = function(p) return book.on(p, 'ladle') end,
    line = 'You ease it out from under his apron string. He goes on with what he\'s doing. For some reason you say, "It\'s for Marget."', no = 'It isn\'t yours. He\'s got enough on his mind.' }

story:quest{
    key = 'boots', name = 'Sixty Pair, Unpaid', short = 'Sixty pair, unpaid', level = 41,
    description = 'Jonas Breck made sixty pairs of boots for the army, and he was never paid. If he can\'t have the money he would like the chits: the wandering dead have got them in their pockets.',
    not_yet = '"You\'d want better boots than those," says Jonas Breck, "before I\'d send you out in them."',
    ask = { '"SIXTY pair," says Jonas. "On a promise. My wife said to me, Jonas, get it in writing. I GOT it in writing. It says so here. It\'s made out to the Paymaster, on presentation of the chits."',
        '"They were each given a chit when they\'d their boots. They\'ll have them on them. You bring me five of those, and at least I\'ll know that they had the wear of them."' },
    waiting = '"Five chits," says Jonas. "They\'re only card. They\'ll be in a pocket."',
    bring = { item('boot_chit', 5, 'a boot chit') },
    done = { 'He lays them out along the counter. He reads out the name on each. "Size nine," says Jonas. "Him I remember. Feet like punts." He gets out the bill, and looks at the total, and then he crosses off five.', '"If there\'s any more, I\'ll have them," he says gruffly. "I\'ve got a sort of a book going."' },
    pay = { exp = 500000, gold = 300 },
    again = { exp = 50000, gold = 60, done = '"Nine and a half," says Jonas, "and he wanted them roomy." Five more go into the book.' },
}
story:giver{ clause = 'winter_march_jonas', quests = { 'boots' }, idle = '"They were good boots," says Jonas. "It wasn\'t the boots. Old Brannock thinks that it was the boots." He straightens a pair on the shelf.' }

story:quest{
    key = 'arrears', name = 'Arrears', short = 'Arrears', level = 42, after = { 'boots' },
    description = 'The Paymaster has set up his table in the snow, on the east side of the field, and he\'s calling men up to be paid. He\'s got nothing to pay them with. They go back worse than they came.',
    ask = { 'Jonas shuts the door. "I\'ve FOUND him," he says. "Ebbet Crole. He\'s got his table up, out past the third line. He calls them up one at a time. He says, SIGN HERE. And they do, and then they haven\'t got that, either."',
        '"There\'s a thing about signing," says Jonas Breck. "I\'ve signed a good few that I was sorry for. You can always say NO. It doesn\'t feel like it. But you can." He puts the bill down on the counter. "Close his account. And I\'d like his key. I just want to see in the box."' },
    waiting = '"East side, past the third line. There\'s a rope for the queue," says Jonas. "Don\'t join it."',
    objectives = { kill('crole', 1, 'The Paymaster\'s account closed', 'paymaster') },
    bring = { item('pay_key', 1, 'the pay-chest key') },
    done = { 'Jonas turns the key over. "I went and looked," he says. "I couldn\'t wait. I thought, he\'ll have it shut up in there, all of it." He sits down on a pile of boots.', '"It\'s empty. It\'s got a bit of paper in it. It says, HAVE APPLIED AGAIN." He takes the bill out of his inside pocket, and has a last look, and lights the lamp with it.' },
    pay = { exp = 900000, gold = 400 },
}
story:giver{ clause = 'winter_march_jonas_pay', quests = { 'arrears' }, idle = function(p)
    if book.over(p, 'arrears') then return '"Paid," says Jonas Breck. "In full. It\'s a funny feeling. I might go home."' end
    return '"I don\'t like to say it loud," says Jonas. "Not till I know that you\'re a friend to a man\'s BOOTS."'
end }

story:quest{
    key = 'unsent', name = 'The Letter Tree', short = 'The letter tree', level = 42,
    description = 'When there wasn\'t a post any more the army hung its letters on a thorn tree on the east side of the field. The nameless have been taking them down, to see whether any are for them. Philippa wants six of them read out loud, under the tree.',
    not_yet = '"Presently," says Philippa Rede. "When you\'re a little less likely to be killed on the way."',
    ask = { '"There\'s a tree," says Philippa. "They hung their letters on it. They\'d no stamps. I\'ve a rule, I read out names, and I don\'t read what isn\'t addressed to me. But I\'ve been thinking about it for a year or two, and I believe that I\'m wrong."',
        '"The ones who wander have got them. Take back six. Go to the tree, and READ each LETTER, out loud, as if you\'d written it. Then you can hang it up again. It isn\'t the post. But it\'s been SAID."' },
    waiting = '"Six," says Philippa. "Under the tree. With expression."',
    deeds = { { id = 'read', text = 'Six letters, read aloud under the tree' } },
    done = { '"Did they..." says Philippa Rede. "Was there anybody listening?" You tell her about the snow under the tree. It was all quite smooth when you began. When you\'d done with the sixth it was trodden flat, right out as far as you could see.', 'She takes off her eyeshade, and wipes it.' },
    pay = { exp = 700000, gold = 200 },
}
story:giver{ clause = 'winter_march_philippa_letters', quests = { 'unsent' }, idle = '"I\'ve been wondering what one would put," says Philippa, "if one were to write back."' }
local LETTERS = {
    { '"Dear Mam. We are all well and in good spirits. I have had to put that, the serjeant looks at them. I am not very well. Do not let Dod have my bed. If he\'s had it, he can keep it. It\'s only that I like to think of it with nobody in."' },
    { '"To the Bell and Hatchet, at Fourways. Sir, I went out by your back window on the ninth, owing for two nights and a pie. I enclose nothing as I have not got it. It was a very good pie."' },
    { '"My own dear, I said such a stupid thing at the gate. You\'ll know what it was. I\'ve been trying to think what I ought to have said, and it\'s taken me all winter, and it\'s this. All right. We\'ll call him Hubert."' },
    { '"Father. You said it was no life for a tailor. I\'ve mended eleven hundred coats. They come to me at night, colonels and all, and stand there in their shirts. I think that I\'m the most important man in the army. Your loving son."' },
    { '"Dear Miss. You won\'t know who this is. I was the third one along, the left hand side, when you were waving. You were waving to somebody behind me. But I waved back. I only wanted to say, thank you, it was just as good."' },
    { '"This is to say that I, Ab. Tanner, leave my knife to Col, my blanket to whoever\'s coldest, and my dog to God, who I hope will throw a stick for him, as he doesn\'t settle otherwise."' },
    { '"Dearest. It\'s got very quiet. The Marshal has been round, and shook hands. We\'re to stand for a bit. It isn\'t so bad, if you all do it. I\'m between Tom and the tall one. I can see right down the road from here. I\'ll see you before you see me."' },
}
kit.on{ words = { 'read' }, room = 'letter_tree', item = 'unsent_letter', what = { 'letter', 'letters' }, run = function(p)
    local saved = sm.saved(p)
    local n = (saved.letters or 0) % #LETTERS + 1
    saved.letters = n
    p:take(sm.id.item('unsent_letter'), 1)
    p:say_room(('%s stands under the thorn tree and reads a letter out loud, to nobody.'):format(p.name))
    kit.tell(p, LETTERS[n])
    p:tell('You hang it on a twig, by its thread.')
    if book.on(p, 'unsent') and not story:did(p, 'unsent', 'read') then
        saved.read_out = (saved.read_out or 0) + 1
        if saved.read_out >= 6 then
            p:tell('It\'s perfectly still. You\'ve the feeling, very strongly, that when you turn round there won\'t be anybody there, and so you don\'t turn round. The snow creaks. They\'re going back to their places.', 'cyan')
            story:deed(p, 'unsent', 'read')
        end
    end
end }
kit.on{ words = { 'get', 'take', 'read' }, room = 'letter_tree', what = { 'letter', 'letters' }, run = function(p) p:tell('They\'ve frozen to the twigs, and to each other. You could read them if you had one in your hand. There are gaps, where some have been pulled off.') end }

story:quest{
    key = 'whistle', name = 'Older Than My Father', short = 'Older than my father', level = 42,
    description = 'Kit Ludd\'s father is in the third line, on the west side. He\'s twenty. Kit\'s twenty-one. There was a tune that he was going to teach him. Kit only knows the first half.',
    not_yet = '"You wouldn\'t get there," says Kit. "I don\'t want that on me too."',
    ask = { '"I go out and stand in front of him," says Kit Ludd. "I can\'t think of a thing. What do you say? He looks about twelve." He turns the whistle over in his fingers.',
        '"Mam said that he\'d a tune. He was always at it. She could only ever do the first half, she said that the rest was too clever for her. So I\'ve got the half." He plays it. It goes up, and stops, like a stair with no landing.',
        '"I\'ve no breath for it, out there. It goes, when I look at him. Would you? You can WHISTLE. He\'s in the THIRD LINE, on the end."' },
    waiting = '"Just the first bit," says Kit. "Go and stand in front of him, and WHISTLE."',
    deeds = { { id = 'whistled', text = 'Half a tune, whistled in the third line' } },
    done = { 'You whistle it to him. All of it. You\'d been practising the whole way back, so as not to drop it.', 'It goes up, and there\'s the stop, and then it comes down again by a different way, very quick and silly, like somebody falling downstairs on purpose. Kit Ludd laughs. He claps his hand over his mouth.', '"That\'s a JOKE," says Kit. "It\'s a joke! She said that it was a sad one!" '
        .. 'He plays it, both halves. He plays it with the window open.' },
    pay = { exp = 700000, gold = 150 },
}
story:giver{ clause = 'winter_march_kit', quests = { 'whistle' }, idle = '"I\'ve been and played it him," says Kit. "He didn\'t move. But the man next to him did. I\'d swear. It was round the mouth."' }
sm.command{ word = 'whistle', min = 5, run = function(p)
    if p.map ~= kit.zone.map or p.room ~= kit.zone:room('third_line') then return false end
    p:say_room(('%s whistles, in front of the third line.'):format(p.name))
    if not book.on(p, 'whistle') then return p:tell('It sounds very thin, out here. You stop.') end
    if story:did(p, 'whistle', 'whistled') then return p:tell('You whistle it, all of it. It\'s a good tune.') end
    kit.tell(p, { 'You whistle it. It goes up, and up, and stops.', 'Nothing. The frost ticks. There\'s a lad with a poor moustache and his weight on the wrong foot, looking over your shoulder.',
        'And then, so quiet that you\'d think it was the wind in a pike, somebody does the other half.' }, 'cyan')
    story:deed(p, 'whistle', 'whistled')
end }

story:quest{
    key = 'nosebag', name = 'Nosebags', short = 'Nosebags', level = 43,
    description = 'Nobody has fed the army\'s horses since the oats ran out. Brannock Tew has been saving. There are four lines of them on the field: west, east, the engine teams in the north, and the remounts in the far north-east. FEED them.',
    not_yet = '"Mind the straw," says Brannock. "It\'s spoken for."',
    ask = { 'He looks to see if there\'s anybody listening. "I was in the cavalry, first," says Brannock Tew. "I don\'t say so. I\'d a mare called Pigeon." He goes to the end of the barn, and drags a sack out from under a heap of harness.',
        '"The men had their orders. The men agreed. Nobody asked the HORSES. I\'ve been putting a bit by, out of my porridge. It isn\'t much, among four lines. But you go and FEED them. Just let each of them get his nose in it. It\'s the being thought of."' },
    waiting = function(p)
        if not book.holds(p, 'nosebag') then p:give(sm.id.item('nosebag')); return '"Here," says Brannock, and hands you another. "Four LINES. FEED them. Don\'t gallop about."' end
        return '"West line, east line, the engine teams, and the ponies up at the top," says Brannock. "FEED them all."'
    end,
    on_start = function(p) p:give(sm.id.item('nosebag')) end,
    deeds = { { id = 'west_horse_lines', text = 'The west lines fed' }, { id = 'east_horse_lines', text = 'The east lines fed' }, { id = 'north_horse_lines', text = 'The engine teams fed' }, { id = 'far_horse_lines', text = 'The remounts fed' } },
    done = { '"Did they take it?" says Brannock. You tell him that it was all gone, when you looked. "Did they blow in your ear?" says the drill-serjeant. "Pigeon used to blow in your ear."', 'He goes and inspects something at the other end of the barn, for quite a while.' },
    pay = { exp = 700000, gold = 150 }, on_finish = function(p) p:take(sm.id.item('nosebag'), 1) end,
}
story:giver{ clause = 'winter_march_brannock_horses', quests = { 'nosebag' }, idle = '"There\'s a trick to it," says Brannock. "You hold your hand FLAT."' }
local FED = {
    west_horse_lines = 'You go down the rope with the bag. They\'re as cold as gates. You hold it up to each, and count five, and go on. When you get to the end of the line you look back, and forty heads have come round.',
    east_horse_lines = 'The grey takes a long time over it. You have to reach round the groom. When you take the bag away there\'s breath on your wrist.',
    north_horse_lines = 'DUKE. BLOSSOM. PARSON. You come to SORRY, and he\'s bigger than your house. He puts the whole of his head in, up to the ears, and leaves it there.',
    far_horse_lines = 'The ponies come right up to you, in a bunch, treading on your feet. They haven\'t moved. You check. They\'re all exactly where they were. But the bag\'s empty, and somebody has had your button.',
}
local LINES = {}
for r in pairs(FED) do LINES[#LINES + 1] = r end
table.sort(LINES)
kit.on{ words = { 'feed' }, rooms = LINES, item = 'nosebag', run = function(p, _, room)
    if not book.on(p, 'nosebag') then return false end
    if story:did(p, 'nosebag', room) then return p:tell('You\'ve been round these. One of them looks hopeful.') end
    p:tell(FED[room], 'cyan')
    story:deed(p, 'nosebag', room)
end }

story:quest{
    key = 'fires', name = 'The Watch-Fires', short = 'The watch-fires', level = 45,
    description = 'There used to be four fires on the long wall, all night, so that the men on the field could look round and see that there was somebody up there. LIGHT the four braziers, with faggots from Jonas Breck, and stay by each till it\'s taken.',
    not_yet = '"You\'d go out faster than the fire," says Brannock Tew.',
    ask = { '"I can see the wall, from the yard, of a clear night," says Brannock. "It\'s black. I don\'t like it black. We\'d four fires along the top. It wasn\'t for warmth. It was so that a lad in the third line could look round, and think, there\'s Bert."',
        '"Jonas has faggots. There\'s four baskets, on legs. LIGHT them, and stay by each while you could count a hundred, or it won\'t take. They won\'t like it, on the north side. They\'ll send something up to see to it."' },
    waiting = '"Four baskets, along the top of the wall," says Brannock. "And stay by them. That\'s all that watching IS."',
    deeds = { { id = 'first_brazier', text = 'The first brazier lit' }, { id = 'second_brazier', text = 'The second brazier lit' }, { id = 'third_brazier', text = 'The third brazier lit' }, { id = 'fourth_brazier', text = 'The fourth brazier lit' } },
    done = { 'He\'s in the yard, with his stick under his arm, looking north. There are four yellow sparks in a line, over a mile off, quite steady.', '"There\'s Bert," says Brannock Tew.' },
    pay = { exp = 1000000, gold = 250 },
}
story:giver{ clause = 'winter_march_brannock_fires', quests = { 'fires' }, idle = '"It\'ll want doing again tomorrow," says Brannock. "That\'s no reason."' }

-- ---------------------------------------------------------------- the hillwoman, and the philosopher

story:quest{
    key = 'skarde', name = 'Halfburned', short = 'Halfburned', level = 44, after = { 'ember' },
    description = 'Skarde Halfburned sits in the Long Hall with a torch in his hand. He was sixteen when it burned. He went back in for his sister. Ragna thinks that he\'s never come out.',
    ask = { '"He\'s my sister\'s boy," says Ragna. "He was out. He was OUT, he was standing by me with his hair on fire, and he said, where\'s Inga? And he went back in. She was up at the fold, with the sheep. She\'d been there all the time."',
        '"He\'s got three hundred lads who were born in a snowdrift, and he tells them that it\'s the lions. He sits under the one bit of ROOF that\'s left, with a torch. He\'s going to finish it one of these days, and he\'ll have all of them in there with him." She\'s got a stick from the fire in her hand. She\'s forgotten it. "I can\'t. I taught him to walk."' },
    waiting = '"He\'ll be in the chair," says Ragna. "He won\'t come away from it. Mind what\'s over your head."',
    objectives = { kill('skarde', 1, 'Skarde Halfburned', 'skarde') },
    done = { 'You tell her what he said. She makes you say it twice.', '"Then she did come for him," says Ragna. After a time she gets up, and goes to the door, and shouts across the snow, in the old tongue, a woman\'s name. There\'s a thin girl of thirty-five who comes up from the fold most days with a can of milk. She stays outside. You go by her, on the way down.' },
    pay = { exp = 1200000, gold = 400 },
}
story:giver{ clause = 'winter_march_ragna_skarde', quests = { 'skarde' }, idle = function(p)
    if book.over(p, 'skarde') then return '"The lads have started a roof," says Ragna. "It\'s all crooked. I\'ve not said anything."' end
    return '"That\'s family," says Ragna, and shuts her mouth.'
end }

story:quest{
    key = 'rent', name = 'Rent', short = 'Rent', level = 44,
    description = 'Ansel Thwaite is measuring a glacier. He has left brass rods in it, four of them, and he\'s been too frightened to go and read them: by the glass bridge, by the drain, under the wall, and one that something has carried off to the lower galleries.',
    not_yet = '"Shh!" says Ansel Thwaite. "You\'re too WARM. Go away and be older."',
    ask = { '"I\'ve four RODS out," says Ansel. "There\'s one at the glass bridge, and there\'s one at the drain, and one\'s in the roof, underneath that horrible wall. The fourth, well. It was taken. It\'ll be downstairs with the rest of what she\'s been paid."',
        '"It\'s the discovery of the AGE. Everybody in here is going HOME. But I can\'t publish on one rod, and the neighbours have got so difficult. If you\'d thin them out a little, and TAKE the RODS? Don\'t bend them!"' },
    waiting = '"Bridge, drain, under the wall, and downstairs," says Ansel. "I\'d come with you, only, I won\'t."',
    objectives = { kill('lodgers', 14, 'Difficult neighbours', 'glass_pike', 'ice_lodger', 'hoar_spider', 'cold_drake', 'frozen_pontooneer', 'old_guard') },
    bring = { item('measuring_rod', 4, 'one of his measuring rods') },
    done = { 'He puts them side by side, and measures them, and his hat falls off. "Four inches! Four! Four! FOUR!" He kisses you. "In nine hundred years they\'ll all walk out at the bottom of the valley, in a row, by the mill!"', 'He sits down on the carpet. "I do hope that there\'ll be somebody there," says Ansel Thwaite.' },
    pay = { exp = 900000, gold = 300 },
}
story:giver{ clause = 'winter_march_ansel', quests = { 'rent' }, idle = '"I shall call it Thwaite\'s Constant," says Ansel. "Or do you think that\'s showing off?"' }
for _, r in ipairs{
    { 'glass_bridge', 'You unscrew it from the ice. The plank gives a little sigh, and moves four inches.' },
    { 'ice_shaft', 'It comes out with a squeak. You hold quite still. Down in the drain, whatever it is stops breathing, listens, and goes on.' },
    { 'ice_window', 'You reach up, and work it loose. Overhead all the boots shift. Then they\'re still.' },
    { 'rent_table', 'You take it off the top of the heap, using two fingers. You put a button there, instead.' },
} do
    kit.on{ words = { 'get', 'take' }, room = r[1], what = { 'rod' }, run = function(p)
        if not book.on(p, 'rent') then return p:tell('It says THWAITE on it. It\'s doing something, you suppose.') end
        if #kit.wild_here(p) > 0 then return p:tell('Not with that in the room.') end
        local got = sm.saved(p).rods or {}
        if got[r[1]] and book.holds(p, 'measuring_rod') then return p:tell('There\'s only the hole that it was in.') end
        got[r[1]] = true
        sm.saved(p).rods = got
        p:tell(r[2], 'yellow')
        p:give(sm.id.item('measuring_rod'))
    end }
end

story:quest{
    key = 'wyrm', name = 'Notice to Quit', short = 'Notice to quit', level = 45, after = { 'rent' },
    description = 'The Landlady lies in the lowest gallery of the ice. She takes what she likes for the rooms, and Ansel is a month behind. She breathes in before she breathes out. That\'s all he knows, and he knows it from the kettle.',
    ask = { '"I didn\'t like to mention it," says Ansel, and moves his feet. "It\'s all one LADY. The lower floor. I\'ve measured her, by accident. I thought that she was a stratum."',
        '"I\'ve had a scale pushed under the tent. It\'s got a scratch on it. I think that it\'s a date." He\'s whispering. "She\'s fond of those hearts, the ones that TICK. They keep her sweet: there\'s a TABLE, for them. And I\'ll tell you what I\'ve observed. She breathes IN, first. It\'s a full three seconds. My kettle goes over. '
            .. 'I go round the corner when that happens. You\'d be surprised how much difference a corner makes."' },
    waiting = '"Under the drain, and along," whispers Ansel. "If the wall\'s moving, you\'re close. Go round a CORNER when she breathes in."',
    objectives = { kill('landlady', 1, 'The Landlady', 'the_landlady') },
    done = { '"Is she OUT?" says Ansel Thwaite. He gets up off the carpet, for the first time since you\'ve known him. He\'s taller than you\'d thought. "They\'ve all turned over. Did you hear them? They\'re sleeping like tops."', '"It has sped up," he says, looking along his stick. "FIVE inches!"' },
    pay = { exp = 1600000, gold = 600 },
}
story:giver{ clause = 'winter_march_ansel_wyrm', quests = { 'wyrm' }, idle = function(p)
    if book.over(p, 'wyrm') then return '"I\'ve moved my bed nearer the wall," says Ansel. "One feels so much more at home."' end
    return '"I\'d rather we talked about RODS," says Ansel, very brightly, and looks at the floor.'
end }

story:quest{
    key = 'salt', name = 'No Work for a Boatman', short = 'No work for a boatman', level = 45,
    description = 'Davy Ferrier was a boatman on the Sallow Mere. He\'s been cook to the bridging train for twenty-two years, and he\'s never got it right. It wants salt. The blue sort: the men who sit by the boats have it in their pockets.',
    not_yet = '"You\'re too young for it," says Davy, and puts the lid on. "It\'d put you off."',
    ask = { 'You taste it. There isn\'t anything on the spoon. You both think about it.', '"It wants SALT," says Davy Ferrier. "They sent me up here to row. And the river was hard, and the serjeant said, well, who can cook? And nobody said anything, and I\'d my mouth open." He looks into the pot. "They\'ve been that polite about it."',
        '"There\'s a blue sort, in the ice. The lads have some, down in the low galleries, they\'ve gone a bit wrong with it. Three lumps. I\'d just like the once to see somebody have seconds."' },
    waiting = '"Three lumps," says Davy. "Blue."',
    bring = { item('blue_salt', 3, 'a lump of blue salt') },
    done = { 'He drops them in, one, two, three. He stirs. He tastes it, and stands there with the spoon in his mouth.', 'Then all along the line of boats there\'s a creaking, and men in tarred coats are getting their feet out of the floor. They\'ve each got a tin. They queue. Nobody says a word till the end one gets to the pot, and holds out his tin again.', '"It\'s only stew," says Davy Ferrier. He\'s crying into it. That\'ll be the salt.' },
    pay = { exp = 700000, gold = 200 },
}
story:giver{ clause = 'winter_march_davy', quests = { 'salt' }, idle = '"He had SECONDS," says Davy.' }
sm.clause('winter_march_davy_noon', function(p)
    if realm.has(p, 'sallow_mere:sluice') then
        return kit.tell(p, { 'He puts down the spoon, and listens. "That\'s our bell," says Davy. "That\'s Sallow. It\'s been ringing wrong, all this while, down in the wet. Listen to that. Somebody\'s got it OUT."', '"You\'ve been there? Is there one called Nan? She\'d be old." He rubs his hands down his apron. "You might say that I\'m eating."' })
    end
    kit.tell(p, { 'He puts down the spoon, and listens, with his head on one side. You can\'t hear anything.', '"There\'s a bell, at home," says Davy Ferrier. "It goes at noon. It\'s under the water, I should think, by the sound." He listens till it\'s finished. Then he picks up the spoon.' })
end)

-- ---------------------------------------------------------------- the smith

local WORKED = { sword = 'A SWORD, then', hammer = 'A HAMMER, then', knife = 'A KNIFE, then', staff = 'A STAFF, then' }
for w, line in pairs(WORKED) do
    sm.clause('winter_march_bess_' .. w, function(p)
        if book.over(p, 'forge') then return p:tell('"I only had the one in me," says Bess Oram. "Look after it."') end
        if not book.on(p, 'forge') then return p:tell('She runs a thumb down it, and gives it back. "It\'s good enough," says Bess. "It isn\'t COLD work."') end
        sm.saved(p).forge = w
        p:tell(('"%s," says Bess Oram. She chalks it on the anvil. "Then show me the IRON."'):format(line))
    end)
end
story:quest{
    key = 'forge', name = 'Cold Iron', short = 'Cold iron', level = 46,
    description = 'There\'s no fire at the cold forge, and there won\'t be. Bess Oram can work steel cold, if it\'s been cold for long enough: six swords that snapped on the wall. A bar of dwarves\' fell steel would be better still, if you know of any. Tell her what you want made: a SWORD, a HAMMER, a KNIFE or a STAFF.',
    not_yet = '"You\'d not be able to lift it," says Bess, not unkindly.',
    ask = { '"There\'s a way to do it cold," says Bess Oram. "My old master told me, and I thought that he\'d been drinking. It\'s got to have been so cold, so long, that it\'s forgotten that it was ever anything else. Then you can talk to it."',
        '"The lads\' swords snap. It gets into them, on the wall. Bring me six. Or if ever you get a bar of the dwarves\' stuff, FELL steel, bring that: it was never warm to begin with. And tell me what I\'m making. SWORD, HAMMER, KNIFE, or STAFF."' },
    waiting = function(p)
        if not sm.saved(p).forge then return '"What\'s it to be?" says Bess. "SWORD? HAMMER? KNIFE? STAFF?"' end
        return '"Six that have snapped," says Bess, "or a bar of FELL steel. The chalk\'s still on the anvil."'
    end,
    done = function(p)
        local fell = kit.tagged(p, 'fell_steel') ~= nil
        return {
            fell and 'She holds the bar up to her ear. You never saw a dead woman look so pleased. "Oh, you BEAUTY," says Bess Oram.' or 'She lays the six of them across the anvil, and says each man\'s name. She knows them by the breaks.',
            'She brings the hammer down as softly as you\'d knock at a sick-room door. She does that for a long time. There isn\'t a spark. It moves under her hand like something turning over in bed.',
            '"There," says Bess. She holds it out to you. The edge has a line of light on it, and there isn\'t any light. "That\'s the first thing that\'s come out of this shop in twenty-two years. It isn\'t for hanging on a WALL."',
        }
    end,
    pay = { exp = 1200000, items = { function(p)
        local bar, made = kit.tagged(p, 'fell_steel'), sm.saved(p).forge or 'sword'
        if bar then p:take(bar, 1); return sm.id.item('fell_' .. made) end
        p:take(sm.id.item('snapped_sword'), 6)
        return sm.id.item('cold_' .. made)
    end } },
}
local ready = story.ready
function story:ready(p, key)
    if key == 'forge' then
        return self:state(p, key) == 'active' and sm.saved(p).forge ~= nil and (kit.tagged(p, 'fell_steel') ~= nil or book.holds(p, 'snapped_sword', 6))
    end
    return ready(self, p, key)
end
story:giver{ clause = 'winter_march_bess', quests = { 'forge' }, idle = '"It took," says Bess Oram. "Did you see it? It TOOK."' }

story:quest{
    key = 'mine', name = 'What\'s Under the Wall', short = 'What\'s under the wall', level = 46,
    description = 'Captain-Engineer Rufus Hale is sitting under the long wall, with forty barrels of powder and a lit match. He\'s been waiting twenty-two years for somebody to tell him that the wall\'s been taken. The other end of the match is wherever he drops it.',
    not_yet = '"It\'s nothing," says Bess. "It\'s only the mine. You run along."',
    ask = { '"That\'s Rufus," says Bess Oram. She\'s listening, with her hammer up. "He\'s testing his props. He\'s got forty barrels, right under where you\'re standing. If HE ever took the wall, he wasn\'t to have it. That was the order."',
        '"And the order\'s never been changed. And Rufus never had any patience." She lets the hammer down. "There\'ll be men on that wall when it goes up. I shod half of them. Get him out of there. And if you hear him strike a light, never mind HIM. See to the MATCH. STAMP on it, CUT it, I don\'t care."' },
    waiting = '"West end, and down the shaft," says Bess. "And if there\'s a light on the floor, STAMP on it."',
    objectives = { kill('hale', 1, 'Captain-Engineer Rufus Hale', 'captain_engineer') },
    done = { 'She\'s stopped hammering, to listen. There\'s no knocking.', '"He built that wall, you know," says Bess Oram. "Every yard. He\'d go along it of a Sunday, and pat it." She takes up the hammer. "I\'d sooner that it was somebody else who\'d told him that it could stay up."' },
    pay = { exp = 1400000, gold = 500 },
}
story:giver{ clause = 'winter_march_bess_mine', quests = { 'mine' }, idle = '"Quiet, isn\'t it?" says Bess.' }

-- ---------------------------------------------------------------- the hatch

story:quest{
    key = 'thanks', name = 'He Always Says Thank You', short = 'He always says thank you', level = 46, after = { 'glove' },
    description = 'All through the first winter somebody pushed bread through a hatch in a stone door, at the east end of the wall, and Will Finch signed for it. He never knew who it was. There\'s a note in his glove. PUT it in the HATCH.',
    not_yet = 'He looks straight in front of him.',
    ask = { '"There was BREAD," says Will Finch. "People forget. The first winter, every day, there\'s a stone door at the end of the wall, with a hatch in it. You knocked, and there\'d be a loaf, and there\'d be a hand. It wasn\'t a big hand. It was dwarves."',
        '"They\'d none to spare. You could tell, it got to be sixty, and then it was thirty. On the last day it was seven, and one had a bite out of it, and there was a bit of paper to say sorry about the bite." His lips crack. It\'s a smile. "I wrote a note. The glove\'s had it ever since. You\'ll find it down the THUMB."',
        'It\'s the old glove, the left one. The note\'s been folded so small that it\'s nearly a button. "I\'d be obliged if you\'d POST it," says Will Finch.' },
    waiting = function(p)
        if not book.holds(p, 'finch_note') and not story:did(p, 'thanks', 'posted') then p:give(sm.id.item('finch_note')); return '"I did two," says Will Finch. "In case." There\'s another, down the little finger.' end
        return '"East end of the wall, at the bottom," says Will Finch. "There\'s a HATCH."'
    end,
    on_start = function(p) p:give(sm.id.item('finch_note')) end,
    deeds = { { id = 'posted', text = 'The note put through the hatch' } },
    bring = { item('hatch_reply', 1, 'what came back', false) },
    done = { 'You hold it up in front of him: a little steel tooth, on the palm of your hand.', 'He can\'t move his head. He looks at it till his eyes water, and the water freezes, and he goes on looking. "I told him," says Will Finch. "The little one. Through the hatch. I\'d said that my girl had lost her tooth, and he said, WHICH ONE? He\'s... they\'ll have MADE that. That\'s this year\'s mark."',
        '"You keep it for her," he says. "Tell her that it\'s to be going on with."' },
    pay = { exp = 800000, gold = 150 }, mark = 'thanks',
}
story:giver{ clause = 'winter_march_finch_bread', quests = { 'thanks' }, idle = function(p)
    if book.over(p, 'thanks') then return '"Seven loaves," says Will Finch. "Do you know, I can taste it."' end
    return 'He looks straight in front of him.'
end }
kit.on{ words = { 'put', 'post', 'push', 'give' }, room = 'bread_hatch', item = 'finch_note', run = function(p)
    if not book.on(p, 'thanks') then return false end
    if story:did(p, 'thanks', 'posted') then return p:tell('It\'s been taken.') end
    p:take(sm.id.item('finch_note'), 1)
    kit.tell(p, { 'The hatch isn\'t locked. It goes in an inch, and drops, and there\'s a shelf. You put the note on it. The hatch comes up again.',
        'You wait. It\'s a long time. You can hear a wheel squeaking, a good way off, as it might be a barrow, and it gets nearer. It stops. Somebody\'s breathing. Somebody unfolds a bit of card, eleven times.',
        'The hatch goes down. There\'s a loaf on the shelf, a hot one. There\'s a hand holding on to the other end of it. It isn\'t a big hand. It lets go of the loaf, and pats about till it finds yours, and shakes it, twice, and puts something in the palm.',
        'Then it takes a while before the barrow starts off again.' }, 'cyan')
    p:give(sm.id.item('hatch_reply'))
    p:give(282)
    story:deed(p, 'thanks', 'posted')
end }
kit.on{ words = { 'knock', 'open', 'push' }, room = 'bread_hatch', run = function(p)
    -- lost, or there was no room for it
    if book.on(p, 'thanks') and story:did(p, 'thanks', 'posted') and not book.holds(p, 'hatch_reply') then
        p:tell('You knock. The hatch drops, as if somebody had been stood there. What you left behind is on the shelf. It\'s been polished.', 'cyan')
        p:give(sm.id.item('hatch_reply'))
        return
    end
    p:say_room(('%s knocks on the stone door.'):format(p.name))
    if realm.has(p, 'high_fells:road') then return p:tell('You knock. There\'s a pause. Somebody knocks back, from the other side, in the same time. You know that knock. You\'ve done it yourself, from over there.') end
    p:tell('You knock. There\'s a pause, and then somebody knocks back. That\'s all. It\'s only polite.')
end }

-- ---------------------------------------------------------------- the coat

story:quest{
    key = 'collar', name = 'The Name in the Collar', short = 'The name in the collar', level = 48,
    description = 'There\'s a coat, in a cottage, that used to be somebody. The name-tape\'s been cut out of its collar. The King\'s people have them, a good many, in their pockets. Five would do to try.',
    not_yet = '"You\'ve still such a lot of YOU," says the coat, wistfully. "Come back when it\'s been worn a little."',
    ask = { '"There was a tape," says the coat. "Red, on white. My mother did it. I can remember her biting off the thread, and I can\'t remember what it said." It turns up its collar. There\'s a row of little holes.',
        '"They unpick it, first thing. He doesn\'t ask them to. They think that it\'ll be kinder. And I believe that they keep them, you know, the bailiffs and the coats, they\'ve pockets full. They like to feel them." It leans toward you. "If you should come by some, five, say, I could try them on."' },
    waiting = '"Any five," says the coat. "I\'m sure that I\'d know it. I\'m nearly sure."',
    bring = { item('name_tape', 5, 'a name tape') },
    done = { 'It lays them out along its knee, and touches each with a cuff. It isn\'t the first. It isn\'t the second, although it\'s a nice one. It holds the fourth against the collar for some time.',
        '"E. Pell," reads the coat. "Edmund. I\'m EDMUND. I\'d a brother who was going to be a wizard!" All its buttons do themselves up, one after another. "I was to go up the north road, and write and tell him what was there. I had SUCH a lot to..."',
        'It stops. It gets up out of the chair. "I say. I\'ve been here for forty years," says Edmund Pell. "I ought to let him know."' },
    pay = { exp = 1500000, gold = 400 }, on_finish = function(p) sm.saved(p).edmund = true end,
}
story:giver{ clause = 'winter_march_coat', quests = { 'collar' }, idle = '"Edmund Pell," says the coat. It says it a good deal. "Do tell Aldous, if you see him. Tell him that there\'s nothing up here. No, tell him that it\'s very interesting."' }

story:quest{
    key = 'dinner', name = 'Dinner Is Served', short = 'Dinner is served', level = 49,
    description = 'Every evening, up the long drive, there\'s a dinner. The Chamberlain wants one more to make a full table. The coat has been, and it left before the soup. It would like somebody to put a stop to it. There\'s a form to these things: if he announces it, SIT. If he bows, BOW.',
    not_yet = '"You haven\'t the clothes for it," says the coat. "Forgive me. One has to be so nearly gone."',
    ask = { '"I went," says the coat, and pulls its chair closer to the fire. "One gets a card. There are such a lot of candles. And there\'s one CHAIR, that\'s empty, and they all look at you. It\'s a terrible thing, to be looked at by people who aren\'t there."',
        '"He can\'t ABIDE bad manners. That\'s the only thing he\'s made of. When he says that it\'s served, you must SIT, and when he bows you must BOW, or he\'ll correct you, and I\'d not wish that on anybody. But it\'s only a table," says the coat. "It wants somebody to get UP from it."' },
    waiting = '"Up the drive, past the church," says the coat. "SIT when it\'s served. BOW when he bows. And then, if you\'d be so good, spoil it."',
    objectives = { kill('chamber', 1, 'The Chamberlain', 'chamberlain') },
    done = { '"Did they get up?" says the coat. You tell it that they did. They\'d folded their napkins, and pushed in their chairs, and gone out by the front, holding the door for each other.', '"I should have liked to see the soup," it says, after a moment. "Just to know what it was."' },
    pay = { exp = 2000000, gold = 600 },
}
story:giver{ clause = 'winter_march_coat_dinner', quests = { 'dinner' }, idle = '"I\'ve taken to having something on a tray," says the coat.' }

-- ---------------------------------------------------------------- the post, from Highcrown

sm.clause('winter_march_finch_letter', function(p)
    if sm.saved(p).posted then return p:tell('"I\'ve got it by heart," says Will Finch. "She\'d drawn the tooth."') end
    local letter = kit.tagged(p, 'post_winter_march')
    if not letter then
        if book.over(p, 'glove') then return p:tell('"She said that she\'d write," says Will Finch. "She was six. She could do all her letters but the S."') end
        return p:tell('He looks straight in front of him.')
    end
    if not p:add_exp(400000) then return p:tell('Train first, and then come back for your reward.', 'yellow') end
    p:take(letter, 1)
    sm.saved(p).posted = true
    realm.mark(p, 'winter_march:post')
    kit.tell(p, { 'You hold it up where he can see it. It\'s been twenty-two years in a gate. The writing goes uphill. You turn it over for him when he\'s done, for there\'s a drawing on the back.',
        'It takes him a while. "She won\'t let it grow," says Will Finch. "Till I\'ve been home, and SEEN it." There\'s a crack in the frost, right down his face, and then there\'s another. "She\'d do it, too," he says. "She\'d sit there with her thumb on it."' }, 'cyan')
end)

return true
