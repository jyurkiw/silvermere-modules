-- The main story (design/quests.md): fourteen quests, from a girl who wants a line tied to a loaf that's carried over a bridge.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.high_fells.story.book')
local words = sm.require('packs.high_fells.story.words')
sm.require('packs.high_fells.story.crossing')
sm.require('packs.high_fells.story.stones')
sm.require('packs.high_fells.items.reading')
for _, a in ipairs{ 'b_gorge', 'd_heather', 'e_steadings', 'f_circles', 'h_cliffs', 'i_hold', 'k_kings_hall' } do sm.require('packs.high_fells.areas.' .. a) end
local story, kill, see, item, items, lent = book.story, book.kill, book.see, book.item, book.items, book.lent
local SERIES = book.SERIES

local function gives(...)
    local ids = items(...)
    return function(p) for _, i in ipairs(ids) do p:give(i) end end
end
local function on(key) return function(p) return story:state(p, key) == 'active' end end

-- ---------------------------------------------------------------- Dagna, at the winch

story:quest{
    key = 'line', name = 'A Line Across', short = 'The line', series = SERIES, step = 1, level = 33,
    description = 'Dagna Deepdelve wants a line made fast to the stump on the far side of the gorge. She can let you down to the river. The masons who built the bridge had a ladder up the other wall.',
    not_yet = '"You\'d blow away," says Dagna.',
    ask = { '"I want a LINE tied," says Dagna. "Over there, to the far stump. Then the chair could go across, and not only down. There\'s been nobody I could ask, but that they came back up, and said it\'s rather steep."',
        '"I can put you at the bottom. SIT in the chair. After that you\'re on the other wall, and that\'s sixty foot of nothing, dressed flat, my grandmother did it herself. But the masons went up it every morning. '
            .. 'There was a LADDER." She gives you a ball of tarred line as big as your head. "It pays out by itself. TIE it off, and I\'ll feel it."' },
    waiting = lent('ball_of_line', '"The far stump," says Dagna. "TIE it off. You\'ll want the masons\' ladder. It won\'t be hanging there, she didn\'t like a thing left about. There\'ll be a chain."', 'She looks at your hands, and gets you another ball of line.'),
    on_start = gives('ball_of_line'),
    deeds = { { id = 'tied', text = 'A line tied to the far stump' } },
    done = { '"It HOLDS!" Dagna has hold of the line with both hands, and she\'s leaning on it, and laughing. "Twenty-two years. You just RIDE it, now, whenever you want. I\'ll wind."',
        'She wipes her nose on her wrist. "What\'s it like? Are there still people? Is there a horse on the windowsill?"' },
    pay = { exp = 250000, gold = 60, items = items('dagnas_gloves') },
}

story:quest{
    key = 'count', name = 'Forty-One Stones', short = 'Number nine', series = SERIES, step = 2, level = 33, after = { 'line' },
    description = 'Dagna has thirty-six of the bridge\'s forty-one stones, all numbered. The ninth is still at the bottom of the gorge, in a pool, with something living over it. She\'s lent you a lewis to set in it.',
    ask = { '"I\'ve thirty-six," says Dagna. "There\'s a number under each. You see, she always meant for it to come apart. You don\'t number a thing that\'s going to stay up! I\'ve been told all my life that she knocked it down, and it wasn\'t knocked. '
            .. 'It was UNDONE."',
        '"I need nine, fourteen, twenty-one, twenty-three and thirty. NINE\'s in the pool, over by the far wall. Something\'s built a roof on it. This is a LEWIS, it was hers. You SET it in the hole in the top, and hook on, and I\'ll have it up."' },
    waiting = lent('lewis', '"Nine," says Dagna. "It\'s in the deep pool, against the far wall. SET the lewis, once whoever it is has got off."', 'She has another lewis. It\'s a bit bent.'),
    on_start = gives('lewis'),
    objectives = { kill('toll', 1, 'Whoever\'s sitting on the ninth stone', 'under_toll') },
    deeds = { { id = 'stone', text = 'The lewis set in stone nine' } },
    done = { 'NINE\'s on the rollers, dripping, and she\'s gone along the row and taken away the jar with the flower.',
        '"The others aren\'t down there. I\'ve been over every yard of it. Somebody\'s carried them off, over that side. Keep the lewis." She looks across. "There\'s a man in the tollhouse. He was THERE. He saw her do it. My father '
            .. 'would never let me shout over and ask. Will you? RAFE, his name is."' },
    pay = { exp = 350000, gold = 70 },
}

