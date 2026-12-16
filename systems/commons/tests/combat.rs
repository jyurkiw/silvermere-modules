//! commons.combat: lucky crits and sure blows on the roll hooks, for the rounds' blows and
//! a script's extra blows.

use std::sync::Arc;

use crate::combat_flow::{ARENA, RAT, kang, lines, round, spawn, world};
use crate::commons::{USER_PACK, sources};

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::ActiveMonsterId;

/// The arena, seeded, with commons and the user pack's `script`; Kasimir and a rat that
/// can't die.
fn arena(script: &str) -> Result<(World, SessionId, ActiveMonsterId), String> {
    let mut w = world();
    w.rng = SeededRng::new(5);
    let mut src = sources();
    src.push(("packs/user/pack.toml".to_string(), USER_PACK.to_string()));
    src.push(("packs/user/user.lua".to_string(), script.to_string()));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: src,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::define_into_world(&mut w)?;
    lua::start(&mut w)?;
    let k = kang(&mut w, "Kasimir", MessageLevel::High);
    let rat = spawn(&mut w, RAT, ARENA, 1);
    sturdy(&mut w, rat);
    Ok((w, k, rat))
}

fn sturdy(w: &mut World, rat: ActiveMonsterId) {
    if let Some(m) = w.active_monsters.peek_mut(rat) {
        (m.hp, m.maxhp, m.dr) = (30_000, 30_000, 0);
    }
}

fn global<T: silvermere_script::mlua::FromLua>(name: &str) -> T {
    lua::host().unwrap().global::<T>(name).unwrap()
}

/// `rounds` of Kasimir's on the rat: the stream's draws, the damage the rat took and
/// Kasimir's lines.
fn fight(w: &mut World, k: SessionId, rat: ActiveMonsterId, rounds: usize) -> (u64, i64, usize) {
    let mut taken = 0i64;
    let mut said = 0;
    for _ in 0..rounds {
        round(w, k, rat);
        taken += 30_000 - i64::from(w.active_monsters.peek(rat).unwrap().hp);
        sturdy(w, rat);
        said += lines(w, k).len();
    }
    (w.rng.draws(), taken, said)
}

const HEAD: &str = "local combat = sm.require('packs.commons.commons').combat\n";

/// Kasimir's critical damage over 40 rounds, every hit a critical, `rolls` rolls of each.
fn crit_damage(rolls: &str) -> i64 {
    let (mut w, k, rat) = arena(&format!(
        "{HEAD}
         CRITS = 0
         sm.on('crit_roll', function(a, d, r) if not a.kind_name then r.critical = true end end)
         sm.on('blow', function(a, d, b)
           if not a.kind_name and b.critical then CRITS = CRITS + b.damage end
         end)
         combat.lucky_crits(function(a, d, r) return {rolls} end)"
    ))
    .unwrap();
    fight(&mut w, k, rat, 40);
    let total = global::<i64>("CRITS");
    lua::stop();
    total
}

#[test]
fn lucky_crits_keep_the_best_of_their_rolls() {
    let one = crit_damage("nil");
    let three = crit_damage("3");
    assert!(
        one > 0 && three > one * 11 / 10,
        "one roll {one}, three {three}"
    );
    // more than the most are the most
    assert_eq!(crit_damage("50"), crit_damage("5"));
}

