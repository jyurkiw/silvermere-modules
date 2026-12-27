//! Old Forde's quest (forde_quest.lua, bridge_fight.lua, knightly_cloak.lua; design/forde_quest.md):
//! the engineer on the bridge and the orcs, the emblem, the knighting, and the red cloak.

use crate::casting::{lines, plr};
use crate::old_trade_road::{known, named, world};
use crate::old_trade_road_bull_yard::{
    end_round, goblins, monsters, name_of, place, player, put, round,
};
use crate::old_trade_road_maze::{bullring, fight, say, staggering, sysop, tick};

use silvermere_engine::lua::{self, rooms};
use silvermere_engine::monsters::combat_ai::do_monster_combat;
use silvermere_engine::monsters::move_monster::move_monster;
use silvermere_engine::monsters::owned::target_of;
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::{SessionId, World};
use silvermere_script::mlua::{Function, Table};
use silvermere_types::enums::Direction;
use silvermere_types::ids::{AccountId, ActiveMonsterId, ItemNo, RoomKey};

const BRIDGE: &str = "western_bridge";
const ORC: &str = "orc rogue";
/// One of `name`, stood in `key`.
fn put_monster(w: &mut World, key: RoomKey, name: &str) -> ActiveMonsterId {
    // never a number again
    thread_local!(static NEXT: std::cell::Cell<u16> = const { std::cell::Cell::new(900) });
    let n = NEXT.replace(NEXT.get() + 1);
    let kind = known(w, name).number;
    let m = crate::combat_flow::spawn(w, kind, crate::combat_flow::ARENA, n);
    place(w, m, key);
    m
}

/// What the game says to a line nothing takes.
const GAMES: &str = "Your command had no effect.";
const ENGINEER: &str = "royal army engineer";
const ARCHER: &str = "royal army archer";
const WON: &str =
    "The engineer says, \"That was close! This needs to be reported back to command!\"";
const QUESTION: &str = "So you saw the bull? Why the hell would you wear THAT?";

