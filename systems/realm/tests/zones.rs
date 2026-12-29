//! What every zone past Fourways is held to, and a world to play it in: the zone packs as they are
//! on disk, over a stock world of blank stand-ins under the stock numbers.
//!
//! ```ignore
//! let mut z = Zones::load(&["red_valley"]);
//! z.check("red_valley", &Allow { kinds: &["event_boar"], ..Allow::default() });
//! let ann = z.enter("Ann", "red_valley:road_1", 12);
//! assert!(z.say(ann, "ask miller weir").contains("Quest started"));
//! z.kill(ann, "red_valley:mud_eel", 10);
//! ```

use std::collections::{BTreeMap, BTreeSet, VecDeque};
use std::path::{Path, PathBuf};
use std::sync::Arc;

use crate::casting::plr;

use silvermere_engine::combat::kill_monster::check_kill_monster_with;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua::{self, ScriptSetup, rooms};
use silvermere_engine::monsters::generate::{Reason, Request, generate_monster};
use silvermere_engine::movement::move_user::{MoveType, move_user, set_user_location};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::world::blank;
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_script::content::Kind as Record;
use silvermere_script::mlua::IntoLuaMulti;
use silvermere_script::pack::Manifest;
use silvermere_script::{Definitions, IdLock, Kind, Tier};
use silvermere_testkit::fixtures::base::{enter, test_config, tiny_snapshot};
use silvermere_testkit::fixtures::casting;
use silvermere_types::enums::{ExitType, MessageLevel, RoomType, ShopType};
use silvermere_types::ids::{AccountId, ItemNo, MapId, MonsterNo, RoomKey, ShopNo, SpellNo};

const DIRS: [&str; 10] = [
    "north",
    "south",
    "east",
    "west",
    "northeast",
    "northwest",
    "southeast",
    "southwest",
    "up",
    "down",
];
const BACK: [usize; 10] = [1, 0, 3, 2, 7, 6, 5, 4, 9, 8];

pub struct Zones {
    pub w: World,
    pub defs: Definitions,
    lock: IdLock,
    accounts: i64,
}

/// What a zone has on purpose that a check would stop at. Names are the pack's own, without the
/// `pack:`.
#[derive(Default)]
pub struct Allow<'a> {
    /// Monsters only a script makes: an event's, a quest's, a boss's guards.
    pub kinds: &'a [&'a str],
    /// Items only a script gives: a quest's pay, a boss's `m:drop`.
    pub items: &'a [&'a str],
    /// Ways with no way back, `room direction`: `"cliff_3 down"`.
    pub one_way: &'a [&'a str],
    /// Ways a script or a room's own command makes, from and to.
    pub ways: &'a [(&'a str, &'a str)],
}

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

/// The folder of each pack in the repository.
fn pack_dirs() -> BTreeMap<String, PathBuf> {
    fn walk(dir: &Path, depth: u8, out: &mut BTreeMap<String, PathBuf>) {
        if let Ok(text) = std::fs::read_to_string(dir.join("pack.toml")) {
            let m = Manifest::parse(&text).expect("a manifest");
            out.insert(m.name.clone(), dir.to_path_buf());
        } else if depth > 0 {
            for e in std::fs::read_dir(dir).unwrap().flatten() {
                let name = e.file_name().to_string_lossy().into_owned();
                if e.path().is_dir() && name != "target" && !name.starts_with('.') {
                    walk(&e.path(), depth - 1, out);
                }
            }
        }
    }
    let mut out = BTreeMap::new();
    for top in [
        "abilities",
        "classes",
        "items",
        "monsters",
        "quests",
        "systems",
        "tools",
        "zones",
    ] {
        if root().join(top).is_dir() {
            walk(&root().join(top), 2, &mut out);
        }
    }
    out
}

/// A pack's scripts and its records in JSON, with their text.
fn pack_files(dir: &Path, base: &str, out: &mut Vec<(String, String)>) {
    let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().flatten().collect();
    entries.sort_by_key(std::fs::DirEntry::file_name);
    for e in entries {
        let name = e.file_name().to_string_lossy().into_owned();
        let to = format!("{base}/{name}");
        if e.path().is_dir() {
            if !matches!(&*name, "tests" | "design" | "migrations") {
                pack_files(&e.path(), &to, out);
            }
        } else if name.ends_with(".lua") || name == "pack.toml" || Record::of(&to).is_some() {
            out.push((to, std::fs::read_to_string(e.path()).unwrap()));
        }
    }
}

