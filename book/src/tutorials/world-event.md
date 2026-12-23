# A world event: the raid on Silvermere

War-horns sound in the north. Orcs and goblins come down an old goatpath, over the Western Bridge and into the
city, six at a time, to kill the sheriff and the mayor in the bank. A runner sets off for the army with a letter.
If nobody does anything, the city usually falls, and an hour later the army comes to take it back.

It all happens whether or not a player is watching. That's what makes it a **world event**, and this chapter
shows how to build one:

- an event with **stages**, that starts, moves on and always ends
- **bands** of monsters that walk across the world together
- **sides** that fight each other, seen or unseen
- changing the stock game for a while, and **putting it back** exactly as it was
- **rewards** for those who did something
- surviving a **restart** in the middle
- **testing** something that takes two hours

It's in two parts. Part one is a small event of your own, wolves at a sheepfold. All its code is on this page, and
it runs. Part two takes the raid apart, piece by piece. The code there is cut down to what each section is about, and
the files have the rest.

Read [Monsters from scratch](monsters.md) and [New rooms and a new map](old-trade-road.md) first.

## 1. What the library does for you

The `events` pack is a library: other packs build on it. Without it you'd write all of this for each event:

| It does | So you don't have to |
|---|---|
| runs the event on the **long tick,** every 30 seconds | count time |
| keeps it in one **stage** at a time, and ends it at its limit | wonder what state it's in, or why it never stopped |
| **saves** it after every tick, and carries on after a restart | write anything to the database |
| walks **bands** along a route, over doors and from map to map | find the way |
| makes the **sides** fight wherever they meet | choose targets |
| gives the sysop commands to start, move and stop it | wait two hours to see if it works |

<details><summary>Why every 30 seconds, and not each combat round?</summary>

An event does heavy work: it counts monsters in dozens of rooms and works out routes. The long tick gives a script ten
times the instructions it gets on the 3-second tick, because it comes round so seldom. Nobody notices if a new band
sets out 20 seconds late.

The quick things, walking and fighting, still happen on the quick ticks. The library does those.

</details>

# Part one: wolves at the fold

A shepherd keeps his sheep on a hill by the west wall. Now and then four wolves come down from the rocks. If the
shepherd or his dog is still standing when they're dead, whoever helped is paid.

```text
scripts/packs/fold/
├── pack.toml
├── hill.lua      # the rooms, and who is on the hill
└── wolves.lua    # the event
```

Put the blocks below in the files they name, one after another.

## 2. The hill

`pack.toml`:

```toml
name = "fold"
version = "0.1.0"
description = "Wolves come down on a sheepfold"
requires = ">=1"
depends = [
  { name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" },
  { name = "events", source = "jyurkiw/silvermere-modules:systems/events" },
]
```

- **`depends`** names `commons`, whose monster builder makes the wolves, and `events`, which runs the event.

The rooms first. Five of them, in a line going north:

```lua
-- hill.lua
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}
M.MAP = sm.id.map('fold')
local OUTSIDE = { map = 1, room = 47 }   -- a stock room, by the west wall

local ROOMS = {
  { 'sheepfold', 'The Sheepfold', 'Hurdles of woven hazel, a great many sheep, and a hut on wheels.' },
  { 'hill_1', 'A Green Hill', 'The grass here is cropped as short as a carpet.' },
  { 'hill_2', 'A Green Hill', 'The hill gets steeper, and there are tufts of wool on the thorns.' },
  { 'hill_3', 'A Stony Hill', 'More stones than grass. Something has been digging under one of them.' },
  { 'wolf_rocks', 'The Wolf Rocks', 'Tall grey rocks lean together. It smells of wet dog, and of mutton.' },
}

for i, r in ipairs(ROOMS) do
  local exits = {}
  if i == 1 then exits.down = OUTSIDE else exits.south = ROOMS[i - 1][1] end
  if ROOMS[i + 1] then exits.north = ROOMS[i + 1][1] end
  sm.define.room{ id = r[1], map = M.MAP, name = r[2], desc = r[3], exits = exits,
    minlevel = 0, maxlevel = 0, maxmonsters = 15 }
end
sm.define.room{ change = OUTSIDE, exits = { up = 'sheepfold' } }

-- a room of the hill, as the events library wants it
function M.at(name) return { map = M.MAP, room = sm.id.room(name, M.MAP) } end
```

- **`r[1]`, `r[2]`, `r[3]`** are a row's id, name and description.
- **`ROOMS[i - 1][1]`** is the id of the room before, so each room leads south to it, and north to the one after.
- **`minlevel = 0, maxlevel = 0`**: the game puts no monsters of its own here.
- **`maxmonsters = 15`** is the most a room can hold. Leave it out and there may be no space for your bands.
- **`change = OUTSIDE`** adds a way up to a stock room and leaves the rest of it alone.
- **`M.at(name)`** turns a name into `{ map = n, room = n }`. The library takes rooms in that form everywhere.

Then the monsters:

