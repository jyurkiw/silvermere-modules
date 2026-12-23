//! The raid on Silvermere (raid/raid.lua): the march down the goatpath to the city's gate, the way to
//! the warchief, and how it ends.

use crate::old_trade_road::{GATE, kill, named};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put, round};
use crate::old_trade_road_shrine::lines;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const HELD: [&str; 3] = ["raiders_camp_1", "raiders_camp_2", "raiders_camp_3"];

pub fn fire(w: &mut World, hook: &str) {
    lua::fire(w, hook, Tier::Event, |_, lua| ().into_lua_multi(lua));
    rooms::run_queued(w);
}

/// Runs a line of Lua in a hook of the tests' own.
pub fn run(w: &mut World, code: &str) {
    let host = lua::host().unwrap();
    host.eval(&format!(
        "EVENTS = sm.require('packs.events.events') CODE = function() {code} end"
    ))
    .unwrap();
    fire(w, "do");
}

pub fn ask<T: silvermere_script::mlua::FromLua>(w: &mut World, code: &str) -> T {
    run(w, &format!("ANSWER = {code}"));
    lua::host().unwrap().global("ANSWER").unwrap()
}

/// Half a minute at a time: ten medium ticks, then the long one.
pub fn half_minutes(w: &mut World, n: usize) {
    for _ in 0..n {
        for _ in 0..10 {
            w.wall += 3;
            fire(w, "medium_tick");
        }
        fire(w, "long_tick");
    }
}

/// The raid begun, with Ayla at `at`.
pub fn raid(at: RoomKey) -> (World, SessionId) {
    let mut w = crate::old_trade_road_raid_city::silvermere();
    let id = player(&mut w, "Ayla", at);
    half_minutes(&mut w, 1);
    lines(&mut w, id);
    run(&mut w, "assert(EVENTS.start('raid'))");
    (w, id)
}

// The first 3 to 12 hours after the server starts, the next 7 to 21 after that one began, and an hour
// sooner for every war-shaman a player kills.
#[test]
fn it_has_a_clock_and_the_war_shaman_moves_it() {
    let mut w = crate::old_trade_road_raid_city::silvermere();
    let id = player(&mut w, "Ayla", crate::old_trade_road::GATE);
    half_minutes(&mut w, 1);
    let left = |w: &mut World| -> i64 { ask(w, "EVENTS.due('raid') - sm.now()") };
    let first = left(&mut w);
    assert!((3 * 3600..=12 * 3600).contains(&first), "{first}");
    assert!(!going(&mut w));

    run(
        &mut w,
        "SHAMAN = sm.require('packs.old_trade_road.monsters.orc_war_shaman')
         HERE = sm.players()[1]
         sm.room.spawn(HERE.map, HERE.room, { monster = SHAMAN, no_delay = true, crowd = true })",
    );
    let shaman: i64 = ask(&mut w, "SHAMAN");
    let shaman = crate::old_trade_road_bull_yard::monsters(&w, crate::old_trade_road::GATE)
        .into_iter()
        .find(|m| i64::from(w.active_monsters.peek(*m).unwrap().knownnum.0) == shaman)
        .expect("he's there");
    crate::old_trade_road::kill(&mut w, id, shaman);
    assert_eq!(left(&mut w), first - 3600);

    w.wall += left(&mut w);
    half_minutes(&mut w, 1);
    assert!(going(&mut w), "it starts by itself");
    let next = left(&mut w);
    assert!((7 * 3600 - 60..=21 * 3600).contains(&next), "{next}");
    lua::stop();
}

/// Nobody of the city's in the raiders' way: `half_minutes` has no fights, and a band stands still for one.
pub fn nobody_in_the_way(w: &mut World) {
    run(
        w,
        "local city = sm.require('packs.old_trade_road.raid.city')
         city.WATCH_MOST, city.POST_BACK = 0, 10000
         for _, t in ipairs{ 'watch', 'post', 'runner' } do
           for _, b in ipairs(EVENTS.running('raid'):bands(t)) do b:dismiss() end
         end",
    );
}

pub fn going(w: &mut World) -> bool {
    ask(w, "EVENTS.running('raid') ~= nil")
}

/// How many of the raid's bands of a type there are, and the monsters in them.
pub fn bands(w: &mut World, kind: &str) -> (i64, i64) {
    let n = ask(w, &format!("#EVENTS.running('raid'):bands('{kind}')"));
    run(
        w,
        &format!(
            "ANSWER = 0 for _, b in ipairs(EVENTS.running('raid'):bands('{kind}')) do ANSWER = ANSWER + #b:monsters() end"
        ),
    );
    (n, lua::host().unwrap().global("ANSWER").unwrap())
}

pub fn warchief(w: &World) -> Option<ActiveMonsterId> {
    monsters(w, named("raiders_banner"))
        .into_iter()
        .find(|&m| name_of(w, m) == "orc warchief")
}

