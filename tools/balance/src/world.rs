//! The world the fights are in: your stock database, read only, with packs of this repository laid
//! over it as the server's start lays them, and one bare room to fight in.

use std::collections::BTreeSet;
use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::time::Instant;

use anyhow::{Context, bail};
use silvermere::config::ScriptsCfg;
use silvermere::script_world;
use silvermere_engine::world::blank;
use silvermere_engine::{World, WorldSnapshot};
use silvermere_script::Kind;
use silvermere_script::pack::Manifest;
use silvermere_types::config::GameConfig;
use silvermere_types::ids::{MonsterNo, RoomKey};
use silvermere_types::records::Room;

/// Where the fights are: a map no pack and no stock file has.
pub const RING: RoomKey = RoomKey::new(9000, 1);

/// One bare, lit room with room for a full lair.
pub fn ring_room() -> Room {
    let mut ring = blank::clear_room(RING);
    ring.name = "The Ring".into();
    ring.maxmonsters = 15;
    ring.light = 500;
    ring
}

pub struct Loaded {
    pub world: World,
    /// The packs' monsters, by name in the lock: `pack:id` and number.
    pub kinds: Vec<(String, MonsterNo)>,
    /// The packs' rooms: `pack:id` and where.
    pub rooms: Vec<(String, RoomKey)>,
    /// What each step of the load took.
    pub times: Vec<(&'static str, f64)>,
    pub packs: Vec<String>,
}

/// The folder of every pack in the repository.
fn pack_dirs(repo: &Path) -> Vec<PathBuf> {
    fn walk(dir: &Path, depth: u8, out: &mut Vec<PathBuf>) {
        if dir.join("pack.toml").is_file() {
            out.push(dir.to_path_buf());
            return;
        }
        if depth == 0 {
            return;
        }
        for e in std::fs::read_dir(dir).into_iter().flatten().flatten() {
            let name = e.file_name();
            let name = name.to_string_lossy();
            if e.path().is_dir() && name != "target" && !name.starts_with('.') {
                walk(&e.path(), depth - 1, out);
            }
        }
    }
    let mut out = Vec::new();
    walk(repo, 3, &mut out);
    out
}

fn copy_pack(from: &Path, to: &Path) -> std::io::Result<()> {
    std::fs::create_dir_all(to)?;
    for e in std::fs::read_dir(from)?.flatten() {
        let (path, name) = (e.path(), e.file_name());
        let name_s = name.to_string_lossy();
        if path.is_dir() {
            if !matches!(&*name_s, "tests" | "design" | "target") {
                copy_pack(&path, &to.join(&name))?;
            }
        } else if [".lua", ".json", ".sql"]
            .iter()
            .any(|e| name_s.ends_with(e))
            || name_s == "pack.toml"
        {
            std::fs::copy(&path, to.join(&name))?;
        }
    }
    Ok(())
}

/// When every world begins, in Unix seconds.
const START: i64 = 1_700_000_000;

/// The stock world and `packs`, with all they depend on. `dir` is a folder of its own for them,
/// and `seed` what its lairs are filled by. Without `bosses`, every monster there's only one of,
/// and a wait for, has just been killed by somebody else, and isn't back before anybody's night ends.
pub fn load(
    repo: &Path,
    stock: &WorldSnapshot,
    packs: &[String],
    dir: &Path,
    seed: u64,
    bosses: bool,
) -> anyhow::Result<Loaded> {
    let mut times = Vec::new();
    let mut clock = Instant::now();
    let mut lap = |what: &'static str, times: &mut Vec<(&'static str, f64)>| {
        times.push((what, clock.elapsed().as_secs_f64()));
        clock = Instant::now();
    };
    let mut snapshot = stock.clone();

    // the packs asked for and theirs, copied as `scripts install` puts them
    let all: Vec<(Manifest, PathBuf)> = pack_dirs(repo)
        .into_iter()
        .map(|d| {
            let text = std::fs::read_to_string(d.join("pack.toml"))?;
            let m = Manifest::parse(&text).map_err(|e| anyhow::anyhow!("{}: {e}", d.display()))?;
            Ok((m, d))
        })
        .collect::<anyhow::Result<_>>()?;
    let mut want: Vec<String> = packs.to_vec();
    let mut have = BTreeSet::new();
    let mut stores = Vec::new();
    let _ = std::fs::remove_dir_all(dir);
    std::fs::create_dir_all(dir)?;
    while let Some(name) = want.pop() {
        if !have.insert(name.clone()) {
            continue;
        }
        let Some((m, from)) = all.iter().find(|(m, _)| m.name == name) else {
            bail!("there's no pack `{name}` in {}", repo.display());
        };
        copy_pack(from, &dir.join("packs").join(&name))?;
        want.extend(m.depends.iter().map(|d| d.name().to_string()));
        if m.tables.is_some() {
            let mut sql: Vec<_> = std::fs::read_dir(from.join("migrations/postgres"))
                .with_context(|| format!("{name}'s migrations"))?
                .flatten()
                .map(|e| e.path())
                .collect();
            sql.sort();
            let sql: Vec<String> = sql
                .iter()
                .map(std::fs::read_to_string)
                .collect::<Result<_, _>>()?;
            stores.push((std::fs::read_to_string(from.join("pack.toml"))?, sql));
        }
    }
    let cfg = ScriptsCfg {
        enabled: !have.is_empty(),
        dir: dir.to_path_buf(),
        ..ScriptsCfg::default()
    };
    let scripted = script_world::prepare(&cfg, &snapshot, &Default::default())?;
    lap("run the scripts for their definitions", &mut times);
    if let Some(sw) = &scripted {
        script_world::apply(sw, &mut snapshot)?;
    }
    if !bosses {
        for m in &mut snapshot.monsters {
            if m.maxalive == 1 && m.regenhrs > 0 {
                (m.killed_at, m.regenhrs) = (START, u8::MAX);
            }
        }
    }
    snapshot.rooms.push(ring_room());
    lap("lay them over the world", &mut times);
    let mut game = GameConfig::default();
    if !bosses {
        // a night measures what a place pays: nobody there stops earning for want of a trainer
        game.xtra_lvl = 16;
    }
    let mut world = World::load_seeded(game, 64, snapshot, START, seed, true)?;
    lap("build the world, its lairs filled", &mut times);
    let (mut kinds, mut rooms) = (Vec::new(), Vec::new());
    if let Some(sw) = &scripted {
        world.exit_search_bonus = sw.defs.exit_search_bonuses();
        world.friendly_kinds = sw.defs.friendly_kinds();
        world.script_setup = Some(Arc::new(script_world::setup(sw)));
        world.script_store_limits = cfg.store_limits();
        for (toml, sql) in &stores {
            let sql: Vec<&str> = sql.iter().map(String::as_str).collect();
            silvermere_testkit::pack_stores::install(&mut world, toml, &sql)
                .map_err(|e| anyhow::anyhow!("{e}"))?;
        }
        for (kind, name, n) in sw.lock.entries() {
            match kind {
                Kind::Monster => kinds.push((name.to_string(), MonsterNo(n as i32))),
                Kind::Room => {
                    let (map, room) = silvermere_script::ids::room_key(n);
                    rooms.push((name.to_string(), RoomKey::new(map, room)));
                }
                _ => {}
            }
        }
    }
    if let Err(e) = silvermere_engine::lua::start(&mut world) {
        bail!("the scripts don't start: {e}");
    }
    lap("start the scripts", &mut times);
    Ok(Loaded {
        world,
        kinds,
        rooms,
        times,
        packs: have.into_iter().collect(),
    })
}
