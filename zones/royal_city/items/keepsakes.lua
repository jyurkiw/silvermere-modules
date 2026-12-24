-- What quests are made of (design/items.md): things to bring, the seven seals, the letters and the king's answer. None
-- is worth money. A letter's tag is how another zone's pack knows it: post_<pack>.
--
-- Returns { TEXTS }: what READ shows of each, by item id.

local sm = sm or require('tools.mock_sm.mock_sm')

local PLAIN_THING = 486   -- a stock thing that's only carried

local M = { TEXTS = {} }

local function thing(id, name, desc, tags, text)
    sm.define.item{ id = id, like = PLAIN_THING, name = name, desc = desc, weight = 5, cost = 0, limit = 0, abilities = {}, tags = tags }
    M.TEXTS[id] = text
end

thing('post_bundle', 'bundle of old letters', { 'Thirty or forty letters, tied with a carrier\'s knot and', 'swollen with rain. The top one can still be read.' }, nil, {
    'The top one says, in a carrier\'s capitals:',
    '"HIGHCROWN. ALL OF IT. SIX ROADS. GATE SHUT, NOBODY WILL SAY WHY. I HAVE KNOCKED TILL MY HAND BLED. IF YOU\'RE GOING THAT WAY,',
    'POST THEM. THE PORTER HAS A FLAP FOR IT, LOW DOWN ON THE LEFT, BLACK LIKE THE REST. HE\'D GET UP OUT OF HIS GRAVE FOR POST."' })

thing('mastiff_collar', 'brass dog collar', { 'A brass collar with the gate\'s number on it, and a', 'scratch through the number.' })
thing('sorting_key', 'sorting-house key', { 'A long key with a post horn for a handle.' })
thing('false_weight', 'false weight', { 'A brass pound. It\'s hollow, and stopped with cork. It', 'weighs eleven ounces.' })
thing('flour_sack', 'sack of flour', { 'A small sack with a lion on it, and the word SEED.' })
thing('press_list', 'press list', { 'Names, trades and streets, in a clerk\'s neat hand. There', 'are forty-one. Thirty-eight have been ticked.' }, nil, {
    'It\'s headed "For the Works under the Hill." Locksmiths come first, then masons, then a baker.',
    'At the foot: "They will be told that it is for the king. They will not be told for how long. O.T."' })
thing('clay_tongue', 'clay tongue', { 'A slip of baked clay with a word on it. It was in', 'something\'s mouth.' })
thing('bill_of_lading', 'bill of lading', { 'It has been wet, and dried flat under something heavy.' }, nil, {
    '"By night boat, for the Lady V.: forty barrels salt beef. Sixty of flour, best white. Oranges, two crates.',
    'Entered in the books as: ballast."' })
thing('river_penny', 'river penny', { 'A penny gone green. It was on somebody\'s eye.' })
thing('coffin_plate', 'coffin plate', { 'Tin, with a name punched in it, and DIED OF THE PLAGUE.', 'The date is a week after the army marched.' })
thing('cut_page', 'page from a chronicle', { 'One leaf, cut out close to the spine with a very sharp', 'knife.' }, nil, {
    '"In this month came five letters from the Marshal at the pass, asking for bread; and three asking for men; and one asking only',
    'for an answer. The Council thought it best that the King not be troubled with them. I was told to write that the Marshal had turned.',
    'I have written it. I have also written this. E.S., Provost."' })
thing('thesis_page', 'page of a thesis', { 'It\'s about bees. It has been chewed.' })
thing('crow_ledger', 'the crows\' ledger', { 'A greasy little book. The Crows can\'t all write, so some', 'of it is drawn.' }, nil, {
    'A drawing of a watchman with his eyes shut, and a price. A drawing of a street, and a price.',
    'On the last page there\'s a drawing of a hand, shut. It has no price. Underneath: "paid by. Every month. For keeping it bad."' })
thing('marrow_gland', 'bone-picker\'s gland', { 'It\'s in a jar, luckily.' })
thing('verrel_book', 'the treasurer\'s book', { 'White vellum and a gold lock, and the lock\'s been forced.' }, nil, {
    '"Widows\' pensions, Marshal\'s Army: 4,000 at 2 crowns. Paid out: nil. Cause: no widows, the men having died of plague.',
    'To the Almoner, for finding the plague, 500. To the Provost, for writing it down, 300. To J. Halter, 200. Oranges, 12."' })
thing('poison_vial', 'little grey vial', { 'It smells of almonds, and faintly of soup.' })
thing('marshals_letters', 'box of letters', { 'A plain deal box. There are nineteen letters in it, all', 'with a black horse on the seal, and every seal is broken.' }, nil, {
    'The first asks for bread. It\'s cheerful, and has a joke in it about the cooking.',
    'The ninth asks for men. There\'s no joke.',
    'The last is one line. "Aldric: I don\'t ask you to come. I ask you to answer. Corvane."' })
thing('chancellors_chain', 'chancellor\'s chain', { 'Gold links, each in the shape of a hand holding the next', 'one\'s wrist.' })
thing('gate_handle', 'the handle of the gate', { 'A big plain iron ring on a plate, with chisel marks round', 'the edge. It\'s worn bright on the inside.' })

