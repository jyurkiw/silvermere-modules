-- The bosses at the end of each part of the march (design/monsters.md, "The bosses"). Each has something that it does, and says so first, and something
-- that can be done about it.

local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.winter_march.bosses.fight')
local kit = sm.require('packs.winter_march.kit')
for _, a in ipairs{ 'a_drift', 'c_field', 'd_halls', 'e_ice', 'f_walls', 'g_hall', 'h_country' } do sm.require('packs.winter_march.areas.' .. a) end

-- ---------------------------------------------------------------- Hugh Dray: the roof comes in where he's digging, and his mules

fight.on{ boss = 'wagon_master', room = 'lead_wagon', round = function(f)
    if f.roof then
        f.roof = f.roof - 1
        if f.roof > 0 then return end
        f.roof = nil
        for _, p in ipairs(f.players) do f:hurt(p, 0.22, 'cold', 'About a ton of snow comes down, and you\'re under it. It does %d damage to you.') end
        f:tell('Hugh Dray looks at the heap, and sighs, and starts again from the beginning.', 'cyan')
        return
    end
    if f:falls(0.6, 0.3) then
        f:tell('"HUP, Bessie," says Hugh Dray. A chain goes tight, back in the dark.', 'yellow')
        return f:call('winter_march_monsters:harness_mule', 1)
    end
    if f:every(6, 4) then
        f.roof = 2
        f:tell('He gets his shovel in overhead, and levers. The roof says something. A thread of snow runs down the back of your neck.', 'yellow')
    end
end }

-- ---------------------------------------------------------------- Ebbet Crole: SIGN HERE. Anybody can say no

