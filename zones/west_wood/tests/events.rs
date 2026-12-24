//! The Shut Wood's events (events/*.lua), each won and lost, and the way in.

use crate::old_trade_road_raid::{ask, half_minutes, run};
use crate::realm_zones::Zones;
use crate::west_wood_bosses::there;
use crate::west_wood_quests::enter;
use crate::west_wood_zone::load;
use silvermere_engine::SessionId;
use silvermere_engine::lua;

const WAYS: [&str; 8] = [
    "north",
    "south",
    "east",
    "west",
    "northeast",
    "northwest",
    "southeast",
    "southwest",
];

/// One step, as a typed move ends, and what's seen of it.
fn step(z: &mut Zones, id: SessionId, dir: &str) -> String {
    z.seen(id);
    let n = WAYS.iter().position(|d| *d == dir).unwrap() as i16;
    silvermere_engine::movement::move_user::move_user(&mut z.w, id, n, 0);
    lua::rooms::run_queued(&mut z.w);
    z.seen(id)
}

fn begin(z: &mut Zones, id: &str) {
    half_minutes(&mut z.w, 1);
    run(&mut z.w, &format!("assert(EVENTS.start('{id}'))"));
}
fn going(z: &mut Zones, id: &str) -> bool {
    ask(&mut z.w, &format!("EVENTS.running('{id}') ~= nil"))
}
/// Kills every one of a kind there is, wherever it is.
fn end_them(z: &mut Zones, id: SessionId, kind: &str) -> usize {
    let mut n = 0;
    let rooms: Vec<_> = z.w.room_state.iter().map(|(k, _)| *k).collect();
    for r in rooms {
        for m in there(z, r, kind) {
            silvermere_engine::movement::move_user::set_user_location(&mut z.w, id, r, true);
            z.w.active_monsters.peek_mut(m).unwrap().hp = 0;
            assert!(
                silvermere_engine::combat::kill_monster::check_kill_monster_with(
                    &mut z.w,
                    m,
                    Some(id),
                    None
                )
            );
            silvermere_engine::lua::rooms::run_queued(&mut z.w);
            n += 1;
        }
    }
    n
}

#[test]
fn the_wood_lets_in_whoever_asks_with_empty_hands() {
    let mut z = load();
    let road = "old_trade_road:west_road_20";
    let id = enter(&mut z, "Ann", road, 15);
    let gap = z.room("west_wood:gap");
    let board = z.say(id, "read board");
    assert!(board.contains("ASK THE WOOD"), "{board}");
    assert!(z.say(id, "look board").contains("EMPTY"));
    let shut = step(&mut z, id, "west");
    assert!(shut.contains("pushes back"), "{shut}");
    assert_ne!(z.here(id), gap);
    crate::casting::plr(&mut z.w, id).weapon = z.item("west_wood:burners_axe");
    assert!(z.say(id, "ask the wood").contains("what's in your hand"));
    assert_ne!(z.here(id), gap);
    crate::casting::plr(&mut z.w, id).weapon = silvermere_types::ids::ItemNo(0);
    let said = z.say(id, "ask the wood");
    assert_eq!(z.here(id), gap, "{said}");
    // out again as anybody would, and it's shut behind them
    step(&mut z, id, "east");
    assert_eq!(z.here(id), z.room(road));
    z.w.wall += 30;
    assert!(step(&mut z, id, "west").contains("pushes back"));
    assert!(!z.say(id, "ask about it").contains("bramble"));
    lua::stop();
}

