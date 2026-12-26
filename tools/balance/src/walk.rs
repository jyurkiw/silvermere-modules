//! A night on a loop, played as a script plays it (design/scripted.md): the real rooms of the
//! stock world, their real lairs, and nobody at the keys.

use std::collections::hash_map::Entry;
use std::collections::{HashMap, VecDeque};
use std::path::Path;

use anyhow::{Context, bail};
use silvermere_engine::commands::rest::has_ability;
use silvermere_engine::items::inventory::{
    max_weight, remove_item_from_inventory, update_encumbrance,
};
use silvermere_engine::{SessionId, World};
use silvermere_rules::economy::{coin_weight, sell_price};
use silvermere_types::enums::{Ability, Alignment, ExitType, RoomType, ShopType, SpellTarget};
use silvermere_types::flags::{PlayerStatus, PlayerStatus2};
use silvermere_types::ids::{ItemNo, MapId, MessageNo, RoomId, RoomKey};
use silvermere_types::records::Spell;

use crate::hero::{Hero, Round, ask, hush, renews, say, take_kills, tick};
use crate::party::defaults;

/// How far somebody runs.
const RUN_ROOMS: usize = 2;
/// And somebody alone, who has nobody to come back to.
const RUN_ALONE: usize = 10;
/// A lantern's light, held all night: it costs 2 gold and nobody goes down there without one.
const LANTERN: i16 = 175;

/// Rope and grapple: 84 to carry, and no use in a fight.
const ROPE: ItemNo = ItemNo(191);

pub struct Loop {
    pub name: String,
    pub rooms: Vec<RoomKey>,
}

/// A MudPlay loop, found by its name under its folder of stock loops.
pub fn read_loop(mudplay: &Path, name: &str) -> anyhow::Result<Loop> {
    let at = mudplay.join("Defaults/nav-seed/stock/Loops");
    let mut dirs = vec![at.clone()];
    while let Some(d) = dirs.pop() {
        let list = std::fs::read_dir(&d).with_context(|| d.display().to_string())?;
        for p in list.flatten().map(|e| e.path()) {
            if p.is_dir() {
                dirs.push(p);
            } else if p.extension().is_some_and(|e| e == "loop")
                && p.file_stem()
                    .is_some_and(|s| s.to_string_lossy().eq_ignore_ascii_case(name))
            {
                return Ok(Loop {
                    name: p.file_stem().unwrap().to_string_lossy().into(),
                    rooms: waypoints(&std::fs::read_to_string(&p)?)?,
                });
            }
        }
    }
    bail!("no stock loop is called `{name}` under {}", at.display())
}

/// The rooms of a loop's file, in order: each `"Room": "map/room"`. One with a command of its
/// own isn't played.
fn waypoints(text: &str) -> anyhow::Result<Vec<RoomKey>> {
    let mut out = Vec::new();
    for l in text.lines().map(str::trim) {
        if let Some(v) = l.strip_prefix("\"Room\":") {
            let v = v.trim().trim_matches(|c| c == '"' || c == ',');
            let (m, r) = v.split_once('/').context("a room")?;
            out.push(RoomKey::new(m.parse()?, r.parse()?));
        } else if l.starts_with("\"Command\": \"") {
            bail!("this loop types commands between rooms: not built yet");
        }
    }
    Ok(out)
}

#[derive(Default, Clone, Debug)]
pub struct Night {
    pub laps: f64,
    pub kills: u32,
    pub fighting: u32,
    pub resting: u32,
    pub walking: u32,
    pub runs: u32,
    /// trips to the bank, and the seconds they took
    pub trips: u32,
    /// seconds without a song the leader is dressed for
    pub bare: u32,
    pub banking: u32,
    pub members: Vec<Member>,
}

#[derive(Default, Clone, Debug)]
pub struct Member {
    pub class: String,
    pub exp: f64,
    /// in gold: its coins, and what its loot sells for
    pub gold: f64,
    /// of that, the loot
    pub loot: f64,
    /// what it carries to sell
    haul: Vec<ItemNo>,
    /// when it was lost, where, and how
    pub lost: Option<(u32, RoomKey, &'static str)>,
    /// blows aimed at it, as monster-seconds spent on it
    pub hunted: u32,
    /// backstabs made from hiding
    pub stabs: u32,
    /// killing blows, and those that were the backstab itself
    pub finished: u32,
    pub finished_by_stab: u32,
    /// area spells begun
    pub areas: u32,
    /// how often it dropped, and how often it got up again
    pub drops: u32,
    pub raised: u32,
    /// of its gold, what's in the bank
    banked: f64,
    /// how much of what it can carry it carried, in percent, step by step
    load: (u64, u64),
}

impl Member {
    pub fn load(&self) -> u64 {
        self.load.0 / self.load.1.max(1)
    }
}

struct Walker<'a> {
    hero: &'a Hero,
    id: SessionId,
    round: Round,
    name: &'static str,
    foes: usize,
    /// when it was last beside the leader
    with: u32,
    /// it takes itself to be sneaking
    hidden: bool,
    /// on the ground, but alive
    down: bool,
    lives: i16,
}

