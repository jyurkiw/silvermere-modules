//! The Warden's TAME (warden/tame.lua) on the combat_flow fixture with the pets pack: who can
//! be tamed, the roll, the round it costs, and what success and failure do.

use crate::combat_flow::{
    ARENA, KOBOLD, QUARTERSTAFF, RAT, WITCHUNTER, kang, lines, raw, spawn, world,
};
use crate::pets_core::{PACK as PETS_PACK, PETS};
use crate::ranged_weapons_definitions::{self as ranged_weapons, RANGED};
use crate::warden_definitions::WARDEN;

use std::sync::Arc;

use silvermere_engine::combat::{AutoTarget, engage_autocombat, is_inside_autocombat};
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup};
use silvermere_engine::monsters::owned;
use silvermere_engine::{SessionId, World};
use silvermere_rules::combat::Move;
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_script::{IdLock, Tier};
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::{ActiveMonsterId, ClassNo, ItemNo};

pub const PACK: &str = include_str!("../pack.toml");
const TAME: &str = include_str!("../tame.lua");
const COMPANION: &str = include_str!("../companion.lua");

/// The pack's settings with every attempt succeeding.
fn always() -> String {
    PACK.replace("base_pct = 50", "base_pct = 100")
        .replace("max_pct = 90", "max_pct = 100")
}

/// The pack's settings with every attempt failing.
fn never() -> String {
    PACK.replace("base_pct = 50", "base_pct = 0")
        .replace("per_level_pct = 5", "per_level_pct = 0")
        .replace("max_pct = 90", "max_pct = 0")
}

/// The combat fixture with class 17, the stock missile weapons the Warden tags, and the
/// pets and Warden packs running (the Warden's manifest `pack`).
pub fn with_warden(pack: &str) -> World {
    with_warden_and(pack, &[])
}

/// [`with_warden`] with `extra` sources.
pub fn with_warden_and(pack: &str, extra: &[(&str, &str)]) -> World {
    let mut w = world();
    let mut cls = w.classes[&WITCHUNTER].clone();
    cls.number = ClassNo(17);
    cls.name = "Warden".into();
    w.classes.insert(cls.number, cls);
    for n in RANGED {
        let mut it = w.items[&QUARTERSTAFF].clone();
        it.number = ItemNo(n);
        w.items.insert(it.number, it);
    }
    let sources = [
        ("packs/pets/pack.toml", PETS_PACK),
        ("packs/pets/pets.lua", PETS),
        ("packs/warden/pack.toml", pack),
        (
            crate::support::HELP_FORMAT_PATH,
            crate::support::HELP_FORMAT,
        ),
        (ranged_weapons::PATH, ranged_weapons::SCRIPT),
        ("packs/warden/warden.lua", WARDEN),
        ("packs/warden/tame.lua", TAME),
        ("packs/warden/companion.lua", COMPANION),
    ];
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources: sources
            .iter()
            .chain(extra)
            .map(|(p, t)| (p.to_string(), t.to_string()))
            .collect(),
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::parse("class warden:warden = 17\n").unwrap(),
    }));
    lua::start(&mut w).expect("the Warden starts");
    // giant rats are level 1 (9 experience)
    w.monsters.get_mut(&RAT).unwrap().exp = 9;
    w
}

/// Devin, a Warden of `level`, and a wild giant rat.
pub fn warden_and_rat(w: &mut World, level: u16) -> (SessionId, ActiveMonsterId) {
    let p = kang(w, "Devin", MessageLevel::High);
    let c = w.session_mut(p).unwrap().character.as_mut().unwrap();
    c.class = ClassNo(17);
    c.level = level;
    let rat = spawn(w, RAT, ARENA, 1);
    lines(w, p);
    (p, rat)
}

pub fn said(w: &mut World, id: SessionId, line: &str) -> Vec<String> {
    execute_input(w, id, line, false);
    lines(w, id)
}

fn following(w: &World, m: ActiveMonsterId) -> String {
    w.active_monsters.peek(m).unwrap().following.clone()
}

