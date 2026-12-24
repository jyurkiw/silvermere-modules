//! The stock game's lairs, how hard each looks, and one fight in one: every fight starts from the
//! same world, and its dice from who fights what and which try it is, so it goes the same way on
//! any thread and in any order.

use std::collections::BTreeMap;
use std::path::Path;
use std::sync::Arc;

use silvermere::bridge;
use silvermere_db::Db;
use silvermere_engine::monsters::generate::{Reason, Request, generate_monster};
use silvermere_engine::scheduler::Scheduler;
use silvermere_engine::world::blank;
use silvermere_engine::{SeededRng, SessionId, World, WorldSnapshot};
use silvermere_rules::combat::hit_chance;
use silvermere_rules::spawn;
use silvermere_types::config::GameConfig;
use silvermere_types::enums::{Ability, Alignment, MonsterAttackType, RoomType};
use silvermere_types::ids::{MonsterNo, RoomKey};
use silvermere_types::records::{ActiveMonster, KnownMonster};

use crate::hero::{Hero, Round, say, strength, tick};
use crate::world::{RING, ring_room};

const WALL: i64 = 1_700_000_000;
/// Given up after this many seconds: nobody is winning it.
const LONGEST: u32 = 1200;
/// Or sooner, when neither side has been worse off than before for this long.
const STALE: u32 = 180;

/// A mix of monsters some lairs make, and how many at once.
#[derive(Clone, Debug)]
pub struct Lair {
    pub id: usize,
    pub kinds: Vec<MonsterNo>,
    pub size: usize,
    /// how many rooms have it
    pub rooms: u32,
    /// doublings of danger, by the formula
    pub rating: f64,
    /// experience for clearing it, on average
    pub exp: f64,
    pub name: String,
}

/// Your stock database, read only.
pub fn read(db: &Path) -> anyhow::Result<WorldSnapshot> {
    let rt = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()?;
    let url = format!(
        "sqlite://{}?mode=ro",
        db.display().to_string().replace('\\', "/")
    );
    let mut s = rt.block_on(async {
        let db = Db::connect(&url).await?;
        bridge::load_snapshot(&db).await
    })?;
    // a shop with no room to it sells nothing to anybody, however cheap
    let open: std::collections::BTreeSet<_> = s.rooms.iter().map(|r| r.shopnum).collect();
    for shop in &mut s.shops {
        if !open.contains(&shop.number) {
            shop.stock.iter_mut().for_each(|k| k.maxqty = 0);
        }
    }
    Ok(s)
}

/// How likely each of a pool is to be the one picked, as the game picks (`spawn::pick`): the
/// later ones more.
fn chances(n: usize) -> Vec<f64> {
    // p[i]: i is the choice and the walk goes on; done[i]: it stopped with i
    let (mut p, mut done) = (vec![0.0; n], vec![0.0; n]);
    p[0] = 1.0;
    for i in 1..n {
        let on: f64 = p.iter().sum();
        // of 1..=99: 29 take it, 1 stops the walk
        for k in 0..i {
            done[k] += p[k] / 99.0;
            p[k] *= 69.0 / 99.0;
        }
        p[i] = on * 29.0 / 99.0;
    }
    (0..n).map(|i| p[i] + done[i]).collect()
}

