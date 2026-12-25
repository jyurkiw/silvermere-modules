-- Giant poison toad: the road's first monster whose bite poisons (toad_venom.lua). It keeps
-- the room before the Western Bridge with the goblin hexer. One bite a round, like the cane
-- toad's; 10% of the bites that do damage poison, for 1 or 2 a round.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'giant_poison_toad', name = 'giant poison toad',
    desc = [[A mottled green toad the size of a wild dog. Its skin glistens with a yellow slime,
        and its wide mouth hangs open over a row of needle teeth.]],
    gender = 'it', alignment = 'chaotic evil',  -- it starts fights, which a neutral one doesn't
    level = 2, exp = 40, maxhp = 44, hpregen = 4, energy = 1000,
    ac = 14, dr = 1, magicres = 40, bsdefense = 0,
    montype = 'Wanderer',
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
          pct = 100, accuracy = 40, min = 4, max = 12, energy = 1000,
          hitspell = sm.id.spell('toad_venom') },
    },
    arrive = '%s hops in from %s.',
    death = 'The giant poison toad deflates with a wet croak and lies still.',
    names = { before = { 'bloated', 'slimy', 'huge' }, keep = true },
}
