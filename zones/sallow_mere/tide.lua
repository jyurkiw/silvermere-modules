-- The water (design/story.md, "The water"). Wat Sallow opens the sluices to let it out of the town, and the river brings it back: low for LOW
-- seconds, high for HIGH, all over the mere at once, by the server's clock, so it's the same after a restart.
--
--   tide.low()                       whether it's low now
--   tide.only('low', room, dir, line)   that way out of `room` is only taken at low water; `line` is what stops a player when it's high
--   tide.streets(rooms, chimneys)    the rooms that go under, and where whoever's in them comes up
--   tide.post(p)                     what a nick post says
--   tide.let_down(p)                 the Town Hatch: low water from now
--   tide.hold(on)                    an event keeps it high

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.sallow_mere.zone')

local M = { LOW = 24 * 60, HIGH = 12 * 60 }
local ROUND = M.LOW + M.HIGH
local WARN, LAST = 180, 60       -- seconds before it rises that everybody hears of it

local MAP = zone.map
local held = false

-- 'low' or 'high', and the seconds it stays so
local function phase()
    if held then return 'high', M.HIGH end
    local t = (sm.now() + (sm.saved_world().shift or 0)) % ROUND
    if t < M.LOW then return 'low', M.LOW - t end
    return 'high', ROUND - t
end
M.phase = phase

function M.low() return phase() == 'low' end

local function everybody(text, colour)
    for _, p in ipairs(sm.players()) do if p.map == MAP then p:tell(text, colour) end end
end

-- ---------------------------------------------------------------- the ways

--- Going `dir` from the room is only for `when`, 'low' or 'high' water. The way back isn't held unless it's given too. Monsters do as they like.
function M.only(when, room, dir, line)
    sm.exit.on('before_pass', { map = MAP, room = zone:room(room), dir = dir }, function(_, who)
        if who.number then return end
        if phase() ~= when then return line end
    end)
end

-- ---------------------------------------------------------------- the streets

local under = {}       -- [room number] = the chimney's

--- `rooms` are the streets' names, `chimneys` those of the roofs people come up by: each street has the nearest.
function M.streets(rooms, chimneys)
    for _, id in ipairs(rooms) do
        local at, best, far = zone.where[id], nil, nil
        for _, c in ipairs(chimneys) do
            local to = zone.where[c]
            local d = math.max(math.abs(at[1] - to[1]), math.abs(at[2] - to[2]))
            if not far or d < far then best, far = c, d end
        end
        under[zone:room(id)] = zone:room(best)
    end
end

function M.is_street(room) return under[room] ~= nil end

local function in_the_streets(text, colour)
    for _, p in ipairs(sm.players()) do if p.map == MAP and under[p.room] then p:tell(text, colour) end end
end

local function flood()
    for _, p in ipairs(sm.players()) do
        local up = p.map == MAP and under[p.room]
        if up then
            p:tell('The water comes round the corner as high as the doors. It takes you off your feet, and up, past the bedroom windows, and you come '
                .. 'out of it by a chimney, and hold on.', 'cyan')
            dbg.log('sallow_mere', 'tide', 'info', '%s floated up from %d', p.name, p.room)
            sm.room.move(MAP, up, p)
        end
    end
end

-- ---------------------------------------------------------------- its turning

local last, warned

local function turned(now)
    dbg.log('sallow_mere', 'tide', 'info', 'the water is %s', now)
    if now == 'high' then
        everybody('The mere has breathed in. Everything that was mud a while ago is brown water, going by.', 'cyan')
        flood()
    else
        everybody('All over the mere there\'s a long, wet sigh. The water\'s going out. Things begin to stand up in it that were lying down.', 'cyan')
    end
end

sm.on('medium_tick', function()
    local now, left = phase()
    if last and now ~= last then turned(now) end
    if now ~= last then last, warned = now, nil end
    if now ~= 'low' then return end
    if left <= LAST and warned ~= LAST then
        warned = LAST
        everybody('The wheel groans again, and doesn\'t stop. The reeds are all leaning one way.', 'yellow')
        in_the_streets('It\'s at your knees, and it\'s cold. Doors are beginning to open by themselves, all down the street.', 'red')
    elseif left <= WARN and left > LAST and warned ~= WARN then
        warned = WARN
        everybody('A long way off, and under the water, something heavy begins to turn.', 'yellow')
        in_the_streets('A little water comes along the gutter, the wrong way, carrying a spoon.', 'yellow')
    end
end)

function M.hold(on)
    if held == on then return end
    held = on
    -- told by the event itself; the clock starts again from low water when it's over
    if not on then sm.saved_world().shift = -sm.now() % ROUND end
    last = nil
    if on then flood() end
end

function M.let_down(p)
    if held or phase() == 'low' then return false end
    sm.saved_world().shift = -sm.now() % ROUND
    dbg.log('sallow_mere', 'tide', 'info', 'let down by %s', p.name)
    return true
end

-- ---------------------------------------------------------------- the nick posts

local NICKS = { 'first', 'second', 'third', 'fourth', 'fifth', 'sixth', 'seventh', 'eighth' }

M.on_post = nil        -- called with a player who has read one (story/west.lua)

--- Eight nicks go under one after another between a fall and the next rise.
function M.post(p)
    local now, left = phase()
    p:tell('It\'s an oak post with eight nicks in it, one over the other, and a line of dry weed at the very top.')
    if held then
        p:tell('You can\'t see the post. You can see where it is, because the water goes round it.')
    elseif now == 'high' then
        p:tell(left > M.HIGH // 2 and 'The water\'s over the lot, right up in the weed, and still pushing.'
            or 'The water\'s over the lot, but there\'s a wet line above it now, as wide as your hand.')
    else
        local n = math.min(8, 8 * (M.LOW - left) // M.LOW + 1)
        p:tell(('It\'s wet up to the %s nick, and the water\'s creeping. Beside the eighth somebody has carved a man, swimming.'):format(NICKS[n]))
    end
    if M.on_post then M.on_post(p) end
end

return M
