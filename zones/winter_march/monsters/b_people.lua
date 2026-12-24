-- The people of the march (design/story.md): the Relief, who came up one by one to look for somebody; the woman in the snow; and those of the four
-- thousand who still have something to say. Their quests are in story/.

local sm = sm or require('tools.mock_sm.mock_sm')
local person = sm.require('packs.winter_march.monsters.make').person

-- ---------------------------------------------------------------- in the snow

person{ id = 'ysolde', name = 'Ysolde Merrin', gender = 'she',
    desc = [[A small old woman, the colour of the snow, with frost to the elbows. She doesn't turn round. If she turned round she'd have to
        take her hands away. Her eyes are shut, and going to and fro under the lids, as if she were reading.]],
    greeting = '"Live one," says Ysolde Merrin, to the snow. "Good hand. You\'ll have come about the KNOCKING. Or it\'s only to look at me. Aldous used to bring people to look at me."',
    death = 'Ysolde Merrin takes her hands away. All down the pass there\'s a sound like an indrawn breath.',
    answers = {
        { 'KNOCK', 'She moves her head a little against the wall, for no.', clause = 'winter_march_ysolde' },
        { 'BREAD', 'She moves her head a little against the wall, for no.', clause = 'winter_march_ysolde' },
        { 'STOP', 'Her eyes stop moving.', clause = 'winter_march_ysolde' },
        { 'SIGN', 'She listens to the paper.', clause = 'winter_march_sign_ysolde' },
        { 'SHEET', 'She listens to the paper.', clause = 'winter_march_sign_ysolde' },
        { 'PELL', '"Aldous? He\'s got a good heart, and he never checks. I said to him, always check. A live hand\'s warm. It\'s not hard." She thinks. "Then I didn\'t."' },
        { 'ALDOUS', '"Aldous? He\'s got a good heart, and he never checks. I said to him, always check. A live hand\'s warm. It\'s not hard." She thinks. "Then I didn\'t."' },
        { 'ORDER', '"One page. It had the lion on it. Shut the pass on the last night of the month, it said, and be easy in your mind: there\'s nobody the other side who isn\'t dead already. I thought that was civil, to put my mind at rest. You\'d wonder that '
            .. 'they\'d TROUBLE."' },
        { 'TROUBLE', '"I ought to have. Yes," says Ysolde. "There were OTHERS had the same page, that night. I\'d feel them go, one by one, all round. Like doors."' },
        { 'OTHER', 'She tilts her head, the way you would to hear another room.', clause = 'winter_march_others' },
        { 'KING', '"Which? The one with the lion never came to see. The other one comes and stands on the north side and puts his glove against it. There isn\'t a hand in the glove. So it stays shut."' },
        { 'HAND', '"Take your glove off first," says Ysolde. "People don\'t. You\'d be amazed."' },
    } }

-- ---------------------------------------------------------------- the Relief

person{ id = 'orla', name = 'Sergeant Orla Finch', gender = 'she',
    desc = [[A square young woman in a royal sergeant's coat, twenty-eight or so, with a scarf up to the eyes. She's sharpening a sword that's
        sharp already. There's a man's glove tucked through her belt, just the one, a left hand, darned at the thumb.]],
    greeting = '"Sergeant Finch," says the woman. "No, not relieving anybody. I\'m on leave. I\'ve been on leave three weeks, and it was for four days." She tries the edge on her thumb. "I\'m looking for my FATHER. Everybody here is looking for '
        .. 'somebody. KEEP MOVING, that\'s all the advice there is."',
    death = 'Sergeant Finch falls on her side, with the glove in her hand.',
    answers = {
        { 'FATHER', 'She puts the whetstone down.', clause = 'winter_march_orla' },
        { 'GLOVE', 'She puts a hand on her belt, to see that it\'s there.', clause = 'winter_march_orla' },
        { 'BREAD', 'She looks at the snow, back the way you came.', clause = 'winter_march_orla' },
        { 'ANSWER', 'Sergeant Finch folds her arms.', clause = 'winter_march_orla' },
        { 'MARSHAL', 'Sergeant Finch folds her arms.', clause = 'winter_march_orla' },
        { 'SHEET', 'Sergeant Finch folds her arms.', clause = 'winter_march_orla' },
        { 'HERE', 'Sergeant Finch gets up.', clause = 'winter_march_orla' },
        { 'KEEP', '"Out on the field. You stop, and it stops hurting, and you think, that\'s better, I\'ll just stand here a bit. Well." She jerks her head at the north door. "Go and see how that worked out. There\'s FIRES, here and there, if '
            .. 'you carry your own wood."' },
        { 'MOVING', '"Out on the field. You stop, and it stops hurting, and you think, that\'s better, I\'ll just stand here a bit. Well." She jerks her head at the north door. "Go and see how that worked out. There\'s FIRES, here and there, if '
            .. 'you carry your own wood."' },
        { 'FIRE', '"Four pits, going north. Jonas sells faggots. You LIGHT one and it\'ll last you while you get your breath. Don\'t mind it when they turn their heads."' },
        { 'TOOTH', 'She shows you. She\'s got all of them. "It was the front one. I was six. I wrote him a letter, and I said that I wouldn\'t let it grow back till he\'d come home and looked at the hole." She does up her scarf. "You can\'t stop them, '
            .. 'it turns out. I tried. I held it in with my thumb."' },
        { 'RELIEF', '"That\'s us," says Orla. "It\'s Kit\'s joke. There were four thousand went up, and there\'s nine of us to relieve them. I said that we\'d want longer rations."' },
    } }