/// The packs with all they depend on, each after what it depends on, as the server runs them.
fn in_order(
    packs: &[String],
    dirs: &BTreeMap<String, PathBuf>,
    have: &mut BTreeSet<String>,
    out: &mut Vec<(Manifest, String)>,
) {
    for p in packs {
        if have.insert(p.clone()) {
            let dir = dirs.get(p).unwrap_or_else(|| panic!("no pack {p}"));
            let toml = std::fs::read_to_string(dir.join("pack.toml")).unwrap();
            let m = Manifest::parse(&toml).unwrap();
            let needs: Vec<String> = m.depends.iter().map(|d| d.name().to_string()).collect();
            in_order(&needs, dirs, have, out);
            out.push((m, toml));
        }
    }
}

/// A pack that says what's wrong with the lairs that have a budget (commons.lairs), and which people have nothing to
/// answer with (realm.answers).
const LAIRS: [(&str, &str); 2] = [
    (
        "packs/lairs_wrong/pack.toml",
        "name = \"lairs_wrong\"\nversion = \"1.0.0\"\nrequires = \">=1\"\n",
    ),
    (
        "packs/lairs_wrong/lairs_wrong.lua",
        "sm.on('lairs_wrong', function()
           local l, out = sm.require('packs.commons.commons').lairs, {}
           for _, list in ipairs{ l.problems(), l.untold(), sm.require('packs.realm.realm').unanswered() } do
             for _, line in ipairs(list) do out[#out + 1] = line end
           end
           return table.concat(out, '\\n')
         end)",
    ),
];

impl Zones {
    /// The packs and all they depend on, defined and started.
    pub fn load(packs: &[&str]) -> Zones {
        Self::load_with(packs, &[])
    }

    /// And files of the test's own: `("packs/x/x.lua", "...")`.
    pub fn load_with(packs: &[&str], more: &[(&str, &str)]) -> Zones {
        let mut w = stock();
        let dirs = pack_dirs();
        let packs: Vec<String> = packs.iter().map(|p| (*p).to_string()).collect();
        let (mut have, mut order) = (BTreeSet::new(), Vec::new());
        in_order(&packs, &dirs, &mut have, &mut order);
        let mut sources = Vec::new();
        for (m, toml) in order {
            let dir = &dirs[&m.name];
            let mut files = Vec::new();
            pack_files(dir, &format!("packs/{}", m.name), &mut files);
            // as the server has them: the records in JSON before the Lua
            files.sort_by_key(|(path, _)| Record::of(path).map_or(u8::MAX, |k| k as u8));
            sources.extend(files);
            if m.tables.is_some() {
                let mut sql: Vec<_> = std::fs::read_dir(dir.join("migrations/postgres"))
                    .unwrap()
                    .flatten()
                    .map(|e| e.path())
                    .collect();
                sql.sort();
                let sql: Vec<String> = sql
                    .iter()
                    .map(|p| std::fs::read_to_string(p).unwrap())
                    .collect();
                let sql: Vec<&str> = sql.iter().map(String::as_str).collect();
                silvermere_testkit::pack_stores::install(&mut w, &toml, &sql).unwrap();
            }
        }
        sources.extend(w.pack_stores.at_start_sources());
        sources.extend(LAIRS.map(|(f, t)| (f.to_string(), t.to_string())));
        sources.extend(
            more.iter()
                .map(|(f, t)| ((*f).to_string(), (*t).to_string())),
        );
        w.script_setup = Some(Arc::new(ScriptSetup {
            sources,
            // a server's own allowance, not the smaller one of a bare test
            ..ScriptSetup::default()
        }));
        lua::define_into_world(&mut w).unwrap_or_else(|e| panic!("{e}"));
        let defs = crate::support::definitions(&w);
        let lock = w.script_setup.as_ref().unwrap().lock.clone();
        lua::start(&mut w).unwrap_or_else(|e| panic!("{e}"));
        Zones {
            w,
            defs,
            lock,
            accounts: 100,
        }
    }