```lua
-- hill.lua
local function build(t)
  t.pack, t.level, t.energy = 'fold', 3, 1000
  t.montype, t.genindex, t.followpct = 'Lair', 0, 0
  return monsters.build_monster(t)
end

M.WOLF = build{
  id = 'hill_wolf', name = 'hill wolf', desc = 'Lean, grey, and looking past you at the sheep.',
  gender = 'it', alignment = 'evil', exp = 30, maxhp = 40, hpregen = 0, ac = 10, dr = 0,
  attacks = { { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
    pct = 100, accuracy = 40, min = 2, max = 8, energy = 500 } },
  arrive = '%s lopes in from %s.', death = 'The wolf stretches out in the grass.',
  names = { before = { 'lean', 'grey', 'scarred' }, keep = true },
}

M.SHEPHERD = build{
  id = 'hill_shepherd', name = 'old shepherd', desc = 'He has a crook in his hand and a dog at his heel.',
  gender = 'he', alignment = 'good', exp = 30, maxhp = 90, hpregen = 0, ac = 15, dr = 1,
  friendly_spells = true,
  attacks = { { name = 'crook', verb = 'clouts', miss_verb = 'swings a crook at',
    pct = 100, accuracy = 55, min = 3, max = 12, energy = 500 } },
  arrive = 'From %s, %s walks in.', death = 'The shepherd falls across the gate of the fold.',
}

M.DOG = build{
  id = 'hill_dog', name = 'sheepdog', desc = 'Black and white, and it has never been afraid of anything.',
  gender = 'it', alignment = 'good', exp = 20, maxhp = 50, hpregen = 0, ac = 12, dr = 0,
  friendly_spells = true,
  attacks = { { name = 'bite', verb = 'bites', miss_verb = 'snaps at',
    pct = 100, accuracy = 50, min = 2, max = 8, energy = 500 } },
  arrive = 'From %s, %s runs in.', death = 'The sheepdog lies down, and doesn\'t get up.',
}

return M
```

[Monsters from scratch](monsters.md) explains the fields. These matter for an event:

- **`montype = 'Lair'`**: the game never moves such a monster by itself. Only the event walks it. With `'Wanderer'` your
  band would drift apart.
- **`genindex = 0`**: the game never makes one anywhere. Only the event does.
- **`followpct = 0`**: it doesn't run after a player who leaves. The band stays together.
- **`hpregen = 0`**: nobody heals by himself. A long fight wears both sides down, so it can be won.
- **`friendly_spells = true`** lets players cast healing and strengthening spells on it. Without it only pets can be
  healed, and a priest has nothing to do in your event.

## 3. The event

An event is one call to `events.define`:

```lua
-- wolves.lua
local events = sm.require('packs.events.events')
local hill = sm.require('packs.fold.hill')

local HOWL = 'Up among the rocks a wolf howls. Three others answer it.'

local function howl(ev)
  ev:say({ map = hill.MAP }, HOWL, 'yellow')
  ev:say({ map = 1, room = 47 }, HOWL, 'yellow')
  ev:band('fold', { hill.SHEPHERD, hill.DOG }, nil, hill.at('sheepfold'))
end

local function hunt(ev)
  ev:band('wolves', { hill.WOLF, hill.WOLF, hill.WOLF, hill.WOLF })
end
```

- **`ev`** is the running event. Every function of yours gets it first.
- **`ev:say(where, text, colour)`** tells everyone on a map, or in one room when you give `room` as well. The colour can
  be left out.
- **`ev:band(type, kinds, data, at)`** makes a band and sends it on its way. `kinds` is a list with one monster for each
  member, so four wolves are four entries.
- **`nil, hill.at('sheepfold')`**: the third argument is for values of your own that go with the band, and this one has
  none. The fourth is a room to start in. A band that's given one stays there. The wolves aren't given one, so they start
  where their route does.

> **It says what's heard, not what to do.** "Wolves are attacking the sheepfold! Go north!" would tell players everything.
> A howl tells them something is up, and after the second time they know what.

Now the event itself:

```lua
-- wolves.lua
local function finish(ev, how)
  if how == 'won' then
    ev:say(hill.at('sheepfold'), 'The shepherd counts his sheep, twice, and then counts you.')
    for _, r in ipairs(ev:ranks()) do
      if r.player then
        r.player:tell('The shepherd presses some silver into your hand.')
        r.player:give{ silver = 5 * r.points }
        r.player:add_exp(50 * r.points)
      end
    end
  elseif how == 'lost' then
    ev:say({ map = hill.MAP }, 'There\'s a great noise of sheep, and then there isn\'t.')
    for _, band in ipairs(ev:bands('wolves')) do band:release() end
  end
end

events.define{
  id = 'wolves', name = 'Wolves at the fold',
  when = { every = { 60, 120 }, players = 1 },
  limit = 40,
  first = 'howl',
  stages = {
    howl = { enter = howl, ticks = 2, next = 'hunt' },
    hunt = { enter = hunt },
  },
  sides = {
    wolves = { kinds = { hill.WOLF }, players = true },
    fold = { kinds = { hill.SHEPHERD, hill.DOG } },
  },
  bands = {
    wolves = {
      route = { hill.at('wolf_rocks'), hill.at('sheepfold') },
      pace = 15,
      arrive = 'Wolves come loping in from %s!', leave = 'The wolves go off to %s.',
      gone = function(ev) ev:finish('won') end,
    },
    fold = { pace = 15, gone = function(ev) ev:finish('lost') end },
  },
  finish = finish,
}
```

Go through `define` from the top:

- **`id`** is its name for commands and other scripts. Never change it: the saved event is kept under it.
- **`when = { every = { 60, 120 }, players = 1 }`**: 60 to 120 minutes after the last one ended, drawn anew each time, and
  only with at least one player in the game. Leave `when` out and it only starts when somebody asks for it.
- **`limit = 40`** is the most long ticks it lasts. 40 half minutes are 20 minutes. Then it ends by itself, with
  `how = 'time'`. Every event must have one, so none can hang for ever.
- **`first`** is the stage it begins in.

**The stages.** An event is always in exactly one:

- **`enter`** runs once as the stage begins. A stage may also have `tick`, run every long tick, and `leave`, run once at
  its end.
- **`ticks = 2, next = 'hunt'`** moves on by itself after 2 long ticks. So there's a minute between the howl and the
  wolves, and somebody at the gate can get up the hill.

**The sides** are who fights whom. Any two sides are enemies:

- **`kinds`** lists every kind of monster on that side. When two sides are in one room, they fight.
- **`players = true`**: this side goes for players too. Leave it out for the side that players help.

**The bands** say how each type behaves:

- **`route`** is the rooms it passes through. Give the first, the last, and any between that it must go by. The library works
  out the way itself, when the first band sets out.
