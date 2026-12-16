---
name: silvermere-pack-testing
description: Test a silvermere-modules pack — Rust tests that run the pack's Lua in silvermere-lua's real engine against fixture worlds, registering them in tests/packs.rs, testing odds, mutation-checking the tests, and running the checks CI runs (fmt, clippy, test). Use when adding or changing any pack code, when a pack test fails, or before pushing.
---

# Testing a pack

Read first: `book/src/docs/testing.md`. Look at a pack whose shape matches yours:
`classes/war_mage/tests/` (definitions + engine), `classes/armsman/tests/engine.rs` (combat),
`items/armsman_weapons/tests/definitions.rs` (items), `zones/old_trade_road/tests/road.rs` (rooms),
`zones/newhaven_arena/tests/arena.rs` (room hooks), `tools/room_command/tests/room.rs` (a command).

## Layout

- Tests live in `<folder>/<pack>/tests/*.rs` (`classes/kensei/tests/`). Each file is added to
  `tests/packs.rs`, with its path from the repository's top:

  ```rust
  #[path = "../classes/kensei/tests/engine.rs"]
  mod kensei_engine;
  ```

  Prefix the module with the pack so `cargo test kensei_` runs just that pack.
- `tests/support.rs` has shared helpers (`help_format()`, `strip_ansi`, `screen_rows`).
- The fixtures come from `silvermere_testkit::fixtures` (`casting`, `combat`): small worlds built
  in code. **No stock game files** in tests: build stand-ins for every stock record the pack
  copies (`like = n`) or changes (`change = n`), with made-up text.

## A test world

1. Start from a fixture world.
2. Add the stand-ins.
3. Set `w.script_setup` to the pack's files, read with `include_str!` under
   `packs/<name>/...`, plus `support::help_format()` and any pack it depends on.
4. `lua::define_into_world(&mut w)` then `lua::start(&mut w)`.

Take the manifest as an argument so a test can change a setting:
`world_with(&PACK.replace("draw = 50", "draw = 40"))`. End each test with `lua::stop()`.

## What to test

- **Play it:** type commands as a player (`run(&mut w, id, "kick")`) and assert on what they
  were told; run rounds and read the world.
- **Every branch the player can hit:** each refusal line (level, cooldown, wrong gear,
  nothing to target), each setting, the other classes unaffected.
- **Odds:** pin the roll (a 100% chance, a setting of 0), or count over many seeded trials
  and assert a band. `math.random` uses the world's seeded generator.
- **Pure functions** on `M` in a bare VM (`support::vm()`), against the design doc's worked
  examples.

## Mutation checks

A passing test only counts if it would fail on wrong code. For each new rule, break the Lua on
purpose and run that pack's tests. Break it by dropping a line, flipping a comparison,
changing a number, or ignoring a setting. Every break must fail a test; add a test for any that
survives.

- **Back up the file and copy it back afterwards.** Never use `git checkout --` to undo a
  mutant: it also throws away uncommitted work in that file.
- Report the mutants tried and that each failed.

## The checks (what CI runs)

```bash
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
```

Also `mdbook build book` if you changed the book.

- `Cargo.toml` pins silvermere-lua's crates to a branch and `Cargo.lock` to a commit. A pack
  that needs an unmerged engine change pins that branch (`silvermere-engine-hook`).
- To test against a local silvermere-lua checkout, add the `[patch]` block from the README to
  `.cargo/config.toml` (not committed).
- Fixture-world names follow silvermere-lua's engine tests (`crate::casting`,
  `crate::combat_flow`), so a test moves between the repositories unchanged.

## Traps

- Rust raw strings holding Lua with `"#` need `r##"..."##`.
- `grep -c "--- FAILED"` reads the pattern as an option: use `grep -c -e "--- FAILED"`.
- A flaky failure in silvermere-lua's own CI is not yours. Rerun it and say so; don't hide it.
