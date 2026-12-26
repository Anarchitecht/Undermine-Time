//! Plays whole matches between computer players and disturbs them with arbitrary commands, to find
//! crashes, matches that do not end, and states that depend on more than the commands.
//! `soak <minutes> <commands in a minute> <map number>:<seats>:<size>:<1 computer, 0 nobody> …`
//! Every match is saved in its middle, opened again and played on beside the first one: both must
//! end in the same state.
use server::sim::game::cmd::{Command, op};
use server::sim::game::play::{Match, digest};
use server::sim::game::{Seat, Setup};
use server::{Record, wire};
use std::time::Instant;

struct Dice(u64);
impl Dice {
    fn roll(&mut self, n: usize) -> usize {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (self.0 % n.max(1) as u64) as usize
    }
}

/// A command that a player could send: ids and cells that exist, now and then nonsense.
fn any(d: &mut Dice, m: &Match, p: u8) -> Command {
    let w = &m.world;
    let units: Vec<i32> = w.units.values().filter(|u| u.owner == p).map(|u| u.id as i32).collect();
    let blds: Vec<i32> = w.blds.values().filter(|b| b.owner == p).map(|b| b.id as i32).collect();
    let all: Vec<i32> = w.units.keys().chain(w.blds.keys()).map(|x| *x as i32).collect();
    let mut o = d.roll(41) as u8;
    // Giving up and pauses would end the test early.
    while matches!(o, op::SURRENDER | op::PAUSE | op::AUTO | op::DEMOLISH) || (o == op::REWIND && d.roll(4) > 0) {
        o = d.roll(41) as u8;
    }
    let from = |d: &mut Dice, v: &[i32]| v.get(d.roll(v.len())).copied().unwrap_or(0);
    let n = d.roll(16);
    let a = (0..n)
        .map(|_| match d.roll(9) {
            0 | 1 => from(d, &units),
            2 | 3 => from(d, &blds),
            4 => from(d, &all),
            5 => d.roll(w.grid.len()) as i32,
            6 => d.roll(w.grid.len() * 17) as i32,
            7 => d.roll(30) as i32,
            _ => d.roll(5) as i32 - 1,
        })
        .collect();
    Command { op: o, a, text: "x".into() }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (minutes, rate) = (a[0].parse::<u32>().unwrap(), a[1].parse::<usize>().unwrap());
    for x in &a[2..] {
        let v: Vec<i32> = x.split(':').map(|n| n.parse().unwrap()).collect();
        println!("{x} starts");
        let seats = (0..v[1]).map(|i| Seat { name: format!("P{i}"), ai: v[3] as u8, team: 0 }).collect();
        let setup = Setup { number: v[0] as u32, w: v[2], h: v[2], spring: 19, speed: 10, seats };
        let mut m = Match::new(&setup);
        let mut rec = Record::new(setup);
        let mut d = Dice(v[0] as u64 * 0x9E37_79B9_7F4A_7C15 | 1);
        let mut twin: Option<Match> = None;
        let start = Instant::now();
        let (mut worst, mut rewinds, mut over) = (0, 0, 0);
        for i in 0..minutes * 1200 {
            if i == minutes * 600 {
                rec.updates = i;
                rec.digest = digest(&m.world);
                let mut o = wire::Out(Vec::new());
                o.record(&rec);
                let back = wire::record(&o.0).expect("the saved match opens");
                assert!(back == rec);
                let mut t = Match::new(&back.setup);
                let mut log = back.log.iter().peekable();
                for k in 0..back.updates {
                    while let Some((_, p, c)) = log.next_if(|x| x.0 <= k) {
                        t.push(*p, c.clone());
                    }
                    t.update();
                }
                println!("{x} saved at minute {}: {} bytes, {}", i / 1200, o.0.len(),
                    if digest(&t.world) == rec.digest { "opened with the same state" } else { "DIFFERENT when opened" });
                twin = Some(t);
            }
            if d.roll(1200) < rate {
                let p = d.roll(v[1] as usize) as u8;
                let c = any(&mut d, &m, p);
                rec.log.push((i, p, c.clone()));
                if let Some(t) = &mut twin {
                    t.push(p, c.clone());
                }
                m.push(p, c);
            }
            let t = Instant::now();
            let e = m.epoch;
            m.update();
            rewinds += m.epoch - e;
            worst = worst.max(t.elapsed().as_millis());
            if let Some(t) = &mut twin {
                t.update();
            }
            if m.world.over {
                over = i;
                break;
            }
        }
        let same = twin.as_ref().is_none_or(|t| digest(&t.world) == digest(&m.world));
        let w = &m.world;
        println!(
            "{x} {} | {} | worst update {worst} ms, rewinds {rewinds}, commands {}, units {}, blds {}, alive {:?} | {:016x} | {:.0} s",
            if over > 0 { format!("ended at {} min", over / 1200) } else { "NO END".into() },
            if same { "equal" } else { "DIFFERENT" },
            rec.log.len(), w.units.len(), w.blds.len(),
            w.players.iter().map(|p| i32::from(p.alive)).collect::<Vec<_>>(),
            digest(w), start.elapsed().as_secs_f64()
        );
    }
}
