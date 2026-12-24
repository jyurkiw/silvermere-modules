-- What the mere gives that's worn or wielded (design/items.md), for 20 to 28: measured against the best a stock shop sells at the level, a
-- common drop under it and a boss's a little over. Class limits, strength and anything not given come from the stock item each is `like`.
--
-- Returns the items' numbers by name in capitals: gear.EEL_BELT.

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

-- id, like, name, level, cost in gold, description, fields, abilities
local function item(id, like, name, level, cost, desc, fields, abilities)
    local list = { { name = 'MinLevel', value = level } }
    for k, v in pairs(abilities or {}) do list[#list + 1] = { name = k, value = v } end
    table.sort(list, function(a, b) return a.name < b.name end)
    local spec = { id = id, like = like, name = name, cost = cost, currency = 'Gold', limit = 0, desc = M.lines(desc), abilities = list }
    for k, v in pairs(fields) do spec[k] = v end
    sm.define.item(spec)
    M[id:upper()] = sm.id.item(id)
end

-- the stock things: weapons, then plate, mail, leather, cloth and the small pieces
local HAMMER, MACE, MAUL, STAFF, DAGGER = 1069, 875, 1208, 871, 68
local SCIMITAR, SHORTSWORD, GREATSWORD, SPEAR, LONGBOW, AXE = 272, 1904, 1070, 1293, 1229, 71
local PLATE, GREAVES, HELM, GAUNTLETS, SABATONS = 1707, 1867, 1866, 1865, 1864
local HAUBERK, CHAUSSES, COIF, MITTENS, MAIL_BOOTS = 419, 1857, 1859, 1858, 1998
local JACK, BREECHES, HOOD, GLOVES, BOOTS = 854, 1195, 1875, 1852, 1853
local ROBES, TROUSERS, SLIPPERS, SILK_GLOVES = 853, 1847, 1845, 1846
local SHIELD, BRACERS, COLLAR, BELT, CLOAK, RING, EARRINGS = 857, 1868, 1205, 1883, 421, 433, 1984

-- ---------------------------------------------------------------- the landing's and the Stilts' shops, 20 to 23

item('hedging_axe', AXE, 'ditcher\'s axe', 20, 2400, [[A short axe for cutting roots under water, where you can't see what you're hitting. The
    haft is wound with eel skin.]], { mindmg = 7, maxdmg = 21, speed = 1600, accuracy = 5 }, { Quality = 2 })
item('eel_glaive', GREATSWORD, 'eel glaive', 21, 4200, [[Five flat tines on nine feet of ash. It was made to go into mud and not come out empty.]],
    { mindmg = 9, maxdmg = 31, speed = 2350, accuracy = 3 }, { Quality = 2 })
item('gutting_knife', DAGGER, 'gutting knife', 21, 2600, [[Thin, bright and curved the wrong way. It's opened more eels than there are stars.]],
    { mindmg = 5, maxdmg = 16, speed = 1100, accuracy = 6 }, { Quality = 2, BackstabAv = 14 })
item('stilt_mallet', HAMMER, 'pile mallet', 21, 3000, [[For driving posts, standing up in a boat. You learn to hit once.]],
    { mindmg = 9, maxdmg = 22, speed = 1950, accuracy = 8 }, { Quality = 2 })
item('withy_staff', STAFF, 'withy staff', 20, 2200, [[Willow. It was cut to be a fence, and has put out a leaf since.]],
    { mindmg = 4, maxdmg = 15, speed = 1300, accuracy = 3 }, { Mana = 12, Spellcasting = 2 })
item('eelskin_jack', JACK, 'eelskin jack', 21, 3200, [[Forty eels went into this. It's black, and close, and nothing gets a grip on it.]],
    { ac = 164, dr = 17 })
item('eelskin_boots', BOOTS, 'eelskin boots', 21, 1300, [[Sewn with the seam inside, and greased. They've been under water more than you have.]],
    { ac = 38, dr = 4 })
item('oiled_robe', ROBES, 'oiled robe', 20, 1500, [[Linen and linseed. Rain runs off it, and so do most people.]], { ac = 97 }, { Mana = 6 })
item('oiled_hood', HOOD, 'oiled hood', 20, 900, [[It has a long back to it, to send the wet somewhere else.]], { ac = 38, dr = 3 }, { Mana = 5 })
item('washed_hauberk', HAUBERK, 'washed-up hauberk', 21, 5200, [[Somebody's mail, off the bottom of something. It's been scoured white with sand.]],
    { ac = 220, dr = 48 })
item('punt_board', SHIELD, 'punt board', 21, 2100, [[The middle plank of a punt, with a strap. There's an S burned in it, and part of an A.]], { ac = 72, dr = 13 })

-- ---------------------------------------------------------------- the landing and the reeds, 20 to 23

item('eel_belt', BELT, 'live eel belt', 20, 1200, [[It isn't alive. It only takes a while to settle.]], { ac = 12 }, { AlterHp = 6 })
item('bullock_hide', CLOAK, 'bog-hide cape', 20, 1100, [[Red-brown and shaggy, and still so full of peat that it stands up by itself.]],
    { ac = 22, dr = 2, weight = 90 })
item('mudlark_gloves', GLOVES, 'mudlark\'s gloves', 20, 800, [[Fingerless. The mud's gone into the grain of them and can't be told from the leather.]],
    { ac = 36, dr = 4 }, { Thievery = 3 })
item('found_ring', RING, 'ring out of the mud', 20, 1300, [[Thin gold. TO MY OWN, it says inside, and it doesn't say whose.]],
    { ac = 9 }, { Mana = 6 })
item('wick_charm', EARRINGS, 'burnt wick', 21, 1500, [[An inch of black wick on a wire. In the dark, the end of it's red.]],
    { ac = 2 }, { Mana = 10, Magical = 1 })
item('glow_robe', ROBES, 'marsh-lit robe', 22, 2300, [[Grey stuff, thin as smoke. There's a light in the weave that goes from one end of it to the other,
    looking for a way out.]], { ac = 99 }, { Mana = 10, UserLight = 50 })
item('eft_spear', SPEAR, 'eft spear', 22, 2300, [[Bog oak, black as coal, with a row of pike's teeth let in down each side.]],
    { mindmg = 9, maxdmg = 32, speed = 3100, accuracy = 3 }, { Quality = 2 })
item('eft_net', COLLAR, 'eft-net collar', 22, 1500, [[Knotted cord with six stones in it. Efts do everything in sixes.]], { ac = 13, dr = 2 })
item('eft_mitts', MITTENS, 'crest-scale mitts', 22, 1700, [[Rows of little shed crests, orange and black, sewn on like slates.]], { ac = 50, dr = 8 })
item('caller_drum', BRACERS, 'caller\'s beads', 23, 2400, [[Snail shells on a gut string. There's a sound in them like something large, a long way down,
    turning over.]], { ac = 13, dr = 6 }, { Mana = 10, ManaRate = 3 })
item('bump_feather', HOOD, 'butterbump hood', 22, 1500, [[Brown and yellow feathers, all streaked downward. Stand still in reeds and nobody'd know.]],
    { ac = 39, dr = 3 }, { Stealth = 4 })
item('lamplighter_pole', STAFF, 'lamplighter\'s pole', 23, 5200, [[Eight feet, with a hook and a wick at the end. The brass is worn to the shape of a hand. Whatever it
    lights isn't always there in the morning.]], { mindmg = 5, maxdmg = 17, speed = 1300, accuracy = 5 },
    { Quality = 3, Magical = 2, Mana = 20, ManaRate = 5, Spellcasting = 4 })
item('lamplighter_coat', CLOAK, 'lamplighter\'s coat', 23, 4200, [[Long and black, with brass buttons, each with a tiny lantern on it. All the lanterns are lit.]],
    { ac = 25, dr = 2 }, { Magical = 1, ColdDefence = 10, AlterHp = 8 })

-- ---------------------------------------------------------------- the Stilts, 21 to 24

item('wels_whisker', SHORTSWORD, 'wels whisker', 22, 2500, [[Four feet, and it tapers to nothing. Stiffened with pitch at the thick end, for a handle.]],
    { mindmg = 6, maxdmg = 21, speed = 1650, accuracy = 6 }, { Quality = 2 })
item('wels_hide', JACK, 'welsskin coat', 23, 2600, [[Slate-coloured, a thumb thick, and no scales on it at all.]], { ac = 167, dr = 18 })
item('elver_ring', RING, 'glass-eel ring', 22, 2000, [[It goes round your finger as if it had been poured. You can see the bone through it.]],
    { ac = 10 }, { Mana = 8 })
item('pike_helm', HELM, 'pike-jaw helm', 23, 5600, [[The top jaw of something, lined with felt, teeth down over the brow. You look out of where it looked out.]],
    { ac = 86, dr = 15 }, { AlterHp = 6 })
item('dowager_scales', PLATE, 'Dowager\'s scales', 23, 9500, [[Each is the size of a saucer, and gold at the edge. She wore them for a hundred years and they're not
    scratched.]], { ac = 282, dr = 122 }, { Magical = 1 })
item('dowager_pearl', COLLAR, 'swallowed pearl', 23, 5000, [[A pearl necklace, once somebody's good one. Most of the string's still on it.]],
    { ac = 13 }, { Mana = 15, Magical = 1, Spellcasting = 3 })

-- ---------------------------------------------------------------- the Holms, 23 to 25

item('trader_cutlass', SCIMITAR, 'wet trader\'s cutlass', 23, 2600, [[Short, wide and blacked with lamp soot, so it won't shine.]],
    { mindmg = 7, maxdmg = 23, speed = 1950, accuracy = 7 }, { Quality = 2 })
item('trader_seaboots', BOOTS, 'felt-bound boots', 23, 1500, [[Sailcloth and felt over leather. You could walk about on somebody's roof in these, and somebody has.]],
    { ac = 39, dr = 4 }, { Stealth = 4 })
item('holm_crossbow', LONGBOW, 'holm longbow', 24, 2800, [[Yew, tarred against the wet. There's a line of notches in it, for boats.]],
    { mindmg = 7, maxdmg = 21, speed = 1850, accuracy = 11 }, { Quality = 2 })
item('crab_plate', PLATE, 'crab-back plate', 24, 5200, [[One shell, front and back, green-black, with hinges where the crab would have wanted them.]],
    { ac = 268, dr = 116 })
item('crab_gauntlets', GAUNTLETS, 'crab-claw gauntlets', 24, 2600, [[You can't button anything in them. You can crack a walnut.]], { ac = 65, dr = 13 })
item('oilskin_breeches', BREECHES, 'oilskin breeches', 24, 2500, [[Yellow, once. There's room in the seat for eleven pounds of tea.]], { ac = 43, dr = 5 })
item('boatswains_call', COLLAR, 'boatswain\'s whistle', 24, 2600, [[Silver, on a plaited cord. There's one note that only dogs and smugglers hear.]],
    { ac = 14, dr = 2 }, { Damage = 1 })
item('molls_knife', SHORTSWORD, 'Moll Dravitt\'s other knife', 25, 6800, [[Everybody was watching the first one.]],
    { mindmg = 7, maxdmg = 24, speed = 1650, accuracy = 10 }, { Quality = 3, BackstabAv = 14, Magical = 1 })
item('molls_coat', JACK, 'admiral\'s coat', 25, 7800, [[A blue coat with gold on the cuffs, off an admiral. It's been taken in at the waist, and there's mail under
    the lining.]], { ac = 186, dr = 20 }, { AlterHp = 8 })
item('molls_hat', HOOD, 'three-cornered hat', 25, 5200, [[Black felt, and a gull's feather. It never blows off.]], { ac = 45, dr = 4 },
    { Dodge = 2, Stealth = 3, Mana = 8 })

-- ---------------------------------------------------------------- the High Shop, on the roofs, 24 to 26

item('steeple_blade', SCIMITAR, 'weathercock sword', 25, 6600, [[Beaten out of the moot hall's weathercock. It always comes round to face the wind.]],
    { mindmg = 8, maxdmg = 25, speed = 1950, accuracy = 9 }, { Quality = 3 })
item('ridge_mace', MACE, 'finial mace', 25, 6200, [[A stone acorn off a gable end, on an iron pin.]], { mindmg = 11, maxdmg = 26, speed = 2200, accuracy = 7 }, { Quality = 3 })
item('two_hand_oar', GREATSWORD, 'bladed oar', 25, 7000, [[A ferry sweep with the blade ground to an edge and shod in lead. It's got a good long reach to it.]],
    { mindmg = 10, maxdmg = 35, speed = 2400, accuracy = 4 }, { Quality = 3 })
item('gutter_mail', HAUBERK, 'leadwork hauberk', 25, 7600, [[Mail, dipped in roof lead. It's as heavy as it looks and stops more than it ought to.]], { ac = 230, dr = 52 })
item('gutter_coif', COIF, 'leadwork coif', 25, 2900, [[It comes down to the shoulders. The rain sounds different in it.]], { ac = 69, dr = 10 })
item('attic_gown', ROBES, 'attic gown', 25, 2600, [[Out of a trunk. Somebody was married in it, and somebody dyed it black after.]], { ac = 103 }, { Mana = 8 })
item('attic_hose', TROUSERS, 'attic hose', 25, 1200, [[Good grey wool. Moths have been at one knee, and drowned.]], { ac = 26 })
item('attic_gloves', SILK_GLOVES, 'attic gloves', 25, 900, [[Lilac silk, for church.]], { ac = 26 }, { Mana = 4 })

-- ---------------------------------------------------------------- the roofs, 23 to 26

item('slaters_hammer', HAMMER, 'slater\'s hammer', 24, 2700, [[A pick at one end and a blade at the other. He never dropped it, all the way down.]],
    { mindmg = 9, maxdmg = 23, speed = 1950, accuracy = 9 }, { Quality = 2 })
item('gull_cloak', CLOAK, 'gull-wing cloak', 24, 2200, [[White and black, and it smells of herring. On a ridge in a wind you weigh about half.]],
    { ac = 23, dr = 1 }, { Dodge = 2 })
item('thief_line', BELT, 'slate thief\'s line', 24, 2000, [[Sixty feet of thin cord and a hook, wound about the waist.]], { ac = 14, dr = 1 }, { Thievery = 4, AlterHp = 4 })
item('lead_boots', SABATONS, 'lead-soled boots', 24, 2300, [[Two pounds of lead a foot. He walked about on the bottom in these, before he had to.]], { ac = 70, dr = 17 })

item('blackback_bill', AXE, 'the Black-Back\'s bill', 25, 7000, [[Yellow, two feet long, with a red spot near the end. It goes through a church roof, and has.]],
    { mindmg = 9, maxdmg = 24, speed = 1600, accuracy = 9 }, { Quality = 3 })
item('blackback_hood', HOOD, 'the Black-Back\'s down', 25, 5400, [[A hood of white down, so thick that you can only hear what you want to.]], { ac = 44, dr = 4 },
    { Mana = 16, Magical = 1, ColdDefence = 10 })
item('blackback_egg', COLLAR, 'half an eggshell', 25, 5600, [[Brown, with black spots, and hard as a plate. It hangs round your neck like a gorget. The other half's walking about somewhere.]],
    { ac = 17, dr = 3 }, { AlterHp = 8 })

-- ---------------------------------------------------------------- the streets, 24 to 27

item('sunday_shawl', CLOAK, 'Sunday shawl', 25, 2300, [[Black lace, never quite dry. It was put on in a hurry over a nightgown.]], { ac = 23 }, { Mana = 10 })
item('night_slippers', SLIPPERS, 'wet slippers', 25, 1100, [[Carpet slippers. They leave prints that go on for a while after you've stopped.]], { ac = 25 }, { ManaRate = 3 })
item('conger_greaves', GREAVES, 'conger-ring greaves', 25, 5000, [[Backbone, ring on ring, wired at the knee.]], { ac = 101, dr = 22 })
item('watch_lantern_shield', SHIELD, 'watchman\'s shutter', 25, 3300, [[A door shutter he took up when his shield went. THE WATCH, he's chalked on it.]], { ac = 81, dr = 14 })
item('watch_bill', GREATSWORD, 'watchman\'s bill', 26, 3400, [[He walked round Sallow with this for thirty years, and never used it on anybody.]],
    { mindmg = 10, maxdmg = 33, speed = 2350, accuracy = 4 }, { Quality = 2 })
item('aldermans_chain', COLLAR, 'alderman\'s chain', 26, 3800, [[Gilt links, and a badge: a ferry, on three waves. There are only the two waves you can see.]],
    { ac = 15, dr = 2 }, { AlterHp = 8 })
item('aldermans_ring', RING, 'alderman\'s seal ring', 26, 3400, [[He'd been paid. It's set with a stone he couldn't have bought.]], { ac = 11 }, { Mana = 8, ManaRate = 3 })
item('bellmans_bell', MACE, 'the Bellman\'s bell', 26, 8200, [[A handbell of black bronze, as big as a bucket. It doesn't ring for you. It only knocks people down.]],
    { mindmg = 12, maxdmg = 28, speed = 2150, accuracy = 9 }, { Quality = 3, Magical = 2 })
item('bellmans_coat', HAUBERK, 'the Bellman\'s coat', 26, 9000, [[A caped coat to the ankles, sewn inside with a ring for every hour he's cried.]], { ac = 248, dr = 56 }, { AlterHp = 8 })
item('bellmans_lantern', EARRINGS, 'last lantern', 26, 5600, [[A lantern no bigger than a thimble. It shows you what's round the corner, and it's always the same thing.]],
    { ac = 4 }, { Mana = 15, Magical = 1, Dodge = 2, Perception = 6 })

-- ---------------------------------------------------------------- Saint Orrin's, 25 to 27

item('tallow_habit', ROBES, 'tallow habit', 25, 1900, [[A monk's habit so soaked with candle that it cracks at the elbows.]], { ac = 101 }, { ManaRate = 6 })
item('tallow_mitts', SILK_GLOVES, 'waxed gloves', 25, 1100, [[White wax, finger by finger. They fit very well, because it was done on somebody.]], { ac = 26 }, { Spellcasting = 2 })
item('choir_collar', COLLAR, 'chorister\'s ruff', 26, 2900, [[Starched linen, and it hums, a little flat.]], { ac = 12 }, { Mana = 14, Magical = 1 })
item('saints_hand', GAUNTLETS, 'saint\'s hands', 26, 4000, [[Stone gauntlets with the fingers just parted, to bless you.]], { ac = 70, dr = 15 })
item('saints_foot', SABATONS, 'saint\'s feet', 26, 3600, [[Pilgrims have kissed the toes quite smooth.]], { ac = 73, dr = 18 })
item('cellarers_keys', BELT, 'cellarer\'s girdle', 26, 3400, [[Thirty keys on a rope. All of them are to things that were kept shut.]], { ac = 16, dr = 2 }, { Damage = 1 })
item('abbots_crook', STAFF, 'the Abbot\'s crook', 27, 8800, [[Silver, with a lamp where the curl of it should close. It's very good at showing people where the door is.]],
    { mindmg = 5, maxdmg = 18, speed = 1300, accuracy = 6 }, { Quality = 4, Magical = 2, Mana = 28, ManaRate = 6, Spellcasting = 5 })
item('abbots_cope', ROBES, 'the Abbot\'s cope', 27, 8200, [[Cloth of gold, with four hundred little people in the hem, holding up their hands. It's older than that. It's
    only chance.]], { ac = 111 }, { Mana = 22, ManaRate = 6, Magical = 2 })
item('abbots_morningstar', HAMMER, 'censer', 27, 7800, [[Three pounds of silver, on a chain, full of hot coals. He swung it at the poor.]],
    { mindmg = 11, maxdmg = 27, speed = 1980, accuracy = 14 }, { Quality = 3, Magical = 2 })

-- ---------------------------------------------------------------- the works, 26 to 28

item('cog_shield', SHIELD, 'cogwheel shield', 27, 4200, [[An apple-wood gear with a strap across the hub. Things catch in the teeth.]], { ac = 88, dr = 15 })
item('wheel_chain', CHAUSSES, 'lifting-chain leggings', 27, 4300, [[Gate chain, let out a bit at the seat.]], { ac = 84, dr = 10 })
item('hag_weed', CLOAK, 'cloak of long weed', 27, 3900, [[Green, and growing. It lies all one way, as if there were a current.]], { ac = 24 }, { Mana = 14, ManaRate = 4 })
item('blind_claw', SHORTSWORD, 'white claw', 27, 4000, [[As white as a candle, and sharp on the inside.]], { mindmg = 6, maxdmg = 23, speed = 1680, accuracy = 9 }, { Quality = 2, BackstabAv = 10 })
item('wardens_maul', MAUL, 'gate warden\'s maul', 27, 4600, [[For persuading an oak gate in winter.]], { mindmg = 12, maxdmg = 40, speed = 3000 }, { Quality = 2 })
item('undershot_shell', PLATE, 'plate of the Undershot', 28, 14000, [[Blue-black shell with a year in every ridge of it. There are more than you'd care to count.]],
    { ac = 306, dr = 128 }, { AlterHp = 10 })
item('undershot_claw', GREATSWORD, 'the Undershot\'s claw', 28, 9800, [[Half of a pair, and as long as you are. It still wants to shut.]],
    { mindmg = 11, maxdmg = 38, speed = 2380, accuracy = 6 }, { Quality = 3 })
item('undershot_eye', RING, 'eye on a stalk', 28, 6400, [[It fits round a finger, and it looks where you're looking, a moment before.]], { ac = 13 }, { Mana = 14, Dodge = 2, Magical = 1 })
item('wats_boots', BOOTS, 'Wat Sallow\'s boots', 28, 8000, [[Ferryman's boots, soaked through. They've never got any further than you see.]], { ac = 49, dr = 7 }, { AlterHp = 10, Stealth = 3 })
item('wats_gauntlets', GAUNTLETS, 'wheel-worn gloves', 28, 8400, [[Horsehide, with the palms gone through and patched, and gone through. Twenty-two years on one wheel.]],
    { ac = 80, dr = 17 }, { Damage = 1 })
item('mayors_chain', COLLAR, 'mayor\'s chain', 28, 8800, [[He'd put it on to sink the ferry. He thought that it ought to be done properly.]], { ac = 18, dr = 2 },
    { AlterHp = 8, Mana = 12, Magical = 1 })

-- ---------------------------------------------------------------- what's given for a quest (story/)

item('leech_ring', RING, 'leech-bitten ring', 20, 1600, [[Three little marks on a silver band. Hester says it's better out than in.]], { ac = 9 }, { AlterHp = 10 })
item('ferry_token', EARRINGS, 'ferry token', 20, 1500, [[ADMIT ONE, and on the back, NO PIGS.]], { ac = 3 }, { Dodge = 2, AlterHp = 4 })
item('six_spot_charm', BRACERS, 'six-spot bangle', 22, 2600, [[Bog oak, with six orange dots. An eft that sees it will still try to spear you, but he'll be sorry.]],
    { ac = 15, dr = 8 }, { Mana = 6 })
item('oilcloth_hat', HOOD, 'paper-boat hat', 22, 1500, [[Folded out of oilcloth, very exactly. Minnow says that it will float if you don't need it any more.]],
    { ac = 41, dr = 3 }, { Mana = 8 })
item('ensigns_gorget', COLLAR, 'ensign\'s gorget', 24, 4000, [[Brass, with the lion on it. He's polished it every morning in that cellar, with spit.]], { ac = 16, dr = 3 })
item('agnes_lamp', BELT, 'Agnes\'s lamp', 24, 3600, [[A true light, on a belt hook. It doesn't move about.]], { ac = 13 }, { UserLight = 125, Mana = 8, AlterHp = 6 })
item('pips_boathook', SPEAR, 'Pip\'s boathook', 25, 5600, [[He's walked every roof in Sallow with this. He's cut a notch in it for each time he fell in, and there's
    one.]], { mindmg = 10, maxdmg = 37, speed = 3200, accuracy = 6 }, { Quality = 3, Dodge = 2 })
item('school_slate', SHIELD, 'school slate', 25, 5000, [[A big one, off the wall. GOOD, it says, in chalk that won't rub out.]], { ac = 86, dr = 15 }, { MagicResist = 3 })
item('oswins_cloak', CLOAK, 'doorkeeper\'s cloak', 26, 5200, [[Brown wool with a hood. He's sat inside the wrong side of a door in it for twenty-two years.]], { ac = 26, dr = 2 },
    { ManaRate = 5, AlterHp = 10 })
item('coggs_belt', BELT, 'Adam Cogg\'s belt', 27, 5600, [[Everything on it has a use. You know what about half of them are.]], { ac = 18, dr = 2 }, { Damage = 1, AlterHp = 6 })

-- Nan's, for whoever tells her: one of the three (story/works.lua)
item('ferrymans_pole', MAUL, 'the ferryman\'s pole', 27, 12000, [[Eighteen feet of ash, once. It broke when he sank her, and this is the half that he kept. It
    knows where the bottom is.]], { mindmg = 13, maxdmg = 44, speed = 2900, accuracy = 10 }, { Quality = 4, Magical = 3, Damage = 1 })
item('ferrymans_coat', CLOAK, 'the ferryman\'s coat', 27, 12000, [[Blue serge, much mended, and dry. It's been hanging behind Nan's door for him. It's kept its shoulders.]],
    { ac = 30, dr = 3 }, { Magical = 2, AlterHp = 16, Stealth = 5, Dodge = 3 })
item('ferrymans_lamp', EARRINGS, 'the ferryman\'s light', 27, 12000, [[The little lamp off the ferry's bow. It isn't lit, and there's light on your hands.]],
    { ac = 5 }, { Magical = 3, Mana = 26, ManaRate = 8, Spellcasting = 6 })

return M
