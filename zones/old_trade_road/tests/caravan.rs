//! The trade caravan (caravan/), from the wagon yard at Fourways to the park round the Fountain: who goes with it,
//! what comes out at it, what's left of it when it's killed, and how often it gets there by itself.

use crate::old_trade_road::{EAST, NORTH, SOUTH, WEST, exit, kill, named, shelves};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put};
use crate::old_trade_road_goatpath::medium_tick;
use crate::old_trade_road_raid::{ask, fire, half_minutes, run};
use crate::old_trade_road_raid_city::{fight, silvermere};
use crate::old_trade_road_shrine::lines;

use silvermere_engine::combat::autocombat::background_energy;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua;
use silvermere_engine::world::blank;
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

/// From the Western Gate to the Fountain: Westwall Street and Oak Street.
const WAY: [u32; 28] = [
    47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 346, 347, 321, 322, 318, 234, 233, 232, 231,
    229, 79, 80, 78, 114, 132, 140,
];
/// The park: the Fountain's other three sides, and the rooms in its corners.
const FOUNTAIN: u32 = 140;
pub const PARK: [u32; 4] = [131, 136, 120, 133];
const SIDES: [u32; 3] = [139, 134, 135];

pub const EVENT: &str = "EVENTS.running('trade_caravan')";

pub fn city(n: u32) -> RoomKey {
    RoomKey::new(1, n)
}

/// Silvermere with the way to the park.
fn world() -> World {
    let mut w = silvermere();
    let like = w.room_state[&city(48)].clone();
    for n in WAY.into_iter().skip(1).chain(PARK).chain(SIDES) {
        let mut r = blank::clear_room(city(n));
        r.name = format!("Street {n}");
        r.maxmonsters = 5;
        w.rooms.insert(city(n), r);
        w.room_state.insert(city(n), like.clone());
    }
    let mut join = |a: u32, there: i16, b: u32, back: i16| {
        w.rooms.get_mut(&city(a)).unwrap().exits[there as usize] = exit(b);
        w.rooms.get_mut(&city(b)).unwrap().exits[back as usize] = exit(a);
    };
    for pair in WAY.windows(2) {
        // south along the wall, and then east
        let (there, back) = if pair[1] <= 58 {
            (SOUTH, NORTH)
        } else {
            (EAST, WEST)
        };
        join(pair[0], there, pair[1], back);
    }
    join(FOUNTAIN, NORTH, 139, SOUTH);
    join(FOUNTAIN, SOUTH, 134, NORTH);
    join(FOUNTAIN, EAST, 135, WEST);
    join(139, EAST, 136, WEST);
    join(139, WEST, 131, EAST);
    join(134, EAST, 120, WEST);
    join(134, WEST, 133, EAST);
    w
}

/// A caravan of `n` loading in the yard, with Ayla at `at`.
pub fn caravan(n: usize, at: RoomKey) -> (World, SessionId) {
    let mut w = world();
    let id = player(&mut w, "Ayla", at);
    half_minutes(&mut w, 1);
    lines(&mut w, id);
    begin(&mut w, n);
    (w, id)
}

fn begin(w: &mut World, n: usize) {
    let pct = if n == 4 { 100 } else { 0 };
    run(
        w,
        &format!(
            "sm.require('packs.old_trade_road.caravan.caravan').FOUR_PCT = {pct}
             assert(EVENTS.start('trade_caravan'))"
        ),
    );
}

fn going(w: &mut World) -> bool {
    ask(w, &format!("{EVENT} ~= nil"))
}

pub fn stage(w: &mut World) -> String {
    ask(w, &format!("{EVENT} and {EVENT}.stage or 'over'"))
}

pub fn no_ambushes(w: &mut World) {
    run(w, &format!("{EVENT}.data.places = {{}}"));
}

fn yard() -> RoomKey {
    named("fourways_wagon_yard")
}

/// Those in a room whose names end so.
pub fn at(w: &World, room: RoomKey, who: &str) -> Vec<ActiveMonsterId> {
    let here = monsters(w, room).into_iter();
    here.filter(|&m| name_of(w, m).ends_with(who)).collect()
}

