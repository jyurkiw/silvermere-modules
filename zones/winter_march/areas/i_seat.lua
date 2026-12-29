-- The Seat (design/sub_zones.md, 9): a hill with a chair on it.

local sm = sm or require('tools.mock_sm.mock_sm')
local kit = sm.require('packs.winter_march.kit')
local rb, N, reads = kit.rb, kit.named, kit.reads

kit.area{
    id = 'seat', at = { -4, 116 }, z = 0, cold = true, spawn = kit.NOBODY,
    rows = {
        '        K',
        '        |',
        '  c-5-c-A-c-6-c',
        '  |           |',
        '  c   c-c-c   c',
        '  |   |   |   |',
        '  L   6   5   D',
        '  |   |   |   |',
        '  c-c-c   c-c-c',
        '       \\ /',
        '        G',
        '        |',
        '6-c-c-c-c-c-c-c-5',
        '|               |',
        'c     P-c-H     c',
        '|       |       |',
        'c-c-5-c-c-c-6-c-c',
        '        |',
        '        F',
        '        |',
        '        E',
    },
    legend = {
        c = { name = 'The Kneeling Hill', spawn = kit.wild(6080, 6082, 2), texts = {
            [[They're kneeling all the way up, row above row, with their heads down. You've got to turn your shoulder to get between. It's not a guard. They're only as near as they could get.]],
            [[Crowns lie about on the snow here, as if somebody had been trying them on. There's a gold one, a paper one, and one made out of daisies, all frozen. None of them can have been any good.]],
            [[The path goes round the hill, trodden down hard by people who weren't sure. It goes round and round. Then there's a place where they've each left it, and gone up.]],
            [[A soldier in the old hill gear is kneeling with his bow laid down in front of him, and next to him there's a king with a sceptre, and next to him there's a boy with a sled. They're holding each other's sleeves.]],
            [[It's stopped being cold. That's worse. It feels like nothing. You look down to see that you have still got feet.]],
            [[A wind comes down off the top, very steady. If you stand and listen it's all names. They go by one at a time, quite softly, each of them in a different voice. They're asking.]],
            [[The snow's blue here, with a light under it. You can see hands, down there, pressed against the under side, open, and all of them small with distance.]],
            [[There's a child's sledge, and a pike, and a prayer book, and a wedding shoe. People have put things down here, to have both hands free.]],
            [[Behind you there's all of it, laid out like a map: the villages, the road, the roof with the banner, the thin black line of the wall. And there, very small and straight, there are the others, who never came up here. They said that they'd wait.]],
            }, details = { 'Somebody says your name, up there, as if they\'d just read it.', 'The kneeling ones all breathe in.', 'It would be so easy.', 'A glove takes hold of your hem, and lets go.', 'You say out loud who you are, just to hear it.' } },
        ['5'] = { like = 'c', spawn = kit.lair(6080, 6081, 2) },
        ['6'] = { like = 'c', spawn = kit.lair(6081, 6082, 2) },
        E = N('hill_foot', 'The Foot of the Hill', [[A stone's set up here at the foot of the hill, a boundary, with a hearth cut on it. It's old hill work. Somebody has sat with his back to it: there's a place. From here he'd see the road south. It's the best view of it that there is.]]),
        F = N('first_step', 'The First Step', [[There's a step cut in the hill, and it's a good one, with a riser of flat stone. He made that. There's another above it, then another, worse. They stop after the fourth. It was about then, you'd say, that he gave up on visitors.]], { spawn = kit.lair(6080, 6080, 2) }),
        P = N('his_shelter', 'The Watchman\'s Shelter', [[It's a lean-to of turf, just big enough to lie down in. There's a pot, a spoon, and a bed of heather. Pegged up inside there's a bit of hide with marks on it. He'd drawn up a list, what they'd be bringing: BREAD. BROTHER'S KNIFE. HONEY. NEWS.]], { cold = false, spawn = kit.NOBODY }),
        H = N('beacon', 'The Beacon', [[A cone of logs as high as a house, thatched with turf to keep it dry. It's never been lit. It was for if he saw anything. On the south side he's built a little screen, so that they'd know that it was for them. He'd kept back a torch.]], { spawn = kit.wild(6080, 6082) }),
        G = N('champions_gate', 'The Champion\'s Gate', [[Two standing stones, and a lintel, and something the size of a hay-barn's sitting under it with a sword across its knees. It gets up. It takes quite a time. It's snowing, inside the helmet.]], { spawn = kit.elite('winter_march_monsters:empty_champion', { 'winter_march_monsters:crownsman', 'winter_march_monsters:crownsman' }, 3) }),
        L = N('ladies_bower', 'The Ladies', [[A ring of white chairs. They sit very upright, with a bit of sewing each: they're making a coat. It's nearly done. One of them holds it up against you, with her head on one side, and takes a pin out of where her mouth isn't.]], { spawn = kit.lair(6082, 6082, 3) }),
        D = N('heralds_stand', 'The Heralds\' Stand', [[A platform of ice with a rail, looking over the whole country. They're reading out of a book, by turns, without stopping. For a second you'd thought it was her, in the chapel. But she says each of them as if he'd answer.]], { spawn = kit.lair(6081, 6081, 3) }),
        A = N('before_the_seat', 'Before the Seat', [[It's a flat place under the top, where you'd stand to get your breath. No one's kneeling here. There's an axe stuck in the ground, and a banner, and a bishop's staff, each frozen where somebody had planted it. This is where people stand and make their speech.]], { spawn = kit.elite('winter_march_monsters:empty_champion', { 'winter_march_monsters:crownsman', 'winter_march_monsters:cold_lady' }, 3) }),
        K = N('the_seat', 'The Seat', [[It's three stones, put together for a chair, in a ring of trampled snow. That's all that there is up here. There's a coat sitting in it with the hood up and a ring of ice on the hood, looking south. In front of it there are some small white pebbles, laid in tens. The wind drops. He's
              heard somebody on the step.]], { spawn = kit.boss('hollow_king') }),
    },
    links = { { 'hill_foot', rb.S, 'seat_road' } },
}
