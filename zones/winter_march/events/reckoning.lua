-- The Reckoning (design/events.md, 3): the Hollow King's bailiffs come over the wall to three places at once. They're there to take in men whom nobody has come for in
-- twenty-two years, and they've got it all worked out on a slate. It takes them four minutes.

local sm = sm or require('tools.mock_sm.mock_sm')
local events = sm.require('packs.events.events')
local kit = sm.require('packs.winter_march.kit')
local pay = sm.require('packs.winter_march.events.pay')
sm.require('packs.winter_march.areas.f_walls')
sm.require('packs.winter_march.monsters.h_country')

local ID, MAP = 'march_reckoning', kit.zone.map
local COUNTS, STANDS, EXP = 8, 120, 600000      -- long ticks a party needs; long ticks the taken are there; experience
local RECKONER, MAN, TAKEN = sm.id.monster('reckoner'), sm.id.monster('called_bailiff'), sm.id.monster('taken_serjeant')
pay.kinds(ID, { 'reckoner', 'called_bailiff', 'taken_serjeant' })
local PLACES = { 'first_brazier', 'over_the_gate', 'fourth_brazier' }
local function room(id) return { map = MAP, room = kit.zone:room(id) } end

events.define{
    id = ID, name = 'The Reckoning',
    when = { every = { 300, 540 }, first = { 90, 240 }, players = 1 },
    limit = COUNTS + STANDS + 4, monsters = 10, first = 'counting', not_with = { 'march_ranks', 'march_storm' },
    stages = {
        counting = {
            enter = function(ev)
                ev:say({ map = MAP }, 'There\'s a sound from up on the wall like somebody telling beads. It\'s coming from the west end. It\'s coming from over the gate. It\'s coming from the east.', 'yellow')
                for _, id in ipairs(PLACES) do ev:band('party', { RECKONER, MAN, MAN }, { place = id }, room(id)) end
            end,
            tick = function(ev)
                local left = ev:bands('party')
                if #left == 0 then return ev:finish('won') end
                for _, b in ipairs(left) do
                    if ev.stage_ticks == COUNTS // 2 then ev:say(room(b.data.place), 'The reckoner rules a line under the sum. "Twenty-two years," he says to the man on the wall, quite kindly. "And nobody. I make that forfeit." The sentry\'s hand comes off the stone.', 'yellow') end
                end
                if ev.stage_ticks >= COUNTS then ev:go('taken') end
            end,
        },
        taken = {
            enter = function(ev)
                for _, b in ipairs(ev:bands('party')) do b:dismiss() end
                ev:band('taken', { TAKEN }, {}, room('broken_wall'))
                ev:say({ map = MAP }, 'Up on the wall a serjeant says his own name, and gets it wrong. Then he laughs. You wouldn\'t want to hear it twice.', 'red')
            end,
            tick = function(ev)
                if #ev:bands('taken') == 0 or ev.stage_ticks >= STANDS then ev:finish('lost') end
            end,
        },
    },
    bands = { party = { pace = 30 }, taken = { pace = 30 } },
    finish = function(ev, how)
        if how == 'won' then
            ev:say({ map = MAP }, 'The beads have stopped. All along the wall you hear them put their hands back on the stone.', 'green')
            pay.everybody(ev, EXP, 'The sentry next to you doesn\'t turn his head. "Obliged," he says, out of the corner of his mouth.')
        elseif how == 'lost' then
            ev:say({ map = MAP }, 'The wall\'s quiet. There\'s a gap in it, a man wide, and then the next man takes a step to his left.', 'yellow')
        end
    end,
}

return true