/// How long a leader's client goes back for somebody who couldn't follow, in seconds.
const COME_BACK: u32 = 120;

const NAMES: [&str; 6] = ["Ada", "Bert", "Cleo", "Dora", "Egon", "Flora"];

fn room_of(w: &World, id: SessionId) -> RoomKey {
    let p = w.session(id).unwrap().player().unwrap();
    RoomKey {
        map: p.map,
        room: p.room,
    }
}

fn part(now: i32, max: i32) -> i32 {
    if max <= 0 { 100 } else { now * 100 / max }
}

/// Hit points and mana, in percent.
fn fit(w: &World, id: SessionId) -> (i32, i32) {
    let p = w.session(id).unwrap().player().unwrap();
    let mana = part(i32::from(p.mana), i32::from(p.maxmana));
    (part(i32::from(p.hp), i32::from(p.maxhp)), mana)
}

/// Alone and out of mana, a caster fights on by hand only against one enemy that's nearly dead.
fn spent(w: &World, a: &Walker, room: RoomKey) -> bool {
    let mana = w.session(a.id).unwrap().player().unwrap().mana;
    let all: Vec<_> = w.room_state.get(&room).map_or(vec![], |r| {
        r.monsters
            .iter()
            .filter(|m| m.0 != 0)
            .filter_map(|&m| w.active_monsters.peek(m))
            .filter(|m| m.hp > 0 && !skipped(&m.name))
            .filter(|m| !matches!(m.alignment, Alignment::Good | Alignment::LawfulGood))
            .map(|m| i32::from(m.hp) * 5 < i32::from(m.maxhp))
            .collect()
    });
    a.hero.dry(mana) && all != [true]
}

fn purse(w: &World, id: SessionId) -> f64 {
    let c = w.session(id).unwrap().player().unwrap().coins;
    f64::from(c.copper) / 100.0
        + f64::from(c.silver) / 10.0
        + f64::from(c.gold)
        + f64::from(c.platinum) * 100.0
}

/// Takes coins from the floor, each time by whoever has most room for them: they're heavy.
fn collect(w: &mut World, ids: &[SessionId], what: &str, mut n: u32) {
    for _ in 0..ids.len() {
        let p = |i: SessionId| w.session(i).unwrap().player().unwrap();
        let Some(who) = ids.iter().copied().min_by_key(|&i| p(i).encumpct) else {
            return;
        };
        let most = max_weight(w, p(who));
        let left = most * 66 / 100 - i32::from(p(who).wgt) - coin_weight(p(who).coins);
        // three coins weigh one; and the last one takes what nobody has room for
        let take = if left > 0 { n.min(left as u32 * 3) } else { n };
        say(w, who, &format!("get {take} {what}"));
        n -= take;
        if n == 0 {
            return;
        }
    }
}

/// What a shop gives for a thing, in gold, to whoever of these has most Charm.
fn worth(w: &World, ids: &[SessionId], item: ItemNo) -> f64 {
    let charm = |&i: &SessionId| w.session(i).unwrap().player().unwrap().cha;
    let best = ids.iter().map(charm).max().unwrap_or(0);
    (w.items.get(&item)).map_or(0.0, |i| {
        sell_price(i.cost as _, i.currency, best as _) as f64 / 100.0
    })
}

/// Takes what's worth selling (`sells` in defaults.toml) from the floor, whoever has most room for
/// it: who took what.
fn loot(w: &mut World, ids: &[SessionId], here: RoomKey) -> Vec<(SessionId, ItemNo)> {
    let sells = &defaults().realm.sells;
    let mut out = vec![];
    let lying: Vec<(ItemNo, i16)> = (w.room_state[&here].items.iter())
        .filter(|i| i.item.0 != 0)
        .map(|i| (i.item, i.count + 1))
        .collect();
    for (item, n) in lying {
        let Some(kind) = w.items.get(&item) else {
            continue;
        };
        let (name, weight) = (kind.name.clone(), i32::from(kind.weight));
        if !sells.contains(&name) {
            continue;
        }
        for _ in 0..n {
            let p = |i: SessionId| w.session(i).unwrap().player().unwrap();
            let who = ids.iter().copied().min_by_key(|&i| p(i).encumpct);
            let Some(who) = who.filter(|&i| {
                let has = i32::from(p(i).wgt) + coin_weight(p(i).coins);
                has + weight <= max_weight(w, p(i)) * 66 / 100
            }) else {
                break;
            };
            let has = |w: &World| {
                let all = &w.session(who).unwrap().player().unwrap().items;
                all.iter().filter(|&&i| i == item).count()
            };
            let before = has(w);
            say(w, who, &format!("get {name}"));
            if has(w) > before {
                out.push((who, item));
            }
        }
    }
    out
}

