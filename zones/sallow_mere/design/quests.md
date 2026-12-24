# The Sallow Mere: its quests

Twenty-one, and a letter. Fourteen people give them, and an ASK word in capitals always leads to the next. What each pays is once only, except where it says "again".

**The main story**

| | Quest | Level | From, and to | Asked | Pays |
|---|---|---|---|---|---|
| 1 | Somebody Rang | 20 | Nan Ferrier | 8 mudlarks, 8 bog bullocks, see the Middle Hatch, READ the POST | 60,000, 90 gold |
| 2 | White Stones | 20 | Nan, and Jory Sedge pays | 10 lantern-men, and find Jory's hide | 75,000, 100 gold |
| 3 | The Lamplighter | 21 | Jory, and Gammer Hasp pays | kill him, and bring his wick | 90,000, 120 gold |
| 4 | What They Don't Wake | 22 | Gammer Hasp | kill the Dowager, bring the bridle | 95,000, 140 gold |
| 5 | What the Bell Wants | 23 | Gammer, and Pip Highwater pays | kill Moll Dravitt, bring the clapper | 120,000, 200 gold |
| 6 | All's Well | 24 | Pip | 8 drowned watchmen, the Bellman, his key | 150,000, 220 gold |
| 7 | The Register | 25 | Pip, and Brother Oswin pays | the book, out of the strongroom | 160,000, 220 gold |
| 8 | Only the Sixty | 26 | Oswin | kill Abbot Sewell, and get the sluice key | 185,000, 280 gold |
| 9 | Like Silk | 27 | Oswin, and Adam Cogg pays | kill the Undershot, and WIND three CRANKs | 210,000, 320 gold |
| 10 | Read Me the Names | 27 | Adam, and Nan pays | Wat made to let go of the wheel, and READ REGISTER to him | 700,000, 500 gold, one of three things, `sallow_mere:sluice` |

**The others**

| Quest | Level | From | Asked | Pays |
|---|---|---|---|---|
| Volunteers | 20 | Hester Rudd | 4 leeches: WADE in, and wait | 40,000, 60 gold, a ring; again, 1,200 and 6 gold |
| Quits | 20 | Barnaby Tench | the cash box: DIVE at the ferry, at low water | 45,000, 80 gold, a ferry token |
| Five Red Rags | 21 | Perrin Withy | LIFT five eel TRAPs. The fourth has something else on it | 60,000, 100 gold, a hat |
| Who Lives Where You Are | 21 | Minnow | 3 paper boats, from wherever they got to | 50,000, 60 gold |
| Six, and Six, and Six | 22 | Old Six-Spot, an eft | 3 jars of eggs, off the Holms | 80,000, 60 gold, a bangle |
| Eleven Thousand Arrows | 23 | Ensign Hallow, in Moll's cellar | 12 wet traders, the boatswain's tally | 90,000, 200 gold, a gorget |
| One Good Light | 24 | Agnes, on her rock | DOUSE three false LIGHTs on the Holms | 85,000, 80 gold, a lamp |
| The Blue Door | 25 | Pip, once he knows you | what was tied on a cradle | 90,000, 60 gold, a boathook |
| Eighteen Small Coats | 25 | Mistress Crane | 5 slates, and CALL the ROLL | 125,000, 80 gold, a slate; again, 6,000 and 40 gold |
| Whoever Knocks | 26 | Oswin | UNBAR the abbey's DOOR, and LIGHT its LAMP | 120,000, 100 gold, a cloak |
| Three Holes in a Beam | 27 | Adam Cogg | 2 gate pins | 145,000, 160 gold, a belt; again, 5,000 and 40 gold |
| (the letter to Nan) | | Highcrown's porter | ASK NAN LETTER, with it on you | 40,000, 60 gold, `sallow_mere:post` |

In all: 1,845,000 for the main story and 930,000 for the others, **2,775,000 experience**, and about 3,200 gold.

## Notes

- A quest's giver says what they want and where. The numbers are in QUESTS.
- Kills count for everybody of the party in the room. A boss drops one of what's wanted, and everybody else of the party who's there and has the quest finds theirs on it as well (`bosses/share.lua`).
- Quest 1 can be done by anybody who has got over the river. Everything on this side of it is Nan's to say yes to, and the streets, the abbey and the works can be walked into without any quest. The register, the
  names and the three things at the end can't be had without them.
- **Read Me the Names.** Wat has to be beaten first. He sits down on the edge of the pit for ten minutes after that, and can be asked things, and read to. Whoever hasn't read by then fights him again.
- **The three things:** ASK NAN about the POLE, the COAT or the LAMP. One to a character, ever. The mark `sallow_mere:chosen` is ours, and nobody else's business.
- When it's over there's a raft on the rope, for that character. Nobody needs to ring.
