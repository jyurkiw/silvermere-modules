-- The fight on the Western Bridge (design/forde_quest.md): ASK ENGINEER DANGER on Old Forde's
-- quest, and 2 to 4 orc rogues come down from the north.
--
-- - There's one fight at a time. Whoever is on the quest and in the room when it's won has won it.
-- - The engineer and two archers are made if the squad hasn't got them.
-- - The orcs share themselves among the engineer, the players and the archers. An orc that goes
--   for the engineer gets an archer in front of him instead, while there's one.
-- - An archer killed is replaced 9 to 12 seconds later.
-- - It's lost, and can be asked for again, if the engineer dies, if nobody is on the bridge for
--   half a minute, or after ten minutes. A restart in the middle clears it away.
--
-- The attackers are known by their own ids: other orc rogues wander up from the orc hole. Their
-- ids are saved, so a restart can clear them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local answers = sm.require('packs.old_trade_road.answers')
local forde = sm.require('packs.old_trade_road.forde_quest')
local supplies = sm.require('packs.old_trade_road.supplies')

local M = {}

M.ORC = 6                       -- the stock orc rogue, the slums' and the orc hole's
M.ORCS_MIN, M.ORCS_MAX = 2, 4   -- read at each fight, so a test can set them
M.ARCHERS = 2
M.WAIT_MIN, M.WAIT_MAX = 9, 12  -- seconds until a fallen archer's place is filled
local EMPTY_TICKS = 10          -- medium ticks with nobody on the bridge before it's over
local LONGEST = 10 * 60         -- seconds

local ENGINEER = sm.id.monster('royal_army_engineer')
local ARCHER = sm.id.monster('old_trade_road_monsters:royal_army_archer')
local SQUAD = {
    [ENGINEER] = true,
    [ARCHER] = true,
    [sm.id.monster('old_trade_road_monsters:royal_army_soldier')] = true,
    [sm.id.monster('old_trade_road_monsters:royal_army_witchunter')] = true,
}

local MAP = forde.MAP
local BRIDGE            -- once the rooms are defined
local arriving          -- the arrival line of the monster being made
local fight             -- nil, or the fight going on:
-- orcs = { id, ... } living, in the order they came; lost = some went without being killed;
-- aim = [orc id] = a player's name; guard = [orc id] = the archer in front of it;
-- due = { time, ... } archers to come; added = { id, ... } archers made; engineer_added;
-- since = when it began; empty = medium ticks with nobody there

-- ---------------------------------------------------------------- who is there

