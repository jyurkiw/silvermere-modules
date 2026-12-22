-- The corn maze's secret paths (design/corn_maze.md, section 8): hidden exits between two sections,
-- one on each side. They're always there, but nobody can find one until the Bull has been through.
-- Then it's active for 30 minutes: SEARCH may find it, by the game's usual roll, and whoever found
-- it can walk through.
--
--   secrets.hooks(s)       the exit hooks for either side of `s`, one of the maze's secrets
--   secrets.active(s)      whether the Bull has been through in the last 30 minutes
--   secrets.minutes(s)     how many of them are left

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local BULL = sm.require('packs.old_trade_road.monsters.olgam_bulls').drunk_bull

local M = {}

M.OPEN_FOR = 30 * 60    -- seconds
-- what the game tells someone who walks into a wall
local NO_EXIT = 'There is no exit in that direction!'

-- [secret] = when it closes, in sm.now()'s seconds. Not kept over a restart.
local closes = {}

function M.active(s) return (closes[s] or 0) > sm.now() end

function M.minutes(s) return math.max(0, ((closes[s] or 0) - sm.now() + 59) // 60) end

function M.hooks(s)
  return {
    -- the usual "you notice nothing", so searching ahead of him tells nobody anything
    before_search = function() if not M.active(s) then return false end end,
    before_pass = function(_, who)
      if who.number then
        -- him and no other monster
        return who.number == BULL
      end
      -- found while it was active, and not hidden again yet
      if not M.active(s) then return NO_EXIT end
    end,
    after_pass = function(_, who)
      if who.number == BULL then closes[s] = sm.now() + M.OPEN_FOR end
    end,
  }
end

return M
