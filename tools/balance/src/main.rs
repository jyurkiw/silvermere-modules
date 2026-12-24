//! Fights in the real engine: see README.md.

mod arena;
mod hero;
mod power;
mod report;
mod walk;
mod world;

use std::path::PathBuf;

use anyhow::{Context, bail};
use silvermere_engine::monsters::generate::{Reason, Request, generate_monster};
use silvermere_engine::{SeededRng, SessionId, World};
use silvermere_types::ids::{ActiveMonsterId, ClassNo, MonsterNo};

use hero::{Hero, Round, hush, say, tick, usual};
use world::{RING, load};

const USAGE: &str = "balance fight --monster <id or name>[*n][+<other>[*n]] ... [--levels 10,13,16]
              [--party warrior,mage;warrior+mage+priest] [--pack <name>] [--trials 30] [--travel 20]
balance stock --levels 10 [--trials 8]      every stock monster that lairs, one at a time
balance load  --pack <a,b,...>              how long a start takes, rooms, monsters alive
balance walk  --loop <name> --mudplay <folder> [--party warrior] [--levels 7] [--hours 8] [--trials 8]
                                            [--shield] [--slow] [--run 20] [--wear mage=plate,warrior=padded]
                                            nights on a MudPlay loop; one trial prints its log
balance hero  --levels 10,20                what the characters wear and cast
  --watch          print what the first of the party sees
  --repo <folder>  this repository (the folder you're in)
  --db <file>      your stock database ($SILVERMERE_DB)";

/// The fight is given up after this many seconds: nobody is winning it.
const LONGEST: u32 = 1200;

struct Args {
    cmd: String,
    monsters: Vec<String>,
    levels: Vec<u16>,
    parties: Vec<Vec<String>>,
    packs: Vec<String>,
    trials: u32,
    travel: u32,
    lair: Option<usize>,
    step: usize,
    out: PathBuf,
    threads: usize,
    quick: bool,
    path: String,
    mudplay: PathBuf,
    hours: f64,
    run: i32,
    shield: bool,
    slow: bool,
    wear: Vec<String>,
    repo: PathBuf,
    db: PathBuf,
}

fn args() -> anyhow::Result<Args> {
    let mut a = Args {
        cmd: String::new(),
        monsters: vec![],
        levels: vec![10],
        parties: vec![vec!["warrior".into()], vec!["mage".into()]],
        packs: vec![],
        trials: 30,
        travel: 20,
        lair: None,
        step: 24,
        out: "results".into(),
        threads: std::thread::available_parallelism().map_or(4, usize::from),
        quick: false,
        path: String::new(),
        mudplay: std::env::var("MUDPLAY").unwrap_or_default().into(),
        hours: 8.0,
        run: 0,
        shield: false,
        slow: false,
        wear: vec![],
        repo: ".".into(),
        db: std::env::var("SILVERMERE_DB").unwrap_or_default().into(),
    };
    let mut it = std::env::args().skip(1);
    a.cmd = it.next().context(USAGE)?;
    while let Some(k) = it.next() {
        if k == "--watch" {
            hero::WATCH.store(true, std::sync::atomic::Ordering::Relaxed);
            continue;
        }
        if k == "--slow" {
            a.slow = true;
            continue;
        }
        if k == "--shield" {
            a.shield = true;
            continue;
        }
        if k == "--quick" {
            a.quick = true;
            continue;
        }
        let v = it.next().with_context(|| format!("{k} what?\n{USAGE}"))?;
        let list = |v: &str| v.split(',').map(str::to_string).collect::<Vec<_>>();
        match k.as_str() {
            "--monster" => a.monsters.push(v),
            "--levels" => {
                a.levels = v.split(',').map(str::parse).collect::<Result<_, _>>()?;
            }
            "--party" => {
                a.parties = v
                    .split([',', ';'])
                    .map(|p| p.split('+').map(str::to_string).collect())
                    .collect();
            }
            "--pack" => a.packs = list(&v),
            "--trials" => a.trials = v.parse()?,
            "--travel" => a.travel = v.parse()?,
            "--lair" => a.lair = Some(v.parse()?),
            "--step" => a.step = v.parse()?,
            "--out" => a.out = v.into(),
            "--loop" => a.path = v,
            "--mudplay" => a.mudplay = v.into(),
            "--wear" => a.wear = list(&v),
            "--run" => a.run = v.parse()?,
            "--hours" => a.hours = v.parse()?,
            "--threads" => a.threads = v.parse()?,
            "--repo" => a.repo = v.into(),
            "--db" => a.db = v.into(),
            _ => bail!("{k}?\n{USAGE}"),
        }
    }
    if a.db.as_os_str().is_empty() {
        bail!("say where your stock database is: --db or SILVERMERE_DB");
    }
    Ok(a)
}

fn class_named(w: &World, name: &str) -> anyhow::Result<ClassNo> {
    let n = name.replace('_', " ");
    w.classes
        .values()
        .find(|c| c.name.eq_ignore_ascii_case(&n))
        .map(|c| c.number)
        .with_context(|| format!("no class {name}"))
}

/// The monsters of one fight: `ghoul*2+captain`.
fn foes(w: &World, kinds: &[(String, MonsterNo)], text: &str) -> anyhow::Result<Vec<MonsterNo>> {
    let mut out = Vec::new();
    for part in text.split('+') {
        let (name, n) = part.rsplit_once('*').unwrap_or((part, "1"));
        let by_id = || {
            kinds
                .iter()
                .find(|(k, _)| k == name || k.rsplit(':').next() == Some(name))
                .map(|k| k.1)
        };
        let by_name = || {
            let mut m = w
                .monsters
                .values()
                .filter(|m| m.name.eq_ignore_ascii_case(name));
            m.next().map(|m| m.number)
        };
        let number = name.parse().ok().map(MonsterNo);
        let kind = number
            .or_else(by_id)
            .or_else(by_name)
            .with_context(|| format!("no monster {name}"))?;
        out.extend(std::iter::repeat_n(kind, n.parse()?));
    }
    Ok(out)
}

#[derive(Default)]
struct Tally {
    fights: u32,
    won: u32,
    stuck: u32,
    secs: f64,
    /// Of the hit points the party has, the part a won fight took: the mean, and the most.
    lost: f64,
    worst: f64,
    rest: f64,
    exp: f64,
}

fn alive(w: &World, ms: &[ActiveMonsterId]) -> Vec<ActiveMonsterId> {
    ms.iter()
        .copied()
        .filter(|&m| w.active_monsters.peek(m).is_some_and(|m| m.hp > 0))
        .collect()
}

fn hp(w: &World, id: SessionId) -> (i32, i32, i32, i32) {
    let p = w.session(id).unwrap().player().unwrap();
    let here = p.map == RING.map;
    let hp = if here { i32::from(p.hp) } else { 0 };
    (
        hp,
        i32::from(p.maxhp),
        i32::from(p.mana),
        i32::from(p.maxmana),
    )
}

/// `trials` fights one after the other, as a scripted client has them: fight, rest until mostly
/// whole, walk on for `travel` seconds, and fight again.
fn fight(w: &mut World, party: &[&Hero], foes: &[MonsterNo], trials: u32, travel: u32) -> Tally {
    let mut t = Tally::default();
    const NAMES: [&str; 6] = ["Ada", "Bea", "Cora", "Dina", "Edda", "Fay"];
    let ids: Vec<SessionId> = party
        .iter()
        .zip(NAMES)
        .map(|(h, n)| h.enter(w, n))
        .collect();
    for trial in 0..trials {
        w.rng = SeededRng::new(u64::from(trial) * 7919 + 17);
        // whole, with their lasting spells up again
        for (h, &id) in party.iter().zip(&ids) {
            let p = w.session(id).unwrap().player().unwrap();
            if h.buffs.iter().any(|b| !p.spells.contains(&b.number)) {
                h.restore(w, id);
            }
        }
        let mut rounds: Vec<Round> = ids.iter().map(|_| Round::default()).collect();
        for (h, &id) in party.iter().zip(&ids) {
            if h.build.play.stab {
                say(w, id, "hide");
            }
        }
        let mut ms = Vec::new();
        for &kind in foes {
            let req = Request {
                areatype: -1,
                monnum: kind,
                minlevel: 0,
                maxlevel: 0,
                owner: None,
                ally: false,
                force: true,
                reason: Reason::Sysop,
            };
            ms.extend(generate_monster(w, RING, req));
        }
        if ms.len() < foes.len() {
            eprintln!("only {} of {} came", ms.len(), foes.len());
            t.stuck += trials;
            break;
        }
        let whole: i32 = ids.iter().map(|&i| hp(w, i).1).sum();
        let before: i32 = ids.iter().map(|&i| hp(w, i).0).sum();
        let mut secs = 0;
        let (mut won, mut lost) = (false, false);
        while secs < LONGEST {
            let left = alive(w, &ms);
            if left.is_empty() {
                won = true;
                break;
            }
            // the first who falls ends it: a party that leaves its dead hasn't won
            if ids.iter().any(|&i| hp(w, i).0 <= 0) {
                lost = true;
                break;
            }
            let names: Vec<String> = left
                .iter()
                .map(|&m| w.active_monsters.peek(m).unwrap().name.clone())
                .collect();
            for ((h, &id), r) in party.iter().zip(&ids).zip(&mut rounds) {
                if let Some(line) = h.types(w, id, &names, &ids, r) {
                    say(w, id, &line);
                }
            }
            tick(w);
            secs += 1;
        }
        t.fights += 1;
        if won {
            let after: i32 = ids.iter().map(|&i| hp(w, i).0).sum();
            let part = f64::from(before - after) / f64::from(whole);
            t.won += 1;
            t.secs += f64::from(secs);
            t.lost += part;
            t.worst = t.worst.max(part);
            for m in foes {
                let k = &w.monsters[m];
                t.exp += k.exp as f64 * f64::from(k.level);
            }
            let mut rest = 0;
            loop {
                let up = |i: &SessionId| {
                    let (h, mh, m, mm) = hp(w, *i);
                    h * 100 >= mh * 85 && (mm == 0 || m * 100 >= mm * 75)
                };
                if ids.iter().all(up) || rest > 3600 {
                    break;
                }
                if rest % 30 == 0 {
                    for &id in &ids {
                        say(w, id, "rest");
                    }
                }
                tick(w);
                rest += 1;
            }
            t.rest += f64::from(rest);
            for _ in 0..travel {
                tick(w);
            }
        } else if !lost {
            t.stuck += 1;
        }
        arena::clear_ring(w);
        if !won {
            for (h, &id) in party.iter().zip(&ids) {
                silvermere_engine::combat::autocombat::kill_autocombat(w, id);
                h.restore(w, id);
            }
        }
    }
    for id in ids {
        silvermere_engine::combat::autocombat::kill_autocombat(w, id);
        w.sessions.remove(&id);
        w.ids.free(id);
    }
    t
}

fn row(what: &str, level: u16, party: &[String], t: &Tally, travel: u32, xp_one: f64) {
    let n = f64::from(t.won.max(1));
    let who: String = party.join("+");
    let hour = (t.secs + t.rest + f64::from(t.won * travel)) / 3600.0;
    let per = if t.won > 0 {
        t.exp / hour / party.len() as f64
    } else {
        0.0
    };
    println!(
        "{what:<34} L{level:<3}{who:<12} won {:>3}%{} {:>5.0}s  hp lost {:>3.0}% (worst {:>3.0}%)  rest {:>4.0}s  {:>7.0} xp  {:>8.0} xp/h each",
        t.won * 100 / t.fights.max(1),
        if t.stuck > 0 {
            format!(" ({} unfinished)", t.stuck)
        } else {
            String::new()
        },
        t.secs / n,
        t.lost / n * 100.0,
        t.worst * 100.0,
        t.rest / n,
        xp_one,
        per
    );
}

/// A party, their money shared out. `shield`: its fighters carry one, with a one-handed weapon.
fn outfit(
    w: &mut World,
    party: &[String],
    level: u16,
    shield: bool,
    spare: i32,
) -> anyhow::Result<Vec<Hero>> {
    let mut b = party
        .iter()
        .map(|p| Ok(usual(w, class_named(w, p)?, level)))
        .collect::<anyhow::Result<Vec<_>>>()?;
    // a caster's hands are for its spells, and a stealth class's for its stab
    for b in &mut b {
        b.spare = spare;
        if shield && !b.play.magic && !b.play.stab {
            b.gear = hero::Gear::Shield;
        }
    }
    hero::shop(w, &mut b);
    Ok(b.iter().map(|b| Hero::new(w, b)).collect())
}

fn main() -> anyhow::Result<()> {
    let a = args()?;
    if a.cmd == "lairs" {
        let s = arena::read(&a.db)?;
        for l in arena::lairs(&s) {
            println!(
                "{:>3} {:>6.2} {:>4} rooms {:>8.0} xp  {}",
                l.id, l.rating, l.rooms, l.exp, l.name
            );
        }
        return Ok(());
    }
    if matches!(a.cmd.as_str(), "power" | "check") {
        return power::run(&power::Opts {
            db: a.db,
            out: a.out,
            threads: a.threads,
            quick: a.quick,
            check: a.cmd == "check",
        });
    }
    if a.cmd == "report" {
        return report::run(&a.db, &a.out);
    }
    if a.cmd == "bench" {
        return bench(&a);
    }
    let dir = std::env::temp_dir().join(format!("silvermere-balance-{}", std::process::id()));
    let mut l = load(&a.repo, &a.db, &a.packs, &dir)?;
    let _ = std::fs::remove_dir_all(&dir);
    let w = &mut l.world;
    hush(w);
    match a.cmd.as_str() {
        "load" => {
            println!("packs: {}", l.packs.join(", "));
            for (what, s) in &l.times {
                println!("{s:>7.2}s  {what}");
            }
            for p in &l.packs {
                let mine = |n: &str| n.split(':').next() == Some(p);
                let rooms: Vec<_> = l.rooms.iter().filter(|r| mine(&r.0)).map(|r| r.1).collect();
                let kinds = l.kinds.iter().filter(|k| mine(&k.0)).count();
                let there: usize = rooms
                    .iter()
                    .map(|r| w.room_state[r].monsters.iter().filter(|m| m.0 != 0).count())
                    .sum();
                println!(
                    "{p}: {} rooms, {kinds} kinds of monster, {there} alive at the start",
                    rooms.len()
                );
            }
        }
        "walk" => {
            for x in &a.wear {
                let (who, what) = x.split_once('=').context("--wear <class>=<armour>")?;
                let n = class_named(w, who)?;
                use silvermere_types::enums::ArmourType as T;
                w.classes.get_mut(&n).unwrap().armour = match what {
                    "plate" => T::Platemail,
                    "chain" => T::Chainmail,
                    "padded" => T::Padded,
                    _ => bail!("{what}? plate, chain or padded"),
                };
            }
            let path = walk::read_loop(&a.mudplay, &a.path)?;
            println!("{}: {} steps", path.name, path.rooms.len());
            for o in walk::check(w, &path)? {
                println!("  {o}");
            }
            for &level in &a.levels {
                for party in &a.parties {
                    let heroes = outfit(w, party, level, a.shield, 200)?;
                    for h in &heroes {
                        println!("  {}", h.describe());
                    }
                    for t in 0..a.trials {
                        w.rng = silvermere_engine::SeededRng::new(u64::from(t) + 1);
                        let clock = std::time::Instant::now();
                        let n = walk::night(
                            w,
                            &path,
                            &heroes,
                            (a.hours * 3600.0) as u32,
                            a.run,
                            a.slow,
                            a.trials == 1,
                        );
                        println!(
                            "L{level} night {}: {:.1} laps, {} kills, {} runs; fighting {}, resting {}, walking {} min ({:.1}s real)",
                            t + 1,
                            n.laps,
                            n.kills,
                            n.runs,
                            n.fighting / 60,
                            n.resting / 60,
                            n.walking / 60,
                            clock.elapsed().as_secs_f64()
                        );
                        for m in &n.members {
                            println!(
                                "    {:<12} {:>8.0} xp ({:>6.0}/h)  {:>6.0} gold  hunted {:>5}s  {:>4} stabs  load {:>2}%  {}",
                                m.class,
                                m.exp,
                                m.exp / a.hours,
                                m.gold,
                                m.hunted,
                                m.stabs,
                                m.load(),
                                m.lost.map_or("lasted".into(), |(t, r, how)| format!(
                                    "{how} after {:.1}h at {}/{}",
                                    f64::from(t) / 3600.0,
                                    r.map.0,
                                    r.room.0
                                ))
                            );
                        }
                    }
                }
            }
        }
        "hero" => {
            for &level in &a.levels {
                let all: Vec<ClassNo> = w.classes.keys().copied().collect();
                for n in all {
                    let mut b = [usual(w, n, level)];
                    hero::shop(w, &mut b);
                    let [b] = b;
                    println!("{}", Hero::new(w, &b).describe());
                }
            }
        }
        "fight" | "stock" => {
            let mut fights: Vec<(String, Vec<MonsterNo>)> = Vec::new();
            for m in &a.monsters {
                fights.push((m.clone(), foes(w, &l.kinds, m)?));
            }
            if a.cmd == "stock" {
                fights = stock_lairs(w);
            }
            for &level in &a.levels {
                for party in &a.parties {
                    let heroes = outfit(w, party, level, a.shield, 0)?;
                    let heroes: Vec<&Hero> = heroes.iter().collect();
                    for (what, ms) in &fights {
                        let xp: f64 = ms
                            .iter()
                            .map(|m| w.monsters[m].exp as f64 * f64::from(w.monsters[m].level))
                            .sum();
                        let t = fight(w, &heroes, ms, a.trials, a.travel);
                        row(what, level, party, &t, a.travel, xp);
                    }
                }
            }
        }
        _ => bail!(USAGE),
    }
    Ok(())
}

/// Each stock monster some lair makes, alone.
fn stock_lairs(w: &World) -> Vec<(String, Vec<MonsterNo>)> {
    use silvermere_types::enums::RoomType;
    let mut out = std::collections::BTreeMap::new();
    for r in w
        .rooms
        .values()
        .filter(|r| r.room_type == RoomType::Lair && r.maxlevel > 0)
    {
        for m in w.monsters.values() {
            if m.montype.code() as i16 == r.mongroup
                && (r.minlevel..=r.maxlevel).contains(&m.genindex)
                && m.regenhrs == 0
                && m.exp > 0
            {
                out.insert(
                    m.number,
                    format!("{} #{} ({} hp)", m.name, m.number.0, m.maxhp),
                );
            }
        }
    }
    out.into_iter().map(|(n, name)| (name, vec![n])).collect()
}

/// How fast one thread is, and how a class does over the whole ranking.
fn bench(a: &Args) -> anyhow::Result<()> {
    let s = arena::read(&a.db)?;
    let lairs = arena::lairs(&s);
    let s = std::sync::Arc::new(arena::strip(s, &Default::default()));
    let t = std::time::Instant::now();
    let mut ar = arena::Arena::new(&s)?;
    println!("a world in {:.2}s", t.elapsed().as_secs_f64());
    for p in &a.parties {
        for &level in &a.levels {
            let n = class_named(&ar.world, &p[0])?;
            let mut b = [usual(&ar.world, n, level)];
            hero::shop(&mut ar.world, &mut b);
            let [b] = b;
            let t = std::time::Instant::now();
            let h = Hero::new(&mut ar.world, &b);
            println!(
                "{}\n  made in {:.2}s",
                h.describe(),
                t.elapsed().as_secs_f64()
            );
            let t = std::time::Instant::now();
            let (mut fights, mut secs) = (0, 0);
            let mut line = String::new();
            for l in lairs
                .iter()
                .filter(|l| a.lair.map_or(l.id % a.step == 0, |n| n == l.id))
            {
                let (mut won, mut stuck) = (0, 0);
                for k in 0..a.trials {
                    let f = ar.fight(&h, l, u64::from(k) * 7919 + 17, false);
                    won += u32::from(f.won);
                    stuck += u32::from(f.stuck);
                    if a.lair.is_some() {
                        println!("{f:?}");
                    }
                    fights += 1;
                    secs += f.secs;
                }
                if stuck * 2 > a.trials {
                    println!("    no end: {} {}", l.id, l.name);
                }
                line += &format!(" {:.0}:{}", l.rating, won * 100 / a.trials);
            }
            println!(
                "  {:.0} fights a second, {} seconds each{line}",
                f64::from(fights) / t.elapsed().as_secs_f64(),
                secs / fights
            );
        }
    }
    Ok(())
}
