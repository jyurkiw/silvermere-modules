-- The other quests (design/quests.md): what people want who aren't in the middle of the story.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.high_fells.story.book')
local words = sm.require('packs.high_fells.story.words')
sm.require('packs.high_fells.story.main')
local story, see, item, items = book.story, book.see, book.item, book.items
local function on(key) return function(p) return story:state(p, key) == 'active' end end

story:quest{
    key = 'salve', name = 'Good for Burns', short = 'Fire glands', level = 33,
    description = 'Sister Wenna makes her burn salve out of what burned you. She wants fire glands from heath drakes, five at a time.',
    not_yet = '"You\'d only need it yourself," says Sister Wenna.',
    ask = '"You make it out of the drakes," says Wenna. "They\'ve a gland, just here, like a fig. It\'s what stops THEM catching. Bring me five. Don\'t put them in with your sandwiches."',
    waiting = '"Five of the glands," says Wenna, "and don\'t squeeze."',
    bring = { item('drake_gland', 5, 'fire glands') },
    done = 'Wenna drops them in a pot, one, two, three, four, five, and shuts the lid and sits on it. There\'s a thump. "There," she says. "That\'s everybody\'s eyebrows until Easter."',
    pay = { exp = 250000, gold = 80 },
    again = { exp = 20000, gold = 30, done = 'Wenna sits on the lid, with a book. "Same again whenever you like," she says. Thump.' },
}
story:giver{ clause = 'high_fells_wenna', quests = { 'salve' }, idle = '"Five at a time," says Wenna.' }

story:quest{
    key = 'buckles', name = 'Barrel Hoops', short = 'Buckles', level = 34,
    description = 'Colm Garrick pays for giants\' buckles, five at a time, and hangs them on the pens, where they can see them.',
    not_yet = '"You leave the big ones be," says Colm. "I\'ve enough to be sorry about."',
    ask = '"Buckles," says Colm. "They\'ve one each. I nail them along the wall. Giants aren\'t stupid. One of them comes down here, and sees forty buckles, and he\'ll think, there\'s forty lads with their trousers down. Five a time."',
    waiting = '"Five buckles," says Colm.',
    bring = { item('giants_buckle', 5, 'giants\' buckles') },
    done = 'Colm nails them up in a row, and stands back. The cows look at them too. "It\'s a start," he says. "I lost forty-nine."',
    pay = { exp = 300000, gold = 100 },
    again = { exp = 25000, gold = 40, done = 'Bang, bang, bang, bang, bang. "I\'ll need a longer wall," says Colm.' },
}
story:giver{ clause = 'high_fells_colm', quests = { 'buckles' }, idle = '"Five a time," says Colm.' }

story:quest{
    key = 'calf', name = 'Short, One Calf', short = 'The bell', level = 35,
    description = 'Odd was told to take a calf up to the king\'s kitchen, and he didn\'t. She lost her bell in the gap at the top of the pasture. If the king\'s men find it they\'ll know which way he went.',
    not_yet = '"I\'m not to say about the CALF," says Odd. "There isn\'t a calf." The calf looks at him.',
    ask = '"She was for the king\'s DINNER," says Odd. "I was to carry her up. And she licked my ear, so I went round by the gap, and I came home. She\'s called Pancake. But she had a bell with my wool on it, and it\'s come off, up in the stones, and if they find it they\'ll KNOW."',
    waiting = '"It\'s up by the gap," says Odd, "at the top of the pasture. It goes tonk."',
    bring = { item('calf_bell', 1, 'Pancake\'s bell') },
    done = 'Odd ties it back on, with his tongue out. It takes him four goes, with those fingers. Tonk. "You won\'t TELL," he says. He\'s crying a good deal. You get out from under it. "I put the ribbon on myself."',
    pay = { exp = 350000, gold = 60 },
}
words.find{ room = 'scree_gap', what = { 'bell' }, item = 'calf_bell', may = on('calf'), line = 'You pick the bell out of the stones. Tonk.', no = 'It\'s a cow\'s. She might come back for it.' }
story:giver{ clause = 'high_fells_odd_calf', quests = { 'calf' }, idle = '"What calf?" says Odd, and winks. It\'s like a barn door.' }

