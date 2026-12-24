-- The way in, and Tarrant's Hearths (design/sub_zones.md, 1): the burners' camp, their sled way, the coppice north of it and
-- the cut-over south, for 15 and 16. The camp itself is safe while a hearth is lit (events/green.lua).
--
-- The road's end opens to somebody who asks it with nothing in their hands. A board there says so, and so do the runners' marks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local people = sm.require('packs.west_wood.monsters.people')
local shops = sm.require('packs.west_wood.items.shops')
sm.require('packs.west_wood.monsters.rides')
local rb = kit.rb

-- Asked, the wood stands open for as long as it takes a party to go in; after that it's shut again.
local ASKED_FOR = 12       -- seconds
local open_until = -1

zone:open_road{
    name = 'Where the Forest Closes', to = 'gap',
    desc = [[The road goes into the trees and doesn't come out. Trunks stand shoulder to shoulder across it, laced
        with bramble, and the axe marks on them have healed over. You couldn't put your arm through. A sled's runner
        marks go up to the trunks all the same, black with charcoal, and on under them. A burnt board leans beside the
        road.]],
    via = { to = 'west_wood:gap', on = { before_pass = function(_, p)
        if sm.now() <= open_until then return end
        return 'You push, and the bramble pushes back. There\'s no way through that you can see.'
    end } },
}

local END = zone.last
local function at_the_end(p) return p.map == END.map and p.room == END.room end

local BOARD = { 'Burned into the board with a hot iron, in big plain letters:', '    TARRANT, CHARCOAL',
    'And smaller, underneath:', '    "Go up to it with your hands EMPTY. ASK THE WOOD, and mean it.',
    '     It was axes made it like this."' }
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        local what = words[#words]
        if not at_the_end(p) or not what or what:lower() ~= 'board' then return false end
        for _, line in ipairs(BOARD) do p:tell(line) end
        p:say_room(p.name .. ' reads the board.')
    end }
end

local NAMES = { wood = true, forest = true, trees = true, bramble = true, brambles = true }
sm.command{ word = 'ask', run = function(p, words)
    if not at_the_end(p) then return false end
    local what = (words[1] or ''):lower() == 'the' and words[2] or words[1]
    if not what or not NAMES[what:lower()] then return false end
    if (p.weapon or 0) ~= 0 then
        p:tell('The bramble draws together with a noise like knitting. It has seen what\'s in your hand.')
        return
    end
    p:tell('You ask. Nothing happens, for long enough to feel foolish. Then the bramble draws back its hem, and there\'s a way.',
    'green')
    p:say_room(p.name .. ' says something to the trees, and the bramble draws back.')
    open_until = sm.now() + ASKED_FOR
    p:walk('west')
end }

local COPPICE = kit.wild(2000, 2002, 2)
local CUT = kit.wild(2000, 2001, 2)

