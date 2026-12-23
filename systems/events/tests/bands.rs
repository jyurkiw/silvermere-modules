//! Bands of monsters (events/bands.lua): their way over two maps, what holds them, fights with
//! nobody there, and what a restart and the event's end do with them.

use crate::casting::{ROOM, lines};
use crate::events::{log, run, start_with, ticks};

use silvermere_engine::combat::autocombat::background_energy;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::{Function, IntoLuaMulti, Table};
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::MessageLevel;
use silvermere_types::flags::ActiveMonsterFlags;
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

/// Four rooms of a road going east, and through a map change three of a town. The raid's band
/// walks from the first to the last; `watch` starts in the town.
const RAID: &str = "
    local monsters = sm.require('packs.commons.commons').monsters
    ROAD, TOWN = sm.id.map('road'), sm.id.map('town')
    local function rooms(map, id, n, on)
      for i = 1, n do
        sm.define.room{ id = id .. i, map = map, name = id .. i, desc = 'A room.', maxmonsters = 3,
          exits = { west = i > 1 and id .. (i - 1) or nil, east = i < n and id .. (i + 1) or on } }
      end
    end
    rooms(ROAD, 'road_', 4, { map = TOWN, room = sm.id.room('town_1', TOWN) })
    rooms(TOWN, 'town_', 3)
    local function kind(id, hp, max, energy)
      return monsters.build_monster{ pack = 'raid', id = id, name = id, desc = 'One of them.',
        gender = 'it', alignment = 'chaotic evil', level = 5, exp = 1, maxhp = hp, hpregen = 0,
        energy = 1000, ac = 0, dr = 0, bsdefense = 0, montype = 'Lair', genindex = 0, followpct = 0,
        attacks = { { name = 'hit', verb = 'hits', miss_verb = 'swings at', pct = 100, accuracy = 200,
                      min = max, max = max, energy = energy } },
        arrive = '%s arrives from %s.', death = 'It dies.' }
    end
    ORC, GUARD, RUNNER = kind('orc', 100, 10, 500), kind('guard', 60, 10, 500), kind('runner', 60, 1, 500)
    LOG = {}
    local function log(s) LOG[#LOG + 1] = s end
    local function at(band) local map, room = band:where() return (map == ROAD and 'road' or 'town') .. room end
    events = sm.require('packs.events.events')
    events.define{
      id = 'raid', name = 'The raid', limit = 1000, first = 'on', stages = { on = {} },
      sides = { raiders = { kinds = { ORC }, players = true },
                town = { kinds = { GUARD, RUNNER }, first = { RUNNER } } },
      bands = {
        raiders = { route = { { map = ROAD, room = sm.id.room('road_1', ROAD) },
                              { map = TOWN, room = sm.id.room('town_3', TOWN) } }, pace = 15,
          arrive = 'Raiders come in from %s.', leave = 'The raiders go off to %s.',
          step = function(ev, band) log('step ' .. at(band)) end,
          arrived = function(ev, band) log('arrived ' .. at(band) .. ' ' .. (band.data.name or '')) end,
          gone = function(ev, band) log('gone ' .. band.type) end },
        watch = { pace = 15, gone = function(ev, band) log('gone watch') end },
      },
      finish = function(ev, how) log('finish ' .. how) end,
    }
    -- wagons in a line, whose escorts step in front of them; the orcs go for the wagons first
    WAGON, ESCORT = kind('wagon', 30000, 0, 1000), kind('escort', 30000, 1, 1000)
    events.define{
      id = 'caravan', name = 'The caravan', limit = 1000, first = 'on', stages = { on = {} },
      sides = { raiders = { kinds = { ORC } },
                caravan = { kinds = { WAGON, ESCORT }, first = { WAGON },
                            protect = { by = { ESCORT }, whom = { WAGON }, pct = 75 } } },
      bands = {
        wagons = { route = { { map = ROAD, room = sm.id.room('road_1', ROAD) },
                             { map = TOWN, room = sm.id.room('town_3', TOWN) } }, pace = 30 },
        orcs = { pace = 15 },
      },
    }
    -- where each of a line's bands is, counted from the first room
    function PLACES()
      local out = {}
      for _, b in ipairs(EV:bands('wagons')) do out[#out + 1] = b.at end
      LOG = { table.concat(out, ' ') }
    end
    sm.on('do', function() CODE() end)
";

const LINE: &str = "events.start('caravan') EV = events.running('caravan')
    WAGONS = EV:line('wagons', { { WAGON, ESCORT }, { WAGON, ESCORT }, { WAGON } })";

/// A room of the fixture's world, off the route.
const AWAY: RoomKey = RoomKey::new(1, ROOM);

const START: &str = "events.start('raid') EV = events.running('raid')";
const SEND: &str = "BAND = EV:band('raiders', { ORC, ORC, ORC }, { name = 'first' })";

fn sources() -> Vec<(String, String)> {
    let mut s = crate::commons::sources();
    s.push((
        "packs/raid/pack.toml".into(),
        "name = \"raid\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n".into(),
    ));
    s.push(("packs/raid/raid.lua".into(), RAID.into()));
    s
}

/// The world with the raid going on, and Ayla far away from it.
fn raid() -> (World, SessionId) {
    let mut w = crate::casting::world();
    start_with(&mut w, sources());
    let id = enter(&mut w, "Ayla", AWAY.room.0, MessageLevel::Low);
    let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
    (p.hp, p.maxhp) = (20_000, 20_000);
    ticks(&mut w, 1);
    run(&mut w, START);
    (w, id)
}

fn room(name: &str) -> RoomKey {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let map = if name.starts_with("road") {
        "ROAD"
    } else {
        "TOWN"
    };
    let map: u32 = lua::host().unwrap().global(map).unwrap();
    let f: Function = sm.get::<Table>("id").unwrap().get("room").unwrap();
    let n: u32 = f.call((format!("raid:{name}"), map)).unwrap();
    RoomKey::new(map as _, n)
}

fn here(w: &World, name: &str) -> Vec<ActiveMonsterId> {
    let all = w.room_state[&room(name)].monsters;
    all.into_iter().filter(|m| m.0 != 0).collect()
}

/// `n` medium ticks, 3 seconds each.
fn medium(w: &mut World, n: usize) {
    for _ in 0..n {
        lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
            ().into_lua_multi(lua)
        });
    }
}

