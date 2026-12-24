-- The palace's quests (design/quests.md): the petition, the cook's and the keeper of pictures', and the king's own, which end
-- the story here and send it on to the Winter March.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local book = sm.require('packs.royal_city.story.book')
sm.require('packs.royal_city.items.keepsakes')
sm.require('packs.royal_city.monsters.palace')
sm.require('packs.royal_city.monsters.below')
sm.require('packs.royal_city.monsters.heights')
local story, kill, see, item, zone = book.story, book.kill, book.see, book.item, book.zone

local SEALS = { 'market', 'crafts', 'docks', 'temple', 'scholars', 'warrens', 'heights' }

local function carries(p, i)
    for _, c in ipairs(p:carries()) do if c == i then return true end end
    return false
end

story:quest{
    key = 'petition', name = 'Any of Mine May Ask', short = 'Any of mine may ask', series = 'The Seals of Highcrown', step = 9, level = 31,
    after = { 'post', 'seal_mkt', 'seal_crf', 'seal_dck', 'seal_tmp', 'seal_sch', 'seal_war', 'seal_hgt' },
    description = 'A petition with the seal of every ward on it must be put before the king. It\'s the law, and the herald is bound to announce it, when there\'s a way through to '
        .. 'the doors.',
    not_yet = '"It wants the seal of every ward," says the herald. "All eight, with the Gate\'s. I\'ve a list. I\'ve never had to use it." He counts your ribbons. "Not yet," he says. '
        .. 'You can\'t tell if he\'s sorry.',
    ask = {
        'Tobias Venn counts the ribbons twice, and then he sits down on the floor. "It\'s all of them," he says. "Oh dear. I shall have to do it."',
        '"I\'m to walk before you with the trumpet, and they\'ll try and stop us. The black sashes. They\'ve orders. If there were fewer of them about in the galleries, when I got to the '
            .. 'doors? I\'m not a brave man," says the herald, and pulls down his tabard. "But I\'m loud."',
    },
    waiting = '"There\'s still a good many sashes," says the herald. "I\'m practising. I\'m doing it with the sock in."',
    objectives = { kill('sashes', 12, 'Council guards seen off', 'council_halberdier', 'black_rod') },
    done = {
        'The herald throws the sock into the fire. He walks to the Lions\' Door with his chin up and his knees knocking, and he blows that trumpet as if it were the end of the world.',
        '"THE CITY OF HIGHCROWN," bawls Tobias Venn, "TO SEE THE KING!" And the old man in white plate steps out of the way.',
        '"Straight on, to the east," whispers the herald. "He\'s nice. Mind your boots."',
    },
    pay = { exp = 150000, gold = 60 }, mark = 'petition',
    on_finish = function(p)
        for _, s in ipairs(SEALS) do p:take(sm.id.item('seal_' .. s), 1) end
    end,
}
story:giver{ clause = 'royal_city_venn', quests = { 'petition' }, idle = '"Did you hear the top note?" says Tobias Venn. "I didn\'t know that I\'d got one."' }

-- ---------------------------------------------------------------- the king

