-- What a person's answer runs, by the name their JSON file gives it (`"run": { "lua": "answers.answer_bera" }`), and the file
-- of story/ that has it. Those JSON files load before the story does, so it's only looked for when somebody asks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.answers('high_fells', {
    answers = { 'answer_bera', 'answer_dagna', 'answer_marit', 'answer_nib', 'answer_rafe', 'letter', 'sprig' },
    main = { 'bera', 'brunna', 'dagna', 'dagna_pin', 'marit', 'nib', 'odd', 'rafe', 'tobit' },
    side = { 'bera_names', 'colm', 'fenn', 'fenn_egg', 'jess', 'nib_game', 'nib_lamps', 'odd_calf',
        'odd_rent', 'wenna' },
})
