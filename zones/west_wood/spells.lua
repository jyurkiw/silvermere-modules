-- What the wood's monsters cast, and what their blows leave behind. All of it is of the Monster school, so no player can
-- learn it, and is cast at one player with the strength written here.
--
-- Returns the spells' numbers by name.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local lairs = sm.require('packs.commons.commons').lairs

local M = {}

-- the stock spells these are made like: magic missile, a poisoned bite and hold person
local MISSILE, BITE, HOLD = 1, 80, 395

local function bolt(id, name, short, element, min, max, verb)
    sm.define.message{ id = id .. '_cast', texts = { 'You cast %s at %s for %d damage!',
        '%s ' .. verb .. ' a %s at you for %d damage!', '%s ' .. verb .. ' a %s at %s for %s damage!' } }
    sm.define.spell{
        id = id, like = MISSILE, name = name, short = short, magic = 'Mon-0', element = element,
        msgnum = sm.id.message(id .. '_cast'), minval = min, maxval = max, mana = 0,
        abilities = { { name = 'DamageNoArmour', value = 0 } },
    }
    M[id:upper()] = sm.id.spell(id)
end

bolt('thorn_dart', 'thorn dart', 'wthd', 'normal', 8, 18, 'spits')
bolt('cold_moon', 'cold moon', 'wcmn', 'cold', 14, 30, 'calls')
bolt('barbed_word', 'barbed word', 'wbwd', 'normal', 16, 34, 'speaks')
bolt('marsh_light', 'marsh light', 'wmlt', 'hot', 18, 38, 'throws')
bolt('sap_scald', 'sap scald', 'wsap', 'poison', 16, 32, 'flings')

-- venom: so much every few seconds, for a while. Any cure poison ends it.
local function venom(id, name, short, min, max, duration)
    sm.define.message{ id = id .. '_lines', texts = { 'The burning in your blood dies down.', '',
        'It burns, and the burning goes on in.' } }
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

venom('spinner_venom', 'spinner venom', 'wspv', 4, 7, 20)
venom('yew_sting', 'yew sting', 'wyew', 5, 8, 20)

-- roots about the ankles: nobody walks or strikes till they let go
local function hold(id, name, short, duration, start, stop)
    sm.define.message{ id = id .. '_lines', texts = { stop, '', start } }
    sm.define.message{ id = id .. '_quiet', texts = { '', '', '' } }
    sm.define.spell{
        id = id, like = HOLD, name = name, short = short, magic = 'Mon-0', element = 'normal',
        msgnum = sm.id.message(id .. '_quiet'), minval = 1, maxval = 1, duration = duration, mana = 0,
        abilities = { { name = 'HoldPerson', value = 0 }, { name = 'DescMsg', value = sm.id.message(id .. '_lines') } },
    }
    M[id:upper()] = sm.id.spell(id)
    lairs.spell(M[id:upper()], function() return 0 end)   -- it does no damage of its own
end

hold('root_hold', 'root hold', 'wrth', 3, 'Roots come up round your ankles, and close!', 'The roots let go of you.')
hold('silk_hold', 'silk hold', 'wslk', 3, 'A loop of silk goes round your arms, and tightens!', 'The silk parts.')

return M
