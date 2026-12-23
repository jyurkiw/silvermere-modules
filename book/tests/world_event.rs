//! The world event tutorial (book/src/tutorials/world-event.md). Part one's pack is put together from
//! the page's own blocks and played; part two's excerpts are looked up in the raid's files, so the
//! page can't fall behind them.

use crate::casting::lines;
use crate::events::{run, start_with, ticks};
use crate::old_trade_road::kill;

use silvermere_engine::combat::autocombat::background_energy;
use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::{Function, IntoLuaMulti, Table};
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::MessageLevel;
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const CHAPTER: &str = include_str!("../src/tutorials/world-event.md");
const OUTSIDE: RoomKey = RoomKey::new(1, 47);

fn blocks(kind: &str) -> Vec<String> {
    CHAPTER
        .replace("\r\n", "\n")
        .split(&format!("```{kind}\n"))
        .skip(1)
        .map(|b| b.split("```").next().unwrap().to_owned())
        .collect()
}

/// The file `name`: its blocks, one after another, as the reader puts them.
fn file(name: &str) -> String {
    let first = format!("-- {name}\n");
    let mine: Vec<_> = blocks("lua")
        .into_iter()
        .filter(|b| b.starts_with(&first))
        .collect();
    assert!(mine.len() > 1, "{name}");
    mine.join("\n")
}

/// The hill, with somebody at the fold.
fn fold() -> (World, SessionId) {
    let mut w = crate::casting::world();
    w.rooms.insert(
        OUTSIDE,
        silvermere_engine::world::blank::clear_room(OUTSIDE),
    );
    let mut state = w.room_state.values().next().unwrap().clone();
    state.monsters = Default::default();
    state.nummonsters = 0;
    w.room_state.insert(OUTSIDE, state);
    let mut own = crate::commons::sources();
    own.extend([
        ("packs/fold/pack.toml".into(), blocks("toml")[0].clone()),
        ("packs/fold/hill.lua".into(), file("hill.lua")),
        ("packs/fold/wolves.lua".into(), file("wolves.lua")),
        (
            "zz_test.lua".into(),
            "events = sm.require('packs.events.events') hill = sm.require('packs.fold.hill')
             ENDED = '' sm.on('events:finished', function(_, how) ENDED = how end)
             sm.on('do', function() CODE() end)"
                .into(),
        ),
    ]);
    start_with(&mut w, own);
    let id = enter(&mut w, "Ayla", OUTSIDE.room.0, MessageLevel::Low);
    let p = w.session_mut(id).unwrap().character.as_mut().unwrap();
    (p.hp, p.maxhp) = (20_000, 20_000);
    // and strong enough for her share
    (p.basstr, p.str, p.maxwgt) = (250, 250, 17_000);
    ticks(&mut w, 1);
    lines(&mut w, id);
    (w, id)
}

fn room(name: &str) -> RoomKey {
    let hill: Table = lua::host().unwrap().global("hill").unwrap();
    let at: Function = hill.get("at").unwrap();
    // by its full name: this isn't the pack asking
    let r: Table = at.call(format!("fold:{name}")).unwrap();
    RoomKey::new(r.get("map").unwrap(), r.get("room").unwrap())
}

fn here(w: &World, name: &str) -> Vec<ActiveMonsterId> {
    let all = w.room_state[&room(name)].monsters;
    all.into_iter().filter(|m| m.0 != 0).collect()
}

fn kinds(w: &World, name: &str) -> Vec<String> {
    let of = |m: &ActiveMonsterId| {
        w.monsters[&w.active_monsters.peek(*m).unwrap().knownnum]
            .name
            .clone()
    };
    let mut all: Vec<_> = here(w, name).iter().map(of).collect();
    all.sort();
    all
}

/// 15 seconds: three rounds, and a band's step.
fn turns(w: &mut World, n: usize) {
    for _ in 0..n {
        for _ in 0..3 {
            background_energy(w);
        }
        for _ in 0..5 {
            lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
                ().into_lua_multi(lua)
            });
        }
    }
}

fn ended() -> String {
    lua::host().unwrap().global("ENDED").unwrap()
}