/// The loop with every room on it: between two that aren't side by side a client finds the shortest
/// way, by exits anybody can take.
pub fn joined(w: &World, l: Loop) -> Loop {
    use ExitType as E;
    let mut rooms = Vec::new();
    for (i, &a) in l.rooms.iter().enumerate() {
        rooms.push(a);
        let b = l.rooms[(i + 1) % l.rooms.len()];
        if a == b || way(w, a, b).is_some() {
            continue;
        }
        let mut from: HashMap<RoomKey, RoomKey> = HashMap::from([(a, a)]);
        let mut next = VecDeque::from([a]);
        while let Some(r) = next.pop_front() {
            if r == b {
                break;
            }
            for e in w.room(r).iter().flat_map(|x| &x.exits) {
                let map = match e.kind {
                    E::MapChange => MapId(e.par1 as _),
                    E::Normal | E::Door | E::Gate | E::Text | E::Item => r.map,
                    _ => continue,
                };
                let to = RoomKey {
                    map,
                    room: RoomId(e.target.0),
                };
                if e.target.0 != 0 && !from.contains_key(&to) {
                    from.insert(to, r);
                    next.push_back(to);
                }
            }
        }
        let mut back = Vec::new();
        let mut at = b;
        while let Some(&f) = from.get(&at) {
            if f == a || f == at {
                break;
            }
            back.push(f);
            at = f;
        }
        rooms.extend(back.into_iter().rev());
    }
    rooms.dedup();
    Loop { rooms, ..l }
}

/// How many rooms it is to a bank from each room of a loop, by ways anybody can go, and one bank.
fn to_bank(w: &World, l: &Loop) -> Option<(RoomKey, Vec<u32>)> {
    use ExitType as E;
    let mut back: HashMap<RoomKey, Vec<RoomKey>> = HashMap::new();
    let mut dist: HashMap<RoomKey, u32> = HashMap::new();
    let mut next = VecDeque::new();
    for r in w.rooms.values() {
        let here = r.key;
        let bank = |s: &silvermere_types::records::Shop| s.shop_type == ShopType::Bank;
        if r.room_type == RoomType::Shop && w.shops.get(&r.shopnum).is_some_and(bank) {
            dist.insert(here, 0);
            next.push_back(here);
        }
        for e in &r.exits {
            let map = match e.kind {
                E::MapChange => MapId(e.par1 as _),
                E::Normal | E::Door | E::Gate | E::Text | E::Item | E::Hidden | E::Toll => {
                    r.key.map
                }
                _ => continue,
            };
            if e.target.0 != 0 {
                let there = RoomKey {
                    map,
                    room: RoomId(e.target.0),
                };
                back.entry(there).or_default().push(here);
            }
        }
    }
    let bank = next.iter().copied().min()?;
    while let Some(r) = next.pop_front() {
        let d = dist[&r] + 1;
        for &from in back.get(&r).into_iter().flatten() {
            if let Entry::Vacant(v) = dist.entry(from) {
                v.insert(d);
                next.push_back(from);
            }
        }
    }
    let all: Option<Vec<u32>> = l.rooms.iter().map(|r| dist.get(r).copied()).collect();
    Some((bank, all?))
}

/// What there is to fight in a room. Good folk are left alone, and what isn't worth fighting.
fn foes(w: &World, room: RoomKey) -> Vec<String> {
    let mut all = alive(w, room);
    all.retain(|m| !skipped(m));
    all
}

/// A monster its client walks away from (`skip` in defaults.toml).
fn skipped(name: &str) -> bool {
    let skip = &defaults().script.skip;
    skip.iter().any(|s| name.ends_with(s.as_str()))
}

fn alive(w: &World, room: RoomKey) -> Vec<String> {
    w.room_state.get(&room).map_or(vec![], |r| {
        r.monsters
            .iter()
            .filter(|m| m.0 != 0)
            .filter_map(|&m| w.active_monsters.peek(m))
            .filter(|m| m.hp > 0 && !matches!(m.alignment, Alignment::Good | Alignment::LawfulGood))
            .map(|m| m.name.clone())
            .collect()
    })
}

