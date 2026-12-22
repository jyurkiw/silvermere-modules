//! The corn maze (old_trade_road/maze): how it's grown, laid out from the pack's tables, and
//! grown again; `sys otr`; and characters who logged off inside.

use crate::casting::lines;
use crate::old_trade_road::{GATE, NORTH, at, known, named, world, world_after};
use crate::old_trade_road_bull_yard::{
    clear, end_round, hp, monsters, name_of, place, player, put, round,
};

use std::collections::{BTreeMap, BTreeSet};

use crate::combat_flow;
use silvermere_engine::combat::AutoTarget;
use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, rooms};
use silvermere_engine::monsters::combat_ai::do_monster_combat;
use silvermere_engine::monsters::owned::{is_owned, target_of};
use silvermere_engine::movement::move_user::{move_user, set_user_location};
use silvermere_engine::pack_store::{Cell, RowOp};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::{EngineOutput, PersistRequest, SessionId, World};
use silvermere_script::Tier;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{Ability, MessageLevel, MonsterType};
use silvermere_types::ids::{AccountId, ActiveMonsterId, RoomKey};
use silvermere_types::records::KnownMonster;

pub const SIZE: i32 = 20;
const SECTIONS: [&str; 4] = ["SW", "SE", "NW", "NE"];
const NAME: &str = "The Cornfield Maze";

pub fn cell(x: i32, y: i32) -> RoomKey {
    named(&format!("olgam_cornfield_maze_{x}_{y}"))
}

fn outside() -> RoomKey {
    named("olgam_farmstead_cornfield_entrance")
}

fn lane(x: i32, y: i32) -> bool {
    [0, SIZE - 1].contains(&x) || [0, SIZE - 1].contains(&y)
}

pub fn entrance(section: &str) -> (i32, i32) {
    let far = SIZE - 2;
    match section {
        "SW" => (1, 1),
        "SE" => (far, 1),
        "NW" => (1, far),
        _ => (far, far),
    }
}

/// One row of a store by column name, as text.
type Row = BTreeMap<String, String>;

pub fn rows(w: &World, store: &str) -> Vec<Row> {
    let s = w.pack_stores.get("old_trade_road", store).unwrap();
    s.rows(None)
        .map(|(_, row)| {
            s.def
                .columns
                .iter()
                .zip(row)
                .map(|(c, v)| {
                    let v = match v {
                        Cell::Int(n) => n.to_string(),
                        Cell::Text(t) => t.clone(),
                        Cell::Bool(b) => b.to_string(),
                        other => format!("{other:?}"),
                    };
                    (c.name.clone(), v)
                })
                .collect()
        })
        .collect()
}

fn int(r: &Row, column: &str) -> i32 {
    r[column].parse().unwrap()
}

fn xy(r: &Row) -> (i32, i32) {
    (int(r, "x"), int(r, "y"))
}

/// The rows of the maze in `state`: its own row and its rooms.
fn maze_in(w: &World, state: &str) -> Option<(Row, Vec<Row>)> {
    let row = rows(w, "maze").into_iter().find(|r| r["state"] == state)?;
    let mine = rows(w, "maze_rooms")
        .into_iter()
        .filter(|r| r["maze"] == row["id"])
        .collect();
    Some((row, mine))
}

