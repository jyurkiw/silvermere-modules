//! Installed, the pack lets a spell that raises a stat be cast again while it's still on: its
//! time starts over, the stat stays what one cast gives, and it goes when the spell ends.

use std::sync::Arc;

use silvermere_engine::World;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::spells::active::tick_player_spells;
use silvermere_script::IdLock;

use crate::casting::{druid, energy_round, plr, run, world};

const PACK: &str = include_str!("../pack.toml");
const SCRIPT: &str = include_str!("../renew_buffs.lua");

/// A pack with a spell of its own that only raises Strength.
const BRAWN: &str = "
    sm.define.spell{
      id = 'brawn', like = sm.stock.spell('starlight'), name = 'brawn', short = 'brawn',
      duration = 5, mana = 2, minval = 4, maxval = 4,
      abilities = { { name = 'Strength' } },
    }";

fn with(pack: bool) -> World {
    let mut w = world();
    let mut sources = vec![("packs/brawn/brawn.lua".to_string(), BRAWN.to_string())];
    if pack {
        sources.push(("packs/renew_buffs/pack.toml".into(), PACK.into()));
        sources.push(("packs/renew_buffs/renew_buffs.lua".into(), SCRIPT.into()));
    }
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w).expect("the definitions apply");
    lua::start(&mut w).expect("scripts start");
    w
}

/// Casts it, casts it again three rounds later, and lets it end: the rounds left after the
/// second cast, and the Strength over the druid's own after each step.
fn twice(pack: bool) -> (i16, [i32; 3]) {
    let mut w = with(pack);
    let brawn = *(w.spells.iter())
        .find(|(_, s)| s.shortnm == "brawn")
        .expect("the spell")
        .0;
    let id = druid(&mut w, "Thornwyn", 1);
    let p = plr(&mut w, id);
    p.spellbook[3] = brawn;
    p.spellcast = 200;
    p.mana = 20;
    let own = i32::from(p.str);
    let over = |w: &mut World| i32::from(plr(w, id).str) - own;
    run(&mut w, id, "cast brawn");
    let first = over(&mut w);
    for _ in 0..3 {
        tick_player_spells(&mut w, id);
    }
    energy_round(&mut w, id);
    plr(&mut w, id).delay = 0;
    run(&mut w, id, "cast brawn");
    let second = over(&mut w);
    let p = plr(&mut w, id);
    let slot = p.spells.iter().position(|&s| s == brawn).expect("still on");
    let left = p.spellrnds[slot];
    for _ in 0..5 {
        tick_player_spells(&mut w, id);
    }
    let after = over(&mut w);
    lua::stop();
    (left, [first, second, after])
}

#[test]
fn a_stat_buff_is_renewed_and_never_adds_up() {
    assert_eq!(twice(true), (5, [4, 4, 0]));
}

#[test]
fn without_the_pack_the_second_cast_fails() {
    assert_eq!(twice(false), (2, [4, 4, 0]));
}
