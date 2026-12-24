//! The characters who fight: a class at a level, its stat points spent as a player would, in the
//! best gear it could buy with that level's money, and what it types in a fight.

use std::collections::BTreeMap;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::player::make::{CharacterSpec, make_character};
use silvermere_engine::player::secondary::{CalcMode, recalculate};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::{SessionId, World};
use silvermere_rules::progression::{cp_cost, cp_gain_for_level};
use silvermere_testkit::fixtures::base::enter;
use silvermere_types::enums::{Ability, ItemType, Magery, MessageLevel, SpellTarget, WornLocation};
use silvermere_types::flags::PlayerSettings;
use silvermere_types::ids::{AccountId, ClassNo, ItemNo, RaceNo, SpellNo};
use silvermere_types::records::{Character, Item, Spell};

use crate::world::RING;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Who {
    Warrior,
    Mage,
    Priest,
}

impl Who {
    pub fn parse(s: &str) -> Option<Self> {
        Some(match s {
            "warrior" => Self::Warrior,
            "mage" => Self::Mage,
            "priest" => Self::Priest,
            _ => return None,
        })
    }
    fn class(self) -> ClassNo {
        ClassNo(match self {
            Self::Warrior => 1,
            Self::Mage => 12,
            Self::Priest => 5,
        })
    }
    /// The stats points go into, first to last: strength, intellect, willpower, agility,
    /// health, charm by number.
    fn wants(self) -> [usize; 4] {
        match self {
            Self::Warrior => [0, 3, 4, 5],
            Self::Mage => [1, 4, 3, 2],
            Self::Priest => [2, 4, 3, 1],
        }
    }
}

/// What a character of a level has to spend on one thing, in gold.
fn purse(level: u16) -> i64 {
    match level {
        0..=9 => 200,
        10..=14 => 1_000,
        15..=19 => 4_000,
        20..=29 => 15_000,
        30..=39 => 60_000,
        _ => 250_000,
    }
}

fn ability(slots: &[(Ability, i16)], a: Ability) -> Option<i16> {
    slots.iter().find(|s| s.0 == a).map(|s| s.1)
}

fn gold(i: &Item) -> i64 {
    use silvermere_types::enums::Currency::*;
    let per = match i.currency {
        Copper => return i64::from(i.cost) / 100,
        Silver => return i64::from(i.cost) / 10,
        Gold => 1,
        Platinum => 100,
        _ => 10_000,
    };
    i64::from(i.cost) * per
}

/// Stock things a level can own: in a shop, or carried by a common monster; never a limited one.
fn goods(world: &World, level: u16) -> Vec<Item> {
    let mut have: Vec<ItemNo> = Vec::new();
    for s in world.shops.values() {
        have.extend(s.stock.iter().map(|k| k.item));
    }
    let ok = |i: &&Item| {
        i.limit == 0
            && gold(i) <= purse(level)
            && ability(&i.abilities, Ability::MinLevel).unwrap_or(0) <= level as i16
    };
    have.sort();
    have.dedup();
    have.iter()
        .filter_map(|n| world.items.get(n))
        .filter(ok)
        .cloned()
        .collect()
}

fn stats(world: &World, who: Who, level: u16) -> [Option<u16>; 6] {
    let race = &world.races[&RaceNo(1)];
    let base = [
        race.minstr,
        race.minint,
        race.minwil,
        race.minagi,
        race.minhea,
        race.mincha,
    ]
    .map(|v| v.max(1) as u16);
    let most = [
        race.maxstr,
        race.maxint,
        race.maxwil,
        race.maxagi,
        race.maxhea,
        race.maxcha,
    ]
    .map(|v| v.max(1) as u16);
    let mut now = base;
    let mut cp = u32::from(race.basecp.max(0) as u16);
    for l in 2..=level {
        cp += u32::from(cp_gain_for_level(l));
    }
    // ten points at a time, round the first three and then the fourth
    let wants = who.wants();
    let mut left = true;
    while left {
        left = false;
        for (k, &i) in wants.iter().enumerate() {
            if k == 3 && now[wants[0]] < most[wants[0]] {
                continue;
            }
            let to = (now[i] + 10).min(most[i]);
            let cost = cp_cost(base[i], to) - cp_cost(base[i], now[i]);
            if to > now[i] && cost <= cp {
                cp -= cost;
                now[i] = to;
                left = true;
            }
        }
    }
    now.map(Some)
}

/// A character ready to fight, and the things it has on.
#[derive(Clone)]
pub struct Hero {
    pub who: Who,
    pub level: u16,
    pub character: Character,
    pub gear: Vec<String>,
    /// The spells it keeps on itself, and casts at monsters or friends, best first.
    buffs: Vec<Spell>,
    bolts: Vec<Spell>,
    heals: Vec<Spell>,
}

/// `None` when it's too much to carry.
fn made(
    world: &mut World,
    who: Who,
    level: u16,
    items: &[ItemNo],
) -> Option<(Character, Vec<String>)> {
    let spec = CharacterSpec {
        firstname: "Testa".into(),
        lastname: String::new(),
        race: RaceNo(1),
        class: who.class(),
        sex: b'F',
        level,
        stats: stats(world, who, level),
        items: items.to_vec(),
        gold: 0,
    };
    let m = make_character(world, AccountId(1), "TESTA", &spec, 0).ok()?;
    Some((m.character, m.items))
}