/// The way from a room to the next: its number and what's typed.
fn way(w: &World, from: RoomKey, to: RoomKey) -> Option<(usize, ExitType)> {
    let r = w.room(from)?;
    r.exits.iter().enumerate().find_map(|(d, e)| {
        let map = match e.kind {
            ExitType::MapChange => MapId(e.par1 as _),
            _ => from.map,
        };
        let there = RoomKey {
            map,
            room: RoomId(e.target.0),
        };
        (e.target.0 != 0 && there == to).then_some((d, e.kind))
    })
}

fn word(d: usize) -> &'static str {
    ["n", "s", "e", "w", "ne", "nw", "se", "sw", "u", "d"][d]
}

/// What everybody must carry to get round, such as a rope to climb with.
fn tools(w: &World, l: &Loop) -> Vec<ItemNo> {
    let mut out: Vec<ItemNo> = (0..l.rooms.len())
        .filter_map(|i| {
            let (a, b) = (l.rooms[i], l.rooms[(i + 1) % l.rooms.len()]);
            let (d, k) = way(w, a, b)?;
            (k == ExitType::Item).then(|| ItemNo(w.room(a).unwrap().exits[d].par1 as _))
        })
        .collect();
    out.sort();
    out.dedup();
    out
}

/// What's typed to go a way: a direction, or the words an exit wants.
fn typed(w: &World, from: RoomKey, d: usize, kind: ExitType) -> String {
    if kind == ExitType::Text {
        let n = MessageNo(w.room(from).unwrap().exits[d].par1 as _);
        if let Some(m) = w.messages.get(&n) {
            return m.msgs[0].clone();
        }
    }
    word(d).into()
}

/// A try at sneaking, by somebody who can and doesn't take itself to be at it already.
fn sneak(w: &mut World, a: &mut Walker) -> bool {
    let p = w.session(a.id).unwrap().player().unwrap();
    if !a.hero.build.play.stab || a.hidden || p.delay > 0 {
        return false;
    }
    let said = ask(w, a.id, "sneak");
    a.hidden = said.contains("Attempting to sneak") && !said.contains("don't think");
    true
}