pub fn pinned(w: &World, m: ActiveMonsterId) -> bool {
    w.active_monsters.is_pinned(m)
}

#[test]
fn war_horns_and_a_band_every_two_minutes() {
    let (mut w, id) = raid(GATE);
    let seen = lines(&mut w, id).join("\n");
    assert!(
        seen.contains("a war-horn sounds. Another answers"),
        "{seen}"
    );
    assert!(warchief(&w).is_some());
    assert_eq!(bands(&mut w, "raiders"), (1, 6));
    assert_eq!(monsters(&w, named("raiders_camp_3")).len(), 6);
    half_minutes(&mut w, 3);
    assert_eq!(bands(&mut w, "raiders").0, 1);
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "raiders"), (2, 12));
    // never more than 48, however long nobody stops them
    put(&mut w, id, named("command_tent"));
    let mut most = 0;
    for _ in 0..60 {
        half_minutes(&mut w, 1);
        most = most.max(bands(&mut w, "raiders").1);
    }
    assert_eq!(most, 48);
    lua::stop();
}

#[test]
fn they_march_to_the_gate_and_players_hear_them_come() {
    let (mut w, id) = raid(GATE);
    nobody_in_the_way(&mut w);
    put(&mut w, id, named("command_tent"));
    let first = monsters(&w, named("raiders_camp_3"))[0];
    // 38 rooms at 15 seconds: under 10 minutes to the gate
    put(&mut w, id, named("goatpath_9"));
    lines(&mut w, id);
    half_minutes(&mut w, 5);
    let seen = lines(&mut w, id).join("\n");
    assert!(
        seen.contains("Loose stones clatter down the rocks."),
        "{seen}"
    );
    put(&mut w, id, named("western_bridge_south"));
    // the bridge's own soldiers aren't out: nobody is in the middle
    half_minutes(&mut w, 7);
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("The birds go up out of the reeds"), "{seen}");
    put(&mut w, id, named("command_tent"));
    half_minutes(&mut w, 10);
    let there = w.active_monsters.peek(first).unwrap();
    assert_eq!(there.map, GATE.map, "through the gate, into the city");
    assert!(pinned(&w, first), "they act with nobody near");
    lua::stop();
}

#[test]
fn eight_hold_each_room_before_him_and_stay_dead() {
    let (mut w, id) = raid(GATE);
    // the first band is out of the way
    half_minutes(&mut w, 2);
    for name in HELD {
        let key = named(name);
        let before = monsters(&w, key);
        put(&mut w, id, key);
        let mut here = monsters(&w, key);
        here.retain(|m| !before.contains(m));
        assert_eq!(here.len(), 8, "{name}");
        for m in here {
            kill(&mut w, id, m);
        }
        put(&mut w, id, GATE);
        put(&mut w, id, key);
        let mut again = monsters(&w, key);
        again.retain(|m| !before.contains(m));
        assert!(again.is_empty(), "{name} stays clear");
        put(&mut w, id, GATE);
    }
    lua::stop();
}

#[test]
fn a_chasing_band_finds_whoever_is_in_the_camp() {
    let (mut w, id) = raid(GATE);
    half_minutes(&mut w, 20);
    assert_eq!(bands(&mut w, "chasers").0, 0, "nobody to chase");
    // in his room, all is quiet for 2 to 3 minutes at the most, and they're there within one more
    let banner = named("raiders_banner");
    put(&mut w, id, banner);
    let mut waited = 0;
    while bands(&mut w, "chasers").0 == 0 {
        half_minutes(&mut w, 1);
        waited += 1;
        assert!(waited <= 6, "{waited}");
    }
    assert!(waited >= 4, "{waited}");
    half_minutes(&mut w, 2);
    let there: Vec<String> = monsters(&w, banner)
        .into_iter()
        .map(|m| name_of(&w, m))
        .collect();
    // a stalker may look in as well
    let there: Vec<&String> = there.iter().filter(|n| !n.contains("stalker")).collect();
    assert_eq!(there.len(), 5, "four and the warchief: {there:?}");
    // she goes: they go home, and out of the raid
    put(&mut w, id, GATE);
    half_minutes(&mut w, 6);
    assert_eq!(bands(&mut w, "chasers").0, 0);
    lua::stop();
}

