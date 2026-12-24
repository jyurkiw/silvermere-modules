-- What the quests ask for and what's found on the way: papers, tokens, keys, and three silver stars. None of it is sold in a shop.
--
-- What a paper says is told by story/papers.lua, when it's READ.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local wrap = sm.require('packs.red_valley.items.gear').wrap

-- a plain thing to carry, as a hide is, and a key, which goes on the ring
local THING, KEY = 486, 338

local function thing(id, name, desc, cost, weight)
    sm.define.item { id = id, like = THING, name = name, desc = wrap(desc), cost = cost or 0, currency = 'Gold', weight = weight or 5 }
end

-- Pell's three (story/stars.lua)
local STAR = 'A silver star as big as a coin, with a bit of blue thread through the loop. It twinkles a little more than it has any call to. '
thing('star_nest', 'silver star with a beak mark', STAR .. 'Something has had it in its beak.')
thing('star_ceiling', 'silver star with paint on it', STAR .. 'There\'s dark blue paint on the back.')
thing('star_cradle', 'silver star on a string', STAR .. 'It\'s on a bit of string, and it\'s warm, from being worn.')

-- the main story's
thing('carters_bag', 'carter\'s bag', 'A leather bag, stiff with clay. The buckle has never been undone. There\'s a PAPER in it, under a cheese.')
thing('parish_register', 'parish register', 'A tall book in a damp board cover: who was born, who was wed and who was buried in Redford, in three hands. The '
    .. 'last page is a good deal shorter than it ought to be.', 0, 40)
thing('supper_card', 'card for a supper', 'A card with a gilt edge, gone brown. It\'s addressed to a whole household, in a steward\'s hand. It could be READ.')
thing('pit_book', 'pit-book', 'A foreman\'s book, in pencil: names, hours, and yards dug. It could be READ, by somebody who didn\'t mind sums.')
thing('kings_order', 'king\'s order', 'One sheet of heavy paper, folded small, unfolded, and folded small again, until it has come apart at the corners. It has the '
    .. 'king\'s seal on it, and it could be READ.')
thing('wall_rubbing', 'rubbing of a wall', 'A roll of paper, black all over with charcoal, but for sixty-three names. It could be READ.')

-- the others'
thing('tally_stick', 'carter\'s tally stick', 'A hazel stick with a notch for every trip between Highcrown and Redford, forty-one of them, and a little bird cut at the '
    .. 'end where a forty-second would go.')
thing('sows_ear', 'sow\'s ear', 'It\'s the size of a tablecloth, and it has a ribbon hole in it.', 5, 60)
thing('queens_sting', 'queen\'s sting', 'A black sting as long as a dagger. It\'s still pumping.', 5)
thing('vail_spoon', 'silver spoon', 'A tablespoon with a pear tree on the handle. There were two hundred and four in the set.', 6)
thing('red_torc', 'red gold torc', 'A twisted ring of red gold, for the neck of somebody with a bigger neck than yours. It\'s cold, and it stays cold.', 15, 20)
thing('green_shard', 'green-glazed shard', 'A bit of a jug, with a green on it that nobody makes now.', 8)
thing('wagon_silver', 'handful of wagon silver', 'Buckles, harness rings and half a candlestick, all pressed flat.', 6, 20)
thing('clay_ring', 'ring in a lump of clay', 'It\'s a thin gold ring, and it\'s been on somebody\'s hand. Dolan would take it. You needn\'t tell him where you had it.', 9)

-- keys, for the ring
sm.define.item { id = 'house_key', like = KEY, name = 'key to Vail Manor', desc = wrap('An iron key as long as your hand, with a pear for a handle. It hasn\'t '
    .. 'been turned in twenty-two years, but it has been oiled every Sunday.') }
sm.define.item { id = 'seal_iron', like = KEY, name = 'iron seal', desc = wrap('A seal for pressing into wax, a pear tree over a shut gate, on a short iron '
    .. 'handle. There\'s red wax on it yet.') }
