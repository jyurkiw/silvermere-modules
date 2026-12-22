//! The random area tutorial (book/src/tutorials/random-area.md): its pack put together from
//! the page's own blocks, grown from many seeds, walked, and started again.

use std::collections::BTreeSet;
use std::sync::Arc;

use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_engine::pack_store::PackStores;
use silvermere_engine::{SessionId, World};
use silvermere_script::{IdLock, Tier};
use silvermere_types::ids::RoomKey;

use crate::casting::{druid, world};

const CHAPTER: &str = include_str!("../src/tutorials/random-area.md");
const OUTSIDE: RoomKey = RoomKey::new(1, 47);
// the exits' order: north, south, east, west, then the diagonals
const UP: usize = 8;
const DOWN: usize = 9;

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

fn setup(w: &mut World, own: Vec<(String, String)>) {
    let mut sources = crate::commons::sources();
    sources.extend(w.pack_stores.at_start_sources());
    sources.extend(own);
    w.script_setup = Some(Arc::new(ScriptSetup {
        sources,
        memory: 16 * 1024 * 1024,
        budgets: Default::default(),
        lock: IdLock::default(),
    }));
}

/// A server start, with the table as an earlier world left it.
fn start(earlier: Option<&PackStores>) -> World {
    let mut w = world();
    w.rooms.insert(
        OUTSIDE,
        silvermere_engine::world::blank::clear_room(OUTSIDE),
    );
    let mut state = w.room_state.values().next().unwrap().clone();
    state.monsters = Default::default();
    state.nummonsters = 0;
    w.room_state.insert(OUTSIDE, state);
    let (toml, sql) = (&blocks("toml")[0], &blocks("sql")[0]);
    silvermere_testkit::pack_stores::install(&mut w, toml, &[sql]).expect("the table");
    if let Some(earlier) = earlier {
        let to = w.pack_stores.get_mut("cave", "cave").unwrap();
        for (_, row) in earlier.get("cave", "cave").unwrap().rows(None) {
            to.load(None, row.clone());
        }
    }
    let own = [
        ("pack.toml", toml.clone()),
        ("grow.lua", file("grow.lua")),
        ("cave.lua", file("cave.lua")),
    ]
    .map(|(n, text)| (format!("packs/cave/{n}"), text));
    setup(&mut w, own.into());
    lua::define_into_world(&mut w).expect("the chapter's definitions apply");
    lua::start(&mut w).expect("the chapter's pack starts");
    w
}

