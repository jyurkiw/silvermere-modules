//! Silvermere in the raid (raid/city.lua): who holds the city, how it falls and is freed, and the real
//! guards, sheriff and mayor coming back once each.

use crate::old_trade_road::{EAST, GATE, NORTH, SOUTH, WEST, exit, kill, named, world};
use crate::old_trade_road_bull_yard::{monsters, name_of, put};
use crate::old_trade_road_raid::{
    ask, bands, fire, going, half_minutes, nobody_in_the_way, pinned, raid, run, warchief,
};
use crate::old_trade_road_shrine::lines;

use silvermere_engine::World;
use silvermere_engine::combat::autocombat::background_energy;
use silvermere_engine::lua;
use silvermere_engine::monsters::generate::{self, Reason, Request};
use silvermere_engine::world::blank;
use silvermere_rules::rng::SeededRng;
use silvermere_types::flags::RoomFlags;
use silvermere_types::ids::{ActiveMonsterId, MonsterNo, RoomKey};

/// From the gate to the bank: Crown Street, Bridge Street, Silver Street and the inn on the corner.
const STREETS: [u32; 33] = [
    47, 449, 252, 251, 250, 245, 437, 438, 443, 444, 218, 216, 215, 214, 212, 378, 182, 184, 186,
    187, 188, 189, 190, 103, 104, 105, 106, 107, 253, 254, 311, 225, 297,
];
/// Off them: the sheriff's street, the rooms the mayor is also made in, and a guard post out of the way.
const OTHERS: [u32; 4] = [102, 101, 224, 8];

const GUARD: MonsterNo = MonsterNo(14);
const SHERIFF: MonsterNo = MonsterNo(40);
const MAYOR: MonsterNo = MonsterNo(784);

pub const BANK: RoomKey = RoomKey::new(1, 297);
const OFFICE: RoomKey = RoomKey::new(1, 102);
const POST: RoomKey = RoomKey::new(1, 245);
const FAR_POST: RoomKey = RoomKey::new(1, 8);
const BRIDGE_ST: RoomKey = RoomKey::new(1, 188);

fn city(n: u32) -> RoomKey {
    RoomKey::new(1, n)
}

/// The road's world with the way through Silvermere, and its guards, sheriff and mayor at home.
pub fn silvermere() -> World {
    let mut w = world();
    let state = w.room_state[&GATE].clone();
    for n in STREETS.into_iter().chain(OTHERS) {
        if n == 47 {
            continue;
        }
        let mut r = blank::clear_room(city(n));
        r.name = format!("Street {n}");
        r.maxmonsters = 5;
        w.rooms.insert(city(n), r);
        let mut st = state.clone();
        st.monsters = Default::default();
        (st.nummonsters, st.specalive) = (0, false);
        w.room_state.insert(city(n), st);
    }
    let mut join = |a: u32, there: i16, b: u32, back: i16| {
        w.rooms.get_mut(&city(a)).unwrap().exits[there as usize] = exit(b);
        w.rooms.get_mut(&city(b)).unwrap().exits[back as usize] = exit(a);
    };
    for pair in STREETS.windows(2) {
        join(pair[0], EAST, pair[1], WEST);
    }
    join(103, NORTH, 102, SOUTH);
    join(102, NORTH, 101, SOUTH);
    join(225, NORTH, 224, SOUTH);
    join(444, NORTH, 8, SOUTH);
    let like = w.monsters.values().next().unwrap().clone();
    for (kind, name) in [
        (GUARD, "guardsman"),
        (SHERIFF, "Sheriff Lionheart"),
        (MAYOR, "Mayor Godfrey"),
    ] {
        let mut m = like.clone();
        (m.number, m.name) = (kind, name.into());
        (m.namelist, m.maxalive, m.curalive, m.killed_at) = (0, 1, 0, 0);
        if kind == GUARD {
            m.maxalive = 70;
        }
        w.monsters.insert(kind, m);
    }
    for (n, kind) in [(102, SHERIFF), (101, MAYOR), (224, MAYOR), (297, MAYOR)] {
        w.rooms.get_mut(&city(n)).unwrap().specmon = kind;
    }
    w.rooms.get_mut(&BANK).unwrap().flags |= RoomFlags::PROTECTED;
    spawn(&mut w, OFFICE, SHERIFF).unwrap();
    spawn(&mut w, city(101), MAYOR).unwrap();
    spawn(&mut w, POST, GUARD).unwrap();
    spawn(&mut w, FAR_POST, GUARD).unwrap();
    w
}

