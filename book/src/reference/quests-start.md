<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# `quests.start`

Puts a player on one of your quests, so its kills start counting.

```lua
quests.start(p, key)
```

**Tier:** Action. Not while packs load: every quest has to be defined first.

## Example

### A giver who asks once

```lua
local tracker = sm.require('packs.quest_tracker.tracker')
local quests = tracker.for_pack('example')
local RAT = sm.id.monster('practice:rat')

quests.define{
  key = 'rats', name = 'Rat catcher', description = 'Kill two rats.',
  objectives = {
    { id = 'rats', kind = 'kill', count = 2, monsters = { RAT }, text = 'Rats killed' },
  },
}

sm.command{ word = 'volunteer', run = function(p)
  if quests.start(p, 'rats') then
    p:tell('"Two rats," says the groom. "Bring me two."')
  else
    p:tell('"You have your orders," says the groom.')
  end
end }
```

What Ann sees:

```text
> volunteer
"Two rats," says the groom. "Bring me two."
> volunteer
"You have your orders," says the groom.
> quests
Your quests:
  Rat catcher
    Rats killed: 0/2
```

<details>
<summary>Line by line</summary>

- `tracker.for_pack('example')` is your pack's name, as its `pack.toml` has it.
- `quests.define{ ... }` runs while the pack loads. `quests.start` can't: it's called from the command, in play.
- `if quests.start(p, 'rats')` is `true` the first time and `false` after.
- `quests` is the tracker's own command, which lists what a player is on.

</details>

## Parameters

- **`p`** (`Player`): The player.
- **`key`** (`string`): The quest's `key`, as you defined it.

## Return value

`started` (`boolean`): `true` when they're now on it, `false` when they've started or finished it before.

## How it works

- **It says nothing to the player.** Your pack tells them what the quest is.
- **Once only.** A quest that's been started, or finished, can't be started again: it returns `false` and changes nothing.
- **Kills from before it don't count.** Each objective starts at 0.
- **It's saved with the character,** in the tracker's own tables.

## Common mistakes

### Greeting them as new without looking

Check the result, as the example does. A giver who ignores it hands out the same quest every time they're asked, though the tracker only took the first.

### Calling it while the pack loads

The load stops, with an error about `script_tier` that doesn't say why. Call it from a hook or a command.

### Asking for another pack's quest

`quests` belongs to the pack named in `tracker.for_pack`, and only knows that pack's quests.

## Errors

Each stops the script at the line that made the call.

| Call | Error |
|---|---|
| `quests.start(nil, 'rats')` | `quest_tracker: start: the player comes first` |
| `quests.start({ id = 1 }, 'rats')` | `runtime error: `script_tier` needs the world, which isn't reachable here` |

## See also

`quests.define`, `quests.state`, `quests.done`, `quests.finish`
