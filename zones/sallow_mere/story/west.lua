-- The quests of the landing, the reeds and the Stilts (design/quests.md): the first four of the zone's own story, and what Hester, Barnaby, Perrin,
-- Minnow and Old Six-Spot want.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.sallow_mere.story.book')
local zone = sm.require('packs.sallow_mere.zone')
local tide = sm.require('packs.sallow_mere.tide')
for _, a in ipairs{ 'a_landing', 'b_reeds', 'c_stilts', 'd_holms', 'e_roofs', 'g_abbey' } do sm.require('packs.sallow_mere.areas.' .. a) end
local story = book.story
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

local SERIES = 'The Sallow Mere'

-- ---------------------------------------------------------------- the story

story:quest{
    key = 'bell', name = 'Somebody Rang', short = 'Somebody rang', series = SERIES, step = 1, level = 20,
    description = 'Nan Ferrier wants the hay doles made safe to walk on, the hatches looked at, and the nick post read by whoever means to go further.',
    not_yet = '"No," says Nan. "You held on to a rope. That\'s not the same thing. Come back when you\'re heavier."',
    ask = {
        '"You\'d go on," says Nan. "I can see it. Everybody that holds on goes on. Then you\'ll do it with your eyes open. There\'s a POST by my',
        'steps, with nicks on. READ it, till you know what it\'s telling you. Then go and see the middle HATCH, south of the causey, for that\'s what',
        'I\'ve got between me and the lot. And there\'s men digging out there who were at school with me, and beasts that were in our barn. They\'ve',
        'all gone wrong the same way. Thin them. I can\'t do it. I know their names."' },
    waiting = '"READ the POST," says Nan. "See the middle hatch. And I can still hear bullocks, and I can still hear shovels."',
    objectives = { { id = 'larks', kind = 'kill', count = 8, monsters = { sm.id.monster('sallow_mere_monsters:mudlark') }, text = 'Mudlarks seen off' },
        { id = 'beasts', kind = 'kill', count = 8, monsters = { sm.id.monster('sallow_mere_monsters:bog_bullock'), sm.id.monster('sallow_mere_monsters:bell_bullock') }, text = 'Bog bullocks put down' } },
    places = { { id = 'hatch', room = zone:room('hatch_middle'), text = 'The Middle Hatch seen' } },
    deeds = { { id = 'post', text = 'The nick post read' } },
    done = {
        '"It breathes," says Nan. "You\'ve seen, now. In, and out, and in. It isn\'t weather. That\'s my brother." She pulls the bell.',
        '"I was over the river. There was a woman in labour. I came down to the water at midnight and rang for the ferry, and I rang, and I rang.',
        'And then it came. He\'ll have thought it was the signal, you see. I drowned them. So I ring. It\'s all I know how to do."' },
    pay = { exp = 60000, gold = 90 },
}
tide.on_post = function(p) story:deed(p, 'bell', 'post') end

story:quest{
    key = 'reeds', name = 'White Stones', short = 'White stones', series = SERIES, step = 2, level = 20, after = { 'bell' },
    description = 'Nan sends you to Jory Sedge, a reed-cutter, who lays the white stones through the reeds. The lantern-men have been moving them.',
    ask = {
        '"If he\'s doing it still, then he isn\'t dead," says Nan, "and if he isn\'t dead I\'d like to know why. Nobody goes to ask him. I can\'t',
        'leave the rope. There\'s a man in the REEDS called JORY SEDGE, puts white stones on the track. Go by the stones. Never by a light.',
        'He says it\'s the lantern-men that move them. Put out all you can. He\'ll be in a hide by the track, about halfway, on the straight."' },
    waiting = '"Ten of those lights out," says somebody who\'s keeping count, "and follow the white stones. Jory\'s hide\'s right on the track."',
    objectives = { { id = 'lights', kind = 'kill', count = 10, monsters = { sm.id.monster('sallow_mere_monsters:lantern_man') }, text = 'Lantern-men put out' } },
    places = { { id = 'jory', room = zone:room('jorys_hide'), text = 'Jory\'s hide found' } },
    done = {
        'Jory turns round. It takes him some time. There\'s a bit of black where the lights were, and he looks at it as you\'d look at a dinner.',
        '"I used to know them," he says. "That\'s what it is. They\'ve all got a walk. That one\'s Tom Pyle, he\'d a bad hip. They don\'t mean it.',
        'They\'re only going home, and they want you to come."' },
    pay = { exp = 75000, gold = 100 },
}

