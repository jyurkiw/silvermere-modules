-- Gib Rooker, who takes the toll in the bramble rides (bosses/rooker.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.west_wood.monsters.make')
local gear = sm.require('packs.west_wood.items.gear')
local things = sm.require('packs.west_wood.items.things')

return make.boss{
    id = 'gib_rooker', name = 'Gib Rooker', gender = 'he', alignment = 'evil',
    desc = [[A long, stooping, cheerful man in a black feathered coat, with a horn at his belt. He's looking at a map, and he's got a
        piece of charcoal behind each ear. "You wouldn't happen to know," he says, "which way is out?"]],
    pays = 18000, maxhp = 850, ac = 50, dr = 4, magicres = 52,
    attacks = { make.blow('knife', 'opens you up with a long knife and cuts', 'slashes at', 98, 11, 29, 3) },
    items = { { item = things.VERDERERS_MAP, pct = 100 }, { item = gear.ROOKERS_KNIFE, pct = 35 }, { item = gear.TOLL_BELT, pct = 35 } },
    cash = { gold = 80, silver = 200 },
    death = 'Gib Rooker folds up his map, along the wrong creases, and laughs, and dies.',
    greeting = '"There\'s forty bushels of the king\'s gold in here somewhere," says Rooker. "He\'d never have shut it up else, would he? '
        .. 'Stands to reason."',
}
