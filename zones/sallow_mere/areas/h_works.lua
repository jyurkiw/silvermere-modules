-- The Sluices (design/sub_zones.md, 8), for 26 to 28: the bank and the sluice house, the gear floor under it, and the wheel pits under that. The
-- Undershot's pit is the only way through to Wat's wheel.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local reeds = sm.require('packs.sallow_mere.areas.b_reeds')
local rb = kit.rb

local ALL = kit.wild(3700, 3702, 1)

zone:area{
    id = 'race', at = { 62, 0 }, z = 0,
    rows = { 'o' },
    legend = { o = { id = 'mill_race', name = 'On the Mill Race', spawn = kit.wild(3701, 3701, 1), desc = [[The water's going one way here, all of it, fast and smooth and without a sound, and so are you. There's a rope from bank to roof. You go over by it hand by hand, with the punt trying
        to leave from under you.]] } },
    links = { { 'mill_race', rb.W, 'east_stage' }, { 'mill_race', rb.E, 'sluice_bank' } },
}

zone:area{
    id = 'works', at = { 63, 2 }, z = 0,
    rows = {
        '    b-1     X',
        '   /        |',
        '  1   H-2-H-H   b-1',
        '  |   |   |     |',
        'B-b-D-H-H-H-2   b',
        '  |   | |   |   |',
        '  1   C-S   H   1',
        '   \\           /',
        '    b-1-Y-b-1-b',
    },
    legend = {
        B = { id = 'sluice_bank', name = 'The Sluice Bank', spawn = ALL, desc = [[You're on top of the bank. Behind you's the mere, and the town, and the reeds, and the river beyond, and all of it's leaning, very slightly, this way. In front there's a square stone house with no windows
            on the ground floor, and it's shaking.]] },
        b = { name = 'Along the Bank', spawn = ALL, detail_pct = 55, texts = {
            [[A grass bank, cut like a loaf, with the mere up against one side of it and a long drop on the other. All the daisies here open and shut together, with the thud.]],
            [[Weed's been thrown up over the bank in heaps, and has dried in the shapes that it fell in. That's a pity, as one of them's a woman with her arms out.]],
            [[Mill-stones stand along here on edge, waiting to be wanted. Each has a mason's mark, and a date. The last's twenty-two years old. Somebody has sat there and eaten an
                apple every day, and planted the cores.]],
            [[An orchard, all applewood for the cogs, and all of it from pips. They're in fruit. Nobody's picked it. The wasps go round over the grass in a big slow wheel.]] },
            details = { 'Thud, and drag, and thud.', 'Your teeth touch.', 'The path\'s worn on one side only.', 'A bit of the bank slides, and stops, and thinks.' } },
        ['1'] = { like = 'b', name = 'A Slip in the Bank', spawn = kit.lair(3701, 3702, 2) },
        X = { id = 'gate_one', name = 'Gate One', spawn = kit.lair(3700, 3700, 2), desc = [[An oak gate the size of a barn wall stands in its grooves, halfway up, with the river coming under it. There's a rack and a crank. NO. 1, it says, in white paint, and A. COGG FECIT. The crank's still
            warm.]] },
        Y = { id = 'gate_two', name = 'Gate Two', spawn = kit.lair(3700, 3701, 2), desc = [[This is the one that makes the noise. It's hung a little crooked, and on every turn it catches, and lets go. NO. 2. Somebody's chalked on it, in pencil-neat capitals, I KNOW. A crank sticks out of the wall
            at the height of a man's chest.]] },
        D = { id = 'sluice_door', name = 'At the Sluice-House Door', spawn = ALL, desc = [[It's iron, with an oak bar on the outside that's been snapped like a biscuit. The keyhole's a square, big enough to put your fist in. Next to it hangs a slate for the day's orders: SHUT 1, 2, 3. It's in one hand.
            The other hand's rubbed it out, over and over.]] },
        H = { name = 'The Sluice House', spawn = kit.wild(3700, 3701, 1), light = -30, detail_pct = 60, texts = {
            [[It's a great bare room of oak and stone, with shafts coming up out of the floor, turning, and going on through the ceiling. There's a tin mug on a nail. It's
                been swinging for twenty-two years.]],
            [[Forty hats on forty pegs. The first's a boy's cap. There's a watchman's helmet, and a straw one with a ribbon. People came in to help, and they hung up
                their hats.]],
            [[A plan of the whole works is painted on the wall, blue and red. Someone's traced one line with a wet finger, from the town to the river, so many times that
                it's gone through the plaster.]],
            [[A bed, a stove, and a shelf with one plate. The calendar says the 28th. A coat's on the chair back, dry as dust, brushed, with a crown and a ribbon on the breast of
                it.]] },
            details = { 'The floor goes up and down under you like a chest.', 'Water comes down the wall in one long sheet.', 'Someone goes by, leaning, and doesn\'t see you, and then does.', 'Everything\'s been greased.' } },
        ['2'] = { like = 'H', name = 'A Shaft Room', spawn = kit.lair(3700, 3701, 3) },
        C = { id = 'coggs_shop', name = 'Cogg\'s Shop', flags = kit.SAFE, spawn = kit.person(sm.id.monster('adam_cogg')), desc = [[Shavings to the ankle, and a smell of apple. All the tools hang on the wall in their own painted shadows. Half a wheel's on the bench, every tooth cut by hand, and the door shuts properly. It's quiet in here. He made
            sure of that.]] },
        S = { id = 'works_stair', name = 'The Head of the Stair', spawn = kit.wild(3700, 3700, 1), light = -30, desc = [[An open stair goes down beside a shaft as thick as a church pillar. MIND YOUR SLEEVES. There's a rag of sleeve on the shaft, and it comes round, and it goes round. A candle's burning on the
            top step in somebody's cap.]] },
    },
    links = { { 'sluice_bank', rb.W, 'mill_race' }, { 'sluice_bank', rb.D, 'race_foot' }, { 'works_stair', rb.D, 'gears_1_4' } },
}

zone:area{
    id = 'gears', at = { 66, 3 }, z = -1,
    rows = {
        '    3-g-R',
        '   /    |',
        '  g   P-g-g-U',
        '  |   |   |',
        '  g-g-g-3 g-4',
        '  |     |   |',
        '  3     N-g-g',
        '  |     |   |',
        'g-g-g-3-g   4',
        '  |',
        '  3-4-E',
    },
    legend = {
        g = { name = 'The Gear Floor', spawn = ALL, light = -60, detail_pct = 65, texts = {
            [[You go between wheels. They stand on both sides, twice your height, oak with applewood teeth, and they come together beside your ear with a sound like a big man
                chewing.]],
            [[A gangway of planks, with a rope for a rail, over a drop full of turning things. On the far side somebody's left their lunch. Something's grown up out of it, and is
                having somebody else's.]],
            [[A shaft lies along here at the height of your knee, spinning, wet, and black with grease. There's a stile to go over it by. The stile has a rail on one side, and a boot on
                the other.]],
            [[A cage of oak, floor to roof, with a governor in it: two iron balls, flying round, never quite in and never quite out. Underneath is a little bench, to sit on and
                watch it. You can see why you might.]],
            [[The wall's all water, coming through the joints in fans, thin as glass. There are white things feeling their way about in it.]],
            [[Buckets go up on a chain, full, and come down on a chain, empty. Every twentieth one has got something in it. It's looking over the side at you.]] },
            details = { 'You have to shout.', 'A tooth goes by, a new one, very yellow.', 'There\'s weed on the steps, combed.', 'Something with long feelers touches the back of your neck.', 'The lamp flame leans round and round.',
                'He\'s down there. You can feel each time he pulls.', 'A chain runs out, a long way, and stops with a jerk.' } },
        ['3'] = { like = 'g', name = 'Between Two Wheels', spawn = kit.lair(3700, 3701, 3) },
        ['4'] = { like = 'g', name = 'A Flooded Bay', spawn = kit.lair(3701, 3702, 2) },
        R = { id = 'gate_three', name = 'Gate Three', spawn = kit.lair(3700, 3700, 2), light = -60, desc = [[The low gate, the big one. It's all under the ground, black and streaming, and it's what the river leans on. NO. 3. NOT TO BE OPENED WITH FOLK BELOW. The crank's as long as an oar, and it's meant for two,
            or for one that doesn't stop.]] },
        P = { id = 'pin_loft', name = 'The Upper Pin Loft', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:gate_warden'), { sm.id.monster('sallow_mere_monsters:wheel_bound') }, 2), light = -60, desc = [[A platform, hung on chains, where they knocked the pins out. There's a beam with three holes in, and beside each of them there's a man's name, and a cross where he'd signed for it.]] },
        E = { id = 'pin_bay', name = 'The Lower Pin Bay', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:gate_warden'), { sm.id.monster('sallow_mere_monsters:wheel_bound'), sm.id.monster('sallow_mere_monsters:weed_hag') }, 3), light = -60, desc = [[Mauls hang here in a rack, three, and two have been taken. There's a stool, a lantern, and a list of who's on and who's off. Everybody's on. The one in the corner looks up, and looks at the
            clock, and he hopes that it's you.]] },
        N = { id = 'chain_room', name = 'The Chain Room', spawn = kit.lair(3700, 3702, 2), light = -60, desc = [[The floor's an iron grating, and you can see down through it into the wheel pit, where something very big, and blue, is keeping still. A gate hangs over it, on a chain, and the chain comes up here
            to a ratchet. PULL, somebody's painted, and an arrow, and MIND OUT BELOW.]] },
        U = { id = 'pit_ladder', name = 'The Pit Ladder', spawn = kit.wild(3702, 3702, 1), light = -60, desc = [[An iron ladder goes down through a hole into a roar. The rungs are bent in the middle, all of them, by the same boots. Spray stands in the hole like smoke. In the wall somebody has set a saint's lamp, and
            it's been lit, and it's out.]] },
    },
    links = { { 'gears_1_4', rb.U, 'works_stair' }, { 'pit_ladder', rb.D, 'pits_6_0' } },
}

zone:area{
    id = 'pits', at = { 66, 2 }, z = -2,
    rows = {
        '  7     5-5-p',
        '  |     |   |',
        '  a-a   6-p-p',
        '  |         |',
        '  7-7-a-V-p-5',
        '  |         |',
        '  a         5',
        '  |',
        'w-W-e',
    },
    legend = {
        p = { name = 'The Wheel Pits', spawn = ALL, light = -80, detail_pct = 60, texts = {
            [[You're at the bottom of it all, on wet black stone. A wheel goes round in its slot beside you, up into the dark and down again, throwing water. The paddles have been
                mended with doors.]],
            [[A tail race runs along here under a brick arch, waist deep, very fast. Hands have worn a groove in the wall, at one side, all the way.]],
            [[A ledge, with bones on it, in heaps: fish, crayfish, cow, and one heap that's been arranged a bit, by somebody with a conscience, with a cross on it, of two
                spoons.]],
            [[The roof drips, and where it drips there are stones like candles, growing up. Something has nibbled the tops.]] },
            details = { 'It\'s so loud that it\'s quiet.', 'White feelers come round the corner, and wait.', 'A wave goes along the race, the wrong way.', 'One of the paddles has a brass number on. 14.' } },
        ['5'] = { like = 'p', name = 'A Tail Race', spawn = kit.lair(3701, 3702, 3) },
        ['6'] = { like = 'p', name = 'A Wheel-Slot', spawn = kit.lair(3700, 3702, 3) },
        V = { id = 'undershots_pit', name = 'The Undershot\'s Pit', spawn = kit.boss(sm.id.monster('the_undershot')), light = -40, desc = [[The big wheel's race, forty feet of it. There's a shell in here, from one wall to the other, and the wheel goes round just over its back, and has worn a shine on it. The way on is past it, by
            the wall. High up, through a grating, there's a bit of light, and a gate on a chain, hanging.]] },
        a = { name = 'The Old Works', spawn = kit.wild(3700, 3700, 2), light = -80, detail_pct = 60, texts = {
            [[This is the first of it, two hundred years old, all oak. Shut Wood oak: there are leaves on it, small ones, green, down here. They turn as you go past.]],
            [[A line of men are walking round a capstan. They're leaning, and there's nothing in their eyes. One's got a watch chain. When you get in the way they stop, all of
                them, and look very nearly glad.]],
            [[Names have been cut in the beam, hundreds of them, with a wet thumb, deep. HASP ANN. HASP TOM. PYLE. MUNT. He's been trying to get them all, and he always loses his place at the
                same name, and starts again.]] },
            details = { 'He\'s counting, out loud, in there.', 'A coat brushes past you, and there\'s water in it.', 'The wheel slows, and you hold your breath, and it goes on.' } },
        ['7'] = { like = 'a', name = 'A Capstan', spawn = kit.lair(3700, 3700, 3) },
        W = { id = 'wats_wheel', name = 'Under the Sluice House', spawn = kit.boss(sm.id.monster('wat_sallow')), light = -20, desc = [[One wheel, three times the height of a man. All the others come down to this. There's a man at it. He's got his back to you, and his feet have worn two holes in the stone. The water's at his ankles. East and
            west there are arches, with a windlass in each, and there's nobody at either.]] },
        w = { id = 'windlass_west', name = 'The West Windlass', spawn = kit.wild(3700, 3700, 1), light = -40, desc = [[An iron windlass, with two handles, under an arch. A notice says THIS TO BE MANNED AT ALL TIMES. There's a chair for whoever it was, and he's put a cushion on it. You can see the wheel from here, and
            the water round it.]] },
        e = { id = 'windlass_east', name = 'The East Windlass', spawn = kit.wild(3700, 3700, 1), light = -40, desc = [[An iron windlass, the twin of the other. It wants grease. Somebody's cut in the arch over it, IF EVER SHE RUNS AWAY WITH YOU, HEAVE HERE & HEAVE THERE & DON'T BE PROUD. A.C.]] },
    },
    links = { { 'pits_6_0', rb.U, 'pit_ladder' } },
}

-- the sluice house is locked, and the abbot has the key
sm.exit.on('before_pass', { map = zone.map, room = zone:room('sluice_door'), dir = 'east' }, function(_, who)
    if who.number then return end
    for _, i in ipairs(who:carries()) do if i == sm.id.item('sluice_key') then return end end
    return 'It doesn\'t move, and it isn\'t rust: it\'s locked. You\'d want something the shape of a crank to turn that.'
end)

tide.only('low', 'west_gate', 'down', 'The hill goes down into brown water, and there\'s a lamp-post, up to its neck. The roofs are a long swim off, and something else is swimming.')
tide.only('low', 'sluice_bank', 'down', 'The stair\'s under water from the third step, and it\'s all going past at the speed of a horse.')

return true
