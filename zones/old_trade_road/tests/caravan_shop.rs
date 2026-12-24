//! The trade caravan's shops in the park (caravan/shop.lua), what they bring, the prize, and what it costs to kill them.

use std::collections::{BTreeMap, BTreeSet};

use crate::old_trade_road::{kill, shelves};
use crate::old_trade_road_bull_yard::{player, put};
use crate::old_trade_road_caravan::{
    EVENT, PARK, all, at, caravan, city, dies, floor, no_ambushes, on_the_road, restart, stage,
};
use crate::old_trade_road_raid::{ask, fire, half_minutes, run};
use crate::old_trade_road_shrine::lines;

use silvermere_engine::commands::input::execute_input;
use silvermere_engine::lua;
use silvermere_engine::{SessionId, World};
use silvermere_types::ids::ItemNo;
use silvermere_types::records::Coins;

const SHOP: &str = "sm.require('packs.old_trade_road.caravan.shop')";

/// On the road, and then in the park, with nothing in the way.
fn to_the_park(w: &mut World) {
    on_the_road(w, 1);
    walk(w);
}

fn walk(w: &mut World) {
    no_ambushes(w);
    for _ in 0..400 {
        if stage(w) == "park" {
            return;
        }
        half_minutes(w, 1);
    }
    panic!("it never got there");
}

/// A caravan of `n` in the park, with a prize or without, and Ayla beside the first wagon.
fn parked(n: usize, prize: u32) -> (World, SessionId) {
    let (mut w, id) = caravan(n, city(8));
    run(&mut w, &format!("{SHOP}.PRIZE_PCT = {prize}"));
    to_the_park(&mut w);
    put(&mut w, id, city(PARK[0]));
    lines(&mut w, id);
    (w, id)
}

fn goods(w: &mut World, wagon: usize) -> Vec<i32> {
    let list: String = ask(
        w,
        &format!("table.concat({EVENT}.data.wagons[{wagon}].goods or {{}}, ' ')"),
    );
    list.split_whitespace()
        .map(|n| n.parse().unwrap())
        .collect()
}

fn say(w: &mut World, id: SessionId, what: &str) -> Vec<String> {
    lines(w, id);
    execute_input(w, id, what, false);
    lines(w, id)
}

fn price(n: i32) -> u32 {
    let all = shelves();
    all.iter().flatten().find(|x| x.0 == n).unwrap().1
}

fn plr(w: &mut World, id: SessionId) -> &mut silvermere_types::records::Character {
    let c = crate::casting::plr(w, id);
    // strong enough for all of it, now and once it's worked out again
    (c.basstr, c.str, c.maxwgt) = (100, 100, 30000);
    c
}

// On the road they sell nothing. In the park LIST has each thing, one of it, and what it costs.
#[test]
fn a_wagon_in_the_park_is_a_shop() {
    let (mut w, id) = caravan(3, city(8));
    on_the_road(&mut w, 12);
    let (_, room) = all(&w, "trade wagon")[0];
    put(&mut w, id, room);
    assert!(
        say(&mut w, id, "list")
            .join(" ")
            .contains("You cannot LIST")
    );
    let said = say(&mut w, id, "greet merchant").join(" ");
    assert!(
        said.contains("In the PARK") || said.contains("Ask me in the PARK"),
        "{said}"
    );
    walk(&mut w);
    put(&mut w, id, city(PARK[0]));
    let list = goods(&mut w, 1);
    let had: usize = ask(&mut w, &format!("{EVENT}.data.wagons[1].merchants"));
    assert_eq!(list.len(), had * 5);
    let said = say(&mut w, id, "list");
    let rows: Vec<&String> = said
        .iter()
        .filter(|l| l.contains("platinum pieces"))
        .collect();
    assert_eq!(rows.len(), list.len(), "{said:?}");
    for (row, n) in rows.iter().zip(&list) {
        let name = &w.items[&ItemNo(*n)].name;
        assert!(row.starts_with(name.as_str()), "{row}");
        assert!(
            row.contains(&format!(" 1        {:>5} platinum", price(*n))),
            "{row}"
        );
    }
    assert!(said.iter().any(|l| l.contains("for sale here")));
    assert!(
        say(&mut w, id, "greet merchant")
            .join(" ")
            .contains("We got here")
    );
    // the guard's, not the shop's
    assert!(
        !say(&mut w, id, "greet guard")
            .join(" ")
            .contains("We got here")
    );
    // they buy nothing, and the next room along is only a room
    assert!(
        say(&mut w, id, "sell dagger")
            .join(" ")
            .contains("You cannot SELL")
    );
    put(&mut w, id, city(139));
    assert!(
        say(&mut w, id, "list")
            .join(" ")
            .contains("You cannot LIST")
    );
    lua::stop();
}

