-- What the quests ask for and what's found on the way: trophies to sell, tokens, papers. No quest thing is sold.
--
-- What a paper says when it's READ is in items/reading.lua.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local wrap = sm.require('packs.high_fells.items.wrap')

local PLAIN = 486   -- a stock thing that's only carried

local function thing(id, name, desc, cost, weight, tags)
    sm.define.item{ id = id, like = PLAIN, name = name, desc = wrap(desc), cost = cost or 0, currency = 'Gold', weight = weight or 5, limit = 0, abilities = {}, tags = tags }
end

-- ---------------------------------------------------------------- to sell

thing('troll_slate', 'troll\'s roof-slate', 'A flat stone, worn hollow on the underside to fit the top of a head.', 24, 40)
thing('adder_skin', 'shed adder skin', 'Eleven feet of it, and so thin that you could read through it. It\'s cold.', 22)
thing('wolf_pelt', 'singed wolf pelt', 'Half of it\'s a very good pelt.', 28, 60)
thing('drake_gland', 'fire gland', 'A thing like a wet fig, and hot. Don\'t squeeze it.', 20, 5)
thing('sheep_bell', 'blackened sheep bell', 'It has a crack in it, so it doesn\'t ring. It clacks.', 18, 10)
thing('giants_buckle', 'giant\'s buckle', 'A brass buckle the size of a dinner plate. Hoops for four barrels, if you know a cooper.', 26, 50)
thing('bull_horn', 'fell bull\'s horn', 'You could sleep a child in it.', 30, 80)
thing('thing_wool', 'unlikely wool', 'It\'s wool at one end.', 24, 20)
thing('heart_flint', 'heart-flint', 'A round flint, out of the middle of a stone that walked. It\'s warm, and there\'s a very slow tick in it, about one a day.', 40, 20)
thing('griffon_feather', 'griffon feather', 'As long as your arm, tawny, with a white bar. It\'s hard to hold it still.', 26)
thing('hold_silver', 'looted hold silver', 'Spoons, mostly, and squashed. They\'ve a small arch on the handle.', 34, 30)
thing('beard_bead', 'stone beard-bead', 'A bead for a plait, turned to stone with the hair still in it. There\'s a letter cut on it, for a name.', 30)
thing('cold_ember', 'cold ember', 'A lump of black glass that remembers being red.', 26)
thing('crawler_shell', 'plate of crawler shell', 'White, ridged, and thinner than a cup.', 32, 30)
thing('raw_ore', 'lump of raw ore', 'Grey and heavy, with a bloom on it like a plum.', 34, 120)
thing('mammoth_wool', 'hank of mammoth wool', 'It\'s russet and greasy and warm, and it\'ll need washing. In a river. For a week.', 42, 40)
thing('tarn_glass', 'tarn glass', 'Sand that got too hot. It has set in the shape of a ripple.', 60, 20)
-- (the Winter March's smith may ask for the tag)
thing('fell_steel', 'bar of fell steel', 'A foot of grey steel with an arch stamped on the end. It was the last pouring. It doesn\'t rust, and it doesn\'t ring. It hums.', 400, 60, { 'fell_steel' })

-- ---------------------------------------------------------------- the main story's

thing('ball_of_line', 'ball of tarred line', 'Eighty yards of thin black line with a lead weight on the end. The other end\'s round the winch.')
thing('lewis', 'iron lewis', 'Three iron wedges on a ring. You drop them in the hole in a stone, the straight one last, and pull, and the harder you pull the tighter they hold. There\'s B.D. on it.', 0, 30)
thing('proclamation', 'king\'s proclamation', 'A sheet of stiff paper with four nail holes, a lion on the top, and rain down the middle. It can be READ.')
thing('watch_log', 'keeper\'s log', 'A fat book with a string through it, swollen with weather. Twenty years of cloud. It can be READ.')
thing('bread_book', 'bread book', 'The quartermaster\'s ledger, bound in flour sack. It can be READ.')
thing('bridge_pin', 'iron pin', 'As long as your arm and as thick as your wrist, with a flat on one side, and a mark like a small arch. It\'s been polished by one hand, in one place.', 0, 60)
thing('first_loaf', 'first loaf', 'A big brown loaf in a clean cloth. It\'s come over a bridge. It\'s still warm, and it goes on being warm.')
thing('rent_book', 'giants\' rent book', 'A slab of slate, with four hundred midwinters scratched on it, a cask, a cheese and a bird for each. It can be READ.', 0, 100)

-- ---------------------------------------------------------------- the others'

thing('miners_lamp', 'miner\'s lamp', 'A brass lamp with a hook. There\'s a name on the bottom of it, and SHIFT TWO.', 24, 15)
thing('griffon_egg', 'griffon egg', 'It\'s as big as a bucket, brown and blue. If you put your ear to it, something puts its ear to you.', 0, 80)
thing('calf_bell', 'calf\'s bell', 'A bell with a yellow ribbon through the loop. It goes tonk.')
thing('old_cask', 'cask of old ale', 'A dwarf\'s quarter-cask with an arch branded on the end. It\'s twenty-two years old, and it\'s been lying still, thinking.', 0, 150)
thing('piece_king', 'grey giant', 'A gaming piece of grey stone, a giant with a crown on. The base is worn. He\'s always been the one to be moved first.')
thing('piece_queen', 'grey giantess', 'A gaming piece of grey stone. She\'s got her arms folded.')
thing('piece_smith', 'steel smith', 'A gaming piece of fell steel, a dwarf with a hammer. Somebody\'s bitten it. A child, by the size.')
thing('piece_cook', 'steel cook', 'A gaming piece of fell steel, a dwarf with a very large spoon.')
