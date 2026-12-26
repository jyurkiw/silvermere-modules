-- The ghostly girl's quest (design/ghost_quest.md): Olgam's family brought back together, a step at a time.
--
--   1. ten of the zombies the two grown-ups' bedrooms make: her mother's bones
--   2. a zombie and a wight behind the beam in the hay loft: her brother's
--   3. something trodden into the mud of the pasture: her father's
--   4. the giant poison toads of the pond, one in twelve or so: her sister's
--   5. the pit in the middle of the maze, and six stalks of defiled corn (maze/corn.lua): her own
--
-- ASK GIRL HELP takes it, and says the present step again. TURN IN BONES beside her (or ASK GIRL BONES) ends a
-- step and begins the next. Each step is a quest of its own in the tracker. What counts for one counts for
-- everybody of their party in the room who is on that step, and bones lost can be had again.
--
-- Returns { KEYS, BONES, EXP, NEED, GIRL, step(p), father_at }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')
local corn = sm.require('packs.old_trade_road.maze.corn')

local M = {}

M.KEYS = { 'girlmama', 'girltobi', 'girlpapa', 'girlposy', 'girlself' }
M.EXP = { 500, 750, 750, 1000, 5000 }
M.NEED = 6            -- stalks of corn, one for each of them
M.TOAD_PCT = 8        -- the chance that a poison toad is the one
M.GIRL = sm.require('packs.old_trade_road.monsters.ghostly_girl')

local TOAD = sm.require('packs.old_trade_road.monsters.giant_poison_toad')
local WAR_SHAMAN = sm.require('packs.old_trade_road.monsters.goblin_war_shaman').WAR_SHAMAN
local RAVENS = sm.require('packs.old_trade_road.monsters.murder_of_ravens')
local ZOMBIE, WIGHT = 12, 17   -- stock

local MAP = sm.id.map('old_trade_road')
local function room(name) return sm.id.room(name, MAP) end

local HER_ROOM = room('olgam_cornfield_maze_0_0')
local BEDROOMS = { [room('olgam_farmstead_farmhouse_master_bedroom')] = true,
    [room('olgam_farmstead_farmhouse_older_boys_room')] = true }
local HIDING_PLACE = room('olgam_farmstead_loft_2_0')
local GRINDSTONE = room('olgam_farmstead_barn_4_0')
local PIT = room('olgam_cornfield_pit')
local TOADS = {}
for _, cell in ipairs(sm.require('packs.old_trade_road.farm.pond').TOADS) do
    TOADS[room(('olgam_pond_%d_%d'):format(cell:match('(%d+),(%d+)')))] = true
end

-- ---------------------------------------------------------------- the bones

M.BONES = {}
for i, b in ipairs({
    { 'mothers_bones', 'mother\'s bones', 'Wrapped in an apron. There\'s flour in the pocket still.' },
    { 'brothers_bones', 'brother\'s bones', 'Wrapped in half a blanket, with a candle stub.' },
    { 'fathers_bones', 'father\'s bones', 'There isn\'t a whole one among them. They fill one boot.' },
    { 'sisters_bones', 'sister\'s bones', 'Very small, and very clean.' },
    { 'girls_bones', 'girl\'s bones', 'Wrapped in a nightgown. They hardly weigh a thing.' },
}) do
    M.BONES[i] = sm.id.item(b[1])
    sm.define.item { id = b[1], like = 486, name = b[2], desc = { b[3] }, weight = 10, cost = 0 }
end

local function count(p, item)
    local n = 0
    for _, i in ipairs(p:carries()) do
        if i == item then n = n + 1 end
    end
    return n
end

-- ---------------------------------------------------------------- the steps

