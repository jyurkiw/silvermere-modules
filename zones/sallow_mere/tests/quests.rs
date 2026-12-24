//! The Sallow Mere's quests, each from the asking to the pay, and the main story in one go.

use crate::old_trade_road_raid::ask as value;
use crate::realm_zones::Zones;
use crate::sallow_mere_zone::{load, water};
use silvermere_engine::{SessionId, lua};

/// A character who can carry what they're paid.
pub fn enter(z: &mut Zones, name: &str, room: &str, level: u16) -> SessionId {
    let id = z.enter(name, &format!("sallow_mere:{room}"), level);
    let p = crate::casting::plr(&mut z.w, id);
    (p.basstr, p.str) = (200, 200);
    id
}

fn at(z: &mut Zones, id: SessionId, room: &str) -> String {
    z.go(id, &format!("sallow_mere:{room}"))
}

const PEOPLE: [(&str, &str); 16] = [
    ("landing", "nan_ferrier"),
    ("leech_house", "hester_rudd"),
    ("the_dry_boots", "barnaby_tench"),
    ("jorys_hide", "jory_sedge"),
    ("old_eft_pool", "old_six_spot"),
    ("gammers_house", "gammer_hasp"),
    ("withys_yard", "perrin_withy"),
    ("net_loft", "minnow"),
    ("ensigns_cell", "ensign_hallow"),
    ("agnes_rock", "agnes_lamp"),
    ("pips_loft", "pip_highwater"),
    ("the_high_shop", "jonas_gull"),
    ("the_school", "mistress_crane"),
    ("porters_cell", "brother_oswin"),
    ("coggs_shop", "adam_cogg"),
    ("the_salvage", "silas_wherry"),
];

fn ask(z: &mut Zones, id: SessionId, room: &str, line: &str) -> String {
    at(z, id, room);
    // a room fills with its people in a round or so: not in a test that has no rounds
    let here = z.here(id);
    if z.w.room_state[&here].monsters.iter().all(|m| m.0 == 0) {
        let who = PEOPLE.iter().find(|p| p.0 == room).unwrap().1;
        z.spawn(here, &format!("sallow_mere:{who}"));
    }
    z.say(id, &format!("ask {line}"))
}

fn kill(z: &mut Zones, id: SessionId, kind: &str, n: u32) {
    z.kill(id, &format!("sallow_mere:{kind}"), n);
}

fn give(z: &mut Zones, id: SessionId, item: &str, n: u32) {
    z.give(id, &format!("sallow_mere:{item}"), n);
}

fn has(z: &Zones, id: SessionId, item: &str) -> usize {
    z.has(id, &format!("sallow_mere:{item}"))
}

/// Nothing in the room to mind what they're doing there.
fn clear(z: &mut Zones, id: SessionId) {
    let here = z.here(id);
    for m in z.w.room_state[&here].monsters {
        if m.0 != 0 {
            silvermere_engine::monsters::active::delete_active_record(&mut z.w, m);
        }
    }
    z.w.room_state
        .get_mut(&here)
        .unwrap()
        .monsters
        .iter_mut()
        .for_each(|m| m.0 = 0);
}

/// Goes there, and says it with nobody about.
fn does(z: &mut Zones, id: SessionId, room: &str, line: &str) -> String {
    at(z, id, room);
    clear(z, id);
    z.say(id, line)
}

fn starts(z: &mut Zones, id: SessionId, room: &str, line: &str, name: &str) {
    let said = ask(z, id, room, line);
    assert!(
        said.contains(&format!("Quest started: {name}")),
        "{line}: {said}"
    );
}

fn pays(z: &mut Zones, id: SessionId, room: &str, line: &str, name: &str, exp: i64) {
    let before = z.exp(id);
    let said = ask(z, id, room, line);
    assert!(
        said.contains(&format!("Quest complete: {name}")),
        "{line}: {said}"
    );
    assert_eq!(z.exp(id) - before, exp, "{name}");
}

fn waits(z: &mut Zones, id: SessionId, room: &str, line: &str) {
    let said = ask(z, id, room, line);
    assert!(
        !said.contains("Quest complete") && !said.contains("Quest started"),
        "{line}: {said}"
    );
}

