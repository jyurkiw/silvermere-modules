-- What a person's answer runs, by the name their JSON file gives it (`"run": { "lua": "answers.abel" }`), and the file
-- of story/ that has it. Those JSON files load before the story does, so it's only looked for when somebody asks.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.answers('royal_city', {
    crafts = { 'hild', 'ned', 'ned_piece' },
    docks = { 'abel', 'moll', 'nell' },
    gate = { 'colley', 'hepsy', 'quill', 'quill_round' },
    heights = { 'isaura', 'isaura_verrel', 'silas' },
    market = { 'joan', 'oddie', 'rudge' },
    palace = { 'agnes', 'king', 'king_answer', 'king_council', 'martha', 'venn' },
    scholars = { 'piers', 'piers_index', 'tib' },
    sewers = { 'gil', 'gil_suet' },
    temple = { 'ebba', 'ebba_almoner', 'luke' },
    warrens = { 'fen', 'mother_halter', 'mother_rook', 'tansy' },
})