person{ id = 'philippa', name = 'Philippa Rede', gender = 'she',
    desc = [[A thin, exact woman of fifty with ink on her lip, in two shawls and a clerk's eyeshade. There's a book in front of her as big as
        a paving stone. She has a voice like a gate by now. She keeps a cup of hot water by her, for it.]],
    greeting = '"Harl, Thomas. Harl, Wystan. Harle with an E, Benedict," reads Philippa Rede. She puts her finger on the place. "Yes? I\'m on duty. It\'s the ROLL. A hundred and eighty a night, and that\'s twenty-two nights, and then I start again."',
    death = 'Philippa Rede falls across the page, and it\'s turned.',
    answers = {
        { 'ROLL', 'She lays her hand flat on the page.', clause = 'winter_march_philippa' },
        { 'LEAVES', 'She lays her hand flat on the page.', clause = 'winter_march_philippa' },
        { 'LETTER', 'She takes off her eyeshade.', clause = 'winter_march_philippa_letters' },
        { 'TREE', 'She takes off her eyeshade.', clause = 'winter_march_philippa_letters' },
        { 'SIGN', 'She reads the sheet, and then reads it again for the spelling.', clause = 'winter_march_sign_philippa' },
        { 'SHEET', 'She reads the sheet, and then reads it again for the spelling.', clause = 'winter_march_sign_philippa' },
        { 'BURN', '"I was a clerk in the pay office. They sent round a note: the muster roll of the Marshal\'s army, to be burned, as no longer required." She lifts the book an inch, and lets it down. "I took it home on a coal cart. '
            .. 'Nobody\'s \'no longer required\'. It isn\'t a category."' },
        { 'NAMELESS', '"Listen to them, out there. The ones who stand still, I\'ve got. They\'re in the book. I read them, and they know who they are. The ones who walk about are on the LEAVES I\'ve lost."' },
        { 'PASK', 'She doesn\'t need to look.', clause = 'winter_march_pask' },
        { 'FERRIER', '"Ferrier, David, boatman, the bridging train. That\'s the lot who are under the ice." She turns down a corner. "I say him a bit louder."' },
        { 'READ', '"Out loud. You needn\'t shout. You\'ve only got to mean each of them. That\'s the tiring part."' },
    } }

