//! What lives on the ruined farmstead, and its barn and pond (old_trade_road/farm/): the farmhouse's
//! lairs, the animated bloods, the flocks, the stalls and the loft, and the goblin bog warlock. The
//! rooms from the lane to the pasture are farmstead.rs.

use crate::combat_flow;
use crate::old_trade_road::{EAST, NORTH, SOUTH, WEST, known, named, world};
use crate::old_trade_road_bull_yard::{
    end_round, hp, monsters, name_of, player, put, room_of, round,
};
use crate::old_trade_road_goatpath::{self as goatpath, heal, spell_no};
use crate::old_trade_road_raid::run;
use crate::old_trade_road_shrine::{cure_poison, lines};

use std::collections::{BTreeMap, BTreeSet, HashMap};

use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::combat::monster_cast;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::{SessionId, World};
use silvermere_types::enums::{Ability, MonsterType};
use silvermere_types::ids::{ActiveMonsterId, ItemNo, RoomKey};

const UP: i16 = 8;

fn farm(name: &str) -> RoomKey {
    named(&format!("olgam_{name}"))
}

fn house(name: &str) -> RoomKey {
    farm(&format!("farmstead_farmhouse_{name}"))
}

fn pond(x: i32, y: i32) -> RoomKey {
    farm(&format!("pond_{x}_{y}"))
}

fn names(w: &World, key: RoomKey) -> Vec<String> {
    let mut v: Vec<_> = monsters(w, key)
        .into_iter()
        .map(|m| name_of(w, m))
        .collect();
    v.sort();
    v
}

fn leads(w: &World, key: RoomKey, dir: i16) -> Option<RoomKey> {
    let to = w.room(key).unwrap().exits[dir as usize].target;
    (to.0 != 0).then(|| RoomKey::new(key.map.0, to.0))
}

fn has(w: &World, id: SessionId, spell: &str) -> bool {
    let n = spell_no(w, spell);
    w.session(id).unwrap().player().unwrap().spells.contains(&n)
}

/// Every monster in the room gone, with nobody's kill: a den waits out no delay for them.
fn clear(w: &mut World, key: RoomKey) {
    for m in monsters(w, key) {
        silvermere_engine::monsters::owned::despawn(w, m);
    }
}

fn kill(w: &mut World, m: ActiveMonsterId, by: SessionId) {
    w.active_monsters.peek_mut(m).unwrap().hp = 0;
    assert!(check_kill_monster_with(w, m, Some(by), None));
    rooms::run_queued(w);
}

fn put_monster(w: &mut World, id: &str, key: RoomKey) -> ActiveMonsterId {
    // never a number again: a dead one's goes back to the game, which may give it to another
    thread_local!(static NEXT: std::cell::Cell<u16> = const { std::cell::Cell::new(700) });
    goatpath::put_monster(w, id, NEXT.replace(NEXT.get() + 1), key)
}

/// Killed by the only player's own hand, so they're paid.
fn slay(w: &mut World, m: ActiveMonsterId) {
    run(
        w,
        &format!(
            "sm.monster({}):damage{{ amount = 20000, by = sm.players()[1] }}",
            m.0
        ),
    );
    assert!(w.active_monsters.peek(m).is_none(), "it's dead");
}

fn the(w: &World, key: RoomKey, name: &str) -> Option<ActiveMonsterId> {
    monsters(w, key)
        .into_iter()
        .find(|&m| name_of(w, m) == name)
}

/// What a den holds each of `n` times it's drawn.
fn drawn(w: &mut World, id: SessionId, key: RoomKey, n: usize) -> Vec<Vec<String>> {
    (0..n)
        .map(|_| {
            clear(w, key);
            w.wall += 3600;
            put(w, id, key);
            rooms::tick(w);
            names(w, key)
        })
        .collect()
}

// ---- the farmhouse ----

#[test]
fn a_grown_ups_bedroom_holds_a_zombie_and_two_that_came_to_eat() {
    let mut w = world();
    let id = player(&mut w, "Ayla", house("hallway_1"));
    let dog = w.monsters[&silvermere_types::ids::MonsterNo(50)]
        .name
        .clone();
    for room in ["master_bedroom", "older_boys_room"] {
        let mut others = BTreeSet::new();
        for mut here in drawn(&mut w, id, house(room), 20) {
            assert_eq!(here.len(), 3, "{room}: {here:?}");
            here.retain(|n| n != "zombie");
            assert_eq!(here.len(), 2, "{room}: one zombie: {here:?}");
            others.extend(here);
        }
        let expected = [dog.clone(), "carniverous giant cicada".into()];
        assert_eq!(others, BTreeSet::from(expected), "{room}");
    }
    lua::stop();
}