/// From Nan's bell to the clapper in Pip's hands.
fn to_the_town(z: &mut Zones, id: SessionId) {
    starts(z, id, "landing", "nan work", "Somebody Rang");
    waits(z, id, "landing", "nan work");
    kill(z, id, "mudlark", 8);
    kill(z, id, "bog_bullock", 7);
    kill(z, id, "bell_bullock", 1);
    at(z, id, "hatch_middle");
    waits(z, id, "landing", "nan bell");
    assert!(z.say(id, "read post").contains("The nick post read: done"));
    pays(z, id, "landing", "nan bell", "Somebody Rang", 60_000);

    starts(z, id, "landing", "nan reeds", "White Stones");
    waits(z, id, "jorys_hide", "jory nan");
    kill(z, id, "lantern_man", 10);
    waits(z, id, "landing", "nan reeds");
    pays(z, id, "jorys_hide", "jory nan", "White Stones", 75_000);

    starts(z, id, "jorys_hide", "jory lights", "The Lamplighter");
    kill(z, id, "the_lamplighter", 1);
    waits(z, id, "gammers_house", "gammer jory");
    give(z, id, "lamp_wick", 1);
    pays(
        z,
        id,
        "gammers_house",
        "gammer jory",
        "The Lamplighter",
        90_000,
    );

    starts(
        z,
        id,
        "gammers_house",
        "gammer dowager",
        "What They Don't Wake",
    );
    kill(z, id, "the_dowager", 1);
    give(z, id, "silver_bridle", 1);
    pays(
        z,
        id,
        "gammers_house",
        "gammer dowager",
        "What They Don't Wake",
        95_000,
    );

    starts(
        z,
        id,
        "gammers_house",
        "gammer dravitt",
        "What the Bell Wants",
    );
    kill(z, id, "moll_dravitt", 1);
    waits(z, id, "pips_loft", "pip bell");
    give(z, id, "bell_clapper", 1);
    waits(z, id, "gammers_house", "gammer dravitt");
    pays(
        z,
        id,
        "pips_loft",
        "pip bell",
        "What the Bell Wants",
        120_000,
    );
    for thing in ["lamp_wick", "silver_bridle", "bell_clapper"] {
        assert_eq!(has(z, id, thing), 0, "{thing}");
    }
}

/// The town, the book, the abbot and the works.
fn to_the_wheel(z: &mut Zones, id: SessionId) {
    assert!(does(z, id, "the_strongroom", "take book").contains("shakes his head"));
    starts(z, id, "pips_loft", "pip town", "All's Well");
    kill(z, id, "drowned_watchman", 8);
    kill(z, id, "the_bellman", 1);
    give(z, id, "moot_key", 1);
    pays(z, id, "pips_loft", "pip town", "All's Well", 150_000);
    assert_eq!(has(z, id, "moot_key"), 1);

    starts(z, id, "pips_loft", "pip book", "The Register");
    waits(z, id, "porters_cell", "oswin book");
    assert!(does(z, id, "the_strongroom", "take the book").contains("lifts his finger"));
    assert!(z.say(id, "take book").contains("You've got it"));
    assert!(
        z.say(id, "read register")
            .contains("returned as not wanted. 500")
    );
    pays(z, id, "porters_cell", "oswin book", "The Register", 160_000);
    assert_eq!(has(z, id, "register"), 1);

    starts(z, id, "porters_cell", "oswin abbot", "Only the Sixty");
    kill(z, id, "abbot_sewell", 1);
    give(z, id, "sluice_key", 1);
    pays(
        z,
        id,
        "porters_cell",
        "oswin abbot",
        "Only the Sixty",
        185_000,
    );
    assert_eq!(has(z, id, "sluice_key"), 1);

    starts(z, id, "porters_cell", "oswin sluice", "Like Silk");
    kill(z, id, "the_undershot", 1);
    assert!(does(z, id, "gate_one", "wind crank").contains("Gate One shut: done"));
    assert!(does(z, id, "gate_two", "shut the gate").contains("Gate Two shut: done"));
    waits(z, id, "coggs_shop", "adam noise");
    assert!(does(z, id, "gate_three", "turn crank").contains("Gate Three shut: done"));
    pays(z, id, "coggs_shop", "adam noise", "Like Silk", 210_000);
}

