//! What the fights say (design/power.md): how hard each lair really is, each class's power at
//! each level, and the experience value that would be fair. Writes `report.html` beside the
//! results, and `summary.md`, which names nothing of the stock game but its classes.

#![allow(clippy::needless_range_loop)]

use std::collections::BTreeMap;
use std::path::Path;

use anyhow::Context;
use silvermere_rules::progression::exp_needed_for_level;
use silvermere_rules::{Rng, SeededRng};
use silvermere_types::enums::Ability;

use crate::arena::read;
use crate::hero::{class_has, race_of};
use crate::power::full_caster;

/// Power is the lair won this often.
const WINS: f64 = 0.75;
/// The rooms a character hunts in: the best payers, until there are this many.
const HUNTS: f64 = 150.0;
const TRAVEL: f64 = 20.0;
const DRAWS: usize = 200;

struct Lair {
    rating: f64,
    rooms: f64,
    name: String,
}

struct Class {
    key: String,
    /// its own experience value, and with its race's
    exp: f64,
    total: f64,
    race: String,
    party: bool,
    stock: bool,
}

/// One class at one level: the share it won, and how much that says, lair by lair.
struct Point {
    class: usize,
    level: u16,
    won: Vec<f64>,
    n: Vec<f64>,
}

fn logistic(x: f64) -> f64 {
    1.0 / (1.0 + (-x).exp())
}

/// Rows of a results file, past its first line.
fn rows(path: &Path) -> anyhow::Result<Vec<Vec<String>>> {
    let text = std::fs::read_to_string(path).with_context(|| path.display().to_string())?;
    Ok(text
        .lines()
        .filter(|l| !l.starts_with('#') && !l.is_empty())
        .map(|l| l.split(',').map(str::to_string).collect())
        .collect())
}

/// Where a point's wins cross one half, and how steeply: a logistic curve through its lairs.
fn curve(p: &Point, hard: &[f64], pick: &[usize], from: (f64, f64)) -> (f64, f64) {
    let (mut t, mut k) = from;
    for _ in 0..25 {
        // a light prior on the slope, so a clean sweep doesn't send it to infinity
        let (mut g0, mut g1) = (0.0, (1.2 - k) * 4.0);
        let (mut h00, mut h01, mut h11) = (1e-6, 0.0, 4.0);
        for &l in pick {
            let n = p.n[l];
            if n == 0.0 {
                continue;
            }
            let d = t - hard[l];
            let q = logistic(k * d);
            let e = n * (p.won[l] - q);
            let v = (n * q * (1.0 - q)).max(1e-9);
            g0 += e * k;
            g1 += e * d;
            h00 += v * k * k;
            h01 += v * k * d;
            h11 += v * d * d;
        }
        let det = h00 * h11 - h01 * h01;
        if det.abs() < 1e-12 {
            break;
        }
        let dt = ((h11 * g0 - h01 * g1) / det).clamp(-1.5, 1.5);
        let dk = ((h00 * g1 - h01 * g0) / det).clamp(-0.4, 0.4);
        t += dt;
        k = (k + dk).clamp(0.15, 8.0);
        if dt.abs() < 1e-5 && dk.abs() < 1e-5 {
            break;
        }
    }
    (t, k)
}

