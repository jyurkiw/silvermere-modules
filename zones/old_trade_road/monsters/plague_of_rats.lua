-- Plague of rats (design/farm.md): the barn loft's other flock, one monster as the murder of ravens is and
-- fighting as it does, but its bites give the rat plague instead (farm/afflictions.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local PLAGUE = sm.require('packs.old_trade_road.farm.afflictions').PLAGUE

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'plague_of_rats', name = 'plague of rats',
    desc = [[The hay heaves, and it isn't hay but rats, a carpet of them, climbing over each other to get
        at you. Their fur comes away in clumps, and yellow froth hangs from their teeth.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 1, exp = 200, maxhp = 115, hpregen = 5, energy = 1000,
    ac = 5, dr = 0, magicres = 45, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 25, charmlvl = 14, charmres = 60,
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
          pct = 70, accuracy = 130, min = 2, max = 5, energy = 300, hitspell = PLAGUE },
        { name = 'swarm', verb = 'swarms over', miss_verb = 'swarms around',
          pct = 30, accuracy = 130, min = 2, max = 5, energy = 300, hitspell = PLAGUE },
    },
    arrive = '%s boils in from %s, squealing.',
    death = 'The rats break and run for the cracks in the boards, leaving their dead behind.',
    names = { before = { 'mangy', 'squealing', 'starving' }, keep = true },
}
