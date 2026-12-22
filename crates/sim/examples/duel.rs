//! Lets computer players play a match against each other and prints how it goes:
//! `cargo run --release -p sim --example duel -- <map number> <players> <minutes> <strength> <speed in tenths> <print notes> <map size>`.
use sim::game::{Seat, Setup, play::*, world::*};
use std::time::Instant;

/// One digit is the strength of every seat; with more digits each seat has its own.
fn strength(i: usize, x: u32) -> u8 {
    let d = x.to_string().into_bytes();
    d[i % d.len()] - b'0'
}

fn main() {
    let a: Vec<u32> = std::env::args().skip(1).map(|x| x.parse().unwrap()).collect();
    let g = |i: usize, d: u32| a.get(i).copied().unwrap_or(d);
    let n = g(1, 2) as usize;
    let s = Setup {
        number: g(0, 1),
        w: g(6, 96) as i32,
        h: g(6, 96) as i32,
        spring: 19,
        speed: g(4, 10) as i32,
        seats: (0..n).map(|i| Seat { name: format!("P{i}"), ai: strength(i, g(3, 2)), team: 0 }).collect(),
    };
    let t0 = Instant::now();
    let mut m = Match::new(&s);
    let mut worst = 0;
    println!("made in {:?}", t0.elapsed());
    for t in 0..g(2, 30) * 1200 {
        let t1 = Instant::now();
        m.update();
        worst = worst.max(t1.elapsed().as_micros());
        for e in &m.world.events {
            if let Event::Blast { cell, li, n } = e {
                println!("  {:>6}s blast of {n} prisms at {cell}, level {li}", m.world.tick / 20);
            }
            if let Event::Note(p, x) = e {
                if g(5, 0) > 0 || *p == NOBODY {
                    println!("  {:>6}s P{p}: {x}", m.world.tick / 20);
                }
            }
        }
        if t % 2400 == 2399 || m.world.over {
            let w = &m.world;
            println!("== {} min, {:?}, worst tick {} us, digest {:x}", w.tick / 1200, t0.elapsed(), worst, digest(w));
            worst = 0;
            for (i, p) in w.players.iter().enumerate() {
                let c = |k| w.units.values().filter(|u| u.owner as usize == i && u.kind == k).count();
                let mut b = std::collections::BTreeMap::new();
                for x in w.blds.values().filter(|b| b.owner as usize == i) {
                    *b.entry(format!("{:?}{}", x.kind, if x.done { "" } else { "?" })).or_insert(0) += 1;
                }
                let mut o = std::collections::BTreeMap::new();
                for u in w.units.values().filter(|u| u.owner as usize == i) {
                    let k = format!("{:?}", u.order);
                    let k: String = k.split(|c: char| c.is_ascii_digit() || c == '{').next().unwrap().into();
                    *o.entry(k + if u.carry.is_some() { "+" } else { "" }).or_insert(0) += 1;
                }
                let men: Vec<String> = w
                    .units
                    .values()
                    .filter(|u| u.owner as usize == i && u.kind == UK::Soldier)
                    .map(|u| format!("{}{:?}{}@{}", u.soldiers(), u.order, if u.inside > 0 { " in" } else { "" }, u.cell))
                    .collect();
                let held: Vec<[i32; 3]> = w
                    .blds
                    .values()
                    .filter(|b| b.owner as usize == i && b.kind == BK::Combining)
                    .map(|b| b.held)
                    .collect();
                if g(5, 0) > 1 {
                    println!("  men {men:?} held {held:?} seen {}", p.seen.values().filter(|b| b.owner as usize != i).count());
                }
                println!(
                    "  P{i} alive {} stock {:?} pop {}/{} workers {} soldiers {} tech {} {b:?}\n     {o:?}",
                    p.alive, p.stock, p.pop, p.cap, c(UK::Worker), c(UK::Soldier), p.tech.count_ones()
                );
            }
        }
        if m.world.over {
            let spies = m.world.units.values().filter(|u| u.kind == UK::Spy).count();
            println!("spies left {spies}");
            println!("winner {:?} after {} min", m.world.winner, m.world.tick / 1200);
            break;
        }
    }
}
