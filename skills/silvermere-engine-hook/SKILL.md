---
name: silvermere-engine-hook
description: Add what a pack needs to silvermere-lua's engine — a new sm.on hook, a player/monster field, a command-word rule or an API method — as a general hook with the rule kept in Lua, then pin silvermere-modules to that branch until it merges. Use when a pack can't do something with the current Lua API, when a design doc lists an engine gap, or when a stock behaviour must change for one class.
---

# Adding an engine hook

**The rule:** the engine gets a general, reusable hook or field; the class's behaviour stays in
Lua in a pack. Never hard-code a class rule (an `if class == ...`) in the engine. Name hooks
for the moment they fire (`monster_choice`, `before_enter`), not for the pack that wants them.

## First, check it's really missing

Search silvermere-lua's `docs/scripting.md` (Hooks, The game API, Not covered yet) and
`crates/silvermere-engine/src/lua/`. Many needs already have an answer: `fighter` and `blow`
for blow numbers, `swing` to end a round, `sm.room.on` for rooms, `can_use` for gear.

## In silvermere-lua

1. **A branch off `main`**, named for the change (`scripts/sysop-commands`,
   `rooms/04-new-rooms`).
2. **Fire the hook** where the game makes the decision. Use the helpers in
   `crates/silvermere-engine/src/lua/` (`combat.rs`, `rooms.rs`, `commands.rs`, `mod.rs`):

   ```rust
   let answers = fire(world, "monster_choice", Tier::Blow, |h, lua| { /* build args, call h */ });
   ```

   - Pick the lowest tier that lets the hook do its job (Blow < Action < Event).
   - On hot paths, guard with `crate::lua::has_hooks("name")` so a world without the hook pays
     nothing.
   - With no hook registered, the game must behave exactly as stock.
3. **Fields and methods** on player and monster handles live in `lua/api.rs`. Gate anything
   that leaks state correctly: `p.target` only while that player's auto-combat runs, and
   `p.sysop` from the session flags.
4. **Tests** in `crates/silvermere-engine/tests/lua_*.rs`. They're one binary, so run them as
   `cargo test --test all lua_`. Cover the stock behaviour with no hook, and each return value.
5. **Docs:** the hook's row in `docs/scripting.md` (arguments, return, tier), and any new field.
6. **Checks:** `cargo fmt --all`, `cargo clippy --locked --workspace --all-targets -- -D
   warnings`, `cargo test --locked --workspace`. Use `CARGO_TARGET_DIR=target/alt` so you don't
   fight a running build. Don't commit the untracked `scripts/` or `silvermere-live.toml`.
7. **A PR** against `jyurkiw/silvermere-lua` (`gh pr create --repo jyurkiw/silvermere-lua`).
   Never push to `jnfisher/silvermere`, and never push a tag.

## In silvermere-modules

1. Point `Cargo.toml`'s five silvermere-lua crates at the branch, with a comment naming the
   PR and "back to `main` once it's merged". Run `cargo update -p silvermere-engine` (and the
   others) to move the lock.
2. Use the hook in the pack, with tests (`silvermere-pack-testing`).
3. The README row says "Needs silvermere-lua's PR #N". Add the hook to
   `book/src/docs/hooks.md` with the pack under "Used by". A new `sm` function or a `p:`/`m:`
   method gets an entry in `book/src/docs/api/` (`book/tests/reference.rs` fails on a missing
   `sm` or commons function).
4. **Merge order:** the silvermere-lua PR first. Then switch the pin back to `main`, update the
   lock, and merge the pack's PR.

## A good hook

- It takes handles and a small table the Lua may change in place (`a`, `d`, `b`, `c`), and a
  return value with one clear meaning (`false` refuses, a string replaces a line).
- It fires once per decision, in a stable order (registration order).
- Errors and budget stops skip it, and the game goes on as stock.
