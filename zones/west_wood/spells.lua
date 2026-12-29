-- What the wood's lingering spells are worth to a lair, for what it pays (commons.lairs). The spells are JSON files in
-- spells/: a change to one's numbers there goes here too.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local lairs = sm.require('packs.commons.commons').lairs

-- all of a venom's damage, over its beats of 3 seconds, in rounds of 5
local function venom(id, min, max, duration)
    lairs.spell(sm.id.spell(id), function() return min * duration, max * duration, duration * 3 / 5 end)
end

venom('spinner_venom', 4, 7, 20)
venom('yew_sting', 5, 8, 20)

-- a hold does no damage of its own
for _, id in ipairs{ 'root_hold', 'silk_hold' } do lairs.spell(sm.id.spell(id), function() return 0 end) end
