# The girl in the corn (built, not played)

The ghost of Olgam's younger daughter stands where the farm's path comes to the corn maze (its southwest
corner, `olgam_cornfield_maze_0_0`). The goblins took her out of her bed and down the pit in the middle of the
corn. She wants to lie next to her family. Files: `farm/girl.lua` (the quest), `monsters/farm/ghostly_girl.json`,
`maze/corn.lua` (the rotten corn and the tracks), `maze/bull.lua` (the Bull on them).

GREET GIRL tells her story. ASK GIRL HELP takes the quest, and says the present step again at any time. TURN IN
BONES beside her (or ASK GIRL BONES) ends a step and begins the next. Nobody can attack her, and she comes back
by herself if she's ever missing.

| Step | Key | Where | What | Experience |
|---|---|---|---|---|
| 1 | `girlmama` | the two grown-ups' bedrooms | kill 10 of the zombies made there; the tenth has her mother's bones | 500 |
| 2 | `girltobi` | the hay loft, behind the beam | a zombie and a wight sit up when somebody on this step walks in; kill both | 750 |
| 3 | `girlpapa` | the pasture | a trampled corpse in one room, another at each start: GET CORPSE | 750 |
| 4 | `girlposy` | the pond | the giant poison toads of its four lairs, 8% each | 1,000 |
| 5 | `girlself` | the pit under the heart | GET BONES, once the war-shaman is dead, and 6 stalks of defiled corn | 5,000 |

- Once per character. The experience is a first guess, to be looked at with the rest of the balance pass.
- What counts for one counts for everybody of their party who's in the room and on that step.
- The corpse and the heap in the pit are seen only by those on the step, so nobody can take them from anybody.
- Lost bones can be had again: another zombie, another pair in the loft, and so on.
- Bones, corn and the rusty sickle cost 0, so the nightly cleanup takes any left on a floor.
- About 1 in 3 of the toads in the four lairs is a poison toad: 13 kills are needed on average.

## The corn

- 12 tall, rotten cornstalks stand in the maze at a time, in rooms picked at each start, never in the lane or the
  heart. Whoever walks in sees one. One that's cut grows again somewhere else.
- HARVEST CORN cuts it, on the quest or not. It takes a sickle in the pack, or one in the hand of somebody of the
  same party in the room. The stock sickle and golden sickle will do.
- A rusty sickle lies by the grindstone in the barn. It's put there at the start, and again when somebody takes
  step 5 or asks the girl about it, unless that was done in the last ten minutes and nothing has been picked up
  in the room since. (A script can't see what lies on a floor, so there may be two for a while.)

## The Bull

- Whoever carries defiled corn leaves tracks in the maze that last 10 minutes.
- When the Bull comes into a room with tracks, he follows them, a step every 3 seconds, and forgets where he was
  going. Whoever he's after reads: "Somewhere behind you in the corn, something stops, snuffles at the ground,
  and bellows."
- In a room with a carrier he leaves the goblins, goes for the carrier first and doesn't wander off by himself.
- The rest is as it was: he fights 5 to 9 rounds and staggers off to another section, hitting nobody on the way,
  and he never comes into the lane or the heart.
- Dropping the corn ends the tracks where it was dropped.

## Changed for it

- The giant poison toad was neutral, and a neutral monster never starts a fight. Now it does, by the Western
  Bridge too.
