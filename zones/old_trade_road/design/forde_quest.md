# Old Forde's quest: word from the bridge (built)

Old Forde, at the hidden warmage camp, sends a player to see that the engineer on the Western
Bridge is all right. It runs on the quest tracker. Files: `forde_quest.lua` (the quest, the
emblem, the knighting), `bridge_fight.lua` (the fight), `knightly_cloak.lua` (the cloak).

## Steps

| Step | The player types | What happens |
|---|---|---|
| 0 | GREET FORDE, or ASK FORDE | "...Got an ERRAND for you, too, if you've a minute." |
| 1 | ASK FORDE ERRAND (or QUEST, BRIDGE) | "Battle mage corps got pushed back, and beaten pretty bad," says Forde. "There's an engineer working on the Western BRIDGE, right in the way of whatever did it. Get up there and ask him about DANGER. See they're all right." Quest started: Word from the bridge. |
| 2 | ASK ENGINEER DANGER, on the bridge | "All right? The mage corps came back over this bridge in pieces, and whatever did it..." He breaks off. "Oh, no." The orcs come. |
| | (the orcs are dead) | The engineer says, "That was close! This needs to be reported back to command!" Then: Word from the bridge: the orcs are seen off. Ask the engineer about COMMAND. |
| 3 | ASK ENGINEER COMMAND | "Take this to the commander in the royal army encampment," he says. He gives you a bloodied horse emblem. |
| 4 | SHOW EMBLEM, in the Command Pavilion | "On my bridge," she says. "You did well to bring this. Do you wish to be of SERVICE?" Quest complete. 1000 experience. She keeps the emblem. |
| 5 | ASK CAPTAIN SERVICE | "I want to make you an honorary knight of the realm," she says, "if you ACCEPT THE HONOR." |
| 6 | ACCEPT THE HONOR (or ACCEPT HONOR) | The commander draws her sword and touches it to each of your shoulders. "Rise, knight of the realm." She gives you a knightly cloak. |

"The commander" is the captain in the Command Pavilion (`camp_captain`). Once per character.

GREET ENGINEER, or ASK ENGINEER, says what to ask next: on step 2 he brings up the DANGER ("Do I
look all right? Help us!" during the fight), once the orcs are dead COMMAND, and with the emblem in
hand he says to SHOW it to the commander. Anyone else gets his usual line about the planks.

Other answers: ASK ENGINEER DANGER by someone not on the quest: "Danger? Rotten planks, mostly.
Mind your step." During the fight: "Do I look all right? Help us!" After it: "We're all right,
thanks to you. Ask me about COMMAND." The emblem can be had again if lost, one at a time, until
it's shown.

## The fight

- 2 to 4 stock orc rogues (monster 6) come from the north. Their experience and coins are stock.
- The engineer and two archers are made if the squad hasn't got them.
- The orcs share themselves among the engineer, the players and the archers. An orc that goes for
  the engineer gets an archer in front of him: "The ... royal army archer jumps in front of the
  engineer and takes on the ... orc rogue!"
- An archer killed is replaced 9 to 12 seconds later (checked each combat round and medium tick,
  so it can be a few seconds more).
- Nobody in the fight walks off the bridge.
- There's one fight. Everyone on this step who's on the bridge when it's won has done it.
- It's lost, and can be asked for again, if the engineer dies, if no living player is on the
  bridge for 30 seconds, or after 10 minutes. A restart clears away what was left.
- Afterwards the extra archers head back, so the squad is what the camp's supplies give.
- Only the attackers' own ids count. Orc rogues that wander up from the orc hole don't.

### How hard it is

Rough numbers only (the hit formula of `farm/fight.py`, guessed characters, the orc rogue's
numbers as the engineer copies them, 20,000 fights each). With the squad, a Warrior or a Mage
of 4 or 6 wins nearly always: the worst is a Mage of 4 against 4 orcs, 94%. Alone, a Mage of 4
wins 83% against 2 orcs, 28% against 3 and 2% against 4. It's easier than a level 4 to 6 fight
was meant to be, since the orcs are stock rogues. Not yet played.

## The knightly cloak

A greatcloak (stock 56) in every number, cost 0: "A heavy greatcloak of good wool, dyed a deep
red from hood to hem. The king's emblem is sealed on the collar, for a knight of the realm."

It's a joke reward. Nothing a player reads beforehand says why.

- With a wearer in his room, either bull drops the goblins, goes for a wearer and leaves the
  others alone. The maze's Bull still attacks nobody while he staggers.
- A blow by or at a bull with it on: "Quest started: Ask Old Forde." Once per character.
- On that quest, GREET FORDE and ASK FORDE end with: "So you saw the bull? Why the hell would
  you wear THAT?"
- ASK FORDE THAT: "The cape, stupid. It's a bull. Are you trying to get yourself killed? HAND it
  over..."
- HAND FORDE CAPE (or CLOAK, or KNIGHTLY CLOAK), carried or worn: he takes it, gives a plain
  greatcloak and 1000 experience. "There. Brown. Nothing ever charged at brown."
- A knight without a cloak, worn or carried, gets another with ASK CAPTAIN SERVICE, as often as it's lost.
- It's worth nothing, so the game's nightly cleanup deletes one left on the ground. The emblem is the same.
- Without it: "What cape? Go and find it, then HAND it over."
- A second cloak afterwards still draws the bulls and starts nothing.

The greeting line: a script can't add to the game's own answer, so for those on the quest a
GREET and ASK command says the greeting again (a copy of the one in `old_forde.json`) with the question after it.
