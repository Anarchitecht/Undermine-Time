//! The computer player. It gives ordinary commands and knows only what its player has seen.
//! This file holds the economy; `war` holds the army, `craft` walls, tunnels, gliders and spies,
//! and `talk` trade, alliances and rewinds.

mod craft;
mod talk;
mod war;

use super::cmd::{Command, op, order};
use super::tune::*;
use super::world::*;
use alloc::vec::Vec;

/// What a computer player keeps in mind (`Player::mind`). It changes these numbers with the act
/// `op::MIND`, so that they are part of the command log and come back with a rewind.
pub mod mind {
    /// Until this tick the army stays at home.
    pub const GUARD: usize = 0;
    /// Number of attack waves sent.
    pub const WAVES: usize = 1;
    /// Tick of the last raid, of the last scout and of the last offer of trade.
    pub const RAID: usize = 2;
    pub const SCOUT: usize = 3;
    pub const OFFER: usize = 4;
    /// Shape of the ring of walls, or 0 without one, and the tick of the last look at its place.
    pub const RING: usize = 5;
    /// Tick at which the city was last safe, and at which it last had a city center.
    pub const SAFE: usize = 6;
    pub const CENTER: usize = 7;
    /// Number of rewinds asked for.
    pub const REWINDS: usize = 8;
    /// Tunnel: entry node plus 1, exit node, and the tick at which the digging began.
    pub const TUNNEL: usize = 9;
    pub const EXIT: usize = 10;
    pub const DUG: usize = 11;
    pub const LOOK: usize = 12;
    /// Tick at which strength 1 last ordered a soldier.
    pub const TRAIN: usize = 13;
    pub const SLOTS: usize = 14;
}

/// One way to open a match. Every number is a difference from the steady plan or a minute.
#[derive(Clone, Copy, Debug)]
pub struct Plan {
    /// Workers more or fewer than usual.
    workers: i32,
    /// Barracks come before the mine, the market and the time tower.
    early: bool,
    /// Soldiers of the first wave.
    first: i32,
    /// Minute at which walls start; minute of the first tunnel and of the first launchpad.
    walls: i32,
    tunnel: i32,
    air: i32,
    /// Minutes between two raids.
    raid: i32,
}

/// Never.
const NO: i32 = 999;
pub const PLANS: [Plan; 5] = [
    // Steady: every part in turn.
    Plan { workers: 0, early: false, first: 12, walls: 16, tunnel: 24, air: 26, raid: 5 },
    // Early attack with few soldiers.
    Plan { workers: -4, early: true, first: 5, walls: 22, tunnel: NO, air: NO, raid: 3 },
    // Many workers first, then a large army.
    Plan { workers: 8, early: false, first: 24, walls: 13, tunnel: 26, air: 30, raid: 6 },
    // Walls, then tunnels and spies.
    Plan { workers: 0, early: false, first: 18, walls: 9, tunnel: 14, air: NO, raid: 6 },
    // Raids from the air.
    Plan { workers: 0, early: false, first: 14, walls: 18, tunnel: NO, air: 11, raid: 4 },
];

/// The plan of a player: it depends on the map and the seat only.
pub fn plan_of(w: &World, p: u8) -> usize {
    let x = &w.players[p as usize];
    let k = w.lodes.iter().take(4).fold(x.entry, |a, l| a.wrapping_mul(31).wrapping_add(l.0));
    let k = (k ^ k >> 7).wrapping_add(u32::from(p) * 3);
    match x.ai {
        0 | 1 => 0,
        // Strength 2 leaves out the early attack.
        2 => [0, 2, 3, 4][k as usize % 4],
        _ => k as usize % PLANS.len(),
    }
}

fn cmd(op: u8, a: Vec<i32>) -> Command {
    Command { op, a, ..Command::default() }
}

struct Mind<'a> {
    w: &'a World,
    p: u8,
    out: Vec<Command>,
    stock: [i32; 5],
    ai: u8,
    plan: Plan,
    minute: i32,
    /// Number of players still in the match.
    alive: i32,
}