-- everybody of the player's party who is in the room with them
local function party(p)
    local out = {}
    for _, o in ipairs(p:group()) do
        if o.map == p.map and o.room == p.room then out[#out + 1] = o end
    end
    return out
end

-- a zombie of the bedrooms counts wherever it's killed
local function of_the_bedrooms(m) return m.number == ZOMBIE and m.map == MAP and BEDROOMS[m.spawn_room] == true end

local SERIES = 'The girl in the corn'
local QUESTS = {
    { 'The bedrooms', 'The ghostly girl\'s mother is one of the dead in the farmhouse\'s bedrooms, and they won\'t '
        .. 'lie down. Lay ten of them to rest, and bring the girl her mother\'s bones.' },
    { 'The hay loft', 'Her brother hid in the hay loft, behind a beam. Bring the girl his bones.' },
    { 'The pasture', 'Her father ran out to the cows. Look for what the bull has left of him in the pasture.' },
    { 'The pond', 'A giant poison toad of the goblins\' swallowed her sister. Kill them in the pond until you '
        .. 'have the right one.' },
    { 'The middle of the corn', 'The girl herself lies in the pit under the middle of the maze. The knife in the '
        .. 'Bull opens the thorns. Bring her bones, and six stalks of defiled corn cut with a sickle.' },
}
for i, q in ipairs(QUESTS) do
    quests.define {
        key = M.KEYS[i], name = q[1], description = q[2], series = SERIES, step = i,
        credit = i == 1 and function(m, killer)
            return killer and of_the_bedrooms(m) and party(killer) or {}
        end or nil,
        objectives = i == 1 and { { id = 'zombies', kind = 'kill', count = 10, monsters = { ZOMBIE },
            text = 'The dead of the bedrooms laid to rest' } } or nil,
    }
end

-- the step a player is on: 1 to 5, 6 when she's at rest, nil before the first
function M.step(p)
    for i, key in ipairs(M.KEYS) do
        if quests.state(p, key) == 'active' then return i end
    end
    if quests.state(p, M.KEYS[#M.KEYS]) == 'complete' then return #M.KEYS + 1 end
end

-- on the step, and without its bones
local function looks_for(p, i) return M.step(p) == i and count(p, M.BONES[i]) == 0 end

local function take_up(p, i, line)
    p:tell(line, 'yellow')
    if p:give(M.BONES[i]) == 'floor' then
        p:tell('You can\'t carry them, and they fall at your feet.', 'yellow')
    end
end

-- ---------------------------------------------------------------- what she says

local TELLS = {
    { '"Mama first. She\'s in the bedrooms, with Granny and the hands who ran in to help. They won\'t lie down," '
        .. 'she says. "You\'ll have to make them. There\'s ten, I think."' },
    { '"Tobin next. He\'s my big brother, he\'s nineteen. He was up in the barn loft with the miller\'s '
        .. 'daughter. He\'s got a place there behind a beam. Mama and Papa didn\'t approve."',
        'She thinks about that. "Not that it matters now."' },
    { '"Papa ran out to the cows, and he didn\'t come back in. He\'s in the pasture somewhere. Look low down. The '
        .. 'old bull doesn\'t mind where he puts his feet."' },
    { '"Posy hid in the pond. She was the best at hiding. But the goblins have toads, the slimy ones with the '
        .. 'teeth, and one of them ate her up, boots and all. I don\'t know which."' },
    { '"Now there\'s only me. I\'m down the hole in the middle of the corn. There\'s a door made of thorns, and '
        .. 'you need the goblins\' knife to open it." She giggles. "It\'s in the bull\'s butt."',
        '"And bring six stalks of the bad corn, the tall ones. Mama always put a corn doll in with somebody, so '
        .. 'they wouldn\'t be lonely. You need a sickle. If you haven\'t got one, Papa\'s rusty one is in the '
        .. 'barn, by the grindstone."',
        'She stops smiling. "It drips, though. He can see where you\'ve been."' },
}
local THANKS = {
    '"Mama," says the girl, and holds out her arms. The bones go somewhere you can\'t see.',
    'The girl takes the blanket and tucks it in. "I won\'t tell," she says to it.',
    'The girl hugs the boot. "He smells of cows. He always does."',
    '"Found you," says the girl.',
    'The girl\'s fingers go too fast to follow, and there are six dolls of black corn on the grass. "Mama. Papa. '
        .. 'Tobin. Posy. Biscuit. He was our dog." She holds the last one a while. "And me."',
}
local AT_REST = 'The girl is curled up in the grass with a row of corn dolls beside her. She doesn\'t look up. She '
    .. 'looks asleep.'

-- The rusty sickle by the grindstone: there from the start, and again when somebody takes the last step, unless
-- it was put there a moment ago and nobody has picked anything up since. A script can't look at a floor, so now
-- and then there are two; the nightly cleanup takes them. A bird brings it, and is gone.
local sickle_at
local bringing = false

local function lay_sickle()
    if sickle_at and sm.now() - sickle_at < 600 then return end
    bringing = true
    local bird = sm.room.spawn(MAP, GRINDSTONE, { monster = RAVENS, no_delay = true, crowd = true })
    bringing = false
    if not bird then return end
    if bird:drop(corn.SICKLE) then sickle_at = sm.now() end
    bird:despawn('it brought the sickle')
end

sm.room.on('before_spawn', { map = MAP, rooms = { GRINDSTONE } }, function(ctx)
    if bringing then ctx.arrive = 'A rusty sickle slides off the grindstone and clatters on the boards.' end
end)

local function tell_step(p, i)
    if i == #M.KEYS then lay_sickle() end
    for _, line in ipairs(TELLS[i]) do p:tell(line) end
end

local function begin(p, i)
    quests.start(p, M.KEYS[i])
    tell_step(p, i)
    p:tell(('Quest started: %s. Type QUESTS to see it.'):format(QUESTS[i][1]), 'yellow')
end

sm.clause('old_trade_road_girl_help', function(p)
    local i = M.step(p)
    if i == nil then return begin(p, 1) end
    if i > #M.KEYS then return p:tell(AT_REST) end
    tell_step(p, i)
end)

local function turn_in(p)
    local i = M.step(p)
    if i == nil then return p:tell('"You haven\'t got anybody," says the girl. "Will you HELP me?"') end
    if i > #M.KEYS then return p:tell(AT_REST) end
    if count(p, M.BONES[i]) == 0 then
        p:tell('"You haven\'t got them," says the girl.')
        return tell_step(p, i)
    end
    if i == #M.KEYS then
        local stalks = count(p, corn.CORN)
        if stalks < M.NEED then
            return p:tell(('"That\'s me," says the girl. "But I need six stalks of the bad corn, and you\'ve got %s."')
                :format(stalks == 0 and 'none' or stalks))
        end
        p:take(corn.CORN, M.NEED)
    end
    p:take(M.BONES[i], 1)
    quests.finish(p, M.KEYS[i])
    p:tell(THANKS[i])
    p:tell(('Quest complete: %s.'):format(QUESTS[i][1]), 'yellow')
    p:add_exp(M.EXP[i])
    if i < #M.KEYS then return begin(p, i + 1) end
    p:tell('"Goodnight," she says.')
    p:say_room('For a moment there are six people standing at the edge of the corn, and a dog.')
end

sm.clause('old_trade_road_girl_bones', turn_in)

local function she_is_here(p)
    for _, m in ipairs(sm.room.monsters(p.map, p.room)) do
        if m.number == M.GIRL then return true end
    end
    return false
end

local GIVES = { ['in bones'] = true, ['in remains'] = true, ['in corpse'] = true, ['in corn'] = true }
sm.command {
    word = 'turn', min = 4,
    allow = function(p) return p.map == MAP and p.room == HER_ROOM end,
    run = function(p, words)
        if not GIVES[table.concat(words, ' '):lower()] or not she_is_here(p) then return false end
        turn_in(p)
    end,
}

-- once she's at rest, she says no more to them
sm.command {
    word = 'greet', min = 3,
    allow = function(p) return p.map == MAP and p.room == HER_ROOM end,
    run = function(p, words)
        local name = table.concat(words, ' '):lower()
        if name ~= 'girl' and name ~= 'ghost' and name ~= 'ghostly girl' then return false end
        if M.step(p) ~= #M.KEYS + 1 or not she_is_here(p) then return false end
        p:tell(AT_REST)
    end,
}

-- ---------------------------------------------------------------- the girl herself

local girl_id
local started = false
sm.on('medium_tick', function()
    if not started then
        started = true
        lay_sickle()
    end
    local g = girl_id and sm.monster(girl_id)
    if g and g.number == M.GIRL and g.map == MAP and g.room == HER_ROOM then return end
    girl_id = nil
    for _, m in ipairs(sm.room.monsters(MAP, HER_ROOM)) do
        if m.number == M.GIRL then girl_id = m.id end
    end
    if girl_id then return end
    g = sm.room.spawn(MAP, HER_ROOM, { monster = M.GIRL, no_delay = true, crowd = true })
    girl_id = g and g.id
end)

sm.on('before_attack', function(_, m)
    if m.number == M.GIRL then return 'You can\'t bring yourself to, and it wouldn\'t do anything.' end
end)

-- ---------------------------------------------------------------- the hay loft

local pair            -- { [id] = true }: the two behind the beam who still stand, or nil

local function rouse()
    if pair then
        for id in pairs(pair) do
            if sm.monster(id) then return end
        end
    end
    pair = {}
    for _, kind in ipairs({ ZOMBIE, WIGHT }) do
        local m = sm.room.spawn(MAP, HIDING_PLACE, { monster = kind, no_delay = true, crowd = true })
        if m then pair[m.id] = true end
    end
end

local rousing = false
sm.room.on('before_spawn', { map = MAP, rooms = { HIDING_PLACE } }, function(ctx)
    if rousing then ctx.arrive = 'The blanket behind the beam moves, and %s sits up!' end
end)

sm.room.on('after_enter', { map = MAP, rooms = { HIDING_PLACE }, who = 'player' }, function(_, p)
    if not looks_for(p, 2) then return end
    rousing = true
    rouse()
    rousing = false
end)

-- ---------------------------------------------------------------- those who are killed for it

sm.on('monster_loot', function(m, killer)
    if pair and pair[m.id] then
        pair[m.id] = nil
        if next(pair) == nil then
            pair = nil
            for _, p in ipairs(killer and party(killer) or {}) do
                if looks_for(p, 2) then
                    take_up(p, 2, 'They\'ve come to rest side by side. You take up the brother\'s bones, and leave '
                        .. 'her the blanket.')
                end
            end
        end
    end
    if not killer then return end
    if of_the_bedrooms(m) then
        -- (the tracker has counted this one already)
        for _, p in ipairs(party(killer)) do
            if looks_for(p, 1) and quests.done(p, M.KEYS[1]) then
                take_up(p, 1, 'This one wears an apron. You take up her bones.')
            end
        end
    elseif m.number == TOAD and m.map == MAP and TOADS[m.spawn_room] and math.random(100) <= M.TOAD_PCT then
        for _, p in ipairs(party(killer)) do
            if looks_for(p, 4) then
                take_up(p, 4, 'The toad splits open, and among what comes out are a child\'s bones. You take them up.')
            end
        end
    end
end)

-- ---------------------------------------------------------------- what's lying about

-- where her father is: anywhere but the gate and the bull's own ground, another place every start
do
    local spots = {}
    for x = 0, 11 do
        for y = 0, 7 do
            if not (x == 5 and y == 0) and not (x == 6 and y == 4) then
                spots[#spots + 1] = room(('olgam_bull_yard_%d_%d'):format(x, y))
            end
        end
    end
    M.father_at = spots[math.random(#spots)]
    M.pasture = spots
end

sm.room.on('after_enter', { map = MAP, rooms = M.pasture, who = 'player' }, function(ctx, p)
    if ctx.room.room == M.father_at and looks_for(p, 3) then
        p:tell('A trampled corpse has been trodden into the mud here, boots and all. You could GET CORPSE.', 'yellow')
    end
end)

sm.room.on('after_enter', { map = MAP, rooms = { PIT }, who = 'player' }, function(_, p)
    if looks_for(p, 5) then
        p:tell('The last ring of bones ends in a very small heap, with a nightgown over it. You could GET BONES.',
            'yellow')
    end
end)

local CORPSE = { ['corpse'] = true, ['trampled corpse'] = true, ['bones'] = true, ['remains'] = true,
    ['body'] = true, ['girl\'s bones'] = true, ['father\'s bones'] = true }
local function get(p, words)
    if p.map ~= MAP or p.hp <= 0 then return false end
    local what = table.concat(words, ' '):lower()
    -- (whatever was taken, the sickle may be gone)
    if p.room == GRINDSTONE then sickle_at = nil end
    if not CORPSE[what] then return false end
    if p.room == M.father_at and looks_for(p, 3) then
        return take_up(p, 3, 'You dig what you can out of the mud. It fits in one boot.')
    end
    if p.room == PIT and looks_for(p, 5) then
        for _, m in ipairs(sm.room.monsters(MAP, PIT)) do
            if m.number == WAR_SHAMAN and m.hp > 0 then
                return p:tell('The goblin war-shaman stands between you and the bones.')
            end
        end
        return take_up(p, 5, 'You fold the nightgown round the bones. They hardly weigh a thing.')
    end
    return false
end

for word, min in pairs({ get = 3, take = 4 }) do
    sm.command { word = word, min = min, run = get }
end

return M
