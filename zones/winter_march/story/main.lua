-- The main story (design/quests.md): from the woman on the north porch, through the snow, along the ranks, to the Marshal, and up the hill with the chair on it.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.winter_march.story.book')
local dbg = sm.require('packs.debugger.debugger')
local story, kill, item, kit, realm = book.story, book.kill, book.item, book.kit, book.realm
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

local SERIES = 'The Relief'

-- who gives what, told to the library at the end of the file, when every quest is known
local givers = {}
local function giver(o) givers[#givers + 1] = o end   -- `name` is what the person's `run` calls

-- ---------------------------------------------------------------- the snow

story:quest{
    key = 'train', name = 'Bread for Four Thousand', short = 'Bread for four thousand', series = SERIES, step = 1, level = 40,
    description = 'Somebody under the snow in the pass is knocking. There\'s an old road down there, by a shaft that\'s been dug up from it. Sergeant Finch would like to know who it is, and what they were bringing.',
    not_yet = 'Sergeant Finch looks you over. "I wouldn\'t," she says. "Not yet. Come back when a few more things have tried to kill you."',
    ask = {
        '"I slept in that drift, the night that I came through," says Orla Finch. "There\'s knocking. It\'s under the floor. I asked Ysolde Merrin what it was, and she cried."',
        '"I hadn\'t time. I\'d my father to find. But it\'s been on my mind. There\'s an old road under there, and a SHAFT goes down to it, off the east side. Would you go down, and see what they were carrying? The lead wagon ought to have a WAYBILL. They always do. '
            .. 'And whatever it is that lives down there, I\'d like there to be less of it."',
    },
    waiting = '"Lead wagon," says Orla. "That\'s the furthest north. TAKE the WAYBILL off the spike."',
    objectives = { kill('drift', 12, 'What lives in the drift', 'winter_march_monsters:snow_tick', 'winter_march_monsters:pass_lynx', 'winter_march_monsters:harness_mule', 'winter_march_monsters:snowed_carter', 'winter_march_monsters:hospice_hound') },
    bring = { item('waybill', 1, 'the lead wagon\'s waybill') },
    done = {
        'She reads the waybill standing up. "Forty wagons," says Orla. "Bread." She turns it over, as if there\'d be something on the back that would make it better.',
        '"I\'ve heard all my life that nobody sent any. My mam said so. She said it every time that she cut a loaf." She folds it along the folds. "They were nine miles off. They could see the FIRES."',
        '"So who shut the BREAD out?"',
    },
    pay = { exp = 600000, gold = 200 },
}

story:quest{
    key = 'hands', name = 'Cold Hands', short = 'Cold hands', series = SERIES, step = 2, level = 40, after = { 'train' },
    description = 'The snow in the pass is a person. She\'s in the middle of it. She ought to be told what was on the road, and the Wagon-Master ought to be let stop digging.',
    ask = {
        '"It wasn\'t weather," says Orla Finch. "It\'s her. She\'s in the middle of it, in a place where all the snow comes to. She\'s holding it up. She\'s holding it SHUT. She felt my pulse."',
        '"She hears them. Every night. I think she knows what they are, by now. But nobody\'s said it to her." She doesn\'t look at you. "I had a go. I got as far as good morning."',
        '"There\'s one who\'s still digging, at the front. He\'s dead, and he\'s eleven feet nearer than he was. Somebody ought to tell him to knock off. Then ASK YSOLDE about the KNOCKING. Do it nicely."',
    },
    waiting = function(p)
        if p.room == kit.zone:room('still_place') then return '"He\'s still at it," says Ysolde. "I can feel the spade. Would you ask him to stop? I haven\'t liked to."' end
        return '"The one with the shovel, first. And then her," says Orla. "I\'d come. I\'d only stand there."'
    end,
    objectives = { kill('dray', 1, 'The Wagon-Master laid to rest', 'wagon_master') },
    done = {
        'You tell her. It doesn\'t take long: forty wagons, bread, a man called Tallow who sent them on his own word. Ysolde Merrin doesn\'t turn round.',
        '"I thought that they were very well-mannered," she says, "for the dead. They\'d knock, and wait, and then knock. I counted. It was sixty-one days."',
        'After a good while she says, "The letter said that there was nobody left to be sorry about. It would have been so EASY to look."',
        'Something runs down the inside of the ice by her cheek, and freezes, and is part of it. "Go and see the others," says Ysolde. "The ones in the lines. They never knocked at all. Nobody\'s ever said that they were good at it."',
    },
    pay = { exp = 800000, gold = 200 },
}
giver{ name = 'ysolde', ends = { 'hands' }, quests = { 'thaw' },
    idle = function(p)
        if book.over(p, 'thaw') then return 'She has her forehead against the snow. "I\'m letting it down slowly," says Ysolde. "A little each night. You can\'t just drop a thing like this. There are people underneath."' end
        if realm.has(p, 'red_valley:vail') then return '"Oriane Vail\'s gone quiet," says Ysolde. "I used to feel her pulling, from here, like a child on a blanket. That was you, was it? She had the same LETTER. We all had."' end
        return '"I can\'t let go," says Ysolde Merrin, quite reasonably. "He leans on it, you see, from the other side. He\'s so patient."'
    end }

function M.others(p)
    local lines, some = { '"We\'d meet of a Thursday," says Ysolde. "There was cake."' }, false
    local function line(mark, text) if realm.has(p, mark) then lines[#lines + 1], some = text, true end end
    line('red_valley:vail', '"Oriane, in the valley. That\'s one that I can\'t hear any more. It\'s a relief. She never could put a thing down."')
    line('west_wood:alder_quiet', '"And Alder\'s asleep. I felt all the leaves come down at once. He\'ll be glad of it. He did use to go on so."')
    line('west_wood:alder_cut', '"Somebody\'s cut Alder down. I felt that in my teeth. I expect that it had to be done. I\'d sooner you hadn\'t told me."')
    line('west_wood:alder_asks', '"Alder\'s learned to ask people\'s names, has he?" She nearly laughs. "He was forty years old, and he never once asked me mine."')
    line('sallow_mere:sluice', '"There\'s water going out, down in the west. It\'s like a pulse coming back in a foot. Was that you as well?"')
    line('high_fells:bridge', '"And there\'s a weight on the bridge again. I can feel the carts. I\'d forgotten that carts have a sort of tune."')
    if not some then lines[#lines + 1] = '"They\'re all still at it," she says, listening. "Every one of them. Nobody\'s told them that they can stop, either."' end
    kit.tell(p, lines)
end

-- ---------------------------------------------------------------- the field

story:quest{
    key = 'roll', name = 'Twenty-Two Nights', short = 'Twenty-two nights', series = SERIES, step = 3, level = 41, after = { 'hands' },
    description = 'Those men on the field who are read out stand quietly. Those who aren\'t have begun to walk about. Philippa Rede is four leaves short of a muster roll, and it\'s the nameless who\'ve got them.',
    not_yet = '"Hart, Benjamin," says Philippa Rede, and holds up a finger, to say: not in the middle of the Harts. Sergeant Finch, on the porch, looks as if she wants somebody.',
    ask = {
        'Philippa Rede keeps her finger on the place, and drinks some hot water. "There were a hundred and six leaves," she says. "I had it on a coal cart, and there was a wind. I got here with a hundred and two."',
        '"That\'s a hundred and sixty men whom I can\'t call. I can hear them, going round. They go up to the end of a line, and nobody\'s got their name." She turns the page, and smooths it. "They come right up under the window. I think that they\'re listening for it."',
        '"The leaves blew that way. They\'ll have picked them up: you would. You\'d know that it was something to do with you. Get me my four LEAVES. And the ones who\'ve got too far gone to read their own, let them lie down."',
    },
    waiting = '"Four leaves," says Philippa, "and there\'ll be a good many who\'ll fight you for them. Do say that you\'re sorry. It costs nothing."',
    objectives = { kill('nameless', 16, 'The nameless laid down', 'winter_march_monsters:nameless_pike', 'winter_march_monsters:nameless_bow', 'winter_march_monsters:lost_drummer', 'winter_march_monsters:nameless_serjeant') },
    bring = { item('winter_march_monsters:roll_leaf', 4, 'the lost leaves of the roll') },
    done = {
        'She lays the four leaves down in order, and squares them to the edge. She\'s quite a while about it. Then she puts on her eyeshade, takes a mouthful of water, and stands up straight.',
        '"Abel, John," reads Philippa Rede. "Abel, William. Acton. Adder."',
        'Out on the field, a long way off, somebody stops walking.',
        'She reads all hundred and sixty. It\'s dark by then. "That\'s twenty-three nights, now," she says, and she sounds as though it were a present. "Sergeant Finch has been in to ask me about an F. You might go and see her."',
    },
    pay = { exp = 1000000, gold = 240 },
}
giver{ name = 'philippa', quests = { 'roll' }, idle = '"A hundred and six leaves," says Philippa Rede. "Complete." She pats it. "I do wish that I\'d a better voice."' }

function M.pask(p)
    kit.tell(p, { '"Pask, William. Hollinby. Private. Third company of the second battalion," says Philippa. "He comes on the nineteenth night, between Parr and Peake. There\'s a mark by him, that he was a good hand with a hedge."' })
    if realm.has(p, 'west_wood:alder') then p:tell('"There\'s someone at Hollinby still asking for him?" She takes the pen, and writes it in the margin, very small. "Well. I shall tell him so. On the nineteenth."') end
end

story:quest{
    key = 'glove', name = 'One Glove', short = 'One glove', series = SERIES, step = 4, level = 42, after = { 'roll' },
    description = 'Serjeant Will Finch went to the war with one glove, for his wife had the other on the needles. His daughter has brought it. She has been along the ranks for three weeks, looking for a face that she knew when she was six.',
    ask = {
        '"I thought I\'d know him," says Orla Finch. "I\'ve been along that whole field with my sleeve, rubbing faces. They\'re all just some man. I was SIX. I know what his knees looked like."',
        'She takes the glove out of her belt. "Mam hadn\'t finished it, when they marched. He went off with the one on and his other hand in his pocket. He said that he\'d come back for it." She puts it in your hands. "I\'m no good at this. You look. You don\'t need him to be anybody."',
        '"He was a tall man. Well. I was a short girl."',
    },
    waiting = function(p)
        if not book.holds(p, 'fathers_glove') and not story:did(p, 'glove', 'given') then
            p:give(sm.id.item('fathers_glove'))
            return 'Orla pulls a grey glove out of her belt. "You left it on the bench," she says. She doesn\'t say anything else about it, and you\'d sooner that she had.'
        end
        return '"You\'d have to look at their hands, I suppose," says Orla. She\'s been looking at faces for three weeks. She stops, with her mouth open. "Oh, I\'m a fool."'
    end,
    deeds = { { id = 'given', text = 'The glove, given to whose it is' } },
    on_start = function(p) p:give(sm.id.item('fathers_glove')) end,
    done = {
        'You tell her where. By the colours, in the front rank. She doesn\'t ask you if you\'re sure.',
        '"Three times," says Orla. "I\'ve been by there three times. I did his face. I said excuse me." She sits down on the step.',
        '"Did he say anything?" And when you tell her, "TERMS? What terms? He\'s never..." She gets up again. "I can\'t go and ask him that. I\'d just stand there and be six. ASK him, would you? What they\'re waiting for. Who they gave their word to. I\'ll be along. I will be along."',
    },
    pay = { exp = 1200000, gold = 260 },
}

kit.on{ words = { 'give', 'put', 'hand' }, room = 'wills_place', item = 'fathers_glove', what = { 'glove' }, run = function(p)
    if not book.on(p, 'glove') then return false end
    p:take(sm.id.item('fathers_glove'), 1)
    p:say_room(('%s puts a glove on one of the men in the front rank.'):format(p.name))
    kit.tell(p, {
        'His bare hand\'s shut, and as hard as a root. You work the glove on over it, one finger at a time. It fits. There was never any doubt that it would fit. She\'d measured it against the other.',
        'It\'s very quiet. All down the line the frost ticks. Then there\'s a crack as small as a twig, and it\'s the ice at the corner of his mouth.',
    }, 'cyan')
    kit.tell(p, { '"That\'ll be Orla," says Serjeant Finch. He doesn\'t move. He\'s got a voice like a gate a long way off. "Is she warm?"',
        'You say that she is. He thinks about it for some time. "Can\'t fall out," he says. "We\'re under TERMS."' })
    story:deed(p, 'glove', 'given')
end }

function M.finch_terms(p)
    if not (book.over(p, 'glove') or story:did(p, 'glove', 'given')) then return p:tell('He\'s one of four thousand. The frost\'s an inch thick on him. He\'s only got the one glove.') end
    kit.tell(p, {
        '"The Marshal went out and sat on a stool," says Will Finch, "across from nobody. When he came back he fell us in. He said, lads, there\'s to be no more bread, and I can\'t take you home. But we needn\'t get up for HIM. We\'ve only to stand. Where we are, till we\'re relieved."',
        '"So he said, does any man want to fall out? And do you know, they did want to. You could hear it." The frost creaks. "Nobody did it, though."',
        '"It was the KING on the hill who agreed to it. Straight off, the Marshal said. Like a man who\'s bet on a certainty. You\'d want to know what he knows. The HILLMEN would tell you. They used to live next to him."',
    })
end

-- ---------------------------------------------------------------- the hillmen

story:quest{
    key = 'ember', name = 'The Last Hearth', short = 'The last hearth', series = SERIES, step = 5, level = 43, after = { 'glove' },
    description = 'The hillmen know who the Hollow King is, and there\'s one hall left with a fire in it. You\'ll need to bring something, if you come from the south. Will Finch says to bring fire: there may be an ember yet under the ash of each of the three great hearths.',
    not_yet = 'He looks straight in front of him. There\'s an inch of frost on him, and one of his hands is bare.',
    ask = {
        '"Up on the moor," says Will Finch. "Three halls. I was in the party with the torches. It had to be done, the Marshal said, and he did the first himself. I held his hat."',
        '"There was an old girl stood there with a pot. When we\'d done, she went in, with it all still coming down, and she put a bit of the fire in her pot, and walked off with it. She never looked round." He\'s quiet for a while.',
        '"She\'ll be alive. That sort is. She won\'t talk to you. But if somebody were to bring her a live EMBER from each of the three, I should think she\'d have to ask you in. There\'ll be one, down at the bottom. A hearth that old doesn\'t go out in twenty years. DIG for it. Not everyone up there\'ll like it."',
    },
    waiting = function(p)
        if p.room == kit.zone:room('half_hall') then return 'Ragna Halfhall looks at your hands. "You\'ve come up from the south with your hands empty," she says. "They mostly do."' end
        return '"Three hearths, three embers," says Will Finch. "DIG in the ash. Then find where there\'s smoke."'
    end,
    objectives = { kill('halls', 12, 'Those who won\'t have it moved', 'winter_march_monsters:hill_reaver', 'winter_march_monsters:hill_bowwoman', 'winter_march_monsters:hearth_wight', 'winter_march_monsters:soot_wolf', 'winter_march_monsters:ash_wife', 'winter_march_monsters:hall_warden') },
    bring = { item('hearth_ember', 3, 'an ember from each of the three hearths') },
    done = {
        'You hold them out. The old woman looks for so long that you think that she hasn\'t understood. Then she takes them with her bare fingers, one after another, and says a name to each, and puts them on her fire.',
        'It isn\'t a bigger fire. But it\'s three different colours. The goat comes over to look.',
        '"Well," says Ragna Halfhall, and pulls up the chair with the legs. "You\'d better sit down. That\'s the rule. Who comes cold comes in. We\'d one night when we didn\'t keep it, up here, and it\'s been four hundred years, and I\'m still sorry."',
        '"You\'ll be wanting to know about the one with the CROWN."',
    },
    pay = { exp = 1500000, gold = 300 },
}

for _, h in ipairs{
    { 'wolf_hearth', 'You dig down through the ash to the elbow. It\'s cold, and cold, and then it isn\'t. There\'s one coal at the bottom, as big as a walnut, and when you blow on it, it looks at you.' },
    { 'hart_hearth', 'You move the hand-print aside as well as you can. Under it, and under that, there\'s something red, wrapped up in its own ash like a baby in a blanket.' },
    { 'long_hearth', 'The top\'s all boot marks. You go down past those. There, right under the middle stone, where nobody could have known, it\'s still alight.' },
} do
    kit.on{ words = { 'dig', 'get', 'take', 'search' }, room = h[1], what = { 'ash', 'ashes', 'ember', 'embers', 'hearth', 'coal' }, run = function(p)
        if not book.on(p, 'ember') then return p:tell('It\'s ash. You get your hands black.') end
        if #kit.wild_here(p) > 0 then return p:tell('Not with somebody standing over you.') end
        local got = sm.saved(p).embers or {}
        if got[h[1]] and book.holds(p, 'hearth_ember') then return p:tell('You\'ve had this one\'s. You put the ash back over the rest.') end
        got[h[1]] = true
        sm.saved(p).embers = got
        kit.tell(p, { h[2], 'You wrap it in moss, and it goes on glowing through your fingers.' }, 'yellow')
        p:give(sm.id.item('hearth_ember'))
    end }
end

story:quest{
    key = 'stave', name = 'We Will Send', short = 'We will send', series = SERIES, step = 6, level = 44, after = { 'ember' },
    description = 'Four hundred years ago the hillmen left a man to watch the high pass until they sent somebody to take his place. The ice has carried his post away down the mountain. Ragna wants to see the stave that he was given.',
    ask = {
        '"He was called something," says Ragna. "We\'ve lost it. That\'s the first shame. He was nineteen or twenty. It was his turn. We put him up at the high pass, to watch the north, and we said: till spring, lad."',
        '"There was a STAVE cut, and split. He\'d the one half and the hall had the other. When his relief came up they\'d fit them together, so that he\'d know it was right to go home." She puts a chair leg on the fire. "Then there was a bad winter. Then there was a feud, about a stone. And somebody said, '
            .. 'didn\'t we leave a lad up there? And somebody said, he\'ll have come down by now."',
        '"He hadn\'t. We knew it. They could see his lamp." She doesn\'t say anything for a bit.',
        '"His POST isn\'t there now. The ice has had it. There\'s a little man with a hat who goes about down there with a stick, he\'d know. If you should find it, bring me our lad\'s half. I\'ve got the other. It\'s all I did save, besides the fire."',
    },
    waiting = '"Under the ice," says Ragna. "It goes in by the black tarn. He\'ll have had a cairn, and a chair. He\'d been told that there\'d be a chair."',
    objectives = { kill('ice', 14, 'What lives in the ice', 'winter_march_monsters:glass_pike', 'winter_march_monsters:ice_lodger', 'winter_march_monsters:hoar_spider', 'winter_march_monsters:cold_drake', 'winter_march_monsters:frozen_pontooneer', 'winter_march_monsters:old_guard') },
    bring = { item('half_stave', 1, 'half a stave') },
    done = {
        'Ragna gets up, and goes to the shelf, and takes down half a stick. She lays the two together on her knee. They\'ve both shrunk. They fit.',
        'WE WILL SEND.',
        '"He waited," says Ragna. "And he went on, after there wasn\'t any of him left to do it with. He\'s only the waiting, now. He thinks it\'s what there IS. He goes down to anybody whom nobody\'s come for, and says, well, come and sit with me."',
        '"That\'s how he could agree so quick, with your Marshal. Till they\'re RELIEVED. He\'d have liked that. He\'d have thought, poor lads, I know how that one ends." She winds a plait of her own white hair round the stick, tight, and bites it off.',
        '"So you know what\'d stop him. It isn\'t a sword. He\'s got to be shown one. ONE time that somebody came."',
        '"Go and learn how it\'s done. You\'ve an old serjeant down there who knows about SENTRIES."',
    },
    pay = { exp = 1800000, gold = 320 },
}
kit.on{ words = { 'get', 'take', 'pull' }, room = 'old_post', what = { 'stave', 'stick', 'half' }, run = function(p)
    if book.holds(p, 'half_stave') then return p:tell('You have it.') end
    if not book.on(p, 'stave') then return p:tell('You put your hand to it. You can\'t think of any right that you\'ve got to it. You take your hand away.') end
    if #kit.wild_here(p) > 0 then return p:tell('Not with that in the room.') end
    kit.tell(p, { 'You draw it out of the cairn. It comes as easily as if it had been handed to you.', 'You look at the chair, before you go. You\'d swear that the hollow in it is a bit deeper than it was.' }, 'yellow')
    p:give(sm.id.item('half_stave'))
end }

story:quest{
    key = 'sent', name = 'It Was Sent', short = 'It was sent', series = SERIES, step = 13, level = 48, after = { 'here' },
    description = 'The two halves of the stave are one again. It ought to go back to the cairn under the ice, and so ought what was on his head.',
    ask = {
        '"You\'ve been up there," says Ragna. She\'s looking at the crown. "It\'s only small."',
        'She takes the stave down off the shelf. It\'s bound round with white hair. "PUT that on his cairn," says Ragna Halfhall, "where he\'d have seen it, coming up the road. And give him back his hat. Tell him..." She thinks about it. "No. He\'ll be able to read it."',
    },
    waiting = function(p)
        if not book.holds(p, 'whole_stave') and not story:did(p, 'sent', 'put') then p:give(sm.id.item('whole_stave')); return '"You\'ll lose your head next," says Ragna, and hands you the stave.' end
        return '"On his cairn," says Ragna. "Both. The old post, under the ice."'
    end,
    on_start = function(p) p:give(sm.id.item('whole_stave')) end,
    deeds = { { id = 'put', text = 'The stave and the crown, on the cairn' } },
    done = {
        'You tell her. She puts the last leg of the chair on the fire, and looks at what\'s left: a seat, and a back.',
        '"Well, there," says Ragna. "We sent. It was four hundred years, and it was somebody from the south, with muddy feet. But I don\'t know that we ever said how SOON."',
        'The goat puts its chin on your knee. Outside, on the black moor, for the first time since you\'ve been coming here, nobody\'s singing.',
    },
    pay = { exp = 1600000, gold = 400 },
}
giver{ name = 'ragna', ends = { 'ember' }, quests = { 'stave', 'sent' },
    idle = function(p)
        if book.over(p, 'sent') then return '"Sit," says Ragna. "You don\'t have to have a reason."' end
        if book.over(p, 'stave') then return '"He\'s got to be shown one," says Ragna. "One time that somebody came. Go on. I\'ll keep the fire in."' end
        return 'She looks at the lion on your belt buckle, and then at the fire. "I\'ve nothing for a stranger with empty hands," says Ragna Halfhall.'
    end }
kit.on{ words = { 'put', 'place', 'lay', 'leave' }, room = 'old_post', what = { 'crown', 'stave', 'stick' }, run = function(p)
    if not book.on(p, 'sent') then return false end
    if story:did(p, 'sent', 'put') then return p:tell('It\'s there. It\'s where it ought to be.') end
    if not (book.holds(p, 'whole_stave') and book.holds(p, 'hollow_crown')) then
        return p:tell(book.holds(p, 'whole_stave') and 'You\'ve the stave. You haven\'t his crown.' or 'You\'ve got the crown. You haven\'t the stave.')
    end
    p:take(sm.id.item('whole_stave'), 1)
    p:take(sm.id.item('hollow_crown'), 1)
    kit.tell(p, { 'You stand the stave up in the top of the cairn, in the split where the half of it had been, and turn it so that the letters face the chair. You put the ring of ice down in front.',
        'WE WILL SEND, it says. And then there\'s somebody sitting in the chair, or there\'s a trick of the green light like somebody. He\'d be nineteen or so. He\'s got his elbows on his knees, and he\'s reading it. He reads slowly. His lips move.',
        'He gets up, and stretches, as you do when you\'ve been sitting a long time. He goes by you, quite close, down the hill.' }, 'cyan')
    kit.tell(p, 'You put your hand on the seat. It\'s cold. It\'s just a stone.')
    story:deed(p, 'sent', 'put')
end }

-- ---------------------------------------------------------------- the wall

story:quest{
    key = 'lines', name = 'The Word for the Night', short = 'The word for the night', series = SERIES, step = 7, level = 45, after = { 'stave' },
    description = 'There are four sentries on the wall whom nobody has relieved for twenty-two years: at the west end, on the bastion, in the gate, and in a hole a long way out in front. It has to be done by the book. There\'s a word for the night, and Brannock doesn\'t know it.',
    not_yet = '"You\'ve feet like a duck," says Brannock Tew. "Come back when you\'ve been somewhere."',
    ask = {
        '"Relieve a SENTRY?" says Brannock Tew. He gets up off his box. He\'s quite a different height. "Stand THERE. I\'m him. You\'re you. Now then. I say, HALT, who comes there? And you say: RELIEF. That\'s all. Not good evening."',
        '"I say, advance, relief, and give the WORD. And you give it. It\'s different every night. They\'ll have it up on the ORDER BOARD, in the guardroom. And if you give the wrong one I put this pike through you, and I\'m right to."',
        '"Then you say: DISMISS. And I go. And you STAY there, looking at whatever I was looking at, till I\'m out of sight. That\'s the bit they leave out. That\'s all that it\'s for."',
        '"There\'s four posts. West end of the wall. The bastion. The gate. And there\'s one out in front, in a hole, the furthest north of anybody. I put that lad there. I said, it\'s only till supper."',
    },
    waiting = '"Say it," says Brannock. "RELIEF. Then the WORD, and that\'s off the board in the guardroom. Then DISMISS. Four of them. And mind your heels."',
    deeds = { { id = 'west_sentry', text = 'The west sentry relieved' }, { id = 'tower_sentry', text = 'The tower sentry relieved' }, { id = 'gate_sentry', text = 'The gate sentry relieved' },
        { id = 'far_sentry', text = 'The far sentry relieved' } },
    done = {
        'Brannock Tew hears you out at attention. "All four?" he says. "And the lad in the hole?" You tell him what the lad said. It was, "Is it supper?"',
        'The old man turns round, and looks for some time at a painted footprint. It says STRAW.',
        '"Then it can be done," says Brannock. "One at a time. You\'d want four thousand of you, for the rest. Or you\'d want the man who posted them to say it. It\'s the MARSHAL who\'s got to tell them to fall out, and he won\'t, for he\'s waiting himself." He blows his nose. "Ask Will Finch about the ADJUTANT. '
            .. 'I never trusted a man who wiped his feet on the way OUT."',
    },
    pay = { exp = 2000000, gold = 360 },
}
giver{ name = 'brannock', quests = { 'lines' }, idle = '"RELIEF. The word. DISMISS," says Brannock. "You\'ve got it. I\'d have you in the front rank."' }

local STEPS = {}   -- [player] = { room, step, till }
local AT = { wall_west_end = 'west_sentry', bastion = 'tower_sentry', wall_gate = 'gate_sentry', far_hole = 'far_sentry' }
local POSTS, by_room = {}, {}
for r, s in pairs(AT) do POSTS[#POSTS + 1] = r; by_room[kit.zone:room(r)] = s end
table.sort(POSTS)
local GONE = {
    west_sentry = '"It\'s a good crag," says the west sentry. He gives it a last look, and goes off along the wall, slowly, on the outsides of his feet.',
    tower_sentry = 'She shuts her eyes. You hadn\'t known how much you wanted her to. She goes down by the stair with one hand on the wall, and doesn\'t open them.',
    gate_sentry = 'The gate sentry gives you the list. You turn it over. There\'s nobody on the back either. "I kept hoping," he says, and goes in under the arch, and his steps go on for some time.',
    far_sentry = '"Is it supper?" says the far sentry. He gets up out of the hole on his hands and knees. He puts the lantern into your hand, and it\'s out, and he says, "It wants a new wick." Then he goes off along the ditch, and the scrape, and the trench, in the way that a boy goes home.',
}
local function strike(p, line)
    STEPS[p.id] = nil
    p:tell(line, 'red')
    p:damage{ amount = math.max(1, p.maxhp // 6) }
end
local function step(word, wants)
    for _, w in ipairs(word) do
        kit.on{ words = { w }, rooms = POSTS, run = function(p, words) return wants(p, by_room[p.room], w, words) end }
    end
end
local function begin(p, who)
    if not book.on(p, 'lines') or story:did(p, 'lines', who) then
        p:tell('The sentry looks past you, at the north. ' .. (story:did(p, 'lines', who) and 'It\'s somebody else, now. You don\'t know this one.' or 'You haven\'t been taught how to go on.'))
        return
    end
    STEPS[p.id] = { room = p.room, step = 'word', till = sm.now() + 60 }
    p:say_room(('"RELIEF," says %s.'):format(p.name))
    p:tell('"Relief," you say. The pike comes down, and stops a hand\'s breadth from your chest. "ADVANCE, RELIEF," says the sentry, "AND GIVE THE WORD."', 'cyan')
end
local function word(p, given)
    local s = STEPS[p.id]
    if not s or s.room ~= p.room or s.till < sm.now() or s.step ~= 'word' then return false end
    if given ~= 'orchard' then return strike(p, 'The sentry thinks about it. It isn\'t the word. He\'s been told what to do about that.') end
    s.step, s.till = 'dismiss', sm.now() + 60
    p:tell('"Orchard," you say. The pike goes up. It takes a while, for the ice has to come off it. The sentry\'s looking at you. The sentry\'s looking at you as if you were a window with a light in it.', 'cyan')
end
local function dismiss(p, who)
    local s = STEPS[p.id]
    if not s or s.room ~= p.room or s.till < sm.now() then return false end
    if s.step ~= 'dismiss' then return strike(p, 'You haven\'t given the word. The sentry gives you the end of a pike.') end
    s.step, s.left = 'stay', 3
    p:tell('"DISMISS," you say. For a moment nothing happens.', 'cyan')
    p:tell(GONE[who], 'cyan')
    p:tell('You turn about, and look at the north. It\'s your post, till he\'s out of sight.')
end
step({ 'relief' }, begin)
step({ 'relieve' }, function(p) p:tell('There\'s a way that it\'s done. You don\'t just do it. You say it.') end)
step({ 'dismiss' }, dismiss)
step({ 'orchard' }, function(p) return word(p, 'orchard') end)
step({ 'say' }, function(p, who, _, words)
    local w = (words[1] or ''):lower():gsub('[^%w]', '')
    if w == 'relief' then return begin(p, who) end
    if w == 'dismiss' then return dismiss(p, who) end
    return word(p, w)
end)
sm.on('medium_tick', function()
    if not next(STEPS) then return end
    local here = {}
    for _, p in ipairs(sm.players()) do here[p.id] = p end
    for id, s in pairs(STEPS) do
        local p = here[id]
        if not p then STEPS[id] = nil
        elseif s.step == 'stay' then
            if p.room ~= s.room then
                STEPS[id] = nil
                p:tell('You look back. There\'s nobody at the post, and the sentry\'s seen it. The sentry turns round, and walks all the way back, and takes hold of the pike.', 'red')
            else
                s.left = s.left - 1
                if s.left <= 0 then
                    STEPS[id] = nil
                    p:tell('You stand there. It\'s a long time before you can\'t hear the footsteps. When you look round there\'s somebody else at the post, stiff as a board, and they nod to you, and you can go.')
                    story:deed(p, 'lines', by_room[p.room])
                end
            end
        elseif s.till < sm.now() then STEPS[id] = nil end
    end
end)

-- ---------------------------------------------------------------- the hall

story:quest{
    key = 'daybook', name = 'No Post Today', short = 'No post today', series = SERIES, step = 8, level = 46, after = { 'lines' },
    description = 'The Marshal\'s waiting for an answer to a letter. His adjutant, Sefton Grey, has told him every morning for twenty-two years that there was no post today. Will Finch wonders what else he might have mentioned.',
    ask = {
        '"Mr Grey," says Will Finch. The frost has begun to come off him about the mouth. "Very civil gentleman. He used to come along the lines with his little book. He\'d say, is there anything that you need? And he\'d write it down. And it wouldn\'t come."',
        '"Men ride out, you know. Of a night. Black horses. They go south over the goat tracks with the pay chest on a mule, and I\'ve stood here, and I\'ve thought, well, that\'s not our pay. We\'d have said something, you\'d think. But we\'re in the ranks."',
        '"He\'ll have it in his book. He\'d never be able not to. He sits outside the Marshal\'s own door. I\'d see what\'s in it before I told the Marshal anything at all."',
    },
    waiting = '"His day-book," says Will Finch. "He\'ll not lend it. He\'s got it under his arm."',
    objectives = { kill('grey', 1, 'Adjutant Sefton Grey', 'adjutant'), kill('own', 14, 'The Marshal\'s Own', 'winter_march_monsters:marshals_own', 'winter_march_monsters:horse_lancer', 'winter_march_monsters:staff_clerk', 'winter_march_monsters:black_charger', 'winter_march_monsters:colour_serjeant') },
    bring = { item('day_book', 1, 'the Adjutant\'s day-book') },
    done = {
        'You hold it up in front of him and turn the pages. He reads the end that says No Post Today. Then you turn it over, and he reads the other.',
        '"Orcs," says Will Finch. "He\'s been buying ORCS. To get us bread. There\'s a town been burned for that, and he\'s put, by the spring." After a bit he says, "And the poor devil thought that he was looking after us."',
        '"And the Marshal doesn\'t know." The frost goes, in a line, from his eye to his chin. "He asks if there\'s post, and there isn\'t. And that\'s all that he\'s been TOLD. He thinks he had his answer. He thinks that the answer was no."',
        '"My girl was always one for writing letters," says Will Finch. "You might say that to her."',
    },
    pay = { exp = 2500000, gold = 400 },
}
giver{ name = 'finch', quests = { 'ember', 'daybook' },
    idle = function(p)
        if book.over(p, 'here') then return '"Marshal\'s been along," says Will Finch. "He stopped at every man." He\'s still at attention. He\'s doing it because he\'d like to.' end
        if not book.over(p, 'glove') then return 'He looks straight in front of him. There\'s an inch of frost on him, and one of his hands is bare.' end
        return '"Don\'t stand about," says Will Finch, out of the side of his mouth. "Look where it got us."'
    end }

-- ---------------------------------------------------------------- the answer

local SIGN = {
    ysolde = { 'She can\'t take her hands from the snow. You hold the sheet against it, by her face. A line of frost grows on the paper, thin and slanting, like a schoolmistress\'s.',
        '"I shut you out, and I never looked. I hadn\'t a letter of my own. You had that right. Y. Merrin."' },
    ragna = { 'Ragna Halfhall holds the pen as if it were a knife. "I\'ll not say that I forgive him," she says, and writes it down as she says it.',
        '"You burned my house and you took your hat off to do it. He never came south of your wall. I\'ve a goat that\'s alive. Ragna, of the hall."' },
    brannock = { '"I\'m no hand at this," says Brannock Tew. He writes it at attention.', '"Sir. They stood straight. I have been to look. B. Tew, drill-serjeant, retired."' },
    philippa = { 'She writes for some time, very small, and blots it. "I\'ve only put the number," says Philippa. You look. She\'s put the number, and then she\'s put what each of them did before.',
        '"Four thousand and six. All present. I have read them aloud. P. Rede, clerk, pay office (dismissed)."' },
    kit = { 'Kit Ludd chews the pen. "What do you put?" he says. "I never met him." Then he writes it straight off.', '"I\'m twenty-one. I was born that winter. There was a pass between me and it. Thank you. Christopher Ludd."' },
    marget = { 'Marget Sloe\'s hand leaves a thumb of soup on the corner. "He\'ll not mind that," she says.', '"My Abel says there wasn\'t enough to go round. It went round. We had twenty-two dinners at midwinter, the south side of you, and I have laid a place at every one. M. Sloe."' },
}
local SIGNERS = { 'ysolde', 'ragna', 'brannock', 'philippa', 'kit', 'marget' }

local ANSWER_DEEDS = {}
for i, who in ipairs(SIGNERS) do
    local names = { ysolde = 'Ysolde Merrin', ragna = 'Ragna Halfhall', brannock = 'Brannock Tew', philippa = 'Philippa Rede', kit = 'Kit Ludd', marget = 'Marget Sloe' }
    ANSWER_DEEDS[i] = { id = who, text = names[who] .. '\'s name' }
end
ANSWER_DEEDS[#ANSWER_DEEDS + 1] = { id = 'mine', text = 'Your own' }

story:quest{
    key = 'answer', name = 'An Answer', short = 'An answer', series = SERIES, step = 9, level = 46, after = { 'daybook' },
    description = 'The Marshal never asked for a king. He asked for an answer, and it can come from whoever has one. Orla has written the top line. Ysolde, Ragna, Brannock, Philippa, Kit and Marget should each put their name to it, and whoever carries it should SIGN it last. If the king in Highcrown has '
        .. 'written, that would do as well.',
    ask = {
        'You tell her all of it. Orla Finch doesn\'t interrupt. She\'s looking at the board over the door.',
        '"Nineteen LETTERS," she says. "He only wants somebody to write back. That\'s ALL? I\'ve been writing to people who weren\'t there since I was six." She goes in, and comes out with a sheet of good paper, and she\'s got ink on her chin.',
        '"If you\'ve something from the KING, that\'s him answered, and by the right man. But I\'d not wait on it. The king\'s not the one he was holding it for. He was holding it for whoever was behind him, and that\'s us." She writes, and reads it out as she goes. "Sir. Yours of the nineteenth to hand."',
        'She puts her name to it, all of it, Sergeant Orla Finch, and the date. "Take it round," says Orla. "Everybody who had those twenty-two years. Ysolde. Marget and Kit. Philippa and old Brannock. Take it to the hillwoman: he ought to have hers, if she\'ll give it. ASK them to SIGN. And then you SIGN it, last, for you\'re who\'s carrying it."',
    },
    waiting = function(p)
        if not book.holds(p, 'relief_sheet') and not book.holds(p, 'relief_answer') then
            p:give(sm.id.item(story:did(p, 'answer', 'mine') and 'relief_answer' or 'relief_sheet'))
            return '"Philippa made a fair copy," says Orla. "Philippa makes a fair copy of EVERYTHING."'
        end
        return '"Ysolde, Ragna, Brannock, Philippa, Kit and Marget," says Orla. "ASK each of them to SIGN. And then you."'
    end,
    deeds = ANSWER_DEEDS,
    on_start = function(p) p:give(sm.id.item('relief_sheet')) end,
    done = function(p)
        local out = {}
        if kit.tagged(p, 'kings_answer') then
            out[1] = 'Orla looks at the seal for a long time. She\'s got the same lion on her own buttons. "He wrote," she says. "He actually wrote. What, NOW?" She gives it you back by the edges.'
            if book.holds(p, 'relief_answer') then out[2] = '"Take him ours as well," says Orla. "He\'s waited long enough. He may as well have a POST."' end
        else
            out[1] = 'Orla reads down it. She stops at Ragna\'s, and again at Kit\'s. At the foot of it she says, "You spell it like that?"'
        end
        out[#out + 1] = '"Nobody\'s to hand it to a clerk," says Orla. "Into his own hand. ASK me when you\'re ready for the MARSHAL."'
        return out
    end,
    pay = { exp = 1500000, gold = 300 },
}
book.either.answer = function(p) return kit.tagged(p, 'kings_answer') ~= nil end

for _, who in ipairs(SIGNERS) do
    M['sign_' .. who] = function(p)
        if not book.on(p, 'answer') or not (book.holds(p, 'relief_sheet') or story:did(p, 'answer', 'mine')) then
            return p:tell(book.over(p, 'answer') and 'It\'s been signed. It\'s been delivered.' or 'You\'ve nothing to be signed.')
        end
        if story:did(p, 'answer', who) then return p:tell('The name\'s there already. It\'s still a little wet.') end
        kit.tell(p, SIGN[who])
        dbg.log('winter_march', 'story', 'info', '%s signs the sheet for %s', who, p.name)
        story:deed(p, 'answer', who)
    end
end

sm.command{ word = 'sign', min = 4, run = function(p)
    if not book.on(p, 'answer') or not book.holds(p, 'relief_sheet') then return false end
    for _, who in ipairs(SIGNERS) do
        if not story:did(p, 'answer', who) then return p:tell('There are still names to come. Yours goes last. You\'re who\'s carrying it.') end
    end
    p:take(sm.id.item('relief_sheet'), 1)
    p:give(sm.id.item('relief_answer'))
    kit.tell(p, { 'You\'ve got the pen in your hand, and you can\'t think what you\'ve had out of those twenty-two years. Then you can. You had a road to walk up. You had an inn to start from.', 'You write it at the bottom, and you sign it: ' .. p.name .. '.' }, 'yellow')
    story:deed(p, 'answer', 'mine')
end }

story:quest{
    key = 'ash', name = 'In His Own Hand', short = 'In his own hand', series = SERIES, step = 10, level = 47, after = { 'answer' },
    description = 'Marshal Corvane Ash is in the room behind his adjutant\'s, at a table, under a north window. He asks whether there\'s any post. There is.',
    ask = {
        '"Go on, then," says Orla. She does up your top button, and seems to be surprised that she\'s done it. "He\'s in the hall under the banner. There\'s a room past the outer office. When he asks you if there\'s any POST," says Orla Finch, "say yes."',
    },
    waiting = function(p)
        if p.room == kit.zone:room('marshals_room') then
            return { '"No?" says the Marshal. "No. Well, thank you for coming up." He straightens the clean sheet of paper. It was straight.' }
        end
        if not book.holds(p, 'relief_answer') and not kit.tagged(p, 'kings_answer') then
            p:give(sm.id.item('relief_answer'))
            return '"You\'ve LOST it?" says Orla. She goes in, and comes out with another. "Philippa," she says, "made two."'
        end
        return '"Into his own hand," says Orla.'
    end,
    done = function(p)
        local king, ours = kit.tagged(p, 'kings_answer') ~= nil, book.holds(p, 'relief_answer')
        local out = { 'You say yes.', 'He doesn\'t seem to have an expression for it. He puts out his hand, and it stops half way, and you have to go the rest.' }
        if king then
            out[#out + 1] = 'He knows the writing. He turns it to the window. It\'s quite short. He reads it, and goes back to the top. "Crooked," says the Marshal. "He says that they\'re still crooked." He\'s holding the paper very carefully, as though it had just been born.'
        end
        if ours then
            out[#out + 1] = (king and 'Then you give him the other. ' or '') .. 'He reads the first line, and it\'s from a sergeant whom he\'s never heard of. "Yours of the nineteenth to hand," reads the Marshal. He sits down. He goes down it, name by name. He gets to the hillwoman\'s, and stops, and shuts his eyes, and '
                .. 'opens them, and reads it again.'
            if not king then out[#out + 1] = '"I\'d thought that I was writing to Aldric," says the Marshal. "I was writing to the wrong man. I was so afraid that the answer was no. And it was only that nobody had..." He doesn\'t finish. He puts his thumb on the place where the soup is.' end
        end
        local function line(mark, text) if realm.has(p, mark) then out[#out + 1] = text end end
        line('high_fells:bridge', '"The bridge is up?" he says. "I had thirty boats sent, in case. I\'ve been anxious about those boatmen."')
        line('red_valley:vail', '"And there\'s fruit in the valley? They\'d send us oranges, the first year. The men kept the peel."')
        line('sallow_mere:sluice', '"And somebody\'s let the water out, at Sallow. I grew up by a mere," says the Marshal. "You could hear the bell."')
        line('west_wood:alder', '"And the wood\'s open. I\'d a hedger from there, in the third. He\'ll want to know."')
        out[#out + 1] = 'You tell him about Sefton Grey. You tell him about the horses. He listens to all of it with his head down. "That\'s mine," he says, at the end. "He was looking after me. I shall have to go and look at that town."'
        out[#out + 1] = 'He gets up, and takes a long plain sword out of the chest under the cot. "It belonged on that hook, and I couldn\'t look at it. I had it from the King. I gave my parole to the other one, so it\'s not been mine to wear. Take it. ' ..
            (realm.installed('royal_city') and 'If you see Aldric, give it him, and he can give it back to me himself, if he likes."' or 'I\'d like it to go somewhere that somebody\'s glad."')
        out[#out + 1] = 'He opens the door to the outer office, and looks at the paper on the desk, and he takes the pen, and crosses out one word. POST TODAY.'
        out[#out + 1] = '"They can\'t just fall out," says Marshal Ash. "I gave terms. The other party has got to be told that they\'ve been met. ASK me for the ANSWER to that, when you\'ve got your breath."'
        return out
    end,
    pay = { exp = 5000000, gold = 800, items = { sm.id.item('marshals_sword') } },
    on_finish = function(p)
        local letter = kit.tagged(p, 'kings_answer')
        if letter then p:take(letter, 1) end
        if book.holds(p, 'relief_answer') then p:take(sm.id.item('relief_answer'), 1) end
        dbg.log('winter_march', 'story', 'info', 'the Marshal has been answered by %s', p.name)
    end,
}
book.either.ash = function(p) return kit.tagged(p, 'kings_answer') ~= nil or book.holds(p, 'relief_answer') end
-- without either it isn't ready, whatever the tracker says
do
    local story_ready = story.ready
    function story:ready(p, key)
        if key == 'ash' then return self:state(p, key) == 'active' and book.either.ash(p) end
        return story_ready(self, p, key)
    end
end

function M.ash_sword(p)
    if not book.over(p, 'ash') then return p:tell('"I made terms," says the Marshal. "One doesn\'t wear one, after that."') end
    if kit.tagged(p, 'marshals_sword') then return p:tell('"You\'ve got it on you," says the Marshal. "It\'s a comfort to see it out of the box."') end
    if realm.has(p, 'royal_city:answered') then return p:tell('"He\'s got it? He\'s got it on the WALL?" says the Marshal. "He would. He\'ll have hung it crooked."') end
    p:give(sm.id.item('marshals_sword'))
    kit.tell(p, { '"It came back," says the Marshal. "It does. A goat brought it, once." He gives it to you a second time, hilt first.' })
end

function M.ash_horse(p)
    if book.over(p, 'daybook') then
        kit.tell(p, { 'You tell him where they\'ve been, under that banner, and with whom. He doesn\'t raise his voice. "With my horse on it," he says. "A town."', '"I never asked how the plum got on to the tray. I knew it was wax. I did wonder about that. I ought to have wondered about everything."' })
    else
        p:tell('"They ride out for exercise," says the Marshal. "Grey sees to it. He\'s very good with the horses." He looks up at the banner again. "They do come back so TIRED."')
    end
end

-- ---------------------------------------------------------------- the end

story:quest{
    key = 'here', name = 'Here', short = 'Here', series = SERIES, step = 11, level = 48, after = { 'ash' },
    description = 'The Marshal\'s army was to stand till it was relieved. It has been. Somebody has to go north, to a hill with a chair on it, and tell the other party. He won\'t believe it. It\'s as well not to go alone. Then somebody ought to walk back over the field, and tell Orla.',
    ask = {
        'The Marshal has his back to you. He\'s looking out of the window. "He\'s up there," he says. "It\'s not far. There isn\'t anything in the way. He never put anything in anybody\'s way."',
        '"You\'ll have to tell him that my men have been relieved. He won\'t credit it. It has never happened. He\'ll take it for a kindness, and he\'ll be kind back, and you\'ll find that you\'re sitting down. He\'ll call you by your name. DON\'T let him have it to himself. Whoever\'s with you, if they\'ve any sense, will ANSWER for you, and you\'ll do the '
            .. 'same by them. That\'s all that I know. I didn\'t take anybody with me."',
        '"I\'ll be down there with them. I\'ve four thousand men to speak to," says Marshal Ash, and takes down his hat. "When you\'ve done it, we\'ll know. Then you go and tell that sergeant of yours. She ought to have it from somebody."',
    },
    waiting = function(p)
        if p.room == kit.zone:room('north_porch') then return '"Not yet," says Orla. She\'s got her boots on. "I\'d know. They\'d move."' end
        return '"The hill with a chair on it," says the Marshal. "Take somebody."'
    end,
    objectives = { kill('people', 16, 'The Hollow King\'s people', 'winter_march_monsters:hollow_coat', 'winter_march_monsters:frost_bailiff', 'winter_march_monsters:white_stag', 'winter_march_monsters:snow_bride', 'winter_march_monsters:laid_guest', 'winter_march_monsters:hollow_knight', 'winter_march_monsters:crownsman', 'winter_march_monsters:rime_herald', 'winter_march_monsters:cold_lady', 'winter_march_monsters:empty_champion'),
        kill('king', 1, 'The Hollow King', 'hollow_king') },
    bring = { item('hollow_crown', 1, 'his crown', false) },
    done = {
        'You don\'t have to tell her. She\'s at the gate, holding on to it. "They moved," says Orla Finch. "I heard them. All of them said it. HERE. All the way down. It was like doors. I was standing right in front of him, and he said it, and he LOOKED at me."',
        'She takes your arm. You go out with her, over the swept path and past the rope, and up the Marshal\'s road. The frost\'s coming off them. It\'s running down their coats, and there\'s a noise all over the field that you\'ve never heard there, and it\'s water. Down the front of the lines there\'s a tall man in black walking, with his '
            .. 'hat in his hand. He\'s stopping at each man.',
        'By the colours there\'s a serjeant with two gloves on. Orla stands in front of him. She\'s as tall as he is. She pulls her scarf down, and she opens her mouth, and shows him.',
        'Will Finch bends down, and has a good look. He\'s got plenty of time. "It\'s grown back," he says.',
        '"It was twenty-two years, Da."',
        'He thinks about that. "You\'d said that you\'d wait," says Will Finch. "Well. I\'m late."',
        'Somewhere along the line a dry old voice that you know gets up on its toes. "MARSHAL\'S OWN," it says. "MARSHAL\'S OWN... DIS... MISS."',
        'It\'s only then that you see how many of them there are. When a field that size turns to the left, and lets out its breath, and starts to walk home, it doesn\'t make very much noise. It sounds like snow coming off a roof.',
        'In the morning there are some who are still standing there. There always will be, for whoever comes next. But you know which way they\'re facing, and what they\'re waiting for, and that it comes.',
    },
    pay = { exp = 13000000, gold = 2000 }, mark = 'answer',
    on_finish = function(p) dbg.log('winter_march', 'story', 'info', '%s has finished the story', p.name) end,
}
giver{ name = 'ash', ends = { 'ash' }, starts = { 'here' },
    idle = function(p)
        if book.over(p, 'here') then return '"No post today," says the Marshal, and he smiles. "It\'s quite all right. I\'m going to write one."' end
        return '"No?" says the Marshal. "No. There generally isn\'t. Do sit down, you look cold. I\'ve asked Grey for a fire, and he says at six."'
    end }

story:quest{
    key = 'thaw', name = 'You Can Stop Now', short = 'You can stop now', series = SERIES, step = 12, level = 48, after = { 'here' },
    description = 'Ysolde Merrin has held the pass shut for twenty-two years against somebody who isn\'t there any more. She\'ll let it go. But there\'s something that she\'d like to do first, once, and she needs a hand to do it: KNOCK, from where they used to, at the very front of the digging.',
    not_yet = '"I can\'t STOP," says Ysolde. "He\'d be through by morning. He leans, you see."',
    ask = {
        'You tell her that he\'s gone. You tell her that she can stop.',
        'For a moment you think that she hasn\'t heard. Then she says, "He isn\'t leaning. He hasn\'t been for hours. I thought that it was only my arms."',
        '"I\'d like to do it properly," says Ysolde Merrin. "I\'ve gone over it a great many times. There\'d be a knock. And I\'d say, who\'s there? I\'d ask, you see. Would you go down? To the front, where he dug. And KNOCK."',
    },
    waiting = '"Down at the front of the wagons," says Ysolde. "Where the digging stops. I\'ll be listening."',
    deeds = { { id = 'knock', text = 'A knock at the end of the digging' } },
    done = {
        '"That was you," says Ysolde. "Ninety-one. I\'d know it anywhere."',
        'Very slowly, one finger after another, she takes her left hand off the snow. Nothing falls. She turns it over and looks at the palm of it. Then she turns round. She has grey eyes. She\'s quite an ordinary old woman, and she\'s been standing up for a long time.',
        '"It\'ll take me till the spring to let it down," says Ysolde. "I\'d not like to drown anybody. But they can use the road." She holds on to your sleeve while she sits. "Would you tell Aldous that he never brought back my umbrella? No. He\'ll only fret."',
    },
    pay = { exp = 1000000, gold = 200 }, mark = 'thaw',
}
sm.command{ word = 'knock', min = 5, run = function(p)
    if p.map ~= kit.zone.map or p.room ~= kit.zone:room('lead_wagon') then return false end
    if not book.on(p, 'thaw') then return p:tell('You knock on the snow, where it\'s all dents. Over your head somebody stops breathing. It isn\'t kind. You don\'t do it again.') end
    if story:did(p, 'thaw', 'knock') then return p:tell('She knows that you\'re here.') end
    kit.tell(p, { 'You put your knuckles to the snow, in one of the dents, and knock. You wait. You knock again.',
        '"Who\'s there?" says the snow.',
        'You find that you\'re not going to say your own name. You look back down the road, at the lamp on the last wagon, and all the tailboards. You say, "It\'s Hugh Dray, ma\'am, and forty wagons, with the bread."',
        'The snow in front of you goes blue, and then white, and then it\'s daylight. It\'s a road. It goes up between two walls, quite clear, with the stars over it, and the pass at the top, and there are fires up there.',
        '"Come in," she says. "Come in. I\'m so sorry. Come in."',
        'They go by you, one after another. You don\'t see anything. You do hear the wheels.' }, 'cyan')
    story:deed(p, 'thaw', 'knock')
end }

giver{ name = 'orla', quests = { 'train' }, starts = { 'hands', 'glove', 'answer', 'ash' }, ends = { 'glove', 'answer', 'here' },
    idle = function(p)
        if book.over(p, 'here') then return '"He wants to know EVERYTHING," says Orla. "We\'ve got as far as when I was nine." She has a man\'s grey glove on, and he\'s got the other.' end
        if book.over(p, 'glove') then return '"I go out there, of an evening," says Orla. "I tell him what I had for my dinner. ' .. 'I know that he can hear. He\'s got a face on like when he\'s trying not to laugh."' end
        if book.over(p, 'hands') then return '"I keep going by the CHAPEL," says Orla. "There\'s Philippa in there, reading them out. I listen for the F\'s. She\'s short of some leaves. You might help her."' end
        return '"I\'m all right," says Orla Finch. She isn\'t asked very often, you\'d say.'
    end }

for _, o in ipairs(givers) do M[o.name] = story:giver(o) end

return M
