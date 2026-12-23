//! The siege of Fourways (fourways/siege.lua): war bands and royal patrols on the seven roads, only near players.

use crate::old_trade_road::{EAST, at, kill, named, world};
use crate::old_trade_road_bull_yard::{monsters, name_of, player, put, room_of, round};
use crate::old_trade_road_goatpath::medium_tick;
use crate::old_trade_road_shrine::lines;

use std::collections::BTreeSet;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua;
use silvermere_engine::monsters::owned::{despawn, takes_friendly_spells};
use silvermere_engine::movement::move_user::move_user;
use silvermere_engine::{SessionId, World};
use silvermere_testkit::fixtures::casting as c;
use silvermere_types::enums::Magery;
use silvermere_types::flags::PlayerSettings;
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const SOLDIER: &str = "oyal army pikeman";
const HORDE: [&str; 5] = [
    "gnoll axeman",
    "gnoll scout",
    "hobgoblin",
    "orc berserker",
    "orc warrior",
];
const APPROACHES: [&str; 7] = [
    "south",
    "west",
    "northwest",
    "pass",
    "northeast",
    "east",
    "southeast",
];

/// Room `n` of an approach, 1 next to its gate.
fn room(approach: &str, n: usize) -> RoomKey {
    match approach {
        "south" => named(&format!("north_road_{}", 61 - n)),
        _ => named(&format!("{approach}_road_{n}")),
    }
}

/// Those of one side out on an approach, with the room each is in.
fn on(w: &World, approach: &str, army: bool) -> Vec<(ActiveMonsterId, usize)> {
    let mut out = Vec::new();
    for n in 1..=4 {
        for m in monsters(w, room(approach, n)) {
            let name = name_of(w, m);
            let theirs = if army {
                name.ends_with(SOLDIER)
            } else {
                HORDE.iter().any(|h| name.ends_with(h))
            };
            if theirs {
                out.push((m, n));
            }
        }
    }
    out
}

fn all(w: &World) -> Vec<ActiveMonsterId> {
    let both = APPROACHES
        .iter()
        .flat_map(|a| [on(w, a, true), on(w, a, false)]);
    both.flatten().map(|(m, _)| m).collect()
}

fn ticks(w: &mut World, n: usize) {
    for _ in 0..n {
        medium_tick(w);
    }
}

/// Medium ticks with a combat round after each.
fn battle(w: &mut World, n: usize) {
    for _ in 0..n {
        medium_tick(w);
        let everyone = all(w);
        round(w, &everyone);
    }
}

fn hp_of(w: &World, m: ActiveMonsterId) -> Option<i16> {
    w.active_monsters.peek(m).map(|a| a.hp)
}

#[test]
fn both_sides_come_out_near_a_player_and_go_when_nobody_is() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_crossroads"));
    ticks(&mut w, 20);
    assert!(all(&w).is_empty(), "the middle of the post isn't near");
    for approach in APPROACHES {
        // two rooms past the fighting is near enough
        put(&mut w, id, room(approach, 6));
        ticks(&mut w, 1);
        let army = on(&w, approach, true);
        let horde = on(&w, approach, false);
        assert_eq!(army.len(), 4, "{approach}");
        assert!(army.iter().all(|&(_, n)| n == 1), "out of the gate");
        assert!((3..=5).contains(&horde.len()), "{approach}");
        assert!(horde.iter().all(|&(_, n)| n >= 3), "out of bowshot");
        assert_eq!(all(&w).len(), army.len() + horde.len(), "nowhere else");
        put(&mut w, id, named("fourways_crossroads"));
        ticks(&mut w, 2);
        assert!(!all(&w).is_empty(), "not the moment your back's turned");
        ticks(&mut w, 4);
        assert!(all(&w).is_empty(), "{approach}");
    }
    lua::stop();
}

