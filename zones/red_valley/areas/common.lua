-- What every area's file uses: the zone, the shared room builders, and the ways its rooms are filled.
--
--   local a = sm.require('packs.red_valley.areas.common')
--   a.wander(first, last, n)   a room where something of the band turns up now and then, n at most (1)
--   a.lair(first, last, n)     a lair: from 1 to n of them (2) for one character, there when they walk in, and more for a party
--   a.home(who, n)             somebody who lives there, n of them (1), back 10 minutes after they're killed
--   a.keeper(who)             the same, for a shop
--   a.den(who, minutes)        one of its own, back that many minutes after its death
--   a.NOTHING                  nobody is made here and nothing wanders in: the way between two sub-zones, a camp
--   a.join(ctx, who, n, line)   in a boss's phase: n more come in, and the room's told the line
--   a.reads(usage, ways)       READ, for a room with something written in it

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local M = { zone = sm.require('packs.red_valley.zone'), rb = rb }

-- The first genindex of each sub-zone's monsters (monsters/). The elites are its last, 8 and 9: a room that shouldn't have one stops at 7.
M.BAND = { DIGGINGS = 1000, REDFORD = 1010, ORCHARDS = 1020, PITS = 1030, GARDENS = 1040, HOUSE = 1050, BARROWS = 1060 }

function M.wander(first, last, n)
    return rb.spawn_group{ group = 'Group13', minlevel = first, maxlevel = last or first, maxmonsters = n or 1, regendelay = 2 }
end

function M.lair(first, last, n, minutes)
    return rb.lair{ type = 'budget', group = 'Group13', band = { group = 'Group13', minlevel = first, maxlevel = last or first }, most = n or 2, cooldown = minutes or 3 }
end

function M.home(who, n)
    return rb.lair{ type = 'den', group = 'Lair', monsters = { who }, count = n or 1, delay = 10 }
end

-- a shop's room can't be a den
function M.keeper(who)
    return rb.lair{ type = 'arena-spawn', group = 'NPC', always = { who }, monsters = { who }, min = 1, max = 1, per_round = 1, regendelay = 10 }
end

function M.den(who, minutes)
    return rb.lair{ type = 'den', group = 'Lair', monsters = { who }, count = 1, delay = minutes }
end

M.NOTHING = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }

function M.join(ctx, who, n, line)
    local map, room = ctx.room.map, ctx.room.room
    for _ = 1, n do sm.room.spawn(map, room, { monster = who, no_delay = true, crowd = true }) end
    sm.room.tell(map, room, line, 'red')
end

function M.reads(usage, ways)
    local out = {}
    for what, lines in pairs(ways) do out[what] = { you = lines, room = '%s stops to read.' } end
    return { read = { usage = usage, ways = out } }
end

return M