pub fn all(w: &World, who: &str) -> Vec<(ActiveMonsterId, RoomKey)> {
    let rooms: Vec<RoomKey> = w.rooms.keys().copied().collect();
    let mut out = Vec::new();
    for r in rooms {
        out.extend(at(w, r, who).into_iter().map(|m| (m, r)));
    }
    out
}

#[test]
fn it_goes_to_the_park() {
    let (mut w, _) = caravan(4, city(8));
    for _ in 0..19 {
        half_minutes(&mut w, 1);
    }
    assert_eq!(stage(&mut w), "loading");
    assert_eq!(at(&w, yard(), "trade wagon").len(), 4);
    assert_eq!(at(&w, yard(), "merchant").len(), 8);
    half_minutes(&mut w, 1);
    assert_eq!(stage(&mut w), "road");
    no_ambushes(&mut w);
    let mut ticks = 0;
    while stage(&mut w) == "road" {
        half_minutes(&mut w, 1);
        ticks += 1;
        assert!(ticks < 400);
    }
    eprintln!("{ticks} half minutes");
    for n in PARK {
        assert_eq!(at(&w, city(n), "trade wagon").len(), 1, "{n}");
        assert_eq!(at(&w, city(n), "merchant").len(), 2);
        assert!((2..=3).contains(&at(&w, city(n), "caravan guard").len()));
    }
    assert!(ask::<bool>(
        &mut w,
        &format!("{EVENT}.data.all_wagons and {EVENT}.data.all_merchants")
    ));
    half_minutes(&mut w, 119);
    assert!(going(&mut w));
    half_minutes(&mut w, 2);
    assert!(!going(&mut w));
    assert!(all(&w, "trade wagon").is_empty() && all(&w, "merchant").is_empty());
    lua::stop();
}

/// Out of the yard, with nothing coming out at it.
pub fn on_the_road(w: &mut World, n: usize) {
    run(w, &format!("{EVENT}:go('road')"));
    no_ambushes(w);
    half_minutes(w, n);
}

/// What's on a room's floor.
pub fn floor(w: &World, room: RoomKey) -> Vec<i32> {
    let there = w.room_state[&room].items.iter().map(|i| i.item.0);
    there.filter(|&n| n != 0).collect()
}

fn kind(w: &World, name: &str) -> i32 {
    // the pack's own come after the fixture's of the same name
    let them = w.monsters.values().filter(|m| m.name == name);
    them.map(|m| m.number.0).max().unwrap()
}

fn spawn(w: &mut World, room: RoomKey, name: &str) -> ActiveMonsterId {
    let n = kind(w, name);
    let before = monsters(w, room);
    run(
        w,
        &format!(
            "assert(sm.room.spawn({}, {}, {{ monster = {n}, no_delay = true, crowd = true }}))",
            room.map.0, room.room.0
        ),
    );
    let mut now = monsters(w, room).into_iter();
    now.find(|m| !before.contains(m)).unwrap()
}

pub fn dies(w: &mut World, m: ActiveMonsterId) {
    run(w, &format!("sm.monster({}):damage(30000)", m.0));
}

fn rounds(w: &mut World, n: usize) {
    for _ in 0..n {
        background_energy(w);
    }
}

pub fn restart(w: &mut World) {
    lua::stop();
    lua::start(w).expect("it loads again");
}

fn hp(w: &World, m: ActiveMonsterId) -> i32 {
    w.active_monsters.peek(m).map_or(0, |m| i32::from(m.hp))
}