fn join(w: &mut World, name: &str, room: &str, account: i64) -> SessionId {
    let id = player(w, name, named(room));
    w.session_mut(id).unwrap().account = Some(AccountRef {
        id: AccountId(account),
        username: name.to_ascii_uppercase(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    w.pack_stores.load_character(AccountId(account), Vec::new());
    plr(w, id).maxwgt = 1000;
    rooms::tick(w);
    lines(w, id);
    id
}

fn go(w: &mut World, id: SessionId, room: &str) -> String {
    lines(w, id);
    put(w, id, named(room));
    rooms::tick(w);
    lines(w, id).join("\n")
}

fn seen(w: &mut World, id: SessionId) -> String {
    lines(w, id).join("\n")
}

/// Everything told, with the wrapping taken out.
fn flat(text: &str) -> String {
    text.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn sm_require(file: &str) -> Table {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let require: Function = sm.get("require").unwrap();
    require
        .call(format!("packs.old_trade_road.{file}"))
        .unwrap()
}

fn item(name: &str) -> i32 {
    let sm: Table = lua::host().unwrap().global("sm").unwrap();
    let id: Table = sm.get("id").unwrap();
    let item: Function = id.get("item").unwrap();
    let n: i64 = item.call(format!("old_trade_road:{name}")).unwrap();
    n as i32
}

/// How many orcs the next fight brings.
fn orcs_to_come(min: i64, max: i64) {
    let m = sm_require("bridge_fight");
    m.set("ORCS_MIN", min).unwrap();
    m.set("ORCS_MAX", max).unwrap();
}

/// Those on the bridge whose name ends so.
fn on_bridge(w: &World, name: &str) -> Vec<ActiveMonsterId> {
    let mut v = monsters(w, named(BRIDGE));
    v.retain(|&m| name_of(w, m).ends_with(name));
    v
}

fn squad(w: &World) -> usize {
    on_bridge(w, "").len() - on_bridge(w, ORC).len()
}

fn kill(w: &mut World, by: Option<SessionId>, m: ActiveMonsterId) {
    if let Some(a) = w.active_monsters.peek_mut(m) {
        a.hp = -100;
    }
    silvermere_engine::combat::kill_monster::check_kill_monster(w, m, by);
}

fn kill_orcs(w: &mut World, by: SessionId) {
    for m in on_bridge(w, ORC) {
        kill(w, Some(by), m);
    }
}

fn carried(w: &mut World, id: SessionId, n: i32) -> usize {
    plr(w, id).items.iter().filter(|i| i.0 == n).count()
}

fn hand(w: &mut World, id: SessionId, n: i32) {
    // (slot 0 is where a test character's readied light is taken to be)
    let slot = plr(w, id)
        .items
        .iter_mut()
        .skip(1)
        .find(|i| i.0 == 0)
        .unwrap();
    *slot = ItemNo(n);
    // and its weight, which taking it away takes off again
    let weight = w.items[&ItemNo(n)].weight;
    plr(w, id).wgt += weight as u16;
}

fn drop_all(w: &mut World, id: SessionId, n: i32) {
    for i in plr(w, id).items.iter_mut().filter(|i| i.0 == n) {
        *i = ItemNo(0);
    }
}

/// Takes the quest from Forde, walks to the bridge and asks the engineer about DANGER.
fn begin(w: &mut World, id: SessionId) -> String {
    go(w, id, "warmage_camp");
    say(w, id, "ask forde errand");
    go(w, id, BRIDGE);
    say(w, id, "ask engineer danger")
}

fn won(w: &mut World, id: SessionId) {
    begin(w, id);
    kill_orcs(w, id);
    lines(w, id);
}

#[test]
fn forde_points_at_the_errand_and_nothing_starts_without_it() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    let greeting = flat(&say(&mut w, id, "greet forde"));
    assert!(greeting.contains("Got an ERRAND for you"), "{greeting}");
    assert!(flat(&say(&mut w, id, "ask forde")).contains("Got an ERRAND"));
    assert!(say(&mut w, id, "ask forde enchanter").contains("old master"));
    assert!(say(&mut w, id, "ask forde spells").contains("retirement"));
    assert!(say(&mut w, id, "ask forde that").contains("That what?"));
    // not on the quest: an ordinary answer, and no orcs
    go(&mut w, id, BRIDGE);
    let got = say(&mut w, id, "ask engineer danger");
    assert!(got.contains("Rotten planks"), "{got}");
    assert!(on_bridge(&w, ORC).is_empty());
    assert!(say(&mut w, id, "ask engineer command").contains("lists of timber"));
    go(&mut w, id, "warmage_camp");
    let got = say(&mut w, id, "ask forde errand");
    assert!(got.contains("ask him about DANGER"), "{got}");
    assert!(
        got.contains("Quest started: Word from the bridge."),
        "{got}"
    );
    let got = say(&mut w, id, "quests");
    assert!(got.contains("Word from the bridge"), "{got}");
    assert!(!say(&mut w, id, "ask forde quest").contains("Quest started"));
    lua::stop();
}

#[test]
fn two_to_four_orcs_come_and_the_engineer_and_two_archers_are_there() {
    let mut counts = std::collections::BTreeSet::new();
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    let mut got = begin(&mut w, id);
    for _ in 0..40 {
        assert!(got.contains("War cries"), "{got}");
        assert!(got.contains("Charging in from the north"), "{got}");
        counts.insert(on_bridge(&w, ORC).len());
        assert_eq!(on_bridge(&w, ENGINEER).len(), 1);
        assert!(on_bridge(&w, ARCHER).len() >= 2);
        // lose it, and ask again
        w.wall += 600;
        tick(&mut w);
        assert!(on_bridge(&w, ORC).is_empty());
        got = say(&mut w, id, "ask engineer danger");
    }
    assert_eq!(counts.into_iter().collect::<Vec<_>>(), [2, 3, 4]);
    lua::stop();
}

#[test]
fn the_archers_step_in_front_of_the_engineer_and_the_orcs_share_themselves() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    orcs_to_come(4, 4);
    let got = begin(&mut w, id);
    assert!(got.contains("jumps in front of the engineer"), "{got}");
    let engineer = on_bridge(&w, ENGINEER)[0];
    let archers = on_bridge(&w, ARCHER);
    let orcs = on_bridge(&w, ORC);
    // one on the engineer's archer, one on the other archer, two on the player
    let on: Vec<_> = orcs.iter().map(|&o| target_of(&w, o)).collect();
    assert_eq!(on.iter().flatten().count(), 2, "{on:?}");
    assert!(on.iter().flatten().all(|t| archers.contains(t)), "{on:?}");
    assert_ne!(on[0], on[2], "two archers");
    // the squad fights back
    for &a in &archers {
        assert!(target_of(&w, a).is_some_and(|t| orcs.contains(&t)));
    }
    // while an archer lives no orc is on the engineer, and the players' orcs go for her
    for &m in orcs.iter().chain(&archers) {
        let a = w.active_monsters.peek_mut(m).unwrap();
        (a.hp, a.maxhp) = (20_000, 20_000);
    }
    let whole = w.active_monsters.peek(engineer).unwrap().hp;
    lines(&mut w, id);
    let mut hit = String::new();
    let all = on_bridge(&w, "");
    for _ in 0..20 {
        round(&mut w, &all);
        for &o in &orcs {
            assert_ne!(target_of(&w, o), Some(engineer));
        }
        hit.push_str(&seen(&mut w, id));
    }
    assert!(hit.contains("you"), "{hit}");
    assert_eq!(w.active_monsters.peek(engineer).unwrap().hp, whole);
    // the archers gone, one comes at him
    for a in on_bridge(&w, ARCHER) {
        kill(&mut w, None, a);
    }
    end_round(&mut w);
    assert!(
        on_bridge(&w, ORC)
            .iter()
            .any(|&o| target_of(&w, o) == Some(engineer))
    );
    lua::stop();
}

#[test]
fn asking_again_starts_no_second_fight_and_winning_it_once_is_enough() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    orcs_to_come(2, 2);
    begin(&mut w, id);
    let before = squad(&w);
    let got = say(&mut w, id, "ask engineer danger");
    assert!(got.contains("Help us!"), "{got}");
    assert_eq!(on_bridge(&w, ORC).len(), 2);
    assert!(say(&mut w, id, "ask engineer command").contains("nothing to tell them yet"));
    let orcs = on_bridge(&w, ORC);
    kill(&mut w, Some(id), orcs[0]);
    assert!(!seen(&mut w, id).contains("That was close"));
    kill(&mut w, Some(id), orcs[1]);
    let got = seen(&mut w, id);
    assert!(got.contains(WON), "{got}");
    assert!(got.contains("Ask the engineer about COMMAND"), "{got}");
    assert!(got.contains("heads back down the road"), "{got}");
    // the archers made for it go: what's left is what the camp can feed
    assert!(squad(&w) <= 3 && squad(&w) < before, "{}", squad(&w));
    let got = say(&mut w, id, "ask engineer danger");
    assert!(got.contains("thanks to you"), "{got}");
    assert!(on_bridge(&w, ORC).is_empty());
    lua::stop();
}

#[test]
fn the_engineers_greeting_says_what_to_ask_next() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    let other = join(&mut w, "Bran", BRIDGE, 2);
    orcs_to_come(2, 2);
    let both = |w: &mut World, id, want: &str| {
        for line in ["greet engineer", "ask engineer", "ask eng"] {
            let got = flat(&say(w, id, line));
            assert!(got.contains(want), "{line}: {got}");
        }
    };
    go(&mut w, id, BRIDGE);
    both(&mut w, id, "Rotten through");
    go(&mut w, id, "warmage_camp");
    say(&mut w, id, "ask forde errand");
    // his own greeting still works beside the engineer's
    assert!(flat(&say(&mut w, id, "ask forde")).contains("Got an ERRAND"));
    go(&mut w, id, BRIDGE);
    both(&mut w, id, "It's the DANGER you want to ask about");
    assert!(flat(&say(&mut w, id, "greet royal army engineer")).contains("DANGER"));
    // an answer is still an answer
    assert!(say(&mut w, id, "ask engineer bridge").contains("Three weeks"));
    // only for those on the quest
    both(&mut w, other, "Rotten through");
    say(&mut w, id, "ask engineer danger");
    both(&mut w, id, "Help us!");
    kill_orcs(&mut w, id);
    seen(&mut w, id);
    both(&mut w, id, "tell COMMAND");
    say(&mut w, id, "ask engineer command");
    both(&mut w, id, "Get that emblem to the commander");
    lua::stop();
}