#[test]
fn whats_bought_is_paid_for_and_gone() {
    let (mut w, id) = parked(3, 0);
    let other = player(&mut w, "Borin", city(PARK[0]));
    let list = goods(&mut w, 1);
    let item = list[1];
    let name = w.items[&ItemNo(item)].name.clone();
    let cost = price(item);

    plr(&mut w, id).coins = Coins {
        platinum: cost - 1,
        gold: 99,
        ..Default::default()
    };
    let said = say(&mut w, id, &format!("buy {name}")).join(" ");
    assert!(
        said.contains(&format!("You cannot afford {name}.")),
        "{said}"
    );
    assert_eq!(goods(&mut w, 1), list);

    // other coins do as well: a runic is 100 platinum
    plr(&mut w, id).coins = Coins {
        runic: 5,
        ..Default::default()
    };
    lines(&mut w, other);
    let said = say(&mut w, id, &format!("BUY  {}", name.to_uppercase())).join(" ");
    assert!(
        said.contains(&format!("You just bought {name} for ")),
        "{said}"
    );
    let heard = lines(&mut w, other).join(" ");
    assert!(
        heard.contains(&format!("You see Ayla buy a {name}.")),
        "{heard}"
    );
    let p = plr(&mut w, id);
    assert_eq!(p.coins.runic * 100 + p.coins.platinum, 500 - cost);
    assert!(p.items.contains(&ItemNo(item)));
    let left = goods(&mut w, 1);
    assert_eq!(left.len(), list.len() - 1);
    assert!(!left.contains(&item));
    let said = say(&mut w, id, &format!("buy {name}")).join(" ");
    assert!(said.contains("I haven't got any"), "{said}");

    // too much to carry: it's paid for, and on the ground
    let next = left[0];
    plr(&mut w, id).coins.runic = 5;
    crate::casting::plr(&mut w, id).items =
        [ItemNo(64); silvermere_types::sizes::NINVITEMS].to_vec();
    let next_name = w.items[&ItemNo(next)].name.clone();
    let said = say(&mut w, id, &format!("order {next_name}")).join(" ");
    assert!(said.contains("on the ground"), "{said}");
    assert_eq!(floor(&w, city(PARK[0])), [next]);

    // sold out
    run(&mut w, &format!("{EVENT}.data.wagons[1].goods = {{}}"));
    assert!(say(&mut w, id, "list").join(" ").contains("All gone"));
    // BUY alone is the game's own
    assert!(say(&mut w, id, "buy").join(" ").contains("Syntax: BUY"));
    lua::stop();
}