-- ---------------------------------------------------------------- Rafe Tollen, who saw it, and Odd

story:quest{
    key = 'toll', name = 'A Paper About It', short = 'The paper', series = SERIES, step = 3, level = 33, after = { 'count' },
    description = 'Rafe Tollen saw Brunna Deepdelve drop the bridge. He has the king\'s proclamation about it. He wants six ash shepherds put to rest up on the burned heather, who used to pass his gate every spring.',
    not_yet = '"You\'ll have been sent by that girl," says Rafe. "I can see her lamp. You sort out what SHE wants first."',
    ask = { '"The girl with the lamp wants to know?" says Rafe. "Six, she was. Well, I saw what I saw." He gets a stiff paper out of the cash box. "That\'s what the king said about it. You can READ it. I had it off the stump, by a hook '
            .. 'and a long string. Mind the creases."',
        '"And you might do a thing for me. There were some shepherds. Twopence a leg, twice a year, and never once tried to hide a lamb. They were up on the heather when IT went over. They\'re up there yet, whistling. Six of them. Lay them down."' },
    waiting = lent('proclamation', '"Six of the shepherds," says Rafe, "on the burned part. And READ that paper. Look at all of it."', 'He sighs, and gives you the paper again.'),
    on_start = gives('proclamation'),
    objectives = { kill('shepherds', 6, 'Ash shepherds laid down', 'ash_herd') },
    bring = { item('proclamation', 1, 'the king\'s proclamation') },
    done = { 'Rafe takes the paper back, and has the lid half shut, and then he takes it out and holds it at arm\'s length.',
        '"That\'s dated the week before," he says. He counts on his fingers. "No. He\'d have to have known that she would. He\'d have to have TOLD her." He sits down on the cash box.',
        '"She said, are you clear. She said, go in, Rafe, and get your girl away from the window." It\'s a while before he goes on. "There\'s a small giant, up the drove road, ODD. He told Colm that his aunt\'s got a white stone with a number on. You\'d want to be '
            .. 'quick. She\'s making cheese with it."' },
    pay = { exp = 400000, gold = 80, items = items('toll_badge') },
}
story:giver{ clause = 'high_fells_rafe', quests = { 'toll' }, idle = '"I\'ve got the last day\'s takings here," says Rafe. "I don\'t know as I\'ll send it to him, now. I might ask him for a receipt."' }

