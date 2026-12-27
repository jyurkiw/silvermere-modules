# A boss with a mechanic: the orc war-shaman's chain lightning

Under the orc hole at the end of the Old Trade Road is a shrine, and in it the **orc
war-shaman**: a boss for 4 to 5 characters of about level 12. When the fight starts he calls
three bodyguards. Then he casts **chain lightning**, and the bolt stays in play: every round it
leaps from the player it struck to another one, hitting harder each time, until somebody carries
it out of the room alone.

Almost nothing in the original game works like this. A stock spell happens once, or sits on one
player and counts down. This one moves, remembers who it struck, follows a player through a door
and outlives the player it's on. None of it needed an engine change, but it does need several
parts of the pack system working together. This chapter goes through all of them.

You'll use:

- `m:cast` for a cast the script decides on, and `sm.room.cast` to put an effect on a player
- `round_tick` as the fight's clock, and one Lua table as its memory
- `hit_roll` with `sm.after_blow`, and `cast_done`, to notice that a fight has started
- a room hook to notice a death, and `monster_loot` for the boss's own
- a room's own monster (`specmon`), a command exit and darkness

Read [Monsters from scratch](monsters.md) and [Monsters that cast](monster-spells.md) first. The
files are in `zones/old_trade_road/`: `war_shaman_fight.lua` (the chain), `shaman_fights.lua` (the
start, the clock and the poison bolt, which the corn maze's goblin war-shaman uses too),
`orc_shrine.lua`, `janus_head.lua`, `monsters/shrine/orc_war_shaman.json` and
`monsters/shrine/orc_bodyguard.json`. The spells are shown here as `sm.define.spell`, and in the pack
each is a JSON file with the same fields, in `spells/shrine/`: a spell's message is its `texts`. The plan they were built from is
[`design/orc_shrine.md`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/old_trade_road/design/orc_shrine.md).

## 1. The rules, before any code

Write a mechanic down as rules first. Each of these became a few lines of Lua and at least one
test.

1. He casts at a random player in the shrine. They're hit, and are now **charged**.
2. Each round the bolt leaps from the charged player to another in the same room **as them**.
3. Never the same player twice in a row. With nobody else to leap to, it fizzles.
4. It lasts 5 rounds: the cast and up to 4 leaps. Each leap can do 2 more than the last.
5. A charged player who walks out takes it along. One who dies or leaves the game doesn't: it
   leaps on from where they were.
6. His death ends it.
7. He can't cast it again until 5 rounds after the last cast, even if it fizzled at once.
8. With only one player to cast at, he casts a poison bolt instead.

Rules 2 and 3 together make the tactic. Nothing in the code says "running out breaks the
chain". A charged player alone in a room has nobody to leap to, so rule 3 ends it. If their
friends run with them, rule 2 keeps it going out there.

Here is a chain with four players, Bern running out in round 3:

| Round | What happens | Damage | Charged after |
|---|---|---|---|
| 1 | the cast, at Ayla | 8 to 14 | Ayla |
| 2 | leaps to Bern | 8 to 16 | Bern |
| | *Bern walks south* | | Bern |
| 3 | nobody with Bern: it fizzles | none | nobody |
| 4, 5 | he's still waiting | none | nobody |
| 6 | a new cast, at Cora | 8 to 14 | Cora |

## 2. Choosing where the bolt lives

The hard question isn't the damage. It's **what holds the bolt between rounds**. There were three
candidates:

| The bolt is... | Good | Bad |
|---|---|---|
| a new cast by him every round | the engine does all the work | it can't leave the room, or go on from a dead player, and its damage can't grow |
| a lasting spell on the player | they see it, and it follows them by itself | a cure, a dispel or a full spell list changes the fight, and it's gone when they die |
| a table in Lua | it can hold anything, and nothing else can touch it | the player can't see it |

The pack uses **the table for the truth and the lasting spell for show**. The table knows who's
charged, where, and how many hits there have been. The spell on the player only tells them. If
the spell never lands or gets dispelled, the bolt still behaves by its rules.

Keep that split in any mechanic with moving parts: decide from one place, and show it in another.
As soon as you decide from what a player happens to have on them, every spell in the game that
touches effects is part of your boss.

```lua
-- in shaman_fights.lua: fight.now is the fight going on, or nil: { id = the war-shaman's,
-- wait = rounds until he may cast }, and whatever the functions keep in it.

-- in war_shaman_fight.lua: the fight, and in it `chain`: nil, or { holder = the charged
-- player's id, room = where they were last seen, fell = they died there, hits = how many so far }
local fight
```

- **`fight.now`** is `nil` until somebody starts it. There's one war-shaman (`maxalive = 1`), so one
  table is enough. For a monster there may be several of, keep a table by `m.id` instead.
- **`fight.now.wait`** counts the rounds until he may cast.
- **`fight.now.chain`** is `nil`, or the bolt.
- **`chain.holder`** is a player's **id**, not their handle. A handle is good for the hook it
  came to. An id can be kept, and `sm.player(id)` makes a fresh handle each round.
- **`chain.room`** and **`chain.fell`** are for a holder who isn't there any more (section 7).

<details><summary>What happens to it when the server restarts?</summary>

It's lost, and that's right. Lua variables last as long as the scripts run. After a restart the
war-shaman is made afresh, nobody has hit him yet, and `fight.now` is `nil`, which is what it
should be. The one thing that could be left behind is the lasting spell saved on a player, and
`FAILSAFE` ends that after 12 rounds.

Something that must survive (a kill count, a quest) goes in `sm.saved` or a pack table instead.

</details>

## 3. The spells

The bolt itself is a Monster school spell, so no player can ever learn it:

```lua
sm.define.message { id = 'chain_lightning_cast', texts = {
    '',
    '%s slams his club on the altar, and %s tears through you for %d damage!',
    '%s slams his club on the altar, and %s tears through %s for %s damage!',
} }
sm.define.spell {
    id = 'chain_lightning', like = UNRESISTED, name = 'chain lightning', short = 'wchn',
    magic = 'Mon-0', element = 'lightning', msgnum = sm.id.message('chain_lightning_cast'),
    minval = M.MIN, maxval = M.MAX, mana = 0,
    -- plain damage, as a leap's is: elemental chaos's own kind (DamageArmour) is changed by
    -- the target's magic resistance
    abilities = { { name = 'DamageNoArmour', value = 0 } },
}
```

- **`like = UNRESISTED`** is 30, stock elemental chaos. A new spell copies a stock one, and what
  matters here is what a copy brings along: 30 hits one target and **has no magic resistance
  roll**. Magic missile (1) has one. If the opening cast could be resisted there'd be no chain
  at all that time, so it can't be.
- **`element = 'lightning'`** is what a player's lightning resistance cuts.
- **The three texts** are for the caster, the target and the room. A monster needs no text of its
  own, so the first is empty. The `%s` and `%d` are filled in order: his name, the spell's name,
  then the damage, with the target's name before it in the room's text. The room's damage is
  `%s`, not `%d`, as in every stock cast message.

<details><summary>Why <code>DamageNoArmour</code>, and what <code>DamageArmour</code> really does</summary>

This one was found by a test. The first version kept elemental chaos's own ability,
`DamageArmour`, and the "8 to 14" cast did 7.

Despite its name, on a spell at one player `DamageArmour` is damage **changed by their magic
resistance**. That's how most stock attack spells work, and it's fine for them. Here the leaps
are plain `p:damage`, which knows nothing about magic resistance. The same bolt would have hit by
two different rules depending on whether it was cast or leaping. `DamageNoArmour` is plain
damage, so both are the same, and a test holds them to it with a player who resists half.

There is also an ability called `Damage`. It isn't damage: it changes how hard the *wearer*
hits. A spell with it "applies" and does nothing at all.

</details>

The charge is a spell that does nothing but be there:

```lua
-- The two that last are the usual do-nothing effect, with their lines: as it ends, nothing,
-- and as it starts.
sm.define.message { id = 'lightning_quiet', texts = { '', '', '' } }
sm.define.message { id = 'lightning_charge_lines', texts = {
    'Your skin stops crackling.', '',
    'Lightning crackles over your skin, looking for a way out!',
} }
sm.define.spell {
    id = 'lightning_charge', like = UNRESISTED, name = 'lightning charge', short = 'wchg',
    magic = 'Mon-0', element = 'lightning', msgnum = sm.id.message('lightning_quiet'),
    duration = FAILSAFE, minval = 0, maxval = 0, mana = 0,
    abilities = {
        { name = 'Dodge', value = 0 },
        { name = 'DescMsg', value = sm.id.message('lightning_charge_lines') },
    },
}
```

- **`Dodge` of 0** is what holds the place. A spell must have some ability to stay on a player,
  and a change of nothing to their dodge is the usual harmless one.
- **`DescMsg`** names a message whose first text is shown as the spell ends and whose third as it
  starts. "Looking for a way out" is on purpose: it's the only hint the game gives about running.
- **`lightning_quiet`**, three empty texts, replaces the cast's own line. Without it the player
  would read "The room casts lightning charge on you for 0 damage!".
- **`duration = FAILSAFE`** is longer than any chain. The script ends the spell itself; this is
  for when it can't.

## 4. Noticing that the fight has started

There's no "combat started" hook. A fight starts in one of three ways: he hits somebody, somebody
hits him, or somebody casts at him. Two hooks cover them.

```lua
sm.on('hit_roll', function(attacker, defender)
    local m = attacker.number == t.shaman and attacker
        or defender.number == t.shaman and defender
    if m and not (F.now and F.now.id == m.id) then
        sm.after_blow(function() start(m) end)
    end
end)
sm.on('cast_done', function(_, target)
    if target and target.number == t.shaman then start(target) end
end)
```

This is in `shaman_fights.lua`, inside a function `M.new(t)` that both war-shamans call. `t` is
what a shaman tells it about himself, **`t.shaman`** being his monster number. **`F.now`** is the
fight going on, or `nil`.

<details><summary>What does the orc pass as <code>t</code>?</summary>

```lua
fight = shamans.new {
    shaman = M.SHAMAN, room = shrine,
    guards = { M.BODYGUARD, M.BODYGUARD, M.BODYGUARD },
    call = 'The orc war-shaman bellows for his guards!',
    each_round = function(now) ... end,       -- the leap (section 5)
    cast = function(now, m, here) ... end,    -- section 6
    over = function(now, by_another) ... end, -- section 8
}
```

- **`shaman`** and **`room`** say who he is and where he fights. `room` is a function because room
  numbers aren't known until the pack's rooms are made.
- **`guards`** has one entry for each guard he calls, and **`call`** is the line as he does.
- **`each_round`**, **`cast`** and **`over`** are the parts only he has. The shared file calls them
  at the right moment and hands them `now`, the fight, to keep their own notes in.

With one boss you don't need any of this: write the hooks straight into his file. This was split
in two when the second shaman came along.

</details>

- **`hit_roll`** fires for every blow in the game, monsters' too, hit or miss. The attacker and
  the defender may each be a player or a monster. A player has no `number`, so
  `attacker.number == t.shaman` is only true of him.
- **`cast_done`** is a player's spell that went off. It fires for spells at nobody too, so
  `target` may be `nil`.

<details><summary>Why <code>sm.after_blow</code>?</summary>

A hook runs at a **tier**, which decides what it may do. `hit_roll` is at the Blow tier: the game
is in the middle of working out that blow, so a script may look and change numbers, but not spawn
monsters or cast. `sm.after_blow(fn)` hands `fn` over to run as soon as the blow is finished,
when it may do all that. Calling `sm.room.spawn` straight from the hook is an error.

`cast_done` is already at the Action tier, so it calls `start` directly.

</details>

Then, once in his life:

```lua
-- The fight starts, once in his life.
local function start(m)
    if m.hp == nil or m.hp <= 0 or (F.now and F.now.id == m.id) then return end
    stop(true)
    F.now = { id = m.id, wait = 0 }
    sm.room.tell(m.map, m.room, t.call, 'yellow')
    for _, guard in ipairs(t.guards) do
        sm.room.spawn(m.map, m.room, { monster = guard, no_delay = true })
    end
end
```

- **`F.now.id == m.id`** is the "once". He swings twice a round, so two blows may each have handed
  over a `start` before the first one runs. The second finds the fight already there.
- **`stop(true)`** ends the fight of another shaman, if one was left over. `true` says that it
  isn't this one's death, so no line about the lightning going out.
- **`wait = 0`** means he may cast at the end of this very round: turn one.
- **`no_delay = true`** skips the room's wait after a kill. **`maxalive = 3`** on the bodyguard is
  a second lock: whatever goes wrong, there are never more than three.
- The guards' arrival line comes from the shrine's `before_spawn` hook in `orc_shrine.lua`, which
  sets `ctx.arrive`. Without it a monster made by a script arrives "from nowhere".

## 5. The clock

Everything that happens over time happens here, once a round, after all the blows are done:

```lua
sm.on('round_tick', poison_round)

-- and in M.new(t):
sm.on('round_tick', function()
    local now = F.now
    if now == nil then return end
    local m = sm.monster(now.id)
    if m == nil or m.number ~= t.shaman then return stop() end
    if now.wait > 0 then now.wait = now.wait - 1 end
    if t.each_round then t.each_round(now) end
    if now.wait > 0 or m.room ~= t.room() or m.down then return end
    local here = M.targets(t.room())
    if #here == 0 then return end
    now.wait = M.WAIT
    t.cast(now, m, here)
end)
```

The orc's `each_round` is the leap:

```lua
each_round = function(now)
    if now.chain and not leap(now.chain) then now.chain = nil end
end,
```

The order matters:

1. **The poison first,** so a bolt cast this round starts to hurt next round. Functions on the same
   event run in the order they were added, and this one is added as the file loads.
2. **Is he still there?** Dead is handled at once by `monster_loot` (section 8). This catches
   everything else: a sysop removing him, say. `m.number` is checked because monster ids are
   used again. The id we kept might belong to a rat by now.
3. **The wait, then the leap, then the cast.** On the round the wait reaches 0 the old chain has
   had its five rounds, so `leap` ends it, and he casts a new one in the same round. There's
   never a round with two bolts, and never one more round of waiting than there should be.

<details><summary>Why not the room's own <code>tick</code>?</summary>

A room's `tick` runs only while somebody is in that room. A bolt that has followed three players
out to the dark entrance would stop dead the moment the shrine was empty. `round_tick` runs every
round wherever anybody is.

</details>

## 6. The cast

```lua
cast = function(now, m, here)
    local p = pick(here)
    if #here == 1 then return shamans.poison_bolt(m, p) end
    local room = p.room
    local _, how = m:cast(M.CHAIN, p)
    if how == 'applied' then
        now.chain = { hits = 1 }
        charge(now.chain, p)
    elseif how == 'killed' then
        now.chain = { holder = p.id, room = room, fell = true, hits = 1 }
    end
end,
```

- **`here`** is the list the clock made with `M.targets(t.room())`: every player in the shrine still
  on their feet. There's always one at least, or the clock wouldn't have got this far.
- **`m.down`**, in the clock, is `true` while he's knocked down. A shaman on his back doesn't cast,
  and since the wait hasn't been set yet, he casts as soon as he's up.
- **`now.wait = M.WAIT` comes before the cast**, so it's spent whatever becomes of the cast.
  That's rule 7. It also means another pack can answer him: a `monster_cast` hook that returns
  `false` interrupts the spell, and he has still used it up.
- **`m:cast(spell, target)`** is a real cast: hooks, resistance, messages and damage. It costs no
  energy, so his macana isn't slowed. It returns whether it went off and **how it ended**, and
  the second answer is the useful one.
- **`local room = p.room`** is read *before* the cast. If it kills them, they wake up somewhere
  else, and `p.room` is that place.
- **`hits = 1`:** the cast is the first of the five.

## 7. The leap

This is the heart of it. First, its two helpers:

```lua
-- the players in a room of the road's map who are on their feet, but for the one with id `but`
local function targets(room, but)
    local out = {}
    for _, p in ipairs(sm.room.players(M.MAP, room)) do
        if p.id ~= but and p.hp > 0 then out[#out + 1] = p end
    end
    return out
end

-- one of a list, or nil from an empty one
local function pick(list) return #list > 0 and list[math.random(#list)] or nil end
```

```lua
-- Charges p, the chain's new holder.
local function charge(chain, p)
    chain.holder, chain.room, chain.fell = p.id, p.room, false
    sm.room.cast(p.map, p.room, M.CHARGE, p)
end

local function uncharge(chain)
    local p = sm.player(chain.holder)
    if p and p.name then p:end_spell(M.CHARGE) end
end
```

- **`targets(room, but)`** leaves out the player `but`, which is all of rule 3, and anybody
  knocked out. Lightning that picked the unconscious would turn every knock-out into a death.
- **`pick`** checks for an empty list. `math.random(0)` is an error here, and "nobody to leap to"
  is the most important case in the whole fight.
- **`sm.room.cast(map, room, spell, p)`** has the *room* cast the charge. A script has no call
  that puts a lasting spell on a player, and `m:cast` needs him to be in the room with them,
  which he isn't once they've run. A room can always cast on somebody standing in it.

Then one round of the bolt:

```lua
-- One round of the chain. Returns whether it goes on.
local function leap(chain)
    if chain.hits >= M.ROUNDS then
        uncharge(chain)
        return false
    end
    -- where it is: with its holder, or where they were if they died or left the game. It
    -- doesn't leave the road's map.
    local holder = sm.player(chain.holder)
    if holder and holder.name == nil then holder = nil end
    if holder and not chain.fell then
        if holder.map ~= M.MAP then
            uncharge(chain)
            return false
        end
        chain.room = holder.room
    end
    local to = pick(targets(chain.room, chain.holder))
    if to == nil then
        uncharge(chain)
        if holder and not chain.fell then
            holder:tell('With nobody near to leap to, the lightning drains away into the ground.',
                'cyan')
        end
        return false
    end
    local from = holder and not chain.fell and holder.name or nil
    uncharge(chain)
    local amount = math.random(M.MIN, M.MAX + M.GROWS * chain.hits)
    chain.hits = chain.hits + 1
    local name, room = to.name, to.room
    sm.room.tell(M.MAP, room, from and ('Lightning leaps from %s to %s!'):format(from, name)
        or ('Lightning leaps from the ground to %s!'):format(name), 'cyan', { except = to })
    -- told before the damage, which may kill them
    to:tell(from and ('Lightning leaps from %s and tears through you!'):format(from)
        or 'Lightning leaps from the ground and tears through you!', 'cyan')
    local dealt, died = to:damage { amount = amount, element = 'lightning' }
    if died then
        chain.holder, chain.room, chain.fell = to.id, room, true
        return true
    end
    to:tell(('It burns you for %d damage!'):format(dealt), 'red')
    charge(chain, to)
    return true
end
```

Reading down:

1. **Five hits and it's over.**
2. **Where is it?** With its holder, wherever they've got to: `chain.room = holder.room` is all
   it takes for the bolt to follow someone through a door. If they died or left the game, it's
   where they were last seen.
3. **`holder.map ~= M.MAP`** ends it if they've left the road's map altogether. Otherwise a player
   who recalled to town would bring lightning into the temple.
4. **Who's next?** Anyone in that room but the holder. Nobody, and it fizzles.
5. **The damage:** `M.MAX + M.GROWS * chain.hits`. With one hit so far that's 14 + 2, and so on:

   | Hit | 1 (the cast) | 2 | 3 | 4 | 5 |
   |---|---|---|---|---|---|
   | `chain.hits` before it | | 1 | 2 | 3 | 4 |
   | Damage | 8-14 | 8-16 | 8-18 | 8-20 | 8-22 |

   Only the most grows. A long chain is more dangerous, but never certain to be.
6. **The lines before the damage.** `p:damage` may kill, and "Lightning leaps from Ayla and tears
   through you!" should come before "You have been killed!", not after.
7. **If they died, the chain goes on** from where they stood, with nobody holding it.

<details><summary>Why is the name copied into <code>name</code> first?</summary>

`to` is a handle, and it answers for the player as they are *now*. After a death that can be
somebody standing in a temple, or, on their last life, nobody at all: every field reads `nil`.
What you'll need after something dangerous, take before it.

</details>

### When the holder dies of something else

The bolt isn't the only thing in the room. If the charged player is killed by a bodyguard, they
wake in a temple on another map, and by the next round it looks just like somebody who ran. The
rules want the opposite: one who runs takes the bolt along, one who dies leaves it behind.

```lua
-- a charged player who dies: the chain stays where they fell, and doesn't follow them to
-- where they wake
sm.room.on('after_exit', { map = M.MAP, who = 'player' }, function(ctx, p)
    local chain = fight.now and fight.now.chain
    if chain and ctx.how == 'death' and p.id == chain.holder then
        chain.room, chain.fell = ctx.room.room, true
    end
end)
```

A room hook knows the difference. `ctx.how` is `'walk'` for someone who left on their feet and
`'death'` for someone who didn't, and `ctx.room` is the room they left. The hook only makes a
note. The next `leap` reads it.

A player who leaves the game needs nothing extra. `sm.player(id)` gives no name for them, so
`leap` uses the last room it saw.

## 8. His death

```lua
-- in shaman_fights.lua
local function stop(by_another)
    local now = F.now
    F.now = nil
    if now and t.over then t.over(now, by_another) end
end

sm.on('monster_loot', function(m)
    if m.number == t.shaman and F.now and F.now.id == m.id then stop() end
end)

-- the orc's own part
over = function(now, by_another)
    if not now.chain then return end
    uncharge(now.chain)
    if not by_another then sm.room.tell(M.MAP, now.chain.room, 'The lightning gutters out.', 'cyan') end
end,
```

`monster_loot` runs as a monster dies, while its number and id can still be read. The check on
`F.now.id` matters if a sysop has made a second one: the death of the wrong shaman shouldn't end
the fight.

He's back after an hour (`regenhrs = 1`), as the shrine's own monster:

```lua
specmon = WAR_SHAMAN, maxmonsters = 6,
```

**`specmon`** is the room's own monster. The game makes sure of it as a player walks in, and it
follows the monster's own wait rather than the room's. **`maxmonsters`** leaves space for the
guards.

## 9. Alone with him: the poison bolt

Chain lightning needs two players. Against one, rule 3 would end every chain after the first
hit, and he'd be easier alone than in company. So he does something else:

```lua
function M.poison_bolt(m, p)
    local room = p.room
    local _, how = m:cast(M.BOLT, p)
    if how ~= 'applied' then return end
    sm.room.cast(p.map, room, M.VENOM, p)
    if p:has_spell(M.VENOM) then
        venom[p.id] = M.VENOM_ROUNDS
        p:tell('The poison seeps into your blood.', 'green')
    end
end

local function poison_round()
    -- the ids first: the table changes on the way
    local ids = {}
    for id in pairs(venom) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local p = sm.player(id)
        -- gone, cured or dead since
        if p == nil or p.name == nil or not p:has_spell(M.VENOM) then
            venom[id] = nil
        else
            local dealt, died = p:damage { amount = M.VENOM_DAMAGE, element = 'poison' }
            venom[id] = venom[id] - 1
            if died then
                venom[id] = nil
            else
                if dealt > 0 then
                    p:tell(('The poison burns in your veins for %d damage!'):format(dealt), 'red')
                end
                if venom[id] == 0 then
                    venom[id] = nil
                    p:end_spell(M.VENOM)
                    p:tell('The poison runs its course.', 'green')
                end
            end
        end
    end
end
```

It's two spells, as the toad's venom is
([Monsters that cast](monster-spells.md#2-a-spell-only-monsters-cast-the-toad-venom)): one that
hits, and a lasting one that marks them poisoned.

- **It can be resisted,** unlike the lightning: it's made like magic missile. When it is,
  `how` isn't `'applied'` and there's no poison either.
- **`p:has_spell` right after the cast** asks whether the poison took. On a kang it never does,
  since the stock `Poison` ability skips anyone immune.
- **Here the spell on the player does decide something,** against section 2's advice, and on
  purpose. Being cured *should* change this one: when cure poison has ended the spell, the next
  round finds it gone and stops.
- **The ids are listed before the loop** because `venom` changes while it runs.

## 10. The rooms

```lua
-- Pitch black: below -200 it reads so, and below -150 nothing can be seen. A torch adds 100
-- for everyone in the room, which is just enough.
local DARK = -225

local HOLE_WORDS = { 'go hole', 'enter hole', 'climb hole' }
```

A **command exit** is taken by its words. GO HOLE works both ways because the way `back` is
given the same words. It isn't listed among the exits, so the description has to hint at it.

**Darkness** is a number. Below -150 a player sees nothing, and below -200 the room reads "pitch
black". A torch gives 100 to everyone in the room, and a lantern 175. At -225, one torch brings
the room to -125, which is enough. At -275 it wouldn't be, and nobody would know why their torch
didn't work.

## 11. The numbers

He was set beside the stock **kobold king**: 250 hit points, 2250 experience and up to 48 a round
in three swings.

```lua
level = 10, exp = 225, maxhp = 250, hpregen = 25, energy = 1000,
ac = 30, dr = 2, magicres = 55, bsdefense = 0,
-- one of him, back an hour after he dies; he keeps to his shrine, and nobody charms him
maxalive = 1, regenhrs = 1, followpct = 0, charmlvl = 999, charmres = 100,
montype = 'Wanderer', genindex = 0,
-- the macana is only his attack's name: he carries no weapon to drop
attacks = {
    { name = 'macana', verb = 'clubs', miss_verb = 'swings his macana at',
      pct = 100, accuracy = 75, min = 5, max = 14, energy = 500 },
},
spells = { { spell = ELEMENTAL_CHAOS, pct = 35 } },
items = { { item = sm.id.item('war_shaman_head'), pct = 25 } },
-- no name list, so the game gives the direction first, then his name
```

> **Experience is `exp` times `level`.** `level = 10, exp = 225` pays 2250. Writing the 2250 you
> want into `exp` would have paid 22,500.

- **The macana** is a name for an attack. He has no `weapon`, so there's nothing to drop.
- **`followpct = 0`** keeps him in his shrine. If he followed the runner, running wouldn't work.
- **`regenhrs = 1`** also decides something in another pack: the Kensei's Finishing Stroke spares
  monsters that take 2 hours or more. He's a small boss, and it may kill him.

A full chain averages 65 over five rounds, spread over the group. That's about 13 a round on top
of his 19 with the macana when both swings land.

## 12. The head

He carries his head a quarter of the time: `items = { { item = HEAD, pct = 25 } }`. TURN IN HEAD
to Captain Janus pays 5000 experience and 250 gold the first time, then 500 and 50:

```lua
--- Hands Janus one head from p, who is with him in the tent.
function M.turn_in(p)
    if p:take(M.HEAD, 1) == 0 then
        p:tell('"I don\'t see a head," Janus says. "Not a spare one, at least."')
        return
    end
    take_bounty(p)
    local data = quests.data(p, M.KEY) or {}
    local pay = (data.turned_in or 0) == 0 and M.FIRST or M.AGAIN
    -- counted before it's paid
    data.turned_in = (data.turned_in or 0) + 1
    quests.set_data(p, M.KEY, data)
    p:tell("You hand Captain Janus the orc war-shaman's head.")
    p:say_room(p.name .. " hands Captain Janus the orc war-shaman's head.")
    if pay == M.FIRST then
        p:tell('Janus looks it in the eye for a while. "That\'s the one. Good work, citizen."')
    else
        p:tell('"Another? They don\'t run short of them," Janus says.')
    end
    if p:give { gold = pay.gold } == 'floor' then
        p:tell('Janus counts out ' .. pay.gold .. ' gold. You can\'t carry it all, and the rest '
            .. 'falls at your feet.', 'yellow')
    else
        p:tell('Janus counts out ' .. pay.gold .. ' gold and hands it over.', 'yellow')
    end
    p:add_exp(pay.exp)
end
```

- **The count is kept in the quest tracker's data** for that player and quest, so it lasts. See
  [Tracking a quest](quests.md).
- **It's written down before anything is paid.** If something failed halfway, the player would
  lose a reward a sysop can give back, rather than find one they can collect forever.
- **One command, two jobs.** TURN IN already belonged to the emblems, so `janus_emblems.lua` hands
  HEAD over to this file.

## 13. Testing a fight

The tests are in `zones/old_trade_road/tests/shrine.rs`. Four habits made them worth having.

**Turn the clock by hand.** Firing `round_tick` plays one round of the mechanic and nothing else.
Nobody swings, so every hit point lost is the bolt's:

```rust
fn round_hurts(w: &mut World, ids: &[SessionId]) -> Vec<(SessionId, i16)> {
    heal(w, ids);          // everybody to 500
    round(w);              // round_tick, then the room hooks it queued
    // ... who isn't at 500 any more, and by how much
}
```

**Check the rule, many times.** Who's struck and how hard is random, so one chain proves little.
The main test plays 300 chains with four players. Every round has exactly one player hurt, never
the last one, always within that hit's range. At the end, each hit's highest damage must be
exactly 14, 16, 18, 20 and 22, which is what proves that it grows.

**Then let the game run it.** `a_fight_run_by_the_games_own_rounds` puts four players in the
room, has them do nothing, and runs 40 real combat rounds. It would notice if the fight only ever
started because a test started it.

**Break it on purpose.** Change `M.GROWS * chain.hits` to `0`, or take out the `'death'` check,
and run the tests. If they still pass, a rule isn't tested. That found two gaps here: nothing had
checked that a spell cast at him mid-fight doesn't call more guards, or that the poison ever ran
out.

## 14. Making your own

Most of this file isn't about lightning. For another mechanic that moves or lasts:

| To make | Change |
|---|---|
| a plague that spreads to everyone near | `leap` charges every target, and the chain holds a list |
| a curse you *want* to pass on | nothing leaps until the holder types a word (`sm.command`) |
| a bolt that must be carried somewhere | in `leap`, compare `chain.room` with the room that ends it |
| a gentler or harsher fight | the constants at the top of the file, and nothing else |

And the five things to settle before writing any of them:

1. What holds the state, and what only shows it?
2. What's the clock, and does it run where the players are?
3. What if the target walks out, dies, is cured or logs out? Those are four different answers.
4. What if there's nobody to pick?
5. What ends it, and does everything get cleaned up when it does?

## 15. Trying it

Go to the end of the Old Trade Road, northwest into the sinkhole, light a torch and GO HOLE. The
shrine is one room north. Bring friends, and when your skin starts to crackle, run south. Alone.