story:quest{
    key = 'stilts', name = 'The Lamplighter', short = 'The lamplighter', series = SERIES, step = 3, level = 21, after = { 'reeds' },
    description = 'Somebody lights the lantern-men. Jory wants him stopped, and Gammer Hasp at the Stilts to have his wick, so that she\'ll know it\'s done.',
    ask = {
        '"Somebody lights them, though," says Jory. "They go out, and there they are again next night, trimmed. I\'ve seen him do it. A long man, with a',
        'pole. South of here, right down in the reeds, he\'s got his own lamp-post. Put him out. When he lights a lamp off his pole, DOUSE it,',
        'or you\'ll be at it all night. And take his WICK up to GAMMER HASP, on the STILTS, north of the track. Her grandson followed it."' },
    waiting = '"The Lamplighter\'s WICK," says a tired voice. "He\'s at the last lamp, a long way south. It goes to Gammer Hasp, on the Stilts, up north."',
    objectives = { { id = 'lamplighter', kind = 'kill', count = 1, monsters = { sm.id.monster('the_lamplighter') }, text = 'The Lamplighter put out' } },
    bring = { { item = sm.id.item('lamp_wick'), text = 'the Lamplighter\'s wick' } },
    done = {
        'Gammer Hasp takes the wick, and pinches it, between a finger and thumb like a pair of tongs. It goes out. Thirty-one stools creak.',
        '"Will Tarry," she says. "He\'d a sweet for you, if you\'d learned your letters. He had the whole street alight by dusk, that night, so that they\'d',
        'see to pack. He got as far as the almshouses." She gives the wick to somebody. "Put that on the hearth. It\'s his turn to be warm."' },
    pay = { exp = 90000, gold = 120 },
}

story:quest{
    key = 'pike', name = 'What They Don\'t Wake', short = 'The Dowager', series = SERIES, step = 4, level = 22, after = { 'stilts' },
    description = 'Something lives under the Stilts, and it\'s getting too big for them. Gammer Hasp wants it gone, and to be shown for certain.',
    not_yet = '"Not you," says Gammer Hasp. "You\'d make a noise."',
    ask = {
        '"Now that you\'ve done one hard thing," says Gammer Hasp, and all the others look at the floor. "She was as long as my hand, the DOWAGER. Little',
        'Peg Munt had her in a jar. She\'s thirty foot, and she\'s asleep under this chair. We\'ve thrown her what we could spare. She turned over last',
        'week and we lost a house. There\'s a way down off the boards on the north side. When the water draws back, HOLD on to a POST. She does it before',
        'she comes. Bring me the BRIDLE. She took the child\'s pony the first year. If you\'ve got that, then it\'s her."' },
    waiting = '"She\'s still there," says Gammer Hasp, not very loud. "I can feel her in my feet. HOLD the POST. Bring the BRIDLE."',
    objectives = { { id = 'dowager', kind = 'kill', count = 1, monsters = { sm.id.monster('the_dowager') }, text = 'The Dowager dead' } },
    bring = { { item = sm.id.item('silver_bridle'), text = 'a pony\'s bridle' } },
    done = {
        'Gammer Hasp shakes the bridle, and all the small bells ring. Then she gets up. No one in the room has ever seen her do it.',
        'She stamps, once, hard, on the boards. Nothing happens. "Well," she says, "you can all TALK, then," and they find that they can\'t, much.' },
    pay = { exp = 95000, gold = 140 },
}

story:quest{
    key = 'moll', name = 'What the Bell Wants', short = 'The bell\'s tongue', series = SERIES, step = 5, level = 23, after = { 'pike' },
    description = 'The moot bell of Sallow rings, and it has no clapper: Moll Dravitt has that, on the Holms. It\'s to go to a boy who lives on the roofs.',
    ask = {
        '"It wasn\'t Nan\'s bell," says Gammer Hasp. "I\'ve told her. I was on the water. I heard the MOOT bell, in the town, and then I heard the water.',
        'And it rings now. You\'ll have heard it, some nights, and they come out and walk. And there\'s nothing IN it. MOLL DRAVITT had the clapper',
        'out, ten years ago, to moor her boats to. That\'s one that sleeps well. She\'s on the HOLMS, away southeast, in the big white house. She burns',
        'people. If you\'re alight, ROLL. Get it off her, and take it to the ROOFS. There\'s a boy there who was born on the moot hall. PIP. He\'ll know how',
        'it hangs. Tell him he\'s got relations."' },
    waiting = '"Dravitt\'s got the CLAPPER," says somebody. "The white house on the south holm. It goes to Pip Highwater, up on the roofs of Sallow, by the moot hall."',
    objectives = { { id = 'moll', kind = 'kill', count = 1, monsters = { sm.id.monster('moll_dravitt') }, text = 'Moll Dravitt dead' } },
    bring = { { item = sm.id.item('bell_clapper'), text = 'the moot bell\'s clapper' } },
    done = {
        'Pip looks at the clapper for a long time, and then he goes up with a rope and hangs it. It takes an hour. He tries it with one finger.',
        '"It\'s the same," he says when he comes down. "I thought it\'d sound different. It\'s what I hear when it rings with nothing in it.',
        'Somebody\'s remembering it, then. They\'re remembering it exactly right."' },
    pay = { exp = 120000, gold = 200 },
}

