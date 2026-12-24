-- The people of the valley (design/story.md has who believes what). The quests they give are story/'s: an answer with a `clause`
-- says its own line first, and then the story has the word.
--
-- Returns { CORRIE, DIGGER, COOK, HEALER, STOREMAN, MARL, WREN, HALE, SMITH, REDFORDER, QUINCE, GARROW, LISLE, AMERY, CRAKE, VAIL }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local person = sm.require('packs.red_valley.monsters.common').person

local M = {}

local function blow(name, verb, miss, min, max)
    return { { name = name, verb = verb, miss_verb = miss, pct = 100, accuracy = 70, min = min, max = max, energy = 600 } }
end

-- ---------------------------------------------------------------- the camp

M.CORRIE = person {
    id = 'tam_corrie', name = 'Tam Corrie', maxhp = 220, ac = 30, dr = 3,
    desc = [[A short, wide man, red to the hair, with a mason's hammer through his belt and his head on one side. He's listening to the
        hill. He never altogether stops.]],
    attacks = blow('hammer', 'hammers', 'swings a mason\'s hammer at', 10, 28),
    death = 'Tam Corrie puts a hand on the nearest prop, and it holds, and he doesn\'t.',
    greeting = '"Walk in the middle and don\'t cough," says Corrie. "I\'ve WORK, if you\'ve a strong stomach. Else ask me about the HILL, or '
        .. 'the CAMP, or what\'s on the other SIDE."',
    answers = {
        { 'WORK', 'Corrie holds up a finger, listens, and lowers it again.', clause = 'red_valley_corrie' },
        { 'HILL', '"Came down in one night, twenty-two winters back. RAIN. It gets in behind the clay, see, and it only wants the once." He '
            .. 'rubs some between his fingers. "Dry as biscuit now, mind. All through. You\'d think there\'d be a wet seam."' },
        { 'RAIN', '"Must have been. Hills don\'t fall down for nothing. We\'d a stout party in a dressing gown up here the first year, stood and '
            .. 'looked at it and cried like a tap. WIZARD, somebody said. He never told us it was rain either."' },
        { 'WIZARD', '"From the post. He asked had we found any STARS. I told him, friend, we\'re digging DOWN."' },
        { 'STAR', '"Little silver ones, off his gown. I\'ve not got them. Everything that comes out of this hill goes to Redford or it goes to '
            .. 'the birds."' },
        { 'CAMP', '"Bunks at the bottom, Ansa for the cuts, Dolan for the shopping, and BET for the stew. If the tunnel goes, sit tight. It goes. '
            .. 'We dig it out again."' },
        { 'JEM', 'Corrie knocks the clay off his hammer.', clause = 'red_valley_letter' },
        { 'BROTHER', 'Corrie knocks the clay off his hammer.', clause = 'red_valley_letter' },
        { 'LETTER', 'Corrie wipes his hands down his front, which doesn\'t help.', clause = 'red_valley_letter' },
        { 'BET', '"She cooks. Don\'t ask her what."' },
        { 'SIDE', '"REDFORD\'s south, what you can see of it. East it\'s all apples and pigs. There\'s a big house a good way on with a light in '
            .. 'it, and I\'ve told the lads that it\'s the sunset."' },
        { 'REDFORD', '"My mother\'s sister lived in Redford, and my BROTHER was bringing a wagon down to her." He looks at the hill. "I was nine. That\'s how I '
            .. 'came to be digging."' },
        { 'VAIL', '"The Dame? Dead, they say. Or she\'s shut up in that house. She never sent us so much as a spade."' },
        { 'ANSWER', 'Corrie takes his cap off, and looks in it.', clause = 'red_valley_answer_corrie' },
        { 'PROP', '"Oak, from the old wagons. When there\'s no more wagons there\'s no more tunnel."' },
    },
}

