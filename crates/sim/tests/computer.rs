//! Tests of the computer players: what they know, and how they answer to losses and offers.
use sim::game::ai::{self, mind};
use sim::game::cmd::{Command, op};
use sim::game::{Seat, Setup, play::*, tune::*, world::*};

fn start(number: u32, ai: &[u8]) -> Match {
    let seat = |(i, x): (usize, &u8)| Seat { name: format!("P{i}"), ai: *x, team: 0 };
    let seats = ai.iter().enumerate().map(seat).collect();
    Match::new(&Setup { number, w: 96, h: 96, spring: 19, speed: 10, seats })
}

fn run(m: &mut Match, seconds: i32) {
    for _ in 0..seconds * TPS {
        m.update();
    }
}

fn has(w: &World, p: u8, k: BK) -> bool {
    w.blds.values().any(|b| b.owner == p && b.kind == k && b.works())
}

/// A computer player gives the same commands when everything that its player does not see is gone.
#[test]
fn a_computer_player_knows_only_what_its_player_sees() {
    for number in 1..5 {
        let mut m = start(number, &[1, 1]);
        for _ in 0..13 {
            run(&mut m, 120);
            if m.world.over {
                break;
            }
            for p in 0..2u8 {
                let mut w = m.world.clone();
                let sees = |u: &Unit| u.owner == p || m.world.sees(p, u);
                w.units.retain(|_, u| sees(u));
                let vis = &m.world.players[p as usize].vis;
                let hidden = |b: &Building| b.owner != p && b.cells.iter().all(|c| vis[*c as usize] == 0);
                w.blds.retain(|_, b| !hidden(b));
                let foe = &mut w.players[1 - p as usize];
                (foe.stock, foe.tech, foe.pop) = ([0; 5], 0, 0);
                foe.research_queue.clear();
                (foe.seen, foe.intel) = Default::default();
                // What lies in the ground where nobody of the player has looked, sources that it has not
                // seen, and the orders of others.
                let mem = &m.world.players[p as usize].mem;
                w.lodes.retain(|l| mem.get(l.0).known >> 15 & 1 == 1);
                for c in 0..w.grid.len() as u32 {
                    let known = mem.get(c).known;
                    for l in 0..w.map.get(c).top() - 1 {
                        if known >> l & 1 == 0 && w.map.get(c).solid(l) {
                            w.map.at(c).mat[l as usize] = SOIL;
                        }
                    }
                }
                w.units.values_mut().filter(|u| u.owner != p).for_each(|u| {
                    u.order = Order::None;
                    u.queue.clear();
                });
                w.ruins.retain(|_, r| vis[r.cells[0] as usize] != 0);
                assert_eq!(ai::think(&m.world, p, 600), ai::think(&w, p, 600), "map {number}, player {p}");
            }
        }
    }
}

/// §15.4: a computer player that loses its last city center goes back to a time before the attack
/// and keeps its army at home after it.
#[test]
fn a_lost_city_is_rewound() {
    let mut m = start(1, &[1, 1]);
    while !has(&m.world, 0, BK::TimeTower) && m.world.tick < 30 * 60 * TPS as u32 {
        run(&mut m, 5);
    }
    // The crystals are there before the time to which the rewind goes.
    m.world.players[0].stock[CRYSTALS] = 200;
    run(&mut m, 60);
    assert!(!m.world.over, "the match goes on");
    let centers: Vec<u32> =
        m.world.blds.values().filter(|b| b.owner == 0 && b.kind == BK::Center).map(|b| b.id).collect();
    assert!(!centers.is_empty() && has(&m.world, 0, BK::TimeTower));
    centers.iter().for_each(|b| m.world.destroy(*b));
    let lost = m.world.tick;
    // The replay itself can take less than a second.
    for _ in 0..3 * TPS {
        if m.replay.is_none() {
            m.update();
        }
    }
    let to = m.replay.as_ref().expect("a rewind starts").to;
    assert!(to < lost);
    while m.replay.is_some() {
        m.update();
    }
    m.update();
    assert!(centers.iter().all(|b| m.world.blds.contains_key(b)));
    let x = &m.world.players[0];
    assert_eq!(x.mind[mind::REWINDS], 1);
    assert!(x.mind[mind::GUARD] > m.world.tick as i32);
}

