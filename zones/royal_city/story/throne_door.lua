-- The doors of the throne hall: for whoever has brought a petition, and those with them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
local story = sm.require('packs.royal_city.story.book').story

local function heard(p)
    for _, q in ipairs(p:group()) do
        if story:state(q, 'petition') == 'complete' then return true end
    end
    return story:state(p, 'petition') == 'complete'
end

sm.exit.on('before_pass', { map = c.zone.map, room = c.zone:room('last_antechamber'), dir = 'east' }, function(_, p)
    if p.number or heard(p) then return end
    return 'The usher at the doors looks you up and down. "Is there a petition?" he says. "No? With all its seals? There\'s a herald for that."'
end)
