-- What the city's bosses do besides hitting (design/monsters.md, "The bosses' tricks"). Each is seen coming, in a line
-- or two of its own, and each is easier to answer with company.
--
-- A trick runs on its room's tick, each combat round, from when the boss is first hurt until it's whole again or dead.

local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.royal_city.zone')
for _, f in ipairs{ 'gate', 'market', 'docks', 'crafts', 'warrens', 'temple', 'scholars', 'heights', 'palace', 'below' } do
    sm.require('packs.royal_city.monsters.' .. f)
end

local M = {}

-- ---------------------------------------------------------------- what tricks are made of

local function say(f, text, colour, except) sm.room.tell(zone.map, f.room, text, colour or 'yellow', except and { except = except } or nil) end
local function here(f) return sm.room.players(zone.map, f.room) end
local function left(m) return 100 * m.hp // m.maxhp end

-- who in the room can still stand
local function standing(f)
    local out = {}
    for _, p in ipairs(here(f)) do if p.hp and p.hp > 0 then out[#out + 1] = p end end
    return out
end

local function pick(f)
    local who = standing(f)
    return #who > 0 and who[math.random(#who)] or nil
end

local function in_room(f, p) return p.name ~= nil and p.map == zone.map and p.room == f.room end

-- `n` of a kind come into the room, for whoever's fighting
local function call_in(f, kind, n, arrive)
    say(f, arrive)
    for _ = 1, n do
        local m = sm.room.spawn(zone.map, f.room, { monster = sm.id.monster(kind), crowd = true, no_delay = true })
        local p = pick(f)
        if m and p then m:anger(p) end
    end
end

-- once each time the boss's health falls past one of `marks`
local function past(f, m, marks)
    f.marks = f.marks or {}
    for _, at in ipairs(marks) do
        if left(m) <= at and not f.marks[at] then f.marks[at] = true; return at end
    end
end

-- Takes hold of somebody, and hurts them each round till the rest have done `break_pct` of the boss's health.
local function hold(f, m, o)
    local h = f.held
    if h then
        local p = h.p
        h.rounds = h.rounds + 1
        if h.hp - m.hp >= m.maxhp * o.break_pct // 100 or h.rounds > o.rounds or not in_room(f, p) then
            f.held, f.next = nil, f.round + o.every
            if p.name then say(f, o.free:format(p.name), 'green', p); p:tell(o.you_free, 'green') end
            return
        end
        local dealt = p:damage{ amount = o.damage, element = o.element }
        p:tell(o.you:format(dealt), 'red')
        return
    end
    if f.round < (f.next or o.first or 4) then return end
    local p = pick(f)
    if not p then return end
    f.held = { p = p, hp = m.hp, rounds = 0 }
    p:tell(o.you_caught, 'red')
    say(f, o.caught:format(p.name), nil, p)
end

-- Gives warning, and `wait` rounds later hurts everybody who's still there.
local function burst(f, o)
    if f.burst and f.round >= f.burst then
        f.burst, f.next_burst = nil, f.round + o.every
        say(f, o.now, 'red')
        for _, p in ipairs(standing(f)) do p:damage{ amount = o.damage, element = o.element } end
    elseif not f.burst and f.round >= (f.next_burst or o.first or 4) then
        f.burst = f.round + (o.wait or 2)
        say(f, o.warn)
    end
end

-- ---------------------------------------------------------------- one for each

local T = {}

function T.hob_strake(f, m)
    if past(f, m, { 50, 25 }) then
        call_in(f, 'tollman', 2, 'Black Hob Strake puts the tin whistle to his lips. Boots come running, from the back.')
    end
end

function T.factor_mould(f)
    burst(f, { first = 4, every = 8, damage = 95, warn = 'Factor Mould takes hold of a rope by the bin. Up in the dark, a hatch creaks.',
        now = 'The hatch drops open, and a ton of wheat comes down on the floor of the counting room!' })
end

function T.old_chain(f, m)
    hold(f, m, { every = 7, rounds = 5, break_pct = 5, damage = 50,
        caught = 'Old Chain has %s round the waist, and goes over the edge with them!', you_caught = 'A coil goes round your waist, and you\'re under the water!',
        you = 'The river goes into you, black and cold, for %d damage!', free = 'Old Chain slackens, and %s comes up, choking.',
        you_free = 'The coil goes slack. You get an arm over the edge of the stone.' })
end

function T.masters_piece(f)
    burst(f, { first = 5, every = 8, damage = 140, element = 'fire', warn = 'The seams of the Master\'s Piece go from red to white. It stands very still.',
        now = 'The valves open all together, and the casting pit is full of live steam!' })
end

function T.jack_halter(f, m)
    hold(f, m, { every = 7, rounds = 5, break_pct = 5, damage = 62,
        caught = 'Jack Halter\'s noose drops over the head of %s, and he throws the end across the beam!', you_caught = 'A rope drops over your head. Your feet leave the boards!',
        you = 'You swing, and it bites for %d damage!', free = 'Jack Halter has to let go of the rope, and %s comes down in a heap.',
        you_free = 'The rope runs loose, and you drop.' })
end

-- He prays, and is healed, unless he's hurt enough while he's at it.
function T.almoner_crewe(f, m)
    if f.prayer then
        if f.round < f.prayer.till then return end
        if f.prayer.hp - m.hp >= m.maxhp * 4 // 100 then
            say(f, 'The Almoner loses his place, and says something that isn\'t in the prayer book.', 'green')
        else
            m:heal(m.maxhp * 9 // 100)
            say(f, 'The Almoner says "Amen." His cuts have closed.', 'red')
        end
        f.prayer, f.next = nil, f.round + 6
    elseif f.round >= (f.next or 4) and left(m) < 95 then
        f.prayer = { hp = m.hp, till = f.round + 2 }
        say(f, 'The Almoner puts his pink hands together, and shuts his eyes, and begins to pray for himself.')
    end
end

-- It takes a name. It's safe again when anybody says it (the SAY command, below).
function T.the_unnamed(f)
    local n = f.name
    if n then
        if not in_room(f, n.p) then f.name = nil
        elseif n.said then
            say(f, 'The Unnamed lets go of a name as if it were hot.', 'green')
            f.name, f.next = nil, f.round + 6
        elseif f.round >= n.till then
            n.p:tell('You can\'t think who you are. It\'s like a step that isn\'t there.', 'red')
            n.p:damage(175)
            f.name, f.next = nil, f.round + 6
        end
    elseif f.round >= (f.next or 4) then
        local p = pick(f)
        if not p then return end
        f.name = { p = p, till = f.round + 3 }
        p:tell('The Unnamed whispers your name. You hear it, and then you can\'t remember what it was.', 'yellow')
        say(f, ('The Unnamed whispers, and you find you\'ve forgotten the name of the one who\'s standing next to you. It began with %s.')
            :format(p.name:sub(1, 1)), nil, p)
    end
end

-- It calls for somebody, who must be out of the room when it comes to file them.
function T.the_index(f)
    local n = f.name
    if n then
        if not in_room(f, n.p) then
            say(f, 'The Index shuts a drawer on nothing. NOT ON SHELF, says a card.', 'green')
            f.name, f.next = nil, f.round + 6
        elseif f.round >= n.till then
            say(f, ('The Index finds %s, and files them.'):format(n.p.name), 'red', n.p)
            n.p:tell('A brass hand has you by the collar. You\'re put in a drawer, and it\'s shut, and it\'s opened again.', 'red')
            n.p:damage(185)
            f.name, f.next = nil, f.round + 6
        end
    elseif f.round >= (f.next or 4) then
        local p = pick(f)
        if not p then return end
        f.name = { p = p, till = f.round + 3 }
        say(f, ('A bell rings. "%s," reads the Index. "OVERDUE."'):format(p.name:upper()))
    end
end

function T.maud_verrel(f, m)
    if f.mask and f.round < f.next then return end
    f.mask, f.next = f.mask == 'gold' and 'silver' or 'gold', f.round + 5
    if f.mask == 'gold' then
        m:set_bonus{ ac = 45 }
        say(f, 'Lady Verrel turns, and it\'s the gold mask that comes round. Light slides off her, and so does everything else with an edge.')
    else
        m:set_bonus{ ac = -15, damage_pct = 30 }
        say(f, 'Lady Verrel turns, and it\'s the silver mask that comes round. It isn\'t smiling. She drops her guard, and comes on.')
    end
end

-- Pieces come off her. Any still in the room a while later crawl back in.
function T.mother_suet(f, m)
    if past(f, m, { 85, 70, 55, 40, 25, 10 }) then
        call_in(f, 'suet_ghast', 1, 'A piece of Mother Suet slides off, and lies there, and gets up.')
        f.back = f.back or f.round + 6
    end
    if f.back and f.round >= f.back then
        f.back = nil
        local n = 0
        for _, g in ipairs(sm.room.monsters(zone.map, f.room)) do
            if g.number == sm.id.monster('suet_ghast') then g:despawn('back into Mother Suet'); n = n + 1 end
        end
        if n > 0 then
            m:heal(n * m.maxhp * 7 // 100)
            say(f, 'What came off Mother Suet crawls back up her, and in. The cuts fill.', 'red')
        end
    end
end

function T.chancellor_thane(f, m)
    local at = past(f, m, { 75, 50, 25 })
    if at == 75 then
        call_in(f, 'cellar_guard', 2, '"I shouldn\'t have to do this myself," says the Chancellor. Two masks turn, in the dark behind him.')
    elseif at == 50 then
        call_in(f, 'sealed_dead', 2, 'The Chancellor snaps his fingers. Two of the messengers get up off their bench, and come in.')
    elseif at == 25 then
        m:set_bonus{ damage_pct = 25, accuracy = 5 }
        say(f, '"He\'d have opened it," says the Chancellor, quite loudly. "He\'d have opened it, and let them all see!" He takes the sword in both hands.', 'red')
    end
    if left(m) <= 50 then
        f.held, f.next_burst = nil, f.next_burst or f.round + 2
        burst(f, { every = 8, damage = 120, element = 'fire',
            warn = 'The Chancellor holds up his shut hand. Red wax begins to run between the fingers.', now = 'The Chancellor opens his hand. Burning wax goes over the whole room!' })
    else
        hold(f, m, { every = 7, rounds = 4, break_pct = 3, damage = 60,
            caught = 'The Chancellor shuts his gauntlet on the wrist of %s, and it goes on shutting.', you_caught = 'The Chancellor shuts his gauntlet on your wrist. "Now, now," he says.',
            you = 'The gauntlet closes a little more, for %d damage!', free = 'The Chancellor has to let go of %s to guard himself.', you_free = 'You pull your wrist free.' })
    end
end

function T.king_aldric(f, m)
    if past(f, m, { 98, 50 }) then
        call_in(f, 'kings_lion', 2, 'A door bangs open. Two old men in white plate come through it, side by side, without a word.')
    end
end

local ROOMS = { hob_strake = 'toll_house', factor_mould = 'counting_room', old_chain = 'water_gate', masters_piece = 'casting_pit',
    jack_halter = 'halters_yard', almoner_crewe = 'chapter_house', the_unnamed = 'nameless_vault', the_index = 'index_hall',
    maud_verrel = 'verrel_ballroom', mother_suet = 'great_bend', chancellor_thane = 'chancellors_hall', king_aldric = 'throne' }

-- ---------------------------------------------------------------- the fights going on, by the room

local fights = {}
M.fights = fights

for kind, name in pairs(ROOMS) do
    local room, number = zone:room(name), sm.id.monster(kind)
    sm.room.on('tick', { map = zone.map, rooms = { room } }, function()
        local boss
        for _, m in ipairs(sm.room.monsters(zone.map, room)) do if m.number == number then boss = m; break end end
        local f = fights[room]
        if not boss or boss.hp <= 0 or boss.hp >= boss.maxhp then
            if f and boss and f.mask then boss:set_bonus(nil) end
            fights[room] = nil
            return
        end
        if not f or f.id ~= boss.id then
            f = { id = boss.id, room = room, round = 0, kind = kind }
            fights[room] = f
            dbg.log('royal_city', kind, 'info', 'a fight begins')
        end
        f.round = f.round + 1
        T[kind](f, boss)
    end)
end

-- SAY a name that the Unnamed has taken: it's given back. The words are said as well.
sm.command{ word = 'say', min = 3, run = function(p, words)
    local f = p.map == zone.map and fights[p.room]
    if f and f.name and f.kind == 'the_unnamed' then
        for _, w in ipairs(words) do
            if w:lower():gsub('%p', '') == (f.name.p.name or ''):lower() then f.name.said = true end
        end
    end
    return false
end }

return M
