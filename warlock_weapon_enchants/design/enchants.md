# Warlock weapon enchants

Self buffs a Warlock casts on their own weapon. Each one adds elemental damage to melee blows, like a flaming weapon, while it lasts. Each also works with one of the Warlock's attack spells. An enchant comes about two levels before its spell: frost jet, lightning bolt, sunbolt and eldritch bolt.

Most of them share the same shape. A blow procs a short buff, and the attack spell uses it up.

- They last the standard 3 minutes (60 rounds of lasting spells, which tick every 3 seconds). Athame lasts 5 minutes (100).
- "Ticks" and "rounds" for the procs are combat rounds: `round_tick`, the end of each round of auto-combat.
- The scrolls can be used by Warlocks (class 11) only.

Meteor swarm and dragon breath enchants aren't designed yet.

## The enchants

### Flametongue (ftng): built

- **Learning it:** level 3. Scroll at the Newhaven spell shop (48) and at Aiken in Silvermere (shop 9), 17 gold.
- **Casting:** 6 mana, 3 minutes.
- **Burn:** each landed blow burns for extra damage, a separate row like a proc: 1-4 at level 3, rising to 3-7 at level 11. "Your strike burns <target> for <damage>!"
- **Heat proc:** 25% on each landed blow. For 2 rounds, the next frost jet does 20% more. Only one at a time; another proc sets it back to 2 rounds.
  - Proc line: "The air around you heats up."
  - Ending line, if it runs out unused: "The air around you cools down."
- **Frost jet:** a successful frost jet uses the heat up. Right after frost jet's damage: "<target>'s heated body is cracked by cold for <damage>!"

### Shock Strike (sbld): built

- **Learning it:** level 6. Scroll at Aiken, 60 gold.
- **Casting:** 10 mana, 3 minutes.
- **Shock:** each landed blow shocks for a flat 2 (level 6) to 4 (level 12). "Your strike shocks <target> for <damage>!"
- **Ionized Air proc:** lasts 2 rounds. "The air around you hums with static electricity!"
  - The next lightning bolt costs less (1 mana at level 6 up to 4 at level 12, given back after the cast) and is easier to cast.
  - Casting lightning bolt uses it up. "The air around you calms." is said when it's used and when it runs out.

### Shining Strike (gldf): built

- **Learning it:** level 10. Scroll at Aiken, 125 gold.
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

## Choices made while building

These weren't in the design, so they're starting points to review.

- **The spells' own lines:** the lines as each enchant starts and ends (Flametongue: "Your weapon bursts into flame!" / "The flames around your weapon die away.").
- **The proc line once:** a proc's line is said when it starts, not again when a later blow sets it back to its full rounds.
- **Frost jet's 20%:** it is 20% of the damage frost jet dealt (after the monster's cold resistance), rounded, at least 1, dealt with no further resistance.
- **A frost jet that kills:** it still uses the heat up, with no extra line.
- **Mana:** the costs are as given: 6, 10, 16 and 24. The last two are double their spells' (sunbolt 8, eldritch bolt 12), more than "+2-5".
- **Prices:** each scroll is a little under its attack spell's, about 5/6 of it: Flametongue 17 gold (frost jet 20), Shock Strike 60 (lightning bolt 75), Shining Strike 125 (sunbolt 150), Athame 500 (eldritch bolt 600).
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
- **How they're built:** each enchant is a copy of the stock blur, its dodge set to nothing. The slot only shows the spell is on; the work is in the pack's hooks (`struck`, `cast_done`, `round_tick`). The scrolls copy the scroll of blur.
