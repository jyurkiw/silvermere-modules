-- What's worn and wielded (design/items.md). Each is measured against the best a stock shop sells at its level: what's
-- dropped by a common monster is under it, Highcrown's shops are up to a tenth over, and a boss's own up to 15 in a
-- hundred. Type, class limits, strength and what isn't given come with `like`.
--
-- Returns nothing: the items are called by name.

local sm = sm or require('tools.mock_sm.mock_sm')

local function item(id, name, like, level, fields, desc)
    local def = { id = id, name = name, like = like, desc = desc, currency = 'Gold', limit = 0, abilities = { { name = 'MinLevel', value = level } } }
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
local HAMMER, MACE, GIANT_CLUB, STAFF = 1069, 875, 1208, 871
local SCIMITAR, SHORTSWORD, GREATSWORD, HEAVY_SPEAR, LONGBOW = 272, 1904, 1070, 1293, 1229
local PLATE, GREAVES, HELM, GAUNTLETS, SABATONS = 1707, 1867, 1866, 1865, 1864
local HAUBERK, CHAUSSES, COIF, MITTENS, CHAIN_BOOTS = 419, 1857, 1859, 1858, 1998
local JACK, BREECHES, HOOD, LEATHER_GLOVES, LEATHER_BOOTS = 854, 1195, 1875, 1852, 1853
local ROBES, TROUSERS, SLIPPERS, SILK_GLOVES = 853, 1847, 1845, 1846
local SHIELD, LONG_SHIELD, BRACERS, COLLAR, BALDRIC, CLOAK, RING = 857, 852, 1868, 1205, 1883, 421, 433

-- ---------------------------------------------------------------- the shops'

item('ward_hammer', 'ward-iron hammer', HAMMER, 28, { mindmg = 11, maxdmg = 26, speed = 2000, accuracy = 15, cost = 6500 },
    { 'Cast from the iron of the old city gates. A small number', 'is stamped under the head, and a smaller lion.' })
item('highcrown_longsword', 'highcrown longsword', SCIMITAR, 28, { mindmg = 8, maxdmg = 25, speed = 1950, accuracy = 11, cost = 7000 },
    { 'A plain, long, beautiful sword. The cutler has put his', 'mark where you would only see it if you were cleaning it.' })
item('royal_greatsword', 'royal greatsword', GREATSWORD, 30, { mindmg = 11, maxdmg = 37, speed = 2400, accuracy = 4, cost = 9000 },
    { 'Made for the King\'s Lions, who stand behind the throne', 'with their hands on one like it.' })
item('cutlers_poignard', 'cutler\'s poignard', SHORTSWORD, 28, { mindmg = 6, maxdmg = 24, speed = 1700, accuracy = 9, cost = 6000 },
    { 'Three edges, and no more than a foot of it. It goes up a', 'sleeve as if it lived there.' })
item('scholars_staff', 'scholar\'s staff', STAFF, 26, { mindmg = 4, maxdmg = 15, speed = 1300, cost = 3000, abilities = { Mana = 15 } },
    { 'Seven feet of pale ash with a brass foot. Lines of very', 'small writing go round and round it to the top.' })
item('watch_longbow', 'watch longbow', LONGBOW, 27, { mindmg = 8, maxdmg = 22, speed = 1850, accuracy = 13, cost = 2500 },
    { 'The archers of the watch had these, when there were', 'archers of the watch.' })
item('court_plate', 'court plate', PLATE, 31, { ac = 300, dr = 124, cost = 19000 },
    { 'White steel, made to be seen in and good enough to be', 'hit in. The lion on the breast is only an outline.' })
item('court_greaves', 'court plate leggings', GREAVES, 31, { ac = 114, dr = 26, cost = 9000 },
    { 'White steel from hip to ankle, and jointed so well that', 'it hardly whispers.' })
item('court_helm', 'court greathelm', HELM, 31, { ac = 99, dr = 16, cost = 8000 },
    { 'A full helm of white steel. There is a place on top for a', 'plume, with a cork in it.' })
