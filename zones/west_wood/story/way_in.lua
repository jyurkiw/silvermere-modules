-- The way in. The road's end opens to somebody who asks it with nothing in their hands. A board there says so, and so do the runners' marks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
-- Asked, the wood stands open for as long as it takes a party to go in; after that it's shut again.
local ASKED_FOR = 12       -- seconds
local open_until = -1

zone:open_road{
    name = 'Where the Forest Closes', to = 'gap',
    desc = [[The road goes into the trees and doesn't come out. Trunks stand shoulder to shoulder across it, laced
        with bramble, and the axe marks on them have healed over. You couldn't put your arm through. A sled's runner
        marks go up to the trunks all the same, black with charcoal, and on under them. A burnt board leans beside the
        road.]],
    via = { to = 'west_wood:gap', on = { before_pass = function(_, p)
        if sm.now() <= open_until then return end
        return 'You push, and the bramble pushes back. There\'s no way through that you can see.'
    end } },
}

local END = zone.last
local function at_the_end(p) return p.map == END.map and p.room == END.room end

local BOARD = { 'Burned into the board with a hot iron, in big plain letters:', '    TARRANT, CHARCOAL',
    'And smaller, underneath:', '    "Go up to it with your hands EMPTY. ASK THE WOOD, and mean it.',
    '     It was axes made it like this."' }
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        local what = words[#words]
        if not at_the_end(p) or not what or what:lower() ~= 'board' then return false end
        for _, line in ipairs(BOARD) do p:tell(line) end
        p:say_room(p.name .. ' reads the board.')
    end }
end

local NAMES = { wood = true, forest = true, trees = true, bramble = true, brambles = true }
sm.command{ word = 'ask', run = function(p, words)
    if not at_the_end(p) then return false end
    local what = (words[1] or ''):lower() == 'the' and words[2] or words[1]
    if not what or not NAMES[what:lower()] then return false end
    if (p.weapon or 0) ~= 0 then
        p:tell('The bramble draws together with a noise like knitting. It has seen what\'s in your hand.')
        return
    end
    p:tell('You ask. Nothing happens, for long enough to feel foolish. Then the bramble draws back its hem, and there\'s a way.',
    'green')
    p:say_room(p.name .. ' says something to the trees, and the bramble draws back.')
    open_until = sm.now() + ASKED_FOR
    p:walk('west')
end }
