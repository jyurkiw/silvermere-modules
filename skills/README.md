# Skills for developing silvermere-modules packs

Agent skills (Claude Code's `SKILL.md` format) for working in this repository. Each one is a
workflow with the rules and traps learned from building the packs here. They point at the
book (`book/src/`) and silvermere-lua's `docs/scripting.md` for the reference, rather than
repeating it.

| Skill | Use it when |
|---|---|
| [silvermere-class-design](silvermere-class-design/SKILL.md) | Turning rough class ideas into a `design/<class>.md` doc, balancing new gear against the stock items |
| [silvermere-class-pack](silvermere-class-pack/SKILL.md) | Building a class pack: the class record, help topic, gear rules, commands and powers |
| [silvermere-items-shops](silvermere-items-shops/SKILL.md) | New items, tags on stock items, shops, limited items, treasure text blocks |
| [silvermere-rooms-zones](silvermere-rooms-zones/SKILL.md) | New rooms and maps, changes to stock rooms, exits, spawns, room hooks |
| [silvermere-monsters](silvermere-monsters/SKILL.md) | Monsters: stats, attacks, drops, groups, spells, hit spells and Lua-decided effects (poison) |
| [silvermere-combat-scripting](silvermere-combat-scripting/SKILL.md) | Tactics, maneuvers, cooldowns, changing blows and casts (players' and monsters'), damaging players, who monsters pick, pets |
| [silvermere-quests](silvermere-quests/SKILL.md) | A quest pack: quests and objectives on the quest tracker, a giver's start and hand-in, kill credit |
| [silvermere-pack-testing](silvermere-pack-testing/SKILL.md) | Writing a pack's tests and the mutation checks, and running the checks CI runs |
| [silvermere-engine-hook](silvermere-engine-hook/SKILL.md) | A pack needs something the Lua API doesn't have: a hook or field in silvermere-lua |
| [silvermere-pack-pr](silvermere-pack-pr/SKILL.md) | Shipping a change: branch, version, README, book, commit and pull request |

## Using them

Claude Code loads skills from `.claude/skills/` in a project (or `~/.claude/skills/`). To use
these in this repository, link or copy the folders there:

```powershell
New-Item -ItemType Directory -Force .claude | Out-Null
New-Item -ItemType Junction -Path .claude\skills -Target (Resolve-Path skills)
```

Each skill's `description` says when it applies, so the agent picks it up from the task.

## The rules every skill shares

- **Where a pack goes:** one of `abilities/`, `classes/`, `items/`, `monsters/`, `quests/`,
  `races/`, `systems/`, `tools/` or `zones/`, by what it's mainly for (the README's Layout section). Pack
  names use underscores, and every `depends` entry gives its `source`.
- **Behaviour changes are a hook plus Lua.** If a pack needs the game to do something new,
  the engine (silvermere-lua) gets a general hook or API field, and the rule itself is Lua in
  a pack. Never hard-code a class rule in the engine.
- **No stock game text in the repositories.** Never copy stock room, item, monster or help text
  into a pack, a doc or a test. Write new text, and change only the fields a pack needs.
- **Shared helpers go in commons.** A helper more than one pack could use (a spawn list, a
  walk, a list layout) goes in `systems/commons` as `commons.<area>`, with its own tests, and
  the pack that first needs it lists `commons` in `depends`. Packs then call it rather than
  each writing their own. Raise `commons.VERSION` only for a change that breaks callers.
- **Build modules with the builders, not longhand.** Rooms go through `commons.rooms`, monsters
  through `commons.monsters` (`systems/commons/README.md`), each given the pack's name as
  `pack`. Where no builder fits, add one to commons. The book's monster tutorial writes a
  monster out in full only to teach the structure.
- **One monster a file.** A pack's monsters each go in `monsters/<id>.lua`, which returns the
  builder's answer (the monster's number). The pack's main file loads them with
  `sm.require('packs.<pack>.monsters.<id>')`, never plain `require` (the server has none).
  The loader runs every `.lua` in the pack anyway, and shares `sm.require`'s cache, so each
  file still runs once.
- **The stock database is read-only.** `E:/Repos/silvermere-lua/data/silvermere.db` is
  opened with `?mode=ro` for looking things up, and never committed.
- **Small pull requests,** each tested, with a mutation check of the new tests.
- **Never push a tag,** and never push to `jnfisher/silvermere`.
