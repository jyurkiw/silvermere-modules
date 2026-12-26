//! The ghostly girl's quest (farm/girl.lua; design/ghost_quest.md), the rotten corn (maze/corn.lua) and the
//! Bull on the tracks of whoever carries it (maze/bull.lua).

use crate::casting::{lines, plr};
use crate::old_trade_road::{at, known, named};
use crate::old_trade_road_bull_yard::{monsters, name_of, place, player, put, room_of};
use crate::old_trade_road_maze::{cell, maze, say, tick};

use silvermere_engine::combat::kill_monster::check_kill_monster;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::{SessionId, World};
use silvermere_script::mlua::{Function, Table};
use silvermere_types::enums::Alignment;
use silvermere_types::ids::{AccountId, ActiveMonsterId, ItemNo, RoomKey};

const GIRL: &str = "ghostly girl";
const MASTER: &str = "olgam_farmstead_farmhouse_master_bedroom";
const LOFT: &str = "olgam_farmstead_loft_2_0";
const GRINDSTONE: &str = "olgam_farmstead_barn_4_0";
const PIT: &str = "olgam_cornfield_pit";
const BONES: [&str; 5] = [
    "mothers_bones",
    "brothers_bones",
    "fathers_bones",
    "sisters_bones",
    "girls_bones",
];

fn module(file: &str) -> Table {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let require: Function = sm.get("require").unwrap();
    require
        .call(format!("packs.old_trade_road.{file}"))
        .unwrap()
}

fn item(name: &str) -> i32 {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let id: Table = sm.get("id").unwrap();
    let item: Function = id.get("item").unwrap();
    let n: i64 = item.call(format!("old_trade_road:{name}")).unwrap();
    n as i32
}

