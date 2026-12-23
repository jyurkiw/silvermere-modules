-- The royal army's patrols round Fourways (design/trade_town.md, section 2, "The siege"): four of them walk each
-- road from its gate, and fourways/siege.lua puts them out. Players can cast healing and strengthening spells on
-- them (friendly_spells).
--
-- Returns { PATROL }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

M.PATROL = monsters.build_monster {
    pack = 'old_trade_road',
    id = 'fourways_patrol', name = 'royal army pikeman',
    desc = [[A soldier of the royal army in mail and a blue coat gone grey with dust. A pike, a short sword, and
        the look of somebody counting the days.]],
    gender = 'he', alignment = 'lawful good',
    level = 10, exp = 60, maxhp = 150, hpregen = 5, energy = 1000,
    ac = 40, dr = 3, magicres = 60, bsdefense = 0,
    -- Lair: only the siege walks them, and no gate's room lets them in
    montype = 'Lair', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100, friendly_spells = true,
    attacks = {
        { name = 'pike', verb = 'runs a pike into', miss_verb = 'thrusts a pike at',
          pct = 100, accuracy = 80, min = 8, max = 24, energy = 500 },
    },
    arrive = '%s marches in from %s.',
    death = 'The royal army pikeman falls in the road, facing the right way.',
    names = { before = { 'dusty', 'lanky', 'sunburnt' }, keep = true },
    greeting = '"Out as far as the arrows, and back," says the pikeman. "Don\'t ask what for."',
}

return M
