-- Old Forde's quests: the quest tracker's whole path in two small quests, for trying it out
-- on a server.
--
--   1. The test quest. ASK FORDE TEST takes it; each wild dog (stock monster 50, on the road
--      and in the Darkwood) counts, up to two, and QUESTS shows the count. ASK FORDE DOGS with
--      both killed finishes it and pays 5 gold, a dagger and 250 experience.
--   2. The goblin, the follow-up: offered only once the test quest is done. ASK FORDE GOBLIN
--      takes it; a goblin tribesman (the road's, or the orc hole's) killed counts. ASK FORDE
--      GOBLIN again hands it in, for 50 gold and 2500 experience.
--
-- A finished quest is off the QUESTS list. The clauses are named in Old Forde's answers
-- (monsters/old_forde.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')

local M = {}

M.KEY = 'fordtest'
M.WILD_DOG = 50
M.REWARD_GOLD = 5
M.REWARD_EXP = 250
M.DAGGER = 68  -- the stock dagger

M.GOBLIN_KEY = 'fordgob'
M.GOBLIN_TRIBESMAN = sm.require('packs.old_trade_road.monsters.goblin_tribesman')
M.GOBLIN_GOLD = 50
M.GOBLIN_EXP = 2500

quests.define {
    key = M.KEY,
    name = "Old Forde's test quest",
    description = 'Old Forde wants two wild dogs killed, anywhere, and wants to hear about it.',
    objectives = {
        { id = 'dogs', kind = 'kill', count = 2, monsters = { M.WILD_DOG },
          text = 'Kill two wild dogs' },
    },
}

quests.define {
    key = M.GOBLIN_KEY,
    name = "Old Forde's goblin",
    description = 'Old Forde wants a goblin tribesman dead: one of those skulking by the road, '
        .. 'or in the orc hole at its end.',
    objectives = {
        { id = 'goblin', kind = 'kill_named', monster = M.GOBLIN_TRIBESMAN,
          text = 'Kill a goblin tribesman' },
    },
}

-- Old Forde pays `gold` (any the player can't carry falls at their feet), then `item` if
-- given, then `exp` (the game's own gain line).
local function pay(p, gold, exp, item)
    if p:give{ gold = gold } == 'floor' then
        p:tell('Old Forde presses ' .. gold .. ' gold on you. '
            .. 'You can\'t carry it all, and the rest falls at your feet.', 'yellow')
    else
        p:tell('Old Forde presses ' .. gold .. ' gold on you.', 'yellow')
    end
    if item then
        local name = sm.item(item).name
        if p:give(item) == 'floor' then
            p:tell('Old Forde hands you a ' .. name .. '. You can\'t carry it, and it falls at '
                .. 'your feet.', 'yellow')
        else
            p:tell('Old Forde hands you a ' .. name .. '.', 'yellow')
        end
    end
    p:add_exp(exp)
end

local GIVE = '"Help me test this quest! Go kill two wild dogs for me and come back."'
local DONE = '"Ya already did it, and did fine. Go on, git."'
local MORE = '"Got another job for ya, if you\'re up for it. Ask me about the GOBLIN."'

-- TEST (or QUEST): takes the quest, or says it again.
sm.clause('old_trade_road_forde_test', function(p)
    local state = quests.state(p, M.KEY)
    if state == 'complete' then
        p:tell(DONE)
        if quests.state(p, M.GOBLIN_KEY) == nil then p:tell(MORE) end
    elseif state == 'active' then
        p:tell(GIVE)
    else
        quests.start(p, M.KEY)
        p:tell(GIVE)
        p:tell("Quest started: Old Forde's test quest. Type QUESTS to see how you're doing.",
            'yellow')
    end
end)

-- DOGS: hands it in, once both dogs are dead.
sm.clause('old_trade_road_forde_dogs', function(p)
    local state = quests.state(p, M.KEY)
    if state == nil then
        p:tell('"Dogs? What dogs? Ask me about the TEST first."')
    elseif state == 'complete' then
        p:tell(DONE)
    elseif quests.done(p, M.KEY) then
        quests.finish(p, M.KEY)
        p:tell('"Well damn! Ya did it!"')
        p:tell("Quest complete: Old Forde's test quest.", 'yellow')
        pay(p, M.REWARD_GOLD, M.REWARD_EXP, M.DAGGER)
        p:tell(MORE)
    else
        p:tell('"Why are we still talking? That quest ain\'t gunna complete itself!"')
    end
end)

local GOBLIN = '"There\'s goblins skulking by the road, and more down that orc hole at the end '
    .. 'of it. Kill me one of them tribesmen and come tell me about the GOBLIN."'

-- GOBLIN: once the dogs are done, takes the follow-up, or hands it in.
sm.clause('old_trade_road_forde_goblin', function(p)
    if quests.state(p, M.KEY) ~= 'complete' then
        p:tell('"One thing at a time. Ask me about the TEST first."')
        return
    end
    local state = quests.state(p, M.GOBLIN_KEY)
    if state == nil then
        quests.start(p, M.GOBLIN_KEY)
        p:tell(GOBLIN)
        p:tell("Quest started: Old Forde's goblin. Type QUESTS to see how you're doing.",
            'yellow')
    elseif state == 'complete' then
        p:tell(DONE)
    elseif quests.done(p, M.GOBLIN_KEY) then
        quests.finish(p, M.GOBLIN_KEY)
        p:tell('"Hah! One less of the little blighters. Here, ya earned this."')
        p:tell("Quest complete: Old Forde's goblin.", 'yellow')
        pay(p, M.GOBLIN_GOLD, M.GOBLIN_EXP)
    else
        p:tell(GOBLIN)
    end
end)

return M
