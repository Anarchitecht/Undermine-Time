//! Tests of the whole match: equal runs, rewinds, arbitrary commands, and matches that end.
use sim::game::cmd::{Command, op};
use sim::game::view::{Reader, Viewer};
use sim::game::{Seat, Setup, play::*, tune::*, world::*};

#[path = "deep/mod.rs"]
mod deep;

fn setup(number: u32, n: usize, ai: u8, size: i32) -> Setup {
    Setup {
        number,
        w: size,
        h: size,
        spring: 19,
        speed: 10,
        seats: (0..n).map(|i| Seat { name: format!("P{i}"), ai, team: 0 }).collect(),
    }
}

fn run(m: &mut Match, seconds: i32) {
    for _ in 0..seconds * TPS {
        m.update();
    }
}

/// §19.4: the same commands give the same world.
#[test]
fn equal_runs_give_equal_worlds() {
    let mut a = Match::new(&setup(5, 2, 2, 96));
    let mut b = Match::new(&setup(5, 2, 2, 96));
    for _ in 0..20 {
        run(&mut a, 30);
        run(&mut b, 30);
        assert_eq!(digest(&a.world), digest(&b.world));
    }
}

/// §15.4: a rewind brings back the world of the earlier tick, and only the spent crystals differ.
#[test]
fn a_rewind_restores_the_world() {
    let mut m = Match::new(&setup(2, 2, 3, 96));
    let mut past = Vec::new();
    let mut done = false;
    for _ in 0..50 * 60 * TPS {
        m.update();
        past.push(digest(&m.world));
        let w = &m.world;
        let p = (0..2u8).find(|p| {
            w.players[*p as usize].stock[CRYSTALS] >= 30
                && w.blds.values().any(|b| b.owner == *p && b.kind == BK::TimeTower && b.works())
        });
        let Some(p) = p else { continue };
        let now = w.tick;
        m.push(p, Command { op: op::REWIND, a: vec![20], ..Command::default() });
        m.update();
        let to = m.replay.as_ref().expect("the rewind starts").to;
        assert_eq!(to, now - 400);
        while m.world.tick < to {
            m.update();
        }
        assert_eq!(digest(&m.world), past[to as usize - 1]);
        let had = m.world.players[p as usize].stock[CRYSTALS];
        m.update();
        assert!(m.replay.is_none());
        // Crystals that the earlier world does not hold are forgiven.
        assert!(m.world.players[p as usize].stock[CRYSTALS] <= (had - 20).max(0) + 1);
        done = true;
        break;
    }
    assert!(done, "no time tower was built");
}

/// A client may send anything: the match goes on, and every frame can be read to its end.
#[test]
fn arbitrary_commands_do_no_harm() {
    for number in 1..4u32 {
        let mut m = Match::new(&setup(number, 2, 2, 96));
        run(&mut m, 420);
        let mut views = [Viewer::new(0), Viewer::new(1)];
        let mut r = u64::from(number) * 0x9E37_79B9;
        let mut next = move |n: i64| {
            r ^= r << 13;
            r ^= r >> 7;
            r ^= r << 17;
            (r % n as u64) as i64
        };
        for t in 0..240 * TPS {
            for _ in 0..3 {
                let ids: Vec<i32> =
                    m.world.units.keys().chain(m.world.blds.keys()).map(|x| *x as i32).collect();
                let k = next(41) as u8;
                if matches!(k, op::SURRENDER | op::PAUSE) {
                    continue;
                }
                let a = (0..next(14))
                    .map(|_| match next(6) {
                        0 => next(1 << 32) as u32 as i32,
                        1 => next(96 * 96) as i32,
                        2 => next(96 * 96 * 17) as i32,
                        3 => next(30) as i32,
                        4 => next(3) as i32 - 1,
                        _ => ids[next(ids.len() as i64) as usize],
                    })
                    .collect();
                m.push(next(2) as u8, Command { op: k, a, text: "x".into() });
            }
            m.update();
            if t % 2 == 0 {
                for v in &mut views {
                    let f = v.frame(&mut m);
                    read(&f);
                }
            }
        }
    }
}

