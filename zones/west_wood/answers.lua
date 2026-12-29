-- What a person's answer runs, by the name their JSON file gives it (`"run": { "lua": "answers.alder_asks" }`), and the file
-- of story/ that has it. Those JSON files load before the story does, so it's only looked for when somebody asks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.answers('west_wood', {
    camp = { 'dickon', 'hob', 'nell', 'pym' },
    heart = { 'alder_asks', 'alder_boy', 'alder_cut', 'alder_quiet' },
    hollinby = { 'jennet', 'jennet_bees', 'jennet_letter', 'orme' },
    hollows = { 'tib' },
    ring = { 'elder', 'elder_trees' },
    wolf = { 'maud', 'maud_map' },
})