item('court_gauntlets', 'court plate gauntlets', GAUNTLETS, 31, { ac = 78, dr = 16, cost = 2500 },
    { 'White steel gauntlets. The fingers close by themselves, a', 'little, as if they were used to a hilt.' })
item('court_sabatons', 'court plate boots', SABATONS, 31, { ac = 84, dr = 21, cost = 2000 },
    { 'White steel boots, square in the toe. They ring on', 'marble.' })
item('watch_hauberk', 'watch hauberk', HAUBERK, 28, { ac = 238, dr = 52, cost = 9500 },
    { 'Fine grey mail to the knee, oiled every week for twenty', 'years by somebody with nothing else to do.' })
item('watch_chausses', 'watch mail leggings', CHAUSSES, 28, { ac = 88, dr = 11, cost = 5000 },
    { 'Grey mail leggings, with leather at the knee.' })
item('watch_coif', 'watch mail coif', COIF, 28, { ac = 73, dr = 11, cost = 3500 },
    { 'A hood of grey mail, lined with felt that has been', 'darned.' })
item('city_shield', 'city shield', SHIELD, 29, { ac = 94, dr = 16, cost = 4500 },
    { 'A tall shield in the city\'s colours, blue and white. The', 'city\'s motto is on it: WE KEEP.' })
item('quiet_jack', 'quiet jack', JACK, 29, { ac = 177, dr = 18, cost = 9000 },
    { 'Black boiled leather, laced at the back so that nothing', 'in front can catch or clink.' })
item('quiet_breeches', 'quiet breeches', BREECHES, 29, { ac = 47, dr = 5, cost = 12000 },
    { 'Black leather, cut close. There are eleven pockets. You', 'will find nine.' })
item('scholars_gown', 'scholar\'s gown', ROBES, 28, { ac = 105, cost = 2500 },
    { 'A long blue gown with bell sleeves, spangled with little', 'burns. The hem is stiff with old chalk.' })
item('scholars_hose', 'scholar\'s hose', TROUSERS, 28, { ac = 27, cost = 1200 },
    { 'Blue hose. One leg has a table of planets on it, for', 'consulting under a desk.' })
item('scholars_slippers', 'scholar\'s slippers', SLIPPERS, 28, { ac = 27, cost = 1000 },
    { 'Soft blue slippers, for libraries.' })
item('scholars_gloves', 'archivist\'s gloves', SILK_GLOVES, 28, { ac = 27, cost = 900 },
    { 'White gloves that no ink will stay on.' })

-- ---------------------------------------------------------------- what the common sort carry

item('iron_cudgel', 'iron-shod cudgel', HAMMER, 26, { mindmg = 9, maxdmg = 23, speed = 1950, cost = 2200 },
    { 'A table leg with a wagon tyre round the end of it.' })
item('ward_spear', 'wall spear', HEAVY_SPEAR, 26, { mindmg = 10, maxdmg = 38, speed = 3400, cost = 1500 },
    { 'Army issue, as long as a man and a half. The shaft has a', 'tally of days on it.' })
item('wall_halberd', 'wall halberd', GREATSWORD, 28, { mindmg = 10, maxdmg = 33, speed = 2400, cost = 2800 },
    { 'A sentry\'s halberd, bright from use on the side you', 'wouldn\'t expect.' })
item('sentry_hauberk', 'sentry\'s hauberk', HAUBERK, 28, { ac = 224, dr = 48, cost = 3500 },
    { 'Good mail with the badge cut off.' })
item('tollmans_buckler', 'toll board', LONG_SHIELD, 26, { ac = 74, dr = 15, cost = 1800 },
    { 'NO CREDIT, it says. It\'s an inch thick, and takes a blow', 'as well as any shield.' })
item('captains_sabre', 'captain\'s sabre', SCIMITAR, 28, { mindmg = 8, maxdmg = 24, speed = 1950, cost = 3200 },
    { 'A long-service sabre, given by the king to somebody who', 'deserved it at the time.' })
