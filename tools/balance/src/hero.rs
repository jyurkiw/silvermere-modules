//! The characters who fight: any class at a level, made from its own record. Its stat points are
//! spent as a player would, it wears the best that level's money buys, knows the spells it could
//! have learned, and plays by one set of plain rules. Nothing here names a class.

use std::cell::RefCell;
use std::collections::{BTreeMap, HashMap};

use silvermere_engine::combat::player_fighter_side;
use silvermere_engine::commands::input::execute_input;
use silvermere_engine::output::Item as Told;
use silvermere_engine::player::make::{CharacterSpec, make_character};
use silvermere_engine::player::secondary::{CalcMode, recalculate};
use silvermere_engine::player_session::AccountRef;
use silvermere_engine::scheduler::on_fast_tick;
use silvermere_engine::{SessionId, World};
use silvermere_rules::combat::{AlignGroup, Move, dodge_chance, effective_crit, hit_chance};
use silvermere_rules::economy::buy_price;
use silvermere_rules::progression::exp_needed_for_level;
use silvermere_rules::progression::{cp_cost, cp_gain_for_level};
use silvermere_rules::regen::{class_stat, mana_regen};
use silvermere_rules::spells::{LegalBand, can_use_spell};
use silvermere_testkit::fixtures::base::enter;
use silvermere_text::Msg;
use silvermere_types::enums::{
    Ability, ArmourType, ItemType, Magery, MessageLevel, SpellTarget, WeaponType, WornLocation,
};
use silvermere_types::flags::PlayerSettings;
use silvermere_types::ids::{AccountId, ClassNo, ItemNo, RaceNo, RoomKey, SpellNo};
use silvermere_types::records::{Character, Class, Item, Race, Spell};

use crate::party::defaults;
use crate::world::RING;

pub const STAT: [&str; 6] = ["str", "int", "wil", "agi", "hea", "cha"];
const STR: usize = 0;
const INT: usize = 1;
const WIL: usize = 2;
const AGI: usize = 3;
const HEA: usize = 4;
const CHA: usize = 5;

/// The order stat points go in: ten at a time round the stats named, or each to its most before
/// the next. What's left goes to the others, as `tail` has them.
#[derive(Clone, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
pub struct Order {
    pub first: Vec<usize>,
    pub deep: bool,
}

impl Order {
    pub fn name(&self) -> String {
        let s: Vec<_> = self.first.iter().map(|&i| STAT[i]).collect();
        s.join(if self.deep { ">" } else { "+" })
    }
    pub fn parse(s: &str) -> Option<Self> {
        let deep = s.contains('>');
        let first = s
            .split(['>', '+'])
            .map(|p| STAT.iter().position(|x| *x == p))
            .collect::<Option<Vec<_>>>()?;
        Some(Self { first, deep })
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
pub enum Gear {
    /// the weapon that does the most (its backstab counted, for who opens with one), then the rest
    Best,
    /// a weapon made for backstabbing
    Stab,
    /// a shield first, then a weapon that leaves a hand for it
    Shield,
    /// no weapon: for fists and feet
    Bare,
}

impl Gear {
    pub fn parse(s: &str) -> Option<Self> {
        Some(match s {
            "Best" => Self::Best,
            "Stab" => Self::Stab,
            "Shield" => Self::Shield,
            "Bare" => Self::Bare,
            _ => return None,
        })
    }
}

/// How a character fights.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct Play {
    /// what it types to fight hand to hand
    pub word: String,
    /// hides before the fight, and opens with a backstab
    pub stab: bool,
    /// throws spells while there's mana
    pub magic: bool,
    /// but only at a crowd, and strikes by hand otherwise: its mana is for that and for blessings
    pub save: bool,
    /// casts this on the enemy first
    pub opener: Option<SpellNo>,
}

impl Default for Play {
    fn default() -> Self {
        Self {
            word: "attack".into(),
            stab: false,
            magic: false,
            save: false,
            opener: None,
        }
    }
}

/// How it plays a night, in percent (`[rules]` in defaults.toml).
#[derive(serde::Deserialize, Clone, Debug)]
#[serde(deny_unknown_fields)]
pub struct Rules {
    pub rest_below: i32,
    pub rest_mana_below: i32,
    pub heal_below: i32,
    pub heal_alone_below: i32,
    pub bless_above: i32,
    pub run_below: i32,
    /// how many monsters are worth an area spell to whoever saves its mana
    pub crowd: i32,
}

#[derive(Clone, Debug)]
pub struct Build {
    pub class: ClassNo,
    pub race: RaceNo,
    pub level: u16,
    pub order: Order,
    pub gear: Gear,
    pub play: Play,
    /// the dearest thing it may buy of each [`Want`], in gold: see [`shop`]
    pub caps: [i64; 4],
    /// weight kept free for what it carries besides
    pub spare: i32,
    /// wears this kind of armour, whatever its class's record says
    pub armour: Option<ArmourType>,
    /// things it has already, that cost nothing
    pub found: Vec<ItemNo>,
    /// carries so much, when it leads, that it walks slowly
    pub slow: bool,
    /// the party stops for its mana
    pub awaited: bool,
    /// wears the armour that stops most, and not what makes the best fighter of it alone
    pub tough: bool,
    /// how much more it can carry, in percent, by a song a friend keeps on it: it dresses for that
    pub lift: i32,
    pub rules: Rules,
}

pub fn class_has(c: &Class, a: Ability) -> bool {
    c.abilities.iter().any(|s| s.0 == a)
}

/// The race a class fights as, by what it can do (`[race]` in defaults.toml).
pub fn race_of<'a>(races: impl IntoIterator<Item = &'a Race>, c: &Class) -> RaceNo {
    let r = &defaults().race;
    let name = if class_has(c, Ability::ClassStealth) {
        &r.stealth
    } else if matches!(c.magery, Magery::None | Magery::Kai) {
        &r.other
    } else {
        &r.magic
    };
    let found = races
        .into_iter()
        .find(|r| r.name.eq_ignore_ascii_case(name));
    found
        .unwrap_or_else(|| panic!("[race] in defaults.toml: no race `{name}`"))
        .number
}

/// Whether a party counts on it for healing.
pub fn healer(c: &Class) -> bool {
    c.magelvl >= 2 && matches!(c.magery, Magery::Priest | Magery::Druid)
}

/// Whether its magic is songs: for the party, and not for the enemy.
pub fn bard(c: &Class) -> bool {
    c.magery == Magery::Bard
}

fn cast_stat(c: &Class) -> Option<usize> {
    match c.magery {
        Magery::Mage | Magery::Druid => Some(INT),
        Magery::Priest => Some(WIL),
        Magery::Bard => Some(CHA),
        _ => None,
    }
}

/// How a class plays before any pilot fight has said better: from hiding if it can hide, and with
/// spells if they're what it's for. A priest's are for healing.
pub fn usual_play(c: &Class) -> Play {
    Play {
        stab: class_has(c, Ability::ClassStealth),
        magic: c.magelvl >= 3 && c.magery != Magery::Priest,
        ..Play::default()
    }
}