story:quest{
    key = 'press', name = 'The Big Cheese', short = 'Fourteen', series = SERIES, step = 4, level = 34, after = { 'toll' },
    description = 'Mother Thrum weighs down her cheese press with stone fourteen. Odd would carry it out for you, if his aunt weren\'t in the dairy next door. She has to be got past, and the lewis set.',
    not_yet = '"I\'m not to talk to people unless they KNOW somebody," says Odd. "Do you know Rafe? He has a gate."',
    ask = { '"It\'s got a FOURTEEN on it," says Odd. "I can do numbers. It\'s on the press, in the room next to the dairy. It isn\'t hers. She found it. She puts people under it too, when they\'re rude, and they come out ever so flat."',
        '"I could carry it down for you. I would! I\'d only want a ring to put my finger in. But I can\'t while she\'s IN. She\'d hear me. I\'m not very quiet." A bird falls out of a tree. "I\'m to be at the window. You see to Auntie, and SET the thing."' },
    waiting = lent('lewis', '"I\'ll be at the window," says Odd, in a whisper, and a shutter comes off. "You see to Auntie, and then SET the lewis."', 'Odd\'s made you a lewis, out of three spoons.'),
    objectives = { kill('thrum', 1, 'Mother Thrum', 'mother_thrum') },
    deeds = { { id = 'stone', text = 'The lewis set in stone fourteen' } },
    done = { 'Odd\'s back. He\'s got mud up to the knee, and that\'s a good deal of mud. "I put it on the edge, and I RANG, like you said, and there\'s a little person came up. She said thank you! She\'s got the same nose as the one who used to come up for '
            .. 'the RENT."',
        '"There\'s one in the circles. It turned up in the middle of the old kings, after the bridge. Skarn had it put there, so as they\'d have something to trip on. You\'d better ask my gran about that. BERA. She\'s mostly awake."',
        'He\'s knitted you something. There are bees in it.' },
    pay = { exp = 500000, gold = 90, items = items('odds_scarf') },
}
story:giver{ clause = 'high_fells_odd', quests = { 'press' }, idle = '"Gran likes it if you bring her a pie," says Odd. "And there\'s the RENT, and there\'s my CALF, only I\'m not to say about the calf."' }

-- ---------------------------------------------------------------- Old Bera

story:quest{
    key = 'thirteen', name = 'One Too Many', short = 'Twenty-three', series = SERIES, step = 5, level = 35, after = { 'press' },
    description = 'There are twelve kings in the ring on the moor, and lately when anybody counts there are thirteen. Old Bera wants whatever it is out of her family. Stone twenty-three is in the middle.',
    not_yet = 'Old Bera considers you. The light changes. "Has Odd eaten?" she says. "Go and see Odd."',
    ask = { '"Twelve," says Old Bera. A cloud goes over. "There\'s my husband. There\'s his father. There\'s that one who was sick on the harp. Twelve." The wren sings all of its song. "I count them, of an evening. I\'ve been getting thirteen."',
        '"That isn\'t one of ours. It\'s come to sit with them, to see what they know. It hasn\'t got a thought in it. It\'s only waiting for you to get to the end, and TURN your back. Break it. Then you can have your white stone. It\'s '
            .. 'been digging in Orm\'s foot."' },
    waiting = lent('lewis', '"Twelve," says Old Bera. "When it\'s twelve, you can SET your bit of iron."', 'There\'s an iron lewis in the grass on her knee. It wasn\'t there. You don\'t see her hand move, but it\'s in a different place.'),
    objectives = { kill('odd_one', 1, 'The one too many', 'the_thirteenth') },
    deeds = { { id = 'stone', text = 'The lewis set in stone twenty-three' } },
    done = { 'Old Bera\'s lips go, for a good time. "Twelve," she says. A wrinkle runs all down one side of her, and some moss drops off. It\'s a smile.',
        '"That\'s the bridge girl\'s," she says, "that stone. She sat up here with us, that last night. An hour, by the moon. She had her pin. She said, Bera, how do you SIT? I said, what for? She said that it might be a long winter."',
        '"You go UP. There\'s a white one in a nest. The bird people have a book, where they put who goes by. MARIT, she\'s sensible. Take the wren\'s feather. He says so."' },
    pay = { exp = 600000, gold = 100, items = items('wren_brooch') },
}
story:giver{ clause = 'high_fells_bera', quests = { 'thirteen' }, idle = 'You wait. The wren goes off, and comes back with a spider. "No," says Old Bera, at last. "It\'s gone."' }

-- ---------------------------------------------------------------- the griffon keepers

