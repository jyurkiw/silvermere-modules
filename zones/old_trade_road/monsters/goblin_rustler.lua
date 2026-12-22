-- Goblin Rustler: the toughest of the bull hunters in Olgam's fenced field (bull_yard.lua), a
-- step up from the huntsman. It spawns only in the field's goblin camps, and stays in its camp.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_rustler', name = 'goblin rustler',
    desc = [[A thickset goblin in a coat of raw cowhide, a skinning knife in one fist and a cattle goad in the other.
        A string of cow bells hangs from its belt, stuffed with grass to keep them quiet.]],
    gender = 'it', alignment = 'chaotic evil',
    level = 5, exp = 28, maxhp = 70, hpregen = 5, energy = 1000,
    ac = 20, dr = 2, bsdefense = 0,
    montype = 'Lair',
    attacks = {
        { name = 'knife', verb = 'slashes', miss_verb = 'slashes at',
          pct = 70, accuracy = 48, min = 4, max = 12, energy = 350 },
        { name = 'goad', verb = 'jabs a cattle goad into', miss_verb = 'jabs a cattle goad at',
          pct = 30, accuracy = 40, min = 5, max = 14, energy = 450 },
    },
    cash = { copper = 35, silver = 6 },
    arrive = '%s arrives from %s.',
    death = 'The goblin rustler goes down in a clatter of cow bells!',
    names = { before = { 'thickset', 'bloody', 'swaggering' }, keep = true },
    greeting = 'The goblin rustler sneers, "That bull is OURS. Get your own."',
}