#[test]
fn the_wolves_come_and_whoever_kills_them_is_paid() {
    let (mut w, id) = fold();
    run(&mut w, "events.start('wolves')");
    assert_eq!(kinds(&w, "sheepfold"), ["old shepherd", "sheepdog"]);
    let heard = lines(&mut w, id);
    assert!(
        heard.iter().any(|l| l.contains("a wolf howls")),
        "outside: {heard:?}"
    );
    // a minute of peace
    assert!(here(&w, "wolf_rocks").is_empty());
    ticks(&mut w, 2);
    assert_eq!(kinds(&w, "wolf_rocks"), ["hill wolf"; 4]);
    turns(&mut w, 4);
    assert_eq!(kinds(&w, "sheepfold").len(), 6);

    let fold = room("sheepfold");
    silvermere_engine::movement::move_user::set_user_location(&mut w, id, fold, true);
    lines(&mut w, id);
    let before = w
        .session(id)
        .unwrap()
        .character
        .as_ref()
        .unwrap()
        .coins
        .silver;
    for m in here(&w, "sheepfold") {
        if w.monsters[&w.active_monsters.peek(m).unwrap().knownnum].name == "hill wolf" {
            kill(&mut w, id, m);
        }
    }
    run(&mut w, "PTS = events.running('wolves'):ranks()[1].points");
    let points: i64 = lua::host().unwrap().global("PTS").unwrap();
    assert_eq!(points, 4);
    turns(&mut w, 1);
    assert_eq!(ended(), "won");
    let p = w.session(id).unwrap().character.as_ref().unwrap();
    assert_eq!(p.coins.silver - before, 20, "5 a wolf");
    let heard = lines(&mut w, id);
    assert!(heard.iter().any(|l| l.contains("some silver")), "{heard:?}");
    assert!(here(&w, "sheepfold").is_empty(), "nobody stands about");
    lua::stop();
}

// Nobody helps: they fight it out by themselves, and it ends one way or the other.
#[test]
fn it_ends_by_itself() {
    let (mut w, _) = fold();
    run(&mut w, "events.start('wolves')");
    ticks(&mut w, 2);
    let mut n = 0;
    while ended().is_empty() {
        turns(&mut w, 2);
        ticks(&mut w, 1);
        n += 1;
        assert!(n <= 40, "past its limit");
    }
    // the wolves stay if they've won
    let left = kinds(&w, "sheepfold");
    match ended().as_str() {
        "lost" => assert!(
            !left.is_empty() && left.iter().all(|k| k == "hill wolf"),
            "{left:?}"
        ),
        "won" => assert!(left.is_empty(), "{left:?}"),
        how => panic!("{how}"),
    }
    lua::stop();
}

/// A raid file's text, spaces evened out.
fn even(text: &str) -> String {
    text.split_whitespace().collect::<Vec<_>>().join(" ")
}

#[test]
fn the_raids_excerpts_are_in_its_files() {
    let raid = [
        (
            "raid",
            include_str!("../../zones/old_trade_road/raid/raid.lua"),
        ),
        (
            "city",
            include_str!("../../zones/old_trade_road/raid/city.lua"),
        ),
        (
            "clues",
            include_str!("../../zones/old_trade_road/raid/clues.lua"),
        ),
        (
            "garrison",
            include_str!("../../zones/old_trade_road/raid/garrison.lua"),
        ),
        (
            "message",
            include_str!("../../zones/old_trade_road/raid/message.lua"),
        ),
        (
            "soldiers",
            include_str!("../../zones/old_trade_road/raid/soldiers.lua"),
        ),
        (
            "spoils",
            include_str!("../../zones/old_trade_road/raid/spoils.lua"),
        ),
    ];
    let mut seen = 0;
    for block in blocks("lua") {
        let Some(rest) = block.strip_prefix("-- raid/") else {
            continue;
        };
        let (name, code) = rest.split_once(".lua\n").unwrap();
        let whole = even(raid.iter().find(|(n, _)| *n == name).expect(name).1);
        // `-- ...` is where the page leaves something out; what's around it comes in this order
        let mut from = 0;
        for piece in code.split("-- ...") {
            let piece = even(piece);
            let at = whole[from..].find(&piece);
            from += at.unwrap_or_else(|| panic!("not in {name}.lua:\n{piece}")) + piece.len();
        }
        seen += 1;
    }
    assert!(seen > 20, "{seen}");
}