story:quest{
    key = 'names', name = 'Who They Were', short = 'The wren', level = 35,
    description = 'Old Bera can\'t get about to see her family any more. Go round to four of them, and stand a bit: the newest stone, the hollow one, the three wives, and the liar.',
    not_yet = 'The wren looks you up and down, and goes on with what it was doing.',
    ask = '"Go and see them," says Old Bera. "Orm. He\'s the new one. Then Hollow Meg, she\'s the one that sings. The three wives, and don\'t you stay, they\'ll have your whole life out of you. And Uncle Drum, that lies. Stand a bit. It\'s only manners."',
    waiting = '"Orm," says Old Bera, "and Meg, and the wives, and Drum. You needn\'t say anything. They won\'t."',
    places = { see('orm', 'orms_stone', 'Orm, the newest stone'), see('meg', 'singers_stone', 'Hollow Meg'), see('wives', 'the_wives', 'The three wives'), see('drum', 'the_liar', 'Uncle Drum, the liar') },
    done = { '"How was he?" says Old Bera. You say that he had his chin on his fist. "He always does that," she says. "It means that he\'s asleep."', 'The wren brings you a hazelnut. It\'s had to go some way for it.' },
    pay = { exp = 350000, gold = 50 },
}
story:giver{ clause = 'high_fells_bera_names', quests = { 'names' }, idle = '"They liked you," says Old Bera. A cloud goes by. "Not Drum."' }

story:quest{
    key = 'feathers', name = 'A Hole in a Cloak', short = 'Feathers', level = 36,
    description = 'Fenn mends the keepers\' cloaks. She wants griffon feathers, six at a time, from birds that haven\'t a ring.',
    not_yet = '"You\'d fall off," says Fenn, kindly.',
    ask = '"You can only use what they\'ve dropped," says Fenn. "Ours won\'t drop any till August. It\'s the wild ones. I know you have to. I know. But if you\'ve GOT some, it\'s six to a hole."',
    waiting = '"Six feathers, to a hole," says Fenn.',
    bring = { item('griffon_feather', 6, 'griffon feathers') },
    done = 'Fenn lays them out by size, and tells you whose sisters they\'d have been. Then she says thank you to them, one at a time, and threads a needle.',
    pay = { exp = 400000, gold = 90 },
    again = { exp = 30000, gold = 40, done = 'There\'s another hole. "That\'s Boswell," says Fenn. "He\'s sorry."' },
}
story:giver{ clause = 'high_fells_fenn', quests = { 'feathers' }, idle = '"Six to a hole," says Fenn.' }

story:quest{
    key = 'egg', name = 'Don\'t Shake It', short = 'The egg', level = 36,
    description = 'Hask had an egg in his crate that was still warm. Fenn has an empty place in the heap.',
    not_yet = '"You\'d drop it," says Fenn.',
    ask = '"He keeps them in a crate, by the fire," says Fenn. "Hask. He\'ll have one on him, he likes to have one on him. Some of them are still all right. If you got one, and you kept it under your shirt, and you didn\'t shake it? I\'ve a place in the heap."',
    waiting = '"Under your shirt," says Fenn. "It wants to hear somebody."',
    bring = { item('griffon_egg', 1, 'a griffon\'s egg') },
    done = { 'Fenn puts her ear to it, and holds up one finger. She puts it down in the straw in the middle of the heap, and the heap closes over it.',
        'It takes about a minute. There\'s a tap, and a crack, and something wet and furious puts its head out and bites the first thing that it sees. That\'s you. "Oh, you\'re LUCKY," says Fenn. "That\'s for life."' },
    pay = { exp = 500000, gold = 80, items = items('keepers_ring') },
}
story:giver{ clause = 'high_fells_fenn_egg', quests = { 'egg' }, idle = '"She\'s eaten a boot," says Fenn. She\'s proud of it. "She asks after you."' }