story:quest{
    key = 'cellar', name = 'Nineteen Letters', short = 'Nineteen letters', series = 'The Seals of Highcrown', step = 10, level = 31, after = { 'petition' },
    description = 'King Aldric has been told for twenty-two years that Marshal Ash turned traitor, and never wrote. If there were letters, they\'ll be wherever the council keeps what it '
        .. 'doesn\'t tell him.',
    not_yet = '"Tobias didn\'t say who you were," says the King. "He generally does."',
    ask = {
        'The King reads the petition. It takes him a long time. He goes back to the third line. "Nineteen," he says. "He says here that there were nineteen. The porter would know, wouldn\'t '
            .. 'he? He used to let me stamp things."',
        '"I\'ve never been told anything about any letters. I can\'t think that Osric would. He\'d only want to spare me." He gets up, and walks to the painted window, and puts his eye to a '
            .. 'scratch in the paint.',
        '"There\'s a door behind his chair," says the King, without turning round. "In the council chamber, down through the south gallery. They think I don\'t know. I hear them go down. Would you '
            .. 'go, and look? I would rather know. I think that I\'d rather. Bring me what\'s there."',
    },
    waiting = '"Behind the end chair," says the King. "Please be quick. I\'ve begun to remember things."',
    places = { see('shelf', 'marshals_box', 'The shelf with a lamp on it'), see('chairs', 'five_chairs', 'The room with five chairs') },
    objectives = { kill('hand', 12, 'Servants of the closed hand', 'cellar_guard', 'sealed_dead', 'hand_clerk') },
    bring = { item('marshals_letters', 1, 'the box of letters') },
    done = {
        'The King takes the box on his knees. He knows the seal. He reads the first one, and laughs out loud at the joke about the cooking. By the ninth he isn\'t laughing. He reads all of '
            .. 'them, in order. Nobody in the hall moves.',
        '"I don\'t ask you to come," says the King. "I ask you to answer." He says it twice. Then he says, "He was at the pass. He was there all the time. He was holding it, and I had them '
            .. 'take the handle off the gate."',
        'He sits there. He looks a good deal older, and more like the coins. "Osric will be down there, still," he says. "He\'ll have a good reason. He always has. ASK me about the COUNCIL, when '
            .. 'you\'ve got your breath."',
        'He pulls a ring off his finger. It takes some doing. "That\'s the one that they never got hold of. I\'d like somebody to have it who\'s been outside."',
    },
    pay = { exp = 1100000, gold = 400, items = { sm.id.item('lion_signet') } }, mark = 'letters',
}
story:giver{ clause = 'royal_city_king', quests = { 'cellar' },
    idle = 'The King has the letters in his lap, in order. "I keep thinking of what I ought to have said," he tells you. "It\'s very short. I\'ve an ANSWER, if there were anybody to take it."' }

story:quest{
    key = 'council', name = 'The Room Without a Door', short = 'The room without a door', series = 'The Seals of Highcrown', step = 11, level = 32, after = { 'cellar' },
    description = 'The Chancellor sits in a room like the king\'s, under the king\'s. The king wants his chain of office back, and the handle of the gate.',
    not_yet = '"They\'ve been very patient with me," says the King. He frowns. "I\'ve wondered, now and then, what about."',
    ask = {
        '"Dorcas Pyke went down the river last night," says the King, "in her own barge. Edric Sallis has shut himself in with his cuttings. The Warden\'s gone home, and says that he\'s ill. That '
            .. 'only leaves Osric. He taught me to ride."',
        '"I ought to go myself. I got as far as the chair, and my legs wouldn\'t. So I\'m asking. He was the best sword in the city, and he isn\'t alone, and he won\'t stop talking. Don\'t go with '
            .. 'fewer than you can get. Bring me the chain. And there\'s the handle. If I know him, he\'ll have kept it. He never could throw a thing away."',
    },
    waiting = '"He\'ll be at the very bottom of it," says the King. "He\'d think that was fitting."',
    objectives = { kill('thane', 1, 'Chancellor Osric Thane', 'chancellor_thane') },
    bring = { item('gate_handle', 1, 'the handle of the gate') },
    done = {
        'The King puts the chain down without looking at it. He takes the handle in both hands. It\'s a plain thing, only a ring on a plate. It\'s worn bright on the inside.',
        '"It\'s so light," says King Aldric. He sends for a smith. He sends for the porter. Then he says he\'ll carry it down there himself, tomorrow, on foot, by the main road, and '
            .. 'if they want to throw things then they can.',
    },
    on_finish = function(p) p:take(sm.id.item('chancellors_chain'), 1) end,
    pay = { exp = 450000, gold = 800 }, mark = 'handle',
}
story:giver{ clause = 'royal_city_king_council', quests = { 'council' },
    idle = '"There isn\'t one," says the King. "I\'ve asked a Mrs. Rook to come and see me. And a Miss Tully. They said they were busy. They said Thursday."' }