/// Who has lost a spell this one keeps up on others, and which.
fn lacking<'a>(
    w: &World,
    h: &'a Hero,
    mana: i16,
    others: &[Option<(SessionId, &'a str)>],
) -> Option<(&'a str, &'a Spell)> {
    (h.gifts.iter()).find_map(|(i, s)| {
        let (id, name) = others[*i]?;
        let has = w.session(id)?.player()?.spells.contains(&s.number);
        (!has && s.mana <= mana).then_some((name, s))
    })
}

/// Checks a loop can be walked, and says what's odd on the way.
pub fn check(w: &World, l: &Loop) -> anyhow::Result<Vec<String>> {
    let mut odd = Vec::new();
    for i in 0..l.rooms.len() {
        let (a, b) = (l.rooms[i], l.rooms[(i + 1) % l.rooms.len()]);
        match way(w, a, b) {
            None => bail!("{}: no way from {a:?} to {b:?}", l.name),
            Some((d, k)) if k != ExitType::Normal && k != ExitType::MapChange => {
                odd.push(format!("{a:?} {} is {k:?}", word(d)));
            }
            _ => {}
        }
    }
    odd.sort();
    odd.dedup();
    Ok(odd)
}

/// A song that can be is sung again when it has this many rounds left, of three seconds.
const EARLY: i16 = 10;

/// `secs` of a loop. The first of the party leads. `log` prints what happens.
pub fn night(w: &mut World, l: &Loop, party: &[Hero], secs: u32, log: bool) -> Night {
    let mut n = Night::default();
    let script = &defaults().script;
    let rules = |i: usize| &party[i].build.rules;
    let awaited = |i: usize| party[i].build.awaited;
    let mut all: Vec<Walker> = Vec::new();
    let needs = tools(w, l);
    for (i, hero) in party.iter().enumerate() {
        let id = hero.enter(w, NAMES[i]);
        let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
        (c.map, c.room) = (l.rooms[0].map, l.rooms[0].room);
        // followers find the way by the rooms the leader has been in
        (c.trailmaps[0], c.trailrooms[0]) = (c.map, c.room);
        c.light = c.light.saturating_add(LANTERN);
        c.lighttime = i16::MAX;
        c.coins = Default::default();
        for &item in &needs {
            silvermere_engine::items::inventory::add_item_to_inventory(w, id, item, -1);
        }
        n.members.push(Member {
            class: hero.name.clone(),
            ..Member::default()
        });
        all.push(Walker {
            hero,
            id,
            round: Round::default(),
            name: NAMES[i],
            foes: 0,
            with: 0,
            hidden: false,
            down: false,
            lives: w.session(id).unwrap().player().unwrap().lives,
        });
    }
    let lead = all[0].id;
    if party[0].build.slow {
        let p = w.session(lead).unwrap().player().unwrap();
        let most = silvermere_engine::items::inventory::max_weight(w, p);
        // the first step past two thirds, and room for the coins
        let short = most * 70 / 100 - i32::from(p.wgt);
        let each = i32::from(w.items[&ROPE].weight).max(1);
        for _ in 0..(short.max(0) + each - 1) / each {
            silvermere_engine::items::inventory::add_item_to_inventory(w, lead, ROPE, -1);
        }
    }
    for f in &all[1..] {
        say(w, lead, &format!("invite {}", f.name));
        say(w, f.id, &format!("join {}", NAMES[0]));
    }
    let start: Vec<f64> = all
        .iter()
        .map(|a| f64::from(w.session(a.id).unwrap().player().unwrap().exp))
        .collect();
    hush(w);

    let len = l.rooms.len();
    // how many steps of the loop have been made, and the step it's trying to make
    let (mut step, mut going): (usize, Option<(RoomKey, u32)>) = (0, None);
    let (mut resting, mut fleeing, mut asked) = (false, 0usize, 0u32);
    let mut fought = false;
    let clock = |s: u32| format!("{}:{:02}:{:02}", s / 3600, s / 60 % 60, s % 60);
    // on the way to the bank and back, and how much longer
    let (mut away, mut from) = (0u32, l.rooms[0]);
    let bank = to_bank(w, l);
    take_kills();
    for t in 0..secs {
        if away > 0 {
            away -= 1;
            n.banking += 1;
            if away == 0 {
                for a in &all {
                    if let Some(c) = w.session_mut(a.id).and_then(|s| s.character.as_mut()) {
                        (c.map, c.room) = (from.map, from.room);
                    }
                }
            }
            if w.wall % 60 == 0 {
                w.set_wall(w.wall);
            }
            tick(w);
            continue;
        }
        // who's still here
        let beside = room_of(w, lead);
        for i in 0..all.len() {
            if n.members[i].lost.is_some() {
                continue;
            }
            let id = all[i].id;
            let there = room_of(w, id);
            if there == beside {
                all[i].with = t;
            }
            let hp = fit(w, id).0;
            let p = w.session(id).unwrap().player().unwrap();
            n.members[i].exp = f64::from(p.exp) - start[i];
            n.members[i].gold = n.members[i].banked + purse(w, id) + n.members[i].loot;
            // a leader's client forgets its party when it drops, and doesn't invite it again: that
            // ends the night. Anybody else can be helped up, till it dies
            let down = p.hp <= 0;
            let died = p.lives != all[i].lives;
            let how = if died {
                Some("died")
            } else if down && i == 0 {
                Some("fell")
            } else if down {
                None
            } else if hp < script.hang_up_below {
                Some("hung up")
            } else if i > 0 && t - all[i].with > COME_BACK {
                Some("left behind")
            } else if i > 0 && hp < rules(i).run_below && !foes(w, there).is_empty() {
                Some("ran")
            } else {
                None
            };
            if down != all[i].down && !died {
                all[i].down = down;
                if down {
                    n.members[i].drops += 1;
                } else {
                    // up again, and off the party's list
                    n.members[i].raised += 1;
                    all[i].hidden = false;
                    say(w, lead, &format!("invite {}", NAMES[i]));
                    say(w, id, &format!("join {}", NAMES[0]));
                }
                if log {
                    let what = if down { "drops" } else { "is up again" };
                    println!("{} {} {what}", clock(t), NAMES[i]);
                }
            }
            if let Some(how) = how {
                n.members[i].lost = Some((t, there, how));
                if log {
                    println!(
                        "{} {} {how} at {}/{}",
                        clock(t),
                        all[i].name,
                        there.map.0,
                        there.room.0
                    );
                }
                all[i].hero.leave(w, id);
            }
        }
        if n.members[0].lost.is_some() {
            break;
        }
        let here = room_of(w, lead);
        let up: Vec<usize> = (0..all.len())
            .filter(|&i| n.members[i].lost.is_none() && !all[i].down)
            .collect();
        let fallen: Vec<SessionId> = (0..all.len())
            .filter(|&i| n.members[i].lost.is_none() && all[i].down)
            .map(|i| all[i].id)
            .collect();
        let ids: Vec<SessionId> = up.iter().map(|&i| all[i].id).collect();

        // whoever is beside somebody on the ground stops the bleeding, fight or no fight
        for &f in &fallen {
            let p = w.session(f).unwrap().player().unwrap();
            let (aided, name) = (p.aided != 0, p.firstname.clone());
            let there = room_of(w, f);
            if !aided && let Some(&i) = ids.iter().find(|&&i| room_of(w, i) == there) {
                say(w, i, &format!("aid {name}"));
            }
        }
        // somebody who couldn't follow is off the list: together again, it's invited again
        for &i in up.iter().filter(|&&i| i > 0) {
            let id = all[i].id;
            let follows = w.session(id).unwrap().party.leader == Some(lead);
            if !follows && up[0] == 0 && going.is_none() && room_of(w, id) == here && t % 3 == 0 {
                say(w, lead, &format!("invite {}", NAMES[i]));
                say(w, id, &format!("join {}", NAMES[0]));
            }
        }
        let friends: Vec<SessionId> = ids.iter().chain(&fallen).copied().collect();

        // a step made, or not
        if let Some((to, since)) = going {
            if here == to {
                going = None;
                // words are typed by each: following only goes for a direction
                for &i in &up {
                    let a = &all[i];
                    let from = room_of(w, a.id);
                    if from != here
                        && let Some((d, ExitType::Text)) = way(w, from, here)
                    {
                        let line = typed(w, from, d, ExitType::Text);
                        say(w, a.id, &line);
                    }
                }
                if fleeing > 0 {
                    fleeing -= 1;
                } else {
                    step += 1;
                }
                for &i in &up {
                    let a = &mut all[i];
                    a.round = Round::default();
                    let p = w.session(a.id).unwrap().player().unwrap();
                    // the game says so to somebody who walks in unseen
                    a.hidden = p.status.contains(PlayerStatus::SNEAKING);
                    let load = &mut n.members[i].load;
                    *load = (load.0 + p.encumpct.max(0) as u64, load.1 + 1);
                }
            } else if t - since > 8 {
                going = None;
            }
        }
        let list = foes(w, here);
        let was = all[0].foes;
        if log && list.len() > was {
            let (hp, mana) = fit(w, lead);
            println!(
                "{} {}/{} meets {} (hp {hp}%, mana {mana}%)",
                clock(t),
                here.map.0,
                here.room.0,
                list.join(", ")
            );
        }
        if list.len() < was && going.is_none() {
            n.kills += (was - list.len()) as u32;
        }
        all[0].foes = list.len();
        for m in w
            .room_state
            .get(&here)
            .map_or(vec![], |r| r.monsters.to_vec())
        {
            if m.0 != 0
                && let Some(m) = w.active_monsters.peek(m)
                && let Some(i) = up.iter().find(|&&i| all[i].name == m.following)
            {
                n.members[*i].hunted += 1;
            }
        }

        // the leader goes back a room for whoever is still in it
        let back = l.rooms[(step + len - 1) % len];
        let behind = |i: usize| t - all[i].with > 3 && room_of(w, all[i].id) == back;
        if going.is_none()
            && fleeing == 0
            && step > 0
            && list.is_empty()
            && fallen.iter().all(|&f| room_of(w, f) != here)
            && up.iter().any(|&i| i > 0 && behind(i))
        {
            fleeing = 1;
            if log {
                println!("{} goes back for somebody", clock(t));
            }
        }

        // what the leader is dressed for never runs out: renewed before its time, or, if it can't be, the
        // moment it ends, in a fight too
        let mut bare = false;
        for &i in &up {
            let hero = all[i].hero;
            let p = w.session(all[i].id).unwrap().player().unwrap();
            if hero.vital.is_empty() || room_of(w, all[i].id) != room_of(w, lead) {
                continue;
            }
            let on = w.session(lead).unwrap().player().unwrap();
            let due =
                hero.vital
                    .iter()
                    .find(|s| match on.spells.iter().position(|n| *n == s.number) {
                        Some(k) => renews(w, s) && on.spellrnds[k] <= EARLY,
                        None => true,
                    });
            if let Some(s) = due {
                bare |= !on.spells.contains(&s.number);
                if s.mana > p.mana {
                    continue;
                }
                if t % 3 == 0 && p.delay == 0 {
                    let line = match s.target {
                        SpellTarget::FullParty | SpellTarget::DivParty => s.shortnm.clone(),
                        _ => format!("{} {}", s.shortnm, NAMES[0]),
                    };
                    say(w, all[i].id, &line);
                }
            }
        }

        n.bare += u32::from(bare);
        if going.is_some() {
            n.walking += 1;
            // the slower the leader walks, the more tries those behind have
            if list.is_empty() {
                for &i in &up[1..] {
                    if room_of(w, all[i].id) == here {
                        sneak(w, &mut all[i]);
                    }
                }
            }
        } else if fleeing > 0
            || (!list.is_empty()
                && step > 0
                && (fit(w, lead).0 < rules(0).run_below
                    || (all.len() == 1 && rules(0).run_below > 0 && spent(w, &all[0], here))))
        {
            // back the way it came
            if fleeing == 0 {
                fleeing = if all.len() == 1 { RUN_ALONE } else { RUN_ROOMS };
                n.runs += 1;
                if log {
                    println!("{} runs, hp {}%", clock(t), fit(w, lead).0);
                }
                say(w, lead, "break");
            }
            if step == 0 {
                fleeing = 0;
            } else {
                let to = l.rooms[(step - 1) % len];
                if let Some((d, kind)) = way(w, here, to) {
                    let line = typed(w, here, d, kind);
                    say(w, lead, &line);
                    step -= 1;
                    going = Some((to, t));
                } else {
                    fleeing = 0;
                }
            }
            n.walking += 1;
        } else if !list.is_empty() {
            (resting, fought) = (false, true);
            n.fighting += 1;
            for &i in &up {
                let a = &mut all[i];
                if room_of(w, a.id) != here {
                    continue;
                }
                a.hidden = false;
                let p = w.session(a.id).unwrap().player().unwrap();
                if !p.status.contains(PlayerStatus::SNEAKING) {
                    a.round.seen();
                }
                if let Some(line) = a.hero.types(w, a.id, &list, &friends, &mut a.round) {
                    n.members[i].stabs += u32::from(line.starts_with("backstab"));
                    n.members[i].areas += u32::from(a.round.area);
                    say(w, a.id, &line);
                }
            }
        } else {
            if fought {
                fought = false;
                let c = w.room_state[&here].coins;
                for (n, what) in [
                    (c.platinum, "platinum"),
                    (c.gold, "gold"),
                    (c.silver, "silver"),
                    (c.copper, "copper"),
                ] {
                    if n > 0 {
                        collect(w, &ids, what, n);
                    }
                }
                for (who, item) in loot(w, &ids, here) {
                    let i = all.iter().position(|a| a.id == who).unwrap();
                    let gold = worth(w, &ids, item);
                    n.members[i].loot += gold;
                    n.members[i].haul.push(item);
                    if log {
                        let name = &w.items[&item].name;
                        println!("{} {} takes {name}, {gold:.1} gold", clock(t), all[i].name);
                    }
                }
                for a in &mut all {
                    a.round = Round::default();
                }
            }
            // no place to stay, with something in it that nobody fights
            let leave = alive(w, here).iter().any(|m| skipped(m));
            let low = up.iter().any(|&i| {
                let f = fit(w, all[i].id);
                f.0 < rules(i).rest_below || (awaited(i) && f.1 < rules(i).rest_mana_below)
            });
            let full = up.iter().all(|&i| {
                let f = fit(w, all[i].id);
                f.0 >= script.rested && (!awaited(i) || f.1 >= script.rested)
            });
            if leave {
                resting = false;
            } else if low && !resting {
                (resting, asked) = (true, 0);
                if log {
                    println!("{} rests at {}%", clock(t), fit(w, lead).0);
                }
            }
            // nobody goes on while somebody is on the ground: they rest, and heal it by name
            let wait = !fallen.is_empty();
            if resting && full {
                resting = false;
            }
            if resting || wait {
                n.resting += 1;
                let mut casts = Vec::new();
                for &i in &up {
                    let p = w.session(all[i].id).unwrap().player().unwrap();
                    if p.delay > 0 || t % 5 != 0 {
                        continue;
                    }
                    let (hero, id) = (&all[i].hero, all[i].id);
                    let raises = wait.then(|| hero.raises(w, id, &friends)).flatten();
                    if let Some(line) = raises.or_else(|| hero.cures(w, id, &friends)) {
                        say(w, all[i].id, &line);
                        casts.push(all[i].id);
                    }
                }
                for &i in ids.iter().filter(|i| !casts.contains(i)) {
                    let p = w.session(i).unwrap().player().unwrap();
                    let rests = p.status.contains(PlayerStatus::RESTING);
                    let meditates = p.status2.contains(PlayerStatus2::MEDITATING);
                    // who can meditate does, once whole: it's one or the other, and changing
                    // over starts the wait for the next tick again
                    let (hp, mana) = fit(w, i);
                    let mana = mana < 95 && hp >= 95 && has_ability(w, i, Ability::Meditate);
                    if asked.is_multiple_of(5) && !meditates && (!rests || mana) {
                        say(w, i, if mana { "meditate" } else { "rest" });
                    }
                }
                asked += 1;
            } else {
                n.walking += 1;
                // it doesn't take a step while a song it's dressed for is off
                let mut busy = bare;
                let others: Vec<Option<(SessionId, &str)>> = (0..all.len())
                    .map(|i| up.contains(&i).then_some((all[i].id, all[i].name)))
                    .collect();
                for &i in up.iter().filter(|_| !leave) {
                    let a = &mut all[i];
                    let p = w.session(a.id).unwrap().player().unwrap();
                    if p.delay > 0 {
                        // the leader goes at its own pace: it can't see who's still hiding
                        busy |= i == 0;
                        continue;
                    }
                    let (_, mana) = fit(w, a.id);
                    let off = a.hero.buffs.iter().find(|s| {
                        !p.spells.contains(&s.number) && s.mana + a.hero.floor() <= p.mana
                    });
                    if t % 5 == 0
                        && let Some(line) = a.hero.cures(w, a.id, &friends)
                    {
                        busy = true;
                        say(w, a.id, &line);
                    } else if mana >= rules(i).bless_above
                        && let Some(s) = off
                        && t % 5 == 0
                    {
                        busy = true;
                        say(w, a.id, &s.shortnm);
                    } else if mana >= rules(i).bless_above
                        && t % 5 == 0
                        && let Some((to, s)) =
                            lacking(w, &party[i], p.mana - party[i].floor(), &others)
                    {
                        busy = true;
                        let line = match s.target {
                            SpellTarget::FullParty | SpellTarget::DivParty => s.shortnm.clone(),
                            _ => format!("{} {to}", s.shortnm),
                        };
                        say(w, a.id, &line);
                    } else if sneak(w, a) {
                        busy |= i == 0;
                    }
                }
                // with everybody just under a heavy load, they take their coins to the bank: the way
                // there and back at their own pace, without what they might meet on it
                let laden = up.iter().all(|&i| {
                    let p = w.session(all[i].id).unwrap().player().unwrap();
                    p.encumpct >= script.bank_at || (i == 0 && party[0].build.slow)
                });
                if laden
                    && !busy
                    && let Some((room, far)) = &bank
                    && up
                        .iter()
                        .any(|&i| purse(w, all[i].id) > 0.0 || !n.members[i].haul.is_empty())
                {
                    let rooms = 2 * far[step % len];
                    let pace = f64::from(n.walking) / step.max(1) as f64;
                    away = (f64::from(rooms) * pace.clamp(1.0, 4.0)).ceil().max(1.0) as u32;
                    from = here;
                    n.trips += 1;
                    if log {
                        println!(
                            "{} goes to the bank, {rooms} rooms there and back, {away} seconds",
                            clock(t)
                        );
                    }
                    for &i in &up {
                        let id = all[i].id;
                        n.members[i].banked += purse(w, id);
                        for item in std::mem::take(&mut n.members[i].haul) {
                            remove_item_from_inventory(w, id, item);
                        }
                        let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
                        c.coins = Default::default();
                        (c.map, c.room) = (room.map, room.room);
                        update_encumbrance(w, id);
                    }
                    continue;
                }
                // with no bank to walk to, whoever is that laden leaves coins lying: the small ones, and
                // if that isn't enough, all of them
                if bank.is_none() {
                    for &i in &up {
                        let id = all[i].id;
                        for all_of_them in [false, true] {
                            let c = w.session_mut(id).unwrap().character.as_mut().unwrap();
                            if c.encumpct < script.bank_at {
                                break;
                            }
                            (c.coins.copper, c.coins.silver) = Default::default();
                            if all_of_them {
                                c.coins = Default::default();
                            }
                            update_encumbrance(w, id);
                        }
                    }
                }
                let to = l.rooms[(step + 1) % len];
                // it waits for the others, as a leader's client does
                // and for whoever is held or knocked flat: they can't follow, and would be off the list
                let stuck = |i: SessionId| {
                    let s = w.session(i).unwrap().player().unwrap().status2;
                    s.contains(PlayerStatus2::HELD) || s.contains(PlayerStatus2::KNOCKEDDOWN)
                };
                let busy = busy || ids.iter().any(|&i| room_of(w, i) != here || stuck(i));
                if !busy && let Some((d, kind)) = way(w, here, to) {
                    // a locked door is bashed till it gives, as a leader's client does
                    let shut = matches!(kind, ExitType::Door | ExitType::Gate)
                        && ask(w, lead, &format!("open {}", word(d))).contains("is locked");
                    if shut {
                        say(w, lead, &format!("bash {}", word(d)));
                    } else {
                        let line = typed(w, here, d, kind);
                        say(w, lead, &line);
                        going = Some((to, t));
                    }
                }
            }
        }
        if w.wall % 60 == 0 {
            // the lairs' minutes
            w.set_wall(w.wall);
        }
        tick(w);
    }
    n.laps = step as f64 / len as f64;
    let kills = take_kills();
    for i in 0..all.len() {
        (n.members[i].finished, n.members[i].finished_by_stab) =
            kills.get(&all[i].id).copied().unwrap_or_default();
        if n.members[i].lost.is_none() {
            if all[i].down {
                n.members[i].lost = Some((secs, room_of(w, all[i].id), "down"));
            }
            all[i].hero.leave(w, all[i].id);
        }
    }
    n
}
