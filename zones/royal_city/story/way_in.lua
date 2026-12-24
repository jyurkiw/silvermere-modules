-- The way into Highcrown (design/story.md, "Getting in"). The gate has no handle on the road's side, but the porter
-- would open it for post. The post is under a stone a little way back along the road, and the top letter says what to do.
--
-- Going out is never stopped. Whoever has posted the letters once is let in for good, and so is anybody who comes to
-- the gate in the minute after the wicket's been opened.

local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.royal_city.zone')
sm.require('packs.royal_city.items.keepsakes')

local OPEN_FOR = 60                       -- seconds the wicket stands open
local ROAD = sm.id.map('old_trade_road:old_trade_road')
local STONE = sm.id.room('old_trade_road:northeast_road_19', ROAD)
local GATE = sm.id.room('old_trade_road:northeast_road_20', ROAD)
local LETTERS = sm.id.item('post_bundle')

local open_until = 0

local function known(p) return sm.saved(p).porter == true end

zone:open_road{
    to = 'gate_passage',
    name = 'The Gate in the Wall',
    desc = [[A wall of fitted stone crosses the road, five times your height, with a gate of black oak in it. There's no handle, no keyhole
        and no bell. Low down on the left there's a line in the oak too straight to be a crack. A plate of paler wood shows where
        something round was chiselled off.]],
    via = { to = 'royal_city:gate_passage', on = {
        before_pass = function(ctx, p)
            if ctx.who.kind ~= 'player' then return false end
            if known(p) or sm.now() < open_until then return end
            return 'The gate is shut, and there\'s nothing on this side to open it by.'
        end,
    } },
}

local function carrying(p, item)
    for _, i in ipairs(p:carries()) do if i == item then return true end end
    return false
end

local function at(p, room) return p.map == ROAD and p.room == room end

local function names(words, list)
    for _, w in ipairs(words) do
        for _, n in ipairs(list) do if w:lower() == n then return true end end
    end
    return false
end

local function lift(p)
    if carrying(p, LETTERS) then
        p:tell('There\'s nothing under the stone now but a pale square of road, and some woodlice.')
        return
    end
    p:tell('You heave the stone over. The bottom letters have gone back to pulp, but there\'s a bundle on top, tied with a carrier\'s '
        .. 'knot. You take it.', 'yellow')
    p:tell('The top letter is addressed to whoever finds it.')
    p:say_room(('%s heaves over a stone by the kerb, and takes something from under it.'):format(p.name))
    p:give(LETTERS)
end

for _, word in ipairs{ 'lift', 'move', 'turn', 'get', 'take' } do
    sm.command{ word = word, min = #word, run = function(p, words)
        if not at(p, STONE) or not names(words, { 'stone', 'letters', 'letter', 'pile' }) then return false end
        lift(p)
    end }
end

sm.command{ word = 'read', min = 4, run = function(p, words)
    if not at(p, STONE) or carrying(p, LETTERS) or not names(words, { 'letters', 'letter', 'pile' }) then return false end
    p:tell('The ones you can see have been rained on for too long. There may be drier ones, if you lift the stone.')
end }

-- the wicket opens, for them and whoever's quick
local function open(p, line)
    open_until = sm.now() + OPEN_FOR
    dbg.log('royal_city', 'gate', 'info', 'the wicket is open for %s', p.name)
    p:tell(line, 'yellow')
    sm.room.tell(ROAD, GATE, 'Bolts go back, one, two, three, four. A small door that wasn\'t there opens in the black oak.', 'yellow')
end

for _, word in ipairs{ 'post', 'push', 'put' } do
    sm.command{ word = word, min = #word, run = function(p, words)
        if not at(p, GATE) or not names(words, { 'letters', 'letter', 'bundle', 'post' }) then return false end
        if not carrying(p, LETTERS) then
            p:tell('You\'ve found the flap, but you\'ve nothing to put through it.')
            return
        end
        p:take(LETTERS, 1)
        sm.saved(p).porter = true
        p:say_room(('%s pushes a bundle of letters into the gate, low down on the left.'):format(p.name))
        p:tell('The line in the oak is a flap. The bundle goes through it, and drops into something that creaks, like a basket.')
        open(p, 'Nothing happens for as long as it takes an old man to get out of a chair. Then somebody says, quite distinctly, "Post."')
    end }
end

sm.command{ word = 'knock', min = 5, run = function(p)
    if not at(p, GATE) then return false end
    p:say_room(('%s knocks at the gate.'):format(p.name))
    if known(p) then
        open(p, '"I know that knock," says somebody behind the oak.')
    else
        p:tell('It\'s like knocking on a hill. After a while a voice says, a long way in, "There\'s no callers. It\'s only for post."')
    end
end }

return { STONE = STONE, GATE = GATE, known = known }
