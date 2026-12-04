//! Wyrmtongue (warlock_weapon_enchants/wyrmtongue.lua): the spell, its scroll and its
//! cast lines, the heat stacks landed blows add and the way they fall off, and dragonfire:
//! cheaper for each stack, sweeping the room at 10, and using 10-15 of them up.

use crate::casting::{energy_round, lines, plr, run};
use crate::combat_flow::{ARENA, QUARTERSTAFF, RAT, round, spawn};
use crate::wwe_flametongue::SURE_HITS;
use crate::wwe_world::{
    AGED_TITAN, BLUE_TOWER, PACK, WYRMTONGUE, cast_at_rat, enchant, item, spell, warlock_and_rat,
    world_with,
};

use silvermere_engine::lua;
use silvermere_engine::monsters::owned;
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::{IntoLuaMulti, Value};
use silvermere_types::enums::{Ability, Currency};
use silvermere_types::ids::{ActiveMonsterId, ItemNo, SpellNo};

const GLOW: &str = " begins to glow with a powerful heat!";
const SWEEP: &str = "You sweep the room with Dragonfire for ";

/// A hook that reads the player's heat stacks.
const STACKS: &str = "local W = sm.require('packs.warlock_weapon_enchants.wyrmtongue')
     sm.on('heat', function(p) return W.heat(p).stacks end)
     sm.on('set_heat', function(p, n) W.heat(p).stacks, W.heat(p).left = n, 12 end)";

fn with_wyrmtongue() -> World {
    world_with(
        PACK,
        &[("wyrmtongue.lua", WYRMTONGUE)],
        &[("hits.lua", SURE_HITS), ("zz.lua", STACKS)],
    )
}

fn armed(w: &mut World) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = warlock_and_rat(w, 28);
    let wtng = spell(w, "wtng");
    enchant(w, p, wtng, 100);
    let m = w.active_monsters.peek_mut(rat).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    (p, rat)
}

fn stacks(w: &mut World, p: SessionId) -> i64 {
    match lua::fire(w, "heat", Tier::Event, |h, lua| {
        h.player(p)?.into_lua_multi(lua)
    })
    .into_iter()
    .next()
    {
        Some(Value::Integer(n)) => n,
        other => panic!("{other:?}"),
    }
}

fn hp(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).map_or(0, |m| m.hp)
}

fn hits(said: &[String]) -> usize {
    said.iter()
        .filter(|l| l.starts_with("You ") && l.ends_with(" damage!") && !l.starts_with(SWEEP))
        .count()
}

/// Sets the player's heat stacks to `n`.
fn set_stacks(w: &mut World, p: SessionId, n: i64) {
    lua::fire(w, "set_heat", Tier::Event, |h, lua| {
        (h.player(p)?, n).into_lua_multi(lua)
    });
}

/// Rounds of blows until the player has at least `n` stacks; the lines said.
fn heat_to(w: &mut World, p: SessionId, rat: ActiveMonsterId, n: i64) -> Vec<String> {
    let mut said = Vec::new();
    while stacks(w, p) < n {
        round(w, p, rat);
        said.extend(lines(w, p));
    }
    said
}

/// The sweep line's damage, if one was said.
fn sweep(said: &[String]) -> Option<i16> {
    said.iter().find_map(|l| {
        l.strip_prefix(SWEEP)?
            .strip_suffix(" damage!")?
            .parse()
            .ok()
    })
}

#[test]
fn the_spell_and_its_scroll() {
    let w = with_wyrmtongue();
    let wtng = spell(&w, "wtng");
    let s = &w.spells[&wtng];
    assert_eq!(s.name, "wyrmtongue");
    assert_eq!((s.level, s.mana, s.duration), (28, 32, 100));
    let scroll = item(&w, "scroll of wyrmtongue");
    assert_eq!(
        (w.items[&scroll].cost, w.items[&scroll].currency),
        (45, Currency::Platinum)
    );
    let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
    assert!(sells(AGED_TITAN) && !sells(BLUE_TOWER));
    lua::stop();
}

#[test]
fn casting_it_names_the_weapon() {
    let mut w = with_wyrmtongue();
    let (p, _rat) = warlock_and_rat(&mut w, 28);
    let staff = w.items[&QUARTERSTAFF].name.clone();
    energy_round(&mut w, p);
    let said = run(&mut w, p, "cast wtng");
    assert_eq!(
        said,
        vec![
            format!("You cast Wyrmtongue on your {staff}."),
            "It glows with an inner heat.".to_string(),
        ]
    );
    lua::stop();
    // with nothing in hand
    let mut w = with_wyrmtongue();
    let (p, _rat) = warlock_and_rat(&mut w, 28);
    plr(&mut w, p).weapon = ItemNo(0);
    energy_round(&mut w, p);
    let said = run(&mut w, p, "cast wtng");
    assert_eq!(said[0], "You cast Wyrmtongue on your weapon.");
    lua::stop();
}

