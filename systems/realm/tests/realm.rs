//! realm: a zone's place (atlas.lua) and telling its story (story.lua), with a small zone of the
//! test's own.

use crate::realm_zones::{Allow, Zones};
use silvermere_engine::lua;
use silvermere_engine::movement::move_user::move_user;

const TOML: &str = "name = \"toy\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n\
    depends = [{ name = \"realm\", source = \"x\" }, { name = \"old_trade_road\", source = \"x\" }]\n";

const TOY: &str = r##"
local realm = sm.require('packs.realm.realm')
local cm = sm.require('packs.commons.commons').at_least(2)
local z = realm.zone{ pack = 'toy', name = 'The Toy', road = 'southeast_road' }
z:open_road{ name = 'The Way Through', to = 'gate',
  desc = 'The stones have been cleared from half of the road, and a cart might get by if the carter held his breath.' }
sm.define.item{ id = 'tooth', like = 486, name = 'eel tooth', desc = 'A long tooth.' }
sm.define.item{ id = 'ring', like = 486, name = 'tin ring', desc = 'A tin ring.' }
local EEL = cm.monsters.build_monster{ pack = 'toy', id = 'eel', name = 'mud eel', desc = 'A long eel.', level = 1, exp = 10,
  maxhp = 10, energy = 1000, ac = 1, montype = 'Group13', genindex = 1000,
  attacks = { { name = 'bite', verb = 'bites', pct = 100, accuracy = 10, min = 1, max = 2, energy = 500 } },
  items = { { item = sm.id.item('tooth'), pct = 100 } } }
local MILLER = cm.monsters.build_monster{ pack = 'toy', id = 'miller', name = 'miller', desc = 'A floury man.', level = 1, exp = 0,
  maxhp = 10, energy = 1000, ac = 1, montype = 'NPC', genindex = 0, alignment = 'lawful good',
  attacks = { { name = 'fist', verb = 'hits', pct = 100, accuracy = 10, min = 1, max = 2, energy = 500 } },
  greeting = 'Hm.', answers = { { 'WEIR', '"Ah."', clause = 'toy_miller' } } }
local story = realm.story('toy')
story:quest{ key = 'eels', name = 'The Eels', description = 'Kill eels.', level = 10, not_yet = '"Grow a bit."',
  after = { 'red_valley_not_here:mark' },
  ask = '"Look at the pond."', waiting = '"Well?"',
  objectives = { { id = 'eels', kind = 'kill', count = 2, monsters = { EEL }, text = 'Mud eels killed' } },
  places = { { id = 'pond', room = z:room('pond'), text = 'The pond' } },
  bring = { { item = sm.id.item('tooth'), count = 2 } },
  done = '"So that\'s what it was."', pay = { exp = 100, gold = 5, items = { sm.id.item('ring') } }, mark = 'eels',
  again = { exp = 10, done = '"More?"' } }
story:quest{ key = 'next', name = 'What Next', description = 'More.', after = { 'eels', function(p) return realm.has(p, 'toy:eels') end },
  ask = '"There\'s a letter."', deeds = { { id = 'letter', text = 'The letter' } }, done = '"Good."' }
story:giver{ clause = 'toy_miller', quests = { 'eels', 'next' }, idle = '"Mind the eels."' }
sm.command{ word = 'readit', run = function(p) story:deed(p, 'next', 'letter') end }
"##;

/// The toy's areas. The crossroads is -3,80 and the southeast road ends at 21,-16 from it, so the field's top left
/// corner is the zone's own 1,-1.
const FIELD: &str = r##"{ "id": "field", "map": "toy", "at": [19, 63, 0],
  "rows": [
    "G",
    " \\",
    "  .-.-.",
    "  |X| h",
    "  .-. .",
    "      |",
    "      P"
  ],
  "legend": {
    ".": { "name": "A Field", "tags": ["muddy"], "texts": [
        "Rows of beans run away downhill in the mud, and somebody has gone to the trouble of tying up every one of them.",
        "The barley has been trodden flat here in a wide ring, and there are feathers in the middle of it, and no bird at all.",
        "A stone trough stands in the long grass by the hedge, green to the brim, with one drowned beetle going slowly round." ],
      "details": ["A crow is watching.", "It smells of rain."], "spawn": { "group": "Group13", "levels": [1000, 1000], "most": 2 } },
    "G": { "id": "gate", "name": "A Field Gate",
      "desc": "The gate has come off its post and been leaned there ever since, by somebody who meant to come back to it.", "den": "miller" },
    "P": { "id": "pond", "name": "A Pond", "tags": ["muddy"],
      "desc": "Brown water, very still, with a rim of trodden mud. Whatever drinks here does it at night and has three toes." }
  },
  "ways": { "h": { "hidden": true, "search_bonus": 50 } },
  "dens": { "miller": { "monsters": [{ "monster": "miller" }], "count": { "1": 1 }, "delay": 5 } },
  "links": [
    { "from": "gate", "dir": "northwest", "to": "old_trade_road:southeast_road_20" },
    { "from": "pond", "dir": "down", "to": "bed" }
  ] }"##;