#[test]
fn the_story_from_nans_bell_to_the_names() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "landing", 28);
    to_the_town(&mut z, id);
    to_the_wheel(&mut z, id);

    assert!(ask(&mut z, id, "landing", "nan pole").contains("till he wants it"));
    starts(&mut z, id, "coggs_shop", "adam wat", "Read Me the Names");
    // there's nobody to read to, till he's been made to let go
    at(&mut z, id, "wats_wheel");
    assert!(!z.say(id, "read register").contains("The names read"));
    // (his den has made one already, and `kill` brings its own)
    clear(&mut z, id);
    kill(&mut z, id, "wat_sallow", 1);
    waits(&mut z, id, "landing", "nan wat");
    at(&mut z, id, "wats_wheel");
    crate::old_trade_road_raid::fire(&mut z.w, "medium_tick");
    let here = z.here(id);
    assert_eq!(
        crate::sallow_mere_bosses::there(&z, here, "wat_at_rest").len(),
        1
    );
    assert!(z.say(id, "ask wat bell").contains("I'd know Nan's"));
    let read = z.say(id, "read register");
    assert!(read.contains("He knows them all"), "{read}");
    assert!(read.contains("The names read: done"), "{read}");
    assert!(crate::sallow_mere_bosses::there(&z, here, "wat_at_rest").is_empty());
    pays(
        &mut z,
        id,
        "landing",
        "nan wat",
        "Read Me the Names",
        700_000,
    );
    assert!(value::<bool>(
        &mut z.w,
        "sm.require('packs.realm.realm').has(sm.players()[1], 'sallow_mere:sluice')"
    ));
    assert!(ask(&mut z, id, "landing", "nan bell").contains("She's coming up"));

    // there's a raft, for whoever has done that
    z.go(id, "old_trade_road:east_road_20");
    assert!(crate::sallow_mere_zone::step(&mut z, id, "east").contains("a raft on the rope"));

    // one of the three, and only one
    assert!(ask(&mut z, id, "landing", "nan pole").contains("He'd want it used"));
    assert_eq!(has(&z, id, "ferrymans_pole"), 1);
    assert!(ask(&mut z, id, "landing", "nan coat").contains("You've had yours"));
    assert_eq!(has(&z, id, "ferrymans_coat"), 0);
    lua::stop();
}

#[test]
fn the_landing_and_the_stilts_want_things_too() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "landing", 22);

    starts(&mut z, id, "leech_house", "hester leeches", "Volunteers");
    for _ in 0..4 {
        assert!(does(&mut z, id, "leech_pool", "wade").contains("small cool kiss"));
    }
    assert!(z.say(id, "wade in").contains("that's plenty"));
    pays(
        &mut z,
        id,
        "leech_house",
        "hester leeches",
        "Volunteers",
        40_000,
    );
    assert_eq!(has(&z, id, "leech_ring"), 1);
    // and as often as she likes, for a little
    give(&mut z, id, "mere_leech", 4);
    let before = z.exp(id);
    ask(&mut z, id, "leech_house", "hester leeches");
    assert_eq!(z.exp(id) - before, 1_200);

    starts(&mut z, id, "the_dry_boots", "barnaby box", "Quits");
    water(&mut z, false);
    assert!(does(&mut z, id, "sunk_ferry", "dive").contains("backed up"));
    water(&mut z, true);
    assert!(does(&mut z, id, "sunk_ferry", "dive").contains("It's open"));
    assert!(z.say(id, "dive").contains("there's a box"));
    assert!(z.say(id, "dive").contains("small green room"));
    pays(&mut z, id, "the_dry_boots", "barnaby box", "Quits", 45_000);

    starts(&mut z, id, "withys_yard", "perrin traps", "Five Red Rags");
    for room in ["trap_west", "trap_north", "trap_far", "trap_deep"] {
        assert!(
            does(&mut z, id, room, "lift trap").contains("trap lifted: done"),
            "{room}"
        );
    }
    // the fourth had something on it
    let here = z.here(id);
    assert_eq!(
        crate::sallow_mere_bosses::there(&z, here, "mud_wels").len(),
        1
    );
    waits(&mut z, id, "withys_yard", "perrin traps");
    does(&mut z, id, "trap_east", "lift the trap");
    pays(
        &mut z,
        id,
        "withys_yard",
        "perrin traps",
        "Five Red Rags",
        60_000,
    );

    assert!(does(&mut z, id, "nick_roof", "take boat").contains("somebody's letter"));
    starts(
        &mut z,
        id,
        "net_loft",
        "minnow boats",
        "Who Lives Where You Are",
    );
    for room in ["nick_roof", "crab_point", "water_stair"] {
        assert!(
            does(&mut z, id, room, "take boat").contains("fish it out"),
            "{room}"
        );
        assert!(
            z.say(id, "take boat")
                .contains("You've had the one from here")
        );
    }
    assert!(z.say(id, "read boat").contains("I LIVE ON POSTS"));
    pays(
        &mut z,
        id,
        "net_loft",
        "minnow boats",
        "Who Lives Where You Are",
        50_000,
    );

    starts(
        &mut z,
        id,
        "old_eft_pool",
        "six eggs",
        "Six, and Six, and Six",
    );
    for room in ["eggs_quay", "eggs_thorn", "eggs_pool"] {
        assert!(
            does(&mut z, id, room, "take jar").contains("Six small faces"),
            "{room}"
        );
    }
    pays(
        &mut z,
        id,
        "old_eft_pool",
        "six eggs",
        "Six, and Six, and Six",
        80_000,
    );
    assert_eq!(has(&z, id, "six_spot_charm"), 1);
    lua::stop();
}

