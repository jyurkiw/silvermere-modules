//! What each class is worth (design/power.md): every class at every even level against every
//! mix of monsters a stock lair makes. Three stages, each saved as it goes, so a run that's
//! stopped carries on: how each class is best played, all the fights, and what hunting pays.

use std::collections::{BTreeMap, HashSet};
use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Instant;

use anyhow::Context;
use silvermere_engine::WorldSnapshot;
use silvermere_types::enums::{Ability, ArmourType, Magery};
use silvermere_types::ids::{ClassNo, SpellNo};
use silvermere_types::records::{Class, Race};

use crate::arena::{Arena, Lair, lairs, read, strip};
use crate::hero::{
    Build, Gear, Hero, Order, Play, class_has, main_stats, race_of, sheet, usual_order, usual_play,
};

pub struct Opts {
    pub db: PathBuf,
    pub out: PathBuf,
    pub threads: usize,
    pub quick: bool,
    pub check: bool,
}

/// A class, or a class with one thing changed.
#[derive(Clone, Debug)]
pub struct Entry {
    pub key: String,
    pub class: ClassNo,
    /// wears this kind of armour, whatever its record says
    pub armour: Option<ArmourType>,
}

fn entries(s: &WorldSnapshot) -> Vec<Entry> {
    let mut out: Vec<Entry> = s
        .classes
        .iter()
        .map(|c| Entry {
            key: c.name.clone(),
            class: c.number,
            armour: None,
        })
        .collect();
    out.sort_by_key(|e| e.class);
    // the armour experiments
    for (name, what, armour) in [
        ("Warrior", "chain", ArmourType::Chainmail),
        ("Warrior", "padded", ArmourType::Padded),
        ("Mage", "plate", ArmourType::Platemail),
        ("Priest", "plate", ArmourType::Platemail),
    ] {
        if let Some(c) = s.classes.iter().find(|c| c.name == name) {
            out.push(Entry {
                key: format!("{name} in {what}"),
                class: c.number,
                armour: Some(armour),
            });
        }
    }
    out
}

/// Runs `f` over the jobs, each thread with a world of its own, and gives the answers in the
/// jobs' order.
fn on_all<J: Sync, R: Send>(
    what: &str,
    threads: usize,
    world: &Arc<WorldSnapshot>,
    jobs: &[J],
    f: impl Fn(&mut Arena, &J) -> R + Sync,
) -> anyhow::Result<Vec<R>> {
    let next = AtomicUsize::new(0);
    let start = Instant::now();
    let done: Mutex<Vec<Option<R>>> = Mutex::new((0..jobs.len()).map(|_| None).collect());
    std::thread::scope(|sc| -> anyhow::Result<()> {
        let hands: Vec<_> = (0..threads.max(1))
            .map(|_| {
                sc.spawn(|| -> anyhow::Result<()> {
                    let mut arena = Arena::new(world)?;
                    loop {
                        let i = next.fetch_add(1, Ordering::Relaxed);
                        let Some(j) = jobs.get(i) else { break };
                        let r = f(&mut arena, j);
                        done.lock().unwrap()[i] = Some(r);
                        let every = (jobs.len() / 10).max(1);
                        if (i + 1).is_multiple_of(every) {
                            eprintln!(
                                "  {what}: {} of {} after {:.0}s",
                                i + 1,
                                jobs.len(),
                                start.elapsed().as_secs_f64()
                            );
                        }
                    }
                    Ok(())
                })
            })
            .collect();
        for h in hands {
            h.join()
                .map_err(|_| anyhow::anyhow!("a thread fell over"))??;
        }
        Ok(())
    })?;
    Ok(done
        .into_inner()
        .unwrap()
        .into_iter()
        .map(|r| r.expect("every job done"))
        .collect())
}