-- the squad on the bridge: the engineer (or nil), the archers, everyone, without the dead
local function squad()
    local engineer, archers, all = nil, {}, {}
    for _, m in ipairs(sm.room.monsters(MAP, BRIDGE)) do
        if SQUAD[m.number] and m.hp > 0 then
            all[#all + 1] = m
            if m.number == ENGINEER then engineer = m end
            if m.number == ARCHER then archers[#archers + 1] = m end
        end
    end
    return engineer, archers, all
end

local function living_players()
    local out = {}
    for _, p in ipairs(sm.room.players(MAP, BRIDGE)) do
        if p.hp > 0 then out[#out + 1] = p end
    end
    return out
end

-- a line to everyone on the bridge. Each is told in turn: p:tell clears a waiting prompt first,
-- which these lines, coming in the middle of a fight, need
local function tell_all(text, colour)
    for _, p in ipairs(sm.room.players(MAP, BRIDGE)) do
        if colour then p:tell(text, colour) else p:tell(text) end
    end
end

local function index_of(list, v)
    for i, x in ipairs(list) do
        if x == v then return i end
    end
end

local function save()
    if not fight then
        sm.saved_world().bridge_fight = nil
        return
    end
    sm.saved_world().bridge_fight = {
        orcs = { table.unpack(fight.orcs) }, added = { table.unpack(fight.added) },
        engineer_added = fight.engineer_added or nil,
    }
end

local function make(number, line)
    supplies.let_in, arriving = true, line
    local m = sm.room.spawn(MAP, BRIDGE, { monster = number, no_delay = true, crowd = true })
    supplies.let_in, arriving = false, nil
    return m
end

local function new_archer(line)
    local m = make(ARCHER, line)
    if m then fight.added[#fight.added + 1] = m.id end
    return m
end

-- ---------------------------------------------------------------- who fights whom

local WANTS = { 'engineer', 'player', 'archer', 'player' }

local function set_on(m, target)
    local now = m:target()
    if not now or now.id ~= target.id then m:attack(target, { wild = true }) end
end

local function direct()
    local engineer, archers, all = squad()
    local players = living_players()
    local foes, taken = {}, 0
    for i, id in ipairs(fight.orcs) do
        local orc = sm.monster(id)
        if orc and orc.map == MAP and orc.room == BRIDGE then
            foes[#foes + 1] = orc
            local want = WANTS[(i - 1) % #WANTS + 1]
            if want == 'player' and #players == 0 then want = 'engineer' end
            if want == 'archer' and #archers == 0 then want = 'engineer' end
            fight.aim[id] = nil
            if want == 'player' then
                taken = taken + 1
                fight.aim[id] = players[(taken - 1) % #players + 1].name
                orc:stop()
            elseif want == 'archer' then
                set_on(orc, archers[#archers])
            elseif engineer then
                local guard = archers[1]
                if guard then
                    if fight.guard[id] ~= guard.id then
                        fight.guard[id] = guard.id
                        tell_all(('The %s jumps in front of the engineer and takes on the %s!')
                            :format(guard.name, orc.name), 'yellow')
                    end
                    set_on(orc, guard)
                else
                    set_on(orc, engineer)
                end
            end
        end
    end
    if #foes == 0 then return end
    local n = 0
    for _, m in ipairs(all) do
        -- the engineer only fights back at what reaches him
        if m.number ~= ENGINEER and not m:target() then
            n = n + 1
            m:attack(foes[(n - 1) % #foes + 1], { wild = true })
        end
    end
end

-- ---------------------------------------------------------------- the end of it

-- The archers made for a fight go once the bridge has more than the camp can feed; so does a
-- soldier, when the engineer was made for it. A place is left for an engineer who's missing.
local function stand_down(added, engineer_added)
    local engineer, _, all = squad()
    local most = supplies.squad() - (engineer and 0 or 1)
    local count = #all
    local function send(m)
        tell_all(('The %s heads back down the road.'):format(m.name))
        m:despawn('the fight on the bridge is over')
        count = count - 1
    end
    for _, id in ipairs(added) do
        local m = count > most and sm.monster(id)
        if m and m.number == ARCHER and m.hp > 0 then send(m) end
    end
    if engineer_added and engineer then
        for _, m in ipairs(all) do
            if count <= most then break end
            if m.number ~= ENGINEER and index_of(added, m.id) == nil then send(m) end
        end
    end
end

local function clear(orcs, added, engineer_added)
    for _, id in ipairs(orcs) do
        local orc = sm.monster(id)
        if orc and orc.number == M.ORC then orc:despawn('the fight on the bridge is over') end
    end
    stand_down(added, engineer_added)
end

local function over()
    local f = fight
    fight = nil
    clear(f.orcs, f.added, f.engineer_added)
    save()
end

local function lose()
    tell_all('The orcs break off, and run away north.', 'yellow')
    over()
end

local function win()
    if not squad() then return lose() end
    tell_all('The engineer says, "That was close! This needs to be reported back to command!"')
    for _, p in ipairs(sm.room.players(MAP, BRIDGE)) do
        if forde.stage(p) == 'asked' then
            forde.won(p)
            p:tell('Word from the bridge: the orcs are seen off. Ask the engineer about COMMAND.', 'yellow')
        end
    end
    over()
end

local function settle()
    if #fight.orcs > 0 then return end
    if fight.lost then lose() else win() end
end

-- ---------------------------------------------------------------- the start

local function start()
    fight = { orcs = {}, aim = {}, guard = {}, due = {}, added = {}, since = sm.now(), empty = 0 }
    local engineer, archers = squad()
    if not engineer then
        fight.engineer_added = make(ENGINEER, 'Up from under the bridge scrambles %s.') ~= nil
    end
    for _ = #archers + 1, M.ARCHERS do
        new_archer('Up from the south runs %s, bow in hand.')
    end
    for _ = 1, math.random(M.ORCS_MIN, M.ORCS_MAX) do
        local orc = make(M.ORC, 'Charging in from the north: %s!')
        if orc then fight.orcs[#fight.orcs + 1] = orc.id end
    end
    if #fight.orcs == 0 or not squad() then
        return lose()
    end
    save()
    tell_all('War cries go up to the north of the bridge!', 'red')
    direct()
end

answers.set('engineer_danger', function(p)
    local stage = forde.stage(p)
    if stage == 'asked' and (p.map ~= MAP or p.room ~= BRIDGE) then
        p:tell('"All right? Ask me back on the bridge, where I can see what\'s coming."')
    elseif stage == 'won' then
        p:tell('"We\'re all right, thanks to you. Ask me about COMMAND."')
    elseif stage ~= 'asked' then
        p:tell('"Danger? Rotten planks, mostly. Mind your step."')
    elseif fight then
        p:tell('"Do I look all right? Help us!"')
    else
        p:tell('"All right? The mage corps came back over this bridge in pieces, and whatever did it..." '
            .. 'He breaks off. "Oh, no."')
        start()
    end
end)

-- ---------------------------------------------------------------- his greeting

-- whether `text` is what a player would call a monster named `name`: the start of it, or of it
-- from any of its words on ('engineer', 'royal army eng')
local function called(name, text)
    name = name:lower()
    if name:sub(1, #text) == text then return true end
    for at in name:gmatch(' ()') do
        if name:sub(at, at + #text - 1) == text then return true end
    end
    return false
end

-- whether `text` means the engineer in p's room, and nobody else there ('royal' could be an archer)
local function means_engineer(p, text)
    if #text < 3 then return false end
    text = text:lower()
    local found = false
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do
        if called(m.name, text) then
            if m.number ~= ENGINEER then return false end
            found = true
        end
    end
    return found
end

-- On the quest, GREET ENGINEER and ASK ENGINEER say what to ask him about next. The game's own
-- greeting can't change with the player, so this answers in its place.
local function greet(p, name)
    local stage = forde.stage(p)
    if (stage ~= 'asked' and stage ~= 'won') or not means_engineer(p, name) then return false end
    if stage == 'asked' and fight and p.map == MAP and p.room == BRIDGE then
        p:tell('"Do I look all right? Help us!"')
    elseif stage == 'asked' then
        p:tell('The engineer keeps glancing up the road to the north. "You\'re not here about the planks, '
            .. 'are you? It\'s the DANGER you want to ask about."')
    elseif forde.has(p, forde.EMBLEM) then
        p:tell('"Still here?" says the engineer. "Get that emblem to the commander, in the royal army '
            .. 'encampment. SHOW it to her."')
    else
        p:tell('The engineer is still catching his breath. "We held. Somebody has to tell COMMAND about '
            .. 'this."')
    end
end

sm.command { word = 'greet', min = 3, run = function(p, words) return greet(p, table.concat(words, ' ')) end }

sm.command {
    word = 'ask', min = 3,
    run = function(p, words)
        if #words ~= 1 then return false end
        return greet(p, words[1])
    end,
}

-- ---------------------------------------------------------------- while it goes on

sm.on('monster_choice', function(m, p)
    local aim = fight and fight.aim[m.id]
    if aim then return p.name == aim and 1000 or -1000 end
end)

sm.on('monster_loot', function(m)
    if not fight then return end
    local i = index_of(fight.orcs, m.id)
    if i then
        table.remove(fight.orcs, i)
        save()
        return settle()
    end
    if m.map ~= MAP or m.room ~= BRIDGE then return end
    if m.number == ENGINEER then return lose() end
    if m.number == ARCHER then
        fight.due[#fight.due + 1] = sm.now() + math.random(M.WAIT_MIN, M.WAIT_MAX)
    end
end)

local function arrivals()
    for i = #fight.due, 1, -1 do
        if sm.now() >= fight.due[i] then
            table.remove(fight.due, i)
            new_archer('Up from the south runs %s to take the fallen archer\'s place!')
            save()
        end
    end
end

sm.on('round_tick', function()
    if not fight then return end
    arrivals()
    direct()
end)

sm.on('medium_tick', function()
    if not fight then
        -- left by a restart in the middle of a fight
        local left = sm.saved_world().bridge_fight
        if left then
            clear(left.orcs or {}, left.added or {}, left.engineer_added)
            save()
        end
        return
    end
    for i = #fight.orcs, 1, -1 do
        if not sm.monster(fight.orcs[i]) then
            table.remove(fight.orcs, i)
            fight.lost = true
        end
    end
    fight.empty = #living_players() == 0 and fight.empty + 1 or 0
    if fight.empty >= EMPTY_TICKS or sm.now() - fight.since >= LONGEST then return lose() end
    arrivals()
    settle()
end)

-- what a restart does to the fight: only the saved ids are left (for the tests)
function M.forget() fight = nil end

function M.ready()
    BRIDGE = sm.id.room('western_bridge', MAP)
    sm.room.on('before_spawn', { map = MAP, rooms = { BRIDGE } }, function(ctx)
        if arriving then ctx.arrive = arriving end
    end)
    -- nobody in the fight walks off the bridge
    for _, dir in ipairs({ 'north', 'south' }) do
        sm.exit.on('before_pass', { map = MAP, room = BRIDGE, dir = dir }, function(_, who)
            if fight and who and who.class == nil
                    and (index_of(fight.orcs, who.id) or SQUAD[who.number]) then
                return false
            end
        end)
    end
end

return M
