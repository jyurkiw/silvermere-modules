-- The Holms (design/sub_zones.md, 4): islands with wading between them, for 23 to 25. Crabs that look like islands, people who land things at night, a
-- thicket where the efts' eggs have got to, and three lights that aren't harbours. Dravitt's house is in the south, with a cellar and an upstairs.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local reeds = sm.require('packs.sallow_mere.areas.b_reeds')
local rb = kit.rb

local CRABS, CREW = kit.wild(3301, 3302, 1), kit.wild(3300, 3301, 1)
local FALSE = [[There's a lantern here on an iron crook, lit, and well filled. It shines straight out to sea, or to what does for one. ]]

zone:area{
    id = 'holms', at = { 38, -9 }, z = 0,
    rows = {
        '  B-1           t-2         3-c-3',
        ' /   \\         /   \\       /     \\',
        'N-h   h-1   s-2-M   t-s-s-c       c-W',
        '  |  /   \\ /  |     |     |       |',
        '  1-h-1   s   2-t-t-t     c-3-c-3-c',
        '  |   |    \\      |         |   |',
        '  1   h-s-s-s     d         c   c-L',
        '   \\    |         |         |   |',
        '    F   s         s-s-s-s   3   3',
        '     \\ /         /      |   |  /',
        '      s-4-n     4-E     s   c-c',
        '        |  \\   /        |   |',
        '        n-4 n-n-n       s   3-s-s-A',
        '        |     |  \\      |',
        '        4-n-4-n   4-e   s-s',
        '         \\   /    |        \\',
        '          n-K     4         y-5',
        '                           /   \\',
        '                          5-y-y-y-5',
        '                          |   |   |',
        '                          5   H   y',
        '                          |   |    \\',
        '                          y-y-y-y   Q',
        '                           \\  |    /',
        '                            5-O-y-5',
    },
    legend = {
        N = { id = 'near_holm', name = 'The Near Holm', spawn = CRABS, desc = [[You come up off the last stone on to turf, short and bright and full of thrift. It's the first dry ground for
            two miles, and it knows it. A post has a horseshoe on, points down. Under that somebody has cut: IF THE STONES ARE WET, STAY, and under that: IF YOU
            CAN'T SEE THEM, YOU'VE STAYED.]] },
        B = { id = 'holm_beach', name = 'The Punt Beach', spawn = CRABS, desc = [[A crescent of shell sand just wide enough for a punt and an argument. Keel marks run up it, a lot of them, deep, the way a
            boat goes when she's full. They've been raked over, and whoever did it has left the rake.]] },
        h = { name = 'The Near Holm', spawn = CRABS, detail_pct = 60, texts = {
            [[It was a hill with a farm on. Now it's the top of a hill. There's half an orchard, and then beach, with the other half standing in the water up to
                its elbows.]],
            [[Thrift and sea campion grow over a wall that goes down one side of the island and, you suppose, up the other. The turf's humped here and there. One of
                the humps has shifted since you looked.]],
            [[Rabbits have been here so long that they've forgotten about people. They sit and look at you. Then all of them look, together, at a rock a bit
                behind you.]],
            [[A ring of blackened stones, and bottle ends, and eleven oysters laid out on a plank with a knife. Nobody's here. The bottle's still
                rolling.]],
            [[The wind never stops up here. There's one thorn tree, and it has grown completely sideways, so that the sheep that used to be here could use it for a
                roof. Some wool's in it yet.]] },
            details = { 'There are tracks like a garden fork\'s, going sideways.', 'It smells of tar and warm seaweed.', 'A sunflower husk lands on your sleeve.',
                'The next island\'s nearer than it looks, and wetter.', 'Somebody whistles two notes, and somebody else whistles one.' } },
        ['1'] = { like = 'h', name = 'A Rockery, Perhaps', spawn = kit.lair(3301, 3302, 2) },
        F = { id = 'false_light_near', name = 'A Light on the Near Holm', spawn = kit.lair(3300, 3301, 2), desc = FALSE .. [[There's rock all along the front of it, black, just under the
            surface. A ship's figurehead looks up through the water with her hand out.]] },
        s = { name = 'The Shallows', spawn = kit.wild(3300, 3302, 1), detail_pct = 45, texts = {
            [[You're wading between islands with the current shoving at the backs of your knees. The bottom's ribbed sand, and quite firm, until it isn't. Withies mark
                the way. Two of them have been pulled up and put in somewhere else.]],
            [[Clear water, with weed streaming, and a road under it: you can see the setts, and a drain, and a dropped glove. Little flatfish are lying in the
                ruts.]],
            [[A mast stands up here with the crosstrees just out of the water, and a cormorant on either end, hanging out its wings. There's a rope's end tied on at
                shoulder height, to catch hold of.]],
            [[A bar of black shingle, with a bow wave on both sides, as if the whole island chain were under way. It grinds when you walk on it, and it goes
                on for a moment after you stop.]] },
            details = { 'Something nips, and lets go.', 'A keg goes by, bung up, on business of its own.', 'It\'s an inch deeper than it was.', 'A line of corks bobs, and one goes under.' } },
        t = { name = 'The Tea Holm', spawn = CREW, detail_pct = 60, texts = {
            [[Kegs, two high and nine long, with a sail over them and turf on the sail. From the water you'd take it for a dune. From here you could take it for a
                fortune.]],
            [[Nothing's been put down here by chance. Oars stand by the path, handles towards you. Each hut has a back door, and each back door a boat. A slate on a nail says
                WIND S.W., COLONEL'S OUT, TUESDAY.]],
            [[There's a fire with a kettle on, and a hat on a stick, looking over the wall. It has two holes in it. Someone's sewn up an older one.]],
            [[Tubs of salt pork, bolts of silk and a church organ, all under one tarpaulin. The organ's got a price on. Somebody's crossed it out, and put GO
                ON THEN.]],
            [[A row of boat-sheds, tarred black, with their doors open on black water. The rollers are greased. Over every door hangs a dead lantern with a red pane in, and
                you can work out what red means.]],
            [[A long grave, well kept, with an anchor on. SHE WAS A GOOD BOAT. Next to it are four short ones, and nobody has said anything about those.]] },
            details = { 'There\'s a smell of good tobacco.', 'A dog doesn\'t bark.', 'Someone laughs, indoors, and is told to stop.', 'A rope has been stretched over the path at the height of a shin.',
                'Boots have gone by here, all heel, carrying something.' } },
        ['2'] = { like = 't', name = 'A Landing Party', spawn = kit.lair(3300, 3301, 2) },
        M = { id = 'tally_shed', name = 'The Tally Shed', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:dravitts_boatswain'), { sm.id.monster('sallow_mere_monsters:wet_trader'), sm.id.monster('sallow_mere_monsters:holm_archer') }, 3), desc = [[Everything that comes ashore comes through here to be counted. It's counted on strings, and there are hundreds, hung on
            nails, each knot a keg or a man. Some have one great big knot at the end and nothing after it. There's a high stool, a small desk, and a rope's end, worn shiny.]] },
        d = { id = 'tea_quay', name = 'The Tea Quay', spawn = kit.lair(3300, 3301, 3), desc = [[Here's a proper quay, built out of gravestones, face up. You walk on the beloved wives of half of Sallow. A crane, muffled with
            sheepskin, hangs over the water, and a net of kegs hangs from the crane, and it's still swinging.]] },
        c = { name = 'The Crab Holm', spawn = CRABS, detail_pct = 60, texts = {
            [[It's all stones, round ones, from the size of an egg to the size of a cart. You go from one to the next. The cart-sized ones have grass on, and you learn
                not to step on the grass.]],
            [[A pool left by the water, as clear as gin, with a whole town of small crabs in it, going about sideways. A shadow falls on it. They all go in and
                shut their doors.]],
            [[The beach is covered in shells, broken ones, and all of them are hats, or jugs, or the bowls of pipes. It's what something couldn't digest.]],
            [[Driftwood's piled up along here, white as bone, and some of it's bone. A whale came up the river, once, to see. You walk through her as you'd go
                through a church.]],
            [[Two rocks stand close together, with a gap that you could just get through. The inside edges are scraped clean, and there's a button on the
                ground. The one on the left breathes out.]],
            [[A bench has been set here for the view. IN MEMORY OF ELSPETH MUNT, WHO LOVED THIS HILL. It was the view of a valley. There's a very good
                sunset in it.]] },
            details = { 'Clack, says something.', 'All the stones here have been turned over, lately.', 'There\'s a mitten.', 'A seal looks at you with its head on one side.',
                'It\'s slippery, and then it\'s not, and then it moves.', 'Foam blows across it in lumps.' } },
        ['3'] = { like = 'c', name = 'Grassy Stones', spawn = kit.lair(3302, 3302, 2) },
        W = { id = 'crab_point', name = 'Crab Point', spawn = kit.lair(3302, 3302, 3), desc = [[The island comes to an end in a heap of enormous boulders, all green on the top, all the same shape. A real one has a real tree on. You
            count them again. A paper boat has come ashore in between the last two, just where you'd have to reach.]] },
        L = { id = 'false_light_crab', name = 'A Light on the Crab Holm', spawn = kit.lair(3300, 3302, 2), desc = FALSE .. [[Below it is the prettiest little cove, with a beach of white sand, and a reef
            across the mouth like a jaw. Seven stern-boards have been nailed up along the bank, with names on: Patience, Two Friends, Home.]] },
        A = { id = 'agnes_rock', name = 'Agnes\'s Rock', flags = kit.SAFE, spawn = kit.person(sm.id.monster('agnes_lamp')), desc = [[A rock, with an upturned boat on it for a house. There's a stovepipe, a geranium, a rope to hold on by, and one lantern, and you could eat your dinner off
            it. Eleven stones stand along the top of the boat, small and white. They're not all the same size.]] },
        n = { name = 'The Thorn Holm', spawn = kit.wild(3300, 3302, 1), detail_pct = 60, texts = {
            [[Blackthorn, higher than your head, and so thick that it's been cut like a cheese: tunnels go off through it, square, and just wide enough for a man
                with a keg.]],
            [[It's quiet in here, and green, and everything has a hook on. Bits of cloth are caught all along at shoulder height, like flags. One's got a pocket, with a
                penny in.]],
            [[The tunnel comes to four ways, and four kegs, for seats. There's a pack of cards on one, dealt out for three. You look at the hands. The one with its back to
                the dark was winning.]],
            [[Here's a lambing hut in the middle of the thorns, gone to four posts. Something's been kept in it. There's straw, and it's wet, and there are six dents in the
                straw.]],
            [[A thorn bush has been hung on hinges. It's a gate, and they've left it open. On the back of it's a coat, a cutlass, and a list of whose turn it is to
                bring milk.]],
            [[The thorns have grown over a cart, and up through it. The horse is there too, still between the shafts, very white. 41 OF 60 is chalked on the
                tailboard. So one of them came.]] },
            details = { 'A thorn finds the one gap in your armour.', 'Something\'s dripping, and it\'s not the weather.', 'You can hear the sea, or somebody breathing with their mouth open.',
                'A wren tells everybody where you are.', 'There\'s a footprint with six toes. It isn\'t human.' } },
        ['4'] = { like = 'n', name = 'A Hide in the Thorns', spawn = kit.lair(3300, 3301, 2) },
        E = { id = 'eggs_quay', name = 'The Bottle Store', spawn = kit.lair(3300, 3301, 2), desc = [[Crates of empties, packed in straw, wait to go back over the water. One crate's been shoved to the rear with a coat on it. The
            coat's moving, a little. The label says APOTHECARY, HIGHCROWN, LIVE, THIS WAY UP.]] },
        e = { id = 'eggs_thorn', name = 'A Hollow Under the Thorns', spawn = kit.wild(3300, 3302, 2), desc = [[Something's dug itself a hole here, lined it with hats, and gone out. It has a collection. There's a brass tap, a
            china dog, a wooden leg and a big glass jar, all set out in a row, in order of how shiny they are.]] },
        K = { id = 'eggs_pool', name = 'The Drowned Cowshed', spawn = kit.lair(3302, 3302, 2), desc = [[A cowshed, roof off, with the tide in it. The stalls have name boards: DAISY, BLOSSOM, MRS. PYLE. In BLOSSOM's manger, where it's warm,
            somebody has wedged a jar, and then not lived to come back for it. A hand's still on the lid.]] },
        y = { name = 'Dravitt\'s Holm', spawn = kit.wild(3300, 3301, 2), detail_pct = 60, texts = {
            [[There's a road here, a kept one, with whitewashed stones. It would do for a gentleman's house. The lodge at the side of it is half a lugger, on end, with
                geraniums.]],
            [[A lawn. Somebody mows it. There's a set of bowls out, and a catapult at each corner pointing at the water, and the balls for the one would very nearly do for the
                other.]],
            [[Washing's hung out along the wall: eleven jerseys, black, and one lace petticoat. The petticoat has a cutlass guarding it, stuck in the
                turf.]],
            [[They've a kitchen garden here, in tea chests. Leeks, mostly. The scarecrow's in the uniform of the royal excise, and he has been well
                stuffed. You decide not to look at what with.]],
            [[A mast's been set up in the grass, with a yard, and signal flags. The flags just now say, as near as you can remember it, WE HAVE PLENTY,
                THANK YOU.]],
            [[A stack of good oak boards as high as a house. Every one's got the eel and the ferryman burned in it. They'll have been doors, and pews, and
                someone's stairs.]] },
            details = { 'A curtain moves in the house.', 'There\'s a cheerful smell of onions.', 'Someone\'s playing a fiddle, not badly.', 'A peacock screams. It would.',
                'The gravel\'s been put down so that you\'ll be heard.' } },
        ['5'] = { like = 'y', name = 'A Watch-Fire', spawn = kit.lair(3300, 3301, 3) },
        Q = { id = 'false_light_south', name = 'A Light on Dravitt\'s Holm', spawn = kit.lair(3300, 3301, 2), desc = FALSE .. [[It's the biggest of them, with a silvered dish behind it, off somebody's
            table. You could see it from Fourways. It says, as plain as a light can, come in, it's deep here. It's about a foot.]] },
        H = { id = 'dravitts_gate', name = 'Dravitt\'s Gate', spawn = kit.lair(3300, 3301, 3), desc = [[Two whale's jawbones make an arch, and there's a brass bell, polished, and a mat. It says WIPE THEM. On the other side of the arch is a big, square, comfortable white
            house, with green shutters, and an archer's slit in every one of them.]] },
        O = { id = 'dravitts_hall', name = 'Dravitt\'s Hall', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:dravitts_boatswain'), { sm.id.monster('sallow_mere_monsters:wet_trader'), sm.id.monster('sallow_mere_monsters:holm_archer') }, 2), desc = [[Black and white tiles, a ticking clock, and a stair with a red carpet on. It's the moot hall's carpet: you can see where the
            brass said so. Portraits go up the wall, all of admirals, all in the same coat. There's a trapdoor by the clock with a bar over it, on this side.]] },
    },
    links = { { 'near_holm', rb.NW, 'causeway_2_2' }, { 'holm_beach', rb.NW, 'holm_water_3_2' }, { 'holms_16_0', rb.NE, 'south_water_0_3' },
        { 'dravitts_hall', rb.U, 'molls_room' }, { 'dravitts_hall', rb.D, 'cellar_2_2' } },
}

zone:area{
    id = 'upstairs', at = { 53, -21 }, z = 1,
    rows = { 'm' },
    legend = {
        m = { id = 'molls_room', name = 'The Quarterdeck', spawn = kit.boss(sm.id.monster('moll_dravitt')), desc = [[The whole top floor's one room, with windows all round, and a ship's wheel in the middle of it, that turns, and isn't fixed to anything.
            There's a table laid for one, a feather bed, and a great many barrels of lamp oil. The floor's sanded. You can see everything from here, and so could she.]] },
    },
    links = { { 'molls_room', rb.D, 'dravitts_hall' } },
}

zone:area{
    id = 'cellar', at = { 51, -19 }, z = -1,
    rows = {
        'P-k-C',
        '|   |',
        '6   6',
        '|   |',
        'k-6-k',
    },
    legend = {
        k = { name = 'Dravitt\'s Cellars', spawn = kit.wild(3300, 3302, 2), light = -50, texts = {
            [[Good brick vaults, dry as a biscuit. The bins go up to the roof, and are labelled in a round hand: BRANDY, BETTER BRANDY, BISHOP.]],
            [[Arrows, in sheaves, forty to a stack. There are two stacks, with a rope between them. One has a black horse chalked on it, and the other has a
                crown. They're the same arrows.]],
            [[The steps come down here from a trapdoor. Someone's hung a lantern, a leg of mutton and a pair of handcuffs all on one hook.]] } },
        ['6'] = { like = 'k', name = 'Among the Casks', spawn = kit.lair(3300, 3301, 2) },
        P = { id = 'ensigns_cell', name = 'The Tea Cellar', flags = kit.SAFE, spawn = kit.person(sm.id.monster('ensign_hallow')), desc = [[Tea chests line the walls, and one of them has an officer chained to it. He's made himself a desk, a shelf and a washstand. All
            the plaster within reach has been covered with sums, small and neat. A tray stands by the door, with a napkin.]] },
        C = { id = 'clapper_cellar', name = 'The Boat Cellar', spawn = kit.lair(3300, 3302, 2), desc = [[A slip runs down out of here into black water, under an arch. The boats are tied up to a ring, and it's in the end of a great rusty iron tongue, let into the
            floor. There's a scrape in the stone beside it, where it's swung, all by itself, when the water comes in.]] },
    },
    links = { { 'cellar_2_2', rb.U, 'dravitts_hall' } },
}

zone:area{
    id = 'south_water', at = { 55, -5 }, z = 0,
    rows = { '      o', '     /', '    o', '   /', '  o', ' /', 'o' },
    legend = { o = reeds.OPEN },
    links = { { 'south_water_0_3', rb.SW, 'holms_16_0' }, { 'south_water_3_0', rb.N, 'south_stage' } },
}

-- the bar over to the Crab Holm is only there at low water; the long way is by the Thorn Holm
tide.only('low', 'holms_10_1', 'east', 'There was a bar of sand here, all the way over. There\'s a very smooth place in the water instead, going by quite quickly.')
tide.only('high', 'holms_16_0', 'northeast', reeds.AGROUND)

return true
