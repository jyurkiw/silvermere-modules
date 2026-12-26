//! Many nights at once: every party of a file at every level, each night in a world of its own,
//! so how many cores there are changes nothing but the wait.

use std::fmt::Write as _;
use std::path::Path;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};

use anyhow::Context;
use silvermere_engine::{SeededRng, World, WorldSnapshot};
use silvermere_types::enums::{Ability, SpellTarget};
use silvermere_types::ids::SpellNo;
use silvermere_types::records::Spell;

use crate::hero::{Hero, bard, hinders, hush, lifts};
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
    let stock = if plan.rooms.is_empty() {
        Some(walk::read_loop(o.mudplay, &plan.path)?)
    } else {
        None
    };
    let world = |hand: usize, seed: u64| -> anyhow::Result<Loaded> {
        let dir = format!("silvermere-balance-{}-{hand}", std::process::id());
        let dir = std::env::temp_dir().join(dir);
        let mut l = load(
            o.repo,
            o.stock,
            &plan.packs,
            &dir,
            seed,
            crate::party::defaults().realm.bosses,
        )?;
        let _ = std::fs::remove_dir_all(&dir);
        hush(&mut l.world);
        Ok(l)
    };
    let first = world(0, 1)?;
    let path = match stock {
        Some(l) => l,
        // a loop through a pack's own rooms
        None => walk::Loop {
            name: plan.path.clone(),
            rooms: (plan.rooms.iter())
                .map(|n| {
                    let at = first.rooms.iter().find(|r| r.0 == *n);
                    at.map(|r| r.1)
                        .with_context(|| format!("no pack here has a room `{n}`"))
                })
                .collect::<anyhow::Result<_>>()?,
        },
    };
    let path = walk::joined(&first.world, path);
    let odd = walk::check(&first.world, &path)?;
    drop(first);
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
            heroes: outfit(&mut world(hand, 1)?.world, party, level, &[], &[])?,
            nights: vec![],
        })
    })?;
    let start = std::time::Instant::now();
    let tried = tune(&mut cases, plan, o, &path, &world)?;
    std::fs::create_dir_all(o.out)?;
    let name = plan.name.replace(' ', "-");
    std::fs::write(o.out.join(format!("tried-{name}.txt")), tried)?;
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
        for h in c.heroes.iter().filter(|h| !h.gifts.is_empty()) {
            let to = gifts(h, &c.heroes);
            println!("L{:<3}{}: {} keeps up {to}", c.level, c.party.name, h.name);
        }
        for h in (c.heroes.iter()).filter(|h| h.build.play.opener.is_some()) {
            println!(
                "L{:<3}{}: {} casts {}",
                c.level,
                c.party.name,
                h.name,
                opens(h)
            );
        }
    }
    for c in &cases {
        let base = (cases.iter()).find(|b| b.level == c.level && b.party.name == first);
        print!("{}", tell(c, base.unwrap_or(c)));
    }
    let file = o.out.join(format!("nights-{name}.csv"));
    std::fs::write(&file, csv(&cases, plan.hours)).with_context(|| file.display().to_string())?;
    println!("\nevery night: {}", file.display());
    Ok(())
}

/// Nights to choose by, and where their dice begin: not the ones that count.
const TRIES: u32 = 8;
const TRY_SEED: u64 = 10_000;