/// What a spell does at `level`, on average.
fn strength(s: &Spell, level: u16) -> f64 {
    let l = if s.levelcap > 0 && s.levelcap < 200 {
        i32::from(level.min(s.levelcap as u16))
    } else {
        i32::from(level)
    };
    let up = |v: i16, inc: u8, per: u8| {
        i32::from(v)
            + if per > 0 {
                i32::from(inc) * l / i32::from(per)
            } else {
                0
            }
    };
    let lo = up(s.minval, s.mininc, s.minlvls);
    let hi = up(s.maxval, s.maxinc, s.maxlvls);
    f64::from(lo + hi) / 2.0
}

impl Hero {
    pub fn new(world: &mut World, who: Who, level: u16) -> Self {
        let goods = goods(world, level);
        let mut on: Vec<ItemNo> = Vec::new();
        let mut gear = Vec::new();
        // the weapon: the most damage for its time. A mage's is only what its hands may hold
        let mut slots: BTreeMap<u8, Vec<(f64, ItemNo)>> = BTreeMap::new();
        for i in &goods {
            if i.item_type == ItemType::Weapon && i.speed > 0 {
                let hits = f64::from(i.mindmg + i.maxdmg) / 2.0 / f64::from(i.speed) * 1000.0;
                slots.entry(255).or_default().push((hits, i.number));
            } else if i.item_type == ItemType::Armour
                && i.worn != WornLocation::Nowhere
                && i.ac + i.dr > 0
            {
                let v = f64::from(i.ac) + 3.0 * f64::from(i.dr);
                slots
                    .entry(i.worn.code() as u8)
                    .or_default()
                    .push((v, i.number));
            }
        }
        for (_, mut list) in slots.into_iter().rev() {
            list.sort_by(|a, b| b.0.total_cmp(&a.0).then(a.1.cmp(&b.1)));
            for (_, n) in list.into_iter().take(60) {
                let mut with = on.clone();
                with.push(n);
                let Some((_, lines)) = made(world, who, level, &with) else {
                    continue;
                };
                let line = lines.last().unwrap();
                // nothing that takes a thing already on off again
                let all_on = lines
                    .iter()
                    .all(|l| l.ends_with(": worn") || l.ends_with(": wielded"));
                if all_on {
                    gear.push(line.split(':').next().unwrap().to_string());
                    on.push(n);
                    break;
                }
            }
        }
        let (mut c, _) = made(world, who, level, &on).expect("a character");
        let school = match who {
            Who::Warrior => None,
            Who::Mage => Some(Magery::Mage),
            Who::Priest => Some(Magery::Priest),
        };
        let mut book: Vec<Spell> = world
            .spells
            .values()
            .filter(|s| {
                Some(s.magery) == school
                    && (1..=3).contains(&s.magelvl)
                    && (1..=level).contains(&s.level)
                    && !s.shortnm.trim().is_empty()
                    && s.mana > 0
                    && s.diff <= 50
            })
            .cloned()
            .collect();
        book.sort_by_key(|s| s.level);
        let mut by_word: BTreeMap<String, Spell> = BTreeMap::new();
        for s in book {
            by_word.entry(s.shortnm.to_lowercase()).or_insert(s);
        }
        let book: Vec<Spell> = by_word.into_values().collect();
        c.spellbook = vec![SpellNo(0); 100];
        for (i, s) in book.iter().take(100).enumerate() {
            c.spellbook[i] = s.number;
        }
        c.nspellslots = 100;
        // the game's own maker rolls every level's hit points at their highest: half is what a
        // player gets
        c.randomhp /= 2;
        recalculate(world, &mut c, CalcMode::Refill);
        let has = |s: &Spell, a: Ability| s.abilities.iter().any(|x| x.0 == a);
        let best = |mut v: Vec<Spell>| {
            v.sort_by(|a, b| strength(b, level).total_cmp(&strength(a, level)));
            v
        };
        let bolts = best(
            book.iter()
                .filter(|s| {
                    s.target == SpellTarget::MonsterOrSingle
                        && s.energy > 0
                        && (has(s, Ability::DamageArmour) || has(s, Ability::DamageNoArmour))
                })
                .cloned()
                .collect(),
        );
        let heals = best(
            book.iter()
                .filter(|s| {
                    s.target == SpellTarget::SelfOrSingle
                        && has(s, Ability::Heal)
                        && s.abilities.iter().filter(|a| a.0.code() != 0).count() <= 3
                })
                .cloned()
                .collect(),
        );
        // what a mage keeps up: blur, armour, and one shield (each shield ends the other)
        let word = |w: &str| book.iter().find(|s| s.shortnm.eq_ignore_ascii_case(w));
        let buffs = [word("blur"), word("armr"), word("mshi").or(word("shld"))]
            .into_iter()
            .flatten()
            .filter(|_| who == Who::Mage)
            .cloned()
            .collect();
        Self {
            who,
            level,
            character: c,
            gear,
            buffs,
            bolts,
            heals,
        }
    }

