//! The six zones past Fourways, all installed: they share one grid with no room on top of another,
//! and what one zone starts another can finish.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::royal_city_quests as city;
use crate::winter_march_quests::{self as march, ASH, ORLA, begun, of, paid};
use silvermere_engine::SessionId;
use silvermere_engine::lua;

const ALL: [&str; 6] = [
    "red_valley",
    "west_wood",
    "sallow_mere",
    "royal_city",
    "high_fells",
    "winter_march",
];

/// Asks somebody where they live, and puts them there if they're out.
fn ask(z: &mut Zones, id: SessionId, room: &str, who: &str, line: &str) -> String {
    z.go(id, room);
    let (key, kind) = (z.room(room), z.kind(who));
    let there = z.w.room_state[&key].monsters.iter().any(|m| {
        z.w.active_monsters
            .peek(*m)
            .is_some_and(|a| a.knownnum == kind)
    });
    if !there {
        z.spawn(key, who);
    }
    let p = plr(&mut z.w, id);
    (p.hp, p.maxhp) = (30_000, 30_000);
    z.say(id, line)
}

/// The king's answer, from his throne to the Marshal's table and the hill, and the sword back.
fn the_kings_quest(z: &mut Zones) {
    let ann = city::hero(z, "Ann", "gate_passage");
    for q in city::SEALS.iter().chain([&city::KING[0]]) {
        city::play(z, ann, q);
    }
    let talk = |z: &mut Zones| city::ask(z, ann, "throne", "king_aldric", "aldric", "answer");
    let seen = talk(z);
    assert!(seen.contains("Quest started: The King's Answer"), "{seen}");
    assert_eq!(z.has(ann, "royal_city:kings_answer"), 1);

    plr(&mut z.w, ann).level = 50;
    march::as_far_as_the_answer(z, ann);
    let seen = paid(z, ann, of(ORLA, "answer"), "An Answer", 1500);
    assert!(seen.contains("He actually wrote"), "{seen}");
    begun(z, ann, of(ORLA, "marshal"), "In His Own Hand");
    let seen = paid(z, ann, of(ASH, "post"), "In His Own Hand", 5000);
    assert!(seen.contains("still crooked"), "{seen}");
    assert_eq!(z.has(ann, "royal_city:kings_answer"), 0, "he keeps it");
    assert_eq!(z.has(ann, "winter_march:marshals_sword"), 1);
    assert!(
        !talk(z).contains("Quest complete"),
        "the hill is still to come"
    );
    march::as_far_as_the_end(z, ann);

    let before = z.exp(ann);
    let seen = talk(z);
    assert!(seen.contains("Quest complete: The King's Answer"), "{seen}");
    assert_eq!(z.exp(ann) - before, 8_000_000);
    assert_eq!(z.has(ann, "winter_march:marshals_sword"), 0);
    // and he has it now: the Marshal hasn't another to give
    let seen = march::ask(z, ann, ASH.0, ASH.1, ASH.2, "sword");
    assert!(seen.contains("on the WALL"), "{seen}");
}

/// The porter's old post: a letter for somebody in every zone, and each of them takes it.
fn the_undelivered_post(z: &mut Zones) {
    let ann = city::hero(z, "Bryn", "gate_passage");
    plr(&mut z.w, ann).level = 50;
    let first = &city::SEALS[0];
    city::play(z, ann, first);
    let porter = |z: &mut Zones| city::ask(z, ann, "gatehouse", "quill", "quill", "letters");
    let seen = porter(z);
    assert!(
        seen.contains("Quest started: The Undelivered Post"),
        "{seen}"
    );
    for pack in ALL {
        assert_eq!(
            z.has(ann, &format!("royal_city:letter_{pack}")),
            1,
            "{pack}"
        );
    }
    z.go(ann, "royal_city:tansys_room");
    for (pack, room, who, line) in [
        ("red_valley", "daylight", "tam_corrie", "ask corrie letter"),
        ("west_wood", "mill_loft", "jennet_pask", "ask jennet letter"),
        ("sallow_mere", "landing", "nan_ferrier", "ask nan letter"),
        ("high_fells", "winch", "dagna_deepdelve", "ask dagna letter"),
        (
            "winter_march",
            "wills_place",
            "will_finch",
            "ask finch letter",
        ),
    ] {
        assert!(!porter(z).contains("Quest complete"), "before {pack}");
        let seen = ask(
            z,
            ann,
            &format!("{pack}:{room}"),
            &format!("{pack}:{who}"),
            line,
        );
        assert_eq!(
            z.has(ann, &format!("royal_city:letter_{pack}")),
            0,
            "{pack}: {seen}"
        );
    }
    let seen = porter(z);
    assert!(seen.contains("Quest complete"), "{seen}");
    assert_eq!(z.has(ann, "royal_city:porters_cape"), 1);
}

#[test]
#[ignore = "nine minutes to load: run it by hand after a change to a zone's story, tags or marks"]
fn all_six_zones_hold_together() {
    // it refuses a room on top of another zone's, or outside its own wedge
    let mut z = Zones::load(&ALL);
    the_kings_quest(&mut z);
    the_undelivered_post(&mut z);
    lua::stop();
}
