-- What a person's answer runs, by the name their JSON file gives it (`"run": { "lua": "answers.amery" }`), and the file
-- of story/ that has it. Those JSON files load before the story does, so it's only looked for when somebody asks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.answers('red_valley', {
    main = { 'corrie', 'garrow', 'lisle', 'marl', 'quince', 'vail', 'wren_name' },
    side = { 'amery', 'answer_corrie', 'answer_lisle', 'answer_marl', 'cook', 'crake', 'garrow_kiln', 'hale',
        'letter', 'lisle_silver', 'quince_sow', 'quince_wasps' },
    stars = { 'pell_refuses', 'wren' },
})