    /// `red_valley:clayman` is found in `red_valley_monsters` too, where a zone's ordinary monsters and their things are.
    fn number(&self, kind: Kind, name: &str) -> i64 {
        self.lock
            .get(kind, name)
            .or_else(|| {
                let (zone, id) = name.split_once(':')?;
                self.lock.get(kind, &format!("{zone}_monsters:{id}"))
            })
            .unwrap_or_else(|| panic!("no {kind:?} {name}"))
    }
    pub fn room(&self, name: &str) -> RoomKey {
        let (map, room) = silvermere_script::ids::room_key(self.number(Kind::Room, name));
        RoomKey::new(map, room)
    }
    pub fn kind(&self, name: &str) -> MonsterNo {
        MonsterNo(self.number(Kind::Monster, name) as i32)
    }
    pub fn item(&self, name: &str) -> ItemNo {
        ItemNo(self.number(Kind::Item, name) as i32)
    }

    /// The names of a pack's records, without the `pack:`, and their numbers.
    pub fn names(&self, kind: Kind, pack: &str) -> Vec<(String, i64)> {
        let mine = |n: &str| n.strip_prefix(pack)?.strip_prefix(':').map(str::to_string);
        self.lock
            .entries()
            .filter(|(k, _, _)| *k == kind)
            .filter_map(|(_, n, i)| Some((mine(n)?, i)))
            .collect()
    }
    fn rooms_of(&self, pack: &str) -> BTreeMap<RoomKey, String> {
        self.names(Kind::Room, pack)
            .into_iter()
            .map(|(name, n)| {
                let (map, room) = silvermere_script::ids::room_key(n);
                (RoomKey::new(map, room), name)
            })
            .collect()
    }

    // ---------------------------------------------------------------- playing

    /// A character with hit points nothing here takes, in a room.
    pub fn enter(&mut self, name: &str, room: &str, level: u16) -> SessionId {
        let id = enter(&mut self.w, name, 1, MessageLevel::Low);
        self.accounts += 1;
        let account = AccountId(self.accounts);
        self.w.session_mut(id).unwrap().account = Some(AccountRef {
            id: account,
            username: name.to_uppercase(),
            sysop: false,
            gameop: false,
            sex: b'F',
        });
        self.w.pack_stores.load_character(account, Vec::new());
        let p = plr(&mut self.w, id);
        (p.hp, p.maxhp, p.level, p.maxwgt, p.nkeyslots) = (30_000, 30_000, level, 30_000, 20);
        // experience enough for the level, and room for a good deal more before training
        p.exp = 0;
        self.go(id, room);
        id
    }

    /// Puts them in a room as a teleport does, and gives what they saw.
    pub fn go(&mut self, id: SessionId, room: &str) -> String {
        let key = self.room(room);
        self.seen(id);
        set_user_location(&mut self.w, id, key, true);
        rooms::run_queued(&mut self.w);
        self.seen(id)
    }

    pub fn here(&self, id: SessionId) -> RoomKey {
        let p = self.w.session(id).unwrap().player().unwrap();
        RoomKey {
            map: p.map,
            room: p.room,
        }
    }

    /// What they've been told since the last time, without colours.
    pub fn seen(&mut self, id: SessionId) -> String {
        crate::support::strip_ansi(&crate::combat_flow::raw(&mut self.w, id)).replace("\r\n", "\n")
    }

    pub fn say(&mut self, id: SessionId, line: &str) -> String {
        self.seen(id);
        plr(&mut self.w, id).delay = 0;
        execute_input(&mut self.w, id, line, false);
        rooms::run_queued(&mut self.w);
        self.seen(id)
    }

    /// Makes a monster in their room, whatever its limits.
    pub fn spawn(&mut self, room: RoomKey, kind: &str) -> silvermere_types::ids::ActiveMonsterId {
        let monnum = self.kind(kind);
        self.w.monsters.get_mut(&monnum).unwrap().maxalive = 0;
        let req = Request {
            areatype: -1,
            monnum,
            minlevel: 0,
            maxlevel: 0,
            owner: None,
            ally: false,
            force: true,
            reason: Reason::Sysop,
        };
        generate_monster(&mut self.w, room, req).unwrap_or_else(|| panic!("no {kind} came"))
    }

