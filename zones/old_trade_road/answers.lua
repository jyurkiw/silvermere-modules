-- What a monster's answer runs in place of its text, by the names the monsters' JSON files give it
-- (`"run": { "lua": "answers.forde_errand" }`). Those files load before any of the pack's scripts, so what
-- is here only passes the player on: the script that has the words puts its function in, with
--
--   sm.require('packs.old_trade_road.answers').set('forde_errand', function(p) ... end)

local M = {}

local set = {}

for _, name in ipairs({
    'supplies',                                               -- supplies.lua
    'captain_orcs',                                           -- goatpath_quest.lua
    'forde_errand', 'engineer_command', 'captain_service',    -- forde_quest.lua
    'engineer_danger',                                        -- bridge_fight.lua
    'forde_that',                                             -- knightly_cloak.lua
    'janus_emblems',                                          -- janus_emblems.lua
    'janus_head',                                             -- janus_head.lua
    'girl_help', 'girl_bones',                                -- farm/girl.lua
}) do
    M[name] = function(p) return set[name](p) end
end

function M.set(name, run)
    if not M[name] or set[name] then error('answers.lua: no answer ' .. name .. ', or it is set twice', 2) end
    set[name] = run
end

return M
