//! The royal army's camp (army_camp.lua): its rooms, who may come in, and what its people have to say.

use crate::old_trade_road::{NORTH, SOUTH, named, world};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put};
use crate::old_trade_road_maze::say;
use crate::old_trade_road_shrine::lines;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::move_user;
use silvermere_engine::{SessionId, World};
use silvermere_types::ids::RoomKey;

/// The camp's rooms, and who is in each.
const ROOMS: [(&str, &str); 13] = [
    ("army_camp_gate", "camp sergeant"),
    ("army_camp_watchtower", "royal lookout"),
    ("army_camp_wagon_yard", "army wagoner"),
    ("army_camp_street_south", ""),
    ("army_camp_quartermaster", "army quartermaster"),
    ("army_camp_smithy", "army smith"),
    ("army_camp_parade_ground", "recruit"),
    ("army_camp_barracks", "off-duty soldier"),
    ("army_camp_stockade", "orc prisoner"),
    ("army_camp_training_yard", "master-at-arms"),
    ("army_camp_street_north", ""),
    ("army_camp_infirmary", "army surgeon"),
    ("army_camp_pavilion", "royal army captain"),
];

fn at(w: &World, id: SessionId) -> RoomKey {
    let p = w.session(id).unwrap().player().unwrap();
    RoomKey::new(p.map.0, p.room.0)
}

#[test]
fn everybody_is_at_their_post() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("trade_road_28"));
    for (room, who) in ROOMS.into_iter().chain([
        ("army_camp_chapel", "army chaplain"),
        ("trade_road_28", "royal sentry"),
    ]) {
        let key = named(room);
        put(&mut w, id, key);
        rooms::tick(&mut w);
        let here = monsters(&w, key);
        let n = match who {
            "" => 0,
            "recruit" => 3,
            "royal sentry" => 2,
            _ => 1,
        };
        assert_eq!(here.len(), n, "{room}");
        assert!(
            here.iter().all(|&m| name_of(&w, m).ends_with(who)),
            "{room}"
        );
        // every way out has a way back
        for exit in w
            .room(key)
            .unwrap()
            .exits
            .iter()
            .filter(|e| e.target.0 != 0)
        {
            let there = w.room(RoomKey::new(key.map.0, exit.target.0)).unwrap();
            assert!(there.exits.iter().any(|e| e.target == key.room), "{room}");
        }
    }
    lua::stop();
}

#[test]
fn the_sentries_stop_an_outlaw_and_nobody_else() {
    let mut w = world();
    let road = named("trade_road_28");
    let id = player(&mut w, "Ayla", road);
    lines(&mut w, id);
    crate::casting::plr(&mut w, id).evil = 40;
    move_user(&mut w, id, NORTH, 0);
    assert_eq!(at(&w, id), road);
    let seen = lines(&mut w, id).join("\n");
    assert!(seen.contains("Not with that face, you don't."), "{seen}");
    crate::casting::plr(&mut w, id).evil = 39;
    assert!(move_user(&mut w, id, NORTH, 0));
    assert_eq!(at(&w, id), named("army_camp_gate"));
    // an outlaw who got in some other way may leave
    crate::casting::plr(&mut w, id).evil = 400;
    assert!(move_user(&mut w, id, SOUTH, 0));
    lua::stop();
}

#[test]
fn its_people_know_more_than_they_understand() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("trade_road_28"));
    for (room, line, answer) in [
        (
            "army_camp_stockade",
            "ask prisoner gate",
            "Goats don't use gate.",
        ),
        (
            "army_camp_stockade",
            "ask prisoner horns",
            "Horn for the goats.",
        ),
        ("army_camp_gate", "ask sergeant horns", "nobody comes"),
        ("army_camp_watchtower", "ask lookout west", "only rocks"),
        (
            "army_camp_barracks",
            "ask soldier goat",
            "He was following it",
        ),
        ("army_camp_pavilion", "ask captain city", "sends a runner"),
        ("army_camp_pavilion", "read map", "\"rocks\" written"),
    ] {
        put(&mut w, id, named(room));
        rooms::tick(&mut w);
        let seen = say(&mut w, id, line).replace(['\r', '\n'], " ");
        assert!(seen.contains(answer), "{line}: {seen}");
    }
    lua::stop();
}

#[test]
fn it_sells_heals_and_trains() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("army_camp_quartermaster"));
    let p = crate::casting::plr(&mut w, id);
    p.coins.gold = 1000;
    (p.basstr, p.str, p.maxwgt) = (250, 250, 17_000);
    let seen = say(&mut w, id, "list");
    assert!(
        seen.contains("goods 175 ") && seen.contains("goods 64 "),
        "{seen}"
    );
    assert!(!seen.contains("goods 14 "), "{seen}");
    let seen = say(&mut w, id, "buy goods 175");
    assert!(seen.contains("goods 175"), "{seen}");
    assert!(say(&mut w, id, "inventory").contains("goods 175"));
    put(&mut w, id, named("army_camp_smithy"));
    let seen = say(&mut w, id, "list");
    assert!(
        seen.contains("goods 37 ") && !seen.contains("goods 846 "),
        "{seen}"
    );
    // the surgeon
    crate::casting::plr(&mut w, id).hp = 19_900;
    put(&mut w, id, named("army_camp_infirmary"));
    say(&mut w, id, "buy healing");
    assert_eq!(crate::casting::plr(&mut w, id).hp, 20_000);
    // the yard, for all classes from level 12
    let yard = w.room(named("army_camp_training_yard")).unwrap().shopnum;
    let yard = &w.shops[&yard];
    assert_eq!(
        (yard.minlevel, yard.maxlevel, yard.trainclass.0),
        (12, 20, 0)
    );
    lua::stop();
}
