//! Numbers of a running match, taken every few seconds, for the page that a player sees at the
//! end. They are read from the world and never change it.

use sim::game::play::Match;
use sim::game::world::{Event, UK};
use std::collections::BTreeMap;

/// Ticks between two samples, and between two readings of who owns what.
const STEP: u32 = 100;
const LOOK: u32 = 20;
/// Samples that a client is sent at most.
const MOST: usize = 240;
/// Numbers for each player: people, workers, soldiers, structures, cells in the zone, resources
/// in store, research items, units lost, structures lost.
pub const VALUES: usize = 9;

type Row = [i32; VALUES];

#[derive(Default)]
pub struct Stats {
    samples: Vec<(u32, Vec<Row>)>,
    lost: Vec<[i32; 2]>,
    units: BTreeMap<u32, u8>,
    blds: BTreeMap<u32, u8>,
}

impl Stats {
    pub fn take(&mut self, m: &Match) {
        if m.replay.is_some() || m.pause.is_some() {
            return;
        }
        let w = &m.world;
        self.lost.resize(w.players.len(), [0; 2]);
        // After a rewind the later samples belong to a match that did not happen.
        if self.samples.last().is_some_and(|s| s.0 > w.tick) {
            self.samples.retain(|s| s.0 <= w.tick);
            for (p, l) in self.lost.iter_mut().enumerate() {
                *l = self.samples.last().map_or([0; 2], |s| [s.1[p][7], s.1[p][8]]);
            }
        }
        for e in &w.events {
            let (who, k) = match e {
                Event::Death { unit, .. } => (self.units.remove(unit), 0),
                Event::Collapse { cell, .. } => (self.blds.remove(cell), 1),
                _ => continue,
            };
            if let Some(l) = who.and_then(|p| self.lost.get_mut(p as usize)) {
                l[k] += 1;
            }
        }
        if w.tick % LOOK == 0 || w.over {
            self.units = w.units.values().map(|u| (u.id, u.owner)).collect();
            self.blds = w.blds.values().filter(|b| b.done).map(|b| (b.cell, b.owner)).collect();
        }
        let due = self.samples.last().is_none_or(|s| w.tick >= s.0 + STEP);
        if due || w.over && self.samples.last().is_some_and(|s| s.0 < w.tick) {
            self.sample(m);
        }
    }

    fn sample(&mut self, m: &Match) {
        let w = &m.world;
        let mut v: Vec<Row> = vec![[0; VALUES]; w.players.len()];
        for (p, x) in w.players.iter().enumerate() {
            v[p][0] = x.pop;
            v[p][5] = x.stock.iter().sum();
            v[p][6] = x.tech.count_ones() as i32;
            (v[p][7], v[p][8]) = (self.lost[p][0], self.lost[p][1]);
        }
        for u in w.units.values() {
            if let Some(r) = v.get_mut(u.owner as usize) {
                match u.kind {
                    UK::Worker => r[1] += 1,
                    UK::Soldier => r[2] += u.n.iter().map(|x| i32::from(*x)).sum::<i32>(),
                    _ => {}
                }
            }
        }
        for b in w.blds.values().filter(|b| b.done) {
            if let Some(r) = v.get_mut(b.owner as usize) {
                r[3] += 1;
            }
        }
        for z in &w.zone {
            if let Some(r) = v.get_mut(*z as usize) {
                r[4] += 1;
            }
        }
        self.samples.push((w.tick, v));
    }

    /// Players, numbers for each player, samples; then for each sample its tick and the numbers.
    /// Before the end of the match a player gets only its own numbers; the others are −1.
    pub fn list(&self, player: usize, over: bool) -> Vec<i32> {
        let n = self.samples.len();
        let step = n.div_ceil(MOST).max(1);
        // The last sample is always among those sent.
        let some: Vec<_> = self.samples.iter().rev().step_by(step).collect();
        let mut out = vec![self.lost.len() as i32, VALUES as i32, some.len() as i32];
        for (t, rows) in some.into_iter().rev() {
            out.push(*t as i32);
            for (p, r) in rows.iter().enumerate() {
                out.extend(r.map(|x| if over || p == player { x } else { -1 }));
            }
        }
        out
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use sim::game::cmd::Command;

    /// The samples grow with the match, and a player sees the others only at its end.
    #[test]
    fn numbers_of_a_match() {
        let mut m = Match::new(&crate::against("A", 2, 64, 10, &[(2, 0), (2, 0)]));
        let mut s = Stats::default();
        let run = |m: &mut Match, s: &mut Stats, n: u32| {
            for _ in 0..n {
                m.update();
                s.take(m);
            }
        };
        run(&mut m, &mut s, 4000);
        let v = s.list(1, m.world.over);
        assert_eq!((v[0], v[1], v[2]), (2, VALUES as i32, s.samples.len() as i32));
        assert_eq!(v.len(), 3 + s.samples.len() * (1 + 2 * VALUES));
        let last = &v[v.len() - 2 * VALUES..];
        assert!(last[..VALUES].iter().all(|x| *x == -1));
        assert!(last[VALUES + 1] > 0, "workers are counted");
        // The surrender ends the match: the last sample is taken, and every number shows.
        m.push(0, Command { op: 32, a: Vec::new(), text: String::new() });
        run(&mut m, &mut s, 200);
        assert!(m.world.over);
        let v = s.list(1, m.world.over);
        assert!(v[v.len() - 2 * VALUES..].iter().all(|x| *x >= 0));
        assert!(v[v.len() - 2 * VALUES + 7] + v[v.len() - 2 * VALUES + 8] >= 0);
    }
}