/// The commands of a computer player for the present second.
pub fn think(w: &World, p: u8) -> Vec<Command> {
    let x = &w.players[p as usize];
    let mut m = Mind {
        w,
        p,
        out: Vec::new(),
        stock: x.stock,
        ai: x.ai,
        plan: PLANS[plan_of(w, p)],
        minute: w.tick as i32 / (60 * TPS),
        alive: w.players.iter().filter(|x| x.alive).count() as i32,
    };
    m.run();
    m.out
}

impl Mind<'_> {
    fn say(&mut self, op: u8, a: Vec<i32>) {
        self.out.push(cmd(op, a));
    }
    fn keep(&mut self, slot: usize, v: i32) {
        self.say(op::MIND, alloc::vec![slot as i32, v]);
    }
    fn kept(&self, slot: usize) -> i32 {
        self.w.players[self.p as usize].mind[slot]
    }
    /// True if at least so many seconds have passed since the tick in a slot; 0 counts as never.
    fn since(&self, slot: usize, secs: i32) -> bool {
        self.kept(slot) == 0 || self.w.tick as i32 - self.kept(slot) >= secs * TPS
    }
    /// Orders units; the numbers are kind, flags, first and second argument.
    fn order(&mut self, k: i32, a: i32, b: i32, us: &[&Unit]) {
        if !us.is_empty() {
            let mut v = alloc::vec![k, 0, a, b];
            v.extend(us.iter().map(|u| u.id as i32));
            self.say(op::ORDER, v);
        }
    }
    fn count(&self, k: BK) -> usize {
        self.w.blds.values().filter(|b| b.owner == self.p && b.kind == k).count()
    }
    fn done(&self, k: BK) -> Option<&Building> {
        self.w.blds.values().find(|b| b.owner == self.p && b.kind == k && b.done)
    }
    fn has(&self, t: Tech) -> bool {
        self.w.has(self.p, t)
    }
    fn afford(&mut self, c: &Cost, spare: i32) -> bool {
        let ok = (0..4).all(|i| c[i] == 0 || self.stock[i] >= c[i] + spare);
        if ok {
            for i in 0..4 {
                self.stock[i] -= c[i];
            }
        }
        ok
    }

    fn run(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let flying = w.units.values().find(|u| u.owner == p && u.fly.is_some());
        if let Some(u) = flying
            && !me.landed
        {
            self.fly(u);
            return;
        }
        // Strength 1 decides something only every few seconds, as a person who learns the game does.
        if me.ai == 1 && !(w.tick / TPS as u32).is_multiple_of(AI_SLOW) {
            return;
        }
        if me.ai >= 2 && self.rewind() || self.give_up() {
            return;
        }
        let home = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.kind == BK::Center)
            .min_by_key(|b| b.id)
            .or_else(|| w.blds.values().find(|b| b.owner == p));
        let Some(home) = home else {
            if let Some(u) = w.units.values().find(|u| u.owner == p) {
                self.place(BK::Center, u.cell, 0, 14, 1);
            }
            return;
        };
        let at = home.cell;
        if self.count(BK::Center) == 0 {
            self.place(BK::Center, at, 1, 20, 1);
        }
        // Few workers gather only what the next steps cost.
        let n = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let off = match n {
            0..=6 => 0b111_0000,
            7..=10 => 0b110_0000,
            _ if !self.has(Tech::Ranged) => 0b100_0000,
            _ => 0,
        };
        if me.off != off {
            self.out.push(cmd(op::OFF, alloc::vec![i32::from(off)]));
        }
        self.produce();
        self.research();
        self.build(at);
        self.army(at);
        self.claim_ruins();
        self.trade();
        self.widen(at);
        if me.ai >= 2 {
            self.man_sites();
            self.spies(at);
            self.walls(at);
            self.tunnel(at);
            self.air(at);
            self.scout(at);
            self.talk();
        }
    }

    /// Swaps what lies unused in the stores for what is missing (§8.8).
    fn trade(&mut self) {
        let pause = if self.ai >= 2 { 60 } else { 200 };
        if self.done(BK::Market).is_none() || self.w.tick % pause >= 20 {
            return;
        }
        let s = &self.w.players[self.p as usize].stock;
        let (Some(low), Some(high)) =
            ((0..4).min_by_key(|i| (s[*i], *i)), (0..4).max_by_key(|i| (s[*i], *i)))
        else {
            return;
        };
        // Without workers and without the food for one, everything else waits for food.
        let (w, p) = (self.w, self.p);
        if s[FOOD] < WORKER_FOOD && !w.units.values().any(|u| u.owner == p && u.kind == UK::Worker) {
            if let Some(i) = (1..4).max_by_key(|i| (s[*i], *i)).filter(|i| s[*i] > 0) {
                self.say(op::SWAP, alloc::vec![i as i32, 100, FOOD as i32]);
            }
            return;
        }
        let (few, many, n) = if self.ai >= 2 { (200, 400, 100) } else { (150, 500, 150) };
        if s[low] < few && s[high] > many {
            self.say(op::SWAP, alloc::vec![high as i32, n, low as i32]);
        }
    }

    /// Looks for a missing resource, and builds a store beside a source that lies far away.
    fn widen(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if self.done(BK::Center).is_none() || w.tick % 100 >= 20 {
            return;
        }
        let known = |c: u32| me.mem.get(c).known >> 15 & 1 == 1;
        for (mat, res, k) in
            [(STONE, ROCK, BK::Quarry), (ORE, METAL, BK::Mine), (CRYSTAL, CRYSTALS, BK::Center)]
        {
            let low = if res == CRYSTALS { 60 } else { 150 };
            if me.stock[res] >= low || (res != ROCK && self.count(BK::Combining) == 0) {
                continue;
            }
            // Is there still something to take within reach of a store?
            let near = |c: u32| {
                w.blds.values().any(|b| {
                    b.owner == p && (b.kind == k || b.kind == BK::Center) && w.grid.dist(b.cell, c) <= 24
                })
            };
            let left = |c: u32| {
                w.grid.disc(c, 3).iter().any(|q| {
                    let x = w.map.get(*q);
                    x.bld == 0 && (3..x.top()).any(|l| x.kind(l) == mat)
                })
            };
            let here = w.lodes.iter().any(|l| l.1 == mat && known(l.0) && near(l.0) && left(l.0));
            if here {
                continue;
            }
            let far = w
                .lodes
                .iter()
                .filter(|l| l.1 == mat && known(l.0) && left(l.0) && !near(l.0))
                .filter(|l| w.zone[l.0 as usize] == NOBODY)
                .min_by_key(|l| (w.grid.dist(l.0, at), l.0));
            let open = w.blds.values().any(|b| b.owner == p && b.pending() && b.kind == k);
            if let Some(l) = far
                && w.grid.dist(l.0, at) < 60
                && tech_of(k).is_none_or(|t| self.has(t))
            {
                if open {
                    continue;
                }
                if self.afford(&k.data().0, 0) {
                    self.place(k, l.0, 6, 14, 1);
                    continue;
                }
            }
            // Without the means for a store beside it, some workers carry it the long way.
            if let Some(l) = far
                && me.stock[res] < 20
                && res != CRYSTALS
            {
                let walks = |u: &&Unit| matches!(u.order, Order::Work(Work::Gather { res: r, .. }) if r as usize == res);
                let mine = |u: &&Unit| u.owner == p && u.kind == UK::Worker;
                if w.units.values().filter(mine).filter(walks).count() < 3 {
                    let go: Vec<&Unit> = w
                        .units
                        .values()
                        .filter(mine)
                        .filter(|u| u.carry.is_none() && matches!(u.order, Order::None | Order::Work(Work::Gather { .. })))
                        .take(4)
                        .collect();
                    self.order(order::GATHER, l.0 as i32, -1, &go);
                }
            }
            let scout = w
                .units
                .values()
                .filter(|u| u.owner == p && u.kind == UK::Worker)
                .find(|u| matches!(u.order, Order::Move(_)));
            let idle = w.units.values().find(|u| {
                u.owner == p && u.kind == UK::Worker && matches!(u.order, Order::None | Order::Work(Work::Gather { .. }))
            });
            if let (None, Some(u)) = (scout, idle) {
                let n = w.grid.len() as u32;
                let to = (0..n / 23)
                    .map(|i| i * 23)
                    .filter(|c| !known(*c) && !w.grid.is_edge(*c))
                    .min_by_key(|c| (w.grid.dist(*c, u.cell), *c));
                if let Some(c) = to {
                    self.out.push(cmd(
                        op::ORDER,
                        alloc::vec![order::MOVE, 0, w.surface(c) as i32, 0, u.id as i32],
                    ));
                }
                return;
            }
        }
    }

    fn fly(&mut self, u: &Unit) {
        let w = self.w;
        let c = u.cell;
        let (x, y) = w.grid.xy(c);
        let m = 11;
        let inside = x >= m && y >= m && x < w.grid.w - m && y < w.grid.h - m;
        // A flight along the edge turns into the map.
        let head = u.fly.map_or(0, |f| f.heading);
        let turn = match head % 2 {
            0 if y < m => Some(1),
            0 if y >= w.grid.h - m => Some(3),
            1 if x < m => Some(0),
            1 if x >= w.grid.w - m => Some(2),
            _ => None,
        };
        if let Some(to) = turn {
            self.out.push(cmd(op::STEER, alloc::vec![u.id as i32, to]));
        }
        let t = w.map.get(c).top();
        let flat = |r: i32| {
            w.grid.disc(c, r).iter().all(|q| {
                let z = w.map.get(*q);
                z.top() == t && !z.wet(t) && z.bld == 0
            })
        };
        let low = u.fly.is_some_and(|f| f.alt < ZERO + 9);
        // Food near the site feeds the first workers.
        let food = w
            .grid
            .disc(c, 13)
            .iter()
            .filter(|q| w.players[self.p as usize].mem.get(**q).column.forage > 0)
            .count();
        if inside && flat(4) && food > 0 || low && flat(1) {
            self.out.push(cmd(op::LAND, alloc::vec![u.id as i32]));
        }
    }

    /// Calls workers from gathering to sites that are paid or can be paid. Without a call a site
    /// waits until a worker has nothing to do.
    fn man_sites(&mut self) {
        let (w, p) = (self.w, self.p);
        let crew = |b: u32| w.units.values().filter(|u| u.order == Order::Work(Work::Build(b))).count();
        let all = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        // Workers who wait at a site that cannot be paid go back to other work.
        let waits = |u: &&Unit| {
            matches!(u.order, Order::Work(Work::Build(b))
                if w.blds.get(&b).is_some_and(|b| b.pending() && !b.paid && !w.can_pay(p, &w.site_cost(b))))
        };
        let back: Vec<&Unit> = w.units.values().filter(|u| u.owner == p && u.assigned).filter(waits).collect();
        self.order(order::RELEASE, 0, 0, &back);
        let mut left = w.players[p as usize].stock;
        let sites: Vec<(u32, u32, bool)> = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.pending())
            .filter(|b| {
                let c = w.site_cost(b);
                let ok = b.paid || (0..4).all(|i| left[i] >= c[i]);
                if ok && !b.paid {
                    (0..4).for_each(|i| left[i] -= c[i]);
                }
                ok
            })
            .filter(|b| w.bad.get(&(b.cell, 100)).is_none_or(|t| *t <= w.tick))
            .map(|b| (b.id, b.cell, b.kind == BK::Wall))
            .collect();
        // At most a third of all workers builds.
        let mut free = (all / 3).saturating_sub(sites.iter().map(|s| crew(s.0)).sum());
        let mut called: Vec<i32> = Vec::new();
        for (b, c, wall) in sites {
            let want = if wall { 1 } else { 3 };
            let have = crew(b);
            if have >= want || free == 0 {
                continue;
            }
            let mut go = self.hands(c, called.len() + want - have);
            go.retain(|u| !called.contains(u));
            go.truncate((want - have).min(free));
            if go.is_empty() {
                continue;
            }
            free -= go.len();
            called.extend(&go);
            let mut a = alloc::vec![order::BUILD, 0, b as i32, 0];
            a.extend(go);
            self.say(op::ORDER, a);
        }
    }

    /// The nearest workers that gather and carry nothing, at most `n`.
    fn hands(&self, at: u32, n: usize) -> Vec<i32> {
        let (w, p) = (self.w, self.p);
        let mut v: Vec<(i32, i32)> = w
            .units
            .values()
            .filter(|u| u.owner == p && u.kind == UK::Worker && u.carry.is_none() && u.inside == 0)
            .filter(|u| matches!(u.order, Order::None | Order::Work(Work::Gather { .. })))
            .map(|u| (w.grid.dist(u.cell, at), u.id as i32))
            .filter(|u| u.0 <= REACH)
            .collect();
        v.sort_unstable();
        v.into_iter().take(n).map(|u| u.1).collect()
    }

    /// Places a building at the nearest fitting place around a cell.
    fn place(&mut self, k: BK, at: u32, lo: i32, hi: i32, h: i32) -> bool {
        let w = self.w;
        // No building stands in the way of the planned walls.
        let home = w.blds.values().find(|b| b.owner == self.p && b.kind == BK::Center).map_or(at, |b| b.cell);
        let walls: Vec<u32> = match self.kept(mind::RING) {
            0 => Vec::new(),
            s => self.ring(home, s).into_iter().flatten().flatten().collect(),
        };
        for d in lo..=hi {
            let mut ring = Vec::new();
            w.grid.ring(at, d, &mut ring);
            let n = ring.len();
            for i in 0..n {
                let c = ring[(i + self.p as usize * 5 + w.tick as usize / 20) % n];
                if w.check_place(self.p, k, c, 0, None).is_err() {
                    continue;
                }
                // A free way of one cell stays open around every building, and sources stay free.
                let clear = w.grid.disc(c, 2).iter().all(|q| {
                    let x = w.map.get(*q);
                    x.bld == 0 && x.forage == 0 && (x.top() == 0 || x.kind(x.top() - 1) < STONE)
                });
                let lode = w.lodes.iter().any(|l| {
                    w.grid.dist(l.0, c) < 6 && w.players[self.p as usize].mem.get(l.0).known >> 15 & 1 == 1
                });
                let trees = w.grid.disc(c, 1).iter().filter(|q| w.map.get(**q).tree > 0).count();
                let line = !walls.is_empty() && w.grid.disc(c, 1).iter().any(|q| walls.contains(q));
                if clear && trees == 0 && !line && (!lode || k == BK::TimeTower) {
                    self.say(op::PLACE, alloc::vec![k as i32, c as i32, 0, -1, h]);
                    return true;
                }
            }
        }
        false
    }

    fn produce(&mut self) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        let workers = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count() as i32;
        let want = if me.ai >= 2 { 14 + i32::from(me.ai) * 8 + self.plan.workers } else { AI_EASY_WORKERS };
        // Soldiers who wait for a merge cost housing and do not fight: the food goes to the merge.
        let mut waiting = [0i32; 3];
        for b in w.blds.values().filter(|b| b.owner == p && b.kind == BK::Combining) {
            (0..3).for_each(|i| waiting[i] += b.held[i]);
        }
        // Single soldiers outside, who merge in the field.
        let mut ones = [0i32; 3];
        for u in w.units.values().filter(|u| u.owner == p && u.kind == UK::Soldier && u.soldiers() == 1) {
            (0..3).for_each(|i| ones[i] += i32::from(u.n[i]));
        }
        let centers = self.count(BK::Combining).max(1) as i32;
        let mix = self.wanted();
        // A type that the next units do not need waits with fewer soldiers.
        let most = |t: usize| if mix[t] == 0 { 1 } else { AI_WAITING };
        // Strength 1 goes on training when a raid has killed many of its few workers.
        let first = match me.ai {
            0 | 1 => 6,
            _ if self.plan.early && me.ai >= 3 => 9,
            _ => 12,
        };
        // Strength 1 stops at a number of soldiers that a new player can meet.
        // One that falls is replaced slowly.
        let mut room = if me.ai >= 2 {
            i32::MAX
        } else if self.since(mind::TRAIN, AI_EASY_TRAIN) {
            (easy_army(self.minute) - self.soldiers()).min(1)
        } else {
            0
        };
        let foes = self.seen_foes(AI_RECALL);
        // Research that waits for food comes before soldiers, unless enemies are near.
        let next = me.research_queue.first().map_or(0, |t| TECHS[*t as usize].1[FOOD]);
        let calm = self.kept(mind::SAFE) + 20 * TPS >= w.tick as i32;
        let save = if me.ai >= 2 && calm && next > 0 { next + SOLDIER_FOOD } else { 0 };
        for b in w.blds.values().filter(|b| b.owner == p && b.works()) {
            match b.kind {
                BK::Center if b.queue.is_empty() && workers < want && me.pop < me.cap => {
                    self.out.push(cmd(op::PRODUCE, alloc::vec![b.id as i32, 0, 0, 0, 0, 1]));
                }
                BK::MeleeB | BK::MagicB | BK::RangedB => {
                    let t = b.kind.barracks().unwrap_or(0);
                    // Only the combining center makes units of all three types (§10.8), so every
                    // barracks feeds it, except in the first minutes of an early attack.
                    let feed = if me.ai >= 2 {
                        !(self.plan.early && self.minute < AI_SMALL)
                    } else {
                        self.minute >= AI_PEACE
                    };
                    if b.feed != feed {
                        self.say(op::FEED, alloc::vec![b.id as i32, i32::from(feed)]);
                    }
                    let full = if feed && b.tube != 0 { waiting[t] >= most(t) * centers } else { ones[t] >= most(t) * 2 };
                    if b.queue.is_empty() && workers >= first && me.pop < me.cap && !full && me.stock[FOOD] >= save && room > 0 {
                        room -= 1;
                        if me.ai < 2 {
                            self.keep(mind::TRAIN, w.tick as i32);
                        }
                        self.say(op::PRODUCE, alloc::vec![b.id as i32, 1, 0, 0, 0, 1]);
                    }
                }
                BK::Combining if !b.queue.iter().any(|q| matches!(q, Prod::Forge(_))) => {
                    let h = b.held;
                    let sets = h.iter().copied().min().unwrap_or(0);
                    let sum: i32 = h.iter().sum();
                    let n = if me.ai < 2 {
                        // Strength 1 makes only pairs, of two types if it can.
                        pair(h)
                    } else if sum >= 6 && self.minute >= AI_SMALL {
                        self.answer(h, 6, &foes, false)
                    } else if sets >= 2 {
                        Some([2, 2, 2])
                    } else if sets >= 1 && (me.ai < 3 || self.minute < AI_SMALL) {
                        Some([1, 1, 1])
                    } else if sum >= 4 && self.minute < AI_SMALL {
                        // One type is missing: use what is there.
                        Some(core::array::from_fn(|i| h[i].min(3) as u8))
                    } else {
                        None
                    };
                    if let Some(n) = n {
                        let n = n.map(i32::from);
                        self.say(op::PRODUCE, alloc::vec![b.id as i32, 3, n[0], n[1], n[2], 1]);
                    }
                }
                _ => {}
            }
        }
    }

    /// All soldiers of the player: outside, in structures, and in training.
    fn soldiers(&self) -> i32 {
        let (w, p) = (self.w, self.p);
        let men: i32 =
            w.units.values().filter(|u| u.owner == p && u.kind == UK::Soldier).map(|u| u.soldiers()).sum();
        let more = |b: &Building| {
            let queue = b.queue.iter().map(|q| match q {
                Prod::Forge(n) => n.iter().map(|x| i32::from(*x)).sum(),
                _ => 1,
            });
            let men = if b.kind.barracks().is_some() || b.kind == BK::Combining { queue.sum() } else { 0 };
            men + b.held.iter().sum::<i32>()
        };
        men + w.blds.values().filter(|b| b.owner == p).map(more).sum::<i32>()
    }

    fn research(&mut self) {
        // Barracks first, or towers and stores first.
        const EARLY: &[Tech] = &[Tech::Combining, Tech::Granary, Tech::Standard, Tech::Melee, Tech::Tower, Tech::Ranged, Tech::Magic];
        const FORTS: &[Tech] = &[
            Tech::Combining,
            Tech::Granary,
            Tech::Standard,
            Tech::Mill,
            Tech::Quarry,
            Tech::Tower,
            Tech::Wall,
            Tech::Gate,
        ];
        const PLAN: &[Tech] = &[
            Tech::Combining,
            Tech::Granary,
            Tech::Standard,
            Tech::Mill,
            Tech::Quarry,
            Tech::Tower,
            Tech::Melee,
            Tech::Magic,
            Tech::Ranged,
            Tech::Mine,
            Tech::Market,
            Tech::Intensive,
            Tech::Planting,
            Tech::TimeTower,
            Tech::ImprovedSeed,
            Tech::Wall,
            Tech::Gate,
            Tech::FasterMining,
            Tech::Fertilization,
            Tech::Intelligence,
            Tech::Hospital,
            Tech::Launchpad,
        ];
        let me = &self.w.players[self.p as usize];
        if !me.research_queue.is_empty() {
            return;
        }
        let first = match me.ai {
            0 | 1 => &[],
            _ if self.plan.early => EARLY,
            _ if self.plan.walls < 10 => FORTS,
            _ => &[],
        };
        // The launchpad comes earlier in the plan that needs it, and not at all in some.
        let soon = self.plan.air < 15 && self.has(Tech::Mine) && self.has(Tech::Tower);
        let air: &[Tech] = if me.ai >= 2 && soon { &[Tech::Launchpad] } else { &[] };
        let next = first.iter().chain(air).chain(PLAN).find(|t| {
            (**t != Tech::Intensive || me.ai >= 3)
                && (**t != Tech::Launchpad || me.ai >= 2 && self.plan.air < NO)
                && !self.has(**t)
                && !me.research.iter().any(|r| r.0 == **t as u8)
        });
        if let Some(t) = next {
            self.say(op::RESEARCH, alloc::vec![*t as i32]);
        }
    }

    fn build(&mut self, at: u32) {
        let (w, p) = (self.w, self.p);
        let me = &w.players[p as usize];
        if self.done(BK::Center).is_none() {
            return;
        }
        // Farms as large as the workers allow: one worker farms 7 cells.
        let hands = w.units.values().filter(|u| u.owner == p && u.kind == UK::Worker).count();
        let hungry = me.stock[FOOD] < 400;
        let fields = if hands >= 22 && hungry { 49 } else { 28 };
        // Double yield outweighs the faster wear of the land for the first 69 minutes.
        let method = if me.ai >= 3 && self.has(Tech::Intensive) { Method::Intensive } else { Method::Standard };
        let farms = w
            .blds
            .values()
            .filter(|b| b.owner == p && b.kind == BK::Granary && b.done && (b.farm_want < fields || b.method != method))
            .map(|b| b.id)
            .next();
        if let Some(g) = farms
            && self.has(Tech::Standard)
        {
            self.out.push(cmd(op::FARM, alloc::vec![g as i32, fields, method as i32]));
        }
        // A rich city builds more at a time.
        let rich = me.ai >= 2 && (0..4).all(|i| me.stock[i] >= if i == 0 { 300 } else { 500 });
        let open = w.blds.values().filter(|b| b.owner == p && b.pending() && b.kind != BK::Wall).count();
        if open >= if rich { 1 + me.ai as usize } else { 2 } {
            return;
        }
        let one = |k: BK| (k, 1usize);
        let mut plan = alloc::vec![one(BK::Combining), one(BK::Granary), one(BK::Mill), one(BK::Quarry)];
        // A city that starts again after a defeat needs food before all else.
        if me.stock[FOOD] < 50 {
            plan.swap(0, 1);
        }
        // Housing: a tower whenever the population comes near the cap.
        // Low towers house people at less cost, and are up sooner.
        let tower_h = if me.ai >= 2 && me.cap < 45 { 3 } else if me.ai >= 2 { 4 + i32::from(me.ai) } else { AI_EASY_TOWER };
        let most = if me.ai >= 2 {
            (60 + 40 * i32::from(me.ai)).min(AI_PEOPLE / w.players.len() as i32)
        } else {
            AI_EASY_PEOPLE
        };
        let spare = if rich { 14 } else { 4 };
        if self.has(Tech::Tower) && me.pop + spare >= me.cap && me.cap < most {
            let c = tower_cost(tower_h);
            if self.afford(&c, 0) {
                self.place(BK::Tower, at, 6, 16, tower_h);
            }
            return;
        }
        if me.stock[CRYSTALS] >= TIME_TOWER_CRYSTALS && self.has(Tech::TimeTower) && self.count(BK::TimeTower) == 0 {
            if self.afford(&BK::TimeTower.data().0, 0) {
                self.place(BK::TimeTower, at, 4, 14, 1);
            }
            return;
        }
        if me.ai >= 2 && self.plan.early {
            // Barracks first; the stores follow.
            plan = alloc::vec![one(BK::Combining), one(BK::Granary), one(BK::MeleeB), one(BK::RangedB)];
            plan.extend([one(BK::Mill), one(BK::MagicB), one(BK::Quarry)]);
            if me.stock[FOOD] < 50 {
                plan.swap(0, 1);
            }
        }
        plan.extend([one(BK::MeleeB), one(BK::MagicB), one(BK::RangedB), one(BK::Mine)]);
        plan.push((BK::Granary, 2));
        plan.push(one(BK::Market));
        if me.ai >= 2 {
            plan.extend([(BK::MeleeB, 2), (BK::MagicB, 2), (BK::RangedB, 2), (BK::Granary, 3), one(BK::Hospital)]);
        }
        // Barracks that wait for food do nothing: farms come first.
        if me.ai >= 2 && hands >= 22 && me.stock[FOOD] < 200 {
            plan.insert(0, (BK::Granary, 2 + me.ai as usize));
        }
        if rich {
            let n = me.ai as usize + 1;
            // One combining center forges 6 soldiers a minute; a rich city needs more of them, each
            // with its own barracks.
            plan.push((BK::Combining, me.ai as usize));
            plan.extend([(BK::MeleeB, n), (BK::MagicB, n), (BK::RangedB, n), (BK::Granary, 4)]);
        }
        // The combining center becomes a university, which trains spies (§12).
        let ready = self.count(BK::MagicB) > 0 && self.count(BK::RangedB) > 0 && self.count(BK::Market) > 0;
        if me.ai >= 2
            && ready
            && !w.blds.values().any(|b| b.owner == p && (b.uni || b.kind == BK::Combining && b.up != 0))
            && let Some(b) = self.done(BK::Combining)
        {
            let id = b.id as i32;
            if self.afford(&BK::University.data().0, 0) {
                self.out.push(cmd(op::UPGRADE, alloc::vec![id]));
            }
            return;
        }
        for (k, n) in plan {
            if self.count(k) >= n {
                continue;
            }
            if !tech_of(k).is_none_or(|t| self.has(t)) {
                continue;
            }
            if self.afford(&k.data().0, 0) {
                let near = match k.barracks() {
                    // Beside the combining center that the fewest barracks feed.
                    Some(_) => w
                        .blds
                        .values()
                        .filter(|b| b.owner == p && b.kind == BK::Combining && b.done)
                        .min_by_key(|c| {
                            let near = |b: &&Building| b.kind == k && w.grid.dist(b.cell, c.cell) <= TUBE_MAX;
                            (w.blds.values().filter(near).count(), c.id)
                        })
                        .map_or(at, |b| b.cell),
                    None => at,
                };
                let hi = if k.barracks().is_some() { TUBE_MAX } else { 14 };
                if !self.place(k, near, 3, hi, 1) && !self.place(k, at, 4, 20, 1) {
                    // There is no room for it: the next item of the plan has its turn.
                    continue;
                }
            }
            return;
        }
    }

    /// Builds a time tower on the ruins of an enemy's time tower (§5.8).
    fn claim_ruins(&mut self) {
        let (w, p) = (self.w, self.p);
        for r in w.ruins.values() {
            let foe = r.time_tower.is_some_and(|q| q != p);
            let c = r.cells[0];
            let seen = w.players[p as usize].vis[c as usize] != 0;
            if !foe || !seen {
                continue;
            }
            if w.check_place(p, BK::TimeTower, c, 0, None).is_ok() && self.afford(&BK::TimeTower.data().0, 0) {
                self.out.push(cmd(op::PLACE, alloc::vec![BK::TimeTower as i32, c as i32, 0, -1, 1]));
                return;
            }
        }
    }
}

/// Most soldiers of strength 1 in a minute of the match.
pub fn easy_army(minute: i32) -> i32 {
    let t = AI_EASY_ARMY;
    if minute < t[0].0 {
        return 0;
    }
    for x in t.windows(2) {
        let ((a, n), (b, m)) = (x[0], x[1]);
        if minute < b {
            return n + (m - n) * (minute - a) / (b - a);
        }
    }
    t[t.len() - 1].1
}

/// Two of the soldiers that wait in a combining center, of different types if possible.
fn pair(mut held: [i32; 3]) -> Option<[u8; 3]> {
    let mut n = [0; 3];
    for _ in 0..2 {
        let t = (0..3).filter(|t| held[*t] > 0).max_by_key(|t| (n[*t] == 0, held[*t]))?;
        held[t] -= 1;
        n[t] += 1;
    }
    Some(n)
}
