-- The people of the royal army's camp (design/army_camp.md), by number. Each is a JSON file in monsters/camp/.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.SENTRY = sm.id.monster('old_trade_road_monsters:camp_sentry')
M.SERGEANT = sm.id.monster('camp_sergeant')
M.LOOKOUT = sm.id.monster('camp_lookout')
M.WAGONER = sm.id.monster('camp_wagoner')
M.QUARTERMASTER = sm.id.monster('camp_quartermaster')
M.SMITH = sm.id.monster('camp_smith')
M.RECRUIT = sm.id.monster('camp_recruit')
M.OFF_DUTY = sm.id.monster('camp_off_duty')
M.DRILLMASTER = sm.id.monster('camp_master_at_arms')
M.SURGEON = sm.id.monster('camp_surgeon')
M.CHAPLAIN = sm.id.monster('camp_chaplain')
M.PRISONER = sm.id.monster('camp_prisoner')
M.CAPTAIN = sm.id.monster('camp_captain')

return M