#[test]
fn the_warchiefs_death_ends_it() {
    let (mut w, id) = raid(GATE);
    half_minutes(&mut w, 8);
    let raiders = bands(&mut w, "raiders").1;
    assert!(raiders >= 12);
    let banner = named("raiders_banner");
    put(&mut w, id, banner);
    lines(&mut w, id);
    let boss = warchief(&w).unwrap();
    assert_eq!(w.active_monsters.peek(boss).unwrap().hp, 1500);
    let all: Vec<ActiveMonsterId> = ["goatpath_1", "goatpath_9", "trade_road_36"]
        .into_iter()
        .chain(HELD)
        .flat_map(|n| monsters(&w, named(n)))
        .collect();
    kill(&mut w, id, boss);
    w.wall += 3;
    fire(&mut w, "medium_tick");
    assert!(!going(&mut w));
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("breaks off, and is not answered"), "{seen}");
    // the raiders on the way stay, unpinned
    for m in all {
        assert!(w.active_monsters.peek(m).is_some());
        assert!(!pinned(&w, m) || name_of(&w, m).contains("stalker"));
    }
    // for an hour the way in from the bridge is plain to see
    lines(&mut w, id);
    assert!(silvermere_engine::movement::move_user::move_user(
        &mut w, id, 1, 0
    ));
    put(&mut w, id, named("trade_road_17"));
    crate::old_trade_road_maze::say(&mut w, id, "search west");
    assert!(silvermere_engine::movement::move_user::move_user(
        &mut w, id, 3, 0
    ));
    lua::stop();
}

#[test]
fn after_two_hours_he_is_gone_and_stopping_it_takes_them_all() {
    let (mut w, id) = raid(GATE);
    nobody_in_the_way(&mut w);
    put(&mut w, id, named("command_tent"));
    half_minutes(&mut w, 239);
    assert!(going(&mut w) && warchief(&w).is_some());
    half_minutes(&mut w, 1);
    assert!(warchief(&w).is_none());
    run(
        &mut w,
        "for _, b in ipairs(EVENTS.running('raid'):bands('raiders')) do assert(b:where() == 1) end",
    );
    // the real guards see to those in the city
    crate::old_trade_road_raid_city::fight(&mut w, 60);
    assert!(!going(&mut w));
    let left = |w: &World| {
        w.room_state
            .iter()
            .filter(|(k, _)| k.map.0 == 18)
            .flat_map(|(k, _)| monsters(w, *k))
            .count()
    };
    let before = left(&w);
    run(&mut w, "assert(EVENTS.start('raid'))");
    half_minutes(&mut w, 6);
    run(&mut w, "EVENTS.stop('raid')");
    assert!(left(&w) <= before, "and a stopped raid leaves nobody");
    lua::stop();
}

#[test]
fn he_calls_a_runt_every_fifth_round_and_never_leaves() {
    let (mut w, id) = raid(GATE);
    let banner = named("raiders_banner");
    put(&mut w, id, banner);
    let boss = warchief(&w).unwrap();
    let mut fought = 0;
    for _ in 0..200 {
        let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
        p.hp = p.maxhp;
        lines(&mut w, id);
        round(&mut w, &[boss]);
        let seen = lines(&mut w, id).join("\n");
        if seen.contains("rc warchief hews")
            || seen.contains("a great axe")
            || seen.contains("rc warchief cleaves")
        {
            fought += 1;
        }
        let called = seen.contains("a runt comes running");
        let runts: Vec<ActiveMonsterId> = monsters(&w, banner)
            .into_iter()
            .filter(|&m| name_of(&w, m) == "orc runt")
            .collect();
        assert_eq!(called, !runts.is_empty(), "{fought} {seen}");
        if called {
            assert_eq!((fought % 5, runts.len()), (0, 1));
            kill(&mut w, id, runts[0]);
        }
    }
    assert!(fought > 20, "{fought}");
    half_minutes(&mut w, 1);
    assert!(warchief(&w).is_some());
    lua::stop();
}

#[test]
fn a_restart_goes_on_from_where_it_was() {
    let (mut w, id) = raid(GATE);
    half_minutes(&mut w, 6);
    let camp = named(HELD[0]);
    put(&mut w, id, camp);
    for m in monsters(&w, camp) {
        kill(&mut w, id, m);
    }
    put(&mut w, id, named(HELD[1]));
    put(&mut w, id, GATE);
    half_minutes(&mut w, 1);
    let before = bands(&mut w, "raiders");
    // the server keeps no monsters of the pack's rooms
    lua::stop();
    let keys: Vec<RoomKey> = w
        .room_state
        .keys()
        .filter(|k| k.map.0 == 18)
        .copied()
        .collect();
    for key in keys {
        for m in monsters(&w, key) {
            silvermere_engine::monsters::owned::despawn(&mut w, m);
        }
    }
    lua::start(&mut w).expect("the pack starts again");
    half_minutes(&mut w, 1);
    assert!(going(&mut w));
    assert_eq!(bands(&mut w, "raiders"), before);
    assert!(warchief(&w).is_some());
    put(&mut w, id, named(HELD[1]));
    let there = monsters(&w, named(HELD[1])).len();
    assert!(there >= 8, "it turns out again: {there}");
    let had = monsters(&w, camp).len();
    put(&mut w, id, camp);
    assert_eq!(monsters(&w, camp).len(), had, "the cleared one doesn't");
    lua::stop();
}

