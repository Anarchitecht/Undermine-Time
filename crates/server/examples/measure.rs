//! Plays matches between computer players without a client and prints what they cost.
//! `measure <minutes> <views 0 or 1> <map number>:<seats>:<size>:<1 computer, 0 nobody> …`
//! Prints for minute 10, 30, 60 and the end: mean and greatest time of a tick in the last 60 s of
//! play, mean and greatest bytes of a frame, time of a frame, units, structures, and the digest of
//! the state, which is equal in two builds with equal rules.
use server::sim::game::play::{Match, digest};
use server::sim::game::view::Viewer;
use server::sim::game::{Seat, Setup};
use std::time::Instant;

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (minutes, views) = (a[0].parse::<u32>().unwrap(), a[1] == "1");
    for x in &a[2..] {
        let v: Vec<i32> = x.split(':').map(|n| n.parse().unwrap()).collect();
        let seats =
            (0..v[1]).map(|i| Seat { name: format!("P{i}"), ai: v[3] as u8, team: 0 }).collect();
        let mut m = Match::new(&Setup { number: v[0] as u32, w: v[2], h: v[2], spring: 19, speed: 10, seats });
        let mut eyes: Vec<Viewer> = if views { (0..v[1]).map(|p| Viewer::new(p as u8)).collect() } else { Vec::new() };
        let (mut sum, mut top, mut fsum, mut ftop, mut bytes, mut most, mut frames) = (0u128, 0u128, 0u128, 0u128, 0usize, 0usize, 0u32);
        let start = Instant::now();
        let mut over = 0;
        for i in 1..=minutes * 1200 {
            let t = Instant::now();
            m.update();
            let d = t.elapsed().as_micros();
            (sum, top) = (sum + d, top.max(d));
            if i % 2 == 0 {
                for e in &mut eyes {
                    let t = Instant::now();
                    let f = e.frame(&mut m);
                    let d = t.elapsed().as_micros();
                    (fsum, ftop, bytes, most, frames) = (fsum + d, ftop.max(d), bytes + f.len(), most.max(f.len()), frames + 1);
                }
            }
            if m.world.over && over == 0 {
                over = i;
            }
            let end = i == minutes * 1200 || over != 0;
            if i % 1200 == 0 || end {
                if matches!(i / 1200, 10 | 30 | 60) && i % 1200 == 0 || end {
                    let w = &m.world;
                    let n = u128::from((i - 1) % 1200 + 1);
                    let f = u128::from(frames.max(1));
                    println!(
                        "{x} min {:.1} tick {} us max {} | frame {} us max {}, {} B max {} | units {} blds {} alive {} over {} | {:016x}",
                        f64::from(i) / 1200.0, sum / n, top, fsum / f, ftop, bytes / frames.max(1) as usize, most,
                        w.units.len(), w.blds.len(), w.players.iter().filter(|p| p.alive).count(), w.over, digest(w)
                    );
                }
                (sum, top, fsum, ftop, bytes, most, frames) = (0, 0, 0, 0, 0, 0, 0);
            }
            if over != 0 {
                break;
            }
        }
        println!("{x} took {:.1} s", start.elapsed().as_secs_f64());
    }
}
