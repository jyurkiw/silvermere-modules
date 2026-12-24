-- READ for what a character carries: letters, lists and pages (keepsakes.lua has the texts). A word that fits none of
-- them goes on to the game's own READ.

local sm = sm or require('tools.mock_sm.mock_sm')
local TEXTS = sm.require('packs.royal_city.items.keepsakes').TEXTS

local by_number
local function texts()
    if not by_number then
        by_number = {}
        for id, text in pairs(TEXTS) do by_number[sm.id.item(id)] = text end
    end
    return by_number
end

sm.command{ word = 'read', min = 4, run = function(p, words)
    if #words == 0 then return false end
    for _, i in ipairs(p:carries()) do
        local text = texts()[i]
        if text then
            local name, all = ' ' .. sm.item(i).name:lower(), true
            for _, w in ipairs(words) do
                if not name:find(' ' .. w:lower(), 1, true) then all = false end
            end
            if all then
                p:tell(('You read the %s.'):format(sm.item(i).name:gsub('^the ', '')), 'yellow')
                for _, line in ipairs(text) do p:tell(line) end
                return
            end
        end
    end
    return false
end }
