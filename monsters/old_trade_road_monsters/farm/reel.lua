-- What a player stunned by the skeletal horse's kick reads as they try to act, and what the room sees: the message
-- spells/farm/horse_kick.json names. Returns its number.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

sm.define.message { id = 'horse_kick_reel', texts = {
    'Your head is still ringing from the kick!', '%s reels from the kick!', '' } }

local REEL = sm.id.message('horse_kick_reel')
return REEL
