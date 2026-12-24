//! Tests of ground, water, spies, gliders and time on a flat map without computer players.
use sim::game::cmd::{Command, op, order};
use sim::game::{Seat, Setup, play::*, tune::*, world::*};

mod air;
mod ground;
mod maps;
mod views;
mod spies;

const W: i32 = 60;
/// The floor of the flat ground: level 0 lies under it.
const F: i32 = ZERO + 1;

/// A flat map of soil without water, sources or units, seen and researched by both players.
fn plain() -> Match {
    let seat = |i: i32| Seat { name: format!("P{i}"), ai: 0, team: 0 };
    let mut m = Match::new(&Setup { number: 1, w: W, h: W, spring: 1, speed: 10, seats: vec![seat(0), seat(1)] });
    let w = &mut m.world;
    w.units.clear();
    w.springs.clear();
    w.lodes.clear();
    for c in 0..w.grid.len() as u32 {
        *w.map.at(c) = Column::ground(F);
    }
    for p in &mut w.players {
        p.tech = (1 << 63) - 1;
        p.stock = [10_000; 5];
        for c in 0..(W * W) as u32 {
            *p.mem.at(c) = Memory { column: Column::ground(F), known: 0xFFFF };
        }
    }
    m
}

fn at(x: i32, y: i32) -> u32 {
    (y * W + x) as u32
}

/// Places a finished structure.
fn stand(m: &mut Match, p: u8, k: BK, c: u32, h: i32) -> u32 {
    let w = &mut m.world;
    let b = w.place(p, k, c, 0, h, 0, None, 0).expect("the place is free");
    w.blds.get_mut(&b).unwrap().paid = true;
    w.build_on(b, 1_000_000);
    b
}

fn unit(m: &mut Match, p: u8, k: UK, c: u32, f: i32) -> u32 {
    let n = if k == UK::Soldier { [1, 0, 0] } else { [0; 3] };
    m.world.new_unit(p, k, n, c, f as u8)
}

fn act(m: &mut Match, p: u8, o: u8, a: &[i32]) {
    m.push(p, Command { op: o, a: a.to_vec(), text: String::new() });
}

fn give(m: &mut Match, p: u8, o: i32, x: i32, y: i32, u: u32) {
    act(m, p, op::ORDER, &[o, 0, x, y, u as i32]);
}

fn secs(m: &mut Match, s: i32) {
    for _ in 0..s * TPS {
        m.update();
    }
}