- **`pace = 15`** is the seconds it takes a room. The step is taken on the 3-second tick, so use a multiple of 3.
- **`arrive`** and **`leave`** are one line for the whole band. `%s` becomes *the north*, and so on. Without them the band
  would come and go without a word.
- **`gone`** runs once when the last of the band is dead.

**`finish`** runs once at the end, whatever the end is: `'won'` and `'lost'` are for you to say with `ev:finish(how)`.
`'time'` is the limit, and `'stopped'` a sysop.

- **`band:release()`** lets the wolves go: they stay where they are as ordinary monsters. **Any band you don't release is
  taken away** when the event ends. That's why the shepherd and his dog don't stand about afterwards.

<details><summary>What keeps a band from walking past its enemies?</summary>

A band only takes a step when there's nobody from another side in the room, and no blow has been struck by it or at it
since the last one. So a fight always holds it. Three wolves can't slip by while the shepherd has his hands full with the
fourth.

</details>

<details><summary>They really fight with nobody there?</summary>

Yes. The game lets monsters act only near players, to save work. A band's monsters are **pinned**: they always act,
wherever they are. When you walk in halfway through, you see the fight as it stands, with the wounds it has given.

Pinned monsters take places in a list of a fixed size, 300 by default. An event must let go of what it doesn't need any
more. The library does that with every band that's released or taken away.

</details>

## 4. Who helped?

`finish` pays by `ev:ranks()`. Points come from here:

```lua
-- wolves.lua
sm.on('monster_loot', function(m, killer)
  local ev = events.running('wolves')
  if not ev or m.number ~= hill.WOLF or not killer or killer.class == nil then return end
  for _, p in ipairs(killer:group()) do
    if p.map == m.map and p.room == m.room then ev:credit(p, 1) end
  end
end)
```

- **`monster_loot`** runs for every monster that dies, anywhere, so the first lines get out quickly.
- **`events.running('wolves')`** is the running event's `ev`, or `nil`. This is how a hook of your own reaches the event.
- **`killer.class == nil`** means that the killer is a monster. The dog doesn't want silver.
- **`killer:group()`** is the killer and everyone in their group. The test on the next line leaves out those who are
  somewhere else.
- **`ev:credit(p, 1)`** gives a point. `ev:ranks()` lists everyone who has any, the most first, each as
  `{ name, points, player }`.
- **`r.player`** is `nil` for somebody who has logged off. The points are kept by name, so they're still there if that
  player is back before the end.

> **Pay for what somebody did, not for being there.** If everyone in the room is paid, the best way to play your event is to
> sit in it.

## 5. Try it

As a sysop:

```text
#debug spawn event wolves
#debug spawn event wolves hunt
#debug event schedule
#debug event due wolves 1
#debug on events.wolves
#debug end event wolves
```

The first begins it from the start. The second skips to the stage `hunt`: the wolves are off, but the shepherd was put
there by `howl`, so there's nobody at the fold.

`#debug event schedule` lists every event with the hours and minutes until it next starts, and `#debug event due wolves 1`
has this one start by itself in a minute.

**Each stage should work when it's begun in,** if you want to test that way. The raid does it, and section 10 shows how.

`#debug on events.wolves` shows you every band sent out, arrived and killed, as it happens.

**What to change first:** walk up the hill with nobody helping and see who wins. Then change the wolves' `maxhp` until it
goes the way you want about half the time. Section 16 is about doing that properly.

# Part two: the raid

The same library, with much more on top:

```text
           both chiefs dead                 the bank and Bridge Street are clear
  march ----------------------> taken ------------------------------------+
    |                             |                                       |
    | the warchief dies,          | the warchief dies                     |
    | or 2 hours are up           |                                       v
    +-----------------------------+----------------------------------->  hunt  ----> the end
```

| Stage | What's going on |
|---|---|
| `march` | the city stands. A band of raiders sets out every 2 minutes |
| `taken` | the sheriff and the mayor are dead, and raiders hold the streets |
| `hunt` | it's broken. The real guards are back, and clear up what's left |

It has a folder of its own, `zones/old_trade_road/raid/`:

| File | What's in it |
|---|---|
| `raid.lua` | the event: stages, sides, the raiders |
| `boss.lua`, `boss_monsters.lua` | the warchief |
| `garrison.lua` | the way to him |
| `city.lua`, `city_monsters.lua` | who holds the city, and how it falls and is freed |
| `message.lua` | the runner and his letter |
| `soldiers.lua`, `counter_attack.lua` | what the army sends |
| `spoils.lua` | the war chest |
| `clues.lua` | everything that's heard from far away |

**`raid.lua` is the only one with stages in it.** The others give it functions, `city.begin(ev)` or `soldiers.tick(ev)`,
and a table for each band. So each file can be read by itself, and you can see the whole raid in one place:

```lua
-- raid/raid.lua
local function begin(ev)
    -- ...
    garrison.begin(ev)
    clues.horns(ev)
    ev:band('boss', { boss.WARCHIEF }, nil, BANNER)
    city.begin(ev)
    message.begin(ev)
    send_group(ev)
end
```

The plan it was built from, with the reasons, is
[`design/raid.md`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/design/raid.md).

## 6. When it comes, and with how many

A raid has to be rare, and nobody should be able to set a clock by it:

```lua
-- raid/raid.lua
M.FIRST = { 3 * 60, 12 * 60 }    -- minutes from the server's start to the first raid
M.EVERY = { 7 * 60, 21 * 60 }    -- and from one raid's beginning to the next
M.SHAMAN = 60           -- minutes sooner for each war-shaman killed
-- ...
    when = { first = M.FIRST, every = M.EVERY, from = 'start' },
```

- **`first`** is the wait after the server starts, 3 to 12 hours. It's drawn anew at every start, whatever was due before,
  so a restart never brings a raid with it. Without `first` an event keeps the time it had.