#[test]
fn the_rides_go_round_and_the_waywarden_stops_them() {
    let mut z = load();
    let hub = z.room("west_wood:seven_rides");
    let id = enter(&mut z, "Ann", "west_wood:seven_rides", 15);
    // round by the right
    let ways = [
        "north",
        "northeast",
        "east",
        "southeast",
        "south",
        "southwest",
        "west",
        "northwest",
    ];
    let walk = |z: &mut Zones| -> Vec<_> {
        ways.iter()
            .map(|w| {
                z.go(id, "west_wood:seven_rides");
                step(z, id, w);
                crate::old_trade_road_raid::fire(&mut z.w, "medium_tick");
                z.here(id)
            })
            .collect()
    };
    let before = walk(&mut z);
    begin(&mut z, "rides_move");
    let turn: usize = ask::<i64>(&mut z.w, "EVENTS.running('rides_move').data.turn") as usize;
    let after = walk(&mut z);
    for (n, to) in after.iter().enumerate() {
        assert_ne!(*to, hub);
        assert_eq!(
            *to,
            before[(n + turn) % 8],
            "{} with a turn of {turn}",
            ways[n]
        );
    }
    assert!(
        z.go(id, "west_wood:seven_rides")
            .contains("lies over in a ring")
    );
    // a party goes round together
    let bea = enter(&mut z, "Bea", "west_wood:seven_rides", 15);
    z.say(id, "invite bea");
    let joined = z.say(bea, "join ann");
    run(
        &mut z.w,
        "for _, p in ipairs(sm.players()) do if p.name == 'Ann' then p:walk('south') end end",
    );
    crate::old_trade_road_raid::fire(&mut z.w, "medium_tick");
    assert_eq!(z.here(id), before[(4 + turn) % 8]);
    assert_eq!(z.here(bea), z.here(id), "{joined}");
    // he walks
    half_minutes(&mut z.w, 6);
    assert!(there(&z, hub, "waywarden").is_empty());
    assert_eq!(end_them(&mut z, id, "waywarden"), 1);
    half_minutes(&mut z.w, 1);
    assert!(!going(&mut z, "rides_move"));
    assert_eq!(walk(&mut z), before);

    // and if nobody finds him it's over in an hour
    begin(&mut z, "rides_move");
    half_minutes(&mut z.w, 118);
    assert!(going(&mut z, "rides_move"));
    half_minutes(&mut z.w, 4);
    assert!(!going(&mut z, "rides_move"));
    assert_eq!(walk(&mut z), before);
    assert_eq!(end_them(&mut z, id, "waywarden"), 0);
    lua::stop();
}

fn protected(z: &mut Zones, room: &str) -> bool {
    let r = z.room(&format!("west_wood:{room}"));
    ask(
        &mut z.w,
        &format!("sm.room.flags({}, {}).protected", r.map.0, r.room),
    )
}

#[test]
fn the_wolf_moon_comes_for_the_lodge() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "west_wood:camp", 18);
    begin(&mut z, "wolf_moon");
    half_minutes(&mut z.w, 14);
    assert_eq!(end_them(&mut z, id, "white_hunger"), 1);
    half_minutes(&mut z.w, 1);
    assert!(!going(&mut z, "wolf_moon"));
    assert!(z.seen(id).contains("There are 60 gold crowns in it"));
    assert_eq!(end_them(&mut z, id, "moon_wolf"), 0);

    // left alone, it's at the lodge
    z.go(id, "west_wood:camp");
    begin(&mut z, "wolf_moon");
    assert!(protected(&mut z, "verderers_lodge"));
    half_minutes(&mut z.w, 45);
    assert!(z.seen(id).contains("crash of glass"));
    assert!(!protected(&mut z, "verderers_lodge"));
    let lodge = z.room("west_wood:verderers_lodge");
    assert_eq!(there(&z, lodge, "white_hunger").len(), 1);
    half_minutes(&mut z.w, 70);
    assert!(!going(&mut z, "wolf_moon"));
    assert!(protected(&mut z, "verderers_lodge"));
    lua::stop();
}

#[test]
fn the_green_night_puts_the_hearths_out_or_doesnt() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "west_wood:gap", 16);
    begin(&mut z, "green_night");
    let mut killed = 0;
    for _ in 0..60 {
        half_minutes(&mut z.w, 1);
        killed += end_them(&mut z, id, "night_bramble") + end_them(&mut z, id, "green_beadle");
        if !going(&mut z, "green_night") {
            break;
        }
    }
    assert_eq!(killed, 18);
    assert!(!going(&mut z, "green_night"));
    assert!(z.seen(id).contains("Your share is 50"));
    assert!(protected(&mut z, "cook_fire"));

    // nobody comes: it's cold, till two are lit again
    z.go(id, "west_wood:gap");
    begin(&mut z, "green_night");
    half_minutes(&mut z.w, 60);
    assert_eq!(
        ask::<String>(&mut z.w, "EVENTS.running('green_night').stage"),
        "cold"
    );
    assert!(!protected(&mut z, "tally_hut"));
    z.go(id, "west_wood:hearth_1");
    assert!(z.say(id, "light the hearth").contains("leaning over you"));
    end_them(&mut z, id, "night_bramble");
    end_them(&mut z, id, "green_beadle");
    for r in ["hearth_1", "hearth_2"] {
        assert!(going(&mut z, "green_night"));
        z.go(id, &format!("west_wood:{r}"));
        let said = z.say(id, "light the hearth");
        assert!(said.contains("It catches"), "{said}");
    }
    assert!(!going(&mut z, "green_night"));
    assert!(protected(&mut z, "tally_hut"));
    assert!(z.say(id, "light the hearth").contains("Leave it be"));

    // and left cold for an hour, Hob does it
    z.go(id, "west_wood:gap");
    begin(&mut z, "green_night");
    half_minutes(&mut z.w, 190);
    assert!(!going(&mut z, "green_night"));
    assert!(z.seen(id).contains("by himself"));
    assert!(protected(&mut z, "camp"));
    lua::stop();
}
