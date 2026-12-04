//! Athame (warlock_weapon_enchants/athame.lua): the spell and its scroll, the surges on
//! landed blows, and eldritch bolt's anomaly, which the next bolt sets off or settles into
//! mana.

use crate::casting::{lines, plr};
use crate::combat_flow::{ARENA, RAT, round, spawn};
use crate::wwe_flametongue::SURE_HITS;
use crate::wwe_world::{
    AIKEN, ATHAME, BLUE_TOWER, PACK, cast_at_rat, enchant, item, spell, warlock_and_rat, world_with,
};

use silvermere_engine::lua;
use silvermere_engine::monsters::owned;
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::Currency;
use silvermere_types::ids::ActiveMonsterId;

/// Every landed blow of the player's is a critical one.
const ALL_CRITICAL: &str = "
    sm.on('fighter', function(att, def, a)
      if att.class ~= nil then a.crit = 1000 end
    end)";

/// No blow of the player's is a critical one.
const NO_CRITICAL: &str = "
    sm.on('fighter', function(att, def, a)
      if att.class ~= nil then a.crit = 0 end
    end)";

fn with_athame(surge_pct: u32, extra: &[(&str, &str)]) -> World {
    let pack = PACK.replace("surge_pct = 20", &format!("surge_pct = {surge_pct}"));
    let mut scripts = vec![("hits.lua", SURE_HITS)];
    scripts.extend_from_slice(extra);
    world_with(&pack, &[("athame.lua", ATHAME)], &scripts)
}

fn armed(w: &mut World) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = warlock_and_rat(w, 17);
    let atng = spell(w, "atng");
    enchant(w, p, atng, 100);
    let m = w.active_monsters.peek_mut(rat).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    (p, rat)
}

fn hp(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).map_or(0, |m| m.hp)
}

/// Each surge line's verb and damage.
fn surges(said: &[String]) -> Vec<(String, i16)> {
    said.iter()
        .filter_map(|l| l.strip_prefix("Power surges around you, "))
        .map(|rest| {
            let (verb, rest) = rest.split_once(' ').unwrap();
            let n = rest
                .strip_prefix("giant rat for ")
                .unwrap()
                .trim_end_matches('!');
            (verb.to_string(), n.parse().unwrap())
        })
        .collect()
}

fn hits(said: &[String]) -> usize {
    said.iter()
        .filter(|l| l.starts_with("You ") && l.ends_with(" damage!"))
        .count()
}

#[test]
fn the_spell_and_its_scroll() {
    let w = with_athame(20, &[]);
    let atng = spell(&w, "atng");
    let s = &w.spells[&atng];
    assert_eq!(s.name, "athame");
    assert_eq!((s.level, s.mana, s.duration), (17, 24, 100));
    let scroll = item(&w, "scroll of athame");
    assert_eq!(
        (w.items[&scroll].cost, w.items[&scroll].currency),
        (120, Currency::Gold)
    );
    let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
    assert!(sells(BLUE_TOWER) && !sells(AIKEN));
    lua::stop();
}

#[test]
fn landed_blows_surge_as_fire_cold_or_lightning() {
    let mut w = with_athame(100, &[]);
    let (p, rat) = armed(&mut w);
    let mut verbs = std::collections::BTreeSet::new();
    for _ in 0..10 {
        let before = hp(&w, rat);
        round(&mut w, p, rat);
        let said = lines(&mut w, p);
        let s = surges(&said);
        assert_eq!(s.len(), hits(&said), "every blow: {said:?}");
        assert!(s.iter().all(|(_, n)| (40..=65).contains(n)), "{s:?}");
        let total: i16 = s.iter().map(|(_, n)| n + 1).sum();
        assert_eq!(before - hp(&w, rat), total);
        verbs.extend(s.into_iter().map(|(v, _)| v));
    }
    assert_eq!(
        verbs.into_iter().collect::<Vec<_>>(),
        vec!["burning", "electrocuting", "freezing"]
    );
    lua::stop();
}

#[test]
fn a_critical_blow_always_surges() {
    // no chance at all, but every blow critical
    let mut w = with_athame(0, &[("crit.lua", ALL_CRITICAL)]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    assert!(!surges(&said).is_empty(), "{said:?}");
    assert_eq!(surges(&said).len(), hits(&said));
    lua::stop();
    // and without criticals, none
    let mut w = with_athame(0, &[("crit.lua", NO_CRITICAL)]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    assert!(surges(&lines(&mut w, p)).is_empty());
    lua::stop();
}

const FORMS: &str = "An arcane anomaly forms nearby and floats towards you.";
const SETTLES: &str = "The anomaly settles on your skin. You feel energized!";

#[test]
fn an_eldritch_bolt_leaves_an_anomaly_that_settles_into_mana() {
    let mut w = with_athame(0, &[]);
    let (p, _rat) = armed(&mut w);
    let said = cast_at_rat(&mut w, p, "ebol");
    let at = |l: &str| said.iter().position(|x| x.starts_with(l)).unwrap();
    assert!(at(FORMS) > at("You cast eldritch bolt"), "{said:?}");
    plr(&mut w, p).mana = 100;
    lua::on_round(&mut w);
    lua::on_round(&mut w);
    assert!(lines(&mut w, p).is_empty());
    assert_eq!(plr(&mut w, p).mana, 100);
    lua::on_round(&mut w);
    assert_eq!(lines(&mut w, p), vec![SETTLES]);
    let back = plr(&mut w, p).mana - 100;
    assert!((6..=9).contains(&back), "{back}");
    lua::stop();
}

#[test]
fn the_next_eldritch_bolt_sets_it_off_through_the_room() {
    let mut w = with_athame(0, &[]);
    let (p, rat) = armed(&mut w);
    // another rat, and a pet one the explosion spares
    let other = spawn(&mut w, RAT, ARENA, 2);
    let pet = spawn(&mut w, RAT, ARENA, 3);
    owned::set_owner(&mut w, pet, Some(p));
    for m in [other, pet] {
        let m = w.active_monsters.peek_mut(m).unwrap();
        (m.hp, m.maxhp) = (5000, 5000);
    }
    cast_at_rat(&mut w, p, "ebol");
    let before = [hp(&w, rat), hp(&w, other), hp(&w, pet)];
    let said = cast_at_rat(&mut w, p, "ebol");
    let boom = said
        .iter()
        .find_map(|l| l.strip_prefix("An explosion rocks the room for "))
        .map(|n| n.trim_end_matches('!').parse::<i16>().unwrap())
        .unwrap_or_else(|| panic!("{said:?}"));
    assert!((33..=45).contains(&boom));
    assert!(
        !said.contains(&FORMS.to_string()),
        "no new anomaly: {said:?}"
    );
    // the other rat takes the explosion; the target its bolt and the explosion; the pet
    // nothing
    assert_eq!(before[1] - hp(&w, other), boom);
    assert!(before[0] - hp(&w, rat) > boom);
    assert_eq!(hp(&w, pet), before[2]);
    // used up: nothing settles later
    for _ in 0..3 {
        lua::on_round(&mut w);
    }
    assert!(!lines(&mut w, p).contains(&SETTLES.to_string()));
    lua::stop();
}

#[test]
fn without_athame_an_eldritch_bolt_leaves_nothing() {
    let mut w = with_athame(0, &[]);
    let (p, _rat) = warlock_and_rat(&mut w, 17);
    let said = cast_at_rat(&mut w, p, "ebol");
    assert!(!said.contains(&FORMS.to_string()), "{said:?}");
    lua::stop();
}