    /// Kills `n` of a monster where they stand, and gives what they were told.
    pub fn kill(&mut self, id: SessionId, kind: &str, n: u32) -> String {
        let mut out = String::new();
        for _ in 0..n {
            let here = self.here(id);
            let m = self.spawn(here, kind);
            self.w.active_monsters.peek_mut(m).unwrap().hp = 0;
            assert!(check_kill_monster_with(&mut self.w, m, Some(id), None));
            rooms::run_queued(&mut self.w);
            out += &self.seen(id);
        }
        out
    }

    pub fn give(&mut self, id: SessionId, item: &str, n: u32) {
        let item = self.item(item);
        for _ in 0..n {
            assert!(
                silvermere_engine::items::inventory::add_item_to_inventory(
                    &mut self.w,
                    id,
                    item,
                    -2
                ),
                "no room in the pack"
            );
        }
    }

    pub fn has(&self, id: SessionId, item: &str) -> usize {
        let item = self.item(item);
        let p = self.w.session(id).unwrap().player().unwrap();
        p.items.iter().filter(|i| **i == item).count()
            + p.keys.iter().filter(|i| **i == item).count()
    }

    pub fn exp(&mut self, id: SessionId) -> i64 {
        plr(&mut self.w, id).exp as i64
    }

    /// Walks into every lair of a pack's, the game's own kind and the dens, from the room next to it,
    /// and gives how many there are. Whoever lives there is in the room as it's shown: a lair that
    /// fills after that looks empty to somebody passing through. `but` are the rooms that are empty
    /// on purpose till something's done, and are to be.
    pub fn walk_into_lairs(&mut self, pack: &str, but: &[&str]) -> usize {
        let mine = self.rooms_of(pack);
        let lairs: Vec<RoomKey> = mine
            .keys()
            .copied()
            .filter(|k| {
                let r = &self.w.rooms[k];
                // a den's room isn't of the type Lair: a script fills it
                let own = (r.minlevel > 0 && r.maxlevel > 0) || r.genmonster.0 != 0;
                let den = self
                    .defs
                    .lairs
                    .iter()
                    .any(|l| (l.map, l.room) == (k.map.0, k.room.0));
                den || r.room_type == RoomType::Lair && own
            })
            .collect();
        assert!(!lairs.is_empty(), "{pack} has no lairs");
        let id = self.enter("Walker", &format!("{pack}:{}", mine[&lairs[0]]), 1);
        let mut wrong = Vec::new();
        for &lair in &lairs {
            let name = &mine[&lair];
            // any room with an exit to it, one that can be walked if there is one
            let doors: Vec<(RoomKey, usize)> = self
                .w
                .rooms
                .iter()
                .flat_map(|(k, r)| r.exits.iter().enumerate().map(move |(d, e)| (*k, d, e)))
                .filter(|(k, _, e)| target(*k, e) == Some(lair))
                .map(|(k, d, _)| (k, d))
                .collect();
            let mut seen = None;
            for (from, dir) in doors {
                // as they were at the start: nobody has been here
                set_user_location(&mut self.w, id, from, false);
                rooms::run_queued(&mut self.w);
                let p = plr(&mut self.w, id);
                (p.hp, p.delay) = (30_000, 0);
                self.seen(id);
                if move_user(&mut self.w, id, dir as i16, MoveType::Walk.code())
                    && self.here(id) == lair
                {
                    seen = Some(self.seen(id));
                    break;
                }
            }
            // behind a door, or a word: put there, which shows them nothing
            let walked = seen.is_some();
            let seen = seen.unwrap_or_else(|| self.go(id, &format!("{pack}:{name}")));
            // and where it's too dark to see who, that they're there has to do
            let blind = !walked || seen.contains("too dark") || seen.contains("very dark");
            let held = self.w.room_state[&lair].monsters.iter().any(|m| m.0 != 0);
            let empty = !(seen.contains("Also here:") || blind && held);
            if empty != but.contains(&&**name) {
                wrong.push(format!("{name}: {seen}"));
            }
        }
        assert!(
            wrong.is_empty(),
            "{pack}: {} of {} lairs look wrong on the way in\n{}",
            wrong.len(),
            lairs.len(),
            wrong.join("\n")
        );
        // each one's budget pays for its fewest, and what its monsters' spells do is known
        let said = lua::fire(&mut self.w, "lairs_wrong", Tier::Action, |_, l| {
            ().into_lua_multi(l)
        });
        let said = said.first().expect("the hook ran").to_string().unwrap();
        assert!(said.is_empty(), "{pack}'s lairs:\n{said}");
        lairs.len()
    }

