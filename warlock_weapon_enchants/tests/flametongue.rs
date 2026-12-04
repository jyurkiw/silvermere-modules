//! Flametongue (warlock_weapon_enchants/flametongue.lua): the spell and its scroll, the
//! burn on each landed blow, the heat it leaves and frost jet using it up.

use crate::casting::{energy_round, lines, plr, run};
use crate::combat_flow::round;
use crate::wwe_world::{
    AIKEN, BLUE_TOWER, ENCHANTS, FLAMETONGUE, FROST_JET, NEWHAVEN, PACK, WARLOCK, enchant, item,
    spell, warlock_and_rat, world_with,
};

use silvermere_engine::combat::autocombat::do_autocombat_for_user;
use silvermere_engine::lua;
use silvermere_engine::spells::active::tick_player_spells;
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::{Ability, Currency};
use silvermere_types::ids::{ActiveMonsterId, ClassNo};

/// Every blow of the player's lands, for 1.
pub const SURE_HITS: &str = "
    sm.on('fighter', function(att, def, a)
      if att.class ~= nil then a.hit_pct = 1000 end
    end)
    sm.on('blow', function(att, def, b)
      if att.class ~= nil and b.outcome == 'hit' then b.damage = 1 end
    end)";

/// The pack with Flametongue, the heat chance set to `proc_pct`.
fn with_flametongue(proc_pct: u32) -> World {
    let pack = PACK.replace("proc_pct = 25", &format!("proc_pct = {proc_pct}"));
    world_with(
        &pack,
        &[("flametongue.lua", FLAMETONGUE)],
        &[("hits.lua", SURE_HITS)],
    )
}

fn hp(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).map_or(0, |m| m.hp)
}

/// The numbers in the player's "Your strike burns" lines.
fn burns(said: &[String]) -> Vec<i16> {
    said.iter()
        .filter_map(|l| l.strip_prefix("Your strike burns giant rat for "))
        .map(|n| n.trim_end_matches('!').parse().unwrap())
        .collect()
}

/// A Warlock of `level` with Flametongue on, fighting the rat.
fn burning(w: &mut World, level: u16) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = warlock_and_rat(w, level);
    let ftng = spell(w, "ftng");
    enchant(w, p, ftng, 60);
    (p, rat)
}

#[test]
fn the_spell_and_its_scroll() {
    let w = with_flametongue(25);
    let ftng = spell(&w, "ftng");
    let s = &w.spells[&ftng];
    assert_eq!(s.name, "flametongue");
    assert_eq!((s.level, s.mana, s.duration, s.magelvl), (3, 6, 60, 2));
    assert_eq!(s.abilities[0], (Ability::Dodge, 0));
    assert_eq!(s.abilities[1].0, Ability::DescMsg);
    assert_eq!((s.minval, s.maxval), (0, 0));
    let scroll = item(&w, "scroll of flametongue");
    let it = &w.items[&scroll];
    assert_eq!((it.cost, it.currency), (7, Currency::Silver));
    assert_eq!(it.classes[0], WARLOCK);
    assert!(it.classes[1..].iter().all(|&c| c == ClassNo(0)));
    assert!(it.abilities.contains(&(Ability::LinkSpell, ftng.0)));
    let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
    assert!(sells(AIKEN) && sells(NEWHAVEN));
    assert!(!sells(BLUE_TOWER));
    lua::stop();
}

#[test]
fn a_warlock_casts_it_and_it_runs_out_after_three_minutes() {
    let mut w = with_flametongue(25);
    let (p, _rat) = warlock_and_rat(&mut w, 3);
    let ftng = spell(&w, "ftng");
    let mana = plr(&mut w, p).mana;
    energy_round(&mut w, p);
    let said = run(&mut w, p, "cast ftng");
    assert!(
        said.iter().any(|l| l == "Your weapon bursts into flame!"),
        "{said:?}"
    );
    assert_eq!(plr(&mut w, p).mana, mana - 6);
    let slot = plr(&mut w, p)
        .spells
        .iter()
        .position(|&s| s == ftng)
        .unwrap();
    assert_eq!(plr(&mut w, p).spellrnds[slot], 60);
    for _ in 0..60 {
        tick_player_spells(&mut w, p);
    }
    assert!(!plr(&mut w, p).spells.contains(&ftng));
    let said = lines(&mut w, p);
    assert!(
        said.iter()
            .any(|l| l == "The flames around your weapon die away."),
        "{said:?}"
    );
    lua::stop();
}

#[test]
fn each_landed_blow_burns_more_with_the_level() {
    for (level, lo, hi) in [(3, 1, 4), (7, 2, 5), (11, 3, 7), (30, 3, 7)] {
        let mut w = with_flametongue(0);
        let (p, rat) = burning(&mut w, level);
        let mut seen = Vec::new();
        for _ in 0..20 {
            w.active_monsters.peek_mut(rat).unwrap().hp = 200;
            let before = hp(&w, rat);
            round(&mut w, p, rat);
            let said = lines(&mut w, p);
            let b = burns(&said);
            assert!(!b.is_empty(), "{said:?}");
            // each blow did 1 and its burn
            let blows = b.len() as i16;
            assert_eq!(before - hp(&w, rat), blows + b.iter().sum::<i16>());
            seen.extend(b);
        }
        assert!(
            seen.iter().all(|&n| (lo..=hi).contains(&n)),
            "level {level}: {seen:?}"
        );
        assert!(
            seen.contains(&lo) && seen.contains(&hi),
            "level {level}: {seen:?}"
        );
        lua::stop();
    }
}

