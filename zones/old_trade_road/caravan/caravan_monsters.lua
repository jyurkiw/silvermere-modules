-- Who goes with a trade caravan, and the gnolls and hobgoblins that come out at it (design/trade_town.md,
-- section 4). caravan.lua sends them.
--
-- Nobody in a caravan heals by itself. Players can cast healing and strengthening spells on the guards and the
-- merchants, one at a time, and on a wagon none at all.
--
-- The gnolls and the hobgoblin are the Dragon's Teeth Hills' own, but for staying where they've been put.
--
-- Returns { WAGON, CROSSBOW, MAGE, GUARD, MERCHANTS, GEAR, SCOUT, AXEMAN, HOBGOBLIN }: CROSSBOW and MAGE are the two
-- MERCHANTS, and GEAR is what a guard wears, as items.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
-- first: this folder comes before the road's own file, and what was there already keeps its numbers
sm.require('packs.old_trade_road.old_trade_road')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- the stock longsword and chainmail hauberk
M.GEAR = { sword = 64, mail = 14 }

-- What they have in common. Lair: only the event walks them.
local function traveller(t)
    t.pack = 'old_trade_road'
    t.level, t.energy, t.montype, t.genindex = 1, 1000, 'Lair', 0
    t.alignment, t.followpct, t.charmlvl, t.charmres = 'lawful good', 0, 999, 100
    t.hpregen, t.bsdefense = 0, 0
    return monsters.build_monster(t)
end

M.WAGON = traveller {
    id = 'trade_wagon', name = 'trade wagon',
    desc = [[A long wagon with a painted canvas top and a gilded wheel on the tailboard. It's roped shut, and it
        sits low on its axles. Six mules are pulling it, and none of them look happy about where.]],
    gender = 'it', exp = 1, maxhp = 400, ac = 10, dr = 4, magicres = 80,
    arrive = 'From %s, %s rolls in.',
    death = 'The trade wagon goes up all at once, canvas and all. Somebody has cut the mules loose.',
}

local function merchant(t)
    t.friendly_spells = true
    t.name, t.exp, t.maxhp, t.ac, t.dr, t.magicres = 'merchant', 20, 80, 20, 1, 50
    t.names = { before = { 'stout', 'anxious', 'sunburnt' }, keep = true }
    t.arrive = '%s walks in from %s.'
    t.answers = {
        { 'WAGON', '"Paid for," says the merchant. "Every board of it. That\'s why I\'m still standing next to it."' },
        { 'PARK', '"By the FOUNTAIN, in Silvermere. We open when we get there."' },
        { 'FOUNTAIN', '"It has a dragon on it. You can\'t miss it. I\'ve seen it twice, and I\'ve set out nine times."' },
    }
    return traveller(t)
end

M.CROSSBOW = merchant {
    id = 'caravan_merchant',
    desc = [[A merchant in a good hat, with a cocked crossbow across her knees and a ledger under her arm. She'd
        rather be using the ledger.]],
    gender = 'she',
    attacks = {
        { name = 'crossbow', verb = 'shoots', miss_verb = 'shoots at',
          pct = 100, accuracy = 65, min = 6, max = 20, energy = 1000 },
    },
    death = 'The merchant sits down against a wheel, and her hat falls off.',
    greeting = '"In the PARK," says the merchant, before you\'ve asked. "I sell nothing on the road. In the park. If '
        .. 'there\'s still a WAGON."',
}

