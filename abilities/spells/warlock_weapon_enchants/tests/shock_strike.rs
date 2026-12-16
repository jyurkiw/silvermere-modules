//! Shock Strike (warlock_weapon_enchants/shock_strike.lua): the spell and its scroll, the
//! shock on each landed blow, the ionized air it leaves and lightning bolt using it up.

use crate::casting::{lines, plr};
use crate::combat_flow::round;
use crate::wwe_flametongue::SURE_HITS;
use crate::wwe_world::{
    AIKEN, BLUE_TOWER, NEWHAVEN, PACK, SHOCK_STRIKE, cast_at_rat, enchant, item, spell,
    warlock_and_rat, world_with,
};

use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::Currency;
use silvermere_types::ids::ActiveMonsterId;

/// The pack with Shock Strike, the ionizing chance `proc_pct` and lightning bolt's extra
/// chance `chance_add`.
fn with_shock_strike(proc_pct: u32, chance_add: u32) -> World {
    let pack = PACK
        .replace(
            "[settings.shock_strike]\n# the chance on each landed blow that the air ionizes, and how many combat rounds it lasts\nproc_pct = 25",
            &format!("[settings.shock_strike]\nproc_pct = {proc_pct}"),
        )
        .replace("chance_add = 10", &format!("chance_add = {chance_add}"));
    assert!(pack.contains(&format!("proc_pct = {proc_pct}")));
    world_with(
        &pack,
        &[("shock_strike.lua", SHOCK_STRIKE)],
        &[("hits.lua", SURE_HITS)],
    )
}

fn hp(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).map_or(0, |m| m.hp)
}

fn shocks(said: &[String]) -> Vec<i16> {
    said.iter()
        .filter_map(|l| l.strip_prefix("Your strike shocks giant rat for "))
        .map(|n| n.trim_end_matches('!').parse().unwrap())
        .collect()
}

fn charged(w: &mut World, level: u16) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = warlock_and_rat(w, level);
    let sbld = spell(w, "sbld");
    enchant(w, p, sbld, 60);
    (p, rat)
}

const CALM: &str = "The air around you calms.";
const HUM: &str = "The air around you hums with static electricity!";

#[test]
fn the_spell_and_its_scroll() {
    let w = with_shock_strike(25, 10);
    let sbld = spell(&w, "sbld");
    let s = &w.spells[&sbld];
    assert_eq!(s.name, "shock strike");
    assert_eq!((s.level, s.mana, s.duration), (6, 10, 60));
    let scroll = item(&w, "scroll of shock strike");
    assert_eq!(
        (w.items[&scroll].cost, w.items[&scroll].currency),
        (60, Currency::Gold)
    );
    let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
    assert!(!sells(AIKEN));
    assert!(!sells(NEWHAVEN) && !sells(BLUE_TOWER));
    lua::stop();
}

#[test]
fn each_landed_blow_shocks_more_with_the_level() {
    for (level, shock) in [(6, 2), (8, 2), (9, 3), (12, 4), (30, 4)] {
        let mut w = with_shock_strike(0, 10);
        let (p, rat) = charged(&mut w, level);
        let before = hp(&w, rat);
        round(&mut w, p, rat);
        let said = lines(&mut w, p);
        let s = shocks(&said);
        assert!(!s.is_empty(), "{said:?}");
        assert!(s.iter().all(|&n| n == shock), "level {level}: {s:?}");
        assert_eq!(before - hp(&w, rat), s.len() as i16 * (1 + shock));
        lua::stop();
    }
}

#[test]
fn a_blow_ionizes_the_air_for_two_rounds() {
    let mut w = with_shock_strike(100, 10);
    let (p, rat) = charged(&mut w, 6);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    assert_eq!(said.iter().filter(|l| *l == HUM).count(), 1, "{said:?}");
    lua::on_round(&mut w);
    assert!(lines(&mut w, p).is_empty());
    lua::on_round(&mut w);
    assert_eq!(lines(&mut w, p), vec![CALM]);
    lua::stop();
}

/// The mana a lightning bolt cost the player, and its lines.
fn bolt(w: &mut World, p: SessionId) -> (i16, Vec<String>) {
    let mana = plr(w, p).mana;
    let said = cast_at_rat(w, p, "lbol");
    (mana - plr(w, p).mana, said)
}

#[test]
fn ionized_air_makes_the_next_lightning_bolt_cheaper() {
    for (level, cost) in [(6, 4), (8, 3), (10, 2), (12, 1), (20, 1)] {
        let mut w = with_shock_strike(100, 10);
        let (p, rat) = charged(&mut w, level);
        // without it: the full 5
        let (spent, said) = bolt(&mut w, p);
        assert_eq!(spent, 5, "{said:?}");
        assert!(!said.contains(&CALM.to_string()));
        round(&mut w, p, rat);
        lines(&mut w, p);
        let (spent, said) = bolt(&mut w, p);
        assert_eq!(spent, cost, "level {level}: {said:?}");
        // said as it's used, after the bolt's own line
        let at = |l: &str| said.iter().position(|x| x.starts_with(l)).unwrap();
        assert!(at(CALM) > at("You cast lightning bolt"), "{said:?}");
        // used up: nothing runs out later
        lua::on_round(&mut w);
        lua::on_round(&mut w);
        assert!(lines(&mut w, p).is_empty());
        lua::stop();
    }
}

#[test]
fn ionized_air_makes_the_next_lightning_bolt_easier() {
    // a lightning bolt never casts at 0 skill; with the air's 100 it almost always does
    let mut w = with_shock_strike(100, 100);
    let (p, rat) = charged(&mut w, 6);
    plr(&mut w, p).spellcast = 0;
    let (spent, said) = bolt(&mut w, p);
    assert_eq!(spent, 2, "failed, half the mana: {said:?}");
    round(&mut w, p, rat);
    lines(&mut w, p);
    let before = hp(&w, rat);
    let (spent, said) = bolt(&mut w, p);
    assert_eq!(spent, 4, "cast, 1 back: {said:?}");
    assert!(hp(&w, rat) < before);
    lua::stop();
}

#[test]
fn a_failed_lightning_bolt_uses_it_up_for_half_the_mana_back() {
    let mut w = with_shock_strike(100, 0);
    let (p, rat) = charged(&mut w, 12);
    round(&mut w, p, rat);
    lines(&mut w, p);
    plr(&mut w, p).spellcast = -200;
    // well below the most, so what comes back isn't capped
    plr(&mut w, p).mana = 100;
    // half of 5, and half of 4 back
    let (spent, said) = bolt(&mut w, p);
    assert_eq!(spent, 0, "{said:?}");
    assert!(said.contains(&CALM.to_string()), "{said:?}");
    lua::stop();
}
