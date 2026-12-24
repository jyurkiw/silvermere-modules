//! The march's events (events/), each won and lost: the ranks, the storm and the Reckoning. And
//! the cold, and what keeps it off.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::winter_march_quests::{ask, clear, fit, march};
use crate::winter_march_zone::{PACK, beats, load};
use silvermere_engine::SessionId;
use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::lua::{self, rooms};
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const DOER: &str = "name = \"doer\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n\
    depends = [{ name = \"events\", source = \"x\" }, { name = \"winter_march\", source = \"x\" }]\n";
const DOER_LUA: &str = r#"
local events = sm.require('packs.events.events')
sm.command{ word = 'evstart', min = 7, run = function(p, words)
    local ok, why = events.start(words[#words])
    p:tell(ok and 'begun' or why)
end }
sm.command{ word = 'evstage', min = 7, run = function(p, words)
    local ev = events.running(words[#words])
    p:tell(ev and ('stage %s, %d bands'):format(ev.stage, #ev:bands()) or 'not running')
end }
"#;

fn doing() -> Zones {
    Zones::load_with(
        &[PACK, "old_trade_road"],
        &[
            ("packs/doer/pack.toml", DOER),
            ("packs/doer/doer.lua", DOER_LUA),
        ],
    )
}

/// Half minutes, with their medium ticks.
fn ticks(z: &mut Zones, n: usize) {
    for _ in 0..n {
        beats(z, 10);
        lua::fire(&mut z.w, "long_tick", Tier::Event, |_, lua| {
            ().into_lua_multi(lua)
        });
        rooms::run_queued(&mut z.w);
    }
}

fn of_kind(z: &Zones, kind: &str) -> Vec<(ActiveMonsterId, RoomKey)> {
    let kind = z.kind(&march(kind));
    let mut out = Vec::new();
    for (key, r) in &z.w.room_state {
        for m in r.monsters.iter().filter(|m| m.0 != 0) {
            if z.w
                .active_monsters
                .peek(*m)
                .is_some_and(|a| a.knownnum == kind)
            {
                out.push((*m, *key));
            }
        }
    }
    out
}
fn stand(z: &mut Zones, id: SessionId, key: RoomKey) {
    silvermere_engine::movement::move_user::set_user_location(&mut z.w, id, key, true);
    rooms::run_queued(&mut z.w);
    fit(z, id);
}
/// Goes to each of them, and it's dead; and then indoors, for standing about would be the end of her.
fn slay(z: &mut Zones, id: SessionId, kind: &str) {
    for (m, key) in of_kind(z, kind) {
        stand(z, id, key);
        z.w.active_monsters.peek_mut(m).unwrap().hp = 0;
        assert!(check_kill_monster_with(&mut z.w, m, Some(id), None));
        rooms::run_queued(&mut z.w);
    }
    z.go(id, &march("north_porch"));
}
fn stage(z: &mut Zones, id: SessionId, event: &str) -> String {
    z.say(id, &format!("evstage {event}"))
}
fn start(z: &mut Zones, id: SessionId, event: &str) {
    let seen = z.say(id, &format!("evstart {event}"));
    assert!(seen.contains("begun"), "{seen}");
}

#[test]
fn the_ranks_are_halted_or_they_get_to_the_snow() {
    let mut z = doing();
    let ann = z.enter("Ann", &march("field_edge"), 50);
    start(&mut z, ann, "march_ranks");
    ticks(&mut z, 3);
    let before = z.exp(ann);
    // stands in the road for each of them; nothing hits her, for nothing fights in this test
    let names = ["first", "second", "third", "fourth", "fifth"];
    let mut stopped = 0;
    let mut turns = 0;
    while stopped < 5 {
        turns += 1;
        fit(&mut z, ann);
        if turns >= 200 {
            panic!(
                "{stopped} of them stopped: {}",
                stage(&mut z, ann, "march_ranks")
            );
        }
        beats(&mut z, 1);
        if turns % 10 == 0 {
            ticks(&mut z, 1);
        }
        let serjeants = of_kind(&z, "marching_serjeant");
        let Some((_, key)) = serjeants.first().copied() else {
            continue;
        };
        stand(&mut z, ann, key);
        let pennon = z.say(ann, "read pennon").to_lowercase();
        let n = names.iter().position(|n| pennon.contains(n)).unwrap();
        if stopped == 0 {
            assert!(z.say(ann, "halt").contains("Halt who?"));
            assert!(plr(&mut z.w, ann).hp < 30_000);
            let wrong = names[(n + 1) % 5];
            assert!(
                z.say(ann, &format!("{wrong} company"))
                    .contains("isn't their number")
            );
            assert!(
                z.say(ann, &format!("{} company", names[n]))
                    .contains("listening")
            );
            assert!(z.say(ann, "halt").contains("too quick"));
        }
        fit(&mut z, ann);
        z.say(ann, &format!("{} company", names[n]));
        z.w.wall += 3;
        let seen = z.say(ann, "halt");
        assert!(seen.contains("on the same foot"), "{seen}");
        stopped += 1;
    }
    assert!(stage(&mut z, ann, "march_ranks").contains("not running"));
    assert_eq!(z.exp(ann) - before, 500_000);

    // fought
    start(&mut z, ann, "march_ranks");
    let before = z.exp(ann);
    for _ in 0..20 {
        ticks(&mut z, 1);
        slay(&mut z, ann, "marching_man");
        slay(&mut z, ann, "marching_serjeant");
        fit(&mut z, ann);
    }
    assert!(stage(&mut z, ann, "march_ranks").contains("not running"));
    assert!(z.exp(ann) - before >= 500_000);

    // and let by
    z.go(ann, &march("north_porch"));
    start(&mut z, ann, "march_ranks");
    let mut n = 0;
    while !stage(&mut z, ann, "march_ranks").contains("not running") {
        ticks(&mut z, 1);
        n += 1;
        assert!(n < 60, "they never got to the snow");
    }
    println!("{n} half minutes to the snow");
    assert!(n < 58, "it was time that ended it");
    assert!(of_kind(&z, "marching_man").is_empty());
    lua::stop();
}

#[test]
fn a_storm_is_ridden_down_or_blows_itself_out() {
    let mut z = doing();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    start(&mut z, ann, "march_storm");
    ticks(&mut z, 5);
    assert_eq!(of_kind(&z, "storm_rider").len(), 4);
    let was = of_kind(&z, "storm_rider");
    ticks(&mut z, 2);
    assert_ne!(was, of_kind(&z, "storm_rider"), "they ride about");
    slay(&mut z, ann, "storm_rider");
    let killed = z.exp(ann);
    ticks(&mut z, 1);
    assert!(stage(&mut z, ann, "march_storm").contains("not running"));
    assert_eq!(z.exp(ann) - killed, 450_000);

    // it comes for people who are moving, too, and it fills the pits up
    start(&mut z, ann, "march_storm");
    ticks(&mut z, 5);
    fit(&mut z, ann);
    for n in 0..30 {
        let at = if n % 2 == 0 {
            "wall_road"
        } else {
            "field_edge"
        };
        z.go(ann, &march(at));
        beats(&mut z, 1);
    }
    let hp = plr(&mut z.w, ann).hp;
    assert!(hp < 30_000, "she kept moving, and it came for her");
    z.go(ann, &march("north_porch"));
    ticks(&mut z, 34);
    assert!(stage(&mut z, ann, "march_storm").contains("not running"));
    assert!(of_kind(&z, "storm_rider").is_empty());
    z.go(ann, &march("first_pit"));
    clear(&mut z, "first_pit");
    fit(&mut z, ann);
    z.give(ann, &march("faggot"), 1);
    assert!(z.say(ann, "light fire").contains("drifted full"));
    lua::stop();
}

#[test]
fn the_reckoning_is_stopped_or_somebody_is_taken() {
    let mut z = doing();
    let ann = z.enter("Ann", &march("north_porch"), 50);
    start(&mut z, ann, "march_reckoning");
    ticks(&mut z, 1);
    assert_eq!(of_kind(&z, "reckoner").len(), 3);
    assert_eq!(of_kind(&z, "called_bailiff").len(), 6);
    slay(&mut z, ann, "reckoner");
    slay(&mut z, ann, "called_bailiff");
    let killed = z.exp(ann);
    ticks(&mut z, 1);
    assert_eq!(z.exp(ann) - killed, 600_000);
    assert!(stage(&mut z, ann, "march_reckoning").contains("not running"));

    start(&mut z, ann, "march_reckoning");
    ticks(&mut z, 9);
    assert!(stage(&mut z, ann, "march_reckoning").contains("stage taken"));
    assert!(of_kind(&z, "reckoner").is_empty());
    assert_eq!(of_kind(&z, "taken_serjeant").len(), 1);
    ticks(&mut z, 122);
    assert!(stage(&mut z, ann, "march_reckoning").contains("not running"));
    assert!(of_kind(&z, "taken_serjeant").is_empty());
    lua::stop();
}

#[test]
fn the_cold_comes_for_whoever_stands_still() {
    let mut z = load();
    let ann = z.enter("Ann", &march("first_pit"), 50);
    clear(&mut z, "first_pit");
    fit(&mut z, ann);
    beats(&mut z, 16);
    assert!(z.seen(ann).contains("last warning"));
    assert_eq!(plr(&mut z.w, ann).hp, 30_000);
    beats(&mut z, 9);
    let seen = z.seen(ann);
    assert!(seen.contains("as far as your knees"), "{seen}");
    assert!(plr(&mut z.w, ann).hp < 30_000);
    // a fire
    fit(&mut z, ann);
    z.give(ann, &march("faggot"), 1);
    assert!(z.say(ann, "light fire").contains("only yellow thing"));
    beats(&mut z, 8);
    assert!(z.seen(ann).contains("Feeling comes back"));
    fit(&mut z, ann);
    beats(&mut z, 60);
    assert_eq!(plr(&mut z.w, ann).hp, 30_000);
    beats(&mut z, 70);
    assert!(z.seen(ann).contains("a black one"));
    // tea
    let seen = ask(&mut z, ann, "refectory", "marget", "marget", "tea");
    assert!(seen.contains("third button"), "{seen}");
    z.go(ann, &march("field_edge"));
    fit(&mut z, ann);
    beats(&mut z, 100);
    assert_eq!(plr(&mut z.w, ann).hp, 30_000);
    // and indoors
    z.go(ann, &march("north_porch"));
    beats(&mut z, 100);
    assert_eq!(plr(&mut z.w, ann).hp, 30_000);
    lua::stop();
}