#[test]
fn the_larder_keeps_the_dead() {
    let mut w = world();
    let id = player(&mut w, "Ayla", house("hallway_1"));
    for here in drawn(&mut w, id, named("larder"), 20) {
        assert!((1..=2).contains(&here.len()), "{here:?}");
        assert!(
            here.iter().all(|n| n == "zombie" || n == "skeleton"),
            "{here:?}"
        );
    }
    lua::stop();
}

/// What a player finds who steps out of `from` into `to`, with no combat round after it.
fn walks_in(w: &mut World, id: SessionId, from: RoomKey, dir: i16, to: RoomKey) -> Vec<String> {
    clear(w, to);
    w.wall += 3600;
    put(w, id, from);
    assert!(silvermere_engine::movement::move_user::move_user(
        w, id, dir, 0
    ));
    assert_eq!(w.session(id).unwrap().room_key().unwrap(), to);
    names(w, to)
}

#[test]
fn goblins_are_in_the_kitchen_and_the_sitting_room_as_a_player_walks_in() {
    let mut w = world();
    let goblins = ["goblin tribesman", "goblin huntsman", "goblin rustler"];
    let door = house("entrance");
    let id = player(&mut w, "Ayla", door);
    for (dir, key) in [(EAST, house("kitchen")), (NORTH, named("sitting_room"))] {
        let mut sizes = BTreeSet::new();
        for _ in 0..30 {
            let here = walks_in(&mut w, id, door, dir, key);
            assert!(
                here.iter().all(|n| goblins.contains(&n.as_str())),
                "{here:?}"
            );
            sizes.insert(here.len());
        }
        assert_eq!(sizes, BTreeSet::from([1, 2]), "{key:?}");
    }
    lua::stop();
}

#[test]
fn nothing_lives_in_the_entrance_the_hallway_or_the_study() {
    let mut w = world();
    let id = player(&mut w, "Ayla", house("kitchen"));
    let halls = (1..=4).map(|n| house(&format!("hallway_{n}")));
    for key in [house("entrance"), house("study")].into_iter().chain(halls) {
        let all = drawn(&mut w, id, key, 40);
        assert!(all.iter().all(Vec::is_empty), "{key:?}: {all:?}");
    }
    lua::stop();
}

/// The cells of a grid where something is drawn in 30 tries, as rows from the north.
fn lairs(w: &mut World, id: SessionId, name: &str, width: i32, height: i32) -> Vec<String> {
    let mut rows = Vec::new();
    for y in (0..height).rev() {
        let mut row = String::new();
        for x in 0..width {
            let all = drawn(w, id, farm(&format!("farmstead_{name}_{x}_{y}")), 30);
            row.push(if all.iter().all(Vec::is_empty) {
                '-'
            } else {
                'L'
            });
        }
        rows.push(row);
    }
    rows
}

#[test]
fn a_third_of_the_attic_and_the_loft_have_no_lair() {
    let mut w = world();
    let id = player(&mut w, "Ayla", house("hallway_4"));
    assert_eq!(
        lairs(&mut w, id, "farmhouse_attic", 6, 2),
        ["LL-LL-", "-LL-LL"]
    );
    assert_eq!(
        lairs(&mut w, id, "loft", 6, 3),
        ["LL-LL-", "-LL-LL", "L-LL-L"]
    );
    lua::stop();
}

#[test]
fn an_attic_lair_holds_cicadas_goblins_or_ravens_half_the_time() {
    let mut w = world();
    let id = player(&mut w, "Ayla", house("hallway_4"));
    let all = drawn(&mut w, id, house("attic_3_1"), 200);
    let full = all.iter().filter(|v| !v.is_empty()).count();
    assert!((70..=130).contains(&full), "{full} of 200");
    let kinds: BTreeSet<_> = all.into_iter().flatten().collect();
    let expected = [
        "carniverous giant cicada",
        "goblin tribesman",
        "murder of ravens",
    ];
    assert_eq!(kinds, expected.map(String::from).into());
    lua::stop();
}

// ---- the bloods ----

const BLOOD: &str = "animated blood";
const GREATER: &str = "greater animated blood";

#[test]
fn a_greater_blood_is_as_tough_as_four_and_pays_far_more() {
    let w = world();
    let (small, great) = (known(&w, BLOOD), known(&w, GREATER));
    assert_eq!(small.exp * small.level as i32, 40);
    assert_eq!((small.maxhp * 4, small.dr), (great.maxhp, great.dr));
    assert_eq!((great.ac, great.dr, great.followpct), (5, 0, 100));
    assert!(great.exp * great.level as i32 >= 160 * 5);
    assert_eq!((small.undead, great.undead), (1, 1));
    lua::stop();
}