- **`every`** is the wait for the next one, 7 to 21 hours.
- **`from = 'start'`**: that wait runs from the moment a raid **begins**. Leave it out and it runs from the end.

And players can hurry it along, if they work out how:

```lua
-- raid/raid.lua
sm.on('monster_loot', function(m, killer)
    if m.number == WAR_SHAMAN and killer and killer.class ~= nil then events.hasten('raid', M.SHAMAN) end
end)
```

- **`events.hasten(id, minutes)`** has an event come sooner by that much, but no sooner than now. `events.put_off(id, minutes)`
  is the other way.
- **Nothing tells them.** The horns come sooner in a week when many went down the pit. Somebody will notice.

<details><summary>What if it's due and it can't start?</summary>

Then it waits. It starts as soon as enough players are on, no event of its `not_with` list is going, and the last one of its own
is over.

</details>

### Raiders, six at a time

```lua
-- raid/raid.lua
M.HOURS_2 = 240         -- long ticks the warchief stays
-- ...
M.GROUP = 6             -- raiders in a band
M.GROUP_EVERY = 4       -- long ticks: 2 minutes
M.MOST = 48             -- raiders alive at once, the chasing bands' too
```

**Put your numbers at the top, in `M`.** You'll change them often, and a test can change them too: `raid.MOST = 0` gives a
raid with no raiders, which is just what you want for testing the message.

Which monsters are in a band is drawn by weight:

```lua
-- raid/raid.lua
local RAIDERS = {
    { fighters.GOBLIN_WARRIOR, weight = 5 }, { MERCENARY, weight = 4 }, { fighters.ORC_WARRIOR, weight = 3 },
    fighters.ORC_BERSERKER, casters.GOBLIN_SHAMAN, casters.ORC_MAGE, casters.ORC_PRIEST,
}

local function draw(n)
    local out = {}
    for i = 1, n do out[i] = spawns.pick(RAIDERS) end
    return out
end
```

- **`spawns.pick(list)`** is from `commons`. It gives one monster number. An entry with no weight has weight 1.
- The weights add up to 16, so 5 of 16 are goblin warriors, and 1 of 16 is a priest.

Before a band sets out there has to be room for it:

```lua
-- raid/raid.lua
local function room_for(ev, n)
    for _, type_name in ipairs{ 'raiders', 'chasers' } do
        for _, band in ipairs(ev:bands(type_name)) do n = n + #band:monsters() end
    end
    return n <= M.MOST
end
```

- **`ev:bands(type)`** is every band of that type that still has somebody alive.
- **`band:monsters()`** is those members. `#` counts them.

If players hide and leave the raiders alone, the bands pile up. **Every "one more each 2 minutes" needs a most.**

### The route goes over two maps

```lua
-- raid/city.lua
M.ROUTE = { city(GATE), city(184), city(103), city(225), city(BANK) }
```

- **`city(room)`** is `{ map = 1, room = room }`. The raiders' whole route is their camp, the crossing, the goatpath and the
  bridge on the road's map, with these five after it.
- **Why name rooms in between?** The library takes the shortest way. In a city that's often an alley. Each room you name
  is one it must pass, so these five keep the raiders on Crown Street, where the players are.
- **The way between the two maps** is an ordinary exit. The library walks its bands through it. The game's own monsters
  never leave their map.

A monster can't go through a hidden exit. The goatpath's end is hidden from the bridge, but only on that side: coming out
of the reeds, it's an ordinary way east. If there's no way at all, the event stops with an error in the server's log that
names the two rooms.

## 7. What people hear

Nothing in the game says "a raid has begun". This is all there is:

| When | Who hears it | What |
|---|---|---|
| it begins | the road and the city | *Far to the north, a war-horn sounds. Another answers it, and another.* |
| the first 3 minutes | the road by the orc hole | *Drums are beating, somewhere behind the orc hole.* |
| a band is 3 rooms away | those rooms | *Loose stones clatter down the rocks.* |
| one is near the river | the bridge | *The birds go up out of the reeds, all at once.* |
| one is through the gate | the city | *Bells begin to ring along the west wall.* |
| the city falls | the road and the city | *The bells stop.* |

The third one uses `band:ahead(n)`, the next `n` rooms on a band's way:

```lua
-- raid/clues.lua
function M.ahead(ev, band, all)
    local rooms = band:ahead(3)
    for i, r in ipairs(rooms) do
        if (all or i == 3) and r.map == MAP and quarry[r.room] then
            ev:say(r, 'Loose stones clatter down the rocks.')
        end
    end
    -- ...
end
```

- **`step`** in the band's table calls this each time the band has walked a room.
- **`i == 3`**: only the third room ahead. The nearer two heard it one and two steps ago.
- **`all`** is `true` for a band that has just set out, when nobody has heard anything yet.
- **`quarry`** is the set of rooms on the goatpath. There are no loose stones on Crown Street.

Somebody who asks Captain Janus about HORNS learns what they mean. So does somebody who stays on the bridge.

## 8. The way to the warchief

Killing him ends the raid at once. So getting to him has to be the hard part, and there are two pieces to it.

**Three rooms with eight in each.** They aren't there until a player walks in:

```lua
-- raid/garrison.lua
local function turn_out(name)
    local ev = events.running('raid')
    if not ev or ev.data.garrison[name] then return end
    ev.data.garrison[name] = 'out'
    alive[name] = {}
    for _, kind in ipairs(M.draw(M.EACH)) do
        local m = sm.room.spawn(MAP, room(name), { monster = kind, no_delay = true, crowd = true })
        if m then alive[name][m.id] = kind end
    end
end
```

- **`ev.data`** is a table of your own that the library saves with the event. Here it remembers each room: nothing at
  first, then `'out'`, and `'clear'` once they're all dead. So a room that has been cleared stays clear.