#[test]
fn who_goes_and_what_is_heard() {
    let (mut w, id) = caravan(3, city(8));
    put(&mut w, id, named("fourways_crossroads"));
    run(&mut w, "EVENTS.stop('trade_caravan')");
    lines(&mut w, id);
    begin(&mut w, 3);
    assert!(
        lines(&mut w, id)
            .join(" ")
            .contains("A bell goes in the wagon yard")
    );
    assert_eq!(at(&w, yard(), "trade wagon").len(), 3);
    assert!((3..=6).contains(&at(&w, yard(), "merchant").len()));
    assert!(monsters(&w, yard()).len() <= 15);
    // nobody robs it in the yard
    let protected = format!("sm.room.flags({}, {}).protected", 18, yard().room.0);
    assert!(ask::<bool>(&mut w, &protected));
    half_minutes(&mut w, 11);
    let said = lines(&mut w, id).join(" ");
    assert!(
        said.contains("A horn sounds, somewhere up on the hills."),
        "{said}"
    );
    assert!(!said.contains("One answers it"));
    on_the_road(&mut w, 8);
    assert!(
        !ask::<bool>(&mut w, &protected),
        "the last has left the yard"
    );
    let guards = all(&w, "caravan guard");
    assert!((6..=9).contains(&guards.len()), "{}", guards.len());
    // each with its own wagon, and a wagon to a room
    for (_, room) in guards {
        assert_eq!(at(&w, room, "trade wagon").len(), 1);
    }
    run(&mut w, "EVENTS.stop('trade_caravan')");
    assert!(all(&w, "trade wagon").is_empty() && all(&w, "caravan guard").is_empty());
    lines(&mut w, id);
    begin(&mut w, 4);
    half_minutes(&mut w, 11);
    assert!(lines(&mut w, id).join(" ").contains("One answers it"));
    lua::stop();
}

// 13 to 21 hours from start to start, with somebody on, and never in a raid.
#[test]
fn when_it_goes() {
    let mut w = world();
    let id = player(&mut w, "Ayla", city(8));
    half_minutes(&mut w, 2);
    let left = "EVENTS.due('trade_caravan') - sm.now()";
    let first: i64 = ask(&mut w, left);
    assert!((13 * 3600..=21 * 3600).contains(&first), "{first}");
    // its own clock would start another
    run(
        &mut w,
        "assert(EVENTS.start('raid')) EVENTS.due_in('raid', 100000)",
    );
    w.wall += first;
    half_minutes(&mut w, 2);
    assert!(!going(&mut w), "there's a raid");
    run(&mut w, "EVENTS.stop('raid')");
    half_minutes(&mut w, 1);
    assert!(going(&mut w));
    let next: i64 = ask(&mut w, left);
    assert!((13 * 3600 - 60..=21 * 3600).contains(&next), "{next}");
    // one that begins while it loads keeps it in the yard
    run(
        &mut w,
        "assert(EVENTS.start('raid')) EVENTS.due_in('raid', 100000)",
    );
    half_minutes(&mut w, 25);
    assert_eq!(stage(&mut w), "loading");
    run(&mut w, "EVENTS.stop('raid')");
    half_minutes(&mut w, 1);
    assert_eq!(stage(&mut w), "road");
    // and with it on the road, a raid can begin
    run(&mut w, "assert(EVENTS.start('raid'))");
    assert!(going(&mut w));
    assert!(ask::<bool>(&mut w, "EVENTS.running('raid') ~= nil"));
    lines(&mut w, id);
    lua::stop();
}

#[test]
fn packs_come_out_at_every_wagon() {
    let (mut w, id) = caravan(3, city(8));
    on_the_road(&mut w, 0);
    let came = |w: &World, names: &[&str]| -> usize { names.iter().map(|n| all(w, n).len()).sum() };
    let north = [
        "gnoll scout",
        "gnoll axeman",
        "hobgoblin",
        "orc warrior",
        "orc berserker",
    ];
    half_minutes(&mut w, 20);
    let before = came(&w, &north);
    run(&mut w, &format!("{EVENT}.data.places = {{ 1 }}"));
    // off in a room that they come out in
    let front = all(&w, "trade wagon")
        .iter()
        .map(|x| x.1)
        .min_by_key(|r| r.room.0)
        .unwrap();
    put(&mut w, id, front);
    lines(&mut w, id);
    half_minutes(&mut w, 1);
    let packs = came(&w, &north) - before;
    assert!((9..=15).contains(&packs), "{packs}");
    for (_, room) in all(&w, "trade wagon") {
        let here = monsters(&w, room).len();
        assert!(here >= 1 + 1 + 2 + 3, "{here}");
    }
    let said = ask::<usize>(&mut w, &format!("#{EVENT}:bands('pack')"));
    assert_eq!(said, 3);
    // what comes out of an ambush pays three times its coins, and 2 gold (ambush.lua)
    let out: i32 = ask(
        &mut w,
        &format!("{EVENT}:bands('pack')[1]:monsters()[1].id"),
    );
    let out = ActiveMonsterId(out);
    let mon = w.active_monsters.peek_mut(out).unwrap();
    mon.cash = silvermere_types::records::Coins {
        gold: 1,
        ..Default::default()
    };
    let room = RoomKey::new(mon.map.0, mon.room.0);
    w.room_state.get_mut(&room).unwrap().coins = Default::default();
    kill(&mut w, id, out);
    assert_eq!(w.room_state[&room].coins.gold, 5);
    lua::stop();
}

