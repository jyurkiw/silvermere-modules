# Invisibility and Mercy

Two self spells for the squishy casters in a group. While one is on, monsters are half as likely to pick the caster, so they go for someone else in the room, ideally the one who wants to take the hits. Invisibility is the Mage's; Mercy is the Priest's. Apart from the name and lines they're the same spell.

## The spells

### Invisibility (invi): built

- **Learning it:** level 14, Mage class only (Mage school, magic level 3, so not the Warlock). The scroll is free at Jorah's Mage Spells in the Blue Tower (shop 174).
- **Casting:** 8 mana, on yourself, 3 minutes (60 rounds of lasting spells).
- **Lines:** "You fade from view." when it starts. "You fade back into view." when it wears off.

### Mercy (mrcy): built

- **Learning it:** level 14, Priest class only (Priest school, magic level 3). The scroll is free at Jorah's Priest Spells in the Blue Tower (shop 173).
- **Casting:** 8 mana, on yourself, 3 minutes.
- **Lines:** "You are granted divine mercy." when it starts. "The divine mercy leaves you." when it wears off.

### Why the Blue Tower

The scrolls were first put at Silvermere's own spell shops, Aiken (9) and the Holy Spell Shop (32). A shop has 20 slots and the game's own stock fills both, and a shop with no slot for a definition's item stops the server's start, so the pack couldn't load at all. Jorah's shops sell to the same two classes and have slots free.

## What it does

How a monster picks its target: it goes through the players it can see, in a shuffled order, and attacks the first one it rolls under 50 for. That's under 50 less 5 for each monster already on that player. If no roll succeeds, it attacks the last player it saw. Party rank and armour play no part in the pick; they only change how hard you are to hit.

Under either spell, the monster's roll for the caster is halved: it needs under 25 instead of 50. This is the `draw` setting, 25 points off the roll. The pack does this through the `monster_choice` hook.

- **With one other player in the room,** the caster is picked about 3 times in 8 instead of 1 in 2.
- **Alone,** the caster is still attacked, because a monster with no successful roll falls back to the last player it saw. The spell doesn't make you safe, only less of a target than your friends.
- **Only the first pick.** A monster that has attacked a player usually follows them, and after that it attacks only that player with no roll at all. Hitting a monster, by blow or by spell, can make it follow you too. So the spell doesn't pull a monster off a caster it's already following. It only makes the caster less likely to be the one picked when a monster chooses a target. That was a deliberate choice.

## Settings

```toml
[settings]
draw = 25   # points off a monster's roll (out of 50) to pick a player under either spell, 0-1000
```
