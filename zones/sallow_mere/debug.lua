-- The mere's own debug feeds (debug.md).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

sm.require('packs.debugger.debugger').register('sallow_mere', { feeds = {
    tide = 'The water rises or falls, and who it floated out of the streets',
    boss = 'A boss\'s fight begins, and who it calls',
} })

return true