/// The class as the entry has it, for as long as `f` runs.
fn as_entry<R>(a: &mut Arena, e: &Entry, f: impl FnOnce(&mut Arena) -> R) -> R {
    let was = a.world.classes[&e.class].armour;
    if let Some(k) = e.armour {
        a.world.classes.get_mut(&e.class).unwrap().armour = k;
    }
    let r = f(a);
    a.world.classes.get_mut(&e.class).unwrap().armour = was;
    r
}

/// A number from what's fighting what, and which try it is.
fn seed(stage: u64, level: u16, lair: usize, k: u32) -> u64 {
    let mut h = 0xcbf2_9ce4_8422_2325u64;
    for v in [stage, u64::from(level), lair as u64, u64::from(k)] {
        for b in v.to_le_bytes() {
            h = (h ^ u64::from(b)).wrapping_mul(0x0100_0000_01b3);
        }
    }
    h
}

const PILOT: u64 = 1;
const REAL: u64 = 2;
const PAY: u64 = 3;

/// The share of fights won over some lairs.
fn score(a: &mut Arena, h: &Hero, panel: &[&Lair], tries: u32) -> f64 {
    let mut won = 0u32;
    for l in panel {
        for k in 0..tries {
            let s = seed(PILOT, h.build.level, l.id, k);
            won += u32::from(a.fight(h, l, s, false).won);
        }
    }
    f64::from(won) / (panel.len() as f64 * f64::from(tries))
}

/// The lairs round the place where a hero wins half.
fn panel<'a>(a: &mut Arena, h: &Hero, all: &'a [Lair], n: usize) -> Vec<&'a Lair> {
    let sample: Vec<&Lair> = all.iter().step_by(9).collect();
    let mut wins = Vec::new();
    for l in &sample {
        let w = (0..6)
            .filter(|&k| {
                let s = seed(PILOT, h.build.level, l.id, 1000 + k);
                a.fight(h, l, s, false).won
            })
            .count();
        wins.push(w as f64 / 6.0);
    }
    // the cut with the most wins below it and losses above
    let mut best = (f64::MIN, 0);
    for cut in 0..=wins.len() {
        let v = wins[..cut].iter().sum::<f64>() + wins[cut..].iter().map(|w| 1.0 - w).sum::<f64>();
        if v > best.0 {
            best = (v, cut);
        }
    }
    let mid = (best.1 * 9).min(all.len());
    // twice as wide as it's many, every second one
    let from = mid.saturating_sub(n).min(all.len().saturating_sub(2 * n));
    all[from..].iter().step_by(2).take(n).collect()
}

fn orders(c: &Class, e: &Entry) -> Vec<Order> {
    let mut stats = main_stats(c);
    if e.armour.is_some() && !stats.contains(&0) {
        // a caster in plate has to carry it
        stats.push(0);
    }
    fn all(left: &[usize]) -> Vec<Vec<usize>> {
        if left.is_empty() {
            return vec![vec![]];
        }
        let mut out = Vec::new();
        for (i, &x) in left.iter().enumerate() {
            let mut rest = left.to_vec();
            rest.remove(i);
            for mut t in all(&rest) {
                t.insert(0, x);
                out.push(t);
            }
        }
        out
    }
    let mut out = vec![usual_order(c)];
    for first in all(&stats) {
        for deep in [false, true] {
            let o = Order {
                first: first.clone(),
                deep,
            };
            if !out.contains(&o) {
                out.push(o);
            }
        }
    }
    out
}

fn build<'a>(
    races: impl IntoIterator<Item = &'a Race>,
    c: &Class,
    level: u16,
    order: &Order,
    gear: Gear,
    play: &Play,
) -> Build {
    Build {
        order: order.clone(),
        gear,
        play: play.clone(),
        ..crate::hero::build(c, race_of(races, c), level)
    }
}