story:quest{
    key = 'keepers', name = 'Eggs for Breakfast', short = 'Thirty', series = SERIES, step = 6, level = 36, after = { 'thirteen' },
    description = 'Hask Eggbreaker has moved in on the tops with a frying pan. The keepers want him off. Then they\'ll lend four griffons to carry stone thirty, which is in the oldest nest on the cliff, under an egg.',
    not_yet = '"You\'ve come up the ledges with no one\'s word," says Marit. "I don\'t say that it wasn\'t well done. Whose are you? Go and get somebody on the moor to vouch for you."',
    ask = { 'Marit looks at the wren\'s feather, and stands a bit straighter. "Then you\'re all right," she says.',
        '"Hask. He\'s on the tops, with a pan. He\'s had ninety eggs this spring. We\'ve nine keepers, and he\'s thrown two off. When he comes at you he KICKS. There\'s nothing behind you up there, so you\'d better have hold of something."',
        '"The white stone\'s in Primula\'s mother\'s nest, at the west end. She\'d never forgive you if you took it. But she\'d move over, for four of her own that asked her politely. SET your iron in it, and whistle."' },
    waiting = lent('lewis', '"Hask," says Marit. "And then the west nest, and SET your iron in the stone. Watch his feet."', 'She hands you a lewis off a hook by the door. "We found that in a horse," she says.'),
    objectives = { kill('hask', 1, 'Hask Eggbreaker', 'hask') },
    deeds = { { id = 'stone', text = 'The lewis set in stone thirty' } },
    done = { '"They put it down on the shelf as if it were a sleeping child," says Marit. "Boswell got stroked. He\'s been unbearable." She pushes a chair out for you with her foot. It\'s one of the dusted ones.',
        '"That\'s four. Your girl wants twenty-one, and I know where that is. I watched them drag it. It\'s in the giants\' king\'s hall, under his feet, and the only way into that is up through the HOLD. Before that, though, you talk to old TOBIT."' },
    pay = { exp = 700000, gold = 110, items = items('keepers_cloak') },
}
story:giver{ clause = 'high_fells_marit', quests = { 'keepers' }, idle = '"There\'s a chair for you," says Marit. "You\'ll have noticed that we\'ve a few."' }

story:quest{
    key = 'seen', name = 'All Well', short = 'The log', series = SERIES, step = 7, level = 36, after = { 'keepers' },
    description = 'Old Tobit had the watch on the night that the bridge fell. He wrote it all down in the keepers\' log, and it\'s still in the old watch-hole, along the east ledges.',
    not_yet = '"Dark," says Old Tobit. "Dark. Dark. A big fellow with a pan. You\'ll have to see MARIT about him."',
    ask = { '"I saw her," says Tobit. "I saw it all. But I\'m not to say what I think I saw, I\'m to say what I put DOWN. That\'s what it\'s for. You get so as you make it better."',
        '"It\'s in the log. It\'s on the hook, in the old watch-hole, out on the ledges, by the crack that laughs. I came in for my tea, and I left it on the hook." He holds out his hand, and it\'s shaking, and he looks at it. "I\'d not mind having it by me."' },
    waiting = '"On the hook," says Tobit. "In the watch-hole. GET it down, and you can READ it as you come."',
    bring = { item('watch_log', 1, 'the keepers\' log') },
    done = { 'Tobit finds the page by feel. "There," he says. "ONE DWARF, F., OLD. THIS SIDE. I put that. They all said she\'d gone down with it, and I thought, well, I\'m nobody. But I put it."',
        '"She went home. And then it was lamps, up to the spring, every night, going NORTH. And they came back quicker, so they were lighter. They took something up that road, to somebody, and they\'d nobody up there but the pass."',
        'He shuts it, and keeps his hand on it. "Then no lamps. I\'ve looked every night. There\'s a HOLD full of folk in there, and not one of us went and KNOCKED. There\'s a bit of smoke, though, now and then. It\'s about enough for one kettle."' },
    pay = { exp = 750000, gold = 110, items = items('watch_glass') },
}
words.find{ room = 'old_watch_hole', what = { 'log', 'book' }, item = 'watch_log', may = on('seen'),
    line = 'You unhook the string, and the book comes down into your hands, heavy with rain. There\'s a pencil in it, for a marker.', no = 'It\'s the keepers\', and it\'s hung there for somebody to come back to.' }

