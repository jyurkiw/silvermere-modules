//! Accretion Blade (warlock_weapon_enchants/accretion_blade.lua): the spell and its scroll,
//! the debris stacks landed blows add, and the two ways the active debris is used up: a
//! round of blows, or each meteor of a meteor swarm. Unused, it crumbles.

use crate::casting::lines;
use crate::combat_flow::round;
use crate::wwe_flametongue::SURE_HITS;
use crate::wwe_world::{
    ACCRETION_BLADE, AGED_TITAN, BLUE_TOWER, PACK, cast_at_rat, enchant, item, spell,
    warlock_and_rat, world_with,
};

use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::{IntoLuaMulti, Value};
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

const FLOAT: &str = " float around the room!";
const THICK: &str = "The area is thick with ";

/// The pack with Accretion Blade, the stack chance `proc_pct` and `activate_at` stacks to
/// activate it, every blow landing for 1 (and no criticals unless `extra` says).
fn with_accretion(proc_pct: u32, activate_at: u32, extra: &[(&str, &str)]) -> World {
    let pack = PACK
        .replace("proc_pct = 50", &format!("proc_pct = {proc_pct}"))
        .replace("activate_at = 3", &format!("activate_at = {activate_at}"));
    let mut scripts = vec![("hits.lua", SURE_HITS)];
    if extra.is_empty() {
        scripts.push(("crit.lua", NO_CRITICAL));
    }
    scripts.extend_from_slice(extra);
    world_with(&pack, &[("accretion_blade.lua", ACCRETION_BLADE)], &scripts)
}

fn armed(w: &mut World) -> (SessionId, ActiveMonsterId) {
    let (p, rat) = warlock_and_rat(w, 22);
    let acbl = spell(w, "acbl");
    enchant(w, p, acbl, 100);
    let m = w.active_monsters.peek_mut(rat).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    (p, rat)
}

fn hp(w: &World, m: ActiveMonsterId) -> i16 {
    w.active_monsters.peek(m).map_or(0, |m| m.hp)
}

fn floats(said: &[String]) -> usize {
    said.iter().filter(|l| l.ends_with(FLOAT)).count()
}

fn hits(said: &[String]) -> usize {
    said.iter()
        .filter(|l| l.starts_with("You ") && l.ends_with(" damage!"))
        .count()
}

/// The damage of the melee pummel line, if one was said.
fn pummel(said: &[String]) -> Option<i16> {
    said.iter().find_map(|l| {
        let rest = l
            .strip_prefix("Detritus pummel giant rat for ")
            .or_else(|| l.strip_prefix("Debris pummel giant rat for "))?;
        rest.strip_suffix('!')?.parse().ok()
    })
}

/// The damage of the meteor pummel line, if one was said.
fn meteor_pummel(said: &[String]) -> Option<i16> {
    said.iter().find_map(|l| {
        let rest = l
            .strip_prefix("The detritus pummel giant rat for ")
            .or_else(|| l.strip_prefix("The debris pummel giant rat for "))?;
        rest.strip_suffix(" damage!")?.parse().ok()
    })
}

fn crumbled(said: &[String]) -> bool {
    said.iter().any(|l| {
        l == "The detritus crumble to the floor." || l == "The debris crumble to the floor."
    })
}

#[test]
fn the_spell_and_its_scroll() {
    let w = with_accretion(50, 3, &[]);
    let acbl = spell(&w, "acbl");
    let s = &w.spells[&acbl];
    assert_eq!(s.name, "accretion blade");
    assert_eq!((s.level, s.mana, s.duration), (22, 28, 100));
    let scroll = item(&w, "scroll of accretion blade");
    assert_eq!(
        (w.items[&scroll].cost, w.items[&scroll].currency),
        (2750, Currency::Gold)
    );
    let sells = |shop| w.shops[&shop].stock.iter().any(|s| s.item == scroll);
    assert!(sells(AGED_TITAN) && !sells(BLUE_TOWER));
    lua::stop();
}