/// How a class at a level is best played: one thing after another tried against how it plays
/// already, and kept if it clearly wins more.
fn best_play(
    a: &mut Arena,
    c: &Class,
    level: u16,
    order: &Order,
    all: &[Lair],
    quick: bool,
) -> Build {
    let (n, tries) = if quick { (16, 6) } else { (40, 16) };
    let usual = build(
        a.world.races.values(),
        c,
        level,
        order,
        Gear::Best,
        &usual_play(c),
    );
    let hero = a.hero(&usual);
    let panel = panel(a, &hero, all, n);
    let mut best = (score(a, &hero, &panel, tries), hero);
    const CLEAR: f64 = 0.015;
    if !best.1.bolts.is_empty() || !best.1.areas.is_empty() {
        // asked first and again last, since what it holds may change the answer
        let mut h = best.1.clone();
        h.build.play.magic = !h.build.play.magic;
        let v = score(a, &h, &panel, tries);
        if v > best.0 + CLEAR {
            best = (v, h);
        }
    }
    let stealth = class_has(c, Ability::ClassStealth);
    let mut gears = vec![(Gear::Best, "attack"), (Gear::Shield, "attack")];
    if stealth {
        gears.push((Gear::Stab, "attack"));
    }
    for (a, w) in [
        (Ability::Punch, "punch"),
        (Ability::Kick, "kick"),
        (Ability::Jumpkick, "jumpkick"),
    ] {
        if class_has(c, a) {
            gears.push((Gear::Bare, w));
        }
    }
    for (gear, word) in gears {
        for stab in if stealth {
            vec![true, false]
        } else {
            vec![false]
        } {
            let play = Play {
                word: word.into(),
                stab,
                ..best.1.build.play.clone()
            };
            let b = build(a.world.races.values(), c, level, order, gear, &play);
            if b.gear == best.1.build.gear && b.play == best.1.build.play {
                continue;
            }
            let h = a.hero(&b);
            let v = score(a, &h, &panel, tries);
            if v > best.0 + CLEAR {
                best = (v, h);
            }
        }
    }
    let mut plays: Vec<Play> = Vec::new();
    let now = best.1.build.play.clone();
    if now.word == "attack" {
        for (a, w) in [(Ability::Bash, "bash"), (Ability::Smash, "smash")] {
            if class_has(c, a) {
                plays.push(Play {
                    word: w.into(),
                    ..now.clone()
                });
            }
        }
    }
    for p in plays {
        let mut h = best.1.clone();
        h.build.play = p;
        let v = score(a, &h, &panel, tries);
        if v > best.0 + CLEAR {
            best = (v, h);
        }
    }
    if !best.1.bolts.is_empty() || !best.1.areas.is_empty() {
        let mut h = best.1.clone();
        h.build.play.magic = !h.build.play.magic;
        let v = score(a, &h, &panel, tries);
        if v > best.0 + CLEAR {
            best = (v, h);
        }
    }
    let from = best.1.clone();
    for s in &from.hinders {
        let mut h = from.clone();
        h.build.play.opener = Some(s.number);
        let v = score(a, &h, &panel, tries);
        if v > best.0 + CLEAR {
            best = (v, h);
        }
    }
    best.1.build
}

fn play_line(key: &str, b: &Build) -> String {
    format!(
        "{key},{},{},{:?},{},{},{},{}",
        b.level,
        b.order.name(),
        b.gear,
        b.play.word,
        b.play.stab,
        b.play.magic,
        b.play.opener.map_or(0, |s| s.0)
    )
}

fn read_play(line: &str, s: &WorldSnapshot, es: &[Entry]) -> Option<(String, Build)> {
    let f: Vec<&str> = line.split(',').collect();
    let e = es.iter().find(|e| e.key == f[0])?;
    let c = s.classes.iter().find(|c| c.number == e.class)?;
    let opener: i16 = f.get(7)?.parse().ok()?;
    let play = Play {
        word: f[4].into(),
        stab: f[5] == "true",
        magic: f[6] == "true",
        save: false,
        opener: (opener != 0).then_some(SpellNo(opener)),
    };
    let order = Order::parse(f[2])?;
    let b = build(
        &s.races,
        c,
        f[1].parse().ok()?,
        &order,
        Gear::parse(f[3])?,
        &play,
    );
    Some((e.key.clone(), b))
}

