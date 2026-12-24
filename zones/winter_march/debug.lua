-- The march's own debug feeds (debug.md).

local sm = sm or require('tools.mock_sm.mock_sm')

sm.require('packs.debugger.debugger').register('winter_march', { feeds = {
    pass = 'Who the snow has let through, and how',
    cold = 'Whoever the cold has begun to hurt, and fires lit and burned out',
    boss = 'A boss\'s fight begins, and who it calls',
    story = 'The sheet signed, the Marshal answered',
} })

return true