/// How hard each lair really is: the formula's rating, moved by how everybody did there.
fn correct(points: &[&Point], lairs: &[Lair]) -> Vec<f64> {
    let mut hard: Vec<f64> = lairs.iter().map(|l| l.rating).collect();
    let every: Vec<usize> = (0..lairs.len()).collect();
    let mut fit: Vec<(f64, f64)> = vec![(8.0, 1.0); points.len()];
    let mut spread = 4.0;
    for _ in 0..40 {
        for (f, p) in fit.iter_mut().zip(points) {
            *f = curve(p, &hard, &every, *f);
        }
        let mut most = 0.0f64;
        for l in 0..lairs.len() {
            let mut x = hard[l];
            for _ in 0..8 {
                let mut g = (lairs[l].rating - x) / spread;
                let mut h = 1.0 / spread;
                for (p, (t, k)) in points.iter().zip(&fit) {
                    let q = logistic(k * (t - x));
                    // a class at a level is one opinion, however many fights it had
                    let n = p.n[l].min(20.0);
                    g -= n * (p.won[l] - q) * k;
                    h += n * q * (1.0 - q) * k * k;
                }
                let step = (g / h).clamp(-1.0, 1.0);
                x += step;
                if step.abs() < 1e-4 {
                    break;
                }
            }
            most = most.max((x - hard[l]).abs());
            hard[l] = x;
        }
        // the numbers keep the formula's scale: a point is still a doubling
        let m = |v: &dyn Fn(usize) -> f64| {
            every.iter().map(|&l| v(l)).sum::<f64>() / every.len() as f64
        };
        let (mh, mr) = (m(&|l| hard[l]), m(&|l| lairs[l].rating));
        let sd = |v: &dyn Fn(usize) -> f64, mean: f64| {
            (every.iter().map(|&l| (v(l) - mean).powi(2)).sum::<f64>() / every.len() as f64).sqrt()
        };
        let (sh, sr) = (sd(&|l| hard[l], mh), sd(&|l| lairs[l].rating, mr));
        for h in &mut hard {
            *h = mr + (*h - mh) * sr / sh;
        }
        spread = (every
            .iter()
            .map(|&l| (hard[l] - lairs[l].rating).powi(2))
            .sum::<f64>()
            / every.len() as f64)
            .clamp(1.0, 16.0);
        if most < 0.003 {
            break;
        }
    }
    hard
}

fn at(xs: &[f64], ys: &[f64], x: f64) -> Option<f64> {
    if xs.is_empty() || x < xs[0] - 1e-9 || x > xs[xs.len() - 1] + 1e-9 {
        return None;
    }
    let i = xs.partition_point(|v| *v < x).clamp(1, xs.len() - 1);
    let (a, b) = (xs[i - 1], xs[i]);
    let t = if b > a {
        ((x - a) / (b - a)).clamp(0.0, 1.0)
    } else {
        0.0
    };
    Some(ys[i - 1] + t * (ys[i] - ys[i - 1]))
}

fn median(mut v: Vec<f64>) -> f64 {
    if v.is_empty() {
        return f64::NAN;
    }
    v.sort_by(f64::total_cmp);
    let n = v.len();
    if n % 2 == 1 {
        v[n / 2]
    } else {
        (v[n / 2 - 1] + v[n / 2]) / 2.0
    }
}

/// A straight line through each point's neighbours: one good or bad level isn't a trend.
fn smooth(levels: &[f64], v: &[f64]) -> Vec<f64> {
    levels
        .iter()
        .map(|&x| {
            let (mut sw, mut sx, mut sy, mut sxx, mut sxy) = (0.0, 0.0, 0.0, 0.0, 0.0);
            for (&a, &y) in levels.iter().zip(v) {
                let d = (a - x).abs() / 7.0;
                if d >= 1.0 {
                    continue;
                }
                let w = (1.0 - d.powi(3)).powi(3);
                sw += w;
                sx += w * (a - x);
                sy += w * y;
                sxx += w * (a - x) * (a - x);
                sxy += w * (a - x) * y;
            }
            let det = sw * sxx - sx * sx;
            if det.abs() < 1e-9 {
                sy / sw
            } else {
                (sxx * sy - sx * sxy) / det
            }
        })
        .collect()
}

/// ln of the experience to be `level` at a race and class value.
fn need(level: f64, total: f64) -> f64 {
    // between two levels, evenly in its logarithm
    let lo = level.floor().max(2.0);
    let of = |l: f64| (exp_needed_for_level(l as u16, 0) as f64).ln();
    of(lo) + (level - lo) * (of(lo + 1.0) - of(lo)) + ((100.0 + total) / 100.0).ln()
}