#[test]
fn on_a_small_server_there_is_one_band_at_a_time() {
    let mut w = crate::old_trade_road_raid_city::silvermere();
    let tent = named("command_tent");
    let id = player(&mut w, "Ayla", tent);
    half_minutes(&mut w, 1);
    run(&mut w, "assert(EVENTS.start('raid', { small = true }))");
    for _ in 0..12 {
        half_minutes(&mut w, 1);
        assert_eq!(bands(&mut w, "raiders").0, 1);
    }
    for m in monsters(&w, GATE).into_iter().chain(
        (1..80)
            .flat_map(|n| monsters(&w, RoomKey::new(18, n)))
            .collect::<Vec<_>>(),
    ) {
        if pinned(&w, m) && !name_of(&w, m).contains("stalker") && Some(m) != warchief(&w) {
            kill(&mut w, id, m);
        }
    }
    half_minutes(&mut w, 1);
    assert_eq!(bands(&mut w, "raiders"), (1, 6), "the next");
    lua::stop();
}

/// Whether she gets through an exit, by its number (0 north, 1 south, 2 east, 3 west, 4 northeast).
fn walks(w: &mut World, id: SessionId, dir: usize) -> bool {
    let went = silvermere_engine::movement::move_user::move_user(w, id, dir as _, 0);
    // the room's after_enter
    rooms::run_queued(w);
    went
}

fn at(w: &World, id: SessionId) -> RoomKey {
    let p = w.session(id).unwrap().player().unwrap();
    RoomKey::new(p.map.0, p.room.0)
}

#[test]
fn nobody_gets_past_a_room_that_isnt_cleared() {
    let (mut w, id) = raid(GATE);
    // the first band is out of the way
    half_minutes(&mut w, 2);
    put(&mut w, id, named("trade_road_36"));
    assert!(walks(&mut w, id, 0));
    for (i, (name, on)) in HELD
        .into_iter()
        .zip([&[4][..], &[0], &[3, 2, 0]])
        .enumerate()
    {
        let key = named(name);
        assert_eq!(at(&w, id), key);
        let here = monsters(&w, key);
        assert!(here.len() >= 8, "{name}: {}", here.len());
        lines(&mut w, id);
        for &dir in on {
            assert!(!walks(&mut w, id, dir), "{name}, {dir}");
        }
        assert!(
            lines(&mut w, id)
                .join(" ")
                .contains("Nobody goes any further")
        );
        // one left is enough to hold it
        for &m in &here[1..] {
            kill(&mut w, id, m);
        }
        assert!(!walks(&mut w, id, on[0]));
        // back is always open
        let back = if i == 1 { 7 } else { 1 };
        assert!(walks(&mut w, id, back), "{name}, back");
        put(&mut w, id, key);
        for m in monsters(&w, key) {
            kill(&mut w, id, m);
        }
        assert!(walks(&mut w, id, *on.last().unwrap()), "{name} is clear");
    }
    assert_eq!(at(&w, id), named("raiders_banner"));
    assert!(warchief(&w).is_some());
    lua::stop();
}

#[test]
fn a_garrisons_strays_come_back_and_one_taken_away_doesnt_shut_it_for_ever() {
    let (mut w, id) = raid(GATE);
    half_minutes(&mut w, 2);
    let key = named(HELD[0]);
    put(&mut w, id, key);
    let here = monsters(&w, key);
    assert_eq!(here.len(), 8);
    // one has run down to the farm after somebody, and seven are dead
    for &m in &here[1..] {
        kill(&mut w, id, m);
    }
    crate::old_trade_road_bull_yard::place(&mut w, here[0], named("trade_road_2"));
    assert!(monsters(&w, key).is_empty());
    assert!(!walks(&mut w, id, 4));
    let back = monsters(&w, key);
    assert_eq!(back.len(), 1, "it's back");
    assert!(w.active_monsters.peek(here[0]).is_none() || back == here[..1]);
    // a sysop takes it out of the world
    run(
        &mut w,
        &format!(
            "sm.room.monsters({}, {})[1]:despawn()",
            key.map.0, key.room.0
        ),
    );
    assert!(monsters(&w, key).is_empty());
    assert!(walks(&mut w, id, 4));
    lua::stop();
}

#[test]
fn with_no_raid_the_camps_ways_are_open() {
    let mut w = crate::old_trade_road_raid_city::silvermere();
    let id = player(&mut w, "Ayla", named(HELD[0]));
    for dir in [4, 0, 0] {
        assert!(walks(&mut w, id, dir));
    }
    assert_eq!(at(&w, id), named("raiders_banner"));
    lua::stop();
}