story:quest{
    key = 'door', name = 'Smoke for One Kettle', short = 'One kettle', series = SERIES, step = 8, level = 37, after = { 'seen' },
    description = 'There\'s somebody in the hold. Old Tobit has seen the smoke. Get past the warden who\'s still on watch over the great hall, and find who has the kettle on.',
    ask = '"Go and see whose kettle it is," says Tobit. "West, on the old paving. There was a warden, KETTIL. He\'d not let his own mother by without the day\'s word. If he\'s up, you\'d want to know what day he thinks it is."',
    waiting = '"There\'s smoke again," says Tobit. "Low down. It\'s mushroom, if you ask me."',
    objectives = { kill('kettil', 1, 'Warden Kettil relieved', 'warden_kettil') },
    done = { '"You came in by the DOOR?" says Nib. He\'s dropped the ladle. "Then Kettil\'s. Oh. He used to give me his crusts." He picks up the ladle, and washes it. "He was only woken up wrong. It was the hammers. They hit them, to see."',
        '"There\'s three hundred and eleven of us. I\'ve got it written up. I\'m the one. It\'s only that nobody\'s come." He\'s put a bowl in front of you, and a spoon, and he\'s straightened the spoon. "What day is it? No, don\'t. Eat it while it\'s hot."' },
    pay = { exp = 850000, gold = 120 },
}
story:giver{ clause = 'high_fells_tobit', quests = { 'seen' }, starts = { 'door' }, idle = '"One traveller," says Tobit, writing. "Good boots. All well."' }

-- ---------------------------------------------------------------- Nib, in the kitchen

story:quest{
    key = 'bread', name = 'Two Hundred', short = 'The bread book', series = SERIES, step = 9, level = 38, after = { 'door' },
    description = 'Nib was nine when the hold went quiet. He wants to know why the bread ran out. The quartermaster\'s bread book is in the store with two doors, on the lowest floor.',
    ask = { '"Did they send you to ask why?" says Nib. "I\'ve wondered. We\'d enough. I\'ve done the sums since, and we\'d enough for all of us until June. And the king had said that something bad was coming down the road, and shut everything, and never say who told you."',
        '"But I pushed the barrow. I don\'t remember anything bad. I only remember hands. It\'d be in the bread BOOK. It\'s in the store with the two doors. I don\'t go down that end. One of them\'s got up, there, and it used to be my uncle."' },
    waiting = '"It\'s chained up," says Nib. "But if you GET it, it comes. The chain was only for show."',
    bring = { item('bread_book', 1, 'the bread book') },
    done = { 'Nib reads it standing up. He reads it slowly, with his lips. When he gets to the end he goes back to the beginning, and the soup boils over, and he doesn\'t see.',
        '"They were HUNGRY," he says. "That\'s all it was. That\'s all that was coming down the road. It was big lads with no dinner. And they\'d told us that it was a, and they\'d told THEM, I suppose, that we. And she just had it baked."',
        '"She\'d broken her own bridge for it. And then she\'d gone and looked through the hatch." He dries the book with his apron. "I\'m glad it was that. I did think we might\'ve been careless."' },
    pay = { exp = 900000, gold = 130, items = items('hearth_mittens') },
}
words.find{ room = 'bread_store', what = { 'book', 'ledger' }, item = 'bread_book', may = on('bread'),
    line = 'You take hold of the ledger, and the chain comes out of the desk with it. It\'s made of paper, painted. A child did that.', no = 'It\'s all sums, and somebody\'s chained it up. You leave it for whoever it belongs to.' }

