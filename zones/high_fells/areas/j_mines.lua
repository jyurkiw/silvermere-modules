-- Under the hold (design/sub_zones.md, 9): the workings, the deep and the Long Sit, and the dwarves' road to the North Door. For 39 and 40.
--
-- It's black down here, and the light on a belt isn't always enough: snuffers come to it. S is the Sitting Hall, nine rooms in a ring.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.mines')
local zone, N = c.zone, c.named
local SAFE = { 'Protected' }

local DIP = { 'Tap. Tap, tap. Then nothing, which is worse.', 'Your light leans over to one side, as if someone had breathed in.', 'A prop creaks. The next one takes it up.', 'Water\'s running, under the floor.',
    'There\'s a crunching ahead, like somebody with a biscuit. It\'s a rail.', 'Cold air comes along the level, and goes back.', 'Somebody chalked an arrow here, and it points the way that you\'ve come from.' }
local WORK = {
    [[The level goes on between props, low and square. There are rails, for tubs, and then there are half rails, and then only the nails. Something's eaten along them like a boy with a stick of liquorice.]],
    [[The coal's been cut here in a neat step, and someone's shovel's still under it, and his jacket, on a nail. His snap tin's in the pocket. He'd have been back on Monday.]],
    [[There's a tub on its side, with a bed in it. A wild sort of a bed: rags, and rope ends, and a good pillow. On the wall over it there's scratched a very bad picture of the sky.]],
    [[A dwarf's saint stands in a niche here, with a brass lamp. She has got her finger to her lips. Somebody's written up what she's for. LISTEN TO THE ROOF.]],
    [[The seam runs along here at eye height, bright grey, with a bloom on it. Dwarves took out half and left half, all the way down it, and it says why at the end. FOR THE NEXT LOT.]],
    [[The props here have been bitten off short, and put back, with a splint on each. Something heavy's come down on them since, and the splints have held. Nib can't have been twelve.]],
    [[A place where three levels meet. There's a bench round the wall, and pegs, and a game board scratched on the stone. It's somebody's turn.]],
    [[White shells are lying about, thin as cups, in halves. Something sheds them. The last are the size of a boat, and there's one that's still got a wet shine.]],
    [[The rock's as smooth as a bottle here, and round, and there aren't any tool marks. It crosses the level from one side to the other, like a road. The props have been put in after, and quite quickly.]],
}
local DEEPS = {
    [[This was never dug. It's a cave, as big as a cathedral, and the light doesn't get to it. There's an edge in front of your boots, and you kick a stone over, and wait, and you're waiting yet.]],
    [[Stone's run down the walls here like tallow, in curtains. You put a hand to it, and it gives a note. A long way back another one gives the same. Then a third, and you stop doing it.]],
    [[There's a forest here of stone needles, coming up, and a forest coming down, and in one place they've met, and there's a pillar. A dwarf's tied a ribbon to it, with a date. They were waiting for that.]],
    [[Lamps lie here on their sides, by dozens, all with the glass gone cloudy. They've been sucked. You step between them. One of them's rolling, a little, to and fro.]],
    [[A bridge crosses the dark, one stone wide, with no rail and an arch like an eyebrow. B.D., it says, on the first step, AGED 11. It rings under your foot, and it doesn't so much as shiver.]],
    [[There's a beach, and a lake on it as still as a table. You throw your light on it and there's a roof down there. Something pale goes across under the roof, with a lot of legs, tapping.]],
    [[There are troll beds here, in a hollow, with shiny stones round the edge, put in a pattern. A slate's lying in it with a dwarf's writing: DEAR SIR, THANK YOU FOR THE ORE. He's worn it blank, nearly, with his thumb.]],
}
local LAID = {
    [[The road's twenty feet wide here, white, with a kerb. Lamp posts go off along it into the dark, and there's not one lit. It hasn't any dust. The wind that comes down it's cold, and it smells of snow.]],
    [[There are barrow tracks here, worn in the good stone, one wheel wide. You think of how many times that is. They go north, deep, and south, not so deep.]],
    [[A row of niches has been cut in the wall, to stand in when carts go by. Someone's put a loaf in one, carved in stone, with a bite out. It's a joke. It's a mason's idea of a joke.]],
}
local SIT = { 'You find that you\'re whispering, though you hadn\'t said anything.', 'It\'s very quiet, but it isn\'t empty. It\'s how a room is when they\'re all asleep.', 'You hold your light higher, and three hundred shadows sit up straight.',
    'There\'s a drop of water on that one\'s cheek. It\'s only off the roof.' }

zone:area {
    id = 'workings', at = { -50, 32 }, z = -2,
    rows = {
        '    i-i   i-I-i          ',
        '   /  |  /    |          ',
        '  i   i-i-i   I-i-i      ',
        '  |\\    |     |    \\     ',
        'i-I i   i   i-F     i-J  ',
        '|   |  /    |       |    ',
        'i   i-i     i-i-V-i-i    ',
        '|     |    /    |        ',
        'i-i-i I-i-i     i        ',
        '    |     |     |        ',
        '    i     i-i   i-I      ',
        '    |     |              ',
        '    Y     H              ',
    },
    legend = {
        i = { name = 'The Workings', texts = WORK, details = DIP, light = -200, spawn = c.hunt(5600, 5602) },
        I = { like = 'i', spawn = c.lair(5600, 5603, 2) },
        H = N('mine_bottom', 'The Bottom of the Cage', [[The ladders end on a wooden stage, and there's a slate for you to write your name on so that they'd know to look. The last name's NIB, eleven times, and each of the first ten has been wiped off by someone going home. He never did wipe off the last.]],
            { light = -150, spawn = c.hunt(5600) }),
        V = N('the_whim', 'The Whim', [[A great wooden drum stands on end here, with bars to push it round, and a worn ring in the floor. It used to raise the ore. A pony did it. There's a stall for him, and rosettes, and a stone with his name on. BRAMBLE. HE COULD COUNT.]],
            { light = -180, spawn = c.lair(5601, 5609, 2) }),
        J = N('flooded_gallery', 'The Flooded Gallery', [[The level goes down into black water here. It's very clear. You can see on along the bottom, rails and lamps and a door, a good way, and out to where there are a good many long white legs standing, all together, like a wood.]],
            { light = -200, spawn = c.lair(5600, 5600, 3) }),
        F = N('foremans_hut', 'The Foreman\'s Hut', [[There's a hut down here, with a door and a doorbell. Inside of it are a desk and a stove, and a print of a mountain, from the outside. On the desk a steel dwarf an inch high is holding down some papers. He's a cook, by his spoon.]],
            { light = -150, spawn = c.lair(5601, 5601, 2) }),
        Y = N('deep_shaft', 'The Deep Shaft', [[This is as far as they ever dug. After it there's a hole, and that was there before. They put a rail round. A stair goes down the side of it, cut by somebody else, some time else, with steps of a size that doesn't suit anyone.]],
            { light = -200, spawn = c.lair(5603, 5603, 2) }),
    },
    links = c.links('workings'),
}

zone:area {
    id = 'deep', at = { -53, 34 }, z = -3,
    rows = {
        '            G            ',
        '            |            ',
        '    u-U   1-2-3          ',
        '    |     |X|X|          ',
        'u-u-u     4-B-5   r-R    ',
        '|   |       |     |      ',
        'u   u-u   a-a-a   r      ',
        '|    \\|     |    /       ',
        'U-u   u-u   Z   r        ',
        '  |     |   |   |        ',
        '  u-u   u-u-L-l-l        ',
        '    |   |   |            ',
        '    u-U-u   l            ',
        '        |   |            ',
        '        u-u-l            ',
        '          |              ',
        '          y              ',
    },
    legend = {
        u = { name = 'The Deep', texts = DEEPS, details = DIP, light = -200, spawn = c.hunt(5600, 5603) },
        U = { like = 'u', spawn = c.lair(5600, 5609, 2) },
        l = { name = 'The Lamp Road', light = -200, texts = {
            [[Dwarves have been here. The floor's flat, and there are iron posts, for lamps, one to every ten paces. The hooks have all been bent straight, as if something had pulled the lamps off them with its mouth.]],
            [[It's darker here than it ought to be. You bring your light up close to your face, and there's the light, and there's your hand, and there's nothing in between to say that they belong to the same person.]],
            [[A stone dwarf stands on the road, by himself, with his arm up. He's holding out a lamp that isn't there. He'd come to see what was the matter with the others.]] }, details = DIP, spawn = c.lair(5603, 5603, 2) },
        L = { like = 'l', spawn = c.lair(5601, 5603, 3) },
        Z = N('lamp_eaters_hall', 'Where the Lamps Went', [[Your light comes in with you as far as the door. It stops there. You go on. There's a floor, by the feel, and there's a hum, like a great many small flames a long way in. Someone's cut words by the door, for fingers: LIGHT IT ANYWAY.]],
            { light = -200, spawn = c.den('lamp_eater') }),
        a = { name = 'The Way In', light = -120, texts = {
            [[There are coats here, on pegs, hundreds of them, in families. They've hung up their hats. Under the pegs are the boots, laced together in pairs, so as not to have an argument about it after.]],
            [[A long table, with a cloth, and on it are all the things that you wouldn't want in your pocket if you were sitting for a while: keys, pipes, a mouse in a box. The mouse is stone, too. She's curled up. She's comfortable.]],
            [[A song's been carved along the wall, where you'd see it going in. It's a lullaby. The last verse has only got the first line, and then a mark, that you'd take for a breath.]] }, details = SIT, spawn = c.NOTHING, flags = SAFE },
        ['1'] = N('sitting_masons', 'The Sitting Hall', [[The masons sit along here, big shouldered, with their hands on their knees. One's got his eyes open. They've put a cushion under him, and written on it HE SAID IT WAS NONSENSE.]], { light = -80, flags = SAFE }),
        ['2'] = N('sitting_children', 'The Sitting Hall', [[Here are the children, in the middle, where it'd stay warm the longest. They're leaning on one another, in a heap, all grey. There's a space in the front row, not a wide one. There's a paper hat on the floor in front of it.]], { light = -80, flags = SAFE }),
        ['3'] = N('sitting_bakers', 'The Sitting Hall', [[The bakers have come in their whites, or it's only that they're stone. They look thin. They all look thin. You hadn't thought of that, that it'd show.]], { light = -80, flags = SAFE }),
        ['4'] = N('sitting_miners', 'The Sitting Hall', [[Miners, four shifts of them, and every one with his back to the way in, so the rest needn't. There's a gap at the end of the row, and a pick, laid across it.]], { light = -80, flags = SAFE }),
        ['5'] = N('sitting_pairs', 'The Sitting Hall', [[They're in twos here, holding hands. There's one old pair who've fallen asleep in the middle of a disagreement. She's still got her finger up. He's just about to agree.]], { light = -80, flags = SAFE }),
        B = N('long_sit', 'The Hearth of the Long Sit', [[They sit in rings round a dead fire, ring outside of ring, three hundred and nine of them, all of stone. Everybody's touching somebody. There's not a speck of dust on them up to the height of a boy, and then a bit higher, and then a bit higher than that. Over that there's dust.]],
            { light = -80, flags = SAFE }),
        G = N('last_gate', 'The Last Gate', [[An iron gate fills the end of the passage. It's tall enough for a giant to come in by with his hat on, and there's a bird worked on it. An iron pin goes through the bolt, and there's a hand on the pin. Behind it there's a stair going up, and a smell of roast ox.]],
            { light = -60, who = 'brunna_deepdelve', flags = SAFE }),
        r = { name = 'The Dwarves\' Road', texts = LAID, details = { 'Snow\'s blown in, from somewhere. There\'s a pinch of it, along the kerb.', 'It\'s so quiet that you can hear how long the road is.', 'Your steps go on ahead of you, and don\'t come back.' }, light = -200,
            spawn = c.lair(5601, 5602, 2) },
        R = N('road_south', 'The Road Goes North', [[The road straightens here, and a sign hangs over it, iron, on two chains: THE PASS, 9 MILES. KEEP LEFT. A smaller one's been wired on under it, a piece of a flour box. BREAD THIS WAY, it says. SORRY ABOUT THE WAIT.]], { light = -150 }),
        y = N('deep_foot', 'The Foot of the Stair', [[You come off the last of the steps on to grit. The dark's got a size here, and it isn't the size that you'd have liked. There's a rope tied to the rail, going off across the floor. It's a clothes line. He'd use it to find his way back by.]], { light = -200 }),
    },
    links = c.links('deep'),
}

zone:area {
    id = 'dwarf_road', at = { -43, 38 }, z = -3,
    rows = { '6', '|', '5', '|', '4', '|', '3', '|', '2', '|', '1' },
    legend = {
        ['1'] = N('dwarf_road_1', 'The Dwarves\' Road', [[Nine miles go by, or it might be the same mile. The lamp posts come up, and go by, and come up. Someone's hung a little bell on each tenth one, to say that you're getting on.]], { light = -200, spawn = c.lair(5601, 5602, 2) }),
        ['2'] = N('barrow_rest', 'The Barrow\'s Rest', [[There's a bench here, made for two sitting and one pushing. Under it's a tin with a lid. It's got a paper in it, NIB'S, KEEP OUT, and four boiled sweets, all run together.]], { light = -180, spawn = c.hunt(5602) }),
        ['3'] = N('cold_mile', 'The Cold Mile', [[There's frost on the walls now, and under it there are hand-prints, in flour, going along at the height of a tired person's hand. They get closer to the ground.]], { light = -200, spawn = c.lair(5602, 5609, 2) }),
        ['4'] = N('scratched_wall', 'The Sums', [[Someone's done sums on this wall, with a nail, going along by the light of a lamp. 311 AND 200. 250 AND 200. 150 AND 200. They're all in the same firm hand. There's never a line under the second number, to see if it could be made less.]],
            { light = -200, spawn = c.hunt(5601) }),
        ['5'] = N('door_ward', 'The Door-Ward', [[The road opens out into a round room, with stone ledges, and there are straw mats along them, and a stove. The dwarves would warm their hands here before going back. There's a shelf of tin cups, blue, not dwarves' make. There are two hundred. They've been given back washed.]],
            { light = -150, spawn = c.hunt(5603) }),
        ['6'] = N('north_door', 'The North Door', [[A slab of white stone shuts off the road, bolted top and bottom on this side. There's a hatch in it, a foot wide, and the sill's worn down in a hollow, smooth, as if by a river. It's bitter cold. Someone's cut one line over it: ASK NOBODY'S NAME.]],
            { light = -120 }),
    },
    links = c.links('dwarf_road'),
}

zone:area { id = 'kings_stair', at = { -47, 35 }, z = -3, rows = { 's' }, links = c.links('kings_stair'), legend = {
    s = N('behind_the_gate', 'Behind the Gate', [[There's a landing inside the gate, and then a stair that's cut for giants. Every step comes up to your chest. Next to it there's another, small and neat, with a rail. They were both made at the same time, by the same person. They go up side by side.]], { light = -60 }) } }
