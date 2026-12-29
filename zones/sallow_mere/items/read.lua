-- What READ shows of a thing somebody carries. The things themselves are things/*.json, and what LOOK shows of them is there.
--
-- Returns a table for a story to put `read` in: called with the player and the item's number, once it's been read.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

local texts = {
    [sm.id.item('paper_boat')] = {
        'You unfold it. It\'s a child\'s hand, and she has pressed very hard.',
        '"HELLO. I AM MINNOW. I LIVE ON POSTS. WHO LIVES WHERE YOU ARE. PLEASE SEND THE BOAT BACK."' },
    [sm.id.item('sallow_mere_monsters:kegs_ledger')] = {
        '"Arrows, 40 sheaf, to them with the black horse on. Paid in rings. Didn\'t ask.',
        ' Arrows, 60 sheaf, to the town they\'re shooting at. Paid in gold. Did laugh. M.D."' },
    [sm.id.item('ferry_letter')] = {
        '"To Walter Sallow, Mayor. On the last night of this month the road by your river is to be shut, so that an army might not use it.',
        'Sink your boat, and open your sluices. You\'ll find with this twelve hundred crowns, to take your people out of it first, and house them',
        'till they can build. I\'m sorry to ask it. They tell me that there is no other way, and that there is time. Aldric R."',
        'Somebody has gone over one line of it with a thumbnail, again and again: "that there is time".' },
    [sm.id.item('register')] = {
        'The last page is headed "The King\'s Money, 1200 crowns, and How it Went".',
        '  To the carters of Fourways, for 60 carts by dusk. 200. They have not come.',
        '  To Abbot Sewell of Saint Orrin\'s, for 400 beds. 300. He writes that he has 60.',
        '  To Jabez Gadd, bellman, to cry the streets at six. 40. He has not cried. He says that he\'s had 100 more, to wait till he\'s told.',
        '  To Aldermen Pyle, Munt and Hathersage, for their trouble. 60.',
        '  To the Council at Highcrown, by the hand of its own clerk, returned as not wanted. 500.',
        '  To Mrs. Hasp at the bakery, for bread for the road. 3 crowns. Delivered.',
        'It\'s ninety-seven crowns short. Under it, in the same hand: "It\'s past eleven. I\'ve sent to Wat twice. Somebody\'s at the bell."' },
}

--- READ for what's carried: anything that fits none of it goes on to the game's own.
sm.command{ word = 'read', min = 4, run = function(p, words)
    if #words == 0 then return false end
    for _, i in ipairs(p:carries()) do
        if texts[i] then
            local name, all = ' ' .. sm.item(i).name:lower(), true
            for _, w in ipairs(words) do
                if w:lower() ~= 'the' and not name:find(w:lower(), 1, true) then all = false end
            end
            if all then
                for _, line in ipairs(texts[i]) do p:tell(line) end
                return M.read and M.read(p, i) or nil
            end
        end
    end
    return false
end }

return M
