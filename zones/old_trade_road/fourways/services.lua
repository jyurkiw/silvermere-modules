-- What the post does for a visitor besides the tower (design/trade_town.md, section 3): a counting house, a healer and
-- four shops of plain goods, by number. All of it is the city's own kind, so LIST, BUY, SELL, DEPOSIT and WITHDRAW
-- work as they do there. What they sell and for how much is in shops/fourways/. The inn has no beds to let.
--
-- Returns { BANK, HEALER, STORE, SMITHY, CHANDLERY, TANNERY }, for town.lua's rooms.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

return {
    BANK = sm.id.shop('fourways_bank'),
    HEALER = sm.id.shop('fourways_healer'),
    STORE = sm.id.shop('fourways_general_store'),
    SMITHY = sm.id.shop('fourways_smithy'),
    CHANDLERY = sm.id.shop('fourways_chandlery'),
    TANNERY = sm.id.shop('fourways_tannery'),
}
