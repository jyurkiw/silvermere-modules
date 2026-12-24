-- What's written on the things of the story, for whoever READs them while they've got them on them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local words = sm.require('packs.high_fells.story.words')

local function paper(item, what, lines)
    words.on{ word = 'read', item = item, what = what, run = function(p) for _, line in ipairs(lines) do p:tell(line) end end }
end

paper('proclamation', { 'proclamation', 'paper', 'notice' }, {
    '"ALDRIC, by grace King. Be it known that BRUNNA DEEPDELVE, engineer, has thrown down the king\'s bridge, for gold, to the profit of the king\'s enemies."',
    '"She is a TRAITOR, and any who give her bread are the same."',
    'It\'s dated a week before the night the bridge fell. Somebody has seen that, and gone round the date in pencil, and written after it, "??", and then rubbed that out.' })
paper('watch_log', { 'log', 'book' }, {
    '"Clear. Bridge down, abt. nine. One dwarf, F., old, this side of it when it went. Sat on the stump one hour. Then went up the hill with a pin on her shoulder, and in at the hold. Doors shut '
        .. 'behind her. Moon up. One goose."',
    'Then, all that winter, every night: "Lamps in the hold, low down. Going north. Coming back quicker."',
    'And in the spring: "No lamps. No smoke. No lamps. No lamps." It\'s like that to the end of the page.' })
paper('bread_book', { 'book', 'ledger', 'bread' }, {
    '"To the hold, 311 mouths, 311 loaves. To the North Door, 0."',
    'The next line says, "To the North Door, 200, by order of B. Deepdelve, who says that she\'s broken one thing this week and won\'t break another. Sjt. Finch signed. He says thank you."',
    'It goes on so for months. The first number goes down, and the second doesn\'t. "Hold, 250. Door, 200. Hold, 150. Door, 200. He says thank you. He always says thank you."',
    'The last page says, "Hold, 60, and they\'re small. Door, 60. No corn. No bridge. We told him tonight. He said thank you. We\'re going to sit down."' })
paper('rent_book', { 'book', 'slate', 'rent' }, {
    'A cask, a cheese and a bird, and a cask, a cheese and a bird, four hundred times. Here and there somebody has put a face on the cheese.',
    'The last row has nothing in it but a bird. It\'s a very small one. Under it, in another hand, deep enough to crack the slate: OWED.' })

return paper