#[test]
fn every_landed_blow_adds_a_stack_up_to_twenty() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    assert!(hits(&said) > 0);
    assert_eq!(stacks(&mut w, p), hits(&said) as i64);
    for _ in 0..20 {
        round(&mut w, p, rat);
    }
    assert_eq!(stacks(&mut w, p), 20);
    lua::stop();
}

#[test]
fn ten_stacks_say_the_weapon_glows_once() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    let staff = w.items[&QUARTERSTAFF].name.clone();
    let said = heat_to(&mut w, p, rat, 20);
    let glows: Vec<&String> = said.iter().filter(|l| l.ends_with(GLOW)).collect();
    assert_eq!(glows, vec![&format!("Your {staff}{GLOW}")], "{said:?}");
    lua::stop();
}

#[test]
fn a_stack_falls_off_every_twelve_rounds() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    lines(&mut w, p);
    let n = stacks(&mut w, p);
    for _ in 0..11 {
        lua::on_round(&mut w);
    }
    assert_eq!(stacks(&mut w, p), n);
    lua::on_round(&mut w);
    assert_eq!(stacks(&mut w, p), n - 1, "one, not all");
    for _ in 0..11 {
        lua::on_round(&mut w);
    }
    assert_eq!(stacks(&mut w, p), n - 1, "the 12 rounds start again");
    lua::on_round(&mut w);
    assert_eq!(stacks(&mut w, p), n - 2);
    // a new stack sets the count back to 12
    for _ in 0..11 {
        lua::on_round(&mut w);
    }
    round(&mut w, p, rat);
    let m = stacks(&mut w, p);
    for _ in 0..11 {
        lua::on_round(&mut w);
    }
    assert_eq!(stacks(&mut w, p), m);
    lua::stop();
}

#[test]
fn the_spell_ending_takes_the_heat() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    assert!(stacks(&mut w, p) > 0);
    let wtng = spell(&w, "wtng");
    let c = plr(&mut w, p);
    let i = c.spells.iter().position(|s| *s == wtng).unwrap();
    c.spells[i] = SpellNo(0);
    lua::on_round(&mut w);
    assert_eq!(stacks(&mut w, p), 0);
    lua::stop();
}

#[test]
fn without_wyrmtongue_no_heat() {
    let mut w = with_wyrmtongue();
    let (p, rat) = warlock_and_rat(&mut w, 28);
    round(&mut w, p, rat);
    assert_eq!(stacks(&mut w, p), 0);
    lua::stop();
}

#[test]
fn each_stack_takes_two_percent_off_dragonfire() {
    // each dragonfire uses exactly 15, to see the rounding of what's left
    let mut w = world_with(
        &PACK.replace("consume_min = 10", "consume_min = 15"),
        &[("wyrmtongue.lua", WYRMTONGUE)],
        &[("hits.lua", SURE_HITS), ("zz.lua", STACKS)],
    );
    let (p, rat) = armed(&mut w);
    heat_to(&mut w, p, rat, 20);
    // 20 stacks: 40% of 16 is 6.4, so 6 back
    plr(&mut w, p).mana = 100;
    cast_at_rat(&mut w, p, "dfir");
    assert_eq!(plr(&mut w, p).mana, 100 - 16 + 6);
    assert_eq!(stacks(&mut w, p), 5);
    // the rest: 2% each, rounded (5 stacks: 1.6, so 2 back)
    plr(&mut w, p).mana = 100;
    cast_at_rat(&mut w, p, "dfir");
    assert_eq!(plr(&mut w, p).mana, 100 - 16 + 2);
    assert_eq!(stacks(&mut w, p), 0, "all of them, when fewer than it uses");
    // none: full price
    plr(&mut w, p).mana = 100;
    cast_at_rat(&mut w, p, "dfir");
    assert_eq!(plr(&mut w, p).mana, 84);
    lua::stop();
}

