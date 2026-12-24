-- The wood's own things: what quests want, what's worth reading, and what the tally hut buys. None of the quests' things are sold.
--
-- Returns the items' numbers by name in capitals.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local lines = sm.require('packs.west_wood.items.gear').lines

local M = {}

-- something plain that's only carried: like a copper amulet, worn nowhere it matters
local PLAIN = 1100

local function thing(id, name, desc, cost)
    sm.define.item{ id = id, like = PLAIN, name = name, desc = lines(desc), cost = cost or 0, currency = 'Gold', weight = 20 }
    M[id:upper()] = sm.id.item(id)
end

-- for selling
thing('boar_hide', 'hedge boar hide', 'Stiff, brown, and with ivy in it that will have to be picked out by hand.', 9)
thing('wolf_pelt', 'grey wolf pelt', 'A good winter pelt. It\'s always winter for somebody.', 12)
thing('button', 'brass button', 'A button off somebody\'s coat. Something has chewed it to see whether it was good.', 4)
thing('moth_dust', 'twist of moth dust', 'Ash-grey dust in a twist of leaf. Dyers want it, and won\'t say what for.', 14)
thing('honey_cap', 'honey cap', 'A cap the colour of honey, as wide as your hand. It smells of cellars. Pym will know whether it can be eaten.', 12)
thing('hawthorn_spray', 'spray of hawthorn', 'White flower on a black twig. It never quite drops its petals.', 15)
thing('red_chip', 'chip of red alder', 'Alder goes from white to red where it\'s cut. This is still warm.', 18)

-- for the quests
thing('ladys_ear', 'lady\'s ear', [[A frilled brown fungus off an elder stump, exactly like an ear, and as cold as one. It's soft, and it seems to
    be paying attention.]])
thing('sow_tusk', 'the Old Sow\'s tusk', 'It curls right round and nearly meets itself. Moss has grown in the groove.')
thing('notched_hatchet', 'notched hatchet', 'A burner\'s hatchet. There are three notches in the helve, for three brothers, and a fourth that\'s been started.')
thing('verderers_map', 'verderer\'s map', [[The King's Wood, drawn on calfskin by somebody who had walked it: rides, streams, the deer pale, Hollinby. A second hand has
    drawn over it in charcoal where the rides go now, and crossed most of that out as well.]])
thing('grey_thread', 'hank of grey thread', 'Grey silk, finer than hair, and stronger than the hand that\'s holding it. It hums if you pull it tight.')
thing('dam_collar', 'child\'s red mitten', [[It was about the wolf's neck, on a string, under the fur. It's been there a long time, and it's been mended, with sinew, by
    something that hadn't any thumbs.]])
thing('thrum_shuttle', 'bone shuttle', 'A weaver\'s shuttle, made of a shin. It\'s a very good one.')
thing('hollin_key', 'Hollinby door key', [[An iron key with a wooden tag, and a house's name burned into the tag. It was on the inside of the door, where it had been
    turned.]])
thing('church_key', 'church key', 'As long as your hand, with a cross cut in the bow. It\'s been kept oiled.')
thing('reeves_book', 'Reeve\'s book', [[A tall narrow ledger. Every night for twenty-two years he's written down the village, house by house: "All in. All abed." The
    last line of every page is the same. "Wanting: Pask, J. Has anybody seen to the mill?"]])
thing('heartrot', 'fist of heartrot', [[Wood, once. It's white, wet and stringy, and black cords go all through it. It has come from inside a very big tree, and there
    can't be a great deal of the tree left.]])
thing('army_token', 'soldier\'s token', [[A lead disc on a cord, stamped with a black horse, and on the back a name and a village. The royal army gives a man two. One's
    for whoever finds him.]])
thing('dispatch_bag', 'dispatch bag', [[A royal courier's bag, sealed in red wax with a black horse. The strap's been cut through from in front. Water has had
    everything in it but one oilskin packet, and that's marked: ALDRIC. BY HAND. WAIT FOR AN ANSWER.]])
thing('oak_token', 'oak-apple', 'A hard brown gall on a loop of wool. The druids wear one for every year they\'ve been listened to.')
thing('yew_cup', 'silver cup', [[A plain silver cup, black with age. There's a seal pressed in the wax round the foot: a pear tree, over a gate, and the gate's
    shut.]])
thing('alder_sprig', 'green alder sprig', [[Three leaves and a cone, broken off clean. The cut end's gone red. It stays green, whatever you do with it.]])

return M
