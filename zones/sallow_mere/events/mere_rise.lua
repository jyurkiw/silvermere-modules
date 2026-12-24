-- The mere comes over (design/events.md, 1): the river's up, and Wat's wheel can't hold it. There's no low water while it lasts. The three hatches
-- in the hay doles have to be raised by hand, a bit at a time, to let it off, before it gets into the houses at the landing. Each board says so.
-- If it does get in, nobody's Protected there until the hatches are up, or till it goes down by itself.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.sallow_mere.zone')
local tide = sm.require('packs.sallow_mere.tide')
local kinds = sm.require('packs.sallow_mere.monsters.events')
sm.require('packs.sallow_mere.areas.a_landing')

local MAP = zone.map
local HATCHES = { hatch_north = 'north', hatch_middle = 'middle', hatch_south = 'south' }
local HOUSES = { 'sunk_ferry', 'landing', 'landing_green', 'causey_head', 'leech_house', 'the_salvage', 'the_dry_boots', 'ferry_house' }
local TURNS, REST = 3, 15       -- heaves to raise a hatch, and seconds between two of them
local GIVES_WAY = 36            -- long ticks till it's in the houses
local PAYS = 80

local M = {}
local heaved = {}

local function room(id) return { map = MAP, room = zone:room(id) } end
local function protect(on) for _, id in ipairs(HOUSES) do sm.room.set_protected(MAP, zone:room(id), on) end end
local function eels(id)
    local n = 0
    for _, m in ipairs(sm.room.monsters(MAP, zone:room(id))) do if m.number == kinds.RIVER_EEL then n = n + 1 end end
    return n
end

local function raised(ev)
    local n = 0
    for id in pairs(HATCHES) do if (ev.data.up[id] or 0) >= TURNS then n = n + 1 end end
    return n
end

local function eel_in(ev, id, text)
    if eels(id) >= 2 then return end
    if sm.room.spawn(MAP, zone:room(id), { monster = kinds.RIVER_EEL, no_delay = true, crowd = true }) then ev:say(room(id), text, 'yellow') end
end

events.define{
    id = 'mere_rise', name = 'The mere coming over',
    when = { every = { 240, 420 }, first = { 90, 200 }, players = 1 },
    limit = 120, monsters = 12, first = 'rising',
    stages = {
        rising = {
            enter = function(ev)
                ev.data.up = {}
                tide.hold(true)
                ev:say({ map = MAP }, 'The thud under the mere misses a beat, and another. The water comes in, and it doesn\'t stop where it stops.', 'red')
            end,
            tick = function(ev)
                if ev.stage_ticks == GIVES_WAY // 2 then ev:say({ map = MAP }, 'Nan\'s bell is going, over at the landing, as fast as she can pull it.', 'yellow') end
                if ev.stage_ticks >= GIVES_WAY then return ev:go('over') end
                if ev.stage_ticks % 4 == 1 then
                    for id in pairs(HATCHES) do eel_in(ev, id, 'The water humps up over the bank, and leaves an eel behind.') end
                end
            end,
        },
        over = {
            enter = function(ev)
                protect(false)
                ev:say({ map = MAP }, 'Somewhere west, a door bangs open, and there\'s a noise of crockery. It\'s in the houses at the landing.', 'red')
            end,
            tick = function(ev)
                if ev.stage_ticks % 4 == 1 then eel_in(ev, HOUSES[math.random(2, #HOUSES)], 'Something long comes in under the door with the water.') end
            end,
        },
    },
    resume = function(ev)
        tide.hold(true)
        if ev.stage == 'over' then protect(false) end
    end,
    finish = function(ev, how)
        protect(nil)
        tide.hold(false)
        local ids = { table.unpack(HOUSES) }
        for id in pairs(HATCHES) do ids[#ids + 1] = id end
        for _, id in ipairs(ids) do
            for _, m in ipairs(sm.room.monsters(MAP, zone:room(id))) do if m.number == kinds.RIVER_EEL then m:despawn('the water has gone down') end end
        end
        if how ~= 'won' then
            ev:say({ map = MAP }, 'The thud takes hold again, slow and tired. The water goes down, and leaves its line on everything.', 'yellow')
            return
        end
        ev:say({ map = MAP }, 'All three hatches stand open, and the whole mere tips, and goes out by them roaring.', 'green')
        for _, r in ipairs(ev:ranks()) do
            local p = r.player
            if p and p.map == MAP then
                p:give{ gold = PAYS }
                p:tell(('The landing has had a whip-round, in a boot. Your share is %d gold crowns.'):format(PAYS), 'yellow')
            end
        end
    end,
}

for _, word in ipairs{ 'raise', 'lift', 'turn' } do
    sm.command{ word = word, min = 4, run = function(p, words)
        if p.map ~= MAP then return false end
        local here
        for id in pairs(HATCHES) do if p.room == zone:room(id) then here = id end end
        local what = (words[#words] or ''):lower()
        if not here or what ~= 'hatch' and what ~= 'windlass' and what ~= 'bar' then return false end
        local ev = events.running('mere_rise')
        if not ev then p:tell('RAISE IF SHE COMES OVER, it says. She hasn\'t. You\'d only drain Barnaby\'s washing-up.') return end
        if (ev.data.up[here] or 0) >= TURNS then p:tell('It\'s up as far as it goes, with the water going under it like a cavalry charge.') return end
        if eels(here) > 0 then p:tell('You\'d want both hands for it, and there\'s an eel.') return end
        if sm.now() < (heaved[here] or 0) then p:tell('You\'ve got your breath to get back first.') return end
        heaved[here] = sm.now() + REST
        ev.data.up[here] = (ev.data.up[here] or 0) + 1
        ev:credit(p, 3)
        if ev.data.up[here] < TURNS then
            p:tell('You throw yourself on the bar, and it goes a quarter round, and the hatch comes up a foot. It wants more than that.', 'green')
            p:say_room(p.name .. ' heaves on the hatch, and it comes up a bit.')
            return
        end
        p:tell('It comes up with a shriek, all the way, and the drain takes the water in one long swallow.', 'green')
        p:say_room(p.name .. ' gets the hatch right up.')
        ev:say({ map = MAP }, ('The %s hatch is up.'):format(HATCHES[here]), 'green')
        if raised(ev) == 3 then ev:finish('won') end
    end }
end

sm.on('monster_loot', function(m, killer)
    if m.map ~= MAP or m.number ~= kinds.RIVER_EEL then return end
    local ev = events.running('mere_rise')
    if not ev or not killer then return end
    for _, p in ipairs(killer:group()) do if p.map == m.map and p.room == m.room then ev:credit(p, 1) end end
end)

return M
