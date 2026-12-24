//! Highcrown's events (events/): the bread riot, and the night the bells ring.

use crate::casting::plr;
use crate::realm_zones::Zones;
use crate::royal_city_quests::walk;
use silvermere_engine::SessionId;
use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::lua::{self, rooms};
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_types::ids::{ActiveMonsterId, RoomKey};

const DOER: &str = "name = \"doer\"\nversion = \"1.0.0\"\ndescription = \"x\"\nrequires = \">=1\"\norigin = \"x\"\n\
    depends = [{ name = \"events\", source = \"x\" }, { name = \"royal_city\", source = \"x\" }]\n";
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
sm.command{ word = 'evroute', min = 7, run = function(p)
    local bells = sm.require('packs.royal_city.events.bells')
    for _, r in ipairs(events.path(bells.ROUTE)) do p:tell('at ' .. r.room) end
end }
"#;

fn load() -> Zones {
    Zones::load_with(
        &["royal_city", "old_trade_road"],
        &[
            ("packs/doer/pack.toml", DOER),
            ("packs/doer/doer.lua", DOER_LUA),
        ],
    )
}

fn fire(z: &mut Zones, hook: &str) {
    lua::fire(&mut z.w, hook, Tier::Event, |_, lua| ().into_lua_multi(lua));
    rooms::run_queued(&mut z.w);
}
/// Half minutes, with their medium ticks.
fn ticks(z: &mut Zones, n: usize) {
    for _ in 0..n {
        for _ in 0..10 {
            fire(z, "medium_tick");
        }
        fire(z, "long_tick");
    }
}

fn of_kind(z: &Zones, kind: &str) -> Vec<ActiveMonsterId> {
    let kind = z.kind(&format!("royal_city:{kind}"));
    let all = z.w.room_state.values().flat_map(|r| r.monsters.iter());
    all.copied()
        .filter(|m| {
            m.0 != 0
                && z.w
                    .active_monsters
                    .peek(*m)
                    .is_some_and(|a| a.knownnum == kind)
        })
        .collect()
}
fn in_room(z: &Zones, id: SessionId, kind: &str) -> bool {
    let here = &z.w.room_state[&z.here(id)].monsters;
    of_kind(z, kind).iter().any(|m| here.contains(m))
}
fn slay(z: &mut Zones, id: SessionId, kind: &str) {
    for m in of_kind(z, kind) {
        let a = z.w.active_monsters.peek_mut(m).unwrap();
        a.hp = 0;
        assert!(check_kill_monster_with(&mut z.w, m, Some(id), None));
        rooms::run_queued(&mut z.w);
    }
}
fn stage(z: &mut Zones, id: SessionId, event: &str) -> String {
    z.say(id, &format!("evstage {event}"))
}

#[test]
fn the_bread_riot_is_put_down_or_the_hall_is_looted() {
    let mut z = load();
    let ann = z.enter("Ann", "royal_city:market_10_14", 30);
    let bob = z.enter("Bob", "royal_city:market_10_14", 30);
    assert!(z.say(ann, "evstart highcrown_riot").contains("begun"));
    ticks(&mut z, 1);
    assert_eq!(of_kind(&z, "agitator").len(), 3);
    assert_eq!(of_kind(&z, "hired_rioter").len(), 9);
    let before = (z.exp(ann), z.exp(bob));
    slay(&mut z, ann, "agitator");
    let killed = z.exp(ann);
    z.seen(ann);
    ticks(&mut z, 1);
    let seen = z.seen(ann);
    assert!(seen.contains("hot loaf"), "{seen}");
    assert_eq!(z.exp(ann) - killed, 40_000);
    assert_eq!(z.exp(bob), before.1, "nothing for looking on");
    assert_eq!(z.has(ann, "royal_city:thursday_loaf"), 1);
    assert!(of_kind(&z, "hired_rioter").is_empty(), "they went home");
    assert!(stage(&mut z, ann, "highcrown_riot").contains("not running"));

    // and one that nobody stops
    assert!(z.say(ann, "evstart highcrown_riot").contains("begun"));
    ticks(&mut z, 41);
    assert!(stage(&mut z, ann, "highcrown_riot").contains("looted"));
    assert!(of_kind(&z, "agitator").is_empty());
    let hall = z.room("royal_city:bread_hall");
    z.go(ann, "royal_city:market_7_6");
    let shut = walk(&mut z, ann, 0);
    assert_ne!(z.here(ann), hall);
    assert!(shut.contains("CLOSED BY THE COUNCIL"), "{shut}");
    ticks(&mut z, 121);
    walk(&mut z, ann, 0);
    assert_eq!(z.here(ann), hall);
    lua::stop();
}

