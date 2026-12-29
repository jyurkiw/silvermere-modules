-- The cold (design/sub_zones.md, "The cold"). One rule: keep moving. Somebody who stands still out of doors goes numb in about a minute, and is hurt by
-- it a little after, more and more. Walking and fighting keep it off. It's never explained; the hospice has it over the door.
--
-- The rooms that are out of doors have the tag `cold` in their area's drawing.
--
--   cold.fire(room, secs)    a fire's lit there
--   cold.lit(room)
--   cold.warmed(p, secs)     something hot to drink
--   cold.storm(on)           an event's: it comes for people who are moving as well

local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.winter_march.zone')

local M = {
    NUMB = 14,       -- beats of three seconds before they're told
    HURTS = 22,      -- and before it hurts
    EVERY = 5,       -- beats from one hurt to the next
    LEAST = 5,       -- of their hit points in a hundred, the first time
    MORE = 2,        -- and more each time after
    MOST = 21,
}

local out, fires, storm = {}, {}, false
for _, id in ipairs(zone:tagged('cold')) do out[zone:room(id)] = true end

function M.is_outside(room) return out[room] == true end
function M.storm(on) storm = on end

function M.lit(room) return fires[room] ~= nil end
function M.fire(room, secs)
    fires[room] = sm.now() + secs
    dbg.log('winter_march', 'cold', 'info', 'a fire at %d, for %d seconds', room, secs)
end
function M.douse(room) fires[room] = nil end

function M.warmed(p, secs)
    local s = sm.session(p)
    s.tea, s.cold = sm.now() + secs, 0
end

local function bitten(p, n, first)
    local pct = math.min(M.MOST, M.LEAST + M.MORE * ((n - M.HURTS) // M.EVERY))
    if p:wearing('Back') then pct = pct / 2 end
    local dealt = p:damage{ amount = math.max(1, math.floor(p.maxhp * pct / 100)), element = 'cold' }
    if first then
        p:tell(('It has got as far as your knees, and it isn\'t stopping there. The cold does %d damage to you.'):format(dealt), 'red')
        dbg.log('winter_march', 'cold', 'info', '%s is freezing, in %d', p.name, p.room)
    else
        p:tell(('It would be easy to go on standing here. The cold does %d damage to you.'):format(dealt), 'red')
    end
end

local function warmer(p, s, by)
    if s.cold >= M.NUMB and s.cold - by < M.NUMB then p:tell('Feeling comes back into your feet. You\'d as soon it hadn\'t.', 'green') end
    s.cold = math.max(0, s.cold - by)
    if s.cold < M.HURTS then s.bite = nil end
end

local function beat(p, now)
    local s = sm.session(p)
    s.cold = s.cold or 0
    local still = s.at == p.room and p.target == nil
    s.at = p.room
    if not out[p.room] or fires[p.room] or (s.tea or 0) > now then
        if s.cold > 0 then warmer(p, s, 4) end
        return
    end
    if not still and not storm then return warmer(p, s, 3) end
    s.cold = s.cold + ((still and storm) and 2 or 1)
    if s.cold >= M.HURTS then
        if s.cold >= (s.bite or 0) then
            bitten(p, s.cold, not s.bite)
            s.bite = s.cold + M.EVERY
        end
    elseif s.cold >= M.NUMB and not s.told then
        s.told = true
        p:tell(storm and 'You can\'t feel your hands. The wind goes through you as if you\'d left a door open.'
            or 'Your feet have stopped hurting. That was the last warning they had to give.', 'cyan')
    end
    if s.cold < M.NUMB then s.told = nil end
end

sm.on('medium_tick', function()
    local now = sm.now()
    for room, till in pairs(fires) do
        if now >= till then
            fires[room] = nil
            sm.room.tell(zone.map, room, 'The fire falls in, and is a red place in the snow, and is a black one.', 'yellow')
        end
    end
    for _, p in ipairs(sm.players()) do
        if p.map == zone.map and p.hp and p.hp > 0 then beat(p, now) end
    end
end)

return M