-- Nan's own clause is in east.lua, for she ends the last quest too

M.jory = story:giver{ ends = { 'reeds' }, starts = { 'stilts' }, idle = book.news{
    { 'sallow_mere:sluice', '"It went dark, last night," says Jory. "Properly. All the stars came out. I sat with my back to the WEST."' },
    { '"I\'ve stones to do," says Jory. "There\'s always a few been moved. The efts say it isn\'t them, and they count them for me."' },
} }

M.gammer = story:giver{ quests = { 'pike' }, ends = { 'stilts' }, starts = { 'moll' }, idle = book.news{
    { 'winter_march:answer', '"I heard," says Gammer Hasp. "So that\'s what it was for. All that way up there." She looks at her tins. "I\'d still have liked my sister."' },
    { 'sallow_mere:sluice', '"There\'s ground come up," says Gammer Hasp. "Out by the bakery. I\'ve sent a boy to stand on it. I\'ll go when he\'s stopped laughing."' },
    { '"You can walk how you like now," says Gammer Hasp. "Stamp. We\'re all practising."' },
} }

-- ---------------------------------------------------------------- Hester's leeches

story:quest{
    key = 'leech', name = 'Volunteers', short = 'Leeches', level = 20,
    description = 'Hester Rudd is nearly out of leeches. There\'s a pool in the southeast of the reeds, and only one way to pick them.',
    not_yet = '"Not off you, dear," says Hester. "They\'d finish you."',
    ask = {
        '"You\'ve got lovely legs for it," says Hester. "I want four. There\'s a POOL in the reeds, over in the southeast, where the efts live. You don\'t catch them.',
        'You take your boots off, and WADE in, and stand there, and think about something nice. They come to you. It doesn\'t hurt! It\'s only that',
        'you go a bit pale."' },
    waiting = '"Four," says Hester. "In the green pool. You WADE. And bring them all home. They fret."',
    bring = { { item = sm.id.item('mere_leech'), count = 4, text = 'mere leeches' } },
    done = {
        'Hester unsticks them, one by one, and says something to each. "This one\'s Wat," she says. "This one\'s Wat, too. I call all the good ones Wat."',
        '"He\'d come round by our house with fish. You\'ll not hear that from most people."' },
    pay = { exp = 40000, gold = 60, items = { sm.id.item('leech_ring') } },
    again = { exp = 1200, gold = 6, done = '"Oh, look at them!" says Hester. "Look how FAT!"' },
}
M.hester = story:giver{ quests = { 'leech' }, idle = '"Always room for four more," says Hester. "If you\'ve blood going."' }

book.act{ words = { { 'wade', 3 } }, bare = true, things = { pool = true, ['in'] = true, into = true, water = true }, rooms = { 'leech_pool' }, run = function(p)
    if not book.alone(p) then return end
    if book.has(p, sm.id.item('mere_leech')) >= 4 then p:tell('You\'ve four on you, and you feel that\'s plenty.') return end
    p:tell('You take your boots off, and wade in, and stand, and think about something nice. After a bit there\'s a small cool kiss on the back of your knee.')
    p:say_room(p.name .. ' stands in the pool, looking noble.')
    p:give(sm.id.item('mere_leech'))
    p:damage{ amount = math.random(12, 25) }
end }

-- ---------------------------------------------------------------- Barnaby's box

