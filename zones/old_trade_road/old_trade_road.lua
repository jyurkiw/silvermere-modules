-- The Old Trade Road (design/old_trade_road.md): a new map west of Silvermere, and the pack's main file. The road and
-- the places off it are JSON files in areas/, a file each, made before any of this runs:
--
--   * road.json: room 1/47 becomes the Western Gate, and the road runs west from it, with the Western Bridge and the
--     orc hole (orc_shrine.json is down it)
--   * farm_lane.json, farmhouse.json, farm_path.json, bull_yard.json, barn.json, pond.json: the ruined farmstead
--   * warmage_camp.json: GO TRAIL from room 6 to the hidden warmage camp
--   * army_camp.json: the royal army's camp, behind the gate at room 28
--   * road_north.json: past the orc hole, rooms 34 to 46, to the gorge
--   * goatpath.json: the old goatpath, from the road's crossing to the Western Bridge
--   * north_road.json, fourways.json and the six roads out of it: over the gorge, to the trade post
--
-- The corn maze alone is made here, from its own tables (maze/). What the places do is in the other files.
--
-- The road is on a map of its own (18, the first map the game doesn't use).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

-- local M data table for this module, returned at the end
local M = {}

-- the map: its number is given the first time and kept in ids.lock
M.MAP = sm.id.map('old_trade_road')

sm.require('packs.old_trade_road.toad_venom')
sm.require('packs.old_trade_road.farm.bloods')
sm.require('packs.old_trade_road.war_shaman_fight')
sm.require('packs.old_trade_road.berserk')
local goatpath = sm.require('packs.old_trade_road.goatpath')

-- the corn maze, from its own tables
sm.require('packs.old_trade_road.maze.maze').define()

-- what needs the rooms' numbers
sm.require('packs.old_trade_road.bull_yard').ready()
sm.require('packs.old_trade_road.farm.pond').ready()
sm.require('packs.old_trade_road.supplies').ready()
sm.require('packs.old_trade_road.stalkers').ready(goatpath.ROOMS)
goatpath.ready()
sm.require('packs.old_trade_road.army_camp').ready()
sm.require('packs.old_trade_road.fourways.town').ready()
sm.require('packs.old_trade_road.fourways.siege').ready()
sm.require('packs.old_trade_road.army_services').ready()
sm.require('packs.old_trade_road.forde_quest').ready()
sm.require('packs.old_trade_road.bridge_fight').ready()
sm.require('packs.old_trade_road.knightly_cloak')
sm.require('packs.old_trade_road.farm.girl')
sm.require('packs.old_trade_road.raid.raid')
sm.require('packs.old_trade_road.wagon.wagon')

return M