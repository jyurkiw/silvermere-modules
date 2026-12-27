-- Who stands up for Silvermere in a raid (design/raid.md, section 4), by number. They take the places of the
-- city's own guards, its sheriff and its mayor until it's over; city.lua puts them out. Each is a JSON file in
-- monsters/raid/, but for the sheriff, who is here: his hit points are a setting of the pack's.
--
-- REQUEST is the letter the runner carries, and drops when he's killed (message.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

M.CITY_GUARD = sm.id.monster('raid_city_guard')
M.WATCHMAN = sm.id.monster('raid_watchman')
M.MAYOR = sm.id.monster('raid_mayor')
M.SOLDIER = sm.id.monster('raid_soldier')
M.VETERAN = sm.id.monster('raid_veteran')
M.OFFICER = sm.id.monster('raid_officer')
M.RUNNER = sm.id.monster('raid_runner')
M.BODYGUARD = sm.id.monster('raid_bodyguard')
M.GUARDSMAN = sm.id.monster('raid_guardsman')

local settings = sm.settings()
local SHERIFF_HP = type(settings) == 'table' and settings.raid_sheriff_hp or 500
if math.type(SHERIFF_HP) ~= 'integer' or SHERIFF_HP < 1 or SHERIFF_HP > 30000 then
    error('old_trade_road: settings.raid_sheriff_hp is a whole number, 1 to 30000', 0)
end

M.SHERIFF = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'raid_sheriff', name = 'Sheriff Lionheart',
    desc = [[The sheriff has sent everyone he can spare to the bridge, and has come to the bank to stand in
        front of the mayor himself. He's bleeding from somewhere, and hasn't noticed.]],
    gender = 'he', alignment = 'lawful good',
    level = 1, exp = 500, maxhp = SHERIFF_HP, hpregen = 0, energy = 1000,
    ac = 50, dr = 5, magicres = 80, bsdefense = 0, friendly_spells = true,
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
    attacks = {
        { name = 'sword', verb = 'strikes', miss_verb = 'strikes at',
          pct = 100, accuracy = 95, min = 10, max = 30, energy = 333 },
    },
    arrive = '%s strides in from %s.',
    death = 'Sheriff Lionheart goes down on one knee, and then on both, and is still.',
}

sm.define.item {
    id = 'request_for_aid', like = 486,  -- a plain thing to carry, as a hide is
    name = 'request for aid',
    desc = {
        'A folded letter under the seal of Silvermere, addressed to the captain of the',
        'royal army\'s camp. The seal is cracked, and through the gap you can read the',
        'last line: "Send everyone."',
    },
    weight = 1, cost = 0,
}
M.REQUEST = sm.id.item('request_for_aid')

return M