fn read(f: &[u8]) {
    let mut r = Reader { b: f, i: 0 };
    let h: Vec<i32> = (0..5).map(|_| r.int()).collect();
    assert_eq!(h[2], 96);
    for _ in 0..r.int() {
        for _ in 0..11 {
            r.int();
        }
    }
    for _ in 0..2 {
        for _ in 0..r.int() {
            r.int();
            r.int();
        }
    }
    for _ in 0..r.int() {
        r.byte();
        r.int();
        for _ in 0..r.int() {
            r.int();
        }
    }
    for _ in 0..r.int() {
        r.byte();
        r.int();
    }
    assert!(r.done());
    assert_eq!(r.i, f.len());
}

/// Every number of players gets a map on which the computer players settle.
#[test]
fn every_number_of_players_settles() {
    std::thread::scope(|s| {
        for n in 2..=8usize {
            s.spawn(move || {
                let mut m = Match::new(&setup(10 + n as u32, n, 1, 128));
                run(&mut m, 240);
                for p in 0..n as u8 {
                    let ok = m.world.blds.values().any(|b| b.owner == p && b.kind == BK::Center && b.done);
                    assert!(ok, "{n} players: player {p} has no city center");
                }
            });
        }
    });
}

/// Two computer players finish a match (§14).
#[test]
fn a_match_ends() {
    let mut m = Match::new(&setup(4, 2, 2, 96));
    for _ in 0..90 {
        run(&mut m, 60);
        if m.world.over {
            return;
        }
    }
    panic!("no winner after 90 minutes");
}

/// `Q-GEN-083`: the damage of a strike that never lands does not count against its victim. Two
/// armies stood face to face without a strike as long as it did.
#[test]
fn a_strike_that_ends_early_leaves_no_damage_on_its_way() {
    let mut m = Match::new(&setup(1, 2, 0, 96));
    let w = &mut m.world;
    let c = (0..w.grid.len() as u32)
        .find(|c| {
            let f = w.map.get(*c).top();
            !w.grid.is_edge(*c) && w.grid.disc(*c, 2).iter().all(|q| w.map.get(*q).top() == f && !w.map.get(*q).wet(f))
        })
        .expect("flat ground");
    let f = w.map.get(c).top() as u8;
    let near = w.grid.disc(c, 1).into_iter().find(|q| *q != c).unwrap();
    let a = w.new_unit(0, UK::Soldier, [1, 0, 0], c, f);
    let b = w.new_unit(1, UK::Soldier, [6, 0, 0], near, f);
    let mut struck = false;
    for _ in 0..200 {
        m.update();
        if m.world.units[&a].strike != 0 && m.world.units[&b].doomed > 0 {
            struck = true;
            break;
        }
    }
    assert!(struck, "the soldier strikes the enemy beside it");
    m.world.units.remove(&a);
    m.world.shots.clear();
    m.update();
    assert_eq!(m.world.units[&b].doomed, 0);
}

/// §5.8: the match goes on after a player with loaded workers is eliminated. Such a worker brought
/// its load to the store of a player that does not exist.
#[test]
fn an_eliminated_player_leaves_no_worker_at_work() {
    let mut m = Match::new(&setup(3, 3, 2, 96));
    run(&mut m, 5 * 60);
    let p = 1u8;
    let loaded = |m: &Match, p: u8| m.world.units.values().filter(|u| u.owner == p && u.carry.is_some()).count();
    for _ in 0..600 {
        if loaded(&m, p) > 0 {
            break;
        }
        m.update();
    }
    assert!(loaded(&m, p) > 0, "a worker carries a load");
    m.push(p, Command { op: op::SURRENDER, ..Command::default() });
    run(&mut m, 60);
    assert!(!m.world.players[p as usize].alive);
    assert_eq!(loaded(&m, NOBODY), 0);
}

