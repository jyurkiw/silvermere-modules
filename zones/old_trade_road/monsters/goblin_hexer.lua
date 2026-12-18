-- Goblin hexer: a goblin who has learned a spell or two, and the road's first monster that
-- casts. It keeps the room before the Western Bridge with the giant poison toad. After a
-- combat round, one time in four it casts magic missile (stock spell 1) at the player.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

-- stock magic missile
local MAGIC_MISSILE = 1

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_hexer', name = 'goblin hexer',
    desc = [[A hunched goblin in a robe of stitched rat pelts, bones knotted into its hair. Its
        fingers never stop moving, tracing small glowing signs in the air.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 3, exp = 45, maxhp = 36, hpregen = 3, energy = 1000,
    ac = 10, dr = 0, magicres = 60, bsdefense = 0,
    montype = 'Wanderer',
    attacks = {
        { name = 'staff', verb = 'raps', miss_verb = 'swings at',
          pct = 100, accuracy = 25, min = 1, max = 5, energy = 500 },
    },
    -- a missile cast at one player: as in the original it's cast at level 0, so its damage
    -- is the spell's own, 4 to 12
    spells = { { spell = MAGIC_MISSILE, pct = 25 } },
    cash = { copper = 30, silver = 5 },
    arrive = '%s shuffles in from %s, muttering.',
    death = 'The goblin hexer clutches at the air, its last sign fading, and dies.',
    names = { before = { 'muttering', 'wild-eyed', 'twitching' }, keep = true },
}
