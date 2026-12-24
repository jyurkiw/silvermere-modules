-- The way over, Nan's Landing and the hay doles (design/sub_zones.md, 1), for 20 and 21.
--
-- The road ends at a rope that goes under water. RING the bell there, and in a few seconds Nan, on the far side, winds the rope in till it stands
-- out of the river. While it does, east is a way. The table of fares says so, to somebody who reads to the bottom.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local realm = sm.require('packs.realm.realm')
local tide = sm.require('packs.sallow_mere.tide')
local people = sm.require('packs.sallow_mere.monsters.people')
local kinds = sm.require('packs.sallow_mere.monsters.west')
local shops = sm.require('packs.sallow_mere.items.shops')
local rb = kit.rb

local ANSWERS, TIGHT = 6, 60        -- seconds till the rope comes up, and that it stays up
local M = { up = 0, till = 0 }

local function tight() return sm.now() >= M.up and sm.now() < M.till end

zone:open_road{
    name = 'The Ferry Landing', to = 'sunk_ferry',
    desc = [[The road goes down stone steps into a wide, brown river, and doesn't stop at the edge. A thick rope is made fast to a post, and trails
        off into the water. There's a bell on a bracket, a bench, and a table of fares. There is no ferry. The bell's rope has been spliced lately, and the
        bench is worn at one end only.]],
    via = { to = 'sallow_mere:sunk_ferry', on = { before_pass = function(_, p)
        if p.number then return false end
        if tight() then return end
        if realm.has(p, 'sallow_mere:sluice') then
            p:tell('There\'s a raft on the rope now, two church doors and some barrels, tied up where you\'ll find it. You pull yourself over, dry to the knee.')
            return
        end
        return 'You go down three steps, and it\'s at your chest, and pulling. The rope\'s lying slack along the bottom. You come back up.'
    end } },
}

local END = zone.last
local function at_the_end(p) return p.map == END.map and p.room == END.room end

local FARES = { 'SALLOW FERRY. W. Sallow, Prop. and Mayor.', '    A man, 1 penny. A man and pig, 2 pence. A pig, ask.',
    '    The dead go free, if somebody\'s with them.', '    ONE RING for the boat. He heard you the first time.',
    'Underneath, somebody has been at the board with a nail:', '    "No boat. RING anyhow. When she comes up TIGHT take hold & come over by hand. N.F."' }
local READS = { fares = true, table = true, board = true }
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        local what = words[#words]
        if not at_the_end(p) or not what then return false end
        what = what:lower()
        if what == 'rope' then
            p:tell(tight() and 'It stands out of the river as tight as a fiddle string, dripping, all the way to the other side.'
                or 'It\'s as thick as your wrist, and tarred. It goes in under the third step, and lies along the bottom, and something has the other end.')
            return
        end
        if not READS[what] then return false end
        for _, line in ipairs(FARES) do p:tell(line) end
        p:say_room(p.name .. ' reads the table of fares.')
    end }
end

