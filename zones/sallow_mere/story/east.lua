-- The end of the zone's story (design/quests.md): the abbot, the works, and Wat, and what Brother Oswin and Adam Cogg want besides.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.sallow_mere.story.book')
local zone = sm.require('packs.sallow_mere.zone')
local kinds = sm.require('packs.sallow_mere.monsters.east')
local people = sm.require('packs.sallow_mere.monsters.people')
local things = sm.require('packs.sallow_mere.items.things')
local gear = sm.require('packs.sallow_mere.items.gear')
sm.require('packs.sallow_mere.areas.g_abbey')
sm.require('packs.sallow_mere.areas.h_works')
sm.require('packs.sallow_mere.story.town')
local story = book.story

local SERIES = 'The Sallow Mere'

story:quest{
    key = 'abbot', name = 'Only the Sixty', short = 'Only the sixty', series = SERIES, step = 8, level = 26, after = { 'book' },
    description = 'Abbot Sewell took three hundred crowns for beds, and shut the door. He sits under the Long Light with the key of the sluice house round his neck.',
    not_yet = '"Rest a bit first," says Brother Oswin. "He isn\'t going anywhere. None of us are."',
    ask = {
        '"I\'ve kept the door," says Brother Oswin, "and I never opened it. I\'d like you to know that I know that. He\'s up in the tower. He had the LIGHT turned round, so that it shines',
        'on him. He thinks if he looks long enough, he\'ll come out clean. When it comes round, SHUT your EYES. You\'ve seen them on the walls. And he\'s got the KEY to the SLUICE house',
        'next to his skin. Wat gave it to him to mind, that night, because he was the one man that anybody\'d trust. Bring it down here, and I\'ll tell you the rest."' },
    waiting = '"Up the tower, from the cloister," says Brother Oswin. "SHUT your EYES when it comes round. And bring the sluice-house KEY."',
    objectives = { { id = 'abbot', kind = 'kill', count = 1, monsters = { kinds.ABBOT }, text = 'Abbot Sewell put to rest' } },
    bring = { { item = things.SLUICE_KEY, text = 'the sluice-house key', take = false } },
    done = {
        '"There was somebody at the door," says Brother Oswin. "He said that? At the end?" He wipes his face with his sleeve.',
        '"Well. That\'s something. That\'s one word he never got to before." He puts the key back in your hand, and shuts your fingers on it.' },
    pay = { exp = 185000, gold = 280 },
}

story:quest{
    key = 'works', name = 'Like Silk', short = 'Like silk', series = SERIES, step = 9, level = 27, after = { 'abbot' },
    description = 'Wat Sallow is under the sluice house, and he opens the gates. Shut all three, get past what lives in the wheel pit, and see Adam Cogg, who built it.',
    ask = {
        '"It\'s him that you can hear," says Brother Oswin. "WAT. He came here, after, you see. To count them in. He came up the causeway, running, and he was calling out to them, by name, all',
        'cheerful. And I opened the wicket, and I told him that there wasn\'t anybody. I\'ve never seen a man\'s face do that. He went back, and he\'s been trying to let the water out ever',
        'since. There are three gates. WIND each of them SHUT. There\'s a thing in the pit. And find ADAM COGG, he\'ll be about, in his shop. He\'d never leave it running."' },
    waiting = '"Three gates," says somebody. "WIND the CRANK. One and two are up top, and three\'s down on the gear floor. And that thing in the pit. Then tell Adam."',
    objectives = { { id = 'undershot', kind = 'kill', count = 1, monsters = { kinds.UNDERSHOT }, text = 'The Undershot dead' } },
    deeds = { { id = 'gate_one', text = 'Gate One shut' }, { id = 'gate_two', text = 'Gate Two shut' }, { id = 'gate_three', text = 'Gate Three shut' } },
    done = {
        'Adam Cogg lays his hand on the wall, and it\'s a long time before he says anything. "Quieter," he says. "That\'s three gates shut. That\'s how she should sound."',
        '"He\'ll have them open again in an hour. But he\'ll have had to notice."' },
    pay = { exp = 210000, gold = 320 },
}

