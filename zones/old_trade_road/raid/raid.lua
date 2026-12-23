-- The raid on Silvermere (design/raid.md), a world event on the events library: war-horns in the north, and
-- the tribes come down the goatpath and over the Western Bridge.
--
-- So far it's the march: the warchief at the Banner, his garrison, and a band of six every 2 minutes, as
-- far as the city's gate, where they stand. The city, the message and the camp's soldiers come later, and
-- until then the raid starts only when a sysop asks for it: #debug spawn event raid.
--
--   boss.lua, boss_monsters.lua   the warchief and the runts he calls
--   garrison.lua                  the way to him: the rooms held, and the bands that chase
--   clues.lua                     what everyone hears

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local spawns = sm.require('packs.commons.commons').at_least(1).spawns
local events = sm.require('packs.events.events')

local boss = sm.require('packs.old_trade_road.raid.boss')
local garrison = sm.require('packs.old_trade_road.raid.garrison')
local clues = sm.require('packs.old_trade_road.raid.clues')
local goatpath = sm.require('packs.old_trade_road.goatpath')
local fighters = sm.require('packs.old_trade_road.monsters.tribe_fighters')
local casters = sm.require('packs.old_trade_road.monsters.tribe_casters')
local MERCENARY = sm.require('packs.old_trade_road.monsters.half_orc_mercenary')
local function army(name) return sm.require('packs.old_trade_road.monsters.royal_army_' .. name) end

local M = {}

M.HOURS_2 = 240         -- long ticks
M.GROUP = 6             -- raiders in a band
M.GROUP_EVERY = 4       -- long ticks: 2 minutes
M.MOST = 48             -- raiders alive at once, the chasing bands' too
M.DRUMS = 6             -- long ticks they beat for

local MAP = sm.id.map('old_trade_road')
local function at(name) return { map = MAP, room = sm.id.room(name, MAP) } end
local BANNER = at('raiders_banner')

local RAIDERS = {
    { fighters.GOBLIN_WARRIOR, weight = 5 }, { MERCENARY, weight = 4 }, { fighters.ORC_WARRIOR, weight = 3 },
    fighters.ORC_BERSERKER, casters.GOBLIN_SHAMAN, casters.ORC_MAGE, casters.ORC_PRIEST,
}

local function draw(n)
    local out = {}
    for i = 1, n do out[i] = spawns.pick(RAIDERS) end
    return out
end

local function room_for(ev, n)
    for _, type_name in ipairs{ 'raiders', 'chasers' } do
        for _, band in ipairs(ev:bands(type_name)) do n = n + #band:monsters() end
    end
    return n <= M.MOST
end

local function send_group(ev)
    -- on a server whose monster list is too short, one at a time
    if ev.small and #ev:bands('raiders') > 0 then return end
    if not room_for(ev, M.GROUP) then return end
    local band = ev:band('raiders', draw(M.GROUP))
    if band then clues.ahead(ev, band, true) end
end

local march = {}

function march.enter(ev)
    -- the Banner's own lair makes way for the warchief, unless somebody is fighting it
    if #sm.room.players(BANNER.map, BANNER.room) == 0 then
        for _, m in ipairs(sm.room.monsters(BANNER.map, BANNER.room)) do m:despawn('the raid begins') end
    end
    garrison.begin(ev)
    clues.horns(ev)
    ev:band('boss', { boss.WARCHIEF }, nil, BANNER)
    send_group(ev)
end

function march.tick(ev)
    if ev.stage_ticks <= M.DRUMS then clues.drums(ev) end
    if ev.stage_ticks % M.GROUP_EVERY == 0 or ev.small then send_group(ev) end
    garrison.tick(ev, function(n) return room_for(ev, n) end)
end

sm.on('monster_loot', function(m)
    local ev = events.running('raid')
    if ev and m.number == boss.WARCHIEF then ev.data.killed = true end
end)

-- However it ends, the raiders on the goatpath and the road stay where they are, and wake when a player comes
-- near. A sysop who stops it takes them all away. The warchief is gone either way: he leaves with the library.
local function finish(ev, how)
    if how == 'stopped' then return end
    goatpath.trample()
    if how == 'won' then clues.broken_horn(ev) end
    for _, type_name in ipairs{ 'raiders', 'chasers' } do
        for _, band in ipairs(ev:bands(type_name)) do band:release() end
    end
end

clues.ready(goatpath.ROOMS)

events.define{
    id = 'raid', name = 'The raid on Silvermere',
    limit = M.HOURS_2,
    monsters = 90,
    first = 'march',
    stages = { march = march },
    sides = {
        raiders = { players = true, kinds = {
            fighters.GOBLIN_WARRIOR, fighters.ORC_WARRIOR, fighters.ORC_BERSERKER, casters.GOBLIN_SHAMAN,
            casters.ORC_MAGE, casters.ORC_PRIEST, MERCENARY, boss.WARCHIEF, boss.RUNT } },
        crown = { kinds = { army('soldier'), army('archer'), army('witchunter'), army('engineer') } },
    },
    bands = {
        raiders = {
            pace = 15,
            route = { at('raiders_camp_3'), at('trade_road_36'), at('goatpath_9'), at('goatpath_18'),
                      at('trade_road_17'), { map = 1, room = 47 } },
            arrive = 'A band of orcs and goblins comes in from %s!',
            leave = 'The orcs and goblins go off to %s.',
            step = function(ev, band) clues.ahead(ev, band) end,
        },
        chasers = garrison.BAND,
        boss = { pace = 15, gone = function(ev) ev:finish(ev.data.killed and 'won' or 'stopped') end },
    },
    resume = garrison.resume,
    finish = finish,
}

return M
