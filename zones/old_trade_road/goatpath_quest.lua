-- The captain's quest: how are they getting past us? (design/goatpath.md, section 7.) Nothing has passed the camp's
-- gate, and the orcs are at the bridge all the same. A player who walks the whole goatpath, crossing to river, can
-- tell her. It pays once, and after it SEARCH always finds the way in from the bridge for them.
--
-- The walk may be in either direction, in pieces and over several days: each of the path's 18 rooms has to be stood in.
-- The captain's answer (monsters/camp/camp_captain.json) comes here by way of answers.lua.
--
-- Returns { KEY, knows(p), ready() }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local answers = sm.require('packs.old_trade_road.answers')
local quests = sm.require('packs.quest_tracker.tracker').for_pack('old_trade_road')

local M = {}

M.KEY = 'goatway'
M.PAY = { exp = 5000, gold = 250 }

local LAST = 18
local ALL = (1 << LAST) - 1   -- a bit for each room

quests.define {
    key = M.KEY,
    name = 'How are they getting past us?',
    short_name = 'Getting past the camp',
    description = 'Nothing has passed the royal army\'s gate, and the orcs are at the bridge all the same. '
        .. 'Find the way they come, walk it from one end to the other, and tell the captain about the ORCS.',
}

-- whether p has told the captain, and so knows where to look
function M.knows(p) return quests.state(p, M.KEY) == 'complete' end

local ASKED = '"Nothing has passed that gate. My sergeant swears to it, and she counts the mules. And there are '
    .. 'orcs at the bridge." She puts a finger on the blank part of the map. "So there\'s a way round. Find it. '
    .. 'Walk it, all of it, from one end to the other, and then come and tell me. There\'s a prisoner in the '
    .. 'stockade who thinks this is very funny."'

answers.set('captain_orcs', function(p)
    local state = quests.state(p, M.KEY)
    if state == 'complete' then
        return p:tell('"Goats," she says, and goes back to the map. There\'s a line on it now, where it said '
            .. '"rocks".')
    end
    if state == nil then
        quests.start(p, M.KEY)
        p:tell(ASKED)
        return p:tell('Quest started: How are they getting past us? Type QUESTS to see it.', 'yellow')
    end
    local seen = (quests.data(p, M.KEY) or {}).seen or 0
    if seen ~= ALL then
        p:tell(ASKED)
        if seen ~= 0 then p:tell('You\'ve seen some of it. She\'ll want to hear about all of it.') end
        return
    end
    quests.finish(p, M.KEY)
    p:tell('You put your finger on the map by the bridge, and draw it up through the rocks, round the camp, and over '
        .. 'the road behind the orc hole.')
    p:tell('The captain doesn\'t say anything for a while. "Goats," she says. "We hung a gate, and they went round '
        .. 'with the goats."')
    p:tell('Quest complete: How are they getting past us?', 'yellow')
    p:tell('From now on you know where to SEARCH in the reeds by the bridge.')
    if p:give { gold = M.PAY.gold } == 'floor' then
        p:tell('She counts out ' .. M.PAY.gold .. ' gold. You can\'t carry it all, and the rest falls at your feet.',
            'yellow')
    else
        p:tell('She counts out ' .. M.PAY.gold .. ' gold.', 'yellow')
    end
    p:add_exp(M.PAY.exp)
end)

-- once the goatpath's rooms are defined
function M.ready()
    local map = sm.id.map('old_trade_road')
    local bit, rooms = {}, {}
    for i = 1, LAST do
        rooms[i] = sm.id.room('goatpath_' .. i, map)
        bit[rooms[i]] = 1 << (i - 1)
    end
    sm.room.on('after_enter', { map = map, rooms = rooms, who = 'player' }, function(_, p)
        if quests.state(p, M.KEY) ~= 'active' then return end
        local data = quests.data(p, M.KEY) or {}
        local seen = data.seen or 0
        local now = seen | (bit[p.room] or 0)
        if now == seen then return end
        data.seen = now
        quests.set_data(p, M.KEY, data)
        if now == ALL then
            p:tell('That\'s all of it, from the crossing to the river. The captain in the royal camp will want to '
                .. 'hear about this.', 'yellow')
        end
    end)
end

return M
