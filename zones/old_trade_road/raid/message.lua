-- The sheriff's message (design/raid.md, section 5): a runner and two bodyguards go from the sheriff's street to
-- the captain in the royal army's camp. Raiders go for the runner before anyone else, and by himself he never gets
-- there: players see him through, or bring his letter when he's dead and TURN IN REQUEST to the captain. It counts
-- once a raid, whichever way it gets there.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local people = sm.require('packs.old_trade_road.raid.city_monsters')
local spoils = sm.require('packs.old_trade_road.raid.spoils')
local CAPTAIN = sm.require('packs.old_trade_road.monsters.camp_people').CAPTAIN

local M = {}

M.FOR_THE_RUNNER = 5000   -- experience for everyone in the room when he hands it over
M.FOR_THE_LETTER = 3000   -- and for everyone in the group of whoever brings it
local BREATH = 5          -- medium ticks he needs before he can speak: 15 seconds

M.RUNNER = people.RUNNER

local CITY = 1
local SHERIFF_ST = 102
local MAP = sm.id.map('old_trade_road')
local function road(name) return { map = MAP, room = sm.id.room(name, MAP) } end
local function city(room) return { map = CITY, room = room } end
local TENT = road('army_camp_pavilion')
M.TENT = TENT   -- the captain's

local breath   -- medium ticks until he speaks, while he's in the captain's tent

-- the running raid, while a message can still do any good
local function waiting()
    local ev = events.running('raid')
    return ev and ev.stage ~= 'hunt' and not ev.data.message and ev or nil
end

-- The captain has it. ev.data.message is how, and ev.data.asked the long tick she got it.
local function delivered(ev, how)
    ev.data.message, ev.data.asked = how, ev.ticks
end

function M.begin(ev)
    ev:say(city(SHERIFF_ST), 'The sheriff presses a sealed letter into a runner\'s hands. "Get this missive to the '
        .. 'royal camp on the other side of the Silver River. We need assistance!"')
    ev:band('runner', { people.RUNNER, people.BODYGUARD, people.BODYGUARD })
end

M.BAND = {
    pace = 15,
    -- through the city to the Western Gate, over the bridge, and in at the camp's gate
    route = { city(SHERIFF_ST), city(184), city(47), road('trade_road_17'), road('trade_road_28'), TENT },
    arrive = 'A runner comes in from %s, going as fast as he can.', leave = 'The runner hurries off to %s.',
    arrived = function() breath = BREATH end,
}

local function runner_of(band)
    for _, m in ipairs(band:monsters()) do if m.number == people.RUNNER then return m end end
end

local function hand_over(ev, band)
    -- bodyguards who lost him have nothing to bring
    if not runner_of(band) then return end
    delivered(ev, 'runner')
    ev:say(TENT, 'The runner holds out the sheriff\'s letter, and gets his breath back while the captain reads it. She '
        .. 'reads it twice. "Every man I\'ve got," she says. "To the bridge!"')
    for _, p in ipairs(sm.room.players(TENT.map, TENT.room)) do p:add_exp(M.FOR_THE_RUNNER) end
    band:dismiss()
end

sm.on('medium_tick', function()
    if not breath then return end
    breath = breath - 1
    if breath > 0 then return end
    breath = nil
    local ev = waiting()
    local band = ev and ev:bands('runner')[1]
    if band and band:at_end() then hand_over(ev, band) end
end)

-- after a restart: he may have been in the tent already
function M.resume(ev)
    local band = ev:bands('runner')[1]
    breath = band and band:at_end() and BREATH or nil
end

-- ---------------------------------------------------------------- the letter

local function crumble(p)
    if p:take(people.REQUEST, 1000) == 0 then return false end
    p:tell('The sheriff\'s letter is no use to anybody now. It comes to pieces in your hands.')
    return true
end

-- the raid is over
function M.over()
    breath = nil
    for _, p in ipairs(sm.players()) do crumble(p) end
end

-- a letter kept while its owner was away
sm.on('login', function(p) if not waiting() then crumble(p) end end)

local function captain_here(p)
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do if m.number == CAPTAIN then return true end end
    return false
end

local BANNER = { ['in banner'] = true, ['in black horse banner'] = true }
local WORDS = { ['in request'] = true, ['in request for aid'] = true, ['in letter'] = true }

-- TURN IN REQUEST, in the captain's tent, and TURN IN BANNER, which is spoils.lua's
sm.command {
    word = 'turn', min = 4,
    allow = function(p) return p.map == TENT.map and p.room == TENT.room end,
    run = function(p, _, rest)
        local what = (rest or ''):lower():gsub('%s+', ' '):match('^%s*(.-)%s*$')
        if not WORDS[what] and not BANNER[what] then return false end
        if not captain_here(p) then return p:tell('There\'s nobody here to take it.') end
        if BANNER[what] then return spoils.turn_in_banner(p, 'the captain') end
        local ev = waiting()
        if not ev then
            if not crumble(p) then p:tell('"What request?" says the captain.') end
            return
        end
        if p:take(people.REQUEST, 1000) == 0 then return p:tell('"What request?" says the captain.') end
        delivered(ev, 'letter')
        p:tell('You hand the captain the sheriff\'s letter.')
        p:say_room(p.name .. ' hands the captain a letter with a broken seal.')
        ev:say(TENT, 'The captain reads it twice, and looks at the blood on it. "Every man I\'ve got," she says. "To '
            .. 'the bridge!"')
        for _, other in ipairs(p:group()) do other:add_exp(M.FOR_THE_LETTER) end
    end,
}

return M
