-- Royal Army Soldier: one of the squad guarding the Western Bridge. A stock Guard, Lawful Good:
-- it leaves anyone who isn't an outlaw alone, attacks outlaws on sight, and fights back when
-- attacked. On par with an orc sentry, so it's a fair fight for a low-level evil character,
-- not the splatter a Silvermere town guard is.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'royal_army_soldier', name = 'royal army soldier',
    desc = [[A soldier of the royal army in leather and chainmail, a longsword at the ready.]],
    gender = 'he', alignment = 'lawful good',
    level = 1, exp = 35, maxhp = 46, hpregen = 4, energy = 1000,
    ac = 15, dr = 1, magicres = 40, bsdefense = 0,
    -- a Guard of genindex 0: no stock Guard room's band reaches it, so it spawns only where
    -- the road puts it
    montype = 'Guard', genindex = 0, followpct = 0,
    attacks = {
        { name = 'slash', verb = 'slashes at', miss_verb = 'slashes at',
          pct = 80, accuracy = 50, min = 2, max = 12, energy = 750 },
        { name = 'cleave', verb = 'cleaves', miss_verb = 'swings a longsword at',
          pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000 },
    },
    arrive = '%s marches in from %s.',
    death = 'The royal army soldier falls, his longsword clattering to the boards.',
    names = { before = { 'young', 'grizzled', 'weary' }, keep = true },
    greeting = 'The soldier nods. "Keep moving, citizen. The bridge is under repair."',
}