#[test]
fn the_last_blood_to_die_merges_one_time_in_ten() {
    let mut w = world();
    let room = house("childrens_room");
    let id = player(&mut w, "Ayla", room);
    clear(&mut w, room);
    let mut merged = 0;
    for _ in 0..600 {
        let two = [1, 2].map(|_| put_monster(&mut w, "animated_blood", room));
        kill(&mut w, two[0], id);
        assert_eq!(names(&w, room), [BLOOD], "never with another one there");
        lines(&mut w, id);
        kill(&mut w, two[1], id);
        if let Some(m) = the(&w, room, GREATER) {
            merged += 1;
            let said = lines(&mut w, id).join(" ");
            assert!(said.contains("runs together with all the others"), "{said}");
            assert_eq!(w.active_monsters.peek(m).unwrap().following, "Ayla");
        }
        clear(&mut w, room);
        end_round(&mut w);
    }
    assert!((35..=88).contains(&merged), "{merged} of 600");
    lua::stop();
}

/// A greater blood in the children's room, with Ayla.
fn merged() -> (World, SessionId, RoomKey, ActiveMonsterId) {
    let mut w = world();
    let room = house("childrens_room");
    let id = player(&mut w, "Ayla", room);
    loop {
        clear(&mut w, room);
        let last = put_monster(&mut w, "animated_blood", room);
        kill(&mut w, last, id);
        if let Some(m) = the(&w, room, GREATER) {
            lines(&mut w, id);
            return (w, id, room, m);
        }
    }
}

#[test]
fn a_greater_blood_falls_apart_after_six_rounds_and_pays_nobody() {
    let (mut w, id, room, m) = merged();
    let exp = |w: &World| w.session(id).unwrap().player().unwrap().exp;
    let before = exp(&w);
    // the round it came in, and six more
    for n in 0..6 {
        round(&mut w, &[m]);
        assert!(the(&w, room, GREATER).is_some(), "round {n}");
    }
    assert!(hp(&w, id) < 20_000, "it goes for her");
    round(&mut w, &[m]);
    assert!(the(&w, room, GREATER).is_none());
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("pours away between the cracks"), "{said}");
    assert_eq!(exp(&w), before);
    lua::stop();
}

#[test]
fn a_greater_blood_follows_and_pays_if_killed_in_time() {
    let (mut w, id, _, m) = merged();
    assert!(silvermere_engine::movement::move_user::move_user(
        &mut w, id, SOUTH, 0
    ));
    let hall = w.session(id).unwrap().room_key().unwrap();
    for _ in 0..4 {
        silvermere_engine::monsters::following::fast_update_monster(&mut w, m);
        let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
        p.status
            .remove(silvermere_types::flags::PlayerStatus::JUSTARRIVED);
    }
    assert_eq!(room_of(&w, m), hall);
    let exp = |w: &World| w.session(id).unwrap().player().unwrap().exp;
    let before = exp(&w);
    slay(&mut w, m);
    assert!(exp(&w) > before + 500);
    lua::stop();
}

// ---- the flocks ----

#[test]
fn the_flocks_attack_three_times_three_and_then_four() {
    let mut w = world();
    let room = house("kitchen");
    let id = player(&mut w, "Ayla", room);
    for kind in ["murder_of_ravens", "plague_of_rats", "murder_of_crows"] {
        clear(&mut w, room);
        let m = put_monster(&mut w, kind, room);
        w.active_monsters.peek_mut(m).unwrap().energy = 1000;
        let mut counts = Vec::new();
        for _ in 0..9 {
            heal(&mut w, id);
            let before = w.active_monsters.peek(m).unwrap().energy;
            silvermere_engine::monsters::combat_ai::do_monster_combat(&mut w);
            let after = w.active_monsters.peek(m).unwrap().energy;
            counts.push((before - after) / 300);
            silvermere_engine::combat::autocombat::energy_update_monsters(&mut w);
        }
        assert_eq!(counts, [3, 3, 4, 3, 3, 4, 3, 3, 4], "{kind}");
        let k = &w.monsters[&w.active_monsters.peek(m).unwrap().knownnum];
        assert!(k.ac <= 8 && k.dr == 0 && k.maxhp >= 110, "{kind}");
        assert!(
            k.attacks[..2]
                .iter()
                .all(|a| a.accuracy >= 130 && a.max <= 8)
        );
    }
    lua::stop();
}

/// The monster's hit spell tried on Ayla until it takes: how many hits that was.
fn struck(w: &mut World, id: SessionId, m: ActiveMonsterId, spell: &str) -> u32 {
    let n = spell_no(w, spell);
    for tries in 1..2_000 {
        heal(w, id);
        monster_cast(w, m, None, id, i32::from(n.0));
        if has(w, id, spell) {
            return tries;
        }
    }
    panic!("{spell} never takes");
}