/// As the game makes one: refused, or another in its place, if a script says so.
fn spawn(w: &mut World, at: RoomKey, kind: MonsterNo) -> Option<ActiveMonsterId> {
    let req = Request {
        areatype: 0,
        monnum: kind,
        minlevel: 0,
        maxlevel: 0x7FFF,
        owner: None,
        ally: false,
        force: false,
        reason: if kind == GUARD {
            Reason::Lair
        } else {
            Reason::Specmon
        },
    };
    generate::generate_monster(w, at, req)
}

fn count(w: &World, name: &str) -> usize {
    let mut n = 0;
    for key in w.room_state.keys() {
        n += monsters(w, *key)
            .into_iter()
            .filter(|&m| w.active_monsters.peek(m).unwrap().name.ends_with(name))
            .count();
    }
    n
}

fn of_kind(w: &World, kind: MonsterNo) -> usize {
    w.active_monsters
        .values()
        .filter(|m| m.knownnum == kind)
        .count()
}

fn protected(w: &mut World) -> bool {
    ask(w, "sm.room.flags(1, 297).protected")
}

fn stage(w: &mut World) -> String {
    ask(
        w,
        "EVENTS.running('raid') and EVENTS.running('raid').stage or 'over'",
    )
}

fn chiefs(w: &World) -> Vec<ActiveMonsterId> {
    monsters(w, BANK)
        .into_iter()
        .filter(|&m| ["Sheriff Lionheart", "Mayor Godfrey"].contains(&name_of(w, m).as_str()))
        .collect()
}

/// Half minutes with their fights: six combat rounds and ten medium ticks each.
pub fn fight(w: &mut World, n: usize) {
    for _ in 0..n {
        for _ in 0..2 {
            for _ in 0..3 {
                background_energy(w);
                // what the fast cycle does a second later: a caster's spell comes after its blow
                lua::run_after_blow(w);
            }
            for _ in 0..5 {
                w.wall += 3;
                fire(w, "medium_tick");
            }
        }
        fire(w, "long_tick");
    }
}

fn restored(w: &mut World) {
    assert!(protected(w), "the bank is protected again");
    assert_eq!(
        (of_kind(w, SHERIFF), of_kind(w, MAYOR)),
        (1, 1),
        "one of each"
    );
    assert_eq!((count(w, "city guard"), count(w, "watchman")), (0, 0));
    assert_eq!(
        (count(w, "Sheriff Lionheart"), count(w, "Mayor Godfrey")),
        (1, 1)
    );
    let new = spawn(w, FAR_POST, GUARD).expect("guards are made again");
    assert_eq!(w.active_monsters.peek(new).unwrap().knownnum, GUARD);
}

#[test]
fn the_raids_own_guards_take_the_real_ones_places() {
    let (mut w, _) = raid(GATE);
    assert_eq!(
        (of_kind(&w, SHERIFF), of_kind(&w, MAYOR)),
        (0, 0),
        "they're away"
    );
    let there = chiefs(&w);
    assert_eq!(there.len(), 2);
    let hp: Vec<i32> = there
        .iter()
        .map(|&m| w.active_monsters.peek(m).unwrap().hp as i32)
        .collect();
    assert_eq!(hp, [500, 250]);
    assert!(!protected(&mut w), "or nobody could fight in the bank");
    assert_eq!(bands(&mut w, "post"), (9, 11));
    assert_eq!(monsters(&w, city(184)).len(), 2);
    assert!(pinned(&w, monsters(&w, POST)[0]));
    assert_eq!(count(&w, "watchman"), 3);
    // the game makes no guard on the raiders' way, no sheriff and no mayor, and elsewhere a weaker guard
    assert!(spawn(&mut w, POST, GUARD).is_none());
    assert!(spawn(&mut w, OFFICE, SHERIFF).is_none());
    assert!(spawn(&mut w, BANK, MAYOR).is_none());
    let lent = spawn(&mut w, city(214), GUARD).unwrap();
    assert!(name_of(&w, lent).ends_with("city guard"));
    // nobody in the raid heals by itself
    for m in w.active_monsters.values() {
        if [
            "city guard",
            "watchman",
            "Sheriff Lionheart",
            "Mayor Godfrey",
        ]
        .iter()
        .any(|n| m.name.ends_with(n))
        {
            assert_eq!(m.hpregen, 0, "{}", m.name);
        }
    }
    run(&mut w, "EVENTS.stop('raid')");
    restored(&mut w);
    assert!(
        w.active_monsters.peek(lent).is_none(),
        "those lent go home too"
    );
    lua::stop();
}

