-- Skeletal horse (design/farm.md): what's left in the stalls of the barn. The graveyard's skeleton (stock
-- 11), a bit stronger, on four legs. One kick in 4 that hurts stuns for a round (farm/afflictions.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local STUN = sm.require('packs.old_trade_road.farm.afflictions').STUN

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'skeletal_horse', name = 'skeletal horse',
    desc = [[The bones of a plough horse, still in its collar. Scraps of hide swing from its ribs, and a
        red light flickers far back in its long skull. It stamps, and waits for you to come round behind it.]],
    gender = 'it', alignment = 'chaotic evil', undead = true,
    level = 1, exp = 90, maxhp = 62, hpregen = 5, energy = 1000,
    ac = 10, dr = 0, magicres = 40, bsdefense = 0,
    montype = 'Lair', genindex = 0, followpct = 30, charmlvl = 10, charmres = 55,
    abilities = { { name = 'NonLiving', value = 0 } },
    attacks = {
        { name = 'kick', verb = 'kicks', miss_verb = 'kicks out at',
          pct = 40, accuracy = 55, min = 4, max = 13, energy = 500, hitspell = STUN },
        { name = 'bite', verb = 'bites', miss_verb = 'snaps its long teeth at',
          pct = 35, accuracy = 50, min = 3, max = 10, energy = 400 },
        { name = 'trample', verb = 'tramples', miss_verb = 'rears up over',
          pct = 25, accuracy = 45, min = 6, max = 18, energy = 900 },
    },
    arrive = '%s clatters in from %s.',
    death = 'The skeletal horse goes down on its knees, and then all its bones let go of each other.',
    names = { before = { 'yellowed', 'rattling', 'broken-toothed' }, keep = true },
}
