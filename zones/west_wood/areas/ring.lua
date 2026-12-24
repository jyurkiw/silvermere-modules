-- The druids' ring (design/sub_zones.md, 7): the avenue, the oakwood, the yews where Father Yew listens, and nine stones, for 19 to 21.
-- Sister Elder's hut is safe.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local people = sm.require('packs.west_wood.monsters.people')
local kinds = sm.require('packs.west_wood.monsters.ring')
local rb = kit.rb

local WILD, OAKS = kit.wild(2500, 2502, 1), kit.wild(2501, 2502, 2)
local ASKERS = kit.lair(2500, 2500, 2)
local OAK = kit.elite(kinds.WALKING_OAK, { kinds.MISTLETOE }, 2)
local DIM = -50

zone:area{
    id = 'ring', at = { -62, 13 }, z = 0,
    rows = {
        '            o-2-o K-o-3',
        '           /     \\|    \\',
        '  y-4     3       o     2',
        ' /|  \\   /        |     |',
        'y F   y-2         2   o-o',
        '|     |  \\       / \\ /   \\',
        '4     y   o-5-n-5   o     o-H',
        ' \\   /      | | |',
        '  y-y       n-A-n',
        '            | | |',
        '            5-n-W',
        '           /     \\',
        '        E-d       a     b',
        '          |        \\   /',
        '          d         7-b',
        '         /          |',
        '        d         1-a',
        '        |        /   \\',
        '        6       b     7',
        '       /        |      \\',
        '      d         b     b-a',
        '      |          \\   /  |',
        '      Z           b-1   a',
        '                 /       \\',
        '              1-b         B',
    },
    legend = {
        B = { id = 'avenue_foot', name = 'The Foot of the Avenue', spawn = WILD, light = DIM, desc = [[Two lines of
            standing stones go up the hill from here, no higher than your waist, and worn. People used to touch each
            one. A pair of wooden shoes stands beside the first, and there's a long row of other shoes behind it.
            Nobody's come back for theirs.]] },
        a = { name = 'The Avenue', spawn = WILD, light = DIM, texts = {
            [[The stones go up on either hand, in pairs. The grass between them has been worn to a groove, all one
                way: up.]],
            [[Something's been hung on each stone along here: a ribbon, a cup, a baby's shoe. It's what people brought
                when they came to ask for something. A few came back, and hung up a second one.]],
            [[The avenue bends to go round nothing at all. The grass in the bend's very long. If you step in it, all
                the birds stop.]],
            [[You can hear them now. It's a mutter, like a mill or a sea, that never quite turns into words. It comes
                from all round, and it has been going on so long that the stones have a hum to them.]] } },
        ['7'] = { like = 'a', spawn = ASKERS },
        W = { id = 'the_way_in', name = 'The Ring\'s Threshold', spawn = kit.lair(2500, 2500, 2), light = DIM, desc = [[Two
            of the nine stones stand close here, for a door. A heap of iron's been left by them, knives, nails and
            horse brasses, by people with manners. The muttering's as thick as porridge. Every druid in the ring
            breathes in at the same time.]] },
        n = { name = 'The Nine Stones', spawn = ASKERS, light = DIM, texts = {
            [[The stone's twice your height, and leans in like somebody hard of hearing. A druid's standing with his
                forehead against it. There's a dent in the stone where his forehead goes.]],
            [[This one has fallen, and been put back up, and fallen. An asker's sitting with his back to it, asking.
                There's a bowl of water by him, full, and a green skin on it. He hasn't had time.]],
            [[Moss has covered the stone, and the druid beside it, and it hasn't troubled to go round. You see two
                eyes open in the green. They look at you as you'd look at a clock.]] } },
        ['5'] = { like = 'n', spawn = kit.lair(2500, 2502, 2) },
        A = { id = 'the_ring', name = 'The Middle of the Ring', spawn = ASKERS, light = 0, desc = [[Eight tall stones
            stand round you, and here is the ninth, flat, and low, with a hollow in it that has been sat in. Nobody's
            in it. A cup has stood beside it long enough to leave a ring. They've left the place for her exactly as it
            was, and they all face it.]] },
        o = { name = 'The Oakwood', spawn = OAKS, light = DIM, detail_pct = 50, texts = {
            [[These are the old oaks, the ones the rest of the wood is about. They're not tall. They're wide, and low,
                and every one has settled into itself like somebody in a chair.]],
            [[Moss to the ankle, a green dark, and mistletoe up in the forks like lamps nobody lit. There's a sound of
                somebody pacing up and down. It comes every ten minutes or so. It's an oak.]],
            [[A furrow goes through the leaves here, two feet deep, fresh, and it's got roots in it. Something's
                dragged itself from one side of the clearing to the other. There's an oak standing at the end of it,
                looking innocent.]],
            [[Acorns fall. They fall in threes, and wait, and fall in threes. You stop and put your hand on the trunk,
                and they start to fall quicker.]] },
            details = { 'There\'s a rope swing on one, going gently.',
            'White petals lie on the moss, and there\'s no hawthorn near.', 'Something laughs, upside down.',
            'You\'d swear there were five of those.', 'The mutter carries even here.' } },
        ['2'] = { like = 'o', spawn = kit.lair(2501, 2502, 2) },
        ['3'] = { like = 'o', spawn = OAK },
        H = { id = 'heath_gate', name = 'The Heath Gate', spawn = OAKS, light = DIM, desc = [[The heather stops at a
            line of oaks, just as if it had been told. Wolf prints come up to the line in hundreds, and not one goes
            over it. There's a deer skull on a stake with flowers in its eyes, fresh today.]] },
        K = { id = 'kings_oak', name = 'The King\'s Oak', spawn = OAKS, light = DIM, desc = [[A king was crowned under
            this one, before there was a Highcrown. The iron ring for his horse has gone in so deep that there's only
            a dimple. Somebody has nailed a royal order to the trunk, with one nail, through the seal. It's been
            rained on for twenty-two years. All you can read is KEEP.]] },
        b = { name = 'The Hawthorn Brake', spawn = WILD, light = DIM, texts = {
            [[Hawthorn, all in flower, and it isn't the season, whatever season it is. It smells of honey, and then of
                something that has died. The petals come down without stopping, and there are never any fewer.]],
            [[Paths have been cut in the thorn for one to walk alone. At each turning there's a stone to kneel on,
                with two hollows in it. The hollows are very deep.]],
            [[A robe hangs in the thorn. It's empty. There are roots coming out of the bottom of it, going down into
                the ground, and a pair of sandals set tidily to one side.]] } },
        ['1'] = { like = 'b', spawn = kit.lair(2500, 2501, 2) },
        y = { name = 'The Yews', spawn = kit.wild(2500, 2502, 2), light = -100, texts = {
            [[It's black under the yews, and nothing grows, and nothing makes a noise. The needles take your footsteps
                and don't give them back. The mutter stops at the edge. It's quiet in here so that somebody can hear.]],
            [[Yew trunks go up like flayed muscle, red and purple. There's a line of druids sitting along a root, with
                their ears to the ground, in order of age. The last one isn't very old. She shakes her head at you:
                not now.]],
            [[A long staff has been driven into the ground with a cord on it, and the cord's got a knot for every time
                he heard them. It's all knots. There's a second staff next to it.]] } },
        ['4'] = { like = 'y', spawn = ASKERS },
        F = { id = 'listening_yew', name = 'The Listening Yew', light = -100, spawn = kit.boss(kinds.FATHER_YEW), desc = [[One
            yew, hollow, forty feet round, and a man could lie down in it. He's worn a place at the bottom for his
            head. Three askers kneel by the wall. A silver cup's on a ledge, by itself, with a clean cloth under it.
            If you hold quite still you can hear it: left, right, left, right.]] },
        d = { name = 'The Asking Way', spawn = WILD, light = DIM, texts = {
            [[The path goes down between banks of fern towards water. All the druids who came this way walked in one
                another's steps, and there's a stair of footprints a hand deep.]],
            [[A row of hurdles stands beside the way, with a blanket on each. They used to carry them back, when they
                fell down. The last few blankets are still folded.]],
            [[Alders have begun to stand among the oaks, with their feet wet. They're all leaning over the way to look
                at whoever's coming. A few have been wounded, and it's red.]] } },
        ['6'] = { like = 'd', spawn = ASKERS },
        E = { id = 'elders_hut', name = 'Sister Elder\'s Hut', light = 0, flags = kit.SAFE, spawn = kit.person(people.ELDER), desc = [[Six
            live hazels have been bent over and tied for a roof, and it's in leaf. There's a pot on a fire, a stool,
            and a bed. A string of onions hangs by the door. It's so ordinary that you want to sit down, and there's a
            second stool.]] },
        Z = { id = 'waters_edge', name = 'The Water\'s Edge', spawn = ASKERS, light = DIM, desc = [[The ground stops
            being ground. Ahead it's black water, and red-stemmed trees standing in it. A druid's coat has been folded
            on the last dry stone with a pair of spectacles on top. There's a causeway, of sorts. It's roots, and
            they're moving a little, like the fingers of somebody asleep.]] },
    },
    links = { { 'avenue_foot', rb.SE, 'west_end' }, { 'heath_gate', rb.E, 'wolf_3_8' }, { 'waters_edge', rb.S,
    'carr_gate' } },
}
