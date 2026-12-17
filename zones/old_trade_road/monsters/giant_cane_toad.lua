-- Giant cane toad (design/warmage_camp.md): a road monster on par with an orc sentry, slow
-- and hard-hitting: one heavy bite a round. Some goblins wrangle them for their venom; the
-- bite's poison waits on hit spells for defined monsters (silvermere-lua, E4 in the design).
-- A Wanderer of genindex 4, the goblin tribesman's: both spawn now and then anywhere on the
-- road but the bridge.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'giant_cane_toad', name = 'giant cane toad',
    desc = [[A warty brown toad the size of a wild dog, its throat swelling and sagging. A milky
        venom beads in the glands behind its bulging eyes.]],
    gender = 'it', alignment = 'neutral',
    level = 1, exp = 35, maxhp = 46, hpregen = 4, energy = 1000,
    ac = 15, dr = 1, magicres = 40, bsdefense = 0,
    montype = 'Wanderer', genindex = 4, followpct = 20,
    attacks = {
        -- one bite a round: a whole round's energy, where the sentry's blows cost 750
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
          pct = 100, accuracy = 45, min = 6, max = 16, energy = 1000 },
    },
    arrive = '%s hops in from %s.',
    death = 'The giant cane toad rolls onto its back, legs twitching, and goes still.',
    names = { before = { 'bloated', 'warty', 'huge' }, keep = true },
}