/// `n` turns of a band at 15 seconds a room, with the combat rounds of that time.
fn turns(w: &mut World, n: usize) {
    for _ in 0..n {
        for _ in 0..3 {
            background_energy(w);
        }
        medium(w, 5);
    }
}

fn put(w: &mut World, id: SessionId, key: RoomKey) {
    silvermere_engine::movement::move_user::set_user_location(w, id, key, true);
    lines(w, id);
}

#[test]
fn a_band_walks_its_route_over_a_map_change() {
    let (mut w, id) = raid();
    run(&mut w, SEND);
    assert_eq!(here(&w, "road_1").len(), 3);
    assert!(
        here(&w, "road_1")
            .iter()
            .all(|m| w.active_monsters.is_pinned(*m))
    );
    put(&mut w, id, room("road_2"));
    // a turn is five ticks
    medium(&mut w, 4);
    assert_eq!(here(&w, "road_1").len(), 3);
    medium(&mut w, 1);
    assert_eq!(here(&w, "road_2").len(), 3);
    // one line for the band, not three
    assert_eq!(lines(&mut w, id), ["Raiders come in from the west."]);
    medium(&mut w, 5);
    assert_eq!(lines(&mut w, id), ["The raiders go off to the east."]);
    put(&mut w, id, AWAY);
    medium(&mut w, 15);
    assert_eq!(here(&w, "town_2").len(), 3, "over the map change");
    medium(&mut w, 25);
    assert_eq!(here(&w, "town_3").len(), 3);
    let l = log(&mut w);
    assert_eq!(l.len(), 7, "6 steps, and one arrival: {l:?}");
    assert!(
        l[6].starts_with("arrived town") && l[6].ends_with("first"),
        "{l:?}"
    );
    // the event's end takes them along
    run(&mut w, "EV:finish('won')");
    assert!(here(&w, "town_3").is_empty());
    lua::stop();
}

