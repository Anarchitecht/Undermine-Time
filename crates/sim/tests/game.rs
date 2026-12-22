//! Tests of the whole match: equal runs, rewinds, arbitrary commands, and matches that end.
use sim::game::cmd::{Command, op};
use sim::game::view::{Reader, Viewer};
use sim::game::{Seat, Setup, play::*, tune::*, world::*};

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
    let mut m = Match::new(&setup(2, 2, 2, 96));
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