fn join(w: &mut World, name: &str, key: RoomKey, account: i64) -> SessionId {
    let id = player(w, name, key);
    w.session_mut(id).unwrap().account = Some(AccountRef {
        id: AccountId(account),
        username: name.to_ascii_uppercase(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    w.pack_stores.load_character(AccountId(account), Vec::new());
    let p = plr(w, id);
    (p.maxwgt, p.hp, p.maxhp) = (10_000, 500, 500);
    rooms::tick(w);
    lines(w, id);
    id
}

fn begin() -> (World, SessionId) {
    let mut w = maze();
    let id = join(&mut w, "Ayla", cell(0, 0), 7);
    (w, id)
}

fn go(w: &mut World, id: SessionId, key: RoomKey) -> String {
    lines(w, id);
    // (the game works it out again from a test character's strength, which is none)
    plr(w, id).maxwgt = 10_000;
    put(w, id, key);
    rooms::run_queued(w);
    lines(w, id).join(" ")
}

fn carried(w: &mut World, id: SessionId, name: &str) -> usize {
    let n = item(name);
    plr(w, id).items.iter().filter(|i| i.0 == n).count()
}

fn hand(w: &mut World, id: SessionId, n: i32) {
    // (slot 0 is where a test character's readied light is taken to be)
    let weight = w.items[&ItemNo(n)].weight;
    let p = plr(w, id);
    *p.items.iter_mut().skip(1).find(|i| i.0 == 0).unwrap() = ItemNo(n);
    p.wgt += weight as u16;
}

fn lose(w: &mut World, id: SessionId, name: &str) {
    let n = item(name);
    for i in plr(w, id).items.iter_mut().filter(|i| i.0 == n) {
        *i = ItemNo(0);
    }
}

fn kill(w: &mut World, by: SessionId, m: ActiveMonsterId) {
    w.active_monsters.peek_mut(m).unwrap().hp = -100;
    check_kill_monster(w, m, Some(by));
}

/// One of `name` in `key`, made there.
fn made_in(w: &mut World, name: &str, key: RoomKey) -> ActiveMonsterId {
    thread_local!(static NEXT: std::cell::Cell<u16> = const { std::cell::Cell::new(1200) });
    let n = NEXT.replace(NEXT.get() + 1);
    let m = crate::combat_flow::spawn(w, known(w, name).number, crate::combat_flow::ARENA, n);
    place(w, m, key);
    w.active_monsters.peek_mut(m).unwrap().genroom = key.room;
    m
}

/// Takes everything but `keep` out of a room, unkilled.
fn empty(w: &mut World, key: RoomKey, keep: ActiveMonsterId) {
    for m in monsters(w, key) {
        if m == keep {
            continue;
        }
        let state = w.room_state.get_mut(&key).unwrap();
        for slot in state.monsters.iter_mut().filter(|s| **s == m) {
            *slot = ActiveMonsterId(0);
        }
        state.nummonsters = state.nummonsters.saturating_sub(1);
        silvermere_engine::monsters::active::delete_active_record(w, m);
    }
}

/// Takes the quest and turns in each step's bones before `step`.
fn to_step(w: &mut World, id: SessionId, step: usize) -> String {
    let mut said = say(w, id, "ask girl help");
    for bones in &BONES[..step - 1] {
        hand(w, id, item(bones));
        said = say(w, id, "turn in bones");
        assert!(said.contains("Quest complete"), "{said}");
    }
    said
}

#[test]
fn she_stands_where_the_path_meets_the_corn_and_nobody_can_fight_her() {
    let (mut w, id) = begin();
    let here = monsters(&w, cell(0, 0));
    let girls = here.iter().filter(|&&m| name_of(&w, m) == GIRL).count();
    assert_eq!(girls, 1);
    for _ in 0..5 {
        tick(&mut w);
    }
    let here = monsters(&w, cell(0, 0));
    assert_eq!(here.iter().filter(|&&m| name_of(&w, m) == GIRL).count(), 1);
    let said = say(&mut w, id, "greet girl");
    assert!(said.contains("The goblins took me out of my bed"), "{said}");
    let said = say(&mut w, id, "attack girl");
    assert!(said.contains("can't bring yourself to"), "{said}");
    let said = say(&mut w, id, "turn in bones");
    assert!(said.contains("Will you HELP me?"), "{said}");
    lua::stop();
}

#[test]
fn ten_of_the_bedrooms_zombies_give_her_mothers_bones() {
    let (mut w, id) = begin();
    to_step(&mut w, id, 1);
    // one from anywhere else doesn't count
    let study = named("olgam_farmstead_farmhouse_study");
    go(&mut w, id, study);
    let m = made_in(&mut w, "zombie", study);
    kill(&mut w, id, m);
    go(&mut w, id, named(MASTER));
    for n in 0..10 {
        assert_eq!(carried(&mut w, id, BONES[0]), 0, "after {n}");
        let m = made_in(&mut w, "zombie", named(MASTER));
        kill(&mut w, id, m);
    }
    assert_eq!(carried(&mut w, id, BONES[0]), 1);
    // no second lot while she has them, and another if they're lost
    let m = made_in(&mut w, "zombie", named(MASTER));
    kill(&mut w, id, m);
    assert_eq!(carried(&mut w, id, BONES[0]), 1);
    lose(&mut w, id, BONES[0]);
    let m = made_in(&mut w, "zombie", named(MASTER));
    kill(&mut w, id, m);
    assert_eq!(carried(&mut w, id, BONES[0]), 1);
    go(&mut w, id, cell(0, 0));
    let said = say(&mut w, id, "turn in bones");
    assert!(said.contains("Tobin next"), "{said}");
    assert_eq!(carried(&mut w, id, BONES[0]), 0);
    lua::stop();
}

#[test]
fn two_sit_up_behind_the_beam_for_whoever_looks_for_her_brother() {
    let (mut w, id) = begin();
    let loft = named(LOFT);
    let pair = |w: &World| {
        let mut v = monsters(w, loft);
        v.retain(|&m| ["zombie", "wight"].contains(&name_of(w, m).as_str()));
        v
    };
    go(&mut w, id, loft);
    assert!(pair(&w).is_empty());
    go(&mut w, id, cell(0, 0));
    to_step(&mut w, id, 2);
    go(&mut w, id, loft);
    let two = pair(&w);
    assert_eq!(two.len(), 2);
    // walking out and in doesn't raise more
    go(&mut w, id, cell(0, 0));
    go(&mut w, id, loft);
    assert_eq!(pair(&w).len(), 2);
    kill(&mut w, id, two[0]);
    assert_eq!(carried(&mut w, id, BONES[1]), 0);
    lines(&mut w, id);
    kill(&mut w, id, two[1]);
    let said = lines(&mut w, id).join(" ");
    assert_eq!(carried(&mut w, id, BONES[1]), 1, "{said}");
    go(&mut w, id, cell(0, 0));
    go(&mut w, id, loft);
    assert!(pair(&w).is_empty(), "not for one who has the bones");
    lua::stop();
}

#[test]
fn her_father_lies_somewhere_in_the_pasture() {
    let (mut w, id) = begin();
    to_step(&mut w, id, 3);
    let mut found = 0;
    for x in 0..12 {
        for y in 0..8 {
            let key = named(&format!("olgam_bull_yard_{x}_{y}"));
            let seen = go(&mut w, id, key);
            if seen.contains("trampled corpse") {
                found += 1;
                let said = say(&mut w, id, "get corpse");
                assert_eq!(carried(&mut w, id, BONES[2]), 1, "{said}");
                assert!(!go(&mut w, id, key).contains("trampled corpse"));
            } else {
                say(&mut w, id, "get corpse");
                assert_eq!(carried(&mut w, id, BONES[2]), found);
            }
        }
    }
    assert_eq!(found, 1);
    lua::stop();
}

#[test]
fn a_poison_toad_of_the_pond_starts_fights_and_one_in_twelve_has_her_sister() {
    let (mut w, id) = begin();
    assert_eq!(
        known(&w, "giant poison toad").alignment,
        Alignment::ChaoticEvil
    );
    to_step(&mut w, id, 4);
    let bank = named("olgam_pond_5_1");
    go(&mut w, id, bank);
    // the cane toads never have her
    for _ in 0..60 {
        let m = made_in(&mut w, "giant cane toad", bank);
        kill(&mut w, id, m);
    }
    assert_eq!(carried(&mut w, id, BONES[3]), 0);
    let mut found = 0;
    for _ in 0..600 {
        let m = made_in(&mut w, "giant poison toad", bank);
        kill(&mut w, id, m);
        found += carried(&mut w, id, BONES[3]);
        lose(&mut w, id, BONES[3]);
    }
    assert!((25..=75).contains(&found), "{found} in 600");
    lua::stop();
}

fn sickles_by_the_grindstone(w: &World) -> usize {
    let n = item("rusty_sickle");
    let floor = &w.room_state[&named(GRINDSTONE)].items;
    floor.iter().filter(|i| i.item.0 == n).count()
}

#[test]
fn a_rusty_sickle_lies_in_the_barn_and_again_when_the_last_step_is_taken() {
    let (mut w, id) = begin();
    assert_eq!(sickles_by_the_grindstone(&w), 1);
    assert_eq!(w.items[&ItemNo(item("rusty_sickle"))].cost, 0);
    // what brought it is gone
    let left = monsters(&w, named(GRINDSTONE));
    assert!(left.iter().all(|&m| name_of(&w, m) != "murder of ravens"));
    // the nightly cleanup takes it
    for i in &mut w.room_state.get_mut(&named(GRINDSTONE)).unwrap().items {
        i.item = ItemNo(0);
    }
    w.wall += 3600;
    let said = to_step(&mut w, id, 5);
    assert!(said.contains("rusty one is in the barn"), "{said}");
    assert_eq!(sickles_by_the_grindstone(&w), 1);
    // and asking her again a moment later brings no more
    say(&mut w, id, "ask girl help");
    assert_eq!(sickles_by_the_grindstone(&w), 1);
    lua::stop();
}

/// The cells with a stalk in them.
fn stalks() -> Vec<RoomKey> {
    let t: Table = module("maze.corn").get("stalks").unwrap();
    let numbers: Table = module("maze.maze").get("number").unwrap();
    let map = cell(0, 0).map;
    t.pairs::<i64, bool>()
        .map(|p| RoomKey::new(map.0, numbers.get(p.unwrap().0).unwrap()))
        .collect()
}

#[test]
fn a_sickle_cuts_the_rotten_stalks_and_a_friends_in_hand_will_do() {
    let (mut w, id) = begin();
    let first = stalks();
    assert_eq!(first.len(), 12);
    let seen = go(&mut w, id, first[0]);
    assert!(seen.contains("tall, rotten cornstalk"), "{seen}");
    assert!(say(&mut w, id, "harvest corn").contains("need a sickle"));
    hand(&mut w, id, item("rusty_sickle"));
    let said = say(&mut w, id, "harvest corn");
    assert!(said.contains("stalk of defiled corn"), "{said}");
    assert_eq!(carried(&mut w, id, "defiled_corn"), 1);
    // it's gone from here, and one more stands somewhere else
    let now = stalks();
    assert_eq!(now.len(), 12);
    assert!(!now.contains(&first[0]));
    assert!(say(&mut w, id, "harvest corn").contains("None of the corn"));
    // somebody who only stands by with a sickle in hand is no friend; one she follows is
    lose(&mut w, id, "rusty_sickle");
    let other = join(&mut w, "Bryn", now[0], 8);
    go(&mut w, id, now[0]);
    plr(&mut w, other).weapon = ItemNo(item("rusty_sickle"));
    assert!(say(&mut w, id, "harvest corn").contains("need a sickle"));
    say(&mut w, other, "invite ayla");
    say(&mut w, id, "join bryn");
    let said = say(&mut w, id, "harvest corn");
    assert!(said.contains("stalk of defiled corn"), "{said}");
    lua::stop();
}

#[test]
fn her_own_bones_and_six_stalks_lay_her_to_rest() {
    let (mut w, id) = begin();
    go(&mut w, id, named(PIT));
    assert!(!go(&mut w, id, named(PIT)).contains("very small heap"));
    go(&mut w, id, cell(0, 0));
    to_step(&mut w, id, 5);
    let seen = go(&mut w, id, named(PIT));
    assert!(seen.contains("very small heap"), "{seen}");
    // not past the war-shaman
    empty(&mut w, named(PIT), ActiveMonsterId(0));
    let m = made_in(&mut w, "goblin war-shaman", named(PIT));
    assert!(say(&mut w, id, "get bones").contains("stands between you"));
    empty(&mut w, named(PIT), ActiveMonsterId(0));
    assert!(!monsters(&w, named(PIT)).contains(&m));
    say(&mut w, id, "get bones");
    assert_eq!(carried(&mut w, id, BONES[4]), 1);
    go(&mut w, id, cell(0, 0));
    for _ in 0..5 {
        hand(&mut w, id, item("defiled_corn"));
    }
    let said = say(&mut w, id, "turn in bones");
    assert!(said.contains("you've got 5"), "{said}");
    hand(&mut w, id, item("defiled_corn"));
    let said = say(&mut w, id, "turn in bones");
    assert!(said.contains("Goodnight"), "{said}");
    assert_eq!(carried(&mut w, id, BONES[4]), 0);
    assert_eq!(carried(&mut w, id, "defiled_corn"), 0);
    for line in ["greet girl", "ask girl help", "turn in bones"] {
        let said = say(&mut w, id, line);
        assert!(said.contains("looks asleep"), "{line}: {said}");
    }
    lua::stop();
}

// ---- the Bull ----

fn bull(w: &World) -> ActiveMonsterId {
    for x in 0..20 {
        for y in 0..20 {
            for m in monsters(w, cell(x, y)) {
                if name_of(w, m) == "Bull" {
                    return m;
                }
            }
        }
    }
    panic!("no Bull");
}

/// A walk of rooms of one open path, from where the Bull stands.
fn path(w: &World, from: RoomKey, len: usize) -> Vec<RoomKey> {
    let mut out = vec![from];
    while out.len() < len {
        let r = w.room(*out.last().unwrap()).unwrap();
        let next = r.exits[..4]
            .iter()
            .filter(|e| e.kind == silvermere_types::enums::ExitType::Normal && e.target.0 != 0)
            .map(|e| RoomKey::new(from.map.0, e.target.0))
            .find(|k| !out.contains(k) && w.room(*k).unwrap().name == r.name);
        match next {
            Some(k) => out.push(k),
            None => break,
        }
    }
    out
}

/// Ayla walks a path from the Bull's room, seven rooms on; whether he's in her room soon after.
fn hunted(with_corn: bool) -> (World, SessionId, bool) {
    let mut w = maze();
    w.wall += 3;
    tick(&mut w);
    let m = bull(&w);
    let start = (1..19)
        .flat_map(|x| (1..19).map(move |y| cell(x, y)))
        .find(|&k| w.room(k).is_some_and(|_| path(&w, k, 8).len() == 8))
        .unwrap();
    let walk = path(&w, start, 8);
    let id = join(
        &mut w,
        "Ayla",
        named("olgam_farmstead_cornfield_entrance"),
        7,
    );
    if with_corn {
        hand(&mut w, id, item("defiled_corn"));
    }
    for &k in &walk {
        go(&mut w, id, k);
        empty(&mut w, k, m);
    }
    // he comes across the first of her tracks
    place(&mut w, m, walk[0]);
    lines(&mut w, id);
    for _ in 0..9 {
        w.wall += 3;
        tick(&mut w);
        if at(&w, id) == room_of(&w, m) {
            return (w, id, true);
        }
    }
    (w, id, false)
}

#[test]
fn he_follows_the_tracks_of_whoever_carries_the_corn() {
    let (mut w, id, found) = hunted(true);
    assert!(found);
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("snuffles at the ground"), "{said}");
    lua::stop();
    // a step a tick, seven rooms: he'd have to be very lucky without tracks
    let caught = (0..4).filter(|_| {
        let (_, _, found) = hunted(false);
        lua::stop();
        found
    });
    assert!(caught.count() <= 1);
}