#[test]
fn landed_blows_gather_debris_that_activates_at_three_stacks() {
    let mut w = with_accretion(100, 3, &[]);
    let (p, rat) = armed(&mut w);
    let mut said = Vec::new();
    while floats(&said) < 3 {
        round(&mut w, p, rat);
        said.extend(lines(&mut w, p));
    }
    let float_at: Vec<usize> = (0..said.len())
        .filter(|&i| said[i].ends_with(FLOAT))
        .collect();
    let thick: Vec<usize> = (0..said.len())
        .filter(|&i| said[i].starts_with(THICK))
        .collect();
    assert_eq!(thick.len(), 1, "once: {said:?}");
    assert!(
        thick[0] > float_at[2] && float_at.get(3).is_none_or(|&f| f > thick[0]),
        "right after the third stack: {said:?}"
    );
    lua::stop();
}

#[test]
fn half_the_blows_and_every_critical_one_add_a_stack() {
    // no chance, every blow critical: every blow
    let mut w = with_accretion(0, 1000, &[("crit.lua", ALL_CRITICAL)]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    let said = lines(&mut w, p);
    assert!(hits(&said) > 0);
    assert_eq!(floats(&said), hits(&said), "{said:?}");
    lua::stop();
    // no chance, no criticals: none
    let mut w = with_accretion(0, 1000, &[]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    assert_eq!(floats(&lines(&mut w, p)), 0);
    lua::stop();
    // half of them, over many blows
    let mut w = with_accretion(50, 100_000, &[]);
    let (p, rat) = armed(&mut w);
    let (mut f, mut h) = (0, 0);
    for _ in 0..60 {
        round(&mut w, p, rat);
        let said = lines(&mut w, p);
        f += floats(&said);
        h += hits(&said);
    }
    assert!(f * 100 > h * 35 && f * 100 < h * 65, "{f} of {h}");
    lua::stop();
}

#[test]
fn either_word_is_said() {
    let mut w = with_accretion(100, 100_000, &[]);
    let (p, rat) = armed(&mut w);
    let mut said = Vec::new();
    for _ in 0..10 {
        round(&mut w, p, rat);
        said.extend(lines(&mut w, p));
    }
    assert!(said.iter().any(|l| l == &format!("Detritus{FLOAT}")));
    assert!(said.iter().any(|l| l == &format!("Debris{FLOAT}")));
    lua::stop();
}

#[test]
fn after_the_next_round_of_blows_it_pummels_for_each_stack() {
    let mut w = with_accretion(100, 1, &[]);
    let (p, rat) = armed(&mut w);
    // the activating round: no pummel at its end
    round(&mut w, p, rat);
    let first = lines(&mut w, p);
    assert_eq!(first.iter().filter(|l| l.starts_with(THICK)).count(), 1);
    lua::on_round(&mut w);
    assert_eq!(lines(&mut w, p), Vec::<String>::new());
    // the next round's blows add stacks, and its end pummels for all of them
    round(&mut w, p, rat);
    let second = lines(&mut w, p);
    assert_eq!(
        second.iter().filter(|l| l.starts_with(THICK)).count(),
        0,
        "already active: {second:?}"
    );
    let stacks = (floats(&first) + floats(&second)) as i16;
    let before = hp(&w, rat);
    lua::on_round(&mut w);
    let said = lines(&mut w, p);
    let dealt = pummel(&said).unwrap_or_else(|| panic!("{said:?}"));
    assert!(
        (5 * stacks..=9 * stacks).contains(&dealt),
        "{dealt} for {stacks}"
    );
    assert_eq!(before - hp(&w, rat), dealt);
    // every stack cleared: the next round starts again from nothing
    round(&mut w, p, rat);
    let third = lines(&mut w, p);
    assert_eq!(third.iter().filter(|l| l.starts_with(THICK)).count(), 1);
    lua::on_round(&mut w);
    round(&mut w, p, rat);
    let fourth = lines(&mut w, p);
    lua::on_round(&mut w);
    let again = (floats(&third) + floats(&fourth)) as i16;
    let dealt = pummel(&lines(&mut w, p)).unwrap();
    assert!(
        dealt <= 9 * again,
        "only the new stacks: {dealt} for {again}"
    );
    lua::stop();
}

#[test]
fn the_monsters_armour_cuts_it() {
    let mut w = with_accretion(100, 1, &[]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    let n = floats(&lines(&mut w, p));
    lua::on_round(&mut w);
    round(&mut w, p, rat);
    let n = n + floats(&lines(&mut w, p));
    assert!(9 * n < 100, "few enough stacks to be all stopped: {n}");
    // a damage resistance of 100 comes off the pummel (raised only now, as it would stop
    // the blows themselves)
    w.active_monsters.peek_mut(rat).unwrap().dr = 100;
    let before = hp(&w, rat);
    lua::on_round(&mut w);
    assert_eq!(pummel(&lines(&mut w, p)), Some(0));
    assert_eq!(hp(&w, rat), before);
    lua::stop();
}

#[test]
fn unused_it_crumbles_after_two_rounds() {
    let mut w = with_accretion(100, 1, &[]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    lines(&mut w, p);
    let before = hp(&w, rat);
    lua::on_round(&mut w);
    assert!(lines(&mut w, p).is_empty());
    lua::on_round(&mut w);
    let said = lines(&mut w, p);
    assert!(crumbled(&said), "{said:?}");
    assert_eq!(pummel(&said), None);
    assert_eq!(hp(&w, rat), before);
    // and it's gone: a round of blows later pummels only its own new stacks' worth
    round(&mut w, p, rat);
    lines(&mut w, p);
    lua::on_round(&mut w);
    assert!(lines(&mut w, p).is_empty(), "newly active, waiting");
    lua::stop();
}

#[test]
fn every_meteor_that_round_takes_its_share_then_it_clears() {
    let mut w = with_accretion(100, 1, &[]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    let stacks = floats(&lines(&mut w, p)) as i16;
    // two meteors in the round
    for _ in 0..2 {
        let said = cast_at_rat(&mut w, p, "mete");
        let at = |pre: &str| said.iter().position(|l| l.starts_with(pre));
        let bonus = meteor_pummel(&said).unwrap_or_else(|| panic!("{said:?}"));
        assert!(
            (9 * stacks..=12 * stacks).contains(&bonus),
            "{bonus} for {stacks}"
        );
        assert!(at("The ").unwrap() > at("You cast meteor swarm").unwrap());
    }
    // the round's end clears it, with no pummel and no crumbling
    lua::on_round(&mut w);
    let said = lines(&mut w, p);
    assert!(pummel(&said).is_none() && !crumbled(&said), "{said:?}");
    let said = cast_at_rat(&mut w, p, "mete");
    assert_eq!(meteor_pummel(&said), None, "{said:?}");
    lua::stop();
}

#[test]
fn a_meteor_without_active_debris_takes_nothing() {
    // stacks, but not yet active
    let mut w = with_accretion(100, 100_000, &[]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    lines(&mut w, p);
    let said = cast_at_rat(&mut w, p, "mete");
    assert_eq!(meteor_pummel(&said), None, "{said:?}");
    lua::stop();
}

#[test]
fn without_accretion_blade_no_debris() {
    let mut w = with_accretion(100, 1, &[]);
    let (p, rat) = warlock_and_rat(&mut w, 22);
    let m = w.active_monsters.peek_mut(rat).unwrap();
    (m.hp, m.maxhp) = (5000, 5000);
    round(&mut w, p, rat);
    assert_eq!(floats(&lines(&mut w, p)), 0);
    lua::stop();
}

/// A hook that reads the player's debris stacks.
const STACKS: &str = "local A = sm.require('packs.warlock_weapon_enchants.accretion_blade')
     sm.on('stacks', function(p) return A.debris(p).stacks end)";

fn stacks(w: &mut World, p: SessionId) -> i64 {
    match lua::fire(w, "stacks", Tier::Event, |h, lua| {
        h.player(p)?.into_lua_multi(lua)
    })
    .into_iter()
    .next()
    {
        Some(Value::Integer(n)) => n,
        other => panic!("{other:?}"),
    }
}

#[test]
fn stacks_gathered_go_when_the_spell_ends() {
    let mut w = with_accretion(100, 1000, &[("crit.lua", NO_CRITICAL), ("zz.lua", STACKS)]);
    let (p, rat) = armed(&mut w);
    round(&mut w, p, rat);
    let n = floats(&lines(&mut w, p)) as i64;
    assert!(n > 0);
    assert_eq!(stacks(&mut w, p), n);
    // kept from round to round while the spell is on
    lua::on_round(&mut w);
    assert_eq!(stacks(&mut w, p), n);
    // the spell ends: at the round's end they go
    let acbl = spell(&w, "acbl");
    let c = crate::casting::plr(&mut w, p);
    let i = c.spells.iter().position(|s| *s == acbl).unwrap();
    c.spells[i] = silvermere_types::ids::SpellNo(0);
    lua::on_round(&mut w);
    assert_eq!(stacks(&mut w, p), 0);
    lua::stop();
}
