-- Old Forde's quest, "Word from the bridge" (design/forde_quest.md), and the knighting after it.
--
--   1. ASK FORDE ERRAND takes it.
--   2. ASK ENGINEER DANGER on the Western Bridge, and see the orcs off (bridge_fight.lua).
--   3. ASK ENGINEER COMMAND: he gives the bloodied horse emblem.
--   4. SHOW EMBLEM to the captain in the Command Pavilion: 1000 experience.
--   5. ASK CAPTAIN SERVICE, then ACCEPT THE HONOR: the knightly cloak (knightly_cloak.lua).
--
-- It also defines that file's quest, "Ask Old Forde". The answers of Old Forde, the
-- engineer and the captain (their JSON files in monsters/) come here by way of answers.lua.
--
-- Returns { KEY, ASK_KEY, EMBLEM, CLOAK, quests, stage(p), won(p), has(p, item),
-- here(map, room, number), ready() }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local answers = sm.require('packs.old_trade_road.answers')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')

local M = {}

M.quests = quests
M.KEY = 'fbridge'
M.ASK_KEY = 'askforde'
M.EXP = 1000
M.GREATCLOAK = 56  -- the stock greatcloak

M.FORDE = sm.id.monster('old_forde')
M.CAPTAIN = sm.require('packs.old_trade_road.monsters.camp_people').CAPTAIN
M.MAP = sm.id.map('old_trade_road')
M.EMBLEM = sm.id.item('bloodied_horse_emblem')
M.CLOAK = sm.id.item('knightly_cloak')

sm.define.item {
    id = 'bloodied_horse_emblem', like = 486,  -- a plain thing to carry, as a hide is
    name = 'bloodied horse emblem',
    desc = {
        'A disc of beaten iron with a rearing black horse daubed on it in pitch.',
        'Blood has dried over half of it, and the thong that held it is snapped.',
    },
    weight = 1, cost = 0,
}

sm.define.item {
    id = 'knightly_cloak', like = M.GREATCLOAK,
    name = 'knightly cloak',
    desc = {
        'A heavy greatcloak of good wool, dyed a deep red from hood to hem. The',
        'king\'s emblem is sealed on the collar, for a knight of the realm.',
    },
    cost = 0,
}

quests.define {
    key = M.KEY,
    name = 'Word from the bridge',
    description = 'The battle mage corps was beaten back. Old Forde wants to know the engineer on the '
        .. 'Western Bridge is all right: ask him about DANGER. What comes of it goes to the commander, '
        .. 'the captain in the Command Pavilion of the royal army\'s camp.',
}

quests.define {
    key = M.ASK_KEY,
    name = 'Ask Old Forde',
    description = 'A bull came at you over everything else. Old Forde, at the warmage camp, might have '
        .. 'something to say about that.',
}

-- 'won': the orcs seen off; 'done': the emblem shown. nil before the quest.
function M.stage(p)
    local state = quests.state(p, M.KEY)
    if state == nil then return nil end
    if state == 'complete' then return 'done' end
    return (quests.data(p, M.KEY) or {}).won and 'won' or 'asked'
end

local function note(p, key)
    local data = quests.data(p, M.KEY) or {}
    data[key] = true
    quests.set_data(p, M.KEY, data)
end

function M.won(p) note(p, 'won') end

-- carried or worn
function M.has(p, item)
    for _, n in ipairs(p:carries()) do
        if n == item then return true end
    end
    local at = sm.item(item).worn
    return at ~= nil and at ~= 'Nowhere' and p:wearing(at) == item
end

function M.here(map, room, number)
    for _, m in ipairs(sm.room.monsters(map, room)) do
        if m.number == number then return true end
    end
    return false
end

-- ---------------------------------------------------------------- Old Forde

local ERRAND = '"Battle mage corps got pushed back, and beaten pretty bad," says Forde. "There\'s an '
    .. 'engineer working on the Western BRIDGE, right in the way of whatever did it. Get up there and ask '
    .. 'him about DANGER. See they\'re all right."'

answers.set('forde_errand', function(p)
    local stage = M.stage(p)
    if stage == nil then
        quests.start(p, M.KEY)
        p:tell(ERRAND)
        p:tell('Quest started: Word from the bridge. Type QUESTS to see it.', 'yellow')
    elseif stage == 'asked' then
        p:tell(ERRAND)
    elseif stage == 'won' then
        p:tell('"They made it? Good. That wants telling to the commander, not to me. Ask that engineer '
            .. 'about COMMAND."')
    else
        p:tell('"Ya already did it, and did fine. Go on, git."')
    end
end)

-- ---------------------------------------------------------------- the engineer

local TAKE = '"Take this to the commander in the royal army encampment," he says.'