#[test]
fn two_players_share_the_fight_and_its_end() {
    let mut w = world();
    let ayla = join(&mut w, "Ayla", "warmage_camp", 1);
    let bran = join(&mut w, "Bran", "warmage_camp", 2);
    let cass = join(&mut w, "Cass", "warmage_camp", 3);
    orcs_to_come(4, 4);
    say(&mut w, bran, "ask forde errand");
    begin(&mut w, ayla);
    go(&mut w, bran, BRIDGE);
    go(&mut w, cass, BRIDGE);
    say(&mut w, bran, "ask engineer danger");
    assert_eq!(on_bridge(&w, ORC).len(), 4, "one fight");
    // the orcs' players are both the players
    let mut told = [String::new(), String::new()];
    for m in on_bridge(&w, "") {
        let a = w.active_monsters.peek_mut(m).unwrap();
        (a.hp, a.maxhp) = (20_000, 20_000);
    }
    for _ in 0..30 {
        let all = on_bridge(&w, "");
        round(&mut w, &all);
        told[0].push_str(&seen(&mut w, ayla));
        told[1].push_str(&seen(&mut w, bran));
    }
    assert!(plr(&mut w, ayla).hp < 20_000);
    assert!(plr(&mut w, bran).hp < 20_000);
    kill_orcs(&mut w, ayla);
    for id in [ayla, bran] {
        assert!(seen(&mut w, id).contains("Word from the bridge: the orcs"));
        assert!(say(&mut w, id, "ask engineer command").contains("bloodied horse emblem"));
    }
    assert!(say(&mut w, cass, "ask engineer command").contains("lists of timber"));
    lua::stop();
}

