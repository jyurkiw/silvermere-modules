-- What the zone's area files share: how a room is filled, and the things in it a player can read or handle.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local M = { rb = rb, SAFE = { 'Protected' } }

--- Wanderers of the band `lo` to `hi` of genindex (design/monsters.md), `n` of them at most.
function M.wild(lo, hi, n)
    return rb.spawn_group{ group = 'Group13', minlevel = lo, maxlevel = hi, maxmonsters = n or 1, regendelay = 5 }
end

--- A lair of 1 to `n` for one character, and more for a party.
function M.lair(lo, hi, n, delay)
    return rb.lair{ type = 'budget', group = 'Group13', band = { group = 'Group13', minlevel = lo, maxlevel = hi }, most = n, cooldown = delay or 4 }
end

--- An elite and its company, drawn anew each time: `boss` is always there, with one to `n` - 1 of `with`, and
--- more of those for a party.
function M.elite(boss, with, n)
    return rb.lair{ type = 'budget', group = 'Group13', monsters = with, always = { boss }, min = 2, most = n, cooldown = 8 }
end

--- A boss, alone. The hour before it's back is its own `regenhrs`; the den only looks every ten minutes.
function M.boss(kind)
    return rb.lair{ type = 'den', group = 'Lair', monsters = { kind }, count = 1, delay = 10 }
end

--- Somebody who's always there, in a shop too; back ten minutes after anybody kills them.
function M.person(kind)
    return rb.lair{ type = 'arena-spawn', group = 'NPC', always = { kind }, monsters = { kind }, min = 1, max = 1,
        per_round = 1, regendelay = 10 }
end

--- READ and LOOK for things that are part of a room: { board = { you = '...' or { lines }, room = '%s reads the board.' } }.
function M.reads(things)
    local ways = {}
    for word, t in pairs(things) do ways[word] = { you = t.you, room = t.room } end
    return { read = { ways = ways }, look = { min = 1, ways = ways } }
end

return M
