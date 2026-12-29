-- What's written on the things of the story, for whoever READs them while they've got them on them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local words = sm.require('packs.red_valley.story.words')

local function paper(item, what, lines)
    words.on{ word = 'read', item = item, what = what, run = function(p)
        for _, line in ipairs(lines) do p:tell(line) end
    end }
end

-- the order comes before the bag's copy of it, for somebody who has both
paper('kings_order', { 'order', 'letter', 'paper' }, {
    'It\'s in a quick, square hand, and it has been blotted.',
    '"Dame Vail. Shut your road. Do it tonight, so that it can\'t be opened, and tell nobody why. My marshal\'s dead are getting up. They are coming south, and I don\'t know how many, and he is with them. I '
        .. 'have no time to be asked if I\'m sure."',
    'There\'s a seal. Then there\'s one more line, smaller, under the seal, where it oughtn\'t to be.',
    '"I had a dog called Biscuit that liked your pears. I find that I keep thinking about it."',
})
paper('carters_bag', { 'paper', 'bag', 'order' }, {
    'It\'s a printed notice, for the carters, and it\'s damp at one corner.',
    '"BY ORDER. The valley road between Redford and Fourways will be SHUT from tomorrow, until further notice. Carters are to be clear of it by sundown."',
    'It\'s signed for the king by somebody whose name\'s a squiggle, and it\'s dated the day before. Somebody has written on it, in pencil, "Shut how??" and "Home first".',
})
paper('red_valley_monsters:supper_card', { 'card' }, {
    '"Dame Hesper Vail requests the company of the whole of your household at supper, TONIGHT, at seven o\'clock. There will be pie."',
    'Under that, in ink, in another hand, it says: "All of you, please. Bring the baby. Bring the dogs. Please."',
})
paper('parish_register', { 'register', 'book' }, {
    'Weddings, christenings, buryings. There are Pyms on every page. In the last week, one line: "To Jon Dabney, carter, and Ruth, a daughter, this evening. Not yet named. To be done Sunday."',
})
paper('pit_book', { 'book', 'pit-book', 'pitbook' }, {
    '"Drain, for Dame V. 12 men. Paid nightly." Then yards, and hours, and sums. In the third week it says: "Told her that it runs uphill. She said, yes."',
    'The last page says: "Gent. with candles came. All done. He said that we should have the night off, and go up to the manor, there was a supper. The lads think that they\'ll stop and finish the '
        .. 'cards first."',
})
paper('wall_rubbing', { 'rubbing', 'names', 'list', 'roll', 'paper' }, {
    'It begins with Hale, Walter, and goes on by houses. It ends: "Dabney\'s child, that had no name yet." There\'s something hard, wrapped up in the bottom of the roll.',
})