M.DIGGER = person {
    id = 'digger', name = 'digger', exp = 60, maxhp = 110, dr = 1,
    desc = [[A lanky man with a shovel, the same red all over as the hill, his boots and his bread. He'd be hard to pick out if he stood
        still.]],
    attacks = blow('shovel', 'whacks', 'swings a shovel at', 5, 18),
    death = 'The digger falls over his shovel.',
    names = { before = { 'tall', 'cheerful', 'yawning' }, keep = true },
    greeting = '"Twenty-two years, and we got through in the spring," says the digger. "The wife thinks I\'m having her on." He nods at the '
        .. 'hill. "It GROANS first. When it groans, get out from under."',
    answers = {
        { 'GROAN', '"Like a big dog dreaming. Then you\'ve about as long as it takes to say it. If you\'re this side when it goes you can give us '
            .. 'a hand and DIG, and there\'s a bit of silver in it. Or there\'s the rope up over the slip, if you\'re in a hurry to be eaten."' },
        { 'DIG', '"Take a shovel, there\'s dozens. Anybody can DIG."' },
        { 'SLIP', '"Up the ladder. There\'s dogs."' },
    },
}

M.COOK = person {
    id = 'bet_sorrel', name = 'Bet Sorrel', gender = 'she', maxhp = 140,
    desc = [[A big woman stirring a bigger pot with what used to be a pit prop. She's got a cleaver in her apron, for the dogs.]],
    attacks = blow('ladle', 'clouts', 'swings half a pit prop at', 6, 22),
    death = 'Bet Sorrel goes over with the pot, and the fire goes out.',
    greeting = '"It\'s stew," says Bet. "It was going to be bacon, only I\'ve had DOGS."',
    answers = {
        { 'DOG', 'Bet points the prop at the ladder.', clause = 'red_valley_cook' },
        { 'STEW', '"There\'s turnip in it. I\'ll swear to the turnip."' },
        { 'BACON', '"There\'s any amount of it walking about in the orchards. You go and tell it what it is."' },
    },
}

M.HEALER = person {
    id = 'ansa_reed', name = 'Ansa Reed', gender = 'she', maxhp = 110,
    desc = [[A thin, freckled woman with splints sticking out of her apron pocket and a row of teeth on a shelf behind her, each with a
        name on it.]],
    attacks = blow('splint', 'raps', 'jabs a splint at', 4, 14),
    death = 'Ansa Reed looks at the wound with interest, and sits down.',
    greeting = '"Crushed, bitten or stung?" says Ansa. "Whichever it is, breathe out."',
    answers = {
        { 'STUNG', '"Vinegar. Then stay out of the orchards. They all come back with a pocketful of apples and a head like a pumpkin."' },
        { 'BIT', '"By which? The dogs are clean enough. If it was somebody in a NIGHTSHIRT, I want to see it now, please."' },
        { 'NIGHTSHIRT', '"They don\'t mean it," says Ansa. "They\'re looking for the door."' },
        { 'CRUSH', '"Tam says that it\'s never happened. I\'ve a jar of what\'s never happened."' },
    },
}

M.STOREMAN = person {
    id = 'pike_dolan', name = 'Pike Dolan',
    desc = [[A narrow man at a counter made of a wagon's tailboard. Everything he sells has been scrubbed, and all of it's still a bit
        pink.]],
    attacks = blow('scales', 'brings the scales down on', 'swings the scales at', 4, 16),
    death = 'Pike Dolan dies reaching for the cash box.',
    greeting = '"Dug up or carried in, I BUY it," says Dolan. "I don\'t ask whose it was. They\'d want it back."',
    answers = {
        { 'BUY', '"Picks, hides, spoons, whatever they had on them. I\'m not proud. I\'m not dear, either. I\'m the only shop on this side of '
            .. 'a hill, and I leave you to think about that."' },
        { 'SPOON', '"Silver, with a pear tree on? That\'s from the big HOUSE. I\'ve had three. The lad who brought the third had stopped blinking."' },
        { 'HOUSE', '"South and east, past the apples. They still lay the table."' },
    },
}

-- ---------------------------------------------------------------- Redford

M.MARL = person {
    id = 'brother_marl', name = 'Brother Marl', maxhp = 130, magicres = 80,
    desc = [[A bald, stooping curate in a cassock that has been let down twice with sacking. He lives in the top of his own church, among
        the bells, and he's writing on the back of a hymn.]],
    attacks = blow('book', 'hits with a hymn book and startles', 'swings a hymn book at', 3, 12),
    death = 'Brother Marl shuts his book on his finger, to keep the place.',
    greeting = '"Mind the bell," says Brother Marl. "You\'ll have come in by the window. Everybody does. There are PRAYERS on Sunday, for those who '
        .. 'can stay lying down. I\'m making a LIST."',
    answers = {
        { 'LIST', 'Marl turns the hymn over, and then over again.', clause = 'red_valley_marl' },
        { 'PRAYER', '"Nobody read the service over them, you see. That\'s why they walk. So I read it." He coughs. "Nineteen times. I may be '
            .. 'mispronouncing something."' },
        { 'CHURCH', '"You\'re in the top of it. The rest is down the stair. The clay came in as gently as you like, and stopped at the hymn board. The '
            .. 'CEILING isn\'t even cracked."' },
        { 'CEILING', '"The winter sky! My predecessor\'s. He was very exact, you\'ll find it all in the parish book, how many to each. The children '
            .. 'used to count them in the sermon. I did. And do you know, one night I counted, and there was one too MANY."' },
        { 'MANY', '"I couldn\'t tell you which. My eyes. And every time I ask somebody they say another."' },
        { 'SUPPER', '"The night it fell, there was a supper at the manor. That\'s why there\'s anybody left. I\'d a chapter to finish, so I was in my '
            .. 'tower. I\'ve sometimes wondered what I\'d have done with the ending."' },
        { 'ANSWER', 'Marl looks up.', clause = 'red_valley_answer_marl' },
        { 'REEVE', '"Still collecting. Don\'t argue with him, he\'s got it all written down. PAY him, and he has to look for his pen."' },
        { 'WREN', '"Dabney\'s girl. She was three hours old. They dug her out of a drawer on the third day, bawling. I baptised her with my hat."' },
        { 'VAIL', '"Dame Hesper sat in the front pew and never slept. I can\'t say that of anybody since."' },
    },
}

M.WREN = person {
    id = 'wren_dabney', name = 'Wren Dabney', gender = 'she', maxhp = 150, ac = 28,
    desc = [[A young woman, small and quick, mending a roof that's level with her knees. She has a bit of string round her neck, and whatever's
        on it is inside her shirt.]],
    attacks = blow('mallet', 'raps', 'swings a thatcher\'s mallet at', 6, 20),
    death = 'Wren Dabney slides off the roof, which isn\'t far.',
    greeting = '"Mind where you put your feet, that\'s the Hales\' bedroom," says Wren. "I\'m told it used to be a STREET."',
    answers = {
        { 'STREET', '"I was BORN down there. Best view in Redford, they said. I\'ve only had it from on top."' },
        { 'BORN', '"The same night. My mother didn\'t get up. My FATHER was on the road with a wagon, coming home to see me." She drives a peg. "He\'d '
            .. 'got as far as the cutting."' },
        { 'STAR', 'Wren\'s hand goes to the string.', clause = 'red_valley_wren' },
        { 'STRING', 'Wren\'s hand goes to it.', clause = 'red_valley_wren' },
        { 'FATHER', 'Wren looks at the hill.', clause = 'red_valley_wren' },
        { 'NAME', 'Wren tests the peg with her thumb.', clause = 'red_valley_wren_name' },
        { 'LIST', 'Wren tests the peg with her thumb.', clause = 'red_valley_wren_name' },
        { 'VAIL', '"They say she did for her own village with a mean SUPPER. I say, if you\'d been told to come to supper, with no reason given, '
            .. 'by her? I\'d have stayed in as well."' },
        { 'SUPPER', '"Half of them won\'t eat pie to this day."' },
    },
}

M.HALE = person {
    id = 'goody_hale', name = 'Goody Hale', gender = 'she', maxhp = 90,
    desc = [[A very old woman in a rocking chair, in an attic that's her front room now. There are knocks from under the floor, and she
        raps back with her stick.]],
    attacks = blow('stick', 'raps', 'shakes a stick at', 3, 12),
    death = 'Goody Hale\'s chair goes on rocking for a while.',
    greeting = '"Is it about the NOISE?" says Goody Hale. "It isn\'t me, dear. It\'s downstairs."',
    answers = {
        { 'NOISE', 'She raps on the boards. Something raps back, twice.', clause = 'red_valley_hale' },
        { 'SUPPER', '"I went for the pie. My Walter said that he\'d stay and mind the fire." She raps. It raps. "He\'s minding it."' },
    },
}

M.SMITH = person {
    id = 'osric_thorn', name = 'Osric Thorn', maxhp = 200, ac = 30, dr = 3,
    desc = [[A bearded smith at a forge in a hayloft. The horseshoe over the door's at his feet, because that's where the door is.]],
    attacks = blow('hammer', 'hammers', 'swings a hammer at', 10, 28),
    death = 'Osric Thorn quenches himself in the trough, and hisses.',
    greeting = '"Iron\'s from the wagons and the edge is mine," says Osric. "I don\'t do ploughs. We\'ve nothing left to PLOUGH."',
    answers = {
        { 'PLOUGH', '"It was thirty acres of beans, where you\'re standing. About four fathoms down."' },
        { 'WAGON', '"They\'d nails in them for the whole king\'s army. Somebody was sending somebody a lot of nails."' },
    },
}

M.REDFORDER = person {
    id = 'redforder', name = 'villager', gender = 'she', exp = 50, maxhp = 80,
    desc = [[A woman with her skirts pinned up, carrying a bucket across the roofs by a plank. She doesn't look down. It isn't that she minds the
        height. She knew them.]],
    attacks = blow('bucket', 'swings a bucket into', 'swings a bucket at', 3, 12),
    death = 'The villager\'s bucket goes rolling down the thatch.',
    names = { before = { 'sunburnt', 'elderly', 'broad' }, keep = true },
    greeting = '"You\'ll want the BELFRY, for the brother, or OSRIC in the loft," says the woman. "If you hear a door go, underneath, it\'s only the '
        .. 'wind." She thinks. "There\'s no wind underneath."',
    answers = {
        { 'BELFRY', '"Sticks up in the middle. You can\'t miss it, it\'s the only thing we\'ve got that does."' },
        { 'OSRIC', '"He\'ll sharpen anything."' },
        { 'BELL', '"That\'s the supper bell. Up at the manor. Nobody rings it. And some nights they GO."' },
        { 'GO', '"Ours. Out of the ground, with their hair combed, up through the apples. They\'re only late." She shifts the bucket. "I\'d not get in '
            .. 'their way, and I\'d not think much of anybody who did."' },
    },
}

-- ---------------------------------------------------------------- further out

M.QUINCE = person {
    id = 'hanna_quince', name = 'Hanna Quince', gender = 'she', maxhp = 180, ac = 28, dr = 2,
    desc = [[A round, brown woman like something kept through the winter in straw. She has a mallet, forty barrels and a crossbow, and she knows
        exactly where each of them is.]],
    attacks = blow('mallet', 'thumps', 'swings a bung mallet at', 8, 24),
    death = 'Hanna Quince falls against the barrels, and one of them starts to run.',
    greeting = '"It\'s twenty-two years OLD, it takes the skin off a table, and you\'re very welcome," says Hanna. "Or have you come about the PIGS, or '
        .. 'the WASPS? Or are you one of Marl\'s, with a QUESTION?"',
    answers = {
        { 'QUESTION', 'Hanna puts the mallet down.', clause = 'red_valley_quince' },
        { 'CARD', 'Hanna puts the mallet down.', clause = 'red_valley_quince' },
        { 'SUPPER', 'Hanna puts the mallet down.', clause = 'red_valley_quince' },
        { 'WASP', 'She holds up a jar. Something in it hits the lid.', clause = 'red_valley_quince_wasps' },
        { 'PIG', 'Hanna looks at her door. It has been a barn door, a cart and a pew, and it has been hit from outside.',
            clause = 'red_valley_quince_sow' },
        { 'OLD', '"Pressed that autumn. The best there ever was. Dry! It hadn\'t rained since hay harvest. You\'d have thought that the ground was brick."' },
        { 'RAIN', '"Who told you that? There wasn\'t a drop."' },
        { 'JACK', '"In the big perry pear, top of the wood. He\'s had my thimble, my buckles and a WIZARD\'s star. If it shines he\'ll come for it, and '
            .. 'if you\'re wearing it he\'ll come for you."' },
        { 'WIZARD', '"Stout. He went by here in the middle of the night, the wrong way, running, in his slippers."' },
    },
}

M.GARROW = person {
    id = 'ned_garrow', name = 'Ned Garrow', maxhp = 170, ac = 26, dr = 2,
    desc = [[An old potter with hands like roots, throwing a jug that he has thrown before. He finishes it, looks at it, and squashes it flat.]],
    attacks = blow('wire', 'takes a cutting wire to', 'whips a cutting wire at', 7, 22),
    death = 'Ned Garrow\'s wheel goes round, and round, and stops.',
    greeting = '"If you\'re here for pots, they\'ve LEFT," says Ned. "If it\'s about the DRAIN, I don\'t know anything about a drain."',
    answers = {
        { 'DRAIN', 'His foot comes off the treadle.', clause = 'red_valley_garrow' },
        { 'LEFT', '"I made a few men, to carry for me. Twenty years on your own, you make what you like. I only ever gave them the one IDEA. Carry it '
            .. 'there, put it down, come back for more." He looks out at the pit. "They\'ve had the pit out twice over."' },
        { 'IDEA', '"You write it on a bit of paper and put it in the mouth. My WIFE showed me. I ought to have written STOP on the back."' },
        { 'WIFE', 'He looks toward the kilns.', clause = 'red_valley_garrow_kiln' },
        { 'KILN', 'He looks toward the kilns.', clause = 'red_valley_garrow_kiln' },
        { 'SHARD', '"Green, was it? That\'s her glaze. Copper and ash, and something she wouldn\'t tell me."' },
    },
}

M.LISLE = person {
    id = 'corbet_lisle', name = 'Corbet Lisle', maxhp = 160, ac = 30, dr = 1,
    desc = [[A tall old man in a steward's black coat, brushed until there's more brush than coat. He keeps the lodge, and the gate, and the visitors'
        book. The last name in the book is the king's messenger's.]],
    attacks = blow('stick', 'strikes', 'raises a stick to', 6, 20),
    death = 'Corbet Lisle enters the time in the book, and puts down the pen.',
    greeting = '"Her ladyship isn\'t receiving," says the old man. "Name? And your BUSINESS?"',
    answers = {
        { 'BUSINESS', 'Lisle opens the visitors\' book, and doesn\'t dip the pen.', clause = 'red_valley_lisle' },
        { 'ORDER', 'Lisle closes the visitors\' book.', clause = 'red_valley_lisle' },
        { 'DAME', 'Lisle closes the visitors\' book.', clause = 'red_valley_lisle' },
        { 'SPOON', 'Lisle\'s eyebrows go up, both together.', clause = 'red_valley_lisle_silver' },
        { 'SILVER', 'Lisle\'s eyebrows go up, both together.', clause = 'red_valley_lisle_silver' },
        { 'CARD', '"I wrote them out. A hundred and one households. I handed them to the BOY to take round." He straightens the book. "I ought to have gone '
            .. 'myself. People came if I went myself."' },
        { 'BOY', '"He did as he was told. He said supper, and pie. That\'s what he\'d been told."' },
        { 'HOUSE', '"Mrs HARBOTTLE has the house in hand. I shouldn\'t disturb her. It\'s the evening of the supper, you see. It has been for some time."' },
        { 'HARBOTTLE', '"Forty years with the family. If she rings, they come. I\'d not let her ring."' },
        { 'ANSWER', 'Lisle turns back a good many pages.', clause = 'red_valley_answer_lisle' },
        { 'GARDEN', '"AMERY has let it get away from him. He was always too fond of it."' },
        { 'AMERY', '"By the roses. He passed on in the third winter, and I don\'t believe he\'s noticed."' },
    },
}

M.AMERY = person {
    id = 'amery', name = 'Amery', maxhp = 120,
    desc = [[An old gardener, kneeling by a rose bed with a trowel. The roses show through him, a little. He hasn't left any marks where he's
        kneeling.]],
    attacks = blow('trowel', 'pokes', 'pokes a trowel at', 4, 14),
    death = 'Amery goes out like breath off a window.',
    greeting = '"They want CUTTING back," says Amery, not looking round. "I keep saying to the boy."',
    answers = {
        { 'CUT', 'Amery sits back on his heels.', clause = 'red_valley_amery' },
        { 'ROSE', '"That\'s Hesper\'s Pride, the dark one. She GRAFTED it herself. There was a lady in the west who sent her the stock. They wrote to each '
            .. 'other about grafts for years. It\'s a thing you can say to somebody."' },
        { 'GRAFT', '"You cut two things and tie them up together in the dark, and you hope. It\'s mostly the hoping."' },
        { 'BULL', '"He was going to be a teapot."' },
    },
}

M.CRAKE = person {
    id = 'sib_crake', name = 'Sib Crake', gender = 'she', alignment = 'neutral', maxhp = 190, ac = 36, dr = 2,
    desc = [[A hard-faced woman with a coil of rope and a caged finch. She's robbed graves in four counties, and she has a rule about it, and the rule is
        that you don't go in where the finch won't.]],
    attacks = blow('spade', 'chops', 'swings a turf spade at', 9, 26),
    death = 'Sib Crake gets a hand to the cage and opens it before she falls.',
    greeting = '"This one\'s taken," says the woman, and then looks at you properly. "No. You\'re not trade. TORCS, is it, or have you come about the '
        .. 'FINCH?"',
    answers = {
        { 'TORC', 'Sib Crake rubs a thumb and finger together.', clause = 'red_valley_crake' },
        { 'FINCH', '"He goes in ahead, on a string. If he sings, I dig. He\'s sung in every barrow on this hill but the big one."' },
        { 'BIG', '"Two doors, one behind the other. The first is old, and it\'s been opened from inside. The second\'s only twenty-odd years old and it\'s got '
            .. 'a SEAL on it, and whoever\'s behind that one, she\'s holding it SHUT."' },
        { 'SEAL', '"Pear tree over a gate. I don\'t carry the right iron for it. Somebody at the house might."' },
        { 'SHUT', '"I put my ear to it. She was counting."' },
        { 'HORN', '"I heard it once. My knees went before I\'d told them. Best thing they ever did for me, it went over my head like a door."' },
    },
}

M.VAIL = person {
    id = 'dame_vail', name = 'Dame Hesper Vail', gender = 'she', level = 20, exp = 100, maxhp = 900, ac = 60, dr = 8, magicres = 150,
    desc = [[A small, upright woman in a good grey gown. She's sitting on the edge of a stone shelf with her back to the door, and leaning on it. You can
        see the wall through her, and what's written there. She has a nail in her hand.]],
    attacks = blow('nail', 'scratches', 'raises the nail to', 10, 30),
    death = 'Dame Vail puts the nail down. Behind her, the door creaks.',
    greeting = '"I can\'t get up," says the Dame. "If I do, he\'ll come through. You\'ll have to excuse me. Have you read my WALL?"',
    answers = {
        { 'WALL', 'She doesn\'t look at it. She doesn\'t have to.', clause = 'red_valley_vail' },
        { 'NAME', 'She doesn\'t look at the wall. She doesn\'t have to.', clause = 'red_valley_vail' },
        { 'WREN', 'She has gone very still.', clause = 'red_valley_vail' },
        { 'CHILD', 'She has gone very still.', clause = 'red_valley_vail' },
        { 'ORDER', '"He asked for a road to be shut, and not to be asked why. I\'d known him as a boy. He used to steal my pears." She turns the nail over. '
            .. '"I ought to have asked why."' },
        { 'KING', '"He was a kind boy, and he was frightened. It\'s a dreadful thing to put on a horse and send."' },
        { 'PELL', '"I told him that they were all at supper. It\'s the only lie I ever told a tradesman." She nearly smiles. "He\'d his slippers on."' },
        { 'SUPPER', '"I swore that I\'d tell nobody. So I told them there was pie."' },
        { 'HARL', '"He says that they\'re his, whoever\'s under this hill. I say that they\'re my tenants."' },
    },
}

return M