/// A class as it's usually played, at a level.
pub fn usual(world: &World, class: ClassNo, level: u16) -> Build {
    let c = &world.classes[&class];
    build(c, race_of(world.races.values(), c), level)
}

/// The same, from the records alone.
pub fn build(c: &Class, race: RaceNo, level: u16) -> Build {
    Build {
        class: c.number,
        race,
        level,
        order: usual_order(c),
        gear: Gear::Best,
        play: usual_play(c),
        caps: [0; 4],
        spare: 0,
        armour: None,
        found: vec![],
        slow: false,
        awaited: true,
        tough: false,
        lift: 0,
        rules: defaults().rules.clone(),
    }
}

/// The stats that matter to a class.
pub fn main_stats(c: &Class) -> Vec<usize> {
    match cast_stat(c) {
        // a full caster has no use for strength
        Some(s) if c.magelvl >= 3 => vec![s, AGI, HEA],
        Some(s) => vec![STR, AGI, HEA, s],
        None => vec![STR, AGI, HEA],
    }
}

/// Where its points go before the pilot fights try to better it (`[stats]` in defaults.toml).
pub fn usual_order(c: &Class) -> Order {
    let s = &defaults().stats;
    let stealth = class_has(c, Ability::ClassStealth);
    let (list, cast) = match cast_stat(c) {
        Some(x) if c.magelvl >= 3 => (&s.caster, x),
        Some(x) if stealth => (&s.stealth_magic, x),
        Some(x) => (&s.magic, x),
        None if stealth => (&s.stealth, STR),
        None => (&s.other, STR),
    };
    Order::parse(&list.replace("cast", STAT[cast])).expect("read_defaults has looked")
}

/// What a character of a level has had to spend on gear and spells, in gold, all told: alone, or
/// for each member of a party (`[money]` in defaults.toml).
fn budget(world: &World, b: &Build, party: bool) -> i64 {
    let m = &defaults().money;
    let at = if party { &m.party } else { &m.alone };
    let l = f64::from(b.level);
    // between two of these it grows evenly, so no level is a cliff
    for w in at.windows(2) {
        let ((a, ga), (z, gb)) = (w[0], w[1]);
        if l <= z {
            let t = ((l - a) / (z - a)).max(0.0);
            return (ga.ln() + t * (gb.ln() - ga.ln())).exp().round() as i64;
        }
    }
    // and past them, what it earned on the way: a class that needs more experience has more
    let (known, gold) = at[at.len() - 1];
    let dear = world.classes[&b.class].exp + world.races[&b.race].exp;
    let need = |level: u16| exp_needed_for_level(level, dear) as f64;
    (gold + (need(b.level) - need(known as u16)) / 1000.0 * m.per_1000_exp) as i64
}

/// What gold goes on, in this order: spells that hurt and heal, armour for the body and legs, which
/// stops the most, a weapon, and then all the rest.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Want {
    Spells,
    Body,
    Weapon,
    Rest,
}

const WANTS: [Want; 4] = [Want::Spells, Want::Body, Want::Weapon, Want::Rest];

/// One of the lasting spells a caster buys as soon as it can (`[spells]` in defaults.toml).
fn early(s: &Spell) -> bool {
    let d = &defaults().spells;
    d.bless.contains(&s.name) || d.hinder.contains(&s.name)
}

/// The spells a caster hinders a crowd with.
pub fn hinders(h: &Hero) -> Vec<SpellNo> {
    let all = h.hinders.iter().filter(|s| early(s));
    all.map(|s| s.number).collect()
}

fn want(world: &World, i: &Item) -> Want {
    match (i.item_type, i.worn) {
        (ItemType::Weapon, _) => Want::Weapon,
        (ItemType::Armour, WornLocation::Torso | WornLocation::Legs) => Want::Body,
        (ItemType::Scroll, _) => {
            let spell = ability(&i.abilities, Ability::LinkSpell).unwrap_or(0);
            match world.spells.get(&SpellNo(spell)) {
                Some(s) if s.duration == 0 || early(s) => Want::Spells,
                _ => Want::Rest,
            }
        }
        _ => Want::Rest,
    }
}

/// Sets the dearest thing each may buy, as high as their money goes: a character's own, or a party's
/// one pot. They shop level by level on the way up, and keep what they have: armour bought at 6 isn't
/// handed back at 8 to pay for a scroll. Whatever money is new goes on what they want most first, for
/// everybody, and then on the next.
pub fn shop(world: &mut World, party: &mut [Build], money: Option<i64>) {
    let top = party.iter().map(|b| b.level).max().unwrap_or(1);
    let mut caps = [0; WANTS.len()];
    for level in 1..=top {
        let mut then: Vec<Build> = party.to_vec();
        for b in &mut then {
            // one who is behind the others was behind them then
            b.level = (b.level + level).saturating_sub(top).max(1);
            // nor could it use yet what it found later
            let level = b.level as i16;
            b.found.retain(|n| {
                ability(&world.items[n].abilities, Ability::MinLevel).unwrap_or(0) <= level
            });
        }
        // a purse of its own is what they have in the end, and no more than that on the way
        let pot: i64 = (then.iter())
            .map(|b| {
                let by_now = budget(world, b, then.len() > 1);
                money.map_or(by_now, |m| if level == top { m } else { m.min(by_now) })
            })
            .sum();
        caps = spend(world, &then, pot, caps);
    }
    for b in party {
        b.caps = caps;
    }
}

/// How dear a party buys with all it has had, when it bought as dear as `caps` before. Of each want
/// there's one limit for them all: those whose best is cheap stop spending by themselves, and what they
/// leave goes to whoever wears plate or reads scrolls.
fn spend(
    world: &mut World,
    party: &[Build],
    pot: i64,
    mut caps: [i64; WANTS.len()],
) -> [i64; WANTS.len()] {
    let mut prices: Vec<i64> = prices(world, 50)
        .into_values()
        .filter(|&p| p <= pot)
        .chain([0])
        .collect();
    prices.sort_unstable();
    prices.dedup();
    for k in 0..WANTS.len() {
        let had = caps[k];
        let dearer: Vec<i64> = prices.iter().copied().filter(|&p| p > had).collect();
        // the dearest of them they can pay for, or what they had
        let (mut lo, mut hi) = (0, dearer.len() + 1);
        while hi - lo > 1 {
            let mid = (lo + hi) / 2;
            caps[k] = dearer[mid - 1];
            let mut all = 0;
            for b in party {
                all += spent(world, &Build { caps, ..b.clone() });
            }
            if all <= pot {
                lo = mid;
            } else {
                hi = mid;
            }
        }
        caps[k] = if lo == 0 { had } else { dearer[lo - 1] };
    }
    caps
}

/// What a character's gear and spells cost it.
fn spent(world: &mut World, b: &Build) -> i64 {
    let price = prices(world, charm(world, b));
    let on = Hero::dress(world, b);
    let gear: i64 = (on.iter().filter(|n| !b.found.contains(n)))
        .map(|n| price[n])
        .sum();
    gear + scrolls(world, b).iter().map(|s| s.2).sum::<i64>()
}

