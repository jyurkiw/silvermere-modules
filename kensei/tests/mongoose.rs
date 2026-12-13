//! The Mongoose jutsu (kensei/mongoose.lua) on the combat fixture with a yard east of the
//! arena: the dart in and back, the refusals with nothing spent, the way back shut, and
//! Dancing Mongoose's blow at every foe.

use silvermere_engine::lua;
use silvermere_engine::world::blank;
use silvermere_engine::{RoomState, SessionId, World};
use silvermere_types::enums::ExitType;
use silvermere_types::flags::RoomFlags;
use silvermere_types::ids::{ActiveMonsterId, RoomId, RoomKey};

use crate::combat_flow::{ARENA, KOBOLD, RAT, spawn};
use crate::kensei_world::{kensei, mana, said, world};

const YARD: u32 = 2151;

/// The world with a yard east of the arena (and west back).
fn setup() -> World {
    let mut w = world();
    let key = RoomKey::new(1, YARD);
    let mut yard = blank::clear_room(key);
    yard.name = "Yard".into();
    yard.exits[3].target = RoomId(ARENA);
    w.room_state.insert(key, RoomState::of(&yard));
    w.rooms.insert(key, yard);
    w.rooms.get_mut(&RoomKey::new(1, ARENA)).unwrap().exits[2].target = RoomId(YARD);
    w
}

/// A tough monster in the yard.
fn in_yard(w: &mut World, known: silvermere_types::ids::MonsterNo, n: u16) -> ActiveMonsterId {
    let m = spawn(w, known, YARD, n);
    let mon = w.active_monsters.peek_mut(m).unwrap();
    (mon.hp, mon.maxhp) = (1000, 1000);
    m
}

fn room_of(w: &World, id: SessionId) -> u32 {
    w.session(id).unwrap().room_key().unwrap().room.0
}

fn has(lines: &[String], text: &str) -> bool {
    lines.iter().any(|l| l.contains(text))
}

/// The Kensei's own blow lines at `name` (the room's "Also here" line and the foes' own
/// blows left out).
fn struck(lines: &[String], name: &str) -> usize {
    lines
        .iter()
        .filter(|l| l.starts_with("You") && l.contains(name))
        .count()
}

#[test]
fn the_mongoose_darts_in_strikes_and_darts_back() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 16, &["mong"]);
    let k = in_yard(&mut w, KOBOLD, 40);
    let lines = said(&mut w, id, "mongoose east");
    assert!(
        has(&lines, "You dart east like a striking mongoose!"),
        "{lines:#?}"
    );
    assert_eq!(
        struck(&lines, "kobold thief"),
        1,
        "the blow's line: {lines:#?}"
    );
    assert!(has(&lines, "You dart back the way you came."), "{lines:#?}");
    assert_eq!(room_of(&w, id), ARENA);
    assert_eq!(mana(&w, id), 34, "6 Kai");
    // the kobold was angered: it turned on the Kensei
    assert_ne!(w.active_monsters.peek(k).unwrap().friendly, 1);
    // `mong e` is short for it
    let lines = said(&mut w, id, "mong e");
    assert!(has(&lines, "You dart east"), "{lines:#?}");
    lua::stop();
}

#[test]
fn a_named_foe_is_the_one_struck() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 16, &["mong"]);
    in_yard(&mut w, KOBOLD, 40);
    in_yard(&mut w, RAT, 41);
    let lines = said(&mut w, id, "mongoose east rat");
    assert_eq!(
        (struck(&lines, "giant rat"), struck(&lines, "kobold thief")),
        (1, 0),
        "{lines:#?}"
    );
    let lines = said(&mut w, id, "mongoose east dragon");
    assert!(has(&lines, "There is no dragon that way."), "{lines:#?}");
    lua::stop();
}

#[test]
fn a_refused_dart_spends_nothing() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 16, &["mong"]);
    let cases: [(&str, &str); 3] = [
        ("mongoose north", "There is nothing to strike that way."),
        ("mongoose east", "There is nothing to strike that way."),
        (
            "mongoose",
            "Usage: MONGOOSE <direction> [foe], or MONGOOSE <direction> ALL.",
        ),
    ];
    for (line, why) in cases {
        let lines = said(&mut w, id, line);
        assert!(has(&lines, why), "{line}: {lines:#?}");
    }
    // a safe room
    in_yard(&mut w, KOBOLD, 40);
    let yard = RoomKey::new(1, YARD);
    w.rooms
        .get_mut(&yard)
        .unwrap()
        .flags
        .insert(RoomFlags::PROTECTED);
    let lines = said(&mut w, id, "mongoose east");
    assert!(has(&lines, "You may not fight in there."), "{lines:#?}");
    w.rooms
        .get_mut(&yard)
        .unwrap()
        .flags
        .remove(RoomFlags::PROTECTED);
    // a shut door
    let east = &mut w.rooms.get_mut(&RoomKey::new(1, ARENA)).unwrap().exits[2];
    east.kind = ExitType::Door;
    east.par1 = 2;
    let lines = said(&mut w, id, "mongoose east");
    assert!(has(&lines, "The way east is shut."), "{lines:#?}");
    // INVOKE can't name a direction
    let lines = said(&mut w, id, "invoke mong");
    assert!(has(&lines, "Usage: MONGOOSE"), "{lines:#?}");
    assert_eq!(mana(&w, id), 40);
    assert_eq!(room_of(&w, id), ARENA);
    // not learned
    let other = kensei(&mut w, "Ayla", 16, &[]);
    let lines = said(&mut w, other, "mongoose east");
    assert!(
        has(&lines, "You have not learned Striking Mongoose Jutsu."),
        "{lines:#?}"
    );
    lua::stop();
}

#[test]
fn a_shut_way_back_leaves_the_kensei_in_the_foes_room() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 16, &["mong"]);
    in_yard(&mut w, KOBOLD, 40);
    let west = &mut w.rooms.get_mut(&RoomKey::new(1, YARD)).unwrap().exits[3];
    west.kind = ExitType::Door;
    west.par1 = 2;
    let lines = said(&mut w, id, "mongoose east");
    assert!(has(&lines, "The way back is shut!"), "{lines:#?}");
    assert_eq!(room_of(&w, id), YARD);
    lua::stop();
}

#[test]
fn dancing_mongoose_strikes_every_foe() {
    let mut w = setup();
    let id = kensei(&mut w, "Devin", 32, &["mong", "dmng"]);
    in_yard(&mut w, KOBOLD, 40);
    in_yard(&mut w, RAT, 41);
    let lines = said(&mut w, id, "mongoose east all");
    assert!(
        has(
            &lines,
            "You dance through the exit like a mongoose among snakes!"
        ),
        "{lines:#?}"
    );
    assert_eq!(
        (struck(&lines, "kobold thief"), struck(&lines, "giant rat")),
        (1, 1),
        "{lines:#?}"
    );
    assert_eq!(mana(&w, id), 28, "12 Kai");
    assert_eq!(room_of(&w, id), ARENA);
    // a Kensei without it can't
    let other = kensei(&mut w, "Ayla", 16, &["mong"]);
    let lines = said(&mut w, other, "mongoose east all");
    assert!(
        has(&lines, "You have not learned Dancing Mongoose Jutsu."),
        "{lines:#?}"
    );
    lua::stop();
}
