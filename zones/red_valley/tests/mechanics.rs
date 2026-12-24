//! What the valley's scripts do in a fight: the bosses' warnings, the jackdaws' thefts, wet clay, and the two doors that want a key.

use crate::casting::plr;
use crate::old_trade_road_raid::run;
use crate::realm_zones::Zones;
use crate::red_valley_story::has;
use crate::red_valley_zone::{enter, valley, walk};
use silvermere_engine::SessionId;
use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::lua::{self, rooms};

fn rv(id: &str) -> String {
    format!("red_valley:{id}")
}

fn there(z: &Zones, id: SessionId, kind: &str) -> usize {
    let kind = z.kind(&rv(kind));
    z.w.room_state[&z.here(id)]
        .monsters
        .iter()
        .filter(|m| {
            z.w.active_monsters
                .peek(**m)
                .is_some_and(|m| m.knownnum == kind)
        })
        .count()
}

/// Hurts the boss to `pct` of its hit points.
fn hurt(z: &mut Zones, id: SessionId, kind: &str, pct: i32) {
    let (here, kind) = (z.here(id), z.kind(&rv(kind)));
    let m = *z.w.room_state[&here]
        .monsters
        .iter()
        .find(|m| {
            z.w.active_monsters
                .peek(**m)
                .is_some_and(|m| m.knownnum == kind)
        })
        .expect("the boss is home");
    let max = z.w.monsters[&kind].maxhp as i32;
    z.w.active_monsters.peek_mut(m).unwrap().hp = (max * pct / 100) as _;
}

/// A round of the room.
fn round(z: &mut Zones) {
    z.w.wall += 5;
    rooms::tick(&mut z.w);
    rooms::run_queued(&mut z.w);
}

/// Each boss warns, the word gets out of the way of it, and not saying it hurts.
#[test]
fn a_boss_warns_and_the_word_saves() {
    for (room, kind, word, warn, safe, hit) in [
        (
            "moulds_hall",
            "grandfather_mould",
            "jump",
            "straight for your feet",
            "You jump",
            "closes on your legs",
        ),
        (
            "moot_hall",
            "reeve",
            "pay",
            "Outstanding",
            "looks about for his pen",
            "distrains",
        ),
        (
            "sows_wallow",
            "duchess",
            "climb",
            "that bough",
            "up on the bough",
            "goes over you",
        ),
        (
            "kilnwifes_hearth",
            "kilnwife",
            "duck",
            "takes a deep breath",
            "goes over like a river",
            "all over you",
        ),
        (
            "supper_head",
            "housekeeper",
            "cut",
            "bell rope",
            "gets a lapful",
            "tray of hot fat",
        ),
        (
            "harls_hall",
            "harl",
            "kneel",
            "fills his chest",
            "off its hinges",
            "only thing standing",
        ),
    ] {
        let mut z = valley();
        let id = enter(&mut z, "Ann", &rv(room), 15);
        plr(&mut z.w, id).coins.gold = 50;
        // the word's nothing much at any other time
        assert!(!z.say(id, word).contains(safe), "{kind}");
        hurt(&mut z, id, kind, 95);
        let warned = |z: &mut Zones| {
            for _ in 0..12 {
                round(z);
                let seen = z.seen(id);
                if seen.contains(warn) {
                    return seen;
                }
            }
            panic!("{kind} never warned");
        };
        warned(&mut z);
        let hp = plr(&mut z.w, id).hp;
        round(&mut z);
        let seen = z.seen(id);
        assert!(seen.contains(hit), "{kind}: {seen}");
        assert!(plr(&mut z.w, id).hp < hp);
        warned(&mut z);
        let seen = z.say(id, word);
        assert!(seen.contains(safe), "{kind}: {seen}");
        round(&mut z);
        assert!(!z.seen(id).contains(hit), "{kind}");
        if kind == "reeve" {
            assert_eq!(plr(&mut z.w, id).coins.gold, 45);
        }
        lua::stop();
    }
}

#[test]
fn bosses_call_for_help_once_at_each_mark() {
    for (room, kind, steps) in [
        ("kilnwifes_hearth", "kilnwife", vec![(45, "kiln_imp", 2)]),
        (
            "supper_head",
            "housekeeper",
            vec![(65, "empty_footman", 2), (30, "grey_maid", 2)],
        ),
        (
            "harls_hall",
            "harl",
            vec![(60, "red_thane", 2), (30, "red_thane", 4)],
        ),
    ] {
        let mut z = valley();
        let id = enter(&mut z, "Ann", &rv(room), 15);
        for (pct, helper, n) in steps {
            hurt(&mut z, id, kind, pct);
            for _ in 0..3 {
                round(&mut z);
            }
            assert_eq!(there(&z, id, helper), n, "{kind} at {pct}");
        }
        lua::stop();
    }
}

