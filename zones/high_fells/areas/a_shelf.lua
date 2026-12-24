-- The near side (design/sub_zones.md, 1): Dagna Deepdelve's shelf, under the end of the road, and the bridge that's only there for those who
-- put it back: northwest is a way at the lip for anybody to try, because that's where the road goes (story/crossing.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.people')
local zone, rb, N = c.zone, c.rb, c.named
local SAFE = { 'Protected' }


zone:open_road {
    name = 'The Lip of the Gorge', to = 'bridge_1',
    desc = [[The paving runs out over the edge for a yard and ends. Across the gorge it starts again, neat as you like. Two stumps of stone show where a bridge stood. It's much too far to jump. A stair's been
      cut in the broken edge, down to a shelf where there's smoke, and somebody hammering.]],
    exits = { northwest = 'high_fells:bridge_1', down = 'high_fells:shelf_stair' },
}

zone:area {
    id = 'shelf', at = { -4, 4 }, z = -1,
    rows = {
        '  W-S  ',
        '  |/|  ',
        'G-C-Y  ',
        '  | |\\ ',
        '  H T F',
    },
    legend = {
        F = N('shelf_stair', 'The Broken Stair', [[Somebody has cut steps in the edge of the road, very square, going down. The shelf below was where the masons had their huts. There's a chalk mark at every step, and at the ninth
          one it says NOT THIS ONE.]]),
        Y = N('stone_row', 'The Numbered Stones', [[Great white blocks stand on rollers all along the shelf, each cut like a slice of cake. There's a number on the underside of every one, in the same firm hand. They go from one
          to forty-one, with some gaps, and in each of the gaps there's a jar with a flower in it.]], { flags = SAFE,
            commands = c.reads('stones', { 'One to eight. Ten to thirteen. Fifteen to twenty. Twenty-two. Twenty-four to twenty-nine. Thirty-one to forty-one.', 'You go along the row again. That\'s five she hasn\'t got: '
                .. 'nine, fourteen, twenty-one, twenty-three and thirty.', 'Twenty-one would be the middle one.' }) }),
        S = N('stone_yard', 'The Stone-Yard', [[A bridge stands here, right across the yard, and it comes up to your knee. It's made of forty-one blocks of soap. There's a little cart on top of it with a mouse in the shafts, asleep. Under the
          third stone from the left there's a hole, and a matchstick next to it.]], { flags = SAFE }),
        W = N('winch', 'The Winch', [[A windlass as big as a mill wheel is bolted to the rock, with a handle on each side of it and rope as thick as your arm. A chair hangs from the hook, out over nothing. It's a kitchen chair. It's got a
          cushion. A slate says SIT, and under that, HOLD ON.]], { who = 'dagna_deepdelve',
            commands = c.reads('slate', { 'SIT, says the slate. HOLD ON. And on the back, for those who go round behind it to look: RING WHEN YOU WANT TO COME UP.' }) }),
        C = N('sail_barrel', 'Under the Sail', [[An old brown sail has been slung between two rocks to keep off the wind, and mended until there's more mend than sail. A barrel stands under it, for sitting on, and a pot of needles is on the
          boil. It isn't comfortable. It's very clean.]], { who = 'corm_haddow', shop = 'corms_barrel', flags = SAFE }),
        H = N('dagnas_hut', 'Dagna\'s Hut', [[One room, and a stove. The four beds are for whoever's here. Every wall has the same drawing on it, an arch, a hundred times over, from when she was very small up to now. In the early ones there's
          somebody standing on it, waving.]], { flags = SAFE }),
        T = N('shelf_stores', 'The Stores', [[Coils of rope and boxes of candles are stacked up in a cleft of the rock, with a tarpaulin over them and a boy on top. A weathercock's been nailed to the tarpaulin. It's been a real cock at some
          time, and it still goes round.]], { who = 'gully', shop = 'shelf_stores', flags = SAFE }),
        G = N('goat_ledge', 'The Goat\'s Ledge', [[The shelf gets narrow here, and then it gets silly. You can see down to the river, a grey thread with white knots in it, and across to a tollhouse with a light. There are droppings all down the rock,
          a little way apart, like a path for somebody with small, sure feet. You could climb.]]),
    },
    links = (function() local l = c.links('shelf'); l[#l + 1] = { 'shelf_stair', rb.U, zone.last }; return l end)(),
}

zone:area {
    id = 'bridge', at = { -4, 4 },
    rows = { '4      ', ' \\     ', '  3    ', '   \\   ', '    2  ', '     \\ ', '      1' },
    legend = {
        ['1'] = N('bridge_1', 'On Brunna\'s Bridge', [[The new stone's white, and the joints are so fine that you find them with a fingernail. It rises in front of you like the back of something asleep. Nobody's worn a path in it yet. You're
          doing that.]]),
        ['2'] = N('bridge_2', 'On Brunna\'s Bridge', [[There's nothing under you but a yard of stone, and then two hundred yards of morning. The wind leans on the parapet. The parapet leans back. Someone's cut a daisy on the inside of it, and next
          to it there's a new one, not so good.]]),
        ['3'] = N('bridge_3', 'The Crown of the Bridge', [[This is the top of the arch, and the stone in the middle's number twenty-one. It was a king's footstool for twenty-two years, and it's a bit polished. If you stand still, you can feel all the
          others leaning on it.]]),
        ['4'] = N('bridge_4', 'On Brunna\'s Bridge', [[The bridge comes down to the far side as neatly as a hand on a table. There's a lamp on a bracket, lit. Below, the river makes a small noise about it. There's a troll down there, looking up,
          with his mouth open.]]),
    },
    links = c.links('bridge'),
}