story:quest{
    key = 'steel', name = 'It Hums', short = 'Fell steel', level = 38,
    description = 'Jess Stote would give a good deal for one bar of the hold\'s steel. There was a last pouring, and it\'s still about, in the mines and in the wrong pockets.',
    not_yet = '"Not from you," says Jess Stote. She looks at your boots. "Not yet."',
    ask = '"One bar," says Jess. "It isn\'t to sell. Don\'t tell anyone I said that. I was to marry a smith, up there. He said, I\'ll send you down a bar, off the last of the pouring, and that\'ll be the ring. And then I thought he\'d changed his mind." She polishes a pan. "It hums. I\'d know it."',
    waiting = '"One bar," says Jess Stote. "It hums."',
    bring = { item('fell_steel', 1, 'a bar of fell steel') },
    done = { 'Jess Stote flicks it with a nail, and holds it by her ear, and she goes on holding it.', '"Did you see him?" she says. "He\'d a burn on his chin like a horseshoe." You think of all of those faces. You did. He\'d kept a place on his left. "Well, then," says Jess, and hits you with a tin tray, quite '
        .. 'gently. "Well, THEN."' },
    pay = { exp = 600000, gold = 200 },
}
story:giver{ clause = 'high_fells_jess', quests = { 'steel' }, idle = '"I\'ve waited this long," says Jess. "I might get my hair done."' }

story:quest{
    key = 'lamps', name = 'Four Hundred Hooks', short = 'Lamps', level = 38, after = { 'bread' },
    description = 'Every miner in Underfell had his own lamp, with his name on it. Snuffers have got them. Nib wants them back on their hooks, eight at a time.',
    not_yet = '"They\'ve all got names on," says Nib. He looks at the hooks a bit longer. "It\'ll keep."',
    ask = '"They\'ll want their lamps," says Nib. "When they get up. They\'ve each got a hook. It\'s the soft things that take them, the flappy ones, down in the workings. If you could do me eight, that\'d be one end of the row."',
    waiting = '"Eight\'s one end of the row," says Nib.',
    bring = { item('miners_lamp', 8, 'miners\' lamps') },
    done = 'Nib reads the bottoms. "Hob. Little Hob. Mrs Tolley! She wasn\'t even a miner, she liked the hat." He trims them, and fills them, and hangs them up, and doesn\'t light them. "That\'s for them to do," he says.',
    pay = { exp = 600000, gold = 100 },
    again = { exp = 60000, gold = 60, done = 'Nib hangs them along the row, and stands on the stool to get the last one straight. He knew all of them. He tells you something about each.' },
}
story:giver{ clause = 'high_fells_nib_lamps', quests = { 'lamps' }, idle = '"Eight at a time," says Nib, "or I lose count."' }

story:quest{
    key = 'game', name = 'Dwarves and Giants', short = 'The game', level = 38, after = { 'bread' },
    description = 'There\'s a game with dwarves on one side and giants on the other. Four of the pieces are missing: the grey king and queen, and the steel smith and cook. Nib has been playing with a radish.',
    not_yet = '"I\'ve nobody to play with," says Nib. "I play the radish."',
    ask = { '"It\'s Dwarves and Giants," says Nib. "They made us the board, the giants did, for a wedding. You can\'t win on your own. I mean, neither side can. You\'ve both got to get to the middle. Nobody tells you, you\'re meant to find out."',
        '"I\'ve lost four. We\'d sets everywhere, and people would walk off with them. The queen\'s been in the school. The smith was in his case. The cook, the foreman had, for his papers. And I think that KING Skarn\'s got the king. He never would play with anybody."' },
    waiting = '"The king and queen, they\'re grey," says Nib, "and the smith and the cook, those are steel."',
    bring = { item('piece_queen', 1, 'the grey giantess'), item('piece_smith', 1, 'the steel smith'), item('piece_cook', 1, 'the steel cook'), item('piece_king', 1, 'the grey giant') },
    done = { 'Nib sets them out, and takes away the radish. "You start," he says.', 'It goes on for an hour. You see it at about the same time that he sees that you\'ve seen it. You move your last piece up next to his, in the middle, and he claps.', '"You\'re the first one who ever," says Nib. "Here. You keep the odd one. '
        .. 'There\'s always an odd one."' },
    pay = { exp = 700000, gold = 100, items = items('miners_chessman') },
}
words.find{ room = 'school_corner', what = { 'giantess', 'queen', 'piece' }, item = 'piece_queen', may = on('game'), line = 'You lift her off the floor. The arch stays up. She looks as if she\'d expected no less.', no = 'She\'s watching the arch. You leave her to it.' }
words.find{ room = 'armoury_end', what = { 'dwarf', 'smith', 'piece' }, item = 'piece_smith', may = on('game'), line = 'You get two fingers in under the glass, where a giant couldn\'t, and hook him out.', no = 'He\'s the last one in there. It\'d be a shame, with nowhere to put him.' }
words.find{ room = 'foremans_hut', what = { 'dwarf', 'cook', 'piece' }, item = 'piece_cook', may = on('game'), line = 'You take the cook, and put a stone on the papers instead.', no = 'The papers would only blow about.' }
words.find{ room = 'skarns_seat', what = { 'king', 'giant', 'piece' }, item = 'piece_king', may = on('game'), line = 'You take the grey king off the stump. There\'s a clean round place under him in the frost.', no = 'It looks as if whoever it is hasn\'t finished.' }
story:giver{ clause = 'high_fells_nib_game', quests = { 'game' }, idle = '"Again?" says Nib. The board\'s out already.' }

