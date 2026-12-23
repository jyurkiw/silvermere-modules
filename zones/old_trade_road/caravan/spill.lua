-- What a caravan's people and wagons leave behind (design/trade_town.md, sections 6 and 7), whoever killed them and
-- whether or not anybody saw: every one of them comes through M.fall.
--
--   a wagon      1 to 3 things off the Good shelf, and it burns where it stood (burning.lua)
--   a merchant   a purse. USE PURSE has 20 to 60 gold in it
--   a guard      one time in four, the sword and the mail they had on (GEAR in caravan_monsters.lua)
--
-- All of it is ordinary items on the floor. When a wagon spills, the pack's event `wagon_spilled` says so:
--
--   sm.on('old_trade_road:wagon_spilled', function(map, room, items) end)   -- items: their numbers
--
-- Returns { good_shelf(wagon), fall(m), PURSE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local people = sm.require('packs.old_trade_road.caravan.caravan_monsters')
local burning = sm.require('packs.old_trade_road.caravan.burning')
local dbg = sm.require('packs.debugger.debugger')

local M = {}

M.GEAR_PCT = 25
M.LEAST_GOLD, M.MOST_GOLD = 20, 60

sm.define.item {
    id = 'merchants_purse', like = 486,  -- a plain thing to carry, as a hide is
    name = 'merchant\'s purse',
    desc = {
        'A fat leather purse with a gilded wheel stamped on it, tied shut with three',
        'different knots. It clinks. You could USE it, if the knots don\'t trouble you.',
    },
    weight = 20, cost = 0,
}
M.PURSE = sm.id.item('merchants_purse')

-- A few stock things for levels 15 to 25 that no quest gives or asks for, until the shops in the park have their
-- shelves: whoever stocks those puts their own good_shelf here. It's asked as a wagon dies, and says what that one
-- had on board, as a list of item numbers.
local FOR_NOW = {
    1169,  -- two-headed pike
    1361,  -- platinum greatsword
    686,   -- ebony kris
    1229,  -- runed longbow
    727,   -- witchwood breastplate
    733,   -- spiked gauntlets
    728,   -- silverwood plate corselet
    752,   -- black silk robes
    1228,  -- dark hood
}
function M.good_shelf(_) return FOR_NOW end

local spilled = sm.event { name = 'wagon_spilled' }

local function spill(m)
    local map, room, left, out = m.map, m.room, { table.unpack(M.good_shelf(m)) }, {}
    for _ = 1, math.min(#left, math.random(1, 3)) do
        local item = table.remove(left, math.random(#left))
        if m:drop(item) then out[#out + 1] = item end
    end
    if #out > 0 then
        sm.room.tell(map, room, 'Crates burst on the ground, and not everything that comes out of them is on fire.')
    end
    burning.light(map, room)
    dbg.log('events', 'trade_caravan', 'info', 'wagon burns at %d/%d, %d things spilled', map, room, #out)
    spilled(map, room, out)
end

local merchant = {}
for _, kind in ipairs(people.MERCHANTS) do merchant[kind] = true end

function M.fall(m)
    if m.number == people.WAGON then
        spill(m)
    elseif merchant[m.number] then
        m:drop(M.PURSE)
    elseif m.number == people.GUARD and math.random(100) <= M.GEAR_PCT then
        for _, what in ipairs { 'sword', 'mail' } do m:drop(people.GEAR[what]) end
    end
end

-- the game runs it for every death: a player's kill, a monster's with nobody there, a fire's
sm.on('monster_loot', function(m) M.fall(m) end)

local NAMES = { purse = true, ['merchant\'s purse'] = true, ['merchants purse'] = true }

sm.command {
    word = 'use',
    run = function(p, _, rest)
        local what = (rest or ''):lower():gsub('%s+', ' '):match('^%s*(.-)%s*$')
        if not NAMES[what] or p:take(M.PURSE, 1) == 0 then return false end
        local gold = math.random(M.LEAST_GOLD, M.MOST_GOLD)
        p:tell(('You give up on the knots, and cut it open. There are %d gold in it.'):format(gold))
        p:say_room(p.name .. ' cuts open a purse, and counts what\'s in it.')
        p:give { gold = gold }
    end,
}

return M
