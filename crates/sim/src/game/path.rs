//! Steps, routes and movement (§10.5).

use super::sight::Ray;
use super::tune::*;
use super::world::*;
use alloc::collections::BinaryHeap;
use alloc::vec::Vec;
use core::cmp::Reverse;

/// Working memory that is no part of the state.
#[derive(Default)]
pub struct Scratch {
    cost: Vec<u32>,
    from: Vec<u32>,
    stamp: Vec<u32>,
    run: u32,
    pub budget: usize,
    /// Units by square of 8 by 8 cells.
    pub near: Vec<Vec<u32>>,
    pub near_w: i32,
    /// Nodes on which units stand, with owner and unit, in ascending order.
    pub stand: Vec<(u32, u8, u32)>,
    /// The height of the ground of each cell, and the age of the part of the map from which each
    /// 64 of them come. A rewind clears the ages.
    pub tops: Vec<u8>,
    pub tops_age: Vec<u32>,
    /// The cells of the lines of sight, by their length (`sight.rs`).
    pub rays: Vec<Vec<Ray>>,
    /// Cells whose memory changed for each player since the last view.
    pub dirty: Vec<Vec<u32>>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Goal {
    Node(u32),
    /// A cell beside a structure.
    Beside(u32),
    /// A place from which a worker reaches a prism: cell and level index.
    Reach(u32, i32),
    /// Within a number of steps of a cell.
    Within(u32, i32),
    /// Beside a cell and under open sky: where a worker puts soil on a pile.
    Pile(u32),
    /// The nearest place with air (§7.6).
    Air,
}

impl Goal {
    fn key(self) -> u32 {
        match self {
            Goal::Node(n) => n,
            Goal::Beside(b) => 0x4000_0000 | b,
            Goal::Reach(c, l) => 0x8000_0000 | (c * 16 + (l + 1).clamp(0, 15) as u32),
            Goal::Pile(c) => 0x2000_0000 | c,
            Goal::Air => 0x3000_0000,
            Goal::Within(c, r) => 0xC000_0000 | (c * 32 + r.clamp(0, 31) as u32),
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Go {
    There,
    Going,
    No,
}

/// What decides the steps of a unit.
#[derive(Clone, Copy)]
pub struct Body {
    pub owner: u8,
    pub n: i32,
    pub kind: UK,
    pub ghost: bool,
    /// A disguised spy: the players that know it, and the tick until which all do. A cloaked spy
    /// opens no gate.
    pub known: u8,
    pub seen_until: u32,
}

impl Unit {
    pub fn body(&self) -> Body {
        let ghost = self.kind == UK::Mutant;
        let known = if self.cloak { u8::MAX } else { self.known };
        let seen_until = self.seen_until;
        Body { owner: self.owner, n: self.soldiers().max(1), kind: self.kind, ghost, known, seen_until }
    }
}

/// How a unit of `n` soldiers passes an opening of height `g` (§5.5): the factor of its time in
/// hundredths, or nothing if it is blocked.
pub fn squeeze(n: i32, g: i32) -> Option<i32> {
    let full = if g <= 1 { 1 } else { 3 * (g - 1) };
    match n - full {
        ..=0 => Some(100),
        1 => Some(272),
        2 => Some(739),
        _ => None,
    }
}

impl World {
    /// True if an automatic gate opens for the unit. It opens for a spy too that its owner takes
    /// for a worker (§12.2).
    pub fn opens_for(&self, b: &Building, u: &Body) -> bool {
        self.friends(b.owner, u.owner)
            || u.kind == UK::Spy
                && b.owner != NOBODY
                && u.owner != NOBODY
                && u.seen_until <= self.tick
                && u.known >> b.owner.min(7) & 1 == 0
    }

    pub fn can_open(&self, b: &Building, u: &Body) -> bool {
        b.open >= GATE_CLOSE_T || (b.mode == 2 && self.opens_for(b, u))
    }

    /// Every step from a node, with the progress that it needs.
    pub fn steps(&self, u: Body, at: u32, mut out: impl FnMut(u32, i32)) {
        let (c, f) = split(at);
        let here = self.map.get(c);
        let z = self.level_of(at);
        let on = self.on(c).filter(|b| b.done);
        let own_tower = f == ROOF
            && on.is_some_and(|b| b.kind == BK::Tower && self.friends(b.owner, u.owner));
        for q in self.grid.nbs(c) {
            let x = self.map.get(q);
            let b = self.on(q).filter(|b| b.done || b.work > 0);
            let t = x.top();
            let mut floor = |fl: i32| {
                let e = x.swim(fl);
                let dz = e - z;
                let climb = if own_tower && fl == t { (dz.abs() - 1).max(0) } else { 0 };
                if dz.abs() > 1 && !u.ghost && climb == 0 {
                    return;
                }
                let mut pct = 100;
                if let Some(b) = b
                    && b.base == fl
                {
                    let pass = match b.kind {
                        BK::Gate if b.done => {
                            if !self.can_open(b, &u) {
                                return;
                            }
                            squeeze(u.n, b.h)
                        }
                        BK::Sluice => Some(100),
                        _ => return,
                    };
                    match pass {
                        Some(p) => pct = p,
                        None => return,
                    }
                }
                if fl < t {
                    match squeeze(u.n, x.room(fl)) {
                        Some(p) => pct = pct.max(p),
                        None => return,
                    }
                } else if x.mat[LEVELS - 1] != OPEN {
                    return;
                }
                let mut need = STEP;
                if dz > 0 {
                    need = need * UP_DEN / UP_NUM;
                } else if dz < 0 {
                    need = need * 100 / DOWN_PCT;
                }
                if e > fl {
                    need /= 2;
                } else if fl == t && x.mud > 0 {
                    need *= 2;
                }
                if u.ghost {
                    need = STEP * 2;
                }
                if u.kind == UK::Carrier {
                    need = need * 100 / CARRIER_PCT;
                }
                out(node(q, fl as u8), need / 100 * pct + climb * STEP);
            };
            floor(t);
            // Floors in dug space below the surface.
            if (0..t).any(|l| x.mat[l as usize] == OPEN) {
                for fl in 0..t {
                    if x.floor(fl) {
                        floor(fl);
                    }
                }
            }
            if let Some(b) = b
                && b.done
                && b.kind.is_fort()
            {
                let dz = (b.top() - z).abs();
                let mine = b.kind == BK::Tower && self.friends(b.owner, u.owner);
                let enemy_tower = b.kind == BK::Tower && !mine;
                if !enemy_tower && dz <= 1 || mine || own_tower && !enemy_tower {
                    out(node(q, ROOF), STEP + (dz - 1).max(0) * STEP);
                }
            }
        }
        // Up and down inside the column of a stairway: none; a column has one floor per step.
        let _ = here;
    }

    pub fn at_goal(&self, g: Goal, n: u32) -> bool {
        let (c, f) = split(n);
        match g {
            Goal::Node(m) => m == n,
            Goal::Within(q, r) => self.grid.dist(c, q) <= r,
            Goal::Pile(q) => {
                let (x, y) = (self.map.get(c), self.map.get(q));
                self.grid.dist(c, q) <= 1 && x.sky(i32::from(f)) && (x.top() - y.top()).abs() <= 3
            }
            Goal::Air => !self.drowned(c, i32::from(f)),
            Goal::Beside(b) => self.blds.get(&b).is_some_and(|b| {
                let z = self.level_of(n);
                z >= b.base - 2
                    && z <= b.top() + 1
                    && !b.cells.contains(&c)
                    && b.cells.iter().any(|q| self.grid.dist(*q, c) == 1)
            }),
            Goal::Reach(q, li) => {
                let z = i32::from(f);
                if f == ROOF {
                    return false;
                }
                if q == c {
                    // The prism under the feet, or the one right above the head.
                    return z == li + 1 || z == li - 1;
                }
                let dz = li - z;
                self.grid.dist(q, c) == 1 && (-2..=1).contains(&dz) && {
                    // The face between the worker and the prism is open.
                    let x = self.map.get(c);
                    let y = self.map.get(q);
                    if dz >= 0 { !x.solid(li) } else { !y.solid(li + 1) }
                }
            }
        }
    }

    fn goal_cell(&self, g: Goal) -> u32 {
        match g {
            Goal::Node(n) => split(n).0,
            Goal::Beside(b) => self.blds.get(&b).map_or(0, |b| b.cell),
            Goal::Reach(c, _) | Goal::Within(c, _) | Goal::Pile(c) => c,
            Goal::Air => 0,
        }
    }

    /// A fast route; the nodes after the start, last first. The flag tells that the goal was
    /// not reached and the route ends at the nearest place found.
    pub fn route(&self, s: &mut Scratch, u: Body, from: u32, g: Goal, avoid: u32) -> Option<(Vec<u32>, bool)> {
        let n = self.grid.len() * 17;
        if s.stamp.len() != n {
            s.cost = alloc::vec![0; n];
            s.from = alloc::vec![0; n];
            s.stamp = alloc::vec![0; n];
            s.run = 0;
        }
        s.run += 1;
        let run = s.run;
        let to = self.goal_cell(g);
        let blind = g == Goal::Air;
        let est = |n: u32| if blind { 0 } else { self.grid.dist(n / 17, to) as u32 * 85 };
        let mut heap = BinaryHeap::new();
        s.cost[from as usize] = 0;
        s.from[from as usize] = from;
        s.stamp[from as usize] = run;
        heap.push(Reverse((est(from), from)));
        let mut best = (est(from), from);
        let mut seen = 0;
        let mut end = None;
        while let Some(Reverse((e, n))) = heap.pop() {
            let base = s.cost[n as usize];
            if e > base + est(n) {
                continue;
            }
            if self.at_goal(g, n) {
                end = Some(n);
                break;
            }
            if est(n) < best.0 {
                best = (est(n), n);
            }
            seen += 1;
            if seen > PATH_MAX {
                break;
            }
            self.steps(u, n, |m, need| {
                if m == avoid {
                    return;
                }
                let c = base + (need / 180) as u32;
                let i = m as usize;
                if s.stamp[i] != run || c < s.cost[i] {
                    s.stamp[i] = run;
                    s.cost[i] = c;
                    s.from[i] = n;
                    heap.push(Reverse((c + est(m), m)));
                }
            });
        }
        s.budget = s.budget.saturating_sub(seen);
        let part = end.is_none();
        let mut n = end.unwrap_or(best.1);
        if part && !matches!(g, Goal::Node(_)) {
            return None;
        }
        let mut path = Vec::new();
        while n != from {
            path.push(n);
            n = s.from[n as usize];
        }
        Some((path, part))
    }

    /// Moves a unit toward a goal by one tick.
    pub fn go(&mut self, s: &mut Scratch, id: u32, g: Goal) -> Go {
        let u = &self.units[&id];
        if u.next.is_some() {
            self.advance(s, id);
            return Go::Going;
        }
        let key = g.key();
        let here = u.node();
        if self.at_goal(g, here) {
            let u = self.units.get_mut(&id).unwrap();
            u.path.clear();
            u.path_to = 0;
            u.part = false;
            return Go::There;
        }
        if u.path_to == key && !u.path.is_empty() {
            self.advance(s, id);
            return Go::Going;
        }
        if u.path_to == key && u.part {
            return Go::There;
        }
        if u.wait > 0 {
            self.units.get_mut(&id).unwrap().wait -= 1;
            return if u_failed(&self.units[&id], key) { Go::No } else { Go::Going };
        }
        if s.budget == 0 {
            return Go::Going;
        }
        let r = self.route(s, u.body(), here, g, u32::MAX);
        let u = self.units.get_mut(&id).unwrap();
        u.path_to = key;
        match r {
            Some((p, part)) => {
                u.path = p;
                u.part = part;
                if !u.path.is_empty() {
                    self.advance(s, id);
                }
                Go::Going
            }
            None => {
                u.path.clear();
                u.path_to = !key;
                u.wait = 40;
                Go::No
            }
        }
    }

    /// Goes on with the present step, or starts the next one of the route.
    pub fn advance(&mut self, s: &mut Scratch, id: u32) {
        let u = &self.units[&id];
        let body = u.body();
        let here = u.node();
        if u.next.is_none() {
            let Some(&n) = u.path.last() else { return };
            if u.wait > 0 {
                self.units.get_mut(&id).unwrap().wait -= 1;
                return;
            }
            let mut need = 0;
            self.steps(body, here, |m, k| {
                if m == n {
                    need = k;
                }
            });
            if need == 0 {
                // The ground has changed: plan again.
                let u = self.units.get_mut(&id).unwrap();
                u.path.clear();
                u.part = false;
                u.path_to = 0;
                return;
            }
            let i = s.stand.partition_point(|x| x.0 < n);
            let foe = s.stand[i..]
                .iter()
                .take_while(|x| x.0 == n)
                .find(|x| x.2 != id && !self.friends(x.1, body.owner) && x.1 != NOBODY);
            if foe.is_some() && body.kind != UK::Spy && body.kind != UK::Mutant && body.kind != UK::Carrier {
                // An enemy stands there: look for a way around it, or wait.
                let to = self.units[&id].path.first().copied().unwrap_or(n);
                if n == to && self.units[&id].path_to == n {
                    // It stands on the goal itself: the unit stops beside it.
                    let u = self.units.get_mut(&id).unwrap();
                    u.path.clear();
                    u.part = true;
                    return;
                }
                let r = if s.budget > 0 { self.route(s, body, here, Goal::Node(to), n) } else { None };
                let u = self.units.get_mut(&id).unwrap();
                match r {
                    Some((p, false)) if !p.is_empty() => u.path = p,
                    _ => u.wait = TPS,
                }
                return;
            }
            let u = self.units.get_mut(&id).unwrap();
            u.path.pop();
            let (c, f) = split(n);
            u.next = Some((c, f));
            u.need = need;
            u.prog = 0;
        }
        let u = self.units.get_mut(&id).unwrap();
        u.prog += WALK;
        if u.prog >= u.need {
            if let Some((c, f)) = u.next.take() {
                u.cell = c;
                u.f = f;
                u.prog = 0;
                self.arrive(id);
                return;
            }
            u.prog = 0;
        }
    }

    /// The ground may have changed during the step: a unit that arrives inside soil stands on it,
    /// and one that arrives over a hole falls (§10.5).
    fn arrive(&mut self, id: u32) {
        let u = &self.units[&id];
        let (c, f) = (u.cell, u.f);
        let x = *self.map.get(c);
        let mut g = f;
        if f == ROOF {
            if self.map.get(c).bld == 0 {
                g = x.top() as u8;
            }
        } else {
            while g < LEVELS as u8 && x.solid(i32::from(g)) {
                g += 1;
            }
        }
        let hole = g != ROOF && !x.solid(i32::from(g) - 1);
        if g != f || hole {
            let u = self.units.get_mut(&id).unwrap();
            u.f = g;
            u.path.clear();
            u.path_to = 0;
        }
        if hole {
            self.lower_units(c);
        }
    }

    /// The nearest free place around a node, for a unit that stops where another one stands.
    pub fn free_spot(&self, s: &Scratch, u: Body, at: u32) -> Option<u32> {
        let mut seen: Vec<u32> = alloc::vec![at];
        let mut i = 0;
        while i < seen.len() && seen.len() < 220 {
            let n = seen[i];
            i += 1;
            if !s.stand.get(s.stand.partition_point(|x| x.0 < n)).is_some_and(|x| x.0 == n) && n != at {
                return Some(n);
            }
            self.steps(u, n, |m, _| {
                if !seen.contains(&m) {
                    seen.push(m);
                }
            });
        }
        None
    }
}

fn u_failed(u: &Unit, key: u32) -> bool {
    u.path_to == !key
}