// Answers that leave a blow alone (nil, or lucky crits with no critical to roll again)
// leave the fight roll for roll as it was. Crits are held off in both fights, so a lucky
// answer has nothing to do.
#[test]
fn answers_that_leave_the_blows_alone_leave_the_fight_alone() {
    const NO_CRITS: &str = "sm.on('crit_roll', function(a, d, r) r.critical = false end)\n";
    let run = |script: &str| {
        let (mut w, k, rat) = arena(&format!("{HEAD}{NO_CRITS}{script}")).unwrap();
        let out = fight(&mut w, k, rat, 6);
        lua::stop();
        out
    };
    let alone = run("");
    let answered = run("combat.lucky_crits(function() return 5 end)
         combat.sure_blows(function() return nil end)");
    assert_eq!(answered, alone);
    assert!(alone.1 > 0, "the fight was fought");
}

#[test]
fn sure_blows_land_at_their_chance_and_are_never_dodged() {
    // a dodge the test forces, which a sure blow overrides
    let (mut w, k, rat) = arena(&format!(
        "{HEAD}
         sm.on('dodge_roll', function(a, d, r) r.dodged = true end)
         combat.sure_blows(function(a, d, r) if not a.kind_name then return 100 end end)"
    ))
    .unwrap();
    let (_, taken, _) = fight(&mut w, k, rat, 6);
    assert!(taken > 0, "every blow landed and none was dodged");
    lua::stop();
    let (mut w, k, rat) = arena(&format!(
        "{HEAD} combat.sure_blows(function(a, d, r) if not a.kind_name then return 0 end end)"
    ))
    .unwrap();
    assert_eq!(fight(&mut w, k, rat, 6).1, 0, "a chance of 0 never lands");
    lua::stop();
}

/// What an extra blow with `opts` did, `n` times: outcomes and criticals.
fn extra(script: &str, opts: &str, n: usize) -> Vec<(String, bool)> {
    let (mut w, k, rat) = arena(&format!(
        "{HEAD}
         {script}
         sm.on('strike', function(p, m)
           local b = combat.extra_blow(p, {{ target = m, {opts} }})
           return {{ b.outcome, b.critical }}
         end)"
    ))
    .unwrap();
    let mut out = vec![];
    for _ in 0..n {
        sturdy(&mut w, rat);
        let r = lua::fire(&mut w, "strike", Tier::Action, |h, lua| {
            (h.player(k)?, h.monster(rat)?).into_lua_multi(lua)
        });
        let Value::Table(t) = &r[0] else {
            panic!("{r:?}")
        };
        out.push((t.get(1).unwrap(), t.get(2).unwrap()));
    }
    lua::stop();
    out
}

#[test]
fn a_sure_extra_blow_lands_and_a_lucky_one_rolls_again() {
    let sure = extra("combat.use()", "hit_chance = 100", 100);
    assert!(
        sure.iter().all(|(o, _)| o == "hit" || o == "nodamage"),
        "{sure:?}"
    );
    let never = extra("combat.use()", "hit_chance = 0", 100);
    assert!(never.iter().all(|(o, _)| o == "miss"), "{never:?}");
    // an extra blow's ask is its own: the round's blows aren't sure
    let (mut w, k, rat) = arena(&format!(
        "{HEAD} combat.use()
         sm.on('hit_roll', function(a, d, r) if not r.extra then r.hit = false end end)"
    ))
    .unwrap();
    assert_eq!(fight(&mut w, k, rat, 4).1, 0);
    lua::stop();
}

#[test]
fn bad_asks_are_errors() {
    let (mut w, k, rat) = arena(&format!(
        "{HEAD}
         sm.on('bad', function(p, m)
           return {{
             pcall(combat.extra_blow, p, {{ target = m, hit_chance = 101 }}),
             pcall(combat.extra_blow, p, {{ target = m, crit_rolls = 6 }}),
             pcall(combat.extra_blow, p, {{ target = m, hit_chance = 50 }}),
             (pcall(combat.lucky_crits, function() end)),
           }}
         end)"
    ))
    .unwrap();
    let r = lua::fire(&mut w, "bad", Tier::Action, |h, lua| {
        (h.player(k)?, h.monster(rat)?).into_lua_multi(lua)
    });
    let Value::Table(t) = &r[0] else {
        panic!("{r:?}")
    };
    // out of range twice; a sure blow without use() at load; registering after load
    for i in 1..=4 {
        assert!(!t.get::<bool>(i).unwrap(), "ask {i} was let through");
    }
    lua::stop();
}
