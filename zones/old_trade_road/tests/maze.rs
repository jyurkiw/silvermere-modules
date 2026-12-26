//! The corn maze (old_trade_road/maze): how it's grown, laid out from the pack's tables, and
//! grown again; `sys otr`; and characters who logged off inside.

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
use silvermere_types::ids::{AccountId, ActiveMonsterId, ItemNo, RoomKey};
use silvermere_types::records::KnownMonster;

pub const SIZE: i32 = 20;

/// What a player has read since the last time, a line each, without colours or prompts.
fn lines(w: &mut World, id: SessionId) -> Vec<String> {
    let palette = silvermere_engine::tell::palette_of(w, id);
    let out = &mut w.session_mut(id).unwrap().output;
    let raw = String::from_utf8_lossy(&out.render(palette, b"")).into_owned();
    out.clear();
    let mut parts = raw.split('\u{1b}');
    let mut text = parts.next().unwrap_or("").to_owned();
    for part in parts {
        // an escape ends at its first letter
        text.push_str(
            part.trim_start_matches(|c: char| !c.is_ascii_alphabetic())
                .get(1..)
                .unwrap_or(""),
        );
    }
    // the game writes a direction as "n", a backspace and "north"
    let text = text.chars().fold(String::new(), |mut out, c| {
        match c {
            '\u{8}' => drop(out.pop()),
            c => out.push(c),
        }
        out
    });
    text.split("\r\n")
        .map(|l| l.trim().to_owned())
        .filter(|l| !l.is_empty())
        .collect()
}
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
                .filter(|e| {
                    // the heart's door is a way like another, once it's open
                    use silvermere_types::enums::ExitType::{Door, Normal};
                    matches!(e.kind, Normal | Door)
                })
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

pub fn sysop(w: &mut World) -> SessionId {
    let id = enter(w, "Tyrone", GATE.room.0, MessageLevel::Low);
    w.session_mut(id).unwrap().flags.sysop = true;
    lines(w, id);
    id
}

