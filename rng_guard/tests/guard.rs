//! RNG_guard: installed, the pack switches the scripts' own random stream on, so another
//! pack's draws leave the server's stream alone; its `seed` setting makes the stream repeat.

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SeededRng, World};
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_script::{IdLock, Tier};

pub const PACK: &str = include_str!("../pack.toml");
pub const SCRIPT: &str = include_str!("../rng_guard.lua");

/// Another pack's script, drawing from `math.random` in a hook.
const DICE: &str = "
    sm.on('roll', function()
      local out = {}
      for i = 1, 8 do out[i] = math.random(1, 1000) end
      return out
    end)";

/// The casting world with the server's stream seeded 3 and the dice pack running, beside
/// the RNG_guard pack (with `pack` as its pack.toml) when `pack` is given.
fn world(pack: Option<&str>) -> Result<World, String> {
    let mut w = crate::casting::world();
    w.rng = SeededRng::new(3);
    let mut sources = vec![];
    if let Some(pack) = pack {
        sources.push(("packs/rng_guard/pack.toml".to_string(), pack.to_string()));
        sources.push((
            "packs/rng_guard/rng_guard.lua".to_string(),
            SCRIPT.to_string(),
        ));
    }
    sources.push(("packs/dice/dice.lua".to_string(), DICE.to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w)?;
    lua::start(&mut w)?;
    Ok(w)
}

/// What the dice pack rolled.
fn roll(w: &mut World) -> Vec<i64> {
    let r = lua::fire(w, "roll", Tier::Action, |_, lua| ().into_lua_multi(lua));
    let Value::Table(t) = &r[0] else {
        panic!("{r:?}")
    };
    (1..=8).map(|i| t.get(i).unwrap()).collect()
}

fn seeded(seed: u64) -> String {
    PACK.replace("# seed = 1234", &format!("seed = {seed}"))
}

#[test]
fn without_the_pack_scripts_draw_from_the_servers_stream() {
    let mut w = world(None).unwrap();
    assert!(!lua::rng_guarded(&w));
    roll(&mut w);
    assert_eq!(w.rng.draws(), 8);
    lua::stop();
}

#[test]
fn the_pack_keeps_other_packs_off_the_servers_stream() {
    let mut w = world(Some(PACK)).unwrap();
    assert!(lua::rng_guarded(&w));
    roll(&mut w);
    assert_eq!(w.rng.draws(), 0, "the dice drew from the scripts' stream");
    lua::stop();
}

#[test]
fn a_seed_setting_makes_the_scripts_stream_repeat() {
    let mut a = world(Some(&seeded(42))).unwrap();
    let first = roll(&mut a);
    lua::stop();
    let mut b = world(Some(&seeded(42))).unwrap();
    assert_eq!(roll(&mut b), first);
    lua::stop();
    let mut c = world(Some(&seeded(43))).unwrap();
    assert_ne!(roll(&mut c), first, "another seed, other numbers");
    lua::stop();
    // the same generator as the server's: seed 42 for the scripts rolls as seed 42 for the
    // server would
    let mut d = world(None).unwrap();
    d.rng = SeededRng::new(42);
    assert_eq!(roll(&mut d), first);
    lua::stop();
}

#[test]
fn a_seed_that_isnt_a_whole_number_is_an_error() {
    let Err(err) = world(Some(&PACK.replace("# seed = 1234", "seed = 'four'"))) else {
        panic!("the pack refuses it");
    };
    assert!(err.contains("rng_guard: the seed setting"), "{err}");
    lua::stop();
}
