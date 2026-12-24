-- The wood's own debug feeds (debug.md).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

sm.require('packs.debugger.debugger').register('west_wood', { feeds = {
    boss = 'A boss\'s fight begins, and who it calls',
    alder = 'What each player answered Mother Alder',
    rides = 'Who the moving rides sent elsewhere, and where',
} })

return true
