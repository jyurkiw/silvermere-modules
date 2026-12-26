# The Bounty Hunter

Status: **first draft** (2026-12-25), with open [questions](#questions). Nothing is built. Numbers
marked *proposed* are starting points for the balance loops.

A stealthy fighter who is paid for the kill. It takes the Thief's place in the game, and in a party
it's the class you bring for gold.

## Summary

- **Stealth, backstab and tracking**, with a Warrior's fighting skill in light armour.
- **Signets**: monsters it kills sometimes leave a bounty signet, which the guild pays coins for.
- **Contracts**, from level 10: bought at the guild, each leads to one lair, where a wanted monster
  turns up. Its challenge coin and the contract together earn a large reward.
- **The Bounty Hunters' Guild** has houses in Silvermere and Rhudaur, and one in the royal capital.

## The class

| | Bounty Hunter | Thief | Ranger |
|---|---|---|---|
| Combat | **4** (6 in the class record, which counts 2 higher) | 2 | 4 |
| Weapons | one-handed sharp | one-handed sharp | any |
| Armour | leather | leather | leather |
| Stealth and backstab | yes | yes | yes |
| Tracking | yes | no | yes |
| Lockpicking, traps, thievery | no | yes | no |
| Hit points | [question 2](#questions) | base 4, +3 random a level | base 5, +4 random |
| Experience | from the loops | 80% | 250% |

Combat 4 is what Warriors, Paladins, Witchunters and Rangers have.

## Signets

- When the Bounty Hunter lands the killing blow, the monster sometimes leaves a **bounty signet**.
  Only they see it, and it goes straight into their collection: it's no item, weighs nothing and
  can't be stolen or traded.
- `COLLECTION` lists them: each kind of monster, how many signets, the experience the kills were
  worth, and the bounty.
- A guild house pays for the whole collection at once.
- **The bounty follows the monster's experience, not its coins.** Places whose monsters carry nothing
  become worth looping.
- *Proposed:* 1 killing blow in 5 leaves a signet, worth 10 gold for every 1,000 experience the kill
  gave. That averages 2 gold for every 1,000 experience.

## Contracts

- **From level 10** the guild sells contracts. A contract is an item in the pack, named for the area it's
  for: at level 10 that might be a "bandit keep contract", a "slums contract" or a "black house
  contract". Nobody can hold two for the same area.
- **Only a Bounty Hunter can use one**, and only so many at a time. *Proposed:* 1 at level 10, and
  another every 10 levels.
- **LOOK at it** names the monster and the reward.
- **`TRACK BOUNTY <contract>`** shows the way to take from this room, a step at a time.
- **It leads to one lair**, in an area for the hunter's level. The area comes from the level ranges the
  balance loops give each area; the monster is one a hunter of that level can take, and needn't be
  one the lair makes.
- **When the hunter walks in** and the lair fills, the wanted monster takes one place of the lair's.
  The others may fill as usual.
- **It drops a challenge coin**, which anyone can pick up. The coin and its contract, handed in at a
  guild house, pay the reward.
- *Proposed:* the reward is 3 times the price.

**The shelves set the limit.** Contracts are ordinary shop stock: each area's shelf holds a few, and
restocks by a timer and a chance. All the hunters of the realm share them, so the restocking decides how
much contract gold can come into the world in a day, however many hunters there are. A shelf's count
is kept over a restart.

A shop has 20 shelves, so there are several **vendors**, each with the contracts of one range of levels.
The houses can each sell their own part of the world.

## What it needs

| Part | How | Ready? |
|---|---|---|
| Stealth, backstab, tracking, combat, weapons, armour | class record | yes |
| Signets nobody else sees | kept with the character by the script | yes |
| `COLLECTION`, `TRACK BOUNTY` | script commands; any other TRACK stays the game's | yes |
| Vendors, restocking | shop shelves with `stock`, `restock` and `chance` | yes |
| Contracts | one item for each area; its monster, lair and price kept with the character | yes |
| The wanted monster | the script stops one of the lair's spawns and makes its own | yes |
| The way to a lair across the world | a new engine call, room to room: too long a search for a script | **no** |
| Areas by level | the level range table | partly: stock areas aren't all measured |
| Guild houses | new rooms, or rooms of the pack zones | yes |

Because a contract's details stay with the character, one that is dropped or given away has to be
void. The guild can cancel it, so that its owner isn't left a place short.

## Risks

- **New gold.** Signets and rewards make coins the world didn't have. The contracts' restocking caps the rewards.
  Nothing caps the signets but the hunter's own kills, so their rate has to be right.
- **A camped lair.** Another party may have just emptied it. The wanted monster should come when the
  hunter enters, whether or not the lair is ready to fill.
- **Unreachable lairs.** Behind a key, a quest or a boss: contracts need a list of lairs that are
  allowed, not every lair in an area.
- **Contracts can't be scripted easily**, as each leads somewhere new. Signets are the scripter's income
  and contracts the hand player's.

## Questions

1. **Does it replace the Thief's record, or stand beside it?** Replacing it keeps the training room, and
   every item made for Thieves. The Thief's lockpicking, traps and thievery would be gone from it.
2. **Hit points:** the Thief's, or the Ranger's as in the Thief tests?
3. **Is a wanted monster for the hunter alone, or for their party?**
4. **Must the hunter land the killing blow on it,** or is it enough that it dies?
5. **Do contracts run out?**
