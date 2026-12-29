# Monsters that cast: the goblin hexer and the poison toad

The room just before the Western Bridge on the Old Trade Road (map 18, room 13) holds the
road's first monsters that use spells:

- the **goblin hexer** casts magic missile at the player it fights;
- the **giant poison toad**'s bite sometimes poisons, with a venom of its own that hurts a
  little every round until it wears off, is shaken off or is cured.

They show the two ways a monster uses a spell, and how a pack's Lua decides what a spell does
when the engine's own rules aren't enough.

You'll use:

- a monster's `spells` list, and `hitspell` on an attack
- `sm.define.spell` with `magic = 'Mon-0'` (the Monster school) and `element`
- the `monster_cast` hook, `round_tick`, `p:damage`, `p:end_spell`
- an `arena-spawn` lair that keeps one of each

The files are in `monsters/old_trade_road_monsters/`: `monsters/road/goblin_hexer.json`,
`monsters/road/giant_poison_toad.json` and `toad_venom.lua`. The two monsters are shown here as
`build_monster` calls. Their JSON files have the same fields, and name the venom by its id:
`"hitspell": "toad_venom"`. The spell is shown as `sm.define.spell`, and its JSON file is
`spells/road/toad_venom.json`. Read
[Monsters from scratch](monsters.md) first; this chapter builds its monsters with
`commons.monsters.build_monster` (its [section 13](monsters.md#13-the-same-thief-with-commons)).
The field-by-field reference is silvermere-lua's
[`docs/scripting.md`](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#new-monsters).

## 1. A monster that casts: the goblin hexer

```lua
-- stock magic missile
local MAGIC_MISSILE = 1

return monsters.build_monster {
    pack = 'old_trade_road',
    id = 'goblin_hexer', name = 'goblin hexer',
    level = 3, exp = 45, maxhp = 36, hpregen = 3, energy = 1000,
    ac = 10, dr = 0, magicres = 60, bsdefense = 0,
    montype = 'Wanderer',
    attacks = {
        { name = 'staff', verb = 'raps', miss_verb = 'swings at',
          pct = 100, accuracy = 25, min = 1, max = 5, energy = 500 },
    },
    spells = { { spell = MAGIC_MISSILE, pct = 25 } },
    -- desc, cash, arrive, death and names as any monster's
}
```

`spells` is the whole of it. After each combat round in which the hexer fought a player, it
rolls once against its list: here a 25% chance of magic missile at that player. The rest of
the time it casts nothing, and its staff does the fighting.

- **`spell`** is a spell number: a stock one, as here, or one a script defines
  (`sm.id.spell('...')`, before or after its definition).
- **`pct`** is that spell's own chance. A list holds up to 5 spells, and their chances add up
  to at most 100; one roll picks at most one of them.
- **Its cast** is the stock monster cast: the cast roll, the player's magic resistance, the
  spell's messages ("Goblin hexer casts magic missile on you for 7 damage!") and its effects.

<details><summary>Why <code>MAGIC_MISSILE = 1</code>, and not <code>sm.stock.spell('magic missile')</code>?</summary>

Both give 1 on a stock world. The number keeps the pack's tests simple: the road's test world
is a small fixture with no stock spells, so the test adds one blank spell under number 1
rather than a spell with the stock name. The road names its stock monsters by number too (the
wild dog is 50). Name the constant, as here, so nobody has to look 1 up.

</details>

<details><summary>Why there's no <code>level</code> on the missile</summary>

A spell in the list may give `level`, its cast level (0 to 127, the monster's own level when
left out). As in the original game, a spell from the list cast **at one player** goes off at
level 0, whatever the list says: its strength is rolled between the spell's own minimum and
maximum, 4 to 12 for magic missile. The level counts for a spell the monster casts on itself
or on the whole room. So the hexer leaves it out.

</details>

`createspell` and `deathspell` name one spell each, cast as the monster spawns and as it dies,
at level 1 and with no target: give them a spell on the monster itself (a buff) or on the room.

## 2. A spell only monsters cast: the toad venom

Stock MajorMUD files its monster-only spells under the Mage school at level 0, so they sit
in the mage spells. silvermere has a school for them, the **Monster school**: `magic = 'Mon-0'`.
No class may have it, so no player can learn, train, read from a scroll, be given or cast a
Monster spell. Use it for every spell only monsters should use.

```lua
sm.define.spell {
    id = 'toad_venom', like = 1, name = 'toad venom', short = 'tvnm',
    magic = 'Mon-0', element = 'poison',
    duration = M.ROUNDS * 2 + 4, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Poison', value = 0 } },
}
M.VENOM = sm.id.spell('toad_venom')
```

- **`like = 1`** copies magic missile: a spell at one target. The fields given replace its
  own; everything else (its target, its type) is the missile's.
- **`magic = 'Mon-0'`** is the school and its level in one, as a class writes its magic
  (`magery = 'Monster', magelvl = 0` says the same).
- **`element = 'poison'`:** the element decides what resists it. A Poison spell that lasts is
  one every cure poison spell ends: a priest's or a druid's cure poison ends the venom with no
  code of ours.
- **`duration`** counts down every 3 seconds, not every combat round (5 seconds). `M.ROUNDS` is 6
  rounds, 30 seconds, and the spell is given longer than that: section 5 ends it on time.
- **`M.VENOM = sm.id.spell('toad_venom')`** keeps its number for the hooks below.

<details><summary>Why one <code>Poison</code> ability at <code>value = 0</code>, with <code>minval = maxval = 0</code>?</summary>

A spell needs at least one ability to put anything on the player; one with none does nothing.
The stock `Poison` ability does two things:

- **It raises the player's poison level** to the spell's strength. The poison level is the
  stock poison: it hurts that much every 30 seconds. `value = 0` means "the spell's
  strength", and `minval = maxval = 0` makes the strength 0, so the level isn't raised: the
  venom's damage is ours, every round, from section 4.
- **It skips the poison-immune.** A kang has Poison Immunity from its race, so the venom
  never lands on a kang at all.

What's left is a lasting spell on the player: `p:has_spell` sees it, it counts down its 7
rounds, and cure poison ends it.

</details>

## 3. The bite: `hitspell`

```lua
attacks = {
    { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
      pct = 100, accuracy = 40, min = 4, max = 12, energy = 1000,
      hitspell = sm.id.spell('toad_venom') },
},
```

`hitspell` on an attack is a spell cast at the player on **every hit of that attack that does
damage**, as stock poisoned bites are: a miss, or a blow the armour stops, casts nothing. It's
cast as any monster spell is, so the player's magic resistance can still stop it.

Every damaging bite is too often for this toad: the design wants one bite in ten to poison.
There are two ways to get "sometimes".

- **The stock way:** two attacks alike but for the hit spell, splitting `pct`:
  `{ pct = 90, ... }, { pct = 10, ..., hitspell = ... }`. Each blow picks an attack by `pct`,
  so 10% of blows are the venomous one, and only those of them that do damage poison.
- **A hook,** as the toad does (next section). Every damaging bite tries the venom, and a
  `monster_cast` hook lets 10% through. One attack, and the chance is a number in Lua that a
  later rule (a stronger toad, a resistance charm) can change.

## 4. Deciding in Lua: `monster_cast`

```lua
-- a bite: only BITE_PCT in 100 poison; a cancelled one says nothing
sm.on('monster_cast', function(m, p, spell, c)
    if spell == M.VENOM and c.kind == 'hit' and math.random(100) > M.BITE_PCT then
        return false
    end
end)
```

`monster_cast` runs before every monster's cast, before its cast roll: the monster, the
player it's cast at (nil for a spell on itself or the room), the spell number, and a table
`c`. Returning `false` cancels the cast: nothing is cast, nothing is said, no energy is spent.

- **`c.kind`** says where the cast comes from: `'attack'` (a spell attack), `'hit'` (an
  attack's hit spell), `'spells'` (its spell list), `'create'` or `'death'`. The toad checks
  `'hit'`, so the hook leaves the venom alone if some other monster ever casts it another way.
- **`math.random(100) > M.BITE_PCT`** is true 90 times in 100 with `BITE_PCT = 10`: those
  casts are cancelled, and the other 10 go on to the stock cast.

<details><summary>What else <code>c</code> holds</summary>

- **`c.chance_add`** (0) is added to the cast roll's chance, in percent, for a cast at a
  player; every hook's change adds up. A list or hit spell casts at a chance of 100, a spell
  attack at its attack's cast percent. A pack could make a muted monster fail:
  `local _, muted = m:ability('Mute'); if muted then c.chance_add = c.chance_add + 3 * m:ability('Spellcasting') end`
  (the original game ignores Mute on a monster's casting).
- **`c.spell` and `c.level`** may be changed to cast something else, except for a spell
  attack, whose spell and level are its attack's own.
- A cancelled **spell attack** becomes a normal blow instead, as when the game casts nothing.

`monster_cast_done` runs after the cast: `r.outcome` is `'applied'`, `'resisted'`, `'failed'`,
`'tired'` (too little energy) or `'nothing'` (nothing cast, or cancelled), with `r.damage` and
`r.killed`. The book's [hooks page](../docs/hooks.md#casting) lists both.

</details>

## 5. The poison's rounds: `round_tick`, `p:damage`, `p:end_spell`

```lua
-- by player id: the rounds it has left
local left = {}

sm.on('monster_cast_done', function(_, p, spell, r)
    if spell == M.VENOM and p and r.outcome == 'applied' then left[p.id] = M.ROUNDS end
end)

-- each round: the venom's damage, then its end, or the roll to shake it off
sm.on('round_tick', function()
    local still = {}
    for _, p in ipairs(sm.players()) do
        if p:has_spell(M.VENOM) then
            -- nothing noted: they've had it since before a restart
            local rounds = (left[p.id] or M.ROUNDS) - 1
            local amount = math.random(100) <= M.TWO_PCT and 2 or 1
            local dealt, died = p:damage { amount = amount, element = 'poison' }
            if dealt > 0 and not died then
                p:tell(('The toad venom burns in your veins for %d damage!'):format(dealt), 'red')
            end
            if died then
                -- the spell went with them
            elseif rounds == 0 then
                p:end_spell(M.VENOM)
                p:tell('The toad venom wears off.', 'green')
            elseif math.random(1000) <= M.SHAKE_PERMILLE then
                p:end_spell(M.VENOM)
                p:tell('You shake off the toad venom.', 'green')
            else
                still[p.id] = rounds
            end
        end
    end
    left = still
end)
```

`round_tick` runs at the end of every combat round, every 5 seconds, with no arguments: the
script walks `sm.players()` for what it tracks. For each player with the venom:

- **The damage:** 1, or 2 when `math.random(100) <= M.TWO_PCT` (25): a quarter of the rounds.
- **`p:damage{ amount, element }`** hurts the player and says nothing: the script tells them.
  `element = 'poison'` cuts it by their poison resistance, so a player immune to poison takes
  none. A player taken below 0 hit points is knocked out, and one past death dies, as the
  stock poison does. It returns the damage dealt and whether they died.
- **Shaking it off:** after the damage, a roll of `M.SHAKE_PERMILLE` (75) in 1000, 7.5%, ends
  the venom early. `p:end_spell(n)` ends a spell as its last round would.
- **Its end:** `left` counts the rounds, from `monster_cast_done`, and the script ends it after its
  6th round's damage. The game counts a spell's `duration` down every 3 seconds, not every round, so
  a `duration` of 6 would be over in 18 seconds. The spell is given longer than it needs.

<details><summary>Where 6 on average comes from</summary>

Each round does 1.25 on average (1, and 2 a quarter of the time). The venom lasts its 6
rounds unless a 7.5% roll ends it sooner, so it lasts 5 rounds on average: 1.25 × 5 = 6.
At most it does 12 (2 every round, never shaken off). The design's table
([ruined_farmstead.md](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/design/ruined_farmstead.md))
worked them out for 7 rounds; the four numbers are constants at the top of
`toad_venom.lua`.

</details>

<details><summary>Why <code>if not died</code></summary>

By the time `p:damage` returns `died`, the engine's death has run: "You have been killed!",
and every spell on the player ended, the venom with them. A burning line after that would
come after their death, and there's no venom left to shake off, so the script stops there.

</details>

## 6. Immunity and cures, with no code

Two things the venom does without a line of Lua:

- **A kang is never poisoned.** Kang have Poison Immunity 100 from their race. The spell's
  stock `Poison` ability skips the poison-immune, so the venom is never put on them, and
  `p:resist('poison')` is 100, so `p:damage` with `element = 'poison'` would deal them nothing
  anyway. Any other source of Poison Immunity (an item, a spell) counts the same.
- **Cure poison ends it.** The venom is a lasting spell of the Poison element, which is what
  every cure poison spell ends.

## 7. Where they live: one of each, 4 minutes apart

```lua
-- the room before the bridge: a giant poison toad and a goblin hexer, one of each;
-- one killed comes back 4 minutes later
[13] = rb.lair{ type = 'arena-spawn', group = 'Wanderer',
    always = { M.GIANT_POISON_TOAD, M.GOBLIN_HEXER },
    monsters = { M.GIANT_POISON_TOAD, M.GOBLIN_HEXER },
    min = 2, max = 2, per_round = 2, regendelay = 4 },
```

An `arena-spawn` lair (commons' `rooms.lair`) fills a room from a list while players are in it.

- **`always`** keeps one of each listed monster while the room has space, so it's always a toad
  and a hexer, never two toads.
- **`min = 2, max = 2`** fills the room to two, even for one player. **`per_round = 2`**
  spawns both in the same round.
- **`regendelay = 4`** holds the next spawn back 4 minutes after a kill.
- **`group = 'Wanderer'`** keeps the room a Wanderer room like the rest of the road, for
  monsters wandering through; the lair itself spawns only its list.

## 8. Testing it

The road's tests (`zones/old_trade_road/tests/road.rs`) build a fixture world, add a blank
spell 1 for magic missile, and load the pack. Two tests cover these monsters:

```rust
#[test]
fn the_toad_venom_poisons_a_tenth_of_bites_ticks_and_wears_off() {
    // ... a player in room 13, a tick to spawn the pair, the toad found in the room
    // the bite's venom: most bites don't poison; one in ten or so does
    while !poisoned(&w) {
        bite(&mut w); // combat::monster_cast(w, toad, None, ayla, venom): a hit spell
    }
    // each round: 1 or 2 damage, until it's shaken off
    while poisoned(&w) {
        let before = me(&w).hp;
        lua::fire(&mut w, "round_tick", Tier::Event, |_, lua| ().into_lua_multi(lua));
        dealt.push(before - me(&w).hp);
    }
    assert!(dealt.iter().all(|d| [1, 2].contains(d)), "{dealt:?}");
    // ... the lines the player saw, then a kang: 300 bites and never poisoned
}
```

- **A bite without a fight:** `combat::monster_cast(world, monster, None, player, spell)` is
  the engine's hit-spell cast, the one a damaging bite makes. It runs the `monster_cast` hook,
  so the test sees the 10% at work.
- **A round without a fight:** firing `round_tick` at `Tier::Event` runs the hook as the
  engine's combat round does.
- **Random rolls:** the 10%, the 1 or 2 and the 7.5% are random, so the test loops until each
  thing happens (with a cap, so a broken roll fails rather than hangs) and checks every
  outcome is one of the allowed ones.
- **The other test** (`a_giant_poison_toad_and_a_goblin_hexer_keep_the_room_before_the_bridge`)
  checks the records (the venom's school, element and duration, the bite's hit spell, the
  hexer's 25% missile), the room's 4-minute delay, and that a player walking in finds one of
  each.

## 9. Trying it

Walk the road west from the Western Gate to the room before the bridge (room 13), and fight.
The hexer's missile comes a round in four; the toad's venom on about one bite in ten that
lands. A priest or druid with cure poison ends it; a kang never gets it.