#[test]
fn names_are_matched_as_a_shop_does() {
    let (mut w, id) = parked(3, 0);
    for (n, name, desc) in [
        (47, "ironwood shield", "Dark, close-grained wood."),
        (1329, "blackened wrist guard", "It has been over a fire."),
        (1997, "runed wrist guard", "The runes itch."),
    ] {
        let item = w.items.get_mut(&ItemNo(n)).unwrap();
        item.name = name.into();
        item.desc[0] = desc.into();
    }
    run(
        &mut w,
        &format!("{EVENT}.data.wagons[1].goods = {{ 47, 1329, 1997 }}"),
    );
    plr(&mut w, id).coins.runic = 5;
    let said = say(&mut w, id, "buy wrist").join("\n");
    assert!(
        said.contains("Please be more specific")
            && said.contains("-- blackened wrist guard")
            && said.contains("-- runed wrist guard"),
        "{said}"
    );
    assert_eq!(goods(&mut w, 1).len(), 3);
    let said = say(&mut w, id, "look iron").join(" ");
    assert!(said.contains("close-grained"), "{said}");
    assert!(
        say(&mut w, id, "l runed wrist guard")
            .join(" ")
            .contains("itch")
    );
    // the caravan guard comes before the wrist guards, and what you carry before what they sell
    let said = say(&mut w, id, "look guard").join(" ");
    assert!(
        !said.contains("specific") || said.contains("caravan guard"),
        "{said}"
    );
    assert!(!said.contains("wrist guard"), "{said}");
    w.items.get_mut(&ItemNo(64)).unwrap().name = "iron bar".into();
    w.items.get_mut(&ItemNo(64)).unwrap().desc[0] = "It's a bar.".into();
    crate::casting::plr(&mut w, id).items[0] = ItemNo(64);
    assert!(
        say(&mut w, id, "look iron")
            .join(" ")
            .contains("It's a bar.")
    );
    // the ways out and the room are looked at as anywhere
    assert!(!say(&mut w, id, "look").join(" ").contains("specific"));
    assert!(!say(&mut w, id, "look e").join(" ").contains("grained"));
    assert!(
        say(&mut w, id, "buy shield")
            .join(" ")
            .contains("You just bought ironwood shield")
    );
    assert_eq!(goods(&mut w, 1), [1329, 1997]);
    lua::stop();
}

#[test]
fn it_says_what_you_cant_use() {
    use silvermere_types::enums::Ability;
    let (mut w, id) = parked(3, 0);
    run(
        &mut w,
        &format!("{EVENT}.data.wagons[1].goods = {{ 47, 453 }}"),
    );
    w.items.get_mut(&ItemNo(453)).unwrap().abilities[0] = (Ability::MinLevel, 99);
    let said = say(&mut w, id, "list");
    let row = |n: i32| {
        let name = &w.items[&ItemNo(n)].name;
        said.iter().find(|l| l.starts_with(name.as_str())).unwrap()
    };
    assert!(row(453).ends_with("(You can't use)"), "{said:?}");
    assert!(!row(47).contains("can't"), "{said:?}");
    lua::stop();
}

// Each merchant who gets there has 5 of what the wagon set out with. With none left there's no shop.
#[test]
fn a_dead_merchant_sells_nothing() {
    let (mut w, id) = caravan(4, city(8));
    run(&mut w, &format!("{SHOP}.PRIZE_PCT = 100"));
    on_the_road(&mut w, 1);
    let set_out = goods(&mut w, 1);
    let second = goods(&mut w, 2);
    assert_eq!((set_out.len(), second.len()), (10, 10));
    half_minutes(&mut w, 6);
    // the first wagon loses one of them, and the second both
    let where_is = |w: &mut World, n: usize| -> silvermere_types::ids::RoomKey {
        let text: String = ask(
            w,
            &format!(
                "(function() for _, b in ipairs({EVENT}:bands('wagon')) do
                   if b.data.wagon == {n} then local m, r = b:where() return m .. ' ' .. r end
                 end end)()"
            ),
        );
        let (m, r) = text.split_once(' ').unwrap();
        silvermere_types::ids::RoomKey::new(m.parse().unwrap(), r.parse().unwrap())
    };
    let first_room = where_is(&mut w, 1);
    let second_room = where_is(&mut w, 2);
    assert_ne!(first_room, second_room);
    let one = at(&w, first_room, "merchant")[0];
    dies(&mut w, one);
    for m in at(&w, second_room, "merchant") {
        dies(&mut w, m);
    }
    walk(&mut w);
    assert_eq!(goods(&mut w, 1), set_out[..5]);
    let prizes: BTreeSet<i32> = prizes(&mut w).into_keys().collect();
    for n in 1..=4 {
        assert!(goods(&mut w, n).iter().all(|n| !prizes.contains(n)));
    }
    put(&mut w, id, city(PARK[0]));
    assert!(say(&mut w, id, "list").join(" ").contains("for sale here"));
    put(&mut w, id, city(PARK[1]));
    assert!(
        say(&mut w, id, "list")
            .join(" ")
            .contains("You cannot LIST")
    );
    // the last merchant dies in the park, and that shop shuts
    put(&mut w, id, city(PARK[0]));
    for m in at(&w, city(PARK[0]), "merchant") {
        dies(&mut w, m);
    }
    assert!(
        say(&mut w, id, "list")
            .join(" ")
            .contains("You cannot LIST")
    );
    assert!(
        say(&mut w, id, "buy sword")
            .join(" ")
            .contains("You cannot BUY")
    );
    lua::stop();
}

