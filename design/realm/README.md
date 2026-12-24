# The realm past Fourways (design)

**Status: all six zones are built. Each has its own design, with what was measured, in its `design/` folder. Nobody has played them yet.**

Six roads leave Fourways and stop. This is where they go: six zones, a pack each, that take a character from the end of the
[old trade road](../../zones/old_trade_road/design/old_trade_road.md), about level 10, to level 50.

| Page | Has |
|---|---|
| this one | the story that ties the zones together, the map, the bands, training |
| [style.md](style.md) | how a room, a person and a monster are written |
| [numbers.md](numbers.md) | what the engine measured of the stock game at each level, and the ranges that come of it |
| [building.md](building.md) | what every zone is held to, names and numbers handed out, limits of the server |

## The zones

| Road | Pack | Zone | Levels | In a line |
|---|---|---|---|---|
| southeast | `red_valley` | **The Red Valley** | 10-16 | orchards, clay pits and an empty manor behind a landslide somebody made |
| west | `west_wood` | **The Shut Wood** | 15-22 | a forest that closed on its own roads, and on the people using them |
| east | `sallow_mere` | **The Sallow Mere** | 20-28 | a ferry, a marsh, and a town that went under in one night |
| northeast | `royal_city` | **Highcrown** | 26-34 | the royal capital, which has locked itself in with its troubles |
| northwest | `high_fells` | **The High Fells** | 33-42 | giants, griffons, and a dwarves' hold with nobody answering |
| north | `winter_march` | **The Winter March** | 40-50 | the pass, the frozen field behind it, and who has been waiting there |

## What happened

Nobody in the zones knows all of this. Each knows a piece, and most of them have it slightly wrong.

**Twenty-two winters ago** something came down on the far side of the northern pass. The hillmen called it the **Hollow King:** a crown, a coat of frost
and nobody inside. The dead got up for it. King **Aldric** of Highcrown sent his marshal, **Corvane Ash,** north with four thousand of the royal army. The lion
was the king's own badge. The marshal rode under his, a **black horse,** rearing.

He held the pass one winter. His letters asked for bread, then for men, then for an answer. The king's council told the king that the marshal's dead were
getting up as well, and that whatever came back down that road wouldn't be the marshal. So Aldric gave the order that people who know of it call **the
Closing.** In one night the six roads out of Fourways were shut, each by somebody he trusted, and four thousand soldiers were on the wrong side.

| Road | Who shut it | How | What it cost |
|---|---|---|---|
| southeast | **Dame Hesper Vail,** with a hired wizard called Aldous Pell | brought down the hill | her own village was under it |
| west | **Mother Alder,** a druid | asked the forest to close | she's still asking, and it hasn't stopped |
| east | **Wat Sallow,** ferryman and mayor | sank the ferry, and opened the sluices | the town of Sallow |
| northeast | **the king** | had the handle taken off the gate | nobody has told him anything true since |
| northwest | **Brunna Deepdelve,** a dwarf engineer | dropped her own bridge | the hold on the far side was cut off with the giants |
| north | **Ysolde Merrin,** who taught Pell | snowed in the pass | she had to stay there to do it |

**The marshal** did not die, and did not turn. When the bread was gone he made terms with the Hollow King: his men would stand until they were relieved. They
have stood for twenty-two years. They aren't alive, and nobody has relieved them. The black horse has gone over the goat tracks since, on coins and rags and
promises, and the tribes round Silvermere and Fourways have taken it up. They think they serve a conqueror. He's looking for the road home. What he wants of
King Aldric is an answer to his last letter.

**What it's about:** doors shut on people, by somebody who had a good reason. Every zone has its own door, what it was for and what it did.

## How it's told

The player opens the realm again, from the near end to the far one. A zone's story can be played by itself, and it makes sense by itself. What it hands on is a
mark ([realm](../../systems/realm/README.md)): a word another zone can ask for. A mark of a zone that isn't installed never holds up a quest.

