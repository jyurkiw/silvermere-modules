-- The way through the snow (design/sub_zones.md, "The ways in"). The road ends at a wall of it, and the snow is Ysolde Merrin, who tells the living from the
-- dead as the hospice's monks did: by a bare hand. There's a hollow the size of one, and a pair of gloves left on the post by somebody who had taken them off.
--
-- Whoever she has felt the pulse of once is let in for good, and so is anybody who's quick behind them. A letter from the king opens it too. Going out is
-- never stopped. While the ranks press on her from the north (events/ranks.lua) she can't let anybody through at all.

local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local realm = sm.require('packs.realm.realm')
local kit = sm.require('packs.winter_march.kit')

local M = {}

local OPEN_FOR, BEATS = 60, 2     -- seconds the snow stands open; how many beats of 3 seconds she takes over a hand
local ROAD = sm.id.map('old_trade_road:old_trade_road')
local PASS = sm.id.room('old_trade_road:pass_road_20', ROAD)
local HALL = sm.id.room('old_trade_road:fourways_tower_hall', ROAD)

local open_until, shut_until = 0, 0
local hands = {}                  -- [player] = beats left, hand in the snow
M.ROAD, M.PASS = ROAD, PASS

local function known(p) return sm.saved(p).known == true end
local function lettered(p) return kit.tagged(p, 'kings_answer') ~= nil or realm.has(p, 'royal_city:writ') end

--- She has her back to it: nobody gets through for so many seconds.
function M.shut(seconds) shut_until = sm.now() + seconds end
function M.is_shut() return sm.now() < shut_until end