    // ---------------------------------------------------------------- the checks

    /// Everything below, for one pack.
    pub fn check(&self, pack: &str, allow: &Allow) {
        let mut wrong = Vec::new();
        self.check_ways(pack, allow, &mut wrong);
        self.check_texts(pack, &mut wrong);
        self.check_kinds(pack, allow, &mut wrong);
        self.check_items(pack, allow, &mut wrong);
        assert!(
            wrong.is_empty(),
            "{pack}: {} wrong\n{}",
            wrong.len(),
            wrong.join("\n")
        );
    }

    fn check_ways(&self, pack: &str, allow: &Allow, wrong: &mut Vec<String>) {
        let mine = self.rooms_of(pack);
        if mine.is_empty() || mine.len() > 10_000 {
            wrong.push(format!("{} rooms: a zone has 1 to 10,000", mine.len()));
        }
        let mut out: BTreeMap<RoomKey, Vec<RoomKey>> = BTreeMap::new();
        for (from, to) in allow.ways {
            let (from, to) = (
                self.room(&format!("{pack}:{from}")),
                self.room(&format!("{pack}:{to}")),
            );
            out.entry(from).or_default().push(to);
        }
        let mut entries = BTreeSet::new();
        for (&key, name) in &mine {
            let Some(room) = self.w.rooms.get(&key) else {
                wrong.push(format!("{name} is named and never defined"));
                continue;
            };
            for (d, e) in room.exits.iter().enumerate() {
                let Some(to) = target(key, e) else { continue };
                let Some(there) = self.w.rooms.get(&to) else {
                    wrong.push(format!("{name}: {} leads nowhere", DIRS[d]));
                    continue;
                };
                if mine.contains_key(&to) {
                    out.entry(key).or_default().push(to);
                } else {
                    entries.insert(key);
                }
                let back = target(to, &there.exits[BACK[d]]);
                let way = format!("{name} {}", DIRS[d]);
                if back != Some(key) && !allow.one_way.contains(&&*way) {
                    wrong.push(format!("{way}: no way back"));
                }
            }
        }
        if entries.is_empty() {
            wrong.push("no way in".into());
        }
        // from the ways in to every room, and from every room back out
        let mut into: BTreeMap<RoomKey, Vec<RoomKey>> = BTreeMap::new();
        for (from, tos) in &out {
            for to in tos {
                into.entry(*to).or_default().push(*from);
            }
        }
        for (ways, what) in [(&out, "can't be reached"), (&into, "can't be left")] {
            let mut seen = entries.clone();
            let mut todo: VecDeque<_> = entries.iter().copied().collect();
            while let Some(k) = todo.pop_front() {
                for &to in ways.get(&k).into_iter().flatten() {
                    if seen.insert(to) {
                        todo.push_back(to);
                    }
                }
            }
            for (key, name) in &mine {
                if !seen.contains(key) {
                    wrong.push(format!("{name} {what}"));
                }
            }
        }
    }

    fn check_texts(&self, pack: &str, wrong: &mut Vec<String>) {
        for (key, name) in self.rooms_of(pack) {
            let Some(r) = self.w.rooms.get(&key) else {
                continue;
            };
            let text = r.desc.join(" ");
            if r.name.trim().is_empty() || text.trim().len() < 60 {
                wrong.push(format!("{name}: no name, or next to no description"));
            }
            if !text.is_ascii() || !r.name.is_ascii() {
                wrong.push(format!("{name}: a letter outside ASCII"));
            }
            if text.to_lowercase().contains("imperial") {
                wrong.push(format!(
                    "{name}: the army and the court are royal, never imperial"
                ));
            }
        }
    }

