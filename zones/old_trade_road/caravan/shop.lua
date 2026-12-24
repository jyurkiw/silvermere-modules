-- The shops in the park (design/trade_town.md, section 5). A wagon that has got there is a shop for as long as the
-- caravan stays and one of its merchants is alive: LIST, BUY and LOOK work in its room as they do in any shop. There's
-- one of each thing, bought is gone, and they buy nothing.
--
-- A stock shop is one shelf with one price for each thing, the same for good, so these are the pack's own: each caravan
-- brings something else. No room is changed for it.
--
-- What a wagon has on board is ev.data.wagons[n].goods, a list of item numbers, from the time it leaves the yard. So it
-- outlasts a restart, and what's lost on the road is really lost. A merchant who died on the way sells nothing: of what
-- a wagon set out with, each who's left has 5.
--
-- With four wagons in the park and all eight merchants alive, one of them has a prize (prizes.lua) every other time.
-- Nobody is told.
--
-- Returns { PRIZE_PCT }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local dbg = sm.require('packs.debugger.debugger')
local caravan = sm.require('packs.old_trade_road.caravan.caravan')
local people = sm.require('packs.old_trade_road.caravan.caravan_monsters')
local spill = sm.require('packs.old_trade_road.caravan.spill')
local goods = sm.require('packs.old_trade_road.caravan.goods')
local prizes = sm.require('packs.old_trade_road.caravan.prizes')

local M = {}

M.PRIZE_PCT = 50

local function price(item) return goods.price(item) or prizes.price(item) end

-- ---------------------------------------------------------------- what they have

function caravan.loaded(ev, wagon)
    wagon.goods = goods.draw(wagon.merchants)
    dbg.log('events', ev.id, 'info', 'wagon %d has on board: %s', wagon.n, table.concat(wagon.goods, ' '))
end

