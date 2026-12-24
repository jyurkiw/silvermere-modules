-- The Red Barrows (design/sub_zones.md): a bald hill, three small graves, and the big one. Levels 14 to 16.
--
-- The four rooms with a lamp are the `lamps` quest's (story/deeds.lua). The last door is the Dame's, and opens to her seal.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local a = sm.require('packs.red_valley.areas.common')
local people = sm.require('packs.red_valley.monsters.people')
local kinds = sm.require('packs.red_valley.monsters.barrows')
local tells = sm.require('packs.red_valley.monsters.tells')
local zone, rb, D = a.zone, a.rb, a.BAND.BARROWS

local MOOR = {
    [[Brown grass, black water, and a sky with a good deal in it. The ground quakes when you step on it. It goes on doing it after you've stopped.]],
    [[Heather grows here in hummocks, each about as long as a man and about as wide. You can go round them, or you can tell yourself something.]],
    [[A sheep track goes along the side of the hill, without any sheep. Tufts of wool are caught in the heather, red to the roots, and they've been there some time.]],
    [[Wind comes over the hill with nothing in its way. Flat stones lie about in the grass, face down, as though they'd been turned over so as not to be read.]],
    [[There's a cairn here at the side of the path, and a black bird on top. You were taught to add a stone. Everyone before you has done it, and some of them have used two hands.]],
    [[Peat has been cut here, in a trench, and the cutter gave up. There's a hand in the end wall, brown as leather, with a ring. The ring finger's crooked, as if to say come here.]],
}
local HILL = {
    [[The hill's bald. The grass is as short as a carpet, and red shows through it. It feels warm underfoot, and it goes up and down, about four times a minute.]],
    [[A bank and a ditch go round the hill, worn nearly flat, with a gap on one side for a gate. Two holes show where the gate posts were. They're a good deal too far apart.]],
    [[Low mounds lie about like sleeping cattle. Each has a stone at the end, and the stones have all moved in their sockets, and leave a crack you could get an arm in. You could get an arm out.]],
    [[A slab lies here with cups and rings cut into it, full of rain. There's a fresh daisy in one. In another there's a tooth.]],
    [[The turf's been cut and folded back, like the corner of a page. Whoever did it came from below. The spoil's on the outside.]],
}
local DETAILS = {
    'A horn blows, or it\'s the wind. The crows all sit down.', 'Dogs are barking under the ground.', 'It smells of cold iron, and turf.', 'You look back, and there\'s a grey light in the manor\'s window.',
    'Somebody is singing, very low, all on one note.', 'A crow walks along beside you for a while, with its hands behind its back.',
}

zone:area {
    id = 'moor', at = { 25, -29 },
    rows = {
        '              N',
        '             /|',
        '            .-.',
        '           /  |\\',
        '          .   1-.',
        '          |  /   \\',
        '          C-.     .',
        '          |X|     |',
        '          .-1-.   L-.',
        '          |    \\    |',
        '      .-.-b     h-2-h',
        '     /    |     |   |',
        '    .-.-.-1-.   h   e',
        '    |   |    \\ /   /',
        'W-.-1   .-.   h   3',
        '   \\|      \\ / \\  |',
        '    .-.-.   K   h-h',
        '    |   |  /|\\ /|',
        '    M .-h-2-h-h-h-3',
        '      |  X|X|X|  \\',
        '      h-h-h-g-h   O',
        '      |   |\\  |',
        '      3   h-h-h',
        '       \\  |X|X|',
        '        h-2-h-h',
        '          |/   \\',
        '          H     P',
    },
    legend = {
        ['.'] = { name = 'The Moor', texts = MOOR, details = DETAILS, spawn = a.wander(D, D + 1) },
        h = { name = 'The Barrow Hill', texts = HILL, details = DETAILS, spawn = a.wander(D + 1, D + 2) },
        ['1'] = { like = '.', spawn = a.lair(D, D, 2) },
        ['2'] = { like = 'h', spawn = a.lair(D + 2, D + 2, 2) },
        ['3'] = { like = 'h', spawn = a.lair(D + 1, D + 1, 3) },
        N = { id = 'moor_gate', name = 'The Edge of the Moor', spawn = a.NOTHING,
            desc = [[The garden's gate is behind you, and a single line of footprints goes on in front, small and close together, with the grass growing round them and not in them. She'd stopped, here, to change hands. There's a
              square dent, from a bag.]] },
        W = { id = 'moor_west', name = 'The Edge of the Moor', spawn = a.NOTHING,
            desc = [[The red clay stops, and the moor begins, in one step, like the edge of a carpet. There are the prints of flat clay feet along the edge. On this side there are other prints, barefoot, with long nails, and
              they've stopped just as short.]] },
        C = { id = 'robbers_camp', name = 'A Camp Without a Fire', flags = { 'Protected' }, spawn = a.home(people.CRAKE),
            desc = [[A bit of canvas is stretched between two standing stones, on the side that doesn't show from the hill. There's a bedroll, a turf spade with a muffled blade, and coils of rope, and a circle of salt that
              someone has taken great trouble over.]] },
        L = { id = 'lamp_east', name = 'The Lady Stone', spawn = a.wander(D + 1),
            desc = [[A tall stone leans here with a shawl of moss. On top of it there's an iron LAMP, new, or only twenty-two years old, with a pear tree on the lid. It's one of a set. It has oil in it. From here you can see a line of
              prints going on, west, and south.]] },
        M = { id = 'lamp_west', name = 'The Old Man', spawn = a.wander(D, D + 1),
            desc = [[It's a squat stone with a face, of a sort, and an iron LAMP has been hung round its neck, where the wind can't get it. The lamp's cold. Bits of candle have been laid in a row at the foot, by somebody small who had
              begun to run out of them.]] },
        O = { id = 'lamp_far', name = 'The Drowned Cairn', spawn = a.lair(D + 2, D + 2, 2),
            desc = [[The cairn stands in a pool, and there are three stepping stones, and the third one's under water. An iron LAMP hangs from a spear that's been stuck in the top. The spear's bronze. It has been here a great deal longer
              than the lamp.]] },
        P = { id = 'lamp_south', name = 'The Hanging Thorn', spawn = a.lair(D + 1, D + 1, 3),
            desc = [[One thorn tree grows on the south side of the hill, bent flat by the wind, with rags on it, and an iron LAMP. The ground's dug up all round it by something with claws, that wanted what was in the tree, and couldn't
              climb.]] },
        K = { id = 'ring_of_stones', name = 'The Moot of Stones', spawn = a.lair(D + 4, D + 4, 2),
            desc = [[Eleven stones stand round in a ring, waist high, and one stands in the middle, a good deal higher. It's a table, or it's a court. The grass is worn away in front of every stone, as though they knelt.]] },
        b = { id = 'carters_barrow', name = 'The Carter\'s Barrow', spawn = a.wander(D + 1, D + 2),
            desc = [[This mound has a wheel carved over its door. The slab has been levered out and laid down flat, tidily, and a rope goes over the edge. TAKEN, somebody has chalked on it, and then, in the same hand: ALL BUT HIM.]] },
        e = { id = 'twins_barrow', name = 'The Twins\' Barrow', spawn = a.wander(D + 1, D + 2),
            desc = [[Two humps, side by side, share one door. There are two small faces over it, and one's smiling. The roof has gone in at the back, and you could let yourself down.]] },
        g = { id = 'singers_barrow', name = 'The Singer\'s Barrow', spawn = a.wander(D + 1, D + 2),
            desc = [[Someone has plugged the door of this mound with turf, sacking and a good thick blanket, and the hum still comes through. It's in your back teeth. There's a hole at the top where the blanket's been pulled
              down inside.]] },
        H = { id = 'red_barrow_door', name = 'The Door of the Red Barrow', spawn = a.lair(D + 3, D + 3, 2),
            desc = [[The biggest mound of all lies along the top of the hill like an upturned ship, and the whole of the front has come off it. Three stones as big as wagons have been pushed over, outward. There's a stair behind them,
              and a red light at the bottom. A small line of footprints goes in.]] },
    },
    links = {
        { 'moor_gate', rb.N, 'manor_moor_gate' }, { 'moor_west', rb.W, 'pits_moor' }, { 'carters_barrow', rb.D, 'carters_grave' },
        { 'twins_barrow', rb.D, 'twins_grave' }, { 'singers_barrow', rb.D, 'singers_grave' }, { 'red_barrow_door', rb.D, 'red_stair' },
    },
}

-- ---------------------------------------------------------------- the small ones

local GRAVE = {
    [[The chamber's low, and made of slabs, and there's a shelf on every side with a bed of heather. The heather's been slept in, and it's flattened, and somebody's plaited a bit of it while they lay there.]],
    [[Pots stand along the wall, with a skin of dust where the beer was. A bronze pin, a comb, a gaming board set out for two. The bones on the near side have been losing.]],
    [[There's a passage here, on hands and knees, over something that rolls. It opens on a second chamber, and you'd have thought that they'd be glad of the company.]],
    [[Red paint covers the walls, in swirls, by hand. The hands are there too, all round the edge, dozens of them, held up flat, as if to say stop.]],
}
local GRAVE_DETAILS = { 'Something settles itself, on a shelf.', 'It\'s a good deal colder than it was.', 'There are eyes in the wall, or it\'s quartz.', 'Your light burns blue.' }

local function grave(at, id, rows, first)
    local dark = { name = 'Inside the Barrow', texts = GRAVE, details = GRAVE_DETAILS, light = -200 }
    local function filled(spawn)
        local t = {}
        for k, v in pairs(dark) do t[k] = v end
        t.spawn = spawn
        return t
    end
    first.light, first.spawn = -150, a.wander(D + 2, D + 3)
    zone:area { id = id, at = at, z = -1, rows = rows, links = first.links,
        legend = { F = { id = first.id, name = first.name, desc = first.desc, light = first.light, spawn = first.spawn },
            ['1'] = filled(a.lair(D + 2, D + 2, 2)), ['2'] = filled(a.lair(D + 3, D + 3, 2)), ['3'] = filled(a.lair(D + 2, D + 4, 3)) } }
end

grave({ 29, -34 }, 'carter', { '1-F', '  |', '  2' }, {
    id = 'carters_grave', name = 'The Carter\'s Grave', links = { { 'carters_grave', rb.U, 'carters_barrow' } },
    desc = [[A whole cart was buried here, with the horses standing. They still are. The gold has gone, and the harness bells, and there's a neat heap of candle ends. The driver's seat's empty, and
      it's warm.]] })
grave({ 35, -35 }, 'twins', { 'F-1', '  |', '  3' }, {
    id = 'twins_grave', name = 'The Twins\' Grave', links = { { 'twins_grave', rb.U, 'twins_barrow' } },
    desc = [[Two small beds of stone stand here, with one long one across the foot, for whoever sat up with them. There's a wooden sword, and a wooden sheep. Neither of the small beds has been touched. The long one's
      empty.]] })
grave({ 31, -39 }, 'singer', { 'F-1', '|', '3' }, {
    id = 'singers_grave', name = 'The Singer\'s Grave', links = { { 'singers_grave', rb.U, 'singers_barrow' } },
    desc = [[The walls in here are carved in long wavy lines, and when you put a finger to one of them, you hear it. There's a frame of yellow bones against the wall, strung with grey hair, and it's still
      shaking.]] })

-- ---------------------------------------------------------------- the great one

zone:area {
    id = 'great_barrow', at = { 27, -42 }, z = -1,
    rows = {
        '      S',
        '      |',
        '  1-.-.-.-1',
        '  |  \\|/  |',
        '  .-2 G 2-.',
        '      |',
        '      G',
        '      |',
        '    T-A-T',
        '      s',
        '      V',
    },
    -- picks and shoulders have been tried on this one. It wants her seal
    ways = { s = rb.door{ lock = 'locked', key = sm.id.item('seal_iron'), bonus = -250, open_steps = 20 } },
    legend = {
        ['.'] = { name = 'The Red Barrow', details = GRAVE_DETAILS, light = -200, spawn = a.wander(D + 3), texts = {
            [[The way goes on between upright stones, wide enough for two abreast in armour, and somebody in armour's stood here so long that the floor's worn in the shape of his feet.]],
            [[Shields hang along the walls, red, with a boar on each. Their straps have been oiled. A place has been left at the end of the row, and there's a nail in it.]],
            [[Buckets, spades, a bedstead, a baker's tray, a weathercock. It's all been set out here on the red floor in rows, like treasure. There's a church candlestick on a cushion. All of it's from
              Redford.]],
        } },
        ['1'] = { like = '.', spawn = a.lair(D + 3, D + 3, 2) },
        ['2'] = { like = '.', spawn = a.lair(D + 4, D + 4, 2) },
        S = { id = 'red_stair', name = 'The Stair in the Red Barrow', light = -120, spawn = a.wander(D + 3),
            desc = [[The stair goes down in long low steps, for a man with a coffin on his shoulder. The roof's made of whole oaks, and they've gone to iron. There's a warm light ahead, and the sound of a fire, and
              nobody talking.]] },
        G = { name = 'The Guardroom', light = -120, spawn = a.lair(D + 8, D + 8, 1, 12), texts = {
            [[Eleven stone seats are cut into the walls of this place, with a sword's rest beside each. He sent for them when he was buried, and they came. There's a twelfth seat, with nobody's dust on it, and
              it's about your size.]],
            [[Bones have been stacked up here on either side of the way, long ones with long ones and skulls on top, very fair, and there's a gap in the middle for one more. The red light comes from the south. So does a sound, like
              someone tapping a ring on a chair.]],
        } },
        T = { name = 'Harl\'s Heap', light = -120, spawn = a.lair(D + 3, D + 3, 2), texts = {
            [[Gold torcs hang on a rail, and next to them pans. Bronze swords, and pokers. He has had a hill full of things brought in, and has put the whole lot in with his own, and he doesn't seem to have noticed that
              any of it's different.]],
            [[A wooden cradle stands here in the middle of the floor, dug up and brought in, and scrubbed. There's an amber bead on a string hung over it. It's empty. He's kept a guard on it.]],
        } },
        A = { id = 'harls_hall', name = 'Harl\'s Hall', light = -50, spawn = a.den(kinds.HARL, 120),
            desc = [[The roof goes up out of the light. A fire's burning in a trench, with nothing under it, and behind it there's a chair, cut out of the one rock, with a wolf's head on each arm. In the wall behind the chair is a
              small new door, plain oak, with iron on it and red wax on the iron. The chair's been turned to face that.]],
            on = { tick = tells.boss {
                kind = kinds.HARL, every = 5, word = 'kneel', all = true, damage = { 36, 66 },
                warn = 'Harl gets up, takes the horn from the arm of his chair, and fills his chest. All round the hall the dead are getting down on their knees.',
                safe = 'You get down on your knees. The horn goes over your head like a door off its hinges.', others = '%s kneels.',
                hit = 'Harl blows the horn, and you\'re the only thing standing up!',
                phases = {
                    { at = 66, run = function(_, ctx)
                        for _ = 1, 2 do sm.spawn{ kind = kinds.THANE, map = ctx.room.map, room = ctx.room.room } end
                        sm.room.tell(ctx.room.map, ctx.room.room, 'Harl raps on the arm of his chair, twice, and two red men step down out of the wall.', 'red')
                    end },
                    { at = 33, run = function(_, ctx)
                        for _ = 1, 2 do sm.spawn{ kind = kinds.THANE, map = ctx.room.map, room = ctx.room.room } end
                        sm.room.tell(ctx.room.map, ctx.room.room, '"Mine," says Harl, and two more of them get up off the floor.', 'red')
                    end },
                },
            } } },
        V = { id = 'dames_chamber', name = 'The Last Room', light = -50, flags = { 'Protected' }, spawn = a.home(people.VAIL),
            desc = [[It's no bigger than a pantry: a shelf, a candle end, a pair of grey gloves folded one in the other. The back of the door has been leaned on until there's a hollow in the oak. The WALL's covered in names, scratched
              with a nail, in a very clear hand, from as high as she could reach down to the floor.]] },
    },
    links = { { 'red_stair', rb.U, 'red_barrow_door' } },
}
