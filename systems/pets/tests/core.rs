//! The pets pack (pets/pets.lua) on the combat_flow fixture: adopting a pet, its level and
//! the bonus for a weaker pet, one pet at a time, keeping it across a logoff, and losing it.

use crate::combat_flow::{ARENA, KOBOLD, RAT, kang, lines, spawn, world};
use silvermere_engine::combat::attack::monster_round_on_monster;

use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::monsters::owned;
use silvermere_engine::{SessionId, World};
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::ActiveMonsterId;

pub const PACK: &str = include_str!("../pack.toml");
pub const PETS: &str = include_str!("../pets.lua");

/// A loose script that reaches the pack the way another pack would.
const DRIVER: &str = "
local pets = sm.require('packs.pets.pets')
sm.on('adopt', function(p, m) return pets.adopt(p, m) end)
sm.on('level', function(p, m) return pets.level_of(m) end)
sm.on('record', function(p)
  local r = pets.record(p)
  if r == nil then return false end
  return { r.monster, r.hp, r.maxhp, r.kills, r.since, r.name or '' }
end)
sm.on('name_it', function(p, m)
  pets.update(p, function(r) r.name = 'Fang' end)
  m:set_display_name('Fang')
end)
sm.on('set_on_pet', function(p, m) return m:attack(pets.pet_of(p)) end)
";

/// The fixture world with the pack (its manifest `pack`) and the driver running.
pub fn with_pack(pack: &str, extra: &[(&str, &str)]) -> World {
    let mut w = world();
    let mut sources = vec![
        ("packs/pets/pack.toml".to_string(), pack.to_string()),
        ("packs/pets/pets.lua".to_string(), PETS.to_string()),
        ("zz_driver.lua".to_string(), DRIVER.to_string()),
    ];
    sources.extend(extra.iter().map(|(p, t)| (p.to_string(), t.to_string())));
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    lua::start(&mut w).expect("the pets pack starts");
    w
}

/// Fires `event` with the player and the monster; the first hook's answer.
pub fn call(w: &mut World, event: &str, p: SessionId, m: ActiveMonsterId) -> Value {
    lua::fire(w, event, Tier::Event, |h, lua| {
        (h.player(p)?, h.monster(m)?).into_lua_multi(lua)
    })
    .into_iter()
    .next()
    .unwrap_or(Value::Nil)
}

/// A level `level` player and a giant rat worth `exp`, with `maxhp` hit points.
pub fn owner_and_rat(
    w: &mut World,
    level: u16,
    exp: i32,
    maxhp: i16,
) -> (SessionId, ActiveMonsterId) {
    let p = kang(w, "Devin", MessageLevel::High);
    w.session_mut(p).unwrap().character.as_mut().unwrap().level = level;
    let k = w.monsters.get_mut(&RAT).unwrap();
    (k.exp, k.maxhp) = (exp, maxhp);
    let rat = spawn(w, RAT, ARENA, 1);
    lines(w, p);
    (p, rat)
}

fn set_level(w: &mut World, p: SessionId, level: u16) {
    let c = w.session_mut(p).unwrap().character.as_mut().unwrap();
    let old = c.level;
    c.level = level;
    lua::on_level_changed(w, p, old, level);
}

fn hp(w: &World, m: ActiveMonsterId) -> (i16, i16) {
    let m = w.active_monsters.peek(m).unwrap();
    (m.hp, m.maxhp)
}

fn record(
    w: &mut World,
    p: SessionId,
    m: ActiveMonsterId,
) -> Option<(i64, i64, i64, i64, i64, String)> {
    match call(w, "record", p, m) {
        Value::Table(t) => Some((
            t.get(1).unwrap(),
            t.get(2).unwrap(),
            t.get(3).unwrap(),
            t.get(4).unwrap(),
            t.get(5).unwrap(),
            t.get(6).unwrap(),
        )),
        _ => None,
    }
}

#[test]
fn a_pets_level_comes_from_its_experience() {
    let mut w = with_pack(PACK, &[]);
    let (p, rat) = owner_and_rat(&mut w, 1, 9, 20);
    for (exp, level) in [
        (9, 1),
        (15, 2),
        (17, 2),
        (350, 18),
        (724, 21),
        (725, 25),
        (5000, 32),
    ] {
        w.monsters.get_mut(&RAT).unwrap().exp = exp;
        assert_eq!(
            call(&mut w, "level", p, rat),
            Value::Integer(level),
            "exp {exp}"
        );
    }
    lua::stop();
}

#[test]
fn an_adopted_pet_is_kept_and_a_weaker_one_gets_a_bonus() {
    let mut w = with_pack(PACK, &[]);
    let (p, rat) = owner_and_rat(&mut w, 5, 9, 20);
    assert_eq!(call(&mut w, "adopt", p, rat), Value::Boolean(true));
    assert_eq!(owned::owner_session(&w, rat), Some(p));
    assert_eq!(
        record(&mut w, p, rat),
        Some((1, 20, 20, 0, 5, String::new()))
    );
    // four levels below its owner: +16% hit points
    assert_eq!(hp(&w, rat), (23, 23));
    // the bonus follows the owner's level, up to the cap of ten levels (+40%)
    set_level(&mut w, p, 30);
    assert_eq!(hp(&w, rat), (28, 28));
    // at the pet's level there's none
    set_level(&mut w, p, 1);
    assert_eq!(hp(&w, rat), (20, 20));
    lua::stop();
}