const UNDER: &str = r##"{ "id": "under", "map": "toy", "at": [22, 60, -1], "rows": ["B"],
  "legend": { "B": { "id": "bed", "name": "The Bed of the Pond",
    "desc": "It's cold and black, and the mud takes your boots to the ankle and thinks about the rest of you.",
    "arena": { "group": "NPC", "always": ["miller"], "most": 1, "delay": 10 } } },
  "links": [{ "from": "bed", "dir": "up", "to": "pond" }] }"##;

fn toy() -> Zones {
    toy_with(TOY, FIELD, UNDER)
}

fn toy_with(lua: &str, field: &str, under: &str) -> Zones {
    Zones::load_with(
        &["old_trade_road", "realm"],
        &[
            ("packs/toy/pack.toml", TOML),
            ("packs/toy/areas/field.json", field),
            ("packs/toy/areas/under.json", under),
            ("packs/toy/toy.lua", lua),
        ],
    )
}

#[test]
fn a_drawing_is_a_zone_that_passes_every_check() {
    let z = toy();
    z.check(
        "toy",
        &Allow {
            items: &["ring"],
            ..Allow::default()
        },
    );
    assert_eq!(z.variety("toy"), (9, 8));
    let at = |n: &str| z.w.rooms[&z.room(&format!("toy:{n}"))].clone();
    // the cross in the middle of the drawing: both ways over
    assert_eq!(
        at("field_1_1").exits[6].target,
        z.room("toy:field_2_2").room
    );
    assert_eq!(
        at("field_2_1").exits[7].target,
        z.room("toy:field_1_2").room
    );
    // the road leads on, in its own direction, and back
    let last = z.room("old_trade_road:southeast_road_20");
    assert_eq!(z.w.rooms[&last].name, "The Way Through");
    assert_eq!(z.w.rooms[&last].exits[6].target, z.room("toy:gate").room);
    assert_eq!(at("gate").exits[5].target, last.room);
    lua::stop();
}

#[test]
fn whoever_is_always_in_a_room_is_there_as_a_player_walks_in() {
    let mut z = toy();
    let ann = z.enter("Ann", "toy:pond", 10);
    z.seen(ann);
    // 9 is down
    assert!(move_user(&mut z.w, ann, 9, 0));
    let seen = z.seen(ann);
    assert!(seen.contains("Also here: miller"), "{seen}");
    lua::stop();
}

#[test]
fn a_walk_into_every_lair_finds_somebody_in_each() {
    // the den at the gate, and the miller's
    assert_eq!(toy().walk_into_lairs("toy", &[]), 2);
    lua::stop();
}

#[test]
fn a_room_in_the_wrong_place_stops_the_load() {
    for (field, under, why) in [
        (
            FIELD.replace("[19, 63, 0]", "[19, 65, 0]"),
            UNDER.to_string(),
            "outside the wedge",
        ),
        (
            FIELD.to_string(),
            UNDER.replace("[22, 60, -1]", "[22, 60, 0]"),
            "on top of",
        ),
        (
            FIELD.to_string(),
            UNDER.replace("\"at\": [22, 60, -1], ", ""),
            "it needs `at`",
        ),
    ] {
        assert!(field != FIELD || under != UNDER);
        let got = std::panic::catch_unwind(|| {
            toy_with(TOY, &field, &under);
        });
        let e = got.expect_err(why);
        let e = e.downcast_ref::<String>().cloned().unwrap_or_default();
        assert!(e.contains(why), "{why}: {e}");
    }
}

#[test]
fn lua_finds_a_zones_rooms_by_their_tags_and_their_places() {
    let lua = format!(
        "{TOY}\nlocal t = table.concat(z:tagged('muddy'), ' ')\n\
         assert(t == 'field_1_1 field_2_1 field_3_1 field_1_2 field_2_2 field_3_2 pond', t)\n\
         local g, b = z.where.gate, z.where.bed\n\
         assert(g[1] == 1 and g[2] == -1 and g[3] == 0 and b[1] == 4 and b[2] == -4 and b[3] == -1)\n\
         assert(not pcall(z.tagged, z, 'dry'))\n"
    );
    toy_with(&lua, FIELD, UNDER);
    lua::stop();
}

