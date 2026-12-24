-- The Clay Pits, levels 12 to 14: what was made here, and has gone on being made. A clayman that breaks may have something wet in
-- it (areas/pits.lua has the drowned pit it goes back to).
--
-- Returns { CLAYMAN, SLIP, KILN_IMP, PITMAN, FIRED, KILNWIFE }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local common = sm.require('packs.red_valley.monsters.common')
local beast, BAND = common.beast, common.BAND.PITS

local M = {}

local SPARK = common.spell('kiln_spark', 'gob of fire', 'rvkf', 'hot', 7, 20,
    '%s spits a %s at you for %d damage!', '%s spits a %s at %s for %s damage!')

M.CLAYMAN = beast {
    id = 'clayman', name = 'clayman', genindex = BAND,
    desc = [[A man of raw red clay, thumbprints and all. Whoever made him had seen men, but not from the front. He's carrying a hod,
        and he walks like somebody who's paid by the day.]],
    exp = 620, maxhp = 152, ac = 39, dr = 5, magicres = 45, charmlvl = 999,
    attacks = {
        { name = 'fist', verb = 'punches', miss_verb = 'throws a fist at', pct = 70, accuracy = 84, min = 7, max = 21,
          energy = 500 },
        { name = 'hod', verb = 'empties a hod of bricks over', miss_verb = 'swings a hod at', pct = 30, accuracy = 80,
          min = 9, max = 26, energy = 500 },
    },
    arrive = '%s tramps in from %s.', death = 'The clayman cracks across the middle, and stops being anybody.',
    names = { before = { 'left-handed', 'thumb-marked', 'unfinished' }, keep = true },
}

M.SLIP = beast {
    id = 'wet_slip', name = 'wet slip', genindex = BAND + 1,
    desc = [[Clay with too much water in it, standing up by itself. Every now and then there's a face, and it's a different one.]],
    exp = 480, maxhp = 122, ac = 33, dr = 4, magicres = 45, charmlvl = 999,
    attacks = {
        { name = 'slap', verb = 'slaps', miss_verb = 'slops over', pct = 75, accuracy = 90, min = 12, max = 33, energy = 1000 },
        { name = 'fill', verb = 'tries to get down the throat of', miss_verb = 'reaches for the face of', pct = 25, accuracy = 90,
          min = 15, max = 40, energy = 1000 },
    },
    arrive = '%s oozes in from %s.', death = 'The wet slip runs away in all directions.',
    names = { before = { 'dribbling', 'grey' }, keep = true },
}

M.KILN_IMP = beast {
    id = 'kiln_imp', name = 'kiln imp', genindex = BAND + 2, undead = false,
    desc = [[A thing like a cinder with a grin. Every kiln had one, and the potters left it a crust on the ledge so that nothing would
        crack. Nobody has left it anything lately.]],
    exp = 560, maxhp = 112, ac = 43, dr = 2, magicres = 52,
    attacks = {
        { name = 'claw', verb = 'scorches', miss_verb = 'grabs at', pct = 100, accuracy = 82, min = 4, max = 13,
          energy = 500 },
    },
    spells = { { spell = SPARK, pct = 45 } },
    arrive = '%s hops out of the fire to %s.', death = 'The kiln imp goes out, and leaves a smell of burnt toast.',
    names = { before = { 'cackling', 'smoking' }, keep = true },
}

M.PITMAN = beast {
    id = 'drowned_pitman', name = 'drowned pitman', genindex = BAND + 3, undead = true, gender = 'he',
    desc = [[He dug the drain, and he was in it when it did what it was for. His lamp is still in his hand, and it's full of water,
        and it's lit.]],
    exp = 660, maxhp = 142, ac = 41, dr = 3, magicres = 48, charmlvl = 999,
    attacks = {
        { name = 'mattock', verb = 'swings a mattock into', miss_verb = 'swings a mattock at', pct = 75, accuracy = 92,
          min = 14, max = 38, energy = 1000 },
        { name = 'cough', verb = 'coughs a bucket of cold water over', miss_verb = 'coughs at', pct = 25, accuracy = 92,
          min = 9, max = 31, energy = 1000 },
    },
    items = { { item = sm.id.item('pitmans_mattock'), pct = 4 }, { item = sm.id.item('pitmans_boots'), pct = 4 } },
    arrive = '%s wades in from %s.', death = 'The drowned pitman\'s lamp goes out.',
    names = { before = { 'dripping', 'stooped', 'silent' }, keep = true },
}

M.FIRED = beast {
    id = 'fired_clayman', name = 'fired clayman', genindex = BAND + 8,
    desc = [[This one went through the kiln and came out right: brick red, hard as a doorstep, and ringing faintly when he moves.
        He's been glazed, too, in green, down to the waist. Somebody was pleased with him.]],
    exp = 1300, maxhp = 215, ac = 44, dr = 4, magicres = 50, charmlvl = 999,
    attacks = {
        { name = 'fist', verb = 'clouts', miss_verb = 'swings at', pct = 70, accuracy = 90, min = 9, max = 24, energy = 500 },
        { name = 'both', verb = 'brings both fists down on', miss_verb = 'brings both fists down by', pct = 30,
          accuracy = 84, min = 14, max = 32, energy = 500 },
    },
    items = { { item = sm.id.item('terracotta_breastplate'), pct = 8 }, { item = sm.id.item('green_shard'), pct = 40 } },
    arrive = '%s comes ringing in from %s.', death = 'The fired clayman goes to pieces, all over the floor.',
    names = { keep = true },
}

-- The boss of the pits, for three of level 13 or 14. She opens her door (tells.lua: DUCK)
M.KILNWIFE = common.boss {
    id = 'kilnwife', name = 'Kilnwife', gender = 'she',
    desc = [[She was a kiln, round and as tall as a house, and Ned Garrow's wife used to talk to her. She has arms now. Her door's
        ajar, and it's white inside. She's humming, and she has something for you to get into.]],
    exp = 15500, maxhp = 780, hpregen = 30, ac = 42, dr = 4, magicres = 55,
    attacks = {
        { name = 'arm', verb = 'cuffs', miss_verb = 'swings a brick arm at', pct = 65, accuracy = 86, min = 4, max = 13,
          energy = 400 },
        { name = 'coals', verb = 'rakes hot coals over', miss_verb = 'rakes hot coals at', pct = 35, accuracy = 80, min = 4,
          max = 11, energy = 330 },
    },
    items = { { item = sm.id.item('kiln_iron'), pct = 35 }, { item = sm.id.item('salamander_gloves'), pct = 35 },
        { item = sm.id.item('green_shard'), pct = 100 } },
    arrive = 'From %s, %s settles onto her bricks.',
    death = 'The Kilnwife\'s door falls open. The light in her goes from white to red, and from red to nothing much.',
}

return M
