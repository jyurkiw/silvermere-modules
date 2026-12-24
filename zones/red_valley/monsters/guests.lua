-- Who's about on the night of the supper (events/supper.lua): the dead of Redford in their good clothes, and the pickers who can smell the pies.
--
-- Returns { GUEST, HUNGRY }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')

local M = {}

M.GUEST = common.person {
    id = 'late_guest', name = 'late guest', montype = 'Lair', undead = true, exp = 0, maxhp = 130, hpregen = 0, ac = 20,
    desc = [[Somebody from under Redford, with clay in the ears and the hair combed flat. There's a clean collar, and a pie dish, held in front in both hands. You're looked at, politely, and gone
        round.]],
    attacks = { { name = 'dish', verb = 'fends off', miss_verb = 'holds up a pie dish at', pct = 100, accuracy = 60, min = 3, max = 9, energy = 1000 } },
    names = { before = { 'tall', 'stout', 'small', 'elderly', 'anxious' }, keep = true },
    death = 'The late guest sits down at the side of the path, sets the dish on the ground, and is only clay.',
}

M.HUNGRY = common.beast {
    id = 'hungry_picker', name = 'hungry picker', montype = 'Lair', genindex = 0, followpct = 0, undead = true,
    desc = [[He has been picking for twenty-two years without his dinner. He isn't interested in you. He's interested in what's in the dish.]],
    exp = 380, maxhp = 100, hpregen = 0, ac = 30, dr = 2, magicres = 42, charmlvl = 999,
    attacks = { { name = 'hook', verb = 'hooks', miss_verb = 'swings a picking hook at', pct = 100, accuracy = 88, min = 9, max = 27, energy = 1000 } },
    names = { before = { 'ragged', 'long-armed', 'whining' }, keep = true },
    arrive = '%s drops out of a tree to %s.', death = 'The hungry picker falls down, and his hand goes on reaching.',
}

return M