/// The fair experience value (with the race's) of each class at each level: what makes it as
/// strong as the middle class that has earned the same. The middle is of `classes`; `power` may
/// have more lines than that. Where the middle was never that strong in the levels fought, it's
/// an estimate, and `false`.
fn fair(classes: &[&Class], levels: &[f64], power: &[Vec<f64>]) -> Vec<Vec<(f64, bool)>> {
    let lines: Vec<(Vec<f64>, &Vec<f64>)> = classes
        .iter()
        .zip(power)
        .map(|(c, p)| (levels.iter().map(|&l| need(l, c.total)).collect(), p))
        .collect();
    let from = lines.iter().map(|l| l.0[0]).fold(f64::MIN, f64::max);
    let to = lines
        .iter()
        .map(|l| *l.0.last().unwrap())
        .fold(f64::MAX, f64::min);
    let xs: Vec<f64> = (0..=400)
        .map(|i| from + (to - from) * f64::from(i) / 400.0)
        .collect();
    // the middle class; never weaker for having earned more
    let mut top = f64::MIN;
    let mid: Vec<f64> = xs
        .iter()
        .map(|&x| {
            let v = median(lines.iter().filter_map(|(a, b)| at(a, b, x)).collect());
            top = top.max(v);
            top
        })
        .collect();
    power
        .iter()
        .map(|p| {
            levels
                .iter()
                .zip(p)
                .map(|(&l, &v)| {
                    if v < mid[0] || v > mid[400] {
                        // stronger or weaker than the middle ever was: go on along its line,
                        // for leaving these out would hide the biggest differences
                        let (a, b) = if v < mid[0] { (0, 80) } else { (320, 400) };
                        let slope = (mid[b] - mid[a]) / (xs[b] - xs[a]);
                        let x = if v < mid[0] {
                            xs[0] + (v - mid[0]) / slope
                        } else {
                            xs[400] + (v - mid[400]) / slope
                        };
                        return (((x - need(l, 0.0)).exp() - 1.0) * 100.0, false);
                    }
                    let i = mid.partition_point(|m| *m < v).min(400);
                    (((xs[i] - need(l, 0.0)).exp() - 1.0) * 100.0, true)
                })
                .collect()
        })
        .collect()
}

/// One value for the climb: the middle of the levels from 10 up, by proportion.
fn overall(levels: &[f64], v: &[(f64, bool)]) -> f64 {
    let logs = levels
        .iter()
        .zip(v)
        .filter(|(l, _)| **l >= 10.0)
        .map(|(_, v)| (100.0 + v.0).max(1.0).ln())
        .collect();
    median(logs).exp() - 100.0
}

fn round5(v: f64) -> i64 {
    (v / 5.0).round() as i64 * 5
}