answers.set('engineer_command', function(p)
    local stage = M.stage(p)
    if stage == 'asked' then
        p:tell('"Command? There\'s nothing to tell them yet. If it\'s DANGER you mean, ask me that."')
    elseif stage == 'won' then
        if M.has(p, M.EMBLEM) then
            p:tell('"You\'ve got it already. The commander, in the royal army encampment. Show it to her."')
            return
        end
        p:tell('The engineer pulls an iron badge out of the mess on the planks. "Off one of them. Look '
            .. 'at that horse."')
        p:tell(TAKE)
        if p:give(M.EMBLEM) == 'floor' then
            p:tell('He gives you a bloodied horse emblem. You can\'t carry it, and it falls at your feet.',
                'yellow')
        else
            p:tell('He gives you a bloodied horse emblem.', 'yellow')
        end
    else
        p:tell('"Command\'s up the road at the royal army\'s camp. I just send them lists of timber."')
    end
end)

-- ---------------------------------------------------------------- the commander

local PAVILION  -- the Command Pavilion, once the rooms are defined

-- whether p stands before the captain in her own tent
local function before_her(p)
    return p.map == M.MAP and p.room == PAVILION and M.here(p.map, p.room, M.CAPTAIN)
end

local OFFER = '"I want to make you an honorary knight of the realm," she says, "if you ACCEPT THE HONOR."'

-- She gives a cloak: at the knighting, and to any knight without one after that. It's worth
-- nothing, so the nightly cleanup takes the ones left lying about.
local function give_cloak(p)
    if p:give(M.CLOAK) == 'floor' then
        p:tell('She holds out a knightly cloak. You can\'t carry it, and it falls at your feet.', 'yellow')
    else
        p:tell('She gives you a knightly cloak.', 'yellow')
    end
end

answers.set('captain_service', function(p)
    local data = M.stage(p) == 'done' and quests.data(p, M.KEY)
    if not data or p.room ~= PAVILION then
        p:tell('"Of service? Everybody in this camp is of service. Show me what you\'re worth first."')
    elseif data.knighted then
        if M.has(p, M.CLOAK) then
            p:tell('"You\'re a knight of the realm already," she says. "And you have the cloak to show for it."')
        else
            p:tell('"You\'re a knight of the realm already," she says. "Where\'s your cloak? Try to keep hold of '
                .. 'this one."')
            give_cloak(p)
        end
    else
        note(p, 'offered')
        p:tell(OFFER)
    end
end)

local SHOWN = { ['emblem'] = true, ['horse emblem'] = true, ['bloodied emblem'] = true,
    ['bloodied horse emblem'] = true }

sm.command {
    word = 'show', min = 4,
    allow = function(p) return p.map == M.MAP and p.room == PAVILION end,
    run = function(p, words)
        local what = table.concat(words, ' '):lower()
        what = what:gsub('^captain ', ''):gsub('^commander ', '')
        if not SHOWN[what] or not before_her(p) then return false end
        local stage = M.stage(p)
        if stage ~= 'asked' and stage ~= 'won' then return false end
        local has = M.has(p, M.EMBLEM)
        if stage == 'asked' then
            if not has then return false end
            p:tell('"And where did you come by that?" says the commander. "Not at my bridge."')
            return
        end
        if not has then
            p:tell('You\'ve no bloodied horse emblem to show. The engineer on the bridge may have another: '
                .. 'ask him about COMMAND.')
            return
        end
        p:take(M.EMBLEM, 1)
        quests.finish(p, M.KEY)
        p:tell('The commander takes the emblem and turns it over, and is quiet a long while.')
        p:say_room(p.name .. ' shows the captain a bloodied iron badge.')
        p:tell('"On my bridge," she says. "You did well to bring this. Do you wish to be of SERVICE?"')
        p:tell('Quest complete: Word from the bridge.', 'yellow')
        p:add_exp(M.EXP)
    end,
}

local HONOR = { ['the honor'] = true, ['honor'] = true, ['the honour'] = true, ['honour'] = true }

sm.command {
    word = 'accept', min = 6,
    allow = function(p) return p.map == M.MAP and p.room == PAVILION end,
    run = function(p, words)
        if not HONOR[table.concat(words, ' '):lower()] or not before_her(p) then return false end
        local data = M.stage(p) == 'done' and quests.data(p, M.KEY)
        if not data or not data.offered then return false end
        if data.knighted then
            p:tell('"Once is all there is," says the commander.')
            return
        end
        note(p, 'knighted')
        p:tell('The commander draws her sword and touches it to each of your shoulders. "Rise, knight of '
            .. 'the realm."')
        p:say_room(p.name .. ' is made a knight of the realm.')
        give_cloak(p)
    end,
}

function M.ready()
    PAVILION = sm.id.room('army_camp_pavilion', M.MAP)
end

return M
