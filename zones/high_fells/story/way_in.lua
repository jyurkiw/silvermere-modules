-- The end of the road, over the gorge: down is the stair to Dagna's shelf, and northwest a way at the lip for anybody to try, because that's
-- where the road goes. The bridge there is only for those who put it back (story/crossing.lua). And the things to READ in the zone's rooms.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.high_fells.zone')
local words = sm.require('packs.high_fells.story.words')

zone:open_road {
    name = 'The Lip of the Gorge', to = 'bridge_1',
    desc = [[The paving runs out over the edge for a yard and ends. Across the gorge it starts again, neat as you like. Two stumps of stone show where a bridge stood. It's much too far to jump. A stair's been
      cut in the broken edge, down to a shelf where there's smoke, and somebody hammering.]],
    exits = { northwest = 'high_fells:bridge_1', down = 'high_fells:shelf_stair' },
}

-- READ the `what` that's in a room
local function reads(room, what, lines)
    words.on{ word = 'read', room = room, what = { what }, run = function(p)
        p:say_room(p.name .. ' stops to read.')
        for _, line in ipairs(lines) do p:tell(line) end
    end }
end

reads('stone_row', 'stones', { 'One to eight. Ten to thirteen. Fifteen to twenty. Twenty-two. Twenty-four to twenty-nine. Thirty-one to forty-one.', 'You go along the row again. That\'s five she hasn\'t got: '
    .. 'nine, fourteen, twenty-one, twenty-three and thirty.', 'Twenty-one would be the middle one.' })
reads('winch', 'slate', { 'SIT, says the slate. HOLD ON. And on the back, for those who go round behind it to look: RING WHEN YOU WANT TO COME UP.' })
reads('tollhouse', 'table', { 'Foot or hoof, twopence a leg. A cart, sixpence. A giant, by arrangement.', 'A dog, nothing. A goose, a halfpenny, and it must walk.' })
reads('guardroom', 'slate', { 'TODAY\'S WORD, says the slate, and then, in chalk, gone over and over: TREACLE.', '"If they can\'t say it," it says below, "they can\'t come in. That goes for you too, Brunna."' })