/// How long a monster lasts and how hard it hits, against one fighter for all of them.
fn danger(s: &WorldSnapshot, m: &KnownMonster) -> (f64, f64) {
    // the reference: a middling fighter of about level 20
    let (av, blow, blows) = (90, 22.0, 2.5);
    let (dv, armour) = (35, 2.0);
    let ab = |a: Ability| {
        m.abilities
            .iter()
            .find(|x| x.0 == a)
            .map_or(0.0, |x| f64::from(x.1))
    };
    let hit = f64::from(hit_chance(av, 0, i32::from(m.ac), 0, false)) / 100.0;
    let does = blows
        * hit
        * (blow - f64::from(m.dr) / 10.0).max(1.0)
        * (1.0 - (ab(Ability::Dodge) / 100.0).clamp(0.0, 0.8));
    let lasts = f64::from(m.maxhp) / (does - f64::from(m.hpregen) / 6.0).max(does * 0.1);
    let spell = |n: i16, level: i16| {
        s.spells
            .iter()
            .find(|x| x.number.0 == n && n != 0)
            .filter(|x| {
                x.abilities.iter().any(|a| {
                    matches!(
                        a.0,
                        Ability::DamageArmour
                            | Ability::DamageNoArmour
                            | Ability::StealHp
                            | Ability::Poison
                    )
                })
            })
            .map_or(0.0, |x| {
                strength(x, level.max(1) as u16).max(0.0) * f64::from(x.duration.clamp(1, 10))
            })
    };
    let mut hurts = 0.0;
    let mut used = 0.0;
    let mut before = 0.0;
    for a in m
        .attacks
        .iter()
        .filter(|a| a.kind != MonsterAttackType::None)
    {
        // the chances are written added up: 70, 100
        let p = (f64::from(a.pct) - before).max(0.0) / 100.0;
        before = f64::from(a.pct).max(before);
        used += p * f64::from(a.energy.max(100));
        hurts += p * match a.kind {
            MonsterAttackType::Normal => {
                let hit = f64::from(hit_chance(i32::from(a.accuracy), 0, dv, 0, false)) / 100.0;
                let mid = f64::from(a.min + a.max) / 2.0;
                hit * ((mid - armour).max(0.5) + spell(a.hitspell.0, m.level as i16))
            }
            MonsterAttackType::Spell => {
                spell(a.accuracy, a.max) * f64::from(a.min.clamp(0, 100)) / 100.0
            }
            _ => 0.0,
        };
    }
    let blows = if used > 0.0 {
        (f64::from(m.energy) / used).clamp(0.0, 6.0)
    } else {
        0.0
    };
    // and what it casts between its blows
    let mut before = 0.0;
    let mut casts = 0.0;
    for sp in m.spells.iter().filter(|x| x.spell.0 != 0) {
        let p = (f64::from(sp.pct) - before).max(0.0) / 100.0;
        before = f64::from(sp.pct).max(before);
        casts += p * spell(sp.spell.0, i16::from(sp.level));
    }
    (lasts.max(0.1), (hurts * blows + casts).max(0.05))
}

/// Every mix some stock lair makes, bosses (an hour or more to come back) left out, easiest
/// first by the formula.
pub fn lairs(s: &WorldSnapshot) -> Vec<Lair> {
    let by: BTreeMap<MonsterNo, &KnownMonster> = s.monsters.iter().map(|m| (m.number, m)).collect();
    let mut found: BTreeMap<(Vec<MonsterNo>, usize), u32> = BTreeMap::new();
    for r in s.rooms.iter().filter(|r| r.room_type == RoomType::Lair) {
        let pool: Vec<MonsterNo> = if r.genmonster.0 != 0 {
            vec![r.genmonster]
        } else if r.maxlevel > 0 {
            by.values()
                .filter(|m| {
                    (r.mongroup == -1 || m.montype.code() as i16 == r.mongroup)
                        && (r.minlevel == 0 || m.genindex >= r.minlevel)
                        && m.genindex <= r.maxlevel
                })
                .map(|m| m.number)
                .collect()
        } else {
            continue;
        };
        let pool: Vec<MonsterNo> = pool
            .into_iter()
            .filter(|n| {
                // to attack good folk is an evil act, and they start no fight themselves
                by.get(n).is_some_and(|m| {
                    m.regenhrs == 0
                        && !matches!(m.alignment, Alignment::Good | Alignment::LawfulGood)
                })
            })
            .collect();
        // somebody who can't be fought isn't a lair: nothing in it is worth anything
        if pool.is_empty() || r.maxmonsters == 0 || pool.iter().all(|n| by[n].exp == 0) {
            continue;
        }
        *found
            .entry((pool, usize::from(r.maxmonsters).min(15)))
            .or_default() += 1;
    }
    let mut out: Vec<Lair> = found
        .into_iter()
        .map(|((kinds, size), rooms)| {
            let (mut lasts, mut hurts, mut exp) = (0.0, 0.0, 0.0);
            for (p, n) in chances(kinds.len()).into_iter().zip(&kinds) {
                let m = by[n];
                let (l, h) = danger(s, m);
                lasts += p * l;
                hurts += p * h;
                exp += p * m.exp as f64 * f64::from(m.level);
            }
            let n = size as f64;
            // each hits until its turn to die
            let danger = lasts * hurts * n * (n + 1.0) / 2.0;
            let mut names: Vec<&str> = kinds.iter().map(|k| by[k].name.as_str()).collect();
            names.dedup();
            let more = names.len().saturating_sub(3);
            names.truncate(3);
            let name = format!(
                "{size}x {}{}",
                names.join(" / "),
                if more > 0 {
                    format!(" and {more} more")
                } else {
                    String::new()
                }
            );
            Lair {
                id: 0,
                size,
                rooms,
                rating: danger.log2(),
                exp: exp * n,
                name,
                kinds,
            }
        })
        .collect();
    out.sort_by(|a, b| {
        a.rating
            .total_cmp(&b.rating)
            .then_with(|| a.kinds.cmp(&b.kinds))
            .then(a.size.cmp(&b.size))
    });
    for (i, l) in out.iter_mut().enumerate() {
        l.id = i;
    }
    out
}