#[test]
fn the_bonus_numbers_are_the_packs_settings() {
    let pack = PACK.replace("per_level_pct = 4 ", "per_level_pct = 10 ");
    assert_ne!(pack, PACK, "the setting is in pack.toml");
    let mut w = with_pack(&pack, &[]);
    let (p, rat) = owner_and_rat(&mut w, 3, 9, 20);
    call(&mut w, "adopt", p, rat);
    // two levels at 10% each
    assert_eq!(hp(&w, rat), (24, 24));
    lua::stop();
}

#[test]
fn bad_settings_stop_the_pack() {
    let pack = PACK.replace("{ exp = 15, level = 2 }", "{ exp = 0, level = 2 }");
    let mut w = world();
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: vec![
            ("packs/pets/pack.toml".into(), pack),
            ("packs/pets/pets.lua".into(), PETS.into()),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
    let e = lua::start(&mut w).unwrap_err();
    assert!(e.contains("settings.levels row 2"), "{e}");
}

#[test]
fn one_pet_at_a_time() {
    let mut w = with_pack(PACK, &[]);
    let (p, first) = owner_and_rat(&mut w, 1, 9, 20);
    let second = spawn(&mut w, RAT, ARENA, 2);
    call(&mut w, "adopt", p, first);
    lines(&mut w, p);
    assert_eq!(call(&mut w, "adopt", p, second), Value::Boolean(true));
    assert!(lines(&mut w, p).contains(&"Your pet giant rat leaves you.".to_string()));
    assert!(
        w.active_monsters.peek(first).is_none(),
        "the old pet is gone"
    );
    assert_eq!(owned::owned_by(&w, p), vec![second]);
    // someone's pet can't be adopted, not even again by its owner
    assert_eq!(call(&mut w, "adopt", p, second), Value::Boolean(false));
    let other = kang(&mut w, "Bors", MessageLevel::High);
    assert_eq!(call(&mut w, "adopt", other, second), Value::Boolean(false));
    lua::stop();
}

#[test]
fn a_pet_leaves_at_logoff_and_comes_back_at_login() {
    let mut w = with_pack(PACK, &[]);
    let (p, rat) = owner_and_rat(&mut w, 5, 9, 20);
    call(&mut w, "adopt", p, rat);
    call(&mut w, "name_it", p, rat);
    // hurt to about half: 12 of 23 with its bonus
    w.active_monsters.peek_mut(rat).unwrap().hp = 12;
    // logoff: the logout hook, then the engine takes the player's monsters out
    lua::on_logout(&mut w, p);
    owned::despawn_all_of(&mut w, "DEVIN");
    assert!(w.active_monsters.peek(rat).is_none());
    assert!(owned::owned_by(&w, p).is_empty());
    // kept without its bonus: 12 of 23 is 10 of 20
    assert_eq!(record(&mut w, p, rat).map(|r| r.1), Some(10));
    // back at login, named, with its bonus and the same share of its hit points
    lua::on_login(&mut w, p);
    let back = owned::owned_by(&w, p);
    assert_eq!(back.len(), 1);
    let m = w.active_monsters.peek(back[0]).unwrap();
    assert_eq!((m.name.as_str(), m.hp, m.maxhp), ("Fang", 11, 23));
    lua::stop();
}

#[test]
fn a_pet_that_dies_is_gone_for_good() {
    let mut w = with_pack(PACK, &[]);
    let (p, rat) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, rat);
    lines(&mut w, p);
    // a kobold set on it fights it to the death
    let kobold = spawn(&mut w, KOBOLD, ARENA, 2);
    assert_eq!(call(&mut w, "set_on_pet", p, kobold), Value::Boolean(true));
    for _ in 0..200 {
        if w.active_monsters.peek(rat).is_none() {
            break;
        }
        w.active_monsters.peek_mut(kobold).unwrap().energy = 10_000;
        monster_round_on_monster(&mut w, kobold, rat);
    }
    let told = lines(&mut w, p);
    assert!(
        told.contains(&"Your pet giant rat has died.".to_string()),
        "{told:?} alive {}",
        w.active_monsters.peek(rat).is_some()
    );
    assert!(w.active_monsters.peek(rat).is_none());
    assert_eq!(record(&mut w, p, rat), None);
    // nothing comes back at the next login
    lua::on_login(&mut w, p);
    assert!(owned::owned_by(&w, p).is_empty());
    lua::stop();
}

#[test]
fn a_pet_leaves_when_its_owner_dies() {
    let mut w = with_pack(PACK, &[]);
    let (p, rat) = owner_and_rat(&mut w, 1, 9, 20);
    call(&mut w, "adopt", p, rat);
    lines(&mut w, p);
    lua::on_owner_died(&mut w, p, &[rat]);
    assert!(lines(&mut w, p).contains(&"Your pet giant rat leaves you.".to_string()));
    assert!(w.active_monsters.peek(rat).is_none());
    assert_eq!(record(&mut w, p, rat), None);
    lua::stop();
}