-- The answer: for Marshal Ash, in the Winter March, which is another pack's (../../../design/realm/README.md). It isn't given out where
-- there's no Winter March to take it to.

local ANSWER = sm.id.item('kings_answer')
local THRONE = zone:room('throne')
-- each zone's own end of the story, which the king pays for as well
local FRIENDS = { { 'red_valley:vail', '"The Dame\'s at rest, they tell me. That was one of mine to see to."' }, { 'west_wood:alder', '"The wood\'s open. I signed for those trees. I never '
    .. 'asked whose they were."' }, { 'sallow_mere:sluice', '"There\'s a ferry again, at the Mere. I\'d a man on that river called Davy, who couldn\'t cook."' }, { 'high_fells:bridge',
    '"The bridge is up. She only took a pin out, it turns out. I\'ve had her down as a traitor, as well."' } }

local function march() return realm.installed('winter_march') ~= nil end

local ANSWER_QUEST = {
    key = 'answer', name = 'The King\'s Answer', short = 'The King\'s answer', series = 'The Seals of Highcrown', step = 12, level = 34,
    after = { 'cellar', march },
    description = 'Twenty-two years late, King Aldric has answered his Marshal. It\'s to be put into the hands of Corvane Ash, at the pass, wherever he now stands; and the Marshal\'s sword '
        .. 'brought back.',
    not_yet = function(p)
        if story:state(p, 'cellar') ~= 'complete' then return '"I\'d answer him, if he\'d written," says the King. "That\'s the whole of it. He never wrote."' end
        if not march() then
            return { 'The King has a sheet of paper on his knee. "I\'ve written it," he says. "I got it down to a page."',
                '"The pass is shut. It\'s the snow, and it isn\'t only the snow. There\'s nobody could get through, yet. I\'ll keep it by me. I\'ve got rather good at waiting. This time I '
                    .. 'know what for."' }
        end
        return '"Not yet," says the King. He looks at you, not unkindly. "I\'ve sent enough people up that road who weren\'t ready to go."'
    end,
    ask = {
        'The King takes a paper from inside his coat. It\'s been folded and unfolded till it\'s soft. "I wrote forty," he says. "This is the one that doesn\'t explain."',
        '"I\'m told that he\'s still up there. I\'m told that they all are. I\'m told that it isn\'t," and he stops, and tries again. "That I mightn\'t know him. I don\'t want you to fight him. I '
            .. 'want him to have this. In his own hand. He asked me for an answer."',
        '"If he\'ll give you his sword, bring it to me, and I\'ll know he\'s been relieved. If he won\'t, then I\'ve been too long about it, and you must do whatever you have to. North, from '
            .. 'Fourways. Straight on up."',
        'He gives you the letter. Then he shakes your hand, as you would with somebody going a long way.',
    },
    on_start = function(p)
        p:give(ANSWER)
        realm.mark(p, 'royal_city:writ')
    end,
    waiting = function(p)
        if not realm.has(p, 'winter_march:answer') and not carries(p, ANSWER) then
            p:give(ANSWER)
            return '"I kept a copy," says the King. "I know it by heart. Take it."'
        end
        return '"Did he read it?" says the King. "No. Don\'t tell me till it\'s done."'
    end,
    deeds = { { id = 'read', text = 'The Marshal has his answer' } },
    -- the sword is the Winter March's: it's found by its tag, as somebody comes in with it
    bring = { { item = -1, count = 1, text = 'the Marshal\'s sword' } },
    done = {
        'The King sees the sword before he sees you. He comes down all seven steps, and takes it, and holds it against him the way that you\'d hold a coat.',
        '"What did he say?" says the King. You tell him. He makes you tell him again.',
        '"He asked me to answer," says Aldric. "And I did, in the end. It\'s not much, is it? But I did." Outside, down the hill, somebody has got the gate open, and it\'s letting in a wind '
            .. 'that smells of snow, and grass, and miles and miles of road.',
    },
    pay = { exp = 8000000, gold = 1000 }, mark = 'answered',
    on_finish = function(p)
        for _, f in ipairs(FRIENDS) do
            if realm.has(p, f[1]) then
                p:tell(f[2] .. ' says the King.')
                p:add_exp(1000000)
            end
        end
    end,
}
story:quest(ANSWER_QUEST)
story:giver{ clause = 'royal_city_king_answer', quests = { 'answer' },
    idle = 'There\'s a second sword on the arm of the throne, beside the King\'s. He\'s got one hand on it. "We\'re only sitting," he says.' }