/// What one class at one level did in one lair.
#[derive(Clone, Copy, Default, Debug, PartialEq)]
pub struct Row {
    pub fights: u32,
    pub won: u32,
    pub stuck: u32,
    pub secs: f64,
    pub lost: f64,
}

fn many(a: &mut Arena, h: &Hero, l: &Lair, from: u32, to: u32, r: &mut Row) {
    for k in from..to {
        let f = a.fight(h, l, seed(REAL, h.build.level, l.id, k), false);
        r.fights += 1;
        r.won += u32::from(f.won);
        r.stuck += u32::from(f.stuck);
        if f.won {
            r.secs += f64::from(f.secs);
            r.lost += f.lost;
        }
    }
}

fn settle(a: &mut Arena, h: &Hero, l: &Lair, quick: bool) -> Row {
    let mut r = Row::default();
    if quick {
        many(a, h, l, 0, 12, &mut r);
        return r;
    }
    many(a, h, l, 0, 50, &mut r);
    // fifty in a row settles it; the nearer to three in four, the more
    if r.won > 0 && r.won < r.fights && r.stuck * 2 < r.fights {
        many(a, h, l, 50, 200, &mut r);
        let p = f64::from(r.won) / f64::from(r.fights);
        if (0.55..0.92).contains(&p) {
            many(a, h, l, 200, 1000, &mut r);
        }
    }
    r
}

fn append(path: &Path) -> anyhow::Result<std::fs::File> {
    Ok(std::fs::OpenOptions::new()
        .create(true)
        .append(true)
        .open(path)?)
}

/// The rows of a file already written, if they're about these same lairs.
fn have(path: &Path, about: &str) -> anyhow::Result<Vec<String>> {
    let Ok(text) = std::fs::read_to_string(path) else {
        std::fs::write(path, format!("{about}\n"))?;
        return Ok(vec![]);
    };
    let mut it = text.lines();
    let first = it.next().unwrap_or_default();
    if first != about {
        anyhow::bail!(
            "{} is from another run ({first}): give another --out, or move it away",
            path.display()
        );
    }
    Ok(it.map(str::to_string).collect())
}