// Three orcs meet two guards where no player is: they fight it out, blow by blow, and the orcs go
// on once they've won.
#[test]
fn sides_fight_unseen_and_the_winners_go_on() {
    let (mut w, _) = raid();
    run(
        &mut w,
        &format!(
            "{SEND} EV:band('watch', {{ GUARD, GUARD }}, nil, {{ map = ROAD, room = sm.id.room('raid:road_2', ROAD) }})"
        ),
    );
    turns(&mut w, 1);
    assert_eq!(here(&w, "road_2").len(), 5);
    log(&mut w);
    // nobody has fallen yet, and nobody leaves
    turns(&mut w, 1);
    assert!(here(&w, "road_2").len() > 2, "they stay and fight");
    let hp = |w: &World| -> i32 {
        here(w, "road_2")
            .iter()
            .map(|m| i32::from(w.active_monsters.peek(*m).unwrap().hp))
            .sum()
    };
    assert!(hp(&w) < 300 + 120);
    turns(&mut w, 12);
    let l = log(&mut w);
    assert!(l.contains(&"gone watch".to_string()), "{l:?}");
    assert!(l.iter().any(|s| s.starts_with("arrived town")), "{l:?}");
    lua::stop();
}

#[test]
fn the_runner_is_gone_for_first() {
    let (mut w, id) = raid();
    let road_1 = room("road_1");
    put(&mut w, id, road_1);
    run(
        &mut w,
        &format!(
            "{SEND} EV:band('watch', {{ GUARD, RUNNER, GUARD }}, nil, {{ map = ROAD, room = sm.id.room('raid:road_1', ROAD) }})"
        ),
    );
    background_energy(&mut w);
    let runner: u32 = lua::host().unwrap().global("RUNNER").unwrap();
    let orc: u32 = lua::host().unwrap().global("ORC").unwrap();
    let kind = |m: &ActiveMonsterId| w.active_monsters.peek(*m).unwrap().knownnum.0 as u32;
    let mut orcs = 0;
    for m in here(&w, "road_1").iter().filter(|m| kind(m) == orc) {
        orcs += 1;
        assert_eq!(kind(&w.monster_targets[m]), runner, "a player is there too");
    }
    assert_eq!(orcs, 3);
    lua::stop();
}

// Without anybody on the other side they go for the players, and a band doesn't leave a fight.
#[test]
fn a_band_stays_and_fights_a_player() {
    let (mut w, id) = raid();
    let road_1 = room("road_1");
    run(&mut w, SEND);
    put(&mut w, id, road_1);
    turns(&mut w, 4);
    assert_eq!(here(&w, "road_1").len(), 3);
    assert!(w.session(id).unwrap().player().unwrap().hp < 20_000);
    put(&mut w, id, AWAY);
    turns(&mut w, 2);
    assert!(here(&w, "road_1").is_empty(), "and goes on after");
    lua::stop();
}

#[test]
fn a_band_waits_for_one_that_cant_follow_but_not_for_ever() {
    let (mut w, _) = raid();
    run(&mut w, SEND);
    let slow = here(&w, "road_1")[1];
    // getting up would take it 100 tries
    let down = |w: &mut World, on| {
        let m = w.active_monsters.peek_mut(slow).unwrap();
        m.downrounds = 100;
        m.flags.set(ActiveMonsterFlags::DOWN, on);
    };
    down(&mut w, true);
    medium(&mut w, 5);
    assert_eq!(here(&w, "road_1"), [slow]);
    assert_eq!(here(&w, "road_2").len(), 2);
    medium(&mut w, 20);
    assert_eq!(here(&w, "road_2").len(), 2, "four turns' patience");
    medium(&mut w, 5);
    assert_eq!(here(&w, "road_3").len(), 2);
    down(&mut w, false);
    // it catches up: two rooms while they wait
    medium(&mut w, 10);
    assert_eq!(here(&w, "road_3").len(), 3);
    lua::stop();
}

#[test]
fn bands_come_back_after_a_restart() {
    let (mut w, _) = raid();
    run(&mut w, SEND);
    medium(&mut w, 5);
    let hurt = here(&w, "road_2")[0];
    w.active_monsters.peek_mut(hurt).unwrap().hp = 37;
    ticks(&mut w, 1);
    // the rooms of the game's own keep their monsters: these are still there
    start_with(&mut w, sources());
    ticks(&mut w, 1);
    let mut hp: Vec<i16> = here(&w, "road_2")
        .iter()
        .map(|m| w.active_monsters.peek(*m).unwrap().hp)
        .collect();
    hp.sort_unstable();
    assert_eq!(hp, [37, 100, 100], "three, not six");
    // the rest after a restart, then on from there
    medium(&mut w, 10);
    assert_eq!(here(&w, "road_2").len(), 3);
    ticks(&mut w, 4);
    medium(&mut w, 5);
    assert_eq!(here(&w, "road_3").len(), 3);
    run(
        &mut w,
        "LOG[#LOG + 1] = events.running('raid'):bands()[1].data.name",
    );
    assert_eq!(log(&mut w).last().unwrap(), "first");
    lua::stop();
}

