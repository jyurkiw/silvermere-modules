-- What the fells' bosses do besides hitting (design/monsters.md, "The bosses' tricks"). Each is seen coming, in a line of its own, and there's
-- a word that answers it. Nobody is told the word. It's in the line, or somebody in the zone has said it.
--
-- A trick runs on its room's tick, each combat round, from when the boss is first hurt until it's whole again or dead.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local realm = sm.require('packs.realm.realm')
local zone = sm.require('packs.high_fells.zone')
for _, a in ipairs{ 'b_gorge', 'd_heather', 'e_steadings', 'f_circles', 'g_tarn', 'h_cliffs', 'i_hold', 'j_mines', 'k_kings_hall' } do sm.require('packs.high_fells.areas.' .. a) end

local M = {}
local fights = {}
M.fights = fights

-- ---------------------------------------------------------------- what tricks are made of

local function say(f, text, colour, except) sm.room.tell(zone.map, f.room, text, colour or 'yellow', except and { except = except } or nil) end
local function left(m) return 100 * m.hp // m.maxhp end
local function in_room(f, p) return p.name ~= nil and p.map == zone.map and p.room == f.room end

-- who in the room can still stand
local function standing(f)
    local out = {}
    for _, p in ipairs(sm.room.players(zone.map, f.room)) do if p.hp and p.hp > 0 then out[#out + 1] = p end end
    return out
end

local function pick(f)
    local who = standing(f)
    return #who > 0 and who[math.random(#who)] or nil
end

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

-- Warns, and `wait` rounds later hits whoever hasn't said the word. `one` picks a single player, who's told `you`; the rest see `warn`.
-- `f.answer` is what the words go to; one trick of these at a time.
local function warned(f, o)
    local a = f.answer
    if a and a.o == o then
        if f.round < a.at then return end
        f.answer, f.next = nil, f.round + o.every
        for _, p in ipairs(o.one and { a.p } or standing(f)) do
            if in_room(f, p) and p.hp > 0 then
                if a.said[p.id] then p:tell(o.safe, 'green')
                else
                    local dealt = p:damage{ amount = o.damage, element = o.element }
                    p:tell(o.hit:format(dealt or o.damage), 'red')
                    if o.after then o.after(f, p) end
                end
            end
        end
        return true
    elseif not a and f.round >= (f.next or o.first or 4) then
        local p = o.one and pick(f) or nil
        if o.one and not p then return end
        f.answer = { o = o, p = p, at = f.round + (o.wait or 2), said = {}, words = o.words }
        if p then
            p:tell(o.you, 'yellow')
            say(f, o.warn:format(p.name), nil, p)
        else
            say(f, o.warn)
        end
    end
end

-- Has hold of somebody, and hurts them each round till the rest have done `break_pct` of its health, or they've said the word `times` times.
local function hold(f, m, o)
    local h = f.held
    if h then
        local p = h.p
        h.rounds = h.rounds + 1
        if (o.break_pct and h.hp - m.hp >= m.maxhp * o.break_pct // 100) or h.rounds > o.rounds or h.said >= (o.times or 1) or not in_room(f, p) then
            f.held, f.next = nil, f.round + o.every
            if p.name then say(f, o.free:format(p.name), 'green', p); p:tell(o.you_free, 'green') end
            return
        end
        local dealt = p:damage{ amount = o.damage, element = o.element }
        p:tell(o.you:format(dealt or o.damage), 'red')
        return
    end
    if f.round < (f.next or o.first or 4) then return end
    local p = pick(f)
    if not p then return end
    f.held = { p = p, hp = m.hp, rounds = 0, said = 0, words = o.words, saying = o.saying }
    p:tell(o.caught_you, 'red')
    say(f, o.caught:format(p.name), nil, p)
end

-- ---------------------------------------------------------------- one for each

local T = {}

local ROOF = { every = 7, damage = 110, words = { dive = true, swim = true }, warn = 'Old Underneath gets both arms round the church door, and lifts the whole roof off over his head. The water in the pool goes very still, and very deep.',
    safe = 'You go under. It all lands on the water over you, and the water minds, and you don\'t.', hit = 'The roof comes down on you, wagons, door and tree, for %d damage!' }
function T.under_toll(f) warned(f, ROOF) end

local ALIGHT = { every = 6, rounds = 6, damage = 34, element = 'fire', words = { roll = true }, saying = 'You throw yourself down in the ash, and roll.',
    caught = 'Ashmane shakes itself, and %s is on fire!', caught_you = 'Ashmane shakes itself, and your coat\'s caught. You\'re on fire, all down the back!', you = 'You burn, for %d damage!',
    free = '%s isn\'t on fire any more.', you_free = 'You\'re out. You smoke a bit.' }
function T.ashmane(f, m)
    if past(f, m, { 75, 50, 25 }) then call_in(f, 'high_fells_monsters:fell_wolf', 2, 'Ashmane puts its head up and howls, and the howl has smoke in it. Two grey shapes come in over the ash.') end
    hold(f, m, ALIGHT)
end

local PRESSED = { every = 7, rounds = 6, times = 2, break_pct = 5, damage = 48, words = { wriggle = true, squirm = true, struggle = true }, saying = 'You wriggle. You come out by about an inch, on the side with the drain.',
    caught = 'Mother Thrum picks %s up by the collar. "FLAT," she says, and puts them in the press!', caught_you = 'Mother Thrum puts you in the cheese press. It\'s all whey, underneath, and slippery. The screw starts to turn!',
    you = 'The press comes down another turn, for %d damage!', free = '%s shoots out of the side of the press, like a pip.', you_free = 'You shoot out sideways, and across the floor, on your front.' }
function T.mother_thrum(f, m) hold(f, m, PRESSED) end

local COUNTED = { every = 7, damage = 135, words = { still = true, freeze = true, stand = true, stop = true }, warn = 'You blink, and the Thirteenth\'s nearer. You didn\'t see it come. It doesn\'t come when nobody\'s moving.',
    safe = 'You stand like a stone. It looks at you for a good while. You\'d swear that it was counting. It goes by.', hit = 'You moved. It\'s suddenly where you are, for %d damage!' }
function T.the_thirteenth(f) warned(f, COUNTED) end

local KICK = { every = 7, one = true, damage = 95, words = { hold = true, hang = true, grab = true, cling = true }, warn = 'Hask swings back his boot, and it\'s %s that he\'s looking at.',
    you = 'Hask swings back his boot, and it\'s you that he\'s looking at. There\'s nothing behind you but air, and a stake in the turf with a rope on.', safe = 'The boot goes in, and you go out over the edge as far as your arms, and back.',
    hit = 'The boot takes you in the middle, for %d damage, and the edge goes by underneath!',
    after = function(f, p)
        if p.hp <= 0 or p.map ~= zone.map then return end
        say(f, p.name .. ' goes over the edge. It\'s a good while before there\'s a noise.', 'red', p)
        sm.room.move(zone.map, zone:room('bone_fall'), p)
        p:tell('You go down past three ledges and a surprised bird, and land on the bones. It\'s what they\'re for.', 'red')
    end }
function T.hask(f) warned(f, KICK) end

local WORD = { every = 9, wait = 3, damage = 165, words = {}, warn = 'Kettil grounds his axe, and holds up one stone hand. "HALT," he says. It\'s like a mill starting. "THE WORD."',
    safe = 'Kettil lowers his hand. "Pass, friend," he says, and he looks round for his stool. For a moment there he\'s very nearly awake.', hit = '"NOT PAST ME," says Kettil. The axe comes round for %d damage!' }
function T.warden_kettil(f, m)
    if f.easy and f.round >= f.easy then f.easy = nil; m:set_bonus(nil) end
    local a = f.answer
    if warned(f, WORD) and a and next(a.said) then
        m:set_bonus{ damage_pct = -50, ac = -25 }
        f.easy = f.round + 4
    end
end

function T.lamp_eater(f, m)
    if f.dark then
        for _, p in ipairs(standing(f)) do p:damage{ amount = 22, element = 'cold' } end
        if f.round - f.dark == 3 then say(f, 'It\'s cold, in the dark, and it\'s getting colder. Somewhere on you there\'s a tinderbox.') end
    elseif f.round >= (f.next or 3) then
        f.dark = f.round
        m:set_bonus{ ac = 45, damage_pct = 20 }
        say(f, 'The Lamp-Eater breathes in. Every light in the room leans over, and goes out, like a row of people sitting down.', 'red')
    elseif f.lit and f.round >= f.lit then
        f.lit = nil
        m:set_bonus(nil)
    end
end

local STAMP = { every = 8, damage = 185, words = { brace = true, jump = true }, warn = 'King Skarn lifts one foot, right up to his chin. All down the hall the giants take hold of their plates.',
    safe = 'The floor jumps, and you go up with it, and come down on your feet.', hit = 'King Skarn stamps! The floor hits you from underneath, for %d damage!' }
function T.king_skarn(f, m)
    if f.seat then
        if f.seat.pulls >= 3 then
            f.seat = nil
            m:set_bonus{ ac = -30, damage_pct = 15 }
            f.up = f.round + 6
            say(f, 'The white stone shoots out from under his heels, and the king goes over backwards, with the chair, and the crown comes off and goes bowling away down the hall.', 'green')
        else
            m:heal(m.maxhp * 3 // 100)
            say(f, 'King Skarn sits with his feet up on the white stone, and it does him good. You can see him getting better. He has a chop.', 'red')
        end
        return
    end
    if f.up and f.round >= f.up then f.up = nil; m:set_bonus(left(m) <= 25 and { damage_pct = 20 } or nil) end
    local at = past(f, m, { 75, 50, 25 })
    if at == 75 then call_in(f, 'high_fells_monsters:kings_man', 2, '"Do I have to do EVERYTHING?" says King Skarn. Two king\'s men get up from the end of the table, still chewing.')
    elseif at == 50 then
        f.seat, f.answer = { pulls = 0, by = {} }, nil
        say(f, '"A king," says Skarn, "doesn\'t get UP for this." He drops into his chair of doors, and puts both boots up on the white stone. It\'s on a bit of a slope. It\'s got a good edge to it, to get your fingers under.')
        return
    elseif at == 25 then
        m:set_bonus{ damage_pct = 20 }
        say(f, '"It was MINE!" says King Skarn. "He was only SITTING there!" He throws a table.', 'red')
    end
    warned(f, STAMP)
end

local BREATH = { every = 5, element = 'fire', damage = 290, words = { duck = true, lie = true, dive = true, drop = true }, warn = 'Scathe breathes in. It goes on and on. The steam all goes the one way, and it\'s towards her, and between her teeth it\'s white.',
    safe = 'You lie down flat in the hot shallows and think about something small. The sky goes white. It goes by.', hit = 'It isn\'t like fire. It\'s like noon, all at once, for %d damage!' }
local TAIL = { every = 5, damage = 200, words = { jump = true, leap = true }, warn = 'Behind you there\'s a long wet noise. It\'s her tail, coming round the edge of the tarn, at about the height of your knees.',
    safe = 'You go up, and it goes under, red, for what seems like a week.', hit = 'The tail takes your legs from under you, for %d damage!' }
local WINGS = { every = 5, damage = 120, words = { hold = true, grab = true, cling = true, hang = true }, warn = 'Scathe opens her wings. There\'s no more sky. She brings them back, slowly. The big grey pebble\'s the only thing on the shore that isn\'t sliding.',
    safe = 'You\'ve both arms round the stone. Your hat goes. Your feet go, straight out. The stone stays.', hit = 'The wind picks you up like a leaf, for %d damage!',
    after = function(_, p)
        if p.hp <= 0 or p.map ~= zone.map then return end
        sm.room.move(zone.map, zone:room('warm_beck'), p)
        p:tell('You come down a long way off, in primroses.', 'red')
    end }
local TURNS = { BREATH, TAIL, BREATH, WINGS }
function T.scathe(f, m)
    if past(f, m, { 50 }) then
        m:set_bonus{ damage_pct = 15 }
        say(f, 'Scathe stands up. You hadn\'t understood that she was lying down.', 'red')
    end
    f.turn = f.turn or 1
    if warned(f, TURNS[f.turn]) then f.turn = f.turn % #TURNS + 1 end
end

local ROOMS = { under_toll = 'ninth_stone', ashmane = 'ashmanes_ring', mother_thrum = 'the_dairy', the_thirteenth = 'thirteenth_ring', hask = 'hasks_camp',
    warden_kettil = 'kettils_watch', lamp_eater = 'lamp_eaters_hall', king_skarn = 'skarns_throne', scathe = 'the_warm_tarn' }

-- ---------------------------------------------------------------- the fights going on, by the room

for kind, name in pairs(ROOMS) do
    local room, number = zone:room(name), sm.id.monster(kind)
    sm.room.on('tick', { map = zone.map, rooms = { room } }, function()
        local boss
        for _, m in ipairs(sm.room.monsters(zone.map, room)) do if m.number == number then boss = m; break end end
        local f = fights[room]
        if not boss or boss.hp <= 0 or boss.hp >= boss.maxhp then
            if f and boss then boss:set_bonus(nil) end
            fights[room] = nil
            return
        end
        if not f or f.id ~= boss.id then
            f = { id = boss.id, room = room, round = 0, kind = kind }
            fights[room] = f
            dbg.log('high_fells', kind, 'info', 'a fight begins')
        end
        f.round = f.round + 1
        T[kind](f, boss)
    end)
end

-- ---------------------------------------------------------------- the words

local function answers(p, word)
    local f = p.map == zone.map and fights[p.room]
    if not f then return false end
    local a, h = f.answer, f.held
    if a and a.words[word] and (not a.p or a.p.id == p.id) then
        if not a.said[p.id] then a.said[p.id] = true; p:tell('You\'re ready for it.') end
        return true
    end
    if h and h.words and h.words[word] and h.p.id == p.id then
        h.said = h.said + 1
        p:tell(h.saying)
        return true
    end
    return false
end

local listened = {}
for _, trick in ipairs{ ROOF, ALIGHT, PRESSED, COUNTED, KICK, STAMP, BREATH, TAIL, WINGS } do
    for word in pairs(trick.words) do
        if not listened[word] then
            listened[word] = true
            sm.command{ word = word, min = #word, run = function(p) if not answers(p, word) then return false end end }
        end
    end
end

-- SAY the day's word to Kettil. The guardroom slate has it. The words are said as well.
sm.command{ word = 'say', min = 3, run = function(p, words)
    local f = p.map == zone.map and fights[p.room]
    if f and f.kind == 'warden_kettil' and f.answer then
        for _, w in ipairs(words) do if w:lower():gsub('%p', '') == 'treacle' then f.answer.said[p.id] = true end end
    end
    return false
end }

-- LIGHT anything, in the Lamp-Eater's dark.
sm.command{ word = 'light', min = 5, run = function(p)
    local f = p.map == zone.map and fights[p.room]
    if not f or f.kind ~= 'lamp_eater' or not f.dark then return false end
    local m = sm.monster(f.id)
    if not m then return false end
    f.dark, f.next, f.lit = nil, f.round + 7, f.round + 4
    m:set_bonus{ ac = -30 }
    p:tell('You strike a light, right in front of it. It\'s a very small one. It\'s like a shout in a church.', 'green')
    p:say_room(p.name .. ' strikes a light.')
    say(f, 'The Lamp-Eater goes back from it, all along its edges. For a moment you can see what it\'s been standing on, and it\'s lamps.', 'green')
end }

-- PULL the stone out from under King Skarn: once each a round, three pulls in all.
for _, word in ipairs{ 'pull', 'heave' } do
    sm.command{ word = word, min = 4, run = function(p)
        local f = p.map == zone.map and fights[p.room]
        if not f or not f.seat then return false end
        if f.seat.by[p.id] == f.round then return p:tell('You haven\'t got your breath back.') end
        f.seat.by[p.id], f.seat.pulls = f.round, f.seat.pulls + 1
        p:tell('You get your fingers under the edge of the stone, and heave. It shifts!')
        p:say_room(p.name .. ' heaves at the white stone, and it shifts!')
    end }
end

-- ---------------------------------------------------------------- whoever was there when she fell

sm.on('monster_loot', function(m, killer)
    if m.number ~= sm.id.monster('scathe') or not killer then return end
    for _, p in ipairs(killer:group()) do
        if p.map == m.map and p.room == m.room then
            realm.mark(p, 'high_fells:scathe')
            p:tell('It begins to rain on the tarn. It hasn\'t rained here for a very long time. Somewhere down the hill a lark goes up, and it doesn\'t stop.', 'cyan')
        end
    end
end)

return M