- **`no_delay = true`** makes the monster now, even if the room's own waiting time isn't up.
- **`crowd = true`** goes past the room's own number of monsters. It never goes past the game's 15.
- **`alive`** is a plain local table, and isn't saved. After a restart those monsters are gone anyway.
- **Why not a band?** Twenty-four monsters nobody is near would take 24 places among those that act, for two hours. Made
  when they're needed, they take none.

**And nobody walks past them.** Without this a party could run through all three rooms and fight only the warchief. Each way
on has a `before_pass` hook, which is asked before anyone goes through:

```lua
-- raid/garrison.lua
sm.exit.on('before_pass', { map = MAP, room = room(name), dir = dir }, function(_, who) return hold(name, who) end)
```

- **`{ map, room, dir }`** is one way out of one room. The way back south has no hook, so running away always works.
- **`hold(name, who)`** answers with a line of text while any of the room's eight are alive. Text means *no*, and the player sees it.
  It answers `nil`, the usual rules, once they're dead.
- **`who.class == nil`** is a monster, and `hold` lets it through. The raiders have to get out.

<details>
<summary>What if one of the eight isn't there to be killed?</summary>

A lock that waits for a death can wait for ever, so `hold` looks before it says no:

- **It ran after somebody,** and stayed where they lost it. `call_back` puts another of its kind in the room and takes the stray away,
  unless a player is with it.
- **It's gone without dying,** by a sysop's command or as somebody's pet. `standing` stops counting it.
- **The server restarted** with a player in the room. The eight are gone, so `hold` turns out eight more.

</details>

**Somebody coming after you.** While a player is anywhere in the camp, a band of four sets out every 2 to 3 minutes. It
has no route, only somewhere to go:

```lua
-- raid/garrison.lua
    local p = intruder()
    if p then
        band:go_to(MAP, p.room)
    elseif at == room(band.data.home) then
        band:dismiss()
    else
        band:go_to(MAP, room(band.data.home))
    end
```

- **`intruder()`** picks a player in the camp at random, or `nil`.
- **`band:go_to(map, room)`** gives it a new way from where it is. It answers `false` if there is none.
- **`band.data`** is a table of the band's own, saved with it: the third argument of `ev:band`. Here it's the tent they
  came out of.
- **`band:dismiss()`** takes the band out of the world. Nobody left to chase, so they've gone back to bed.

### The warchief

He's a band of one, put in his room with `ev:band('boss', { boss.WARCHIEF }, nil, BANNER)`. He has 1,500 hit points and
one trick: every fifth round of a fight, he shouts for a runt.

What happens when he dies is the important part:

```lua
-- raid/raid.lua
sm.on('monster_loot', function(m)
    local ev = events.running('raid')
    if ev and m.number == boss.WARCHIEF then ev.data.killed = true end
end)
-- ...
-- the warchief is dead, or gone some other way
local function boss_gone(ev)
    if not ev.data.killed then return ev:finish('stopped') end
    ev.data.how = 'won'
    ev:go('hunt')
end
```

- **`gone`** is called when the band has nobody left, whatever the reason. A sysop may have removed him.
- **`monster_loot`** runs only for a real death, and before `gone`. So `killed` says which it was.
- **`ev:go(stage)`** moves the event to another stage: `leave` of this one, then `enter` of that one.

## 9. The city makes room

This is the part that touches the stock game, so it takes the most care. Silvermere has guards of its own, a sheriff and
a mayor. In the raid they need to be weaker, to stay dead, and to be healed by players. **You can't change the stock
monsters for two hours. So put your own in their places, and keep the game from making more of the old ones.**

```lua
-- raid/city.lua
sm.room.on('before_spawn', { map = CITY }, function(ctx)
    local ev = GUARDS[ctx.monster] and away()
    if ev then
        local room = ctx.room.room
        -- a taken city gets no guards, and on the raiders' way `fill_posts` sees to them
        if ev.stage == 'taken' or POSTS[room] or room == BANK then
            ctx.refuse = true
        else
            ctx.monster = people.CITY_GUARD
            -- ...
        end
    elseif (ctx.monster == SHERIFF or ctx.monster == MAYOR) and away() then
        ctx.refuse = true
    end
end)
```

- **`before_spawn`** runs before the game makes any monster in these rooms. `{ map = CITY }` is all of map 1.
- **`ctx.monster`** is the kind it's about to make. **`GUARDS`** is a set of the two stock guards' numbers.
- **`away()`** is the running raid while the real guards are away, or `nil`. With no raid nothing is changed, and that's
  why this can stand in the code all the time.
- **`ctx.refuse = true`**: nothing is made.
- **`ctx.monster = ...`**: this kind is made instead. So guards off the raiders' way are there as ever, only weaker.

<details><summary>Why is GUARDS[ctx.monster] looked at first?</summary>

This hook runs for every monster made anywhere in the city, all day, raid or none. Looking up a number in a table costs
almost nothing, and gets out at once for a rat. `away()` is asked only for a guard.

</details>

That takes care of new ones. Those already standing there are sent off when the raid begins:

```lua
-- raid/city.lua
local function clear_the_way()
    local rooms = { SHERIFF_ST, table.unpack(MAYORS_ROOMS) }
    for room in pairs(POSTS) do rooms[#rooms + 1] = room end
    send_off(rooms, function(kind) return GUARDS[kind] or kind == SHERIFF or kind == MAYOR end)
    sm.room.set_protected(CITY, BANK, false)
end
```

- **`POSTS`** is the rooms on the raiders' way where the game puts guards, and how many: `[184] = 2`.
- **`send_off(rooms, is)`** goes through those rooms and despawns every monster that `is(kind)` says yes to.
- **`set_protected(map, room, false)`**: nobody can fight in a bank. For the raid this one is open. `nil` gives the room its
  own setting back, whatever that was.

