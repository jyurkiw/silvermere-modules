-- The roofs of Sallow (design/sub_zones.md, 5): ridges, gutters and planks over the water, for 23 to 26. Three stairs go down through them to the
-- streets at low water, and at high water everybody in the streets comes up by the chimneys.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local people = sm.require('packs.sallow_mere.monsters.people')
local kinds = sm.require('packs.sallow_mere.monsters.town')
local shops = sm.require('packs.sallow_mere.items.shops')
local reeds = sm.require('packs.sallow_mere.areas.b_reeds')
local rb = kit.rb

local ROOF = kit.wild(3400, 3402, 1)

local roofs = zone:area{
    id = 'roofs', at = { 41, 6 }, z = 0,
    rows = {
        '                        c-2-H',
        '                        |    \\',
        '      2       2-p-p-1   r-r   2-2',
        '     /        |      \\  |     |',
        '    X-1       c-r     F-2     c-r-1',
        '   /   \\        |       |     |    \\',
        'S-p     p-p-r-1-r-p-p-r-2-p-p-1     r',
        ' \\          |       |       |      /',
        '  2-c-2     r-2   2-M-P     r-r-2-r',
        ' /     \\    |     |   |     |      \\',
        'r-1     r-2-r-2-c-r   1     1-G     r-1',
        '  |       |       |    \\    |         |',
        '  r-r-T   E-r     2-p-p-r-p-p-c-N-r-p-1-K',
        '  |       |  \\    |     |         |',
        '  1       1   1-r-2-c   1-1       2',
        '   \\     /      |       |  \\      |',
        '    1-p-p       p       r   1-p-p-2',
        '                |      /    |',
        '            1-r-r-2-r-1     R-r',
        '                    |          \\',
        '                    c           2-Q',
    },
    legend = {
        S = { id = 'school_stage', name = 'The School Roof', spawn = ROOF, desc = [[The punt bumps, and it's a gutter. In front of you a slate roof goes up out of the water to a small bell-cote, with no bell in it, and a weathercock. NORTH, it says, SOUTH,
            EAST, and the fourth's been bent down to make a step.]] },
        r = { name = 'The Ridges', spawn = ROOF, detail_pct = 65, texts = {
            [[You go along a ridge with one foot either side. The slates run down both ways into brown water. It's as good as a street, and about as wide as
                your boot.]],
            [[Here three roofs meet, and make a valley, with a small beach in it. Somebody's planted beans. They do very well.]],
            [[A dormer stands open. There's a bedroom in it, and the water's as high as the bed. The covers are turned down. A candlestick goes round and round
                on the surface.]],
            [[The slates are off here, and you walk along the rafters, over nothing, over something dark that slaps. A wardrobe's come up under the hole, and it's trying
                to get out.]],
            [[It's a thatched one, very old and soft, and it's turned into a meadow. There are cowslips. A goat looks at you. There's no telling how, and it isn't
                going to say.]],
            [[A weathervane, a stone pineapple, a gilded eel. This will have been one of the big houses. They thought about how it'd look from the road, and never
                about how it would look from up here.]],
            [[A row of small roofs, all alike, like the backs of sheep. A clothes line's still strung between two of them. The pegs are on it, in pairs, holding up
                nothing.]],
            [[Someone's cut a line of footholds up this one, neat and shallow. They're for bare feet, small ones, and then bigger, as you go up.]] },
            details = { 'A slate goes, and you listen to it all the way down.', 'The water slaps under the eaves.', 'There\'s a white streak down everything.',
                'You can see the abbey, with its light going round behind the windows.', 'It\'s windy, and it wasn\'t a moment ago.', 'Something bumps, inside, on the ceiling.',
                'Hammering, a long way off. It stops when you do.', 'Someone\'s chalked an arrow, and then a cow.' } },
        ['1'] = { like = 'r', name = 'A Stripped Roof', spawn = kit.lair(3400, 3400, 2) },
        ['2'] = { like = 'r', name = 'A Gulls\' Roost', spawn = kit.lair(3401, 3402, 2) },
        p = { name = 'On the Planks', spawn = ROOF, detail_pct = 50, texts = {
            [[There's a gap as wide as a street, and it is one. A plank goes over. It's been tied on at both ends by somebody who ties good knots, and it bends in the middle by
                just as much as you'd expect.]],
            [[It's a church door laid flat, and then a ladder laid flat, and then half a table. You go over on hands and knees, looking down through the rungs at a
                lamp-post, looking up.]],
            [[A rope bridge, made of bell ropes, with the red and white grips still on. It's in stripes. Each step you take rings something, in your
                knees.]],
            [[They've floated a shop front across the gap. You walk along on the word HABERDASHER. It turns a bit to the left at the D.]] },
            details = { 'Halfway over, a gull has a look at your ears.', 'It\'s been greased, at one end. That wasn\'t the wind.', 'Under you an eel swims through a bedroom.', 'Don\'t bounce.' } },
        c = { name = 'A Chimney Stack', spawn = ROOF, detail_pct = 60, texts = {
            [[Six pots in a row, on a stack as big as a cottage. The bricks are warm on the south side. Soot's been knocked off all round the lip of the biggest one, by somebody
                coming out of it who was in a hurry.]],
            [[A chimney with iron rungs up the outside and, when you look, down the inside too. It breathes on you: wet, and cold, with a bit of old bacon in
                it.]],
            [[Two stacks lean together at the top, like people talking. There's a hammock between them. Whoever sleeps in it has a very good view and
                no nerves.]] },
            details = { 'There are nail marks down the brick, from inside.', 'A wet hat\'s been hung on one of the pots to dry.', 'You can hear water in it, talking.' } },
        X = { id = 'school_loft', name = 'The School Loft', spawn = ROOF, desc = [[It's under the bell-cote, dry, and full of desks. They must have carried them up here. The windows have all been opened, on the side
            towards the water. There's a stair in the floor, and the bottom of it's green. Somebody's drawn a line on the wall for each child's height, with the names.]] },
        E = { id = 'eels_attic', name = 'The Attic of the Three Eels', spawn = ROOF, desc = [[Trunks, a rocking chair, and a bed for the potboy. The inn's sign has been brought up here and leaned against the wall: three gold
            eels, looking surprised. There's a wide stair down. It smells of beer and river, about half and half.]] },
        R = { id = 'tanners_loft', name = 'The Loft in Tanner\'s Row', spawn = ROOF, desc = [[Hides have been hanging up here for twenty-two years, and they've cured. Nobody'll ever want for boots. A ladder goes down through a hatch into the shop, and somebody's painted
            the rungs white, to be seen from below, in a hurry, in the dark.]] },
        F = { id = 'foremans_roof', name = 'The Corn Exchange', spawn = kit.elite(kinds.FOREMAN, { kinds.THIEF }, 3), desc = [[It had a dome, all lead, and they're three-quarters of the way round it. The gang's got a brazier going and a crane up. The plans are spread on a drawing board, held
            down with somebody's silver. MOOT HALL, it says, next, and there's a tick by everything before it.]] },
        M = { id = 'moot_roof', name = 'The Roof of the Moot Hall', spawn = kit.boss(kinds.BLACKBACK), desc = [[It's the highest roof in Sallow, and it's white from end to end. The clock's under your feet, both hands straight up.
            Behind it hangs the bell, as big as a hut, a yard off the slates, with nothing in its mouth to ring it. That isn't white: there's a clean dry patch under it, and scratched on the
            inside, at about the height of a boy, five short lines, and "MISSED".]] },
        P = { id = 'pips_loft', name = 'Pip\'s Loft', flags = kit.SAFE, spawn = kit.person(people.PIP), desc = [[It was the pigeon loft, and there are still some, and they pay rent. It has a stove, a bed that hangs from ropes, and a carpet up on the wall, because he'd heard that you
            have them. In one corner there's a cradle made out of a drum. He's kept a hen in it.]] },
        G = { id = 'the_high_shop', name = 'The High Shop', flags = kit.SAFE, room_type = 'Shop', shopnum = shops.HIGH_SHOP, spawn = kit.person(people.GULL), desc = [[A greenhouse, on a flat roof, with a counter. Everything hangs from the iron on
            strings, out of the wet, and turns: coats, swords, a stuffed bear. It's the only shop in the world that's shut if it's windy. There's a coil of rope for customers.]] },
        T = { id = 'town_hatch', name = 'The Town Hatch', spawn = ROOF, desc = [[A brick turret stands up out of the water, with an iron door, and TOWN HATCH on it, and BY ORDER. Inside's a hand-wheel, painted red, as wide as your arms. A plate says:
            TO LET HER DOWN, TURN. Below, under the paint, it says, MAY WANT TWO. There's grease on the spindle.]] },
        N = { id = 'nick_roof', name = 'The Post by the Chandler\'s', spawn = ROOF, desc = [[An oak post's been lashed to the chandler's chimney, and goes down past the gutter, with nicks in it. There's a bucket on a string, and a tin cup. The gutter's
            full of what floats: corks, feathers, a paper boat.]] },
        H = { id = 'abbey_stage', name = 'The Vicar\'s Balcony', spawn = ROOF, desc = [[It's a stone balcony, very handsome, and a punt's tied up to it. Out to the northeast is the rock, with Saint Orrin's on the top, black, with one light going round. He'll have sat here with
            his tea and envied it.]] },
        K = { id = 'east_stage', name = 'The Last Roof in Sallow', spawn = ROOF, desc = [[The town stops. This was the lock-keeper's, and his punt's still tied to his chimney. East, over the race, is a long bank with a big square house
            on it, and you can feel it from here, through the slates, through your boots: round, and round.]] },
        Q = { id = 'south_stage', name = 'The Malthouse Roof', spawn = ROOF, desc = [[A great steep roof with a wooden hoist sticking out at the end of it. There's a rope on the hoist and a punt on the rope. Southward it's all
            open water, and then low islands. One of them has a light on it, in the daytime.]] },
    },
    links = { { 'school_stage', rb.W, 'north_water_6_2' }, { 'abbey_stage', rb.N, 'abbey_water_0_2' }, { 'east_stage', rb.E, 'mill_race' },
        { 'south_stage', rb.S, 'south_water_3_0' }, { 'school_loft', rb.D, 'the_school' }, { 'eels_attic', rb.D, 'the_three_eels' },
        { 'tanners_loft', rb.D, 'tanners_shop' } },
}

local FULL = 'The stair goes down four steps, and then it\'s water, right up, with a chair in it.'
for _, id in ipairs{ 'school_loft', 'eels_attic', 'tanners_loft' } do tide.only('low', id, 'down', FULL) end
tide.only('high', 'school_stage', 'west', reeds.AGROUND)
tide.only('high', 'abbey_stage', 'north', reeds.AGROUND)
tide.only('high', 'east_stage', 'east', reeds.AGROUND)
tide.only('high', 'south_stage', 'south', reeds.AGROUND)

local POST, HATCH = zone:room('nick_roof'), zone:room('town_hatch')
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        if p.map ~= zone.map or p.room ~= POST then return false end
        local what = (words[#words] or ''):lower()
        if what ~= 'post' and what ~= 'nicks' then return false end
        tide.post(p)
    end }
end

sm.command{ word = 'turn', min = 4, run = function(p, words)
    if p.map ~= zone.map or p.room ~= HATCH or (words[#words] or ''):lower() ~= 'wheel' then return false end
    if tide.let_down(p) then
        sm.room.tell(p.map, p.room, 'The wheel fights, and gives, and spins. Under the whole town something the size of a barn door goes up in its grooves.', 'green')
    else
        p:tell('You heave on it. It\'s open as far as it\'ll go already.')
    end
end }

local chimneys = { 'school_loft', 'eels_attic', 'tanners_loft' }
for _, id in ipairs(roofs.by.c) do chimneys[#chimneys + 1] = id end
return { chimneys = chimneys }
