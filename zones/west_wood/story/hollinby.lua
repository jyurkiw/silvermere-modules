-- Hollinby's quests (design/quests.md): Jennet Pask's, Sexton Orme's, the bees', and a letter that was a long time in the post.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.west_wood.story.book')
local kinds = sm.require('packs.west_wood.monsters.hollinby')
local roots = sm.require('packs.west_wood.monsters.roots')
local things = sm.require('packs.west_wood.items.things')
local gear = sm.require('packs.west_wood.items.gear')
local zone = sm.require('packs.west_wood.zone')
sm.require('packs.west_wood.areas.hollinby')
sm.require('packs.west_wood.areas.roots')
sm.require('packs.west_wood.story.hollows')
local story = book.story

local SERIES = 'The Shut Wood'

story:quest{
    key = 'hollinby', name = 'Nobody at Home', short = 'Nobody at home', series = SERIES, step = 6, level = 18, after = { 'thread' },
    description = 'Jennet Pask wants to know who is still at home in Hollinby: door keys, the church, and a burner\'s lad on the green.',
    not_yet = '"You came by the front?" says Jennet. "Through all of THEM? I couldn\'t ask you to go back out. Not till I know who sent you."',
    ask = {
        '"Tib Reel sent you? She\'s ALIVE?" Jennet has to sit down on a sack. "Then it isn\'t the whole world. I thought that it might be the whole',
        'world." She counts on her fingers. "I can\'t go past the stone. I\'ve never known who\'s still, who\'s, whether they\'re in there. They',
        'LOCK their doors at night, look. If you brought me the KEYS I could tick them off. And would you go in the church? They\'d have gone to',
        'the church if they\'d had time. And there\'s a boy on the GREEN. He came in the spring, after my smoke. I shouted. I did shout."' },
    waiting = '"The keys to their houses," says Jennet, "and the church, and that boy on the green. I can see his boots from up here."',
    places = { { id = 'green', room = zone:room('the_green'), text = 'The boy on the green seen' },
        { id = 'nave', room = zone:room('the_nave'), text = 'The church seen' } },
    bring = { { item = things.HOLLIN_KEY, count = 5, text = 'Hollinby door keys' } },
    done = {
        'Jennet hangs the keys on nails, each one over its house on the wall, and stands back. "The Fosters," she says. "The Mabbs. Old Tysoe."',
        '"So they had time to go to church." You don\'t tell her about the nightshirts, but she looks at you, and she knows.',
        '"A red thread on his wrist?" she says. "I\'ll put him on the wall as well. What\'s he called?" You tell her. WILKIN, she writes, and',
        'draws him next to the baker, awake.' },
    pay = { exp = 75000, gold = 140 }, mark = 'hollinby',
}

story:quest{
    key = 'reeve', name = 'The Reeve\'s Count', short = 'The Reeve\'s count', series = SERIES, step = 7, level = 19, after = { 'hollinby' },
    description = 'The Reeve of Hollinby won\'t let anybody go until his count is right. Jennet wants his book.',
    ask = {
        '"It\'s the REEVE keeps them at it," says Jennet. "Mr. Stott. I hear him at night, going down the houses. All in, all abed. They get up',
        'because he\'d mark them down. I think that if he STOPPED they could lie still." She\'s wringing her apron. "He\'s one short. It\'s me. You',
        'could tell him that I\'m dead, but he\'d want to see. You won\'t get a blow through that bark. But Sexton Orme says, when the BELL goes, he',
        'puts his pen down. So one of you\'d want to be up the tower. Bring me the book. I\'d like to put myself in it."' },
    waiting = '"He\'s at the end of the long hall, northwest of the green," says Jennet. "And somebody\'s got to be on that bell."',
    objectives = { { id = 'reeve', kind = 'kill', count = 1, monsters = { kinds.REEVE }, text = 'The Reeve stopped' } },
    bring = { { item = things.REEVES_BOOK, text = 'his book' } },
    done = {
        'Jennet reads the last page, and gets a pencil out of her hair. After "Wanting: Pask, J." she writes, "At the mill." She adds it up. It comes right.',
        '"Go and see ORME," she says after a bit. "He says that there\'s something the matter with the ROOTS. He\'s been saying so for years, and I',
        'thought it was one of his jokes."' },
    pay = { exp = 80000, gold = 150 },
}

local wheel = book.news{
    { 'winter_march:answer', '"Did you see him?" says Jennet. She reads your face. "No. There\'d be so many. But they\'ve been let go. That\'s him let go, isn\'t it? Thank you. I\'d sooner know."' },
    { 'west_wood:alder', 'The hatch is open. "I walked to the pump this morning," says Jennet. "There and back. I left the wheel going, just in case."' },
    { '"Mind them as you go," says Jennet. "They were nice people. Mostly."' },
}
story:giver{ clause = 'west_wood_jennet', quests = { 'hollinby', 'reeve' }, idle = wheel }

-- ---------------------------------------------------------------- under the floor

