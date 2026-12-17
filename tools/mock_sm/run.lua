-- Runs a pack's file under mock_sm, then plays combat rounds through its tick hooks, so a
-- room that spawns on its tick (an arena, an orc hole) prints what it spawns. From the
-- repository's root:
--
--   lua54 tools/mock_sm/run.lua zones/old_trade_road/old_trade_road.lua [players] [rounds]
--
-- `players` (1) is how many mock players stand in each room, and `rounds` (3) how many
-- combat rounds are played. The rounds use a fixed seed, so a run prints the same each time.

local file, players, rounds = ...
if not file then
  print('lua54 tools/mock_sm/run.lua <pack file> [players] [rounds]')
  os.exit(1)
end
local sm = require('tools.mock_sm.mock_sm')
dofile(file)
math.randomseed(1)
print('== combat rounds')
sm.mock.tick{ players = tonumber(players) or 1, rounds = tonumber(rounds) or 3 }
