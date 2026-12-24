-- What a player can do with the march that isn't a quest: Marget's tea, a fire in a pit, the waybill on its spike, what's written on things in a pack.

local sm = sm or require('tools.mock_sm.mock_sm')
local book = sm.require('packs.winter_march.story.book')
local cold = sm.require('packs.winter_march.cold')
local dbg = sm.require('packs.debugger.debugger')
local things = sm.require('packs.winter_march.items.things')
sm.require('packs.winter_march.monsters.f_walls')
local story, kit = book.story, book.kit

local M = {}

-- ---------------------------------------------------------------- tea

local TEA = 600   -- seconds it holds the cold off

sm.clause('winter_march_tea', function(p)
    cold.warmed(p, TEA)
    p:tell('It\'s brown, and there\'s something in it. It goes down like a hot nail, and stays there, about the third button. You\'ll be warm for a bit.', 'yellow')
end)

-- ---------------------------------------------------------------- fires

M.PITS = { 'first_pit', 'second_pit', 'third_pit', 'fourth_pit' }
M.BRAZIERS = { 'first_brazier', 'second_brazier', 'third_brazier', 'fourth_brazier' }
local LASTS, WATCH = 300, 5     -- seconds a fire burns; beats of 3 seconds somebody has to stay by a brazier
local FAGGOT = sm.id.item('faggot')
local drifted = 0               -- when the pits can be lit again, after a storm (events/storm.lua)
local watching = {}             -- [player] = { room, name, left }

--- The pits are full of snow for so many seconds.
function M.drift(seconds)
    drifted = sm.now() + seconds
    for _, r in ipairs(M.PITS) do cold.douse(kit.zone:room(r)) end
end

local function light(p, room)
    if #kit.wild_here(p) > 0 then return p:tell('You\'d want both hands for it. You\'ve somebody to see to first.') end
    p:take(FAGGOT, 1)
    cold.fire(p.room, LASTS)
    dbg.log('winter_march', 'cold', 'info', '%s lit %s', p.name, room)
    p:say_room(('%s sets light to a faggot, and it catches.'):format(p.name))
end

kit.on{ words = { 'light', 'burn' }, rooms = M.PITS, run = function(p, _, room)
    if cold.lit(p.room) then return p:tell('It\'s going nicely.') end
    if sm.now() < drifted then return p:tell('The pit\'s been drifted full. You\'d have to dig for an hour to find the bottom.') end
    if not kit.carries(p, FAGGOT) then return p:tell('There\'s nothing here that would burn. There hasn\'t been for twenty-two years.') end
    light(p, room)
    if not cold.lit(p.room) then return end
    kit.tell(p, 'It takes. It goes up yellow, and it\'s the only yellow thing for miles.', 'yellow')
    p:tell('All down the lines there\'s a small dry sound. It\'s frost, cracking, at the neck. They\'ve every one of them turned his head.')
end }

kit.on{ words = { 'light', 'burn' }, rooms = M.BRAZIERS, run = function(p, _, room)
    if cold.lit(p.room) then return p:tell('It\'s going nicely.') end
    if not kit.carries(p, FAGGOT) then return p:tell('There\'s nothing in the basket but cinders.') end
    light(p, room)
    if not cold.lit(p.room) then return end
    kit.tell(p, 'It catches, and the wind gets hold of it, and it leans over flat and roars.', 'yellow')
    if not book.on(p, 'fires') or story:did(p, 'fires', room) then return end
    watching[p.id] = { room = p.room, name = room, left = WATCH }
    p:tell('Something\'s climbing. You can hear it: tick, tick, tick, up the outside of the wall.', 'red')
    for _ = 1, 2 do
        local m = sm.room.spawn(p.map, p.room, { monster = sm.id.monster('rime_climber'), crowd = true, no_delay = true })
        if m then m:anger(p) end
    end
end }

sm.on('medium_tick', function()
    if not next(watching) then return end
    local here = {}
    for _, p in ipairs(sm.players()) do here[p.id] = p end
    for id, w in pairs(watching) do
        local p = here[id]
        if not p then watching[id] = nil
        elseif p.room ~= w.room or not cold.lit(w.room) then
            watching[id] = nil
            cold.douse(w.room)
            p:tell('Behind you the fire goes out, all at once, as if somebody had sat on it.', 'red')
        else
            w.left = w.left - 1
            if w.left <= 0 and #kit.wild_here(p) == 0 then
                watching[id] = nil
                p:tell('It\'s taken. You look over the parapet, on the south side. A long way down, in the third line, somebody has looked round.', 'yellow')
                story:deed(p, 'fires', w.name)
            end
        end
    end
end)

-- ---------------------------------------------------------------- the wagon, and the way out of a hole

kit.on{ words = { 'get', 'take', 'read' }, rooms = { 'lead_wagon', 'tally_wagon' }, what = { 'waybill', 'waybills', 'paper' }, run = function(p, _, room)
    if room == 'tally_wagon' then return p:tell('They\'re the quartermaster\'s copies, and the ink has run. The lead wagon would have the fair one.') end
    if book.holds(p, 'waybill') then return false end
    if not book.on(p, 'train') then return p:tell('There\'s a sheet on a spike by the driver\'s seat. It isn\'t addressed to you.') end
    p:tell('You take it off its spike, by the seat. The spike\'s been rubbed bright. He\'s been reading it over.', 'yellow')
    p:give(sm.id.item('waybill'))
end }

-- ---------------------------------------------------------------- reading

for id, text in pairs(things.TEXTS) do
    local names = { waybill = { 'waybill' }, roll_leaf = { 'leaf', 'roll' }, unsent_letter = { 'letter' }, half_stave = { 'stave' }, whole_stave = { 'stave' }, day_book = { 'book', 'daybook' }, finch_note = { 'note' }, hatch_reply = { 'tooth' } }
    if names[id] then
        kit.on{ words = { 'read' }, item = id, what = names[id], run = function(p) kit.tell(p, text) end }
    end
end
kit.on{ words = { 'read' }, item = 'relief_sheet', what = { 'sheet', 'paper' }, run = function(p)
    p:tell('"Sir. Yours of the nineteenth to hand." It\'s signed, Sergeant Orla Finch. The rest is for other people to put.')
end }
kit.on{ words = { 'read' }, item = 'relief_answer', what = { 'answer', 'sheet', 'letter' }, run = function(p)
    p:tell('"Sir. Yours of the nineteenth to hand. We are sorry for the delay." There are eight names, and what each has put. Yours is the last.')
end }

return M