// By itself, both ways: what lives on the road is its enemy, and the royal army isn't.
#[test]
fn the_roads_monsters_are_its_enemies() {
    let (mut w, _) = caravan(3, city(8));
    on_the_road(&mut w, 12);
    let (_, room) = all(&w, "trade wagon")[0];
    let soldier = spawn(&mut w, room, "royal army soldier");
    let toad = spawn(&mut w, room, "giant cane toad");
    rounds(&mut w, 4);
    let after = |w: &World, m| w.monster_targets.get(&m).copied();
    assert_eq!(after(&w, soldier), None);
    assert!(after(&w, toad).is_some() || hp(&w, toad) == 0);
    for (g, r) in all(&w, "caravan guard") {
        if r == room && hp(&w, toad) > 0 {
            assert_eq!(after(&w, g), Some(toad));
        }
    }
    lua::stop();
}

#[test]
fn whoever_attacks_one_has_them_all_on_them() {
    let (mut w, id) = caravan(3, city(8));
    on_the_road(&mut w, 12);
    let (wagon, room) = all(&w, "trade wagon")[0];
    put(&mut w, id, room);
    crate::casting::plr(&mut w, id).evil = 0;
    let people: Vec<_> = monsters(&w, room)
        .into_iter()
        .filter(|&m| m != wagon)
        .collect();
    assert!(people.len() >= 3);
    lines(&mut w, id);
    execute_input(&mut w, id, "attack wagon", false);
    let said = lines(&mut w, id).join(" ");
    assert!(said.contains("*Combat Engaged*"), "{said}");
    for m in people {
        let on = w.active_monsters.peek(m).unwrap().following.to_string();
        assert_eq!(on, "Ayla", "{}", name_of(&w, m));
    }
    assert_eq!(crate::casting::plr(&mut w, id).evil, 10);
    lua::stop();
}

// Spells of one player's on one of them (the engine refuses those on a room or a party); a wagon takes none.
#[test]
fn nobody_heals_and_nothing_mends_a_wagon() {
    let (mut w, _) = caravan(3, city(8));
    on_the_road(&mut w, 12);
    let takes = silvermere_engine::monsters::owned::takes_friendly_spells;
    for (who, helped) in [
        ("trade wagon", false),
        ("merchant", true),
        ("caravan guard", true),
    ] {
        let (m, _) = all(&w, who)[0];
        assert_eq!(takes(&w, m), helped, "{who}");
        let known = w.active_monsters.peek(m).unwrap().knownnum;
        assert_eq!(w.monsters[&known].hpregen, 0, "{who}");
    }
    lua::stop();
}