zone:area{
    id = 'camp', at = { -17, 5 }, z = 0,
    rows = {
        '      O-.',
        '        |',
        '    1-.-1   .-1',
        '   /    |\\  |',
        '.-1     . 1 .   P-1',
        '|          \\|  /  |\\',
        '1           1-.   . 1-.',
        ' \\          | |   |   |',
        '  .         r-r-r .   k G E',
        '  |        /     \\    | | |',
        '  r-r-r-r-r ,     r-r-J-H-D-C-b-a',
        '           /        |   | |',
        '        2 ,   j     h   I F',
        '        | |   |    /',
        '        2 ,   2 2-,',
        '       /  |\\   X  |',
        '      , ,-, ,-W ,-i',
        '      |     |',
        '      2   ,-2',
        '       \\ /',
        '        L',
    },
    legend = {
        a = { id = 'gap', name = 'Inside the Wood', desc = [[The light goes green, and the sound of the road stops as
            if somebody had shut a door on it. Behind you the trunks have closed up again without any fuss. A sled way
            runs west between two banks of bramble, trodden hard and black.]] },
        b = { id = 'sled_way', name = 'The Sled Way', desc = [[The way is just as wide as one sled, and there are
            knots of red wool tied along it at the height of a child's hand. Something keeps untying them. Fresh ones
            have been tied on beside the ends.]] },
        C = { id = 'weighing_place', name = 'The Weighing Place', desc = [[A beam as long as a boat hangs from a
            tripod, with a flat stone at one end and a sled at the other. A little heap of charcoal has been left by
            itself on a stump at the edge of the trees. It's always the same size, and it's always gone by the
            morning.]] },
        D = { id = 'camp', name = 'Tarrant\'s Hearths', desc = [[Turf huts and one patched tent stand about a clearing
            that's black from edge to edge. The stacks are out in the trees all round, like sleeping cattle, and a
            thread of white smoke goes up from each. Everybody here has half an eye on one of them.]], spawn = kit.person(people.HOB), flags = kit.SAFE },
        E = { id = 'tally_hut', name = 'The Tally Hut', desc = [[Shelves have been cut into the turf, and there's
            something on every one of them. The walls are covered in strokes of charcoal, in fives, and they've
            started on the ceiling.]],
            room_type = 'Shop', shopnum = shops.TALLY, spawn = kit.person(people.DILLY), flags = kit.SAFE },
        F = { id = 'healers_tent', name = 'Mother Pym\'s Tent', desc = [[It smells of comfrey, smoke and wet dog.
            There's a bed of bracken with a clean blanket on it, and a wet dog on the blanket. It'll move if it's
            asked.]],
            room_type = 'Shop', shopnum = shops.HEALER, spawn = kit.person(people.PYM), flags = kit.SAFE },
        G = { id = 'long_turf', name = 'The Long Turf', desc = [[It's a long low hut, half dug into the ground and as
            warm as a loaf. Bracken beds run down both sides. There are nineteen, and seven of them have had the
            blankets folded up and left at the foot.]], flags = kit.SAFE },
        H = { id = 'cook_fire', name = 'The Cook Fire', desc = [[A black pot hangs over the only open fire they allow.
            Logs have been drawn up round it, worn to the shape of the people who sit there. One has a cushion, and
            nobody will say whose.]],
            spawn = kit.person(people.NELL), flags = kit.SAFE },
        I = { id = 'toolmaker', name = 'The Toolmaker\'s Bench', desc = [[A lean-to, with a grindstone, a shaving
            horse, and a drift of white shavings to the knee. Heads hang along the back in order of size. Every handle
            points to the door, to be taken up in a hurry.]],
            room_type = 'Shop', shopnum = shops.TOOLS, spawn = kit.person(people.JEM), flags = kit.SAFE },
        J = { id = 'camp_edge', name = 'The Edge of the Camp', desc = [[A ring of ash has been laid on the ground, a
            hand wide, right round the clearing. Inside it there's nothing growing at all. Outside, things have grown
            up to the line and are leaning over it. The sled way goes on to the west.]],
            spawn = kit.person(people.BURNER), flags = kit.SAFE },
        r = { name = 'The Sled Way', spawn = kit.wild(2000, 2001, 1), light = 0, texts = {
            [[The sled way goes on between the banks, and the ruts are polished like slate. Roots have been hacked
                back along both sides. The stumps have each put up a new one, thinner, and there are a great many more
                of them than there were.]],
            [[Coal dust has been trodden in here for so many years that the ground rings. A green shoot stands in the
                exact middle of the way, and it has been stepped round.]],
            [[Something heavy came down the way at a run, and turned over. There's a broken runner in the ditch, and a
                spill of charcoal, and one mitten.]],
            [[The trees have leaned together over the way until it's more of a tunnel. Somebody has propped the lowest
                bough with a forked pole. The bough has begun to grow round the fork.]],
            [[A bar of real daylight falls across the sled way, and it's full of gnats. A log has been dragged into it
                for a seat. The seat is warm, and there's nobody about.]] } },
        ['.'] = { name = 'The Coppice', spawn = COPPICE, detail_pct = 60, texts = {
            [[Hazel stools stand in rows, each with its dozen straight rods, as far as you can see in. Someone laid
                them out with a line, a very long time ago. The rows have started to bend.]],
            [[Ash poles as thick as your wrist go straight up into the light, all of an age, and all swaying together.
                There's no wind down here where you are.]],
            [[This piece was cut last winter, and it's come up higher than your head since. Stacks of cordwood stand
                about in it, squared and pegged, with ivy already over the pegs.]],
            [[Primroses grow between the stools, and somebody has worn a path round them so as not to tread on any.
                The path has a green skin of moss. It hasn't been used this year.]],
            [[The rods grow so close here that you go through sideways. They click together behind you. One of the
                clicks is a good while after the others.]],
            [[A hurdle-maker has worked here. There's the mould, a log bored with ten holes, and nine of ten uprights
                in it, and the tenth is lying across the seat.]],
            [[The stools here are old, and as wide as cartwheels, hollow in the middle. Rain stands in the hollows.
                The leaves at the bottom of the water are from trees that don't grow here.]],
            [[Honeysuckle has got hold of the poles and wrung them into spirals. They'd make good walking sticks.
                Somebody thought so, and has left his knife stuck in one.]] },
            details = {
                'A rag of red wool is tied to a rod.', 'It smells of cut wood, and nothing has been cut.',
                'A wren is telling somebody off.',
                'There are small footprints, with toes.', 'You can still see the smoke from here.',
                'A button hangs from a thorn on a thread.',
                'Nothing has eaten the nuts.', 'Something snuffles, off to one side, and stops when you do.' } },
        ['1'] = { like = '.', spawn = kit.lair(2000, 2002, 3) },
        [','] = { name = 'The Cut-over', spawn = CUT, detail_pct = 60, texts = {
            [[The burners cleared this ten years back. The stumps are still black. Between them the bramble has come
                in shoulder high, and there are lanes through it that nobody cut.]],
            [[Bracken stands over your head, brown at the tips, and moves in one place as if something were walking
                there. It gets no closer, and it doesn't get any further off.]],
            [[An old hearth has left a circle here, thirty feet across, where the ground was cooked. Nothing grew on
                it for years. Now there's one thornbush, in the middle, and it's huge.]],
            [[Foxgloves have come up among the stumps, hundreds of them, all purple, and all facing the way the camp
                is.]],
            [[The ground is all roots and holes. A cart has been left with a wheel down one of them. The bramble has
                gone in between the spokes and out again, and it's lifted the whole cart off the ground.]],
            [[Birches have seeded over the clearing, thin and white and all in a hurry. An axe has been round some of
                them. Those are the ones with the thickest bark.]],
            [[A fire went through here once, and stopped in a dead straight line. On one side of the line it's grass.
                On the other the trees stand up like a wall, with their roots pulled in.]] },
            details = {
                'There\'s a robin on a stump, and it isn\'t afraid of anything.',
                'Boar have been at the ground, a week ago or an hour.',
                'Bramble catches at your sleeve, and lets go when you look at it.', 'It smells of cold ash.',
                'Wasps are going in and out of a stump.',
                'A burner\'s cap has been hung up on a twig.',
                'The bank here has been dug by something with a flat nose.' } },
        ['2'] = { like = ',', spawn = kit.lair(2000, 2001, 3) },
        O = { id = 'old_harry', name = 'Old Harry', desc = [[An ash stool older than the burners, older than the road.
            It's twenty feet through, a whole ring of trees on one root, and you could stand a cow in the middle. Rods
            have been taken from it every ten years for eight hundred years. It has never been cut without somebody
            taking his hat off.]], spawn = kit.wild(2002, 2002, 1) },
        P = { id = 'saw_pit', name = 'The Saw Pit', desc = [[A long pit with a trunk across it, and a two-man saw
            standing in the cut, halfway down. The cut has healed. The saw's in there for good now, and so is the
            glove on the lower handle.]], spawn = COPPICE },
        W = { id = 'black_beck', name = 'The Black Beck', desc = [[A stream comes out of the bank, brown as tea, over
            stones that have been set for stepping on. Six stones, and then a gap. Burners have washed here for years,
            and the pool below is as black as a boot. The minnows in it are black too.]], spawn = CUT },
        h = { id = 'hearth_1', name = 'The Widow', desc = [[This stack is a dome of turf and bracken as high as your
            head, and it's breathing. A lazy white smoke comes out at the top. They all have names. The old ones are
            named after somebody, and it's best to ask first.]], spawn = kit.person(people.BURNER) },
        k = { id = 'hearth_2', name = 'Long Tom', desc = [[A tall stack, just lit, with yellow smoke rolling off it as
            thick as wool. A ladder leans on the turf, and a shovel's stuck in beside it, for when it breaks out. It
            has broken out a good many times.]], spawn = kit.person(people.BURNER) },
        j = { id = 'hearth_3', name = 'The Cold Hearth', desc = [[There was a stack here. It's been pulled down, and
            pulled apart, and the turf has been laid back over the ground, green side up, and patted flat. Bramble has
            been planted in it. It's in a row.]], spawn = kit.lair(2000, 2000, 2) },
        i = { id = 'hearth_4', name = 'Jack-by-the-Beck', desc = [[A stack, half burned. One side has been torn open,
            and it has gone out from the inside. The charcoal's still in it, good and black, in the shape of the wood
            it was. There are thorns stuck in it, like pins in a cushion.]], spawn = kit.lair(2000, 2002, 2) },
        L = { id = 'last_cut', name = 'The Last Cut', desc = [[Nineteen axes have been left here, in a row, standing
            in nineteen trunks. The trees have been in no hurry with them. The first has only the end of its helve
            showing. Nobody has come back for the twentieth, which is lying in the leaves next to a pair of boots.]],
            spawn = kit.lair(2000, 2001, 4) },
    },
    links = { { 'camp_1_5', rb.W, 'rides_17_8' } },
}