item('bailiffs_flail', 'bailiff\'s flail', HAMMER, 27, { mindmg = 9, maxdmg = 25, speed = 1950, cost = 2500 },
    { 'Made for threshing corn. It has been doing the opposite.' })
item('cutpurse_gloves', 'cutpurse\'s gloves', LEATHER_GLOVES, 27, { ac = 39, dr = 4, cost = 900, abilities = { Stealth = 2 } },
    { 'Kid gloves with the fingertips cut off.' })
item('runners_boots', 'runner\'s boots', LEATHER_BOOTS, 27, { ac = 39, dr = 5, cost = 900 },
    { 'Boots soled with felt, for carrying flour about at three', 'in the morning.' })
item('press_gang_maul', 'press maul', GIANT_CLUB, 28, { mindmg = 12, maxdmg = 39, speed = 3000, cost = 1600 },
    { 'A shipwright\'s maul with a leather cover, for people who', 'are wanted alive.' })
item('slag_mail', 'slag-burned mail', CHAUSSES, 28, { ac = 83, dr = 10, cost = 1800 },
    { 'Mail leggings with drops of iron fused into them.' })
item('lightermans_hook', 'lighterman\'s hook', SCIMITAR, 28, { mindmg = 7, maxdmg = 25, speed = 2000, cost = 2600 },
    { 'A hook as long as your arm, for bringing barges to where', 'you are.' })
item('drowners_ring', 'river-pearl ring', RING, 29, { ac = 12, cost = 2600, abilities = { AlterHp = 5 } },
    { 'A grey pearl in a thin band. It\'s wet. You have dried it', 'twice.' })
item('reavers_coat', 'quay reaver\'s coat', JACK, 29, { ac = 164, dr = 16, cost = 2800 },
    { 'Tarred canvas and whalebone. It has been in and out of', 'the river more often than its owners.' })
item('crow_cloak', 'crow-feather cloak', CLOAK, 30, { ac = 21, cost = 1500, abilities = { Stealth = 3 } },
    { 'Black feathers on black cloth. All the Crows have one,', 'and each has sewn their own.' })
item('knife_sisters_blade', 'sister\'s knife', SHORTSWORD, 30, { mindmg = 6, maxdmg = 22, speed = 1700, cost = 2200 },
    { 'Thin as a leaf. It comes from a pair.' })
item('bruisers_belt', 'bruiser\'s belt', BALDRIC, 30, { ac = 16, cost = 1400, abilities = { Damage = 1 } },
    { 'Nine inches of oxhide, with the marks of teeth.' })
item('penitents_robe', 'penitent\'s robe', ROBES, 29, { ac = 98, cost = 700, abilities = { ManaRate = 5 } },
    { 'Rough brown wool, without a pocket in it. The inside is', 'lined with silk.' })
item('bailiffs_mace', 'almoner\'s mace', MACE, 30, { mindmg = 11, maxdmg = 25, speed = 2200, cost = 2600 },
    { 'It has a bowl at the top for alms, and a spike in the', 'bowl.' })
item('conscripts_shield', 'conscript\'s shield', SHIELD, 31, { ac = 88, dr = 15, cost = 1700 },
    { 'A black horse was painted on this, and has been scraped', 'off, and has come back through.' })
item('pall_robe', 'pall-cloth robe', ROBES, 31, { ac = 100, cost = 900, abilities = { Mana = 8 } },
    { 'It lay over somebody for a long time. It keeps the cold in.' })
item('inkstained_gloves', 'ink-stained gloves', SILK_GLOVES, 30, { ac = 25, cost = 500, abilities = { Mana = 5 } },
    { 'The ink moves about, when nobody is reading it.' })
item('warders_plate', 'warder\'s plate leggings', GREAVES, 31, { ac = 108, dr = 24, cost = 3000 },
    { 'A leg and a half of an empty suit of armour. You have to', 'be quite firm with it.' })
item('footmans_coif', 'footman\'s coif', COIF, 31, { ac = 70, dr = 10, cost = 1300 },
    { 'Fine mail made to go under a wig.' })
