-- The Hollow King (design/monsters.md). He was a lad who was never relieved, and there's nothing left of him but the waiting. He isn't angry. He takes in
-- whoever nobody has come for, and so what stops him is somebody coming.
--
--   he calls one of them by name        any of the others ANSWERs for them, within three rounds
--   he opens the coat                   the cold's shared out among whoever is there
--   at a half and a quarter             two crownsmen get up off their knees
--   under a third                       he puts the coat round somebody. The others have to hurt him to get them out, and he's open while he does it
--   at the last                         he calls them all together, and nobody has breath to answer. Somebody does (story/main.lua, `ash`)

local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local fight = sm.require('packs.winter_march.bosses.fight')
local book = sm.require('packs.winter_march.story.book')
sm.require('packs.winter_march.areas.i_seat')

local CALL_EVERY, WAITS = 6, 3
local COAT, LEAST = 900, 90        -- the cold in it, shared; and the least that anybody has of it
local TAKES_EVERY, HOLDS, FREES = 9, 4, 0.03
local OPEN = { ac = -18 }

local function called(f, p)
    f:hurt(p, 0.35, 'cold', '"Nobody?" says the Hollow King. He\'s so sorry for you. He moves up, to make room. It does %d damage to you.')
    f.m:heal(f.m.maxhp // 40)
    if p.hp > 0 then f.m:cast(fight.HOLD, p) end
    f:tell(('Nobody has answered for %s. The Hollow King holds out his sleeve.'):format(p.name), 'red', p)
end

local function everybody(f)
    f:tell('The Hollow King stands up. He\'s only as tall as you are. He calls you all, every one, all at the same time, by the whole of your names, and it takes the breath out of you, and there\'s nobody left to answer.', 'red')
    local told = false
    for _, p in ipairs(f.players) do if book.over(p, 'ash') then told = true end end
    dbg.log('winter_march', 'boss', 'info', 'he calls them all; the field %s', told and 'answers' or 'is silent')
    if told then
        f:tell('It\'s quite still. You can hear the snow land.', 'cyan')
        f:tell('"HERE," says somebody.', 'yellow')
        f:tell('It isn\'t anyone on the hill. It\'s twenty miles off, and as clear as if it were at your elbow. "Here." That\'s another. "Here." "Here, sir." "Here." It comes up from the south, over the white villages and the river, one after another after another, like doors shutting all down a street. '
            .. 'You know a few of the voices. There are four thousand and six of them, and they each of them say it, and it takes no time at all.', 'yellow')
        f:tell('The Hollow King turns his hood to the south. He listens to all of it. "Somebody CAME?" he says.', 'cyan')
        f.m:stun(4)
        f.m:set_bonus{ ac = -30, damage_pct = -60 }
    else
        f:tell('It\'s quite still. You can hear the snow land. Nobody says anything.', 'cyan')
        for _, p in ipairs(f.players) do f:hurt(p, 0.4, 'cold', 'You try to think of who\'d come for you. It does %d damage to you.') end
        f.m:heal(f.m.maxhp // 12)
    end
end

local fighting = fight.on{ boss = 'hollow_king', room = 'the_seat', round = function(f)
    -- the last call, once
    if f:below(0.15) and f:once('all') then
        f.name, f.coat, f.taken = nil, nil, nil
        return everybody(f)
    end
    if f.done.all then return end

    if f.taken then
        local p = f:named(f.taken)
        f.left = f.left - 1
        if not p or f.m.hp <= f.from - f.m.maxhp * FREES then
            f.taken = nil
            f.m:set_bonus(nil)
            if p then
                p:tell('A hand gets you by the collar, and pulls, and you come out of the coat into the air like a calf.', 'green')
                f:tell(('The coat tears open, and %s falls out of it.'):format(p.name), 'green', p)
            end
        elseif f.left <= 0 then
            f.taken = nil
            f.m:set_bonus(nil)
            f:hurt(p, 0.45, 'cold', 'It\'s warm in here. There are such a lot of you. You\'ve begun to forget which one you are. It does %d damage to you.')
            f.m:heal(f.m.maxhp // 20)
            f:tell(('The coat opens, and gives %s back. It isn\'t in any hurry. It can always ask again.'):format(p.name), 'red', p)
        end
        return
    end
    if f.coat then
        f.coat = nil
        local share = math.max(LEAST, COAT // #f.players)
        f:tell('He opens the coat. It\'s where all the winters are kept.', 'cyan')
        for _, p in ipairs(f.players) do
            local dealt = p:damage{ amount = share, element = 'cold' }
            p:tell(('The cold goes round among you. Your share of it is %d damage!'):format(dealt), 'red')
        end
        return
    end
    if f.name then
        f.waits = f.waits - 1
        if f.waits > 0 then return end
        local p = f:named(f.name)
        f.name = nil
        if p then called(f, p) end
        return
    end

    if f:falls(0.5, 0.25) then
        f:tell('Two of the nearest get up off their knees. They look very happy.', 'yellow')
        return f:call('winter_march_monsters:crownsman', 2)
    end
    if f:below(0.35) and #f.players > 1 and f:every(TAKES_EVERY, (f.first or f.n)) then
        f.first = f.first or f.n
        local p = f:one()
        f.taken, f.left, f.from = p.name, HOLDS, f.m.hp
        f.m:set_bonus(OPEN)
        f.m:cast(fight.HOLD, p)
        p:tell('The Hollow King puts the coat round you, as you would round a child. It\'s dark. There isn\'t anybody in here. There\'s everybody.', 'red')
        f:tell(('The Hollow King puts his coat round %s, and does it up. He\'s got both sleeves full. Get them OUT.'):format(p.name), 'red', p)
        return
    end
    if f:every(CALL_EVERY, 2) then
        local p = f:one()
        f.name, f.waits = p.name, WAITS
        p:tell(('"%s," says the Hollow King, reading it off nothing. He looks round, politely. "Is there anybody here for %s?" You can\'t open your mouth.'):format(p.name, p.name), 'cyan')
        f:tell(('"%s," says the Hollow King, reading it off nothing. He looks round, politely. "Is there anybody here for %s?"'):format(p.name, p.name), 'cyan', p)
    elseif f:every(CALL_EVERY, 6) then
        f.coat = true
        f:tell('The Hollow King undoes a button. The light goes blue. It might be as well to stand close together.', 'yellow')
    end
end }

fight.word({ 'answer', 'here' }, fighting, function(f, p)
    if not f.name then return p:tell('He hasn\'t asked.') end
    if f.name == p.name then return p:tell('You try to say that you\'re here. It isn\'t for you to say. Somebody else has to.', 'red') end
    local name = f.name
    f.name = nil
    p:tell(('"I am," you say. "I\'m here for %s."'):format(name), 'green')
    f:tell(('"I am," says %s. "I\'m here for %s."'):format(p.name, name), 'green', p)
    f:tell('The Hollow King looks at the one of you, and then at the other. It isn\'t a thing that he\'s got a place for.', 'cyan')
end)

return true