#[test]
fn released_they_stay_and_sleep() {
    let (mut w, _) = raid();
    run(
        &mut w,
        &format!("{SEND} BAND:release() EV:finish('stopped')"),
    );
    let left = here(&w, "road_1");
    assert_eq!(left.len(), 3);
    assert!(left.iter().all(|m| !w.active_monsters.is_pinned(*m)));
    turns(&mut w, 2);
    assert_eq!(here(&w, "road_1").len(), 3);
    lua::stop();
}

// Raiders the event has let go sleep on, until a band of the other side walks in on them.
#[test]
fn a_band_wakes_the_enemies_it_finds() {
    let (mut w, _) = raid();
    run(
        &mut w,
        &format!(
            "{SEND} BAND:release() WATCH = EV:band('watch', {{ GUARD }}, nil, {{ map = ROAD, room = sm.id.room('raid:road_1', ROAD) }})"
        ),
    );
    let orcs = here(&w, "road_1");
    turns(&mut w, 3);
    let l = log(&mut w);
    assert_eq!(l, ["gone watch"], "three orcs beat one guard");
    background_energy(&mut w);
    for m in orcs {
        if w.active_monsters.peek(m).is_some() {
            assert!(!w.active_monsters.is_pinned(m), "asleep again");
        }
    }
    lua::stop();
}

#[test]
fn with_nobody_on_nothing_moves_or_fights() {
    let (mut w, id) = raid();
    run(
        &mut w,
        &format!(
            "{SEND} EV:band('watch', {{ GUARD }}, nil, {{ map = ROAD, room = sm.id.room('raid:road_1', ROAD) }})"
        ),
    );
    background_energy(&mut w);
    background_energy(&mut w);
    w.session_mut(id).unwrap().state = silvermere_types::enums::SessionState::MainMenu;
    background_energy(&mut w);
    let hp = |w: &World| -> Vec<i16> {
        here(w, "road_1")
            .iter()
            .map(|m| w.active_monsters.peek(*m).unwrap().hp)
            .collect()
    };
    let before = hp(&w);
    turns(&mut w, 5);
    assert_eq!(hp(&w), before);
    w.session_mut(id).unwrap().state = silvermere_types::enums::SessionState::Playing;
    turns(&mut w, 5);
    assert_ne!(hp(&w), before);
    lua::stop();
}

fn places(w: &mut World) -> String {
    run(w, "EV = events.running('caravan') PLACES()");
    log(w).remove(0)
}

/// An event with a band of orcs in a room of the road, and nothing else in the way.
fn orcs(w: &mut World, room: &str, n: usize) {
    let kinds = vec!["ORC"; n].join(", ");
    run(
        w,
        &format!(
            "EV:band('orcs', {{ {kinds} }}, nil, {{ map = ROAD, room = sm.id.room('raid:{room}', ROAD) }})"
        ),
    );
}

#[test]
fn a_line_goes_a_room_apart_and_holds_behind_a_fight() {
    let (mut w, _) = raid();
    run(&mut w, LINE);
    assert_eq!(places(&mut w), "1 1 1");
    assert_eq!(here(&w, "road_1").len(), 5);
    // half a minute a room
    medium(&mut w, 10);
    assert_eq!(places(&mut w), "2 1 1");
    medium(&mut w, 10);
    assert_eq!(places(&mut w), "3 2 1");
    // the second meets orcs: the one ahead goes on, the one behind doesn't
    orcs(&mut w, "road_2", 1);
    turns(&mut w, 4);
    assert_eq!(places(&mut w), "5 2 1");
    // and so it is after a restart
    ticks(&mut w, 1);
    start_with(&mut w, sources());
    ticks(&mut w, 5);
    assert_eq!(places(&mut w), "5 2 1");
    run(
        &mut w,
        "for _, b in ipairs(EV:bands('orcs')) do b:dismiss() end",
    );
    turns(&mut w, 4);
    assert_eq!(places(&mut w), "7 4 3", "the first is at the end");
    turns(&mut w, 10);
    assert_eq!(places(&mut w), "7 6 5", "a room apart there too");
    // one that's sent elsewhere is out of the line, and the next closes up
    run(
        &mut w,
        "EV:bands('wagons')[1]:go_to(TOWN, sm.id.room('raid:town_2', TOWN))",
    );
    turns(&mut w, 2);
    assert_eq!(places(&mut w), "2 7 6");
    lua::stop();
}

