-- The bosses that show what they're about to do (tells.lua), each in its own room: what's said, the word that gets out of the way, and what
-- happens as they weaken.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.red_valley.zone')
local tells = sm.require('packs.red_valley.monsters.tells')

local function boss(room, spec)
    sm.room.on('tick', { map = zone.map, rooms = { zone:room(room) } }, tells.boss(spec))
end

-- `n` more come in, and the room's told the line
local function join(ctx, who, n, line)
    local map, room = ctx.room.map, ctx.room.room
    for _ = 1, n do sm.room.spawn(map, room, { monster = who, no_delay = true, crowd = true }) end
    sm.room.tell(map, room, line, 'red')
end

boss('moulds_hall', {
    kind = sm.id.monster('grandfather_mould'), every = 4, word = 'jump', damage = { 14, 26 },
    warn = 'The ground humps up in a line, and the line\'s running straight for your feet!',
    room = 'The ground humps up in a line that runs straight at %s!',
    safe = 'You jump, and the cobbles you were standing on go down a hole.', others = '%s jumps.',
    hit = 'The cobbles drop from under you, and something pink closes on your legs!',
})

boss('moot_hall', {
    kind = sm.id.monster('reeve'), every = 5, word = 'pay', damage = { 15, 28 },
    warn = 'The Reeve runs a finger down the slate, stops at your name, and holds out his hand. "Outstanding," he says.',
    room = 'The Reeve runs a finger down the slate, and holds his hand out to %s.',
    safe = 'You put five gold crowns in the hand. The Reeve looks about for his pen.', others = '%s pays up.',
    hit = 'The Reeve distrains upon your goods, and you happen to be wearing them!',
    answer = function(p)
        if p:take{ gold = 5 } then return true end
        p:tell('You turn your purse out. "Coin," says the Reeve. "Five crowns."', 'yellow')
        return false
    end,
})

boss('sows_wallow', {
    kind = sm.id.monster('duchess'), every = 4, word = 'climb', damage = { 15, 28 },
    warn = 'The Duchess paws the mud, puts her head down and comes for you like a barn. There\'s that bough.',
    room = 'The Duchess puts her head down and comes for %s!',
    safe = 'You\'re up on the bough with your knees round your ears, and she goes by underneath.', others = '%s goes up into the tree.',
    hit = 'The Duchess goes over you, and it takes her some time to finish!',
})

boss('kilnwifes_hearth', {
    kind = sm.id.monster('kilnwife'), every = 5, word = 'duck', all = true, damage = { 14, 26 }, element = 'fire',
    warn = 'The Kilnwife takes a deep breath, and her door swings open. It\'s white in there. Everything above the wall is about to be cooked.',
    safe = 'You duck behind the wall, and the fire goes over like a river.', others = '%s ducks.',
    hit = 'The fire comes out of her door and all over you!',
    phases = { { at = 50, run = function(_, ctx)
        join(ctx, sm.id.monster('red_valley_monsters:kiln_imp'), 2, 'The Kilnwife rattles her grate, and two imps climb out of it, grinning.')
    end } },
})

boss('supper_head', {
    kind = sm.id.monster('housekeeper'), every = 5, word = 'cut', damage = { 24, 44 },
    warn = 'Mrs Harbottle looks at you, and reaches for the bell rope. It comes down right beside you. "Would somebody," she says, "see to this person?"',
    room = 'Mrs Harbottle reaches past %s for the bell rope.',
    safe = 'You cut the bell rope through. She pulls it, and gets a lapful.', others = '%s cuts the bell rope. In a moment there\'s another.',
    hit = 'The bell rings, and a tray of hot fat comes out of the wall at you, very fast!', element = 'fire',
    phases = {
        { at = 70, run = function(_, ctx)
            join(ctx, sm.id.monster('red_valley_monsters:empty_footman'), 2, '"Footmen!" says Mrs Harbottle. Two coats get up from the table.')
        end },
        { at = 35, run = function(_, ctx)
            join(ctx, sm.id.monster('red_valley_monsters:grey_maid'), 2, '"Girls!" says Mrs Harbottle, and she isn\'t humming any more.')
        end },
    },
})

boss('harls_hall', {
    kind = sm.id.monster('harl'), every = 5, word = 'kneel', all = true, damage = { 36, 66 },
    warn = 'Harl gets up, takes the horn from the arm of his chair, and fills his chest. All round the hall the dead are getting down on their knees.',
    safe = 'You get down on your knees. The horn goes over your head like a door off its hinges.', others = '%s kneels.',
    hit = 'Harl blows the horn, and you\'re the only thing standing up!',
    phases = {
        { at = 66, run = function(_, ctx)
            join(ctx, sm.id.monster('red_valley_monsters:red_thane'), 2, 'Harl raps on the arm of his chair, twice, and two red men step down out of the wall.')
        end },
        { at = 33, run = function(_, ctx)
            join(ctx, sm.id.monster('red_valley_monsters:red_thane'), 2, '"Mine," says Harl, and two more of them get up off the floor.')
        end },
    },
})