#[test]
fn a_player_who_leaves_or_dies_can_ask_again() {
    for dies in [false, true] {
        let mut w = world();
        let id = join(&mut w, "Ayla", "warmage_camp", 1);
        orcs_to_come(2, 2);
        begin(&mut w, id);
        let squad_then = squad(&w);
        if dies {
            plr(&mut w, id).hp = -5;
        } else {
            put(&mut w, id, named("warmage_camp"));
        }
        for n in 1..=10 {
            assert_eq!(on_bridge(&w, ORC).len(), 2, "tick {n}");
            tick(&mut w);
        }
        assert!(on_bridge(&w, ORC).is_empty());
        assert!(squad(&w) < squad_then);
        plr(&mut w, id).hp = 20_000;
        put(&mut w, id, named(BRIDGE));
        rooms::tick(&mut w);
        let got = say(&mut w, id, "ask engineer danger");
        assert!(got.contains("War cries"), "{got}");
        lua::stop();
    }
}

#[test]
fn it_ends_after_ten_minutes_and_when_the_engineer_dies() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    begin(&mut w, id);
    w.wall += 599;
    tick(&mut w);
    assert!(!on_bridge(&w, ORC).is_empty());
    w.wall += 1;
    tick(&mut w);
    assert!(on_bridge(&w, ORC).is_empty());
    let got = say(&mut w, id, "ask engineer danger");
    assert!(got.contains("War cries"), "{got}");
    lines(&mut w, id);
    let engineer = on_bridge(&w, ENGINEER)[0];
    kill(&mut w, None, engineer);
    let got = seen(&mut w, id);
    assert!(got.contains("The orcs break off"), "{got}");
    assert!(on_bridge(&w, ORC).is_empty());
    assert!(squad(&w) <= 2, "a place is left for the engineer");
    // his lair brings him back, and he can be asked again
    w.wall += 600;
    for _ in 0..10 {
        rooms::tick(&mut w);
    }
    lines(&mut w, id);
    if on_bridge(&w, ENGINEER).is_empty() {
        put(&mut w, id, named("western_bridge_south"));
        put(&mut w, id, named(BRIDGE));
        rooms::tick(&mut w);
    }
    let got = say(&mut w, id, "ask engineer danger");
    assert!(got.contains("War cries"), "{got}");
    lua::stop();
}

#[test]
fn a_fallen_archers_place_is_filled_nine_to_twelve_seconds_later() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    begin(&mut w, id);
    let archers = on_bridge(&w, ARCHER);
    let n = archers.len();
    kill(&mut w, None, archers[0]);
    lines(&mut w, id);
    w.wall += 8;
    tick(&mut w);
    end_round(&mut w);
    assert_eq!(on_bridge(&w, ARCHER).len(), n - 1, "not before 9 seconds");
    w.wall += 4;
    end_round(&mut w);
    assert_eq!(on_bridge(&w, ARCHER).len(), n, "by 12");
    let got = seen(&mut w, id);
    assert!(got.contains("take the fallen archer's place"), "{got}");
    // once the orcs are dead nobody more comes
    let archers = on_bridge(&w, ARCHER);
    kill(&mut w, None, archers[0]);
    kill_orcs(&mut w, id);
    w.wall += 20;
    lines(&mut w, id);
    tick(&mut w);
    end_round(&mut w);
    assert!(!seen(&mut w, id).contains("fallen archer"));
    lua::stop();
}