local OPEN_FOR = 300
local opened = 0
story:quest{
    key = 'box', name = 'Quits', short = 'The cash box', level = 20,
    description = 'The ferry\'s cash box is still aboard her. Barnaby Tench owes it for a cart and two horses. She\'s only shallow enough to dive in at low water.',
    not_yet = '"You\'d want to be a bit of a swimmer," says Barnaby.',
    ask = {
        '"I never paid," says Barnaby. "Me, a cart, two horses. I said I\'d see him right on the way back. He said, that\'s all right, Barney, it\'ll keep.',
        'It\'s kept. The cash BOX is in her cabin, you\'ll have walked over the top of it. There\'s a hatch with a ring. DIVE for it when the mere\'s out.',
        'When it\'s in the river backs up, and it\'d have you through the wall."' },
    waiting = '"In the ferry\'s cabin," says Barnaby. "Under the hatch, when the water\'s low. DIVE. I\'ve fourpence ready. I\'ve had it ready."',
    bring = { { item = sm.id.item('cash_box'), text = 'the ferry\'s cash box' } },
    done = {
        'Barnaby puts fourpence in the slot, one at a time. It chinks, and he lets out a breath that you\'d say he\'d had in for twenty-two years.',
        '"Quits," he says. He puts it up over the bar where everybody can see it. "I\'ll take it over to him. When I can go."' },
    pay = { exp = 45000, gold = 80, items = { sm.id.item('ferry_token') } },
}
M.barnaby = story:giver{ quests = { 'box' }, idle = '"I sleep a good deal better," says Barnaby. "You sit down. You look like you\'ve been in it."' }

book.act{ words = { { 'dive', 3 }, { 'lift', 4 }, { 'open', 2 } }, bare = true, things = { box = true, hatch = true, ring = true, ['in'] = true, down = true, ['for'] = true }, rooms = { 'sunk_ferry' }, run = function(p)
    if not tide.low() then
        p:tell('You put your head under. The river\'s backed up, and it\'s going through the cabin like a train of horses. You come up again a good way along the rail.')
        return
    end
    if sm.now() >= opened then
        opened = sm.now() + OPEN_FOR
        p:tell('You go down, and get hold of the ring, with your feet on both sides of it, and pull. The hatch comes up with a gulp. You come up with one, too. It\'s open.', 'green')
        p:say_room(p.name .. ' goes under, and comes up blowing.')
        return
    end
    if story:state(p, 'box') ~= 'active' or book.has(p, sm.id.item('cash_box')) > 0 then
        p:tell('It\'s a small green room, with a bench, and a coat on a hook, floating. You look at it as long as your chest lets you.')
        return
    end
    p:tell('You go in by the hatch, along the bench by feel, and there\'s a box, on its shelf, where a man would put it. You come up into the light with it held against you.', 'green')
    p:say_room(p.name .. ' comes up with a box.')
    p:give(sm.id.item('cash_box'))
end }

-- ---------------------------------------------------------------- Perrin's traps

local TRAPS = { trap_west = 'An eel, a good one, and it looks at you as if you\'d walked in on it. You drop it in the tank-bag and let the trap down again.',
    trap_north = 'It\'s bitten clean in half. You tie the rag on the half that\'s left, so that he\'ll know.',
    trap_far = 'A boot, with an eel in it. The eel\'s been very comfortable. You take the eel.',
    trap_deep = 'It comes up heavy. It comes up a great deal too heavy, and it\'s holding on to the other end.',
    trap_east = 'Full, right up to the neck. There must be thirty of them. You let some go, for manners.' }
local TRAP_ROOMS, TRAP_DEEDS = {}, {}
for i, id in ipairs{ 'trap_west', 'trap_north', 'trap_far', 'trap_deep', 'trap_east' } do
    TRAP_ROOMS[i] = id
    TRAP_DEEDS[i] = { id = id, text = ('The %s trap lifted'):format(({ 'first', 'second', 'third', 'fourth', 'fifth' })[i]) }
end
story:quest{
    key = 'traps', name = 'Five Red Rags', short = 'Five red rags', level = 21,
    description = 'Perrin Withy has five eel traps round the Stilts, each on a post with a red rag, and nobody will go out to lift them.',
    not_yet = '"No offence," says Perrin, "but I\'d only have to go and get you back."',
    ask = {
        '"There\'s five," says Perrin. "They go round the north side in a ring, off the end of the smoke racks. A post, and a red rag on each. You just get hold of the line and',
        'LIFT the TRAP, and tell me what was in it. I\'d go. I\'ve only got the one leg that I\'m really fond of."' },
    waiting = '"Five red rags," says Perrin. "All the way round. LIFT each TRAP. Even the fourth one. Especially tell me about the fourth one."',
    deeds = TRAP_DEEDS,
    done = {
        '"Bitten in half," says Perrin, and writes it down. "And it had hold of the other END?" He looks up at the seven half-models with thread on.',
        '"I\'ll make the next one longer," he says. "Here. It was my dad\'s. It\'s been round all five more times than anybody."' },
    pay = { exp = 60000, gold = 100, items = { sm.id.item('oilcloth_hat') } },
}
M.perrin = story:giver{ quests = { 'traps' }, idle = '"Eel tonight," says Perrin. "Eel tomorrow. I\'d give you a boat for a potato."' }