/// The ways a member could use its mana for lasting spells: all it can keep on itself, only what
/// costs under a quarter of the mana that comes back, and that with blessings for the others, until
/// all that comes back is spent.
fn ways(w: &mut World, party: &[Hero], i: usize) -> Vec<Hero> {
    let h = &party[i];
    if party.len() > 1 && bard(&w.classes[&h.build.class]) {
        let sets = songs(w, party, i);
        if !sets.is_empty() {
            return sets;
        }
    }
    let mut out = vec![h.clone()];
    let mut cheap = h.clone();
    cheap.buffs.retain(|s| h.upkeep(w, s) < 0.25);
    if cheap.buffs.len() < h.buffs.len() {
        out.push(cheap);
    }
    let mut could: Vec<(f64, f64, usize, Spell)> = Vec::new();
    for s in &h.lasting {
        let all = matches!(s.target, SpellTarget::FullParty | SpellTarget::DivParty);
        let cost = h.upkeep(w, s);
        for (k, other) in party.iter().enumerate() {
            if k != i
                && let Some(g) = h.helps(w, other, s)
            {
                could.push((g, if all { cost / 2.0 } else { cost }, k, s.clone()));
            }
        }
    }
    // two spells of one kind: the better is there already
    let ends = |s: &Spell, t: &Spell| {
        (s.abilities.iter()).any(|a| a.0 == Ability::RemoveSpell && a.1 == t.number.0)
    };
    let own = out[out.len() - 1].clone();
    let spent: f64 = own.buffs.iter().map(|s| h.upkeep(w, s)).sum();
    // the most help for the mana, with what its own leave; or the strongest first, before its own
    for strongest in [false, true] {
        could.sort_by(|a, b| {
            let v = |x: &(f64, f64, usize, Spell)| if strongest { x.0 } else { x.0 / x.1 };
            v(b).total_cmp(&v(a)).then(a.2.cmp(&b.2))
        });
        let mut one = own.clone();
        let mut left = if strongest { 1.0 } else { 1.0 - spent };
        for (_, cost, to, s) in &could {
            if *cost <= left && !one.gifts.iter().any(|(t, g)| t == to && ends(s, g)) {
                left -= cost;
                one.gifts.push((*to, s.clone()));
            }
        }
        let kept = |h: &Hero| -> Vec<_> { h.gifts.iter().map(|g| (g.0, g.1.number)).collect() };
        if !one.gifts.is_empty() && out.iter().all(|o| kept(o) != kept(&one)) {
            out.push(one);
        }
    }
    out
}

/// Always sung.
const FIRST: &str = "song of valour";

/// What a bard could sing: valour, and three, four or five more, each for everybody it helps. The most
/// help first. The songs for one at a time go to everybody they help, or to the leader alone. It sings at
/// least three beside valour however late it is with them, and more while the mana comes back they take.
fn songs(w: &mut World, party: &[Hero], i: usize) -> Vec<Hero> {
    let h = party[i].bare(w);
    // the help, the mana, the song and for whom
    let mut could: Vec<(f64, f64, Spell, Vec<usize>)> = Vec::new();
    for s in h.lasting.clone() {
        let mut help = vec![];
        for (k, other) in party.iter().enumerate() {
            let other = other.bare(w);
            if let Some(g) = h.helps(w, &other, &s) {
                help.push((k, g));
            }
        }
        if help.is_empty() && s.name != FIRST {
            continue;
        }
        let all = matches!(s.target, SpellTarget::FullParty | SpellTarget::DivParty);
        let casts = if all { 1 } else { help.len() };
        could.push((
            help.iter().map(|x| x.1).sum(),
            h.upkeep(w, &s) * casts as f64,
            s,
            if all {
                (0..party.len()).collect()
            } else {
                help.iter().map(|x| x.0).collect()
            },
        ));
    }
    let ends = |s: &Spell, t: &Spell| {
        (s.abilities.iter()).any(|a| a.0 == Ability::RemoveSpell && a.1 == t.number.0)
    };
    let mut out: Vec<Hero> = Vec::new();
    let mut had: Vec<Vec<(usize, SpellNo)>> = Vec::new();
    let first = |s: &Spell| s.name == FIRST;
    could.sort_by(|a, b| {
        (first(&b.2).cmp(&first(&a.2)))
            .then(b.0.total_cmp(&a.0))
            .then(a.2.number.cmp(&b.2.number))
    });
    for lead in [false, true] {
        let could: Vec<_> = (could.iter())
            .map(|(help, cost, s, whom)| {
                let one =
                    lead && !matches!(s.target, SpellTarget::FullParty | SpellTarget::DivParty);
                match one {
                    true => (help, cost / whom.len() as f64, s, vec![0]),
                    false => (help, *cost, s, whom.clone()),
                }
            })
            .collect();
        for more in 3..=5 {
            let (mut sung, mut spent): (Vec<&Spell>, f64) = (vec![], 0.0);
            let mut one = h.clone();
            for (_, cost, s, whom) in &could {
                let clash = sung.iter().any(|t| ends(s, t) || ends(t, s));
                if sung.len() > more || clash || (sung.len() > 3 && spent + cost > 1.0) {
                    continue;
                }
                sung.push(s);
                spent += cost;
                for &k in whom {
                    if k == i {
                        one.buffs.push((*s).clone());
                    } else {
                        one.gifts.push((k, (*s).clone()));
                    }
                }
            }
            let mut set: Vec<_> = one.gifts.iter().map(|g| (g.0, g.1.number)).collect();
            set.extend(one.buffs.iter().map(|s| (i, s.number)));
            set.sort_unstable();
            if !had.contains(&set) {
                had.push(set);
                out.push(one);
            }
        }
    }
    out
}

