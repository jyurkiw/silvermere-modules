-- Who fights whom over a trade caravan (design/trade_town.md, sections 4 and 7): one table, and the only one. The road's
-- monsters and the caravan are enemies on sight, both ways. Anybody who isn't here, the royal army and the
-- townspeople among them, stays out of it.
--
-- Returns { caravan, raiders }, sides of an event (events/bands.lua). A kind that comes to live on the road, or to
-- march on it, goes into raiders.kinds from its own file, before caravan.lua is loaded.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local people = sm.require('packs.old_trade_road.caravan.caravan_monsters')
local raid = sm.require('packs.old_trade_road.raid.raid')
local northern = sm.require('packs.old_trade_road.monsters.northern')

local M = {}

M.caravan = {
    kinds = { people.WAGON, people.CROSSBOW, people.MAGE, people.GUARD },
    -- the guards go first
    protect = { by = { people.GUARD }, whom = { people.WAGON, people.CROSSBOW, people.MAGE }, pct = 75 },
}

M.raiders = {
    players = true,
    kinds = {
        -- what comes out at it
        people.SCOUT, people.AXEMAN, people.HOBGOBLIN,
        -- what lives along the way: the stock gnolls and hobgoblin, the orc sentry and the wild dog, and the road's own.
        -- The war bands round Fourways are of these kinds too
        northern.GNOLL_SCOUT, northern.GNOLL_AXEMAN, northern.HOBGOBLIN, 18, 50,
        sm.id.monster('old_trade_road_monsters:goblin_tribesman'), sm.id.monster('old_trade_road_monsters:goblin_hexer'), sm.id.monster('old_trade_road_monsters:goblin_stalker'), sm.id.monster('old_trade_road_monsters:giant_cane_toad'),
        sm.id.monster('old_trade_road_monsters:giant_poison_toad'), sm.id.monster('old_trade_road_monsters:carniverous_giant_cicada'),
        -- who waits for the supply wagon
        sm.require('packs.old_trade_road.wagon.wagon_monsters').AMBUSHER,
        -- and the tribes, as in the raid
        table.unpack(raid.RAIDER_KINDS),
    },
}

-- a pack that catches a wagon near the post has the patrols to deal with, as a war band has
sm.require('packs.old_trade_road.fourways.siege').enlist('horde', { people.SCOUT, people.AXEMAN, people.HOBGOBLIN })

return M
