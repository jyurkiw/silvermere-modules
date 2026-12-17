-- Royal Army Witchunter: one of the squad guarding the Western gate and bridge. A stock Guard, Lawful Good:
-- it leaves anyone who isn't an outlaw alone, attacks outlaws on sight, and fights back when
-- attacked. On par with an orc sentry, so it's a fair fight for a low-level evil character,
-- not the splatter a Silvermere town guard is.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'royal_army_witchunter', name = 'royal army witchunter',
    desc = [[A Witchunter of the royal army in scale and chain, a broadsword at the ready.]],
    gender = 'it', alignment = 'lawful good',
    level = 1, exp = 45, maxhp = 55, hpregen = 5, energy = 1000,
    ac = 20, dr = 2, magicres = 60, bsdefense = 0,
    -- a Guard of genindex 0: no stock Guard room's band reaches it, so it spawns only where
    -- the road puts it
    montype = 'Guard', genindex = 0, followpct = 25,
    attacks = {
        { name = 'slash', verb = 'slashes at', miss_verb = 'slashes at',
          pct = 80, accuracy = 45, min = 3, max = 14, energy = 600 },
        { name = 'cut', verb = 'cuts', miss_verb = 'swings a broadsword at',
          pct = 20, accuracy = 30, min = 3, max = 17, energy = 800 },
    },
    arrive = '%s marches in from %s.',
    death = 'The royal army Witchunter falls, a curse against magic on their lips.',
    names = { before = { 'old', 'tough', 'wary' }, keep = true },
    greeting = 'The Witchunter wrinkles their nose in wary paranoia. "Keep moving, citizen. The smell of magic is in the air."',
}
