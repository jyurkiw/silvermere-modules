-- Saint Orrin's on the Rock (design/sub_zones.md, 7), for 25 to 27: the causeway and the water below it, the abbey, its crypt, and the tower with the
-- Long Light in.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local people = sm.require('packs.sallow_mere.monsters.people')
local kinds = sm.require('packs.sallow_mere.monsters.east')
local reeds = sm.require('packs.sallow_mere.areas.b_reeds')
local rb = kit.rb

local HOUSE = kit.wild(3600, 3601, 1)

zone:area{
    id = 'abbey_causeway', at = { 54, 10 }, z = 0,
    rows = { '    c', '   /', '  c', ' /', 'f' },
    legend = {
        f = { id = 'causeway_foot', name = 'The Foot of the Abbey Causeway', spawn = kit.wild(3500, 3501, 1), desc = [[You come up out of the street on to a stone causeway, just wide enough for two. It's got a rail on the left, and the rail's polished. On the right-hand side
            there are shoes.]] },
        c = { name = 'The Abbey Causeway', spawn = kit.lair(3500, 3501, 3), texts = {
            [[They stood here. You can tell, it's worn. There's a dip in the stones, the whole length of it, as if they'd shuffled a long time in one place. Above you is a
                door, and there's a light on over it.]],
            [[The rock goes up black on one side. Somebody has scratched a line on it, level with your chest, and then a line at your chin, and then a line that you'd
                have to jump for.]] } },
    },
    links = { { 'causeway_foot', rb.D, 'abbey_gate' }, { 'abbey_causeway_2_0', rb.NE, 'abbey_steps' } },
}

zone:area{
    id = 'abbey_water', at = { 55, 9 }, z = 0,
    rows = { '    o', '   /', '  o', ' /', 'o' },
    legend = { o = reeds.OPEN },
    links = { { 'abbey_water_0_2', rb.S, 'abbey_stage' }, { 'abbey_water_2_0', rb.NE, 'water_stair' } },
}

zone:area{
    id = 'abbey', at = { 56, 19 }, z = 0,
    rows = {
        '      g-1       k-r-2-L',
        '      |  \\      |   |',
        '    1-g   c-c-3-c-3-h-h',
        '      |   |   |   |    \\',
        '      1   3   f   c     4',
        '      |   |   |   |     |',
        '      g-g-c-f-W-f-3   h-S',
        '      |   |   |   |',
        '      1   3   f   c-T',
        '          |   |   |',
        '          c-c-3-3-c',
        '          |   |   |',
        '          5   n   5   Q',
        '          |   |   |   |',
        'O-d-5-5-n-5-n-5-n-5-n-A',
        '  |',
        '  s',
        '   \\',
        '    w',
    },
    legend = {
        s = { id = 'abbey_steps', name = 'The Shut Door', spawn = kit.wild(3500, 3501, 1), desc = [[The door of Saint Orrin's is oak, twelve feet high, with a carving of the saint, holding out both arms. It's shut. There are marks on it, up to the height that a hand could
            reach, hundreds. In the bottom corner there's a wicket, on the latch.]] },
        w = { id = 'water_stair', name = 'The Water Stair', spawn = kit.wild(3600, 3601, 1), desc = [[A narrow stair cut in the rock, for the abbey's fish. There's a ring to tie a punt to, and a basket on a rope, and in the basket is a paper boat, and a card that says CARP, 6, AND NO CONVERSATION,
            PLEASE.]] },
        d = { id = 'abbey_porch', name = 'Behind the Door', spawn = HOUSE, desc = [[Two bars as thick as your body lie across the great door in iron brackets. Behind you, and out there, somebody knocks. Two knocks, and not hard. The candles all lean towards it, and lean
            back.]] },
        O = { id = 'porters_cell', name = 'The Porter\'s Cell', flags = kit.SAFE, spawn = kit.person(people.OSWIN), desc = [[A bed, a brazier, a crucifix, and a string running out through the keyhole with a cork on. It's the one place on the Rock that smells of people. He's cut a line in the door-post for every
            knock that he heard. They go all the way round the room.]] },
        n = { name = 'The Nave', spawn = HOUSE, light = -20, detail_pct = 65, texts = {
            [[Pillars go up into the dark and don't seem to arrive. Candles stand on every ledge, hundreds, and all alight. There's nobody lighting them. The wax has come down over the
                pews in curtains.]],
            [[The pews are full of blankets, folded, in heaps of ten. There are sixty. You count them again. It'd have been easy enough to cut them up.]],
            [[A painting covers the whole wall: Saint Orrin on the rock, with a lantern, and round him are people being saved from the sea. They've all got their hands over their
                eyes. It's the same in the next one. In the next one a man hasn't, and he isn't anything any more, from the neck up.]],
            [[A side chapel, for the drowned. It's got a ship hung in it, and a book of names. The last of them's dated a hundred years ago. NONE SINCE, says a neat hand,
                PRAISE BE.]],
            [[A stone knight's asleep on his tomb with his feet on a stone dog. The dog's gone. There are paw marks in the wax.]] },
            details = { 'Someone\'s singing, all on one line.', 'A light comes round behind the windows, and goes by.', 'Wax drips on your hand, and it holds on.', 'Two knocks, from the end of the church.',
                'An empty niche looks at you.', 'It\'s hot, for a church.' } },
        ['5'] = { like = 'n', name = 'A Side Chapel', spawn = kit.lair(3601, 3602, 2) },
        Q = { id = 'the_choir', name = 'The Choir Stalls', spawn = kit.lair(3601, 3601, 3), light = -20, desc = [[Forty stalls, facing, with a carved face on the end of each: pig, abbot, fox, abbot. The psalter's open on the big stand, and it turns its own page. The first line's THEY THAT GO DOWN. Someone
            has licked a finger to do it.]] },
        A = { id = 'high_altar', name = 'The High Altar', spawn = kit.lair(3600, 3602, 2), light = 0, desc = [[Gold, and more gold, and candles as tall as you. A brass plate says that it's been re-gilded, THIS YEAR, BY A KING'S GIFT, and gives the date. The stone behind has been rolled off a stair going down, and
            it's the warm that comes up.]] },
        c = { name = 'The Cloister', spawn = HOUSE, detail_pct = 60, texts = {
            [[A covered walk with a row of arches on one side, open on a small square garden. Your steps are repeated a little way behind you, in sandals.]],
            [[Desks are built into the wall here, where the sun would come. There's a sheet on one, with a capital half painted: a red O, and in it somebody at a door, very
                small, with a hand up.]],
            [[The flagstones are graves. PRIOR. PRIOR. COOK. They've sunk a little, so that the wax lies in them, and each has a prior-shaped candle, with a wick.]],
            [[Someone's washing hangs along the arches, thirty-one habits. They're stiff as boards. One's got a brother in it, and he's asleep, and he's dripping.]] },
            details = { 'It smells of honey, and burnt hair.', 'The shadow of a man goes along the wall, with a flame on its head.', 'The bell for something rings, and nobody comes.', 'A rat goes by, shining.' } },
        ['3'] = { like = 'c', name = 'A Procession', spawn = kit.lair(3600, 3601, 3) },
        f = { name = 'The Cloister Garden', spawn = kit.wild(3601, 3602, 1), texts = {
            [[Box, clipped into crosses, and gravel. It's been kept up. Behind the lavender there's a pair of shears, going by themselves, very slowly, or there's somebody very thin
                behind them.]],
            [[An apple tree against a sunny wall. The fruit's wax. It's exceedingly well done. One's got a bite out of it, and the teeth are still in.]],
            [[Beehives, twelve, in a row, all humming the same note. They're the reason that there's still any abbey. They aren't friendly about it.]] } },
        W = { id = 'abbey_well', name = 'The Abbot\'s Well', spawn = kit.wild(3602, 3602, 1), desc = [[A round well with a stone saint on each side. SWEET WATER, FREE TO ALL WHO THIRST. It's got a lid on now, and a lock on the lid. One of the plinths is empty and there's a
            set of deep, square footprints going away from it, over the box hedge.]] },
        k = { id = 'abbey_kitchen', name = 'The Kitchen', spawn = kit.lair(3600, 3600, 3), desc = [[A fireplace that you could turn a coach in. One pot, very big, is on the boil, and what's in it is yellow and goes blop. Ladles hang in order. A menu's chalked up on the wall for a week, and it's the
            same thing for a week.]] },
        r = { id = 'refectory', name = 'The Refectory', spawn = kit.wild(3600, 3600, 2), desc = [[Long tables, scrubbed white, laid for forty: a bowl, a spoon, a bowl, a spoon. In each bowl a candle end's been cut up small. Up in the reading-desk somebody's left a book open at the rule about
            strangers. It's very clear.]] },
        ['2'] = { id = 'refectory_end', name = 'The High Table', spawn = kit.lair(3600, 3600, 3), desc = [[The brothers sit in a row down one side, as in a painting, and all of them are lit. It's quite a cheerful sight, from the door. Then they all turn round, and the shadows go the other
            way.]] },
        L = { id = 'the_stores', name = 'The Stores', spawn = kit.elite(kinds.CELLARER, { kinds.TALLOW }, 3), desc = [[Flour, hams, cheeses, forty barrels of beer. It's all here still. He never gave any of it out. There's an inventory on the door, in his writing, right up to the last week, and under OPENING
            STOCK and CLOSING STOCK it's the same number.]] },
        h = { name = 'The Abbot\'s Lodging', spawn = HOUSE, texts = {
            [[It's carpeted. There's a good fire, and good chairs, and a map of the abbey as it's going to be, with two more towers. They're marked, in pencil: 100. 150. That leaves fifty.]],
            [[A writing desk, with a letter begun on it, and begun, and begun. DEAR MAYOR, WE HAVE ONLY SIXTY. DEAR WAT, I AM MORE SORRY THAN. MY SON,]],
            [[A cupboard full of blankets. There are three hundred and forty. They've still got the shop's string on.]] } },
        ['4'] = { id = 'chapter_house', name = 'The Chapter House', spawn = kit.lair(3600, 3602, 3), desc = [[An eight-sided room with a stone bench all round, for forty to sit and settle things. There was a vote. The beans are still in the bowl: thirty-eight white, and on the floor, a long way off, as if it
            had been thrown, one black.]] },
        S = { id = 'scriptorium', name = 'The Scriptorium', spawn = kit.wild(3601, 3601, 2), desc = [[Forty high stools, and a window for each. They were making a history of the abbey. The last leaf's still drying. ON THAT NIGHT THE WATER ROSE, it says, AND BY GOD'S GRACE NONE CAME TO US FOR
            HELP. The next word's been scratched out so hard that there's a hole.]] },
        g = { name = 'The Monks\' Graves', spawn = kit.wild(3600, 3602, 1), detail_pct = 50, texts = {
            [[A bit of level ground on top of the rock, with a wall, and crosses in it, small and all alike. Past the wall it's straight down. The whole mere's laid out there for you, with the
                town in it like a mouthful of teeth.]],
            [[Four newer graves, at the end of the row, and those have got no cross. It's a table knife stuck in each. They'd been digging with spoons.]],
            [[There's a stone bench by the wall with a view of the causeway. Somebody sat here, that night, and saw it all. There's a rosary, and it's been pulled to pieces.]] },
            details = { 'The grass is slippery with wax.', 'The wind smells of the river.', 'One of the angels has turned its back.' } },
        ['1'] = { like = 'g', name = 'Among the Angels', spawn = kit.lair(3602, 3602, 2) },
        T = { id = 'tower_foot', name = 'The Foot of the Light', spawn = kit.wild(3600, 3601, 2), desc = [[It's the bottom of a round tower, with a stair going up the inside of the wall. A chain hangs down the middle, ticking, with a stone on the end of it as big as a calf. Over the arch are painted
            seven monks with a lantern in the midst of them, and seven pairs of hands over seven pairs of eyes.]] },
    },
    links = { { 'abbey_steps', rb.SW, 'abbey_causeway_2_0' }, { 'water_stair', rb.SW, 'abbey_water_2_0' }, { 'high_altar', rb.D, 'crypt_3_2' }, { 'tower_foot', rb.U, 'dorter_3_0' } },
}

zone:area{
    id = 'crypt', at = { 64, 14 }, z = -1,
    rows = { '6-b-b', '|   |', 'b   6-b', '      |', '  R-6-b' },
    legend = {
        b = { name = 'The Crypt', spawn = kit.wild(3600, 3602, 1), light = -60, texts = {
            [[Low, round arches, and it's as warm as a stable. The dead brothers are on shelves, each with his name, and they've all been borrowed from. Tallow's tallow.]],
            [[They made the candles here. There are moulds in rows, of tin, in five sizes, and then there's one the size of a man, with a hinge down the side.]],
            [[The river's just the other side of this wall. You can hear it go by. Somebody's stuffed the cracks with pages.]],
            [[A row of iron-bound chests, for the poor. They're all shut. One's been left with a hand in it, and the lid down.]] } },
        ['6'] = { like = 'b', name = 'The Candle Cellar', spawn = kit.lair(3600, 3602, 3) },
        R = { id = 'orrins_bones', name = 'The Saint\'s Own Tomb', spawn = kit.lair(3602, 3602, 2), light = -60, desc = [[He was a ferryman, was Saint Orrin. It's on the stone: his boat, his pole, his lantern, and under that, WHOEVER KNOCKS. There's moss growing on the last word of it. The lid's been moved to one side, from
            underneath. It's empty.]] },
    },
    links = { { 'crypt_3_2', rb.U, 'high_altar' } },
}

zone:area{
    id = 'dorter', at = { 63, 15 }, z = 1,
    rows = { 'd-7-d-t' },
    legend = {
        d = { name = 'The Dorter', spawn = kit.wild(3600, 3601, 2), light = -30, texts = {
            [[A long loft under the beams, with a bed for every brother, and then, all down the middle, sixty more. They've been made up. There's a sprig of mint on each of the pillows.]],
            [[The beds here have run. There's a dent in the wax in every one where somebody lies down at night, and doesn't want to be alone with it, and is.]] } },
        ['7'] = { id = 'dorter_night', name = 'The Night Stair', spawn = kit.lair(3600, 3601, 3), light = -30, desc = [[A stair used to go down to the church from here, for the night office. It's been filled with tallow, to the brim, and set. There are brothers in it. A few of them have got an arm out,
            and they're lit.]] },
        t = { id = 'dorter_3_0', name = 'On the Light Stair', spawn = kit.wild(3601, 3601, 2), desc = [[Round and round. The windows are slits, and each one has a bit of the mere in: reeds, roofs, islands. Every minute the light goes by overhead, and all the cracks between the boards are as
            white as paper, and you find that you've shut your eyes.]] },
    },
    links = { { 'dorter_3_0', rb.D, 'tower_foot' }, { 'dorter_3_0', rb.U, 'light_clockwork' } },
}

zone:area{
    id = 'clockwork', at = { 66, 15 }, z = 2,
    rows = { 'v' },
    legend = { v = { id = 'light_clockwork', name = 'Under the Long Light', spawn = kit.lair(3601, 3602, 3), light = 0, desc = [[Brass wheels as tall as you are walk round each other, and a big weighted chain goes down through the floor. Somebody's hung habits all round the walls, for curtains, with the sleeves
        pinned over the cracks. There's a ladder. The hatch at the top has a line of white all round it. The light goes by.]] } },
    links = { { 'light_clockwork', rb.D, 'dorter_3_0' }, { 'light_clockwork', rb.U, 'the_long_light' } },
}

zone:area{
    id = 'light', at = { 66, 15 }, z = 3,
    rows = { 'A' },
    legend = { A = { id = 'the_long_light', name = 'The Long Light', spawn = kit.boss(kinds.ABBOT), light = 100, desc = [[A room made of glass. In the middle turns a lamp as big as a cottage, and all its shutters have been moved round to the inside, so that it doesn't show the abbey to the mere, but the abbot to
        himself. Everything it's passed over has gone white, and smooth, and hasn't any edges. There's one chair, with its back to the causeway.]] } },
    links = { { 'the_long_light', rb.D, 'light_clockwork' } },
}

tide.only('low', 'causeway_foot', 'down', 'The street\'s gone. There\'s a gate-top, with a cormorant on it, and then there\'s just water, all the way to the roofs.')
tide.only('low', 'causeway_foot', 'northeast', 'The stones go in under the water a yard from your feet. It\'s over the rail. It\'s just about where they\'d have stood.')

return true