M.MAGE = merchant {
    id = 'caravan_mage_merchant',
    desc = [[A merchant with ink on his cuffs and burn marks above it. He left the tower early, for a better paid
        kind of work. He's having second thoughts.]],
    gender = 'he',
    attacks = {
        { name = 'bolts', verb = 'throws bolts of blue light at', miss_verb = 'throws bolts of blue light past',
          pct = 100, accuracy = 65, min = 6, max = 20, energy = 1000 },
    },
    death = 'The merchant\'s hands go on glowing for a moment after he has fallen.',
    greeting = '"It\'s all packed," says the merchant. "Ask me in the PARK. If there\'s still a WAGON."',
}

M.MERCHANTS = { M.CROSSBOW, M.MAGE }

M.GUARD = traveller {
    id = 'caravan_guard', name = 'caravan guard', friendly_spells = true,
    desc = [[A big, quiet man in good chainmail, with a longsword and the guild's wheel stitched on his sleeve. He's
        paid half before and half after, and he has never yet had both.]],
    gender = 'he', exp = 100, maxhp = 300, ac = 35, dr = 3, magicres = 50,
    attacks = {
        { name = 'longsword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 75, min = 5, max = 18, energy = 500 },
    },
    arrive = '%s walks in from %s.',
    death = 'The caravan guard falls across the shafts.',
    names = { before = { 'scarred', 'grizzled', 'silent' }, keep = true },
    greeting = '"Walk beside or walk behind," says the guard. "In front\'s mine."',
}

-- ---------------------------------------------------------------- what comes down out of the hills

local function raider(t)
    t.pack = 'old_trade_road'
    t.level, t.energy, t.montype, t.genindex = 1, 1000, 'Lair', 0
    t.alignment, t.followpct, t.bsdefense, t.gender = 'chaotic evil', 50, 15, 'he'
    return monsters.build_monster(t)
end

M.SCOUT = raider {
    id = 'raiding_gnoll_scout', name = 'gnoll scout',
    desc = [[It's as tall as a man and half as wide again, with a hyena's head and greenish-grey fur. It has a long bow,
        a quiver full of arrows, and the look of something that has been lying in wet heather for hours.]],
    exp = 325, maxhp = 100, hpregen = 8, ac = 40, dr = 2, magicres = 49, charmlvl = 15, charmres = 68,
    attacks = {
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
          pct = 70, accuracy = 70, min = 4, max = 15, energy = 500 },
        { name = 'bow', verb = 'shoots', miss_verb = 'shoots at',
          pct = 30, accuracy = 70, min = 8, max = 30, energy = 1000 },
    },
    cash = { silver = 5, gold = 1 },
    arrive = '%s lopes in from %s.',
    death = 'The gnoll scout yelps, and folds up.',
    names = { before = { 'lean', 'mangy', 'grinning' }, keep = true },
}

M.AXEMAN = raider {
    id = 'raiding_gnoll_axeman', name = 'gnoll axeman',
    desc = [[It has a hyena's head, chainmail that was somebody else's, and a greataxe it carries in one hand. It's a good
        deal bigger than the scouts, and they keep out of its way.]],
    exp = 375, maxhp = 130, hpregen = 10, ac = 45, dr = 3, magicres = 50, charmlvl = 16, charmres = 70,
    attacks = {
        { name = 'axe', verb = 'hews', miss_verb = 'swings a greataxe at',
          pct = 70, accuracy = 75, min = 8, max = 24, energy = 1000 },
        { name = 'cleave', verb = 'brings a greataxe down on', miss_verb = 'brings a greataxe down beside',
          pct = 10, accuracy = 65, min = 16, max = 48, energy = 1000 },
        { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
          pct = 20, accuracy = 60, min = 6, max = 20, energy = 333 },
    },
    cash = { silver = 10, gold = 2 },
    arrive = '%s stalks in from %s.',
    death = 'The gnoll axeman laughs, high up in its nose, and drops.',
    names = { before = { 'huge', 'scarred', 'one-eared' }, keep = true },
}

M.HOBGOBLIN = raider {
    id = 'raiding_hobgoblin', name = 'hobgoblin',
    desc = [[A tall, heavy brute in a closed helm, with a flail in one hand. A whistle hangs round its neck on a string,
        and the others come when it blows.]],
    exp = 650, maxhp = 190, hpregen = 19, ac = 48, dr = 4, magicres = 54, charmlvl = 22, charmres = 70,
    attacks = {
        { name = 'flail', verb = 'smashes', miss_verb = 'swings a flail at',
          pct = 75, accuracy = 85, min = 6, max = 24, energy = 1000 },
        { name = 'sweep', verb = 'brings a flail round into', miss_verb = 'brings a flail round at',
          pct = 25, accuracy = 75, min = 9, max = 36, energy = 1000 },
    },
    cash = { silver = 25, gold = 10 },
    arrive = '%s strides in from %s.',
    death = 'The hobgoblin goes down like a door.',
    names = { before = { 'broad', 'iron-helmed', 'roaring' }, keep = true },
}

return M
