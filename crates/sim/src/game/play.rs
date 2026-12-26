//! A running match: commands by tick, snapshots, rewinds, pauses and the ledger (§15, §19.5).

use super::cmd::{Command, op};
use super::path::Scratch;
use super::tune::*;
use super::world::*;
use super::{Setup, ai};
use alloc::collections::BTreeMap;
use alloc::vec::Vec;

/// Acts that the match itself writes into the log after a rewind.
const SPEND: u8 = 200;
const TEAR: u8 = 201;

pub struct Replay {
    /// The tick to which the rewind goes.
    pub to: u32,
    pub player: u8,
    pub spent: Vec<i32>,
    pub tear: bool,
    /// Slots and values that a computer player keeps in mind beyond the rewind.
    pub mind: Vec<i32>,
}

pub struct Match {
    pub world: World,
    pub scratch: Scratch,
    snaps: Vec<World>,
    log: BTreeMap<u32, Vec<(u8, Command)>>,
    pending: Vec<(u8, Command)>,
    /// Seconds of rewind that each player has used.
    pub used: Vec<i32>,
    window: Vec<(u32, i32)>,
    /// Ticks of real time played.
    pub clock: u32,
    /// The player whose pause runs, and its ticks left (−1 without a limit).
    pub pause: Option<(u8, i32)>,
    waiting: Vec<u8>,
    agree: u8,
    pub pauses: Vec<i32>,
    pub replay: Option<Replay>,
    /// Goes up with every rewind, so that a view knows when to send everything again.
    pub epoch: u32,
}

impl Match {
    pub fn new(s: &Setup) -> Match {
        let world = World::new(s);
        let n = s.seats.len();
        Match {
            snaps: alloc::vec![world.clone()],
            world,
            scratch: Scratch::default(),
            log: BTreeMap::new(),
            pending: Vec::new(),
            used: alloc::vec![0; n],
            window: Vec::new(),
            clock: 0,
            pause: None,
            waiting: Vec::new(),
            agree: 0,
            pauses: alloc::vec![0; n],
            replay: None,
            epoch: 0,
        }
    }

    pub fn push(&mut self, p: u8, c: Command) {
        if self.pending.len() < 4096 {
            self.pending.push((p, c));
        }
    }

    fn people(&self) -> u32 {
        self.world.players.iter().filter(|p| p.ai == 0 && p.alive).count() as u32
    }

    fn run(&mut self, cmds: &[(u8, Command)]) {
        for (p, c) in cmds {
            match c.op {
                SPEND => {
                    for (i, n) in c.a.iter().enumerate().take(self.world.players.len()) {
                        let paid = (*n).min(self.world.players[i].stock[CRYSTALS]).max(0);
                        self.world.spend_crystals(i as u8, paid);
                        self.world.players[i].spent += n - paid;
                    }
                }
                TEAR => self.world.tear(),
                _ => self.world.apply(*p, c),
            }
        }
        self.world.step(&mut self.scratch);
    }

    /// Goes on by one tick of real time. The world's events hold what happened.
    pub fn update(&mut self) {
        self.world.events.clear();
        self.pauses_tick();
        if self.pause.is_some() {
            return;
        }
        if let Some(r) = &self.replay {
            if self.world.tick < r.to {
                let t = self.world.tick + 1;
                let cmds = self.log.get(&t).cloned().unwrap_or_default();
                self.run(&cmds);
                for (p, c) in core::mem::take(&mut self.pending) {
                    match c.op {
                        op::PAUSE | op::RESUME => self.pending.push((p, c)),
                        op::CHAT => self.world.apply(p, &c),
                        _ => {}
                    }
                }
                return;
            }
            let r = self.replay.take().unwrap();
            let owe: Vec<i32> =
                r.spent.iter().zip(&self.world.players).map(|(a, p)| (a - p.spent).max(0)).collect();
            self.pending.clear();
            self.pending.push((0, Command { op: SPEND, a: owe, ..Command::default() }));
            if r.tear {
                self.pending.push((0, Command { op: TEAR, ..Command::default() }));
            }
            for m in r.mind.chunks_exact(2) {
                self.pending.push((r.player, Command { op: op::MIND, a: m.to_vec(), ..Command::default() }));
            }
        }
        self.clock += 1;
        let all = core::mem::take(&mut self.pending);
        let (rewinds, mut cmds): (Vec<_>, Vec<_>) =
            all.into_iter().partition(|c| c.1.op == op::REWIND);
        if self.start_rewind(&rewinds) {
            return;
        }
        let computer = cmds.len();
        for p in 0..self.world.players.len() as u8 {
            let x = &self.world.players[p as usize];
            if x.ai > 0 && x.ai != super::practice::STILL && x.alive && (self.world.tick + u32::from(p) * 7).is_multiple_of(20) && !self.world.over {
                cmds.extend(ai::think(&self.world, p, REWIND_MAX - self.used[p as usize]).into_iter().map(|c| (p, c)));
            }
        }
        // A rewind that a computer player asks for starts with the next tick.
        let mut i = computer;
        while i < cmds.len() {
            if cmds[i].1.op == op::REWIND {
                let c = cmds.remove(i);
                self.pending.push(c);
            } else {
                i += 1;
            }
        }
        if !cmds.is_empty() {
            self.log.insert(self.world.tick + 1, cmds.clone());
        }
        self.run(&cmds);
        if self.world.tick.is_multiple_of(SNAP_T) {
            self.snaps.push(self.world.clone());
            let old = self.world.tick.saturating_sub((REWIND_MAX * TPS) as u32 + SNAP_T);
            if self.snaps.len() > 1 && self.snaps[1].tick <= old {
                self.snaps.remove(0);
                let first = self.snaps[0].tick;
                self.log.retain(|t, _| *t > first);
            }
        }
    }