/// §8.8: a computer player accepts a good trade and refuses a bad one.
#[test]
fn offers_are_weighed() {
    let mut m = start(1, &[1, 1]);
    for _ in 0..30 {
        run(&mut m, 60);
        if has(&m.world, 0, BK::Market) && has(&m.world, 1, BK::Market) {
            break;
        }
    }
    m.world.players[1].ai = 0;
    let mut offer = |give: i32, ask: i32| {
        for x in &mut m.world.players {
            x.stock = [400; 5];
        }
        let mut a = vec![0; 11];
        (a[1], a[8]) = (give, ask);
        m.push(1, Command { op: op::OFFER, a, ..Command::default() });
        run(&mut m, 2);
        assert!(m.world.offers.is_empty(), "the offer is answered");
        m.world.deals.len()
    };
    assert_eq!(offer(20, 200), 0);
    assert_eq!(offer(200, 60), 1);
}

/// Card HX31-COOP: a computer player becomes the ally of one player that asks, while enough
/// enemies are left, and of no second one.
#[test]
fn a_computer_player_takes_one_ally() {
    let mut m = start(1, &[1, 0, 0, 1]);
    for p in [1, 2] {
        m.push(p, Command { op: op::STANCE, a: vec![0, 2], ..Command::default() });
        run(&mut m, 90);
    }
    assert_eq!(m.world.level(0, 1), 2);
    assert_eq!(m.world.level(0, 2), 0);
}

/// §5.8: computer players close a ring of walls with gates around their city.
#[test]
fn walls_enclose_the_city() {
    let ring = (1..6).any(|number| {
        let mut m = start(number, &[1, 1]);

        for _ in 0..30 {
            for _ in 0..3 {
                run(&mut m, 20);
                // Peace: without fights the ring closes.
                m.world.units.retain(|_, u| u.kind != UK::Soldier);
            }
            let zone = m.world.zone.iter().filter(|z| **z == 0).count();
            // The zone of a city without walls reaches 5 cells: 91 cells for each anchor.
            if zone > 400 && has(&m.world, 0, BK::Gate) {
                return true;
            }
        }
        false
    });
    assert!(ring);
}

/// A computer player without workers and food swaps what else it has for the food of a worker.
/// Without that, a match of two such players had no end.
#[test]
fn a_city_without_workers_buys_food() {
    let mut m = start(1, &[1, 1]);
    for _ in 0..20 {
        run(&mut m, 60);
        if has(&m.world, 0, BK::Market) {
            break;
        }
    }
    assert!(has(&m.world, 0, BK::Market));
    m.world.units.retain(|_, u| u.owner != 0 || u.kind != UK::Worker);
    m.world.players[0].stock = [10, 100, 100, 490, 0];
    run(&mut m, 60);
    assert!(!m.world.over);
    assert!(m.world.units.values().any(|u| u.owner == 0 && u.kind == UK::Worker));
}

/// There is one computer player. The numbers of older setups and saved matches mean the same one.
#[test]
fn there_is_one_computer_player() {
    for old in 1..=3 {
        let mut m = start(1, &[old, 0]);
        assert_eq!(m.world.players[0].ai, 1);
        m.push(1, Command { op: op::AUTO, a: vec![i32::from(old)], ..Command::default() });
        run(&mut m, 1);
        assert_eq!(m.world.players[1].ai, 1);
    }
}

/// It has a city of a size that beats a person who plays slowly: workers and soldiers at minute 12.
#[test]
fn it_grows_fast() {
    for number in 1..5 {
        let mut m = start(number, &[1, 1]);
        run(&mut m, 12 * 60);
        for p in 0..2u8 {
            let n = |k: UK| m.world.units.values().filter(|u| u.owner == p && u.kind == k).map(|u| u.soldiers().max(1)).sum::<i32>();
            let held: i32 = m.world.blds.values().filter(|b| b.owner == p).map(|b| b.held.iter().sum::<i32>()).sum();
            assert!(n(UK::Worker) >= 34, "map {number}, player {p}: {} workers", n(UK::Worker));
            assert!(n(UK::Soldier) + held >= 15, "map {number}, player {p}: {} soldiers", n(UK::Soldier) + held);
        }
    }
}

/// §5.3 and §17.3: a computer player digs a tunnel under the walls of its enemy, high enough
/// for a unit of 6 soldiers.
#[test]
fn it_digs_under_walls() {
    let dug = [2u32, 6, 4].iter().any(|number| {
        let mut m = start(*number, &[1, 1]);
        for _ in 0..30 * 6 {
            run(&mut m, 10);
            let deep = m.world.jobs.values().any(|j| {
                j.prisms.len() >= 9 && j.prisms.values().filter(|b| b.count_ones() == 3).count() >= 3
            });
            if deep {
                return true;
            }
            if m.world.over {
                break;
            }
        }
        false
    });
    assert!(dug);
}
