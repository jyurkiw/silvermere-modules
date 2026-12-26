//! Parties as files (parties/README.md): who is in one, what's set for each and what is left to
//! the usual rules, and the same party with somebody swapped or changed, to compare.

use std::path::Path;
use std::sync::OnceLock;

use anyhow::{Context, bail, ensure};
use serde::Deserialize;
use silvermere_engine::World;
use silvermere_types::enums::{Ability, ArmourType};
use silvermere_types::ids::{ClassNo, ItemNo, RaceNo};

use crate::hero::{self, Build, Gear, Hero, Order, Rules, class_has, usual};

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Defaults {
    pub night: Night,
    pub realm: Realm,
    pub rules: Rules,
    pub script: Script,
    pub race: Races,
    pub stats: Stats,
    pub money: Money,
    pub spells: Early,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Early {
    pub bless: Vec<String>,
    pub hinder: Vec<String>,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Realm {
    pub bosses: bool,
    pub sells: Vec<String>,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Night {
    pub hours: f64,
    pub nights: u32,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Script {
    pub rested: i32,
    pub hang_up_below: i32,
    pub shield: bool,
    pub spare_weight: i32,
    pub bank_at: i16,
    pub skip: Vec<String>,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Races {
    pub stealth: String,
    pub magic: String,
    pub other: String,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Stats {
    pub caster: String,
    pub stealth: String,
    pub stealth_magic: String,
    pub magic: String,
    pub other: String,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Money {
    pub alone: Vec<(f64, f64)>,
    pub party: Vec<(f64, f64)>,
    pub per_1000_exp: f64,
}

static DEFAULTS: OnceLock<Defaults> = OnceLock::new();

/// Reads `defaults.toml`, before anything else asks for it.
pub fn read_defaults(path: &Path) -> anyhow::Result<()> {
    let text = std::fs::read_to_string(path)
        .with_context(|| format!("{} (--defaults names another)", path.display()))?;
    let d: Defaults = toml::from_str(&text).with_context(|| path.display().to_string())?;
    for m in [&d.money.alone, &d.money.party] {
        ensure!(
            m.len() > 1 && m.windows(2).all(|w| w[0].0 < w[1].0) && m.iter().all(|x| x.1 > 0.0),
            "[money] goes up level by level, and is never 0"
        );
    }
    let s = &d.stats;
    for o in [&s.caster, &s.stealth, &s.stealth_magic, &s.magic, &s.other] {
        ensure!(
            Order::parse(&o.replace("cast", "int")).is_some(),
            "[stats] `{o}`: str, int, wil, agi, hea, cha or cast, with + between"
        );
    }
    let _ = DEFAULTS.set(d);
    Ok(())
}

pub fn defaults() -> &'static Defaults {
    DEFAULTS.get().expect("defaults.toml has been read")
}

/// An item by its name, or by its number where two share a name.
#[derive(Deserialize, Debug, Clone)]
#[serde(untagged)]
pub enum Thing {
    Number(i16),
    Name(String),
}

/// How it fights with spells: with all it has, only at a crowd, or never.
#[derive(Deserialize, Debug, Clone, Copy, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum Spells {
    All,
    Crowd,
    None,
}

/// What may be set for a member. All of it may be left out but the class.
#[derive(Deserialize, Debug, Clone, Default)]
#[serde(deny_unknown_fields)]
pub struct Member {
    pub class: Option<String>,
    pub race: Option<String>,
    /// 0 or less: so many levels behind the party
    pub level: Option<i32>,
    pub stats: Option<String>,
    pub weapon: Option<Thing>,
    pub wears: Option<Vec<Thing>>,
    pub shield: Option<bool>,
    #[serde(alias = "armour")]
    pub armor: Option<String>,
    pub backstab: Option<bool>,
    pub spells: Option<Spells>,
    pub wait_for_mana: Option<bool>,
    pub slow: Option<bool>,
    pub rest_below: Option<i32>,
    pub rest_mana_below: Option<i32>,
    pub heal_below: Option<i32>,
    pub bless_above: Option<i32>,
    pub run_below: Option<i32>,
    pub crowd: Option<i32>,
}

/// `out` replaced by each of `in`, or kept, and changed as the rest says.
#[derive(Deserialize, Debug, Clone)]
struct Swap {
    out: String,
    #[serde(default, rename = "in")]
    into: Vec<String>,
    #[serde(flatten)]
    change: toml::Table,
}

#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
struct File {
    name: Option<String>,
    #[serde(rename = "loop")]
    path: String,
    #[serde(default)]
    rooms: Vec<String>,
    levels: Vec<u16>,
    hours: Option<f64>,
    nights: Option<u32>,
    #[serde(default)]
    packs: Vec<String>,
    money: Option<i64>,
    member: Vec<toml::Table>,
    #[serde(default)]
    swap: Vec<Swap>,
}

/// What a file asks for.
#[derive(Debug, Clone)]
pub struct Plan {
    pub name: String,
    pub path: String,
    /// a loop of its own, room by room, by the names packs give them; `path` is what it's called
    pub rooms: Vec<String>,
    pub levels: Vec<u16>,
    pub hours: f64,
    pub nights: u32,
    pub packs: Vec<String>,
    /// the party as it stands first, and then with each swap
    pub parties: Vec<Party>,
}

#[derive(Debug, Clone)]
pub struct Party {
    /// what it's called in a table, and who of it is under test
    pub name: String,
    pub test: Option<usize>,
    pub members: Vec<Member>,
    pub money: Option<i64>,
}

pub fn read(path: &Path) -> anyhow::Result<Plan> {
    let text = std::fs::read_to_string(path).with_context(|| path.display().to_string())?;
    let stem = path.file_stem().unwrap_or_default().to_string_lossy();
    parse(&text, &stem).with_context(|| path.display().to_string())
}

fn member(t: &toml::Table) -> anyhow::Result<Member> {
    let m: Member = t.clone().try_into().map_err(|e: toml::de::Error| {
        let said = e.message().to_string();
        anyhow::anyhow!("a [[member]] or [[swap]]: {said}")
    })?;
    if m.class.is_none() {
        bail!("a [[member]] has no class");
    }
    for p in [
        m.rest_below,
        m.rest_mana_below,
        m.heal_below,
        m.bless_above,
        m.run_below,
    ] {
        ensure!(
            p.is_none_or(|p| (0..=100).contains(&p)),
            "the rules are percentages, 0 to 100"
        );
    }
    Ok(m)
}

fn parse(text: &str, stem: &str) -> anyhow::Result<Plan> {
    let f: File = toml::from_str(text)?;
    ensure!(
        (1..=6).contains(&f.member.len()),
        "a party is 1 to 6 [[member]]s"
    );
    ensure!(
        !f.levels.is_empty() && f.levels.iter().all(|&l| l > 0),
        "levels = [8, 10], say"
    );
    let class = |t: &toml::Table| {
        let c = t.get("class").and_then(|c| c.as_str());
        c.unwrap_or_default().to_string()
    };
    let make = |name: String, test, ts: &[toml::Table]| -> anyhow::Result<Party> {
        Ok(Party {
            name,
            test,
            members: ts.iter().map(member).collect::<anyhow::Result<_>>()?,
            money: f.money,
        })
    };
    let all: Vec<String> = f.member.iter().map(&class).collect();
    let mut parties = vec![make(all.join(" + "), None, &f.member)?];
    for s in &f.swap {
        let at: Vec<usize> = (0..all.len())
            .filter(|&i| all[i].eq_ignore_ascii_case(&s.out))
            .collect();
        let [at] = at[..] else {
            bail!(
                "[[swap]] out = \"{}\": one member must be that class",
                s.out
            );
        };
        ensure!(
            !s.into.is_empty() || !s.change.is_empty(),
            "[[swap]] out = \"{}\": swapped `in` for whom, or what changed?",
            s.out
        );
        let into = if s.into.is_empty() {
            vec![s.out.clone()]
        } else {
            s.into.clone()
        };
        for c in into {
            let mut ts = f.member.clone();
            // another class doesn't take over what was set for the one it stands in for
            if !c.eq_ignore_ascii_case(&s.out) {
                ts[at] = toml::Table::new();
            }
            ts[at].insert("class".into(), c.clone().into());
            ts[at].extend(s.change.clone());
            let what: Vec<String> = (s.change.iter())
                .map(|(k, v)| match v.as_str() {
                    Some(v) => format!("{k} {v}"),
                    None => format!("{k} {v}"),
                })
                .collect();
            let mut names = all.clone();
            names[at] = if what.is_empty() {
                c
            } else {
                format!("{c} ({})", what.join(", "))
            };
            parties.push(make(names.join(" + "), Some(at), &ts)?);
        }
    }
    let d = &defaults().night;
    Ok(Plan {
        name: f.name.unwrap_or_else(|| stem.to_string()),
        path: f.path,
        rooms: f.rooms,
        levels: f.levels,
        hours: f.hours.unwrap_or(d.hours),
        nights: f.nights.unwrap_or(d.nights),
        packs: f.packs,
        parties,
    })
}

/// A party named on the command line, with nothing set.
pub fn plain(classes: &[String]) -> Party {
    Party {
        name: classes.join(" + "),
        test: None,
        members: (classes.iter())
            .map(|c| Member {
                class: Some(c.clone()),
                ..Member::default()
            })
            .collect(),
        money: None,
    }
}

pub fn class_named(w: &World, name: &str) -> anyhow::Result<ClassNo> {
    let n = name.replace('_', " ");
    (w.classes.values())
        .find(|c| c.name.eq_ignore_ascii_case(&n))
        .map(|c| c.number)
        .with_context(|| {
            let all: Vec<&str> = w.classes.values().map(|c| c.name.as_str()).collect();
            format!(
                "no class `{name}`. A pack's class needs its pack. There are: {}",
                all.join(", ")
            )
        })
}

pub fn race_named(w: &World, name: &str) -> anyhow::Result<RaceNo> {
    (w.races.values())
        .find(|r| r.name.eq_ignore_ascii_case(name))
        .map(|r| r.number)
        .with_context(|| format!("no race `{name}`"))
}

fn item(w: &World, t: &Thing) -> anyhow::Result<ItemNo> {
    match t {
        Thing::Number(n) => {
            let n = ItemNo((*n).into());
            ensure!(w.items.contains_key(&n), "no item {}", n.0);
            Ok(n)
        }
        Thing::Name(name) => {
            let all: Vec<ItemNo> = (w.items.values())
                .filter(|i| i.name.eq_ignore_ascii_case(name))
                .map(|i| i.number)
                .collect();
            match all[..] {
                [] => bail!("no item is called `{name}`"),
                [n] => Ok(n),
                _ => bail!(
                    "{} items are called `{name}`: give a number instead, one of {}",
                    all.len(),
                    (all.iter().map(|n| n.0.to_string()))
                        .collect::<Vec<_>>()
                        .join(", ")
                ),
            }
        }
    }
}

fn armor_named(name: &str) -> anyhow::Result<ArmourType> {
    use ArmourType as T;
    Ok(match name.to_ascii_lowercase().as_str() {
        "robes" => T::Robes,
        "padded" => T::Padded,
        "leather" => T::StuddedRigidLeather,
        "chain" => T::Chainmail,
        "scale" => T::Scalemail,
        "plate" => T::Platemail,
        _ => bail!("armor = \"{name}\"? robes, padded, leather, chain, scale or plate"),
    })
}

fn build(w: &World, m: &Member, level: u16, many: bool) -> anyhow::Result<Build> {
    let class = class_named(w, m.class.as_deref().unwrap_or_default())?;
    let level = match m.level {
        Some(l) if l <= 0 => (i32::from(level) + l).max(1) as u16,
        Some(l) => l as u16,
        None => level,
    };
    let mut b = usual(w, class, level);
    let d = defaults();
    b.spare = d.script.spare_weight;
    if let Some(r) = &m.race {
        b.race = race_named(w, r)?;
    }
    if let Some(s) = &m.stats {
        b.order = Order::parse(s).with_context(|| format!("stats = \"{s}\"? \"str+hea+agi\""))?;
    }
    if let Some(s) = m.backstab {
        let race = w.races[&b.race].abilities.iter();
        let can = class_has(&w.classes[&class], Ability::ClassStealth)
            || race.clone().any(|a| a.0 == Ability::RaceStealth);
        ensure!(can || !s, "backstab: neither its class nor its race can");
        b.play.stab = s;
    }
    // in a party a mage strikes by hand and saves its mana; a healer's is what the party stops for
    let heals = hero::healer(&w.classes[&class]);
    b.play.save = many && b.play.magic && !heals;
    b.awaited = m.wait_for_mana.unwrap_or(!many || heals);
    if let Some(s) = m.spells {
        b.play.magic = s != Spells::None;
        b.play.save = s == Spells::Crowd;
    }
    // a caster's hands are for its spells, and a stealth class's for its stab
    if m.shield
        .unwrap_or(d.script.shield && !b.play.magic && !b.play.stab)
    {
        b.gear = Gear::Shield;
    }
    b.armour = m.armor.as_deref().map(armor_named).transpose()?;
    for t in m.weapon.iter().chain(m.wears.iter().flatten()) {
        b.found.push(item(w, t)?);
    }
    let r = &mut b.rules;
    for (to, set) in [
        (&mut r.rest_below, m.rest_below),
        (&mut r.rest_mana_below, m.rest_mana_below),
        (&mut r.heal_below, m.heal_below),
        (&mut r.heal_alone_below, m.heal_below),
        (&mut r.bless_above, m.bless_above),
        (&mut r.run_below, m.run_below),
        (&mut r.crowd, m.crowd),
    ] {
        *to = set.unwrap_or(*to);
    }
    b.slow = m.slow.unwrap_or(false);
    Ok(b)
}

/// Says which of its finds a character can't have on.
fn cannot(w: &mut World, b: &Build) -> anyhow::Result<()> {
    for n in &b.found {
        let i = &w.items[n];
        let name = i.name.clone();
        let least = i.abilities.iter().find(|a| a.0 == Ability::MinLevel);
        if let Some(a) = least
            && i32::from(a.1) > i32::from(b.level)
        {
            bail!("{name} is for level {} and up, not {}", a.1, b.level);
        }
        let one = Build {
            found: vec![*n],
            spare: 0,
            ..b.clone()
        };
        if !hero::can_wear(w, &one) {
            bail!("it can't use {name}: its class, its race or its strength won't have it");
        }
    }
    ensure!(
        hero::can_wear(w, b),
        "it can't have all of its finds on at once, or carry them with {} left free",
        b.spare
    );
    Ok(())
}

/// The party at a level, dressed: their money is in one pot. `tough`: who of them goes for the most
/// armour ([`Build::tough`]). `lift`: what a song adds to what each can carry ([`Build::lift`]).
pub fn outfit(
    w: &mut World,
    p: &Party,
    level: u16,
    tough: &[bool],
    lift: &[i32],
) -> anyhow::Result<Vec<Hero>> {
    let mut bs = Vec::new();
    for m in &p.members {
        let what = || format!("{} in {}", m.class.as_deref().unwrap_or("?"), p.name);
        let mut b = build(w, m, level, p.members.len() > 1).with_context(what)?;
        b.tough = tough.get(bs.len()).is_some_and(|&t| t);
        b.lift = lift.get(bs.len()).copied().unwrap_or(0);
        cannot(w, &b).with_context(what)?;
        bs.push(b);
    }
    hero::shop(w, &mut bs, p.money);
    let mut heroes: Vec<Hero> = bs.iter().map(|b| Hero::new(w, b)).collect();
    // it counts on one of them for healing, the best at it. Another who can heal is there for something
    // else: nobody stops for its mana, and it saves that as a mage does
    let heals = |h: &Hero| {
        let of = h.heals.iter().map(|s| hero::strength(s, h.build.level));
        of.fold(0.0, f64::max)
    };
    let does = |w: &World, h: &Hero| hero::healer(&w.classes[&h.build.class]);
    let most = (0..heroes.len())
        .filter(|&i| does(w, &heroes[i]))
        .max_by(|&i, &j| {
            heals(&heroes[i])
                .total_cmp(&heals(&heroes[j]))
                .then(j.cmp(&i))
        });
    for (i, (h, m)) in heroes.iter_mut().zip(&p.members).enumerate() {
        if p.members.len() > 1 && does(w, h) && Some(i) != most {
            h.build.awaited = m.wait_for_mana.unwrap_or(false);
            if m.spells.is_none() {
                h.build.play.save = h.build.play.magic;
            }
        }
    }
    Ok(heroes)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn plan(text: &str) -> anyhow::Result<Plan> {
        let root = Path::new(env!("CARGO_MANIFEST_DIR"));
        read_defaults(&root.join("defaults.toml")).unwrap();
        parse(text, "test")
    }

    const BASE: &str = "loop = \"x\"\nlevels = [8]\n[[member]]\nclass = \"Warrior\"\n\
                        weapon = \"axe\"\n[[member]]\nclass = \"Mage\"\n";

    #[test]
    fn a_swap_makes_a_party_for_each_and_leaves_the_rest() {
        let p = plan(&format!(
            "{BASE}[[swap]]\nout = \"warrior\"\nin = [\"Paladin\", \"Ranger\"]\n"
        ))
        .unwrap();
        let names: Vec<_> = p.parties.iter().map(|p| p.name.as_str()).collect();
        assert_eq!(names, ["Warrior + Mage", "Paladin + Mage", "Ranger + Mage"]);
        assert!(p.parties[0].members[0].weapon.is_some());
        // the Warrior's axe stays the Warrior's
        assert!(p.parties[1].members[0].weapon.is_none());
        assert_eq!(p.parties[1].test, Some(0));
    }

    #[test]
    fn a_change_keeps_the_class_and_what_was_set() {
        let p = plan(&format!(
            "{BASE}[[swap]]\nout = \"Warrior\"\narmor = \"padded\"\n"
        ))
        .unwrap();
        let w = &p.parties[1].members[0];
        assert_eq!(w.class.as_deref(), Some("Warrior"));
        assert_eq!(w.armor.as_deref(), Some("padded"));
        assert!(w.weapon.is_some());
        assert_eq!(p.parties[1].name, "Warrior (armor padded) + Mage");
    }

    #[test]
    fn what_is_misspelled_is_said() {
        for bad in [
            format!("{BASE}wepon = \"axe\"\n"),
            format!("{BASE}[[swap]]\nout = \"Mage\"\narmr = \"plate\"\n"),
            format!("{BASE}[[swap]]\nout = \"Thief\"\nin = [\"Bard\"]\n"),
            format!("{BASE}[[swap]]\nout = \"Mage\"\n"),
            format!("nihgts = 3\n{BASE}"),
            format!("{BASE}rest_below = 400\n"),
        ] {
            assert!(plan(&bad).is_err(), "{bad}");
        }
        let e = plan(&format!("{BASE}wepon = \"axe\"\n")).unwrap_err();
        assert!(format!("{e:#}").contains("wepon"), "{e:#}");
    }

    #[test]
    fn the_files_here_can_be_read() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR"));
        read_defaults(&root.join("defaults.toml")).unwrap();
        for f in std::fs::read_dir(root.join("parties")).unwrap().flatten() {
            if f.path().extension().is_some_and(|e| e == "toml") {
                read(&f.path()).unwrap();
            }
        }
    }
}