person{ id = 'brannock', name = 'Brannock Tew',
    desc = [[He's eighty-one, and as upright as a post, with a stick under his arm. He was drill-serjeant to the royal army for thirty years. When you come
        in he looks at your feet.]],
    greeting = '"Heels," says Brannock Tew. You find that you\'ve moved them. "That\'s better. I\'ll TRAIN anybody who can stand still while I shout. If you\'re here for the other thing, I can teach you a RELIEF, and I can teach you the word for a COMPANY. '
        .. 'I taught most of them out there. LEFT from RIGHT."',
    death = 'Brannock Tew goes down at attention.',
    answers = {
        { 'RELIEF', 'The old man takes the stick from under his arm.', clause = 'winter_march_brannock' },
        { 'SENTR', 'The old man takes the stick from under his arm.', clause = 'winter_march_brannock' },
        { 'WALL', 'The old man takes the stick from under his arm.', clause = 'winter_march_brannock' },
        { 'HORSE', 'He looks a good deal less upright.', clause = 'winter_march_brannock_horses' },
        { 'NOSEBAG', 'He looks a good deal less upright.', clause = 'winter_march_brannock_horses' },
        { 'FIRE', 'He looks north, though there\'s a wall in the way.', clause = 'winter_march_brannock_fires' },
        { 'WATCH', 'He looks north, though there\'s a wall in the way.', clause = 'winter_march_brannock_fires' },
        { 'SIGN', 'He holds the sheet out at arm\'s length.', clause = 'winter_march_sign_brannock' },
        { 'SHEET', 'He holds the sheet out at arm\'s length.', clause = 'winter_march_sign_brannock' },
        { 'COMPANY', '"They\'ll walk, some nights, whole companies of them, all together. They want to go home. You can\'t have that. You can fight them," says Brannock, "or you can do it right. It\'s on their pennon which they are. So you sing out whose company it is: THIRD '
            .. 'COMPANY! Then you give them one breath, to know that you mean them. And then: HALT. Too quick, and they\'ll fall over it. Too slow, and they\'ve forgotten that you spoke."' },
        { 'LEFT', '"Hay on the one foot and straw on the other," says Brannock. "Hay foot. Straw foot. There was a lad called Oster took eleven days. Best man I ever had."' },
        { 'RIGHT', '"Hay on the one foot and straw on the other," says Brannock. "Hay foot. Straw foot. There was a lad called Oster took eleven days. Best man I ever had."' },
        { 'BOOTS', '"I passed the boots," says Brannock Tew. "Sixty pair at a time. I put my thumb on every one, and I said, they\'ll do for a summer." He doesn\'t say anything else.' },
        { 'TRAIN', '"Forty and over," says Brannock. "If you\'ve lived to forty you\'ve only the bad habits left to lose. TRAIN, and mind the step."' },
    } }

person{ id = 'kit_ludd', name = 'Kit Ludd',
    desc = [[A long lad of twenty-one in a coat that's been cut down from a tent. He's got a tin whistle stuck in the band of his hat. He looks out of the
        window a good deal. It faces north.]],
    greeting = '"I\'m the baby of the Relief," says Kit Ludd. "I wasn\'t born when they went. My dad\'s in the third line. He\'s twenty." He grins, and it doesn\'t last. "I had my birthday up here. So I\'m OLDER than him, now."',
    death = 'Kit Ludd falls, and the whistle rolls away.',
    answers = {
        { 'OLDER', 'He takes the whistle out of his hatband.', clause = 'winter_march_kit' },
        { 'WHISTLE', 'He takes the whistle out of his hatband.', clause = 'winter_march_kit' },
        { 'DAD', 'He takes the whistle out of his hatband.', clause = 'winter_march_kit' },
        { 'FATHER', 'He takes the whistle out of his hatband.', clause = 'winter_march_kit' },
        { 'SIGN', 'He wipes his hands down his coat.', clause = 'winter_march_sign_kit' },
        { 'SHEET', 'He wipes his hands down his coat.', clause = 'winter_march_sign_kit' },
        { 'RELIEF', '"Well, that\'s what they\'re waiting for," says Kit. "It\'d be a shame to say that there wasn\'t one."' },
    } }

person{ id = 'marget', name = 'Marget Sloe', gender = 'she',
    desc = [[A big woman with burned forearms, stirring a kettle that you could bath a child in. There's a second ladle's hook on the wall by her own. There's nothing on
        it.]],
    greeting = '"Get that in you, and don\'t look at it," says Marget Sloe. "It\'s TEA. It was tea on Monday. My ABEL was cook to the third battalion, and he\'d be ashamed of me."',
    death = 'Marget Sloe falls, and the kettle goes on boiling.',
    answers = {
        { 'TEA', 'She fills a can, and puts it in your hands, and shuts your hands round it.', clause = 'winter_march_tea' },
        { 'ABEL', 'She stops stirring.', clause = 'winter_march_marget' },
        { 'LADLE', 'She stops stirring.', clause = 'winter_march_marget' },
        { 'SIGN', 'She dries her hands, both sides.', clause = 'winter_march_sign_marget' },
        { 'SHEET', 'She dries her hands, both sides.', clause = 'winter_march_sign_marget' },
    } }