book.act{ words = { { 'lift', 3 }, { 'pull', 3 } }, bare = true, things = { trap = true, line = true, rag = true }, rooms = TRAP_ROOMS, run = function(p, _, room)
    if not book.alone(p) then return end
    if story:state(p, 'traps') ~= 'active' or story:did(p, 'traps', room) then
        p:tell('You feel the line. It\'s set, and there\'s nothing in it yet but patience.')
        return
    end
    p:tell(TRAPS[room])
    p:say_room(p.name .. ' hauls up a dripping trap.')
    story:deed(p, 'traps', room)
    if room == 'trap_deep' then
        local m = sm.room.spawn(p.map, p.room, { monster = sm.id.monster('sallow_mere_monsters:mud_wels'), no_delay = true, crowd = true })
        if m then m:anger(p) end
    end
end }

-- ---------------------------------------------------------------- Minnow's boats

story:quest{
    key = 'boat', name = 'Who Lives Where You Are', short = 'Paper boats', level = 21,
    description = 'Minnow sends letters by paper boat, to find out if there\'s anybody else in the world. None has come back. She\'d like three of them found.',
    not_yet = '"You\'re not very big," says Minnow, "for a big person."',
    ask = {
        '"I put them through the hole," says Minnow. "One a day. It says to send it back, and nobody does. So either there isn\'t anybody, or they\'re rude. The water\'s',
        'always going the same way, that\'s east, so that\'s where they\'ll be. In corners. Wherever there\'s froth. Can you TAKE three out, and tell me',
        'who LIVES there? I\'ve got the ink ready."' },
    waiting = '"Three boats," says Minnow. "They\'re in the corners, where things float to. Look at places properly. Grown-ups don\'t."',
    bring = { { item = sm.id.item('paper_boat'), count = 3, text = 'paper boats' } },
    done = {
        'You tell her: a boy on a roof, an old woman with a lamp, a monk with a fishing line. Minnow writes it all on the map, with her tongue out.',
        '"That\'s FOUR people," she says, "with you." She looks at it, and rubs out a question mark. "I\'m going to need a bigger map."' },
    pay = { exp = 50000, gold = 60 },
}
M.minnow = story:giver{ quests = { 'boat' }, idle = book.news{
    { 'sallow_mere:sluice', '"One came BACK!" says Minnow. "It says, \'I am Pip. I am twenty-two. I live on beans.\' He can\'t spell!"' },
    { '"I\'ve asked the roof one what a cow is," says Minnow. "I don\'t think he knows either."' },
} }

book.act{ words = { { 'take', 3 }, { 'get', 1 } }, things = { boat = true, paper = true }, rooms = { 'nick_roof', 'crab_point', 'water_stair' }, run = function(p, _, room)
    if story:state(p, 'boat') ~= 'active' then p:tell('It\'s somebody\'s letter. You leave it for whoever it\'s to.') return end
    if not book.alone(p) then return end
    local had = sm.session(p)
    if had['boat_' .. room] and book.has(p, sm.id.item('paper_boat')) > 0 then p:tell('You\'ve had the one from here. There\'s another coming, a long way out.') return end
    had['boat_' .. room] = true
    p:give(sm.id.item('paper_boat'))
    p:tell('You fish it out. It\'s stiff with oil, and hardly wet. There\'s writing inside.')
    p:say_room(p.name .. ' picks up a paper boat.')
end }

-- ---------------------------------------------------------------- Old Six-Spot's eggs