#[test]
fn a_listed_beast_at_your_level_can_be_tamed() {
    let mut w = with_warden(&always());
    let (p, rat) = warden_and_rat(&mut w, 1);
    let bors = kang(&mut w, "Bors", MessageLevel::High);
    lines(&mut w, bors);
    // hurt: it becomes a pet at the hit points it had
    w.active_monsters.peek_mut(rat).unwrap().hp = 5;
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat accepts your friendship."]
    );
    assert_eq!(
        lines(&mut w, bors),
        ["The giant rat accepts Devin's friendship."]
    );
    assert_eq!(owned::owned_by(&w, p), [rat]);
    assert_eq!(w.active_monsters.peek(rat).unwrap().hp, 5);
    lua::stop();
}

#[test]
fn a_failed_attempt_angers_the_beast() {
    let mut w = with_warden(&never());
    let (p, rat) = warden_and_rat(&mut w, 1);
    assert_eq!(following(&w, rat), "");
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat snarls and attacks you!"]
    );
    assert!(owned::owned_by(&w, p).is_empty());
    assert_eq!(following(&w, rat), "Devin", "it goes for Devin");
    lua::stop();
}

#[test]
fn the_odds_rise_below_your_level_to_a_cap() {
    let mut w = with_warden_and(
        PACK,
        &[(
            "zz_chance.lua",
            "local T = sm.require('packs.warden.tame')
             sm.on('chance', function(l, m) return T.chance(l, m) or false end)",
        )],
    );
    let mut chance = |level: i64, mlevel: i64| -> Value {
        lua::fire(&mut w, "chance", Tier::Event, |_, lua| {
            (level, mlevel).into_lua_multi(lua)
        })
        .into_iter()
        .next()
        .unwrap_or(Value::Nil)
    };
    // 50% at your level, +5% a level below, at most 90%; above your level, none
    assert_eq!(chance(5, 5), Value::Integer(50));
    assert_eq!(chance(5, 4), Value::Integer(55));
    assert_eq!(chance(10, 3), Value::Integer(85));
    assert_eq!(chance(10, 1), Value::Integer(90));
    assert_eq!(chance(4, 5), Value::Boolean(false));
    lua::stop();
}

// Above your level, off the list, or never charmable: a red refusal that costs nothing and
// doesn't anger it.
#[test]
fn some_beasts_ignore_you_at_no_cost() {
    let mut w = with_warden(&always());
    let (p, rat) = warden_and_rat(&mut w, 1);
    let red = |w: &mut World, line: &str| {
        execute_input(w, p, line, false);
        raw(w, p)
    };
    // a level 3 rat
    w.monsters.get_mut(&RAT).unwrap().exp = 25;
    let out = red(&mut w, "tame rat");
    assert!(
        out.contains("\x1b[1;31mThe giant rat ignores your offer of friendship.\x1b[0;37;40m"),
        "{out:?}"
    );
    // a kobold isn't on the list
    w.monsters.get_mut(&RAT).unwrap().exp = 9;
    spawn(&mut w, KOBOLD, ARENA, 2);
    let out = red(&mut w, "tame kobold");
    assert!(
        out.contains("The kobold thief ignores your offer of friendship."),
        "{out:?}"
    );
    // a giant rat the stock rules say can't be charmed
    w.monsters.get_mut(&RAT).unwrap().charmlvl = 999;
    let out = red(&mut w, "tame rat");
    assert!(out.contains("ignores your offer of friendship."), "{out:?}");
    assert_eq!(following(&w, rat), "", "not angered");
    // none of that cost the round
    w.monsters.get_mut(&RAT).unwrap().charmlvl = 1;
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat accepts your friendship."]
    );
    lua::stop();
}

fn swing(w: &mut World, p: SessionId, m: ActiveMonsterId) -> Value {
    lua::fire(w, "swing", Tier::Action, |h, lua| {
        (h.player(p)?, h.monster(m)?, 1).into_lua_multi(lua)
    })
    .into_iter()
    .next()
    .unwrap_or(Value::Nil)
}

// An attempt takes the round: one a round, and the round's swings are skipped.
#[test]
fn an_attempt_takes_the_round() {
    let mut w = with_warden(&never());
    let (p, rat) = warden_and_rat(&mut w, 1);
    assert_eq!(swing(&mut w, p, rat), Value::Nil);
    said(&mut w, p, "tame rat");
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["You have already tried this round."]
    );
    assert_eq!(swing(&mut w, p, rat), Value::Boolean(false), "no swings");
    lua::on_round(&mut w);
    assert_eq!(swing(&mut w, p, rat), Value::Nil);
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat snarls and attacks you!"]
    );
    lua::stop();
}

