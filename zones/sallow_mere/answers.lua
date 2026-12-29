-- What a person's answer runs, by the name their JSON file gives it (`"run": { "lua": "answers.adam" }`), and the file
-- of story/ that has it. Those JSON files load before the story does, so it's only looked for when somebody asks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.answers('sallow_mere', {
    east = { 'adam', 'adam_pins', 'nan', 'oswin', 'oswin_door' },
    town = { 'agnes', 'crane', 'ensign', 'pip', 'pip_mother' },
    west = { 'barnaby', 'gammer', 'hester', 'jory', 'minnow', 'nan_coat', 'nan_lamp', 'nan_letter',
        'nan_pole', 'perrin', 'spot' },
})