story:quest{
    key = 'rent', name = 'A Cask, a Cheese and a Song', short = 'The rent', level = 39, after = { 'press' },
    description = 'The dwarves owed the hill a cask of ale, a cheese and a song, every midwinter. It\'s twenty-two years behind. Odd has a cheese. There\'s one cask left in the hold\'s rent cellar. Old Orm ought to have it, up in the ring, and he ought to have the song.',
    not_yet = '"It\'s a grown-up thing, the RENT," says Odd. "You\'ve got to be big. I don\'t mean BIG."',
    ask = { '"If somebody PAID it," says Odd. "The rent. That\'s all he\'s sat there thinking about, my grandad, how to ask. It\'s a cask, and a cheese, and a song. I\'ve got the cheese! I\'ve got some of the cheese."',
        '"The dwarves\'d have a cask put by. They\'d never drink the hill\'s. They\'d a cellar for it, with a ribbon on. You take it up to him, in the ring, the new one, and you put it down by him, and you SING. It goes dum, dum, da dum." Three slates come off the roof.' },
    waiting = '"A cask with a ribbon," says Odd, "and I\'ve given you the cheese, that\'s the smell. Up to my grandad, and SING. I\'d come, but I only know how it goes loud."',
    deeds = { { id = 'sung', text = 'The rent paid, and the song sung' } },
    done = { '"Did he say anything?" says Odd. You tell him about the hand. He\'s quiet for the longest that you\'ve known him to be.', '"He\'ll have got to the END of it," says Odd. "The think. That\'s what they do, when they get to the end. They put their hand flat." He picks up his knitting, and puts it down. "It was only a cheese."' },
    pay = { exp = 700000, gold = 150 },
}
words.find{ room = 'rent_cellar', what = { 'cask', 'barrel' }, item = 'old_cask', may = on('rent'), line = 'You fold back the blanket, and get the last cask up on your shoulder. It gives a glug, like somebody turning over.', no = 'THE HILL\'S, it says. It\'s not yours, and you aren\'t the hill\'s.' }
words.on{ word = 'sing', room = 'orms_stone', what = { 'song', 'rent' }, bare = true, run = function(p)
    if story:state(p, 'rent') ~= 'active' then return false end
    if story:did(p, 'rent', 'sung') then return p:tell('You hum it. The stone has heard it, and it\'s content.') end
    if not words.carries(p, 'old_cask') then return p:tell('A song, and a cheese, and no cask. He\'d been waiting twenty-two years for this. You feel that he\'d notice.') end
    p:take(sm.id.item('old_cask'))
    p:tell('You put the cask down on his left, and what\'s left of the cheese on his right. You clear your throat. It goes dum, dum, da dum, and you haven\'t much of a voice, and the wind has most of that.')
    p:tell('The second time round there\'s something else in it, underneath, that you don\'t hear with your ears. It has the bass line. All the twelve have it.')
    p:tell('When you look again, the fist\'s come away from the chin. The hand\'s lying on the knee, flat, with the jar of hazelnuts in the palm.', 'cyan')
    p:say_room(p.name .. ' sings to a stone. It ought to be sillier than it is.')
    story:deed(p, 'rent', 'sung')
end }
story:giver{ clause = 'high_fells_odd_rent', quests = { 'rent' }, idle = '"It\'s all paid UP," says Odd, to everybody.' }

return story
