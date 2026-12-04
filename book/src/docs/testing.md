# Testing a pack

Every pack in this repository is tested, and every change runs the tests in CI. The tests run each pack's scripts inside silvermere-lua's real engine, against small worlds built in code. They need no stock game files.

```bash
cargo test                 # every pack
cargo test warden_         # one pack's tests
```

## How the tests are laid out

- **Each pack keeps its tests** in its own `tests/` folder.
- **One test binary** (`tests/packs.rs`) includes them all. A new test file is added to its list:

  ```rust
  #[path = "../invisibility/tests/spells.rs"]
  mod invis_spells;
  ```

- **`Cargo.toml` pins silvermere-lua's crates** (engine, rules, script, testkit, types) to one branch. `Cargo.lock` pins the commit.

## A test world

A pack's tests usually share a `world.rs` that builds the world they play in. It has four steps:

1. Start from one of silvermere-lua's fixture worlds (`silvermere_testkit::fixtures`), such as the combat fixture with its arena, its rats and a player.
2. Add stand-ins for the stock records the pack copies or changes. If a pack's spell is `like = 129` (blur), the test world needs a spell 129.
3. Give the world the pack's files as a `ScriptSetup`: `pack.toml` and each `.lua`, under `packs/<name>/`, read with `include_str!` so a test always runs the pack as it is.
4. Run `lua::define_into_world` (the definitions) and `lua::start` (the hooks).

```rust
pub const PACK: &str = include_str!("../pack.toml");
pub const SCRIPT: &str = include_str!("../invisibility.lua");

pub fn world_with(pack: &str) -> World {
    let mut w = combat_world();
    // ...stand-ins for blur (129), its scroll and the spell shops...
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/invisibility/pack.toml".into(), pack.into()),
            ("packs/invisibility/invisibility.lua".into(), SCRIPT.into()),
        ],
        ..
    }));
    lua::define_into_world(&mut w).expect("the definitions apply");
    lua::start(&mut w).expect("the pack starts");
    w
}
```

Taking the manifest as an argument lets a test change a setting: `world_with(&PACK.replace("draw = 25", "draw = 40"))`.

## What a test does

A test plays the game: it types commands as a player and reads what the player was told. It can also call the engine's own functions and read the world directly.

```rust
#[test]
fn a_mage_fades_from_view() {
    let mut w = world_with(PACK);
    let mage = caster(&mut w, "Ysolde", MAGE);
    energy_round(&mut w, mage);
    let said = run(&mut w, mage, "cast invi");
    assert!(said.contains(&"You fade from view.".to_string()));
    lua::stop();
}
```

- **The world's random numbers are seeded,** so the same test rolls the same way every run. Lua's `math.random` uses the same generator.
- **`lua::stop()`** at the end of each test shuts the pack's VM down.
- **Odds are tested in two ways:**
  - Pin the roll by building a case where it can only go one way (a 100% proc, a cast at full strength).
  - Or count the outcomes over many trials and check the share falls in a band.

## Mutation checks

A passing test only shows something if it would fail when the code is wrong. So each pack's tests are checked by breaking the script on purpose: dropping a line, flipping a sign, changing a number, ignoring a setting. Then the tests are run again. Every such break (a *mutant*) should fail a test. One that survives shows a case no test covers, so a test is added for it.
