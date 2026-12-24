-- The people of the wood (design/story.md). Each knows a piece of what happened, and most of them have it a little wrong. What
-- they say about their quests is story/*.lua, by the clause each answer names.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local person, blow = make.person, make.blow

local M = {}

-- ---------------------------------------------------------------- Tarrant's Hearths

M.HOB = person{
    id = 'hob_tarrant', name = 'Hob Tarrant', maxhp = 300, ac = 40,
    desc = [[A wide old man, black to the eyes, with a rake over his shoulder. He's watching the smoke. He goes on watching it while
        he talks to you, and once he stops talking altogether to do it better.]],
    attacks = { blow('rake', 'rakes', 'swings a rake at', 80, 10, 28) },
    death = 'Hob Tarrant looks round for somebody to mind the smoke, and falls.',
    greeting = '"You asked it, then. Good," says Hob Tarrant. "Most don\'t. They come at it with axes, and then they go home. If you want '
        .. 'WORK there\'s work. If you want to know about the WOOD, so do I."',
    answers = {
        { 'WORK', 'Hob looks at the smoke for a while.', clause = 'west_wood_hob' },
        { 'STACKS', 'Hob looks at the smoke for a while.', clause = 'west_wood_hob' },
        { 'ROOKER', 'Hob spits, away from the hearth.', clause = 'west_wood_hob' },
        { 'BROTHERS', 'Hob counts something on his fingers, and it comes out short.', clause = 'west_wood_hob' },
        { 'ALDER', 'Hob puts the rake down. It\'s the first time you\'ve seen him do it.', clause = 'west_wood_hob' },
        { 'WOOD', '"Twenty-two winters back it was twelve mile through, with a ROAD down the middle and an inn. Then one night it '
            .. 'shut. It\'s come forty yards this year. It came forty last. You see this clearing? It was twice this."' },
        { 'ROAD', '"The king had it shut. For the deer, if you ask me. He was always a one for the deer. He got an old DRUID to do '
            .. 'it, and I don\'t suppose that he told her when to stop."' },
        { 'DRUID', '"Mother ALDER, they called her. She came by with a stick and a bag, and she had a cup of tea with my dad. A nice '
            .. 'woman. She said she was sorry for the trouble. We thought she meant the tea."' },
        { 'CAMP', '"Dilly buys and sells, in the hut. PYM has the tent, if you\'re hurt. JEM makes tools, and don\'t ask him what for. '
            .. 'There\'s a bed in the long turf. Nothing comes in here while the hearths are lit."' },
        { 'HEARTHS', '"Fire under turf, and you keep it just hungry. It doesn\'t like them. So we\'ve always one lit. I wouldn\'t like to '
            .. 'say what comes in if they all go out."' },
    },
}

M.DILLY = person{
    id = 'dilly_crouch', name = 'Dilly Crouch', gender = 'she',
    desc = [[A small brisk woman with charcoal behind both ears. She does the tally on the wall, because paper burns, and she's run out
        of one wall.]],
    death = 'Dilly Crouch falls, and takes a shelf of mugs with her.',
    greeting = '"I\'ll buy it if it\'s dead, and I\'ll sell it if it isn\'t nailed down," says Dilly. "SELL, BUY, LIST. HIDES are dear. '
        .. 'BUTTONS aren\'t, but bring them, they\'re ours."',
    answers = {
        { 'HIDES', '"Boar or wolf. The boar goes for boots, and the wolf goes to Fourways, and comes back as a hat."' },
        { 'BUTTONS', '"Those SPRITES. They\'ve had every button in the camp. We\'re all on string."' },
        { 'SPRITES', '"They won\'t hurt you if you\'ve nothing shiny. You\'ve a sword? Well, then."' },
        { 'OUTSIDE', '"Hob goes out to the crossroads with a sled, once a month. He asks, and it lets him. It\'s never been told not to '
            .. 'let us OUT."' },
    },
}

M.PYM = person{
    id = 'mother_pym', name = 'Mother Pym', gender = 'she',
    desc = [[A very thin old woman with very warm hands. There are bundles hung all round the tent pole, and she takes a pinch of one
        without looking which.]],
    death = 'Mother Pym feels her own wrist, and nods, and lies down.',
    greeting = '"Burns, bites or falls?" says Mother Pym. "BUY HEALING, and hold still. Spiders\' work I can\'t do in here: you want a '
        .. 'bottle with you for that. And I could use some EARS."',
    answers = {
        { 'EARS', 'Mother Pym looks at yours, to be clear.', clause = 'west_wood_pym' },
        { 'BOTTLE', '"Dilly has them. Drink it when it starts to burn. Not after."' },
        { 'CAPS', '"The honey-coloured ones? They come up where something\'s dying. A big tree, mostly. There\'s been more of them every '
            .. 'year, and I\'ve not found the TREE."' },
        { 'TREE', '"I don\'t know. But when you press your hand on the ground, first thing, it\'s got a pulse. It\'s been slow since '
            .. 'the spring."' },
    },
}

M.JEM = person{
    id = 'jem_adze', name = 'Jem Adze',
    desc = [[A young man with a missing finger and a great pile of handles. He's fitting a head to one, and he's talking to it.]],
    attacks = { blow('adze', 'hacks', 'swings an adze at', 80, 9, 24) },
    death = 'Jem Adze says he\'ll be along in a minute, and isn\'t.',
    greeting = '"They\'re TOOLS," says Jem Adze. "I make tools. I can\'t help it if you\'re going to be rude to somebody with one."',
    answers = {
        { 'TOOLS', '"The wood doesn\'t mind them in here. It\'s only at the edge. You go up to it with that in your hand and it\'s all '
            .. 'thorns. Would you like it?"' },
        { 'FINGER', '"I was in a hurry," says Jem.' },
    },
}

M.NELL = person{
    id = 'big_nell', name = 'Big Nell', gender = 'she', maxhp = 260,
    desc = [[She's stirring a pot you could bath in. She tastes it, thinks, and puts in a handful of something that was growing next to
        the fire.]],
    attacks = { blow('ladle', 'ladles', 'swings a ladle at', 80, 8, 24) },
    death = 'Big Nell says that somebody will have to watch that, and falls.',
    greeting = '"It\'s stew," says Big Nell. "Ask me what\'s in it if you like. It\'d be BACON, if anybody round here had any nerve."',
    answers = {
        { 'BACON', 'Big Nell stops stirring.', clause = 'west_wood_nell' },
        { 'SOW', 'Big Nell stops stirring.', clause = 'west_wood_nell' },
        { 'STEW', '"Rabbit. It was a big rabbit."' },
    },
}

M.BURNER = person{
    id = 'burner', name = 'charcoal burner',
    desc = [[Black, hoarse and half asleep. They sleep in turns and an hour at a time, so as not to lose the stacks, and it shows.]],
    attacks = { blow('shovel', 'swings a shovel into', 'swings a shovel at', 78, 8, 22) },
    death = 'The charcoal burner falls. Somebody shouts to mind the vent.',
    names = { before = { 'sleepy', 'coughing', 'grizzled' }, keep = true },
    greeting = '"Is it my turn?" says the charcoal burner.',
}

M.DICKON = person{
    id = 'dickon_marl', name = 'Dickon Marl',
    desc = [[A burner, by the hands. He's tied to a tent pole with his own bootlaces, and he's been given a turnip.]],
    attacks = { blow('turnip', 'hits', 'throws a turnip at', 60, 2, 8, 1) },
    maxhp = 120, death = 'Dickon Marl drops his turnip.',
    greeting = '"They\'re not so bad," whispers Dickon Marl. "They fed me. Are you from Hob? Tell him I\'m all RIGHT. Tell him about AMOS. '
        .. 'I don\'t want to."',
    answers = {
        { 'RIGHT', '"I could have had these knots off days ago. But where\'d I go? The rides have all moved. Mine used to come out '
            .. 'by the sled way, and now it doesn\'t come out."', clause = 'west_wood_dickon' },
        { 'AMOS', '"He had his axe in his hand. I said put it down. He\'s under the big OAK, up the Gallows Ride. ROOKER never touched '
            .. 'him. It was the oak."', clause = 'west_wood_dickon' },
        { 'OAK', '"Don\'t stand under it. I\'m not joking."' },
        { 'WILL', '"Wilkin went after the SMOKE. He saw a chimney going, over west. There\'s no chimneys over west. There\'s nobody '
            .. 'there."' },
        { 'SMOKE', '"Straight up, out of the trees, like somebody cooking breakfast. He\'d gone before I could say."' },
        { 'ROOKER', '"He\'s got a MAP. He looks at it all night, and then he crosses something out."' },
        { 'MAP', '"Off the old verderer\'s wall, he says. Maud\'s not dead, you know. He just thinks she ought to be."' },
    },
}

-- ---------------------------------------------------------------- the wolf country

M.MAUD = person{
    id = 'maud_verrill', name = 'Maud Verrill', gender = 'she', level = 18, exp = 1200, maxhp = 420, ac = 52, dr = 5,
    desc = [[A spare, grey, upright woman in what was once a green uniform. She's the King's Verderer. She has a bow, a kettle, and a
        ledger with every wolf in it by name.]],
    attacks = { blow('arrow', 'puts an arrow into', 'looses an arrow at', 98, 16, 38) },
    death = 'Maud Verrill closes the ledger before she falls.',
    greeting = '"Verrill. King\'s Verderer," says the old woman. "It\'s my wood. I\'ve not been told otherwise. You\'ll have seen that the '
        .. 'PALE is down, and you\'ll have met the WOLVES. Sit, if you like. The kettle\'s on."',
    answers = {
        { 'PALE', 'Maud turns back a page of the ledger.', clause = 'west_wood_maud' },
        { 'MAP', 'Maud looks at the pale patch on the wall.', clause = 'west_wood_maud_map' },
        { 'WOLVES', 'Maud turns over a page of the ledger, and it takes her a while.', clause = 'west_wood_maud' },
        { 'TOKENS', 'Maud gets up, and takes down another book. It\'s thinner.', clause = 'west_wood_maud' },
        { 'ORDER', '"I had one. \'The verderers to be clear of the wood by dusk.\' By dusk! It came at noon the next day. The boy who '
            .. 'brought it had to be cut out of a hedge." She pours the tea. "PLAGUE, I took it for. You shut a road for plague."' },
        { 'PLAGUE', '"They were burying nobody. I did look. But why else would he do it? He\'s not a cruel man. He used to come here for '
            .. 'the nightingales."' },
        { 'KING', '"Aldric. He was a thin boy who couldn\'t shoot, and he asked me whether the deer minded. I\'ve wondered since what he '
            .. 'was told."' },
        { 'HOLLINBY', '"Eighty hearths, a church, a mill, and not one of them could keep a dog off my deer. West along the King\'s Ride. '
            .. 'I\'ve been to the gate. I\'ve not been in." She looks at the kettle. "I knew them all, you see."' },
        { 'MOON', '"When it\'s full and they all sing the same note, stop indoors. That\'s not my wolves. That\'s something they\'re '
            .. 'afraid of."' },
        { 'ALDER', '"I\'d have had her for the hazel she cut, only she always asked it first. What are you supposed to put in the ledger '
            .. 'for that?"' },
    },
}

-- ---------------------------------------------------------------- the hollows

M.TIB = person{
    id = 'tib_reel', name = 'Tib Reel', gender = 'she', maxhp = 200,
    desc = [[A tiny woman at a very large loom. She's stone deaf. She's watching your mouth. Her hands haven't stopped, and one of them is
        holding a thread that goes out through the wall.]],
    attacks = { blow('shuttle', 'throws a shuttle at', 'throws a shuttle at', 80, 8, 22) },
    death = 'Tib Reel ties off the thread before she lets go of it.',
    greeting = '"You\'ll have to face me," says Tib Reel, too loudly. "I can\'t hear it. They say it hums. It\'s in the THREAD, I can feel it, '
        .. 'but I\'ve never had to listen to it, and that\'s why I\'m here and nobody else is."',
    answers = {
        { 'THREAD', 'Tib puts your hand on the thread that goes out through the wall. It\'s trembling.', clause = 'west_wood_tib' },
        { 'THRUM', 'Tib puts your hand on the thread that goes out through the wall. It\'s trembling.', clause = 'west_wood_tib' },
        { 'SPIDERS', '"They leave me be. I\'m in the trade." She holds up a hem. "Hers is better. I\'ve been trying to see how she '
            .. 'does the corners."' },
        { 'HOLLINBY', '"I took them cloth on Tuesdays. Then I couldn\'t find it. It\'s only over the lane there! You go up the hollow way '
            .. 'and you come to where it was, and there\'s a hedge, and it\'s got windows."' },
        { 'NIGHT', '"The night it shut? I slept through it. I would, wouldn\'t I?"' },
    },
}

-- ---------------------------------------------------------------- Hollinby

M.JENNET = person{
    id = 'jennet_pask', name = 'Jennet Pask', gender = 'she', maxhp = 220,
    desc = [[A woman of fifty with flour in her hair. There's been nothing to grind since she was twenty-eight, but the wheel has to
        turn, so she grinds acorns, and then she has flour in her hair.]],
    attacks = { blow('scoop', 'hits', 'swings a scoop at', 80, 8, 22) },
    death = 'Jennet Pask puts out a hand to the wheel, and it stops.',
    greeting = '"Oh!" says the woman. She\'s dropped the scoop. "Oh, you\'re not one of the NEIGHBOURS. You can sit down. Do people still sit '
        .. 'down? I\'m Jennet. That\'s the WHEEL you can hear. I don\'t let it stop."',
    answers = {
        { 'NEIGHBOURS', 'Jennet looks out of the hatch, along the lane, and shuts it.', clause = 'west_wood_jennet' },
        { 'REEVE', 'Jennet looks out of the hatch, along the lane, and shuts it.', clause = 'west_wood_jennet' },
        { 'BEES', 'Jennet puts her hand over her mouth.', clause = 'west_wood_jennet_bees' },
        { 'LETTER', 'Jennet wipes her hands down her apron, twice.', clause = 'west_wood_jennet_letter' },
        { 'WHEEL', '"It was running that night. There\'d been rain. I couldn\'t sleep, so I\'d come down to grease it. And it came up the '
            .. 'lane like, like water, only green. And it stopped at the race. It doesn\'t like the wheel. So I\'ve kept it '
            .. 'TURNING."' },
        { 'TURNING', '"Twenty-two years. I sleep between the four bells and the six." She listens. "There aren\'t any bells, of course. '
            .. 'I sort of do them myself."' },
        { 'WILL', '"My husband. He went for a soldier with Marshal ASH. Eleven weeks married. He\'d only to go up the road and come '
            .. 'back down it."' },
        { 'ASH', '"The soldiers came through a month before the wood did. Four thousand, and it took them all day, and they sang. The boy '
            .. 'who rode through after them wasn\'t singing. He said to Sexton ORME, what comes back down that road won\'t be them. '
            .. 'I thought he meant that they\'d be TIRED."' },
        { 'TIRED', '"Well, you would, wouldn\'t you?" says Jennet.' },
        { 'ORME', '"He\'s up the tower. He\'s not quite gone. I shout to him, Sundays."' },
        { 'ALDER', '"She came to the mill and asked for a drink of water. She sat there where you are and cried. I\'d like to say that '
            .. 'I\'d have her head for it. I\'ve had time to think about it, and I\'d like to know whether she ever got to STOP."' },
        { 'STOP', '"I know something about not being able to," says Jennet. The wheel goes round.' },
    },
}

M.ORME = person{
    id = 'sexton_orme', name = 'Sexton Orme', maxhp = 240, dr = 6,
    desc = [[He's sitting against the bell frame with a root through him from side to side, and he's gone the same colour as the oak. His
        eyes are quite bright. He has the bell rope wound round one hand.]],
    attacks = { blow('rope', 'cracks the bell rope across', 'cracks the bell rope at', 80, 8, 22) },
    death = 'Sexton Orme lets go of the rope. Below you, very softly, the bell says something.',
    greeting = '"Don\'t get up," says Sexton Orme. "That\'s my joke. I\'ve one more, about the ROOTS, and then I\'m done. Is Jennet well? I heard '
        .. 'her shout, a while back. Tuesday, or the spring."',
    answers = {
        { 'ROOTS', 'Orme shuts his eyes. He seems to be listening to his own back.', clause = 'west_wood_orme' },
        { 'CRYPT', 'Orme shuts his eyes. He seems to be listening to his own back.', clause = 'west_wood_orme' },
        { 'BELL', '"I\'d time for one pull. If I\'d got up when I woke I\'d have had three, and they\'d all have been out of doors." He looks '
            .. 'at the rope. "It stops them. Still does. They think it\'s church. And the REEVE stops to count."' },
        { 'REEVE', '"Aubrey Stott. He was a good reeve and a bad neighbour. He can\'t abide anybody missing. You\'d have to have somebody '
            .. 'up here pulling this, to get a word in."' },
        { 'JENNET', '"She\'s held that wheel for twenty-two years," says Orme. "I\'ve only sat here."' },
        { 'BOY', '"The king\'s rider? He went up to the druids with a letter, and he was crying so hard that he\'d lost his hat. He came by '
            .. 'again that last night with one from HER, going home, as fast as he could ride. I called out good night. I expect that '
            .. 'he got through. I\'ve always liked to think so."' },
        { 'ALDER', '"I can feel her. It\'s all one root, you know, once you\'re in it. She\'s so tired. Would you tell her that Hollinby '
            .. 'doesn\'t, well. Tell her we slept very well."' },
    },
}

-- ---------------------------------------------------------------- the ring

M.ELDER = person{
    id = 'sister_elder', name = 'Sister Elder', gender = 'she', level = 18, exp = 1200, maxhp = 380, ac = 45, magicres = 80,
    desc = [[A brown, square, cross-looking woman in a druid's robe with the sleeves cut off. She's chopping an onion. She walked out of the ring
        four winters ago, forty paces, and she's been looking at it from here.]],
    attacks = { blow('knife', 'cuts', 'waves an onion knife at', 95, 12, 30) },
    death = 'Sister Elder says "Well, really," and falls.',
    greeting = '"If you\'ve come to be told something wise," says Sister Elder, "there\'s a man in the YEWS does that. I do soup. I stopped ASKING. '
        .. 'It\'s allowed."',
    answers = {
        { 'ASKING', 'Sister Elder cuts the onion in half, rather hard.', clause = 'west_wood_elder' },
        { 'YEWS', 'Sister Elder cuts the onion in half, rather hard.', clause = 'west_wood_elder' },
        { 'ALDER', 'Sister Elder wipes her eyes. It\'s the onion.', clause = 'west_wood_elder' },
        { 'TREES', 'Sister Elder looks up at the roof, which is alive.', clause = 'west_wood_elder_trees' },
        { 'RING', '"Nine stones, and she used to sit on the ninth. You ask the wood for something. It\'s slow, so you go on asking till it\'s '
            .. 'done. Then you say THANK you, and you stop. That\'s all the mystery there is."' },
        { 'THANK', '"Nobody\'s ever said it to her," says Sister Elder.' },
        { 'LETTER', '"It had a crown on it. The boy read it out, because he\'d been told to. \'Close the road, and keep it closed until '
            .. 'I send word.\' She asked him what the WORD was, and he didn\'t know. So she wrote it down, and he said that he\'d go and ask."' },
        { 'WORD', '"He never came back. She thinks that he\'s on his way. I think somebody forgot. I said so in the ring, and YEW stopped speaking to '
            .. 'me."' },
        { 'YEW', '"He hears marching. He\'s had his ear to it for twenty-two years, and he says that they\'re just the other side. If she '
            .. 'stops they\'ll come through, four thousand of them, and none of them breathing. He might be right. He\'s often '
            .. 'right. It\'s the worst thing about him."' },
        { 'ANSWER', '"She\'ll ask you to stay. She\'s got nobody left to take a turn. When she ASKS you something, for pity\'s sake ANSWER '
            .. 'her. It\'s standing there with your mouth open that puts the roots on you."' },
        { 'SEAL', '"On the cup? That\'s Hesper Vail\'s. She sat up all night with Alder, before. They\'d both been written to. They '
            .. 'didn\'t tell us what they\'d decided, but they drank the good wine."' },
    },
}

return M
