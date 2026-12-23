-- The road past the orc hole (design/goatpath.md, section 1): from the fork at room 33 it goes on
-- north for 13 rooms, worse and worse kept, to the Broken Bridge. Room 36 is the crossing, where the
-- old goatpath cuts over it. The next zone starts across the gorge.
--
-- Returns add(road): adds rooms 34 to 46 to the road's graph. old_trade_road.lua calls it after
-- everything else, so that on a new server the rooms made before keep their numbers.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local MERCENARY = sm.require('packs.old_trade_road.monsters.half_orc_mercenary')
local ORC_SENTRY = 18   -- the stock one

local WANDERERS = rb.spawn_group{ group = 'Wanderer' }

-- one of the tribes' men keeping an eye on the road, back 5 minutes after he's killed
local function lookout()
    return rb.lair{ type = 'den', group = 'Wanderer', monsters = { ORC_SENTRY, MERCENARY },
        count = 1, delay = 5 }
end

-- a stretch of the road: steps from `origin`, numbered from `first`
local function stretch(road, origin, first, path, desc, addenda, lairs, own)
    rb.path(road, {
        path = path, origin = origin,
        path_id_base = 'trade_road_%d', path_id_start = first,
        path_map_name = 'The Old Trade Road',
        path_addendum_list = addenda, path_spawn_list = lairs, path_room_list = own,
        spawn = WANDERERS,
        room_blueprints = {
            room_desc = desc,
            verb_list = { 'runs', 'goes on' },
            room_exit_desc = ' The road %s to the %s.',
            room_exit_addt = ', the %s',
            room_exit_addt_final = ', and the %s',
        },
    })
end

return function(road)
    stretch(road, 'trade_road_33', 34, { rb.N, rb.N, rb.NW, rb.W },
        [[Nobody has mended this part of the old trade road for a long time. Paving stones are
          missing, and the holes they left are full of rainwater.]],
        { [34] = 'Behind the bank to the west, war chants come and go on the wind.',
          [37] = 'Something with small hooves has crossed here, and something heavier after it.' },
        nil,
        { [36] = {
            id = 'trade_road_36',
            name = 'A Crossing',
            desc = [[The old trade road is cut here by a track, trodden into the ground by hooves and a
              great many boots. It comes down out of the crags to the north and goes off to the
              southwest, behind the orc hole. Goat skulls on poles stand to either side, and a
              rearing black horse is daubed on a stone. The road runs west and southeast.]],
            spawn = WANDERERS,
        } })
    stretch(road, 'trade_road_37', 38, { rb.NW, rb.W, rb.NW, rb.N, rb.N },
        [[Grass has taken the old trade road here. Only the kerbstones still show where the
          wagons went, and thorn has grown over some of those.]],
        { [39] = 'A milestone leans in the ditch. Somebody has cut a horse\'s head into it.',
          [41] = 'There\'s a ring of stones with warm ashes in it.',
          [42] = 'The wind has a cold edge, and there\'s a sound of water, a long way down.' },
        { [38] = lookout(), [41] = lookout() })
    stretch(road, 'trade_road_42', 43, { rb.NW, rb.W, rb.NW, rb.NW },
        [[It takes a good eye to see that this was ever a road. A few stones lie in the heather
          in what might be a line, and the ground falls away to the north.]],
        { [43] = 'An old wagon wheel stands propped against nothing.',
          [45] = 'The heather is torn up, as if something had been dragged through it.' },
        { [44] = lookout() },
        { [46] = {
            id = 'trade_road_46',
            name = 'The Broken Bridge',
            desc = [[The old trade road ends in the air. Two stone piers stand in the gorge, one behind
              the other, with nothing between them but wind and a river too far down to hear
              well. On the other side the road goes on, green and empty. Whoever broke the
              bridge took the keystones with them. The only way is back southeast.]],
            spawn = WANDERERS,
        } })
end