/// The snapshot with no room but the ring and those the engine must have, all of them bare: so
/// nothing elsewhere in the world takes time, or rolls the fight's dice.
pub fn strip(mut s: WorldSnapshot, cfg: &GameConfig) -> WorldSnapshot {
    let need: Vec<u32> = World::special_rooms(cfg).iter().map(|r| r.1).collect();
    s.rooms = need
        .iter()
        .collect::<std::collections::BTreeSet<_>>()
        .into_iter()
        .map(|&n| {
            let mut r = blank::clear_room(RoomKey::new(1, n));
            r.name = "Nowhere".into();
            r.light = 500;
            r
        })
        .collect();
    s.rooms.push(ring_room());
    s.active_monsters.clear();
    s
}

/// One thread's own world.
pub struct Arena {
    pub world: World,
    start: Live,
    caps: BTreeMap<(silvermere_types::ids::ClassNo, u16, String), [i64; 4]>,
}

/// Everything in a world that a fight changes, as it was before the first.
struct Live {
    scheduler: Scheduler,
    rooms: BTreeMap<RoomKey, silvermere_engine::world::RoomState>,
    active: silvermere_engine::monsters::ActiveMonsters,
    monsters: BTreeMap<MonsterNo, KnownMonster>,
    ids: silvermere_engine::SessionIds,
    cycles: silvermere_engine::cycles::CycleState,
    spawn: silvermere_engine::monsters::SpawnState,
    occupied: Vec<silvermere_engine::world::OccRoom>,
    restock: Vec<silvermere_engine::shops::RestockNode>,
    shops: BTreeMap<silvermere_types::ids::ShopNo, silvermere_types::records::Shop>,
    display: silvermere_engine::display::DisplayGlobals,
}

impl Live {
    fn of(w: &World) -> Self {
        Self {
            scheduler: w.scheduler.clone(),
            rooms: w.room_state.clone(),
            active: w.active_monsters.clone(),
            monsters: w.monsters.clone(),
            ids: w.ids.clone(),
            cycles: w.cycles.clone(),
            spawn: w.spawn.clone(),
            occupied: w.occupied.clone(),
            restock: w.restock.clone(),
            shops: w.shops.clone(),
            display: w.display.clone(),
        }
    }
}

#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Fight {
    pub won: bool,
    /// neither side won
    pub stuck: bool,
    pub secs: u32,
    /// the part of its hit points it took
    pub lost: f64,
    /// how long until it's fit again (`rested` only)
    pub rest: u32,
    pub exp: f64,
}

impl Arena {
    pub fn new(snapshot: &Arc<WorldSnapshot>) -> anyhow::Result<Self> {
        let mut world = World::load_seeded(
            GameConfig::default(),
            8,
            (**snapshot).clone(),
            WALL,
            1,
            true,
        )?;
        silvermere_engine::lua::start(&mut world).map_err(|e| anyhow::anyhow!("{e}"))?;
        crate::hero::hush(&mut world);
        let start = Live::of(&world);
        Ok(Self {
            world,
            start,
            caps: BTreeMap::new(),
        })
    }

    /// A character, made in a clean world too: its lasting spells roll dice.
    pub fn hero(&mut self, b: &crate::hero::Build) -> Hero {
        let seed = u64::from(b.level) * 7919 + b.class.0 as u64;
        // its money, shared out once for each class, armour and level
        let class = &self.world.classes[&b.class];
        let key = (b.class, b.level, format!("{:?}", class.armour));
        let caps = if let Some(&caps) = self.caps.get(&key) {
            caps
        } else {
            self.reset(seed);
            let mut alone = [crate::hero::usual(&self.world, b.class, b.level)];
            crate::hero::shop(&mut self.world, &mut alone, None);
            self.caps.insert(key, alone[0].caps);
            alone[0].caps
        };
        self.reset(seed);
        let b = crate::hero::Build { caps, ..b.clone() };
        Hero::new(&mut self.world, &b)
    }