fn gifts(h: &Hero, party: &[Hero]) -> String {
    let to: Vec<String> = (h.gifts.iter())
        .map(|(i, s)| format!("{} on {}", s.name, party[*i].name))
        .collect();
    to.join(", ")
}

/// What a hero hinders a crowd with.
fn opens(h: &Hero) -> String {
    let s = h
        .hinders
        .iter()
        .find(|s| Some(s.number) == h.build.play.opener);
    s.map_or("no hindering".into(), |s| format!("{} at a crowd", s.name))
}

/// Plays some nights with each of these parties, for the case it's named by, and leaves every case with
/// the one that was paid the most.
fn settle(
    cases: &mut [Case],
    trials: Vec<(usize, Vec<Hero>)>,
    o: &Opts,
    path: &walk::Loop,
    secs: u32,
    world: &(impl Fn(usize, u64) -> anyhow::Result<Loaded> + Sync),
    mut say: impl FnMut(&Case, &[Hero], f64),
) -> anyhow::Result<()> {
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
    let mut best = vec![f64::MIN; cases.len()];
    for ((at, party), paid) in trials.into_iter().zip(paid.chunks(TRIES as usize)) {
        let sum: f64 = paid.iter().sum();
        say(&cases[at], &party, sum / f64::from(TRIES));
        if sum > best[at] {
            best[at] = sum;
            cases[at].heroes = party;
        }
    }
    Ok(())
}

