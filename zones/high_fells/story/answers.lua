-- What the fells' people have to say to what's been done in other zones. Each does nothing without that zone's pack.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')
local words = sm.require('packs.high_fells.story.words')
sm.require('packs.high_fells.monsters.people')

-- ---------------------------------------------------------------- royal_city's undelivered letter, found by its tag

local LETTER, POST = 'post_high_fells', 'high_fells:post'

sm.clause('high_fells_letter', function(p)
    if realm.has(p, POST) then
        return p:tell('It\'s pinned up over her bed, next to the first of the arches. She\'s drawn a pin in on that one now, very small, and an arrow.')
    end
    for _, i in ipairs(p:carries()) do
        if sm.item(i):has_tag(LETTER) then
            if not p:add_exp(60000) then
                return p:tell('"You\'re asleep on your feet," says Dagna. "Whatever it is, train first, and then give it me."')
            end
            p:take(i)
            p:tell('"That\'s her writing," says Dagna. "It\'s got my NAME on it. I was six." She opens it as if it might go off.')
            p:tell('"Dagna. When you\'re big enough to hold a mallet, somebody\'ll tell you that I broke it. I didn\'t. It\'s forty-one stones and ONE PIN. The pin\'s the one on the near side, under the lip, to the left of the stair. Pull that, and they come down; '
                .. 'put it back, and they\'ll stay up. I\'ve numbered them for you. Mind your thumbs. G."')
            p:tell('She reads it out twice. Then she goes along the stones with her hand on them, one by one, and doesn\'t say anything, and you find something to look at in the river.')
            realm.mark(p, POST)
            return
        end
    end
    p:tell('"Nobody writes to me," says Dagna. "There\'s no post, this side. There\'s a bag of it down at the city that never went out, a carter said. I expect that it\'s all bills."')
end)

-- ---------------------------------------------------------------- west_wood's sprig

sm.clause('high_fells_sprig', function(p)
    local found, sprig = false, nil
    if realm.installed('west_wood') then found, sprig = pcall(sm.id.item, 'west_wood:alder_sprig') end
    if found and words.carries(p, sprig) then
        p:tell('Marit takes it by the end, and smells it, and shuts her eyes. "She\'s still growing, then," she says. "The old lady."')
        p:tell('"Every perch in the yard\'s alder. She gave us the first, for not building in her wood. It\'s the only stuff they won\'t bite through. You put a green bit in with a new one, the first night, and it settles. Fenn\'s down to twigs." She gives it back to you, and keeps one leaf.')
        return
    end
    p:tell('"Alder," says Marit. "It\'s what they\'ll sleep on. It\'s got to be given, you can\'t cut it. I haven\'t seen a green bit in twenty years."')
end)

-- ---------------------------------------------------------------- winter_march's answer

local ANSWER = 'winter_march:answer'
local function answer(who, heard, not_heard)
    sm.clause('high_fells_answer_' .. who, function(p)
        for _, line in ipairs(realm.has(p, ANSWER) and (type(heard) == 'function' and heard(p) or heard) or not_heard) do p:tell(line) end
    end)
end
answer('dagna', { '"So it was only soldiers," says Dagna. "And nobody had told them why, either." She lets the handle go round by itself. "All that way up there, and they never knew that there was a bridge down for it. I\'ll build it wider. They\'ll want to come home four abreast."' },
    { '"I\'ve only questions," says Dagna. "They\'re mostly about arches."' })
answer('rafe', { '"Relieved," says Rafe. "Properly? In writing?" He takes the brass badge off, and rubs it with his cuff, and puts it back on. "Then somebody\'ll be along to do me, I expect. I\'ll wait. I wouldn\'t want them to find it shut."' },
    { '"Nobody\'s answered me since the bridge," says Rafe. "I send in my returns by arrow."' })
answer('bera', { '"Them," says Old Bera. "I heard them stop. Two hundred boots." The wren puts its head out. "It\'s a great relief to the hill, when people stop marching on it."' },
    { '"To what?" says Old Bera. It\'s dark by the time that she says it. "You\'ll have to give me a run at it."' })
answer('marit', { '"Then the pass is open," says Marit. She\'s looking north. "They\'ll have letters. Twenty-two years of letters, and we\'re the royal post." She shouts out of the door for somebody to wake up Boswell.' },
    { '"The answer to most things is mutton," says Marit.' })
answer('nib', function(p)
    local lines = { '"They\'ve gone HOME?" says Nib. "All the lads? Did they look all right? Had they got coats?" He folds the apron again. "I ought to have put more in the soup."' }
    if realm.has(p, 'winter_march:thanks') then
        lines[#lines + 1] = 'He\'s got a note in the pocket of the apron. He\'s read it until it\'s coming apart. "It\'s from the hands," says Nib.'
    end
    return lines
end, { '"I don\'t know any answers," says Nib. "I only know where things go."' })
