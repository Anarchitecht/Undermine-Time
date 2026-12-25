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
        let mut m = start(number, &[3, 2]);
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
                assert_eq!(ai::think(&m.world, p), ai::think(&w, p), "map {number}, player {p}");
            }
        }
    }
}

/// §15.4: a computer player that loses its last city center goes back to a time before the attack
/// and keeps its army at home after it.
#[test]
fn a_lost_city_is_rewound() {
    let mut m = start(1, &[3, 1]);
    while !has(&m.world, 0, BK::TimeTower) && m.world.tick < 30 * 60 * TPS as u32 {
        run(&mut m, 5);
    }
    // The crystals are there before the time to which the rewind goes.
    m.world.players[0].stock[CRYSTALS] = 200;
    run(&mut m, 120);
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
    let mut m = start(1, &[2, 2]);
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
    let mut m = start(1, &[2, 0, 0, 1]);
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
        // Against easy the match is over before the walls stand.
        let mut m = start(number, &[3, 3]);
        for _ in 0..30 {
            run(&mut m, 60);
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

/// Easy is for a new player: its army grows by the clock up to a limit, in units of at most two
/// soldiers, but there is one to fight against.
#[test]
fn easy_keeps_a_small_army() {
    for number in 1..4 {
        let mut m = start(number, &[1, 1]);
        for half in 1..=90 {
            run(&mut m, 30);
            if m.world.over {
                break;
            }
            for p in 0..2 {
                let men = |u: &&Unit| u.owner == p && u.kind == UK::Soldier;
                let k: i32 = m.world.units.values().filter(men).map(Unit::soldiers).sum();
                assert!(k <= ai::easy_army(half / 2), "map {number}, minute {}: {k} soldiers", half / 2);
                assert!(m.world.units.values().filter(men).all(|u| u.soldiers() <= 2), "a large unit");
                assert!(half != 50 || k >= 4, "map {number}: only {k} soldiers at minute 25");
            }
        }
    }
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

/// Easy sends one unit to look for the enemy, not one after another.
#[test]
fn easy_sends_one_scout() {
    let mut m = start(2, &[1, 1]);
    run(&mut m, 14 * 60);
    assert!(!m.world.over);
    for _ in 0..60 {
        run(&mut m, 5);
        let seen = m.world.players[0].seen.values().any(|b| b.owner == 1);
        let home = m.world.blds.values().find(|b| b.owner == 0 && b.kind == BK::Center).unwrap().cell;
        // Nearer to the city they may meet a scout of the enemy.
        let looks = |u: &&Unit| u.owner == 0 && u.kind == UK::Soldier && m.world.grid.dist(u.cell, home) > 26;
        let out = m.world.units.values().filter(looks).count();
        assert!(seen || out <= 1, "{out} units are out");
    }
}