story:quest{
    key = 'wat', name = 'Read Me the Names', short = 'The names', series = SERIES, step = 10, level = 27, after = { 'works' },
    description = 'Wat Sallow has to be stopped, and then he has to be told. Read him the names in the register, and then go and tell Nan who rang the bell.',
    ask = {
        '"He\'ll fight you," says Adam. "He\'s not a bad man. It\'s that he\'s busy. If he lets go of that wheel they drown, that\'s what he thinks. So you\'ll have to make him let go. He\'ll run the',
        'water up on you. There\'s a WINDLASS either side, and it wants somebody at each: HEAVE, and it\'ll go down. You\'ll want friends. And then, when he\'s sat down, and he can hear, you',
        'READ him that BOOK. The REGISTER. All of them. He wants to know if they got out. You\'ve got to tell him. Nobody has. We none of us had the heart.',
        'And then go and tell his sister that it wasn\'t her."' },
    waiting = '"Past the pit, and south, and down to the big wheel," says somebody. "Stop him. Then READ him the REGISTER. And then go and tell Nan. It was never her bell."',
    objectives = { { id = 'wat', kind = 'kill', count = 1, monsters = { kinds.WAT }, text = 'Wat Sallow made to let go' } },
    deeds = { { id = 'names', text = 'The names read' } },
    done = {
        'You tell her. It was the moot bell. The council\'s clerk rang it, with his coat on, and went home. Wat never heard hers. He said that he\'d know it anywhere, and he wished he had.',
        'Nan doesn\'t say anything. She\'s got her hand up, for the rope, the way it always is, and she looks at it, up there. It comes down by itself, like something that\'s been let go.',
        'It\'s so quiet that you can hear the river. "He stopped, then," says Nan. "I felt him stop." After a while she goes in, and she comes out with three things, and puts them on the bench.',
        '"He\'d a POLE, and a COAT, and a LAMP," she says. "ASK me for one of them. And I\'ll want a hand with some barrels. She\'s good oak, that ferry. I don\'t see why she should lie there."' },
    pay = { exp = 700000, gold = 500 }, mark = 'sluice',
}

story:giver{ clause = 'sallow_mere_nan', quests = { 'bell' }, starts = { 'reeds' }, ends = { 'wat' }, idle = book.news{
    { 'winter_march:answer', '"They\'ve gone home?" says Nan. "All those? Then he\'ll be—" and she stops, and goes and puts the big pair of boots by the stove.' },
    { 'royal_city:letters', '"There\'s post," says Nan. "Regular. I\'ve told them that they can leave it on the bench. I read it going over."' },
    { 'sallow_mere:sluice', '"She\'s coming up," says Nan. "The ferry. We\'ve got forty barrels under her. He built her to float, she just wanted asking."' },
    { '"Go by the stones," says Nan, "and look at the POST before you go anywhere that\'s got a doorstep. I\'ll be here. You\'ll hear me."' },
} }

-- read to him, once he's sat down: by anybody, for everybody who's there
things.read = function(p, item)
    if item ~= things.REGISTER or not book.here(p, 'wats_wheel') then return end
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do
        if m.number == people.WAT then
            sm.room.tell(p.map, p.room, 'You turn back to the beginning, then, and read him the names. It takes a long time. He knows them all. At some he laughs, and once he puts up his hand, and you wait.', 'cyan')
            sm.room.tell(p.map, p.room, '"That\'s the lot?" says Wat Sallow, when you\'ve shut the book. "That\'s all of them? And they didn\'t," he says, and nods. He looks at the wheel, and it\'s only a wheel.', 'cyan')
            sm.room.tell(p.map, p.room, '"I\'m obliged to you. Tell Nan it was the moot bell, not hers. She\'ll have got it into her head." And there\'s a wet coat, on the edge of a pit, folded.', 'cyan')
            for _, o in ipairs(sm.room.players(p.map, p.room)) do story:deed(o, 'wat', 'names') end
            m:despawn('heard them all')
            return
        end
    end
end

book.act{ words = { { 'wind', 3 }, { 'turn', 4 }, { 'shut', 4 }, { 'close', 3 } }, things = { crank = true, gate = true, rack = true }, rooms = { 'gate_one', 'gate_two', 'gate_three' }, run = function(p, _, room)
    if not book.alone(p) then return end
    p:tell('You lean on the crank, and it goes round, a tooth at a time. The gate comes down, black and streaming, and the river stops talking on this side.')
    p:say_room(p.name .. ' winds the gate shut.')
    story:deed(p, 'works', room)
end }

story:giver{ clause = 'sallow_mere_oswin', quests = { 'abbot' }, ends = { 'book' }, starts = { 'works' }, idle = book.news{
    { 'winter_march:answer', '"You opened a door," says Brother Oswin. "Don\'t tell me what was behind it. I know what it is to stand on this side."' },
    { 'sallow_mere:sluice', '"I\'ve had the big door off," says Brother Oswin. "Hinges and all. I\'m making a table. It seats sixty. I\'ll make some more."' },
    { '"There\'s fish," says Brother Oswin. "There\'s always a fire. If you knock, I\'ll hear you."' },
} }

story:giver{ clause = 'sallow_mere_adam', ends = { 'works' }, starts = { 'wat' }, idle = book.news{
    { 'winter_march:answer', '"So that\'s that," says Adam. "All the way up, eh? I\'d have liked to look at how it was put together."' },
    { 'west_wood:alder', '"Shut Wood oak," says Adam. "There\'s a leaf come out on number two gate. You\'ve been up there, haven\'t you? Tell her that it\'s been well looked after."' },
    { 'sallow_mere:sluice', '"Listen to that," says Adam Cogg, and there isn\'t anything to listen to. He\'s smiling. "Like SILK."' },
    { '"Mind your sleeves," says Adam Cogg. "And it\'s number two gate, if anybody asks."' },
} }