### Posts that fill again

```lua
-- raid/city.lua
        elseif not at[room] then
            due[key] = due[key] or ev.ticks + M.POST_BACK
            if ev.ticks >= due[key] then
                local kinds = {}
                for i = 1, n do kinds[i] = people.CITY_GUARD end
                if ev:band('post', kinds, nil, city(room)) then due[key] = nil end
            end
        end
```

This runs every long tick, for each post with nobody in it:

- **`at[room]`** is how many raiders are in that room. Guards don't come back into a room full of orcs.
- **`due[key]`** is the tick when the post is filled again. The first time it's found empty, that's set to now plus
  `POST_BACK`.
- **`ev.ticks`** counts the event's long ticks. Use it for time inside an event, not the clock: it stands still when nobody
  is on and while the server is down, as the event does.
- **`key`** is `'r184'` for room 184.

<details><summary>Why 'r184', and not just 184?</summary>

`due` is `ev.data.posts`, and it's saved. A saved table is either a list, with keys 1, 2, 3 and no gaps, or has **strings**
for keys. `{ [184] = 7, [245] = 9 }` is neither, and saving it is an error. A letter in front makes it a string.

</details>

## 10. The city falls

The sheriff and the mayor are one band, `chiefs`, so `gone` is called when **both** are dead:

```lua
-- raid/city.lua
    chiefs = { pace = 15, gone = function(ev) if ev.stage == 'march' then ev:go('taken') end end },
```

In the stage `taken`, `before_spawn` refuses all guards, `fill_posts` isn't called any more, and the bands that still come
stop on Bridge Street. Every long tick asks whether it's over:

```lua
-- raid/city.lua
local function held()
    local at = raiders()
    if at[BANK] then return true end
    for _, room in ipairs(BRIDGE_ST) do if at[room] then return true end end
    return false
end
```

The city is free when nobody holds the bank or any room of Bridge Street. Players can do that without ever going near the
warchief.

### A stage you can begin in

`#debug spawn event raid taken` starts here. Nothing has been set up, so `enter` does it:

```lua
-- raid/raid.lua
function taken.enter(ev)
    if not ev.data.garrison then
        -- a sysop began the raid here: the bank has fallen, and six hold it
        begin(ev)
        for _, band in ipairs(ev:bands('chiefs')) do band:dismiss() end
        ev:band('raiders', draw(M.GROUP), { holds = true }, { map = 1, room = 297 })
    end
    city.fall(ev)
end
```

- **`ev.data.garrison`** is set by `begin`. If it isn't there, the event didn't come through `march`.
- **It's worth the six lines.** Without them, you'd have to wait for the city to fall each time you want to look at a fallen one.

### A room holds 15

This one was found by running it. After the fall, band after band walked into the bank until it was full. A full room lets
nobody in, so when somebody came to free the city, they were left standing in the street outside.

`spread(ev)` keeps one band to a room, and sends the others on to an empty one. **Whenever many monsters go to one place,
ask what happens when it's full.** The watchmen on the bridge had the same trouble: a full bridge kept the raiders out.

## 11. The runner

As the raid begins, a runner and two bodyguards set out for the army's camp, nearly 60 rooms away. He has 30 hit points, and the
raiders want him more than anybody:

```lua
-- raid/raid.lua
    sides = {
        raiders = { players = true, kinds = RAIDER_KINDS },
        crown = { kinds = crown, first = { message.RUNNER } },
    },
```

- **`first`** lists kinds that enemies go for before everyone else in the room.
- He never gets there by himself. Players have to clear the way ahead of him, and that makes a mission without a word of
  text about it.

When he gets there he has to catch his breath. **`arrived`** is called once, at the end of the route:

```lua
-- raid/message.lua
    arrived = function() breath = BREATH end,
```

A `medium_tick` hook counts `breath` down from 5, 3 seconds each, and then he hands the letter over and everyone in the
tent is paid. The 15 seconds are for the players who are a room behind him.

### If he dies

The letter is an ordinary item that he carries, with a 100% chance to drop. Whoever brings it to the captain types TURN IN
REQUEST:

```lua
-- raid/message.lua
        if p:take(people.REQUEST, 1000) == 0 then return p:tell('"What request?" says the captain.') end
        M.delivered(ev, 'letter')
        -- ...
        for _, other in ipairs(p:group()) do other:add_exp(M.FOR_THE_LETTER) end
```

- **`p:take(item, 1000)`** takes every copy, and answers how many it took. `0` means there was none.
- **`M.delivered`** sets `ev.data.message`. Everything here asks for that first, so the message counts **once a raid,**
  whichever way it gets there.

**An item from an event must not outlive it.** Otherwise somebody keeps a letter from today and is paid for it next week.
At the end of the raid it comes to pieces in every player's pack. For those who aren't on, there's a line that does it
when they are:

```lua
-- raid/message.lua
sm.on('login', function(p) if not waiting() then crumble(p) end end)
```

- **`waiting()`** is the raid while a message can still do some good, or `nil`.

## 12. The army answers

Once she has the letter, the captain sends eight soldiers to the bridge, and makes them up to eight again every 5 minutes.
This is the whole of it:

```lua
-- raid/soldiers.lua
function M.tick(ev)
    if not ev.data.asked or ev.ticks < (ev.data.soldiers or ev.data.asked) then return end
    ev.data.soldiers = ev.ticks + M.EVERY
    local have = 0
    for _, band in ipairs(ev:bands('soldiers')) do have = have + #band:monsters() end
    local kinds = {}
    for i = 1, M.MOST - have do kinds[i] = people.SOLDIER end
    if #kinds == 0 then return end
    ev:band('soldiers', kinds)
    ev:say(TENT, 'Boots go by outside, heading for the gate.')
end
```

