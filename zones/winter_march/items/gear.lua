-- What's worn and wielded (design/items.md). It's measured against the best the stock game sells: what a common monster drops is about level with it,
-- a sub-zone's boss's is up to a tenth over, and the Hollow King's 15 in a hundred. Type, class limits, strength and what isn't given come with `like`.
--
-- Returns nothing: the items are called by name.

local sm = sm or require('tools.mock_sm.mock_sm')

local function wrap(text)
    local lines, line = {}, ''
    for word in text:gmatch('%S+') do
        if #line + #word + 1 > 58 then lines[#lines + 1], line = line, word
        else line = line == '' and word or line .. ' ' .. word end
    end
    lines[#lines + 1] = line
    return lines
end

local function item(id, name, like, level, fields, desc)
    local def = { id = id, name = name, like = like, desc = wrap(desc), currency = 'Gold', limit = 0, abilities = { { name = 'MinLevel', value = level } } }
    for k, v in pairs(fields) do
        if k == 'abilities' then
            for name_, value in pairs(v) do def.abilities[#def.abilities + 1] = { name = name_, value = value } end
        else
            def[k] = v
        end
    end
    table.sort(def.abilities, function(a, b) return a.name < b.name end)
    sm.define.item(def)
end

-- the stock pieces these are measured against
local TRIDENT, SPIKED_CLUB, HAMMER, MACE, GIANT_CLUB, STAFF = 1068, 1211, 1069, 875, 1208, 871
local SCIMITAR, SHORTSWORD, GREATSWORD, HEAVY_SPEAR, LONGBOW = 272, 1904, 1070, 1293, 1229
local PLATE, GREAVES, HELM, GAUNTLETS, SABATONS = 860, 1867, 405, 1865, 1864
local HAUBERK, CHAUSSES, COIF = 419, 1857, 1859
local JACK, BREECHES, HOOD, LEATHER_GLOVES, LEATHER_BOOTS = 854, 1195, 1875, 1852, 1853
local TUNIC, TROUSERS, SLIPPERS, SILK_GLOVES, SKULLCAP, CAPE = 862, 830, 1837, 1836, 401, 1320
local SHIELD, BRACERS, COLLAR, BALDRIC, CLOAK, RING = 857, 1868, 1205, 1883, 421, 433

-- ---------------------------------------------------------------- weapons that common ones carry

item('carters_whip', 'carter\'s long whip', SCIMITAR, 38, { mindmg = 8, maxdmg = 25, speed = 1950, accuracy = 11, cost = 5000 },
    'Nine feet of plaited hide with a frozen lash. It was made to be heard, and not felt. The cold has altered that.')
item('army_pike', 'army pike', HEAVY_SPEAR, 40, { mindmg = 12, maxdmg = 42, speed = 3600, accuracy = 2, cost = 5500 },
    'Ash, and fourteen feet of it, and a foot of good plain steel. A name has been burned in the butt, and then a different one.')
item('serjeants_halberd', 'serjeant\'s halberd', GREATSWORD, 41, { mindmg = 12, maxdmg = 36, speed = 2400, accuracy = 4, cost = 9000 },
    'It\'s for dressing a line with, by the look of the wear on the shaft. The blade is hardly used. It wants making up for.')
item('bearded_axe', 'bearded axe', SCIMITAR, 42, { mindmg = 8, maxdmg = 27, speed = 2000, accuracy = 11, cost = 6500 },
    'A hillman\'s axe with a long lower lip, good for shields, doors and firewood. There\'s soot in the pattern.')
item('horn_bow', 'yew and horn bow', LONGBOW, 42, { mindmg = 9, maxdmg = 24, speed = 1850, accuracy = 14, cost = 5000 },
    'Short, for a longbow, and as stiff as a gate. Someone has cut a notch in it for each winter. There are no notches for anything else.')
item('pike_tooth_knife', 'pike-tooth knife', SHORTSWORD, 42, { mindmg = 7, maxdmg = 24, speed = 1700, accuracy = 10, cost = 6000 },
    'One tooth, a foot long and as clear as water, in a handle of string. It\'s easily lost. Put it down on something dark.')
item('lodgers_axe', 'greenstone axe', HAMMER, 42, { mindmg = 11, maxdmg = 26, speed = 2000, accuracy = 16, cost = 6500 },
    'Polished green stone, bound to a branch. It\'s five thousand years old, and somebody has lent it to you. That\'s how it feels.')
item('ringed_sword', 'ringed sword', SCIMITAR, 44, { mindmg = 9, maxdmg = 28, speed = 1950, accuracy = 13, cost = 9000 },
    'Bronze, and it ought to bend, and doesn\'t. There are twelve gold rings in the hilt, one for each man who asked to serve. They chime.')
item('wall_arbalest', 'wall arbalest', LONGBOW, 44, { mindmg = 9, maxdmg = 25, speed = 1850, accuracy = 14, cost = 6500 },
    'It\'s wound with a crank. There\'s a groove in the stock from somebody\'s cheek, and it fits yours.')
item('sappers_mattock', 'sapper\'s mattock', GIANT_CLUB, 44, { mindmg = 14, maxdmg = 43, speed = 3000, accuracy = 6, cost = 6000 },
    'A pick on one side, an adze on the other, and a man\'s whole weight behind it. Earth never quite comes off it.')
item('icicle_dirk', 'icicle dirk', SHORTSWORD, 44, { mindmg = 7, maxdmg = 25, speed = 1700, accuracy = 11, cost = 7000 },
    'An icicle with a leather grip. It hasn\'t melted. It takes the heat out of your hand and doesn\'t get any warmer for it.')
item('vine_stick', 'serjeant\'s vine-stick', MACE, 44, { mindmg = 13, maxdmg = 29, speed = 2300, accuracy = 7, cost = 8000 },
    'A knotted stick with a silver cap. It has been rapped on ten thousand helmets, and they were all the better for it.')
item('guard_sword', 'sword of the Own', SCIMITAR, 46, { mindmg = 9, maxdmg = 29, speed = 1950, accuracy = 13, cost = 9500 },
    'Straight, plain, and polished every night for twenty-two years. It has got thinner. It has got a good deal sharper.')
item('black_lance', 'black horse lance', TRIDENT, 46, { mindmg = 16, maxdmg = 57, speed = 3300, accuracy = -12, cost = 9000 },
    'A lance of black ash with a black pennon. It wants a strong arm. There ought to be a horse as well.')
item('colour_poleaxe', 'colour-serjeant\'s poleaxe', GREATSWORD, 46, { mindmg = 13, maxdmg = 38, speed = 2400, accuracy = 6, cost = 11000 },
    'What you carry in your other hand when the first has the colours in it. The one end is an axe, and the other is an argument.')
item('army_wand', 'staff of orders', STAFF, 46, { mindmg = 5, maxdmg = 18, speed = 1300, cost = 6000, abilities = { Mana = 22 } },
    'A white rod, for pointing at maps. The end is worn from being tapped on one place, on the same map, every morning.')
item('bailiffs_rod', 'bailiff\'s rod', MACE, 46, { mindmg = 13, maxdmg = 30, speed = 2300, accuracy = 7, cost = 8500 },
    'Ice, as thick as your wrist. It\'s for knocking on doors with. Whatever you knock on tends to open.')
item('crownsmans_sword', 'sword of clear ice', SCIMITAR, 48, { mindmg = 10, maxdmg = 30, speed = 1950, accuracy = 14, cost = 12000 },
    'You can see the bones of your hand through the hilt. He made it himself, kneeling, and gave it up when he was asked.')
item('knights_greatsword', 'greatsword of the last quest', GREATSWORD, 48, { mindmg = 13, maxdmg = 40, speed = 2400, accuracy = 7, cost = 14000 },
    'Gilt all down the fuller, with a motto. NEVER ALONE, it says. It isn\'t, now.')

-- ---------------------------------------------------------------- what common ones wear

item('hospice_barrel', 'hospice barrel', COLLAR, 38, { ac = 16, dr = 3, cost = 6000, abilities = { AlterHp = 14 } },
    'A little oak barrel on a collar, empty. It still smells of what was in it, and that does you nearly as much good.')
item('tick_ring', 'carter\'s button ring', RING, 38, { ac = 10, cost = 5000, abilities = { AlterHp = 10 } },
    'A brass button on a loop of wire. It was in something\'s mouth for a long time. It isn\'t any the worse.')
item('lynx_boots', 'lynxfur boots', LEATHER_BOOTS, 38, { ac = 42, dr = 4, cost = 6500, abilities = { Stealth = 4 } },
    'White fur, outside and in. The snow doesn\'t squeak under them. You\'ll look back for your footprints.')
item('harness_belt', 'mule-harness baldric', BALDRIC, 38, { ac = 17, cost = 5000, abilities = { Encumbrance = 5 } },
    'A strap that somebody leaned on for twenty-two years. It takes the weight.')
item('drum_cord', 'drummer\'s cords', COLLAR, 40, { ac = 16, dr = 2, cost = 6000, abilities = { Mana = 12 } },
    'Red and white cord, to go about the neck. When you\'re frightened you can feel the step in it.')
item('archers_bracer', 'archer\'s bracer', BRACERS, 40, { ac = 17, dr = 9, cost = 5500 },
    'A plate of horn on a strap, with a sprig of heather pushed under it for luck.')
item('cavalry_girth', 'cavalry girth', BALDRIC, 40, { ac = 18, cost = 5500, abilities = { AlterHp = 12 } },
    'Broad webbing with a brass buckle. It has been let out a hole for a good summer, and taken in three.')
item('wolf_cloak', 'soot-wolf cloak', CLOAK, 42, { ac = 24, dr = 2, cost = 7500, abilities = { ColdDefence = 12 } },
    'Black, and as heavy as a sleeping dog. It comes off on your neck. The hillmen say that\'s what it\'s for.')
item('wolfskin_leggings', 'soot-wolf breeches', BREECHES, 42, { ac = 48, dr = 5, cost = 9000 },
    'The hair\'s on the outside. You leave black smudges wherever you sit.')
item('wights_torc', 'charred torc', COLLAR, 42, { ac = 17, dr = 3, cost = 7000, abilities = { AlterHp = 16 } },
    'Twisted gold, gone black. It was hot when the roof came in on him. It\'s never altogether cooled.')
item('ash_apron', 'ash-wife\'s mantle', CAPE, 42, { ac = 31, cost = 7000, abilities = { Mana = 14 } },
    'It was an apron. She carried a house about in it. It weighs nothing, and it isn\'t empty.')
item('wardens_shield', 'warden\'s shield', SHIELD, 43, { ac = 96, dr = 16, cost = 9500 },
    'Lime planks and a boss like a cooking-pot. It has a door painted on it, shut.')
item('rime_silk_slippers', 'rime-silk slippers', SLIPPERS, 42, { ac = 42, cost = 6500 },
    'Spun out of frost by something with eight feet, and she\'d only the pattern for two. They fit very well.')
item('drakescale_gauntlets', 'drakescale gauntlets', GAUNTLETS, 44, { ac = 77, dr = 15, cost = 8000, abilities = { ColdDefence = 6 } },
    'Milk-white scales, each no bigger than a thumbnail. They smoke a little on a warm day.')
item('boar_helm', 'boar-crested helm', HELM, 44, { ac = 82, dr = 30, cost = 11000 },
    'Bronze, with a gold boar over each cheek. There\'s a dent in the brow that goes with a dent in somebody.')
item('tarred_coat', 'pontooneer\'s tarred coat', HAUBERK, 44, { ac = 236, dr = 51, cost = 11000 },
    'Tar on canvas, and canvas on mail. It would float, or that was the theory.')
item('wall_cuirass', 'wall cuirass', PLATE, 44, { ac = 318, dr = 110, cost = 20000 },
    'Black iron, and it\'s been to the smith eleven times. It\'s thickest in front. They never expected anything from behind.')
item('sappers_hood', 'sapper\'s mail hood', COIF, 44, { ac = 72, dr = 11, cost = 6500 },
    'Fine mail with a stub of candle stuck to the front. You\'ll be glad of either.')
item('climbers_gloves', 'climber\'s gloves', LEATHER_GLOVES, 44, { ac = 42, dr = 4, cost = 7000 },
    'A dead man\'s gloves that have learned to climb. You\'ve only to put your hands somewhere near the wall.')
item('trench_coat', 'half-and-half coat', JACK, 44, { ac = 175, dr = 18, cost = 11000 },
    'The left side is royal issue. The right side is something else, and better made.')
item('guard_greaves', 'greaves of the Own', GREAVES, 46, { ac = 111, dr = 26, cost = 12000 },
    'You could shave in them, and he had. They\'re cut for a man of six foot, standing up.')
item('riders_boots', 'black rider\'s boots', SABATONS, 46, { ac = 82, dr = 20, cost = 9000 },
    'High black boots, iron-shod, spurs and all. There\'s goat on them. They know a road, and pull a little to the south.')
item('charger_barding', 'charger\'s breast-strap', BALDRIC, 46, { ac = 19, cost = 8500, abilities = { AlterHp = 18 } },
    'Black leather with a steel horse on it, rearing. It\'s warm on the one side, as if from something breathing.')
item('clerks_sleeves', 'clerk\'s oversleeves', BRACERS, 46, { ac = 16, dr = 8, cost = 8000, abilities = { Mana = 16 } },
    'Black cotton with elastic at the elbow, to save the cuffs. The ink on them is still trying to spell something.')
item('coat_of_nobody', 'coat of nobody', TUNIC, 46, { ac = 152, cost = 12000, abilities = { ColdDefence = 8 } },
    'A good plain coat. When you do it up it settles about you with a sort of sigh.')
item('white_gloves', 'bailiff\'s white gloves', SILK_GLOVES, 46, { ac = 42, cost = 8500, abilities = { Mana = 10 } },
    'White kid, and never a mark on them. They always feel as if somebody had just let go of your hand.')
item('stag_circlet', 'circlet of ice tines', SKULLCAP, 46, { ac = 32, dr = 5, cost = 9500, abilities = { Mana = 16 } },
    'Six little points of ice on a silver band. They chime when you turn your head, and you find that you turn it less.')
item('brides_veil', 'snow bride\'s veil', CAPE, 46, { ac = 32, cost = 9500, abilities = { ManaRate = 4 } },
    'It\'s snowing in it, very lightly, all the time. It doesn\'t settle.')
item('brides_slippers', 'snow bride\'s slippers', SLIPPERS, 46, { ac = 43, cost = 9000 },
    'White satin, worn through on the ball of the foot, from standing about.')
item('guests_ring', 'dinner guest\'s ring', RING, 48, { ac = 11, cost = 9500, abilities = { AlterHp = 18 } },
    'A gold ring with a crest on it, turned round to the palm. It was on an empty cuff.')
item('knights_helm', 'gilded helm', HELM, 48, { ac = 83, dr = 31, cost = 14000 },
    'It has a visor like a bird\'s face, and there\'s a bit of ribbon tied inside, where he could see it.')
item('ice_mail', 'mail of ice', HAUBERK, 48, { ac = 242, dr = 53, cost = 15000, abilities = { ColdDefence = 8 } },
    'Ring in ring in ring, and all of it clear. Nobody riveted it. It grew.')
item('heralds_robe', 'rime herald\'s tabard', TUNIC, 48, { ac = 155, cost = 14000, abilities = { Mana = 14 } },
    'Every arms there ever was is on it, very small, in white on white.')
item('heralds_hose', 'rime herald\'s hose', TROUSERS, 48, { ac = 52, cost = 11000 },
    'One leg\'s white, and so is the other. They\'d tell you that there\'s a difference.')
item('ladys_ring', 'cold lady\'s ring', RING, 48, { ac = 11, cost = 10000, abilities = { Mana = 16 } },
    'A queen\'s ring. If you kiss it your lip will stick.')
item('ladys_tunic', 'cold lady\'s bodice', TUNIC, 48, { ac = 156, cost = 14000 },
    'White brocade, stiff with pearls. They aren\'t pearls.')
item('champions_belt', 'champion\'s belt', BALDRIC, 48, { ac = 20, cost = 12000, abilities = { AlterHp = 24 } },
    'It went round a giant. It\'ll go round you three times, and it\'s glad to be round somebody.')
item('riders_cloak', 'cloak of driven snow', CLOAK, 45, { ac = 25, dr = 2, cost = 10000, abilities = { ColdDefence = 18 } },
    'It never hangs still. Indoors, with the windows shut, it leans to the south.')

-- ---------------------------------------------------------------- the bosses' own

item('drays_shovel', 'Dray\'s shovel', GIANT_CLUB, 40, { mindmg = 15, maxdmg = 43, speed = 2950, accuracy = 7, cost = 8000 },
    'A long-handled shovel, with the blade worn down to half its length on snow.')
item('drays_oilskin', 'Dray\'s oilskin', JACK, 40, { ac = 180, dr = 19, cost = 12000 },
    'It cracks when you move. In the pocket there\'s an order for forty wagons, and a bun.')
item('tally_gloves', 'wagon-master\'s mitts', SILK_GLOVES, 40, { ac = 44, cost = 9000, abilities = { Mana = 12 } },
    'Grey wool, fingerless, for counting in. They know how many there ought to be.')
item('paymasters_ring', 'paymaster\'s signet', RING, 42, { ac = 12, cost = 11000, abilities = { AlterHp = 16, Mana = 10 } },
    'It says PAID, backwards.')
item('paymasters_mace', 'the pay-chest\'s persuader', MACE, 42, { mindmg = 13, maxdmg = 30, speed = 2250, accuracy = 8, cost = 10000 },
    'Every pay office has something like it under the desk.')
item('strongbox_plate', 'strongbox cuirass', PLATE, 42, { ac = 330, dr = 116, cost = 24000 },
    'It was made out of the lid of one. There\'s a keyhole over the heart.')
item('halfburned_axe', 'Halfburned\'s axe', GREATSWORD, 44, { mindmg = 13, maxdmg = 40, speed = 2400, accuracy = 7, cost = 13000 },
    'The one half of the haft is new, and the other\'s charcoal. It never breaks there. He\'d stopped expecting it to.')
item('halfburned_coat', 'Halfburned\'s byrnie', HAUBERK, 44, { ac = 250, dr = 55, cost = 15000 },
    'Hill mail, with the links run together down the left side in one smooth sheet.')
item('halfburned_mask', 'Halfburned\'s hood', HOOD, 44, { ac = 44, dr = 6, cost = 10000, abilities = { HotDefence = 10 } },
    'Black leather, cut to cover one side of a face.')
item('wyrmscale_plate', 'wyrmscale plate', PLATE, 46, { ac = 338, dr = 120, cost = 28000, abilities = { ColdDefence = 15 } },
    'Five scales make a suit. They\'re clear at the edges, and blue in the middle, and there\'s something moving in them, very slowly.')
item('wyrm_tooth_spear', 'wyrm-tooth spear', HEAVY_SPEAR, 46, { mindmg = 13, maxdmg = 47, speed = 3500, accuracy = 6, cost = 14000 },
    'It\'s a milk tooth. She\'d kept it.')
item('eye_of_the_wyrm', 'wyrm\'s-eye pendant', COLLAR, 46, { ac = 18, dr = 3, cost = 13000, abilities = { AlterHp = 16, Mana = 16 } },
    'A drop of ice on a chain, with a lamp in it, upside down, that isn\'t in the room.')
item('wyrmskin_robe', 'wyrmskin robe', TUNIC, 46, { ac = 162, cost = 15000, abilities = { ColdDefence = 15, Mana = 12 } },
    'She sheds once in an age, and leaves it lying about. It\'s as thin as an onion\'s, and nothing goes through it.')
item('engineers_maul', 'captain-engineer\'s maul', SPIKED_CLUB, 46, { mindmg = 18, maxdmg = 49, speed = 3150, accuracy = 10, cost = 13000 },
    'SOUND, it says on one face, and on the other, NOT SOUND. You hit it and see.')
item('powder_gauntlets', 'powder-monkey gauntlets', GAUNTLETS, 46, { ac = 80, dr = 17, cost = 11000, abilities = { HotDefence = 10 } },
    'Singed to the elbow, and all ten fingers in them. He\'d been lucky.')
item('engineers_spectacles', 'captain-engineer\'s spectacles', SKULLCAP, 46, { ac = 33, dr = 5, cost = 12000, abilities = { Mana = 18, Spellcasting = 2 } },
    'Two thick lenses on a band. Everything you look at has faint lines on it, showing where it\'ll break.')
item('adjutants_knife', 'adjutant\'s paper-knife', SHORTSWORD, 48, { mindmg = 8, maxdmg = 27, speed = 1650, accuracy = 13, cost = 14000 },
    'It opened nineteen letters. He read every one of them. Then he sealed them up again, and sent them on.')
item('adjutants_coat', 'adjutant\'s undress coat', JACK, 48, { ac = 185, dr = 19, cost = 17000 },
    'Grey, and you wouldn\'t notice it in a room. He counted on that.')
item('adjutants_robe', 'staff mantle', CAPE, 48, { ac = 34, cost = 14000, abilities = { Mana = 18, ManaRate = 4 } },
    'It has loops for eleven pens.')
item('adjutants_plate', 'staff greaves', GREAVES, 48, { ac = 118, dr = 28, cost = 16000 },
    'Blued steel, and very quiet. One liked to know who was about, before they knew that one was.')
item('chamberlains_staff', 'chamberlain\'s staff', STAFF, 49, { mindmg = 6, maxdmg = 20, speed = 1300, cost = 15000, abilities = { Mana = 30, Spellcasting = 3 } },
    'Black, with a silver foot. Knock it on the floor, and people stop talking.')
item('chamberlains_livery', 'chamberlain\'s livery', TUNIC, 49, { ac = 165, cost = 18000, abilities = { Mana = 14 } },
    'Black with silver lace. It stands up straighter than you do.')
item('chamberlains_chain', 'chain of the household', COLLAR, 49, { ac = 19, dr = 4, cost = 16000, abilities = { AlterHp = 26 } },
    'Silver links, and on each one a little key. You don\'t know what any of them open.')

-- ---------------------------------------------------------------- the Hollow King's

item('hollow_blade', 'Relief of the North', GREATSWORD, 50, { mindmg = 14, maxdmg = 43, speed = 2350, accuracy = 10, cost = 30000 },
    'It was a watchman\'s sword, and he\'d put it down somewhere in the first winter. It\'s been kept very clean by nobody at all.')
item('hollow_hammer', 'the Knock at the Door', HAMMER, 50, { mindmg = 13, maxdmg = 30, speed = 2000, accuracy = 18, cost = 28000 },
    'A black iron hammer, for doors. After you\'ve struck with it there\'s a silence, as if somebody were getting up to come.')
item('hollow_plate', 'watch-plate of the high pass', PLATE, 50, { ac = 350, dr = 124, cost = 40000, abilities = { ColdDefence = 20, AlterHp = 20 } },
    'Old hill work, riveted by hand. Four hundred winters have gone into it and it\'s stopped letting them through.')
item('hollow_robe', 'coat of the first watch', TUNIC, 50, { ac = 170, cost = 30000, abilities = { ColdDefence = 20, Mana = 25 } },
    'A watchman\'s long coat with a hood. The frost on it won\'t brush off. It\'s warm, inside. It always was. That\'s what is so sad about it.')
item('hollow_jack', 'watchman\'s jerkin', JACK, 50, { ac = 192, dr = 20, cost = 30000, abilities = { ColdDefence = 20, Stealth = 6 } },
    'Goatskin, sewn by somebody\'s mother. She\'d allowed for him to grow.')
item('hollow_staff', 'staff of the unrelieved', STAFF, 50, { mindmg = 7, maxdmg = 21, speed = 1300, cost = 30000, abilities = { Mana = 40, Spellcasting = 4 } },
    'A shepherd\'s staff with four hundred notches in it, one to a winter. The last few are only scratches.')

-- ---------------------------------------------------------------- what's given: the Marshal's sword, and Bess Oram's cold work

sm.define.item{ id = 'marshals_sword', like = GREATSWORD, name = 'the Marshal\'s sword', currency = 'Gold', cost = 0, limit = 0, tags = { 'marshals_sword' },
    mindmg = 13, maxdmg = 39, speed = 2350, accuracy = 8, abilities = { { name = 'MinLevel', value = 45 } },
    desc = wrap('A long plain sword with plum wood on the grip. It was given to him in a throne room, by a friend, and it\'s been on a hook by the door since the day that he made terms.') }

-- `fell` is the dwarves' steel, from the High Fells
for _, w in ipairs{
    { 'sword', 'sword', SCIMITAR, { mindmg = 10, maxdmg = 30, speed = 1950, accuracy = 14 }, { mindmg = 11, maxdmg = 31, speed = 1900, accuracy = 16 } },
    { 'hammer', 'hammer', HAMMER, { mindmg = 12, maxdmg = 28, speed = 2000, accuracy = 16 }, { mindmg = 13, maxdmg = 29, speed = 1950, accuracy = 18 } },
    { 'knife', 'knife', SHORTSWORD, { mindmg = 8, maxdmg = 26, speed = 1700, accuracy = 12 }, { mindmg = 9, maxdmg = 27, speed = 1650, accuracy = 14 } },
    { 'staff', 'staff', STAFF, { mindmg = 6, maxdmg = 18, speed = 1300, abilities = { Mana = 26 } }, { mindmg = 6, maxdmg = 19, speed = 1300, abilities = { Mana = 32, Spellcasting = 2 } } },
} do
    w[4].cost, w[5].cost = 8000, 12000
    item('cold_' .. w[1], 'cold-worked ' .. w[2], w[3], 46, w[4],
        'It was beaten out of six men\'s broken swords, without a fire. If you look along it you can see where each of them ends.')
    item('fell_' .. w[1], 'fell-steel ' .. w[2], w[3], 46, w[5],
        'Dwarves\' steel, worked cold by a dead woman. It has a grain in it like still water. It\'s the best thing that she ever did, and she knew it.')
end