pub fn run(o: &Opts) -> anyhow::Result<()> {
    let full = read(&o.db)?;
    let all = lairs(&full);
    let es = entries(&full);
    let world = Arc::new(strip(full, &Default::default()));
    if o.check {
        return check(o, &world, &all, &es);
    }
    std::fs::create_dir_all(&o.out)?;
    let start = Instant::now();
    let levels: Vec<u16> = if o.quick {
        vec![10, 20, 30, 40, 50]
    } else {
        (1..=25).map(|l| l * 2).collect()
    };
    let about = {
        let mut h = 0u64;
        for l in &all {
            for k in &l.kinds {
                h = h.wrapping_mul(1_000_003).wrapping_add(k.0 as u64);
            }
            h = h.wrapping_mul(31).wrapping_add(l.size as u64);
        }
        let how = if o.quick { "quick" } else { "full" };
        format!("# {how}, {} lairs, {h:016x}", all.len())
    };
    let class = |e: &Entry| world.classes.iter().find(|c| c.number == e.class).unwrap();

    // the lairs, for the report
    {
        let mut f = std::fs::File::create(o.out.join("lairs.csv"))?;
        for l in &all {
            let name = l.name.replace(',', " ");
            writeln!(
                f,
                "{},{:.3},{},{:.0},{name}",
                l.id, l.rating, l.rooms, l.exp
            )?;
        }
    }

    // 1: the stats and the way of playing
    let path = o.out.join("plays.csv");
    let mut plays: BTreeMap<(String, u16), Build> = have(&path, &about)?
        .iter()
        .filter_map(|l| read_play(l, &world, &es))
        .map(|(k, b)| ((k, b.level), b))
        .collect();
    let want: Vec<&Entry> = es
        .iter()
        .filter(|e| {
            levels
                .iter()
                .any(|&l| !plays.contains_key(&(e.key.clone(), l)))
        })
        .collect();
    if !want.is_empty() {
        eprintln!("how each class is best played");
        let pilot: Vec<u16> = if o.quick {
            vec![20, 40]
        } else {
            vec![8, 16, 26, 36, 48]
        };
        let (n, tries) = if o.quick { (16, 4) } else { (40, 12) };
        let trials: Vec<(&Entry, u16)> = want
            .iter()
            .flat_map(|e| pilot.iter().map(move |&l| (*e, l)))
            .collect();
        let mut order: BTreeMap<String, Order> = BTreeMap::new();
        // how it plays while its stats are chosen: as usual, and then as it was found to play best
        let mut playing: Vec<Build> = trials
            .iter()
            .map(|(e, l)| {
                let c = class(e);
                build(
                    &world.races,
                    c,
                    *l,
                    &usual_order(c),
                    Gear::Best,
                    &usual_play(c),
                )
            })
            .collect();
        for pass in 1..=2 {
            let some: Vec<usize> = (0..trials.len()).collect();
            // the lairs to try on, once for each class and level
            let panels = on_all("lairs to try on", o.threads, &world, &some, |a, &j| {
                as_entry(a, trials[j].0, |a| {
                    let h = a.hero(&playing[j]);
                    panel(a, &h, &all, n)
                        .iter()
                        .map(|l| l.id)
                        .collect::<Vec<_>>()
                })
            })?;
            let mut tests: Vec<(usize, Order)> = Vec::new();
            for (j, (e, _)) in trials.iter().enumerate() {
                tests.extend(orders(class(e), e).into_iter().map(|o| (j, o)));
            }
            let got = on_all("stats", o.threads, &world, &tests, |a, (j, order)| {
                as_entry(a, trials[*j].0, |a| {
                    let b = Build {
                        order: order.clone(),
                        ..playing[*j].clone()
                    };
                    let h = a.hero(&b);
                    let on: Vec<&Lair> = panels[*j].iter().map(|&i| &all[i]).collect();
                    score(a, &h, &on, tries)
                })
            })?;
            let mut f = append(&o.out.join("orders.csv"))?;
            for e in &want {
                let mut sum: BTreeMap<Order, Vec<f64>> = BTreeMap::new();
                for ((j, ord), v) in tests.iter().zip(&got) {
                    if trials[*j].0.key == e.key {
                        sum.entry(ord.clone()).or_default().push(*v);
                    }
                }
                for (ord, v) in &sum {
                    let v: Vec<String> = v.iter().map(|v| format!("{v:.3}")).collect();
                    writeln!(f, "{pass},{},{},{}", e.key, ord.name(), v.join(","))?;
                }
                let mean = |v: &[f64]| v.iter().sum::<f64>() / v.len() as f64;
                let best = sum
                    .iter()
                    .max_by(|a, b| mean(a.1).total_cmp(&mean(b.1)))
                    .unwrap();
                order.insert(e.key.clone(), best.0.clone());
            }
            if pass == 1 {
                playing = on_all(
                    "play, to begin with",
                    o.threads,
                    &world,
                    &trials,
                    |a, (e, l)| {
                        as_entry(a, e, |a| {
                            best_play(a, class(e), *l, &order[&e.key], &all, true)
                        })
                    },
                )?;
            }
        }
        let jobs: Vec<(&Entry, u16)> = want
            .iter()
            .flat_map(|e| levels.iter().map(move |&l| (*e, l)))
            .filter(|(e, l)| !plays.contains_key(&(e.key.clone(), *l)))
            .collect();
        let got = on_all("play", o.threads, &world, &jobs, |a, (e, l)| {
            as_entry(a, e, |a| {
                best_play(a, class(e), *l, &order[&e.key], &all, o.quick)
            })
        })?;
        let mut f = append(&path)?;
        for ((e, l), b) in jobs.iter().zip(got) {
            writeln!(f, "{}", play_line(&e.key, &b))?;
            plays.insert((e.key.clone(), *l), b);
        }
    }

    // the characters
    let jobs: Vec<(&Entry, u16)> = es
        .iter()
        .flat_map(|e| levels.iter().map(move |&l| (e, l)))
        .collect();
    let heroes = on_all("characters", o.threads, &world, &jobs, |a, (e, l)| {
        as_entry(a, e, |a| {
            let h = a.hero(&plays[&(e.key.clone(), *l)]);
            let id = h.enter(&mut a.world, "Ada");
            let s = sheet(
                &a.world,
                id,
                &h.character,
                silvermere_rules::combat::Move::Attack,
            );
            h.leave(&mut a.world, id);
            (h, s)
        })
    })?;
    {
        let mut f = std::fs::File::create(o.out.join("heroes.txt"))?;
        let mut g = std::fs::File::create(o.out.join("sheets.csv"))?;
        for ((e, l), (h, s)) in jobs.iter().zip(&heroes) {
            let p = &h.build.play;
            let opener = p
                .opener
                .and_then(|n| h.hinders.iter().find(|s| s.number == n));
            writeln!(
                f,
                "[{}] {}; {}{}{}{}",
                e.key,
                h.describe(),
                p.word,
                if p.stab { ", from hiding" } else { "" },
                if p.magic { ", with spells" } else { "" },
                opener.map_or(String::new(), |s| format!(", opens with {}", s.name)),
            )?;
            writeln!(
                g,
                "{},{l},{},{},{},{},{},{:.2},{:.4}",
                e.key, h.character.maxhp, s.ac, s.dr, s.dodge, s.crit, s.hurts, s.takes
            )?;
        }
    }

    // 2: every fight
    let path = o.out.join("fights.csv");
    let mut rows: BTreeMap<(usize, usize), Row> = BTreeMap::new();
    let index: BTreeMap<(String, u16), usize> = jobs
        .iter()
        .enumerate()
        .map(|(i, (e, l))| ((e.key.clone(), *l), i))
        .collect();
    for l in have(&path, &about)? {
        let f: Vec<&str> = l.split(',').collect();
        let bad = || format!("{}: {l}", path.display());
        let n = |i: usize| {
            f.get(i)
                .and_then(|x| x.parse::<f64>().ok())
                .with_context(bad)
        };
        let Some(&h) = index.get(&(f[0].to_string(), n(1)? as u16)) else {
            continue;
        };
        let r = Row {
            fights: n(3)? as u32,
            won: n(4)? as u32,
            stuck: n(5)? as u32,
            secs: n(6)?,
            lost: n(7)?,
        };
        rows.insert((h, n(2)? as usize), r);
    }
    let done: HashSet<(usize, usize)> = rows.keys().copied().collect();
    // a handful of lairs a job, a hero's spread over the threads
    let mut work: Vec<(usize, Vec<usize>)> = Vec::new();
    for h in 0..jobs.len() {
        let left: Vec<usize> = (0..all.len())
            .filter(|l| !done.contains(&(h, *l)))
            .collect();
        work.extend(left.chunks(16).map(|c| (h, c.to_vec())));
    }
    if !work.is_empty() {
        eprintln!("the fights: {} against {} lairs", jobs.len(), all.len());
        let file = Mutex::new(append(&path)?);
        let got = on_all("fights", o.threads, &world, &work, |a, (h, ls)| {
            let out: Vec<(usize, Row)> = ls
                .iter()
                .map(|&l| (l, settle(a, &heroes[*h].0, &all[l], o.quick)))
                .collect();
            let (e, level) = &jobs[*h];
            let mut text = String::new();
            for (l, r) in &out {
                text += &format!(
                    "{},{level},{l},{},{},{},{:.0},{:.4}\n",
                    e.key, r.fights, r.won, r.stuck, r.secs, r.lost
                );
            }
            file.lock().unwrap().write_all(text.as_bytes()).unwrap();
            out
        })?;
        for ((h, _), out) in work.iter().zip(got) {
            rows.extend(out.into_iter().map(|(l, r)| ((*h, l), r)));
        }
    }

    // 3: what hunting pays, where it's safe
    let path = o.out.join("pay.csv");
    let done: HashSet<(String, String, String)> = have(&path, &about)?
        .iter()
        .filter_map(|l| {
            let mut f = l.split(',').map(str::to_string);
            Some((f.next()?, f.next()?, f.next()?))
        })
        .collect();
    let work: Vec<(usize, usize)> = rows
        .iter()
        .filter(|(_, r)| f64::from(r.won) >= 0.95 * f64::from(r.fights))
        .map(|(k, _)| *k)
        .filter(|(h, l)| {
            let (e, level) = &jobs[*h];
            !done.contains(&(e.key.clone(), level.to_string(), l.to_string()))
        })
        .collect();
    if !work.is_empty() {
        eprintln!("what hunting pays");
        let file = Mutex::new(append(&path)?);
        let n = if o.quick { 2 } else { 6 };
        on_all("hunting", o.threads, &world, &work, |a, (h, l)| {
            let hero = &heroes[*h].0;
            let (mut exp, mut secs) = (0.0, 0.0);
            for k in 0..n {
                let s = seed(PAY, hero.build.level, *l, k);
                let f = a.fight(hero, &all[*l], s, true);
                exp += f.exp;
                secs += f64::from(f.secs + f.rest);
            }
            let (e, level) = &jobs[*h];
            let n = f64::from(n);
            let text = format!("{},{level},{l},{:.0},{:.1}\n", e.key, exp / n, secs / n);
            file.lock().unwrap().write_all(text.as_bytes()).unwrap();
        })?;
    }
    let fights: u64 = rows.values().map(|r| u64::from(r.fights)).sum();
    eprintln!(
        "{fights} fights, {:.0} minutes",
        start.elapsed().as_secs_f64() / 60.0
    );
    Ok(())
}