    /// Carries out the longest of the rewinds that were asked for in one tick (§15.4).
    fn start_rewind(&mut self, asked: &[(u8, Command)]) -> bool {
        let mut best: Option<(i32, u8)> = None;
        let mut mind = Vec::new();
        let mut same = 0u64;
        for (p, c) in asked {
            let Some(x) = self.world.players.get(*p as usize) else { continue };
            let n = c.a.first().copied().unwrap_or(0);
            let tower = self.world.blds.values().any(|b| b.owner == *p && b.kind == BK::TimeTower && b.works());
            let left = REWIND_MAX - self.used[*p as usize];
            let err = if self.world.over || !x.alive {
                Some("The match is over for you.")
            } else if !tower {
                Some("A rewind needs a working time tower.")
            } else if n < 1 || n > left {
                Some("Your rewind allowance does not cover this.")
            } else if x.stock[CRYSTALS] < n {
                Some("A rewind costs 1 time crystal for each second.")
            } else {
                None
            };
            if let Some(e) = err {
                self.world.note(*p, e);
            } else {
                // Of equally long requests one is picked at random.
                same = if best.is_some_and(|b| n == b.0) { same + 1 } else { 1 };
                let lot = (u64::from(self.clock) * 0x9E37_79B9 >> 8) % same;
                if best.is_none_or(|b| n > b.0 || n == b.0 && lot == 0) {
                    best = Some((n, *p));
                    mind = c.a.get(1..).unwrap_or(&[]).to_vec();
                }
            }
        }
        let Some((n, p)) = best else { return false };
        let to = self.world.tick.saturating_sub((n * TPS) as u32).max(1);
        let Some(i) = self.snaps.iter().rposition(|s| s.tick <= to) else { return false };
        self.used[p as usize] += n;
        let mut spent: Vec<i32> = self.world.players.iter().map(|x| x.spent).collect();
        spent[p as usize] += n;
        self.window.retain(|w| w.0 + WORM_WINDOW > self.clock);
        self.window.push((self.clock, n));
        let sum: i32 = self.window.iter().map(|w| w.1).sum();
        let tear = sum > WORM_LIMIT;
        self.snaps.truncate(i + 1);
        self.log.retain(|t, _| *t <= to);
        self.world = self.snaps[i].clone();
        self.world.events.clear();
        self.scratch.dirty.iter_mut().for_each(Vec::clear);
        self.scratch.tops_age.clear();
        self.world.event(Event::Rewind { player: p, seconds: n });
        self.replay = Some(Replay { to, player: p, spent, tear, mind });
        self.epoch += 1;
        true
    }

    fn pauses_tick(&mut self) {
        let people = self.people();
        let mut rest = Vec::new();
        for (p, c) in core::mem::take(&mut self.pending) {
            match c.op {
                op::PAUSE => {
                    let alone = people <= 1;
                    let ok = self.world.players.get(p as usize).is_some_and(|x| x.alive)
                        && (alone || self.pauses[p as usize] < PAUSES);
                    if ok && !(alone && self.pause.is_some()) {
                        self.pauses[p as usize] += i32::from(!alone);
                        self.waiting.push(p);
                    }
                }
                op::RESUME => {
                    if let Some((q, _)) = self.pause {
                        self.agree |= 1 << p.min(7);
                        let others = self.world.players.iter().enumerate().all(|(i, x)| {
                            i as u8 == q || x.ai > 0 || !x.alive || self.agree >> i & 1 == 1
                        });
                        if p == q || others && people > 1 {
                            self.pause = None;
                        }
                    }
                }
                op::CHAT if self.pause.is_some() => self.world.apply(p, &c),
                _ if self.pause.is_some() => {}
                _ => rest.push((p, c)),
            }
        }
        self.pending = rest;
        if let Some((_, t)) = &mut self.pause
            && *t > 0
        {
            *t -= 1;
            if *t == 0 {
                self.pause = None;
            }
        }
        if self.pause.is_none() && !self.waiting.is_empty() {
            let p = self.waiting.remove(0);
            self.pause = Some((p, if people <= 1 { -1 } else { PAUSE_T }));
            self.agree = 0;
        }
    }
}

/// A number that depends on the whole state of a match, for comparing two runs.
pub fn digest(w: &World) -> u64 {
    let mut h = 0xCBF2_9CE4_8422_2325u64;
    let mut add = |v: i64| h = (h ^ v as u64).wrapping_mul(0x100_0000_01B3).rotate_left(23);
    add(i64::from(w.tick));
    add(i64::from(w.spring_acc) << 32 | i64::from(w.spring_at));
    add(w.rng as i64);
    for u in w.units.values() {
        for v in [u.id as i32, i32::from(u.owner), u.hp, u.cell as i32, i32::from(u.f), u.prog, u.t] {
            add(i64::from(v));
        }
    }
    for b in w.blds.values() {
        for v in [b.id as i32, i32::from(b.owner), b.hp, b.work, b.base, b.prog] {
            add(i64::from(v));
        }
    }
    for c in 0..w.grid.len() as u32 {
        let x = w.map.get(c);
        add(x.mat.iter().fold(0i64, |a, m| a << 4 | i64::from(*m)));
        add(i64::from(x.water) << 32 | i64::from(x.tree) << 16 | i64::from(x.fert));
    }
    for p in &w.players {
        p.stock.iter().for_each(|s| add(i64::from(*s)));
        add(p.tech as i64);
    }
    h
}