kit.zone:open_road{
    to = 'drift_mouth',
    name = 'The Snowed Pass',
    desc = [[Snow fills the pass from one wall of rock to the other, higher than a house, and there is no way over. A post by the road is buried to its last notch. Somebody has laid a pair of gloves on
        top of it, side by side. In the snow behind it, about level with your heart, there's a hollow no bigger than a hand, glazed smooth.]],
    via = { to = 'winter_march:drift_mouth', on = {
        before_pass = function(_, p)
            if p.number then return false end      -- a monster
            if M.is_shut() then return 'The snow is shaking, all of it, very finely. It\'s got its back against something. It hasn\'t a hand to spare for you.' end
            if known(p) or sm.now() < open_until then return end
            if lettered(p) then
                p:tell('The snow goes over the lion on the seal, slowly, like a thumb. "He\'s written," says somebody. "Well. He\'s WRITTEN." It opens.', 'cyan')
                return
            end
            return 'You walk up to the snow, and it\'s snow. It\'s as hard as a church.'
        end,
    } },
}

local function at(p) return p.map == ROAD and p.room == PASS end

local function touch(p)
    if not at(p) then return false end
    if known(p) then
        open_until = sm.now() + OPEN_FOR
        p:tell('You lay your palm in the hollow. "You again," says the snow. It goes back from your hand on both sides, blue and deep.', 'cyan')
        p:say_room(('%s lays a hand against the snow, and it opens.'):format(p.name))
        return
    end
    if hands[p.id] then return p:tell('You\'re already leaning on it. Give it a moment.') end
    if p:wearing('Hands') then
        p:tell('Your glove fits the hollow, near enough. It\'s cold through the glove. Nothing else happens.')
        return
    end
    hands[p.id] = BEATS
    p:tell('You lay your bare hand in the hollow. It fits. It burns like a stove, and then it aches to the shoulder, and your hand has stuck.', 'cyan')
    p:say_room(('%s puts a bare hand against the snow, and leans there.'):format(p.name))
    p:damage{ amount = math.max(1, p.maxhp // 20), element = 'cold' }
end

local HANDS = { snow = true, hollow = true, hand = true, palm = true, drift = true }
for _, word in ipairs{ 'touch', 'press', 'put', 'lay', 'place', 'feel' } do
    sm.command{ word = word, min = #word, run = function(p, words)
        if not at(p) then return false end
        for _, w in ipairs(words) do if HANDS[w:lower()] then return touch(p) end end
        return false
    end }
end

sm.on('medium_tick', function()
    if not next(hands) then return end
    local here = {}
    for _, p in ipairs(sm.room.players(ROAD, PASS)) do here[p.id] = p end
    for id, left in pairs(hands) do
        local p = here[id]
        if not p then
            hands[id] = nil
        elseif left > 1 then
            hands[id] = left - 1
            p:tell('Something on the other side lays its hand against yours. It\'s a small one. It keeps still. It seems to be counting.', 'cyan')
        else
            hands[id] = nil
            sm.saved(p).known = true
            open_until = sm.now() + OPEN_FOR
            dbg.log('winter_march', 'pass', 'info', '%s was let in by the hand', p.name)
            p:tell('"Ninety-one," says the snow, very quietly. "That\'s a live one." It lets go of you. A way goes back from the hollow, blue, and just wide enough to go in by, to the north.', 'yellow')
            for _, q in pairs(here) do if q.id ~= id then q:tell('The snow opens, by the post, like a curtain. It won\'t stay open.', 'yellow') end end
        end
    end
end)

local function gloves(p)
    if not at(p) then return false end
    kit.tell(p, { 'They\'re good gloves, a small man\'s size, for the cold. FINCH, says the ink in one cuff. The other says O.', 'It\'s a funny place to have taken your gloves off.' })
end
local function hollow(p)
    if not at(p) then return false end
    kit.tell(p, { 'It\'s been pressed there, and then melted a little, and frozen again, any number of times. There are four fingers and a thumb. You can see the lines in the palm.' })
end
for _, word in ipairs{ 'look', 'read', 'get', 'take' } do
    sm.command{ word = word, min = word == 'look' and 1 or #word, run = function(p, words)
        if not at(p) then return false end
        for _, w in ipairs(words) do
            w = w:lower()
            if w == 'gloves' or w == 'glove' or w == 'post' then
                if word == 'get' or word == 'take' then return p:tell('You leave them. Somebody will be wanting those, on the way home.') end
                return gloves(p)
            end
            if word == 'look' and (w == 'hollow' or w == 'snow') then return hollow(p) end
        end
        return false
    end }
end

for _, word in ipairs{ 'knock', 'dig', 'climb' } do
    sm.command{ word = word, min = #word, run = function(p)
        if not at(p) then return false end
        if word == 'climb' then return p:tell('You get up about nine feet, and then the snow shrugs.') end
        if word == 'dig' then return p:tell('You dig for a bit. When you stop to look, the hole has filled, and the snow has been patted flat.') end
        p:say_room(('%s knocks on the snow.'):format(p.name))
        p:tell('It goes quite still. "They all knock," says somebody in there, and she sounds dreadfully tired. "The dead knock. It doesn\'t tell me anything."', 'cyan')
    end }
end

-- ---------------------------------------------------------------- her pupil

local ABOUT = {
    ysolde = 'who', merrin = 'who', teacher = 'who',
    snow = 'snow', pass = 'snow', drift = 'snow',
}
local TALK = {
    who = { '"Ysolde Merrin?" Pell puts down his cup, and misses the table. "She taught me. All that I know, and I\'ve got about half of it left. She went up to the pass with a letter in her pocket, and that night the SNOW came down. She never did come back for her umbrella."',
        'It\'s in the stand by the door, by itself. It has been dusted.' },
    snow = { '"That\'s hers. That\'s not weather," says Pell. "I\'ve written to it. I\'ve shouted. She can\'t tell who\'s who, you see, not through all that, and there are things up there that can do a voice." He holds his own hand up, and looks at it.',
        '"The brothers used to do it by the wrist. Dead men are very good at knocking, she\'d say, Aldous, and very good at crying, but there\'s one thing they can\'t do. It was terribly important. I did write it down." He looks round at the room. "She made me take my mittens off, I know that."' },
}
sm.command{ word = 'ask', min = 3, run = function(p, words)
    if p.map ~= ROAD or p.room ~= HALL or #words < 2 then return false end
    local who = words[1]:lower()
    if who ~= 'pell' and who ~= 'aldous' and who ~= 'wizard' then return false end
    for i = 2, #words do
        local topic = ABOUT[(words[i]:lower():gsub('[^%w]', ''))]
        if words[i]:lower():match('^edmund') and sm.saved(p).edmund then
            return kit.tell(p, { 'You tell him. Pell doesn\'t make a remark. It\'s the first time that you\'ve known him not to.', '"He was only going up to have a look," says Aldous Pell. "He took my good scarf. He\'s... is he warm?"' })
        end
        if topic then return kit.tell(p, TALK[topic]) end
    end
    return false
end }

M.known = known
return M
