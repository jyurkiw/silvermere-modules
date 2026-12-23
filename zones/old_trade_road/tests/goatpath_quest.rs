//! The captain's quest (goatpath_quest.lua): the whole goatpath walked, and her told about it.

use crate::casting::plr;
use crate::old_trade_road::{WEST, named, world};
use crate::old_trade_road_bull_yard::player;
use crate::old_trade_road_maze::say;
use crate::old_trade_road_shrine::lines;

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_types::ids::AccountId;

fn ayla() -> (World, SessionId) {
    let mut w = world();
    let id = player(&mut w, "Ayla", named("army_camp_pavilion"));
    w.session_mut(id).unwrap().account = Some(AccountRef {
        id: AccountId(7),
        username: "AYLA".into(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    // what the tracker has saved with her, as a login loads it: nothing yet
    w.pack_stores.load_character(AccountId(7), Vec::new());
    rooms::tick(&mut w);
    (w, id)
}

/// Into a room as a teleport is, so that what's in it hears of it.
fn go(w: &mut World, id: SessionId, room: &str) -> String {
    lines(w, id);
    set_user_location(w, id, named(room), true);
    rooms::run_queued(w);
    lines(w, id).join("\n")
}

fn ask(w: &mut World, id: SessionId) -> String {
    go(w, id, "army_camp_pavilion");
    rooms::tick(w);
    say(w, id, "ask captain orcs")
}

#[test]
fn walked_from_end_to_end_it_pays_once() {
    let (mut w, id) = ayla();
    plr(&mut w, id).level = 12;
    // walked before she asked, it doesn't count
    for n in 1..=18 {
        go(&mut w, id, &format!("goatpath_{n}"));
    }
    let seen = ask(&mut w, id);
    assert!(seen.contains("Quest started"), "{seen}");
    assert!(say(&mut w, id, "quests").contains("How are they getting past us?"));
    // in two pieces, from both ends, and all but one room
    for n in (1..=9).chain((11..=18).rev()) {
        let seen = go(&mut w, id, &format!("goatpath_{n}"));
        assert!(!seen.contains("That's all of it"), "{n}: {seen}");
    }
    let seen = ask(&mut w, id);
    assert!(seen.contains("You've seen some of it"), "{seen}");
    let seen = go(&mut w, id, "goatpath_10");
    assert!(seen.contains("That's all of it"), "{seen}");
    let before = plr(&mut w, id).exp;
    let seen = ask(&mut w, id);
    assert!(seen.contains("Quest complete"), "{seen}");
    assert_eq!(plr(&mut w, id).exp - before, 5000);
    let seen = ask(&mut w, id);
    assert!(seen.contains("\"Goats,\" she says"), "{seen}");
    assert_eq!(plr(&mut w, id).exp - before, 5000, "once");
    lua::stop();
}

#[test]
fn whoever_has_told_her_always_finds_the_way_in() {
    // from the bridge, how often one SEARCH finds it: the exit is hidden again for each
    let finds = |w: &mut World, id: SessionId| {
        let reeds = named("trade_road_17");
        let hidden = w.room_state[&reeds].clone();
        let tries = (1..=20).map(|seed| {
            w.rng = SeededRng::new(seed);
            go(w, id, "trade_road_17");
            assert!(!move_user(w, id, WEST, 0), "hidden");
            say(w, id, "search west");
            let through = move_user(w, id, WEST, 0);
            w.room_state.insert(reeds, hidden.clone());
            through
        });
        tries.filter(|&t| t).count()
    };
    let (mut w, id) = ayla();
    assert!(finds(&mut w, id) < 20, "the others have to look");
    ask(&mut w, id);
    for n in 1..=18 {
        go(&mut w, id, &format!("goatpath_{n}"));
    }
    ask(&mut w, id);
    assert_eq!(finds(&mut w, id), 20);
    lua::stop();
}