#[test]
fn a_post_is_filled_seven_and_a_half_minutes_after_it_falls() {
    let (mut w, id) = raid(GATE);
    let guard = monsters(&w, POST)[0];
    kill(&mut w, id, guard);
    half_minutes(&mut w, 1);
    assert!(monsters(&w, POST).is_empty());
    half_minutes(&mut w, 14);
    assert!(monsters(&w, POST).is_empty());
    half_minutes(&mut w, 1);
    assert_eq!(monsters(&w, POST).len(), 1);
    lua::stop();
}

#[test]
fn watchmen_go_out_in_threes_and_leave_room_on_the_bridge() {
    let (mut w, id) = raid(GATE);
    // no raiders: only the watch is on the road
    let mut most = 0;
    for _ in 0..40 {
        run(
            &mut w,
            "for _, b in ipairs(EVENTS.running('raid'):bands('raiders')) do b:dismiss() end",
        );
        half_minutes(&mut w, 1);
        most = most.max(count(&w, "watchman"));
    }
    assert_eq!(most, 12);
    let at = |name: &str| {
        let there = monsters(&w, named(name));
        there
            .iter()
            .filter(|&&m| name_of(&w, m).ends_with("watchman"))
            .count()
    };
    assert_eq!((at("western_bridge"), at("western_bridge_south")), (6, 6));
    put(&mut w, id, GATE);
    lua::stop();
}

#[test]
fn both_dead_and_silvermere_is_taken_until_nobody_holds_it() {
    let (mut w, id) = raid(GATE);
    nobody_in_the_way(&mut w);
    put(&mut w, id, city(101));
    // six of them at the bank's door
    run(
        &mut w,
        "local ev = EVENTS.running('raid') B = ev:bands('raiders')[1] B:go_to(1, 188)",
    );
    half_minutes(&mut w, 42);
    let seen = lines(&mut w, id).join("\n");
    assert!(
        seen.contains("Bells begin to ring along the west wall."),
        "{seen}"
    );
    let two = chiefs(&w);
    kill(&mut w, id, two[0]);
    half_minutes(&mut w, 1);
    assert_eq!(stage(&mut w), "march", "one of them still stands");
    kill(&mut w, id, two[1]);
    half_minutes(&mut w, 1);
    assert_eq!(stage(&mut w), "taken");
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("The bells stop."), "{seen}");
    // no guard is made anywhere, not even a weaker one
    assert!(spawn(&mut w, FAR_POST, GUARD).is_none());
    let holds = monsters(&w, BRIDGE_ST);
    assert!(!holds.is_empty());
    half_minutes(&mut w, 20);
    assert_eq!(stage(&mut w), "taken");
    // everybody in the bank and on Bridge Street dead: it's free, and it's over once the guards have
    // hunted down the rest
    // more come every 2 minutes, so it takes a moment when none are there
    for _ in 0..8 {
        for n in [297, 184, 186, 187, 188, 189, 190, 103] {
            for m in monsters(&w, city(n)) {
                kill(&mut w, id, m);
            }
        }
        half_minutes(&mut w, 1);
        if stage(&mut w) != "taken" {
            break;
        }
    }
    assert!(["hunt", "over"].contains(&stage(&mut w).as_str()));
    assert!(warchief(&w).is_none(), "the warchief leaves");
    fight(&mut w, 60);
    assert!(!going(&mut w));
    restored(&mut w);
    lua::stop();
}