/// The rounds `spell` goes on for, but the one it came in, and what it does to her.
fn rounds_of(w: &mut World, id: SessionId, spell: &str) -> (u32, i32) {
    heal(w, id);
    let before = i32::from(hp(w, id));
    let mut rounds = 0;
    end_round(w);
    while has(w, id, spell) {
        end_round(w);
        rounds += 1;
        assert!(rounds < 100, "{spell} never ends");
    }
    (rounds, before - i32::from(hp(w, id)))
}

#[test]
fn ravens_and_crows_blind_one_hit_in_twenty_for_three_to_five_rounds() {
    let mut w = world();
    let room = house("kitchen");
    let id = player(&mut w, "Ayla", room);
    let blind = spell_no(&w, "pecked eyes");
    let abilities = w.spells[&blind].abilities;
    assert!(abilities.iter().any(|a| a.0 == Ability::BlindUser));
    for kind in ["murder_of_ravens", "murder_of_crows"] {
        clear(&mut w, room);
        let m = put_monster(&mut w, kind, room);
        let k = &w.monsters[&w.active_monsters.peek(m).unwrap().knownnum];
        assert!(k.attacks[..2].iter().all(|a| a.hitspell == blind));
        let (mut tries, mut lasted) = (0, BTreeSet::new());
        for _ in 0..100 {
            tries += struck(&mut w, id, m, "pecked eyes");
            lasted.insert(rounds_of(&mut w, id, "pecked eyes").0);
        }
        assert!((1_400..=2_700).contains(&tries), "{kind}: {tries} for 100");
        assert_eq!(lasted, BTreeSet::from([3, 4, 5]), "{kind}");
    }
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("You can see again."), "{said}");
    lua::stop();
}

#[test]
fn the_rat_plague_does_30_to_45_in_150_seconds() {
    let mut w = world();
    let room = house("kitchen");
    let id = player(&mut w, "Ayla", room);
    let m = put_monster(&mut w, "plague_of_rats", room);
    let (mut tries, mut most, mut least) = (0, 0, 1_000);
    for _ in 0..100 {
        tries += struck(&mut w, id, m, "rat plague");
        let (rounds, lost) = rounds_of(&mut w, id, "rat plague");
        let said = lines(&mut w, id).join("\n");
        let burns = said.rfind("The rat plague burns").unwrap();
        let after = &said[burns..];
        assert!(
            after.lines().nth(1).unwrap().contains("The fever breaks"),
            "{after}"
        );
        assert_eq!(rounds, 30, "150 seconds");
        assert!((30..=45).contains(&lost), "{lost}");
        (most, least) = (most.max(lost), least.min(lost));
    }
    assert!((1_400..=2_700).contains(&tries), "{tries} for 100");
    assert!(most >= 43 && least <= 32, "{least} to {most}");
    lua::stop();
}

#[test]
fn cure_poison_ends_the_rat_plague_and_a_kang_never_gets_it() {
    let mut w = world();
    let room = house("kitchen");
    let id = player(&mut w, "Ayla", room);
    let m = put_monster(&mut w, "plague_of_rats", room);
    struck(&mut w, id, m, "rat plague");
    end_round(&mut w);
    cure_poison(&mut w, id);
    assert!(!has(&w, id, "rat plague"));
    let before = hp(&w, id);
    for _ in 0..30 {
        end_round(&mut w);
    }
    assert_eq!(hp(&w, id), before);
    // a kang's race is immune to poison
    let race = w.session(id).unwrap().player().unwrap().race;
    w.races.get_mut(&race).unwrap().abilities[0] = (Ability::PoisonImmune, 100);
    let plague = spell_no(&w, "rat plague");
    for _ in 0..400 {
        monster_cast(&mut w, m, None, id, i32::from(plague.0));
        assert!(!has(&w, id, "rat plague"));
    }
    lua::stop();
}

// The game counts a spell down every 3 seconds, and a round is 5: its count may not run out first.
#[test]
fn the_games_own_clock_ends_none_of_them_early() {
    let mut w = world();
    let room = house("kitchen");
    let id = player(&mut w, "Ayla", room);
    for (kind, spell, seconds) in [
        ("murder_of_ravens", "pecked eyes", 15..=30),
        ("plague_of_rats", "rat plague", 150..=155),
        ("skeletal_horse", "horse kick", 5..=10),
        ("orc_priest", "strange larva", 60..=60),
        // or shaken off sooner
        ("giant_poison_toad", "toad venom", 5..=30),
    ] {
        clear(&mut w, room);
        let m = put_monster(&mut w, kind, room);
        let mut longest = 0;
        for _ in 0..30 {
            struck(&mut w, id, m, spell);
            let mut lasted = 0;
            while has(&w, id, spell) {
                lasted += 1;
                if lasted % 3 == 0 {
                    silvermere_engine::spells::active::tick_player_spells(&mut w, id);
                }
                if lasted % 5 == 0 {
                    end_round(&mut w);
                }
            }
            assert!(seconds.contains(&lasted), "{spell}: {lasted} seconds");
            longest = longest.max(lasted);
        }
        if spell == "toad venom" {
            assert_eq!(longest, 30);
        }
    }
    lua::stop();
}