-- ---------------------------------------------------------------- the door

story:quest{
    key = 'doors', name = 'Whoever Knocks', short = 'Whoever knocks', level = 26, after = { 'book' },
    description = 'Brother Oswin wants the great door of Saint Orrin\'s unbarred, and the lamp over the step lit, and can\'t bring himself to do it.',
    not_yet = '"I\'ll tell you about the door another day," says Brother Oswin. "When I know that you know what it is."',
    ask = {
        '"I\'d like it OPEN," says Brother Oswin. "I\'ve sat here twenty-two years with my hand on it. I can\'t do it. My arms won\'t. There are two bars. UNBAR it, from inside. And there\'s',
        'a LAMP outside, over the step. It\'s for people. LIGHT it, will you? He used to say that it only encouraged them."' },
    waiting = '"Two bars," says Brother Oswin. "UNBAR the DOOR. And LIGHT the LAMP, outside, on the step."',
    deeds = { { id = 'unbarred', text = 'The great door unbarred' }, { id = 'lit', text = 'The lamp lit' } },
    done = {
        'There\'s a cold wind, along the floor, and with it people. You don\'t see them. The pews creak, one after another, all down the church, and blankets are being unfolded.',
        'Brother Oswin\'s standing up. He says, "Come in. Come in. Mind the step. How many are you? Come in," and he says it, and says it, and you leave him to it.' },
    pay = { exp = 120000, gold = 100, items = { gear.OSWINS_CLOAK } },
}
story:giver{ clause = 'sallow_mere_oswin_door', quests = { 'doors' }, idle = '"It swings," says Brother Oswin, pushing the door with one finger. "I\'d forgotten that it swung."' }

book.act{ words = { { 'unbar', 3 }, { 'lift', 4 }, { 'open', 2 } }, things = { door = true, bar = true, bars = true }, rooms = { 'abbey_porch' }, run = function(p)
    if not book.alone(p) then return end
    if story:state(p, 'doors') ~= 'active' then p:tell('You put your shoulder under the first bar. "Please," says somebody in the little room. "Not yet. I\'ll ask you."') return end
    p:tell('You get your shoulder under the first bar, and it goes over with a boom that comes back from the far end. Then the second. The knocking\'s stopped. The door leans in, and waits.', 'green')
    p:say_room(p.name .. ' heaves the bars off the great door.')
    story:deed(p, 'doors', 'unbarred')
end }
book.act{ words = { { 'light', 3 } }, things = { lamp = true, light = true, lantern = true }, rooms = { 'abbey_steps' }, run = function(p)
    if not book.alone(p) then return end
    if story:state(p, 'doors') ~= 'active' then p:tell('The lamp\'s got no oil in, and somebody has turned the glass to the wall.') return end
    p:tell('You turn the glass round, and fill it, and light it. It isn\'t much of a lamp. It does the step, and a yard of causeway, and that\'s all that it was ever for.', 'green')
    p:say_room(p.name .. ' lights the lamp over the door.')
    story:deed(p, 'doors', 'lit')
end }

-- ---------------------------------------------------------------- the pins

story:quest{
    key = 'pins', name = 'Three Holes in a Beam', short = 'Gate pins', level = 27,
    description = 'Each of the gates hangs on a pin, and Adam Cogg has only the one. His wardens have the other two, and won\'t give them up without the word.',
    not_yet = '"I\'d not let you near a gate," says Adam. "You\'ve got loose sleeves."',
    ask = {
        '"Three gates, three pins," says Adam. "If they\'re in then a gate stops where it\'s put. I\'ve one. The WARDENS knocked out the rest that night, on the word, all in order. They\'ve',
        'still got them. I trained those lads to hang on to a pin if the roof came in. It did. There\'s two of them, both on the gear floor, one up in the PIN LOFT, and one down in the low',
        'bay. I\'ve told them that it\'s over. They say it\'s not on the sheet."' },
    waiting = '"Two PINS," says Adam. "Off the wardens. It\'s black oak, with an S burned in the end."',
    bring = { { item = things.GATE_PIN, count = 2, text = 'gate pins' } },
    done = {
        'Adam knocks the pins into the beam, one, two, three, and each goes in with a noise like a door shutting in a well-built house.',
        '"That\'s a job done," he says. He takes off his belt, and hangs it on you. "You\'ll want something to put your thumbs in, when you\'re looking at it."' },
    pay = { exp = 145000, gold = 160, items = { gear.COGGS_BELT } },
    again = { exp = 5000, gold = 40, done = '"Spares," says Adam Cogg. "You can never have enough."' },
}
story:giver{ clause = 'sallow_mere_adam_pins', quests = { 'pins' }, idle = '"They\'re all in," says Adam, looking at the beam. "Look at that. Three."' }

return true