item('duellists_rapier', 'duellist\'s rapier', SHORTSWORD, 31, { mindmg = 6, maxdmg = 23, speed = 1650, cost = 3000 },
    { 'The guard is a silver rose. Four of the petals have been', 'cut off, one at a time.' })
item('champions_helm', 'champion\'s helm', HELM, 32, { ac = 97, dr = 15, cost = 3500 },
    { 'It has a lady\'s glove on it. The glove is newer than the', 'helm.' })
item('council_halberd', 'council halberd', GREATSWORD, 33, { mindmg = 10, maxdmg = 34, speed = 2350, cost = 3500 },
    { 'Black haft, black blade, and a shut hand in silver', 'halfway down.' })
item('pages_slippers', 'silent slippers', SLIPPERS, 32, { ac = 25, cost = 700, abilities = { Stealth = 4 } },
    { 'Grey velvet, with soles of grey velvet. They have never', 'been heard.' })
item('conjurors_hose', 'conjuror\'s hose', TROUSERS, 32, { ac = 26, cost = 900, abilities = { Spellcasting = 2 } },
    { 'One leg is red and one is green, and you can never', 'remember which.' })
item('waders', 'nightman\'s waders', LEATHER_BOOTS, 29, { ac = 42, dr = 5, cost = 1100 },
    { 'Tarred to the thigh. You know what they have been in, and', 'so does everybody else.' })

-- ---------------------------------------------------------------- the bosses'

item('padlock_chain', 'padlock chain', COLLAR, 26, { ac = 17, dr = 3, cost = 1500, abilities = { Damage = 1 } },
    { 'Hob Strake\'s chain of office. There is no key to any of', 'the locks.' })
item('strakes_gauntlets', 'strakebound gauntlets', 430, 27, { ac = 80, dr = 11, cost = 5000 },
    { 'Wagon iron, bent round a very small pair of hands and', 'then hammered out to fit anybody.' })
item('tollmaster_maul', 'strongbox maul', GIANT_CLUB, 27, { mindmg = 13, maxdmg = 43, speed = 3000, cost = 5000 },
    { 'A strongbox on a post. Something rattles in it. It has', 'never been got open.' })
item('factors_steelyard', 'factor\'s steelyard', MACE, 28, { mindmg = 12, maxdmg = 28, speed = 2200, accuracy = 8, cost = 7000 },
    { 'A weighing beam with the weight still on it. It always', 'comes down on the side of whoever is holding it.' })
item('golden_apron', 'corn factor\'s mail', HAUBERK, 28, { ac = 250, dr = 56, cost = 10000 },
    { 'Gilded mail that has been worn under an apron. There is', 'flour in every ring.' })
item('masterwork_gauntlets', 'masterpiece gauntlets', GAUNTLETS, 29, { ac = 85, dr = 18, cost = 6000, abilities = { Damage = 1 } },
    { 'The hands of the guild\'s masterpiece. They know how', 'everything is made.' })
item('furnace_hammer', 'furnace-heart hammer', HAMMER, 29, { mindmg = 12, maxdmg = 28, speed = 2000, accuracy = 16, cost = 8000 },
    { 'The head is dull red, and has never cooled. You could', 'read by it.' })
item('chain_link_shield', 'link of the river chain', SHIELD, 29, { ac = 101, dr = 18, cost = 7000 },
    { 'One link of the chain that shut the river, with a plate', 'riveted over the hole. Something has bitten it.' })
item('serpent_bow', 'serpent-rib bow', LONGBOW, 29, { mindmg = 9, maxdmg = 24, speed = 1850, accuracy = 14, cost = 5000 },
    { 'A rib of the thing under the water gate, strung with one', 'of its own whiskers.' })
item('halters_knife', 'jack halter\'s knife', SHORTSWORD, 30, { mindmg = 8, maxdmg = 25, speed = 1750, accuracy = 10, cost = 8000 },
    { 'For cutting people down, he always said.' })