/// A tunnel that climbs to the surface is dug to its end from below, and soil that slides away
/// from it is not waited for.
#[test]
fn a_tunnel_that_climbs_is_dug_to_its_end() {
    let c = |x: i32, y: i32| (32 + y) * 64 + 32 + x;
    for (from, low, to) in [(-4i32, 1i32, 10), (-2, 2, 9)] {
        let mut m = Match::new(&setup(1, 2, 0, 64));
        // Flat ground with a cliff across it, so that nobody reaches the far end from above.
        let mut a = vec![0, 3, 0, c(-8, 3), 8, 0, 3, 1, c(0, 0), 0, 1, 3, c(0, 0), 26, 8, 5, 6, 0, 100, 200, 100, 0, 0];
        a.extend([3, 6, 0, 2, c(-13, 0), 0, 1, 0]);
        a.extend((-32..32).filter(|y| *y != 0).flat_map(|y| [8, 2, c(4, y), 14]));
        a.extend([3, 6, 1, 2, c(4, 0), 0, 3, 1]);
        m.push(0, Command { op: op::PREPARE, a, ..Command::default() });
        // The workers do nothing but dig.
        m.push(0, Command { op: op::OFF, a: vec![125], ..Command::default() });
        run(&mut m, 20);
        let mut list = Vec::new();
        for x in from..=to {
            // Two levels high, down to level index 4 and up again, 1 level in each cell at most.
            let f = (4 + (low - x).abs()).min(7);
            list.extend([c(x, 0), (0b11 << f) & 0xFF]);
        }
        let mut a = vec![0, 1, -1, list.len() as i32 / 2];
        a.extend(list);
        m.push(0, Command { op: op::JOB, a, ..Command::default() });
        run(&mut m, 20);
        assert_eq!(m.world.jobs.len(), 1);
        for _ in 0..600 {
            if m.world.jobs.is_empty() {
                break;
            }
            run(&mut m, 20);
        }
        assert!(m.world.jobs.is_empty(), "{:?}", m.world.jobs);
    }
}

/// A command that names more cells than it holds costs no more than its own length.
#[test]
fn false_counts_do_not_hold_up_the_match() {
    let mut m = Match::new(&setup(1, 2, 0, 96));
    run(&mut m, 1);
    let u = m.world.new_unit(0, UK::Spy, [0; 3], 48 * 96 + 48, 8) as i32;
    let start = std::time::Instant::now();
    for _ in 0..125 {
        for (op, a) in [
            (op::JOB, vec![0, 0, -1, i32::MAX]),
            (op::JOB, vec![0, 0, -1, i32::MAX, 1, 1]),
            (op::CHARGE, vec![u, 0, 0, -1, 0, i32::MAX]),
        ] {
            m.push(0, Command { op, a, text: String::new() });
        }
    }
    m.update();
    assert!(start.elapsed().as_secs() < 10, "{:?}", start.elapsed());
}

/// A practice match starts from a prepared world, which a rewind and equal runs repeat.
#[test]
fn a_prepared_world_stands_as_ordered() {
    let c = 32 * 64 + 32;
    let start = vec![
        0, 3, 0, c, 4, // the person has landed with 4 workers
        0, 3, 1, c, 0, // the other seat is empty
        1, 3, c, 20, 8, // flat ground
        3, 6, 0, 0, c, 0, 1, 0, // a city center
        3, 6, 1, 1, c + 9, 0, 5, 0, // a tower of the other seat
        4, 7, 1, 1, c + 14, 1, 0, 0, -1, // its soldier
        5, 6, 0, 100, 200, 300, 50, 70, // goods
        6, 2, 0, 5, // the research item Tower
        7, 4, c + 5 * 64, 1, 8, 8, // water
        8, 2, c - 5 * 64, 14, // rock
    ];
    let run_ = |list: Vec<i32>| {
        let mut m = Match::new(&setup(1, 2, 0, 64));
        m.push(0, Command { op: op::PREPARE, a: list, ..Command::default() });
        run(&mut m, 20);
        m
    };
    let m = run_(start.clone());
    let w = &m.world;
    assert_eq!(w.units.values().filter(|u| u.owner == 0 && u.kind == UK::Worker).count(), 4);
    assert!(w.units.values().all(|u| u.fly.is_none()));
    assert!(w.players[0].landed && w.has(0, Tech::Tower) && !w.has(0, Tech::Wall));
    assert!(w.blds.values().filter(|b| b.done).count() == 2 && !w.over);
    assert_eq!(w.on(c as u32 + 9).map(|b| (b.owner, b.h)), Some((1, 5)));
    assert_eq!(w.map.get((c - 5 * 64) as u32).top(), 14);
    assert_eq!(w.map.get(c as u32 + 3).top(), 8);
    assert_eq!(digest(w), digest(&run_(start).world));
    // Any list of numbers is taken without a stop.
    let mut s = 77u64;
    for _ in 0..400 {
        let list = (0..60)
            .map(|_| {
                s = s.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1);
                match s >> 61 {
                    0 => (s >> 30) as i32,
                    1 | 2 => (s >> 40) as i32 % 4096,
                    _ => (s >> 40) as i32 % 12,
                }
            })
            .collect();
        let mut m = Match::new(&setup(1, 2, 0, 64));
        m.push(0, Command { op: op::PREPARE, a: list, ..Command::default() });
        m.update();
        m.update();
    }
}