- **`ev.data.asked`** is the tick when the message arrived, or `nil` when it hasn't.
- **`ev.data.soldiers`** is when the next lot is due. `ev.data.soldiers or ev.data.asked` sends the first at once.
- **`M.MOST - have`**: if three have died, three go.

**The counter-attack** is nearly the same: an hour after the fall, and every 10 minutes after that, an officer and eight
veterans. They go to the bank, and then `city.hunt_down` sends each band to wherever there are raiders with the fewest
others after them. It doesn't matter whether the letter got there. **Give an event a way to end without the players.** If
nobody is strong enough to free the city, it shouldn't still be lost in the morning.

## 13. Putting it all back

The stage `hunt` begins by giving the city its own people again:

```lua
-- raid/city.lua
local function restore(ev)
    for _, type_name in ipairs{ 'post', 'chiefs', 'watch', 'runner', 'soldiers', 'army' } do
        for _, band in ipairs(ev:bands(type_name)) do band:dismiss() end
    end
    send_off(ev.data.lent or {}, function(kind) return kind == people.CITY_GUARD end)
    ev.data.lent = nil
    sm.room.spawn(CITY, SHERIFF_ST, { monster = SHERIFF })
    sm.room.spawn(CITY, BANK, { monster = MAYOR })
end
```

- **`ev.data.lent`** is the list of rooms where `before_spawn` put one of our guards in place of a real one. Without it
  they'd stand there for ever.
- **The real guards** need nothing. `before_spawn` stops refusing them, and the game fills the posts as it always does.
- **The sheriff and the mayor** are each the only one of their kind. The game won't make a second, so it's safe to ask
  twice.

Then three bands of real guardsmen run down whoever is left in the city.

**Write down everything you change, and check that each has a line that undoes it:**

| Changed | Put back |
|---|---|
| guards refused or replaced | `away()` is `nil` as soon as the stage is `hunt` |
| ours standing in for guards | `ev.data.lent` |
| the sheriff and the mayor sent off | spawned again |
| the bank open to a fight | `set_protected(CITY, BANK, nil)` |
| the letter in people's packs | crumbles, and at login too |

And it has to happen however the raid ends:

```lua
-- raid/raid.lua
local function finish(ev, how)
    if ev.stage ~= 'hunt' then city.restore(ev) end
    city.shut_bank()
    message.over()
    if how == 'stopped' then return end
    release(ev, 'raiders')
    release(ev, 'chasers')
end
```

- **`ev.stage ~= 'hunt'`**: it ended in another stage, because the time was up or a sysop stopped it. `hunt` would have
  restored the city, so do it here.
- **`how == 'stopped'`** returns before anything is released, and the library takes every band away. A sysop who stops an
  event wants it gone.

## 14. The war chest

The warchief carries a chest with a 100% chance to drop. What's in it is Lua:

```lua
-- raid/spoils.lua
function M.fill()
    local out = { { M.BANNER, 'the black horse banner' } }
    for _ = 1, math.random(4, 6) do out[#out + 1] = any(M.SMALL_GEMS) end
    out[#out + 1] = any(M.LARGE_GEMS)
    -- two different pieces
    local first = math.random(#M.GEAR)
    local second = (first + math.random(#M.GEAR - 1) - 1) % #M.GEAR + 1
    out[#out + 1] = M.GEAR[first]
    out[#out + 1] = M.GEAR[second]
    if math.random(2) == 1 then out[#out + 1] = any(M.MAGICAL) end
    if math.random(10) == 1 then out[#out + 1] = any(M.PRIZES) end
    if math.random(10) == 1 then out[#out + 1] = { M.HORN, 'a war-horn of the tribes' } end
    return math.random(50, 100), out
end
```

- **`any(list)`** is one entry at random. Each is an item's number and what to call it.
- **`math.random(10) == 1`** is true 1 time in 10.
- **It returns what's in the chest and gives nothing to anybody.** So a test can open a thousand and count.

<details><summary>How does that line pick a different second piece?</summary>

`math.random(#M.GEAR - 1)` is 1 to 13, with 14 pieces on the list. Go that many places on from the first one, and start
again at the beginning when you run off the end. That's what `%` is for. 1 to 13 places on, you can never land where you
started. Drawing again until it's different works as well.

</details>

**The banner** is worth 50,000 experience to the group that brings it, split evenly:

```lua
-- raid/spoils.lua
    local group = p:group()
    for _, other in ipairs(group) do other:add_exp(M.BANNER_EXP // #group) end
```

- **`//`** divides and drops the rest. `add_exp` wants a whole number, and `/` never gives one.

**The war-horn** plays the raid's own horns to everyone on the road and in the city, once a day. It does nothing else, and it's the best thing in the
chest.

## 15. Restarts and small servers

**A restart** in the middle: the library brings back the stage, `ev.data`, and every band in the room where it was with the
hit points it had. Then it waits 2 minutes, so players can log in. It can't know what you did to the rest of the world. That's
for `resume`:

```lua
-- raid/raid.lua
    resume = function(ev)
        garrison.resume(ev)
        city.resume(ev)
        message.resume(ev)
    end,
```

- **The city** has filled itself with real guards as the server started, and the bank is protected again. So
  `city.resume` clears the way once more.
- **The runner** may have been in the tent already, catching his breath. `breath` was a local, so it's gone, and
  `message.resume` starts the 15 seconds again.
- **The rule:** for each local variable that changes while the event runs, ask what happens if it's suddenly `nil`.
  Whatever you can't do without goes in `ev.data`.

**A small server.** The raid keeps up to 90 monsters awake, and the game's list of those has a fixed size:

```lua
-- raid/raid.lua
    limit = M.LONGEST,
    monsters = 90,
```

- **`monsters`** is the most your event has out at once. If the list doesn't have twice that free, the event starts
  **small**: `ev.small` is `true`, and the server's log and any sysop who is on are told what to raise, and to what.