    /// Everything as it was before the first fight.
    fn reset(&mut self, seed: u64) {
        let w = &mut self.world;
        let was = &self.start;
        w.scheduler = was.scheduler.clone();
        w.room_state = was.rooms.clone();
        w.active_monsters = was.active.clone();
        w.ids = was.ids.clone();
        w.cycles = was.cycles.clone();
        w.spawn = was.spawn.clone();
        w.occupied = was.occupied.clone();
        w.restock = was.restock.clone();
        // a shelf that isn't full rolls dice in a long fight
        for (n, s) in &mut w.shops {
            for (now, then) in s.stock.iter_mut().zip(&was.shops[n].stock) {
                now.qty = then.qty;
            }
        }
        w.display = was.display.clone();
        w.topten = Default::default();
        // the big tables only when a fight has changed them, which few do
        for (n, m) in &mut w.monsters {
            let k = &was.monsters[n];
            (m.curalive, m.killed_at) = (k.curalive, k.killed_at);
        }
        w.wall = WALL;
        w.rng = SeededRng::new(seed);
        w.evil_points.clear();
        w.evil_timers.clear();
        w.exit_reverts.clear();
        w.item_ownership.clear();
        w.unpaid_fights.clear();
        w.unseen_fights.clear();
        w.cast_roll = None;
        w.cast_teleport = (0, 0);
        w.atkmove = silvermere_rules::combat::Move::Attack;
        w.autocombat = Default::default();
        (w.today, w.minute) = (0, 0);
    }

    /// `rested`: a won fight goes on until the hero is fit for the next.
    pub fn fight(&mut self, hero: &Hero, lair: &Lair, seed: u64, rested: bool) -> Fight {
        self.reset(seed);
        let w = &mut self.world;
        let id = hero.enter(w, "Ada");
        if hero.build.play.stab {
            // one try, as somebody has who comes up to a lair
            say(w, id, "hide");
        }
        let mut exp = 0.0;
        for _ in 0..lair.size {
            let kind = spawn::pick(&lair.kinds, &mut w.rng).expect("a pool");
            let req = Request {
                areatype: -1,
                monnum: kind,
                minlevel: 0,
                maxlevel: 0,
                owner: None,
                ally: false,
                force: true,
                reason: Reason::Lair,
            };
            if generate_monster(w, RING, req).is_some() {
                let k = &w.monsters[&kind];
                exp += k.exp as f64 * f64::from(k.level);
            }
        }
        crate::hero::hush(w);
        let mut f = Fight::default();
        let mut round = Round::default();
        let (mut worst, mut since) = ((i32::MAX, i32::MAX), 0);
        loop {
            // whatever is there has to die, what it called up too
            let left = alive(w);
            if left.is_empty() {
                f.won = true;
                break;
            }
            if hp(w, id) <= 0 {
                break;
            }
            let theirs: i32 = ring(w).map(|m| i32::from(m.hp.max(0))).sum();
            let now = (theirs.min(worst.0), hp(w, id).min(worst.1));
            if now != worst {
                (worst, since) = (now, f.secs);
            }
            if f.secs >= LONGEST || f.secs - since >= STALE {
                f.stuck = true;
                break;
            }
            if let Some(line) = hero.types(w, id, &left, &[id], &mut round) {
                say(w, id, &line);
            }
            tick(w);
            f.secs += 1;
        }
        if f.won {
            let p = w.session(id).unwrap().player().unwrap();
            let max = f64::from(p.maxhp.max(1));
            f.lost = 1.0 - f64::from(hp(w, id)) / max;
            f.exp = exp;
            if rested {
                while f.rest < 3600 {
                    let p = w.session(id).unwrap().player().unwrap();
                    let ready = i32::from(p.hp) * 100 >= i32::from(p.maxhp) * 85
                        && i32::from(p.mana) * 100 >= i32::from(p.maxmana) * 75;
                    if ready || p.hp <= 0 {
                        break;
                    }
                    if f.rest % 30 == 0 {
                        say(w, id, "rest");
                    }
                    tick(w);
                    f.rest += 1;
                }
            }
        }
        hero.leave(w, id);
        f
    }
}

fn ring(w: &World) -> impl Iterator<Item = &ActiveMonster> {
    w.room_state[&RING]
        .monsters
        .iter()
        .filter(|m| m.0 != 0)
        .filter_map(|&m| w.active_monsters.peek(m))
}

fn alive(w: &World) -> Vec<String> {
    ring(w)
        .filter(|m| m.hp > 0)
        .map(|m| m.name.clone())
        .collect()
}

fn hp(w: &World, id: SessionId) -> i32 {
    let p = w.session(id).unwrap().player().unwrap();
    if p.map == RING.map {
        i32::from(p.hp)
    } else {
        0
    }
}

pub fn clear_ring(w: &mut World) {
    let there: Vec<_> = w.room_state[&RING]
        .monsters
        .iter()
        .copied()
        .filter(|m| m.0 != 0)
        .collect();
    for m in there {
        silvermere_engine::lua::with_script_rng(w, |w| {
            silvermere_engine::monsters::owned::despawn(w, m);
        });
    }
    if let Some(r) = w.room_state.get_mut(&RING) {
        for i in &mut r.items {
            i.item = Default::default();
            i.count = 0;
        }
        r.coins = Default::default();
        r.lastkill = 0;
        r.nummonsters = 0;
    }
}