local paying = fight.on{ boss = 'paymaster', room = 'pay_table', round = function(f)
    if f.asked then
        f.waits = f.waits - 1
        if f.waits > 0 then return end
        local p = f:named(f.asked)
        f.asked = nil
        if not p then return end
        f:hurt(p, 0.3, nil, 'You see that you\'ve got the pen in your hand. You\'ve signed. It\'s for everything. It does %d damage to you.')
        f.m:heal(f.m.maxhp // 25)
        f:tell(('"Much obliged," says the Paymaster, and blots %s.'):format(p.name), 'yellow', p)
        return
    end
    if f:falls(0.5) then
        f:tell('"NEXT!" shouts the Paymaster. The rope sways. There\'s a queue in it.', 'yellow')
        return f:call('winter_march_monsters:nameless_pike', 2)
    end
    if f:every(5, 3) then
        local p = f:one()
        f.asked, f.waits = p.name, 3
        p:tell('Ebbet Crole turns the ledger round to you, and holds out the pen. "SIGN HERE," he says. You find that you\'re reaching for it.', 'green')
        f:tell(('The Paymaster turns the ledger round. "SIGN HERE," he says to %s.'):format(p.name), 'green', p)
    end
end }
fight.word({ 'no', 'refuse' }, paying, function(f, p)
    if f.asked ~= p.name then return false end
    f.asked = nil
    p:tell('"No," you say. He looks at you over the pen. No one\'s ever said that to him. "Then I shall have to put you down as IN DISPUTE," says the Paymaster, and he can\'t find the page.', 'green')
    f:tell(('"No," says %s.'):format(p.name), 'green', p)
    f.m:stun(1)
end)
fight.word({ 'sign' }, paying, function(f, p)
    if f.asked ~= p.name then return false end
    f.waits = 1
    p:tell('You take the pen. It\'s very cold.', 'red')
end)

-- ---------------------------------------------------------------- Skarde: one bit of roof, and a torch

fight.on{ boss = 'skarde', room = 'burned_seat', round = function(f)
    if f.roof then
        f.roof = f.roof - 1
        if f.roof > 0 then return end
        f.roof = nil
        for _, p in ipairs(f.players) do f:hurt(p, 0.24, 'hot', 'Burning thatch comes down on your head and shoulders, for %d damage!') end
        if f:below(0.4) then
            local dealt = math.max(1, f.m.maxhp // 20)
            f.m:damage{ amount = dealt, element = 'hot' }
            f:tell(('He doesn\'t step out from under it. It does %d damage to Skarde. He doesn\'t look as if he minds.'):format(dealt), 'red')
        end
        return
    end
    if f:falls(0.66) then
        f:tell('Skarde whistles through his teeth. They come out from behind the posts.', 'yellow')
        return f:call('winter_march_monsters:hill_reaver', 2)
    end
    if f:every(5, 3) then
        f.roof = 2
        f:tell('Skarde puts the torch up to the thatch, over all your heads, and holds it there. It begins to smoke. "Everybody in?" he says.', 'yellow')
    end
end }

-- ---------------------------------------------------------------- the Landlady: she breathes in, and then she breathes out

local TABLE = 'rent_table'
local paid = 0         -- until when somebody's rent holds good: her drakes keep to their nursery

kit.on{ words = { 'put', 'pay', 'leave', 'give' }, rooms = { TABLE, 'foot_of_drain' }, item = 'winter_march_monsters:heart_of_ice', run = function(p)
    p:take(sm.id.item('winter_march_monsters:heart_of_ice'), 1)
    paid = sm.now() + 900
    p:tell('You put it down in the dish. It ticks, and all the others take up the time from it. A long way along the gallery something large stops, thinks, and settles its chin.', 'cyan')
end }

fight.on{ boss = 'the_landlady', room = 'landladys_parlour', round = function(f)
    if f.breath then
        f.breath = f.breath - 1
        if f.breath > 0 then return end
        f.breath = nil
        f:tell('It isn\'t like wind. It\'s like a wall. Everything goes white, and there\'s no noise at all.', 'cyan')
        for _, p in ipairs(f.players) do
            f:hurt(p, 0.45, 'cold', 'The Landlady breathes on you, for %d damage!')
            if p.hp > 0 and math.random(100) <= 35 then f.m:cast(fight.HOLD, p) end
        end
        return
    end
    if f:falls(0.66, 0.33) then
        if sm.now() < paid then f:tell('The Landlady calls, down in her chest. Some way off a lot of small voices say that they\'re asleep.', 'yellow') return end
        f:tell('The Landlady calls, down in her chest. They come along the wall, squabbling, with their eyes shining.', 'yellow')
        return f:call('winter_march_monsters:cold_drake', 2)
    end
    if f:every(6, 4) then
        f.breath = 2
        f:tell('The Landlady breathes IN. Your hair blows forward. So does your cloak. All the lights in the ice lean toward her.', 'red')
    end
end }

-- ---------------------------------------------------------------- Rufus Hale: a lit match, going along the floor

local mining = fight.on{ boss = 'captain_engineer', room = 'powder_room', round = function(f)
    if f.fuse then
        f.fuse = f.fuse - 1
        if f.fuse == 1 then f:tell('The spark\'s nearly at the wall. It\'s going round the last corner, in a beautiful even curve.', 'red') end
        if f.fuse > 0 then return end
        f.fuse = nil
        f:tell('One barrel goes. It\'s only the one. He\'d kept it back, to test.', 'red')
        for _, p in ipairs(f.players) do
            local dealt = p:damage{ amount = 240, element = 'hot' }
            p:tell(('The blast takes you off your feet, for %d damage!'):format(dealt), 'red')
        end
        return
    end
    if f:falls(0.5) then
        f:tell('"SAPPERS!" roars Captain Hale. There\'s a scuffling in the wall, and it comes through the wall.', 'yellow')
        return f:call('winter_march_monsters:sapper', 2)
    end
    if f:every(6, 3) then
        f.fuse = 3
        f:tell('Rufus Hale touches the match to the floor. A little spark sets off along it, fizzing, towards the barrels. He follows it with his eyes, like a proud father.', 'yellow')
    end
end }
fight.word({ 'stamp', 'cut', 'pinch' }, mining, function(f, p)
    if not f.fuse then return p:tell('There isn\'t a light on the floor. Not just now.') end
    f.fuse = nil
    p:tell('You get it. It goes out with a small sad noise.', 'green')
    f:tell(('%s puts out the match.'):format(p.name), 'green', p)
    f.m:stun(1)
end)

-- ---------------------------------------------------------------- Sefton Grey: he puts people in his book

fight.on{ boss = 'adjutant', room = 'outer_office', round = function(f)
    local share = f:falls(0.75, 0.5, 0.25)
    if share == 0.75 or share == 0.5 then
        f:tell('Sefton Grey touches the bell on the desk. It doesn\'t ring: there\'s the felt. They come just the same.', 'yellow')
        return f:call('winter_march_monsters:marshals_own', share == 0.5 and 2 or 1)
    elseif share then
        f:tell('"I really can\'t have him disturbed," says Sefton Grey, and opens the side door. It\'s not a room for a horse.', 'yellow')
        return f:call('winter_march_monsters:black_charger', 1)
    end
    if f.listed then
        local p = f:named(f.listed)
        f.left = f.left - 1
        if p then f:hurt(p, 0.09, nil, 'Every man in the room who\'s ever stood in a line turns to look at you. It does %d damage to you.') end
        if f.left <= 0 or not p then
            f.listed = nil
            f.m:set_bonus(nil)
        end
        return
    end
    if f:every(7, 4) then
        local p = f:one()
        f.listed, f.left = p.name, 3
        f.m:set_bonus{ damage_pct = 15 }
        p:tell('Sefton Grey licks his pencil. "And how do you spell that?" he says, and writes your name down under ABSENT WITHOUT LEAVE.', 'red')
        f:tell(('Sefton Grey writes %s down in his book, under ABSENT WITHOUT LEAVE.'):format(p.name), 'yellow', p)
    end
end }

-- ---------------------------------------------------------------- the Chamberlain: manners

local dining = fight.on{ boss = 'chamberlain', room = 'dining_room', round = function(f)
    if f.form then
        f.waits = f.waits - 1
        if f.waits > 0 then return end
        local form, rude = f.form, 0
        f.form = nil
        for _, p in ipairs(f.players) do
            if not f.polite[p.name] then
                rude = rude + 1
                f:hurt(p, 0.32, 'cold', form == 'sit' and 'You\'re still on your feet. The Chamberlain corrects you, for %d damage!' or 'You look it in the place where the eye would be. The Chamberlain corrects you, for %d damage!')
            end
        end
        if rude == 0 then
            f:tell('There\'s nothing to correct. The Chamberlain stands there with its staff up, at a complete loss.', 'green')
            f.m:stun(2)
        end
        return
    end
    if f:falls(0.6, 0.3) then
        f:tell('"Another place," says the Chamberlain. Two of the guests put down their napkins, and get up.', 'yellow')
        return f:call('winter_march_monsters:laid_guest', 2)
    end
    if f:every(5, 3) then
        f.form, f.waits, f.polite = f.turn and 'bow' or 'sit', 2, {}
        f.turn = not f.turn
        f:tell(f.form == 'sit' and 'The Chamberlain knocks its staff on the floor. "DINNER," it says, "is SERVED." All along the table the coats sit forward. It\'s waiting.'
            or 'The Chamberlain puts one glove to its waistcoat, and BOWS to you, very low. It stays down there. It\'s waiting.', 'yellow')
    end
end }
local function manners(form, line, room_line)
    return function(f, p)
        if not f.form then return p:tell('Nobody\'s asked you to.') end
        if f.form ~= form then return p:tell('It isn\'t the moment for that. The whole table draws in its breath.', 'red') end
        f.polite[p.name] = true
        p:tell(line, 'green')
        f:tell(room_line:format(p.name), 'green', p)
    end
end
fight.word({ 'sit' }, dining, manners('sit', 'You sit down in the empty chair, or on the edge of it. You pick up a spoon.', '%s sits down.'))
fight.word({ 'bow', 'curtsey', 'curtsy' }, dining, manners('bow', 'You bow. You go down as low as it did, and you count two.', '%s bows.'))

return true