/// The scrolls a character has bought by its level: name, the level it bought it, and the price.
/// Those it would use at each level on the way, for nobody reads every scroll, and what it has
/// outgrown was paid for too.
pub fn scrolls(world: &mut World, b: &Build) -> Vec<(String, u16, i64)> {
    type Bought = BTreeMap<SpellNo, (String, u16, i64)>;
    // class, race, charm, level and the dearest it can pay for, of each kind of spell
    type Who = (u16, u16, u16, u16, [i64; 2]);
    thread_local! {
        static KNOWN: RefCell<HashMap<Who, Bought>> = RefCell::default();
    }
    if matches!(world.classes[&b.class].magery, Magery::None | Magery::Kai) {
        return vec![];
    }
    let price = prices(world, charm(world, b));
    // no dearer than the dearest there is
    let dearest = price.values().copied().max().unwrap_or(0);
    let caps = b.caps.map(|c| c.min(dearest));
    let mut bought = Bought::new();
    for level in 1..=b.level {
        let paid = [caps[Want::Spells as usize], caps[Want::Rest as usize]];
        let key = (b.class.0, b.race.0, charm(world, b), level, paid);
        if let Some(known) = KNOWN.with_borrow(|k| k.get(&key).cloned()) {
            bought = known;
            continue;
        }
        let then = Build {
            level,
            caps,
            ..b.clone()
        };
        let (h, keep) = Hero::unblessed(world, &then, &[]);
        // a bard sings for its party, and never buys a song that only hurts
        let sings = bard(&world.classes[&b.class]);
        let hurts = usize::from(!sings);
        let used: Vec<SpellNo> = (h.bolts.iter().take(2 * hurts))
            .chain(h.areas.iter().take(hurts))
            .chain(h.heals.iter().take(2))
            .chain(h.cures.iter().take(1))
            .chain(&keep)
            .chain((h.hinders.iter().filter(|s| early(s))).take(if sings { 3 } else { 1 }))
            .map(|s| s.number)
            .filter(|n| !bought.contains_key(n))
            .collect();
        for (n, &p) in &price {
            for a in &world.items[n].abilities {
                let spell = SpellNo(a.1);
                if a.0 == Ability::LinkSpell && used.contains(&spell) {
                    let name = world.spells[&spell].name.clone();
                    let e = bought.entry(spell).or_insert((name, level, p));
                    e.2 = p.min(e.2);
                }
            }
        }
        KNOWN.with_borrow_mut(|k| k.insert(key, bought.clone()));
    }
    let mut out: Vec<_> = bought.into_values().collect();
    out.sort_by_key(|s| s.1);
    out
}

/// What each thing in a shop costs somebody of that charm, in gold, by the game's own sum: where
/// it's cheapest, that shop's markup on it.
fn prices(world: &World, charm: u16) -> BTreeMap<ItemNo, i64> {
    let mut out = BTreeMap::new();
    for s in world.shops.values() {
        // what never comes in only lies there when somebody has sold it
        for k in (s.stock.iter()).filter(|k| k.maxqty > 0 && k.regennum > 0 && k.regenpct > 0) {
            if let Some(i) = world.items.get(&k.item) {
                let copper = buy_price(i.cost as _, i.currency, s.markup, charm);
                let p = copper.div_ceil(100) as i64;
                let e = out.entry(k.item).or_insert(p);
                *e = p.min(*e);
            }
        }
    }
    out
}

fn charm(world: &World, b: &Build) -> u16 {
    stats(&world.races[&b.race], &b.order, b.level)[5]
}

fn ability(slots: &[(Ability, i16)], a: Ability) -> Option<i16> {
    slots.iter().find(|s| s.0 == a).map(|s| s.1)
}

/// Things a level can own: in a shop; never a limited or a cursed one.
fn goods(world: &World, b: &Build) -> Vec<Item> {
    let ok = |i: &&Item| {
        i.limit == 0
            && ability(&i.abilities, Ability::MinLevel).unwrap_or(0) <= b.level as i16
            && !i
                .abilities
                .iter()
                .any(|a| matches!(a.0, Ability::Cursed | Ability::MajorCurse))
    };
    prices(world, charm(world, b))
        .into_iter()
        .filter_map(|(n, p)| world.items.get(&n).map(|i| (i, p)))
        .filter(|&(i, p)| p <= b.caps[want(world, i) as usize])
        .map(|(i, _)| i)
        .filter(ok)
        .cloned()
        .collect()
}

/// The stats at `level`, the points spent level by level in `order` and never taken back.
pub fn stats(race: &Race, order: &Order, level: u16) -> [u16; 6] {
    let row = |v: [i16; 6]| v.map(|v| v.max(1) as u16);
    let base = row([
        race.minstr,
        race.minint,
        race.minwil,
        race.minagi,
        race.minhea,
        race.mincha,
    ]);
    let most = row([
        race.maxstr,
        race.maxint,
        race.maxwil,
        race.maxagi,
        race.maxhea,
        race.maxcha,
    ]);
    // the whole list of points to buy, first to last
    let mut list: Vec<usize> = Vec::new();
    let mut to = base;
    let push = |set: &[usize], deep: bool, list: &mut Vec<usize>, to: &mut [u16; 6]| {
        let step = if deep { 1000 } else { 10 };
        loop {
            let before = list.len();
            for &i in set {
                for _ in 0..step {
                    if to[i] < most[i] {
                        to[i] += 1;
                        list.push(i);
                    }
                }
            }
            if list.len() == before {
                break;
            }
        }
    };
    push(&order.first, order.deep, &mut list, &mut to);
    let rest: Vec<usize> = [CHA, WIL, INT, STR]
        .into_iter()
        .filter(|i| !order.first.contains(i))
        .collect();
    push(&rest, false, &mut list, &mut to);
    let mut now = base;
    let mut cp = u32::from(race.basecp.max(0) as u16);
    let mut next = list.into_iter().peekable();
    for l in 1..=level {
        if l > 1 {
            cp += u32::from(cp_gain_for_level(l));
        }
        while let Some(&i) = next.peek() {
            let cost = cp_cost(base[i], now[i] + 1) - cp_cost(base[i], now[i]);
            if cost > cp {
                break;
            }
            cp -= cost;
            now[i] += 1;
            next.next();
        }
    }
    now
}

/// A character ready to fight, and the things it has on.
#[derive(Clone)]
pub struct Hero {
    pub build: Build,
    pub name: String,
    pub character: Character,
    pub gear: Vec<String>,
    /// the spells it has on it when the fight starts
    pub buffs: Vec<Spell>,
    /// what it keeps up on others: whose place in the party, and the spell
    pub gifts: Vec<(usize, Spell)>,
    /// of what it keeps up, what the leader is dressed for: that never runs out
    pub vital: Vec<Spell>,
    /// lasting spells it could cast on others
    pub lasting: Vec<Spell>,
    /// at one enemy, and at all of them, most damage first
    pub bolts: Vec<Spell>,
    pub areas: Vec<Spell>,
    pub heals: Vec<Spell>,
    /// what ends a poison, the cheapest first
    pub cures: Vec<Spell>,
    /// what it could open with, to hinder an enemy
    pub hinders: Vec<Spell>,
}