#[test]
fn the_holms_the_town_and_the_rock_want_things_too() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "landing", 28);

    starts(
        &mut z,
        id,
        "ensigns_cell",
        "ensign arrows",
        "Eleven Thousand Arrows",
    );
    kill(&mut z, id, "wet_trader", 12);
    give(&mut z, id, "kegs_ledger", 1);
    pays(
        &mut z,
        id,
        "ensigns_cell",
        "ensign arrows",
        "Eleven Thousand Arrows",
        90_000,
    );

    starts(&mut z, id, "agnes_rock", "agnes light", "One Good Light");
    for room in ["false_light_near", "false_light_crab", "false_light_south"] {
        assert!(
            does(&mut z, id, room, "douse light").contains("doused: done"),
            "{room}"
        );
    }
    pays(
        &mut z,
        id,
        "agnes_rock",
        "agnes light",
        "One Good Light",
        85_000,
    );

    // Pip doesn't talk about her to somebody he doesn't know
    waits(&mut z, id, "pips_loft", "pip mother");
    to_the_town(&mut z, id);
    starts(&mut z, id, "pips_loft", "pip town", "All's Well");
    kill(&mut z, id, "drowned_watchman", 8);
    kill(&mut z, id, "the_bellman", 1);
    give(&mut z, id, "moot_key", 1);
    pays(&mut z, id, "pips_loft", "pip town", "All's Well", 150_000);
    starts(&mut z, id, "pips_loft", "pip mother", "The Blue Door");
    assert!(does(&mut z, id, "the_blue_door", "take ribbon").contains("one pull"));
    pays(
        &mut z,
        id,
        "pips_loft",
        "pip mother",
        "The Blue Door",
        90_000,
    );

    starts(
        &mut z,
        id,
        "the_school",
        "crane roll",
        "Eighteen Small Coats",
    );
    give(&mut z, id, "slate", 4);
    assert!(
        z.say(id, "call roll")
            .contains("haven't got all the slates")
    );
    give(&mut z, id, "slate", 1);
    assert!(z.say(id, "call the roll").contains("The roll called: done"));
    pays(
        &mut z,
        id,
        "the_school",
        "crane roll",
        "Eighteen Small Coats",
        125_000,
    );

    waits(&mut z, id, "porters_cell", "oswin door");
    starts(&mut z, id, "pips_loft", "pip book", "The Register");
    does(&mut z, id, "the_strongroom", "take book");
    pays(
        &mut z,
        id,
        "porters_cell",
        "oswin book",
        "The Register",
        160_000,
    );
    starts(&mut z, id, "porters_cell", "oswin door", "Whoever Knocks");
    assert!(does(&mut z, id, "abbey_porch", "unbar door").contains("unbarred: done"));
    assert!(does(&mut z, id, "abbey_steps", "light lamp").contains("The lamp lit: done"));
    pays(
        &mut z,
        id,
        "porters_cell",
        "oswin door",
        "Whoever Knocks",
        120_000,
    );

    starts(
        &mut z,
        id,
        "coggs_shop",
        "adam pins",
        "Three Holes in a Beam",
    );
    give(&mut z, id, "gate_pin", 2);
    pays(
        &mut z,
        id,
        "coggs_shop",
        "adam pins",
        "Three Holes in a Beam",
        145_000,
    );
    assert_eq!(has(&z, id, "coggs_belt"), 1);
    lua::stop();
}

#[test]
fn nobody_is_asked_before_their_time_and_nan_has_had_no_post() {
    let mut z = load();
    let id = enter(&mut z, "Ann", "landing", 19);
    waits(&mut z, id, "landing", "nan work");
    waits(&mut z, id, "leech_house", "hester leeches");
    waits(&mut z, id, "gammers_house", "gammer dowager");
    waits(&mut z, id, "porters_cell", "oswin abbot");
    assert!(ask(&mut z, id, "landing", "nan letter").contains("been no post"));
    assert!(ask(&mut z, id, "landing", "nan lamp").contains("That's Wat's"));
    lua::stop();
}
