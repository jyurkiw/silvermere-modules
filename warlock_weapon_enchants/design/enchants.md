# Warlock weapon enchants

Self buffs a Warlock casts on their own weapon. Each one does something to the Warlock's melee blows while it lasts: the first four add elemental damage, like a flaming weapon, and the last two build up stacks. Each also works with one of the Warlock's attack spells. An enchant comes about two levels before its spell: frost jet, lightning bolt, sunbolt, eldritch bolt, meteor swarm and dragonfire.

Most of them share the same shape. A blow procs a short buff, and the attack spell uses it up. Accretion Blade and Wyrmtongue build stacks over several rounds instead, which the spell (or, for Accretion Blade, a round of blows) uses up.

- They last the standard 3 minutes (60 rounds of lasting spells, which tick every 3 seconds). Athame, Accretion Blade and Wyrmtongue last 5 minutes (100).
- "Ticks" and "rounds" for the procs are combat rounds: `round_tick`, the end of each round of auto-combat.
- The scrolls can be used by Warlocks (class 11) only.

## The enchants

### Flametongue (ftng): built

- **Learning it:** level 3. Scroll at the Newhaven spell shop (48) and at the grizzled warlock, 17 gold.
- **Casting:** 6 mana, 3 minutes.
- **Burn:** each landed blow burns for extra damage, a separate row like a proc: 1-4 at level 3, rising to 3-7 at level 11. "Your strike burns <target> for <damage>!"
- **Heat proc:** 25% on each landed blow. For 2 rounds, the next frost jet does 20% more. Only one at a time; another proc sets it back to 2 rounds.
  - Proc line: "The air around you heats up."
  - Ending line, if it runs out unused: "The air around you cools down."
- **Frost jet:** a successful frost jet uses the heat up. Right after frost jet's damage: "<target>'s heated body is cracked by cold for <damage>!"

### Shock Strike (sbld): built

- **Learning it:** level 6. Scroll at the grizzled warlock, 60 gold.
- **Casting:** 10 mana, 3 minutes.
- **Shock:** each landed blow shocks for a flat 2 (level 6) to 4 (level 12). "Your strike shocks <target> for <damage>!"
- **Ionized Air proc:** lasts 2 rounds. "The air around you hums with static electricity!"
  - The next lightning bolt costs less (1 mana at level 6 up to 4 at level 12, given back after the cast) and is easier to cast.
  - Casting lightning bolt uses it up. "The air around you calms." is said when it's used and when it runs out.

### Shining Strike (gldf): built

- **Learning it:** level 10. Scroll at the grizzled warlock, 125 gold.
- **Casting:** 16 mana, 3 minutes.
- **Glare:** every landed blow blinds the target: -5% accuracy for 1 round. Fire resistance resists it; fire immunity stops it.
  - "The glare from your mirrored weapon blinds <target>!"
  - "The glare from your mirrored weapon is resisted!"
  - "The glare from your mirrored weapon does nothing!"
  - "<target> recovers from their blindness." (only when it runs out)
- **Sunbolt:** a sunbolt at a blinded target uses the glare up and confuses it, as the confusion spell does, for 3 rounds. "Your Sunbolt blinds <target> and they stumble around blind!"

### Athame (atng): built

