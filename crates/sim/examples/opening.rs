//! Prints how the first 15 minutes of a settlement go when a person only orders workers and
//! places a few structures: `cargo run --release -p sim --example opening [match number]`.
use sim::game::cmd::{Command, op};
use sim::game::{Seat, Setup, play::*, tune::*, world::*};

fn main() {
    let number = std::env::args().nth(1).and_then(|x| x.parse().ok()).unwrap_or(1);
    let seats = (0..2).map(|i| Seat { name: format!("P{i}"), ai: if i == 0 { 2 } else { 0 }, team: 0 }).collect();
    let mut m = Match::new(&Setup { number, w: 96, h: 96, spring: 19, speed: 10, seats });
    // The computer lands and settles; then the person takes over.
    while !m.world.blds.values().any(|b| b.owner == 0 && b.done) && m.world.tick < 6000 {
        m.update();
    }
    println!("settled at {} s", m.world.tick / 20);
    let p = &mut m.world.players[0];
    (p.ai, p.off, p.priority) = (0, 0, [0, 1, 2, 3, 4, 5, 6]);
    let c = m.world.blds.values().find(|b| b.owner == 0).unwrap().cell;
    for (kind, name) in [(STONE, "stone"), (ORE, "metal"), (CRYSTAL, "crystal")] {
        let w = &m.world;
        let d = |any: bool| {
            (0..w.grid.len() as u32)
                .filter(|q| w.map.get(*q).kind(w.map.get(*q).top() - 1) == kind)
                .filter(|q| any || w.known(0, *q, 15))
                .map(|q| w.grid.dist(q, c))
                .min()
        };
        println!("nearest {name}: {:?} cells, seen {:?}", d(true), d(false));
    }
    let act = |m: &mut Match, op: u8, a: Vec<i32>| m.push(0, Command { op, a, ..Command::default() });
    let plan = [Tech::Combining, Tech::Granary, Tech::Standard, Tech::Mill, Tech::Quarry, Tech::Mine, Tech::Tower, Tech::Melee];
    for t in plan {
        act(&mut m, op::RESEARCH, vec![t as i32]);
    }
    let builds = [BK::Combining, BK::Granary, BK::Tower, BK::Mill, BK::Quarry, BK::Mine, BK::Tower, BK::MeleeB, BK::Tower];
    let mut next = 0;
    let (mut idle, mut all) = (0, 0);
    for s in 0..15 * 60 {
        let w = &m.world;
        let c = w.blds.values().find(|b| b.owner == 0 && b.kind == BK::Center).unwrap();
        let (cid, cc) = (c.id as i32, c.cell);
        let mut todo = Vec::new();
        if c.queue.is_empty() && w.players[0].pop < w.players[0].cap && w.players[0].pop < 30 {
            todo.push((op::PRODUCE, vec![cid, 0, 0, 0, 0, 1]));
        }
        if let Some(k) = builds.get(next)
            && !w.blds.values().any(|b| b.owner == 0 && b.pending())
        {
            let free = w.grid.disc(cc, 12).into_iter().skip(37).find(|q| w.check_place(0, *k, *q, 0, None).is_ok());
            if let Some(q) = free {
                todo.push((op::PLACE, vec![*k as i32, q as i32, 0, -1, 4]));
                next += 1;
                println!("{:>3}:{:02} places {:?}", s / 60, s % 60, k);
            }
        }
        for b in w.blds.values().filter(|b| b.kind == BK::Granary && b.done && b.farm_want == 0) {
            if w.has(0, Tech::Standard) {
                todo.push((op::FARM, vec![b.id as i32, 28, 0]));
            }
        }
        if let Some(b) = w.blds.values().find(|b| b.owner == 0 && b.kind == BK::Combining && b.done && !b.uni && b.up == 0) {
            todo.push((op::UPGRADE, vec![b.id as i32]));
        }
        for (o, a) in todo {
            act(&mut m, o, a);
        }
        for _ in 0..TPS {
            m.update();
        }
        let ws: Vec<&Unit> = m.world.units.values().filter(|u| u.owner == 0 && u.kind == UK::Worker).collect();
        let lazy = ws.iter().filter(|u| u.order == Order::None && u.carry.is_none()).count();
        idle += lazy;
        all += ws.len();
        if s % 60 == 59 {
            let p = &m.world.players[0];
            let mut kinds = [0; 8];
            for u in &ws {
                let k = match u.order {
                    Order::Work(Work::Gather { res, .. }) => res as usize,
                    Order::Work(Work::Farm { .. }) => 5,
                    Order::Work(_) => 6,
                    _ => 7,
                };
                kinds[k] += 1;
            }
            println!(
                "{:>3} min: stock {:?} pop {}/{} idle {lazy} work food,timber,stone,metal,crystal,farm,jobs,none {kinds:?} research {}",
                s / 60 + 1, p.stock, p.pop, p.cap, p.tech.count_ones()
            );
        }
    }
    println!("idle share {} %", idle * 100 / all.max(1));
}
