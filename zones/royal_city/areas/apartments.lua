-- The king's own rooms, up the great stair (design/sub_zones.md, section 10).

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.palace')
local N = c.named

c.zone:area{
    id = 'apartments', at = { 68, 53 }, z = 1,
    rows = {
        'B-N-Q',
        '  |  ',
        'D-S-W',
        '|    ',
        'T    ',
    },
    legend = {
        S = N('royal_landing', 'The Royal Landing', [[The stair comes up under a round window, and the window's been papered. Four doors lead off. There's a chair for the guard, and a nail over it for his supper, and a smell of oil paint.]], { spawn = c.lair(4800, 4804, 3, 5) }),
        N = N('nursery', 'The Nursery', [[A room with two small beds in it, and two wooden swords. The rocking horse has been painted black, badly, by two people. One of them did the legs. The paint's gone on the wall, and there's a height chart: A. C. A. C. A.]]),
        B = N('kings_bedchamber', 'The King\'s Bedchamber', [[A bed like a ship, and a hard little cot in the corner that's the one slept in. On the table a stack of paper has the same three words at the top of each sheet: "My dear Corvane." There isn't any more on any of them.]]),
        Q = N('queens_room', 'The Queen\'s Room', [[Nothing's been moved here since she died. Her picture's over the hearth: a dark woman on a road, laughing at somebody's hat. Whoever told Agnes Lisle to paint out the road never had the face to come in here.]]),
        D = N('dressing_room', 'The King\'s Wardrobe', [[Robes of state hang on wooden kings along the wall. Behind the last there's a plain brown travelling suit. It's been let out twice, and never worn, and the boots have been broken in.]], { spawn = c.lair(4801, 4802, 3) }),
        W = N('west_window', 'The Listening Room', [[A cupboard with a chair in it, and brass tubes. The labels say what's on the other end. A book lies on the shelf, with the king's words in it for each day. Mostly it's "Any post?"]], { spawn = c.lair(4801, 4803, 3) }),
        T = N('kings_window', 'The North Window', [[A small stair, a small room, a small window. This one was missed. It looks out over the wall, a long way, to white hills. There's a cushion on the sill with two hollows in it, for elbows.]]),
    },
    links = c.links('apartments'),
}