story:quest{
    key = 'sitting', name = 'The Long Sit', short = 'The Long Sit', series = SERIES, step = 10, level = 39, after = { 'bread' },
    description = 'The whole hold sat down round a hearth under the mines, and turned to stone, to wait. Something down there eats lamps, and Nib can\'t get by it to look after them. He\'d like to know if they\'re all right.',
    not_yet = '"I\'d ask you something else," says Nib. "But it\'s dark down there. It\'s darker than you are, I think. Have some more soup."',
    ask = { '"I used to go every Sunday," says Nib, "and dust. It\'s down the mines, and down again. I\'d take a lamp, and I\'d say what I\'d had for dinner. And then one Sunday the lamp went out. And I lit it, and it went out, and there was something BREATHING IN."',
        '"It\'s had every lamp we\'ve got. It can\'t bear one being lit in front of it. Would you see if they\'re all right? You needn\'t dust." He gives you a duster.' },
    waiting = '"Past the thing that eats lamps," says Nib. "Down the mine, and down. They\'ll be all round the hearth. You can\'t miss Mrs Tolley, she\'s got a hat."',
    objectives = { kill('lamps', 1, 'What eats the lamps', 'lamp_eater') },
    places = { see('hearth', 'long_sit', 'The hearth of the Long Sit') },
    done = { 'Nib counts on his fingers while you tell him. He asks after eleven of them by name. You hadn\'t thought that you\'d looked so closely, but you find that you know.',
        '"And her? She\'s by the gate, on her own. She\'s holding it shut. She said that nobody\'s to have the pin off her but one person. She said that she\'d know when she HEARD it." He looks at you. "I\'ve tried mine. I\'ve tried everyone\'s that I know."' },
    pay = { exp = 1000000, gold = 150, items = items('nibs_apron') },
}

story:quest{
    key = 'north', name = 'The Other Door', short = 'The North Door', series = SERIES, step = 11, level = 39, after = { 'sitting' },
    description = 'At the far end of the dwarves\' road there\'s a door with a bread hatch in it. Nib hasn\'t been able to get there for years. He\'d like somebody to knock, so that they\'ll know.',
    ask = { '"Would you do the barrow?" says Nib. "I don\'t mean the barrow. There isn\'t anything to put in it. But I used to go, midwinters, and KNOCK, so they\'d know we hadn\'t forgotten. I\'ve missed four."',
        '"It\'s north, from the lamp road, all the way along. There\'s a hatch. You needn\'t say who you are. We never asked."' },
    waiting = '"All the way along, and KNOCK," says Nib.',
    deeds = { { id = 'knock', text = 'Knocked at the North Door' } },
    done = { '"They knocked BACK?" Nib sits down on the coal. After a bit you find that you\'re sitting on the coal as well.',
        '"I thought it was only me," he says.',
        'He gets up, and blows his nose, and puts another log on, and moves the pot over, and gets down a bigger pot.' },
    pay = { exp = 900000, gold = 120 },
}

story:quest{
    key = 'king', name = 'The King\'s Footstool', short = 'Twenty-one', series = SERIES, step = 12, level = 40, after = { 'north', 'keepers' },
    description = 'The last stone\'s under the feet of King Skarn. The way up to him is through the last gate, and Brunna Deepdelve\'s sitting there with her hand on the pin, till she hears one name.',
    not_yet = '"It\'s the last gate, next," says Nib. "I don\'t like to send anybody there who hasn\'t had two helpings."',
    ask = { '"The middle one? TWENTY-ONE?" says Nib. "That\'s what he\'s got his feet on! He came down by the last GATE, with a hammer, when nobody brought the rent, and she put the pin in it behind him. It goes up to his kitchen."',
        '"You\'d have to get the pin off her. She\'ll want the name. It\'s somebody she\'d get up for. It\'d be somebody that wasn\'t here, wouldn\'t it? Or she wouldn\'t need to be told."',
        '"He\'s got a chair he took off his dad. Don\'t let him sit in it, that\'s all. He gets better." He pushes a loaf-shaped bit of mushroom into your pack. "If that girl of yours gets her bridge up, could you say to her? About us?"' },
    waiting = lent('lewis', '"She wants a name, for the pin," says Nib. "Then it\'s up the stair. SET your iron in the stone when he\'s not on it."', 'Nib has one in the drawer with the egg whisks.'),
    objectives = { kill('skarn', 1, 'King Skarn', 'king_skarn') },
    deeds = { { id = 'pin', text = 'The pin, out of Brunna\'s hand' }, { id = 'stone', text = 'The lewis set in stone twenty-one' } },
    done = { 'TWENTY-ONE\'s on the rollers. The whole row\'s there, and there isn\'t a jar left in it. Dagna\'s holding the last of the flowers, and she doesn\'t seem to know what to do with them.',
        'You tell her. You tell her who\'s sitting by a gate with her chin up, and what it was that made her open her hand.',
        'Dagna doesn\'t say anything at all. She goes and looks over the edge for a time. Then she comes back, and rolls up her sleeves.' },
    pay = { exp = 2000000, gold = 200, items = items('deepdelve_signet') },
}
story:giver{ clause = 'high_fells_nib', quests = { 'bread', 'sitting', 'north' }, ends = { 'door' }, starts = { 'king' },
    idle = 'Nib puts out three hundred and eleven bowls, and looks at them, and gets one more. "There\'s you," he says.' }

