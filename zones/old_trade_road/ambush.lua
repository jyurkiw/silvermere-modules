-- What a scripted ambush pays (design/trade_town.md, section 4): everybody who comes out in one leaves three times
-- the coins it carried, and 2 gold more, whoever or whatever killed it, seen or not.
--
-- An event sends its ambushers out with this, not ev:band, and lets them go with this, not band:release:
--
--   local band = ambush.band(ev, 'ambush', { GNOLL, ORC }, nil, { map = n, room = n })   -- as ev:band
--   ambush.release(band)                                                             -- as band:release
--   ambush.mark(m)          -- one live monster that's in no band
--
-- The band is what remembers, in its saved data, so they still pay after a restart.
--
-- Returns { band(ev, type, kinds, data, at), release(band), mark(m), TIMES, MORE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')

local M = {}

M.TIMES, M.MORE = 3, 2

local COINS = { 'runic', 'platinum', 'gold', 'silver', 'copper' }

-- those in no band, by id: a dead one's id may be another monster's by now, so its kind is kept too
local marked = {}

function M.mark(m) marked[m.id] = m.number end

function M.band(ev, type_name, kinds, data, at)
    data = data or {}
    data.ambush = true
    return ev:band(type_name, kinds, data, at)
end

function M.release(band)
    if band.data.ambush then
        for _, m in ipairs(band:monsters()) do M.mark(m) end
    end
    band:release()
end

local function came_out(m)
    local kind = marked[m.id]
    marked[m.id] = nil
    if kind == m.number then return true end
    for _, e in ipairs(events.list()) do
        local ev = e.running and events.running(e.id)
        for _, band in ipairs(ev and ev:bands() or {}) do
            if band.data.ambush then
                for _, one in ipairs(band.members) do
                    if one.id == m.id then return true end
                end
            end
        end
    end
    return false
end

-- its own coins are on the floor already
sm.on('monster_loot', function(m, killer)
    if not came_out(m) then return end
    local more = {}
    for coin, n in pairs(m.cash) do more[coin] = n * (M.TIMES - 1) end
    more.gold = more.gold + M.MORE
    if not m:drop(more) or not killer then return end
    -- as the game says it of the first ones
    for _, coin in ipairs(COINS) do
        if more[coin] > 0 then killer:tell(('%d %s drop to the ground.'):format(more[coin], coin)) end
    end
end)

return M
