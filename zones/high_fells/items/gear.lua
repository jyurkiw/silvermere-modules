-- What's worn and wielded (design/items.md). Each is measured against the best a stock shop sells at its level: what a common monster
-- drops is under it, Jess Stote's is up to a tenth over, and a boss's up to 15 in a hundred. Type, class limits, strength and what isn't
-- given come with `like`. ac and dr are ten times what the game shows, and cost is in gold.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local wrap = sm.require('packs.high_fells.items.wrap')

local function item(id, name, like, level, fields, desc)
    local def = { id = id, name = name, like = like, desc = wrap(desc), currency = 'Gold', limit = 0,
        abilities = { { name = 'MinLevel', value = level }, { name = 'Magical', value = 1 } } }
    for k, v in pairs(fields) do
        if k == 'has' then for n, value in pairs(v) do def.abilities[#def.abilities + 1] = { name = n, value = value } end
        else def[k] = v end
    end
    table.sort(def.abilities, function(a, b) return a.name < b.name end)
    sm.define.item(def)
end

-- the stock pieces these are made like
local HAMMER, MACE, CLUB, MAUL, STAFF = 1069, 875, 1211, 1208, 871
local SCIMITAR, SHORTSWORD, GREATSWORD, SPEAR, LONGBOW = 272, 1904, 1070, 1293, 1229
local PLATE, GREAVES, HELM, GAUNTLETS, SABATONS = 1707, 1867, 1866, 1865, 1864
local HAUBERK, CHAUSSES, COIF, MITTENS, CHAIN_BOOTS = 419, 1857, 1859, 1858, 1998
local JACK, BREECHES, HOOD, LEATHER_GLOVES, LEATHER_BOOTS = 854, 1195, 1875, 1852, 1853
local ROBES, TROUSERS, SLIPPERS, SILK_GLOVES = 858, 1849, 1848, 1850
local SHIELD, BRACERS, COLLAR, BALDRIC, CLOAK, RING = 857, 1868, 1205, 1883, 421, 433

-- ---------------------------------------------------------------- Jess Stote's, off the hill or out of it

item('fell_hammer', 'fell-steel hammer', HAMMER, 34, { mindmg = 12, maxdmg = 27, speed = 2000, accuracy = 15, cost = 9500 },
    'A square grey head on a black haft, and a maker\'s mark like a small arch. There\'s no rust on it, and no dent, and there ought to be.')
item('fell_axe', 'fell-steel axe', SCIMITAR, 34, { mindmg = 8, maxdmg = 28, speed = 2000, accuracy = 11, cost = 10000 },
    'A dwarf\'s hand axe, for wood, and for whatever comes out of the wood. It hums a little if you flick it.')
item('fell_dirk', 'fell-steel dirk', SHORTSWORD, 34, { mindmg = 7, maxdmg = 25, speed = 1700, accuracy = 9, cost = 9000 },
    'Two feet of grey steel, made for somebody four feet tall. He\'d have called it a sword.')
item('fell_hauberk', 'fell-steel hauberk', HAUBERK, 34, { ac = 252, dr = 54, cost = 12000 },
    'Rings so small that water has to think about it. Jess Stote has let it out at the sides with something not so good.')
item('fell_leggings', 'fell-steel mail leggings', CHAUSSES, 34, { ac = 93, dr = 12, cost = 7000 },
    'Mail leggings, short in the leg and wide in the seat, with a strip of other mail let in at the knee.')
item('fell_coif', 'fell-steel coif', COIF, 34, { ac = 77, dr = 11, cost = 5000 }, 'A hood of grey mail with a hole left in it for a beard.')
item('drover_jack', 'drover\'s jack', JACK, 34, { ac = 184, dr = 19, cost = 9500 },
    'Bullhide off the high pastures, boiled in tallow. Giants\' cattle have thick skins. They need them, with that company.')
item('drover_boots', 'drover\'s boots', LEATHER_BOOTS, 33, { ac = 47, dr = 5, cost = 3500 }, 'Nailed boots with a cuff to turn down. Somebody has scratched LEFT on the right one.')

-- ---------------------------------------------------------------- what the common sort carry, and the best of them

item('river_iron_mace', 'river-iron mace', MACE, 33, { mindmg = 11, maxdmg = 26, speed = 2250, cost = 2600 },
    'It was a clamp off a bridge. A troll bent it round a rock, and got it to stay.')
item('hagfeather_boots', 'hag-feather boots', LEATHER_BOOTS, 33, { ac = 43, dr = 4, cost = 1500, has = { Stealth = 4 } },
    'Grey down on the outside and grey down on the inside, and buttons all the way up, no two alike.')
item('adderskin_gloves', 'adderskin gloves', LEATHER_GLOVES, 33, { ac = 43, dr = 4, cost = 1500, has = { ColdDefence = 8 } }, 'Grey scales, as fine as sand. They\'re cold for a moment every time you put them on.')
item('parapet_club', 'length of parapet', CLUB, 34, { mindmg = 16, maxdmg = 46, speed = 3150, cost = 4000 },
    'Four feet of the parapet of a very good bridge, with a lamp bracket for a grip. The masons had cut a daisy on the end, where nobody would see it.')
item('drakehide_leggings', 'drakehide leggings', BREECHES, 34, { ac = 46, dr = 5, cost = 2400, has = { HotDefence = 10 } }, 'Copper-coloured hide, still warm. The scales all lie the one way, and it\'s down.')
item('shepherds_crook', 'burnt shepherd\'s crook', STAFF, 35, { mindmg = 5, maxdmg = 17, speed = 1300, cost = 2800, has = { Mana = 20, HotDefence = 5 } },
    'Black from end to end, and it leaves black on your hands, and yet it\'s sound. It\'s got the crook worn bright by a great many necks.')
item('thumb_ring', 'giant\'s thumb-ring', COLLAR, 35, { ac = 17, dr = 3, cost = 2600, has = { Damage = 2 } }, 'A silver band, big enough for a neck. There\'s wolf hair in the chasing.')
item('muck_fork', 'byreman\'s muck fork', SPEAR, 35, { mindmg = 13, maxdmg = 45, speed = 3500, strreq = 100, cost = 2200 },
    'Three tines, as long as swords. It\'s been cleaned. It hasn\'t been cleaned enough.')
item('tyre_collar', 'cartwheel collar', COLLAR, 35, { ac = 18, dr = 4, cost = 2200 }, 'A dog\'s collar, beaten out of a wheel tyre. The name on it is TIDDLES.')
item('bullhide_shield', 'bullhide shield', SHIELD, 35, { ac = 92, dr = 16, cost = 3200 }, 'Seven thicknesses of red hide on a hazel hoop, with the hair left on. It turns to face loud noises.')
item('dairy_apron', 'dairymaid\'s apron', ROBES, 35, { ac = 113, cost = 1800, has = { Mana = 8 } }, 'One pocket of a giant dairymaid\'s apron, with armholes cut in it. It\'s spotless. It stays spotless.')
item('drovers_goad', 'drove master\'s goad', SPEAR, 36, { mindmg = 14, maxdmg = 49, speed = 3400, accuracy = 2, strreq = 100, cost = 5000 },
    'An ash pole with a ploughshare at the end of it, and notches cut down one side. The last two have been cut with more care than the rest.')
item('drove_boots', 'giant-child\'s boots', SABATONS, 36, { ac = 83, dr = 20, cost = 3600 }, 'Iron-shod, with a brass toe. A giant had them when he was two. They\'re a little large.')
item('braided_cord', 'braided cord', BALDRIC, 37, { ac = 17, cost = 2600, has = { AlterHp = 8 } }, 'Nine strands of brown leather, with a sliding knot. Worn round the waist it does nobody any harm.')
item('peat_torc', 'peat-black torc', COLLAR, 37, { ac = 18, dr = 3, cost = 3000, has = { Mana = 10 } }, 'A twist of bog oak and gold wire. Two thousand years in the wet have done it nothing but good.')
item('singing_staff', 'singing-staff', STAFF, 37, { mindmg = 5, maxdmg = 18, speed = 1300, cost = 3600, has = { Mana = 25, Spellcasting = 3 } }, 'A pole of black rowan with a stone ring loose at the top of it. The ring turns by itself, and it hums.')
item('moorgrass_slippers', 'moorgrass slippers', SLIPPERS, 37, { ac = 30, cost = 1400, has = { ManaRate = 4 } }, 'Plaited out of white grass by somebody who hadn\'t opened her eyes for years. They\'re perfect.')
item('lintel_greaves', 'lintel greaves', GREAVES, 37, { ac = 114, dr = 26, cost = 5000 }, 'A pair of stone shells that fit the shin, dressed square at the edges. They don\'t bend, so you won\'t either.')
item('pinion_bow', 'pinion bow', LONGBOW, 37, { mindmg = 9, maxdmg = 24, speed = 1850, accuracy = 13, cost = 4200 }, 'The long bone of a griffon\'s wing, strung with its own sinew. It wants to go up.')
item('rope_slippers', 'rope-soled slippers', LEATHER_BOOTS, 37, { ac = 46, dr = 5, cost = 2000, has = { Stealth = 6 } }, 'For going up a wall in the dark, with a basket. They smell of egg.')
item('climbing_iron', 'climbing iron', SHORTSWORD, 37, { mindmg = 7, maxdmg = 25, speed = 1700, accuracy = 8, cost = 3600 }, 'A spike with a wrist loop. It goes into a crack in a cliff, or anything else with a crack in it.')
item('spur_blade', 'griffon-spur sabre', SCIMITAR, 38, { mindmg = 9, maxdmg = 29, speed = 2000, accuracy = 12, cost = 6500 }, 'The spur of a griffon cock, as long as your forearm, set in a hilt. He\'d never have it cleaned, and nor can you.')
item('dwarf_mail_leggings', 'dented fell leggings', CHAUSSES, 39, { ac = 92, dr = 12, cost = 2800 }, 'Good mail that somebody has worn as a glove. It\'s gone back into shape by itself, nearly.')
item('sleepers_gauntlets', 'sleeper\'s gauntlets', GAUNTLETS, 39, { ac = 80, dr = 17, cost = 3000 }, 'They\'re grey, and heavier than steel, and there\'s a wrinkle over each knuckle.')
item('dog_collar_iron', 'door dog\'s collar', COLLAR, 39, { ac = 20, dr = 4, cost = 2800, has = { AlterHp = 6 } }, 'A stone collar, and a stone tag on it. GOOD DOG, it says, in dwarf letters, and it\'s been touched so often that you can hardly read it.')
item('soot_robe', 'chimney-black robe', ROBES, 39, { ac = 124, cost = 2800, has = { Mana = 10, HotDefence = 10 } }, 'Soot, all of it, with a red lining that you only see when you turn quickly.')
item('thanes_helm', 'stone thane\'s helm', HELM, 39, { ac = 104, dr = 17, cost = 6000 }, 'A helm with a crown worked into the brim, and a chip out of the back of it, about as wide as a pick.')
item('crawlershell_greaves', 'crawler-shell leggings', BREECHES, 39, { ac = 51, dr = 6, cost = 3000, has = { Stealth = 2 } }, 'White plates that slide over each other without a sound. They click, very softly, when there\'s a wall near.')
item('pit_maul', 'pit-prop maul', CLUB, 39, { mindmg = 17, maxdmg = 47, speed = 3200, cost = 3800 }, 'Five feet of pine with an iron shoe, and half of the instructions on it: DO NOT REM.')
item('beetle_plate', 'iron-eater\'s plate', PLATE, 39, { ac = 312, dr = 122, cost = 5500 }, 'A rust-red wing case, as thick as your thumb. If you leave it by the fire tongs, there are fewer fire tongs.')
item('snuffer_down', 'cloak of snuffer\'s down', CLOAK, 39, { ac = 28, cost = 3600, has = { Stealth = 6, Mana = 6 } }, 'Grey, and soft, and weighs nothing. Candles lean away from it.')
item('wormtooth_pick', 'worm-tooth pick', SPEAR, 40, { mindmg = 16, maxdmg = 55, speed = 3400, accuracy = 0, strreq = 100, cost = 6500 }, 'One tooth of a great many. It was made for going through rock, and never stopping.')
item('felling_axe', 'king\'s-man\'s axe', GREATSWORD, 41, { mindmg = 12, maxdmg = 37, speed = 2400, accuracy = 4, cost = 4500 }, 'A woodman\'s axe, for woods that you don\'t have. The haft\'s been cut down so that you can lift it.')
item('chain_hauberk_giant', 'cart-chain hauberk', HAUBERK, 41, { ac = 254, dr = 54, cost = 4500 }, 'It was one sleeve of a king\'s man\'s coat. Each link has pulled a cart.')
item('tusk_spear', 'shod tusk', SPEAR, 41, { mindmg = 15, maxdmg = 55, speed = 3300, accuracy = 0, strreq = 95, cost = 5000 }, 'Seven feet of yellow ivory with an iron point. There\'s a face carved near the grip, by somebody who was fond of the animal.')
item('skalds_harpstring', 'skald\'s harpstring', RING, 41, { ac = 13, cost = 3800, has = { Mana = 12, Spellcasting = 2 } }, 'Gold wire, wound round and round for a ring. It gives a small sour note if anybody near it is boasting.')
item('skald_breeches', 'skald\'s breeches', TROUSERS, 41, { ac = 48, cost = 3000, has = { Mana = 8 } }, 'Half of one leg of them, taken in. They\'re purple. He was that kind of a singer.')
item('spear_wifes_gloves', 'spear-wife\'s gloves', SILK_GLOVES, 41, { ac = 38, cost = 2400, has = { Spellcasting = 1 } }, 'Two fingers of a white glove, sewn into two gloves. The wool\'s so fine that it doesn\'t seem to be there, till it snows.')
item('white_plait', 'white plait', BALDRIC, 41, { ac = 18, cost = 3600, has = { Damage = 2 } }, 'A plait of white hair, as thick as a wrist and long enough for a belt. She\'d cut it off herself, for a bet.')
item('rudder_blade', 'ship\'s rudder', GREATSWORD, 42, { mindmg = 13, maxdmg = 39, speed = 2420, accuracy = 5, cost = 8500 }, 'Black oak, with an iron edge let into it. It came a long way uphill, and nobody has said what became of the ship.')
item('champions_belt', 'champion\'s belt', BALDRIC, 42, { ac = 20, cost = 5500, has = { Damage = 2, AlterHp = 10 } }, 'Six gold rings on a strap. Five of them have been cut through.')
item('stormglass_pendant', 'stormglass pendant', COLLAR, 38, { ac = 18, dr = 2, cost = 5000, has = { Mana = 20, ResistLightning = 15 } }, 'Where lightning went into the sand, somebody dug this out. There\'s still a bit of it in there, walking up and down.')

-- ---------------------------------------------------------------- the bosses'

item('underneath_shield', 'cutwater shield', SHIELD, 34, { ac = 102, dr = 18, cost = 7000 }, 'The point of a bridge pier, which split the river in half for sixty years. It makes most things go round you.')
item('drowned_lamp', 'drowned lamp', RING, 34, { ac = 13, cost = 6000, has = { ManaRate = 6, UserLight = 50 } }, 'A ring set with a chip of green lamp glass. The lamp was twenty-two years under a river, and it never quite went out.')
item('ashmane_cloak', 'cloak of ashmane', CLOAK, 35, { ac = 27, dr = 2, cost = 8000, has = { HotDefence = 20, AlterHp = 8 } }, 'A big grey pelt with a red gleam down the spine, like a fire that\'s been covered up for the night.')
item('emberfang', 'emberfang', SHORTSWORD, 35, { mindmg = 8, maxdmg = 27, speed = 1700, accuracy = 11, cost = 11000 }, 'A tooth, black at the root and red at the point. It lights your hand up from underneath.')
item('cinder_ring', 'cinder ring', RING, 35, { ac = 13, cost = 6000, has = { Mana = 15, Spellcasting = 2 } }, 'A ring of black clinker. Breathe on it and it goes orange, and then thinks better of it.')
item('thrums_ladle', 'mother thrum\'s ladle', MACE, 36, { mindmg = 13, maxdmg = 30, speed = 2250, accuracy = 8, cost = 12000 }, 'Eleven pounds of black iron with a bowl at the end. It has settled a great many arguments about seconds.')
item('cheesecloth_robe', 'cheesecloth robe', ROBES, 36, { ac = 134, cost = 11000, has = { Mana = 20, ManaRate = 5 } }, 'One corner of the cloth that the big cheese is pressed in, boiled white. It smells faintly of Thursdays.')
item('rind_breastplate', 'breastplate of rind', PLATE, 36, { ac = 326, dr = 130, cost = 21000 }, 'It\'s cheese. It\'s forty years old, and waxed, and swords have been broken on it.')
item('thirteenth_helm', 'helm of the thirteenth', HELM, 37, { ac = 110, dr = 18, cost = 14000 }, 'A helm of smooth grey stone with no lichen on it. Whoever\'s in it is always the last one that people count.')
item('still_ring', 'ring of standing still', RING, 37, { ac = 16, cost = 9000, has = { MagicResist = 6, AlterHp = 6 } }, 'A stone ring with nothing carved on it. If you listen, there\'s a note.')
item('counting_rod', 'counting rod', STAFF, 37, { mindmg = 6, maxdmg = 20, speed = 1300, cost = 12000, has = { Mana = 35, Spellcasting = 4 } }, 'A white rod with twelve notches cut in it, and then one more, by somebody else.')
item('omelette_pan', 'omelette pan', MAUL, 38, { mindmg = 16, maxdmg = 48, speed = 3000, accuracy = 7, cost = 13000 }, 'A yard across, and as black as sin. There\'s egg on it. There\'ll always be egg on it.')
item('eggshell_collar', 'eggshell collar', COLLAR, 38, { ac = 20, dr = 4, cost = 9000, has = { Dodge = 2 } }, 'A string of bits of shell, blue and brown and speckled. He\'d been so pleased with them.')
item('hasks_rope', 'eggbreaker\'s rope', BALDRIC, 38, { ac = 21, cost = 8500, has = { Damage = 2, Dodge = 1 } }, 'Sixty feet of rope, worn as a belt. It has let go of somebody once, and it\'s been careful since.')
item('wardens_axe', 'doorward\'s axe', SCIMITAR, 39, { mindmg = 10, maxdmg = 31, speed = 2000, accuracy = 13, cost = 16000 }, 'NOT PAST ME, it says, down the haft, in small square letters. It was true for twenty-two years.')
item('watch_plate', 'plate of the long watch', PLATE, 39, { ac = 338, dr = 136, cost = 26000 }, 'Grey plate, with the marks of a stool on the back of the tassets. There\'s no dust on it at all.')
item('lampeater_hood', 'lamp-eater\'s hood', HOOD, 40, { ac = 50, dr = 6, cost = 13000, has = { Mana = 30, Spellcasting = 3 } }, 'You can\'t see your own face in a mirror with it on. You can see the mirror. You can see right to the back of it.')
item('swallowed_lantern', 'swallowed lantern', RING, 40, { ac = 16, cost = 11000, has = { ManaRate = 9, UserLight = 75 } }, 'A very small lamp on a ring, burning. It\'s somebody\'s. HOB, it says on the bottom, SHIFT THREE.')
item('dark_robe', 'robe of the four hundredth', ROBES, 40, { ac = 162, cost = 24000, has = { Mana = 25, ColdDefence = 10 } }, 'Black, till you look closer. A long way in, in rows, there are small yellow lights.')
item('skarns_gate', 'skarn\'s gate', SHIELD, 41, { ac = 116, dr = 23, cost = 22000 }, 'The wicket out of the hold\'s front door, a hand thick, bound with fell steel. The giants\' king used it for swatting.')
item('cartwheel_crown', 'cartwheel crown', HELM, 41, { ac = 114, dr = 19, cost = 20000, has = { AlterHp = 10 } }, 'It\'s a cartwheel, gilded, and it was only ever his little finger\'s ring until you look at it the right way. It says GARRICK on the hub.')
item('kingsmail', 'mail of the hill kings', HAUBERK, 41, { ac = 286, dr = 60, cost = 26000 }, 'Dwarf work, given for a wedding, when the hill and the hold were friends. It was one glove of a pair.')
item('hill_kings_maul', 'hill king\'s maul', GREATSWORD, 41, { mindmg = 14, maxdmg = 41, speed = 2400, accuracy = 8, cost = 27000 }, 'A block of the hill with a tree through it. Orm used it to knock on the hold\'s door with, twice, softly, at midwinter.')
item('ermine_mantle', 'ermine mantle', CLOAK, 41, { ac = 42, dr = 2, cost = 20000, has = { Mana = 25, MagicResist = 5 } }, 'Four hundred stoats. They\'ve all got the same look on their faces.')
item('old_kings_ring', 'old orm\'s ring', RING, 41, { ac = 18, cost = 18000, has = { Damage = 2, AlterHp = 10 } }, 'A plain gold band. There\'s a dwarf\'s name on the inside, and a giant\'s, and a date.')
item('scathes_tooth', 'scathe\'s tooth', GREATSWORD, 42, { mindmg = 15, maxdmg = 43, speed = 2400, accuracy = 9, cost = 34000, has = { HotDefence = 10 } }, 'It\'s as long as you are. It was the small one, at the side.')
item('scathes_scale', 'red scale', SHIELD, 42, { ac = 122, dr = 25, cost = 30000, has = { HotDefence = 25 } }, 'One scale, the red of the inside of a kiln. The straps have to be changed every month or so, because they char.')
item('scathehide_robe', 'robe of the warm tarn', ROBES, 42, { ac = 172, cost = 32000, has = { Mana = 35, Spellcasting = 4, HotDefence = 15 } }, 'Soft red skin, off the inside of an elbow. Snow doesn\'t settle on it.')
item('warm_stone', 'warm stone', COLLAR, 42, { ac = 21, dr = 4, cost = 24000, has = { ManaRate = 10, AlterHp = 12 } }, 'A grey pebble on a cord. She\'d slept on it for a thousand years, and it hasn\'t noticed that she\'s gone.')

-- ---------------------------------------------------------------- what the quests pay

item('dagnas_gloves', 'winch-hand\'s gloves', LEATHER_GLOVES, 33, { ac = 46, dr = 5, cost = 3000 }, 'Double leather across the palm, and rope-burned right through the first layer. She has small hands. They stretch.')
item('toll_badge', 'toll-keeper\'s badge', COLLAR, 34, { ac = 17, dr = 3, cost = 3000, has = { AlterHp = 6, Mana = 6 } }, 'TOLL, in brass. You could ask anybody for twopence with this on, and they\'d pay before they thought.')
item('odds_scarf', 'odd\'s scarf', CLOAK, 35, { ac = 25, cost = 3500, has = { ColdDefence = 15, AlterHp = 6 } }, 'Eleven feet of yellow wool with some bees in it. He\'d dropped a stitch near the beginning, and gone back for it.')
item('wren_brooch', 'wren\'s feather', COLLAR, 36, { ac = 17, dr = 2, cost = 4500, has = { Mana = 15, ManaRate = 4 } }, 'One small brown feather, with a bit of white lichen for a pin. You feel that you\'ve been told something, and that it\'ll come back to you.')
item('keepers_cloak', 'keeper\'s feather cloak', CLOAK, 37, { ac = 32, cost = 6000, has = { Dodge = 2, AlterHp = 5 } }, 'Moulted feathers, tawny and white, each sewn down by a person who knew whose it was.')
item('keepers_ring', 'griffon\'s leg-ring', BRACERS, 37, { ac = 22, dr = 11, cost = 4500 }, 'A sworn griffon wears it on the leg, and you\'ll wear it on the wrist. It\'s got a number, and it\'s now your number.')
item('watch_glass', 'old tobit\'s eyepiece', RING, 37, { ac = 13, cost = 5000, accuracy = 3, has = { Perception = 10 } }, 'The little lens out of the end of a spyglass, in a brass ring. Everything\'s slightly clearer than you\'d like.')
item('nibs_apron', 'clean apron', BALDRIC, 39, { ac = 19, cost = 5000, has = { AlterHp = 15 } }, 'It\'s been ironed. He\'s embroidered a small spoon on the pocket, and then, after some thought, your initials.')
item('hearth_mittens', 'hearth mittens', SILK_GLOVES, 39, { ac = 37, cost = 4500, has = { HotDefence = 10, Mana = 8 } }, 'For getting things out of ovens. A whole hold has been fed with these.')
item('miners_chessman', 'the last miner', RING, 39, { ac = 15, cost = 5500, has = { MagicResist = 5, Mana = 8 } }, 'A small fell-steel dwarf with a lamp, off a gaming board, on a loop of wire. The lamp\'s a diamond. It isn\'t a very big one.')
item('deepdelve_signet', 'deepdelve signet', RING, 41, { ac = 18, dr = 1, cost = 16000, has = { AlterHp = 12, Mana = 12, Damage = 1 } }, 'An iron ring with an arch on it, forty-one tiny stones. One of them\'s brighter than the others, and it isn\'t the one in the middle.')