#[test]
fn a_quest_is_given_done_paid_and_followed_by_the_next() {
    let mut z = toy();
    let ann = z.enter("Ann", "toy:gate", 9);
    let kind = z.room("toy:gate");
    if z.w.room_state[&kind].monsters.iter().all(|m| m.0 == 0) {
        z.spawn(kind, "toy:miller");
    }
    assert!(z.say(ann, "ask miller weir").contains("Grow a bit"));
    crate::casting::plr(&mut z.w, ann).level = 10;
    let seen = z.say(ann, "ask miller weir");
    assert!(
        seen.contains("Look at the pond") && seen.contains("Quest started"),
        "{seen}"
    );
    let seen = z.kill(ann, "toy:eel", 3);
    assert!(seen.contains("Mud eels killed: done"), "{seen}");
    assert!(z.say(ann, "ask miller weir").contains("Well?"));
    assert!(z.go(ann, "toy:pond").contains("The pond: done"));
    z.go(ann, "toy:gate");
    assert!(z.say(ann, "ask miller weir").contains("Well?"), "no teeth");
    z.give(ann, "toy:tooth", 3);
    let before = z.exp(ann);
    let seen = z.say(ann, "ask miller weir");
    assert!(seen.contains("Quest complete: The Eels"), "{seen}");
    assert_eq!(z.exp(ann) - before, 100);
    assert_eq!((z.has(ann, "toy:tooth"), z.has(ann, "toy:ring")), (1, 1));
    // the next, which takes a deed
    assert!(z.say(ann, "ask miller weir").contains("a letter"));
    z.say(ann, "readit");
    assert!(
        z.say(ann, "ask miller weir")
            .contains("Quest complete: What Next")
    );
    assert!(z.say(ann, "ask miller weir").contains("Mind the eels"));
    // and the eels again, for less
    z.give(ann, "toy:tooth", 1);
    let before = z.exp(ann);
    assert!(z.say(ann, "ask miller weir").contains("More?"));
    assert_eq!(z.exp(ann) - before, 10);
    lua::stop();
}

#[test]
fn the_roads_are_where_the_old_trade_road_has_them() {
    // walked from the crossroads: atlas.lua's numbers are the rooms' places
    let z = Zones::load(&["realm", "old_trade_road"]);
    let atlas = include_str!("../atlas.lua");
    let step = [
        (0, 1),
        (0, -1),
        (1, 0),
        (-1, 0),
        (1, 1),
        (-1, 1),
        (1, -1),
        (-1, -1),
    ];
    let start = z.room("old_trade_road:fourways_crossroads");
    let mut at = std::collections::BTreeMap::from([(start, (0i32, 0i32))]);
    let mut todo = vec![start];
    while let Some(k) = todo.pop() {
        let (x, y) = at[&k];
        for (d, e) in z.w.rooms[&k].exits.iter().take(8).enumerate() {
            let to = silvermere_types::ids::RoomKey {
                map: k.map,
                room: e.target,
            };
            if e.target.0 != 0
                && e.kind != silvermere_types::enums::ExitType::MapChange
                && !at.contains_key(&to)
            {
                at.insert(to, (x + step[d].0, y + step[d].1));
                todo.push(to);
            }
        }
    }
    let mut wedges = Vec::new();
    for road in [
        "southeast",
        "west",
        "east",
        "northeast",
        "northwest",
        "pass",
    ] {
        let (x, y) = at[&z.room(&format!("old_trade_road:{road}_road_20"))];
        let line = atlas
            .lines()
            .find(|l| l.trim_start().starts_with(&format!("{road}_road = {{")));
        let line = line.unwrap();
        assert!(
            line.contains(&format!("x = {x}, y = {y},")),
            "{road}: {x},{y}, not {line}"
        );
        let (dx, dy) = match road {
            "southeast" => (1, -1),
            "west" => (-1, 0),
            "east" => (1, 0),
            "northeast" => (1, 1),
            "northwest" => (-1, 1),
            _ => (0, 1),
        };
        wedges.push((road, x, y, dx, dy));
    }
    // no room of the old trade road's is in any zone's wedge, and no place at all is in two
    let within = |&(_, ax, ay, dx, dy): &(&str, i32, i32, i32, i32), x: i32, y: i32| {
        let n = f64::from(dx * dx + dy * dy).sqrt();
        let along = f64::from((x - ax) * dx + (y - ay) * dy) / n;
        let across = f64::from((x - ax) * dy - (y - ay) * dx).abs() / n;
        along > 0.0 && across <= along * 0.414_213_56 + 1e-6
    };
    let names: std::collections::BTreeMap<_, _> = z
        .names(silvermere_script::Kind::Room, "old_trade_road")
        .into_iter()
        .map(|(n, i)| (silvermere_script::ids::room_key(i), n))
        .collect();
    let inside: Vec<_> = at
        .iter()
        .filter_map(|(k, &(x, y))| {
            let w = wedges.iter().find(|w| within(w, x, y))?;
            Some(format!("{} in {}", names[&(k.map.0, k.room.0)], w.0))
        })
        .collect();
    assert!(inside.is_empty(), "{inside:?}");
    for x in -300..=300 {
        for y in -300..=300 {
            assert!(
                wedges.iter().filter(|w| within(w, x, y)).count() < 2,
                "{x},{y}"
            );
        }
    }
    lua::stop();
}
