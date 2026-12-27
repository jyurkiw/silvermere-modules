-- How well the royal army's camp is supplied (design/army_camp.md, section 4): one number from 0 to 5, kept over
-- restarts. A wagon that gets there is 1 more, a wagon lost or Silvermere taken 1 less, and each quiet day it goes a
-- step back towards 3. It says how many soldiers stand on the bridge.
--
--   ASK SERGEANT SUPPLIES    in so many words
--   LOOK WAGONS              in the wagon yard
--   LOOK CAMP                from the Overlook on the goatpath: the wagons, and how strong the bridge is
--   #debug supplies [n]      a sysop reads or sets it
--
-- Returns { level(), change(by), squad(), ready(), let_in }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local answers = sm.require('packs.old_trade_road.answers')
local dbg = sm.require('packs.debugger.debugger')

local M = {}

M.USUAL, M.MOST = 3, 5
-- set while the pack makes a monster that goes on the bridge whatever the supplies: the fight
-- there (bridge_fight.lua)
M.let_in = false
local DAY = 24 * 60 * 60

local function saved() return sm.saved_world().supplies or { level = M.USUAL } end
local function keep(level) sm.saved_world().supplies = { level = level, at = sm.now() } end

function M.level() return saved().level end

function M.change(by)
    keep(math.max(0, math.min(M.MOST, M.level() + by)))
end

-- how many stand on the bridge
function M.squad()
    local level = M.level()
    return level <= 1 and 2 or level <= 3 and 3 or 4
end

sm.on('long_tick', function()
    local s = saved()
    if s.level == M.USUAL then return end
    if not s.at then return keep(s.level) end
    if sm.now() - s.at >= DAY then keep(s.level + (s.level < M.USUAL and 1 or -1)) end
end)

sm.on('events:stage', function(id, stage)
    if id == 'raid' and stage == 'taken' then M.change(-1) end
end)

-- ---------------------------------------------------------------- what players see of it

-- the wagons in the yard, by level from 0
local YARD = {
    'There are three wagons, and nothing in any of them. The mules have been at the straw off the floor.',
    'Three wagons, two of them empty. The third has a few sacks in it, and somebody sitting on the sacks.',
    'Three wagons, one of them still loaded. Nobody is in a hurry to unload it, in case it\'s the last.',
    'Three wagons, unloaded and greased and ready to go back for more.',
    'Four wagons, drawn up hub to hub, and a soldier with a list going from one to the next.',
    'You count five wagons and give up. There are crates under them, on them, and between them.',
}
-- the sergeant's answer, after she has looked at her slate
local SERGEANT = {
    '"Nothing. We\'ve soup, and we\'ve got water to put in it. Two men on the bridge, and I can\'t feed those."',
    '"Not good. It\'s two on the bridge until a wagon gets through."',
    '"Could be worse. Has been. The bridge has its three."',
    '"Enough," she says, and seems surprised. "Three on the bridge, bread on the table."',
    '"Best in a month! We\'ve put a fourth on the bridge."',
    '"I\'ve run out of slate. Four on the bridge, and there\'s talk of pudding."',
}

answers.set('supplies', function(p) p:tell(SERGEANT[M.level() + 1]) end)

local YARD_ROOM, OVERLOOK, MAP

local NUMBERS = { [2] = 'two', [3] = 'three', [4] = 'four' }
local WAGONS = { [0] = 'no wagons', 'one wagon', 'two wagons', 'three wagons', 'four wagons', 'five wagons' }

local function look(p, words)
    if p.map ~= MAP or #words ~= 1 then return false end
    local what = words[1]:lower()
    if p.room == YARD_ROOM and (what == 'wagons' or what == 'wagon') then
        return p:tell(YARD[M.level() + 1])
    end
    if p.room == OVERLOOK and what == 'camp' then
        p:tell(('The royal army\'s camp lies below you like a drawing of itself: two rows of tents, a flagpole, '
            .. 'a gate. You count %s with a load on. Far off to the southeast, %s small figures stand on the '
            .. 'bridge. Nobody down there is looking up.'):format(WAGONS[M.level()], NUMBERS[M.squad()]))
        return
    end
    return false
end

sm.command{ word = 'look', min = 1, run = look }

-- ---------------------------------------------------------------- the bridge, and the sysop

-- once the rooms are defined
function M.ready()
    MAP = sm.id.map('old_trade_road')
    YARD_ROOM, OVERLOOK = sm.id.room('army_camp_wagon_yard', MAP), sm.id.room('goatpath_overlook', MAP)
    local bridge = sm.id.room('western_bridge', MAP)
    -- the squad's lair makes four; the room refuses the ones there's no bread for
    sm.room.on('before_spawn', { map = MAP, rooms = { bridge } }, function(ctx)
        if ctx.reason == 'script' and not M.let_in and #sm.room.monsters(MAP, bridge) >= M.squad() then
            ctx.refuse = true
        end
    end)
end

dbg.command('old_trade_road', {
    words = 'supplies', usage = '[0-5]', help = 'the army camp\'s supplies: 3 is the usual',
    run = function(p, args)
        if args[1] then
            local n = math.tointeger(tonumber(args[1]))
            if not n or n < 0 or n > M.MOST then return p:tell('Supplies are 0 to 5.') end
            keep(n)
        end
        p:tell(('Supplies are %d: %d on the bridge.'):format(M.level(), M.squad()))
    end,
})

return M