sm.room.on('after_enter', { map = zone.map, rooms = { THRONE }, who = 'player' }, function(_, p)
    if story:state(p, 'answer') ~= 'active' then return end
    if realm.has(p, 'winter_march:answer') then story:deed(p, 'answer', 'read') end
    for _, i in ipairs(p:carries()) do
        if sm.item(i):has_tag('marshals_sword') then ANSWER_QUEST.bring[1].item = i; break end
    end
end)

-- ---------------------------------------------------------------- the household

story:quest{
    key = 'portrait', name = 'Hung on the Stairs', short = 'Hung on the stairs', level = 32,
    description = 'The king\'s painted ancestors have come down off the walls, and Agnes Lisle wants them back up.',
    ask = '"It\'s from having the roads painted out," says Agnes Lisle. "They\'ve nothing behind them, so they\'ve come forward. You can\'t hurt them. It\'s linseed. Knock them back into their '
        .. 'frames, and go and see if she\'s all right, would you? The Queen. Up the great stair. I haven\'t dared."',
    waiting = '"They like the long gallery," says Agnes. "They\'ve got the light there."',
    objectives = { kill('shades', 14, 'Portraits put back', 'portrait_shade') },
    places = { see('queen', 'queens_room', 'The Queen\'s picture') },
    done = '"Still laughing?" says Agnes Lisle. "And the road\'s still there?" She gets a sponge out of the bucket, wrings it, and walks up to the nearest hill. "Right," she says.',
    pay = { exp = 160000, gold = 120 }, mark = 'portraits',
}
story:giver{ clause = 'royal_city_agnes', quests = { 'portrait' }, idle = '"That\'s Fourways," says Agnes Lisle, with her nose an inch from it. "Look. Somebody\'s left a cart out."' }

story:quest{
    key = 'kitchen', name = 'A Pinch of Something', short = 'A pinch of something', level = 32,
    description = 'Somebody puts a little grey something into the king\'s soup every night, to keep him easy. Martha Dunn wants it stopped before it gets to the table.',
    ask = '"It isn\'t to kill him," says Martha. "I worked that out. It\'s to keep him comfortable. It\'s those pages, they carry it up their sleeves. I\'ve lost four mice. Bring me what they\'ve '
        .. 'got on them, and look in the still room, off the back passage, and tell me if it\'s jam."',
    waiting = '"Listen for them," says Martha. "You won\'t hear them. That\'s how you\'ll know."',
    objectives = { kill('pages', 12, 'Silent pages stopped', 'silent_page') },
    places = { see('still', 'poisoners_closet', 'The still room') },
    bring = { item('poison_vial', 4, 'a little grey vial') },
    done = 'Martha pours the vials down the sink, and it takes the shine off. She fills a bowl from the tureen, and eats the lot, standing, looking at the clock. "Needs salt," she says, and wipes '
        .. 'her eyes.',
    pay = { exp = 160000, gold = 100 }, mark = 'soup',
}
story:giver{ clause = 'royal_city_martha', quests = { 'kitchen' }, idle = '"He asked for seconds," says Martha Dunn. "And then he asked what day it was."' }

return { SEALS = SEALS }