fn prizes(w: &mut World) -> BTreeMap<i32, u32> {
    let text: String = ask(
        w,
        "(function() local P = sm.require('packs.old_trade_road.caravan.prizes') local out = {}
           for _, n in ipairs(P.LIST) do out[#out + 1] = n .. '=' .. P.price(n) end
           return table.concat(out, ' ') end)()",
    );
    let each = text.split(' ').map(|x| x.split_once('=').unwrap());
    each.map(|(n, p)| (n.parse().unwrap(), p.parse().unwrap()))
        .collect()
}

#[test]
fn a_whole_caravan_of_four_may_have_a_prize() {
    let (mut w, id) = parked(4, 100);
    let all_prizes = prizes(&mut w);
    assert_eq!(all_prizes.len(), 12);
    for (n, price) in &all_prizes {
        let item = &w.items[&ItemNo(*n)];
        assert_eq!(item.limit, 0, "{}", item.name);
        assert!((800..=2500).contains(price), "{}", item.name);
        assert!(item.name.len() <= 29);
    }
    let mut found = Vec::new();
    for wagon in 1..=4 {
        let list = goods(&mut w, wagon);
        let here = list.iter().filter(|n| all_prizes.contains_key(n)).copied();
        found.extend(here.map(|n| (wagon, n)));
        assert_eq!(
            list.len(),
            10 + found.iter().filter(|f| f.0 == wagon).count()
        );
    }
    let [(wagon, prize)] = found[..] else {
        panic!("{found:?}")
    };
    // it's bought as anything else is
    put(&mut w, id, city(PARK[wagon - 1]));
    let name = w.items[&ItemNo(prize)].name.clone();
    let list = say(&mut w, id, "list");
    let row = list.iter().find(|l| l.starts_with(&name)).unwrap();
    assert!(row.contains(&format!("{:>5} platinum", all_prizes[&prize])));
    plr(&mut w, id).coins.runic = 25;
    let said = say(&mut w, id, &format!("buy {name}")).join(" ");
    assert!(said.contains("You just bought"), "{said}");
    // robbing them never gets one
    lua::stop();

    let (mut w, _) = parked(4, 100);
    let all_prizes = prizes(&mut w);
    for (m, room) in all(&w, "trade wagon") {
        dies(&mut w, m);
        assert!(floor(&w, room).iter().all(|n| !all_prizes.contains_key(n)));
    }
    lua::stop();

    // three wagons never have one, and four only so often
    let (mut w, _) = parked(3, 100);
    let all_prizes = prizes(&mut w);
    for wagon in 1..=3 {
        assert!(
            goods(&mut w, wagon)
                .iter()
                .all(|n| !all_prizes.contains_key(n))
        );
    }
    assert_eq!(ask::<i64>(&mut w, &format!("{SHOP}.PRIZE_PCT")), 100);
    lua::stop();
}

// What a wagon spills is what it had: not what's been bought, and nothing dearer than the Good shelf.
#[test]
fn a_wagon_spills_what_it_has_left() {
    let (mut w, _) = parked(3, 0);
    run(
        &mut w,
        &format!(
            "{EVENT}.data.wagons[1].goods = {{ 1654, 47, 830 }} {EVENT}.data.wagons[2].goods = {{ 1654 }}"
        ),
    );
    let first = at(&w, city(PARK[0]), "trade wagon")[0];
    dies(&mut w, first);
    assert_eq!(floor(&w, city(PARK[0])), [47]);
    let second = at(&w, city(PARK[1]), "trade wagon")[0];
    dies(&mut w, second);
    assert!(floor(&w, city(PARK[1])).is_empty());
    lua::stop();
}