for _, s in ipairs{ { 'market', 'the Market', 'a pair of scales' }, { 'crafts', 'the Crafts', 'a hammer' }, { 'docks', 'the Docks', 'an anchor' },
    { 'temple', 'the Temple Quarter', 'a lamp' }, { 'scholars', 'the Scholars\'', 'an open book' }, { 'warrens', 'the Warrens', 'a rook' },
    { 'heights', 'the Heights', 'a rose' } } do
    thing('seal_' .. s[1], 'seal of ' .. s[2]:gsub('^the ', ''):lower():gsub("'$", ''),
        { ('A disc of blue wax on a ribbon, with %s on it. It'):format(s[3]), 'speaks for the whole ward.' })
end

-- ---------------------------------------------------------------- the undelivered post

thing('letter_royal_city', 'letter for the warrens', { 'Tansy Rook, Lamp Court, the Warrens. The sender has drawn', 'a small bird beside the name.' }, { 'post_royal_city' }, {
    '"Tans, We march tonight and they won\'t say why it\'s in such a hurry. It\'s cold and I\'ve got your gloves. I know you said not to.',
    'They\'re pulling the handle off the gate as we go by, I can hear it. So don\'t wait up at the front. Go round by the wash-house drain,',
    'where I used to come in. I\'ll do the same. Leave the lamp. Col."' })
thing('letter_red_valley', 'letter for the red valley', { 'Tam Corrie, at Corries\', the Red Valley. By any cart.' }, { 'post_red_valley' }, {
    '"Tam, I\'ve the red kite for you that you wanted, and it\'s as big as you are. I had to sit on it all the way from Fourways. I\'ll be',
    'home by the valley road on the last night of the month, late, so don\'t you wait up. You will, though. Put a light in the top',
    'window and I\'ll wave something. Your brother, Jem."' })
-- the Shut Wood's own pack looks for this one by its name
thing('letter_west_wood', 'letter to Jennet Pask', { 'Jennet Pask, the mill loft, Hollinby, by the west road. It', 'has a thumbprint on it, in soot.' }, { 'post_west_wood' }, {
    '"Jennet, It\'s the first week, and I\'m cold and I\'m well. They\'ve stopped giving us bread on Fridays, so on Fridays we talk about yours. Don\'t',
    'let the thatch go another winter. Get your cousin to do it, and stand under him, and shout. They say it\'s one battle and then home. I\'ll be',
    'back by apple time. Leave me the ones off the low branch. Your Will."' })
thing('letter_sallow_mere', 'letter for the mere', { 'Nan Ferrier, the Ferry House, by Sallow.' }, { 'post_sallow_mere' }, {
    '"Nan, You\'ll laugh. They\'ve brought eighty boatmen up a mountain, and the river\'s frozen to the bottom. So I\'m learning to cook. I made a',
    'stew, and a man wept, and I don\'t think it was with joy. They say we\'ll be relieved by the spring. Ring the bell for me on feast days. I',
    'can\'t hear it. I\'ll stop what I\'m doing anyway, about noon, and say that I did. Davy."' })
thing('letter_high_fells', 'letter for the fells', { 'Dagna Deepdelve. She\'s six. Give it to her and not to her', 'father.' }, { 'post_high_fells' }, {
    '"Dagna. Tomorrow I\'m going to do a thing to my best bridge, because a king asked me, and I shall be on the wrong side of it. Your',
    'father will say that I broke it. I didn\'t. It\'s the third pin from the left, underneath, and it comes out with one good knock. What',
    'comes out goes in again. Somebody with small hands and a hard head will have to do it. Eat your turnips. Grandmother."' })
thing('letter_winter_march', 'letter for the winter march', { 'Serjeant Will Finch, the Marshal\'s Own, the Pass. The', 'writing goes uphill.' }, { 'post_winter_march' }, {
    '"Dear Da I am six now. I have lost a tooth and there is a hole you can put your tung in. Mam says you are to busy to come home but',
    'you can look at the hole when you do. I will not let it grow back till then. The dog is well. I am going to be a Serjeant. From Orla."' })

-- ---------------------------------------------------------------- the king's

thing('kings_answer', 'the king\'s answer', { 'One sheet, folded small, with the lion on the seal. It has', 'been written out many times. This is the one he kept.' }, { 'kings_answer' }, {
    '"To Corvane Ash, Marshal of the Royal Army, at the Pass, or wherever he now stands.',
    'I have your letters. I had them last night, all nineteen, in a box. I am told that it\'s twenty-two years. I read them in order.',
    'You asked for bread, and I sent none. You asked for men, and I had a gate shut. You asked for an answer, and I sat in a warm room and',
    'was told that you had turned; and I believed it, because it was easier than the road.',
    'So here is your answer. You held it. Nobody was coming. You held it anyway. You are relieved, all four thousand, by name, by me. Come',
    'home, if there\'s a way for you to. If there isn\'t, then stand down, and lie down, and the shame of it is mine and not yours.',
    'I have had the handle put back on the gate. Aldric."' })

return M