/// Whoever has lasting spells tries some nights each way, and stays with what pays the party most,
/// as a player would.
fn tune(
    cases: &mut [Case],
    plan: &Plan,
    o: &Opts,
    path: &walk::Loop,
    world: &(impl Fn(usize, u64) -> anyhow::Result<Loaded> + Sync),
) -> anyhow::Result<String> {
    let mut said = String::new();
    let secs = (plan.hours * 3600.0) as u32;
    let most = cases.iter().map(|c| c.heroes.len()).max().unwrap_or(0);
    // one place in the party after another, in all the parties at once
    // first what it wears: the best fighter's clothes, or the most armour. Their money is in one pot,
    // so everybody is dressed again
    for i in 0..most {
        let other: Vec<Option<Vec<Hero>>> = on_all(o.threads, cases, |hand, c| {
            if i >= c.heroes.len() {
                return Ok(None);
            }
            let mut tough: Vec<bool> = c.heroes.iter().map(|h| h.build.tough).collect();
            tough[i] = true;
            let party = outfit(&mut world(hand, 1)?.world, c.party, c.level, &tough, &[])?;
            let same = party.iter().zip(&c.heroes).all(|(a, b)| a.gear == b.gear);
            Ok((!same).then_some(party))
        })?;
        let mut trials: Vec<(usize, Vec<Hero>)> = Vec::new();
        for (at, party) in other.into_iter().enumerate() {
            if let Some(party) = party {
                trials.push((at, cases[at].heroes.clone()));
                trials.push((at, party));
            }
        }
        settle(cases, trials, o, path, secs, world, |c, party, paid| {
            let _ = writeln!(
                said,
                "L{} {}: {paid:.0} xp a night with {} in {}",
                c.level,
                c.party.name,
                party[i].name,
                if party[i].build.tough {
                    "the most armour"
                } else {
                    "the usual"
                },
            );
        })?;
    }
    // what it keeps up on them, and then what it hinders a crowd with
    for turn in 0..most * 2 {
        let i = turn / 2;
        let ways: Vec<Vec<Hero>> = on_all(o.threads, cases, |hand, c| {
            if i >= c.heroes.len() {
                return Ok(vec![]);
            }
            if turn % 2 == 1 {
                let h = &c.heroes[i];
                let mut out = vec![h.clone()];
                if c.heroes.len() > 1 {
                    for s in hinders(h) {
                        let mut one = h.clone();
                        one.build.play.opener = Some(s);
                        out.push(one);
                    }
                }
                return Ok(out);
            }
            Ok(ways(&mut world(hand, 1)?.world, &c.heroes, i))
        })?;
        let mut trials: Vec<(usize, Vec<Hero>)> = Vec::new();
        for (at, ways) in ways.iter().enumerate() {
            // with nothing to choose between, that's the way it goes
            if let [one] = &ways[..] {
                cases[at].heroes[i] = one.clone();
                continue;
            }
            for h in ways {
                let mut party = cases[at].heroes.clone();
                party[i] = h.clone();
                trials.push((at, party));
            }
        }
        settle(cases, trials, o, path, secs, world, |c, party, paid| {
            let h = &party[i];
            let own: Vec<_> = h.buffs.iter().map(|s| s.name.clone()).collect();
            let _ = writeln!(
                said,
                "L{} {}: {paid:.0} xp a night with {}'s {}; {}; {}",
                c.level,
                c.party.name,
                h.name,
                own.join(", "),
                gifts(h, party),
                opens(h)
            );
        })?;
    }
    // last, dressed for the songs that make a load lighter: by those it sings already, or with might on
    // the leader in place of the last of its songs
    let other: Vec<Vec<Vec<Hero>>> = on_all(o.threads, cases, |hand, c| {
        let sings = |h: &Hero| {
            let l = &h.lasting;
            l.iter().any(|s| s.name == FIRST) && c.heroes.len() > 1
        };
        let Some(i) = c.heroes.iter().position(sings) else {
            return Ok(vec![]);
        };
        let mut out = vec![];
        for might in [false, true] {
            let mut party = c.heroes.clone();
            if might && !strong(&mut party, i) {
                continue;
            }
            // the leader alone: how fast it walks is how fast they all do
            let level = party[i].build.level;
            let on = &party[0].character;
            let vital: Vec<Spell> = (party[i].gifts.iter())
                .filter(|g| i > 0 && g.0 == 0 && lifts(&g.1, level, on) > 0)
                .map(|g| g.1.clone())
                .collect();
            if vital.is_empty() {
                continue;
            }
            let lift = vec![vital.iter().map(|s| lifts(s, level, on)).sum()];
            let tough: Vec<bool> = party.iter().map(|h| h.build.tough).collect();
            let new = outfit(&mut world(hand, 1)?.world, c.party, c.level, &tough, &lift)?;
            for (h, n) in party.iter_mut().zip(new) {
                let (buffs, gifts) = (h.buffs.clone(), h.gifts.clone());
                let play = h.build.play.clone();
                *h = n;
                (h.buffs, h.gifts, h.build.play) = (buffs, gifts, play);
            }
            party[i].vital = vital;
            if might || party.iter().zip(&c.heroes).any(|(a, b)| a.gear != b.gear) {
                out.push(party);
            }
        }
        Ok(out)
    })?;
    let mut trials: Vec<(usize, Vec<Hero>)> = Vec::new();
    for (at, parties) in other.into_iter().enumerate() {
        if !parties.is_empty() {
            trials.push((at, cases[at].heroes.clone()));
        }
        trials.extend(parties.into_iter().map(|p| (at, p)));
    }
    settle(cases, trials, o, path, secs, world, |c, party, paid| {
        let lift: Vec<_> = party.iter().map(|h| h.build.lift.to_string()).collect();
        let _ = writeln!(
            said,
            "L{} {}: {paid:.0} xp a night dressed for {}% more; the leader in {}",
            c.level,
            c.party.name,
            lift.join("/"),
            party[0].gear.join(", ")
        );
    })?;
    Ok(said)
}