local EGGS = { eggs_quay = 'crate', eggs_thorn = 'row', eggs_pool = 'manger' }
story:quest{
    key = 'eggs', name = 'Six, and Six, and Six', short = 'Three jars', level = 22,
    description = 'Three jars of the efts\' eggs have been taken out of the pools, to be sold in Highcrown. Old Six-Spot thinks that they\'re on the Holms.',
    not_yet = '"You are only a small number," says Old Six-Spot, very kindly.',
    ask = {
        '"Six, and six, and six," says Old Six-Spot. "In jars. A woman\'s men came in the night with a net. There are people in the high town who\'d like to have an',
        'EFT in a jar. I asked the YOUNG ones to wait, and I\'d find a person who\'d go. That\'s you. It was the south islands they went to. The thorny one. Things that',
        'men steal get stolen again, there, by what lives in the thorns, and by crabs. TAKE each JAR gently. They\'re listening."' },
    waiting = '"Three jars," says Old Six-Spot. "On the thorn island. Where bottles go, and where shiny things go, and where a man might hide a thing and not come back."',
    bring = { { item = sm.id.item('eft_eggs'), count = 3, text = 'jars of eft eggs' } },
    done = {
        'Old Six-Spot holds each of the jars against his chest. He counts, up to six, three times. You didn\'t know that they could cry. It\'s orange.',
        '"I\'ll tell the young ones," he says, "that it wasn\'t all of you. It won\'t stop them, but they\'ll be ashamed." He hangs something round your neck.' },
    pay = { exp = 80000, gold = 60, items = { sm.id.item('six_spot_charm') } },
}
M.spot = story:giver{ quests = { 'eggs' }, idle = book.news{
    { 'sallow_mere:sluice', '"It\'s going down," says Old Six-Spot. "Our lake. No, no. We\'ve had a lake. How many can say it? And I\'m told that there\'ll be a very good ditch."' },
    { '"Three have hatched," says Old Six-Spot. "One of them has your nose."' },
} }

book.act{ words = { { 'take', 3 }, { 'get', 1 } }, things = { jar = true, eggs = true, glass = true }, rooms = { 'eggs_quay', 'eggs_thorn', 'eggs_pool' }, run = function(p, _, room)
    if story:state(p, 'eggs') ~= 'active' then p:tell('There\'s something alive in it. You\'d want to know whose it was first.') return end
    if not book.alone(p) then return end
    local had = sm.session(p)
    if had['eggs_' .. room] and book.has(p, sm.id.item('eft_eggs')) > 0 then p:tell('You\'ve had the jar from here.') return end
    had['eggs_' .. room] = true
    p:give(sm.id.item('eft_eggs'))
    p:tell(('You ease the jar out of the %s. Six small faces turn round to look at you, one after another.'):format(EGGS[room]))
    p:say_room(p.name .. ' lifts out a big glass jar.')
end }

-- ---------------------------------------------------------------- Nan's letter, and what she gives at the end

function M.nan_letter(p)
    for _, i in ipairs(p:carries()) do
        if sm.item(i):has_tag('post_sallow_mere') then
            if not p:add_exp(40000) then p:tell('"You\'re dead on your feet," says Nan. "Train first, and then come back with that."') return end
            p:take(i)
            p:tell('Nan looks at the writing on the front, and lets go of the bell rope. It\'s very quiet. She reads it standing up. It\'s two pages.')
            p:tell('"He says it\'s cold," she says. "He says he\'s got a boat to look after, and that it\'s a good one. He says, don\'t wait supper." She folds it up')
            p:tell('small, and holds it. "That\'s from before," says Nan. "He\'d no way to know. He\'ll have thought we were all here." Then she takes hold of the rope.')
            p:give{ gold = 60 }
            realm.mark(p, 'sallow_mere:post')
            return
        end
    end
    p:tell(realm.has(p, 'sallow_mere:post') and '"I\'ve got it here," says Nan, and puts her hand flat on her coat.'
        or '"There\'s been no post," says Nan. "It\'ll be the roads."')
end

for word, item in pairs{ pole = sm.id.item('ferrymans_pole'), coat = sm.id.item('ferrymans_coat'), lamp = sm.id.item('ferrymans_lamp') } do
    M['nan_' .. word] = function(p)
        if story:state(p, 'wat') ~= 'complete' then
            p:tell('"That\'s Wat\'s," says Nan. "It stops where it is till he wants it."')
        elseif realm.has(p, 'sallow_mere:chosen') then
            p:tell('"You\'ve had yours," says Nan. "The others are for whoever\'s next. There\'s got to be a next."')
        elseif p:give(item) then
            realm.mark(p, 'sallow_mere:chosen')
            p:tell(('Nan goes in, and comes out with the %s, and holds it a moment longer than she needs to. "He\'d want it used," she says.'):format(word), 'green')
        else
            p:tell('"You\'ve not got a hand free," says Nan. "Put something down."')
        end
    end
end

return M