/// A medium tick, as the server's clock makes it.
pub fn tick(w: &mut World) {
    lua::fire(w, "medium_tick", Tier::Event, |_, lua| {
        ().into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

/// Ticks until a maze is waiting for a restart.
fn grow(w: &mut World) {
    for _ in 0..200 {
        if maze_in(w, "next").is_some() {
            return;
        }
        tick(w);
    }
    panic!("no maze grown in 200 ticks");
}

/// The server stopped and started again with the tables as they are.
pub fn restart(w: World) -> World {
    lua::stop();
    let mut next = world_after(Some(&w.pack_stores));
    tick(&mut next);
    next
}

fn starts(w: &World, column: &str) -> String {
    rows(w, "maze_starts")[0][column].clone()
}

/// The open ways between the maze's rooms, by cell.
fn joins(w: &World) -> BTreeMap<(i32, i32), Vec<(i32, i32)>> {
    let mut by_room = BTreeMap::new();
    for x in 0..SIZE {
        for y in 0..SIZE {
            by_room.insert(cell(x, y).room, (x, y));
        }
    }
    by_room
        .iter()
        .map(|(&n, &at)| {
            let r = w.room(RoomKey::new(18, n.0)).unwrap();
            let to = r
                .exits
                .iter()
                .filter(|e| e.kind == silvermere_types::enums::ExitType::Normal)
                .filter_map(|e| by_room.get(&silvermere_types::ids::RoomId(e.target.0)))
                .copied()
                .collect();
            (at, to)
        })
        .collect()
}

fn reached(
    joins: &BTreeMap<(i32, i32), Vec<(i32, i32)>>,
    from: (i32, i32),
    but: impl Fn((i32, i32)) -> bool,
) -> BTreeSet<(i32, i32)> {
    let (mut seen, mut next) = (BTreeSet::from([from]), vec![from]);
    while let Some(c) = next.pop() {
        for &n in &joins[&c] {
            if !but(n) && seen.insert(n) {
                next.push(n);
            }
        }
    }
    seen
}

fn sysop(w: &mut World) -> SessionId {
    let id = enter(w, "Tyrone", GATE.room.0, MessageLevel::Low);
    w.session_mut(id).unwrap().flags.sysop = true;
    lines(w, id);
    id
}

/// Types a line and gives what's read back.
pub fn say(w: &mut World, id: SessionId, line: &str) -> String {
    lines(w, id);
    execute_input(w, id, line, false);
    lines(w, id).join("\n")
}

// ---- the generator ----

// The generator run on its own, on many seeds: what the design promises of every maze.
#[test]
fn every_maze_holds_to_the_design() {
    let mut w = crate::casting::world();
    let mut src = crate::commons::sources();
    src.push((
        "packs/user/pack.toml".into(),
        crate::commons::USER_PACK.into(),
    ));
    src.push((
        "packs/user/grow.lua".into(),
        include_str!("../maze/grow.lua").into(),
    ));
    src.push(("packs/user/user.lua".into(), GROW_CHECKS.into()));
    w.script_setup = Some(std::sync::Arc::new(lua::ScriptSetup {
        sources: src,
        memory: 64 * 1024 * 1024,
        budgets: silvermere_script::Budgets {
            load: 2_000_000_000,
            ..Default::default()
        },
        lock: silvermere_script::IdLock::default(),
    }));
    lua::start(&mut w).expect("every maze passes");
    lua::stop();
}

const GROW_CHECKS: &str = r#"
local grow = sm.require('packs.user.grow')
local hearts = {}
for seed = 1, 300 do
  local m = grow.maze(seed)
  assert(m, 'seed ' .. seed .. ' gives a maze')
  assert(grow.check(m))
  local main, camps, sections, warlocks = {}, 0, {}, 0
  for _, r in ipairs(m.rooms) do
    if r.kind ~= 'branch' then main[r.section] = (main[r.section] or 0) + 1 end
    if r.camp > 0 then
      camps = camps + 1
      sections[r.section] = (sections[r.section] or 0) + 1
      assert(r.kind == 'branch' and #r.exits == 1, 'a camp is a false branch\'s dead end')
      if r.camp == 2 then warlocks = warlocks + 1 end
    end
  end
  for _, q in ipairs(grow.SECTIONS) do
    assert(main[q] >= 24 and main[q] <= 40, 'a main path is 24 to 40 rooms')
    assert(sections[q] >= 1 and sections[q] <= 3, 'one to three camps a section')
  end
  assert(camps >= 7 and camps <= 9, 'seven to nine camps')
  assert(warlocks == (camps + 1) // 3, 'a warlock in one of three')
  local pairs_of = {}
  for _, s in ipairs(m.secrets) do
    local a, b = s.section_a, s.section_b
    local key = a < b and a .. b or b .. a
    pairs_of[key] = (pairs_of[key] or 0) + 1
    assert(pairs_of[key] <= 4 and key ~= 'NESW' and key ~= 'NWSE', key)
  end
  hearts[m.heart] = true
  -- the same seed, the same maze
  if seed <= 20 then
    local again = grow.maze(seed)
    assert(table.concat(grow.draw(m)) == table.concat(grow.draw(again)))
  end
end
assert(hearts.SW and hearts.SE and hearts.NW and hearts.NE, 'the heart is anywhere')
-- the check finds what's wrong
local function broken(change)
  local m = grow.maze(3)
  change(m)
  local ok, why = grow.check(m)
  assert(not ok and type(why) == 'string')
end
broken(function(m) table.remove(m.rooms, 40) end)
broken(function(m) m.rooms[2] = m.rooms[1] end)
broken(function(m) m.secrets = {} end)
broken(function(m) m.heart = m.heart == 'SW' and 'NE' or 'SW' end)
broken(function(m) for _, r in ipairs(m.rooms) do r.camp = 0 end end)
"#;

// ---- the rooms ----

#[test]
fn the_lane_runs_all_the_way_round_with_a_gap_at_each_corner() {
    let w = world();
    let joins = joins(&w);
    let ring = reached(&joins, (0, 0), |(x, y)| !lane(x, y));
    assert_eq!(ring.len(), 76);
    for section in SECTIONS {
        let (x, y) = entrance(section);
        let corner = (
            if x == 1 { 0 } else { SIZE - 1 },
            if y == 1 { 0 } else { SIZE - 1 },
        );
        assert!(joins[&corner].contains(&(x, y)), "{section}");
        assert!(joins[&(x, y)].contains(&corner), "{section}, and back");
    }
    // nowhere else does the lane meet the corn
    let gaps = joins
        .iter()
        .filter(|((x, y), _)| lane(*x, *y))
        .flat_map(|(_, to)| to)
        .filter(|(x, y)| !lane(*x, *y))
        .count();
    assert_eq!(gaps, 4);
    lua::stop();
}

#[test]
fn four_paths_that_never_openly_meet() {
    let mut w = world();
    tick(&mut w);
    let joins = joins(&w);
    let (row, rooms) = maze_in(&w, "now").unwrap();
    let mut used = BTreeSet::new();
    for section in SECTIONS {
        let mine: BTreeSet<_> = rooms
            .iter()
            .filter(|r| r["section"] == section)
            .map(xy)
            .collect();
        let found = reached(&joins, entrance(section), |(x, y)| lane(x, y));
        assert_eq!(found, mine, "{section}");
        used.extend(mine);
    }
    assert_eq!(used.len(), int(&row, "rooms") as usize);
    // every cell is a room with the one name, and an unused one leads nowhere
    let mut descs = BTreeSet::new();
    for x in 0..SIZE {
        for y in 0..SIZE {
            let r = w.room(cell(x, y)).unwrap();
            assert_eq!(r.name, NAME, "{x},{y}");
            let desc = r.desc.join(" ");
            for section in ["Northwest", "Northeast", "Southwest", "Southeast", "secret"] {
                assert!(!desc.contains(section), "{x},{y}: {desc}");
            }
            if !lane(x, y) && !used.contains(&(x, y)) {
                assert!(joins[&(x, y)].is_empty(), "{x},{y}");
                assert_eq!(r.maxmonsters, 0, "{x},{y}");
            }
            descs.insert(desc);
        }
    }
    assert!(descs.len() > 40, "{}", descs.len());
    lua::stop();
}

#[test]
fn a_player_walks_in_from_the_farm() {
    let mut w = world();
    let id = enter(&mut w, "Ayla", GATE.room.0, MessageLevel::Low);
    set_user_location(&mut w, id, outside(), true);
    for (dir, to) in [(2, (0, 0)), (4, (1, 1)), (7, (0, 0)), (NORTH, (0, 1))] {
        assert!(move_user(&mut w, id, dir, 0));
        assert_eq!(at(&w, id), cell(to.0, to.1));
    }
    assert!(lines(&mut w, id).join("\n").contains(NAME));
    lua::stop();
}

// ---- grown again ----

#[test]
fn the_first_maze_is_kept_and_laid_out_again_as_it_was() {
    let mut w = world();
    tick(&mut w);
    let first = joins(&w);
    let kept = rows(&w, "maze_rooms");
    assert_eq!(rows(&w, "maze").len(), 1);
    // written to the database, not only to memory
    let written = w
        .take_outbox()
        .into_iter()
        .filter(|o| {
            matches!(o, EngineOutput::Persist(PersistRequest::PackRow { op: RowOp::Upsert(_), store, .. })
                if store.name == "maze_rooms")
        })
        .count();
    assert_eq!(written, kept.len());
    for start in 2..=5 {
        w = restart(w);
        assert_eq!(joins(&w), first, "start {start}");
        assert_eq!(starts(&w, "start_no"), start.to_string());
        for _ in 0..100 {
            tick(&mut w);
        }
        assert!(maze_in(&w, "next").is_none(), "not due yet: start {start}");
    }
    // the sixth start grows the next, and the seventh lays it out
    w = restart(w);
    assert_eq!(joins(&w), first);
    grow(&mut w);
    let next = maze_in(&w, "next").unwrap();
    assert_eq!(rows(&w, "maze_rooms").len(), kept.len() + next.1.len());
    w = restart(w);
    assert_ne!(joins(&w), first);
    assert_eq!(rows(&w, "maze_rooms"), next.1, "the old one is gone");
    let now = maze_in(&w, "now").unwrap().0;
    assert_eq!((&now["id"], &now["seed"]), (&next.0["id"], &next.0["seed"]));
    assert_eq!(starts(&w, "present"), "1");
    lua::stop();
}

#[test]
fn a_script_reload_is_no_start_and_keeps_the_next_maze() {
    let mut w = world();
    let id = sysop(&mut w);
    tick(&mut w);
    say(&mut w, id, "sys otr rebuild corn-maze");
    // reloaded half way: it goes on growing
    lua::stop();
    lua::start(&mut w).expect("the scripts load again");
    grow(&mut w);
    let next = maze_in(&w, "next").unwrap();
    lua::stop();
    lua::start(&mut w).expect("the scripts load again");
    for _ in 0..50 {
        tick(&mut w);
    }
    assert_eq!(maze_in(&w, "next").unwrap(), next);
    assert_eq!(rows(&w, "maze").len(), 2);
    assert_eq!(
        (starts(&w, "start_no"), starts(&w, "present")),
        ("1".into(), "1".into())
    );
    lua::stop();
}

#[test]
fn a_damaged_maze_is_passed_over() {
    let mut w = world();
    let id = sysop(&mut w);
    tick(&mut w);
    let first = joins(&w);
    say(&mut w, id, "sys otr rebuild corn-maze");
    grow(&mut w);
    // the server went down half way through writing the next one
    let next = maze_in(&w, "next").unwrap();
    let mut left = world();
    for name in ["maze", "maze_rooms", "maze_secrets", "maze_starts"] {
        let from = w.pack_stores.get("old_trade_road", name).unwrap();
        let to = left.pack_stores.get_mut("old_trade_road", name).unwrap();
        for (i, (_, row)) in from.rows(None).enumerate() {
            let cut = name == "maze_rooms" && row[0] == Cell::Int(2) && i % 2 == 0;
            if !cut {
                to.load(None, row.clone());
            }
        }
    }
    assert_eq!(int(&next.0, "id"), 2);
    let mut w = restart(left);
    assert_eq!(joins(&w), first, "the present one stays");
    assert_eq!(
        rows(&w, "maze").len(),
        1,
        "what's left of the other is gone"
    );
    assert!(rows(&w, "maze_rooms").iter().all(|r| r["maze"] == "1"));
    tick(&mut w);
    lua::stop();
}

// ---- sys otr ----

#[test]
fn a_sysop_asks_for_a_new_maze_sees_it_and_calls_it_off() {
    let mut w = world();
    let id = sysop(&mut w);
    assert!(say(&mut w, id, "sys otr corn-maze").contains("isn't ready yet"));
    tick(&mut w);
    let map = say(&mut w, id, "sys otr corn-maze");
    assert!(
        map.contains("+-+-+-+") && map.contains("Maze 1, seed 7"),
        "{map}"
    );
    assert!(map.contains("start 1 of the 6"), "{map}");
    assert!(say(&mut w, id, "sys otr corn-maze next").contains("no new maze waiting"));

    let said = say(&mut w, id, "sys otr rebuild corn-maze");
    assert!(said.contains("comes at the next restart"), "{said}");
    assert!(say(&mut w, id, "sys otr rebuild corn-maze").contains("being grown already"));
    grow(&mut w);
    assert!(say(&mut w, id, "SYS OTR CORN-MAZE NEXT").contains("Maze 2, seed"));
    assert!(say(&mut w, id, "sys otr corn-maze").contains("comes at the next restart"));
    assert!(say(&mut w, id, "sys otr rebuild corn-maze").contains("waiting for the next"));

    assert!(say(&mut w, id, "sys otr rebuild corn-maze cancel").contains("called off"));
    assert!(say(&mut w, id, "sys otr rebuild corn-maze cancel").contains("no new corn maze"));
    for _ in 0..50 {
        tick(&mut w);
    }
    assert_eq!(rows(&w, "maze").len(), 1);
    let before = joins(&w);
    let w = restart(w);
    assert_eq!(joins(&w), before);
    assert_eq!(starts(&w, "present"), "1", "its starts count anew");
    lua::stop();
}

#[test]
fn sys_otr_is_for_sysops_and_every_other_sys_command_is_the_games() {
    let mut w = world();
    tick(&mut w);
    let id = sysop(&mut w);
    assert!(say(&mut w, id, "sys otr").contains("SYS OTR REBUILD CORN-MAZE"));
    let game = say(&mut w, id, "sys status");
    assert!(!game.contains("OTR"), "{game}");
    // someone else's SYS OTR is whatever the game makes of it
    let kasimir = enter(&mut w, "Kasimir", GATE.room.0, MessageLevel::Low);
    let said = say(&mut w, kasimir, "sys otr rebuild corn-maze");
    assert!(!said.contains("restart"), "{said}");
    for _ in 0..50 {
        tick(&mut w);
    }
    assert!(maze_in(&w, "next").is_none());
    lua::stop();
}

// ---- logged off inside ----

fn hook(w: &mut World, event: &str, id: SessionId) {
    lua::fire(w, event, Tier::Event, |h, lua| {
        h.player(id)?.into_lua_multi(lua)
    });
    rooms::run_queued(w);
}

/// Ayla with an account, so what's saved with her is hers.
fn ayla(w: &mut World, key: RoomKey) -> SessionId {
    let id = enter(w, "Ayla", GATE.room.0, MessageLevel::Low);
    w.session_mut(id).unwrap().account = Some(AccountRef {
        id: AccountId(7),
        username: "AYLA".into(),
        sysop: false,
        gameop: false,
        sex: b'F',
    });
    set_user_location(w, id, key, true);
    lines(w, id);
    id
}

#[test]
fn whoever_logged_off_inside_is_outside_after_a_start() {
    for (x, y) in [(1, 1), (5, 0)] {
        let mut w = world();
        tick(&mut w);
        let inside = cell(x, y);
        // no mark: the server crashed, or was an older one
        let id = ayla(&mut w, inside);
        hook(&mut w, "login", id);
        assert_eq!(at(&w, id), outside(), "{inside:?}");
        let said = lines(&mut w, id).join(" ");
        assert!(said.contains("The corn has closed over"), "{said}");
        // off and on again with no restart: she stays
        set_user_location(&mut w, id, inside, true);
        hook(&mut w, "logout", id);
        hook(&mut w, "login", id);
        assert_eq!(at(&w, id), inside);
        // and with one, her character as it was saved
        let saved = w.script_state.clone();
        w = restart(w);
        w.script_state = saved;
        let id = ayla(&mut w, inside);
        hook(&mut w, "login", id);
        assert_eq!(at(&w, id), outside(), "a restart later");
        lua::stop();
    }
    // nobody else is touched
    let mut w = world();
    let id = ayla(&mut w, GATE);
    hook(&mut w, "login", id);
    assert_eq!(at(&w, id), GATE);
    lua::stop();
}

// ---- the goblins ----

/// The world once the maze is in its tables, and nobody following a player out of a room.
pub fn maze() -> World {
    let mut w = world();
    for m in w.monsters.values_mut() {
        m.followpct = 0;
    }
    tick(&mut w);
    w
}

/// The maze's own monster of a name.
pub fn kind(w: &World, name: &str) -> KnownMonster {
    w.monsters
        .values()
        .find(|m| m.name == name && m.montype == MonsterType::Group30)
        .unwrap_or_else(|| panic!("{name} is the maze's"))
        .clone()
}

/// The maze's camps, warlocks' (true) or not.
pub fn camps(w: &World, warlock: bool) -> Vec<RoomKey> {
    let (_, rooms) = maze_in(w, "now").unwrap();
    rooms
        .iter()
        .filter(|r| r["camp"] == if warlock { "2" } else { "1" })
        .map(|r| cell(int(r, "x"), int(r, "y")))
        .collect()
}

/// A room of the maze that's neither a camp nor in the lane, by how many from the start.
pub fn plain_room(w: &World, nth: usize) -> RoomKey {
    let (_, rooms) = maze_in(w, "now").unwrap();
    let r = rooms
        .iter()
        .filter(|r| r["kind"] == "main")
        .nth(nth)
        .unwrap();
    cell(int(r, "x"), int(r, "y"))
}

/// One of the maze's monsters made in a room, whatever the room's own rules.
pub fn put_monster(w: &mut World, key: RoomKey, name: &str) -> ActiveMonsterId {
    let number = kind(w, name).number;
    let n = (700..)
        .find(|&n| w.active_monsters.peek(ActiveMonsterId(n.into())).is_none())
        .unwrap();
    let m = combat_flow::spawn(w, number, combat_flow::ARENA, n);
    place(w, m, key);
    m
}

fn kill(w: &mut World, m: ActiveMonsterId, by: SessionId) {
    w.active_monsters.peek_mut(m).unwrap().hp = 0;
    assert!(check_kill_monster_with(w, m, Some(by), None));
}

fn names(w: &World, key: RoomKey) -> Vec<String> {
    let mut v: Vec<_> = monsters(w, key)
        .into_iter()
        .map(|m| name_of(w, m))
        .collect();
    v.sort();
    v
}

#[test]
fn the_mazes_goblins_are_their_own_and_pay_in_gold() {
    let w = world();
    for (name, hp, ac, exp) in [
        ("goblin tribesman", 45, 14, 75),
        ("goblin huntsman", 65, 25, 150),
        ("goblin rustler", 90, 32, 225),
        ("goblin warlock", 60, 20, 175),
    ] {
        let k = kind(&w, name);
        assert_eq!((k.maxhp, k.ac), (hp, ac), "{name}");
        assert_eq!(i64::from(k.exp) * k.level as i64, exp, "{name}");
        assert_eq!(
            (k.cash.gold, k.cash.silver, k.cash.copper),
            (3, 0, 0),
            "{name}"
        );
    }
    // the farm's keep their strength and their coins
    let farm = known(&w, "goblin huntsman");
    assert_eq!((farm.maxhp, farm.cash.gold), (58, 0));
    // nothing else is in their group, and no room but the maze's
    for m in w
        .monsters
        .values()
        .filter(|m| m.montype == MonsterType::Group30)
    {
        assert!(
            m.name.starts_with("goblin ") || m.name == "scarecrow",
            "{}",
            m.name
        );
    }
    lua::stop();
}

#[test]
fn a_camp_fills_with_two_to_four_and_a_warlock_is_never_alone() {
    let mut sizes = BTreeSet::new();
    let mut seen = BTreeSet::new();
    let mut w = maze();
    let id = player(&mut w, "Ayla", GATE);
    for warlock in [false, true] {
        for camp in camps(&w, warlock) {
            assert!(w.room(camp).unwrap().desc.join(" ").contains("cookfire"));
            for _ in 0..12 {
                put(&mut w, id, camp);
                let here = names(&w, camp);
                sizes.insert(here.len());
                let of = |n: &str| here.iter().filter(|h| *h == n).count();
                assert_eq!(of("goblin warlock"), usize::from(warlock), "{here:?}");
                assert!(!warlock || of("goblin tribesman") >= 1, "{here:?}");
                // they're the maze's, not the farm's
                for m in monsters(&w, camp) {
                    let n = w.active_monsters.peek(m).unwrap().knownnum;
                    assert_eq!(w.monsters[&n].montype, MonsterType::Group30);
                }
                seen.extend(here);
                // more don't come while any stands
                put(&mut w, id, GATE);
                let left = monsters(&w, camp);
                put(&mut w, id, camp);
                assert_eq!(monsters(&w, camp), left);
                put(&mut w, id, GATE);
                clear(&mut w, camp);
            }
        }
    }
    assert_eq!(sizes, BTreeSet::from([2, 3, 4]));
    assert_eq!(seen.len(), 4, "{seen:?}");
    lua::stop();
}

#[test]
fn a_tribesman_steps_in_for_the_warlock() {
    let mut w = maze();
    let here = plain_room(&w, 3);
    let id = player(&mut w, "Ayla", here);
    let warlock = put_monster(&mut w, here, "goblin warlock");
    let huntsman = put_monster(&mut w, here, "goblin huntsman");
    let target = |w: &World| w.autocombat.entry(id).target;
    say(&mut w, id, "attack warlock");
    assert_eq!(
        target(&w),
        Some(AutoTarget::Monster(warlock)),
        "a huntsman doesn't care"
    );
    say(&mut w, id, "break");
    let first = put_monster(&mut w, here, "goblin tribesman");
    let second = put_monster(&mut w, here, "goblin tribesman");
    let mut guards = vec![first, second];
    while !guards.is_empty() {
        say(&mut w, id, "attack warlock");
        let Some(AutoTarget::Monster(m)) = target(&w) else {
            panic!("no fight")
        };
        assert!(guards.contains(&m), "either tribesman");
        guards.retain(|&g| g != m);
        kill(&mut w, m, id);
    }
    say(&mut w, id, "attack warlock");
    assert_eq!(target(&w), Some(AutoTarget::Monster(warlock)));
    let _ = huntsman;
    lua::stop();
}

#[test]
fn the_warlocks_bolt_is_as_strong_as_the_design_says() {
    let mut w = maze();
    let k = kind(&w, "goblin warlock");
    let bolt = w
        .spells
        .values()
        .find(|s| s.name == "lightning bolt" && s.minval == 16)
        .unwrap();
    assert_eq!(
        (bolt.maxval, k.spells[0].spell, k.spells[0].pct),
        (32, bolt.number, 10)
    );
    let here = plain_room(&w, 3);
    let id = player(&mut w, "Ayla", here);
    let warlock = put_monster(&mut w, here, "goblin warlock");
    let mut bolts = Vec::new();
    for _ in 0..600 {
        session_hp(&mut w, id, 20_000);
        // the magic resistance that changes nothing; the round works it out anew
        w.session_mut(id).unwrap().character.as_mut().unwrap().mr = 50;
        lines(&mut w, id);
        round(&mut w, &[warlock]);
        let said = lines(&mut w, id).join("\n");
        if said.contains("lightning bolt on you") {
            // what the staff did comes off
            let staff: i16 = said
                .split("cracks you for ")
                .skip(1)
                .map(|s| s.split(' ').next().unwrap().parse::<i16>().unwrap())
                .sum();
            bolts.push(20_000 - hp(&w, id) - staff);
        }
    }
    assert!(
        (30..=100).contains(&bolts.len()),
        "{} in 600 rounds",
        bolts.len()
    );
    assert!(bolts.iter().all(|d| (16..=32).contains(d)), "{bolts:?}");
    let mean = f64::from(bolts.iter().sum::<i16>()) / bolts.len() as f64;
    assert!((21.0..27.0).contains(&mean), "{mean}");
    lua::stop();
}

fn session_hp(w: &mut World, id: SessionId, hp: i16) {
    w.session_mut(id).unwrap().character.as_mut().unwrap().hp = hp;
}

#[test]
fn the_rest_of_the_maze_spawns_its_own_monsters_two_at_most() {
    let mut w = maze();
    let mut seen = BTreeSet::new();
    let id = player(&mut w, "Ayla", GATE);
    for nth in 0..40 {
        let key = plain_room(&w, nth);
        put(&mut w, id, key);
        for _ in 0..30 {
            silvermere_engine::monsters::spawn_pass::generate_monsters_near_users(&mut w);
        }
        let here: Vec<_> = monsters(&w, key)
            .into_iter()
            .map(|m| name_of(&w, m))
            .collect();
        assert!(here.len() <= 2, "{here:?}");
        seen.extend(here);
    }
    assert_eq!(
        seen,
        ["goblin huntsman", "goblin rustler", "scarecrow"]
            .map(String::from)
            .into()
    );
    lua::stop();
}

// ---- the scarecrow ----

fn heal_all(w: &mut World, all: &[ActiveMonsterId]) {
    for &m in all {
        if let Some(a) = w.active_monsters.peek_mut(m) {
            (a.hp, a.maxhp) = (20_000, 20_000);
        }
    }
}

fn scarecrows(w: &World, key: RoomKey) -> Vec<ActiveMonsterId> {
    let mut v = monsters(w, key);
    v.retain(|&m| name_of(w, m) == "scarecrow");
    v
}

fn remove(w: &mut World, key: RoomKey, m: ActiveMonsterId) {
    for slot in w.room_state.get_mut(&key).unwrap().monsters.iter_mut() {
        if *slot == m {
            *slot = ActiveMonsterId(0);
        }
    }
    silvermere_engine::monsters::active::delete_active_record(w, m);
}

#[test]
fn a_scarecrow_is_a_pile_of_hit_points_that_drops_nothing() {
    let w = maze();
    let k = kind(&w, "scarecrow");
    assert_eq!((k.maxhp, k.ac, k.dr), (200, 10, 0));
    assert_eq!(i64::from(k.exp) * k.level as i64, 450);
    assert_eq!((k.cash, k.undead), (Default::default(), 0));
    assert!(k.items.iter().all(|i| i.item.0 == 0));
    assert!(k.abilities.iter().any(|a| a.0 == Ability::NonLiving));
    lua::stop();
}

#[test]
fn a_quarter_of_its_hits_are_criticals_and_no_other_monsters_are() {
    let mut w = maze();
    let here = plain_room(&w, 3);
    let id = player(&mut w, "Ayla", here);
    let scarecrow = put_monster(&mut w, here, "scarecrow");
    let rustler = put_monster(&mut w, here, "goblin rustler");
    let mut hits: BTreeMap<&str, (u32, u32, i32)> = BTreeMap::new();
    for (who, m, max) in [("scarecrow", scarecrow, 10), ("rustler", rustler, 20)] {
        for _ in 0..800 {
            session_hp(&mut w, id, 20_000);
            lines(&mut w, id);
            // only the monsters' blows: the scripts' round isn't run
            w.active_monsters.peek_mut(scarecrow).unwrap().energy = 0;
            w.active_monsters.peek_mut(rustler).unwrap().energy = 0;
            w.active_monsters.peek_mut(m).unwrap().energy = 1000;
            do_monster_combat(&mut w);
            for line in lines(&mut w, id) {
                let Some(n) = line
                    .split(" for ")
                    .nth(1)
                    .and_then(|t| t.split(' ').next()?.parse::<i32>().ok())
                else {
                    continue;
                };
                let e = hits.entry(who).or_default();
                e.0 += 1;
                e.1 += u32::from(n > max);
                e.2 = e.2.max(n);
            }
        }
    }
    let (n, crits, most) = hits["scarecrow"];
    let share = f64::from(crits) / f64::from(n);
    assert!((0.19..0.31).contains(&share), "{hits:?}");
    assert!((35..=40).contains(&most), "{hits:?}");
    assert_eq!(hits["rustler"].1, 0, "{hits:?}");
    lua::stop();
}

#[test]
fn a_fight_draws_one_scarecrow_about_five_rounds_in_a_hundred() {
    let mut w = maze();
    let here = plain_room(&w, 3);
    let id = player(&mut w, "Ayla", here);
    let foes = [
        put_monster(&mut w, here, "goblin rustler"),
        put_monster(&mut w, here, "goblin huntsman"),
    ];
    let mut came = 0;
    for _ in 0..2_000 {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &foes);
        lines(&mut w, id);
        round(&mut w, &foes);
        let s = scarecrows(&w, here);
        assert!(s.len() <= 1);
        if let Some(&s) = s.first() {
            came += 1;
            let said = lines(&mut w, id).join(" ");
            assert!(
                said.contains("The corn rustles, and a")
                    && said.contains("scarecrow lurches out of it!"),
                "{said}"
            );
            assert!(!is_owned(&w, s), "it's nobody's");
            // while it's here no other comes
            for _ in 0..40 {
                session_hp(&mut w, id, 20_000);
                heal_all(&mut w, &[foes[0], foes[1], s]);
                round(&mut w, &foes);
            }
            assert_eq!(scarecrows(&w, here), [s]);
            remove(&mut w, here, s);
        }
    }
    assert!((70..=130).contains(&came), "{came} in 2000 rounds");
    lua::stop();
}

#[test]
fn it_pays_and_fights_as_any_wild_monster() {
    let mut w = maze();
    let here = plain_room(&w, 3);
    let id = player(&mut w, "Ayla", here);
    let foe = put_monster(&mut w, here, "goblin rustler");
    let mut s = Vec::new();
    while s.is_empty() {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &[foe]);
        round(&mut w, &[foe]);
        s = scarecrows(&w, here);
    }
    remove(&mut w, here, foe);
    session_hp(&mut w, id, 20_000);
    for _ in 0..10 {
        round(&mut w, &s);
    }
    assert!(hp(&w, id) < 20_000, "it goes for her");
    let natural = put_monster(&mut w, here, "scarecrow");
    let pays = |w: &World, m| w.active_monsters.peek(m).unwrap().exp;
    assert_eq!(pays(&w, s[0]), pays(&w, natural));
    assert!(pays(&w, natural) > 0);
    lua::stop();
}

#[test]
fn one_from_the_next_room_walks_in() {
    let mut w = maze();
    let here = plain_room(&w, 3);
    let next = joins(&w);
    let (x, y) = (0..SIZE)
        .flat_map(|x| (0..SIZE).map(move |y| (x, y)))
        .find(|&(x, y)| cell(x, y) == here)
        .unwrap();
    let (nx, ny) = next[&(x, y)][0];
    let id = player(&mut w, "Ayla", here);
    let foe = put_monster(&mut w, here, "goblin rustler");
    let there = put_monster(&mut w, cell(nx, ny), "scarecrow");
    for _ in 0..500 {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &[foe]);
        round(&mut w, &[foe]);
        if !scarecrows(&w, here).is_empty() {
            break;
        }
    }
    assert_eq!(scarecrows(&w, here), [there]);
    assert!(scarecrows(&w, cell(nx, ny)).is_empty());
    lua::stop();
}

#[test]
fn none_joins_a_fight_in_the_lane() {
    let mut w = maze();
    let here = cell(7, 0);
    let id = player(&mut w, "Ayla", here);
    let foe = put_monster(&mut w, here, "goblin rustler");
    for _ in 0..400 {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &[foe]);
        round(&mut w, &[foe]);
        assert!(scarecrows(&w, here).is_empty());
    }
    lua::stop();
}

#[test]
fn it_goes_for_a_goblin_a_quarter_of_the_rounds_and_nobody_is_paid() {
    let mut w = maze();
    let here = plain_room(&w, 3);
    let id = player(&mut w, "Ayla", here);
    let foe = put_monster(&mut w, here, "goblin rustler");
    let s = put_monster(&mut w, here, "scarecrow");
    let (mut at_goblin, mut back) = (0, 0);
    for _ in 0..1_000 {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &[foe, s]);
        end_round(&mut w);
        if let Some(t) = target_of(&w, s) {
            assert_eq!(t, foe);
            at_goblin += 1;
        }
        if let Some(t) = target_of(&w, foe) {
            assert_eq!(t, s);
            assert_eq!(target_of(&w, s), Some(foe), "only the one it's hitting");
            back += 1;
        }
    }
    assert!((200..=300).contains(&at_goblin), "{at_goblin}");
    assert!((85..=165).contains(&back), "{back}");
    // to the death, either way, with her watching: she gets nothing
    let exp = w.session(id).unwrap().player().unwrap().exp;
    for _ in 0..4_000 {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &[s]);
        if let Some(a) = w.active_monsters.peek_mut(foe) {
            a.hp = a.hp.min(1);
        }
        round(&mut w, &[s]);
        if !monsters(&w, here).contains(&foe) {
            break;
        }
    }
    assert!(!monsters(&w, here).contains(&foe), "it did for the goblin");
    assert_eq!(w.session(id).unwrap().player().unwrap().exp, exp);
    let foe = put_monster(&mut w, here, "goblin rustler");
    for _ in 0..4_000 {
        session_hp(&mut w, id, 20_000);
        heal_all(&mut w, &[foe]);
        if let Some(a) = w.active_monsters.peek_mut(s) {
            a.hp = a.hp.min(1);
        }
        round(&mut w, &[foe, s]);
        if !monsters(&w, here).contains(&s) {
            break;
        }
    }
    assert!(!monsters(&w, here).contains(&s), "the goblin did for it");
    assert_eq!(w.session(id).unwrap().player().unwrap().exp, exp);
    lua::stop();
}
