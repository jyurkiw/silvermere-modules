-- Ysolde's Drift (design/sub_zones.md, 1): the tunnels in the snow that fills the pass, and the road under them with forty wagons on it.

local sm = sm or require('tools.mock_sm.mock_sm')
local kit = sm.require('packs.winter_march.kit')
sm.require('packs.winter_march.story.way_in')   -- first: it opens the road that this area is at the end of
sm.require('packs.winter_march.monsters.a_drift')
sm.require('packs.winter_march.monsters.b_people')
local rb, N, reads = kit.rb, kit.named, kit.reads

kit.area{
    id = 'drift', at = { -5, 13 }, z = 0, spawn = kit.NOBODY,
    rows = {
        '      .-.-H-.-1',
        '     /    |    \\',
        '  1-.   .-.     W',
        '    |   |       |',
        '    .-2-.   B-.-.',
        '      |  \\  |',
        '    1-.   Y-.-2',
        '    |    /     \\',
        '    .-.-.   1   .',
        '       \\|   |  /',
        '      R-.-.-.-.',
        '      |   |   |',
        '      2   .   1',
        '       \\  |  /',
        '        .-.-3',
        '        |  /',
        '        .-P-K',
        '          |',
        '          ,-L',
        '          |',
        '        N-,',
        '          |',
        '          ,',
        '          |',
        '          M',
    },
    legend = {
        [','] = { name = 'A Way Through the Snow', spawn = kit.wild(6000, 6001), texts = {
            [[The tunnel's just high enough for a child, and it gets out of your way as you come, a little grudgingly. The light is blue, and from
              nowhere. Behind you it has thought better of it, and closed to the width of a cat.]],
            [[Snow goes up on both sides, laid down in bands as thick as your arm, grey and white and grey. That's a night, and a day, and a night.
              Somebody could count them. There's a thumbnail mark beside each, up to about four hundred.]],
            [[The roof here has been pressed up by a hand. You can see where the fingers went, and the heel, over and over, a small hand. It's
              all the way along.]],
            }, details = { 'It\'s warmer than it was outside. Snow is, if you\'re under it.', 'Something clicks, up in the blue, and settles.',
            'Your own breath has frozen on the wall, from the last time anybody was here.' } },
        ['.'] = { name = 'Ysolde\'s Drift', spawn = kit.wild(6000, 6002), texts = {
            [[A passage like the inside of a vein, blue and smooth, bending where it feels like it. When you put a hand on the wall there's a beat in
              it, very slow. You could walk the whole length of the passage between one and the next.]],
            [[A fir tree stands in the snow, whole, with its lower half in the tunnel. It still has a bird's nest in it. There are three eggs in the
              nest. They'd be older than some of the people on the road.]],
            [[The floor drops three steps here, cut with a shovel by somebody in a hurry. They'd come up from below. There's no mark of anybody
              having gone down again.]],
            [[Boots stick out of the roof, a pair of them, toes down, well mended. The rest of him is up there in the blue, with his arms out, like
              a man in deep water who's just let go of the edge.]],
            [[This stretch is clear ice, and there's a face in it, on the other side, close up. It isn't a face when you go near. It's a grey rock and
              two pebbles. You go past it a little faster, all the same.]],
            [[The tunnel splits round a pillar of old hard snow, and meets again. On the pillar somebody has scratched ARE THEY ALIVE, and under it, in a
              rounder hand, KNOCK AND SEE.]],
            [[A long stake painted in red and white rings, for showing how deep it had got to, stands up through the floor and goes on through the roof.
              The hospice used to put them out along the road. It's got forty rings. You're at the thirty-first.]],
            [[It's quite silent. It's so silent that after a time you hear the snow, which makes a noise like somebody thinking about something else.]],
            [[Here the roof's come down and been put back. The patch is newer, and whiter, and the handprints on it are pressed in deeper than they needed to be.]],
            [[A mitten hangs on a twig that's frozen into the wall, where anybody who'd lost it would see it. It's a grown man's. It has been here a long time.]],
            }, details = { 'From somewhere underneath there comes a knock.', 'Knock, knock, says the floor.', 'A thread of snow runs down the wall, and stops when you look.',
            'There are white hairs in the snow, at about the height of your knee.', 'The light goes slowly to grey, and slowly back to blue.', 'It smells of cold iron and, very faintly, of flour.',
            'Something has slept here, curled up tight.' } },
        ['1'] = { like = '.', spawn = kit.lair(6000, 6001, 2) },
        ['2'] = { like = '.', spawn = kit.lair(6000, 6003, 3) },
        ['3'] = { like = '.', spawn = kit.elite('hospice_hound', { 'pass_lynx', 'snow_tick' }, 2) },
        M = N('drift_mouth', 'Inside the Snow', [[You're standing in the snow as you'd stand in a hall. It's blue in here. The wall that you came in by has a hand's print on this side of
              it as well, very small, and the edges of it are still wet. The way on goes north, and has to be stooped for.]], { spawn = kit.NOBODY }),
        N = N('monks_niche', 'A Monk\'s Niche', [[A stone hutch stands by the buried road, with a bench in it, a lamp, and a saint with no nose. The hospice built them a mile apart, for travellers to sit down in and be found. There's a
              board over the bench with something carved on it.]], { flags = kit.SAFE, spawn = kit.NOBODY,
              commands = reads{ board = { 'It says:', '"SIT IF YOU MUST. SLEEP IF YOU ARE A FOOL. KEEP MOVING AND WE SHALL FIND YOU. The Brothers of the Pass."' } } }),
        L = N('bell_post', 'The Bell Post', [[A post with a bell on it, for ringing in fog, so that the brothers would know where to dig. The snow has got inside the bell and packed it. You can move the
              rope, and it moves the bell, and nothing comes out.]]),
        P = N('shaft', 'The Carters\' Shaft', [[A shaft has been dug up from below, straight up, with shovels, a bucket and a cartwheel. It stops here. There are knuckle marks in the roof over it, close
              together, and a dent where they'd tried a pole. It goes down to the old road. They'd ninety feet still to do.]]),
        K = N('blue_cup', 'The Cup', [[A little round room, as if a bubble had been left in the snow. Whoever is holding the pass up forgot this bit, or likes it. There's a robin in here. It's alive. It looks you over,
              finds that you've no crumbs, and goes back to being cross.]], { flags = kit.SAFE, spawn = kit.NOBODY }),
        R = N('breathing_hole', 'The Breathing Hole', [[A hole the width of a barrel comes down through the snow from the sky, and there's a star in it, in the middle of the day. Everything that lives in the drift comes here for the air. There are
              bones round it, sorted by size.]], { spawn = kit.lair(6001, 6004, 3) }),
        B = N('hanging_boots', 'The Pilgrims', [[Eleven people are standing in the wall in a line, holding on to one rope. They were three hundred years dead before any of this started. The front one's a monk. He's looking back over his
              shoulder, and counting.]], { spawn = kit.lair(6000, 6002, 2) }),
        W = N('snow_window', 'A Window in the Snow', [[The ice is as clear as a pane, here, and as thick as a church, and you can see out of the west side of the pass. There's a valley down there that isn't on the map, with green in it. Then the
              cloud goes over.]]),
        Y = N('still_place', 'The Still Place', [[This is the middle of it. The snow comes in from all sides, and stops at a woman. She stands with her two hands flat against it and her forehead down between them, like somebody holding a door. Her hair's gone
              into the wall. The floor by her feet has been knocked on, from below, till it's worn thin.]], { who = 'ysolde', flags = kit.SAFE }),
        H = N('drift_head', 'The Top of the Drift', [[The tunnel comes up into daylight by a flight of steps in the snow, swept, with ashes on them. A line of washing is strung over the top. It's frozen as stiff as a row of doors.]],
              { flags = kit.SAFE, spawn = kit.NOBODY }),
    },
    links = { { 'drift_head', rb.N, 'hospice_yard' }, { 'shaft', rb.D, 'foot_of_shaft' } },
}

kit.area{
    id = 'buried_road', at = { -2, 11 }, z = -1, spawn = kit.NOBODY,
    rows = {
        '    G',
        '    |',
        '  .-;-.',
        '    |  \\',
        '  T-;   ,',
        '    |   |',
        '  .-;-.-,',
        '  | |',
        '  3 ;-,',
        '    |',
        '  .-;-3',
        '    |',
        '    F',
        '    |',
        '  .-;',
        '    |',
        '    E',
    },
    legend = {
        [';'] = { name = 'The Buried Road', spawn = kit.wild(6002, 6003, 2), texts = {
            [[The north road, as it was on the last night anybody drove on it. The wagons stand nose to tail with the snow for a roof. ROYAL STORES, says the tilt of this
              one. Its lamp has burned out, and been filled with goose fat, and burned out again.]],
            [[A wagon with its pole up. The team went on without it, a little way. It's loaded to the hoops with loaves, square ones, twelve to a tray, and there isn't a spot of
              mould on any. They'd break your teeth. They'd have done, for somebody, a stew.]],
            [[Somebody made a home of it under this wagon, for a while. There's a blanket hung for a wall, and a row of bootnails driven into the axle, one for every day. They're neat, to
              begin with. There are sixty-one.]],
            [[The road's jammed here. Three wagons tried to turn round together. You can read the whole of the quarrel in the ruts, and see the place where they gave it up, and sat down
              side by side.]],
            [[Dead mules stand up to their knees in ice, ears forward. Not one of them has been eaten. The carters must have talked about it. BESSIE, says a bit of slate round one neck, and on the
              other side of the slate, NO.]],
            }, details = { 'The snow overhead is dented all along, by shovels.', 'You can hear a shovel, further up.', 'There\'s a trodden place, where men have stamped to keep warm.', 'It smells like a baker\'s with the fire out.', 'A chain moves.' } },
        ['.'] = { name = 'Beside the Wagons', spawn = kit.wild(6002, 6003), texts = {
            [[There's just room to get by between the wheels and the snow. Somebody has gone this way often enough to wear it smooth, sideways, with a lamp. The soot's all along the wall at the height
              of a man's chin.]],
            [[A scrape in the bank, made with a cooking pot, has a boy's cap in it and a ball made of rag. He was somebody's lad, along for the ride. The tunnel that goes on from the scrape is
              only as wide as a boy, and it goes up. It goes up a long way.]],
            [[A barrel of herrings has been opened. They've eaten all of the herrings, and then the brine, and then they've sucked the staves.]],
            [[A pack of cards is laid out on a tailboard, four hands, face down. If you turn them up, one of them was winning.]],
            } },
        [','] = { name = 'A Hound\'s Digging', spawn = kit.wild(6000, 6002), texts = {
            [[Not a man's work: the floor's all claw marks. It's been dug by something big, and in earnest, and it goes from one wagon to the next. There's a scrap of blanket at each, pulled
              out as far as the light, and licked.]],
            [[Dug out by paws. At the end there's a carter, laid on his back, with snow brushed off his face and an empty little barrel set by his hand. She did her best.]],
            [[The digging goes round and round here in a ring, and there's a nest of straw and white hair in the middle. A rope's end has been chewed by a great many small teeth.]],
            } },
        ['3'] = { like = '.', spawn = kit.lair(6002, 6003, 3) },
        F = N('foot_of_shaft', 'The Foot of the Shaft', [[The carters' shaft goes up into the blue from here, and it's all pegged with bits of spoke to climb by. They drew lots for who'd dig. The straws are still in the hat: there's a
              short one left.]], { spawn = kit.wild(6002, 6003) }),
        T = N('tally_wagon', 'The Tally Wagon', [[The quartermaster's own wagon, with a desk let down from the side, a stool, and a good brass inkwell with black ice in it. The waybills are on a spike. The top one's got a black
              horse on it, and somebody's thumb, in flour.]], { spawn = kit.wild(6003, 6003) }),
        E = N('last_wagon', 'The Last Wagon', [[The fortieth wagon has its tailboard down, and a lantern hung from it, so that nothing coming up behind in the dark should run into them. Behind it the snow goes up like the wall of a house. That was
              the way home.]], { spawn = kit.lair(6003, 6003, 2) }),
        G = N('lead_wagon', 'The Face of the Digging', [[The front of the train. The lead wagon has been stripped to its axles for planks, and past where the mules were there's a tunnel, eleven feet long, as square as a table. The end of it
              is fresh. Something in the snow overhead shifts, and mutters. You're right underneath her.]], { spawn = kit.boss('wagon_master') }),
    },
    links = { { 'foot_of_shaft', rb.U, 'shaft' } },
}
