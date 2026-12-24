-- What the wood gives that's worn or wielded (design/items.md), for 15 to 22: measured against the best a stock shop sells at
-- the level, a common drop under it and a boss's a little over. Class limits, strength and anything not given come from the
-- plain stock item each is `like`.
--
-- Returns the items' numbers by name in capitals: gear.THORN_BRACERS.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

--- Breaks a paragraph into an item description's lines.
function M.lines(text)
    local out, line = {}, ''
    for word in text:gmatch('%S+') do
        if #line + #word + 1 > 60 and line ~= '' then out[#out + 1], line = line, word
        else line = line == '' and word or line .. ' ' .. word end
    end
    out[#out + 1] = line
    return out
end

-- { id, like, name, level, cost in gold, description, fields, abilities }
local function item(id, like, name, level, cost, desc, fields, abilities)
    local list = { { name = 'MinLevel', value = level } }
    for k, v in pairs(abilities or {}) do list[#list + 1] = { name = k, value = v } end
    table.sort(list, function(a, b) return a.name < b.name end)
    local spec = { id = id, like = like, name = name, cost = cost, currency = 'Gold', desc = M.lines(desc), abilities = list }
    for k, v in pairs(fields) do spec[k] = v end
    sm.define.item(spec)
    M[id:upper()] = sm.id.item(id)
end

-- the plain stock things
local DAGGER, AXE, MACE, GREATSWORD, STAFF, BOW = 68, 71, 87, 78, 100, 591
local BLADED_STAFF, WARHAMMER, SHORTSWORD, HAMMER = 461, 91, 67, 451
local HOOD, HELM, GLOVES, GAUNTLETS, BOOTS, SHOES = 32, 33, 38, 41, 49, 45
local BRACERS, CLOAK, NECKLACE, TROUSERS, RIGID_PANTS, BELT = 424, 53, 165, 20, 23, 281
local ROBES, TUNIC, SCALE, PLATE, SHIELD, RING, EARRINGS, WRIST = 9, 12, 15, 16, 59, 161, 1984, 817

-- ---------------------------------------------------------------- the toolmaker's and the tally hut's, 15 to 17

item('burners_axe', AXE, 'burner\'s axe', 15, 900, [[A felling axe with a long hickory helve, black with other people's
    hands. The edge has been stoned until it looks wet.]], { mindmg = 6, maxdmg = 18, speed = 1650, accuracy = 3 }, { Quality = 2 })
item('slashing_hook', GREATSWORD, 'slashing hook', 15, 950, [[Three feet of hooked blade on four of ash. It's for hedges.
    Out here the hedges have it coming.]], { mindmg = 8, maxdmg = 26, speed = 2150, accuracy = 2 }, { Quality = 2 })
item('stake_mallet', MACE, 'stake mallet', 15, 700, [[An elm head bound in iron, for driving stakes. There's a dent in the
    middle of it where the elm has met something harder.]], { mindmg = 5, maxdmg = 16, speed = 1400, accuracy = 3 }, { Quality = 2 })
item('spar_knife', DAGGER, 'spar knife', 15, 600, [[The short hooked knife that thatching spars are split with. It goes
    along the grain of most things.]], { mindmg = 3, maxdmg = 11, speed = 1050, accuracy = 3 }, { Quality = 2, BackstabAv = 15 })
item('ash_pole', STAFF, 'ash pole', 15, 600, [[A straight pole out of the coppice, peeled, with the bark left on for a grip.
    It has a hum in it if you hold it lightly.]], { mindmg = 4, maxdmg = 14, speed = 1250 }, { Mana = 5, Spellcasting = 3 })
item('burners_jerkin', TUNIC, 'burner\'s jerkin', 15, 900, [[Two hides thick, stiff with smoke, and burned here and there in
    small round holes. No thorn has got through it yet.]], { ac = 155, dr = 16 })
item('burners_hood', HOOD, 'burner\'s hood', 15, 300, [[A leather hood with a cape to it, to keep sparks off the neck.]],
    { ac = 35, dr = 3 })
item('smock', ROBES, 'charcoal smock', 15, 400, [[A long linen smock. It was white. Every pocket has something useful in the
    bottom of it, and none of it can be got out.]], { ac = 82 }, { Mana = 5 })

-- ---------------------------------------------------------------- the rides, 15 to 17

item('thorn_bracers', BRACERS, 'thorn bracers', 15, 500, [[Bramble stems plaited about the forearm with the thorns turned
    out. Most of the thorns.]], { ac = 17, dr = 2 })
item('tusk_charm', NECKLACE, 'boar-tusk charm', 15, 450, [[Half a tusk on a thong, polished by being worried at.]],
    { ac = 4 }, { AlterHp = 6 })
item('sprite_ring', RING, 'curtain ring', 15, 600, [[Something small has worn this as a belt. It tingles.]],
    { ac = 6 }, { Mana = 6, Magical = 1 })
item('kern_hood', HOOD, 'leaf-sewn hood', 15, 400, [[Green rag with leaves sewn on it, tip over stalk, like slates. They've
    been changed for the season.]], { ac = 33, dr = 2 }, { Stealth = 3 })
item('woodkern_bill', BLADED_STAFF, 'woodkern\'s bill', 16, 700, [[A hedger's bill beaten out longer, with a hook on the back
    for pulling people off horses. There have been no horses for years.]],
    { mindmg = 7, maxdmg = 24, speed = 1900, accuracy = 2, strreq = 60, weight = 180 }, { Quality = 2 })
item('kern_bow', BOW, 'kern\'s yew bow', 16, 750, [[Yew, a little over a man's height, with a grip bound in blue thread out of
    an army coat.]], { mindmg = 5, maxdmg = 19, speed = 1625, accuracy = 8 }, { Quality = 2 })
item('kern_boots', BOOTS, 'soft-soled boots', 15, 450, [[Deerskin, with the hair left on the soles. You can't hear yourself
    in them, and it takes some getting used to.]], { ac = 33, dr = 3 }, { Stealth = 4 })
item('kern_jerkin', SCALE, 'horn-scale coat', 16, 1100, [[Slices of antler and horn sewn on to an army coat, close, like a
    fish. The lion on the breast has been covered up first.]], { ac = 212, dr = 63, weight = 720 })
item('rookers_knife', SHORTSWORD, 'Rooker\'s persuader', 17, 1600, [[A long thin knife with a grip of black horn. Fifty-one
    small notches go up the back of the blade, in fives, and one over.]],
    { mindmg = 5, maxdmg = 17, speed = 1250, accuracy = 6 }, { Quality = 3, BackstabAv = 12, BackstabMax = 5 })
item('toll_belt', BELT, 'toll-taker\'s belt', 16, 1200, [[A broad belt with forty buckles let into it, off forty other
    belts.]], { ac = 14, dr = 2 }, { Damage = 1 })

-- ---------------------------------------------------------------- the wolf country, 16 to 18

item('wolfskin', CLOAK, 'wolfskin cloak', 16, 900, [[The whole skin, with the head for a hood. The dogs in any village will have
    an opinion about it.]], { ac = 20, dr = 2, weight = 60 })
item('catskin_gloves', GAUNTLETS, 'catskin gloves', 16, 600, [[Tawny fur outside, and the claws left in.]],
    { ac = 36, dr = 3, weight = 50 }, { Thievery = 3 })
item('moon_beads', NECKLACE, 'moon-bead necklace', 17, 900, [[Round white pebbles, each with a hole in it that nobody bored. They're
    always cold.]], { ac = 3 }, { Mana = 10, Magical = 1 })
item('dams_tooth', NECKLACE, 'grey tooth', 17, 2000, [[A wolf's back tooth as big as a walnut, worn smooth. When you've gone quiet
    you can feel a pulse in it.]], { ac = 8 }, { AlterHp = 14, Magical = 1 })
item('grey_mantle', CLOAK, 'mantle of the grey dam', 17, 2200, [[Heavy, scarred, and very warm. Whelps have been asleep in this.]],
    { ac = 25, dr = 3, weight = 90 }, { ColdDefence = 10, Magical = 1 })
item('hunger_fang', DAGGER, 'white fang', 17, 1800, [[A fang as long as your hand, set in a bone grip. It's so white that it hurts,
    and the cold comes off it like a smell.]], { mindmg = 5, maxdmg = 15, speed = 1100, accuracy = 6 },
    { Quality = 3, BackstabAv = 15, Magical = 2 })
item('verderers_boots', BOOTS, 'verderer\'s boots', 17, 1200, [[Good brown boots, resoled so often that nothing is left of the first
    pair but the laces.]], { ac = 38, dr = 4 })

-- ---------------------------------------------------------------- the hollows, 17 to 19

item('silk_gloves', GLOVES, 'grey silk gloves', 17, 700, [[Thin as breath. Things you've picked up are inclined to stay picked
    up.]], { ac = 17 }, { Magical = 1, Mana = 3 })
item('silk_sash', BELT, 'grey silk sash', 17, 800, [[It goes round you three times, and you never did tie it.]],
    { ac = 11 }, { Magical = 1, Spellcasting = 4 })
item('moth_slippers', SHOES, 'moth-down slippers', 17, 700, [[Soft and ash-coloured. They leave a little dust behind at every step, and
    no print in it.]], { ac = 18 }, { Magical = 1, Stealth = 3 })
item('silk_robes', ROBES, 'grey silk robes', 18, 1600, [[Hollow-spun, in one piece. There's no seam in it, and no way of telling how
    they got you out of the last person to wear it.]], { ac = 92, weight = 40 }, { Magical = 1, Mana = 6 })
item('thrum_robes', ROBES, 'robes of the Thrum', 19, 3400, [[Grey, until it moves, and then there are people in the pattern. If you hold
    your breath you can hear it hum.]], { ac = 102, dr = 4, weight = 40 }, { Magical = 2, Mana = 10, ManaRate = 6, Dodge = 3 })
item('thrum_cord', WRIST, 'humming cord', 18, 2000, [[A grey thread with a great many knots in it, tied about the wrist. It tells you
    when somebody else has touched something.]], { ac = 4 }, { Magical = 1, Dodge = 4, Perception = 5 })
item('reels_shawl', CLOAK, 'Tib Reel\'s shawl', 18, 1500, [[Plain grey, plain weave, and there isn't a mistake in it.]],
    { ac = 22, dr = 1 }, { Magical = 1, MagicResist = 3 })

-- ---------------------------------------------------------------- Hollinby, 18 to 20

item('holly_cudgel', MACE, 'holly cudgel', 18, 1000, [[White holly wood with the knots left on. It's the heaviest wood there is that
    still floats, and it only just does.]], { mindmg = 6, maxdmg = 19, speed = 1450, accuracy = 4 }, { Quality = 2 })
item('hollin_shawl', CLOAK, 'ivied shawl', 18, 900, [[Knitted, and the ivy has gone in and out of every stitch. It's still growing, but
    only a little.]], { ac = 19, dr = 1 }, { Mana = 5 })
item('hound_collar', NECKLACE, 'spiked dog collar', 18, 900, [[A sheepdog's collar with iron spikes, against wolves. The plate says
    FLY, HOLLINBY.]], { ac = 11, dr = 2 })
item('wardens_coat', PLATE, 'churchwarden\'s coat', 19, 2400, [[A long black coat, and under the cloth the bark is an inch thick and
    laps like slates.]], { ac = 238, dr = 85, weight = 1200 })
item('reeves_staff', WARHAMMER, 'reeve\'s mace', 19, 3200, [[The village's own mace: oak, with a brass acorn. It's grown a leaf. Everybody
    of Hollinby would know it.]], { mindmg = 8, maxdmg = 23, speed = 1600, accuracy = 6 }, { Quality = 3, Magical = 2 })
item('oak_plate', PLATE, 'heart-of-oak breastplate', 20, 3800, [[Plates of heartwood, black as iron with age, shaped to somebody who sat very
    upright.]], { ac = 262, dr = 115, weight = 1300 }, { Magical = 1 })
item('pasks_ring', RING, 'tin wedding ring', 18, 1500, [[Two tin rings, one inside the other. It was all he could get on a
    private's pay.]], { ac = 12, dr = 1 }, { AlterHp = 8 })

-- ---------------------------------------------------------------- the drowned roots, 18 to 20

item('bootlace_belt', BELT, 'bootlace belt', 18, 1000, [[A flat black cord that goes twice about the waist. You buckle it, and it takes up the
    slack.]], { ac = 13, dr = 2 }, { AlterHp = 4 })
item('cap_shield', SHIELD, 'cap shield', 18, 1100, [[The cap of something that stood as high as you, dried as hard as horn. It weighs
    hardly anything.]], { ac = 58, dr = 9, weight = 150 })
item('lamprey_ring', RING, 'ring of teeth', 18, 1000, [[Round, bone, and with all the teeth pointing in. It fits everybody.]],
    { ac = 8 }, { Damage = 1 })
item('drovers_hat', HELM, 'drover\'s hat', 18, 900, [[A leather hat with a brim, stiff as a pan from twenty-two years in the wet.]],
    { ac = 46, dr = 8, weight = 60 })
item('foxfire_rod', STAFF, 'foxfire rod', 19, 1800, [[A rotten branch that has never been quite rotten enough to break. It glows green,
    enough to see your hand by.]], { mindmg = 5, maxdmg = 17, speed = 1300, accuracy = 3 },
    { Magical = 2, Mana = 10, ManaRate = 5, Spellcasting = 4, UserLight = 75 })
item('kings_cap', HELM, 'honey-cap crown', 20, 3000, [[Seven small caps on one stem, the colour of honey, in a ring. It's comfortable. That's
    what worries you.]], { ac = 72, dr = 12, weight = 80 }, { Magical = 1, AlterHp = 10 })
item('lace_whip', SHORTSWORD, 'black lash', 20, 3200, [[Nine feet of bootlace, with a handle where somebody has held it. It has an idea of
    its own about where it's going, and it's a good one.]],
    { mindmg = 6, maxdmg = 21, speed = 1450, accuracy = 7 }, { Quality = 3, Magical = 2, BackstabAv = 8 })

-- ---------------------------------------------------------------- the ring, 19 to 21

item('askers_robe', ROBES, 'asker\'s robe', 19, 1800, [[Undyed wool, green to the knee with standing in one place.]],
    { ac = 95, dr = 3, weight = 70 }, { ManaRate = 6, Mana = 5 })
item('hawthorn_circlet', HOOD, 'hawthorn circlet', 19, 1700, [[Hawthorn, twisted green, and in flower. It isn't lucky to bring it indoors.]],
    { ac = 30, dr = 2, weight = 10 }, { Mana = 10, Spellcasting = 4, Magical = 1 })
item('antler_knife', DAGGER, 'antler knife', 19, 1400, [[One tine, ground to an edge. A few petals are stuck to the grip, and won't
    brush off.]], { mindmg = 4, maxdmg = 15, speed = 1100, accuracy = 5 }, { Quality = 2, BackstabAv = 14 })
item('mistletoe_pin', EARRINGS, 'mistletoe berries', 19, 1500, [[Two white berries on wire. They never shrivel.]],
    { ac = 2 }, { Mana = 6, Dodge = 2 })
item('oakheart_maul', HAMMER, 'oakheart maul', 20, 2300, [[A lump of oak with a branch for a handle, just as it broke. There's a yard of old
    rope round it.]], { mindmg = 10, maxdmg = 33, speed = 2400, accuracy = 0 }, { Quality = 2 })
item('bark_greaves', RIGID_PANTS, 'bark greaves', 19, 1600, [[Oak bark, softened, bent, and dried to the leg.]],
    { ac = 62, dr = 14, weight = 260 })
item('yew_bow', BOW, 'Father Yew\'s bow', 20, 3600, [[Heartwood and sapwood, red and white. It draws like a held breath.]],
    { mindmg = 7, maxdmg = 24, speed = 1550, accuracy = 12 }, { Quality = 3, Magical = 2, Dodge = 2 })
item('yew_sickle', MACE, 'yew-hafted rod', 20, 3300, [[A short rod of red yew with a knot at the head, dark with being held. Druids and priests
    know how to say no with one.]], { mindmg = 7, maxdmg = 21, speed = 1450, accuracy = 7 },
    { Quality = 3, Magical = 2, Mana = 8, Spellcasting = 4 })
item('listeners_ring', RING, 'listener\'s ring', 20, 2500, [[A ring of living root. If you put it to your ear there's somebody
    talking, a long way off, too tired to stop.]], { ac = 10, dr = 1 }, { Mana = 8, Magical = 1, AlterHp = 6 })

-- ---------------------------------------------------------------- the heart, 20 to 22

item('alder_shield', SHIELD, 'red alder shield', 20, 2000, [[White where it's whole and red where it's cut. It was a door, and it still stands
    like one.]], { ac = 66, dr = 12, weight = 260 })
item('rush_gown', ROBES, 'rush gown', 20, 2200, [[Plaited rushes, green and always wet at the hem.]], { ac = 98, dr = 4, weight = 60 },
    { Mana = 10, ManaRate = 5 })
item('water_pearl', EARRINGS, 'black pearls', 20, 2000, [[Two river pearls the colour of the water they were in.]], { ac = 3 },
    { Mana = 10, Magical = 1 })
item('heron_spear', GREATSWORD, 'heron spear', 20, 2400, [[A long grey bill on a long grey pole. It's no use for anything but one quick stab,
    and that's all it's ever needed.]], { mindmg = 11, maxdmg = 33, speed = 2350, accuracy = 6 }, { Quality = 3 })
item('heron_cloak', CLOAK, 'heron-feather cloak', 20, 2200, [[Grey feathers that shed the water. You find that you can stand still in it for a very
    long time.]], { ac = 22, dr = 2 }, { Stealth = 4, BackstabAv = 5 })

-- what's done about Mother Alder (story/heart.lua): one of the three for everybody, by class
item('hearts_blood', AXE, 'heart\'s blood', 21, 6000, [[A slab of red alder that took an edge as soon as it was cut, and has never needed another. It
    weeps a little at the grain.]], { mindmg = 9, maxdmg = 25, speed = 1625, accuracy = 8, strreq = 50 },
    { Quality = 4, Magical = 3, Damage = 1 })
item('quiet_mantle', CLOAK, 'mantle of quiet', 21, 6000, [[Dead leaves, every kind there is, fallen into the shape of a cloak. No sound comes
    from under it at all.]], { ac = 28, dr = 3 }, { Magical = 2, MagicResist = 6, AlterHp = 14, Stealth = 5 })
item('askers_branch', STAFF, 'asking branch', 21, 6000, [[A green branch, in leaf, with catkins on it. She gave it to you. When you speak near it, the
    leaves turn over to listen.]], { mindmg = 6, maxdmg = 20, speed = 1300, accuracy = 6 },
    { Quality = 4, Magical = 3, Mana = 18, ManaRate = 10, Spellcasting = 8 })

return M
