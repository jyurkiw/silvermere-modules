-- The one thing a caravan may have that no shop does (design/trade_town.md, section 5, "The prize"). Each is like a
-- limited item that a boss drops, with its numbers a few points lower, and a name of its own. They aren't limited:
-- they're rare because of what it takes to see one. They're JSON files in items/prizes/.
--
-- What the first one can do is a few points lower too, and what can't be lowered is left off. What's bad about the
-- first one stays as it was, except a curse: a merchant doesn't sell what can't be put down.
--
-- Returns { LIST = item numbers, price(item) }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = { LIST = {} }

local ours = {}
for i, name in ipairs({
    'nightfall', 'ashen_scythe', 'exiles_longsword', 'cinderblade',
    'wyrmtooth_blade', 'headsmans_axe', 'emberfall_hammer', 'thunderhead_corselet',
    'duskmail_corselet', 'stargazers_helm', 'claret_doublet', 'ravensilk_robes',
}) do
    M.LIST[i] = sm.id.item('prize_' .. name)
    ours[M.LIST[i]] = true
end

-- the merchant's price, in platinum: what the item costs. Nil for anything that isn't a prize
function M.price(item) return ours[item] and sm.item(item).cost or nil end

return M