#[test]
fn a_dead_band_leaves_no_gap() {
    let (mut w, _) = raid();
    run(&mut w, LINE);
    turns(&mut w, 6);
    assert_eq!(places(&mut w), "4 3 2");
    run(&mut w, "WAGONS[1]:hold() WAGONS[2]:dismiss()");
    turns(&mut w, 4);
    assert_eq!(places(&mut w), "4 3", "held, and right behind it");
    run(&mut w, "WAGONS[1]:hold(false)");
    turns(&mut w, 2);
    assert_eq!(places(&mut w), "5 4");
    lua::stop();
}

#[test]
fn a_line_never_puts_more_than_fifteen_in_a_room() {
    let (mut w, _) = raid();
    run(&mut w, LINE);
    run(
        &mut w,
        "LOG = { WAGONS[3]:join{ ESCORT, ESCORT, ESCORT }, WAGONS[1]:join{ ESCORT, ESCORT } }",
    );
    assert_eq!(here(&w, "road_1").len(), 10);
    // twelve who are on nobody's side stand in the next room: four wouldn't fit
    run(
        &mut w,
        "for i = 1, 12 do
           assert(sm.room.spawn(ROAD, sm.id.room('raid:road_2', ROAD), { monster = GUARD, no_delay = true, crowd = true }))
         end",
    );
    turns(&mut w, 8);
    assert_eq!(places(&mut w), "1 1 1");
    // four turns' patience, and then as many as there's room for
    turns(&mut w, 2);
    assert_eq!(places(&mut w), "2 1 1");
    assert_eq!(here(&w, "road_2").len(), 15);
    lua::stop();
}

// Three attacks in four meant for a wagon go to somebody in front of it, a monster's or a player's.
#[test]
fn escorts_step_in_front_of_a_wagon() {
    let (mut w, id) = raid();
    let road_1 = room("road_1");
    run(
        &mut w,
        "events.start('caravan') EV = events.running('caravan')
         EV:line('wagons', { { WAGON, ESCORT, ESCORT } })",
    );
    let who = here(&w, "road_1");
    orcs(&mut w, "road_1", 1);
    let orc = *here(&w, "road_1").last().unwrap();
    let mut at_wagon = 0;
    for _ in 0..400 {
        w.active_monsters.peek_mut(orc).unwrap().hp = 100;
        background_energy(&mut w);
        at_wagon += u32::from(w.monster_targets[&orc] == who[0]);
    }
    assert!((75..125).contains(&at_wagon), "{at_wagon} of 400");
    put(&mut w, id, road_1);
    let mut stepped = false;
    for _ in 0..20 {
        background_energy(&mut w);
        // as it's sent: a line of a script's may come after the prompt
        let palette = silvermere_engine::tell::palette_of(&w, id);
        let s = w.session_mut(id).unwrap();
        let sent = s.output.render(palette, b"");
        s.output.clear();
        stepped |= String::from_utf8_lossy(&sent).contains("escort moves to protect wagon");
    }
    assert!(stepped, "in the game's own words");

    run(&mut w, "EV:bands('orcs')[1]:dismiss()");
    let mut at_wagon = 0;
    for _ in 0..200 {
        lines(&mut w, id);
        execute_input(&mut w, id, "attack wagon", false);
        let said = lines(&mut w, id);
        at_wagon += u32::from(!said.contains(&"escort moves to protect wagon".to_string()));
        assert!(said.contains(&"*Combat Engaged*".to_string()), "{said:?}");
        execute_input(&mut w, id, "break", false);
        let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
        (p.delay, p.hp) = (0, 20_000);
        for m in &who {
            w.active_monsters.peek_mut(*m).unwrap().hp = 30_000;
        }
    }
    assert!((30..70).contains(&at_wagon), "{at_wagon} of 200");
    // with nobody left to stand in front, it's the wagon's turn
    for m in &who[1..] {
        silvermere_engine::monsters::owned::despawn(&mut w, *m);
    }
    execute_input(&mut w, id, "attack wagon", false);
    assert!(!lines(&mut w, id).join(" ").contains("protect"));
    lua::stop();
}