item('crow_kings_jack', 'crow king\'s jack', JACK, 30, { ac = 190, dr = 20, cost = 11000 },
    { 'Black leather, sewn all over with other people\'s', 'buttons.' })
item('almoners_vestment', 'almoner\'s vestment', ROBES, 30, { ac = 114, cost = 8000, abilities = { ManaRate = 8, Mana = 15 } },
    { 'Cloth of silver, very heavy at the hem, where the coins', 'are.' })
item('bell_of_alms', 'handbell of the poor', RING, 30, { ac = 14, cost = 6000, abilities = { ManaRate = 6 } },
    { 'A ring with a tiny silver bell on it. It is said to ring', 'when somebody is hungry. It has been stopped with wax.' })
item('unnamed_scythe', 'scythe of the unnamed', GREATSWORD, 31, { mindmg = 12, maxdmg = 38, speed = 2380, accuracy = 6, cost = 10000 },
    { 'Names have been cut all down the haft, very small, and', 'there is room for more.' })
item('index_hood', 'hood of the index', HOOD, 31, { ac = 46, dr = 5, cost = 8000, abilities = { Mana = 25, Spellcasting = 4 } },
    { 'A hood of thin leather with headings on it, A to Z. You', 'find that you can remember where everything is.' })
item('index_staff', 'librarian\'s pole', STAFF, 31, { mindmg = 5, maxdmg = 18, speed = 1300, cost = 8000, abilities = { Mana = 30, Spellcasting = 3 } },
    { 'A pole with a hook, for getting down whatever is on the', 'top shelf.' })
item('verrels_mask', 'the treasurer\'s mask', HELM, 32, { ac = 106, dr = 17, cost = 9000 },
    { 'A gold face, smiling. On the inside there is another one,', 'and it isn\'t.' })
item('rose_rapier', 'rapier of the last rose', SHORTSWORD, 32, { mindmg = 7, maxdmg = 26, speed = 1700, accuracy = 12, cost = 11000 },
    { 'All the petals are still on it.' })
item('suet_boots', 'boots of mother suet', LEATHER_BOOTS, 29, { ac = 50, dr = 7, cost = 5000 },
    { 'Nothing sticks to them. Nothing could.' })
item('chancellors_blade', 'the closing hand', GREATSWORD, 33, { mindmg = 12, maxdmg = 39, speed = 2400, accuracy = 8, cost = 16000 },
    { 'A black two-handed sword. The crossguard is a pair of', 'hands. You can\'t quite see how they come open.' })
item('chancellors_plate', 'chancellor\'s plate', PLATE, 33, { ac = 326, dr = 135, cost = 26000 },
    { 'Black plate, never dented. He\'d never been anywhere that', 'he could be hit.' })
item('chancellors_robe', 'robe of the seventh seal', ROBES, 33, { ac = 115, cost = 15000, abilities = { Mana = 30, Spellcasting = 5 } },
    { 'Black silk, with seven wax seals down the front. Six are', 'broken.' })

-- ---------------------------------------------------------------- what's given for a quest (story/)

item('lion_signet', 'lion signet', RING, 30, { ac = 16, cost = 4000, abilities = { Damage = 1, ManaRate = 3 } },
    { 'The king\'s own ring, with a lion on it. It leaves a', 'better mark in wax than any of the council\'s.' })
item('porters_cape', 'porter\'s cape', CLOAK, 28, { ac = 25, cost = 3000, abilities = { AlterHp = 10 } },
    { 'Royal Post, it says on the shoulder, in thread that was', 'gold. There\'s nothing it won\'t keep out.' })
item('guild_bracers', 'guild bracers', BRACERS, 28, { ac = 18, dr = 11, cost = 2000 },
    { 'Every guild has scratched its mark on them: a shuttle, a', 'last, a hammer, a very small cake.' })
item('penhallow_fan', 'penhallow brooch', COLLAR, 31, { ac = 18, dr = 2, cost = 5000, abilities = { AlterHp = 8, Mana = 8 } },
    { 'A garnet the size of a quail\'s egg. Her grandmother wore', 'it to be rude to a king in.' })
