-- How the gorge is crossed (design/story.md, "The crossing").
--
--   the first time    down by the chair or the goat's way, over the river, PULL CHAIN, and up the masons' ladder. Nobody says so
--   after LINE        RIDE, from the winch to the far stump and back, for a character who tied the line
--   at the end        northwest. The road's plain way over the bridge is refused to whoever hasn't high_fells:bridge
--
-- And the two other shut things of the story: the last gate, which Brunna Deepdelve holds, and the North Door, which nobody opens.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local events = sm.require('packs.events.events')
local book = sm.require('packs.high_fells.story.book')
local words = sm.require('packs.high_fells.story.words')
for _, a in ipairs{ 'a_shelf', 'c_farside', 'j_mines' } do sm.require('packs.high_fells.areas.' .. a) end
local story, zone = book.story, book.zone

local LINE, BRIDGE, PIN, ROAD = 'high_fells:line', 'high_fells:bridge', 'high_fells:pin', 'high_fells:road'
local WINCH, STUMP = zone:room('winch'), zone:room('far_stump')

local M = { LINE = LINE, BRIDGE = BRIDGE, PIN = PIN, ROAD = ROAD }

-- ---------------------------------------------------------------- the bridge

local function no_bridge(_, who)
    if who and who.class ~= nil and not realm.has(who, BRIDGE) then
        return 'You put one foot out over the edge, where the road goes on. There\'s nothing there but weather. You bring the foot back.'
    end
end
sm.exit.on('before_pass', { map = zone.last.map, room = zone.last.room, dir = 'northwest' }, no_bridge)
sm.exit.on('before_pass', { map = zone.map, room = STUMP, dir = 'southeast' }, no_bridge)

local function it_stands(_, p)
    if realm.has(p, BRIDGE) then p:tell('The bridge goes over from here, white, in one stride. You did that.', 'cyan') end
end
sm.room.on('after_enter', { map = zone.last.map, rooms = { zone.last.room }, who = 'player' }, it_stands)
sm.room.on('after_enter', { map = zone.map, rooms = { STUMP }, who = 'player' }, it_stands)

-- ---------------------------------------------------------------- the chair

local function storm() return events.running('storm') ~= nil end

local function no_chair(_, who)
    if who and who.class ~= nil and storm() then
        return 'The chair\'s going round and round on its hook like a conker. "Not in THIS!" shouts Dagna. The goat, you notice, has just gone over the edge on foot.'
    end
end
sm.exit.on('before_pass', { map = zone.map, room = WINCH, dir = 'down' }, no_chair)
sm.exit.on('before_pass', { map = zone.map, room = zone:room('chair_foot'), dir = 'up' }, no_chair)

words.on{ word = 'tie', room = 'far_stump', what = { 'line', 'ball', 'rope' }, item = 'ball_of_line', run = function(p)
    if realm.has(p, LINE) then return p:tell('It\'s tied. It\'s been tied by you, so it\'ll stay tied.') end
    p:take(sm.id.item('ball_of_line'))
    p:tell('You pass the line three times round the stump, and make it fast, and lean on it. It goes off across the gorge like a pencil stroke.')
    p:tell('A long way over, somebody very small jumps up and down. Then the line begins to run, and the chair comes swaying out along it, with nobody in it, and bumps the stump.')
    p:say_room(p.name .. ' ties a line to the stump, and a kitchen chair comes over the gorge.')
    realm.mark(p, LINE)
    story:deed(p, 'line', 'tied')
end }

local function ride(from, to, leaves, comes, you)
    return function(p)
        if not realm.has(p, LINE) then
            return p:tell('You\'d want a line across, for that, and it\'d have to be one that you trusted.')
        end
        if storm() then return p:tell(no_chair(nil, p)) end
        p:tell(you)
        sm.room.tell(zone.map, from, leaves:format(p.name), nil, { except = p })
        sm.room.move(zone.map, to, p)
        sm.room.tell(zone.map, to, comes:format(p.name), nil, { except = p })
    end
end
words.on{ word = 'ride', room = 'winch', what = { 'chair', 'across', 'over', 'line' }, bare = true, run = ride(WINCH, STUMP, '%s sits in the chair, and goes out over the gorge.', '%s arrives in a kitchen chair.',
    'You sit in the chair, and the line takes it. The shelf slides away. There\'s a good deal of nothing, with a cushion. Then your boots bump on white stone.') }
words.on{ word = 'ride', room = 'far_stump', what = { 'chair', 'across', 'over', 'line' }, bare = true, run = ride(STUMP, WINCH, '%s sits in the chair, and goes out over the gorge.', '%s arrives in a kitchen chair.',
    'You sit in the chair, and wave, and a small figure starts to wind. The far side gets nearer, and turns into the near side.') }

-- ---------------------------------------------------------------- the last gate

sm.command{ word = 'say', min = 3, run = function(p, said)
    if p.map ~= zone.map or p.room ~= zone:room('last_gate') then return false end
    local named = false
    for _, w in ipairs(said) do named = named or w:lower():gsub('%p', '') == 'dagna' end
    if not named or not book.stands('brunna_deepdelve', 'last_gate') then return false end
    p:say_room(p.name .. ' says a name.')
    p:tell('"Dagna," you say. It goes round the walls, and it comes back softer.')
    if words.carries(p, 'bridge_pin') or realm.has(p, BRIDGE) then
        p:tell('The stone hand\'s lying open in her lap. You\'d swear that it hadn\'t been palm upwards, before.')
        return
    end
    p:tell('There\'s a crack like ice. The hand that\'s on the pin comes open, a finger at a time, with grit falling. The face doesn\'t change. It\'s only that you\'d thought, up to now, that it was a stern one.')
    p:tell('You take hold of the pin, and it slides out as if it had been oiled this morning. The gate swings.', 'green')
    p:give(sm.id.item('bridge_pin'))
    realm.mark(p, PIN)
    story:deed(p, 'king', 'pin')
end }

local GATE = zone:room('last_gate')
sm.exit.on('before_pass', { map = zone.map, room = GATE, dir = 'north' }, function(_, who)
    if not who or who.class == nil then return end
    for _, p in ipairs(who:group()) do
        if p.map == zone.map and (p.room == GATE or p.room == zone:room('behind_the_gate')) and realm.has(p, PIN) then return end
    end
    return 'The gate\'s bolted, and there\'s a pin through the bolt, and there\'s a hand on the pin. You pull. You might as well pull the hill.'
end)

-- ---------------------------------------------------------------- the north door

words.on{ word = 'knock', room = 'north_door', what = { 'door', 'hatch', 'stone' }, bare = true, run = function(p)
    p:say_room(p.name .. ' knocks on the North Door.')
    p:tell('You knock, three times. It\'s very thick. You wait. Snow hisses on the other side.')
    p:tell('Knock. Knock. Knock.', 'cyan')
    p:tell('It\'s quite soft, and close, and at about the height of your own hand. There\'s somebody still there.')
    realm.mark(p, ROAD)
    story:deed(p, 'north', 'knock')
end }
words.on{ word = 'open', room = 'north_door', what = { 'hatch' }, run = function(p)
    p:tell('You slide the hatch back, and put a hand through. The cold takes hold of it. After a moment, something takes hold of it that isn\'t the cold, and shakes it, and lets go.')
end }

return M