/// Types a line and gives what's read back.
pub fn say(w: &mut World, id: SessionId, line: &str) -> String {
    lines(w, id);
    // SEARCH and others make her wait
    crate::casting::plr(w, id).delay = 0;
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
local hearts, empty_ends = {}, 0
for seed = 1, 300 do
  local m = grow.maze(seed)
  assert(m, 'seed ' .. seed .. ' gives a maze')
  assert(grow.check(m))
  local main, camps, sections, warlocks = {}, 0, {}, 0
  local at, doors = {}, {}
  for _, r in ipairs(m.rooms) do at[grow.cell(r.x, r.y)] = r end
  for _, e in pairs(grow.ENTRANCE) do doors[grow.cell(e[1], e[2])] = true end
  for _, r in ipairs(m.rooms) do
    if r.camp == 0 and r.kind == 'branch' and #r.exits == 1 then empty_ends = empty_ends + 1 end
    if r.kind ~= 'branch' then main[r.section] = (main[r.section] or 0) + 1 end
    if r.camp > 0 then
      camps = camps + 1
      sections[r.section] = (sections[r.section] or 0) + 1
      assert(r.kind == 'branch' or r.kind == 'main', 'never in a centre')
      for way in r.exits:gmatch('%a') do
        local b = at[grow.cell(r.x + grow.STEP[way][1], r.y + grow.STEP[way][2])]
        assert(b.camp == 0 and b.kind ~= 'heart' and b.kind ~= 'centre', 'none beside another, or a centre')
        assert(not doors[grow.cell(b.x, b.y)], 'nor beside a way in')
      end
      assert(not doors[grow.cell(r.x, r.y)], 'nor in one')
      if r.camp == 2 then warlocks = warlocks + 1 end
    end
  end
  for _, q in ipairs(grow.SECTIONS) do
    assert(main[q] >= 24 and main[q] <= 40, 'a main path is 24 to 40 rooms')
    assert(sections[q] >= 6 and sections[q] <= 8, 'six to eight camps a section')
  end
  assert(camps >= 27 and camps <= 30, '27 to 30 camps')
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
assert(empty_ends < 300, 'the dead ends come first: ' .. empty_ends)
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
-- one from when a maze had 9 camps at most
broken(function(m)
  local left = 9
  for _, r in ipairs(m.rooms) do
    if r.camp > 0 then left = left - 1 end
    if left < 0 then r.camp = 0 end
  end
end)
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

// a maze from before pack 0.25.0, which had 9 camps at most
#[test]
fn a_maze_with_too_few_camps_gives_way_at_the_next_start() {
    let mut w = world();
    tick(&mut w);
    let mut old = world();
    for name in ["maze", "maze_rooms", "maze_secrets", "maze_starts"] {
        let from = w.pack_stores.get("old_trade_road", name).unwrap();
        let camp = from.def.columns.iter().position(|c| c.name == "camp");
        let mut left = 9;
        let to = old.pack_stores.get_mut("old_trade_road", name).unwrap();
        for (_, row) in from.rows(None) {
            let mut row = row.clone();
            if let Some(i) = camp
                && row[i] != Cell::Int(0)
            {
                if left == 0 {
                    row[i] = Cell::Int(0);
                } else {
                    left -= 1;
                }
            }
            to.load(None, row);
        }
    }
    let few = |w: &World| camps(w, true).len() + camps(w, false).len();
    assert_eq!(few(&old), 9);
    let mut w = restart(old);
    assert_eq!(rows(&w, "maze").len(), 1, "the old one is gone");
    let (now, _) = maze_in(&w, "now").unwrap();
    assert_eq!((int(&now, "id"), starts(&w, "present").as_str()), (2, "1"));
    assert!((27..=30).contains(&few(&w)));
    // and the new one stays
    w = restart(w);
    assert_eq!(int(&maze_in(&w, "now").unwrap().0, "id"), 2);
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
    let places: [fn() -> RoomKey; 3] = [|| cell(1, 1), || cell(5, 0), pit];
    for place in places {
        let mut w = world();
        tick(&mut w);
        let inside = place();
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
        .find(|m| {
            let his = m.name == "goblin war-shaman";
            m.name == name && (his || m.montype == MonsterType::Group30)
        })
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
        .filter(|r| r["kind"] == "main" && r["camp"] == "0")
        .nth(nth)
        .unwrap();
    cell(int(r, "x"), int(r, "y"))
}

/// One of the maze's monsters made in a room, whatever the room's own rules.
pub fn put_monster(w: &mut World, key: RoomKey, name: &str) -> ActiveMonsterId {
    let number = kind(w, name).number;
    // never a number again: a dead one's goes back to the game, which may give it to another
    thread_local!(static NEXT: std::cell::Cell<u16> = const { std::cell::Cell::new(700) });
    let n = NEXT.replace(NEXT.get() + 1);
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
            m.name.starts_with("goblin ") || ["scarecrow", "murder of crows"].contains(&&*m.name),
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
    say(&mut w, id, "break");
    let _ = huntsman;
    // and for a spell
    {
        use silvermere_types::enums::Magery;
        let mmis = silvermere_types::ids::SpellNo(1);
        w.spells.get_mut(&mmis).unwrap().magery = Magery::Mage;
        let class = crate::casting::plr(&mut w, id).class;
        let class = w.classes.get_mut(&class).unwrap();
        (class.magery, class.magelvl) = (Magery::Mage, 3);
        let p = crate::casting::plr(&mut w, id);
        p.level = 12;
        p.settings |= silvermere_types::flags::PlayerSettings::CANCAST;
        (p.mana, p.maxmana, p.spellcast, p.nspellslots) = (50, 50, 200, 100);
        p.spellbook = vec![silvermere_types::ids::SpellNo(0); 100];
        p.spellbook[0] = mmis;
    }
    let guard = put_monster(&mut w, here, "goblin tribesman");
    let said = say(&mut w, id, "mmis warlock");
    assert_eq!(target(&w), Some(AutoTarget::Monster(guard)), "{said}");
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
        // a scarecrow may join in: its blows aren't the bolt's
        if said.contains("lightning bolt on you") && !said.contains("scarecrow") {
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
        [
            "goblin huntsman",
            "goblin rustler",
            "murder of crows",
            "scarecrow"
        ]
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

// ---- the Bull ----

/// A medium tick three seconds after the last.
fn later(w: &mut World) {
    w.wall += 3;
    tick(w);
}

/// The Bull and the room he's in.
fn bull(w: &World) -> (ActiveMonsterId, RoomKey) {
    find_bull(w).expect("the Bull is in the maze")
}

fn find_bull(w: &World) -> Option<(ActiveMonsterId, RoomKey)> {
    let mut found = Vec::new();
    for x in 0..SIZE {
        for y in 0..SIZE {
            for m in monsters(w, cell(x, y)) {
                if name_of(w, m) == "Bull" {
                    found.push((m, cell(x, y)));
                }
            }
        }
    }
    assert!(found.len() <= 1, "there's one of him");
    found.pop()
}

/// The section of each room of the maze, but the heart's.
fn sections(w: &World) -> BTreeMap<RoomKey, String> {
    let (_, rooms) = maze_in(w, "now").unwrap();
    rooms
        .iter()
        .filter(|r| r["kind"] != "heart")
        .map(|r| (cell(int(r, "x"), int(r, "y")), r["section"].clone()))
        .collect()
}

fn neighbours(a: &str, b: &str) -> bool {
    a != b
        && !matches!(
            (a, b),
            ("NW", "SE") | ("SE", "NW") | ("NE", "SW") | ("SW", "NE")
        )
}

/// A maze with the Bull in it, and Ayla standing beside him.
pub fn bullring() -> (World, SessionId, ActiveMonsterId) {
    let mut w = maze();
    later(&mut w);
    let (m, key) = bull(&w);
    let id = player(&mut w, "Ayla", key);
    // a camp he happens to stand in
    clear(&mut w, key);
    (w, id, m)
}

/// Rounds of him and her until he staggers off, she and he both kept alive. How many it took.
pub fn fight(w: &mut World, id: SessionId, m: ActiveMonsterId) -> u32 {
    lines(w, id);
    for n in 1..100 {
        session_hp(w, id, 20_000);
        round(w, &[m]);
        clear(w, at(w, id));
        for s in scarecrows(w, at(w, id)) {
            remove(w, at(w, id), s);
        }
        if lines(w, id)
            .join(" ")
            .contains("staggers off through the corn")
        {
            return n;
        }
    }
    panic!("he never staggered off");
}

#[test]
fn he_wanders_one_section_and_never_the_heart_or_the_lane() {
    let mut w = maze();
    later(&mut w);
    let sections = sections(&w);
    let (m, start) = bull(&w);
    let (mut last, mut steps) = (start, 0);
    let mut seen = BTreeSet::new();
    // under five minutes, so he doesn't move house
    for _ in 0..95 {
        later(&mut w);
        let (again, now) = bull(&w);
        assert_eq!(again, m);
        assert_eq!(sections.get(&now), sections.get(&start), "his own section");
        steps += u32::from(now != last);
        seen.insert(now);
        last = now;
    }
    assert!((30..=65).contains(&steps), "{steps} steps in 95 ticks");
    assert!(seen.len() > 3);
    lua::stop();
}

#[test]
fn every_five_to_ten_minutes_he_moves_to_a_section_beside_his() {
    let mut w = maze();
    later(&mut w);
    let sections = sections(&w);
    let mut here = sections[&bull(&w).1].clone();
    let mut since = w.wall;
    let mut moves = 0;
    let mut visited = BTreeSet::new();
    // three hours
    for _ in 0..3_600 {
        later(&mut w);
        let (_, key) = bull(&w);
        let now = sections.get(&key).expect("never the heart or the lane");
        if *now != here {
            assert!(neighbours(now, &here), "{here} to {now}");
            assert!(w.wall - since >= 5 * 60 - 200, "{} seconds", w.wall - since);
            since = w.wall;
            here = now.clone();
            visited.insert(here.clone());
            moves += 1;
        }
    }
    // each stay is 5 to 10 minutes and then the walk
    assert!((14..=36).contains(&moves), "{moves} moves in three hours");
    assert_eq!(visited.len(), 4);
    lua::stop();
}

/// Whether he's staggering off, as a sysop is told.
pub fn staggering(w: &mut World, ops: SessionId) -> bool {
    let map = say(w, ops, "sys otr corn-maze");
    assert!(map.contains("B the Bull is at"), "{map}");
    map.contains(", staggering to ")
}

/// Ticks until he's where he was going, with nobody near him. How many.
fn let_him_go(w: &mut World, id: SessionId, ops: SessionId) -> u32 {
    put(w, id, GATE);
    let mut ticks = 0;
    while staggering(w, ops) {
        later(w);
        ticks += 1;
        assert!(ticks < 200, "he never arrives");
    }
    ticks
}

#[test]
fn he_stands_five_to_nine_rounds_and_staggers_to_a_section_beside_his() {
    let (mut w, id, m) = bullring();
    let ops = sysop(&mut w);
    let sections = sections(&w);
    let mut took = BTreeMap::new();
    let mut walks = Vec::new();
    for _ in 0..80 {
        let from = bull(&w).1;
        put(&mut w, id, from);
        clear(&mut w, from);
        *took.entry(fight(&mut w, id, m)).or_insert(0) += 1;
        assert_eq!(bull(&w).1, from, "he stands while he fights");
        walks.push(let_him_go(&mut w, id, ops));
        let to = bull(&w).1;
        assert!(neighbours(&sections[&to], &sections[&from]));
        let map = say(&mut w, ops, "sys otr corn-maze");
        assert!(map.contains("is active for"), "his way opens one: {map}");
    }
    assert_eq!(
        took.keys().copied().collect::<Vec<_>>(),
        [5, 6, 7, 8, 9],
        "{took:?}"
    );
    walks.sort_unstable();
    eprintln!("walks: {} in the middle, {} at most", walks[40], walks[79]);
    lua::stop();
}

#[test]
fn staggering_he_hits_nobody_and_nothing_stops_him() {
    let (mut w, id, m) = bullring();
    let ops = sysop(&mut w);
    fight(&mut w, id, m);
    let mut last = bull(&w).1;
    while staggering(&mut w, ops) {
        later(&mut w);
        let key = bull(&w).1;
        assert_ne!(key, last, "a step every tick, hit or not");
        last = key;
        if !staggering(&mut w, ops) {
            break;
        }
        // she's there before him with a goblin, who does hit him
        put(&mut w, id, key);
        clear(&mut w, key);
        let g = put_monster(&mut w, key, "goblin rustler");
        let whole = w.active_monsters.peek(g).unwrap().hp;
        for _ in 0..3 {
            heal_all(&mut w, &[m]);
            session_hp(&mut w, id, 20_000);
            lines(&mut w, id);
            round(&mut w, &[m, g]);
            assert_eq!(target_of(&w, m), None);
            // a fight may bring a scarecrow, which goes for goblins too: its blows aren't his
            for s in scarecrows(&w, key) {
                remove(&mut w, key, s);
                w.active_monsters.peek_mut(g).unwrap().hp = whole;
            }
            let said = lines(&mut w, id).join(" ");
            assert!(
                !said.contains("Bull gores") && !said.contains("Bull tramples"),
                "{said}"
            );
        }
        assert_eq!(w.active_monsters.peek(g).unwrap().hp, whole);
        clear(&mut w, key);
    }
    lua::stop();
}

#[test]
fn walking_out_and_in_again_doesnt_start_his_count_over() {
    let (mut w, id, m) = bullring();
    let from = bull(&w).1;
    let mut rounds = 0;
    'fight: loop {
        // two rounds, and out for longer than he stands waiting
        for _ in 0..2 {
            session_hp(&mut w, id, 20_000);
            lines(&mut w, id);
            round(&mut w, &[m]);
            clear(&mut w, from);
            rounds += 1;
            assert!(rounds <= 9, "nine at most, in and out or not");
            if lines(&mut w, id).join(" ").contains("staggers off") {
                break 'fight;
            }
        }
        put(&mut w, id, GATE);
        for _ in 0..4 {
            round(&mut w, &[m]);
        }
        let key = bull(&w).1;
        put(&mut w, id, key);
    }
    assert!(rounds >= 5);
    lua::stop();
}

#[test]
fn the_rounds_he_stands_are_the_packs_setting() {
    let (mut w, ..) = bullring();
    lua::stop();
    let setup = w.script_setup.take().unwrap();
    let mut setup = std::sync::Arc::try_unwrap(setup).unwrap_or_else(|s| (*s).clone());
    for (file, text) in &mut setup.sources {
        if file == "packs/old_trade_road/pack.toml" {
            *text = text
                .replace("bull_rounds_min = 5", "bull_rounds_min = 2")
                .replace("bull_rounds_max = 9", "bull_rounds_max = 2");
        }
    }
    w.script_setup = Some(std::sync::Arc::new(setup));
    lua::start(&mut w).expect("loads with other settings");
    later(&mut w);
    let (m, key) = bull(&w);
    let id = w.session_ids().into_iter().next().unwrap();
    put(&mut w, id, key);
    clear(&mut w, key);
    assert_eq!(fight(&mut w, id, m), 2);
    lua::stop();
}

// Tricks worth knowing (design/corn_maze.md, section 7): lead goblins to him.
#[test]
fn he_goes_for_goblins_first_and_they_wear_him_down() {
    let (mut w, id, m) = bullring();
    let key = bull(&w).1;
    let g = put_monster(&mut w, key, "goblin huntsman");
    end_round(&mut w);
    for _ in 0..4 {
        heal_all(&mut w, &[g]);
        session_hp(&mut w, id, 20_000);
        assert_eq!(target_of(&w, m), Some(g));
        round(&mut w, &[m]);
        let said = lines(&mut w, id).join(" ");
        assert!(
            !said.contains("Bull gores you") && !said.contains("Bull tramples you"),
            "{said}"
        );
    }
    lua::stop();
}

#[test]
fn a_goblin_that_kills_him_costs_everyone_his_experience_and_he_is_back_in_eight_hours() {
    let (mut w, id, m) = bullring();
    let key = bull(&w).1;
    let g = put_monster(&mut w, key, "goblin rustler");
    say(&mut w, id, "attack bull");
    let exp = w.session(id).unwrap().player().unwrap().exp;
    let died = w.wall;
    for _ in 0..500 {
        heal_all(&mut w, &[g]);
        session_hp(&mut w, id, 20_000);
        let Some(a) = w.active_monsters.peek_mut(m) else {
            break;
        };
        a.hp = 1;
        round(&mut w, &[g]);
    }
    assert!(find_bull(&w).is_none(), "the goblin did for him");
    assert_eq!(w.session(id).unwrap().player().unwrap().exp, exp);
    // not a minute before seven hours, a restart or not
    let mut back = None;
    for minute in 1..=9 * 60 + 5 {
        w.wall = died + minute * 60;
        tick(&mut w);
        if minute == 200 {
            lua::stop();
            lua::start(&mut w).expect("the scripts load again");
        }
        if find_bull(&w).is_some() {
            back = Some(minute);
            break;
        }
    }
    let back = back.expect("back by nine hours");
    assert!((7 * 60..=9 * 60 + 1).contains(&back), "{back} minutes");
    lua::stop();
}

#[test]
fn a_restart_finds_him_where_he_was_and_a_new_maze_puts_him_on_a_path() {
    let mut w = maze();
    later(&mut w);
    let (m, key) = bull(&w);
    // the scripts again: he's known
    lua::stop();
    lua::start(&mut w).expect("the scripts load again");
    tick(&mut w);
    assert_eq!(bull(&w).0, m);
    // and in what's now a wall of corn he's taken out, and there's one on a path again
    let wall = (1..SIZE - 1)
        .flat_map(|x| (1..SIZE - 1).map(move |y| cell(x, y)))
        .find(|&k| w.room(k).unwrap().maxmonsters == 0)
        .unwrap();
    let now = bull(&w).1;
    place(&mut w, m, wall);
    assert_ne!(now, wall);
    lua::stop();
    lua::start(&mut w).expect("the scripts load again");
    tick(&mut w);
    later(&mut w);
    assert!(sections(&w).contains_key(&bull(&w).1));
    assert!(monsters(&w, wall).is_empty());
    let _ = key;
    lua::stop();
}

// ---- the secret paths ----

/// Both sides of each secret path: the room, and the direction as SEARCH takes it.
fn secret_sides(w: &World) -> Vec<[(RoomKey, &'static str); 2]> {
    rows(w, "maze_secrets")
        .iter()
        .map(|r| {
            let (x, y) = xy(r);
            if r["direction"] == "n" {
                [(cell(x, y), "north"), (cell(x, y + 1), "south")]
            } else {
                [(cell(x, y), "east"), (cell(x + 1, y), "west")]
            }
        })
        .collect()
}

#[test]
fn nobody_finds_a_path_the_bull_hasnt_opened() {
    let mut w = maze();
    let id = player(&mut w, "Ayla", GATE);
    let (key, dir) = secret_sides(&w)[0][0];
    put(&mut w, id, key);
    clear(&mut w, key);
    // what a wall of corn tells her
    let wall = ["north", "south", "east", "west"]
        .into_iter()
        .find(|d| {
            let r = w.room(key).unwrap();
            let i = ["north", "south", "east", "west"]
                .iter()
                .position(|x| x == d)
                .unwrap();
            r.exits[i].target.0 == 0
        })
        .expect("a room with a wall");
    let nothing = say(&mut w, id, &format!("search {wall}"));
    let no_way = say(&mut w, id, wall);
    assert!(
        !nothing.is_empty() && !no_way.is_empty(),
        "{nothing:?} {no_way:?} {wall}"
    );
    for _ in 0..1_000 {
        assert_eq!(
            say(&mut w, id, &format!("search {dir}")),
            nothing.replace(wall, dir)
        );
    }
    assert_eq!(say(&mut w, id, dir), no_way);
    assert_eq!(at(&w, id), key);
    let look = say(&mut w, id, "look");
    assert!(!look.contains("secret"), "{look}");
    lua::stop();
}

#[test]
fn a_path_he_took_can_be_found_for_half_an_hour_on_each_side() {
    let (mut w, id, m) = bullring();
    let ops = sysop(&mut w);
    let sides = secret_sides(&w);
    fight(&mut w, id, m);
    // the one he goes through: from one of its rooms to the other in one tick
    let mut taken = None;
    let mut last = bull(&w).1;
    put(&mut w, id, GATE);
    while staggering(&mut w, ops) {
        later(&mut w);
        let key = bull(&w).1;
        if let Some(s) = sides
            .iter()
            .find(|s| [(s[0].0, s[1].0), (s[1].0, s[0].0)].contains(&(last, key)))
        {
            taken = Some((*s, w.wall));
        }
        last = key;
    }
    let ([(a, there), (b, back)], opened) = taken.expect("a secret path is on his way");
    assert!(say(&mut w, ops, "sys otr corn-maze").contains("is active for"));
    // out of the Bull's way
    w.wall = opened + 60;
    put(&mut w, id, a);
    clear(&mut w, a);
    let mut searches = 0;
    while !move_there(&mut w, id, there, b) {
        clear(&mut w, a);
        say(&mut w, id, &format!("search {there}"));
        searches += 1;
        assert!(
            searches < 500,
            "{there} {back} {:?}",
            [
                say(&mut w, id, "look"),
                say(&mut w, id, &format!("search {there}")),
                say(&mut w, id, there)
            ]
        );
    }
    // the other side is still hidden from her
    assert!(!move_there(&mut w, id, back, a));
    let mut searches = 0;
    while !move_there(&mut w, id, back, a) {
        clear(&mut w, b);
        say(&mut w, id, &format!("search {back}"));
        searches += 1;
        assert!(
            searches < 500,
            "{there} {back} {:?}",
            [
                say(&mut w, id, "look"),
                say(&mut w, id, &format!("search {there}")),
                say(&mut w, id, there)
            ]
        );
    }
    // no goblin goes through, found or not
    let g = put_monster(&mut w, a, "goblin rustler");
    let dir = match there {
        "north" => silvermere_types::enums::Direction::North,
        _ => silvermere_types::enums::Direction::East,
    };
    for _ in 0..20 {
        silvermere_engine::monsters::move_monster::move_monster(&mut w, g, dir, None, false);
        rooms::run_queued(&mut w);
        assert!(monsters(&w, a).contains(&g));
    }
    remove(&mut w, a, g);
    // and half an hour after he used it, it's gone, though it was found
    w.wall = opened + 30 * 60 - 1;
    assert!(move_there(&mut w, id, there, b));
    assert!(move_there(&mut w, id, back, a));
    w.wall = opened + 30 * 60;
    assert!(!move_there(&mut w, id, there, b));
    lua::stop();
}

/// Walks a way, and whether that took her to `to`.
fn move_there(w: &mut World, id: SessionId, dir: &str, to: RoomKey) -> bool {
    let n = match dir {
        "up" => 8,
        "down" => 9,
        _ => ["north", "south", "east", "west"]
            .iter()
            .position(|d| *d == dir)
            .unwrap(),
    };
    move_user(w, id, n as i16, 0);
    rooms::run_queued(w);
    at(w, id) == to
}

// ---- the heart ----

/// The heart, the room before its door, and the way in.
fn heart(w: &World) -> (RoomKey, RoomKey, &'static str) {
    let (_, rooms) = maze_in(w, "now").unwrap();
    let r = rooms.iter().find(|r| r["kind"] == "heart").unwrap();
    let (x, y) = xy(r);
    let (before, way) = match r["exits"].as_str() {
        "n" => ((x, y + 1), "south"),
        "s" => ((x, y - 1), "north"),
        "e" => ((x + 1, y), "west"),
        "w" => ((x - 1, y), "east"),
        other => panic!("one way out: {other}"),
    };
    (cell(x, y), cell(before.0, before.1), way)
}

/// Down the ladder from the heart.
fn pit() -> RoomKey {
    named("olgam_cornfield_pit")
}

fn back(way: &str) -> &'static str {
    match way {
        "south" => "north",
        "north" => "south",
        "west" => "east",
        _ => "west",
    }
}

fn item(w: &World, name: &str) -> ItemNo {
    w.items.values().find(|i| i.name == name).unwrap().number
}

/// The athame in her hand, on a key ring with room for it.
fn give(w: &mut World, id: SessionId, name: &str) {
    let n = item(w, name);
    let p = crate::casting::plr(w, id);
    (p.maxwgt, p.nkeyslots) = (20_000, 5);
    assert!(silvermere_engine::items::inventory::add_item_to_inventory(
        w, id, n, -2
    ));
    assert!(has(w, id, name) > 0);
}

fn has(w: &World, id: SessionId, name: &str) -> usize {
    let n = item(w, name);
    let p = w.session(id).unwrap().player().unwrap();
    p.keys.iter().filter(|i| **i == n).count()
}

fn on_the_floor(w: &World, key: RoomKey, name: &str) -> usize {
    let n = item(w, name);
    w.room_state[&key]
        .items
        .iter()
        .filter(|i| i.item == n)
        .count()
}

/// Ayla before the door, with nobody else there.
fn at_the_door() -> (World, SessionId, RoomKey, RoomKey, &'static str) {
    let mut w = maze();
    let (heart, before, way) = heart(&w);
    let id = player(&mut w, "Ayla", before);
    clear(&mut w, before);
    (w, id, heart, before, way)
}

#[test]
fn only_the_athame_opens_the_heart_and_it_is_used_up() {
    let (mut w, id, heart, before, way) = at_the_door();
    let look = w.room(before).unwrap().desc.join(" ");
    assert!(look.contains("door of living thorns"), "{look}");
    assert_eq!(w.room(heart).unwrap().name, NAME);
    assert!(!move_there(&mut w, id, way, heart));
    let said = say(&mut w, id, &format!("picklock {way}"));
    assert!(said.contains("only thorns"), "{said}");
    let said = say(&mut w, id, &format!("bash {way}"));
    assert!(said.contains("they throw you back"), "{said}");
    say(&mut w, id, &format!("open {way}"));
    assert!(!move_there(&mut w, id, way, heart));

    give(&mut w, id, "goblin athame");
    let said = say(&mut w, id, &format!("use athame {way}"));
    rooms::run_queued(&mut w);
    assert_eq!(has(&w, id, "goblin athame"), 0, "{said}");
    say(&mut w, id, &format!("open {way}"));
    assert!(move_there(&mut w, id, way, heart));
    assert!(monsters(&w, heart).is_empty(), "he's below");
    assert_eq!(names(&w, pit()), ["goblin war-shaman"]);
    assert!(move_there(&mut w, id, "down", pit()));
    assert!(move_there(&mut w, id, "up", heart));
    // out, and a friend goes in: it's open for the party
    assert!(move_there(&mut w, id, back(way), before));
    let bern = player(&mut w, "Bern", before);
    assert!(move_there(&mut w, bern, way, heart));
    // and after its time it's locked again, but never from the inside
    let i = ["north", "south", "east", "west"]
        .iter()
        .position(|d| *d == way)
        .unwrap();
    silvermere_engine::movement::timed_exits::revert_exit(&mut w, before, i as u8);
    assert!(!move_there(&mut w, id, way, heart));
    say(&mut w, id, &format!("open {way}"));
    assert!(!move_there(&mut w, id, way, heart));
    assert!(move_there(&mut w, bern, back(way), before));
    lua::stop();
}

#[test]
fn the_door_locks_itself_after_about_five_minutes() {
    let (mut w, id, _, before, way) = at_the_door();
    give(&mut w, id, "goblin athame");
    say(&mut w, id, &format!("use athame {way}"));
    let timed = w.scheduler.exits.iter().any(|c| c.room == before);
    assert!(timed, "queued to lock again");
    let i = ["north", "south", "east", "west"]
        .iter()
        .position(|d| *d == way)
        .unwrap();
    let steps = match w.room(before).unwrap().exits[i].params() {
        silvermere_types::records::ExitParams::Door(d) => d.open_steps,
        other => panic!("{other:?}"),
    };
    // a step is 300 fast ticks of a second
    assert_eq!(steps, 1);
    lua::stop();
}

/// The door opened by Ayla and she inside with him, both with hit points to spare.
fn with_the_shaman() -> (World, SessionId, RoomKey, ActiveMonsterId) {
    let (mut w, id, heart, _, way) = at_the_door();
    give(&mut w, id, "goblin athame");
    say(&mut w, id, &format!("use athame {way}"));
    rooms::run_queued(&mut w);
    say(&mut w, id, &format!("open {way}"));
    assert!(move_there(&mut w, id, way, heart));
    assert!(move_there(&mut w, id, "down", pit()));
    let m = monsters(&w, pit())[0];
    (w, id, pit(), m)
}

#[test]
fn the_goblin_war_shaman_calls_three_once_and_throws_poison_every_five_rounds() {
    let (mut w, id, heart, m) = with_the_shaman();
    let k = w.monsters[&w.active_monsters.peek(m).unwrap().knownnum].clone();
    assert_eq!((k.maxhp, k.ac, k.dr), (240, 30, 2));
    assert_eq!(i64::from(k.exp) * k.level as i64, 3000);
    let bern = player(&mut w, "Bern", heart);
    let mut bolts = Vec::new();
    for n in 0..60 {
        for p in [id, bern] {
            session_hp(&mut w, p, 20_000);
            lines(&mut w, p);
        }
        let all = monsters(&w, heart);
        heal_all(&mut w, &all);
        round(&mut w, &[m]);
        for p in [id, bern] {
            if lines(&mut w, p).join(" ").contains("poison bolt on you") {
                bolts.push((n, p));
            }
        }
    }
    assert_eq!(
        names(&w, heart),
        [
            "goblin huntsman",
            "goblin huntsman",
            "goblin rustler",
            "goblin war-shaman"
        ]
    );
    // resisted now and then, with nothing said to the one it was for
    assert!((7..=13).contains(&bolts.len()), "{bolts:?}");
    assert!(
        bolts.windows(2).all(|b| (b[1].0 - b[0].0) % 5 == 0),
        "{bolts:?}"
    );
    let who: BTreeSet<_> = bolts.iter().map(|b| b.1).collect();
    assert_eq!(who.len(), 2, "either of them");
    lua::stop();
}

#[test]
fn he_always_leaves_the_chest_and_each_athame_brings_another() {
    let (mut w, id, pit, m) = with_the_shaman();
    let (heart, before, way) = self::heart(&w);
    let key = |w: &mut World| {
        give(w, id, "goblin athame");
        let i = ["north", "south", "east", "west"]
            .iter()
            .position(|d| *d == way)
            .unwrap();
        silvermere_engine::movement::timed_exits::revert_exit(w, before, i as u8);
        say(w, id, &format!("use athame {way}"));
        rooms::run_queued(w);
        say(w, id, &format!("open {way}"));
    };
    kill(&mut w, m, id);
    assert_eq!(on_the_floor(&w, pit, "thorn-bound chest"), 1);
    assert!(monsters(&w, pit).is_empty());
    assert!(move_there(&mut w, id, "up", heart));
    assert!(move_there(&mut w, id, back(way), before));
    clear(&mut w, before);
    for chests in 2..=8 {
        key(&mut w);
        assert!(move_there(&mut w, id, way, heart));
        assert!(move_there(&mut w, id, "down", pit));
        assert_eq!(monsters(&w, pit).len(), 1);
        let m = monsters(&w, pit)[0];
        kill(&mut w, m, id);
        assert_eq!(on_the_floor(&w, pit, "thorn-bound chest"), chests);
        assert!(move_there(&mut w, id, "up", heart));
        assert!(move_there(&mut w, id, back(way), before));
    }
    // with somebody still in there he comes again too, but never a second one beside him
    let bern = player(&mut w, "Bern", pit);
    key(&mut w);
    assert_eq!(names(&w, pit), ["goblin war-shaman"]);
    key(&mut w);
    assert_eq!(names(&w, pit), ["goblin war-shaman"]);
    assert!(move_there(&mut w, bern, "up", heart));
    assert!(move_there(&mut w, bern, back(way), before));
    // one that nobody finished is gone when the door opens again, with his guards
    key(&mut w);
    assert!(move_there(&mut w, id, way, heart));
    assert!(move_there(&mut w, id, "down", pit));
    let old = monsters(&w, pit)[0];
    end_round(&mut w);
    round(&mut w, &[old]);
    assert_eq!(monsters(&w, pit).len(), 4);
    assert!(move_there(&mut w, id, "up", heart));
    assert!(move_there(&mut w, id, back(way), before));
    key(&mut w);
    assert_eq!(names(&w, pit), ["goblin war-shaman"]);
    lua::stop();
}

#[test]
fn the_bull_drops_the_athame_whoever_kills_him() {
    for by_goblin in [false, true] {
        let (mut w, id, m) = bullring();
        let key = bull(&w).1;
        if by_goblin {
            let g = put_monster(&mut w, key, "goblin rustler");
            for _ in 0..500 {
                heal_all(&mut w, &[g]);
                session_hp(&mut w, id, 20_000);
                let Some(a) = w.active_monsters.peek_mut(m) else {
                    break;
                };
                a.hp = 1;
                round(&mut w, &[g]);
            }
        } else {
            kill(&mut w, m, id);
        }
        assert!(find_bull(&w).is_none());
        assert_eq!(on_the_floor(&w, key, "goblin athame"), 1, "{by_goblin}");
        lua::stop();
    }
}

#[test]
fn nothing_spawns_in_the_heart_or_the_pit() {
    let (mut w, _, heart, ..) = at_the_door();
    for (key, who) in [(heart, "Bern"), (pit(), "Cole")] {
        let r = w.room(key).unwrap();
        assert_eq!((r.minlevel, r.maxlevel, r.mongroup), (0, 0, 0));
        player(&mut w, who, key);
    }
    for _ in 0..50 {
        silvermere_engine::monsters::spawn_pass::generate_monsters_near_users(&mut w);
    }
    assert!(monsters(&w, heart).is_empty() && monsters(&w, pit()).is_empty());
    lua::stop();
}

/// The war-shaman used to stand in the heart itself, and monsters are kept over a restart.
#[test]
fn a_war_shaman_left_at_the_top_of_the_ladder_is_gone_at_the_next_start() {
    let w = maze();
    lua::stop();
    let mut w = world_after(Some(&w.pack_stores));
    let (heart, ..) = heart(&w);
    put_monster(&mut w, heart, "goblin war-shaman");
    tick(&mut w);
    assert!(monsters(&w, heart).is_empty());
    lua::stop();
}

#[test]
fn a_new_maze_leaves_no_war_shaman_where_the_old_heart_was() {
    let mut w = maze();
    let id = sysop(&mut w);
    say(&mut w, id, "sys otr rebuild corn-maze");
    grow(&mut w);
    // the next start, before its first tick: monsters are kept over it, wherever they were
    lua::stop();
    let mut w = world_after(Some(&w.pack_stores));
    let heart = heart_after(&w);
    let old: Vec<_> = [(9, 9), (10, 9), (9, 10), (10, 10)]
        .map(|(x, y)| cell(x, y))
        .into_iter()
        .filter(|&k| k != heart)
        .collect();
    assert_eq!(old.len(), 3);
    for &k in &old {
        put_monster(&mut w, k, "goblin war-shaman");
    }
    tick(&mut w);
    for k in old {
        assert!(!names(&w, k).contains(&"goblin war-shaman".to_owned()));
    }
    lua::stop();
}

/// The heart of the maze that's laid out, before its rows say it's the present one.
fn heart_after(w: &World) -> RoomKey {
    [(9, 9), (10, 9), (9, 10), (10, 10)]
        .map(|(x, y)| cell(x, y))
        .into_iter()
        .find(|&k| w.room(k).unwrap().desc.join(" ").contains("beaten earth"))
        .unwrap()
}