#[test]
fn a_dragonfire_uses_ten_to_fifteen_stacks() {
    let mut w = with_wyrmtongue();
    let (p, _rat) = armed(&mut w);
    let mut used = std::collections::BTreeSet::new();
    for _ in 0..40 {
        set_stacks(&mut w, p, 20);
        plr(&mut w, p).mana = 100;
        cast_at_rat(&mut w, p, "dfir");
        // (a cast fails 2% of the time, and keeps the heat)
        let n = 20 - stacks(&mut w, p);
        if n > 0 {
            used.insert(n);
        }
    }
    assert_eq!(
        used.into_iter().collect::<Vec<_>>(),
        (10..=15).collect::<Vec<_>>()
    );
    lua::stop();
}

#[test]
fn a_failed_dragonfire_gets_half_the_saving_and_keeps_the_heat() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    heat_to(&mut w, p, rat, 20);
    plr(&mut w, p).mana = 100;
    plr(&mut w, p).spellcast = -200;
    cast_at_rat(&mut w, p, "dfir");
    // half of 16 spent, half of the 6 back
    assert_eq!(plr(&mut w, p).mana, 100 - 8 + 3);
    assert_eq!(stacks(&mut w, p), 20);
    lua::stop();
}

#[test]
fn at_ten_stacks_dragonfire_sweeps_the_room() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    let other = spawn(&mut w, RAT, ARENA, 2);
    let pet = spawn(&mut w, RAT, ARENA, 3);
    owned::set_owner(&mut w, pet, Some(p));
    for m in [other, pet] {
        let m = w.active_monsters.peek_mut(m).unwrap();
        (m.hp, m.maxhp) = (5000, 5000);
    }
    heat_to(&mut w, p, rat, 10);
    let before = [hp(&w, rat), hp(&w, other), hp(&w, pet)];
    let said = cast_at_rat(&mut w, p, "dfir");
    let n = sweep(&said).unwrap_or_else(|| panic!("{said:?}"));
    assert!(n > 0);
    let at = |pre: &str| said.iter().position(|l| l.starts_with(pre)).unwrap();
    assert!(at(SWEEP) > at("You cast dragonfire"), "{said:?}");
    // the other rat takes the roll; the target only its own hit; the pet nothing
    assert_eq!(before[1] - hp(&w, other), n);
    let hit: i16 = said
        .iter()
        .find_map(|l| {
            l.strip_prefix("You cast dragonfire at giant rat for ")?
                .strip_suffix(" damage!")?
                .parse()
                .ok()
        })
        .unwrap();
    assert_eq!(before[0] - hp(&w, rat), hit, "not swept as well");
    assert_eq!(hp(&w, pet), before[2]);
    lua::stop();
}

#[test]
fn nine_stacks_dont_sweep_and_ten_do() {
    let mut w = with_wyrmtongue();
    let (p, _rat) = armed(&mut w);
    let other = spawn(&mut w, RAT, ARENA, 2);
    let m = w.active_monsters.peek_mut(other).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    set_stacks(&mut w, p, 9);
    assert_eq!(sweep(&cast_at_rat(&mut w, p, "dfir")), None);
    set_stacks(&mut w, p, 10);
    assert!(sweep(&cast_at_rat(&mut w, p, "dfir")).is_some());
    lua::stop();
}

#[test]
fn below_ten_stacks_no_sweep() {
    let mut w = with_wyrmtongue();
    let (p, rat) = armed(&mut w);
    let other = spawn(&mut w, RAT, ARENA, 2);
    let m = w.active_monsters.peek_mut(other).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    round(&mut w, p, rat);
    lines(&mut w, p);
    assert!(stacks(&mut w, p) < 10, "one round's worth");
    let before = hp(&w, other);
    let said = cast_at_rat(&mut w, p, "dfir");
    assert_eq!(sweep(&said), None, "{said:?}");
    assert_eq!(hp(&w, other), before);
    lua::stop();
}

#[test]
fn the_sweep_is_cut_by_each_monsters_fire_resistance() {
    let mut w = with_wyrmtongue();
    // rats shrug off all fire
    w.monsters.get_mut(&RAT).unwrap().abilities[5] = (Ability::HotDefence, 100);
    let (p, rat) = armed(&mut w);
    let other = spawn(&mut w, RAT, ARENA, 2);
    let m = w.active_monsters.peek_mut(other).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    heat_to(&mut w, p, rat, 10);
    let before = hp(&w, other);
    let said = cast_at_rat(&mut w, p, "dfir");
    assert!(
        sweep(&said).is_some_and(|n| n > 0),
        "the roll is said: {said:?}"
    );
    assert_eq!(hp(&w, other), before, "and none of it gets through");
    lua::stop();
}