#[test]
fn a_patrol_walks_out_from_the_gate_and_back() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_north_gate"));
    lines(&mut w, id);
    let mut route = Vec::new();
    for _ in 0..30 {
        medium_tick(&mut w);
        for (m, _) in on(&w, "pass", false) {
            despawn(&mut w, m);
        }
        let army = on(&w, "pass", true);
        assert_eq!(army.len(), 4);
        assert!(
            army.iter().all(|&(_, n)| n == army[0].1),
            "they keep together"
        );
        if route.last() != Some(&army[0].1) {
            route.push(army[0].1);
        }
    }
    assert_eq!(route, [1, 2, 3, 4, 3, 2, 1]);
    let seen = lines(&mut w, id).join(" ");
    assert!(seen.contains("A patrol files out"), "{seen}");
    lua::stop();
}

#[test]
fn they_fight_wherever_they_meet() {
    let mut w = world();
    // nobody where they meet
    player(&mut w, "Ayla", named("fourways_north_gate"));
    ticks(&mut w, 1);
    let army: Vec<_> = on(&w, "pass", true).into_iter().map(|(m, _)| m).collect();
    let horde: Vec<_> = on(&w, "pass", false).into_iter().map(|(m, _)| m).collect();
    let before = |w: &World, side: &[ActiveMonsterId]| {
        side.iter()
            .map(|&m| hp_of(w, m).map_or(0, i32::from))
            .sum::<i32>()
    };
    let (ours, theirs) = (before(&w, &army), before(&w, &horde));
    battle(&mut w, 40);
    assert!(before(&w, &army) < ours, "the soldiers were hurt");
    assert!(before(&w, &horde) < theirs, "and so was the band");
    lua::stop();
}

#[test]
fn a_dead_band_leaves_the_road_clear_for_a_while() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_north_gate"));
    ticks(&mut w, 1);
    for (m, _) in on(&w, "pass", false) {
        kill(&mut w, id, m);
    }
    ticks(&mut w, 55);
    assert!(on(&w, "pass", false).is_empty());
    ticks(&mut w, 10);
    assert!(!on(&w, "pass", false).is_empty());
    lua::stop();
}

#[test]
fn only_so_many_are_out_at_once() {
    let mut w = world();
    let mut names = ["Ayla", "Bryn", "Cato", "Dana", "Edda"].into_iter();
    for approach in ["south", "west", "pass", "east", "southeast"] {
        player(&mut w, names.next().unwrap(), room(approach, 5));
    }
    for _ in 0..10 {
        medium_tick(&mut w);
        assert!(all(&w).len() <= 24, "{}", all(&w).len());
    }
    assert!(all(&w).len() >= 21, "{}", all(&w).len());
    lua::stop();
}

#[test]
fn a_player_out_on_a_road_comes_before_those_in_the_gates() {
    let mut w = world();
    let mut names = ["Ayla", "Bryn", "Cato", "Dana"].into_iter();
    for gate in ["west", "north", "east"] {
        let key = named(&format!("fourways_{gate}_gate"));
        player(&mut w, names.next().unwrap(), key);
    }
    ticks(&mut w, 2);
    player(&mut w, names.next().unwrap(), room("south", 3));
    ticks(&mut w, 1);
    assert_eq!(on(&w, "south", true).len(), 4);
    assert!(on(&w, "south", false).len() >= 3);
    assert!(all(&w).len() <= 24, "{}", all(&w).len());
    lua::stop();
}

/// A druid's MEND, taught to whoever it is.
fn teach_mend(w: &mut World, id: SessionId) {
    let from = c::world();
    w.classes.insert(c::DRUID, from.classes[&c::DRUID].clone());
    for (n, race) in &from.races {
        w.races.entry(*n).or_insert_with(|| race.clone());
    }
    for (n, message) in &from.messages {
        w.messages.entry(*n).or_insert_with(|| message.clone());
    }
    let mut mend = from.spells[&c::MEND].clone();
    mend.magery = Magery::Druid;
    w.spells.insert(mend.number, mend);
    let p = c::plr(w, id);
    p.settings = PlayerSettings::VALIDATED | PlayerSettings::CANCAST;
    (p.class, p.race, p.level) = (c::DRUID, c::HUMAN, 20);
    (p.mana, p.maxmana, p.spellcast) = (200, 200, 200);
    (p.energy, p.maxenergy) = (1000, 1000);
    p.nspellslots = 100;
    p.spellbook = vec![silvermere_types::ids::SpellNo(0); 100];
    p.spellbook[0] = c::MEND;
}