-- ---------------------------------------------------------------- the bridge

story:quest{
    key = 'bridge', name = 'One Knock', short = 'One knock', series = SERIES, step = 13, level = 40, after = { 'king' },
    description = 'All forty-one stones are home. Dagna has raised them on the winch, and they\'re standing on nothing but timber. One thing\'s wanted: the pin, driven home under the broken edge.',
    ask = { '"I\'ve been doing this in soap since I was seven," says Dagna. "You go and sit down."',
        'You do. You don\'t sleep much. All night there\'s a creak, and a clack, and a small voice saying numbers. In the morning there\'s a white arch right over the gorge, on a thicket of poles, with a gap in it that you could put your arm in.',
        '"It wants the PIN," says Dagna. She\'s grey with dust from head to foot. For a moment it\'s a different face. "It goes in under the edge, by the stair. I can\'t. I\'d only miss. You DRIVE it."' },
    waiting = function(p)
        p:tell('"Under the edge, by the stair," says Dagna. "DRIVE the pin. One knock. If it wants two, I\'ve got it wrong."')
        if not words.carries(p, 'bridge_pin') and not story:did(p, 'bridge', 'driven') then
            p:tell('"You\'ve not LOST it," says Dagna. "No. She\'s had it back off you. That\'d be like her. You\'d better go and say my name again."')
        end
    end,
    deeds = { { id = 'driven', text = 'The pin driven' } },
    done = { 'Dagna walks out on it. She goes to the middle, and jumps, twice, as hard as she can. It doesn\'t so much as notice.',
        'There\'s a man on the far side in a blue coat, with a pike. He\'s got a cash box under his arm. He looks at the bridge, and at the gate, and at the box. Then he opens the gate, and puts his hat on straight, and holds it.',
        '"TWOPENCE," Rafe Tollen shouts over, and his voice cracks in the middle. "No! No. Go on. Go on over!" A cow walks out on to the bridge. She\'s got a bell. All the rest are behind her.' },
    pay = { exp = 3500000, gold = 300 }, mark = 'bridge',
    on_finish = function(p) p:tell('From the end of the road, northwest is a bridge again.', 'yellow') end,
}
words.on{ word = 'drive', room = 'shelf_stair', item = 'bridge_pin', what = { 'pin', 'iron' }, run = function(p)
    if story:state(p, 'bridge') ~= 'active' then return p:tell('There\'s a square hole here, under the broken edge, clean and oiled. It\'d fit. There\'s nothing yet for it to hold up.') end
    if story:did(p, 'bridge', 'driven') then return p:tell('It\'s home.') end
    p:take(sm.id.item('bridge_pin'))
    p:tell('You set the pin to the hole. Somebody\'s left a mallet on the step, a small one, with the head worn. You swing it.')
    p:tell('Knock.', 'cyan')
    p:tell('All along the arch the stones settle, one against another, one to forty-one, with a noise like someone going along a keyboard with a thumb. Then the poles start to fall out from under it, by themselves, because they aren\'t holding anything.')
    p:say_room(p.name .. ' drives an iron pin in under the edge of the road, and forty-one stones sit down.')
    story:deed(p, 'bridge', 'driven')
end }