    /// Every monster of the pack's is somewhere: in a room's lair or band, or a script's lair.
    fn check_kinds(&self, pack: &str, allow: &Allow, wrong: &mut Vec<String>) {
        let mut there: BTreeSet<i64> = BTreeSet::new();
        for l in &self.defs.lairs {
            there.extend(&l.monsters);
        }
        let mut bands = BTreeSet::new();
        for r in self.w.rooms.values() {
            there.insert(i64::from(r.genmonster.0));
            if r.maxmonsters > 0 {
                bands.insert((r.mongroup, r.minlevel, r.maxlevel));
            }
        }
        for (name, n) in self.names(Kind::Monster, pack) {
            let m = &self.w.monsters[&MonsterNo(n as i32)];
            let banded = bands.iter().any(|&(group, min, max)| {
                group == m.montype.code() as i16 && max > 0 && (min..=max).contains(&m.genindex)
            });
            if !banded && !there.contains(&n) && !allow.kinds.contains(&&*name) {
                wrong.push(format!("monster {name} is nowhere"));
            }
            if allow.kinds.contains(&&*name) && (banded || there.contains(&n)) {
                wrong.push(format!("monster {name} is allowed, and needn't be"));
            }
            if m.name.trim().is_empty() || m.desc.join("").trim().is_empty() {
                wrong.push(format!("monster {name}: no name or description"));
            }
        }
    }

    /// Every item of the pack's can be had: from a monster, a shop or a room's floor.
    fn check_items(&self, pack: &str, allow: &Allow, wrong: &mut Vec<String>) {
        let mut there: BTreeSet<ItemNo> = BTreeSet::new();
        for m in self.w.monsters.values() {
            there.extend(m.items.iter().map(|i| i.item));
        }
        for s in self.w.shops.values() {
            there.extend(s.stock.iter().map(|i| i.item));
        }
        for r in self.w.room_state.values() {
            there.extend(r.items.iter().map(|i| i.item));
        }
        for (name, n) in self.names(Kind::Item, pack) {
            let item = &self.w.items[&ItemNo(n as i32)];
            let got = there.contains(&item.number);
            if !got && !allow.items.contains(&&*name) {
                wrong.push(format!("item {name} is nowhere"));
            }
            if got && allow.items.contains(&&*name) {
                wrong.push(format!("item {name} is allowed, and needn't be"));
            }
            if item.desc.join("").trim().is_empty() {
                wrong.push(format!("item {name}: no description"));
            }
        }
    }

    /// Of a pack's rooms, how many there are and how many different descriptions they have.
    pub fn variety(&self, pack: &str) -> (usize, usize) {
        let rooms = self.rooms_of(pack);
        let texts: BTreeSet<_> = rooms
            .keys()
            .map(|k| self.w.rooms[k].desc.join(" "))
            .collect();
        (rooms.len(), texts.len())
    }
}

/// Where an exit leads, if it's one at all.
fn target(from: RoomKey, e: &silvermere_types::records::Exit) -> Option<RoomKey> {
    if e.target.0 == 0 {
        return None;
    }
    let map = if e.kind == ExitType::MapChange {
        MapId(e.par1)
    } else {
        from.map
    };
    Some(RoomKey {
        map,
        room: e.target,
    })
}

/// The stock world, with a blank stand-in for every number a pack may name.
fn stock() -> World {
    let mut s = tiny_snapshot();
    s.messages = casting::messages();
    let bolt = casting::spells().remove(0);
    s.spells = (1..=1398)
        .map(|n| {
            let mut b = bolt.clone();
            b.number = SpellNo(n);
            b.name = format!("spell {n}");
            b.shortnm = format!("s{n}");
            b
        })
        .collect();
    for n in 3..=2047 {
        let mut i = blank::clear_item(ItemNo(n));
        i.name = format!("goods {n}");
        i.gettable = 1;
        s.items.push(i);
    }
    for n in 3..=1118 {
        let mut m = blank::clear_known_monster(MonsterNo(n));
        m.name = format!("beast {n}");
        (m.level, m.exp, m.maxhp, m.energy) = (1, 10, 10, 1000);
        s.monsters.push(m);
    }
    for n in 1..=182 {
        let kind = if n == 8 {
            ShopType::Bank
        } else {
            ShopType::Specific
        };
        s.shops.push(crate::old_trade_road::shop(ShopNo(n), kind));
    }
    let have: BTreeSet<_> = s.rooms.iter().map(|r| r.key).collect();
    for n in 1..=3700 {
        let key = RoomKey::new(1, n);
        if !have.contains(&key) {
            let mut r = blank::clear_room(key);
            r.name = format!("Stock Room {n}");
            r.room_type = RoomType::Normal;
            s.rooms.push(r);
        }
    }
    let mut w = World::load(test_config(), 16, s, 0).expect("the stand-in world loads");
    w.rng = SeededRng::new(11);
    w
}