pub fn run(db: &Path, out: &Path) -> anyhow::Result<()> {
    let stock = read(db)?;
    let lairs: Vec<Lair> = rows(&out.join("lairs.csv"))?
        .iter()
        .map(|r| {
            Ok(Lair {
                rating: r[1].parse()?,
                rooms: r[2].parse()?,
                name: r[4].clone(),
            })
        })
        .collect::<anyhow::Result<_>>()?;
    let mut classes: Vec<Class> = Vec::new();
    let mut points: Vec<Point> = Vec::new();
    let mut index: BTreeMap<(String, u16), usize> = BTreeMap::new();
    let (mut fights, mut stuck) = (0.0, 0.0);
    // the stock classes in their own order, and then the experiments
    let mut names: Vec<String> = {
        let mut c: Vec<_> = stock.classes.iter().collect();
        c.sort_by_key(|c| c.number);
        c.iter().map(|c| c.name.clone()).collect()
    };
    let data = rows(&out.join("fights.csv"))?;
    let mut keys: Vec<&String> = data.iter().map(|r| &r[0]).collect();
    keys.sort();
    keys.dedup();
    let extra: Vec<String> = keys
        .iter()
        .filter(|k| !names.contains(k))
        .map(|k| k.to_string())
        .collect();
    names.retain(|n| keys.contains(&n));
    let n_stock = names.len();
    names.extend(extra);
    for (i, key) in names.iter().enumerate() {
        let base = key.split(" in ").next().unwrap();
        let c = stock
            .classes
            .iter()
            .find(|c| c.name == base)
            .context("a class")?;
        let r = stock
            .races
            .iter()
            .find(|r| r.number == race_of(&stock.races, c))
            .context("a race")?;
        classes.push(Class {
            key: key.clone(),
            exp: f64::from(c.exp),
            total: f64::from(c.exp) + f64::from(r.exp),
            race: r.name.clone(),
            party: full_caster(c) && !class_has(c, Ability::ClassStealth),
            stock: i < n_stock,
        });
    }
    for r in &data {
        let class = names.iter().position(|n| *n == r[0]).unwrap();
        let level: u16 = r[1].parse()?;
        let i = *index.entry((r[0].clone(), level)).or_insert_with(|| {
            points.push(Point {
                class,
                level,
                won: vec![0.0; lairs.len()],
                n: vec![0.0; lairs.len()],
            });
            points.len() - 1
        });
        let (l, n, w): (usize, f64, f64) = (r[2].parse()?, r[3].parse()?, r[4].parse()?);
        fights += n;
        stuck += r[5].parse::<f64>()?;
        points[i].won[l] = w / n;
        // past some fights more say little: lairs differ more than the dice do
        points[i].n[l] = n.min(50.0);
    }
    let mut levels: Vec<u16> = points.iter().map(|p| p.level).collect();
    levels.sort_unstable();
    levels.dedup();
    let short = points.iter().filter(|p| p.n.contains(&0.0)).count();
    anyhow::ensure!(
        short == 0 && points.len() == levels.len() * classes.len(),
        "the run isn't finished: {short} classes and levels have lairs to go"
    );
    let xs: Vec<f64> = levels.iter().map(|&l| f64::from(l)).collect();
    let judges: Vec<&Point> = points.iter().filter(|p| classes[p.class].stock).collect();
    let hard = correct(&judges, &lairs);
    let every: Vec<usize> = (0..lairs.len()).collect();
    let find = |c: usize, l: u16| &points[index[&(classes[c].key.clone(), l)]];
    let to_wins = (WINS / (1.0 - WINS)).ln();
    let mut fits: Vec<Vec<(f64, f64)>> = Vec::new();
    for c in 0..classes.len() {
        fits.push(
            levels
                .iter()
                .map(|&l| curve(find(c, l), &hard, &every, (8.0, 1.0)))
                .collect(),
        );
    }
    let power: Vec<Vec<f64>> = fits
        .iter()
        .map(|v| v.iter().map(|(t, k)| t - to_wins / k).collect())
        .collect();
    let stocks: Vec<&Class> = classes.iter().filter(|c| c.stock).collect();
    let smoothed: Vec<Vec<f64>> = power.iter().map(|p| smooth(&xs, p)).collect();
    let fairs = fair(&stocks, &xs, &smoothed);

    // the margins: the same again with the lairs drawn afresh
    let mut dice = SeededRng::new(17);
    let mut again: Vec<Vec<f64>> = vec![Vec::new(); classes.len()];
    let mut power_again: Vec<Vec<Vec<f64>>> = vec![vec![Vec::new(); levels.len()]; classes.len()];
    let draws: Vec<Vec<usize>> = (0..DRAWS)
        .map(|_| {
            every
                .iter()
                .map(|_| dice.range(0, lairs.len() as i32) as usize)
                .collect()
        })
        .collect();
    let threads = std::thread::available_parallelism().map_or(4, usize::from);
    let part = DRAWS.div_ceil(threads);
    let results: Vec<Vec<Vec<f64>>> = std::thread::scope(|sc| {
        let hands: Vec<_> = draws
            .chunks(part)
            .map(|some| {
                let (hard, fits, classes, levels) = (&hard, &fits, &classes, &levels);
                let find = &find;
                sc.spawn(move || {
                    some.iter()
                        .map(|pick| {
                            (0..classes.len())
                                .map(|c| {
                                    levels
                                        .iter()
                                        .enumerate()
                                        .map(|(i, &l)| {
                                            let (t, k) = curve(find(c, l), hard, pick, fits[c][i]);
                                            t - to_wins / k
                                        })
                                        .collect::<Vec<f64>>()
                                })
                                .collect::<Vec<_>>()
                        })
                        .collect::<Vec<_>>()
                })
            })
            .collect();
        hands.into_iter().flat_map(|h| h.join().unwrap()).collect()
    });
    for r in &results {
        let s: Vec<Vec<f64>> = r.iter().map(|p| smooth(&xs, p)).collect();
        for (c, f) in fair(&stocks, &xs, &s).iter().enumerate() {
            again[c].push(overall(&xs, f));
        }
        for (c, p) in r.iter().enumerate() {
            for (i, v) in p.iter().enumerate() {
                power_again[c][i].push(*v);
            }
        }
    }
    let range = |v: &[f64]| {
        let mut v: Vec<f64> = v.iter().copied().filter(|x| x.is_finite()).collect();
        v.sort_by(f64::total_cmp);
        let q = |p: f64| v[((v.len() - 1) as f64 * p).round() as usize];
        (q(0.05), q(0.95))
    };

    // what hunting pays an hour
    let mut pays: BTreeMap<(String, u16), Vec<(f64, f64)>> = BTreeMap::new();
    for r in rows(&out.join("pay.csv"))? {
        let (exp, secs): (f64, f64) = (r[3].parse()?, r[4].parse()?);
        let l: usize = r[2].parse()?;
        pays.entry((r[0].clone(), r[1].parse()?))
            .or_default()
            .push((exp / (secs + TRAVEL) * 3600.0, lairs[l].rooms));
    }
    let hourly = |c: usize, l: u16| -> f64 {
        let mut v = pays
            .get(&(classes[c].key.clone(), l))
            .cloned()
            .unwrap_or_default();
        v.sort_by(|a, b| b.0.total_cmp(&a.0));
        let (mut sum, mut n) = (0.0, 0.0);
        for (x, rooms) in v {
            let t = rooms.min(HUNTS - n);
            sum += x * t;
            n += t;
            if n >= HUNTS {
                break;
            }
        }
        if n > 0.0 { sum / n } else { 0.0 }
    };
    let pay: Vec<Vec<f64>> = (0..classes.len())
        .map(|c| {
            let logs: Vec<f64> = levels.iter().map(|&l| hourly(c, l).max(1.0).ln()).collect();
            smooth(&xs, &logs).iter().map(|v| v.exp()).collect()
        })
        .collect();
    // the time a level takes goes by its value over its pay
    let by_time: Vec<Vec<(f64, bool)>> = (0..classes.len())
        .map(|c| {
            (0..levels.len())
                .map(|i| {
                    let mid = median(
                        (0..n_stock)
                            .map(|k| (100.0 + classes[k].total) / pay[k][i])
                            .collect(),
                    );
                    (mid * pay[c][i] - 100.0, true)
                })
                .collect()
        })
        .collect();
    let hours = |c: usize, to: u16| -> f64 {
        let mut sum = 0.0;
        for l in 2..to {
            let got = exp_needed_for_level(l + 1, 0) as f64 - exp_needed_for_level(l, 0) as f64;
            let rate = at(&xs, &pay[c], f64::from(l).clamp(xs[0], xs[xs.len() - 1])).unwrap();
            sum += got * (100.0 + classes[c].total) / 100.0 / rate;
        }
        sum
    };

    struct Verdict {
        now: f64,
        fair: f64,
        lo: f64,
        hi: f64,
        time: f64,
        word: &'static str,
    }
    let verdicts: Vec<Verdict> = (0..classes.len())
        .map(|c| {
            let race = classes[c].total - classes[c].exp;
            let (lo, hi) = range(&again[c]);
            let (now, fair) = (classes[c].exp, overall(&xs, &fairs[c]) - race);
            let (lo, hi) = (lo - race, hi - race);
            let time = overall(&xs, &by_time[c]) - race;
            // only when strength and time say the same is a class called mispriced
            let far = 0.1 * (100.0 + classes[c].total);
            let word = match (now < lo, now > hi, time - now) {
                (true, _, t) if t > far => "too low",
                (_, true, t) if t < -far => "too high",
                (false, false, t) if t.abs() <= far => "about right",
                (_, _, t) if t.abs() <= far => "strength only",
                (false, false, _) => "time only",
                _ => "they disagree",
            };
            Verdict {
                now,
                fair,
                lo,
                hi,
                time,
                word,
            }
        })
        .collect();

    // the lairs each class finds oddest
    let mut odd: Vec<(Vec<String>, Vec<String>)> = Vec::new();
    for c in 0..n_stock {
        let mut v: Vec<(f64, usize)> = every
            .iter()
            .map(|&l| {
                let mut sum = 0.0;
                for (i, &lv) in levels.iter().enumerate() {
                    let (t, k) = fits[c][i];
                    sum += find(c, lv).won[l] - logistic(k * (t - hard[l]));
                }
                (sum / levels.len() as f64, l)
            })
            .collect();
        v.sort_by(|a, b| a.0.total_cmp(&b.0));
        let say = |x: &(f64, usize)| format!("{} ({:+.0}%)", lairs[x.1].name, x.0 * 100.0);
        odd.push((
            v.iter().take(4).map(say).collect(),
            v.iter().rev().take(4).map(say).collect(),
        ));
    }

    // the summary for the repository: classes only
    let pick: Vec<usize> = [10u16, 20, 30, 40, 50]
        .iter()
        .filter_map(|l| levels.iter().position(|x| x == l))
        .collect();
    let heads: String = pick.iter().map(|&i| format!(" {} |", levels[i])).collect();
    let bars = "---|".repeat(pick.len());
    let mut md = format!(
        "{:.1} million fights: {} classes at {} levels against {} mixes of monsters.\n\n",
        fights / 1e6,
        n_stock,
        levels.len(),
        lairs.len()
    );
    md += "| Class | Race | Value now | Fair by strength | Range | Fair by time | |\n|---|---|---|---|---|---|---|\n";
    for (c, v) in verdicts.iter().enumerate() {
        md += &format!(
            "| {}{} | {} | {} | **{}** | {} to {} | {} | {} |\n",
            classes[c].key,
            if classes[c].party && classes[c].stock {
                " \\*"
            } else {
                ""
            },
            classes[c].race,
            v.now,
            round5(v.fair),
            round5(v.lo),
            round5(v.hi),
            round5(v.time),
            v.word
        );
    }
    let mut table = |title: &str, f: &dyn Fn(usize, usize) -> String, rows: Vec<usize>| {
        md += &format!("\n**{title}**\n\n| Class |{heads}\n|---|{bars}\n");
        for c in rows {
            let cells: String = pick.iter().map(|&i| format!(" {} |", f(c, i))).collect();
            md += &format!("| {} |{cells}\n", classes[c].key);
        }
    };
    let all_c = || (0..classes.len()).collect::<Vec<_>>();
    let st = || (0..n_stock).collect::<Vec<_>>();
    table(
        "Power by level",
        &|c, i| format!("{:.1}", power[c][i]),
        all_c(),
    );
    table(
        "Fair value by level (? is an estimate, past what the middle class reached)",
        &|c, i| {
            let race = classes[c].total - classes[c].exp;
            format!(
                "{}{}",
                round5(fairs[c][i].0 - race),
                if fairs[c][i].1 { "" } else { " ?" }
            )
        },
        st(),
    );
    table(
        "Experience an hour, in thousands",
        &|c, i| format!("{:.0}", pay[c][i] / 1000.0),
        all_c(),
    );
    md += "\n**Hours of hunting alone to reach a level**\n\n| Class | 10 | 20 | 30 | 40 | 50 |\n|---|---|---|---|---|---|\n";
    for c in 0..n_stock {
        let h: String = [10, 20, 30, 40, 50]
            .iter()
            .map(|&l| format!(" {:.0} |", hours(c, l)))
            .collect();
        md += &format!("| {} |{h}\n", classes[c].key);
    }
    std::fs::write(out.join("summary.md"), &md)?;

    // the page
    let num = |v: f64| {
        if v.is_finite() {
            format!("{v:.3}")
        } else {
            "null".into()
        }
    };
    let list = |v: &[f64]| {
        format!(
            "[{}]",
            v.iter().map(|x| num(*x)).collect::<Vec<_>>().join(",")
        )
    };
    let text = |s: &str| {
        format!(
            "\"{}\"",
            s.replace('\\', "\\\\")
                .replace('"', "\\\"")
                .replace('<', "&lt;")
        )
    };
    let mut js = format!("const LEVELS={};\nconst CLASSES=[\n", list(&xs));
    let sheets = rows(&out.join("sheets.csv"))?;
    for c in 0..classes.len() {
        let (lo, hi): (Vec<f64>, Vec<f64>) = power_again[c].iter().map(|v| range(v)).unzip();
        let sheet: Vec<f64> = levels
            .iter()
            .map(|l| {
                sheets
                    .iter()
                    .find(|r| r[0] == classes[c].key && r[1] == l.to_string())
                    .and_then(|r| r[8].parse::<f64>().ok())
                    .map_or(f64::NAN, |v| v * 100.0)
            })
            .collect();
        js += &format!(
            "{{key:{},race:{},party:{},stock:{},total:{},power:{},lo:{},hi:{},pay:{},takes:{}",
            text(&classes[c].key),
            text(&classes[c].race),
            classes[c].party,
            classes[c].stock,
            classes[c].total,
            list(&power[c]),
            list(&lo),
            list(&hi),
            list(&pay[c]),
            list(&sheet)
        );
        if c < n_stock {
            let v = &verdicts[c];
            let race = classes[c].total - classes[c].exp;
            let f: Vec<f64> = fairs[c].iter().map(|x| x.0 - race).collect();
            let names = |v: &[String]| {
                format!(
                    "[{}]",
                    v.iter().map(|s| text(s)).collect::<Vec<_>>().join(",")
                )
            };
            js += &format!(
                ",now:{},fair:{},flo:{},fhi:{},time:{},word:{},fairs:{},hours:{},worse:{},better:{}",
                v.now,
                num(v.fair),
                num(v.lo),
                num(v.hi),
                num(v.time),
                text(v.word),
                list(&f),
                list(&[10, 20, 30, 40, 50].map(|l| hours(c, l))),
                names(&odd[c].0),
                names(&odd[c].1)
            );
        }
        js += "},\n";
    }
    js += &format!(
        "];\nconst FACTS={{fights:{fights},stuck:{stuck},lairs:{},rooms:{}}};\n",
        lairs.len(),
        lairs.iter().map(|l| l.rooms).sum::<f64>()
    );
    let page = include_str!("report.html").replace("/*DATA*/", &js);
    std::fs::write(out.join("report.html"), page)?;
    let mut f = String::from("id,formula,corrected,rooms,name\n");
    for (i, l) in lairs.iter().enumerate() {
        f += &format!(
            "{i},{:.2},{:.2},{},{}\n",
            l.rating, hard[i], l.rooms, l.name
        );
    }
    std::fs::write(out.join("ranking.csv"), f)?;
    println!("{md}\n{}", out.join("report.html").display());
    Ok(())
}
