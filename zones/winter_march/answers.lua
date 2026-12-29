-- What a person's answer runs, by the name their JSON file gives it (`"run": { "lua": "answers.ansel" }`), and the file
-- of story/ that has it. Those JSON files load before the story does, so it's only looked for when somebody asks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.answers('winter_march', {
    main = { 'ash', 'ash_horse', 'ash_sword', 'brannock', 'finch', 'finch_terms', 'orla', 'others', 'pask',
        'philippa', 'ragna', 'sign_brannock', 'sign_kit', 'sign_marget', 'sign_philippa', 'sign_ragna',
        'sign_ysolde', 'ysolde' },
    sides = { 'ansel', 'ansel_wyrm', 'bess', 'bess_hammer', 'bess_knife', 'bess_mine', 'bess_staff',
        'bess_sword', 'brannock_fires', 'brannock_horses', 'coat', 'coat_dinner', 'davy', 'davy_noon',
        'finch_bread', 'finch_letter', 'jonas', 'jonas_pay', 'kit', 'marget', 'philippa_letters',
        'ragna_skarde' },
    words = { 'tea' },
})