story:quest{
    key = 'roots', name = 'Under the Floor', short = 'Under the floor', series = SERIES, step = 8, level = 19, after = { 'reeve' },
    description = 'Something is eating the wood from below. Sexton Orme wants it stopped, and a piece of what it has been eating.',
    not_yet = '"The Reeve\'s still counting," says Orme. "I can\'t think, with that. See to him, and then I\'ll tell you about the roots."',
    ask = {
        '"Here\'s the joke," says Orme. "I\'ve dug this churchyard for thirty years, and now I\'m planted in it." He waits. "Well. It\'s one ROOT, you',
        'see. I\'m on the end of it, and at the other end there\'s HER. And there\'s something chewing on it. Black, like bootlaces. When she asks, it',
        'comes. The wood grows too fast to be sound, and that\'s what it likes. It\'s got a KING of a sort, southwest, a long way under. Go down by',
        'the CRYPT. If it goes through, she\'ll come down, and she\'s holding up twelve miles of trees. Bring me a bit, so that I\'ll know."' },
    waiting = '"Down by the crypt," says Orme, "and southwest till the light goes yellow. They all lean towards it. And if it shakes itself, for heaven\'s sake don\'t breathe."',
    objectives = { { id = 'king', kind = 'kill', count = 1, monsters = { roots.LACE_KING }, text = 'The Bootlace King dead' } },
    bring = { { item = things.HEARTROT, text = 'heartrot from the great root' } },
    done = {
        'Orme squeezes the white stuff through his fingers, and it runs. "That\'s all through her," he says. "You\'ve bought her a few winters."',
        '"She\'s got to be TOLD. It isn\'t strength that keeps it shut any more. It\'s only that she won\'t stop. There was one of them had the sense to',
        'give it up, a square sort of woman. She came through for onions. She\'s this side of the RING, with a pot on. Take her that, from me."' },
    pay = { exp = 100000, gold = 170 },
}

story:giver{ clause = 'west_wood_orme', quests = { 'roots' }, idle = book.news{
    { 'west_wood:alder', '"She\'s let go of my foot," says Orme. "I felt it. I\'ll not get up, I think. But it\'s nice to be asked."' },
    { '"I\'ll stop here, if it\'s all the same to you," says Orme. "Somebody\'s got to be on the bell."' },
} }

-- ---------------------------------------------------------------- the bees

story:quest{
    key = 'bees', name = 'Telling the Bees', short = 'Telling the bees', level = 18, after = { 'hollinby' },
    description = 'Nobody has told Hollinby\'s bees. Jennet asks that somebody should, at the eldest hive.',
    not_yet = '"They\'ll be wondering," says Jennet, and won\'t say who.',
    ask = {
        '"The BEES!" says Jennet. "Oh, I never. You\'ve got to tell them, when somebody dies. You knock on the hive and you say who. Else they leave,',
        'or they stop. They\'re still working for them, look. All that honey, and it\'s for people who, for nobody. It\'s the old hive, the one with the',
        'little roof, at the bottom of the bee garth. TELL the BEES. They\'ll take it hard. And there\'s them that won\'t like the noise."' },
    waiting = '"The eldest hive," says Jennet. "At the bottom of the garth, southeast. Just tell them. You needn\'t dress it up."',
    deeds = { { id = 'told', text = 'The bees told' } },
    done = {
        '"I heard it stop," says Jennet. "It went quiet all down the garth, and then it started up again, only lower. Did you hear? That\'s them in black."',
        'She gives you what was in the jar on the shelf, and it isn\'t honey.' },
    pay = { exp = 30000, gold = 200 },
}
story:giver{ clause = 'west_wood_jennet_bees', quests = { 'bees' }, idle = '"They\'ve been told," says Jennet. "They\'re very good about it, once they\'ve been told."' }

book.act{ words = { { 'tell', 3 } }, things = { bees = true, bee = true, hive = true }, rooms = { 'eldest_hive' }, run = function(p)
    if story:state(p, 'bees') ~= 'active' then
        p:tell('You don\'t know the names. It\'d be no good without the names.')
        return
    end
    if story:did(p, 'bees', 'told') then p:tell('They know. There\'s a low, slow note coming out of every hive in the garth.') return end
    p:tell('You knock on the hive, and tell them. The Fosters, and the Mabbs, and old Tysoe. The baker. The Reeve. It takes some time.', 'yellow')
    p:tell('All down the garth the noise stops. In the quiet, somebody\'s dogs get up.')
    p:say_room(p.name .. ' knocks on the old hive, and tells it who has died. All down the garth the noise stops.')
    story:deed(p, 'bees', 'told')
    for _ = 1, 3 do
        local m = sm.room.spawn(p.map, p.room, { monster = kinds.HOUND, no_delay = true, crowd = true })
        if m then m:anger(p) end
    end
end }

-- ---------------------------------------------------------------- the letter (its first half is the royal city's)

local function letter(p)
    for _, i in ipairs(p:carries()) do
        local it = sm.item(i)
        if it and (it.name == 'letter to Jennet Pask' or it:has_tag('post_west_wood')) then return i end
    end
end

sm.clause('west_wood_jennet_letter', function(p)
    local i = letter(p)
    if not i then
        if realm.has(p, 'west_wood:letter') then
            p:tell('"By apple time," says Jennet. She\'s got it in her apron. You can see the corner.')
        else
            p:tell('"There won\'t have been one," says Jennet. "He wasn\'t a great hand at writing. And who\'d bring it?"')
        end
        return
    end
    if not realm.has(p, 'west_wood:letter') and not p:add_exp(15000) then
        p:tell('Train first, and then come back with it.', 'yellow')
        return
    end
    p:take(i, 1)
    p:tell('Jennet knows the writing from across the loft. She reads it standing up, and then she sits down and reads it again.')
    p:tell('"He says not to let the thatch go another winter," she says. She looks up. There\'s an ash tree through the thatch. She starts to laugh,')
    p:tell('and she has to hold on to the ladder. "By apple time," says Jennet, when she can. "He says that he\'ll be home by apple time."')
    p:say_room('Jennet Pask reads a letter that ' .. p.name .. ' has brought her.')
    if realm.has(p, 'west_wood:letter') then return end
    realm.mark(p, 'west_wood:letter')
    realm.mark(p, 'west_wood:post')
    p:tell('She takes a tin ring off her finger, two rings, one inside the other, and shuts your hand on it. "He\'d want it to go out and see something."')
    p:give(gear.PASKS_RING)
end)

return true
