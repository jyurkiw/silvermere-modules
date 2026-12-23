-- Captain Janus's black horse emblems: a standing bounty, taken once and never finished.
--
--   * The emblem: the black horse the orc tribes march under (Janus's HORSE answer). A
--     monster the orc hole spawned (orc_hole_1, old_trade_road.lua) drops one 10% of the time
--     when a player kills it, wherever it is by then. The hole's monsters are stock ones, the
--     slums' orcs among them, so the drop goes by the room the monster came from
--     (m.spawn_room), not by its kind: a slum orc killed in the slums never drops one.
--     The tribes' own warriors, on the goatpath and wherever else they get to, drop them too.
--   * ASK JANUS EMBLEMS takes the bounty, and QUESTS lists it from then on.
--   * TURN IN EMBLEMS, in the command tent with Janus there, hands him every emblem the player
--     carries, for 10 silver (a gold crown) each, paid in one go. Turning in takes the bounty
--     too, for a player who never asked.
--
-- The clause is named in Janus's answers (monsters/captain_janus.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')

local head = sm.require('packs.old_trade_road.janus_head')
local spoils = sm.require('packs.old_trade_road.raid.spoils')

local M = {}

M.KEY = 'janusemb'
M.MAP = sm.id.map('old_trade_road')
M.CAPTAIN_JANUS = sm.require('packs.old_trade_road.monsters.captain_janus')
M.EMBLEM = sm.id.item('black_horse_emblem')
-- the percent chance a kill drops one: read at each kill, so a test can set it
M.DROP_PCT = 10
-- what Janus pays for each, in gold crowns (10 silver)
M.GOLD_EACH = 1

-- the kinds that wear one wherever they are
M.WEARERS = {
    [sm.require('packs.old_trade_road.monsters.half_orc_mercenary')] = true,
    [sm.require('packs.old_trade_road.monsters.goblin_stalker')] = true,
}
for _, file in ipairs({ 'tribe_fighters', 'tribe_casters' }) do
    for _, number in pairs(sm.require('packs.old_trade_road.monsters.' .. file)) do M.WEARERS[number] = true end
end

-- room numbers on the road's map, by the names the pack's files give them
local function room(name) return sm.id.room(name, M.MAP) end

sm.define.item {
    id = 'black_horse_emblem', like = 486,  -- a plain thing to carry, as a hide is
    name = 'black horse emblem',
    desc = {
        'A rough disc of beaten iron, the size of a palm, with a rearing black horse',
        'daubed across its face in pitch. A leather thong runs through a hole punched',
        'near its rim. The orc tribes wear them as a badge.',
    },
    weight = 1, cost = 0,
}

quests.define {
    key = M.KEY,
    name = "Captain Janus's black horse emblems",
    short_name = 'Black horse emblems',
    description = 'Captain Janus pays 10 silver for every black horse emblem taken from the '
        .. 'orc hole\'s raiders. Bring them to his command tent and TURN IN EMBLEMS.',
}

-- the drop: by where the monster came from, not where it died
sm.on('monster_loot', function(m, killer)
    if killer == nil then return end
    local from_hole = m.map == M.MAP and m.spawn_room == room('orc_hole_1')
    if not from_hole and not M.WEARERS[m.number] then return end
    if math.random(100) <= M.DROP_PCT then m:drop(M.EMBLEM) end
end)

local ABOUT = '"Every one of those raiders wears a black horse emblem. Bring me as many as you '
    .. 'can get, and I\'ll pay ten silver apiece. The orc hole up the road is '
    .. 'crawling with them. When you\'ve got some, TURN IN EMBLEMS here."'

-- Starts the bounty for p if they're not on it, saying so.
local function take_bounty(p)
    if quests.state(p, M.KEY) == nil then
        quests.start(p, M.KEY)
        p:tell("Quest started: Captain Janus's black horse emblems. Type QUESTS to see it.",
            'yellow')
    end
end

-- EMBLEMS: takes the bounty, or says it again.
sm.clause('old_trade_road_janus_emblems', function(p)
    p:tell(ABOUT)
    take_bounty(p)
end)

-- Whether Janus is in the room, alive.
local function janus_here(map, rm)
    for _, m in ipairs(sm.room.monsters(map, rm)) do
        if m.number == M.CAPTAIN_JANUS then return true end
    end
    return false
end

-- TURN IN EMBLEMS (TURN IN EMBLEM too), in the command tent; TURN IN HEAD, which is janus_head.lua's; and TURN IN
-- BANNER, which is raid/spoils.lua's.
sm.command {
    word = 'turn', min = 4,
    allow = function(p) return p.map == M.MAP and p.room == room('command_tent') end,
    run = function(p, words, rest)
        local what = (rest or ''):lower():gsub('%s+', ' '):match('^%s*(.-)%s*$')
        local is_head = what == 'in head'
        local is_banner = what == 'in banner' or what == 'in black horse banner'
        if not is_head and not is_banner and what ~= 'in emblems' and what ~= 'in emblem' then return false end
        if not janus_here(p.map, p.room) then
            p:tell('There\'s nobody here to take them.')
            return
        end
        if is_head then return head.turn_in(p) end
        if is_banner then return spoils.turn_in_banner(p, 'Captain Janus') end
        local n = p:take(M.EMBLEM, 1000)
        if n == 0 then
            p:tell('"You\'ve no emblems on you, citizen," Janus says. "Come back when you do."')
            return
        end
        take_bounty(p)
        local gold = n * M.GOLD_EACH
        local plural = n == 1 and 'emblem' or 'emblems'
        p:tell('You hand Captain Janus ' .. n .. ' black horse ' .. plural .. '.')
        p:say_room(p.name .. ' hands Captain Janus a fistful of iron emblems.')
        if p:give{ gold = gold } == 'floor' then
            p:tell('Janus counts out ' .. gold .. ' gold. You can\'t carry it all, and the rest '
                .. 'falls at your feet.', 'yellow')
        else
            p:tell('Janus counts out ' .. gold .. ' gold and hands it over.', 'yellow')
        end
        local data = quests.data(p, M.KEY) or {}
        data.turned_in = (data.turned_in or 0) + n
        quests.set_data(p, M.KEY, data)
    end,
}

return M