fn spec(world: &World, b: &Build, items: &[ItemNo]) -> CharacterSpec {
    CharacterSpec {
        firstname: "Testa".into(),
        lastname: String::new(),
        race: b.race,
        class: b.class,
        sex: b'F',
        level: b.level,
        stats: stats(&world.races[&b.race], &b.order, b.level).map(Some),
        items: items.to_vec(),
        gold: 0,
    }
}

/// `None` when it's too much to carry, or something wouldn't go on.
fn made(world: &mut World, b: &Build, items: &[ItemNo]) -> Option<(Character, Vec<String>)> {
    let spec = spec(world, b, items);
    let was = world.classes[&b.class].armour;
    world.classes.get_mut(&b.class).unwrap().armour = b.armour.unwrap_or(was);
    let m = make_character(world, AccountId(1), "TESTA", &spec, 0);
    world.classes.get_mut(&b.class).unwrap().armour = was;
    let m = m.ok()?;
    let on = m
        .items
        .iter()
        .all(|l| l.ends_with(": worn") || l.ends_with(": wielded"));
    // over two thirds of what it can carry, it would be too slow to fight
    let light = (i32::from(m.character.wgt) + b.spare) * 3
        <= silvermere_engine::items::inventory::max_weight(world, &m.character) * (100 + b.lift)
            / 100
            * 2;
    (on && light).then_some((m.character, m.items))
}

/// Whether it can be cast again on somebody who still has it. In the stock game one that only raises
/// stats can't be: it takes the mana, and fails. The renew_buffs pack changes that.
pub fn renews(w: &World, s: &Spell) -> bool {
    use Ability as A;
    let pack = |x: &(String, String)| x.0.contains("renew_buffs");
    if (w.script_setup.as_ref()).is_some_and(|p| p.sources.iter().any(pack)) {
        return true;
    }
    (s.abilities.iter()).any(|a| {
        !matches!(
            a.0,
            A::None
                | A::Strength
                | A::Intellect
                | A::Wisdom
                | A::Agility
                | A::Health
                | A::Charm
                | A::DescMsg
                | A::RemoveSpell
        )
    })
}

/// How much more, in percent, somebody can carry with this spell on: the game's 48 for each point of
/// strength, and 36 more above 100.
pub fn lifts(s: &Spell, by: u16, c: &Character) -> i32 {
    let does = |a: Ability| {
        let v = s.abilities.iter().find(|x| x.0 == a)?.1;
        Some(if v == 0 {
            strength(s, by) as i32
        } else {
            i32::from(v)
        })
    };
    let holds = |s: i32| s * 48 + (s - 100).max(0) * 36;
    let now = i32::from(c.str);
    let more = does(Ability::Strength).map_or(0, |v| {
        (holds(now + v) - holds(now)) * 100 / holds(now).max(1)
    });
    more + does(Ability::Encumbrance).unwrap_or(0)
}

