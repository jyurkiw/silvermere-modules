-- What the valley's people and monsters wear, hit with and leave behind (design/items.md has each against the best a stock shop sells at its
-- level). A common drop is under the shops' best, and a boss's is up to a seventh over it.
--
-- Each is made like the stock item of its kind, so the same classes may use it. ac and dr are ten times what the game shows.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

-- a description's lines, of up to 58 letters
local function wrap(text)
    local lines, line = {}, ''
    for word in text:gmatch('%S+') do
        if #line + #word + 1 > 58 then lines[#lines + 1], line = line, word
        else line = line == '' and word or line .. ' ' .. word end
    end
    lines[#lines + 1] = line
    return lines
end

local function item(t)
    local abilities = { { name = 'MinLevel', value = t.level } }
    for name, value in pairs(t.has or {}) do abilities[#abilities + 1] = { name = name, value = value } end
    table.sort(abilities, function(a, b) return a.name < b.name end)
    sm.define.item {
        id = t.id, like = t.like, name = t.name, desc = wrap(t.desc), cost = t.cost, currency = 'Gold', limit = 0,
        mindmg = t.dmg and t.dmg[1], maxdmg = t.dmg and t.dmg[2], speed = t.speed, accuracy = t.accuracy, strreq = t.strength,
        ac = t.ac, dr = t.dr, weight = t.weight, abilities = abilities,
    }
end

-- ---------------------------------------------------------------- weapons

-- from the monsters
item { id = 'setters_pick', like = 936, name = 'prop-setter\'s pick', level = 9, dmg = { 4, 16 }, speed = 1700, cost = 60,
    desc = 'A short, heavy pick with a new ash handle. Somebody has burned the initials T.C. into it, and somebody else has tried to file '
        .. 'them off.', has = { Quality = 1, BackstabAv = -20 } }
item { id = 'sweeps_knife', like = 68, name = 'sweep\'s knife', level = 10, dmg = { 2, 8 }, speed = 900, accuracy = 4, cost = 120,
    desc = 'A thin black blade for getting round corners. It doesn\'t shine at all, whichever way it\'s turned.',
    has = { Quality = 1, BackstabAv = 12, BackstabMax = 5 } }
item { id = 'sextons_spade', like = 82, name = 'sexton\'s spade', level = 11, dmg = { 6, 22 }, speed = 2100, accuracy = 0, strength = 65,
    cost = 180, desc = 'A long iron spade, bright along the edge and black everywhere else. The handle is worn to fit two hands, both of them '
        .. 'patient.', has = { Quality = 1 } }
item { id = 'orchard_billhook', like = 72, name = 'orchard billhook', level = 11, dmg = { 4, 14 }, speed = 1400, accuracy = 2, strength = 45,
    cost = 200, desc = 'A hooked blade on a short handle, for branches. It has been kept as sharp as the first day of picking.',
    has = { Quality = 1, BackstabAv = -10 } }
item { id = 'vine_staff', like = 867, name = 'black vine staff', level = 12, dmg = { 3, 13 }, speed = 1250, accuracy = 3, strength = 30,
    cost = 450, desc = 'A length of old vine, twisted as hard as horn. It\'s in leaf at the top, and if it\'s left standing in a corner it leans '
        .. 'toward the light.', has = { Quality = 1, Mana = 6, Spellcasting = 3 } }
item { id = 'pitmans_mattock', like = 81, name = 'pitman\'s mattock', level = 12, dmg = { 8, 26 }, speed = 2300, accuracy = 0, strength = 75,
    cost = 260, desc = 'A mattock with one end for clay and one for whatever\'s in the clay. It never quite dries.', has = { Quality = 1 } }
item { id = 'sword_cane', like = 633, name = 'under-butler\'s sword cane', level = 14, dmg = { 5, 17 }, speed = 1350, accuracy = 5, strength = 45,
    cost = 900, desc = 'An ebony cane with a silver pear for a knob. A quarter turn, and there are three feet of steel in it, very thin and very '
        .. 'clean.', has = { Quality = 2, BackstabAv = 5, BackstabMax = 6, Critical = 2 } }
item { id = 'thanes_axe', like = 868, name = 'red thane\'s axe', level = 15, dmg = { 7, 19 }, speed = 1650, accuracy = 4, strength = 60,
    cost = 1100, desc = 'A bearded axe, as red as the clay it lay in. There\'s a knot of silver wire hammered into the cheek of it, without an end '
        .. 'or a beginning.', has = { Quality = 2, Magical = 1, BackstabAv = -20 } }
item { id = 'hair_strung_wand', like = 867, name = 'singer\'s bow', level = 15, dmg = { 4, 14 }, speed = 1250, accuracy = 4, strength = 30, cost = 1200,
    desc = 'A bow for a harp, not for arrows: a yellow bone strung with long grey hair. It hums when somebody nearby is lying.',
    has = { Quality = 2, Magical = 1, Mana = 10, Spellcasting = 5 } }

-- the bosses'
item { id = 'reeves_maul', like = 91, name = 'staff of office', level = 12, dmg = { 6, 17 }, speed = 1550, accuracy = 3, strength = 50, cost = 700,
    desc = 'Three feet of black oak with a brass crown at the end that has been brought down on a great many tables. It carries the right to be '
        .. 'listened to.', has = { Quality = 2, Magical = 1, BackstabAv = -15 } }
item { id = 'kiln_iron', like = 87, name = 'kiln iron', level = 13, dmg = { 7, 18 }, speed = 1550, accuracy = 4, strength = 50, cost = 900,
    desc = 'The bar from a kiln door. It was red hot for so many years that it has never quite got over it, and it\'s warm to hold.',
    has = { Quality = 2, Magical = 1, BackstabAv = -15 } }
item { id = 'red_sword', like = 78, name = 'the red lord\'s sword', level = 15, dmg = { 10, 28 }, speed = 2050, accuracy = 6, strength = 75, cost = 2500,
    desc = 'It\'s as long as a man, and red from point to pommel. It isn\'t rust, and it isn\'t paint. Somebody was buried with this so that he\'d stay '
        .. 'where he was.', has = { Quality = 3, Magical = 2 } }

-- ---------------------------------------------------------------- armour

item { id = 'diggers_helm', like = 33, name = 'digger\'s helm', level = 9, ac = 40, dr = 6, cost = 60, weight = 120,
    desc = 'Boiled leather with an iron band, and a stub of candle stuck to the front in its own wax.', has = { UserLight = 25 } }
item { id = 'boar_hide_tunic', like = 12, name = 'boar-hide tunic', level = 11, ac = 150, dr = 15, cost = 300, weight = 400,
    desc = 'Red bristles on the outside, and two thicknesses of hide under them. In the rain it smells of the last owner.' }
item { id = 'boar_hide_leggings', like = 23, name = 'boar-hide leggings', level = 11, ac = 36, dr = 5, cost = 180, weight = 90,
    desc = 'Leggings of red boar hide, laced up the back with gut. You\'d go through brambles in these and not notice.' }
item { id = 'pickers_gloves', like = 40, name = 'picker\'s gloves', level = 11, ac = 28, dr = 3, cost = 150, weight = 40,
    desc = 'Soft leather, with the fingertips cut off and the palms black with sap. They grip.', has = { Dodge = 1 } }
item { id = 'pitmans_boots', like = 50, name = 'pitman\'s boots', level = 12, ac = 58, dr = 6, cost = 260, weight = 170,
    desc = 'Iron-shod boots to the knee. A little cold water comes out of them every time they\'re taken off.', has = { Stealth = -7 } }
item { id = 'livery_coat', like = 289, name = 'plum livery coat', level = 13, ac = 88, dr = 2, cost = 700, weight = 80,
    desc = 'A long coat of plum-coloured cloth with pear-tree buttons. The shoulders keep their shape when there\'s nobody in it, and now and then '
        .. 'one of them shrugs.', has = { Mana = 5, Magical = 1 } }
item { id = 'terracotta_breastplate', like = 18, name = 'terracotta breastplate', level = 13, ac = 225, dr = 92, cost = 900, weight = 1100,
    desc = 'A breastplate of green-glazed clay, as hard as steel, with a thumbprint over the heart. It rings when you tap it.',
    has = { HotDefence = 10, Stealth = -14, Dodge = -12 } }
item { id = 'holly_shield', like = 61, name = 'holly shield', level = 13, ac = 48, dr = 6, cost = 650, weight = 220,
    desc = 'Boards of box and holly grown together, not nailed. The leaves on the front of it are green, and have a point to make.',
    has = { Stealth = -5 } }
item { id = 'red_scale_leggings', like = 25, name = 'red scale leggings', level = 15, ac = 84, dr = 15, cost = 900, weight = 320,
    desc = 'Leather sewn with scales of red bronze. They were buried a very long time, and somebody has kept them polished.',
    has = { Stealth = -3, Dodge = -3 } }
item { id = 'boar_crest_helm', like = 36, name = 'boar-crested helm', level = 15, ac = 82, dr = 20, cost = 1000, weight = 320,
    desc = 'An iron helm with a bronze boar along the top. The boar\'s back is worn smooth, as if by the hand of somebody who was fond of it.',
    has = { Perception = -5 } }

item { id = 'moleskin_gloves', like = 40, name = 'moleskin gloves', level = 10, ac = 30, dr = 4, cost = 350, weight = 30,
    desc = 'Black, and as soft as breath, and much too large until you put them on.', has = { Stealth = 3 } }
item { id = 'moleskin_cloak', like = 53, name = 'moleskin cloak', level = 10, ac = 20, dr = 2, cost = 500, weight = 90,
    desc = 'One black skin, with no seam in it. Clay won\'t stick to it, and light doesn\'t much either.', has = { Stealth = 5, ColdDefence = 5 } }
item { id = 'reeves_coat', like = 14, name = 'reeve\'s mail coat', level = 12, ac = 200, dr = 50, cost = 800, weight = 550,
    desc = 'Fine mail, worn for twenty years under a good coat by a man who collected rents. There\'s a dent over each kidney.',
    has = { Stealth = -5, Dodge = -5 } }
item { id = 'duchess_ribbon', like = 190, name = 'first-prize ribbon', level = 12, ac = 12, dr = 2, cost = 600, weight = 5,
    desc = 'A blue satin ribbon with FIRST on it in gold thread. It has been round the neck of the biggest pig in the world, and it has made itself '
        .. 'at home there.', has = { AlterHp = 8, Magical = 1 } }
item { id = 'salamander_gloves', like = 41, name = 'kiln gauntlets', level = 13, ac = 45, dr = 6, cost = 700, weight = 90,
    desc = 'Thick grey gauntlets to the elbow, for taking things out of the fire. The palms are patterned with small scales, and they aren\'t sewn on.',
    has = { HotDefence = 15 } }
item { id = 'housekeepers_keys', like = 439, name = 'housekeeper\'s keys', level = 14, ac = 12, dr = 2, cost = 1100, weight = 60,
    desc = 'Forty keys on a steel ring, to hang from a belt. None of them jingles unless it means to.', has = { Perception = 6, Stealth = 4, Magical = 1 } }
item { id = 'bombazine_robe', like = 289, name = 'black bombazine robe', level = 14, ac = 95, dr = 4, cost = 1300, weight = 90,
    desc = 'Forty years of black, brushed every night. It stands very straight, and whoever wears it does too.',
    has = { Mana = 10, Spellcasting = 5, Magical = 1 } }
item { id = 'red_scale_coat', like = 15, name = 'red scale coat', level = 15, ac = 235, dr = 90, cost = 1800, weight = 900,
    desc = 'A coat of red bronze scales to the knee, each cut like a leaf. One is missing, on the left side, under the arm.',
    has = { Stealth = -10, Dodge = -6 } }
item { id = 'wolfskin', like = 56, name = 'red lord\'s wolfskin', level = 15, ac = 28, dr = 4, cost = 1300, weight = 200,
    desc = 'A whole wolf, with the head left on for a hood. It\'s a bigger wolf than there are.', has = { ColdDefence = 15, AlterHp = 6 } }
item { id = 'harls_torc', like = 190, name = 'torc of the red hill', level = 15, ac = 15, dr = 3, cost = 2200, weight = 60,
    desc = 'A rope of red gold as thick as a thumb, with a boar\'s head at each end. The boars look at each other, across the throat of whoever has it '
        .. 'on.', has = { AlterHp = 12, Magical = 2 } }

-- ---------------------------------------------------------------- what the quests pay

item { id = 'corries_hammer', like = 91, name = 'mason\'s hammer', level = 10, dmg = { 4, 15 }, speed = 1600, accuracy = 2, strength = 50, cost = 200,
    desc = 'A square-headed hammer for knocking on a hill to hear what it says. Tam Corrie has had it a long time, and has another.',
    has = { Quality = 1, BackstabAv = -15 } }
item { id = 'hymn_beads', like = 165, name = 'curate\'s beads', level = 10, ac = 8, dr = 0, cost = 200, weight = 10,
    desc = 'Beads of baked clay on a bell cord. There are sixty-two and a gap.', has = { Mana = 5, MagicResist = 3 } }
item { id = 'amber_drop', like = 165, name = 'drop of amber', level = 11, ac = 8, dr = 0, cost = 400, weight = 10,
    desc = 'A lump of old, dark sap the size of an egg, with a wasp in it. The wasp has turned round since you last looked.',
    has = { Mana = 6, Spellcasting = 2 } }
item { id = 'sows_ear_purse', like = 281, name = 'sow\'s-ear purse', level = 12, ac = 12, dr = 1, cost = 350, weight = 15,
    desc = 'A belt purse, lined with silk and stitched as fine as anything in Silvermere. It can be done. It takes Hanna Quince a winter.',
    has = { Dodge = 1 } }
item { id = 'glazed_ring', like = 163, name = 'green-glazed ring', level = 13, ac = 8, dr = 0, cost = 500, weight = 5,
    desc = 'A plain ring of fired clay under a deep green glaze. It was the first thing she ever got to come out right.',
    has = { HotDefence = 5, Mana = 4 } }
item { id = 'rose_cutting', like = 165, name = 'cutting of Hesper\'s Pride', level = 13, ac = 10, dr = 0, cost = 500, weight = 5,
    desc = 'A dark rose, cut on the slant and tied up in moss, to be worn at the throat. It doesn\'t wilt.', has = { MagicResist = 5, ManaRate = 5 } }
item { id = 'vail_seal', like = 163, name = 'Dame Vail\'s signet', level = 15, ac = 14, dr = 1, cost = 2500, weight = 5,
    desc = 'An iron ring with a seal on it: a pear tree over a shut gate. If you hold it to the light, the gate\'s not quite shut.',
    has = { MagicResist = 5, Mana = 6, Dodge = 1, Magical = 1 } }

return { wrap = wrap }