- **Learning it:** level 17. Scroll at the Blue Tower (Jorah's Mage Spells, shop 174), 500 gold.
- **Casting:** 24 mana, 5 minutes.
- **Surge:** extra damage of a random arcane type (fire, cold or lightning), 40-65, on 20% of landed blows and on every critical. "Power surges around you, burning/freezing/electrocuting <target> for <damage>!"
- **Arcane anomaly:** an eldritch bolt makes an arcane anomaly for 3 rounds. "An arcane anomaly forms nearby and floats towards you."
  - The next eldritch bolt uses it up, and it explodes as a fireball: "An explosion rocks the room for <damage>!"
  - Otherwise it dissipates and gives back 6-9 mana: "The anomaly settles on your skin. You feel energized!"

### Accretion Blade (acbl): built

- **Learning it:** level 22. Scroll at the aged titan (Very Powerful Spells, shop 75, in the Ancient Keep), 1,500 gold.
- **Casting:** 28 mana, 5 minutes.
- **Detritus stacks:** a landed blow adds a stack 50% of the time, and every critical one adds a stack. "Detritus/Debris float around the room!"
- **Activation:** at 3 stacks the debris activates. "The area is thick with detritus/debris!" The 3 stacks carry into the active debris, and procs after activation keep adding to it, each one more damage.
- **Melee consumption:** the active debris holds through the rest of the activating round and the Warlock's next full round of blows. After that round's blows: "Detritus/Debris pummel <target> for <damage>!", 5-9 for each stack.
- **Meteor swarm consumption:** each meteor (one meteor swarm cast) while the debris is active also takes stacks x 9-12: "The detritus/debris pummel <target> for <damage> damage!" Every meteor that round gets it, and the stacks clear at the end of the round.
- **Running out:** with no round of blows or meteors after it, the active debris lasts 2 rounds. "The debris/detritus crumble to the floor."
- Any consumption clears every stack. All of its damage is cut by the monster's armour, as a weapon blow's is.
- "Detritus" or "debris" is picked at random for each line.

### Wyrmtongue (wtng): built

- **Learning it:** level 28. Scroll at the aged titan (shop 75), 25 platinum (2,500 gold).
- **Casting:** 32 mana, 5 minutes. "You cast Wyrmtongue on your <weapon>." / "It glows with an inner heat."
- **Heat stacks:** every landed blow adds a stack, up to 20. A stack lasts 12 rounds; each new stack sets that back to 12, and when it runs out one stack falls off and the 12 rounds start again.
- **Cheaper dragonfire:** the next dragonfire costs 2% less for each stack (up to 40% at 20 stacks).
- **The sweep:** reaching 10 stacks: "Your <weapon> begins to glow with a powerful heat!" A dragonfire cast with 10 or more stacks hits its target as normal, then sweeps every other monster in the room: "You sweep the room with Dragonfire for <damage> damage!"
- **Using them:** casting dragonfire uses up 10-15 stacks (all of them, if fewer).

## Choices made while building

These weren't in the design, so they're starting points to review.

- **The spells' own lines:** the lines as each enchant starts and ends (Flametongue: "Your weapon bursts into flame!" / "The flames around your weapon die away."; Accretion Blade: "Grit and stone begin to cling to your weapon." / "The grit falls away from your weapon.").
- **The proc line once:** a proc's line is said when it starts, not again when a later blow sets it back to its full rounds.
- **Frost jet's 20%:** it is 20% of the damage frost jet dealt (after the monster's cold resistance), rounded, at least 1, dealt with no further resistance.
- **A frost jet that kills:** it still uses the heat up, with no extra line.
- **Mana:** the costs are as given: 6, 10, 16 and 24. The last two are double their spells' (sunbolt 8, eldritch bolt 12), more than "+2-5".
- **Prices:** each scroll is a little under its attack spell's, about 5/6 of it: Flametongue 17 gold (frost jet 20), Shock Strike 60 (lightning bolt 75), Shining Strike 125 (sunbolt 150), Athame 500 (eldritch bolt 600), Accretion Blade 1,500 (meteor swarm 1,750), Wyrmtongue 25 platinum, or 2,500 gold (dragonfire 3,000).
- **Shock Strike's proc chance:** the design gives none, so it starts at Flametongue's 25% (a setting).
- **Shock Strike's easier cast:** the design gives no number. Ionized air adds 10 to lightning bolt's chance to cast (a setting).
- **Shock Strike's mana back:** it comes after the cast. A failed bolt costs half its mana, so it gets half back.
- **Shining Strike's stacking:** "-5% accuracy per hit" is read as stacking, each glaring blow another 5% off the monster's chance to hit, up to 5 blows (25%). The glare is set back to its full length by each blow. The amount and the cap are settings.
- **Shining Strike's length:** players and monsters attack in either order in a round, and `round_tick` comes after both. So the "1 tick" glare lasts to the end of the round after the blow (setting `glare_rounds = 2`); otherwise a monster that attacks first in the round would never be blinded.
- **Shining Strike against fire resistance:** immunity (100% or more) always stops it; a resistance of N% resists it N% of the time.
- **Shining Strike's confusion:** a sunbolt only confuses when it succeeds and does damage. The confusion is the stock spell's (63) at its own strength, for 3 of the monster's rounds.
- **Athame's anomaly:** only a successful eldritch bolt makes or sets off an anomaly. It is only made while Athame is on, but one already made can be set off after Athame ends. Setting one off doesn't make another.
- **Athame's explosion:** "basically fireball" is one roll of the stock fireball's base damage, 33-45 (settings), dealt as fire to every monster in the room that isn't someone's own. The eldritch bolt's target takes it too.
- **Athame's mana:** the 6-9 mana comes back when the anomaly runs out unused.
- **How they're built:** each enchant is a copy of the stock blur, its dodge set to nothing. The slot only shows the spell is on; the work is in the pack's hooks (`struck`, `cast_done`, `round_tick`, and `swing` for Accretion Blade's round of blows). The scrolls copy the scroll of blur. Wyrmtongue has a cast message of its own (`cast_texts` in `M.define`), with the caster's line left empty so the script can name the weapon.

## Choices for Accretion Blade and Wyrmtongue

Settled with you:

- Every meteor in the round gets Accretion Blade's bonus; the stacks clear at the round's end.
- "Detritus" or "debris" is random on each line.
- Wyrmtongue's sweep is the dragonfire's own damage roll, before the target's resistance, dealt to each other monster and cut by its own fire resistance. One line, showing that roll.
- Shock Strike stays as built. Only Wyrmtongue has the 12-round stacks.

Starting points, to review:

- **Accretion's stacks before activation** stay while the spell is on; the spell ending clears them at the end of that round. Meteors don't touch them, only active debris. Active debris finishes even if the spell ends first.
- **Melee consumption timing:** it's counted in combat rounds (`round_tick`). Activated in round N, the debris is consumed at the end of round N+1 if the Warlock swung at all that round, at the monster it last struck. If that monster is gone, it crumbles instead.
- **Armour:** cut once for each pummel line (once for melee, once for each meteor), by the monster's damage resistance, as a blow is. The debris has no element.
- **Wyrmtongue's mana:** given back after the cast, as Shock Strike's is, so the full cost is still needed to cast. 2% of dragonfire's 16 mana per stack, rounded. A failed dragonfire gets half back and uses no stacks.
- **Owned monsters** are left out of the sweep, as in Athame's explosion.
- **No weapon:** "your <weapon>" reads "your weapon" when nothing is wielded.
- **Falling below 10 stacks** is silent. Dragonfire then hits only its target.
- **The sweep line** is said only when there's another monster in the room to sweep.
- **The spell ending** clears Wyrmtongue's stacks at the end of that round, as Accretion Blade's are.
- **Wyrmtongue's own lines:** "You cast Wyrmtongue on your <weapon>." / "It glows with an inner heat." replace the stock cast line; the others in the room still see the stock ones. Its ending line: "The heat fades from your weapon."


Engine support needed (silvermere-lua, stacked after #22):

- `m:damage{ ..., armour = true }`: cut by the monster's damage resistance, as a weapon blow is (jyurkiw/silvermere-lua#23).
- `r.rolled` on `cast_done`: the damage rolled before the target's resistance, for the sweep (jyurkiw/silvermere-lua#24). It is the spell's own roll, without the caster's spell damage bonus.

## The grizzled warlock

A shop of his own in the Arena Entrance (1/203), "The Grizzled Warlock", sells the scroll of every enchant above, at the prices given. The room becomes a Shop room with a new description, and a Protected (safe) room; its name, exits and stock Patrol flag stay as they are.

- **Why:** the scrolls used to sell at Aiken, Silvermere's Mage Spell Shop (9). It has too few free slots for them beside other packs' scrolls (invisibility's), and a shop with no slot for a definition's item stops the server's start.
- **The other shops** (Newhaven, the Blue Tower, the aged titan) still sell the scrolls they did.
