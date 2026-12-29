-- The Gate Ward's quests (design/quests.md): Quill's, which begin the main story, the sergeant's and the widow's; and
-- Quill's round of letters for the other zones.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.royal_city.story.book')
local story, kill, see, item = book.story, book.kill, book.see, book.item
local M = {}      -- by name, what a person's JSON file has them say (answers.lua)

story:quest{
    key = 'post', name = 'The Last Post', short = 'The last post', series = 'The Seals of Highcrown', step = 1, level = 26,
    description = 'Porter Quill has had no post for twenty-two years. He wants the sorting house back from Hob Strake\'s tollmen, and '
        .. 'the key to it.',
    ask = {
        'The porter holds your bundle in both hands. "They told me there wasn\'t any," he says. "Every month. Nothing\'s come, Quill. Sign here."',
        '"It wants sorting. That\'s the law, and it\'s the only one I\'ve got. The sorting house is east along the yard, and Hob Strake\'s tollmen '
            .. 'sleep in it. One of his sergeants has the key on a ring. Would you see to it? I\'d go myself," he says, and looks at '
            .. 'his hands.',
    },
    waiting = '"The sorting house, and the key," says the porter. "His sergeants keep to the houses off the lanes. I\'ll mind the desk."',
    objectives = { kill('tollmen', 12, 'Tollmen turned out', 'royal_city_monsters:tollman', 'royal_city_monsters:toll_sergeant') },
    places = { see('house', 'sorting_house', 'The sorting house') },
    bring = { item('royal_city_monsters:sorting_key', 1, 'the sorting-house key') },
    done = {
        'The porter turns the key over and over. Then he takes down a round stamp, breathes on it, and stamps the back of his own hand.',
        '"Sorted," he says. "Now listen. There were nineteen letters for the King in the last bags, from the Marshal. I handed them up myself. '
            .. 'The King told the city that he\'d never had one."',
        '"Somebody ought to ask him. You can\'t just walk in. It takes a PETITION, with the SEAL of every ward on it. The council forgot to '
            .. 'do away with it, and I never reminded them. I keep the Gate\'s seal. You have it. Go and see Joan Tully at the Weigh House, up '
            .. 'in the Market."',
    },
    pay = { exp = 120000, gold = 60 }, mark = 'gate',
}
M.quill = story:giver{ quests = { 'post' },
    idle = '"The Weigh House, the Guildhall, the Harbour Reeve," says the porter, counting on his fingers. "The Temple, the Archive, the Warrens, '
        .. 'the Heights. Then the herald at the palace. If you want to do a kindness, ask me about LETTERS."' }

story:quest{
    key = 'strake', name = 'Black Hob\'s Toll', short = 'Black Hob\'s toll', level = 26,
    description = 'Sergeant Colley is all the watch that the Gate Ward has left. He\'d like the Toll House back.',
    ask = '"He sits in the king\'s own Toll House and charges people for the road," says the sergeant. "I counted, once. He has thirty, and I '
        .. 'have me. When he blows that whistle they all come. If he couldn\'t blow it..." He looks at the pegs. "You\'d want friends."',
    waiting = '"He\'s still there," says the sergeant. "I can hear the till from here."',
    objectives = { kill('strake', 1, 'Black Hob Strake', 'hob_strake') },
    done = '"Is it quiet?" says the sergeant. He gets up and opens the window. "It\'s quiet." He takes down his cloak. "I might walk round," he says.',
    pay = { exp = 120000, gold = 150 }, mark = 'strake',
}
M.colley = story:giver{ quests = { 'strake' },
    idle = '"I walked as far as the pump last night," says the sergeant. "There and back."' }

story:quest{
    key = 'dogs', name = 'Struck Off', short = 'Struck off', level = 26,
    description = 'The gate\'s mastiffs were struck off the strength, and nobody told the mastiffs. The widow Marl wants their collars back, '
        .. 'so that she can say their names.',
    ask = '"There were forty, and my husband had the feeding of them," says the widow. "The council struck them off, to save on bones. They '
        .. 'don\'t know anybody now. It\'s no kindness to leave them. But bring me the collars, would you? I had all of them as pups."',
    waiting = '"They lie up under the wall," says the widow. "You\'ll hear them breathing."',
    objectives = { kill('dogs', 10, 'Ward mastiffs put down', 'royal_city_monsters:ward_mastiff') },
    bring = { item('royal_city_monsters:mastiff_collar', 5, 'a brass dog collar') },
    done = 'The widow reads the numbers off the collars with her thumb. "Captain," she says. "Biscuit. Old Mary. Thief. Oh, and Button." She hangs '
        .. 'them by the fire, where it\'s warm.',
    pay = { exp = 90000, gold = 50 },
}
M.hepsy = story:giver{ quests = { 'dogs' }, idle = '"You can stroke Duchess," says the widow. "Not Baron. Baron\'s particular."' }