sm.command{ word = 'ring', min = 3, run = function(p, words)
    if not at_the_end(p) then return false end
    if (words[#words] or 'bell'):lower() ~= 'bell' then return false end
    if sm.now() < M.till then p:tell('You ring again. "I HEARD you," says somebody, a long way off, over the water.') return end
    M.up, M.till, M.told = sm.now() + ANSWERS, sm.now() + ANSWERS + TIGHT, false
    p:tell('You ring, once. It goes out flat over the river, and you wait, and feel a fool.', 'yellow')
    p:say_room(p.name .. ' rings the ferry bell.')
end }

sm.command{ word = 'pull', min = 4, run = function(p, words)
    if not at_the_end(p) or (words[#words] or ''):lower() ~= 'rope' then return false end
    p:tell('It gives a yard. Then something a good deal heavier than you takes it back.')
end }

sm.on('medium_tick', function()
    if M.till == 0 then return end
    if not M.told and tight() then
        M.told = true
        sm.room.tell(END.map, END.room, 'Another bell answers, from the far side. The rope lifts off the bottom, shaking off weed, and draws up tight, and stays there.', 'green')
    elseif sm.now() >= M.till then
        M.till = 0
        sm.room.tell(END.map, END.room, 'The rope goes slack, and the river takes it down again.', 'yellow')
    end
end)

local DITCH, HERD = kit.wild(3000, 3001, 1), kit.wild(3000, 3002, 2)

local LANDING = zone:area{
    id = 'landing', at = { 1, 4 }, z = 0,
    rows = {
        '                  1-d-1   P   1 ',
        '                  |    \\  |  /  ',
        '              d-1-d   d d-1-1   ',
        '             /    |   |  \\      ',
        '        d-1 d-d   1-d-1   d     ',
        '        |   |  \\  |    \\  |     ',
        '    H I d-d-1   d-d-1   d-d-1   ',
        '    | | |       |       |       ',
        'F-L-B-C-3-c-c-3-c-c-c-3-c-c-c-E ',
        '    | | |   |       |       |   ',
        '    T K e e-e-2   2-e   2-2-e   ',
        '        |      \\ /     /  |     ',
        '        e-2     e-2   e-e 2-e   ',
        '                  |  /  |   |   ',
        '              m-e-Q-e   2   e   ',
        '                     \\ /   /    ',
        '                      2-e-2     ',
        '                        |       ',
        '                        R-O     ',
    },
    legend = {
        F = { id = 'sunk_ferry', name = 'On the Sunk Ferry', flags = kit.SAFE, desc = [[You're in the middle of the river, up to the knees, on something flat. It's the
            roof of the ferry's cabin. She's sitting on the bottom on an even keel, forty foot of oak, with the ferry rope still run through her bow. An
            iron ring sticks up out of the brown water at your feet, and it's the handle of a hatch.]] },
        L = { id = 'landing', name = 'Nan\'s Landing', flags = kit.SAFE, spawn = kit.person(people.NAN), desc = [[Stone steps come up out of the river to a winch, a bell, and
            a stove in half a barrel. An oak post stands in the water with nicks cut in it, one over another. Everything here has been put where a
            person could find it in the dark, and there's a lamp in the window as well.]],
            commands = kit.reads{ stove = { you = 'There\'s soup on it. There\'s always soup on it, in case.' } } },
        B = { id = 'landing_green', name = 'The Landing Green', flags = kit.SAFE, desc = [[Four houses stand round a bit of grass, on the only rise there is. They came over
            here as wreckage, and you can see what each was: a barn, two cottages, a pulpit. Chairs have been put out along the bank, facing the
            river, and it's a good many chairs for four houses.]] },
        C = { id = 'causey_head', name = 'The Head of the Causey', flags = kit.SAFE, desc = [[The old road picks itself up here and goes on east, along a bank, with water winking
            on both sides. A milestone says SALLOW 2. Somebody plants marigolds round it. There's a gate with a bell on, to tell people inside
            when anything comes through that isn't people.]] },
        H = { id = 'leech_house', name = 'The Leech House', flags = kit.SAFE, room_type = 'Shop', shopnum = shops.HEALER, spawn = kit.person(people.HESTER), desc = [[Green light
            comes through rows and rows of jars. In every jar something ties itself in a slow bow, and undoes it. There's a clean couch, a bucket,
            and a card in a frame that says NONE OF THEM HAS EVER DIED, and it means the leeches.]] },
        I = { id = 'the_salvage', name = 'The Salvage', flags = kit.SAFE, room_type = 'Shop', shopnum = shops.SALVAGE, spawn = kit.person(people.SILAS), desc = [[It's all out of
            the water, dried, and sorted by kind. One shelf is nothing but left boots. There are eleven clocks' cases with fish in them, a rocking
            horse, and a wall of ladles. Each has a price tied on, in a beautiful hand.]] },
        T = { id = 'the_dry_boots', name = 'The Dry Boots', flags = kit.SAFE, spawn = kit.person(people.BARNABY), desc = [[A low, warm room with a fire that's never been let out. Boots
            stand all along the hearth in pairs, steaming. The bar's a church door on two barrels. There are beds in the loft, and somebody has
            put a stone bottle in every one of them, on the chance.]] },
        K = { id = 'ferry_house', name = 'The Ferry House', flags = kit.SAFE, desc = [[One room, scrubbed. There's a bed that one person sleeps in, on the left of it. Two coats
            hang behind the door: hers, on the way out, and a big blue one that's been brushed. Under it is a pair of dry boots, with the toes
            towards the door.]] },
        c = { name = 'The Causey', spawn = kit.wild(3000, 3002, 1), detail_pct = 60, texts = {
            [[The bank's as wide as a cart and as high as your knee, and it's all the dry land there is. Meadow goes off flat on both sides, grey-green, with
                the sky lying about in it in pieces.]],
            [[Ruts run along the top of the bank, twenty-two winters old, grown over with silverweed. A plover goes ahead of you, trailing a wing that
                there's nothing the matter with.]],
            [[A cart's in the ditch here, wheels up. It was going to Sallow, and it was empty. There's a number chalked on the tail of it: 1 OF 60.]],
            [[The bank has slumped, and been mended with bedsteads. The brass knobs stick up out of the turf in a row. They've been polished by sheep, and
                there haven't been sheep for some time.]],
            [[Willows lean over the causey from the south side. In every one there's a line of dried weed and straw, neatly level, a foot over your head.]] },
            details = { 'Something crosses behind you, from one ditch to the other.', 'The wind brings a bell, very small, from the river.',
                'There\'s a fresh hoofprint, and it\'s full of water already.', 'A frog stops.', 'You can see the reeds from here, like a wall.' } },
        ['3'] = { like = 'c', name = 'A Gap in the Causey', spawn = kit.lair(3000, 3002, 2) },
        E = { id = 'reed_gate', name = 'The Gate in the Reeds', spawn = kit.wild(3000, 3002, 1), desc = [[The meadows stop as if they'd been told to. In front is reed, twice your height, from one side of
            the world to the other, and all of it's talking. There's a gate with nothing on either side of it. A white stone lies just past it, and a
            bit further on, another.]] },
        d = { name = 'The North Doles', spawn = DITCH, detail_pct = 65, texts = {
            [[Hay was made here once. It has been standing ever since, and lying down, and standing in itself. It's up to your waist, and there's water
                under it that you find with every other step.]],
            [[A ditch goes across, dead straight, as wide as a man can jump who's thought about it. The water's as black as a stove, and doesn't show you your
                face so much as your hat.]],
            [[Somebody drained this, with great trouble, over about two hundred years. It took one night. The posts of a fence come up out of a pool in order
                of size.]],
            [[There's a wide trampled ring in the sedge, and the middle's warm. Red hair has been rubbed off on a gatepost, higher up than you'd have liked.]],
            [[Lapwings get up, crying, and come down again fifty yards on, where they cry about it there. The turf shakes when you walk. It's a skin, and it
                isn't a thick one.]],
            [[A tidemark of straw and small bones goes across the dole, and over a hay rake, and on. It's higher than the last one.]],
            [[Marsh marigolds, acres of them, so yellow that they light your chin. They only grow where it's wet all the way down.]] },
            details = { 'The grass parts, a long way off, in a line, and the line\'s coming this way.', 'It smells of mint, where you\'ve trodden.',
                'A rib-cage has a wren\'s nest in it.', 'Something\'s been digging here with its hands.', 'Every bubble that comes up says the same word.',
                'There\'s a wooden doll, face down.' } },
        ['1'] = { like = 'd', name = 'A Trampled Dole', spawn = kit.lair(3000, 3001, 2) },
        e = { name = 'The South Doles', spawn = HERD, detail_pct = 65, texts = {
            [[The mud begins here. It's brown, and it shines, and it's cut all over with little gutters that run down to bigger ones. When the mere's in, this
                is where it's in to.]],
            [[A row of pollard willows marks a lane, with no lane. Something has hung a kettle in one, and a cradle in the next, out of the wet, or for a
                sign.]],
            [[Holes have been dug, in rows, and gone over with a rake. It's as neat as a garden. What the diggers didn't want they've left in a heap: a jug
                handle, a bible, one shoe.]],
            [[A haystack fell over, and grew. It's a small green hill now with a gate leaning on it. It would be a good place to sit if it didn't move, a
                little, when you do.]],
            [[Planks have been laid end to end over the soft places. One's a shop sign. YLE & SON, it says, FINE CLOTH, and there's a muddy bootprint on
                the FINE.]],
            [[Here's a boat, or half of one, with a mast, and washing on it. Whoever lives there has gone out, and left the ladder up. The washing's been
                there for a year.]] },
            details = { 'There are prints of bare feet, going both ways.', 'A spoon sticks up out of the mud, handle first.', 'Somebody\'s whistling, not very near.',
                'The mud lets your boot go in its own time.', 'A line of eel-spears has been left standing by a pool.' } },
        ['2'] = { like = 'e', name = 'A Digging in the Mud', spawn = kit.lair(3001, 3002, 2) },
        m = { id = 'mudlarks_barge', name = 'The Mudlarks\' Barge', spawn = kit.lair(3002, 3002, 3), desc = [[A hay barge lies here with its back broken, and there's a stove-pipe through the deck. The
            hold's been fitted up with bunks. Along the wall they've ranged what they found last night: thirty spoons, a set of teeth, and a
            pair of boots, with the owner's name in, and then the owner's coat.]] },
        P = { id = 'hatch_north', name = 'The North Hatch', spawn = DITCH, desc = [[Three ditches come together at an oak hatch, in a frame like a gallows. There's a windlass on top
            with a bar through it. HATCH ONE, it says, and RAISE IF SHE COMES OVER. The letters have been gone over with fresh tar, by a careful hand
            without much schooling.]] },
        Q = { id = 'hatch_middle', name = 'The Middle Hatch', spawn = DITCH, desc = [[A hatch stands across the big drain, and the mud below it's as deep as a man. HATCH TWO. RAISE IF SHE COMES OVER. A
            heron has been using the top of the frame to be sick from.]] },
        R = { id = 'hatch_south', name = 'The South Hatch', spawn = HERD, desc = [[The last drain runs out here, through a hatch, into a creek with no other side that you can see. HATCH THREE, it says. RAISE
            IF. Somebody has had the rest of the board for firewood.]] },
        O = { id = 'bullocks_island', name = 'The Bullocks\' Island', spawn = kit.elite(kinds.BELLWETHER, { kinds.BULLOCK }, 3), desc = [[Here's a hump of dry ground, trodden to powder, the size of a barn floor.
            They all stand on it at night, with their tails out and their horns in. There's a drinking trough, and it says SALLOW MARKET on the side. It
            has been filled, by somebody, today.]] },
    },
    links = { { 'reed_gate', rb.E, 'reeds_0_7' } },
}

-- the ferry's hatch: DIVE at low water (story/west.lua)
local HERE = zone:room('landing')
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        if p.map ~= zone.map or p.room ~= HERE then return false end
        local what = (words[#words] or ''):lower()
        if what ~= 'post' and what ~= 'nicks' then return false end
        tide.post(p)
    end }
end

return M