/// Puts the song of might on the leader, in place of the last song but valour. `false` if it's there, or
/// can't be.
fn strong(party: &mut [Hero], i: usize) -> bool {
    let h = &mut party[i];
    let Some(might) = h
        .lasting
        .iter()
        .find(|s| s.name == "song of might")
        .cloned()
    else {
        return false;
    };
    if i == 0 || h.gifts.iter().any(|g| g.0 == 0 && g.1 == might) {
        return false;
    }
    let ends = |s: &Spell| {
        let one = |s: &Spell, t: &Spell| {
            (s.abilities.iter()).any(|a| a.0 == Ability::RemoveSpell && a.1 == t.number.0)
        };
        one(s, &might) || one(&might, s)
    };
    let last = h.gifts.last().map(|g| g.1.number);
    let goes = |s: &Spell| s.name != FIRST && (Some(s.number) == last || ends(s));
    h.buffs.retain(|s| !goes(s));
    h.gifts.retain(|g| !goes(&g.1));
    h.gifts.push((0, might));
    true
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
        "L{:<3}{}: {:.0} xp a night, {against}; {:.0} gold ({:.1} for 1,000 xp; {:.0} of it loot), {:.1} laps, {:.1} trips to the bank ({:.0} min)",
        c.level,
        c.party.name,
        mean(&exp),
        of(|n| n.members.iter().map(|m| m.gold).sum()),
        of(|n| n.members.iter().map(|m| m.gold).sum()) * 1000.0 / mean(&exp).max(1.0),
        of(|n| n.members.iter().map(|m| m.loot).sum()),
        of(|n| n.laps),
        of(|n| f64::from(n.trips)),
        of(|n| f64::from(n.banking) / 60.0)
    );
    if c.heroes.iter().any(|h| !h.vital.is_empty()) {
        let _ = writeln!(
            out,
            "       the leader is dressed for {}% more, and was without the song {:.0} seconds a night",
            c.heroes[0].build.lift,
            of(|n| f64::from(n.bare))
        );
    }
    for i in 0..c.heroes.len() {
        let ms: Vec<_> = c.nights.iter().map(|n| &n.members[i]).collect();
        let all =
            |f: &dyn Fn(&walk::Member) -> f64| mean(&ms.iter().map(|m| f(m)).collect::<Vec<_>>());
        let _ = writeln!(
            out,
            "     {} {:<12} {:>8.0} xp, lasted {:>2} of {}, dropped {:.1} (got up {:.1}), attacked {:>5.0}s, {:>4.0} stabs, {:>4.0} kills ({:.0} by the stab), {:>3.0} area spells, load {:>2.0}%",
            if c.party.test == Some(i) { ">" } else { " " },
            ms[0].class,
            all(&|m| m.exp),
            ms.iter().filter(|m| m.lost.is_none()).count(),
            ms.len(),
            all(&|m| f64::from(m.drops)),
            all(&|m| f64::from(m.raised)),
            all(&|m| f64::from(m.hunted)),
            all(&|m| f64::from(m.stabs)),
            all(&|m| f64::from(m.finished)),
            all(&|m| f64::from(m.finished_by_stab)),
            all(&|m| f64::from(m.areas)),
            all(&|m| m.load() as f64)
        );
    }
    out
}

fn csv(cases: &[Case], hours: f64) -> String {
    let mut out =
        "party,level,night,laps,kills,fighting,resting,walking,banking,member,class,test,exp,gold,loot,\
                   hours,end,attacked,stabs,areas,load,drops,raised,finished,finished_by_stab\n"
            .to_string();
    for c in cases {
        for (k, n) in c.nights.iter().enumerate() {
            for (i, m) in n.members.iter().enumerate() {
                let (up, end) = m.lost.map_or((hours, "lasted"), |(t, _, how)| {
                    (f64::from(t) / 3600.0, how)
                });
                let _ = writeln!(
                    out,
                    "\"{}\",{},{},{:.2},{},{},{},{},{},{},{},{},{:.0},{:.2},{:.2},{up:.3},{end},{},{},{},{},{},{},{},{}",
                    c.party.name,
                    c.level,
                    k + 1,
                    n.laps,
                    n.kills,
                    n.fighting,
                    n.resting,
                    n.walking,
                    n.banking,
                    i + 1,
                    m.class,
                    c.party.test == Some(i),
                    m.exp,
                    m.gold,
                    m.loot,
                    m.hunted,
                    m.stabs,
                    m.areas,
                    m.load(),
                    m.drops,
                    m.raised,
                    m.finished,
                    m.finished_by_stab
                );
            }
        }
    }
    out
}