-- ---------------------------------------------------------------- the round: a letter for somebody in each zone

-- by the zone's pack: what's posted, and the marks that say it came. Highcrown's own is delivered here (story/warrens.lua).
local ROUND = {
    { pack = 'royal_city', to = 'Tansy Rook, in Lamp Court. That\'s the Warrens, north of the docks', marks = { 'royal_city:post' } },
    { pack = 'red_valley', to = 'Tam Corrie, in the Red Valley, by the southeast road', marks = { 'red_valley:post' } },
    { pack = 'west_wood', to = 'Jennet Pask, of Hollinby, by the west road', marks = { 'west_wood:post', 'west_wood:letter' } },
    { pack = 'sallow_mere', to = 'Nan Ferrier, at the ferry, by the east road', marks = { 'sallow_mere:post' } },
    { pack = 'high_fells', to = 'Dagna Deepdelve, up in the Fells, by the northwest road', marks = { 'high_fells:post' } },
    { pack = 'winter_march', to = 'Serjeant Finch, of the Marshal\'s Own, at the pass', marks = { 'winter_march:post' } },
}

local function delivered(p, r)
    for _, m in ipairs(r.marks) do if realm.has(p, m) then return true end end
    return false
end

local function installed(r) return realm.installed(r.pack) ~= nil end

local function round_done(p)
    for _, r in ipairs(ROUND) do if installed(r) and not delivered(p, r) then return false end end
    return true
end

local function carries(p, i)
    for _, c in ipairs(p:carries()) do if c == i then return true end end
    return false
end

-- Every letter of the round that isn't delivered and isn't in the player's pack.
local function hand_out(p)
    local n = 0
    for _, r in ipairs(ROUND) do
        local letter = sm.id.item('letter_' .. r.pack)
        if installed(r) and not delivered(p, r) and not carries(p, letter) then
            p:give(letter)
            p:tell(('"%s," says the porter, and gives you a letter.'):format(r.to))
            n = n + 1
        end
    end
    return n
end

story:quest{
    key = 'round', name = 'The Undelivered Post', short = 'Undelivered post', level = 26, after = { 'post' },
    description = 'The night that the gate was shut, the last bags for all six roads were left at the side of the road. Some of the letters can still be '
        .. 'read. Porter Quill would like them delivered.',
    not_yet = '"They want sorting first," says the porter. "And I\'ve nowhere to sort them."',
    ask = '"I\'ve dried them on the stove," says the porter. "Most are past saving. These aren\'t. It\'s twenty-two years, I know. But it\'s stamped."',
    on_start = hand_out,
    waiting = function(p)
        if hand_out(p) == 0 then return '"There\'s one at least still to go," says the porter. "Look in your bag."' end
    end,
    deeds = { { id = 'round', text = 'Every letter delivered' } },
    done = {
        'The porter takes out a ledger as thick as a doorstep, finds a page, and rules a line across the bottom of it with great care.',
        '"Nothing outstanding," he says. He reads it again. Then he takes off his cape and puts it round your shoulders. "You\'ll want this. It gets '
            .. 'wet, on the road."',
    },
    pay = { exp = 150000, items = { sm.id.item('porters_cape') } }, mark = 'round',
}

M.quill_round = story:giver{ quests = { 'round' }, idle = '"Nothing outstanding," says the porter, and pats the ledger.' }

-- the marks are other packs' to give, so whether they all have been is looked at as the player comes to the desk
sm.room.on('after_enter', { map = book.zone.map, rooms = { book.zone:room('gatehouse') }, who = 'player' }, function(_, p)
    if story:state(p, 'round') == 'active' and round_done(p) then story:deed(p, 'round', 'round') end
end)

M.ROUND, M.round_done, M.hand_out = ROUND, round_done, hand_out
return M
