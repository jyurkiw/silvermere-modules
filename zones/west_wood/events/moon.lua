-- The wolf moon (design/events.md, 2): something the wolves are afraid of comes off the heath with its pack, in three bands, a minute apart, for the verderer's lodge. Killed on the way, it's over. If it gets there the lodge isn't safe until it's killed, or half an hour's up.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local zone = sm.require('packs.west_wood.zone')
local wolves = sm.require('packs.west_wood.monsters.wolves')
sm.require('packs.west_wood.areas.wolf')

local MAP = zone.map
local WOLF, HUNGER = wolves.MOON_WOLF, wolves.WHITE_HUNGER
local SAFE = { 'verderers_lodge', 'lodge_yard' }
local PACKS = { { WOLF, WOLF, WOLF }, { WOLF, WOLF, WOLF }, { HUNGER, WOLF, WOLF } }      -- a minute apart
local PAYS = 60      -- gold for whoever was in it, when it's won

local function room(id) return { map = MAP, room = zone:room(id) } end
local function safe(on) for _, id in ipairs(SAFE) do sm.room.set_protected(MAP, zone:room(id), on) end end

local M = {}

events.define{
    id = 'wolf_moon', name = 'The wolf moon',
    when = { every = { 180, 330 }, first = { 60, 150 }, players = 1 },
    limit = 140, monsters = 10, first = 'rising',
    stages = {
        rising = {
            enter = function(ev) ev:say({ map = MAP }, 'A wolf howls on the heath, and another. Then they all take up the same note, and hold it, and stop.', 'yellow') end,
            tick = function(ev) if ev.stage_ticks >= 6 then ev:go('hunting') end end,
        },
        hunting = {
            enter = function(ev)
                ev:say({ map = MAP }, 'Something howls that isn\'t a wolf. Every bird in the wood goes up at once.', 'red')
                ev.data.sent = 0
            end,
            tick = function(ev)
                if ev.data.sent >= #PACKS or ev.stage_ticks < 1 + 2 * ev.data.sent then return end
                ev.data.sent = ev.data.sent + 1
                ev:band('hunt', PACKS[ev.data.sent], { last = ev.data.sent == #PACKS })
            end,
        },
        lodge = {
            enter = function(ev)
                safe(false)
                ev:say({ map = MAP }, 'There\'s a crash of glass from the verderer\'s lodge, and then her horn, and it goes on and on.', 'red')
            end,
            tick = function(ev) if ev.stage_ticks >= 60 then ev:finish('lost') end end,
        },
    },
    bands = { hunt = {
        route = { room('howling_stone'), room('pale_break_2'), room('pale_break_1'), room('lodge_yard'), room('verderers_lodge') }, pace = 27,
        arrive = 'White shapes come in from %s, and none of them has a shadow.', leave = 'The white shapes go off to %s, with their heads down.',
        arrived = function(ev, band) if band and band.data.last and ev.stage == 'hunting' then ev:go('lodge') end end,
    } },
    resume = function(ev) if ev.stage == 'lodge' then safe(false) end end,
    finish = function(ev, how)
        safe(nil)
        if how ~= 'won' then
            ev:say({ map = MAP }, 'The moon goes in. When it comes out again there are only wolves on the heath, looking at one another.', 'yellow')
            return
        end
        ev:say({ map = MAP }, 'The White Hunger is dead. All along the heath the wolves begin to howl, each one a different note.', 'green')
        for _, r in ipairs(ev:ranks()) do
            local p = r.player
            if p and p.map == MAP then
                p:give{ gold = PAYS }
                p:tell(('Maud Verrill has left a purse for you on the nearest gatepost. There are %d gold crowns in it, and a biscuit.'):format(PAYS), 'yellow')
            end
        end
    end,
}

sm.on('monster_loot', function(m, killer)
    if m.map ~= MAP or m.number ~= WOLF and m.number ~= HUNGER then return end
    local ev = events.running('wolf_moon')
    if not ev then return end
    if killer then
        for _, p in ipairs(killer:group()) do
            if p.map == m.map and p.room == m.room then ev:credit(p, m.number == HUNGER and 5 or 1) end
        end
    end
    if m.number == HUNGER then ev:finish('won') end
end)

return M