// ---- the barn ----

#[test]
fn eight_stalls_open_only_on_the_middle_of_the_barn() {
    let w = world();
    let barn = |x, y| match (x, y) {
        (5, 1) => farm("farmstead_barn_entrance"),
        _ => farm(&format!("farmstead_barn_{x}_{y}")),
    };
    let mut texts = BTreeSet::new();
    for x in 0..6 {
        for y in 0..3 {
            let room = w.room(barn(x, y)).unwrap();
            let stall = x < 4 && y != 1;
            assert_eq!(room.name == "Ruined Farmstead, Stall", stall, "{x},{y}");
            for (dir, nx, ny) in [
                (NORTH, x, y + 1),
                (SOUTH, x, y - 1),
                (EAST, x + 1, y),
                (WEST, x - 1, y),
            ] {
                let side = |x: i32, y: i32| x < 4 && y != 1;
                let open = (0..6).contains(&nx)
                    && (0..3).contains(&ny)
                    && !((dir == EAST || dir == WEST) && (side(x, y) || side(nx, ny)));
                let expected = match (x, y, dir) {
                    (5, 1, EAST) => Some(farm("farmstead_farm_path_12")),
                    _ => open.then(|| barn(nx, ny)),
                };
                assert_eq!(leads(&w, barn(x, y), dir), expected, "{x},{y} {dir}");
            }
            if stall {
                assert!(texts.insert(room.desc.join(" ")), "each its own: {x},{y}");
            }
        }
    }
    assert_eq!(texts.len(), 8);
    lua::stop();
}

#[test]
fn a_stall_has_a_horse_in_it_less_than_half_the_time() {
    let mut w = world();
    let id = player(&mut w, "Ayla", farm("farmstead_barn_entrance"));
    let all = drawn(&mut w, id, farm("farmstead_barn_2_2"), 300);
    let full = all.iter().filter(|v| **v == ["skeletal horse"]).count();
    let none = all.iter().filter(|v| v.is_empty()).count();
    assert_eq!(full + none, 300);
    assert!((90..=150).contains(&full), "{full} of 300");
    // walking through once: some and not all
    let mut horses = BTreeSet::new();
    for _ in 0..10 {
        let mut n = 0;
        w.wall += 3600;
        for x in 0..4 {
            for y in [0, 2] {
                let key = farm(&format!("farmstead_barn_{x}_{y}"));
                n += drawn(&mut w, id, key, 1)[0].len();
            }
        }
        horses.insert(n);
    }
    assert!(!horses.contains(&8) && horses.len() > 1, "{horses:?}");
    lua::stop();
}

#[test]
fn a_skeletal_horse_is_a_stronger_skeleton_whose_kick_stuns_for_a_round() {
    let mut w = world();
    let k = known(&w, "skeletal horse");
    // the graveyard's skeleton, stock 11: 43 hit points, armour 8, 3 to 11, 55 experience
    assert!(k.maxhp > 43 && k.maxhp < 80 && k.ac >= 8 && k.exp > 55);
    assert_eq!(k.undead, 1);
    let stun = spell_no(&w, "horse kick");
    let verbs = ["kicks", "bites", "tramples"];
    for (i, a) in k.attacks[..3].iter().enumerate() {
        assert!(w.messages[&a.hitmsg].msgs[0].contains(verbs[i]));
        assert_eq!(a.hitspell == stun, i == 0, "only the kick");
    }
    let room = farm("farmstead_barn_1_1");
    let id = player(&mut w, "Ayla", room);
    let m = put_monster(&mut w, "skeletal_horse", room);
    let mut tries = 0;
    for _ in 0..100 {
        tries += struck(&mut w, id, m, "horse kick");
        assert!(silvermere_engine::spells::active::check_confusion(
            &mut w, id
        ));
        assert_eq!(rounds_of(&mut w, id, "horse kick"), (1, 0));
        assert!(!silvermere_engine::spells::active::check_confusion(
            &mut w, id
        ));
    }
    assert!((280..=540).contains(&tries), "{tries} for 100");
    lua::stop();
}