/// What a spell does at `level`, on average.
pub fn strength(s: &Spell, level: u16) -> f64 {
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

fn has(s: &Spell, a: Ability) -> bool {
    s.abilities.iter().any(|x| x.0 == a)
}

/// The engine's own numbers for a character's blows and defence, against a plain enemy of its
/// level: how much it does in a round, and how much of an enemy's blows gets through.
#[derive(Clone, Copy, Debug)]
pub struct Sheet {
    pub hurts: f64,
    pub takes: f64,
    pub ac: i32,
    pub dr: i32,
    pub dodge: i32,
    pub crit: i32,
}

pub fn sheet(world: &World, id: SessionId, c: &Character, mv: Move) -> Sheet {
    let l = f64::from(c.level);
    let f = player_fighter_side(world, id, c, mv, mv, AlignGroup::Neutral).unwrap_or_default();
    let foe_dv = (10.0 + 1.1 * l) as i32;
    let foe_av = (35.0 + 1.6 * l) as i32;
    let foe_hit = 8.0 + 0.7 * l;
    let blows = (1000.0 / f64::from(f.energy.clamp(200, 1000))).min(6.0);
    let hit = f64::from(hit_chance(f.av, 0, foe_dv, 0, false)) / 100.0;
    let crit = f64::from(effective_crit(f.crit.max(0))) / 100.0;
    let mid = f64::from(f.mindmg + f.maxdmg) / 2.0;
    let hurts = blows * hit * (mid * (1.0 - crit) + 3.0 * f64::from(f.maxdmg) * crit);
    let gets = f64::from(hit_chance(foe_av, f.defmod, f.dv, 0, false)) / 100.0
        * (1.0 - f64::from(dodge_chance(f.dodge.max(0), foe_av, false)) / 100.0)
        * (foe_hit - f64::from(f.dr) / 10.0).max(foe_hit * 0.05);
    Sheet {
        hurts: hurts.max(0.1),
        takes: (gets / foe_hit).max(0.005),
        ac: f.dv,
        dr: f.dr,
        dodge: f.dodge,
        crit: f.crit,
    }
}

/// One number for how good a character is, to choose between things to wear and spells to keep
/// up: how long it lasts times how hard it hits, as a logarithm.
fn worth(world: &World, id: SessionId, c: &Character, class: &Class) -> f64 {
    let s = sheet(world, id, c, Move::Attack);
    // a full caster's blows hardly count, and its mana does
    let blows = match class.magelvl {
        3.. if class.magery != Magery::Kai => 0.15,
        _ => 1.0,
    };
    let mut v = blows * s.hurts.ln() - s.takes.ln() + f64::from(c.maxhp.max(1)).ln();
    if cast_stat(class).is_some() {
        v += 0.4 * f64::from(c.maxmana + 10).ln() + 0.004 * f64::from(c.spellcast);
    }
    // some monsters are hurt only by magic weapons: worth a little to have
    let magic = world.items.get(&c.weapon).map_or(0, |w| {
        let of = |a| ability(&w.abilities, a).unwrap_or(0);
        of(Ability::Magical)
            .max(of(Ability::HitMagical))
            .clamp(0, 5)
    });
    v += 0.05 * f64::from(magic);
    v + 0.02 * f64::from(c.shield.max(0)) + 0.001 * f64::from(c.healrate)
}

/// The part of a fight a backstab is: a monster lasts a party about three rounds, and the stab
/// takes the first.
const STAB: f64 = 1.0 / 3.0;

/// What a weapon adds for one who opens with a backstab: the damage of a whole fight, stab
/// and all, against that of the plain blows [`worth`] counts.
fn stab_worth(world: &World, id: SessionId, c: &Character) -> f64 {
    let plain = sheet(world, id, c, Move::Attack).hurts;
    let f = player_fighter_side(
        world,
        id,
        c,
        Move::Backstab,
        Move::Backstab,
        AlignGroup::Neutral,
    )
    .unwrap_or_default();
    // an enemy defends against a stab with half its armour and half its perception
    let foe_dv = (10.0 + 1.1 * f64::from(c.level)) as i32 / 2;
    let hit = f64::from(hit_chance(f.av, 0, foe_dv, 0, true)) / 100.0;
    let stab = hit * f64::from(f.mindmg + f.maxdmg) / 2.0;
    ((1.0 - STAB) + STAB * stab / plain).ln()
}

/// A shorter spell is not worth keeping up.
const LASTS: i16 = 20;

/// Whether it can use, and carry, what it's given.
pub fn can_wear(world: &mut World, b: &Build) -> bool {
    made(world, b, &b.found).is_some()
}

impl Hero {
    pub fn new(world: &mut World, b: &Build) -> Self {
        let on = Self::dress(world, b);
        Self::with(world, b, &on)
    }

    /// What it wears: place by place, whatever makes the best fighter of it.
    pub fn dress(world: &mut World, b: &Build) -> Vec<ItemNo> {
        let class = world.classes[&b.class].clone();
        let id = enter(world, "Testa", RING.room.0, MessageLevel::Low);
        let mut slots: BTreeMap<u8, Vec<(f64, ItemNo)>> = BTreeMap::new();
        let has: Vec<Item> = b.found.iter().map(|n| world.items[n].clone()).collect();
        for i in goods(world, b) {
            // the place is taken by something found
            if has.iter().any(|h| {
                h.item_type == i.item_type && (h.item_type == ItemType::Weapon || h.worn == i.worn)
            }) {
                continue;
            }
            if i.item_type == ItemType::Weapon && i.speed > 0 {
                let stab = i.abilities.iter().any(|a| a.0 == Ability::BackstabAv);
                // who fights with a shield keeps a hand for it, bought or not
                let both = matches!(
                    i.wpntype,
                    WeaponType::TwoHandBlunt | WeaponType::TwoHandSharp
                );
                if b.gear == Gear::Bare
                    || (b.gear == Gear::Stab && !stab)
                    || (b.gear == Gear::Shield && both)
                {
                    continue;
                }
                let v = f64::from(i.mindmg + i.maxdmg);
                slots.entry(1).or_default().push((v, i.number));
            } else if i.item_type == ItemType::Armour && i.worn != WornLocation::Nowhere {
                let v = f64::from(i.ac) + 3.0 * f64::from(i.dr);
                let place = match i.worn {
                    WornLocation::OffHand if b.gear == Gear::Shield => 0,
                    WornLocation::Torso => 2,
                    WornLocation::Legs => 3,
                    WornLocation::OffHand => 4,
                    w => 5 + w.code() as u8,
                };
                slots.entry(place).or_default().push((v, i.number));
            }
        }
        let mut on: Vec<ItemNo> = b.found.clone();
        let start = made(world, b, &on).expect("a character");
        let value = |world: &World, c: &Character| {
            let stab = if b.play.stab {
                stab_worth(world, id, c)
            } else {
                0.0
            };
            worth(world, id, c, &class) + stab
        };
        let mut best = value(world, &start.0);
        for (place, mut list) in slots {
            list.sort_by(|a, b| b.0.total_cmp(&a.0).then(a.1.cmp(&b.1)));
            if b.tough && place > 1 && list[0].0 > 0.0 {
                // the most armour it can carry
                for (v, n) in list {
                    let mut with = on.clone();
                    with.push(n);
                    if v > 0.0
                        && let Some((c, _)) = made(world, b, &with)
                    {
                        best = value(world, &c);
                        on = with;
                        break;
                    }
                }
                continue;
            }
            let mut found: Option<(f64, ItemNo)> = None;
            let mut tried = 0;
            for (_, n) in list {
                let mut with = on.clone();
                with.push(n);
                let Some((c, _)) = made(world, b, &with) else {
                    continue;
                };
                let v = value(world, &c);
                if found.is_none_or(|f| v > f.0) {
                    found = Some((v, n));
                }
                tried += 1;
                // every weapon: a light one may stab better than a heavy one
                if place > 1 && tried >= 14 {
                    break;
                }
            }
            // a shield or a weapon asked for goes on whatever it does to the rest
            if let Some((v, n)) = found
                && (v > best || place <= 1)
            {
                best = v;
                on.push(n);
            }
        }
        world.sessions.remove(&id);
        world.ids.free(id);
        on
    }

    pub fn with(world: &mut World, b: &Build, on: &[ItemNo]) -> Self {
        let class = world.classes[&b.class].clone();
        let (mut hero, keep) = Self::unblessed(world, b, on);
        hero.keep_up(world, &class, &keep);
        hero
    }

    /// Before its lasting spells are cast, and those it could cast.
    fn unblessed(world: &mut World, b: &Build, on: &[ItemNo]) -> (Self, Vec<Spell>) {
        let level = b.level;
        let class = world.classes[&b.class].clone();
        let (mut c, lines) = made(world, b, on).expect("a character");
        let gear = lines
            .iter()
            .map(|l| l.split(':').next().unwrap().to_string())
            .collect();
        let band = LegalBand::of_evil(c.evil);
        // what somebody can learn: a Kai class its powers, the others what there's a scroll of
        // that they can pay for
        let price = prices(world, charm(world, b));
        let taught: std::collections::BTreeSet<i16> = world
            .items
            .values()
            .filter(|i| i.item_type == ItemType::Scroll && i.limit == 0)
            .filter(|i| {
                let cap = b.caps[want(world, i) as usize];
                price.get(&i.number).is_some_and(|&p| p <= cap)
            })
            .flat_map(|i| i.abilities.iter())
            .filter(|a| a.0 == Ability::LinkSpell)
            .map(|a| a.1)
            .collect();
        let mut book: Vec<Spell> = world
            .spells
            .values()
            .filter(|s| {
                s.magery == class.magery
                    && class.magery != Magery::None
                    && s.level > 0
                    && !s.shortnm.trim().is_empty()
                    && (class.magery == Magery::Kai || taught.contains(&s.number.0))
                    && can_use_spell(s, &class, level, band).is_ok()
            })
            .cloned()
            .collect();
        // a pack may keep a power from a class: a Kensei has its own, and not the Mystic's
        if class.magery == Magery::Kai {
            let id = enter(world, "Testa", RING.room.0, MessageLevel::Low);
            world.session_mut(id).unwrap().character = Some(c.clone());
            book.retain(|s| silvermere_engine::lua::learns_power(world, id, s.number));
            world.sessions.remove(&id);
            world.ids.free(id);
        }
        book.sort_by_key(|s| (s.level, s.number));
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
        let best = |mut v: Vec<Spell>| {
            v.sort_by(|a, b| {
                strength(b, level)
                    .total_cmp(&strength(a, level))
                    .then(a.number.cmp(&b.number))
            });
            v
        };
        let pick = |f: &dyn Fn(&Spell) -> bool| -> Vec<Spell> {
            best(book.iter().filter(|s| f(s)).cloned().collect())
        };
        // a spell it fails more than half the time is one it hasn't got yet
        let sure = |s: &Spell| s.diff >= 100 || i32::from(c.spellcast) + i32::from(s.diff) >= 50;
        let harm = |s: &Spell| {
            sure(s)
                && s.energy > 0
                && s.duration == 0
                && (has(s, Ability::DamageArmour)
                    || has(s, Ability::DamageNoArmour)
                    || has(s, Ability::StealHp))
        };
        use SpellTarget as T;
        let bolts =
            pick(&|s| harm(s) && matches!(s.target, T::MonsterOrSingle | T::Monster | T::Any));
        let areas =
            pick(&|s| harm(s) && matches!(s.target, T::FullAttack | T::DivAttack | T::DivArea));
        let heals = pick(&|s| {
            sure(s)
                && s.duration == 0
                && matches!(
                    s.target,
                    T::SelfOrSingle | T::OnSelf | T::FullParty | T::DivParty
                )
                && has(s, Ability::Heal)
                && strength(s, level) > 0.0
        });
        let mut cures = pick(&|s| {
            sure(s)
                && s.duration == 0
                && matches!(s.target, T::SelfOrSingle | T::Any)
                && has(s, Ability::CurePoison)
        });
        cures.sort_by_key(|s| s.mana);
        let hinders: Vec<Spell> = book
            .iter()
            .filter(|s| {
                sure(s)
                    && (s.duration > 0 || s.durinc > 0)
                    && matches!(s.target, T::MonsterOrSingle | T::FullAttack | T::Any)
                    && !has(s, Ability::Enslave)
            })
            .cloned()
            .collect();
        let keep: Vec<Spell> = book
            .iter()
            .filter(|s| {
                sure(s)
                    && s.duration >= LASTS
                    && matches!(
                        s.target,
                        T::OnSelf | T::SelfOrSingle | T::FullParty | T::DivParty
                    )
                    && !has(s, Ability::EvilInCombat)
            })
            .cloned()
            .collect();
        let hero = Self {
            build: b.clone(),
            name: class.name.clone(),
            character: c,
            gear,
            buffs: vec![],
            gifts: vec![],
            vital: vec![],
            lasting: keep
                .iter()
                .filter(|s| s.target != T::OnSelf)
                .cloned()
                .collect(),
            bolts,
            areas,
            heals,
            cures,
            hinders,
        };
        (hero, keep)
    }

    /// Casts what it can keep on itself, in the engine, and stays with what makes it better: a
    /// spell that ends another is kept only if the change was worth it.
    fn keep_up(&mut self, world: &mut World, class: &Class, spells: &[Spell]) {
        if spells.is_empty() {
            return;
        }
        let id = self.enter(world, "Testa");
        let mut left: Vec<&Spell> = spells.iter().collect();
        let mut now = self.character.clone();
        let mut value = worth(world, id, &now, class);
        loop {
            // each in turn on what's up already, and the best of them stays
            let mut best: Option<(f64, usize, Character)> = None;
            for (k, s) in left.iter().enumerate() {
                self.place(world, id, &now);
                let mut done = None;
                for _ in 0..40 {
                    let p = world.session_mut(id).unwrap().character.as_mut().unwrap();
                    p.mana = p.maxmana as i16;
                    p.hp = p.maxhp;
                    say(world, id, &s.shortnm);
                    let p = world.session(id).unwrap().player().unwrap();
                    if p.spells.contains(&s.number) {
                        done = Some(p.clone());
                        break;
                    }
                    for _ in 0..5 {
                        tick(world);
                    }
                }
                let Some(mut c) = done else { continue };
                // it doesn't run down the others while this one is cast
                for i in 0..c.spells.len() {
                    if let Some(j) = now
                        .spells
                        .iter()
                        .position(|n| n.0 != 0 && *n == c.spells[i])
                    {
                        c.spellrnds[i] = now.spellrnds[j];
                    }
                }
                recalculate(world, &mut c, CalcMode::Refill);
                let v = worth(world, id, &c, class);
                if v > value + 0.002 && best.as_ref().is_none_or(|b| v > b.0) {
                    best = Some((v, k, c));
                }
            }
            let Some((v, k, c)) = best else { break };
            value = v;
            now = c;
            left.remove(k);
        }
        self.leave(world, id);
        now.energy = now.maxenergy;
        now.delay = 0;
        self.buffs = now
            .spells
            .iter()
            .filter(|n| n.0 != 0)
            .filter_map(|n| world.spells.get(n).cloned())
            .collect();
        self.character = now;
    }

    fn place(&self, world: &mut World, id: SessionId, c: &Character) {
        let name = world.session(id).unwrap().player().unwrap();
        let name = name.firstname.clone();
        let mut c = c.clone();
        c.userid = name.to_ascii_uppercase();
        c.firstname = name;
        (c.map, c.room) = (RING.map, RING.room);
        c.settings |= PlayerSettings::VALIDATED | PlayerSettings::CANCAST;
        world.session_mut(id).unwrap().character = Some(c);
    }

    /// Into the ring, whole.
    pub fn enter(&self, world: &mut World, name: &str) -> SessionId {
        let id = enter(world, name, RING.room.0, MessageLevel::Low);
        let n = AccountId(i64::from(id.0) + 100);
        self.place(world, id, &self.character);
        let s = world.session_mut(id).unwrap();
        s.account = Some(AccountRef {
            id: n,
            username: name.to_ascii_uppercase(),
            sysop: false,
            gameop: false,
            sex: b'F',
        });
        world.pack_stores.load_character(n, Vec::new());
        silvermere_engine::lua::on_login(world, id);
        id
    }

    pub fn leave(&self, world: &mut World, id: SessionId) {
        silvermere_engine::combat::autocombat::kill_autocombat(world, id);
        world.sessions.remove(&id);
        world.ids.free(id);
    }

    pub fn restore(&self, world: &mut World, id: SessionId) {
        self.place(world, id, &self.character);
    }

    /// What it types this second at `foes` (by name), with `friends` beside it, or nothing.
    pub fn types(
        &self,
        world: &World,
        id: SessionId,
        foes: &[String],
        friends: &[SessionId],
        round: &mut Round,
    ) -> Option<String> {
        let me = world.session(id)?.player()?;
        let play = &self.build.play;
        let foe = foes.first()?;
        let room = RoomKey {
            map: me.map,
            room: me.room,
        };
        let can = me.settings.contains(PlayerSettings::CANCAST);
        let fights = silvermere_engine::combat::autocombat::is_inside_autocombat(world, id);
        // the blow from hiding comes first of all
        if play.stab && !round.stabbed {
            round.stabbed = true;
            return Some(format!("backstab {foe}"));
        }
        if can {
            let part = |p: &Character| i32::from(p.hp) * 100 / i32::from(p.maxhp.max(1));
            let hurt = friends
                .iter()
                .filter_map(|&f| world.session(f)?.player())
                .filter(|p| p.hp > 0)
                .min_by_key(|p| part(p))?;
            // somebody on the ground first: off the party's list, but a spell by name lands
            if let Some(line) = self.raises(world, id, friends) {
                return Some(line);
            }
            let r = &self.build.rules;
            let line = if friends.len() > 1 {
                r.heal_below
            } else {
                r.heal_alone_below
            };
            if part(hurt) < line
                && let Some(s) = self.heals.iter().find(|s| {
                    s.mana <= me.mana
                        && (hurt.firstname == me.firstname || s.target != SpellTarget::OnSelf)
                })
            {
                let whole = hurt.firstname == me.firstname
                    || matches!(s.target, SpellTarget::FullParty | SpellTarget::DivParty);
                return Some(if whole {
                    s.shortnm.clone()
                } else {
                    format!("{} {}", s.shortnm, hurt.firstname)
                });
            }
            if let Some(n) = play.opener
                && (friends.len() < 2 || foes.len() >= r.crowd.max(1) as usize)
                && round.opened < 3
                && let Some(s) = self.hinders.iter().find(|s| s.number == n)
                && s.mana.saturating_add(self.floor()) <= me.mana
                && !round.hindered(world, room, s.number)
            {
                round.opened += 1;
                return Some(if s.target == SpellTarget::FullAttack {
                    s.shortnm.clone()
                } else {
                    format!("{} {foe}", s.shortnm)
                });
            }
        }
        // an area spell is given up when one enemy is left
        let crowd = if play.save {
            self.build.rules.crowd.max(1) as usize
        } else {
            2
        };
        // who saves its mana throws a bolt when it's within a tick of full: the tick would be lost
        let brims = i32::from(me.mana) + self.back(world) >= i32::from(me.maxmana);
        let again = round.area && foes.len() < crowd || round.bolt && !brims;
        if fights && !again {
            return None;
        }
        (round.area, round.bolt) = (false, false);
        if play.magic && can {
            // what it does in a round to everybody it hits, for a spell it can throw four times;
            // or else, and always when alone, the strongest it can throw at all
            let does = |s: &Spell, n: usize| {
                let casts = (1000 / i32::from(s.energy.max(200) as i16)).max(1);
                let on = suits(world, room, s, n);
                strength(s, self.build.level) * f64::from(casts) * on
            };
            let mut list: Vec<(f64, &Spell, bool)> = Vec::new();
            if !play.save || brims {
                list.extend(self.bolts.iter().map(|s| (does(s, 1), s, false)));
            }
            if foes.len() >= crowd {
                list.extend(self.areas.iter().map(|s| (does(s, foes.len()), s, true)));
            }
            let best = |times: i16| {
                list.iter()
                    .filter(|x| x.0 > 0.0 && x.1.mana.saturating_mul(times) <= me.mana)
                    .max_by(|a, b| a.0.total_cmp(&b.0).then(b.1.number.cmp(&a.1.number)))
            };
            if let Some(&(_, s, area)) =
                best(if play.save || friends.len() < 2 { 1 } else { 4 }).or_else(|| best(1))
            {
                (round.area, round.bolt) = (area, play.save && !area);
                return Some(if area {
                    s.shortnm.clone()
                } else {
                    format!("{} {foe}", s.shortnm)
                });
            }
        }
        if fights {
            return None;
        }
        Some(format!("{} {foe}", play.word))
    }

    /// The heal it casts by name on a friend who is down, if there's one and it has the mana.
    pub fn raises(&self, world: &World, id: SessionId, friends: &[SessionId]) -> Option<String> {
        let me = world.session(id)?.player()?;
        let down = friends
            .iter()
            .filter_map(|&f| world.session(f)?.player())
            .filter(|p| p.hp <= 0 && (p.map, p.room) == (me.map, me.room))
            .max_by_key(|p| p.hp)?;
        let by_name = |s: &&Spell| {
            s.mana <= me.mana
                && !matches!(
                    s.target,
                    SpellTarget::OnSelf | SpellTarget::FullParty | SpellTarget::DivParty
                )
        };
        let s = self.heals.iter().find(by_name)?;
        Some(format!("{} {}", s.shortnm, down.firstname))
    }

    /// The cure it casts on a friend who is poisoned, between fights.
    pub fn cures(&self, world: &World, id: SessionId, friends: &[SessionId]) -> Option<String> {
        let me = world.session(id)?.player()?;
        let s = self.cures.iter().find(|s| s.mana <= me.mana)?;
        let sick = friends
            .iter()
            .filter_map(|&f| world.session(f)?.player())
            .filter(|p| p.poison > 0 && p.hp > 0 && (p.map, p.room) == (me.map, me.room))
            .max_by_key(|p| p.poison)?;
        Some(format!("{} {}", s.shortnm, sick.firstname))
    }

    /// The mana that comes back by itself every 30 seconds.
    fn back(&self, w: &World) -> i32 {
        let c = &self.character;
        let class = &w.classes[&c.class];
        let stat = class_stat(class.magery, c.intel, c.wil, c.cha);
        mana_regen(class.magery, stat, c.level, class.magelvl, c.manarate)
    }

    /// The part of the mana that comes back by itself that keeping a spell up takes.
    pub fn upkeep(&self, w: &World, s: &Spell) -> f64 {
        let c = &self.character;
        let slot = c.spells.iter().position(|n| *n == s.number);
        let level = match s.levelcap {
            1.. => i32::from(s.levelcap).min(i32::from(self.build.level)),
            _ => i32::from(self.build.level),
        };
        let grows = i32::from(s.durinc) * level / i32::from(s.durlvls).max(1);
        let rounds = slot.map_or(i32::from(s.duration) + grows, |i| i32::from(c.spellrnds[i]));
        // spell rounds are 3 seconds, and mana comes back every 30
        let per_minute = f64::from(s.mana) * 20.0 / f64::from(rounds.max(1));
        per_minute / f64::from((self.back(w) * 2).max(1))
    }

    /// Whether it lives by its spells and has no mana for any that hurt.
    pub fn dry(&self, mana: i16) -> bool {
        self.build.play.magic && !self.bolts.is_empty() && self.bolts.iter().all(|s| s.mana > mana)
    }

    /// The mana it keeps back, whatever else goes without: every song the leader is dressed for, twice,
    /// for one may fail.
    pub fn floor(&self) -> i16 {
        self.vital.iter().map(|s| s.mana).sum::<i16>() * 2
    }

    /// The same, with no lasting spell on it.
    pub fn bare(&self, world: &World) -> Self {
        let mut one = self.clone();
        one.character.spells = [SpellNo(0); 10];
        recalculate(world, &mut one.character, CalcMode::Refill);
        one.buffs.clear();
        one.gifts.clear();
        one
    }

    /// How much better a spell of this one makes `other`, or `None` if it does nothing for it.
    pub fn helps(&self, world: &mut World, other: &Self, s: &Spell) -> Option<f64> {
        let (me, it) = (self.enter(world, "Testa"), other.enter(world, "Testb"));
        let class = world.classes[&other.build.class].clone();
        let before = worth(world, it, &other.character, &class);
        let line = if matches!(s.target, SpellTarget::FullParty | SpellTarget::DivParty) {
            say(world, me, "invite Testb");
            say(world, it, "join Testa");
            s.shortnm.clone()
        } else {
            format!("{} Testb", s.shortnm)
        };
        let mut gain = None;
        for _ in 0..40 {
            let p = world.session_mut(me).unwrap().character.as_mut().unwrap();
            p.mana = p.maxmana as i16;
            say(world, me, &line);
            let p = world.session(it).unwrap().player().unwrap();
            if p.spells.contains(&s.number) {
                let mut c = p.clone();
                recalculate(world, &mut c, CalcMode::Refill);
                gain = Some(worth(world, it, &c, &class) - before);
                break;
            }
            for _ in 0..5 {
                tick(world);
            }
        }
        self.leave(world, me);
        other.leave(world, it);
        gain.filter(|&g| g > 0.01)
    }

    pub fn describe(&self) -> String {
        let c = &self.character;
        let b = &self.build;
        let mut out = format!(
            "{} {}: {} hp, {} mana, str {} int {} wil {} agi {} hea {} cha {} ({}); {}",
            self.name,
            b.level,
            c.maxhp,
            c.maxmana,
            c.str,
            c.intel,
            c.wil,
            c.agi,
            c.hea,
            c.cha,
            b.order.name(),
            self.gear.join(", ")
        );
        let words = |v: &[Spell], n: usize| {
            v.iter()
                .take(n)
                .map(|s| format!("{} ({:.0})", s.name, strength(s, b.level)))
                .collect::<Vec<_>>()
                .join(", ")
        };
        for (what, v) in [
            ("keeps up", &self.buffs),
            ("throws", &self.bolts),
            ("throws at all", &self.areas),
            ("heals", &self.heals),
        ] {
            if !v.is_empty() {
                out += &format!("; {what} {}", words(v, 8.min(v.len())));
            }
        }
        out
    }
}

/// How much of a spell gets through to what's in the ring, as anybody knows who has met them: some
/// spells do nothing to the living, or the dead, and fire little to a red dragon. For an area
/// spell that hits each in full, added up; otherwise of the first (`n` is 1), or their mean.
fn suits(world: &World, room: RoomKey, s: &Spell, n: usize) -> f64 {
    use silvermere_types::enums::Element;
    let of = |a: Ability, m: &silvermere_types::records::KnownMonster| {
        m.abilities.iter().find(|x| x.0 == a).map(|x| x.1)
    };
    let element = match s.element {
        Element::Cold => Some(Ability::ColdDefence),
        Element::Hot => Some(Ability::HotDefence),
        Element::Stone => Some(Ability::ResistStone),
        Element::Poison => Some(Ability::PoisonImmune),
        Element::Water => Some(Ability::ResistWater),
        Element::Lightning => Some(Ability::ResistLightning),
        _ => None,
    };
    let part: Vec<f64> = world.room_state[&room]
        .monsters
        .iter()
        .filter(|m| m.0 != 0)
        .filter_map(|&m| world.active_monsters.peek(m))
        .filter(|m| m.hp > 0)
        .filter_map(|m| world.monsters.get(&m.knownnum))
        .take(n)
        .map(|m| {
            let barred = has(s, Ability::KillDead) && m.undead == 0
                || has(s, Ability::AffectsAnimal) && of(Ability::Animal, m).is_none()
                || has(s, Ability::AffectsLiving) && of(Ability::NonLiving, m).is_some();
            if barred {
                return 0.0;
            }
            let resist = element.and_then(|a| of(a, m)).unwrap_or(0);
            (1.0 - f64::from(resist) / 100.0).max(0.0)
        })
        .collect();
    let all: f64 = part.iter().sum();
    if s.target == SpellTarget::FullAttack {
        all
    } else {
        all / part.len().max(1) as f64
    }
}

/// What a character has done in this fight.
#[derive(Default)]
pub struct Round {
    stabbed: bool,
    opened: u8,
    /// throwing a bolt that brimming mana paid for
    bolt: bool,
    pub area: bool,
}

impl Round {
    /// It wasn't hidden as the fight began: no backstab.
    pub fn seen(&mut self) {
        self.stabbed = true;
    }

    /// Whether an enemy in the ring has the spell on it.
    fn hindered(&self, world: &World, room: RoomKey, spell: SpellNo) -> bool {
        world.room_state[&room]
            .monsters
            .iter()
            .filter(|m| m.0 != 0)
            .filter_map(|&m| world.active_monsters.peek(m))
            .any(|m| m.spells.iter().any(|s| s.spell == spell))
    }
}

/// Types a line, and forgets what the game said.
pub fn say(world: &mut World, id: SessionId, line: &str) {
    if WATCH.load(std::sync::atomic::Ordering::Relaxed) {
        println!("  > {line}");
    }
    execute_input(world, id, line, false);
    hush(world);
}

/// Types a line, and reads the answer.
pub fn ask(world: &mut World, id: SessionId, line: &str) -> String {
    execute_input(world, id, line, false);
    let said = silvermere_testkit::fixtures::casting::lines(world, id).join("\n");
    hush(world);
    said
}

pub fn tick(w: &mut World) {
    w.wall += 1;
    on_fast_tick(w);
    hush(w);
}

/// `--watch`: what the first of the party is told is printed.
pub static WATCH: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

thread_local! {
    /// Killing blows since [`take_kills`], and how many of them were the backstab itself.
    static KILLS: RefCell<HashMap<SessionId, (u32, u32)>> = RefCell::default();
}

/// Only the one who lands the killing blow is told of the coins.
fn count_kills(id: SessionId, told: &[Told]) {
    let mut stab = false;
    for t in told {
        let Told::Msg { msg, .. } = t else { continue };
        match &**msg {
            Msg::CombatYouHit { verb, .. } => stab = verb.starts_with("surprise"),
            Msg::CoinsDropStart => KILLS.with_borrow_mut(|k| {
                let k = k.entry(id).or_default();
                *k = (k.0 + 1, k.1 + u32::from(stab));
                stab = false;
            }),
            _ => {}
        }
    }
}

/// Everybody's killing blows on this thread since the last time, and those by backstab.
pub fn take_kills() -> HashMap<SessionId, (u32, u32)> {
    KILLS.take()
}

pub fn hush(world: &mut World) {
    let watch = WATCH.load(std::sync::atomic::Ordering::Relaxed);
    for (n, id) in world.session_ids().into_iter().enumerate() {
        if watch && n == 0 {
            for l in silvermere_testkit::fixtures::casting::lines(world, id) {
                println!("  | {l}");
            }
        }
        if let Some(s) = world.session_mut(id) {
            count_kills(id, s.output.items());
            s.output.clear();
        }
    }
    world.take_outbox();
}