function caravan.opened(ev)
    for _, there in ipairs(ev.data.park) do
        local wagon = ev.data.wagons[there.n]
        -- one that a sysop put in the park has nothing yet
        wagon.goods = table.move(wagon.goods or goods.draw(wagon.merchants), 1, #there.merchants * goods.EACH, 1, {})
    end
    if ev.data.all_merchants and math.random(100) <= M.PRIZE_PCT then
        local n, item = math.random(#ev.data.wagons), prizes.LIST[math.random(#prizes.LIST)]
        local list = ev.data.wagons[n].goods
        table.insert(list, math.random(#list + 1), item)
        dbg.log('events', ev.id, 'info', 'wagon %d has a prize: %s', n, sm.item(item).name)
    end
end

-- What a burning wagon may spill is what it has left off the Good shelf.
local whole_shelf = spill.good_shelf

function spill.good_shelf(m)
    local ev = events.running('trade_caravan')
    for _, band in ipairs(ev and ev:bands('wagon') or {}) do
        local wagon = ev.data.wagons[band.data.wagon]
        for _, other in ipairs(wagon and wagon.goods and band:monsters() or {}) do
            if other.id == m.id then
                local out = {}
                for _, n in ipairs(wagon.goods) do
                    if goods.is_good(n) then out[#out + 1] = n end
                end
                return out
            end
        end
    end
    return whole_shelf(m)
end

-- ---------------------------------------------------------------- the counter

local MERCHANT = {}
for _, kind in ipairs(people.MERCHANTS) do MERCHANT[kind] = true end

-- the wagon that's open where the player is, and a merchant of it
local function open_at(p)
    local ev = events.running('trade_caravan')
    if not ev or ev.stage ~= 'park' then return end
    for _, there in ipairs(ev.data.park or {}) do
        if there.map == p.map and there.room == p.room then
            local wagon, merchant
            for _, m in ipairs(sm.room.monsters(p.map, p.room)) do
                wagon = wagon or m.number == people.WAGON
                merchant = merchant or MERCHANT[m.number] and m
            end
            if wagon and merchant then return ev.data.wagons[there.n], merchant end
        end
    end
end

local function is_open(p) return open_at(p) ~= nil end

-- as the game matches what's typed: the start of the name, from any of its words on
local function fits(typed, name)
    return (' ' .. (name or ''):lower()):find(' ' .. typed, 1, true) ~= nil
end

local function tidy(text) return ((text or ''):lower():gsub('%s+', ' '):match('^%s*(.-)%s*$')) end

-- where in the list what's typed is; nil and the names of all that fit if that isn't one
local function find(list, typed)
    local at, names = nil, {}
    for i, n in ipairs(list) do
        local name = sm.item(n).name
        if name:lower() == typed then return i end
        if fits(typed, name) then at, names[#names + 1] = i, name end
    end
    if #names == 1 then return at end
    return nil, names
end

local function which(p, names)
    p:tell('Please be more specific.  You could have meant any of these:', 'red')
    for _, name in ipairs(names) do p:tell('-- ' .. name) end
end

sm.command {
    word = 'list', min = 3, allow = is_open,
    run = function(p, words)
        if #words > 0 then return false end
        local list = open_at(p).goods
        if #list == 0 then
            p:tell('"All gone," says the merchant, who can\'t quite believe it either.')
            return
        end
        p:tell('The following items are for sale here:')
        p:tell('')
        p:tell('Item                          Quantity    Price')
        p:tell(('-'):rep(54))
        for _, n in ipairs(list) do
            p:tell(('%-29.29s %-8d %5d platinum pieces%s'):format(sm.item(n).name, 1, price(n),
                p:can_use(n) and '' or ' (You can\'t use)'))
        end
    end,
}

local function buy(p, _, rest)
    local typed = tidy(rest)
    if typed == '' then return false end
    local list = open_at(p).goods
    local at, names = find(list, typed)
    if not at then
        if #names > 0 then return which(p, names) end
        p:tell(('"I haven\'t got any %s," says the merchant. "LIST. It\'s all there."'):format(typed))
        return
    end
    local item = list[at]
    local name = sm.item(item).name
    local paid, coins = p:take { platinum = price(item) }
    if not paid then
        p:tell(('You cannot afford %s.'):format(name))
        return
    end
    table.remove(list, at)
    p:say_room(('You see %s buy a %s.'):format(p.name, name))
    p:tell(('You just bought %s for %s.'):format(name, coins))
    if p:give(item) == 'floor' then p:tell('You can\'t carry it as well, so it\'s on the ground in front of you.') end
    dbg.log('events', 'trade_caravan', 'info', '%s buys %s for %d platinum', p.name, name, price(item))
end

-- as the game's own: ORDER is another word for BUY
sm.command { word = 'buy', min = 2, allow = is_open, run = buy }
sm.command { word = 'order', min = 3, allow = is_open, run = buy }

-- Whether anything else the player could mean goes by that name: LOOK is for those first, as in a stock shop.
local function something_else(p, typed)
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do
        if fits(typed, m.name) then return true end
    end
    for _, other in ipairs(sm.room.players(p.map, p.room)) do
        if fits(typed, other.name) then return true end
    end
    for _, n in ipairs(p:carries()) do
        if fits(typed, sm.item(n).name) then return true end
    end
    return false
end

local DIRECTIONS = {}
for _, d in ipairs { 'north', 'south', 'east', 'west', 'northeast', 'northwest', 'southeast', 'southwest', 'up', 'down',
                     'ne', 'nw', 'se', 'sw' } do DIRECTIONS[d] = true end

sm.command {
    word = 'look', min = 1, allow = is_open,
    run = function(p, _, rest)
        local typed = tidy(rest):gsub('^at ', '')
        -- one or two letters are a way to look, not a thing
        if #typed < 3 or DIRECTIONS[typed] or something_else(p, typed) then return false end
        local list = open_at(p).goods
        local at, names = find(list, typed)
        if at then
            p:look_at(list[at])
        elseif #names > 0 then
            which(p, names)
        else
            return false
        end
    end,
}

-- On the road they say they sell nothing; here they do.
sm.command {
    word = 'greet', min = 2, allow = is_open,
    run = function(p, _, rest)
        local _, merchant = open_at(p)
        local typed = tidy(rest)
        if typed == '' or not fits(typed, merchant.name) then return false end
        p:tell('"We got here," says the merchant. "LIST. It\'s one of each, and I don\'t buy. I\'ve carried enough."')
    end,
}

return M