fn tick(w: &mut World) {
    use silvermere_script::mlua::IntoLuaMulti;
    lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

fn at(w: &World, id: SessionId) -> RoomKey {
    w.session(id).unwrap().room_key().unwrap()
}

/// The cave's rooms by number: which ways each has. The outside room's way down is the mouth.
fn cave(w: &World) -> Vec<(u32, Vec<(usize, u32)>)> {
    let map = w.rooms.keys().map(|k| k.map.0).max().unwrap();
    let mut all: Vec<_> = w.rooms.values().filter(|r| r.key.map.0 == map).collect();
    all.sort_by_key(|r| r.key.room.0);
    all.iter()
        .map(|r| {
            let ways = (0..4).filter(|&i| r.exits[i].target.0 != 0);
            let ways = ways.map(|i| (i, r.exits[i].target.0)).collect();
            (r.key.room.0, ways)
        })
        .collect()
}

#[test]
fn five_hundred_seeds_hold_and_the_page_shows_one() {
    let map = blocks("text")
        .into_iter()
        .find(|b| b.contains('M') && b.contains('D') && b.contains("o-o"))
        .expect("the drawn cave");
    let checks = format!(
        "local grow = sm.require('packs.user.grow')
         for seed = FROM, FROM + 49 do
           local a, b = grow.grow(seed), grow.grow(seed)
           local one, two = table.concat(grow.draw(a), '\\n'), table.concat(grow.draw(b), '\\n')
           assert(one == two, 'the same seed, the same cave')
           assert(grow.check(a))
           local ways = 0
           for _ in pairs(a.den.exits) do ways = ways + 1 end
           assert(ways == 1, 'one way into the den')
         end
         local shown = {{}}
         for _, line in ipairs(grow.draw(grow.grow(20))) do shown[#shown + 1] = (line:gsub(' +$', '')) end
         assert(table.concat(shown, '\\n') .. '\\n' == [[\n{map}]], table.concat(shown, '\\n'))"
    );
    // fifty a file, each within the budget a file has to load
    for from in (0..500).step_by(50) {
        let mut w = world();
        let own = [
            ("pack.toml", crate::commons::USER_PACK.to_owned()),
            ("grow.lua", file("grow.lua")),
            ("user.lua", checks.replace("FROM", &from.to_string())),
        ]
        .map(|(n, text)| (format!("packs/user/{n}"), text));
        setup(&mut w, own.into());
        lua::start(&mut w).unwrap_or_else(|e| panic!("from {from}: {e}"));
        lua::stop();
    }
}

#[test]
fn a_player_walks_to_the_den_and_back() {
    let mut w = start(None);
    let id = druid(&mut w, "Ayla", 5);
    silvermere_engine::lua::rooms::run_queued(&mut w);
    silvermere_engine::movement::move_user::set_user_location(&mut w, id, OUTSIDE, true);
    let step = |w: &mut World, dir: usize| {
        silvermere_engine::movement::move_user::move_user(w, id, dir as i16, 0);
        rooms::run_queued(w);
    };
    step(&mut w, DOWN);
    let mouth = at(&w, id);
    assert_ne!(mouth, OUTSIDE);
    // everywhere and back, by the way it came
    let (mut seen, mut trail, mut dens) = (BTreeSet::from([mouth]), Vec::new(), Vec::new());
    loop {
        let here = at(&w, id);
        let exits = &w.room(here).unwrap().exits;
        let on = (0..4).find(|&i| {
            let n = exits[i].target;
            n.0 != 0
                && !seen.contains(&RoomKey {
                    map: here.map,
                    room: n,
                })
        });
        if let Some(i) = on {
            step(&mut w, i);
            assert_ne!(at(&w, id), here);
            seen.insert(at(&w, id));
            trail.push((here, i));
            let state = &w.room_state[&at(&w, id)];
            for m in state.monsters.iter().filter(|m| m.0 != 0) {
                let name = w.active_monsters.peek(*m).unwrap().name.clone();
                dens.push((trail.len(), name));
            }
        } else if let Some((from, i)) = trail.pop() {
            step(&mut w, i ^ 1);
            assert_eq!(at(&w, id), from, "every way has a way back");
        } else {
            break;
        }
    }
    assert!(seen.len() >= 20, "{}", seen.len());
    assert_eq!(dens, [(14, "cave bear".to_owned())], "at the far end");
    step(&mut w, UP);
    assert_eq!(at(&w, id), OUTSIDE);
    lua::stop();
}

#[test]
fn the_next_start_has_another_cave_in_the_same_rooms() {
    let mut w = start(None);
    let first = cave(&w);
    assert_eq!(first.len(), 64);
    tick(&mut w);
    let seeds = |w: &World| -> Vec<String> {
        let s = w.pack_stores.get("cave", "cave").unwrap();
        s.rows(None).map(|(_, r)| format!("{r:?}")).collect()
    };
    let chosen = seeds(&w);
    assert_eq!(chosen.len(), 1);
    tick(&mut w);
    assert_eq!(seeds(&w), chosen, "once a start");
    // the scripts again, the same day
    lua::stop();
    lua::start(&mut w).expect("the pack loads again");
    assert_eq!(cave(&w), first);
    lua::stop();
    let next = start(Some(&w.pack_stores));
    let second = cave(&next);
    assert_ne!(second, first);
    let numbers = |c: &[(u32, Vec<_>)]| c.iter().map(|r| r.0).collect::<Vec<_>>();
    assert_eq!(numbers(&second), numbers(&first));
    lua::stop();
}

#[test]
fn a_sleeper_wakes_up_outside() {
    let mut w = start(None);
    let id = druid(&mut w, "Ayla", 5);
    let before = at(&w, id);
    let login = |w: &mut World| {
        use silvermere_script::mlua::IntoLuaMulti;
        lua::fire(w, "login", Tier::Event, |h, lua| {
            h.player(id)?.into_lua_multi(lua)
        });
        rooms::run_queued(w);
    };
    login(&mut w);
    assert_eq!(at(&w, id), before, "nobody else is moved");
    let map = w.rooms.keys().map(|k| k.map).max_by_key(|m| m.0).unwrap();
    let inside = *w.rooms.keys().find(|k| k.map == map).unwrap();
    silvermere_engine::movement::move_user::set_user_location(&mut w, id, inside, true);
    login(&mut w);
    assert_eq!(at(&w, id), OUTSIDE);
    lua::stop();
}