#[test]
fn other_orc_rogues_dont_count() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    orcs_to_come(2, 2);
    go(&mut w, id, "warmage_camp");
    say(&mut w, id, "ask forde errand");
    go(&mut w, id, BRIDGE);
    // one that wandered up from the hole
    let stray = put_monster(&mut w, named(BRIDGE), ORC);
    say(&mut w, id, "ask engineer danger");
    let mine: Vec<_> = on_bridge(&w, ORC)
        .into_iter()
        .filter(|&m| m != stray)
        .collect();
    assert_eq!(mine.len(), 2);
    kill(&mut w, Some(id), stray);
    assert!(!seen(&mut w, id).contains("That was close"));
    let stray = put_monster(&mut w, named(BRIDGE), ORC);
    for m in mine {
        kill(&mut w, Some(id), m);
    }
    assert!(seen(&mut w, id).contains(WON));
    assert_eq!(on_bridge(&w, ORC), [stray]);
    lua::stop();
}

/// A restart in the middle of a fight keeps only the ids the fight saved: what's left of it is
/// cleared at the next tick, and nothing else.
#[test]
fn what_a_restart_leaves_of_a_fight_is_cleared() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    orcs_to_come(2, 2);
    go(&mut w, id, "warmage_camp");
    say(&mut w, id, "ask forde errand");
    go(&mut w, id, BRIDGE);
    let stray = put_monster(&mut w, named(BRIDGE), ORC);
    say(&mut w, id, "ask engineer danger");
    let during = squad(&w);
    let forget: Function = sm_require("bridge_fight").get("forget").unwrap();
    forget.call::<()>(()).unwrap();
    lines(&mut w, id);
    tick(&mut w);
    assert_eq!(on_bridge(&w, ORC), [stray]);
    assert!(squad(&w) < during && squad(&w) <= 3, "{}", squad(&w));
    let got = seen(&mut w, id);
    assert!(got.contains("heads back down the road"), "{got}");
    assert!(say(&mut w, id, "ask engineer danger").contains("War cries"));
    lua::stop();
}

#[test]
fn nobody_in_the_fight_walks_off_the_bridge() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    orcs_to_come(2, 2);
    begin(&mut w, id);
    let engineer = on_bridge(&w, ENGINEER)[0];
    for m in [on_bridge(&w, ORC)[0], engineer] {
        for dir in [Direction::North, Direction::South] {
            move_monster(&mut w, m, dir, None, false);
        }
        assert_eq!(
            crate::old_trade_road_bull_yard::room_of(&w, m),
            named(BRIDGE)
        );
    }
    lua::stop();
}