#[test]
fn a_taken_city_outlasts_the_two_hours_and_its_raiders_are_let_go_a_third_from_the_end() {
    let (mut w, id) = raid(GATE);
    put(&mut w, id, named("command_tent"));
    run(&mut w, "EVENTS.stop('raid')");
    run(&mut w, "assert(EVENTS.start('raid', { stage = 'taken' }))");
    assert!(chiefs(&w).is_empty());
    assert_eq!(monsters(&w, BANK).len(), 6);
    nobody_in_the_way(&mut w);
    half_minutes(&mut w, 245);
    assert_eq!(stage(&mut w), "taken");
    assert!(
        warchief(&w).is_none(),
        "he leaves at two hours all the same"
    );
    let mut held: Vec<ActiveMonsterId> = Vec::new();
    for n in STREETS {
        held.extend(monsters(&w, city(n)).into_iter().filter(|&m| pinned(&w, m)));
    }
    let all: i64 = ask(&mut w, "EVENTS.running('raid').data.last");
    assert!(all >= 12, "{all}");
    let raiders: Vec<ActiveMonsterId> = held
        .into_iter()
        .filter(|&m| !name_of(&w, m).contains("guard"))
        .collect();
    // the bank's six are last, so it stays taken
    let bank = monsters(&w, BANK);
    let mut left = raiders.len();
    for m in raiders.iter().copied().filter(|m| !bank.contains(m)) {
        kill(&mut w, id, m);
        left -= 1;
        half_minutes(&mut w, 1);
        let last = pinned(&w, bank[0]);
        assert_eq!(last, 3 * left as i64 > all, "{left} of {all}");
        assert_eq!(stage(&mut w), "taken", "asleep they hold it as well");
        if !last {
            break;
        }
    }
    lua::stop();
}

#[test]
fn the_warchiefs_death_brings_the_real_guards_back_at_once() {
    let (mut w, id) = raid(GATE);
    put(&mut w, id, named("command_tent"));
    run(&mut w, "EVENTS.stop('raid')");
    run(&mut w, "assert(EVENTS.start('raid', { stage = 'taken' }))");
    half_minutes(&mut w, 1);
    let boss = warchief(&w).unwrap();
    kill(&mut w, id, boss);
    w.wall += 3;
    fire(&mut w, "medium_tick");
    assert_eq!(stage(&mut w), "hunt");
    assert_eq!((of_kind(&w, SHERIFF), of_kind(&w, MAYOR)), (1, 1));
    // there are raiders in the bank, so it's still open to a fight
    assert!(!protected(&mut w));
    fight(&mut w, 40);
    assert!(!going(&mut w), "{}", stage(&mut w));
    restored(&mut w);
    assert_eq!(count(&w, "guardsman"), 2, "the hunters have gone home");
    lua::stop();
}

#[test]
fn a_restart_in_a_raid_opens_the_bank_again() {
    let (mut w, _) = raid(GATE);
    half_minutes(&mut w, 2);
    let hurt = chiefs(&w)[0];
    w.active_monsters.peek_mut(hurt).unwrap().hp = 77;
    half_minutes(&mut w, 1);
    lua::stop();
    for key in w.room_state.keys().copied().collect::<Vec<_>>() {
        for m in monsters(&w, key) {
            silvermere_engine::monsters::owned::despawn(&mut w, m);
        }
    }
    w.rooms.get_mut(&BANK).unwrap().flags |= RoomFlags::PROTECTED;
    lua::start(&mut w).expect("the pack starts again");
    // the server filled its rooms before the event was back
    spawn(&mut w, BANK, MAYOR);
    spawn(&mut w, POST, GUARD);
    half_minutes(&mut w, 1);
    assert!(!protected(&mut w));
    let there = chiefs(&w);
    assert_eq!(there.len(), 2, "one mayor");
    assert_eq!(w.active_monsters.peek(there[0]).unwrap().hp, 77);
    assert_eq!((of_kind(&w, GUARD), of_kind(&w, MAYOR)), (0, 0));
    lua::stop();
}

