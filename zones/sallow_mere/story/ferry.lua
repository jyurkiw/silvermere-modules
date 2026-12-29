-- The way over the river. The road ends at a rope that goes under water. RING the bell there, and in a few seconds Nan, on the far side, winds
-- the rope in till it stands out of the river. While it does, east is a way. The table of fares says so, to somebody who reads to the bottom.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local realm = sm.require('packs.realm.realm')
local ANSWERS, TIGHT = 6, 60        -- seconds till the rope comes up, and that it stays up
local M = { up = 0, till = 0 }

local function tight() return sm.now() >= M.up and sm.now() < M.till end

zone:open_road{
    name = 'The Ferry Landing', to = 'sunk_ferry',
    desc = [[The road goes down stone steps into a wide, brown river, and doesn't stop at the edge. A thick rope is made fast to a post, and trails
        off into the water. There's a bell on a bracket, a bench, and a table of fares. There is no ferry. The bell's rope has been spliced lately, and the
        bench is worn at one end only.]],
    via = { to = 'sallow_mere:sunk_ferry', on = { before_pass = function(_, p)
        if p.number then return false end
        if tight() then return end
        if realm.has(p, 'sallow_mere:sluice') then
            p:tell('There\'s a raft on the rope now, two church doors and some barrels, tied up where you\'ll find it. You pull yourself over, dry to the knee.')
            return
        end
        return 'You go down three steps, and it\'s at your chest, and pulling. The rope\'s lying slack along the bottom. You come back up.'
    end } },
}

local END = zone.last
local function at_the_end(p) return p.map == END.map and p.room == END.room end

local FARES = { 'SALLOW FERRY. W. Sallow, Prop. and Mayor.', '    A man, 1 penny. A man and pig, 2 pence. A pig, ask.',
    '    The dead go free, if somebody\'s with them.', '    ONE RING for the boat. He heard you the first time.',
    'Underneath, somebody has been at the board with a nail:', '    "No boat. RING anyhow. When she comes up TIGHT take hold & come over by hand. N.F."' }
local READS = { fares = true, table = true, board = true }
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        local what = words[#words]
        if not at_the_end(p) or not what then return false end
        what = what:lower()
        if what == 'rope' then
            p:tell(tight() and 'It stands out of the river as tight as a fiddle string, dripping, all the way to the other side.'
                or 'It\'s as thick as your wrist, and tarred. It goes in under the third step, and lies along the bottom, and something has the other end.')
            return
        end
        if not READS[what] then return false end
        for _, line in ipairs(FARES) do p:tell(line) end
        p:say_room(p.name .. ' reads the table of fares.')
    end }
end

sm.command{ word = 'ring', min = 3, run = function(p, words)
    if not at_the_end(p) then return false end
    if (words[#words] or 'bell'):lower() ~= 'bell' then return false end
    if sm.now() < M.till then p:tell('You ring again. "I HEARD you," says somebody, a long way off, over the water.') return end
    M.up, M.till, M.told = sm.now() + ANSWERS, sm.now() + ANSWERS + TIGHT, false
    p:tell('You ring, once. It goes out flat over the river, and you wait, and feel a fool.', 'yellow')
    p:say_room(p.name .. ' rings the ferry bell.')
end }

sm.command{ word = 'pull', min = 4, run = function(p, words)
    if not at_the_end(p) or (words[#words] or ''):lower() ~= 'rope' then return false end
    p:tell('It gives a yard. Then something a good deal heavier than you takes it back.')
end }

sm.on('medium_tick', function()
    if M.till == 0 then return end
    if not M.told and tight() then
        M.told = true
        sm.room.tell(END.map, END.room, 'Another bell answers, from the far side. The rope lifts off the bottom, shaking off weed, and draws up tight, and stays there.', 'green')
    elseif sm.now() >= M.till then
        M.till = 0
        sm.room.tell(END.map, END.room, 'The rope goes slack, and the river takes it down again.', 'yellow')
    end
end)

return M