#[test]
fn the_emblem_goes_to_the_commander_who_makes_a_knight() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    let emblem = {
        won(&mut w, id);
        item("bloodied_horse_emblem")
    };
    let got = say(&mut w, id, "ask engineer command");
    assert!(
        got.contains("Take this to the commander in the royal army encampment"),
        "{got}"
    );
    assert_eq!(carried(&mut w, id, emblem), 1);
    assert!(say(&mut w, id, "ask engineer command").contains("You've got it already"));
    assert_eq!(carried(&mut w, id, emblem), 1);
    // lost: he has another
    say(&mut w, id, "drop emblem");
    say(&mut w, id, "ask engineer command");
    assert_eq!(carried(&mut w, id, emblem), 1);
    // nowhere but the pavilion
    say(&mut w, id, "show emblem");
    assert_eq!(carried(&mut w, id, emblem), 1);
    go(&mut w, id, "army_camp_pavilion");
    assert!(say(&mut w, id, "ask captain service").contains("Show me what you're worth"));
    assert!(!say(&mut w, id, "accept the honor").contains("Rise"));
    say(&mut w, id, "drop emblem");
    assert!(say(&mut w, id, "show emblem").contains("no bloodied horse emblem"));
    hand(&mut w, id, emblem);
    let exp = plr(&mut w, id).exp;
    let got = say(&mut w, id, "show emblem");
    assert!(got.contains("Do you wish to be of SERVICE?"), "{got}");
    assert!(
        got.contains("Quest complete: Word from the bridge."),
        "{got}"
    );
    assert_eq!(plr(&mut w, id).exp - exp, 1000);
    assert_eq!(carried(&mut w, id, emblem), 0);
    assert!(say(&mut w, id, "quests").contains("You have no quests in progress."));
    // her own answers are still hers
    assert!(say(&mut w, id, "ask captain bridge").contains("There's one bridge"));
    // not offered until she's asked
    let cloak = item("knightly_cloak");
    say(&mut w, id, "accept the honor");
    assert_eq!(carried(&mut w, id, cloak), 0);
    let got = say(&mut w, id, "ask captain service");
    assert!(got.contains("if you ACCEPT THE HONOR"), "{got}");
    let got = say(&mut w, id, "accept honor");
    assert!(got.contains("She gives you a knightly cloak."), "{got}");
    assert_eq!(carried(&mut w, id, cloak), 1);
    assert!(say(&mut w, id, "accept the honor").contains("Once is all there is"));
    assert_eq!(carried(&mut w, id, cloak), 1);
    assert!(say(&mut w, id, "ask captain service").contains("you have the cloak to show for it"));
    assert_eq!(carried(&mut w, id, cloak), 1);
    // one worn is one she has
    say(&mut w, id, "wear knightly cloak");
    assert!(say(&mut w, id, "ask captain service").contains("you have the cloak to show for it"));
    say(&mut w, id, "remove knightly cloak");
    // lost: she has another, and the cleanup takes the one on the ground
    say(&mut w, id, "drop knightly cloak");
    let room = named("army_camp_pavilion");
    let lying = |w: &World| {
        w.room_state[&room]
            .items
            .iter()
            .chain(&w.room_state[&room].hiditems)
            .filter(|s| s.item.0 == cloak)
            .count()
    };
    assert_eq!(lying(&w), 1);
    let got = say(&mut w, id, "ask captain service");
    assert!(got.contains("She gives you a knightly cloak."), "{got}");
    assert_eq!(carried(&mut w, id, cloak), 1);
    silvermere_engine::cleanup::run_cleanup(&mut w, &mut []);
    assert_eq!(lying(&w), 0);
    assert_eq!(carried(&mut w, id, cloak), 1);
    assert_eq!(plr(&mut w, id).exp - exp, 1000);
    let c = w.items[&ItemNo(cloak)].clone();
    assert_eq!(c.cost, 0);
    let desc = c.desc.join(" ");
    assert!(desc.contains("red") && desc.contains("collar") && desc.contains("king's emblem"));
    assert!(!desc.to_lowercase().contains("bull"), "{desc}");
    assert_eq!(c.worn, w.items[&ItemNo(56)].worn);
    lua::stop();
}

/// Kills by the squad's own blows count, with the player only watching.
#[test]
fn the_squad_can_finish_the_orcs_itself() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "warmage_camp", 1);
    orcs_to_come(2, 2);
    begin(&mut w, id);
    for m in on_bridge(&w, "") {
        let orc = name_of(&w, m).ends_with(ORC);
        let a = w.active_monsters.peek_mut(m).unwrap();
        (a.hp, a.maxhp) = if orc { (1, 30) } else { (20_000, 20_000) };
    }
    lines(&mut w, id);
    let mut told = String::new();
    for _ in 0..100 {
        plr(&mut w, id).hp = 20_000;
        let all = on_bridge(&w, "");
        round(&mut w, &all);
        told.push_str(&seen(&mut w, id));
        if on_bridge(&w, ORC).is_empty() {
            break;
        }
    }
    assert!(told.contains(WON), "{told}");
    assert!(say(&mut w, id, "ask engineer command").contains("bloodied horse emblem"));
    lua::stop();
}

/// SHOW, ACCEPT and HAND leave alone what isn't theirs.
#[test]
fn other_words_are_left_to_the_game() {
    let mut w = world();
    let id = join(&mut w, "Ayla", "army_camp_pavilion", 1);
    for line in [
        "show emblem",
        "show me the map",
        "accept the honor",
        "accept your fate",
    ] {
        let got = say(&mut w, id, line);
        assert!(
            got.contains(GAMES) || got.contains("You say"),
            "{line}: {got}"
        );
    }
    go(&mut w, id, "warmage_camp");
    for line in ["hand forde cape", "hand me that", "ask old forde dragons"] {
        let got = say(&mut w, id, line);
        assert!(
            got.contains(GAMES) || got.contains("You say") || got.contains("nothing to tell you"),
            "{line}: {got}"
        );
    }
    lua::stop();
}

// ---------------------------------------------------------------- the cloak and the bulls

/// Puts the knightly cloak on `id`.
fn wear(w: &mut World, id: SessionId) -> i32 {
    let cloak = item("knightly_cloak");
    hand(w, id, cloak);
    let got = say(w, id, "wear knightly cloak");
    assert!(plr(w, id).worn.iter().any(|i| i.0 == cloak), "{got}");
    cloak
}

fn field(x: i32, y: i32) -> RoomKey {
    named(&format!("olgam_bull_yard_{x}_{y}"))
}

