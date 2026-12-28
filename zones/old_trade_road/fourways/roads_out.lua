-- The six roads out of Fourways besides the old trade road (design/trade_town.md, section 3, "The six dead ends"),
-- 20 rooms each: areas/west_road.json and the rest. Each stops in its last room, for a reason a later zone can take
-- away.
--
-- Room 1 is next to the gate. Rooms 1 to 4 have no dens, and are kept for the war bands and the patrols (siege.lua).
--
-- Returns { ROADS }: for each road, { id = the rooms' ids with %d, gate = its gate's id, into = the way from room 1
-- back into the gate }.

return { ROADS = {
    { id = 'west_road_%d', gate = 'fourways_west_gate', into = 'east' },
    { id = 'northwest_road_%d', gate = 'fourways_west_gate', into = 'southeast' },
    { id = 'pass_road_%d', gate = 'fourways_north_gate', into = 'south' },
    { id = 'northeast_road_%d', gate = 'fourways_east_gate', into = 'southwest' },
    { id = 'east_road_%d', gate = 'fourways_east_gate', into = 'west' },
    { id = 'southeast_road_%d', gate = 'fourways_east_gate', into = 'northwest' },
} }
