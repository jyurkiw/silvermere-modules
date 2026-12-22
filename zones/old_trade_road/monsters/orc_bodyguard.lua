-- Orc bodyguard: three answer the war-shaman's call when his fight starts
-- (war_shaman_fight.lua). A tougher stock orc sentry (#18): the sentry's blows, with more hit
-- points and armour, and 75 experience (`exp` times `level`) to its 35.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'orc_bodyguard', name = 'orc bodyguard',
    desc = [[A thick-necked orc in scraps of plate, with a bloody handprint painted across its
        face. It never strays far from its master.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 5, exp = 15, maxhp = 60, hpregen = 5, energy = 1000,
    ac = 22, dr = 1, magicres = 40, bsdefense = 0,
    maxalive = 3, followpct = 0,
    montype = 'Wanderer', genindex = 0,
    attacks = {
        { name = 'slash', verb = 'slashes', miss_verb = 'slashes at',
          pct = 80, accuracy = 50, min = 2, max = 12, energy = 750 },
        { name = 'cleave', verb = 'cleaves', miss_verb = 'swings hard at',
          pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000 },
    },
    cash = { silver = 8 },
    -- no name list, so the game gives the direction first, then its name
    arrive = 'From %s, an %s shoulders in, blade first.',
    death = 'The orc bodyguard drops to its knees and pitches over.',
}