/// The whole raid with nobody helping, as goatpath/raid.py runs it: 70% of cities fall there. Not a check,
/// it takes minutes: `RAIDS=40 cargo test -- --ignored raids_nobody_stops --nocapture`. SHERIFF is his hit
/// points, SEED the first raid's dice, FREED goes on until a taken city is free again, and TUNE a line of Lua on `city`, as `city.POST_BACK = 20`.
#[test]
#[ignore]
fn raids_nobody_stops() {
    let n = std::env::var("RAIDS").map_or(10, |n| n.parse().unwrap());
    let (mut fell, mut at) = (0, Vec::new());
    let from: u64 = std::env::var("SEED").map_or(1, |s| s.parse().unwrap());
    for seed in from..from + n {
        // the test world's dice always start the same
        let (mut w, id) = raid(GATE);
        w.rng = SeededRng::new(seed);
        if let Ok(hp) = std::env::var("SHERIFF") {
            run(&mut w, "EVENTS.stop('raid')");
            for m in w.monsters.values_mut() {
                if m.name == "Sheriff Lionheart" && m.hpregen == 0 {
                    m.maxhp = hp.parse().unwrap();
                }
            }
            run(&mut w, "assert(EVENTS.start('raid'))");
        }
        if let Ok(code) = std::env::var("TUNE") {
            run(
                &mut w,
                &format!("local city = sm.require('packs.old_trade_road.raid.city') {code}"),
            );
        }
        put(&mut w, id, named("command_tent"));
        let mut most = 0;
        for t in 1..=239 {
            fight(&mut w, 1);
            most = most.max(w.active_monsters.values().count());
            if stage(&mut w) == "taken" {
                fell += 1;
                at.push(t / 2);
                // and how long until the army has it back, with FREED set
                let mut held = 0;
                while std::env::var("FREED").is_ok() && going(&mut w) && held < 480 {
                    fight(&mut w, 1);
                    held += 1;
                }
                if held > 0 {
                    eprintln!("freed {} after {}", !going(&mut w), held / 2);
                }
                break;
            }
        }
        eprintln!("{}: {:?} most {most}", stage(&mut w), at.last());
        lua::stop();
    }
    at.sort();
    eprintln!(
        "{fell} of {n} fell, half within {:?} minutes",
        at.get(at.len() / 2)
    );
}

/// A kind's average damage a round on another, over 400 rounds with nobody there.
fn damage(w: &mut World, from: &str, on: &str) -> f64 {
    let kind = |name: &str| {
        let them = w.monsters.values().filter(|m| m.name == name);
        them.map(|m| m.number.0).max().unwrap()
    };
    let spec = |n: i32| {
        format!("sm.room.spawn(1, 215, {{ monster = {n}, no_delay = true, crowd = true }})")
    };
    let (a, b) = (spec(kind(from)), spec(kind(on)));
    run(w, &format!("A, B = {a}, {b} A:pin() B:pin()"));
    let (a, b) = (
        ActiveMonsterId(ask(w, "A.id")),
        ActiveMonsterId(ask(w, "B.id")),
    );
    let mut sum = 0;
    for _ in 0..400 {
        for m in [a, b] {
            let m = w.active_monsters.peek_mut(m).unwrap();
            (m.hp, m.maxhp) = (9000, 9000);
        }
        run(w, "A:attack(B, { wild = true, unseen = true })");
        background_energy(w);
        lua::run_after_blow(w);
        sum += 9000 - i32::from(w.active_monsters.peek(b).unwrap().hp);
    }
    for m in [a, b] {
        silvermere_engine::monsters::owned::despawn(w, m);
    }
    f64::from(sum) / 400.0
}

/// The game has a monster cast at players only; the tribes' casters cast at the city's defenders too, or
/// the raid can't hurt the sheriff.
#[test]
fn the_tribes_casters_cast_at_monsters() {
    let (mut w, _) = raid(GATE);
    run(&mut w, "EVENTS.stop('raid')");
    // goatpath/balance.py: 4.3, 6.1 and 4.0 a round
    for (caster, least, most) in [
        ("goblin shaman", 3.0, 5.5),
        ("orc mage", 4.5, 7.5),
        ("orc priest", 2.7, 5.3),
    ] {
        let dealt = damage(&mut w, caster, "city guard");
        assert!((least..most).contains(&dealt), "{caster} {dealt}");
    }
    let sword = damage(&mut w, "orc warrior", "city guard");
    assert!((4.0..7.0).contains(&sword), "{sword}");
    lua::stop();
}