/// Fires the `cast` hook as a cast by hand (`auto` false) or in auto-combat; the first answer.
fn cast(w: &mut World, p: SessionId, auto: bool) -> Value {
    lua::fire(w, "cast", Tier::Action, |h, lua| {
        let c = lua.create_table()?;
        c.set("auto", auto)?;
        (h.player(p)?, Value::Nil, Value::Nil, c).into_lua_multi(lua)
    })
    .into_iter()
    .next()
    .unwrap_or(Value::Nil)
}

// A spell takes the round as a tame does: no cast after a tame, no tame after a cast by hand.
#[test]
fn a_tame_and_a_cast_share_the_round() {
    let mut w = with_warden(&never());
    let (p, _rat) = warden_and_rat(&mut w, 1);
    said(&mut w, p, "tame rat");
    assert_eq!(cast(&mut w, p, false), Value::Boolean(false));
    assert_eq!(
        lines(&mut w, p),
        ["You have already spent this round taming."]
    );
    // in auto-combat the cast is refused quietly; the swings are skipped too
    assert_eq!(cast(&mut w, p, true), Value::Boolean(false));
    assert!(lines(&mut w, p).is_empty());
    lua::on_round(&mut w);
    assert_eq!(cast(&mut w, p, false), Value::Nil);
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["You have already cast a spell this round."]
    );
    lua::on_round(&mut w);
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat snarls and attacks you!"]
    );
    lua::stop();
}

#[test]
fn not_a_beast_in_someone_elses_fight() {
    let mut w = with_warden(&always());
    let (p, rat) = warden_and_rat(&mut w, 1);
    let bors = kang(&mut w, "Bors", MessageLevel::High);
    engage_autocombat(&mut w, bors, AutoTarget::Monster(rat), Move::Attack);
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat is in no state to listen."]
    );
    assert!(owned::owned_by(&w, p).is_empty());
    // nor someone's pet
    let other = spawn(&mut w, RAT, ARENA, 2);
    owned::set_owner(&mut w, other, Some(bors));
    w.autocombat.entry(bors).target = None;
    owned::set_owner(&mut w, rat, Some(bors));
    assert_eq!(
        said(&mut w, p, "tame rat"),
        ["The giant rat is in no state to listen."]
    );
    lua::stop();
}

#[test]
fn taming_what_you_fight_ends_the_fight() {
    let mut w = with_warden(&always());
    let (p, rat) = warden_and_rat(&mut w, 1);
    engage_autocombat(&mut w, p, AutoTarget::Monster(rat), Move::Attack);
    lines(&mut w, p);
    assert!(is_inside_autocombat(&w, p));
    said(&mut w, p, "tame rat");
    assert_eq!(owned::owned_by(&w, p), [rat]);
    assert!(!is_inside_autocombat(&w, p));
    lua::stop();
}

#[test]
fn a_new_pet_makes_the_old_one_leave() {
    let mut w = with_warden(&always());
    let (p, first) = warden_and_rat(&mut w, 1);
    said(&mut w, p, "tame rat");
    lua::on_round(&mut w);
    let second = spawn(&mut w, RAT, ARENA, 2);
    // the wild rat, not the pet
    assert_eq!(
        said(&mut w, p, "tame rat"),
        [
            "Your pet giant rat leaves you.",
            "The giant rat accepts your friendship.",
        ]
    );
    assert!(w.active_monsters.peek(first).is_none());
    assert_eq!(owned::owned_by(&w, p), [second]);
    lua::stop();
}

#[test]
fn only_a_warden_tames() {
    let mut w = with_warden(&always());
    let (p, _rat) = warden_and_rat(&mut w, 1);
    w.session_mut(p).unwrap().character.as_mut().unwrap().class = WITCHUNTER;
    let out = said(&mut w, p, "tame rat");
    assert!(!out.iter().any(|l| l.contains("friendship")), "{out:?}");
    lua::stop();
}