story:quest{
    key = 'loaf', name = 'The First Loaf', short = 'The first loaf', series = SERIES, step = 14, level = 40, after = { 'bridge' },
    description = 'The first thing over the bridge ought to be bread. Dagna has baked a loaf, or Corm has. It\'s for the hearth of the Long Sit. It wants breaking there.',
    ask = { '"There\'s a thing you do," says Dagna, "with a new bridge. The first load over is bread, and you don\'t charge." She\'s got a cloth with something in it. "I baked it. Well, Corm sewed up the crust."',
        '"I\'d go. I AM going. I\'ve only to do the parapet, and then the lamps, and then I\'ll go. I will." She\'s looking at the hill. "You go first. You know where they are. BREAK it by that hearth where they can smell it. They might only want asking."' },
    waiting = lent('first_loaf', '"By the hearth," says Dagna. "BREAK it, where they can smell it."', 'She has baked another. It\'s rounder.'),
    on_start = gives('first_loaf'),
    deeds = { { id = 'broken', text = 'The loaf broken at the hearth' } },
    done = { 'Dagna\'s sitting on the parapet, in the middle, with her legs over. There\'s somebody next to her on a mason\'s stool, an old woman, grey, with stone dust coming off her elbows when she moves. They\'re both looking at the joint between twenty and twenty-one.',
        '"It\'s a hair proud," says the old one.',
        '"It is NOT," says Dagna.',
        'Neither of them looks round. But the old one holds something out to you, sideways, without a word, and it\'s warm from her hand.' },
    pay = { exp = 1000000, gold = 150, items = items('fell_steel') },
}
words.on{ word = 'break', room = 'long_sit', item = 'first_loaf', what = { 'loaf', 'bread' }, run = function(p)
    if story:state(p, 'loaf') ~= 'active' then return false end
    p:take(sm.id.item('first_loaf'))
    p:tell('You break the loaf over the cold hearth. The steam goes up, and it hangs there, and then it goes out along the rings, slowly, over all the bent heads.')
    p:tell('Nothing happens. You hadn\'t really thought that it would. You put the halves down, and you\'re nearly at the door, when behind you somebody says, thick with sleep, "Is that the crust? Bags I the crust."')
    p:tell('It\'ll be slow. It\'s twenty-two years, and there are three hundred of them. But one child, in the front, has moved over, by about the width of a boy.', 'cyan')
    p:say_room(p.name .. ' breaks a loaf over the cold hearth.')
    story:deed(p, 'loaf', 'broken')
end }

story:giver{ clause = 'high_fells_dagna', quests = { 'line', 'count', 'bridge', 'loaf' }, ends = { 'king' },
    idle = function(p)
        if story:state(p, 'loaf') == 'complete' then
            p:tell('"Gran says that you\'re to have your boots resoled," says Dagna. "She says they\'re a disgrace. She means thank you."')
        else
            p:tell('Dagna counts the jars. "Go and ask on the other side," she says. "There\'ll be somebody who\'s seen a white stone. People don\'t mind telling you, if you\'re not a Deepdelve."')
        end
    end }

sm.clause('high_fells_dagna_pin', function(p)
    if realm.has(p, 'high_fells:bridge') then return p:tell('"One knock," says Dagna. "It only wanted one knock."') end
    p:tell('"That\'d be the whole trick of it," she says. "Forty-one stones, and one pin. If you had it out, they\'d go. And if you had it, and you\'d all the stones, they\'d go back. She had one made. It isn\'t down there. I\'ve sieved that river."')
end)

sm.clause('high_fells_brunna', function(p)
    p:tell('Nothing. A bit of grit runs down. You\'ve the clear idea that she\'s heard that one, and it\'s not the word that she\'s waiting for. You could always SAY something else.')
end)

return story