- **What small means is up to you.** In the raid, there's one band at a time: `if ev.small and #ev:bands('raiders') > 0 then
  return end`.

## 16. Trying it, and testing it

**By hand.** The commands take you straight to the part you're working on:

| Command | What you see |
|---|---|
| `#debug spawn event raid` | the raid from the start |
| `#debug spawn event raid fast` | the same, with every band walking a room each 3 seconds |
| `#debug raid message` | soldiers, without seeing a runner through first |
| `#debug spawn event raid taken` | a fallen city |
| `#debug raid army` | the counter-attack, without the hour's wait |
| `SYS EVENTS STAGE raid hunt` | the end of it |
| `#debug end event raid` | everything as it was |
| `#debug event schedule` | how long until the next one |
| `#debug event due raid 1` | it starts by itself in a minute, as it will for the players |

The third and fifth are the raid's own. A pack can add words to `#debug`:

```lua
-- raid/raid.lua
dbg.command('events', {
    words = 'raid message', help = 'the captain has the sheriff\'s message: soldiers in half a minute',
    run = function(p)
        local ev = going_on(p)
        if not ev then return end
        -- ...
        message.delivered(ev, 'debug')
        p:tell('The captain has the message.')
    end,
})
```

- **`words`** is what's typed after `#debug`. Only operators can.
- **`going_on(p)`** is the running raid, or tells `p` that there isn't one.

**By machine.** How often does the city fall when nobody helps? You can't answer that by watching. So a test runs whole
raids with no players near, every blow by the game's own rules, each with different dice:

| The message gets there | The city falls |
|---|---|
| never | 78 in 100 |
| after 10 minutes | 33 |
| after 30 minutes | 38 |
| after an hour | 45 |

Each line is 60 raids. **The design asked for about 70 in the first line.** These are
the things that running it turned up:

- **Mages and priests stood there and did nothing.** Monsters don't cast spells at monsters. A script had to make them.
- **Posts that were filled again after 5 minutes** made the city too strong. At 7 and a half it's right.
- **Full rooms** kept people out, twice.
- **The same dice every time.** The first 40 raids were all nearly the same raid. Give every run a seed of its own.

<details><summary>How many runs are enough?</summary>

With 60 raids and a true chance of 70%, you'll mostly see between 58% and 82%. That's enough to tell 70 from 30, and not
enough to tell 70 from 75. Four times as many runs make the range half as wide.

</details>

> **Run the whole thing, many times, before you believe a number.** None of those mistakes shows when you
> test one function at a time.

## 17. Before your own

- [ ] Can it end without any players? Has it a `limit` that makes sense?
- [ ] Does every "one more every few minutes" have a most?
- [ ] For each thing you change in the stock game: which line puts it back? Also when a sysop stops it?
- [ ] What if the server stops right now? What's in a local that should be in `ev.data`?
- [ ] What if 15 monsters are in that room already?
- [ ] Does it say what's seen and heard, and leave the rest to the players?
- [ ] Can you get to each part of it with one command?
- [ ] Is somebody paid for standing about?

## 18. The library at a glance

**`events.define{ ... }`**

| Field | What it is |
|---|---|
| `id`, `name` | its name for scripts and commands, and for people |
| `when` | `{ every = { least, most } }` in minutes, or `{ chance = percent }` each long tick, and `players`, the fewest in the game. With `every`, too: `first = { least, most }` after the server starts, and `from = 'start'` or `'end'`. Left out, it starts only when asked |
| `limit` | the most long ticks it lasts |
| `monsters` | the most it has out at once, for the check in section 15 |
| `first` | the stage it begins in |
| `stages` | `name = { enter, tick, leave, ticks, next, no_limit }`. `no_limit = true`: `limit` doesn't end it in this stage |
| `sides` | `name = { kinds, players, first }` |
| `bands` | `name = { route, pace, arrive, leave, step, arrived, gone }`. The last three are functions of `(ev, band)` |
| `not_with` | a list of events that it can't go on beside |
| `resume` | `function(ev)`, after a restart |
| `finish` | `function(ev, how)`: `'won'`, `'lost'`, `'time'` or `'stopped'` |

**`ev`**

| | |
|---|---|
| `ev.data` | your own values, saved. Plain ones only: no players or monsters, but their names and numbers |
| `ev.stage`, `ev.ticks`, `ev.stage_ticks` | where it is, and the long ticks in all and in this stage |
| `ev.small`, `ev.fast` | the monster list is short; a sysop asked for `fast` |
| `ev:go(stage)`, `ev:finish(how)` | move on, or end |
| `ev:say(where, text, colour)` | `where` is a room, a map, or `'all'` |
| `ev:band(type, kinds, data, at)` | send a band out. `nil` if there was no room for any of it |
| `ev:bands(type)` | those that are about |
| `ev:credit(p, points)`, `ev:ranks()` | who did how much |

**A band**

| | |
|---|---|
| `band:monsters()` | those still alive |
| `band:where()` | its map and room, as two values |
| `band:ahead(n)` | the next `n` rooms on its way |
| `band:at_end()` | whether it's where it was going |
| `band:go_to(map, room)` | a new way from here. `false` if there is none |
| `band:release()` | they stay, as ordinary monsters |
| `band:dismiss()` | they're gone |
| `band.data` | your own values for it, saved |

**The rest:** `events.running(id)` is the running event's `ev`, or `nil`. `events.start(id, { stage = ..., fast = true })` and
`events.stop(id)` do what the commands do.
`events.due(id)` is when it next starts, as `sm.now()` counts, `events.schedule()` is a list of all of them, the soonest first, and
`events.hasten`, `events.put_off` and `events.due_in` move one. So an event can arrange itself around the others: look at when
the raid is due, and put yourself off if it's too close. Other packs can listen with `sm.on('events:started', ...)`,
`'events:stage'` and `'events:finished'`. The army's camp counts a fallen city against its supplies that way.