/// The same fights on one thread and on many, and in another order, must go the same way.
fn check(o: &Opts, world: &Arc<WorldSnapshot>, all: &[Lair], es: &[Entry]) -> anyhow::Result<()> {
    let class = |e: &Entry| world.classes.iter().find(|c| c.number == e.class).unwrap();
    let mut jobs: Vec<(&Entry, usize)> = Vec::new();
    for e in es {
        jobs.extend((0..all.len()).step_by(29).map(|l| (e, l)));
    }
    let go = |threads: usize, jobs: &[(&Entry, usize)]| {
        on_all("check", threads, world, jobs, |a, (e, l)| {
            as_entry(a, e, |a| {
                let c = class(e);
                let b = build(
                    &world.races,
                    c,
                    24,
                    &usual_order(c),
                    Gear::Best,
                    &usual_play(c),
                );
                let h = a.hero(&b);
                (0..6)
                    .map(|k| a.fight(&h, &all[*l], seed(REAL, 24, *l, k), k % 2 == 0))
                    .collect::<Vec<_>>()
            })
        })
    };
    let one = go(1, &jobs)?;
    let many = go(o.threads, &jobs)?;
    let back: Vec<_> = jobs.iter().rev().copied().collect();
    let mut turned = go(o.threads, &back)?;
    turned.reverse();
    let mut bad = 0;
    for (i, (e, l)) in jobs.iter().enumerate() {
        if one[i] != many[i] || one[i] != turned[i] {
            bad += 1;
            if bad <= 5 {
                println!("{} in lair {l} ({}):", e.key, all[*l].name);
                println!("  {:?}\n  {:?}\n  {:?}", one[i], many[i], turned[i]);
            }
        }
    }
    println!(
        "{} fights on 1 thread, on {}, and in turned order: {bad} of {} sets differ",
        jobs.len() * 6,
        o.threads,
        jobs.len()
    );
    anyhow::ensure!(bad == 0, "the fights aren't repeatable");
    Ok(())
}

/// Whether a class has magic of its own: what "party basis" goes by in the report.
pub fn full_caster(c: &Class) -> bool {
    c.magelvl >= 3 && c.magery != Magery::Kai
}