/// A caravan on the road, and its first wagon with the room it's in.
fn there() -> (World, SessionId, ActiveMonsterId, RoomKey) {
    let (mut w, id) = caravan(3, city(8));
    on_the_road(&mut w, 12);
    run(
        &mut w,
        "SPILLED = {} sm.on('old_trade_road:wagon_spilled', function(map, room, items)
           SPILLED[#SPILLED + 1] = map .. '/' .. room .. ' ' .. #items end)",
    );
    let (wagon, room) = all(&w, "trade wagon")[0];
    (w, id, wagon, room)
}

/// The room's burning wagon and what it spilled.
fn spilled(w: &mut World, room: RoomKey) {
    let there = floor(w, room);
    assert!((1..=3).contains(&there.len()), "{there:?}");
    let [good, ..] = shelves();
    assert!(
        there.iter().all(|n| good.iter().any(|g| g.0 == *n)),
        "{there:?}"
    );
    let said: String = ask(w, "table.concat(SPILLED, ' ')");
    assert_eq!(said, format!("18/{} {}", room.room.0, there.len()));
    assert_eq!(burning(w, room), 1);
    assert!(at(w, room, "trade wagon").is_empty());
}

fn burning(w: &mut World, room: RoomKey) -> i64 {
    ask(
        w,
        &format!(
            "sm.require('packs.old_trade_road.caravan.burning').here({}, {})",
            room.map.0, room.room.0
        ),
    )
}

// The same things are left whoever does it: a player, a monster with nobody there, or a fire.
#[test]
fn a_killed_wagon_spills_and_burns_whoever_did_it() {
    let (mut w, id, wagon, room) = there();
    put(&mut w, id, room);
    lines(&mut w, id);
    kill(&mut w, id, wagon);
    spilled(&mut w, room);
    let said = lines(&mut w, id).join(" ");
    assert!(
        said.contains("goes up all at once") && said.contains("Crates burst"),
        "{said}"
    );
    lua::stop();

    let (mut w, _, wagon, room) = there();
    for m in monsters(&w, room) {
        if m != wagon {
            silvermere_engine::monsters::owned::despawn(&mut w, m);
        }
    }
    w.active_monsters.peek_mut(wagon).unwrap().hp = 5;
    spawn(&mut w, room, "hobgoblin");
    rounds(&mut w, 20);
    spilled(&mut w, room);
    lua::stop();

    let (mut w, _, wagon, room) = there();
    dies(&mut w, wagon);
    spilled(&mut w, room);
    lua::stop();
}

#[test]
fn what_the_people_leave() {
    let (mut w, id, _, room) = there();
    put(&mut w, id, room);
    let empty = w.room_state[&room].items;
    let purse = w
        .items
        .values()
        .find(|i| i.name == "merchant's purse")
        .unwrap()
        .number
        .0;
    let merchant = at(&w, room, "merchant")[0];
    dies(&mut w, merchant);
    assert_eq!(floor(&w, room), [purse]);
    // strong enough for it, now and once it's worked out again
    let p = crate::casting::plr(&mut w, id);
    (p.basstr, p.str, p.maxwgt) = (100, 100, 5000);
    run(
        &mut w,
        &format!("assert(sm.players()[1]:give({purse}) == 'pack')"),
    );
    crate::casting::plr(&mut w, id).coins.gold = 0;
    lines(&mut w, id);
    execute_input(&mut w, id, "use purse", false);
    let said = lines(&mut w, id).join(" ");
    let gold: i32 = said
        .split("There are ")
        .nth(1)
        .and_then(|s| s.split(' ').next())
        .and_then(|s| s.parse().ok())
        .unwrap_or_else(|| panic!("{said}"));
    assert!((20..=60).contains(&gold), "{gold}");
    assert_eq!(crate::casting::plr(&mut w, id).coins.gold as i32, gold);
    execute_input(&mut w, id, "use purse", false);
    assert!(!lines(&mut w, id).join(" ").contains("There are "), "once");

    let mut wore = 0;
    for _ in 0..200 {
        w.room_state.get_mut(&room).unwrap().items = empty;
        let guard = spawn(&mut w, room, "caravan guard");
        dies(&mut w, guard);
        let left = floor(&w, room);
        assert!(left.is_empty() || left == [64, 14], "{left:?}");
        wore += usize::from(!left.is_empty());
    }
    assert!((30..=70).contains(&wore), "{wore} of 200");
    lua::stop();
}

// 1 to 3 fire damage a round to everyone in the room, less what they resist; two burn twice; half an hour of it.
#[test]
fn a_wagon_burns_for_half_an_hour() {
    let (mut w, id, wagon, room) = there();
    dies(&mut w, wagon);
    for m in monsters(&w, room) {
        silvermere_engine::monsters::owned::despawn(&mut w, m);
    }
    lines(&mut w, id);
    // a player who walks in: the way they'd come by
    put(&mut w, id, room);
    fire(&mut w, "long_tick");
    let soldier = spawn(&mut w, room, "royal army soldier");
    let hurts = |w: &mut World| {
        let mut out = Vec::new();
        for _ in 0..40 {
            let was = crate::casting::plr(w, id).hp;
            let theirs = hp(w, soldier);
            fire(w, "round_tick");
            out.push((was - crate::casting::plr(w, id).hp, theirs - hp(w, soldier)));
            w.active_monsters.peek_mut(soldier).unwrap().hp = 50;
        }
        out
    };
    w.active_monsters.peek_mut(soldier).unwrap().hp = 50;
    let once = hurts(&mut w);
    assert!(
        once.iter()
            .all(|h| (1..=3).contains(&h.0) && (1..=3).contains(&h.1)),
        "{once:?}"
    );
    assert!(
        lines(&mut w, id)
            .join(" ")
            .contains("The burning wagon scorches you for")
    );
    let race = w.session(id).unwrap().player().unwrap().race;
    let was = w.races[&race].clone();
    w.races.get_mut(&race).unwrap().abilities[0] =
        (silvermere_types::enums::Ability::HotDefence, 100);
    assert!(
        hurts(&mut w).iter().all(|h| h.0 == 0),
        "nothing with full resistance"
    );
    w.races.insert(race, was);
    let another = spawn(&mut w, room, "trade wagon");
    dies(&mut w, another);
    let twice = hurts(&mut w);
    assert!(twice.iter().all(|h| (2..=6).contains(&h.0)), "{twice:?}");
    assert!(twice.iter().any(|h| h.0 > 3));

    // it's no monster, and a restart doesn't put it out
    assert!(at(&w, room, "trade wagon").is_empty());
    w.wall += 20 * 60;
    restart(&mut w);
    fire(&mut w, "long_tick");
    assert_eq!(burning(&mut w, room), 2);
    lines(&mut w, id);
    w.wall += 10 * 60;
    fire(&mut w, "long_tick");
    assert_eq!(burning(&mut w, room), 0);
    assert!(
        lines(&mut w, id)
            .join(" ")
            .contains("The wagon falls in on itself")
    );
    let was = crate::casting::plr(&mut w, id).hp;
    fire(&mut w, "round_tick");
    assert_eq!(crate::casting::plr(&mut w, id).hp, was);
    lua::stop();
}

#[test]
fn whoever_walks_up_to_a_burning_wagon_sees_it() {
    let (mut w, id, wagon, room) = there();
    dies(&mut w, wagon);
    lines(&mut w, id);
    put(&mut w, id, room);
    let said = lines(&mut w, id).join(" ");
    assert!(
        said.contains("A trade wagon burns in the road, canvas and all."),
        "{said}"
    );
    lua::stop();
}

#[test]
fn it_goes_on_after_a_restart() {
    let (mut w, id) = caravan(3, city(8));
    on_the_road(&mut w, 12);
    run(&mut w, &format!("{EVENT}.data.places = {{ 9000 }}"));
    let guard = all(&w, "caravan guard")[0].0;
    w.active_monsters.peek_mut(guard).unwrap().hp = 77;
    fire(&mut w, "long_tick");
    let count = |w: &World| {
        ["trade wagon", "merchant", "caravan guard"].map(|n| {
            let mut rooms: Vec<_> = all(w, n).into_iter().map(|x| x.1).collect();
            rooms.sort();
            rooms
        })
    };
    let was = count(&w);
    restart(&mut w);
    half_minutes(&mut w, 1);
    assert_eq!(count(&w), was);
    assert!(all(&w, "caravan guard").iter().any(|x| hp(&w, x.0) == 77));
    // a rest for players to log in, and on it goes
    half_minutes(&mut w, 8);
    assert!(going(&mut w));
    assert_ne!(count(&w), was);
    assert!(ask::<bool>(
        &mut w,
        &format!("{EVENT}.data.places[1] == 9000")
    ));
    lines(&mut w, id);
    lua::stop();
}

// With its last wagon the caravan is lost. Whoever's left stays while a player is there.
#[test]
fn with_no_wagon_left_its_lost() {
    let (mut w, id, _, room) = there();
    put(&mut w, id, yard());
    let left = all(&w, "caravan guard").len();
    for (m, _) in all(&w, "trade wagon") {
        assert!(going(&mut w));
        dies(&mut w, m);
    }
    half_minutes(&mut w, 1);
    assert!(!going(&mut w));
    assert!(lines(&mut w, id).join(" ").contains("in the longer column"));
    assert_eq!(all(&w, "caravan guard").len(), left);
    put(&mut w, id, room);
    let here = at(&w, room, "caravan guard").len();
    half_minutes(&mut w, 25);
    assert_eq!(all(&w, "caravan guard").len(), here, "the others have gone");
    put(&mut w, id, yard());
    half_minutes(&mut w, 1);
    assert!(all(&w, "caravan guard").is_empty());
    lua::stop();
}

#[test]
fn a_sysop_can_start_one_on_the_road() {
    let mut w = world();
    let id = player(&mut w, "Ayla", city(8));
    crate::events::make_sysop(&mut w, id, "Ayla");
    half_minutes(&mut w, 1);
    lines(&mut w, id);
    execute_input(&mut w, id, "#debug spawn event trade_caravan road", false);
    half_minutes(&mut w, 1);
    assert_eq!(stage(&mut w), "road");
    no_ambushes(&mut w);
    half_minutes(&mut w, 15);
    execute_input(&mut w, id, "#debug caravan ambush", false);
    half_minutes(&mut w, 1);
    assert!(ask::<bool>(&mut w, &format!("#{EVENT}:bands('pack') >= 3")));
    lua::stop();
}

/// How one journey ended with nobody helping: the wagons and merchants that got to the park, and the half minutes it took.
fn journey(n: usize, seed: u64, tune: &str) -> (usize, usize, usize) {
    // somebody has to be in the game
    let (mut w, _) = caravan(n, city(8));
    // the test world's dice always start the same
    w.rng = SeededRng::new(seed);
    run(&mut w, &format!("{EVENT}:finish('stopped')"));
    if !tune.is_empty() {
        run(
            &mut w,
            &format!("local caravan = sm.require('packs.old_trade_road.caravan.caravan') {tune}"),
        );
    }
    begin(&mut w, n);
    run(&mut w, &format!("{EVENT}:go('road')"));
    let mut ticks = 0;
    while stage(&mut w) == "road" {
        fight(&mut w, 1);
        ticks += 1;
    }
    let mut out = (0, 0, ticks);
    if stage(&mut w) == "park" {
        out.0 = ask::<usize>(&mut w, &format!("#{EVENT}.data.park"));
        out.1 = ask::<usize>(
            &mut w,
            &format!(
                "(function() local n = 0 for _, x in ipairs({EVENT}.data.park) do n = n + #x.merchants end return n end)()"
            ),
        );
    }
    lua::stop();
    out
}

/// How often it gets there by itself, for three wagons and for four. Not a check: it takes a minute or two, on every
/// core there is, and is far quicker with --release. `RUNS=100 cargo test --release -- --ignored caravans_nobody_helps
/// --nocapture`. SEED is the first journey's dice, and TUNE a line of Lua on `caravan`, as
/// `caravan.PLAN[3].pack = { 4, 6 }`.
#[test]
#[ignore]
fn caravans_nobody_helps() {
    let var = |name: &str| std::env::var(name).ok();
    let runs: u64 = var("RUNS").map_or(60, |n| n.parse().unwrap());
    let from: u64 = var("SEED").map_or(1, |n| n.parse().unwrap());
    let tune = var("TUNE").unwrap_or_default();
    let cores = std::thread::available_parallelism().map_or(4, usize::from) as u64;
    let mut lost_of = [0.0; 2];
    for (i, n) in [3, 4].into_iter().enumerate() {
        // each thread has a script host of its own
        let threads: Vec<_> = (0..cores)
            .map(|t| {
                let tune = tune.clone();
                std::thread::spawn(move || {
                    let seeds = (from..from + runs).skip(t as usize).step_by(cores as usize);
                    seeds.map(|s| journey(n, s, &tune)).collect::<Vec<_>>()
                })
            })
            .collect();
        let ends: Vec<_> = threads
            .into_iter()
            .flat_map(|t| t.join().unwrap())
            .collect();
        let got_in: Vec<usize> = (0..=n)
            .map(|k| ends.iter().filter(|e| e.0 == k).count())
            .collect();
        let mut minutes: Vec<usize> = ends.iter().filter(|e| e.0 > 0).map(|e| e.2 / 2).collect();
        minutes.sort_unstable();
        lost_of[i] = got_in[0] as f64 / runs as f64;
        eprintln!(
            "{n} wagons: of {runs}, by how many got in, none first: {got_in:?}; minutes on the road {:?}",
            minutes.get(minutes.len() / 2)
        );
    }
    eprintln!(
        "lost whole: {:.0}%",
        100.0 * (0.7 * lost_of[0] + 0.3 * lost_of[1])
    );
}

/// The siege and the caravan at once: a war band that has met a wagon doesn't walk off and leave it.
#[test]
fn a_war_band_stays_with_a_wagon_it_has_met() {
    let (mut w, id) = caravan(3, city(8));
    put(&mut w, id, named("north_road_55"));
    run(&mut w, &format!("{EVENT}:go('road')"));
    no_ambushes(&mut w);
    let horde = |w: &World, r: RoomKey| -> usize {
        let kinds = [
            "gnoll scout",
            "gnoll axeman",
            "hobgoblin",
            "orc warrior",
            "orc berserker",
        ];
        kinds.iter().map(|k| at(w, r, k).len()).sum()
    };
    // no patrol, which would hold the band there by itself
    let no_patrol = |w: &mut World| {
        for (m, _) in all(w, "army pikeman") {
            run(w, &format!("sm.monster({}):despawn()", m.0));
        }
    };
    // the caravan walks into it
    let ground = [named("north_road_57"), named("north_road_58")];
    let mut there = None;
    for _ in 0..400 {
        medium_tick(&mut w);
        no_patrol(&mut w);
        there = ground
            .into_iter()
            .find(|&r| horde(&w, r) > 0 && !at(&w, r, "trade wagon").is_empty());
        if there.is_some() {
            break;
        }
    }
    let there = there.expect("they meet");
    run(
        &mut w,
        &format!("for _, b in ipairs({EVENT}:bands()) do b:hold() end"),
    );
    rounds(&mut w, 1);
    let guard = at(&w, there, "caravan guard")[0];
    let target = format!("sm.monster({}):target() ~= nil", guard.0);
    assert!(ask::<bool>(&mut w, &target), "they fight on sight");
    assert!(at(&w, there, "army pikeman").is_empty());
    let band = horde(&w, there);
    assert!(band > 0);
    for _ in 0..60 {
        medium_tick(&mut w);
        no_patrol(&mut w);
        assert_eq!(horde(&w, there), band, "the band stands and fights");
    }
    lua::stop();
}

/// And a caravan's attackers are the army's enemies too.
#[test]
fn a_patrol_fights_a_pack_it_meets() {
    let (mut w, id) = caravan(3, city(8));
    put(&mut w, id, named("fourways_north_gate"));
    medium_tick(&mut w);
    let first = named("pass_road_1");
    let patrol = at(&w, first, "army pikeman");
    assert_eq!(patrol.len(), 4);
    let scout = spawn(&mut w, first, "gnoll scout");
    rounds(&mut w, 1);
    for m in patrol {
        let target = format!("(sm.monster({}):target() or {{}}).id", m.0);
        assert_eq!(ask::<i64>(&mut w, &target), i64::from(scout.0));
    }
    lua::stop();
}