#[test]
fn the_loft_is_over_the_whole_barn_and_full_of_flocks() {
    let mut w = world();
    let ladder = farm("farmstead_barn_0_1");
    let loft = |x: i32, y: i32| farm(&format!("farmstead_loft_{x}_{y}"));
    assert_eq!(leads(&w, ladder, UP), Some(loft(0, 1)));
    for x in 0..6 {
        for y in 0..3 {
            assert_eq!(leads(&w, loft(x, y), EAST), (x < 5).then(|| loft(x + 1, y)));
            assert_eq!(
                leads(&w, loft(x, y), NORTH),
                (y < 2).then(|| loft(x, y + 1))
            );
            let desc = w.room(loft(x, y)).unwrap().desc.join(" ");
            assert!(desc.contains("Hay is heaped to the rafters"), "{desc}");
        }
    }
    let id = player(&mut w, "Ayla", ladder);
    let all = drawn(&mut w, id, loft(3, 2), 200);
    let full = all.iter().filter(|v| v.len() == 1).count();
    assert!((70..=130).contains(&full), "{full} of 200");
    let kinds: BTreeSet<_> = all.into_iter().flatten().collect();
    let expected = ["murder of ravens", "plague of rats"];
    assert_eq!(kinds, expected.map(String::from).into());
    lua::stop();
}

#[test]
fn a_jump_east_from_the_loading_door_lands_by_the_barn_or_in_the_pasture() {
    let mut w = world();
    let door = farm("farmstead_loft_5_1");
    let id = player(&mut w, "Ayla", door);
    let mut landed = BTreeMap::new();
    for _ in 0..60 {
        put(&mut w, id, door);
        execute_input(&mut w, id, "jump east", false);
        let at = w.session(id).unwrap().room_key().unwrap();
        *landed.entry(at).or_insert(0) += 1;
        let hurt = 20_000 - hp(&w, id);
        assert!((20..=30).contains(&hurt), "{hurt}");
        w.session_mut(id).unwrap().character.as_mut().unwrap().hp = 20_000;
        let said = lines(&mut w, id).join(" ");
        assert!(said.contains("You land with a thump. Ouch!"), "{said}");
    }
    let path = farm("farmstead_farm_path_12");
    let field = farm("bull_yard_0_0");
    assert_eq!(
        landed.keys().copied().collect::<BTreeSet<_>>(),
        [path, field].into()
    );
    assert!(landed.values().all(|n| *n >= 12), "{landed:?}");
    // nowhere else in the loft
    let other = farm("farmstead_loft_4_1");
    put(&mut w, id, other);
    execute_input(&mut w, id, "jump east", false);
    assert_eq!(w.session(id).unwrap().room_key().unwrap(), other);
    lua::stop();
}

#[test]
fn three_packs_hold_the_path_behind_the_house() {
    let mut w = world();
    let id = player(&mut w, "Ayla", farm("farmstead_cornfield_entrance"));
    let dog = w.monsters[&silvermere_types::ids::MonsterNo(50)]
        .name
        .clone();
    for n in [2, 7, 10] {
        let mut kinds = BTreeSet::new();
        for here in drawn(&mut w, id, farm(&format!("farmstead_farm_path_{n}")), 30) {
            assert!((2..=3).contains(&here.len()), "{n}: {here:?}");
            kinds.extend(here);
        }
        let expected = [
            "goblin tribesman".to_string(),
            "carniverous giant cicada".into(),
            dog.clone(),
        ];
        assert_eq!(kinds, expected.into(), "{n}");
    }
    lua::stop();
}

// ---- the pond ----

/// Where every room lies that can be walked to from the cornfield without a way up or down, x running
/// east and y north, up to the house's back door and the corn.
fn ground(w: &World) -> HashMap<RoomKey, (i32, i32)> {
    let start = farm("farmstead_cornfield_entrance");
    let stop = [named("sitting_room"), farm("cornfield_maze_0_0")];
    let mut at = HashMap::from([(start, (0, 0))]);
    let mut todo = vec![start];
    while let Some(key) = todo.pop() {
        let (x, y) = at[&key];
        for (dir, dx, dy) in [(NORTH, 0, 1), (SOUTH, 0, -1), (EAST, 1, 0), (WEST, -1, 0)] {
            let Some(to) = leads(w, key, dir) else {
                continue;
            };
            if stop.contains(&to) {
                continue;
            }
            let there = (x + dx, y + dy);
            match at.get(&to) {
                Some(&seen) => assert_eq!(seen, there, "{key:?} to {to:?}"),
                None => {
                    at.insert(to, there);
                    todo.push(to);
                }
            }
        }
    }
    at
}

#[test]
fn the_pond_is_northwest_of_the_pasture_and_no_two_rooms_share_a_place() {
    let w = world();
    let at = ground(&w);
    let places: BTreeSet<_> = at.values().collect();
    assert_eq!(places.len(), at.len(), "no two on one spot");
    let of = |name: &str| -> Vec<(i32, i32)> {
        at.iter()
            .filter(|(k, _)| w.room(**k).unwrap().name.starts_with(name))
            .map(|(_, p)| *p)
            .collect()
    };
    let (pond, field) = (of("Olgam's Pond"), of("Ruined Farmstead, Fenced Field"));
    assert_eq!((pond.len(), field.len()), (66, 96));
    let mean = |v: &[(i32, i32)]| {
        let n = v.len() as i32;
        let sum = v.iter().fold((0, 0), |s, p| (s.0 + p.0, s.1 + p.1));
        (sum.0 / n, sum.1 / n)
    };
    let (p, f) = (mean(&pond), mean(&field));
    assert!(p.0 < f.0 && p.1 > f.1, "{p:?} and {f:?}");
    // the track to it, from the room before the barn
    let last = farm("farmstead_farm_path_12");
    assert_eq!(leads(&w, last, NORTH), Some(farm("pond_track_1")));
    assert_eq!(leads(&w, last, WEST), Some(farm("farmstead_barn_entrance")));
    assert_eq!(leads(&w, farm("pond_track_4"), NORTH), Some(pond_entry()));
    lua::stop();
}

