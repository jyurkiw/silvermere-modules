-- The people of the mere (design/story.md). Each knows a piece of what happened, and most of them have it a little wrong. What they say about
-- their quests is story/*.lua, by the clause each answer names.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local person = sm.require('packs.sallow_mere.monsters.make').person

local M = {}

local function blow(name, verb, miss, min, max)
    return { { name = name, verb = verb, miss_verb = miss, pct = 100, accuracy = 95, min = min, max = max, energy = 500 } }
end

-- ---------------------------------------------------------------- Nan's Landing

M.NAN = person{
    id = 'nan_ferrier', name = 'Nan Ferrier', gender = 'she', maxhp = 320, ac = 45,
    desc = [[A long-boned woman of fifty in a man's oilskin. She has one hand on a bell rope and doesn't know it. Every so often she looks over your
        shoulder at the river, and back.]],
    attacks = blow('oar', 'clouts', 'swings an oar at', 12, 30),
    death = 'Nan Ferrier falls across the winch, and the rope runs out, and out.',
    greeting = '"You held on, then," says Nan Ferrier. "Most let go about the middle. I\'ll ring that BELL till somebody comes who\'ll do some WORK, '
        .. 'or till I drop. I\'ve soup, if it\'s only soup you want."',
    answers = {
        { 'BELL', 'Nan looks at the rope in her hand.', clause = 'sallow_mere_nan' },
        { 'WORK', 'Nan looks at you, and at what you\'re carrying.', clause = 'sallow_mere_nan' },
        { 'REEDS', 'Nan looks east.', clause = 'sallow_mere_nan' },
        { 'WAT', 'Nan doesn\'t say anything for a bit.', clause = 'sallow_mere_nan' },
        { 'NAMES', 'Nan sits down on the winch.', clause = 'sallow_mere_nan' },
        { 'LETTER', 'Nan wipes her hands down her coat.', clause = 'sallow_mere_nan_letter' },
        { 'POLE', 'Nan looks at the door behind her.', clause = 'sallow_mere_nan_pole' },
        { 'COAT', 'Nan looks at the door behind her.', clause = 'sallow_mere_nan_coat' },
        { 'LAMP', 'Nan looks at the door behind her.', clause = 'sallow_mere_nan_lamp' },
        { 'FERRY', '"She\'s under your feet, in the middle. Forty oaks, she was. My brother WAT built her, and he sank her on a Friday, with his chain of '
            .. 'office on. You can stand on the roof."' },
        { 'SALLOW', '"Four hundred and eleven. It was the 28th. I\'d gone over the river to a lying-in, that\'s why there\'s me." She pulls the rope. '
            .. 'It\'s only a small bell, close to. "The rest is WAT\'s business."' },
        { 'KING', '"He wanted the ROAD shut. There was a letter, with a crown on it. WAT read it four times and put it in his boot."' },
        { 'ROAD', '"It went through Sallow and out the other side. It still does, I suppose. You\'d want to go when the water\'s down."' },
        { 'WATER', '"She breathes. She\'s out twice as long as she\'s in. There\'s a POST by the steps with nicks on it, and that\'s all the clock '
            .. 'you\'ll get."' },
        { 'DAVY', '"My husband. He went north with the marshal, to work the boats, the spring before. There\'s been no post."' },
    },
}

M.HESTER = person{
    id = 'hester_rudd', name = 'Hester Rudd', gender = 'she',
    desc = [[A round, pink, cheerful woman with her sleeves pinned up. There's a leech on each forearm, and she's talking to one of them.]],
    death = 'Hester Rudd says "Oh, now," and goes down among the jars.',
    greeting = '"In you come, mind the jars," says Hester Rudd. "BUY HEALING, and I\'ll have you mended while you count to ten. It\'s the LEECHES. '
        .. 'They\'re wonderful. I\'m nearly out."',
    answers = {
        { 'LEECH', 'Hester\'s face lights up.', clause = 'sallow_mere_hester' },
        { 'FEVER', '"Off the wels, that is, and the clouds of midge. Silas keeps a bottle for it. I\'d have it by me, past the reeds."' },
        { 'ABBEY', '"They were spared, weren\'t they? The water stopped at the door. It was all that praying." She sounds as if she\'s heard '
            .. 'somebody say so, and wasn\'t sure."' },
    },
}

M.BARNABY = person{
    id = 'barnaby_tench', name = 'Barnaby Tench', maxhp = 240,
    desc = [[A big soft man in a very clean apron. He kept the Three Eels in Sallow, on the square. He was over here that night, with a cart, to see
        a man about some beer.]],
    death = 'Barnaby Tench looks at his apron, and is sorry about it.',
    greeting = '"Boots off," says Barnaby Tench. "It\'s the only rule. You can sit by the fire as long as you like, and REST, and there\'s no '
        .. 'charge, because there\'s nobody left to bank it for. I\'d be quits with the world if I had that BOX."',
    answers = {
        { 'BOX', 'Barnaby puts down the cloth.', clause = 'sallow_mere_barnaby' },
        { 'EELS', '"The Three Eels. Forty foot of bar, in one piece. I\'ve heard there\'s still beer in the cellar. I\'ve heard who drinks it."' },
        { 'BEER', '"I was over here about some beer. It wasn\'t even good beer. I\'ve gone over it a good deal."' },
        { 'KING', '"It was the fish. The king wanted the whole river for salmon. I had it from a drayman." He wipes the same place again. "It\'d be '
            .. 'something, if it was the fish."' },
    },
}

M.SILAS = person{
    id = 'silas_wherry', name = 'Silas Wherry',
    desc = [[A small man in three waistcoats, all from different drownings. He weighs a spoon in his hand, and names a price, and then looks at it.]],
    death = 'Silas Wherry has left everything to himself.',
    greeting = '"If it\'s been under water, I\'ll have it," says Silas Wherry. "LIST, BUY, SELL. I don\'t ask whose it was. I used to, and I used to know."',
    answers = {
        { 'SPOONS', '"Off the MUDLARKS, mostly. They go in at low water, up to the elbow. Everybody in Sallow had good spoons. I\'ve never understood it."' },
        { 'MUDLARK', '"Some of them come over from Fourways, for the wrecks. Some I went to school with. They\'ve got so they\'d put you in and look '
            .. 'for you after."' },
        { 'SLATES', '"There\'s a man on the roofs, name of Gull, sells better than I do, and he can. He doesn\'t pay for the walk."' },
    },
}

-- ---------------------------------------------------------------- the reeds

M.JORY = person{
    id = 'jory_sedge', name = 'Jory Sedge', maxhp = 240,
    desc = [[A reed-cutter, brown as his reeds, and thin with being out all night. He's sitting with his back to the east and his hat pulled down. He
        asks you to stand between him and the lights.]],
    attacks = blow('hook', 'hooks', 'swings a reed-hook at', 10, 26),
    death = 'Jory Sedge\'s hat comes off, and he looks at the lights, and smiles.',
    greeting = '"Say something," says Jory Sedge. "Say something they wouldn\'t say. All right. You\'re real. Did NAN send you? Sit where I can\'t see '
        .. 'the LIGHTS."',
    answers = {
        { 'NAN', 'Jory feels for his hat, and it\'s on.', clause = 'sallow_mere_jory' },
        { 'LIGHTS', 'Jory won\'t turn round.', clause = 'sallow_mere_jory' },
        { 'STILTS', 'Jory points with his thumb, over his shoulder.', clause = 'sallow_mere_jory' },
        { 'EFTS', '"They were here before us. They count in sixes and they don\'t like being asked. There\'s an OLD one, north side, that\'ll talk. '
            .. 'I sold him a hat."' },
        { 'TRACK', '"White stones is the track. It\'s got white stones on it because I put them there. If there\'s a lantern and no stones, that\'s not '
            .. 'a track."' },
    },
}

M.SPOT = person{
    id = 'old_six_spot', name = 'Old Six-Spot', alignment = 'neutral', maxhp = 260, ac = 45,
    desc = [[An eft, tall as you, grey with age, with six orange spots down his chest and a straw hat on over his crest. He sits up to the waist in the
        water, for his joints.]],
    attacks = blow('spear', 'jabs', 'jabs at', 12, 28),
    death = 'Old Six-Spot lies back in the water, and the hat goes on by itself.',
    greeting = 'The old eft counts your fingers, and is polite about it. "Sit," he says. "One, two, sit. I have the EGGS on my mind. You are not who '
        .. 'gave us the LAKE?"',
    answers = {
        { 'EGGS', 'Old Six-Spot shuts one pair of eyelids, and then the other.', clause = 'sallow_mere_spot' },
        { 'LAKE', '"We had a ditch. Six sixes of us in a ditch. One morning, a lake! We\'ve sent to ask whom to thank. The YOUNG ones say that you want '
            .. 'it back, and so they carry spears. I say, who\'d ask for a present back?"' },
        { 'YOUNG', '"They\'ll spear you. Spear them. It\'s how they learn. But not the CALLERS, if you can help it. Well. You can\'t help it."' },
        { 'CALLER', '"She sings to what\'s in the deep place. It likes to be sung to. If it isn\'t, it comes up to find out why."' },
        { 'BELL', '"When the big bell goes the drowned ones walk by here to the landing, with money in their hands. The lights try to have them. It isn\'t '
            .. 'kind. We throw stones at the lights."' },
        { 'WHEEL', '"There\'s a man under the water who opens and shuts it. All day, all night. I\'ve listened to him since I was so long. He\'s very sad '
            .. 'and very regular."' },
    },
}

-- ---------------------------------------------------------------- the Stilts

M.GAMMER = person{
    id = 'gammer_hasp', name = 'Gammer Hasp', gender = 'she', maxhp = 260,
    desc = [[A tiny old woman in a chair with its feet nailed down. There's an eel spear across her knees. When the boards move she lifts one finger, and
        everybody in the room stops talking until they've stopped.]],
    attacks = blow('spear', 'spears', 'jabs an eel spear at', 14, 32),
    death = 'Gammer Hasp lifts one finger.',
    greeting = '"Walk soft," says Gammer Hasp. "She\'s asleep. If JORY\'s sent you, he took his time. I\'m the head of the Stilts, because I sat down '
        .. 'first. We\'ve work, and there\'s one or two of us that need TELLING things."',
    answers = {
        { 'JORY', 'Gammer Hasp puts her head on one side.', clause = 'sallow_mere_gammer' },
        { 'WICK', 'Gammer Hasp puts her head on one side.', clause = 'sallow_mere_gammer' },
        { 'DOWAGER', 'Gammer Hasp lifts one finger, and listens to the floor.', clause = 'sallow_mere_gammer' },
        { 'DRAVITT', 'Gammer Hasp spits through a gap in the boards.', clause = 'sallow_mere_gammer' },
        { 'BELL', 'Gammer Hasp doesn\'t look at the window.', clause = 'sallow_mere_gammer' },
        { 'STILTS', '"There were thirty-one of us out on the eel boats that night. Thirty-one, out of all that. We tied the boats together, and then we put '
            .. 'posts under them. We\'d none of us stand on ground now if you paid us."' },
        { 'WAT', '"He did it for gold. There was a CHEST of it, my sister saw it go by the bakery. I hope he\'s enjoying it."' },
        { 'SISTER', '"Ann. She\'d the bakery, on Moot Street. She\'d been baking since noon, that last day, and wouldn\'t say who for. All those loaves."' },
        { 'BOAT', '"There\'s a punt at each end of us. You\'ll only float her when the mere\'s IN. When it\'s out you can walk, to some places. It evens up."' },
    },
}

M.PERRIN = person{
    id = 'perrin_withy', name = 'Perrin Withy',
    desc = [[A young man with a mouth full of copper nails. He has a boat upside down on trestles, and is putting back a plank that something has bitten
        through.]],
    death = 'Perrin Withy swallows a nail.',
    greeting = '"Mmf," says Perrin Withy, and takes out the nails. "Everything on that wall\'s for sale. LIST, BUY. If you\'re going round by the posts, '
        .. 'would you look at my TRAPS?"',
    answers = {
        { 'TRAP', 'Perrin counts on his fingers, with a nail in each.', clause = 'sallow_mere_perrin' },
        { 'BITE', '"That? That\'s her. She was only turning round."' },
        { 'BOAT', '"I\'ve built nine. We\'ve got two."' },
    },
}

M.MINNOW = person{
    id = 'minnow', name = 'Minnow', gender = 'she', maxhp = 90,
    desc = [[A girl of about nine, brown and quick, with ink on her nose. She's lying on her stomach with her arm through a gap in the boards, letting something
        go.]],
    attacks = blow('foot', 'kicks', 'kicks at', 1, 4),
    death = 'You did that. It\'s very quiet on the Stilts.',
    greeting = '"Shh," says Minnow. "There goes another one. That\'s a hundred and six. Have you come from where the BOATS go?"',
    answers = {
        { 'BOAT', 'Minnow gets up on her elbows.', clause = 'sallow_mere_minnow' },
        { 'GAMMER', '"She\'s my gran. She\'s everybody\'s gran. She says that there isn\'t anybody else, but where does the tea come from?"' },
        { 'PIP', '"Who\'s Pip? Is he somebody? How old is he? What does he live on?"' },
    },
}

-- ---------------------------------------------------------------- the Holms

M.ENSIGN = person{
    id = 'ensign_hallow', name = 'Ensign Hallow', maxhp = 220,
    desc = [[A young officer of the royal army, in half a uniform, chained by the ankle to a tea chest. He's shaved. You can't think with what. He gets up when
        you come in.]],
    attacks = blow('chain', 'swings a chain into', 'swings a chain at', 10, 26),
    death = 'Ensign Hallow falls at attention.',
    greeting = '"Philip Hallow, quartermaster\'s ensign, the camp on the old trade road," he says. "I came about some ARROWS. I\'d get up, but I have. I '
        .. 'could go whenever I liked, you know, it\'s only a chain. I haven\'t FINISHED."',
    answers = {
        { 'ARROWS', 'Ensign Hallow takes out a pencil half an inch long.', clause = 'sallow_mere_ensign' },
        { 'FINISHED', 'Ensign Hallow takes out a pencil half an inch long.', clause = 'sallow_mere_ensign' },
        { 'CHAIN', '"It has been very useful. Nobody\'s careful what they say to a man on a chain."' },
        { 'DRAVITT', '"She brings me my dinner herself. I believe she\'s sorry for me. She\'s sold eleven thousand arrows, and she cuts up my meat."' },
        { 'BELL', '"There\'s an iron bell-tongue in the next cellar, as long as I am. They tie the boats to it. Did they not know what it was?"' },
    },
}

M.AGNES = person{
    id = 'agnes_lamp', name = 'Agnes', gender = 'she',
    desc = [[An old woman in a man's nightcap, on a rock, with a lantern. She trims it, and holds it up, and swings it three times, and trims it.]],
    attacks = blow('stick', 'whacks', 'swings a stick at', 6, 18),
    death = 'Agnes puts the lantern down first, carefully, where it can be seen.',
    greeting = '"Did you come by my LIGHT?" says Agnes. "You did? This one? Oh, good. That\'s one, then."',
    answers = {
        { 'LIGHT', 'Agnes holds it up, and has a look at you by it.', clause = 'sallow_mere_agnes' },
        { 'ONE', '"I was asleep, that night. My light was out. There was a boat, with people in it, and they\'d nothing to steer by. I found the boat."' },
        { 'BOAT', '"Eleven. I don\'t want to tell you about the boat."' },
    },
}

-- ---------------------------------------------------------------- the roofs, and the streets under them

M.PIP = person{
    id = 'pip_highwater', name = 'Pip Highwater', maxhp = 240, ac = 50,
    desc = [[A young man with very long toes, sitting on a chimney pot with a boathook over his knees. He was born on the ridge of the moot hall, at about two in
        the morning, twenty-two years ago. He's never stood on the ground.]],
    attacks = blow('hook', 'hooks', 'swings a boathook at', 12, 30),
    death = 'Pip Highwater slides down the slates, and goes in with hardly a splash.',
    greeting = '"Mind the edge," says Pip Highwater. "You\'ve got ground-feet, I can hear them. If it\'s about the BELL, that isn\'t me. If it\'s about the TOWN, '
        .. 'it\'s downstairs."',
    answers = {
        { 'BELL', 'Pip looks across the roofs at the moot hall.', clause = 'sallow_mere_pip' },
        { 'TOWN', 'Pip looks down the chimney.', clause = 'sallow_mere_pip' },
        { 'BOOK', 'Pip looks down the chimney.', clause = 'sallow_mere_pip' },
        { 'ABBOT', 'Pip looks north, where the light is.', clause = 'sallow_mere_pip' },
        { 'MOTHER', 'Pip turns the boathook over and over.', clause = 'sallow_mere_pip_mother' },
        { 'GULL', '"The big one? She\'s only got the one trick," says Pip. "I was nine. I lived under that BELL for a week."' },
        { 'GROUND', '"Is it true that it doesn\'t move at all? How do you know that you\'re awake?"' },
        { 'DOWNSTAIRS', '"I don\'t go. They\'re people, and I don\'t know what to say to them. The BELLMAN goes round. He\'s got a word he likes to hear, about '
            .. 'what time it is. They say you just look at the CLOCK."' },
        { 'CLOCK', '"On the moot hall. It stopped. It\'s right once a night."' },
        { 'BELLMAN', '"All\'s well, he says. Every hour. He\'s never been right yet."' },
        { 'STAIRS', '"The Eels has a stair, and there\'s one in the school, and the loft in Tanner\'s Row. When it\'s coming up, use them. The chimneys work '
            .. 'as well, but it\'s hard on your hat."' },
        { 'GULL', '"He sells people their own spoons. I like him. He came up here for a week, nine years ago."' },
    },
}

M.GULL = person{
    id = 'jonas_gull', name = 'Jonas Gull',
    desc = [[A man with a sharp nose and a rope round his middle, and the other end of it round a chimney. Everything he sells is tied to something.]],
    death = 'Jonas Gull runs out of rope.',
    greeting = '"High quality," says Jonas Gull. "High prices. You\'ll laugh, when you think about it. LIST, BUY, SELL. Don\'t lean on anything."',
    answers = {
        { 'ROPE', '"Nine years, I\'ve had it on. I sleep in it. I\'m not like PIP."' },
        { 'PIP', '"He keeps the thieves off me, and I tell him about cows. He doesn\'t believe in cows."' },
        { 'THIEVES', '"They take the lead, and then the roof goes, and it\'s one less place to stand. They\'re not thinkers."' },
    },
}

M.CRANE = person{
    id = 'mistress_crane', name = 'Mistress Crane', gender = 'she', undead = true, level = 20, maxhp = 300,
    desc = [[A thin, upright woman with her hair pinned up, and a pointer. She's quite transparent. There's weed in her cuffs, and she has tucked it in. She's looking at
        your boots, and at the floor, and at your boots.]],
    attacks = blow('pointer', 'raps', 'raps at', 14, 34),
    death = 'Mistress Crane says "Quietly," and is gone, and none of the children makes a sound.',
    greeting = '"You\'re late," says Mistress Crane, "but you\'ve come, and I shall put that down. Sit. We were just doing the ROLL. I can\'t let them go HOME till '
        .. 'it\'s been called. That\'s the rule."',
    answers = {
        { 'ROLL', 'Mistress Crane opens a book that isn\'t there.', clause = 'sallow_mere_crane' },
        { 'HOME', 'Mistress Crane opens a book that isn\'t there.', clause = 'sallow_mere_crane' },
        { 'SCHOOL', '"I brought them here when the water came under the doors. It has an upstairs. I had them all by the hand, in twos. It was a very good '
            .. 'upstairs," says Mistress Crane. "It wasn\'t high enough."' },
        { 'CART', '"There were to be carts at dusk. I had them all in their coats. We sang."' },
    },
}

-- ---------------------------------------------------------------- the abbey, and the works

M.OSWIN = person{
    id = 'brother_oswin', name = 'Brother Oswin', maxhp = 240,
    desc = [[An old monk with a brown face and a broken nose. He's the only thing here that's warm. He sits with his back against the inside of a door and one hand flat
        on it.]],
    attacks = blow('staff', 'strikes', 'swings a staff at', 12, 30),
    death = 'Brother Oswin keeps his hand on the door.',
    greeting = '"I was porter," says Brother Oswin. "I\'d know a knock from inside or out. Yours was out. Come in and be warm. Have you brought '
        .. 'the BOOK? No? Then I\'ll tell you about the DOOR, and you can go away again if you like."',
    answers = {
        { 'BOOK', 'Brother Oswin holds out both hands for it.', clause = 'sallow_mere_oswin' },
        { 'ABBOT', 'Brother Oswin doesn\'t take his hand off the door.', clause = 'sallow_mere_oswin' },
        { 'SLUICE', 'Brother Oswin cocks his head. You can hear it from here, when he stops talking.', clause = 'sallow_mere_oswin' },
        { 'DOOR', 'Brother Oswin pats it, as you\'d pat a horse.', clause = 'sallow_mere_oswin_door' },
        { 'BROTHERS', '"They were hungry, by the third winter. There was a great deal of tallow. I don\'t eat it. I fish." He shows you the line. It goes out by '
            .. 'the keyhole.' },
        { 'LIGHT', '"The Long Light. It turned, and you could see it from Fourways. Father Abbot has it turned inward now. When it comes round the brothers '
            .. 'cover their EYES. You\'ll see them on the wall, in the paintings. So should you."' },
        { 'KNOCK', '"They knocked till about four. I could tell you every one. There was a man who only knocked twice, and said that he was sorry to be a '
            .. 'trouble."' },
    },
}

M.ADAM = person{
    id = 'adam_cogg', name = 'Adam Cogg', undead = true, level = 20, maxhp = 320, ac = 45,
    desc = [[A broad man in a leather cap, a little thin at the edges, with a pencil behind each ear. He built all this. He was under it, with a grease pot, when it was
        opened. He says that it went like silk.]],
    attacks = blow('mallet', 'thumps', 'swings a mallet at', 16, 38),
    death = 'Adam Cogg says "Mind the," and doesn\'t finish.',
    greeting = '"Don\'t touch that," says Adam Cogg. "Nor that. You can touch that, it\'s a chair. Are you here about the NOISE? It\'s number two GATE. It\'s '
        .. 'always number two gate."',
    answers = {
        { 'NOISE', 'Adam Cogg feels the wall with the flat of his hand.', clause = 'sallow_mere_adam' },
        { 'WAT', 'Adam Cogg takes both pencils down, and puts them back.', clause = 'sallow_mere_adam' },
        { 'KEY', 'Adam Cogg feels the wall with the flat of his hand.', clause = 'sallow_mere_adam' },
        { 'PIN', 'Adam Cogg looks at three holes in a beam.', clause = 'sallow_mere_adam_pins' },
        { 'GATE', '"There\'s three GATES. One, two and three. Shut the lot and the river stays in the river. But he will keep opening them."' },
        { 'SILK', '"Like silk. I heard it go. I\'d just time to be pleased."' },
        { 'OAK', '"That\'s all Shut Wood oak, the ferry\'s and the gates\'. Forty trees. The old lady there made him ask every one by name, and he ran out '
            .. 'and started on his cousins."' },
        { 'WHEEL', '"It takes two to stop that wheel, one at each WINDLASS, east and west. I built it so that no one man could drown a town. He\'s been '
            .. 'managing."' },
        { 'WINDLASS', '"East side and west side of the pit. HEAVE on it, and the water goes down. It\'s only a matter of there being somebody there."' },
    },
}

M.WAT = person{
    id = 'wat_at_rest', name = 'Wat Sallow', undead = true, level = 25, maxhp = 400,
    desc = [[He's only a man of sixty in a wet coat, sitting on the edge of a wheel pit with his hands open on his knees. They won't quite close. He looks up when you
        come near, and past you, to see who's with you.]],
    attacks = blow('hand', 'pushes', 'pushes at', 1, 6),
    death = 'Wat Sallow lies down, as if he\'d been waiting for somebody to say that he might.',
    greeting = '"Is that all of you?" says Wat Sallow. "Did they get to the abbey? I heard the BELL, so I knew that they were out. Have you got the list? '
        .. 'Somebody\'d have a list. Would you READ it to me?"',
    answers = {
        { 'BELL', '"The moot bell. When it goes they\'re out, that\'s what we said. It went, and I opened." He looks at his hands. "It wasn\'t Nan\'s. '
            .. 'I\'d know Nan\'s. I couldn\'t hear it, up here. I wish that I had."' },
        { 'NAN', '"Is she still ringing? In this? She\'ll catch her death."' },
        { 'READ', '"The town\'s book," says Wat Sallow. "They\'re all in it. I\'d like to hear them all. I\'ll stop if I hear them all."' },
        { 'LIST', '"The town\'s book," says Wat Sallow. "They\'re all in it. I\'d like to hear them all. I\'ll stop if I hear them all."' },
        { 'KING', '"He wrote that there was time," says Wat Sallow.' },
    },
}

return M