#[test]
fn without_the_spell_no_blow_burns() {
    let mut w = with_flametongue(100);
    let (p, rat) = warlock_and_rat(&mut w, 3);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    assert!(burns(&said).is_empty(), "{said:?}");
    assert!(!said.iter().any(|l| l.contains("heats up")));
    lua::stop();
}

/// Fires the end of a combat round.
fn round_ends(w: &mut World) {
    lua::on_round(w);
}

#[test]
fn a_blow_heats_the_air_for_two_rounds() {
    let mut w = with_flametongue(100);
    let (p, rat) = burning(&mut w, 3);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    // said once, though every blow procs
    assert_eq!(
        said.iter()
            .filter(|l| *l == "The air around you heats up.")
            .count(),
        1,
        "{said:?}"
    );
    round_ends(&mut w);
    assert!(lines(&mut w, p).is_empty());
    round_ends(&mut w);
    assert_eq!(lines(&mut w, p), vec!["The air around you cools down."]);
    round_ends(&mut w);
    assert!(lines(&mut w, p).is_empty(), "said once");
    lua::stop();
}

#[test]
fn another_heating_blow_keeps_the_air_hot() {
    let mut w = with_flametongue(100);
    let (p, rat) = burning(&mut w, 3);
    round(&mut w, p, rat);
    round_ends(&mut w);
    // a round later the blows heat it again: two more rounds from now
    round(&mut w, p, rat);
    lines(&mut w, p);
    round_ends(&mut w);
    assert!(lines(&mut w, p).is_empty());
    round_ends(&mut w);
    assert_eq!(lines(&mut w, p), vec!["The air around you cools down."]);
    lua::stop();
}

/// The player casts frost jet at the rat in auto-combat; the lines.
fn frost_jet(w: &mut World, p: SessionId) -> Vec<String> {
    run(w, p, "fjet rat");
    energy_round(w, p);
    assert!(do_autocombat_for_user(w, p));
    lines(w, p)
}

/// The number in "giant rat's heated body is cracked by cold for N!".
fn cracked(said: &[String]) -> Option<i16> {
    said.iter()
        .find_map(|l| l.strip_prefix("giant rat's heated body is cracked by cold for "))
        .map(|n| n.trim_end_matches('!').parse().unwrap())
}

#[test]
fn frost_jet_uses_the_heat_up_for_a_fifth_more_as_cold() {
    let mut w = with_flametongue(100);
    let (p, rat) = burning(&mut w, 3);
    round(&mut w, p, rat);
    lines(&mut w, p);
    let before = hp(&w, rat);
    let said = frost_jet(&mut w, p);
    let extra = cracked(&said).unwrap_or_else(|| panic!("{said:?}"));
    // frost jet's own damage, and a fifth of it (rounded) on top
    let jet = before - hp(&w, rat) - extra;
    assert!((8..=14).contains(&jet), "{jet}");
    assert_eq!(extra, ((jet * 20 + 50) / 100).max(1));
    // the line comes after frost jet's
    let at = |p: &str| said.iter().position(|l| l.starts_with(p)).unwrap();
    assert!(
        at("giant rat's heated body") > at("You cast frost jet"),
        "{said:?}"
    );
    // used up: the next one is plain, and nothing cools down
    let said = frost_jet(&mut w, p);
    assert_eq!(cracked(&said), None, "{said:?}");
    round_ends(&mut w);
    round_ends(&mut w);
    assert!(!lines(&mut w, p).iter().any(|l| l.contains("cools down")));
    lua::stop();
}

#[test]
fn a_failed_frost_jet_leaves_the_heat_and_a_cold_air_gives_nothing() {
    let mut w = with_flametongue(100);
    let (p, rat) = burning(&mut w, 3);
    // no heat yet: a plain frost jet
    let said = frost_jet(&mut w, p);
    assert_eq!(cracked(&said), None, "{said:?}");
    round(&mut w, p, rat);
    lines(&mut w, p);
    // a failed cast doesn't use it
    plr(&mut w, p).spellcast = -200;
    let said = frost_jet(&mut w, p);
    assert_eq!(cracked(&said), None, "{said:?}");
    plr(&mut w, p).spellcast = 200;
    let said = frost_jet(&mut w, p);
    assert!(cracked(&said).is_some(), "{said:?}");
    lua::stop();
}

#[test]
fn the_settings_are_checked() {
    let pack = PACK.replace("bonus_pct = 20", "bonus_pct = -1");
    let mut w = crate::combat_flow::world();
    w.script_setup = Some(std::sync::Arc::new(silvermere_engine::lua::ScriptSetup {
        sources: vec![
            ("packs/warlock_weapon_enchants/pack.toml".into(), pack),
            (
                "packs/warlock_weapon_enchants/enchants.lua".into(),
                ENCHANTS.into(),
            ),
            (
                "packs/warlock_weapon_enchants/flametongue.lua".into(),
                FLAMETONGUE.into(),
            ),
        ],
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: Default::default(),
    }));
    let e = lua::define_into_world(&mut w).unwrap_err();
    assert!(e.contains("settings.flametongue.bonus_pct"), "{e}");
}

#[test]
fn frost_jet_is_the_stock_spell() {
    // the pack's number for frost jet is the stock one the world stand-in uses
    assert!(ENCHANTS.contains(&format!("M.FROST_JET = {}", FROST_JET.0)));
}