fn pond_entry() -> RoomKey {
    pond(6, 0)
}

#[test]
fn the_pond_has_holes_in_it() {
    let w = world();
    for (x, y, dir) in [
        (1, 3, EAST),
        (3, 3, WEST),
        (5, 1, NORTH),
        (5, 4, EAST),
        (6, 6, EAST),
    ] {
        assert_eq!(leads(&w, pond(x, y), dir), None, "{x},{y}");
    }
    for (dir, x, y) in [(NORTH, 4, 6), (SOUTH, 4, 4), (EAST, 5, 5), (WEST, 3, 5)] {
        assert_eq!(leads(&w, pond(4, 5), dir), Some(pond(x, y)), "the middle");
    }
    lua::stop();
}

// ---- the goblin bog warlock ----

const WARLOCK: &str = "goblin bog warlock";
const TOAD: &str = "monstrous cane toad";
const THROWN: &str = "thrown goblin warlock";

/// Ayla before him, in the middle of the pond.
fn pondside() -> (World, SessionId, RoomKey, ActiveMonsterId) {
    let mut w = world();
    let room = pond(4, 5);
    let id = player(&mut w, "Ayla", room);
    rooms::tick(&mut w);
    assert_eq!(names(&w, room), [WARLOCK]);
    let m = the(&w, room, WARLOCK).unwrap();
    lines(&mut w, id);
    (w, id, room, m)
}

fn floor(w: &World, key: RoomKey) -> Vec<ItemNo> {
    w.room_state[&key]
        .items
        .iter()
        .map(|i| i.item)
        .filter(|i| i.0 != 0)
        .collect()
}

#[test]
fn his_bolt_nearly_always_fizzles_and_the_toad_bites_twice_whatever_he_does() {
    let (mut w, id, _, m) = pondside();
    let bolt = spell_no_of(&w, "pond_lightning_bolt");
    let (mut tried, mut worked) = (0, 0);
    for _ in 0..1_500 {
        heal(&mut w, id);
        w.active_monsters.peek_mut(m).unwrap().hp = 100;
        lines(&mut w, id);
        round(&mut w, &[m]);
        let said = lines(&mut w, id).join("\n");
        let bites = said.matches("bites you").count() + said.matches("snaps at you").count();
        assert_eq!(bites, 2, "{said}");
        let fizzled = said.contains("attempted to cast lightning bolt");
        let hit = said.contains("lightning bolt on you");
        assert!(!(fizzled && hit), "{said}");
        tried += u32::from(fizzled || hit);
        worked += u32::from(hit);
    }
    assert!((580..=770).contains(&tried), "{tried} of 1500");
    let share = f64::from(worked) / f64::from(tried);
    assert!((0.09..0.21).contains(&share), "{worked} of {tried}");
    let s = &w.spells[&silvermere_types::ids::SpellNo(bolt as _)];
    assert!(s.minval >= 20, "it hurts when it does");
    lua::stop();
}

fn spell_no_of(w: &World, id: &str) -> u16 {
    let _ = w;
    let sm: silvermere_script::mlua::Table = lua::host().unwrap().global("sm").unwrap();
    let ids: silvermere_script::mlua::Table = sm.get("id").unwrap();
    let f: silvermere_script::mlua::Function = ids.get("spell").unwrap();
    f.call::<u16>(crate::old_trade_road::full("spells", id))
        .unwrap()
}

#[test]
fn the_toad_throws_him_and_eats_him_every_time() {
    for _ in 0..12 {
        let (mut w, id, room, m) = pondside();
        kill(&mut w, m, id);
        assert_eq!(names(&w, room), [TOAD, THROWN]);
        let said = lines(&mut w, id).join(" ");
        assert!(said.contains("leaves the saddle"), "{said}");
        let toad = the(&w, room, TOAD).unwrap();
        // one round, and he's gone, with nothing left of him
        round(&mut w, &[toad]);
        assert_eq!(names(&w, room), [TOAD]);
        let said = lines(&mut w, id).join(" ");
        assert!(said.contains("The goblin goes in hat first"), "{said}");
        assert_eq!(floor(&w, room), []);
        assert_eq!(hp(&w, id), 20_000, "it's busy eating");
        // and then it remembers her
        for _ in 0..20 {
            round(&mut w, &[toad]);
        }
        assert!(hp(&w, id) < 20_000);
        lua::stop();
    }
}

