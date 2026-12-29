---
name: silvermere-combat-scripting
description: Script Silvermere combat rules in a Lua pack — stances and tactics, maneuvers with cooldowns and charges, powers that last rounds or minutes, changing a blow's numbers (fighter) or result (blow), extra blows and counters, ending a round (swing), changing casts (cast, cast_done), monster casts (monster_cast, monster_cast_done), damaging players (p:damage), who monsters attack (monster_choice), and pets. Use when writing or debugging any class ability that touches a fight.
---

# Combat scripting

Read first: `book/src/docs/hooks.md` (every hook, its tier and which pack uses it),
`book/src/tutorials/armsman.md` (tactics, maneuvers, cooldowns, extra blows),
`book/src/tutorials/war-mage.md` (cast in the round), `book/src/tutorials/invisibility.md`
(monster choice), `book/src/tutorials/monster-spells.md` (monster casts, scripted poison) and
`book/src/tutorials/pets.md`.

## Pick the hook

| To change | Hook | Notes |
|---|---|---|
| hit chance, damage range, crit, dodge, energy of a blow | `fighter(att, def, a, d, move)` | Blow tier: numbers only, no damage or tells that need Action |
| a blow's damage or crit after the roll | `blow(att, def, b, move)` | `b.outcome`, `b.damage`, `b.critical`; damage 0 becomes "armour stopped it" |
| something after a player's blow landed | `struck(p, m, b, move)` | Action tier: may `m:damage{...}` with its own line |
| the auto-combat round itself | `swing(p, m, n)` | `false` ends the round before blow `n` |
| a cast's chance, cost, or melee after | `cast(p, target, spell, c)` | `false` cancels; in auto-combat it becomes a melee round |
| after a cast | `cast_done(p, target, spell, r)` | `r.outcome`, `r.damage`, `r.killed` |
| a monster's cast: its chance, its spell, or none at all | `monster_cast(m, p, spell, c)` | before the cast roll; `c.kind` (`attack`, `hit`, `spells`, `create`, `death`), `c.chance_add`; `false` cancels |
| after a monster's cast | `monster_cast_done(m, p, spell, r)` | `r.outcome`, `r.damage`, `r.killed` |
| who a monster attacks | `monster_choice(m, p)` | a number added to the 50 roll; positives are rolled first |
| counting down, ending effects | `round_tick()` | walk `sm.players()` |

`att.class ~= nil` means a player. `move` is `"attack"`, `"backstab"`, `"kick"`, ...

## Patterns

- **State per login** in `sm.session(p)`: cooldowns, a one-round note (`crit_cut`), a buff's
  rounds left. Clear one-round state in `round_tick`.
- **Cooldowns in rounds.** `round_tick` counts every cooldown down. The Armsman has a
  general cooldown after any maneuver plus each maneuver's own, and a list of charges per
  maneuver (Destroyer and Aegis give two). Tell the player the wait on a refusal (`You can't
  kick for 3 more rounds.`) and a ready line when one ends; keep both in settings.
- **Refund on a no-op:** a maneuver whose function returns `false` (no foe) gives its charge
  back.
- **Next-blow effects:** set a flag on use, read it in `fighter` (accuracy) and `blow`
  (damage), clear it in `blow`.
- **"Go first next round"** or a crit bonus on the first attack: a session flag that
  `fighter` reads on blow 1 (or `swing` with `n == 1`). Check `docs/scripting.md` for a
  field that changes the round's order before planning one; if there isn't one, it needs an
  engine hook.
- **Rolling twice** ("lucky" crits: take the higher of two damage rolls): in `blow`, when
  `b.critical`, roll again from the blow's range with `math.random` and keep the higher. The
  game's generator is seeded, so tests replay it.
- **Timed buffs** in minutes: store the end in session as rounds (a round is about 5
  seconds, check the engine) or count them down in `round_tick`.
- **Blows outside the round:** `p:extra_blow{ target, weapon }` (Throw, Sweep).
  `def:counter{ target, hit_pct, crit_add }` queues a counter after the monster's attack, and
  the `counter` hook reports it.
- **Monsters:** `m:damage{ amount, element, by, armour }`, `m:stun(rounds)`,
  `m:add_spell(n, rounds)`, `m:anger(p)`, `m:ability(name)` (with the spells on it: a
  player's Mute shows here).
- **Hurting players from a script:** `p:damage{ amount, element }` (cut by `p:resist(element)`;
  the engine's knock-out and death; nothing said, so tell them). Damage over time is a
  lasting spell the player holds (`p:has_spell`) plus `round_tick` doing the damage, ended
  early with `p:end_spell(n)`: the toad venom (`monsters/old_trade_road_monsters/toad_venom.lua`).
- **A spell effect only sometimes** (a poisoned bite, a 10% proc): a `monster_cast` hook that
  returns `false` for the rest, checking `c.kind` so other casts of the spell are left alone.
- **Monster behaviour the original lacks** (muted monsters failing casts, silenced bosses,
  phases that change spells) goes in `monster_cast`, never in the engine.
- **Taunts:** `monster_choice` returning a big positive number (Stomp's draw of 50) makes a
  monster all but sure to pick that player.

## Budgets and errors

- Blow-tier hooks run inside every blow: keep them short, and do no table building there.
- A hook that errors is logged and skipped. Three budget stops in a row turn its file off.
  So test every branch; a silent skip looks like "the ability does nothing".
- Dealing damage, giving items, writing saved values and spawning need Action tier or more.

## Verifying percentages

Effects like "+20% swing speed" or "foes hit 10% less often" need many trials. In tests,
either pin the roll (a 100% case) or count over many seeded rounds and check a band
(`silvermere-pack-testing`). On a live server, log the outcomes and test them statistically
(the Blightmud stats logger in `E:/Repos/silvermere-blightmud` does this for the Armsman).