/// The Old Bull in a camp with its goblins, and Ayla (account 1) and Bran beside him.
fn camp_with_bull(w: &mut World) -> (SessionId, SessionId, ActiveMonsterId) {
    let ayla = join(w, "Ayla", "warmage_camp", 1);
    let bran = join(w, "Bran", "warmage_camp", 2);
    let camp = field(3, 3);
    put(w, ayla, field(6, 3));
    assert!(silvermere_engine::movement::move_user::move_user(
        w,
        ayla,
        crate::old_trade_road::NORTH,
        0
    ));
    let bull = crate::old_trade_road::monster_in(w, field(6, 4), "Old Bull");
    tick(w);
    put(w, ayla, camp);
    put(w, bran, camp);
    place(w, bull, camp);
    assert!(goblins(w, camp).len() >= 2);
    for m in goblins(w, camp).into_iter().chain([bull]) {
        let a = w.active_monsters.peek_mut(m).unwrap();
        (a.hp, a.maxhp) = (20_000, 20_000);
    }
    (ayla, bran, bull)
}

#[test]
fn the_old_bull_wants_the_red_cloak_over_the_goblins() {
    let mut w = world();
    let (ayla, bran, bull) = camp_with_bull(&mut w);
    end_round(&mut w);
    assert!(target_of(&w, bull).is_some(), "no cloak: a goblin");
    wear(&mut w, ayla);
    end_round(&mut w);
    assert_eq!(target_of(&w, bull), None);
    let (mut a, mut b) = (String::new(), String::new());
    lines(&mut w, ayla);
    lines(&mut w, bran);
    for _ in 0..20 {
        for id in [ayla, bran] {
            plr(&mut w, id).hp = 20_000;
        }
        round(&mut w, &[bull]);
        assert_eq!(target_of(&w, bull), None);
        a.push_str(&seen(&mut w, ayla));
        b.push_str(&seen(&mut w, bran));
    }
    let on_you = |s: &str| {
        [
            "gores you",
            "tramples you",
            "charges at you",
            "lunges at you",
            "kicks you",
            "kicks out at you",
        ]
        .iter()
        .any(|v| s.contains(&format!("Old Bull {v}")))
    };
    assert!(on_you(&a), "{a}");
    assert!(!on_you(&b), "{b}");
    assert!(a.contains("Quest started: Ask Old Forde."), "{a}");
    assert_eq!(a.matches("Quest started").count(), 1);
    assert!(!b.contains("Quest started"), "{b}");
    // and in blows between the rounds' ends, with nothing set on him by the feud: the odds
    // alone keep him on the wearer
    let mut b = String::new();
    for _ in 0..40 {
        for id in [ayla, bran] {
            let p = plr(&mut w, id);
            // the attackers are counted anew every round
            (p.hp, p.attackers) = (20_000, 0);
        }
        w.active_monsters.peek_mut(bull).unwrap().energy = 1000;
        do_monster_combat(&mut w);
        b.push_str(&seen(&mut w, bran));
    }
    assert!(!on_you(&b), "{b}");
    lua::stop();
}