#[test]
fn broken_clay_may_have_something_wet_in_it() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("pits_rim"), 13);
    let mut wet = 0;
    for _ in 0..60 {
        z.kill(id, &rv("clayman"), 1);
        let n = there(&z, id, "wet_slip");
        if n > 0 {
            wet += n;
            z.kill(id, &rv("wet_slip"), n as u32);
            // killing makes one first, and leaves what was there
            let here = z.here(id);
            z.w.room_state
                .get_mut(&here)
                .unwrap()
                .monsters
                .iter_mut()
                .for_each(|m| m.0 = 0);
        }
    }
    assert!((3..=30).contains(&wet), "{wet} of 60");
    lua::stop();
}

#[test]
fn what_the_jackdaws_take_is_in_the_nest() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("old_jacks_tree"), 12);
    run(
        &mut z.w,
        "sm.require('packs.red_valley.monsters.hoard').add(40)",
    );
    let here = z.here(id);
    let m = z.spawn(here, &rv("old_jack"));
    z.w.active_monsters.peek_mut(m).unwrap().hp = 0;
    assert!(check_kill_monster_with(&mut z.w, m, Some(id), None));
    rooms::run_queued(&mut z.w);
    assert_eq!(z.w.room_state[&z.here(id)].coins.gold, 40);
    lua::stop();
}

#[test]
fn two_doors_want_their_keys() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("front_steps"), 15);
    for (from, way, to, key) in [
        ("front_steps", "east", "great_hall", "house_key"),
        ("harls_hall", "south", "dames_chamber", "seal_iron"),
    ] {
        z.go(id, &rv(from));
        assert!(z.say(id, &format!("open {way}")).contains("locked"));
        assert!(!walk(&mut z, id, way), "{from} opened by itself");
        // the stand-in world's goods aren't keys, and the stock one both are copied from is
        let i = z.item(&rv(key));
        let i = z.w.items.get_mut(&i).unwrap();
        (i.item_type, i.charges) = (silvermere_types::enums::ItemType::Key, 100);
        z.give(id, &rv(key), 1);
        let name = z.w.items[&z.item(&rv(key))].name.clone();
        let seen = z.say(id, &format!("use {name} {way}")) + &z.say(id, &format!("open {way}"));
        assert!(walk(&mut z, id, way), "{seen}");
        assert_eq!(z.here(id), z.room(&rv(to)));
        assert_eq!(has(&z, id, key), 1, "it's kept");
    }
    lua::stop();
}

#[test]
fn the_coal_hatch_is_found_by_searching() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("kitchen_yard"), 15);
    let seen = z.say(id, "look");
    let exits = seen.split("exits").last().unwrap();
    assert!(!exits.contains("orth"), "{seen}");
    assert!(!walk(&mut z, id, "north"));
    for _ in 0..100 {
        z.say(id, "search north");
        if walk(&mut z, id, "north") {
            break;
        }
    }
    assert_eq!(z.here(id), z.room(&rv("coal_store")));
    assert!(walk(&mut z, id, "south"));
    assert_eq!(z.here(id), z.room(&rv("kitchen_yard")));
    lua::stop();
}

#[test]
fn jackdaws_take_gold_and_drop_it_when_they_fall() {
    let mut z = valley();
    let id = enter(&mut z, "Ann", &rv("old_jacks_tree"), 12);
    plr(&mut z.w, id).coins.gold = 50;
    let here = z.here(id);
    let m = z.spawn(here, &rv("mob_of_jackdaws"));
    let mut all = String::new();
    for _ in 0..600 {
        z.w.active_monsters.peek_mut(m).unwrap().energy = 1000;
        silvermere_engine::monsters::combat_ai::do_monster_combat(&mut z.w);
        round(&mut z);
        plr(&mut z.w, id).hp = 30_000;
        all += &z.seen(id);
        if plr(&mut z.w, id).coins.gold <= 47 {
            break;
        }
    }
    let left = plr(&mut z.w, id).coins.gold;
    assert!(left <= 47 && all.contains("in its beak"), "{left}");
    let before = z.w.room_state[&here].coins.gold;
    z.w.active_monsters.peek_mut(m).unwrap().hp = 0;
    assert!(check_kill_monster_with(&mut z.w, m, Some(id), None));
    rooms::run_queued(&mut z.w);
    assert!(z.w.room_state[&here].coins.gold - before >= 50 - left);
    lua::stop();
}