#[test]
fn a_player_can_heal_the_soldiers() {
    let mut w = world();
    let id = player(&mut w, "Ayla", room("pass", 1));
    ticks(&mut w, 1);
    let soldier = on(&w, "pass", true)[0].0;
    assert!(takes_friendly_spells(&w, soldier));
    for (m, _) in on(&w, "pass", false) {
        assert!(!takes_friendly_spells(&w, m));
    }
    teach_mend(&mut w, id);
    for (m, _) in on(&w, "pass", true) {
        w.active_monsters.by_number_mut(m).unwrap().hp = 20;
    }
    lines(&mut w, id);
    execute_input(&mut w, id, "cast mend pikeman", false);
    let seen = lines(&mut w, id).join(" ");
    let healed = on(&w, "pass", true)
        .iter()
        .any(|&(m, _)| hp_of(&w, m) > Some(20));
    assert!(healed, "{seen}");
    lua::stop();
}

#[test]
fn neither_side_comes_into_the_post() {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("fourways_west_gate"));
    let post: Vec<RoomKey> = [
        "west_gate",
        "east_gate",
        "north_gate",
        "south_gate",
        "street_w3",
    ]
    .iter()
    .map(|n| named(&format!("fourways_{n}")))
    .collect();
    for _ in 0..60 {
        battle(&mut w, 1);
        for &key in &post {
            let strangers = monsters(&w, key)
                .into_iter()
                .filter(|&m| name_of(&w, m) != "gate guard");
            assert_eq!(strangers.count(), 0, "{key:?}");
        }
    }
    // nor after somebody who runs for the gate with the whole band behind her
    let out = room("west", 1);
    put(&mut w, id, out);
    ticks(&mut w, 1);
    let chasing: Vec<_> = on(&w, "west", false).into_iter().map(|(m, _)| m).collect();
    for &m in &chasing {
        crate::old_trade_road_bull_yard::place(&mut w, m, out);
        w.active_monsters.by_number_mut(m).unwrap().following = "Ayla".into();
    }
    assert!(move_user(&mut w, id, EAST, 0));
    assert_eq!(at(&w, id), post[0]);
    for _ in 0..20 {
        for &m in &chasing {
            silvermere_engine::monsters::following::fast_update_monster(&mut w, m);
        }
    }
    for &m in &chasing {
        if w.active_monsters.peek(m).is_some() {
            assert_eq!(room_of(&w, m), out);
        }
    }
    lua::stop();
}

#[test]
fn the_soldiers_turn_on_an_outlaw() {
    let mut w = world();
    let out = room("south", 1);
    let id = player(&mut w, "Ayla", out);
    c::plr(&mut w, id).evil = 40;
    ticks(&mut w, 1);
    lines(&mut w, id);
    battle(&mut w, 3);
    let seen = lines(&mut w, id).join("\n");
    let hers: BTreeSet<_> = seen.lines().filter(|l| l.contains(SOLDIER)).collect();
    assert!(
        hers.iter().any(|l| l.contains(" you")),
        "the soldiers go for her: {seen}"
    );
    // and an honest traveller is left alone
    let other = room("pass", 1);
    let honest = player(&mut w, "Bryn", other);
    ticks(&mut w, 1);
    lines(&mut w, honest);
    battle(&mut w, 3);
    let seen = lines(&mut w, honest).join("\n");
    assert!(
        !seen
            .lines()
            .any(|l| l.contains(SOLDIER) && l.contains(" you")),
        "{seen}"
    );
    lua::stop();
}