| Zone | Its story starts with | And ends at | Mark | What the others make of it |
|---|---|---|---|---|
| Red Valley | **Tam Corrie,** foreman of the diggers in the landslide | Dame Vail's barrow, and what she wrote there | `red_valley:vail` | Mother Alder's people know her seal. Pell stops pretending he was never there |
| Shut Wood | **Hob Tarrant,** charcoal burner | Mother Alder, in the tree she has become | `west_wood:alder` | the ferryman's wood was hers. The Fells' griffon keepers get a sprig from her |
| Sallow Mere | **Nan Ferrier,** who rings a bell for a ferry that's sunk | the sluice house, and Wat Sallow under it | `sallow_mere:sluice` | Sallow's drowned register names who was paid. Highcrown's council would rather it hadn't |
| Highcrown | **Porter Quill,** in the gatehouse that has had no post for 22 years | the council's cellar, and then the throne | `royal_city:writ` | the king's own writ, and his answer, to be carried north |
| High Fells | **Dagna Deepdelve,** granddaughter, on the near side with a winch | the hold's last gate, and the giants' king | `high_fells:bridge` | steel, and the dwarves' road into the Winter March |
| Winter March | **Sergeant Orla Finch,** who has come up alone to look for her father | the marshal's hall, and the Hollow King's | `winter_march:answer` | everywhere: people in all the zones have a line for whoever brought the answer |

**The king's quest.** Aldric, in his throne room, gives it once a character has shown him what his council is: carry his answer to Corvane Ash, in the
Winter March, and come back with the marshal's sword. What the answer says, the player reads for themselves. The marshal, answered, stands down. The Hollow King, who had
an army as long as nobody wrote, doesn't care for it. That's the last fight, for a party. The king pays when the sword is laid in front of him, and he pays more for each of
the four closings before the pass that the character has put right.

**The undelivered post.** A thread through all six. The letters rotting under a stone on the northeast road are twenty-two years of post that couldn't get in. Porter
Quill sorts them, and there's one for somebody in each zone. Each pays a little when it's handed over, and every one is worth reading.

**Aldous Pell** never says straight out what he did. He lost three stars off his dressing gown doing it.

## The level 11 training

A character trains to level 11 only at their own class's hall in stock. Pell will do it for any class, **in his own hall in the tower at Fourways,** once they've brought back the
three silver stars he lost in the Red Valley the night the hill came down. Asking him about TEACHING or his STARS is how it's found. `red_valley` puts the trainer in the
hall, and it refuses anybody he hasn't got his stars from. A scripted character of level 10 can do it in a few hours: the three stars are in the first half of the valley, and none needs a party.

## Training to 50

| Levels | Where | Fee added |
|---|---|---|
| 11 | Pell's hall, with the stars (`red_valley`) | 1,000% |
| 12-20 | the royal army's camp (there now) | 2,500% |
| 15-30 | the top of Pell's tower (there now) | 5,000% |
| 26-50 | the Royal Academy in Highcrown (`royal_city`) | 6,000% |
| 40-50 | the relief camp in the pass (`winter_march`) | 9,000% |

## The map

All six are on one grid, one step a room, with Fourways' crossroads at 0,0. A zone begins one step beyond its road's last room and has the wedge 22.5
degrees either side of the way the road goes, so no two can meet, however far out they go.

```
             \   Winter March  /
              \    (0,22)     /
   High Fells  \      N      /   Highcrown
     (-20,17)   \     |     /    (21,17)
   ____          \    |    /          ____
       ----____    NW N NE    ____----
                 W -Fourways- E        Sallow Mere (24,0)
   Shut Wood ____----  | SE   ----____
   (-24,1)             |    \
              the old       \   Red Valley
              trade road     \   (21,-16)
```

The southwest is the old trade road's own. A test walks every road and finds that no room of the old trade road is in any wedge, and no place is in two
([systems/realm/tests/realm.rs](../../systems/realm/tests/realm.rs)). The library refuses a room outside its zone's wedge as it loads.

## Sizes

The city of Silvermere is **541 rooms,** counted from the fountain through every way on its map, its slums, shops and mansion included, and its sewers, crypts, river and fields
left out. Highcrown is to be at least three times that inside its walls: **1,623.** The other zones were to be 450 to 1,000. The stock game's own maps are 1,500 to 3,500,
at five to twenty rooms a description. Ours are smaller, with more in them.

As built:

| Zone | Rooms |
|---|---|
| Red Valley | 592 |
| Shut Wood | 607 |
| Sallow Mere | 746 |
| Highcrown | 2,243, of which 1,874 are inside the walls |
| High Fells | 717 |
| Winter March | 1,037 |