#[test]
fn the_bells_are_rung_down_or_fought_or_the_dead_get_to_the_gate() {
    let mut z = load();
    let ann = z.enter("Ann", "royal_city:ringing_loft", 30);
    // nearly all the way they go can be fought in
    let way = z.say(ann, "evroute");
    let map = z.here(ann).map.0;
    let ways: Vec<_> = way
        .lines()
        .filter_map(|l| l.trim().strip_prefix("at "))
        .map(|n| RoomKey::new(map, n.parse().unwrap()))
        .collect();
    let safe = ways.iter().filter(|k| z.w.is_protected(**k)).count();
    println!("{} rooms, {safe} of them protected", ways.len());
    assert!(
        ways.len() > 50 && safe * 10 < ways.len(),
        "{safe} of {}",
        ways.len()
    );

    assert!(z.say(ann, "pull tenor").contains("nothing to ring down"));
    assert!(z.say(ann, "evstart highcrown_bells").contains("begun"));
    ticks(&mut z, 1);
    assert_eq!(of_kind(&z, "called_serjeant").len(), 1);
    // too soon, and it's spoiled
    z.w.wall += 10;
    assert!(z.say(ann, "pull tenor").contains("One long pull"));
    assert!(z.say(ann, "pull tenor").contains("up to the ceiling"));
    // five and a stand is no good; six is
    for n in [5, 6] {
        for _ in 0..n {
            z.w.wall += 5;
            assert!(z.say(ann, "pull tenor").contains("One long pull"));
        }
        if n == 5 {
            assert!(z.say(ann, "stand").contains("falls off it again"));
        }
    }
    assert!(
        in_room(&z, ann, "called_dead"),
        "somebody came up the stair"
    );
    let before = z.exp(ann);
    let seen = z.say(ann, "stand");
    assert!(seen.contains("comes down through its notes"), "{seen}");
    assert_eq!(z.exp(ann) - before, 80_000);
    assert!(of_kind(&z, "called_dead").is_empty());

    // fought: every file of the eight
    assert!(z.say(ann, "evstart highcrown_bells").contains("begun"));
    for _ in 0..33 {
        ticks(&mut z, 1);
        slay(&mut z, ann, "called_dead");
        slay(&mut z, ann, "called_serjeant");
    }
    assert!(stage(&mut z, ann, "highcrown_bells").contains("not running"));

    // and let go by: they stand at the gate, and then they go
    assert!(z.say(ann, "evstart highcrown_bells").contains("begun"));
    let mut n = 0;
    while !stage(&mut z, ann, "highcrown_bells").contains("stage gate") {
        ticks(&mut z, 1);
        n += 1;
        assert!(n < 70, "they never got to the gate");
    }
    println!("{n} half minutes to the gate");
    z.go(ann, "royal_city:wicket_yard");
    assert!(in_room(&z, ann, "called_serjeant"));
    plr(&mut z.w, ann).hp = 30_000;
    ticks(&mut z, 41);
    assert!(stage(&mut z, ann, "highcrown_bells").contains("not running"));
    assert!(of_kind(&z, "called_dead").is_empty());
    lua::stop();
}
