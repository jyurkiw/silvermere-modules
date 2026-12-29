-- READ for what a character carries: letters, lists and pages (keepsakes/*.json, and what LOOK shows is there). A word that
-- fits none of them goes on to the game's own READ.

local sm = sm or require('tools.mock_sm.mock_sm')

local TEXTS = {      -- by item id
    post_bundle = {
        'The top one says, in a carrier\'s capitals:',
        '"HIGHCROWN. ALL OF IT. SIX ROADS. GATE SHUT, NOBODY WILL SAY WHY. I HAVE KNOCKED TILL MY HAND BLED. IF YOU\'RE GOING THAT WAY,',
        'POST THEM. THE PORTER HAS A FLAP FOR IT, LOW DOWN ON THE LEFT, BLACK LIKE THE REST. HE\'D GET UP OUT OF HIS GRAVE FOR POST."' },
    ['royal_city_monsters:press_list'] = {
        'It\'s headed "For the Works under the Hill." Locksmiths come first, then masons, then a baker.',
        'At the foot: "They will be told that it is for the king. They will not be told for how long. O.T."' },
    ['royal_city_monsters:bill_of_lading'] = {
        '"By night boat, for the Lady V.: forty barrels salt beef. Sixty of flour, best white. Oranges, two crates.',
        'Entered in the books as: ballast."' },
    ['royal_city_monsters:cut_page'] = {
        '"In this month came five letters from the Marshal at the pass, asking for bread; and three asking for men; and one asking only',
        'for an answer. The Council thought it best that the King not be troubled with them. I was told to write that the Marshal had turned.',
        'I have written it. I have also written this. E.S., Provost."' },
    ['royal_city_monsters:crow_ledger'] = {
        'A drawing of a watchman with his eyes shut, and a price. A drawing of a street, and a price.',
        'On the last page there\'s a drawing of a hand, shut. It has no price. Underneath: "paid by. Every month. For keeping it bad."' },
    ['royal_city_monsters:verrel_book'] = {
        '"Widows\' pensions, Marshal\'s Army: 4,000 at 2 crowns. Paid out: nil. Cause: no widows, the men having died of plague.',
        'To the Almoner, for finding the plague, 500. To the Provost, for writing it down, 300. To J. Halter, 200. Oranges, 12."' },
    ['royal_city_monsters:marshals_letters'] = {
        'The first asks for bread. It\'s cheerful, and has a joke in it about the cooking.',
        'The ninth asks for men. There\'s no joke.',
        'The last is one line. "Aldric: I don\'t ask you to come. I ask you to answer. Corvane."' },
    letter_royal_city = {
        '"Tans, We march tonight and they won\'t say why it\'s in such a hurry. It\'s cold and I\'ve got your gloves. I know you said not to.',
        'They\'re pulling the handle off the gate as we go by, I can hear it. So don\'t wait up at the front. Go round by the wash-house drain,',
        'where I used to come in. I\'ll do the same. Leave the lamp. Col."' },
    letter_red_valley = {
        '"Tam, I\'ve the red kite for you that you wanted, and it\'s as big as you are. I had to sit on it all the way from Fourways. I\'ll be',
        'home by the valley road on the last night of the month, late, so don\'t you wait up. You will, though. Put a light in the top',
        'window and I\'ll wave something. Your brother, Jem."' },
    letter_west_wood = {
        '"Jennet, It\'s the first week, and I\'m cold and I\'m well. They\'ve stopped giving us bread on Fridays, so on Fridays we talk about yours. Don\'t',
        'let the thatch go another winter. Get your cousin to do it, and stand under him, and shout. They say it\'s one battle and then home. I\'ll be',
        'back by apple time. Leave me the ones off the low branch. Your Will."' },
    letter_sallow_mere = {
        '"Nan, You\'ll laugh. They\'ve brought eighty boatmen up a mountain, and the river\'s frozen to the bottom. So I\'m learning to cook. I made a',
        'stew, and a man wept, and I don\'t think it was with joy. They say we\'ll be relieved by the spring. Ring the bell for me on feast days. I',
        'can\'t hear it. I\'ll stop what I\'m doing anyway, about noon, and say that I did. Davy."' },
    letter_high_fells = {
        '"Dagna. Tomorrow I\'m going to do a thing to my best bridge, because a king asked me, and I shall be on the wrong side of it. Your',
        'father will say that I broke it. I didn\'t. It\'s the third pin from the left, underneath, and it comes out with one good knock. What',
        'comes out goes in again. Somebody with small hands and a hard head will have to do it. Eat your turnips. Grandmother."' },
    letter_winter_march = {
        '"Dear Da I am six now. I have lost a tooth and there is a hole you can put your tung in. Mam says you are to busy to come home but',
        'you can look at the hole when you do. I will not let it grow back till then. The dog is well. I am going to be a Serjeant. From Orla."' },
    kings_answer = {
        '"To Corvane Ash, Marshal of the Royal Army, at the Pass, or wherever he now stands.',
        'I have your letters. I had them last night, all nineteen, in a box. I am told that it\'s twenty-two years. I read them in order.',
        'You asked for bread, and I sent none. You asked for men, and I had a gate shut. You asked for an answer, and I sat in a warm room and',
        'was told that you had turned; and I believed it, because it was easier than the road.',
        'So here is your answer. You held it. Nobody was coming. You held it anyway. You are relieved, all four thousand, by name, by me. Come',
        'home, if there\'s a way for you to. If there isn\'t, then stand down, and lie down, and the shame of it is mine and not yours.',
        'I have had the handle put back on the gate. Aldric."' },
}

local by_number
local function texts()
    if not by_number then
        by_number = {}
        for id, text in pairs(TEXTS) do by_number[sm.id.item(id)] = text end
    end
    return by_number
end

sm.command{ word = 'read', min = 4, run = function(p, words)
    if #words == 0 then return false end
    for _, i in ipairs(p:carries()) do
        local text = texts()[i]
        if text then
            local name, all = ' ' .. sm.item(i).name:lower(), true
            for _, w in ipairs(words) do
                if not name:find(' ' .. w:lower(), 1, true) then all = false end
            end
            if all then
                p:tell(('You read the %s.'):format(sm.item(i).name:gsub('^the ', '')), 'yellow')
                for _, line in ipairs(text) do p:tell(line) end
                return
            end
        end
    end
    return false
end }
