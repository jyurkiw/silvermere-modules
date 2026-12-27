-- The knightly cloak (design/forde_quest.md): a knight's reward, and a joke. It's red, and
-- there are two bulls. Don't spell that out to players anywhere they read before wearing it.
--
-- - With somebody wearing it in his room, a bull drops the goblins, goes for a wearer and
--   leaves everyone else alone. The Bull of the maze still attacks nobody while he staggers.
-- - A blow by or at a bull with it on starts the quest "Ask Old Forde", once.
-- - On that quest, GREET FORDE and ASK FORDE end with a question. ASK FORDE THAT, then
--   HAND FORDE CAPE: a plain greatcloak and 1000 experience for the red one.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local answers = sm.require('packs.old_trade_road.answers')
local forde = sm.require('packs.old_trade_road.forde_quest')
local feuds = sm.require('packs.old_trade_road.goblin_feud')
local bulls = sm.require('packs.old_trade_road.monsters.olgam_bulls')
-- what he says to GREET, as in monsters/warmages/old_forde.json: a change to one goes in both (a test compares them)
local GREETING = 'Old Forde squints up at you from an upturned crate. "Felt my wards on the way in, did you? '
    .. 'Put \'em up myself. Best ENCHANTER around, I am, whatever they tell you. Got an ERRAND for '
    .. 'you, too, if you\'ve a minute."'

local quests = forde.quests
local BULLS = { [bulls.bull] = true, [bulls.drunk_bull] = true }

local M = {}

M.QUESTION = '"So you saw the bull? Why the hell would you wear THAT?"'

local worn_at   -- where a cloak is worn, by the stock greatcloak's record

local function wearing(p)
    worn_at = worn_at or sm.item(forde.CLOAK).worn
    return p:wearing(worn_at) == forde.CLOAK
end

local function wearer(map, room)
    for _, p in ipairs(sm.room.players(map, room)) do
        if p.hp > 0 and wearing(p) then return p end
    end
end

-- ---------------------------------------------------------------- the bulls

feuds.prey = function(b) return wearer(b.map, b.room) end

sm.on('monster_choice', function(m, p)
    if BULLS[m.number] and wearer(m.map, m.room) then return wearing(p) and 1000 or -1000 end
end)

sm.on('monster_may_attack', function(m, p)
    if BULLS[m.number] and wearer(m.map, m.room) and not wearing(p) then return false end
end)

-- a blow's hook can't start a quest: the round's end does
sm.on('hit_roll', function(attacker, defender)
    local bull, p = attacker, defender
    if p.class == nil then bull, p = defender, attacker end
    if p.class ~= nil and bull.class == nil and BULLS[bull.number] and wearing(p) then
        sm.session(p).saw_bull = true
    end
end)

sm.on('round_tick', function()
    for _, p in ipairs(sm.players()) do
        if sm.session(p).saw_bull then
            sm.session(p).saw_bull = nil
            if quests.state(p, forde.ASK_KEY) == nil then
                quests.start(p, forde.ASK_KEY)
                p:tell('Quest started: Ask Old Forde. Type QUESTS to see it.', 'yellow')
            end
        end
    end
end)

-- ---------------------------------------------------------------- Old Forde

local function forde_here(p) return forde.here(p.map, p.room, forde.FORDE) end

-- whether `name` is one the game would find Old Forde by
local function means_forde(name)
    name = name:lower()
    return #name >= 3 and (('old forde'):sub(1, #name) == name or ('forde'):sub(1, #name) == name)
end

-- `text` broken at 79 columns, as the game shows a greeting
local function wrapped(p, text)
    local line = ''
    for word in text:gmatch('%S+') do
        if line == '' then
            line = word
        elseif #line + 1 + #word < 79 then
            line = line .. ' ' .. word
        else
            p:tell(line)
            line = word
        end
    end
    p:tell(line)
end

-- The game's greeting, with the question after it. A script can't add to the game's own
-- answer, so this says both.
local function greet(p, name)
    if not means_forde(name) or not forde_here(p) then return false end
    if quests.state(p, forde.ASK_KEY) ~= 'active' then return false end
    wrapped(p, GREETING)
    p:tell(M.QUESTION)
end

sm.command { word = 'greet', min = 3, run = function(p, words) return greet(p, table.concat(words, ' ')) end }

sm.command {
    word = 'ask', min = 3,
    run = function(p, words)
        if #words ~= 1 then return false end
        return greet(p, words[1])
    end,
}

answers.set('forde_that', function(p)
    local state = quests.state(p, forde.ASK_KEY)
    if state == 'active' then
        p:tell('"The cape, stupid. It\'s a bull. Are you trying to get yourself killed? HAND it over..."')
    elseif state == 'complete' then
        p:tell('"Brown suits you. Trust me."')
    else
        p:tell('"That what? Speak up."')
    end
end)

local CAPE = { ['cape'] = true, ['cloak'] = true, ['knightly cloak'] = true, ['knightly cape'] = true }

sm.command {
    word = 'hand', min = 4,
    run = function(p, words)
        local line = table.concat(words, ' '):lower()
        local what = line:match('^old forde (.+)$') or line:match('^forde (.+)$')
        if not what or not CAPE[what:gsub('^the ', '')] or not forde_here(p) then return false end
        local state = quests.state(p, forde.ASK_KEY)
        if state == nil then return false end
        if state == 'complete' then
            p:tell('"I\'ve had one off you already," says Forde. "Burn that one yourself."')
            return
        end
        if not forde.has(p, forde.CLOAK) or p:take(forde.CLOAK, 1) == 0 then
            p:tell('"What cape? Go and find it, then HAND it over."')
            return
        end
        quests.finish(p, forde.ASK_KEY)
        p:tell('Old Forde snatches the red cloak and stuffs it under his crate. He digs about, and comes '
            .. 'up with a plain one. "There. Brown. Nothing ever charged at brown."')
        if p:give(forde.GREATCLOAK) == 'floor' then
            p:tell('He throws you a greatcloak. You can\'t carry it, and it falls at your feet.', 'yellow')
        else
            p:tell('He throws you a greatcloak.', 'yellow')
        end
        p:tell('Quest complete: Ask Old Forde.', 'yellow')
        p:add_exp(forde.EXP)
    end,
}

return M
