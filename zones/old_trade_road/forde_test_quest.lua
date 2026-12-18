-- Old Forde's test quest: the quest tracker's whole path in one small quest, for trying it out
-- on a server. ASK FORDE TEST takes it; each wild dog (stock monster 50, on the road and in
-- the Darkwood) counts, up to two, and QUESTS shows the count; ASK FORDE DOGS with both killed
-- finishes it and pays 5 gold and 250 experience, and QUESTS no longer lists it.
--
-- The clauses are named in Old Forde's answers (monsters/old_forde.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')

local M = {}

M.KEY = 'fordtest'
M.WILD_DOG = 50
M.REWARD_GOLD = 5
M.REWARD_EXP = 250

quests.define {
    key = M.KEY,
    name = "Old Forde's test quest",
    description = 'Old Forde wants two wild dogs killed, anywhere, and wants to hear about it.',
    objectives = {
        { id = 'dogs', kind = 'kill', count = 2, monsters = { M.WILD_DOG },
          text = 'Kill two wild dogs' },
    },
}

local GIVE = '"Help me test this quest! Go kill two wild dogs for me and come back."'

-- TEST (or QUEST): takes the quest, or says it again.
sm.clause('old_trade_road_forde_test', function(p)
    local state = quests.state(p, M.KEY)
    if state == 'complete' then
        p:tell('"Ya already did it, and did fine. Go on, git."')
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
        p:tell('"Ya already did it, and did fine. Go on, git."')
    elseif quests.done(p, M.KEY) then
        quests.finish(p, M.KEY)
        p:tell('"Well damn! Ya did it!"')
        p:tell("Quest complete: Old Forde's test quest.", 'yellow')
        -- the reward: coins the player can't carry are left at their feet
        if p:give{ gold = M.REWARD_GOLD } == 'floor' then
            p:tell('Old Forde presses ' .. M.REWARD_GOLD .. ' gold on you. '
                .. 'You can\'t carry it all, and the rest falls at your feet.', 'yellow')
        else
            p:tell('Old Forde presses ' .. M.REWARD_GOLD .. ' gold on you.', 'yellow')
        end
        p:add_exp(M.REWARD_EXP)
    else
        p:tell('"Why are we still talking? That quest ain\'t gunna complete itself!"')
    end
end)

return M
