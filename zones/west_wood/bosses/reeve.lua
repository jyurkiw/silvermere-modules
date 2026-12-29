-- The Reeve of Hollinby's bark closes over whatever's done to him, all but a quarter of it. When the church bell rings he puts his pen down to
-- listen, and for as long as it goes on he can be hurt like anybody (design/monsters.md). So somebody has to be up in the belfry, and the
-- neighbours come up the stair to see who it is.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
local zone = sm.require('packs.west_wood.zone')
sm.require('packs.west_wood.areas.hollinby')

local PEAL, CLOSES, COMES = 40, 75, 35   -- seconds a peal lasts; of damage in a hundred, healed; the chance that a neighbour comes up

local M = { until_ = 0 }

function M.ringing() return sm.now() < M.until_ end

M.fighting = fight.on{ boss = sm.id.monster('reeve'), room = 'reeves_hall', round = function(f)
    local open = M.ringing()
    if open ~= f.open then
        f.open = open
        if open then
            f:tell('Over the roofs the church bell begins to ring. The Reeve lifts his head, and puts down his pen, and the bark on him cracks apart.', 'green')
        elseif f.n > 1 then
            f:tell('The bell dies away. "Where was I?" says the Reeve, and picks up the pen, and the bark closes.', 'yellow')
        end
    end
    local lost = (f.last or f.m.maxhp) - f.m.hp
    if not open and lost > 0 then
        f.m:heal(lost * CLOSES // 100)
        if f:every(2) then f:tell('The bark runs together where he was cut. The Reeve doesn\'t look up from the page.') end
    end
    f.last = f.m.hp
end }

local HEARS = { 'the_green', 'the_nave', 'tower_foot', 'lychgate', 'reeves_door', 'the_mill', 'mill_loft' }

sm.command{ word = 'ring', min = 3, run = function(p, words)
    local what = words[#words]
    if p.map ~= zone.map or p.room ~= zone:room('the_belfry') or not what or not ({ bell = true, rope = true })[what:lower()] then return false end
    if M.ringing() then p:tell('It\'s still swinging. You wait for it to come back to you.') return end
    M.until_ = sm.now() + PEAL
    p:tell('You take the rope from Orme\'s hand, and pull. Nothing. Then the whole tower leans, and the bell speaks, and it goes right through you.', 'yellow')
    p:say_room(p.name .. ' hauls on the bell rope, and the bell speaks.')
    for _, id in ipairs(HEARS) do sm.room.tell(zone.map, zone:room(id), 'The church bell is ringing.', 'cyan') end
    if math.random(100) <= COMES then
        local m = sm.room.spawn(p.map, p.room, { monster = math.random(2) == 1 and sm.id.monster('west_wood_monsters:rooted_neighbour') or sm.id.monster('west_wood_monsters:ivied_goodwife'), no_delay = true, crowd = true })
        if m then
            m:anger(p)
            p:tell('Somebody has come up the stair in a nightshirt to see who it is.')
        end
    end
end }

return M