    /// Into the ring, whole.
    pub fn enter(&self, world: &mut World, name: &str) -> SessionId {
        let id = enter(world, name, RING.room.0, MessageLevel::Low);
        let mut c = self.character.clone();
        c.firstname = name.into();
        c.userid = name.to_ascii_uppercase();
        (c.map, c.room) = (RING.map, RING.room);
        c.settings |= PlayerSettings::VALIDATED | PlayerSettings::CANCAST;
        let n = AccountId(i64::from(id.0) + 100);
        let s = world.session_mut(id).unwrap();
        s.account = Some(AccountRef {
            id: n,
            username: c.userid.clone(),
            sysop: false,
            gameop: false,
            sex: b'F',
        });
        s.character = Some(c);
        world.pack_stores.load_character(n, Vec::new());
        silvermere_engine::lua::on_login(world, id);
        id
    }

    pub fn restore(&self, world: &mut World, id: SessionId) {
        let name = world
            .session(id)
            .unwrap()
            .player()
            .unwrap()
            .firstname
            .clone();
        let mut c = self.character.clone();
        c.firstname = name.clone();
        c.userid = name.to_ascii_uppercase();
        (c.map, c.room) = (RING.map, RING.room);
        c.settings |= PlayerSettings::VALIDATED | PlayerSettings::CANCAST;
        world.session_mut(id).unwrap().character = Some(c);
    }

    fn under(world: &World, id: SessionId, spell: SpellNo) -> bool {
        let p = world.session(id).unwrap().player().unwrap();
        p.spells.contains(&spell)
    }

    /// The spells it wants on itself and hasn't: the word to type for the next.
    pub fn buff(&self, world: &World, id: SessionId) -> Option<String> {
        let mana = world.session(id).unwrap().player().unwrap().mana;
        self.buffs
            .iter()
            .find(|s| !Self::under(world, id, s.number) && s.mana <= mana)
            .map(|s| s.shortnm.clone())
    }

    /// What it types this second at `foe`, with `friends` beside it, or nothing.
    pub fn types(
        &self,
        world: &World,
        id: SessionId,
        foe: &str,
        friends: &[SessionId],
    ) -> Option<String> {
        let me = world.session(id)?.player()?;
        let fights = silvermere_engine::combat::autocombat::is_inside_autocombat(world, id);
        if self.who == Who::Priest && me.settings.contains(PlayerSettings::CANCAST) {
            let hurt = friends
                .iter()
                .filter_map(|&f| world.session(f)?.player())
                .filter(|p| p.hp > 0)
                .min_by_key(|p| i32::from(p.hp) * 100 / i32::from(p.maxhp.max(1)))?;
            if i32::from(hurt.hp) * 100 / i32::from(hurt.maxhp.max(1)) < 70
                && let Some(s) = self.heals.iter().find(|s| s.mana <= me.mana)
            {
                return Some(format!("{} {}", s.shortnm, hurt.firstname));
            }
        }
        if fights {
            return None;
        }
        // the strongest bolt it can throw four times, or else the strongest at all
        let bolt = self
            .bolts
            .iter()
            .find(|s| s.mana * 4 <= me.mana)
            .or_else(|| self.bolts.iter().rfind(|s| s.mana <= me.mana));
        Some(match bolt {
            Some(s) if self.who != Who::Priest => format!("{} {foe}", s.shortnm),
            _ => format!("attack {foe}"),
        })
    }

    pub fn describe(&self) -> String {
        let c = &self.character;
        let mut out = format!(
            "{:?} {}: {} hp, {} mana, str {} int {} wil {} agi {} hea {}; {}",
            self.who,
            self.level,
            c.maxhp,
            c.maxmana,
            c.str,
            c.intel,
            c.wil,
            c.agi,
            c.hea,
            self.gear.join(", ")
        );
        let words = |v: &[Spell]| {
            v.iter()
                .map(|s| format!("{} ({:.0})", s.name, strength(s, self.level)))
                .collect::<Vec<_>>()
                .join(", ")
        };
        if !self.bolts.is_empty() {
            out += &format!("; casts {}", words(&self.bolts[..self.bolts.len().min(3)]));
        }
        if !self.heals.is_empty() {
            out += &format!("; heals {}", words(&self.heals[..self.heals.len().min(2)]));
        }
        out
    }
}

/// Types a line, and forgets what the game said.
pub fn say(world: &mut World, id: SessionId, line: &str) {
    execute_input(world, id, line, false);
    hush(world);
}

/// `--watch`: what the first of the party is told is printed.
pub static WATCH: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

pub fn hush(world: &mut World) {
    let watch = WATCH.load(std::sync::atomic::Ordering::Relaxed);
    for (n, id) in world.session_ids().into_iter().enumerate() {
        if watch && n == 0 {
            for l in silvermere_testkit::fixtures::casting::lines(world, id) {
                println!("  | {l}");
            }
        }
        if let Some(s) = world.session_mut(id) {
            s.output.clear();
        }
    }
    world.take_outbox();
}
