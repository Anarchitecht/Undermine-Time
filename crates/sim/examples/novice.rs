//! Lets a plain imitation of a new player play against a computer player and prints the result:
//! `cargo run --release -p sim --example novice -- <first map> <last map> <minutes> <army> <first attack> <strength> <seconds between looks> <print> <order> <workers>`.
//!
//! The imitation settles as strength 2 does, but looks at its city only every so many seconds, has
//! at most 20 workers unless stated otherwise, and builds no walls, tunnels, gliders or spies. Its soldiers stay at home until
//! there are enough of them; then all of them get one attack-move to the nearest enemy structure
//! that it knows, again and again. It never withdraws, never repairs, and does not choose units
//! against what it sees. With army 0 it uses single soldiers as the barracks make them, with army 1
//! it combines one soldier of each kind, as the steps of the client advise. With order 1 it clicks
//! on the structure instead, which gives an attack on that structure.
use sim::game::cmd::{Command, op, order};
use sim::game::{Seat, Setup, ai, play::*, tune::*, world::*};

struct Plan {
    army: u32,
    first: i32,
    look: u32,
    click: bool,
    workers: usize,
}

fn novice(m: &mut Match, x: &Plan) {
    let s = m.world.tick / TPS as u32;
    let flying = m.world.units.values().any(|u| u.owner == 0 && u.fly.is_some());
    if !flying && !s.is_multiple_of(x.look) {
        return;
    }
    // What strength 2 would do in this seat.
    let mut w = m.world.clone();
    w.players[0].ai = 2;
    let own = |w: &World, k: UK| w.units.values().filter(|u| u.owner == 0 && u.kind == k).count();
    let workers = own(&w, UK::Worker);
    for c in ai::think(&w, 0) {
        let a = |i: usize| c.a.get(i).copied().unwrap_or(-1);
        let ok = match c.op {
            op::PRODUCE => match a(1) {
                0 => workers < x.workers,
                1 => true,
                _ => false,
            },
            op::PLACE => a(0) != BK::Gate as i32 && a(0) != BK::Wall as i32,
            // Workers look for sources and go to sites; soldiers get their orders below.
            op::ORDER => c.a[4..].iter().all(|i| w.units[&(*i as u32)].kind == UK::Worker),
            op::RESEARCH | op::FARM | op::OFF | op::SWAP | op::STEER | op::LAND | op::MIND => true,
            _ => false,
        };
        if ok {
            m.push(0, c);
        }
    }
    let w = &m.world;
    let mut out = Vec::new();
    for b in w.blds.values().filter(|b| b.owner == 0 && b.works()) {
        if b.kind.barracks().is_some() && b.feed != (x.army == 1) {
            out.push((op::FEED, vec![b.id as i32, x.army as i32]));
        }
        if b.kind == BK::Combining && b.queue.is_empty() && b.held.iter().all(|n| *n > 0) {
            out.push((op::PRODUCE, vec![b.id as i32, 3, 1, 1, 1, 1]));
        }
    }
    let Some(home) = w.blds.values().find(|b| b.owner == 0).map(|b| b.cell) else { return };
    let men: Vec<&Unit> = w.units.values().filter(|u| u.owner == 0 && u.kind == UK::Soldier).collect();
    let free: Vec<&&Unit> = men.iter().filter(|u| u.order == Order::None && u.inside == 0).collect();
    let far = |u: &Unit| w.grid.dist(u.cell, home) > 26;
    let away = men.iter().filter(|u| far(u)).count();
    let near: i32 = free.iter().filter(|u| !far(u)).map(|u| u.soldiers()).sum();
    // One wave after another: those at home wait until there are enough.
    let mut go: Vec<i32> = free.iter().filter(|u| far(u)).map(|u| u.id as i32).collect();
    if near >= x.first || away > 0 && near >= x.first / 2 {
        go.extend(free.iter().filter(|u| !far(u)).map(|u| u.id as i32));
    }
    if !go.is_empty() {
        let from = w.units[&(go[0] as u32)].cell;
        let seen = &w.players[0].seen;
        let goal = seen
            .iter()
            .filter(|(_, b)| b.owner != 0 && b.owner != NOBODY && b.kind != BK::Wall)
            .min_by_key(|(_, b)| (w.grid.dist(b.cell, from), b.cell))
            .map(|(id, b)| (b.cell, *id));
        // Nothing known: it looks at the place where the enemy landed.
        let place = || w.blds.values().find(|b| b.owner == 1).map_or(home, |b| b.cell);
        let head = match goal {
            Some((c, id)) if x.click => vec![order::ATTACK_BLD, 0, id as i32, c as i32],
            _ => vec![order::SWEEP, 0, w.surface(goal.map_or_else(place, |g| g.0)) as i32, 0],
        };
        out.push((op::ORDER, [head, go].concat()));
    }
    for (op, a) in out {
        m.push(0, Command { op, a, ..Command::default() });
    }
}