#[test]
fn the_goods_outlast_a_restart() {
    let (mut w, id) = parked(4, 100);
    plr(&mut w, id).coins.runic = 30;
    let first = goods(&mut w, 1)[0];
    let name = w.items[&ItemNo(first)].name.clone();
    say(&mut w, id, &format!("buy {name}"));
    fire(&mut w, "long_tick");
    let before: Vec<_> = (1..=4).map(|n| goods(&mut w, n)).collect();
    restart(&mut w);
    half_minutes(&mut w, 1);
    assert_eq!(
        (1..=4).map(|n| goods(&mut w, n)).collect::<Vec<_>>(),
        before
    );
    assert!(say(&mut w, id, "list").join(" ").contains("for sale here"));
    lua::stop();
}

// A thousand wagons: one of each, something for everyone, and the shelves as often as they should be.
#[test]
fn what_they_bring() {
    let (mut w, _) = caravan(3, city(8));
    // fifty at a time: a script may only run for so long
    let drawn: Vec<String> = (0..20)
        .map(|_| {
            ask(
                &mut w,
                "(function() local G = sm.require('packs.old_trade_road.caravan.goods') local out = {}
                   for i = 1, 50 do out[i] = table.concat(G.draw(1 + i % 2), ' ') end
                   return table.concat(out, ',') end)()",
            )
        })
        .collect();
    let drawn = drawn.join(",");
    lua::stop();
    let text = include_str!("../caravan/goods.lua");
    let what = |n: i32| -> &str {
        let line = text
            .lines()
            .find(|l| l.trim().starts_with(&format!("[{n}] = ")))
            .unwrap();
        line.split('\'').nth(1).unwrap()
    };
    let shelf_of: BTreeMap<i32, usize> = shelves()
        .iter()
        .enumerate()
        .flat_map(|(i, s)| s.iter().map(move |x| (x.0, i)))
        .collect();
    let mut count = [0usize; 3];
    for (i, wagon) in drawn.split(',').enumerate() {
        let list: Vec<i32> = wagon.split(' ').map(|n| n.parse().unwrap()).collect();
        assert_eq!(list.len(), if i % 2 == 0 { 10 } else { 5 });
        assert_eq!(list.iter().collect::<BTreeSet<_>>().len(), list.len());
        for kind in ["w", "a", "c"] {
            assert!(
                list[..3].iter().any(|&n| what(n).contains(kind)),
                "{list:?}"
            );
        }
        for n in list {
            count[shelf_of[&n]] += 1;
        }
    }
    let total = count.iter().sum::<usize>() as f64;
    let pct = count.map(|n| n as f64 * 100.0 / total);
    eprintln!("good, better, best: {pct:.1?}");
    assert!((55.0..65.0).contains(&pct[0]) && (28.0..38.0).contains(&pct[1]));
    assert!((5.0..9.0).contains(&pct[2]));
}

#[test]
fn the_prices_are_the_designs() {
    let [good, better, best] = shelves();
    assert_eq!((good.len(), better.len(), best.len()), (54, 32, 8));
    assert!(good.iter().all(|x| (5..=30).contains(&x.1)));
    assert!(better.iter().all(|x| (50..=200).contains(&x.1)));
    assert!(best.iter().all(|x| (200..=400).contains(&x.1)));
}

// 10 for each one killed, warnings or none, and nothing for what the packs or a fire do.
#[test]
fn every_one_of_them_you_kill_makes_you_worse() {
    let (mut w, id) = parked(3, 0);
    plr(&mut w, id).evil = 0;
    let room = city(PARK[0]);
    let guard = at(&w, room, "caravan guard");
    dies(&mut w, guard[0]);
    assert_eq!(plr(&mut w, id).evil, 0);
    kill(&mut w, id, guard[1]);
    assert_eq!(plr(&mut w, id).evil, 10);
    for who in ["merchant", "trade wagon"] {
        let before = plr(&mut w, id).evil;
        let m = at(&w, room, who)[0];
        kill(&mut w, id, m);
        assert_eq!(plr(&mut w, id).evil, before + 10, "{who}");
    }
    lua::stop();
}