/// How a sysop tries it out (debug.md), each line typed.
#[test]
fn a_sysop_starts_each_stage_and_ends_it_by_command() {
    let (mut w, id) = raid(GATE);
    crate::events::make_sysop(&mut w, id, "Ayla");
    let type_it = |w: &mut World, line: &str| {
        crate::casting::plr(w, id).delay = 0;
        crate::events::typed(w, id, line).join(" ")
    };
    let said = type_it(&mut w, "#debug end event raid");
    assert!(said.contains("raid ends."), "{said}");
    assert!(!going(&mut w));
    restored(&mut w);
    let said = type_it(&mut w, "#debug spawn event");
    assert!(said.contains("raid: hunt, march, taken"), "{said}");
    for (line, expected) in [
        ("#debug spawn event raid", "march"),
        ("#debug spawn event raid fast", "march"),
        ("#debug spawn event raid small", "march"),
        ("#debug spawn event raid taken", "taken"),
    ] {
        let said = type_it(&mut w, line);
        assert!(said.contains("raid begins."), "{line}: {said}");
        assert_eq!(stage(&mut w), expected, "{line}");
        assert!(warchief(&w).is_some(), "{line}");
        assert_eq!(chiefs(&w).len(), if expected == "taken" { 0 } else { 2 });
        type_it(&mut w, "#debug end event raid");
        assert!(!going(&mut w), "{line}");
    }
    type_it(&mut w, "#debug spawn event raid taken");
    type_it(&mut w, "sys events stage raid hunt");
    assert_eq!(stage(&mut w), "hunt");
    lua::stop();
}

#[test]
fn an_hour_after_it_falls_the_royal_army_takes_it_back() {
    let (mut w, id) = raid(GATE);
    put(&mut w, id, named("command_tent"));
    run(&mut w, "EVENTS.stop('raid')");
    run(&mut w, "assert(EVENTS.start('raid', { stage = 'taken' }))");
    nobody_in_the_way(&mut w);
    half_minutes(&mut w, 119);
    assert_eq!(bands(&mut w, "army").0, 0);
    lines(&mut w, id);
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "army"), (1, 9));
    assert!(lines(&mut w, id).join(" ").contains("A trumpet sounds"));
    half_minutes(&mut w, 40);
    assert_eq!(bands(&mut w, "army").0, 3, "one every 10 minutes");
    lua::stop();
}

#[test]
fn the_army_frees_a_city_no_player_goes_near() {
    let (mut w, id) = raid(GATE);
    put(&mut w, id, named("command_tent"));
    run(&mut w, "EVENTS.stop('raid')");
    run(&mut w, "assert(EVENTS.start('raid', { stage = 'taken' }))");
    // six in the bank, six more on Bridge Street, and no others on the way
    run(
        &mut w,
        "sm.require('packs.old_trade_road.raid.raid').MOST = 0
         sm.require('packs.old_trade_road.raid.counter_attack').AFTER = 2
         for _, b in ipairs(EVENTS.running('raid'):bands('raiders')) do
           if b:where() ~= 1 then b:go_to(1, 188) end
         end",
    );
    let mut waited = 0;
    while going(&mut w) {
        fight(&mut w, 1);
        waited += 1;
        assert!(waited < 200, "{}", stage(&mut w));
    }
    assert!(waited > 30, "it's 68 rooms from the camp: {waited}");
    restored(&mut w);
    lua::stop();
}

#[test]
fn a_sysop_can_send_the_soldiers_and_the_army_at_once() {
    let (mut w, id) = raid(GATE);
    crate::events::make_sysop(&mut w, id, "Ayla");
    put(&mut w, id, named("command_tent"));
    let type_it = |w: &mut World, line: &str| crate::events::typed(w, id, line).join(" ");
    let said = type_it(&mut w, "#debug raid army");
    assert!(said.contains("hasn't fallen"), "{said}");
    type_it(&mut w, "#debug raid message");
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "soldiers").1, 8);
    let said = type_it(&mut w, "#debug raid message");
    assert!(said.contains("already"), "{said}");
    type_it(&mut w, "#debug end event raid");
    type_it(&mut w, "#debug spawn event raid taken");
    let said = type_it(&mut w, "#debug raid army");
    assert!(said.contains("marches"), "{said}");
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "army"), (1, 9));
    half_minutes(&mut w, 20);
    assert_eq!(bands(&mut w, "army").0, 2, "and then every 10 minutes");
    type_it(&mut w, "#debug end event raid");
    let said = type_it(&mut w, "#debug raid army");
    assert!(said.contains("There's no raid."), "{said}");
    lua::stop();
}
