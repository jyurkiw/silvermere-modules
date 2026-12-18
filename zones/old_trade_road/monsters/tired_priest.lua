-- The tired priest: tends the wounded in the hidden warmage camp's medical tent
-- (design/warmage_camp.md). Friendly: Lawful Good and not a Guard, so he never starts a fight,
-- and attacking him costs evil points. A quest giver later; for now he answers POISON and
-- WRANGLING.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'tired_priest', name = 'tired priest',
    desc = [[A priest in a bloodstained robe, his sleeves rolled to the elbow and dark circles
        under his eyes.]],
    gender = 'he', alignment = 'lawful good',
    -- a fight for a level 10 player, a little past the stock priest's, and as much experience
    level = 10, exp = 400, maxhp = 140, hpregen = 10, energy = 1000,
    ac = 30, dr = 4, magicres = 90, bsdefense = 30,
    -- a few coins, and now and then a minor healing potion (#223) from his satchel
    cash = { silver = 3, gold = 4 },
    items = { { item = 223, pct = 20 } },
    -- an NPC of genindex 0: no stock room's band reaches him; the medical tent spawns him
    montype = 'NPC', genindex = 0, followpct = 0,
    attacks = {
        { name = 'mace', verb = 'strikes', miss_verb = 'swings a mace at',
          pct = 100, accuracy = 60, min = 5, max = 18, energy = 1000 },
    },
    -- no name list, so the game gives the direction first, then his name
    arrive = 'From %s, %s shuffles in, wiping his hands on his robe.',
    death = 'The tired priest sinks to the floor between the cots, finally at rest.',
    greeting = 'The tired priest looks up tiredly, as if you just woke him up. "Hm? If you\'re '
        .. 'not bleeding, keep out of the way. And if you\'ve a cut that burns, it may be POISON."',
    answers = {
        { 'POISON', 'The priest rubs his eyes. "Some of the goblins have taken to WRANGLING giant '
            .. 'poisonous toads, and coating their weapons with the venom. Half the men on these '
            .. 'cots have it in their blood."' },
        { 'WRANGLING', '"Cane toads, big as a dog. Don\'t ask me how they catch them. Just don\'t '
            .. 'let one bite you."' },
    },
}
