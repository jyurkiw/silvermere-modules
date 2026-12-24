-- The people of the Fells (design/story.md has who believes what, and which of it's wrong). The quests they give are story/'s: an answer
-- with a `clause` says its own line first, and then the story has the word.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local person = sm.require('packs.high_fells.monsters.make').person

local function blow(verb, miss, min, max)
    return { { name = 'blow', verb = verb, miss_verb = miss, pct = 100, accuracy = 100, min = min, max = max, energy = 500 } }
end

-- ---------------------------------------------------------------- the shelf, on the near side

person{ id = 'dagna_deepdelve', name = 'Dagna Deepdelve', gender = 'she', maxhp = 600, ac = 55, dr = 6,
    desc = [[A dwarf of twenty-eight with small hands, a hard head and a rope burn on every finger. There's chalk behind her ear. She's looking at the far side. She's always got one eye on it.]],
    attacks = blow('swings a winch handle into', 'swings a winch handle at', 24, 60),
    death = 'Dagna Deepdelve sits down with her back against stone thirty-six, and pats it.',
    greeting = '"Mind the edge," says Dagna. "It\'s been known to go. I\'ve WORK, if you don\'t mind heights. I don\'t suppose you know anything about ARCHES? '
        .. 'No. Ask me about the BRIDGE, then, or the CHAIR, or the far SIDE."',
    answers = {
        { 'WORK', 'Dagna puts the brake on, and tests it, and tests it again.', clause = 'high_fells_dagna' },
        { 'STONE', 'Dagna runs her eye along the row.', clause = 'high_fells_dagna' },
        { 'PIN', 'Dagna holds up a finger and thumb, about so far apart.', clause = 'high_fells_dagna_pin' },
        { 'LETTER', 'Dagna wipes her hands on her apron, back and front.', clause = 'high_fells_letter' },
        { 'BRIDGE', '"One arch. Forty-one stones, and no mortar. It was the best thing anybody ever built, and my GRANDMOTHER built it. Then she dropped it in the river, with her '
            .. 'on it." She blows her nose. "That\'s what they say. I\'ve been getting it out again."' },
        { 'GRANDMOTHER', '"Brunna Deepdelve. Engineer to the HOLD. There were GIANTS coming over, that\'s what the king told everybody, and she dropped it so as they couldn\'t. She '
            .. 'was the last one across, only she didn\'t get across."' },
        { 'GIANT', '"Well, somebody was coming over. You don\'t knock down a bridge for nothing. I was six. My father wouldn\'t have her name said."' },
        { 'HOLD', '"Underfell. I was born in it. There were three hundred and eleven of us, and my father and I were this side with the grain carts, that night. I\'ve lit a lamp here '
            .. 'every evening since I was nine. Nobody\'s ever lit one back."' },
        { 'ARCH', '"An arch never sleeps, that\'s what she used to say. All the stones are trying to fall down, and they get in one another\'s way. It\'s very like a family."' },
        { 'CHAIR', '"It goes down, and it comes up. You SIT in it, and I turn the handle. RING when you want fetching. It doesn\'t go across. For that I\'d want a LINE on the far '
            .. 'stump, and nobody to tie it."' },
        { 'LINE', '"I shot one over, once, with a bow. It came back with a note from a man called Tollen, to say that I owed him twopence."' },
        { 'SIDE', '"There\'s a tollhouse still, with people in it. There was a masons\' LADDER up the far wall, in the old days. It went up into the rock when nobody was using it. '
            .. 'Grandmother didn\'t like a thing left hanging about."' },
        { 'LADDER', '"I had one like it here. You PULL and it comes down, and there\'s a lump of rock goes up. It\'s only weights. Everything\'s only weights."' },
        { 'GOAT', '"He goes down on his own feet, round by the ledge, and he comes back for his supper. I\'ve seen people CLIMB after him. When the wind\'s up it\'s that or nothing."' },
        { 'ANSWER', 'Dagna stops the handle.', clause = 'high_fells_answer_dagna' },
    } }

person{ id = 'corm_haddow', name = 'Corm Haddow', maxhp = 260,
    desc = [[A long, sad man in a leather apron, with curved needles down the front of it in order of size. He was a sailmaker. He can sew anything that'll keep still, and most things that won't.]],
    attacks = blow('stabs a sail needle into', 'jabs a sail needle at', 12, 30),
    death = 'Corm Haddow looks at the edges of the wound, and shakes his head at the workmanship.',
    greeting = '"Sit on the barrel," says Corm. "Is it cut, or crushed? If you FELL, I don\'t want to hear how far. They always say."',
    answers = {
        { 'FELL', '"The last one bounced. He was very interesting about it."' },
        { 'CUT', '"I do herringbone, or I do a flat seam. The flat seam\'s neater. It\'ll be five coppers more, and nobody\'s ever paid it."' },
        { 'CRUSH', '"That\'ll be a TROLL. They\'re only after a roof, poor souls. You were standing up, and they took you for one."' },
        { 'TROLL', '"Cut one, and it closes. My grandmother did it with a hot iron, after. I\'ve said that to people, and they\'ve said oh yes, and gone down with a sword."' },
        { 'DAGNA', '"She was here when I came, and I\'ve been here eleven years. She was up to stone twenty."' },
    } }

person{ id = 'gully', name = 'Gully',
    desc = [[A boy of about fifteen, brown as a nut, sitting on the stores with his legs over the edge. He sells what's under him. He's watching a cloud, the way that you'd watch a dog.]],
    attacks = blow('bites', 'snaps at', 8, 20),
    death = 'Gully says something about the wind.',
    greeting = '"Rope, lamps and biscuit," says Gully. "And I do the WEATHER. That\'s free."',
    answers = {
        { 'WEATHER', '"There\'s wind, and there\'s STORMS. Wind\'s all right. It only wants to push you. When there\'s a storm on she won\'t turn the chair for anybody."' },
        { 'STORM', '"My dad says somebody SINGS them in, up at the stones. If you could get her to stop you\'d have a nice day. My dad fell off."' },
        { 'SING', '"You hear it first in your teeth."' },
        { 'BIRD', '"When they all stop at once, that isn\'t weather." He looks at his feet for a bit. "I don\'t do that one. You could ask on the other side."' },
        { 'ROPE', '"It\'s good rope. It\'s all ends. That\'s what you get, when people fall off."' },
    } }

-- ---------------------------------------------------------------- the tollhouse, on the far side

person{ id = 'rafe_tollen', name = 'Rafe Tollen', maxhp = 400, ac = 50,
    desc = [[A square old man in the king's blue, gone green, with a brass badge that says TOLL. He's got a pike and a cash box. He's taken no money for twenty-two years, and he can tell you how much.]],
    attacks = blow('hits with a toll pike and fines', 'swings a toll pike at', 20, 48),
    death = 'Rafe Tollen falls across the gate, and it\'s shut.',
    greeting = '"Twopence a leg," says Rafe Tollen. "How did YOU get here? There\'s no bridge. If you came by the river I\'ll have to look it up." He looks as if he\'d like to. '
        .. '"There\'s WORK, meanwhile, for anybody who\'s staying."',
    answers = {
        { 'WORK', 'Rafe shuts the cash box and puts his hand flat on the lid.', clause = 'high_fells_rafe' },
        { 'TOLL', '"King\'s ordinance. Twopence a leg, foot or hoof, and nothing for a dog. There were a hundred carts a week. I\'ve got the last day\'s takings here. I\'m not going to '
            .. 'spend it. It\'s the KING\'S."' },
        { 'BRIDGE', '"The TRAITOR did it. I saw her. I was stood where you are."' },
        { 'TRAITOR', '"Deepdelve. She walked out to the middle with a mallet. I said, evening, Mistress Brunna. She said, evening, Rafe, are you clear? And I was, and she went under, and '
            .. 'there was one knock. One! And she walked back to THIS side, and it all went down behind her, like a pack of cards. She\'d sold it to the giants. There was a PAPER about it."' },
        { 'BRUNNA', '"We don\'t say it here. She gave my girl a wooden horse."' },
        { 'PAPER', '"The king\'s man nailed one up on the other stump, and read it out across, very loud. TRAITOR, he said. Then he went off. He never asked if we were all right for flour."' },
        { 'KING', '"He\'ll be wondering where his money is," says Rafe.' },
        { 'GIANT', '"They never troubled us before. They\'d their RENT off the hold, and they stopped at home. Now it\'s cows, and gates. It\'s the gates that I mind."' },
        { 'RENT', '"I never knew what it was. Three carts went up every midwinter with a cloth on. You could smell cheese."' },
        { 'ANSWER', 'Rafe stands up.', clause = 'high_fells_answer_rafe' },
    } }

person{ id = 'sister_wenna', name = 'Sister Wenna', gender = 'she', maxhp = 260, magicres = 90,
    desc = [[A small brisk woman in a grey veil that has been on fire at least twice. She was on her way to bless a well, twenty-two years ago. She's got very good at burns.]],
    attacks = blow('slaps', 'aims a slap at', 8, 22),
    death = 'Sister Wenna tells you to keep it dry, and to come back if it weeps.',
    greeting = '"Don\'t touch it," says Sister Wenna, "whatever it is. Let me look. I do cuts and breaks, and BURNS I\'ll do in my sleep. I\'m short of SALVE."',
    answers = {
        { 'SALVE', 'Wenna turns a jar upside down, and waits.', clause = 'high_fells_wenna' },
        { 'BURN', '"The little drakes spit. That\'s nothing, that\'s a splash. If it\'s in a straight LINE, and you\'ve no hair, I\'d want to sit down first."' },
        { 'LINE', '"There are some things," says Wenna, "that we don\'t talk about after dark. Or before it, much." She does up a bandage. "You LIE DOWN, in a wet place. '
            .. 'That\'s all. You lie down, and you think about something small."' },
        { 'WELL', '"It\'ll have blessed itself, by now."' },
    } }

person{ id = 'jess_stote', name = 'Jess Stote', gender = 'she',
    desc = [[A lean woman with a cart that has no wheels on it any more. She has a price for everything, and she looks at you first, and then does the sum again.]],
    attacks = blow('clips', 'swings a tin tray at', 10, 28),
    death = 'Jess Stote says that she\'ll call it quits.',
    greeting = '"I BUY anything," says Jess Stote, "and I sell what\'s good. It\'s all off the hill, or out of it. The mail\'s DWARF work. I\'ve hammered the dents out, and I don\'t ask '
        .. 'which way they went."',
    answers = {
        { 'BUY', '"Buckles, horn, hides, silver. I\'ve got a man who takes giants\' buckles for barrel hoops. I haven\'t seen him for twenty-two years. He\'ll be glad."' },
        { 'DWARF', '"There\'s a HOLD up there, past the cliffs, as big as a town. They used to come down of a Friday. Then they stopped coming. Nobody went up to ask. You say that you '
            .. 'will, and then it\'s years."' },
        { 'HOLD', '"Fell STEEL, that\'s what you\'d want out of it. It doesn\'t rust, and it doesn\'t chip. They poured the last of it the winter that the bridge went."' },
        { 'STEEL', 'Jess Stote stops doing sums.', clause = 'high_fells_jess' },
    } }

person{ id = 'colm_drover', name = 'Colm Garrick', maxhp = 380, ac = 45,
    desc = [[He came over with ninety head of cattle on the last day of the bridge, to sell them on the Friday. He's got forty-one. He knows each of them by name, and he doesn't care to talk about the others.]],
    attacks = blow('whacks', 'swings a drover\'s stick at', 16, 44),
    death = 'Colm Garrick falls down among the cows, and they stand round him.',
    greeting = '"Shh," says Colm. "Listen." You listen. "No," he says. "It\'s only Primrose. I thought that it was a LIFTING. There\'s BOUNTY on the big ones, if you want it."',
    answers = {
        { 'LIFTING', '"They come down the drove road, at night, a dozen or so, with sacking on their boots. They think that\'s quiet! They\'ll take three or four beasts under each arm. If '
            .. 'there\'s somebody in the road, they\'ll stop for that. It hurts, stopping them."' },
        { 'BOUNTY', 'Colm looks up the hill.', clause = 'high_fells_colm' },
        { 'BUCKLE', 'Colm looks up the hill.', clause = 'high_fells_colm' },
        { 'COW', '"Primrose, Daisy, Duchess, Marigold, the other Daisy," says Colm. He\'d go on.' },
        { 'ODD', '"There\'s one of them all right. He\'s a little one, up by the drove. He brought back Buttercup. He\'d put a ribbon on her."' },
    } }

person{ id = 'annis_tollen', name = 'Annis Tollen', gender = 'she',
    desc = [[Rafe's daughter keeps the bunkhouse. She was eight when the bridge fell. She's got a wooden horse on the shelf over the stove, with its face to the wall.]],
    attacks = blow('sweeps', 'swings a broom at', 8, 24),
    death = 'Annis Tollen puts out a hand and turns the horse round.',
    greeting = '"Boots off," says Annis. "Any bed that hasn\'t got somebody in it. Dad\'ll tell you that it\'s twopence. It isn\'t. Don\'t ask him about the HORSE."',
    answers = {
        { 'HORSE', '"SHE made it. The engineer. The legs go, look. She went by here that night, after, straight past the window, with a great iron pin on her shoulder, like a spade. She was '
            .. 'crying, and she stopped, and she said, it\'s all right, Annis, it comes apart so that it goes together." She turns it round, and back again. "I told Dad. He said I\'d '
            .. 'dreamed it."' },
        { 'PIN', '"As long as your arm. She took it UP the hill. If you\'d sold a bridge, you\'d go the other way."' },
        { 'BED', '"There\'s a draught in the end one. It\'s where the end was."' },
    } }

-- ---------------------------------------------------------------- the hill

person{ id = 'odd', name = 'Odd', maxhp = 900, ac = 50, dr = 6,
    desc = [[He's nine feet tall, and he's twenty, so that's all he's going to be. The other giants call him that to his face. He's in a hat made from a beehive, and he's knitting.]],
    attacks = blow('pats, much too hard,', 'takes a swing at', 30, 80),
    death = 'Odd falls down very carefully, so as not to land on anybody.',
    greeting = '"HELLO," says Odd. He tries again, a good deal quieter. "Hello. You\'re little! Nobody\'s ever littler. Do you want some CHEESE? There\'s WORK, only it isn\'t mine, it\'s '
        .. 'yours, really."',
    answers = {
        { 'WORK', 'Odd puts his knitting down, and looks over both his shoulders.', clause = 'high_fells_odd' },
        { 'RENT', 'Odd counts on his fingers.', clause = 'high_fells_odd_rent' },
        { 'CALF', 'Odd\'s lip begins to go.', clause = 'high_fells_odd_calf' },
        { 'CHEESE', '"Mother THRUM\'s. She does one a year. I\'m not to have any, on account of my size. I had some."' },
        { 'THRUM', '"She\'s my aunt," says Odd. "She sent for a nephew to do the lifting, and she got me."' },
        { 'KING', '"SKARN. He\'s got a cartwheel on his head. The old king was better, he used to do voices. Old Orm, he was called. He went up to the stones to have a THINK, and he '
            .. 'hasn\'t finished."' },
        { 'THINK', '"You sit down, and you keep still, and you think till you\'re done. Then you\'re a stone. My gran\'s started. Go and see her, up on the moor. She\'s called BERA. You '
            .. 'have to wait a bit for the ends of things."' },
        { 'DWARF', '"They owed us. It was the RENT, for having the hill. And then they pulled up their bridge, and went in and shut the door, so as not to pay. That\'s what Skarn '
            .. 'says." He thinks. "It\'s a lot of trouble to go to, over a cheese."' },
        { 'SONG', '"It went, dum, dum, da dum," says Odd. A bird falls out of a tree.' },
        { 'HAT', '"They\'re still in it," says Odd. "It hums."' },
    } }

person{ id = 'old_bera', name = 'Old Bera', gender = 'she', maxhp = 2500, ac = 70, dr = 20, magicres = 120,
    desc = [[A giantess, sitting. She's been sitting so long that the grass has gone up over her lap. One hand's stone, with lichen on it, and one isn't yet, and there's a wren on that one.]],
    attacks = blow('leans on', 'leans past', 60, 140),
    death = 'Old Bera finishes what she was thinking.',
    greeting = '"Sit," says Old Bera. A cloud goes over. "Down," she says. "I\'m on a THOUGHT. I can put a finger in it. What did you come up here to ASK?"',
    answers = {
        { 'ASK', 'Old Bera shuts one eye. It takes some time to arrive.', clause = 'high_fells_bera' },
        { 'WORK', 'Old Bera shuts one eye. It takes some time to arrive.', clause = 'high_fells_bera' },
        { 'NAME', 'The wren gets down, and stands on a stone.', clause = 'high_fells_bera_names' },
        { 'THOUGHT', '"It\'s about cheese," says Old Bera. "Or it was."' },
        { 'SIT', '"The Long Sit. When there\'s nothing to eat, or nothing to say. You go down into it. Stone doesn\'t get hungry." The cloud comes back. "You need somebody to call you. '
            .. 'By your name, somebody you\'d get up FOR. Else you stay."' },
        { 'STONE', '"That\'s my mother," says Bera. "That\'s her mother. They\'re company. Those WALKERS, though, there\'s nobody in those. They were hit. You mustn\'t hit people when '
            .. 'they\'re thinking."' },
        { 'WALKER', '"Hit wrong, woke wrong. It gets up, and it\'s left you behind."' },
        { 'DWARF', '"We showed them how. They were very quick at it. They thought it was for old age. I said no, it\'s for WINTER."' },
        { 'KING', '"Orm\'s in the ring with his fathers. He\'s my husband. He went to think what to do about the rent. I said, go DOWN and ask them, you great lump. He said that he\'d think '
            .. 'about it."' },
        { 'SKARN', '"I had him late," says Old Bera. "I ought to have had a dog."' },
        { 'RED', '"We don\'t say," says Old Bera. The wren has gone in under her hair. "She was here before the hill."' },
        { 'ANSWER', 'The wren sings a bit, and stops.', clause = 'high_fells_answer_bera' },
    } }

-- ---------------------------------------------------------------- the griffon keepers

person{ id = 'marit_wray', name = 'Marit Wray', gender = 'she', maxhp = 700, ac = 62, dr = 6,
    desc = [[The captain of the keepers is forty, and brown, and has one ear. She wears a coat of moulted feathers and thick gloves. She holds quite still when she's talking, out of habit.]],
    attacks = blow('hooks', 'swings a griffon hook at', 26, 66),
    death = 'Marit Wray says "Steady," to somebody behind you.',
    greeting = '"Don\'t run," says Marit Wray. "They like it when things run. You came up the ledges? Then you\'ll do for some WORK. There are nine of us and thirty of them. It used to be the '
        .. 'other way about."',
    answers = {
        { 'WORK', 'Marit looks over the edge, and spits, and watches where it goes.', clause = 'high_fells_marit' },
        { 'GRIFFON', '"Sworn ones have a ring on the leg. You feed it out of your hand for a year, and at the end of it you\'ve either sworn it or you\'ve a hook. The ones with no ring are '
            .. 'only doing what they do. Watch the shadow, not the bird."' },
        { 'EAR', '"That was Primula. She was young," says Marit. "So was I."' },
        { 'KING', '"We carried the royal post, over the top. When it all shut, there was nobody to tell us if we were still wanted. So we are."' },
        { 'BRUNNA', '"I was eighteen. TOBIT had the watch that night. You ask him what he saw. He\'s in the bunks. He never sleeps, and he\'s never up."' },
        { 'SPRIG', 'Marit holds her hand out, flat.', clause = 'high_fells_sprig' },
        { 'ALDER', 'Marit holds her hand out, flat.', clause = 'high_fells_sprig' },
        { 'RED', '"We don\'t fly over the heather of an evening," says Marit. "You\'ll have noticed that they don\'t, either."' },
        { 'ANSWER', 'Marit takes her gloves off.', clause = 'high_fells_answer_marit' },
    } }

person{ id = 'old_tobit', name = 'Old Tobit',
    desc = [[He's in the bunk by the window, with a blanket round him and a spyglass across his knees. He had the watch for forty years. Nobody has liked to tell him that he can come off it.]],
    attacks = blow('pokes', 'jabs a spyglass at', 6, 16),
    death = 'Old Tobit says "All well," and shuts the glass up.',
    greeting = '"Two geese and a cloud," says Old Tobit. "I put it all DOWN. You can ask me what I SAW, any night you like. I\'ve seen everything there is, once. I saw a cow fly. That was giants."',
    answers = {
        { 'SAW', 'Old Tobit licks his thumb, and turns a page that isn\'t there.', clause = 'high_fells_tobit' },
        { 'BRUNNA', 'Old Tobit licks his thumb, and turns a page that isn\'t there.', clause = 'high_fells_tobit' },
        { 'DOWN', '"The log. Every night, sunset to sunup. It\'s out in the old watch-hole, on the wall. I came in for my tea one day, and my knees said, that\'s it."' },
        { 'CART', '"All that winter," says Tobit. "They\'d their own mill, but they\'d no corn, had they? So what were they carrying about all night, down there, with lamps?"' },
        { 'COW', '"It looked as surprised as I was."' },
    } }

person{ id = 'fenn', name = 'Fenn', gender = 'she',
    desc = [[A thin girl with straw in her hair and a bucket of something red. She has bites up both her arms, and she can tell you who did each of them, and that they didn't mean it.]],
    attacks = blow('buckets', 'swings a bucket at', 12, 30),
    death = 'Fenn puts the bucket down so that it won\'t spill.',
    greeting = '"Keep your fingers in," says Fenn. "That\'s Primula. That\'s Boswell. He\'s sorry in advance. I could do with some FEATHERS, if you\'re out on the ledges. And if you ever find '
        .. 'an EGG, don\'t shake it."',
    answers = {
        { 'FEATHER', 'Fenn holds up a cloak with a hole in it.', clause = 'high_fells_fenn' },
        { 'EGG', 'Fenn puts her bucket down.', clause = 'high_fells_fenn_egg' },
        { 'BOSWELL', '"He had a sheep. It was going to be everybody\'s sheep."' },
        { 'BITE', '"It\'s how they look at things," says Fenn.' },
    } }

-- ---------------------------------------------------------------- the hold

person{ id = 'nib', name = 'Nib', maxhp = 420, ac = 50, dr = 5,
    desc = [[He's a dwarf of about thirty with a boy's haircut that he's done himself. He's got a clean apron on, and somebody else's boots. He keeps starting to say something, and then being polite.]],
    attacks = blow('hits with a rolling pin and apologises to', 'swings a rolling pin at', 18, 46),
    death = 'Nib says that he\'s sorry, he did try.',
    greeting = '"Oh," says Nib. "Oh! You\'re a, you talk, don\'t you? You\'re not one of the. Have you eaten? Sit down. No! Don\'t, not for LONG. I mean, have a stool. I\'m Nib. I do the '
        .. 'KITCHEN. I do everything, really. Nobody\'s told me what I\'m to do NEXT."',
    answers = {
        { 'NEXT', 'Nib straightens the spoons.', clause = 'high_fells_nib' },
        { 'WORK', 'Nib straightens the spoons.', clause = 'high_fells_nib' },
        { 'LAMP', 'Nib looks at the row of hooks by the door.', clause = 'high_fells_nib_lamps' },
        { 'GAME', 'Nib gets a board down off the dresser, and dusts it.', clause = 'high_fells_nib_game' },
        { 'KITCHEN', '"I keep it hot. They\'ll want something hot. I do soup, and then it\'s gone off, and I do it again. It\'s mushroom."' },
        { 'LONG', '"The Long SIT. They all did it, the whole hold, after the bread went. You sit down and hold hands, and you don\'t move, and you stop being hungry. I was nine. I did try." He '
            .. 'looks at the floor. "I fidgeted."' },
        { 'SIT', '"They\'re down past the mines. I used to go and DUST them. Then something came, and it ate the lamps, and I haven\'t been able. It\'ll be shocking, the dust."' },
        { 'BREAD', '"There wasn\'t any. There was, and then we gave it to the LADS, and then there wasn\'t."' },
        { 'LAD', '"At the north DOOR. They knocked, the first winter. They were ever so cold. The Quartermaster said, is it any of our business? And Mistress BRUNNA said, they\'re '
            .. 'hungry. I pushed the barrow. There\'s a hatch. You could only see hands."' },
        { 'BRUNNA', '"She was last. She did the round, and saw that everyone was comfortable, and she sat down by the gate with the PIN in her lap. She said to me, Nib, you\'re in charge. '
            .. 'I don\'t think that she meant for so long."' },
        { 'PIN', '"It\'s holding the last GATE. She said nobody\'s to have it off her but one person, and she\'d know the name when she heard it."' },
        { 'GATE', '"It goes up to the king\'s, the giants\' king. We took the RENT up by it, midwinters. It was lovely, they\'d give you a nut. Then Skarn came down it with a hammer."' },
        { 'RENT', '"A cask, a cheese and a song," says Nib. "We hadn\'t a cask. We hadn\'t a cheese. We did send the song, but it was only me by then, and I don\'t think he heard."' },
        { 'ANSWER', 'Nib takes his apron off, and folds it.', clause = 'high_fells_answer_nib' },
        { 'DOOR', '"I still take a barrow down there, some midwinters," says Nib. "There\'s only soup in it. Nobody comes to the hatch. But I knock, so they\'ll know."' },
    } }

person{ id = 'brunna_deepdelve', name = 'Brunna Deepdelve', gender = 'she', maxhp = 3000, ac = 80, dr = 30, magicres = 150,
    desc = [[An old dwarf woman of grey stone, on a mason's stool, with her chin up and a mallet by her foot. One hand's shut round an iron pin that goes into the gate. There's no dust on her face.]],
    attacks = blow('strikes', 'reaches for', 60, 140),
    death = 'Brunna Deepdelve breaks where she sits. The pin doesn\'t move at all.',
    greeting = 'She doesn\'t answer. She\'s stone. It\'s only that you\'ve the feeling she\'s waiting for the end of the sentence.',
    answers = {
        { 'PIN', 'You ask, and it echoes a bit.', clause = 'high_fells_brunna' },
        { 'BRIDGE', 'You ask, and it echoes a bit.', clause = 'high_fells_brunna' },
        { 'BREAD', 'You ask, and it echoes a bit.', clause = 'high_fells_brunna' },
        { 'DAGNA', 'You ask, and it echoes a bit.', clause = 'high_fells_brunna' },
    } }
