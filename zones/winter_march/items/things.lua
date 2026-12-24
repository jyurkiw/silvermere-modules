-- What quests are made of, and what's only for reading, burning, eating or handing over (design/items.md). None is worth money.
--
-- Returns { TEXTS }: what READ shows of each, by item id.

local sm = sm or require('tools.mock_sm.mock_sm')

local PLAIN_THING, RATION = 486, 282   -- a stock thing that's only carried, and one that's eaten

local M = { TEXTS = {} }

local function thing(id, name, desc, text, more)
    local def = { id = id, like = PLAIN_THING, name = name, desc = desc, weight = 5, cost = 0, limit = 0, abilities = {} }
    for k, v in pairs(more or {}) do def[k] = v end
    sm.define.item(def)
    M.TEXTS[id] = text
end

-- ---------------------------------------------------------------- the drift

thing('waybill', 'lead wagon\'s waybill', { 'A sheet of army paper on a loop of string, stiff with', 'frost.' }, {
    '"ROYAL STORES. FOURWAYS TO THE PASS. 40 WAGONS. BREAD, FLOUR, HERRINGS, BOOTS (60 PR). TO BE GIVEN INTO THE HAND OF THE MARSHAL.',
    'NO ORDER RECEIVED FOR THE ABOVE. SENT ON MY OWN WORD, THERE BEING FOUR THOUSAND MEN UP THERE. J. TALLOW, Q\'MASTER."',
    'And under that, in pencil, another hand: "Night coming on. Snow. We can see their fires. Through by morning. H. Dray."' })
thing('army_loaf', 'frozen army loaf', { 'Square, grey, and as hard as a step. It\'s twenty-two years', 'old, and it\'s been kept very cold.' }, nil, { like = RATION, weight = 10 })

-- ---------------------------------------------------------------- the Relief

thing('fathers_glove', 'serjeant\'s glove', { 'A right-hand glove in grey wool, knitted by somebody who', 'was in a hurry and then wasn\'t. It has never been worn.' })
thing('faggot', 'dipped faggot', { 'A bundle of pine sticks, dipped in tar at one end. It', 'would catch in a gale.' }, nil, { weight = 40, cost = 20, currency = 'Gold' })
thing('relief_sheet', 'the Relief\'s sheet', { 'One sheet of good paper, folded small, with room left at', 'the foot of it for names.' })
thing('relief_answer', 'the Relief\'s answer', { 'One sheet of good paper with eight names on it. The last', 'of them is yours.' }, nil, { tags = { 'relief_answer' } })

-- ---------------------------------------------------------------- the field

thing('roll_leaf', 'leaf of a muster roll', { 'A big page, ruled in red, torn out along the stitching.', 'The names run down it in fours.' }, {
    'Abel, Jn. Abel, Wm. Acton. Adder. It goes on like that to the foot of the page, and over. Beside each there\'s a village.',
    'Somebody has read down it with a finger, very often, before it was lost. The margin\'s grey.' })
thing('unsent_letter', 'letter that couldn\'t be sent', { 'A soldier\'s letter, folded in three, and sealed with', 'candle. There\'s no stamp on it. There wasn\'t a post.' }, {
    'You could READ it here. But they were hung on a tree, she says, so that somebody would come by and say them out loud. It ought to be there.' })
thing('boot_chit', 'boot chit', { 'A square of card. "1 PR BOOTS, ISSUED. J. BRECK, MAKER."', 'It has been signed for.' })
thing('brass_badge', 'brass lion badge', { 'A soldier\'s cap badge, bent by a beak. There\'s a number', 'scratched on the back.' })
thing('cooks_ladle', 'cook\'s ladle', { 'An iron ladle that would hold a quart. A.S. is punched in', 'the handle, and M.S. next to it.' })
thing('pay_key', 'pay-chest key', { 'A steel key on a chain. The chain has been cut from the', 'inside.' })
thing('nosebag', 'nosebag', { 'A canvas nosebag, full. There isn\'t a great deal of grain', 'in it. There\'s a lump of sugar on top.' })

-- ---------------------------------------------------------------- the halls, and the ice

thing('hearth_ember', 'live ember', { 'A coal the size of a walnut, in a twist of wet moss. It\'s', 'red in the middle, if you blow.' })
thing('half_stave', 'half a stave', { 'Half of a split ash stick, as long as your forearm. The', 'letters on it have been cut in two down their middles.' }, {
    'It\'s the left half. If you\'ve the other you could read it. You can tell that there were three words, and that they meant them.' })
thing('whole_stave', 'the mended stave', { 'Two halves of an ash stick, bound together with a plait of', 'white hair.' }, { 'WE WILL SEND.' })
thing('heart_of_ice', 'heart of ice', { 'A knot of clear ice as big as a fist. It ticks.' }, nil, { cost = 250, currency = 'Gold' })
thing('measuring_rod', 'measuring rod', { 'A brass rod marked off in inches, with A. THWAITE and a', 'year on it. It has moved four inches.' })
thing('blue_salt', 'lump of blue salt', { 'It\'s as blue as a jay, and bitter, and then sweet.' })

-- ---------------------------------------------------------------- the wall, and the hall

thing('snapped_sword', 'snapped sword', { 'A soldier\'s sword, broken off a foot below the hilt. It', 'was good steel, and it got cold.' }, nil, { weight = 20 })
thing('day_book', 'adjutant\'s day-book', { 'A black book with a ribbon in it, in a very small, neat,', 'grey hand.' }, {
    'You open it anywhere. "No post today. Told the Marshal so." You turn over. "No post today. Told the Marshal so." It\'s all like that. There are eight thousand pages.',
    'There\'s another book, at the back, written from the other end. "To the Red-Toe, for the south road, 400 crowns. To the Bone Rattle, 350, and the horse banner. They\'ll have the town open by the spring, and there\'ll be bread."',
    '"He would forbid it," it says, further on. "So I haven\'t troubled him."' })
thing('black_horse_purse', 'black horse purse', { 'A purse with a black horse stamped on it, full of teeth,', 'shells and clipped silver. It\'s what orcs use.' }, nil, { cost = 400, currency = 'Gold' })
thing('finch_note', 'folded note', { 'A bit of ration card, folded small. It was in a glove.' }, {
    '"To whoever has the hatch. Thank you for the bread. Seven loaves on Tuesday. The lads had a slice each in the third, by drawing. I have a girl of six at home. She would like to know that there\'s a door in a mountain. W. Finch, Serjt."' })
thing('hatch_reply', 'little steel tooth', { 'It\'s a tooth, a front one, a child\'s, made of steel, and as', 'light as a seed. It was on the shelf of the hatch.' }, {
    'It has no writing on it but a maker\'s mark, too small to see, and a year. It\'s this one.' })

-- ---------------------------------------------------------------- his country

thing('name_tape', 'name tape', { 'A bit of white tape with a name sewn on it in red, out of a', 'collar. You try to read the name. It isn\'t yours.' })
thing('hollow_crown', 'hollow crown', { 'A ring of ice. It doesn\'t melt, and it isn\'t heavy. It would', 'fit you, and it\'s just as well not to try.' })

return M
