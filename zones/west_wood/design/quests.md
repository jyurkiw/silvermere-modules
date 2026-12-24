# The Shut Wood: its quests

Eighteen, and a letter. Eleven people have something to say, and an ASK word in capitals always leads to the next. What each pays is once only, except Mother Pym's ears.

**The main story**

| | Quest | Level | From, and to | Asked | Pays |
|---|---|---|---|---|---|
| 1 | The Cold Hearth | 15 | Hob Tarrant | see two dead hearths, 12 thornlings | 20,000, 60 gold |
| 2 | Three Who Went for Wood | 15 | Hob | Amos's hatchet (TAKE HATCHET at the Gallows Oak), and find Dickon behind the Blind Ride | 30,000, 80 gold |
| 3 | The Toll | 16 | Hob, and Maud Verrill pays | kill Gib Rooker, and take the verderer's map to her | 45,000, 100 gold |
| 4 | The Grey Dam | 17 | Maud | kill her, and bring what she wears | 55,000, 120 gold |
| 5 | What the Thread Is For | 18 | Tib Reel | 10 spinners, 3 hanks of thread, see the Larder | 65,000, 120 gold |
| 6 | Nobody at Home | 18 | Jennet Pask | 5 door keys, the church, the boy on the green | 75,000, 140 gold, `west_wood:hollinby` |
| 7 | The Reeve's Count | 19 | Jennet | kill the Reeve, bring his book | 80,000, 150 gold |
| 8 | Under the Floor | 19 | Sexton Orme | kill the Bootlace King, bring heartrot | 100,000, 170 gold |
| 9 | Those Who Ask | 20 | Sister Elder | kill Father Yew and 8 askers, bring the cup | 120,000, 200 gold |
| 10 | What Word | 21 | Sister Elder, and it ends in the tree | fight Mother Alder, and then answer her | 280,000, 400 gold, one of three things, the sprig, `west_wood:alder` |

**The others**

| Quest | Level | From | Asked | Pays |
|---|---|---|---|---|
| Something to Listen With | 15 | Mother Pym | 4 lady's ears off elder stumps in the rides (TAKE EARS) | 15,000, 40 gold; again, 400 and 4 gold |
| Bacon | 16 | Big Nell | the Old Sow's tusk | 20,000, 70 gold, a tusk charm |
| The Deer Pale | 17 | Maud | MEND PALE at three breaks, with nothing there to stop them | 25,000, 60 gold, verderer's boots |
| The Other Weaver | 18 | Tib | kill the Thrum, bring her shuttle | 45,000, 120 gold, Tib's shawl |
| Telling the Bees | 18 | Jennet | TELL THE BEES at the eldest hive. Three hounds don't like the quiet | 30,000, 200 gold |
| Who Went Down | 19 | Maud | 6 soldiers' tokens, and the courier's bag, which a drowned drover in the sump has | 40,000, 150 gold |
| Nobody Thanked the Trees | 20 | Sister Elder | THANK four old trees, all over the wood. No fighting | 45,000, 100 gold, a listener's ring |
| (the letter to Jennet) | | Highcrown's porter | hand it over | 15,000, a tin wedding ring |

In all: **1,105,000 experience** and about 2,280 gold.

## Notes

- A quest's giver says what they want and where. The numbers are in QUESTS.
- Kills count for everybody of the party in the room. A boss drops one of what's wanted, and everybody else of the party who is there and has the quest finds theirs on it as well (`bosses/share.lua`), so nobody
  waits an hour for the next. Things that commoner monsters carry (keys, thread, tokens) are each character's own to find.
- A character who must train first is told so, keeps everything, and can come back. In the tree, their answer is remembered, and Sister Elder pays.