#[test]
fn nobody_else_can_have_the_goblin() {
    let (mut w, id, room, m) = pondside();
    kill(&mut w, m, id);
    let goblin = the(&w, room, THROWN).unwrap();
    for _ in 0..200 {
        heal(&mut w, id);
        combat_flow::round(&mut w, id, goblin);
    }
    let said = lines(&mut w, id).join(" ");
    assert!(
        said.contains("You swing at thrown goblin warlock!"),
        "{said}"
    );
    assert!(!said.contains("hits"), "never lands: {said}");
    assert_eq!(w.active_monsters.peek(goblin).unwrap().hp, 150);
    // the toad dies with its mouth empty: it takes him along
    let toad = the(&w, room, TOAD).unwrap();
    kill(&mut w, toad, id);
    assert!(names(&w, room).is_empty());
    assert_eq!(floor(&w, room).len(), 1);
    lua::stop();
}

#[test]
fn the_toad_leaves_gold_experience_and_one_of_six_magic_weapons() {
    let (mut w, id, room, _) = pondside();
    let exp = |w: &World| w.session(id).unwrap().player().unwrap().exp;
    let mut found = BTreeMap::new();
    for _ in 0..120 {
        clear(&mut w, room);
        w.room_state.get_mut(&room).unwrap().items =
            [silvermere_types::records::RoomItem::NONE; silvermere_types::NROOMITEMS];
        let toad = put_monster(&mut w, "pond_toad", room);
        let before = exp(&w);
        slay(&mut w, toad);
        // the game banks only so much ahead of the next level, so only the first is paid in full
        if found.is_empty() {
            assert_eq!(exp(&w), before + 1500);
        }
        let here = floor(&w, room);
        assert_eq!(here.len(), 1);
        *found.entry(w.items[&here[0]].name.clone()).or_insert(0) += 1;
        let item = &w.items[&here[0]];
        assert!(item.abilities.contains(&(Ability::Magical, 1)));
        assert!(item.abilities.contains(&(Ability::Quality, 1)));
    }
    let expected: BTreeSet<String> = [
        "broadsword",
        "longsword",
        "mace",
        "battle-hammer",
        "battle axe",
        "handaxe",
    ]
    .map(|n| format!("fine etched {n}"))
    .into();
    assert_eq!(found.keys().cloned().collect::<BTreeSet<_>>(), expected);
    let toad = known(&w, TOAD);
    assert!(toad.cash.gold > 0 && toad.exp * toad.level as i32 == 1500);
    for name in [WARLOCK, THROWN] {
        let k = known(&w, name);
        assert_eq!((k.exp, k.cash), (0, Default::default()), "{name}");
        assert!(k.items.iter().all(|i| i.item.0 == 0), "{name}");
    }
    lua::stop();
}

#[test]
fn no_second_one_comes_while_the_toad_is_there() {
    let (mut w, id, room, m) = pondside();
    kill(&mut w, m, id);
    let toad = the(&w, room, TOAD).unwrap();
    round(&mut w, &[toad]);
    w.wall += 7200;
    rooms::tick(&mut w);
    assert_eq!(names(&w, room), [TOAD]);
    kill(&mut w, toad, id);
    rooms::tick(&mut w);
    assert_eq!(names(&w, room), [WARLOCK], "an hour after the last");
    lua::stop();
}

// ---- the crows ----

#[test]
fn a_scarecrow_calls_the_crows_as_a_sentry_calls_a_warrior() {
    let mut w = crate::old_trade_road_maze::maze();
    let room = crate::old_trade_road_maze::plain_room(&w, 3);
    let id = player(&mut w, "Ayla", room);
    let call = spell_no(&w, "call crows");
    let scarecrow = crate::old_trade_road_maze::kind(&w, "scarecrow");
    assert_eq!(
        (scarecrow.spells[0].spell, scarecrow.spells[0].pct),
        (call, 10)
    );
    let crows = crate::old_trade_road_maze::kind(&w, "murder of crows");
    assert_eq!((crows.montype, crows.genindex), (MonsterType::Group30, 1));
    assert!(crows.maxhp > known(&w, "murder of ravens").maxhp);
    clear(&mut w, room);
    let s = put_monster(&mut w, "scarecrow", room);
    monster_cast(&mut w, s, None, id, i32::from(call.0));
    assert_eq!(names(&w, room), ["murder of crows", "scarecrow"]);
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("the sky answers!"), "{said}");
    // one murder at a time
    monster_cast(&mut w, s, None, id, i32::from(call.0));
    assert_eq!(names(&w, room).len(), 2);
    lua::stop();
}