person{ id = 'jonas', name = 'Jonas Breck',
    desc = [[A stout, worried cobbler in a very good fur hat. He keeps a shop in what was the hospice's vestry, and a bill in his inside pocket. He takes the bill out
        and looks at it when he thinks that he's alone.]],
    greeting = '"LIST it, BUY it, SELL it, and I\'ll be civil," says Jonas Breck. "I\'m owed for sixty pair of BOOTS. I came up to see the PAYMASTER. That was nine years ago. I didn\'t bring a great deal to read."',
    death = 'Jonas Breck falls, with a hand on his inside pocket.',
    answers = {
        { 'BOOTS', 'He has the bill out before you\'ve finished the word.', clause = 'winter_march_jonas' },
        { 'CHIT', 'He has the bill out before you\'ve finished the word.', clause = 'winter_march_jonas' },
        { 'PAYMASTER', 'He looks at the door, and lowers his voice.', clause = 'winter_march_jonas_pay' },
        { 'ARREARS', 'He looks at the door, and lowers his voice.', clause = 'winter_march_jonas_pay' },
        { 'FAGGOT', '"Pine, and dipped," says Jonas. "It\'ll catch in a gale. It\'s had to."' },
    } }

person{ id = 'avice', name = 'Sister Avice Holm', gender = 'she',
    desc = [[A brisk nun with her sleeves pinned up. She's laid out her bandages in rows, by width. She was twelve when her brother went north as a surgeon's mate, and he'd
        taught her how to fold them.]],
    greeting = '"Sit. Show me. Is that all? BUY HEALING, and stop making that face," says Sister Avice. "It\'s mostly toes. I\'ve a bucket."',
    death = 'Sister Avice sits down, says "How silly," and dies.',
    answers = {
        { 'TOES', '"They stood still," says Sister Avice. "Black ones come off. Blue ones we argue about."' },
        { 'BROTHER', '"I found him the first week. He\'s in the surgeons\' tents, with his sleeves rolled up. He\'d gone on working. I tied his apron for him. It had come undone." She rolls a bandage. "I might have gone home, then. But look at '
            .. 'your hands."' },
    } }

person{ id = 'ambry', name = 'Lord Ambry',
    desc = [[An old man with a fine straight nose is doing the washing. He holds each shirt up to the light and looks for the place where it was mended, as if there might be a
        signature.]],
    greeting = '"One has to do something with one\'s hands," says Lord Ambry. "I brought a valet, and he didn\'t care for it. My SON carries the colours of the second battalion."',
    death = 'Lord Ambry folds himself up, neatly, and dies.',
    answers = {
        { 'SON', '"Eighteen. He writes a shocking hand. He would go, and I said that he\'d my permission. I needn\'t have, you know. He was only being polite." He wrings out a sleeve. "I go out on Sundays and brush the snow off him. He has '
            .. 'his mother\'s ears."' },
        { 'WASH', '"I find it answers," says Lord Ambry. "They get dirty, and one gets them clean. I had no idea."' },
    } }

person{ id = 'ham_oster', name = 'Ham Oster',
    desc = [[A huge, slow man with a broad wooden shovel. Every morning he clears the path from the north door to the edge of the field. Every night it fills. He doesn't seem to
        have a view about it.]],
    greeting = 'Ham Oster stops, and leans on his shovel, and smiles. "BROTHER," he says, and points with his chin. It took him some time to learn that one. Then he goes on.',
    death = 'Ham Oster lies down in the path. It\'s swept.',
    answers = { { 'BROTHER', 'He puts one foot in front of the other, and then the other, with great care. "Hay," says Ham. "Straw." He beams at you.' } } }

-- ---------------------------------------------------------------- on the field

person{ id = 'will_finch', name = 'Serjeant Will Finch', undead = true, maxhp = 2500, ac = 70, dr = 9,
    desc = [[A serjeant of the Marshal's Own, six foot, in the front rank by the colours, at attention. The frost's an inch thick on his face. One of his hands has a glove on it. The other's
        bare, and black, and shut.]],
    greeting = 'He doesn\'t move. You\'d say that he was dead, and you\'d be right. But you have the idea that he\'s waiting for you to finish.',
    death = 'Serjeant Finch falls out.',
    answers = {
        { 'GLOVE', 'Nothing moves but his eyes.', clause = 'winter_march_finch' },
        { 'TERMS', 'Nothing moves but his eyes.', clause = 'winter_march_finch_terms' },
        { 'HILLMEN', 'Nothing moves but his eyes.', clause = 'winter_march_finch' },
        { 'KING', 'Nothing moves but his eyes.', clause = 'winter_march_finch' },
        { 'ADJUTANT', 'Nothing moves but his eyes.', clause = 'winter_march_finch' },
        { 'POST', 'Nothing moves but his eyes.', clause = 'winter_march_finch' },
        { 'BREAD', 'Nothing moves but his eyes.', clause = 'winter_march_finch_bread' },
        { 'HATCH', 'Nothing moves but his eyes.', clause = 'winter_march_finch_bread' },
        { 'THANK', 'Nothing moves but his eyes.', clause = 'winter_march_finch_bread' },
        { 'LETTER', 'Nothing moves but his eyes.', clause = 'winter_march_finch_letter' },
        { 'ORLA', 'Nothing moves but his eyes.', clause = 'winter_march_finch_letter' },
    } }

person{ id = 'ned_ludd', name = 'Private Ned Ludd', undead = true,
    desc = [[A lad of twenty in the third line, with frost on a moustache that he'd only just started. He's standing very straight. He's got his weight on the wrong foot.]],
    greeting = 'Private Ludd looks straight in front of him.',
    death = 'Private Ludd falls. He\'s no weight at all.',
    answers = { { 'KIT', 'He looks straight in front of him. Nobody has told him.' } } }

-- ---------------------------------------------------------------- the hillmen

person{ id = 'ragna', name = 'Ragna Halfhall', gender = 'she',
    desc = [[A tall old hillwoman with plaits like ropes, one white and one singed short. She has a roof over the half of her hall where the fire is. She's feeding it with a chair, a
        leg at a time.]],
    greeting = '"No lions in here," says Ragna Halfhall. Then she looks harder. "You\'re warm. Sit. There were three HEARTHS in these hills that had never been out, and this is the end of the last. If it\'s about the man on the hill with the CROWN, I\'ve nothing '
        .. 'to say."',
    death = 'Ragna Halfhall falls across the hearth, and that\'s the last hall.',
    answers = {
        { 'HEARTH', 'She puts on a leg of the chair.', clause = 'winter_march_ragna' },
        { 'EMBER', 'She puts on a leg of the chair.', clause = 'winter_march_ragna' },
        { 'CROWN', 'She puts on a leg of the chair.', clause = 'winter_march_ragna' },
        { 'STAVE', 'She puts on a leg of the chair.', clause = 'winter_march_ragna' },
        { 'POST', 'She puts on a leg of the chair.', clause = 'winter_march_ragna' },
        { 'SKARDE', 'Her mouth goes thin.', clause = 'winter_march_ragna_skarde' },
        { 'HALFBURNED', 'Her mouth goes thin.', clause = 'winter_march_ragna_skarde' },
        { 'SIGN', 'She holds it well away from the fire, which is something.', clause = 'winter_march_sign_ragna' },
        { 'SHEET', 'She holds it well away from the fire, which is something.', clause = 'winter_march_sign_ragna' },
        { 'BURN', '"The one with the black horse did it. In one night. He came himself, I\'ll say that, and he stood there with his hat off. So that our dead shouldn\'t have a roof to meet under, he said." She spits. "He was right, too. '
            .. 'That\'s what I can\'t get past. SKARDE couldn\'t either."' },
    } }

-- ---------------------------------------------------------------- under the ice

person{ id = 'ansel', name = 'Master Ansel Thwaite',
    desc = [[A little man in three coats and a hat with a lamp on it. He's a natural philosopher, he'll tell you. He came to measure the ice. He's lying on his stomach with one eye shut,
        looking along a stick.]],
    greeting = '"Don\'t breathe on it!" says Ansel Thwaite. "Four inches a year. South. Everyone in it is walking home, you see, at four inches a year. They\'ll be there in nine hundred. I pay RENT for the room, in RODS. There\'s a LANDLADY."',
    death = 'Ansel Thwaite says "Fascinating," and dies.',
    answers = {
        { 'RENT', 'He sits up, and his hat falls off.', clause = 'winter_march_ansel' },
        { 'ROD', 'He sits up, and his hat falls off.', clause = 'winter_march_ansel' },
        { 'LANDLADY', 'He looks at the floor, and moves his feet off it.', clause = 'winter_march_ansel_wyrm' },
        { 'SALT', '"The blue sort? It\'s in the lower galleries. Bitter, and then sweet. The COOK\'s mad for it, down at the boats. I told him, you\'re dead, man. He said that it was no excuse."' },
        { 'COOK', '"Down at the pontoons. Not a word about the stew, please. He\'s sensitive."' },
        { 'POST', '"There\'s an old cairn in the ice, very fine, down the west gallery. I didn\'t like to measure it. There was a chair," says Ansel. "It was warm. I\'ve not written that down."' },
    } }

person{ id = 'davy', name = 'Davy Ferrier', undead = true,
    desc = [[A small, brown, frozen man in a boatman's jersey and an apron. He's got a pot on, over no fire. He stirs it, and tastes it, and shakes his head, and he's been doing it for twenty-two
        years.]],
    greeting = '"I\'m not a cook," says Davy Ferrier. "I\'m a boatman. There\'s no work for a BOATMAN, it\'s all gone hard. It wants SALT. I\'ve said so. What time is it? Is it NOON?"',
    death = 'Davy Ferrier says, "Mind the pot."',
    answers = {
        { 'SALT', 'He holds out the spoon. You taste it, for you can\'t think how not to.', clause = 'winter_march_davy' },
        { 'STEW', 'He holds out the spoon. You taste it, for you can\'t think how not to.', clause = 'winter_march_davy' },
        { 'NOON', 'He puts down the spoon.', clause = 'winter_march_davy_noon' },
        { 'NAN', 'He puts down the spoon.', clause = 'winter_march_davy_noon' },
        { 'BELL', 'He puts down the spoon.', clause = 'winter_march_davy_noon' },
        { 'BOATMAN', '"Eighty of us," says Davy, "up a mountain. They said that there\'d be a river. There is. Look." He knocks on it with his heel.' },
    } }

-- ---------------------------------------------------------------- the wall

person{ id = 'bess', name = 'Farrier-Serjeant Bess Oram', gender = 'she', undead = true, maxhp = 2000,
    desc = [[A broad woman in a leather apron, grey to the lips, beating on an anvil with nothing on it. The forge behind her is full of snow. She brings the hammer down as gently as if
        the thing were hot.]],
    greeting = '"It won\'t take," says Bess Oram. The hammer comes down. "It wants HEAT, and I\'ve none. I can work it COLD if it\'s the right IRON. There\'s knocking under the floor. It isn\'t me. It\'s the MINE."',
    death = 'Bess Oram lays her hammer across the anvil, and herself beside it.',
    answers = {
        { 'COLD', 'She feels the edge of your sword, or your knife, or whatever you\'ve brought.', clause = 'winter_march_bess' },
        { 'IRON', 'She feels the edge of your sword, or your knife, or whatever you\'ve brought.', clause = 'winter_march_bess' },
        { 'STEEL', 'She feels the edge of your sword, or your knife, or whatever you\'ve brought.', clause = 'winter_march_bess' },
        { 'SWORD', 'She looks at what you\'ve brought her.', clause = 'winter_march_bess_sword' },
        { 'HAMMER', 'She looks at what you\'ve brought her.', clause = 'winter_march_bess_hammer' },
        { 'KNIFE', 'She looks at what you\'ve brought her.', clause = 'winter_march_bess_knife' },
        { 'STAFF', 'She looks at what you\'ve brought her.', clause = 'winter_march_bess_staff' },
        { 'MINE', 'She stops, with the hammer in the air. Under the floor it goes on.', clause = 'winter_march_bess_mine' },
        { 'KNOCK', 'She stops, with the hammer in the air. Under the floor it goes on.', clause = 'winter_march_bess_mine' },
        { 'HEAT', '"The dwarves sent it up with the bread," says Bess. "Coal, in the bottom of the barrow. Then there wasn\'t any more of either."' },
    } }

for i, s in ipairs{
    { 'west_sentry', 'West Sentry', 'His pike has frozen to the ground, and he\'s frozen to his pike. The snow has drifted up one side of him as it does against a post.' },
    { 'tower_sentry', 'Tower Sentry', 'She was told to watch the north, and there\'s a rime on her eyes from never having shut them.' },
    { 'gate_sentry', 'Gate Sentry', 'He\'s got a list in his hand of who may pass. There\'s nobody on it. He\'s turned it over, now and then, to look on the back.' },
    { 'far_sentry', 'Far Sentry', 'He\'s a hundred yards out in front of everybody, by himself, in a hole. He\'d be nineteen. He\'s holding a lantern that\'s been out for years.' },
} do
    person{ id = s[1], name = s[2], undead = true, maxhp = 1800, ac = 68, gender = i == 2 and 'she' or 'he', desc = s[3],
        greeting = 'The sentry comes round, all in one piece, with a sound like a branch. "HALT," says the sentry. "WHO COMES THERE?"',
        death = 'The sentry goes over like a post.' }
end

-- ---------------------------------------------------------------- the hall

person{ id = 'ash', name = 'Marshal Corvane Ash', undead = true, level = 60, exp = 8000, maxhp = 11000, hpregen = 150, ac = 78, dr = 11, magicres = 88, bsdefense = 90, regenhrs = 3,
    attacks = { { name = 'blow1', verb = 'cuts', miss_verb = 'cuts at', pct = 75, accuracy = 150, min = 55, max = 130, energy = 333 },
        { name = 'blow2', verb = 'puts his shoulder into', miss_verb = 'steps into', pct = 25, accuracy = 145, min = 30, max = 80, energy = 250 } },
    desc = [[A long, lean man in plain black mail, at a table, with a clean sheet of paper in front of him. He'd be sixty. He's got frost in his beard and very tired eyes. He has the look
        of somebody listening for a horse.]],
    greeting = '"Is there any POST?" says Marshal Ash. He says it before he looks up. He\'s said it every morning for twenty-two years, and he\'s taught himself not to mind how it comes out.',
    death = 'The Marshal looks surprised. Then he looks something else, and it might be grateful. "That isn\'t an answer," he says.',
    answers = {
        { 'POST', 'He looks at your hands.', clause = 'winter_march_ash' },
        { 'ANSWER', 'He looks at your hands.', clause = 'winter_march_ash' },
        { 'LETTER', 'He looks at your hands.', clause = 'winter_march_ash' },
        { 'SWORD', 'He looks at the hook by the door, where a sword would hang.', clause = 'winter_march_ash_sword' },
        { 'KING', '"Aldric? We\'d an orchard," says the Marshal. "He planted them crooked. He\'d not have left a man standing in the road. So he can\'t have had my LETTERS. Or he had them. I go round it, you see. There\'s room to walk."' },
        { 'ORCHARD', '"Plums," says the Marshal. "It\'s been the word for the night ever since. I couldn\'t think of a better."' },
        { 'TERMS', '"They stand till they\'re relieved. He was very quick to agree," says Ash. "I ought to have asked myself why. I think that he was being kind."' },
        { 'HORSE', 'The Marshal looks up at the banner.', clause = 'winter_march_ash_horse' },
        { 'BANNER', 'The Marshal looks up at the banner.', clause = 'winter_march_ash_horse' },
        { 'ROAD', 'The Marshal looks up at the banner.', clause = 'winter_march_ash_horse' },
        { 'HALLS', '"I burned three," says Ash. "I can tell you what they were called. I can tell you what was on the tables. It was the right thing to do, and I\'d be glad if you didn\'t tell anybody that I said so."' },
    } }

-- ---------------------------------------------------------------- past the hall

person{ id = 'the_coat', name = 'a Coat by the Fire', gender = 'it',
    desc = [[An old brown travelling coat is sitting in the chair with its sleeves held out to the hearth. There's nobody in it. The collar turns to you, politely. One of its buttons doesn't match the
        others.]],
    greeting = '"Do come in," says the coat. "You\'ll forgive my not getting up. I was somebody, you know. It\'s quite gone. One\'s NAME goes first. Then it\'s breakfasts. There was a DINNER, I believe. There\'s always a dinner."',
    death = 'The coat falls down in the chair, and is a coat.',
    answers = {
        { 'NAME', 'It turns its collar down, with an empty cuff, to show you.', clause = 'winter_march_coat' },
        { 'COLLAR', 'It turns its collar down, with an empty cuff, to show you.', clause = 'winter_march_coat' },
        { 'TAPE', 'It turns its collar down, with an empty cuff, to show you.', clause = 'winter_march_coat' },
        { 'DINNER', 'The coat draws its chair nearer to the fire.', clause = 'winter_march_coat_dinner' },
        { 'CHAMBERLAIN', 'The coat draws its chair nearer to the fire.', clause = 'winter_march_coat_dinner' },
        { 'KING', '"He\'s perfectly charming," says the coat. "He came to the door, when nobody else had. That\'s how it\'s done. You\'d not believe how glad you are."' },
    } }
