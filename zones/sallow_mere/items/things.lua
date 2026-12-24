-- The mere's own things: what quests want, what's worth reading, and what the Salvage buys. None of the quests' things are sold.
--
-- Returns the items' numbers by name in capitals.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local lines = sm.require('packs.sallow_mere.items.gear').lines

local M = {}

-- something plain that's only carried: like a copper amulet, worn nowhere it matters
local PLAIN = 1100
local texts = {}       -- what READ shows of a thing, by number

local function thing(id, name, desc, cost, text)
    sm.define.item{ id = id, like = PLAIN, name = name, desc = lines(desc), cost = cost or 0, currency = 'Gold', weight = 20 }
    M[id:upper()] = sm.id.item(id)
    if text then texts[M[id:upper()]] = text end
end

-- for selling
thing('eel_skin', 'ditch eel skin', 'Black, whole, and as long as you are. It\'s wanted for boots.', 14)
thing('bog_horn', 'bog bullock horn', 'Black at the tip and full of peat. It\'d make a good cup, or a loud noise.', 18)
thing('wet_spoons', 'bundle of spoons', 'Eleven silver spoons and a christening mug, done up in a stocking. It\'s been under water.', 24)
thing('bump_quill', 'butterbump quills', 'Long brown quills. Clerks like them. They never sit quite still in the hand.', 20)
thing('eft_crest', 'shed crest', 'An eft\'s crest, orange and black. They lose them every spring, and take no notice.', 24)
thing('wels_oil', 'bladder of wels oil', 'It burns blue, and it never quite stops smelling.', 28)
thing('dry_tea', 'brick of dry tea', 'It\'s stamped with a mark that has been filed off. Whoever brought it here kept it drier than themselves.', 34)
thing('crab_meat', 'holm crab claw', 'As long as your arm. It would feed six, or one who was serious.', 30)
thing('roof_lead', 'roll of roof lead', 'Stripped off somebody\'s valley gutter, and rolled up like a carpet.', 36)
thing('grave_penny', 'wet penny', 'A penny for the ferry. She was holding it very tightly.', 30)
thing('church_candle', 'great candle', 'Yellow wax, as thick as your leg. It\'s had a face.', 44)
thing('apple_cog', 'applewood cog', 'One tooth of a very big wheel. It\'s been greased every day of its life, and after.', 48)

-- for the quests
thing('mere_leech', 'mere leech', 'It\'s as long as your finger, green with a gold stripe, and it\'s very fond of you.')
thing('cash_box', 'ferry\'s cash box', 'Iron, with a slot. FARES. It\'s shut, and it chinks, and weed has grown through the handle.')
thing('lamp_wick', 'lamplighter\'s wick', 'Three feet of plaited wick. It has been alight for twenty-two years and it isn\'t any shorter.')
thing('silver_bridle', 'silver bridle', [[A child's pony's bridle, with bells on. It came out of something that hadn't a pony's name for it.]])
thing('eft_eggs', 'jar of eft eggs', 'A big glass jar, stopped with rag. There are six in it, each as big as a plum, and in each there\'s something with a tail, turning round.')
thing('paper_boat', 'paper boat', 'It\'s folded out of oiled paper, and there\'s writing inside.', 0, {
    'You unfold it. It\'s a child\'s hand, and she has pressed very hard.',
    '"HELLO. I AM MINNOW. I LIVE ON POSTS. WHO LIVES WHERE YOU ARE. PLEASE SEND THE BOAT BACK."' })
thing('kegs_ledger', 'Dravitt\'s tally', 'A string of knots, and a little book for people who can\'t read knots.', 0, {
    '"Arrows, 40 sheaf, to them with the black horse on. Paid in rings. Didn\'t ask.',
    ' Arrows, 60 sheaf, to the town they\'re shooting at. Paid in gold. Did laugh. M.D."' })
thing('bell_clapper', 'bell clapper', [[Four feet of iron with a ball on the end. MOOT HALL, SALLOW is cast in it. If this has been down in a cellar for ten years, you'd like
    to know what the town's bell has been ringing with.]])
thing('moot_key', 'moot hall key', 'Iron, green, as long as your hand. It was on the Bellman\'s belt, under the coat.')
thing('blue_ribbon', 'blue ribbon', 'It was tied round the top of a cradle, in a bow. It\'s wet, and it\'s as blue as the day it was bought.')
thing('slate', 'child\'s slate', 'A school slate, with a name scratched in the frame. The sum on it is right.')
thing('gate_pin', 'gate pin', 'A pin of black oak as long as your forearm, with an S burned in the head. It holds up a gate, or it did.')
thing('sluice_key', 'sluice-house key', 'It\'s the shape of a crank more than of a key. The abbot wore it next his skin.')
thing('ferry_letter', 'king\'s letter', [[One sheet with a crown at the top. It's been folded and unfolded till it's in four pieces.]], 0, {
    '"To Walter Sallow, Mayor. On the last night of this month the road by your river is to be shut, so that an army might not use it.',
    'Sink your boat, and open your sluices. You\'ll find with this twelve hundred crowns, to take your people out of it first, and house them',
    'till they can build. I\'m sorry to ask it. They tell me that there is no other way, and that there is time. Aldric R."',
    'Somebody has gone over one line of it with a thumbnail, again and again: "that there is time".' })
thing('register', 'register of Sallow', [[The town's register, bound in sealskin. Births, burials, and what was paid to whom. The last page is written small, to get it all on.]], 0, {
    'The last page is headed "The King\'s Money, 1200 crowns, and How it Went".',
    '  To the carters of Fourways, for 60 carts by dusk. 200. They have not come.',
    '  To Abbot Sewell of Saint Orrin\'s, for 400 beds. 300. He writes that he has 60.',
    '  To Jabez Gadd, bellman, to cry the streets at six. 40. He has not cried. He says that he\'s had 100 more, to wait till he\'s told.',
    '  To Aldermen Pyle, Munt and Hathersage, for their trouble. 60.',
    '  To the Council at Highcrown, by the hand of its own clerk, returned as not wanted. 500.',
    '  To Mrs. Hasp at the bakery, for bread for the road. 3 crowns. Delivered.',
    'It comes to a hundred crowns short. Under it, in the same hand: "It\'s past eleven. I\'ve sent to Wat twice. Somebody\'s at the bell."' })

--- READ for what's carried: anything that fits none of it goes on to the game's own.
sm.command{ word = 'read', min = 4, run = function(p, words)
    if #words == 0 then return false end
    for _, i in ipairs(p:carries()) do
        if texts[i] then
            local name, all = ' ' .. sm.item(i).name:lower(), true
            for _, w in ipairs(words) do
                if w:lower() ~= 'the' and not name:find(w:lower(), 1, true) then all = false end
            end
            if all then
                for _, line in ipairs(texts[i]) do p:tell(line) end
                return M.read and M.read(p, i) or nil
            end
        end
    end
    return false
end }

return M
