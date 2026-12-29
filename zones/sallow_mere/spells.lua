-- What the mere's monsters cast, and what their blows leave behind. All of it is of the Monster school, so no player can learn it.
--
-- Returns the spells' numbers by name in capitals.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local lairs = sm.require('packs.commons.commons').lairs

local M = {}

-- the stock spells these are made like: magic missile and a poisoned bite
local MISSILE, BITE = 1, 80

local function bolt(id, name, short, element, min, max, verb)
    sm.define.message{ id = id .. '_cast', texts = { 'You cast %s at %s for %d damage!',
        '%s ' .. verb .. ' %s at you for %d damage!', '%s ' .. verb .. ' %s at %s for %s damage!' } }
    sm.define.spell{
        id = id, like = MISSILE, name = name, short = short, magic = 'Mon-0', element = element,
        msgnum = sm.id.message(id .. '_cast'), minval = min, maxval = max, mana = 0,
        abilities = { { name = 'DamageNoArmour', value = 0 } },
    }
    M[id:upper()] = sm.id.spell(id)
end

bolt('false_dawn', 'false dawn', 'sfdn', 'hot', 20, 42, 'shines')
bolt('spawn_song', 'spawn-song', 'sspw', 'water', 26, 54, 'sings')
bolt('keening', 'a long name', 'skee', 'cold', 26, 56, 'calls')
bolt('low_verse', 'the low verse', 'slvs', 'normal', 30, 62, 'sings')
bolt('weed_cast', 'a cast of weed', 'swcs', 'water', 32, 68, 'throws')

local function venom(id, name, short, min, max, duration, start, stop)
    sm.define.message{ id = id .. '_lines', texts = { stop, '', start } }
    sm.define.message{ id = id .. '_quiet', texts = { '', '', '' } }
    sm.define.spell{
        id = id, like = BITE, name = name, short = short, magic = 'Mon-0', element = 'poison',
        msgnum = sm.id.message(id .. '_quiet'), minval = min, maxval = max, duration = duration, mana = 0,
        abilities = { { name = 'Poison', value = 0 }, { name = 'DescMsg', value = sm.id.message(id .. '_lines') } },
    }
    M[id:upper()] = sm.id.spell(id)
    -- for what a lair pays: all of it, over its beats of 3 seconds, in rounds of 5
    lairs.spell(M[id:upper()], function() return min * duration, max * duration, duration * 3 / 5 end)
end

venom('mere_fever', 'mere fever', 'smfv', 5, 9, 18, 'The bite\'s gone hot, and your teeth begin to knock together.', 'The fever goes out of you, and leaves you cold.')

return M
