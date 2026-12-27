-- Captain Janus's bounty on the orc war-shaman's head (design/orc_shrine.md, section 5): TURN
-- IN HEAD in his command tent. A character's first pays 5000 experience and 250 gold, and each
-- one after pays 500 and 50.
--
-- TURN IN is janus_emblems.lua's command: it hands HEAD to turn_in here. Janus's
-- answer (monsters/warmages/captain_janus.json) comes here by way of answers.lua.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local answers = sm.require('packs.old_trade_road.answers')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')

local M = {}

-- his head: Captain Janus pays for it (janus_head.lua)
sm.define.item {
    id = 'war_shaman_head', like = 486,  -- a plain thing to carry, as a hide is
    name = 'head of the orc war-shaman',
    desc = {
        'The heavy grey head of an orc, its cheeks cut with ritual scars and its tusks',
        'capped in copper. The braids still give off a faint smell of storms.',
    },
    weight = 75, cost = 0,
}

M.KEY = 'shamhead'
M.HEAD = sm.id.item('war_shaman_head')
M.FIRST = { exp = 5000, gold = 250 }
M.AGAIN = { exp = 500, gold = 50 }

quests.define {
    key = M.KEY,
    name = "The war-shaman's head",
    short_name = "War-shaman's head",
    description = 'Captain Janus wants the head of the orc war-shaman, who keeps a shrine under '
        .. 'the orc hole. Bring it to his command tent and TURN IN HEAD.',
}

-- Starts the bounty for p if they're not on it, saying so.
local function take_bounty(p)
    if quests.state(p, M.KEY) == nil then
        quests.start(p, M.KEY)
        p:tell("Quest started: The war-shaman's head. Type QUESTS to see it.", 'yellow')
    end
end

-- SHAMAN: takes the bounty, or says it again.
answers.set('janus_head', function(p)
    p:tell('"He keeps a shrine down that orc hole up the road, and calls lightning '
        .. 'that jumps from soldier to soldier. Take a torch and take friends. If it\'s on you, '
        .. 'get away from the others. Bring me his head and TURN IN HEAD here."')
    take_bounty(p)
end)

--- Hands Janus one head from p, who is with him in the tent.
function M.turn_in(p)
    if p:take(M.HEAD, 1) == 0 then
        p:tell('"I don\'t see a head," Janus says. "Not a spare one, at least."')
        return
    end
    take_bounty(p)
    local data = quests.data(p, M.KEY) or {}
    local pay = (data.turned_in or 0) == 0 and M.FIRST or M.AGAIN
    -- counted before it's paid
    data.turned_in = (data.turned_in or 0) + 1
    quests.set_data(p, M.KEY, data)
    p:tell("You hand Captain Janus the orc war-shaman's head.")
    p:say_room(p.name .. " hands Captain Janus the orc war-shaman's head.")
    if pay == M.FIRST then
        p:tell('Janus looks it in the eye for a while. "That\'s the one. Good work, citizen."')
    else
        p:tell('"Another? They don\'t run short of them," Janus says.')
    end
    if p:give { gold = pay.gold } == 'floor' then
        p:tell('Janus counts out ' .. pay.gold .. ' gold. You can\'t carry it all, and the rest '
            .. 'falls at your feet.', 'yellow')
    else
        p:tell('Janus counts out ' .. pay.gold .. ' gold and hands it over.', 'yellow')
    end
    p:add_exp(pay.exp)
end

return M