fn main() {
    let a: Vec<u32> = std::env::args().skip(1).map(|x| x.parse().unwrap()).collect();
    let g = |i: usize, d: u32| a.get(i).copied().unwrap_or(d);
    let (minutes, ai, print) = (g(2, 60), g(5, 1) as u8, g(7, 0));
    let play = |number: u32| {
        let x = Plan { army: g(3, 1), first: g(4, 12) as i32, look: g(6, 10), click: g(8, 0) == 1, workers: g(9, 20) as usize };
        let seats = (0..2).map(|i| Seat { name: format!("P{i}"), ai: if i == 0 { 0 } else { ai }, team: 0 }).collect();
        let mut m = Match::new(&Setup { number, w: 96, h: 96, spring: 19, speed: 10, seats });
        let (mut lost, mut killed, mut razed, mut attack) = (0, 0, 0, 0);
        let mut out = String::new();
        while !m.world.over && m.world.tick < minutes * 1200 {
            if m.world.tick.is_multiple_of(TPS as u32) {
                novice(&mut m, &x);
            }
            let had: Vec<(u32, u8, i32)> =
                m.world.units.values().filter(|u| u.kind == UK::Soldier).map(|u| (u.id, u.owner, u.soldiers())).collect();
            let stood = m.world.blds.values().filter(|b| b.owner == 1).count();
            m.update();
            let w = &m.world;
            for (_, o, n) in had.iter().filter(|u| w.units.get(&u.0).is_none_or(|u| u.hp <= 0)) {
                *(if *o == 0 { &mut lost } else { &mut killed }) += n;
            }
            razed += stood.saturating_sub(w.blds.values().filter(|b| b.owner == 1).count());
            if attack == 0 && razed > 0 {
                attack = w.tick / 1200;
            }
            for e in &w.events {
                if let Event::Note(p, t) = e
                    && (print > 1 || *p == NOBODY)
                    && print > 0
                {
                    out += &format!("  {:>5}s P{p}: {t}\n", w.tick / 20);
                }
            }
            if print > 0 && w.tick.is_multiple_of(2400) {
                for p in 0..2u8 {
                    let n = |k: UK| w.units.values().filter(|u| u.owner == p && u.kind == k).map(|u| if k == UK::Soldier { u.soldiers() } else { 1 }).sum::<i32>();
                    let mut b = std::collections::BTreeMap::new();
                    for x in w.blds.values().filter(|b| b.owner == p) {
                        *b.entry(format!("{:?}{}", x.kind, if x.done { "" } else { "?" })).or_insert(0) += 1;
                    }
                    let l = &w.players[p as usize];
                    out += &format!("{:>3} min P{p} {:?} {}/{} workers {} soldiers {} {b:?}\n", w.tick / 1200, l.stock, l.pop, l.cap, n(UK::Worker), n(UK::Soldier));
                }
            }
        }
        let w = &m.world;
        let left = w.blds.values().filter(|b| b.owner == 1 && b.kind != BK::Wall).count();
        let end = match w.winner {
            Some(p) if w.over => format!("P{p} wins"),
            _ => "no winner".into(),
        };
        format!("{out}map {number}: {end} at minute {}, first structure razed at {attack}, razed {razed}, left {left}, soldiers lost {lost}, killed {killed}", w.tick / 1200)
    };
    std::thread::scope(|s| {
        let play = &play;
        let all: Vec<_> = (g(0, 1)..=g(1, 4)).map(|n| s.spawn(move || play(n))).collect();
        all.into_iter().for_each(|t| println!("{}", t.join().unwrap()));
    });
}