#[test]
fn the_maze_bull_wants_it_too_but_not_while_he_staggers() {
    let (mut w, ayla, bull) = bullring();
    let account = 1;
    w.session_mut(ayla).unwrap().account = Some(AccountRef {
        id: AccountId(account),
        username: "AYLA".into(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    w.pack_stores.load_character(AccountId(account), Vec::new());
    let here = crate::old_trade_road_bull_yard::room_of(&w, bull);
    wear(&mut w, ayla);
    let g = put_monster(&mut w, here, "goblin rustler");
    let a = w.active_monsters.peek_mut(g).unwrap();
    (a.hp, a.maxhp) = (20_000, 20_000);
    end_round(&mut w);
    assert_eq!(target_of(&w, bull), None, "the cloak, not the goblin");
    lines(&mut w, ayla);
    let mut told = String::new();
    for _ in 0..4 {
        plr(&mut w, ayla).hp = 20_000;
        round(&mut w, &[bull]);
        assert_eq!(target_of(&w, bull), None);
        told.push_str(&seen(&mut w, ayla));
    }
    assert!(told.contains("Quest started: Ask Old Forde."), "{told}");
    // staggering, he attacks nobody, cloak or not
    let ops = sysop(&mut w);
    plr(&mut w, ayla).hp = 20_000;
    crate::old_trade_road_bull_yard::clear(&mut w, here);
    fight(&mut w, ayla, bull);
    assert!(staggering(&mut w, ops));
    let at = crate::old_trade_road_bull_yard::room_of(&w, bull);
    put(&mut w, ayla, at);
    lines(&mut w, ayla);
    plr(&mut w, ayla).hp = 20_000;
    round(&mut w, &[bull]);
    assert_eq!(plr(&mut w, ayla).hp, 20_000);
    lua::stop();
}

/// Ayla with the cloak on, having been seen by the Old Bull.
fn seen_by_a_bull(w: &mut World) -> (SessionId, SessionId, i32) {
    let (ayla, bran, bull) = camp_with_bull(w);
    let cloak = wear(w, ayla);
    for _ in 0..10 {
        plr(w, ayla).hp = 20_000;
        round(w, &[bull]);
    }
    assert!(say(w, ayla, "quests").contains("Ask Old Forde"));
    (ayla, bran, cloak)
}

#[test]
fn forde_asks_about_the_cloak_only_those_on_the_quest_and_swaps_it() {
    let mut w = world();
    let (ayla, bran, cloak) = seen_by_a_bull(&mut w);
    go(&mut w, ayla, "warmage_camp");
    go(&mut w, bran, "warmage_camp");
    for line in ["greet forde", "ask forde", "greet old forde"] {
        let got = flat(&say(&mut w, ayla, line));
        assert_eq!(got.matches("Got an ERRAND").count(), 1, "{line}: {got}");
        let (greeting, after) = got.split_once("if you've a minute.\"").expect("greeting");
        assert!(greeting.contains("Old Forde squints"));
        assert!(after.contains(QUESTION), "{line}: {got}");
        let got = flat(&say(&mut w, bran, line));
        assert!(
            !got.contains(QUESTION) && got.contains("Got an ERRAND"),
            "{got}"
        );
        // knightly_cloak.lua's copy of his greeting, and his own from old_forde.json
        assert!(got.contains(greeting.trim()), "{greeting}\n{got}");
    }
    assert!(!say(&mut w, ayla, "ask forde enchanter").contains(QUESTION));
    let got = say(&mut w, ayla, "ask forde that");
    assert!(
        flat(&got).contains(
            "\"The cape, stupid. It's a bull. Are you trying to get yourself killed? HAND it over...\""
        ),
        "{got}"
    );
    // lost: a line, and still on the quest
    plr(&mut w, ayla)
        .worn
        .iter_mut()
        .for_each(|i| *i = ItemNo(0));
    drop_all(&mut w, ayla, cloak);
    assert!(say(&mut w, ayla, "hand forde cape").contains("What cape?"));
    let cloak = wear(&mut w, ayla);
    let exp = plr(&mut w, ayla).exp;
    let got = say(&mut w, ayla, "hand forde cape");
    assert!(got.contains("Quest complete: Ask Old Forde."), "{got}");
    assert_eq!(plr(&mut w, ayla).exp - exp, 1000);
    assert_eq!(carried(&mut w, ayla, cloak), 0);
    assert!(plr(&mut w, ayla).worn.iter().all(|i| i.0 != cloak));
    assert_eq!(carried(&mut w, ayla, 56), 1);
    assert!(!flat(&say(&mut w, ayla, "greet forde")).contains(QUESTION));
    hand(&mut w, ayla, cloak);
    assert!(say(&mut w, ayla, "hand forde knightly cloak").contains("one off you already"));
    assert_eq!(carried(&mut w, ayla, cloak), 1);
    lua::stop();
}

#[test]
fn a_second_cloak_still_draws_the_bulls_and_starts_nothing() {
    let mut w = world();
    let (ayla, _, cloak) = seen_by_a_bull(&mut w);
    let camp = field(3, 3);
    go(&mut w, ayla, "warmage_camp");
    say(&mut w, ayla, "hand forde cloak");
    hand(&mut w, ayla, cloak);
    say(&mut w, ayla, "wear knightly cloak");
    put(&mut w, ayla, camp);
    let bull = crate::old_trade_road::monster_in(&w, camp, "Old Bull");
    end_round(&mut w);
    assert_eq!(target_of(&w, bull), None);
    lines(&mut w, ayla);
    let mut told = String::new();
    for _ in 0..10 {
        plr(&mut w, ayla).hp = 20_000;
        round(&mut w, &[bull]);
        told.push_str(&seen(&mut w, ayla));
    }
    assert!(told.contains("Old Bull"), "{told}");
    assert!(!told.contains("Quest started"), "{told}");
    lua::stop();
}
