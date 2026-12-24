//! Many nights at once: every party of a file at every level, each night in a world of its own,
//! so how many cores there are changes nothing but the wait.

use std::fmt::Write as _;
use std::path::Path;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};

use anyhow::Context;
use silvermere_engine::{SeededRng, WorldSnapshot};

use crate::hero::{Hero, hush};
use crate::party::{Party, Plan, outfit};
use crate::walk::{self, Night};
use crate::world::{Loaded, load};

pub struct Opts<'a> {
    pub repo: &'a Path,
    pub stock: &'a WorldSnapshot,
    pub mudplay: &'a Path,
    pub out: &'a Path,
    pub threads: usize,
}

/// Runs the jobs on some threads, and gives the answers in the jobs' order.
fn on_all<J: Sync, R: Send>(
    threads: usize,
    jobs: &[J],
    f: impl Fn(usize, &J) -> anyhow::Result<R> + Sync,
) -> anyhow::Result<Vec<R>> {
    let next = AtomicUsize::new(0);
    let done: Mutex<Vec<Option<R>>> = Mutex::new((0..jobs.len()).map(|_| None).collect());
    std::thread::scope(|sc| -> anyhow::Result<()> {
        let hands: Vec<_> = (0..threads.clamp(1, jobs.len().max(1)))
            .map(|hand| {
                let (next, done, f) = (&next, &done, &f);
                sc.spawn(move || -> anyhow::Result<()> {
                    loop {
                        let at = next.fetch_add(1, Ordering::Relaxed);
                        let Some(j) = jobs.get(at) else { break };
                        let r = f(hand, j)?;
                        done.lock().unwrap()[at] = Some(r);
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
    let done = done.into_inner().unwrap();
    Ok(done.into_iter().map(|r| r.expect("done")).collect())
}

/// One party at one level.
struct Case<'a> {
    party: &'a Party,
    level: u16,
    heroes: Vec<Hero>,
    nights: Vec<Night>,
}

pub fn run(plan: &Plan, o: &Opts) -> anyhow::Result<()> {
    let path = walk::read_loop(o.mudplay, &plan.path)?;
    let world = |hand: usize, seed: u64| -> anyhow::Result<Loaded> {
        let dir = format!("silvermere-balance-{}-{hand}", std::process::id());
        let dir = std::env::temp_dir().join(dir);
        let mut l = load(o.repo, o.stock, &plan.packs, &dir, seed)?;
        let _ = std::fs::remove_dir_all(&dir);
        hush(&mut l.world);
        Ok(l)
    };
    let odd = walk::check(&world(0, 1)?.world, &path)?;
    println!(
        "{}: {}, {} steps; {} nights of {} hours each",
        plan.name,
        path.name,
        path.rooms.len(),
        plan.nights,
        plan.hours
    );
    for x in odd {
        println!("  {x}");
    }

    let what: Vec<(&Party, u16)> = (plan.levels.iter())
        .flat_map(|&l| plan.parties.iter().map(move |p| (p, l)))
        .collect();
    let mut cases: Vec<Case> = on_all(o.threads, &what, |hand, &(party, level)| {
        Ok(Case {
            party,
            level,
            heroes: outfit(&mut world(hand, 1)?.world, party, level)?,
            nights: vec![],
        })
    })?;
    let start = std::time::Instant::now();
    tune(&mut cases, plan, o, &path, &world)?;
    // each character once, and not again in every party it's in
    let mut said = std::collections::BTreeSet::new();
    for h in cases.iter().flat_map(|c| &c.heroes) {
        let d = h.describe();
        if said.insert(d.clone()) {
            println!("  {d}");
        }
    }

    let one = plan.nights == 1 && cases.len() == 1;
    let jobs: Vec<(usize, u32)> = (0..cases.len())
        .flat_map(|c| (0..plan.nights).map(move |n| (c, n)))
        .collect();
    let secs = (plan.hours * 3600.0) as u32;
    let nights = on_all(o.threads, &jobs, |hand, &(c, n)| {
        let mut l = world(hand, u64::from(n) + 1)?;
        l.world.rng = SeededRng::new(u64::from(n) + 1);
        Ok(walk::night(
            &mut l.world,
            &path,
            &cases[c].heroes,
            secs,
            one,
        ))
    })?;
    for ((c, _), n) in jobs.iter().zip(nights) {
        cases[*c].nights.push(n);
    }
    println!(
        "{} nights, and those to choose spells by, in {:.0}s on {} threads\n",
        jobs.len(),
        start.elapsed().as_secs_f64(),
        o.threads
    );
    let first = plan.parties[0].name.as_str();
    for c in &cases {
        let base = (cases.iter()).find(|b| b.level == c.level && b.party.name == first);
        print!("{}", tell(c, base.unwrap_or(c)));
    }
    std::fs::create_dir_all(o.out)?;
    let file = o
        .out
        .join(format!("nights-{}.csv", plan.name.replace(' ', "-")));
    std::fs::write(&file, csv(&cases, plan.hours)).with_context(|| file.display().to_string())?;
    println!("\nevery night: {}", file.display());
    Ok(())
}

/// Nights to choose by, and where their dice begin: not the ones that count.
const TRIES: u32 = 8;
const TRY_SEED: u64 = 10_000;

/// Some lasting spells cost so much mana that the whole party sits and waits for it. Whoever has a
/// dear one tries some nights without, and stays with what pays the party more: a player would.
fn tune(
    cases: &mut [Case],
    plan: &Plan,
    o: &Opts,
    path: &walk::Loop,
    world: &(impl Fn(usize, u64) -> anyhow::Result<Loaded> + Sync),
) -> anyhow::Result<()> {
    let secs = (plan.hours * 3600.0) as u32;
    let w = &world(0, 1)?.world;
    let most = cases.iter().map(|c| c.heroes.len()).max().unwrap_or(0);
    // one place in the party after another, in all the parties at once
    for i in 0..most {
        let mut trials: Vec<(usize, Vec<Hero>)> = Vec::new();
        for (at, c) in cases.iter().enumerate() {
            let Some(h) = c.heroes.get(i) else { continue };
            let cheap: Vec<_> = (h.buffs.iter())
                .filter(|s| !h.dear(w, s))
                .cloned()
                .collect();
            if cheap.len() < h.buffs.len() {
                let mut without = c.heroes.clone();
                without[i].buffs = cheap;
                trials.push((at, c.heroes.clone()));
                trials.push((at, without));
            }
        }
        let jobs: Vec<(usize, u32)> = (0..trials.len())
            .flat_map(|t| (0..TRIES).map(move |n| (t, n)))
            .collect();
        let paid = on_all(o.threads, &jobs, |hand, &(t, n)| {
            let seed = TRY_SEED + u64::from(n);
            let mut l = world(hand, seed)?;
            l.world.rng = SeededRng::new(seed);
            let n = walk::night(&mut l.world, path, &trials[t].1, secs, false);
            Ok(n.members.iter().map(|m| m.exp).sum::<f64>())
        })?;
        let sums: Vec<f64> = (paid.chunks(TRIES as usize))
            .map(|c| c.iter().sum())
            .collect();
        for (pair, sum) in trials.chunks(2).zip(sums.chunks(2)) {
            if sum[1] > sum[0] {
                cases[pair[0].0].heroes = pair[1].1.clone();
            }
        }
    }
    Ok(())
}

fn mean(v: &[f64]) -> f64 {
    v.iter().sum::<f64>() / v.len().max(1) as f64
}

/// How far a mean may be off, 95 times in 100.
fn give(v: &[f64]) -> f64 {
    let m = mean(v);
    let var = v.iter().map(|x| (x - m).powi(2)).sum::<f64>() / (v.len().max(2) - 1) as f64;
    1.96 * (var / v.len().max(1) as f64).sqrt()
}

fn party_exp(c: &Case) -> Vec<f64> {
    (c.nights.iter())
        .map(|n| n.members.iter().map(|m| m.exp).sum())
        .collect()
}

/// A case against the first party at its level, whose nights had the same dice to begin with.
fn tell(c: &Case, base: &Case) -> String {
    let mut out = String::new();
    let exp = party_exp(c);
    let of = |f: fn(&Night) -> f64| mean(&c.nights.iter().map(f).collect::<Vec<_>>());
    let against = if std::ptr::eq(c, base) {
        "what the others are measured by".to_string()
    } else {
        let b = party_exp(base);
        let by: Vec<f64> = exp.iter().zip(&b).map(|(x, y)| x - y).collect();
        let whole = mean(&b).max(1.0) / 100.0;
        format!(
            "{:+.0}% (give or take {:.0})",
            mean(&by) / whole,
            give(&by) / whole
        )
    };
    let _ = writeln!(
        out,
        "L{:<3}{}: {:.0} xp a night, {against}; {:.0} gold, {:.1} laps",
        c.level,
        c.party.name,
        mean(&exp),
        of(|n| n.members.iter().map(|m| m.gold).sum()),
        of(|n| n.laps)
    );
    for i in 0..c.heroes.len() {
        let ms: Vec<_> = c.nights.iter().map(|n| &n.members[i]).collect();
        let all =
            |f: &dyn Fn(&walk::Member) -> f64| mean(&ms.iter().map(|m| f(m)).collect::<Vec<_>>());
        let _ = writeln!(
            out,
            "     {} {:<12} {:>8.0} xp, lasted {:>2} of {}, attacked {:>5.0}s, {:>4.0} stabs, load {:>2.0}%",
            if c.party.test == Some(i) { ">" } else { " " },
            ms[0].class,
            all(&|m| m.exp),
            ms.iter().filter(|m| m.lost.is_none()).count(),
            ms.len(),
            all(&|m| f64::from(m.hunted)),
            all(&|m| f64::from(m.stabs)),
            all(&|m| m.load() as f64)
        );
    }
    out
}

fn csv(cases: &[Case], hours: f64) -> String {
    let mut out =
        "party,level,night,laps,kills,fighting,resting,walking,member,class,test,exp,gold,\
                   hours,end,attacked,stabs,load\n"
            .to_string();
    for c in cases {
        for (k, n) in c.nights.iter().enumerate() {
            for (i, m) in n.members.iter().enumerate() {
                let (up, end) = m.lost.map_or((hours, "lasted"), |(t, _, how)| {
                    (f64::from(t) / 3600.0, how)
                });
                let _ = writeln!(
                    out,
                    "\"{}\",{},{},{:.2},{},{},{},{},{},{},{},{:.0},{:.2},{up:.3},{end},{},{},{}",
                    c.party.name,
                    c.level,
                    k + 1,
                    n.laps,
                    n.kills,
                    n.fighting,
                    n.resting,
                    n.walking,
                    i + 1,
                    m.class,
                    c.party.test == Some(i),
                    m.exp,
                    m.gold,
                    m.hunted,
                    m.stabs,
                    m.load()
                );
            }
        }
    }
    out
}
