//! Commands of players (§18.10). A command is a number that states the act, a list of whole
//! numbers and a text; a command that does not fit the state of the match does nothing.

use super::base::site_need;
use super::tune::*;
use super::work::SURFACE;
use super::world::*;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::string::String;
use alloc::vec::Vec;

#[derive(Clone, Debug, PartialEq, Eq, Default)]
pub struct Command {
    pub op: u8,
    pub a: Vec<i32>,
    pub text: String,
}

/// The acts, in the order of their numbers.
pub mod op {
    pub const ORDER: u8 = 0;
    pub const PLACE: u8 = 1;
    pub const WALL: u8 = 2;
    pub const RAISE: u8 = 3;
    pub const DEMOLISH: u8 = 4;
    pub const PRODUCE: u8 = 5;
    pub const UNQUEUE: u8 = 6;
    pub const RALLY: u8 = 7;
    pub const RESEARCH: u8 = 8;
    pub const UNRESEARCH: u8 = 9;
    pub const GATE: u8 = 10;
    pub const FARM: u8 = 11;
    pub const JOB: u8 = 12;
    pub const UNJOB: u8 = 13;
    pub const MERGE: u8 = 14;
    pub const SPLIT: u8 = 15;
    pub const CHARGE: u8 = 16;
    pub const STASIS: u8 = 17;
    pub const FLAG: u8 = 18;
    pub const LAUNCH: u8 = 19;
    pub const STEER: u8 = 20;
    pub const LAND: u8 = 21;
    pub const GLIDER: u8 = 22;
    pub const UPGRADE: u8 = 23;
    pub const PUMP: u8 = 24;
    pub const SWAP: u8 = 25;
    pub const OFFER: u8 = 26;
    pub const ACCEPT: u8 = 27;
    pub const REFUSE: u8 = 28;
    pub const STANCE: u8 = 29;
    pub const PRIORITY: u8 = 30;
    pub const OFF: u8 = 31;
    pub const SURRENDER: u8 = 32;
    pub const CHAT: u8 = 33;
    pub const REWIND: u8 = 34;
    pub const PAUSE: u8 = 35;
    pub const RESUME: u8 = 36;
    pub const BLACK: u8 = 37;
    pub const MODE: u8 = 38;
    pub const FEED: u8 = 39;
    /// The computer plays the seat (strength 2 or 3), or the person does again (0).
    pub const AUTO: u8 = 40;
    /// The prepared start of a practice match (`practice.rs`).
    pub const PREPARE: u8 = 100;
    /// Sends one worker to the kind of work at the top of the priority list (§9.4).
    pub const SWITCH: u8 = 41;
    /// Regroups units into the best answer to the counted enemy units (§10.8).
    pub const REGROUP: u8 = 42;
    /// A computer player keeps a number in mind: slot and value.
    pub const MIND: u8 = 43;
}

/// The orders of the act `ORDER`.
pub mod order {
    pub const STOP: i32 = 0;
    pub const MOVE: i32 = 1;
    pub const SWEEP: i32 = 2;
    pub const PATROL: i32 = 3;
    pub const ATTACK_UNIT: i32 = 4;
    pub const ATTACK_BLD: i32 = 5;
    pub const HOLD: i32 = 6;
    pub const ENTER: i32 = 7;
    pub const GATHER: i32 = 8;
    pub const BUILD: i32 = 9;
    pub const REPAIR: i32 = 10;
    pub const RECYCLE: i32 = 11;
    pub const BURN: i32 = 12;
    pub const CRANK: i32 = 13;
    pub const RUIN: i32 = 14;
    pub const PICK: i32 = 15;
    pub const CROSS: i32 = 16;
    pub const CONVERT_UNIT: i32 = 17;
    pub const CONVERT_BLD: i32 = 18;
    pub const HEAL: i32 = 19;
    pub const INSPECT: i32 = 20;
    pub const PHASE: i32 = 21;
    pub const JOIN: i32 = 22;
    pub const TOGGLE: i32 = 23;
    pub const LEAVE: i32 = 24;
    pub const FARM: i32 = 25;
    pub const JOB: i32 = 26;
    pub const RELEASE: i32 = 27;
    pub const DRY: i32 = 28;
    /// Rebuild the breach at a cell.
    pub const REBUILD: i32 = 29;
}

impl World {
    /// The units of a list that the player may order.
    fn mine(&self, p: u8, ids: &[i32]) -> Vec<u32> {
        let mut once = BTreeSet::new();
        ids.iter()
            .map(|i| *i as u32)
            .filter(|i| {
                once.insert(*i) && self.units.get(i).is_some_and(|u| {
                    let own = u.owner == p && !(u.kind == UK::Spy && u.enemy_control);
                    let trick = u.kind == UK::Spy
                        && u.enemy_control
                        && u.owner != p
                        && self.zone[u.cell as usize] == p;
                    (own || trick) && !matches!(u.kind, UK::Mutant | UK::Carrier) && u.fly.is_none()
                })
            })
            .collect()
    }

    fn give(&mut self, id: u32, o: Order, queue: bool) {
        let u = self.units.get_mut(&id).unwrap();
        if matches!(u.order, Order::Regroup(_)) {
            return;
        }
        if queue && u.order != Order::None {
            if u.queue.len() < 32 {
                u.queue.push(o);
            }
            return;
        }
        if let Order::Work(_) = &o {
            u.assigned = true;
        } else {
            u.assigned = false;
        }
        u.order = o;
        u.queue.clear();
        u.target = None;
        u.strike = 0;
        u.t = 0;
        u.path_to = 0;
        u.path.clear();
        u.part = false;
        u.wait = 0;
        u.ladder = 0;
        u.hit_at = 0;
        u.home = u.node();
    }

    fn cell_ok(&self, c: i32) -> Option<u32> {
        (c >= 0 && (c as usize) < self.grid.len()).then_some(c as u32)
    }

    fn node_ok(&self, n: i32) -> Option<u32> {
        self.cell_ok(n / 17).filter(|_| n >= 0).map(|c| {
            // The surface of a cell may have changed since the player last saw it.
            let f = (n % 17) as u8;
            let x = self.map.get(c);
            if f == ROOF && x.bld != 0 || f != ROOF && x.floor(i32::from(f)) { n as u32 } else { self.surface(c) }
        })
    }

    /// Goal cells of a group: one for each unit (card Q-U2-008).
    fn formation(&self, ids: &[u32], to: u32, shape: i32) -> Vec<u32> {
        let (c, f) = split(to);
        if ids.len() < 2 || f == ROOF {
            return alloc::vec![to; ids.len()];
        }
        let z = i32::from(f);
        let ok = |q: u32| {
            let x = self.map.get(q);
            if x.sky(z) {
                (x.bld == 0 && !x.tube && (x.top() - z).abs() <= 2).then(|| self.surface(q))
            } else {
                x.floor(z).then(|| node(q, f))
            }
        };
        let mut out: Vec<u32> = Vec::new();
        if shape > 0 {
            let back = self.grid.dir_to(c, self.units[&ids[0]].cell);
            let (x, y) = self.grid.axial(c);
            for (q, r) in pattern(shape, ids.len() as i32) {
                let (q, r) = super::grid::turn(q, r, back);
                if let Some(n) = self.grid.of_axial(x + q, y + r).and_then(ok)
                    && !out.contains(&n)
                {
                    out.push(n);
                }
            }
        }
        if out.len() < ids.len() {
            for q in self.grid.disc(c, 12) {
                if let Some(n) = ok(q)
                    && !out.contains(&n)
                {
                    out.push(n);
                }
                if out.len() >= ids.len() {
                    break;
                }
            }
        }
        while out.len() < ids.len() {
            out.push(to);
        }
        if shape > 0 {
            // The unit nearest to the clicked cell chooses first, each the place nearest to it.
            let mut who: Vec<usize> = (0..ids.len()).collect();
            let cell = |i: usize| self.units[&ids[i]].cell;
            who.sort_by_key(|i| (self.grid.dist(cell(*i), c), ids[*i]));
            let mut free = core::mem::take(&mut out);
            free.truncate(ids.len());
            out = alloc::vec![to; ids.len()];
            for i in who {
                let k = (0..free.len()).min_by_key(|k| self.grid.dist(split(free[*k]).0, cell(i))).unwrap();
                out[i] = free.remove(k);
            }
        }
        out
    }

    pub fn apply(&mut self, p: u8, c: &Command) {
        let Some(pl) = self.players.get(p as usize) else { return };
        if (!pl.alive || self.over) && c.op != op::CHAT {
            return;
        }
        // Missing numbers count as −1.
        let a = |i: usize| c.a.get(i).copied().unwrap_or(-1);
        let rest = |i: usize| c.a.get(i..).unwrap_or(&[]);
        let own = |w: &World, i: i32| w.blds.get(&(i as u32)).is_some_and(|b| b.owner == p);
        match c.op {
            op::ORDER => self.order(p, &c.a),
            op::PREPARE => self.prepare(&c.a),
            op::PLACE => {
                // Kind, cell, turn, level or −1, height, then workers.
                let (Some(k), Some(cell)) = (BK::of(a(0) as u8), self.cell_ok(a(1))) else { return };
                let level = (a(3) >= 0).then_some(a(3));
                let r = self.place(p, k, cell, a(2).max(0) as u8, a(4).max(1), 0, level, 0);
                match r {
                    Ok(b) => {
                        for u in self.mine(p, rest(5)) {
                            self.give(u, Order::Work(Work::Build(b)), true);
                        }
                    }
                    Err(e) => self.note(p, e),
                }
            }
            op::WALL => self.wall(p, &c.a),
            op::RAISE => {
                for i in rest(2) {
                    let id = *i as u32;
                    let Some(b) = self.blds.get_mut(&id).filter(|b| b.owner == p && b.kind.is_fort()) else {
                        continue;
                    };
                    if b.paid || b.up != 0 {
                        continue;
                    }
                    if !b.done {
                        b.h = a(0).clamp(1, TOWER_H_MAX);
                        b.want_h = b.h;
                        b.max = max_hp(b.kind, b.h);
                    } else {
                        b.want_h = a(0).clamp(b.h, TOWER_H_MAX);
                    }
                    if b.kind == BK::Wall && a(1) >= 0 {
                        b.want_depth = a(1).clamp(b.depth, b.base);
                        if !b.done {
                            b.depth = b.want_depth;
                        }
                    }
                    b.work = 0;
                    b.need = site_need(b);
                }
            }
            op::DEMOLISH => {
                for i in rest(0) {
                    let id = *i as u32;
                    let Some(b) = self.blds.get(&id).filter(|b| b.owner == p) else { continue };
                    if b.back.is_some() {
                        self.note(p, "A converted building returns to its owner; it cannot be demolished.");
                        continue;
                    }
                    if !b.done {
                        // A site that is given up returns what was paid.
                        if b.paid {
                            let k = self.site_cost(b);
                            if b.kind == BK::TimeTower {
                                // The crystals go back to where they came from.
                                match self.ruin_at(&b.cells.clone()) {
                                    Some(r) => {
                                        let r = self.ruins.get_mut(&r).unwrap();
                                        r.goods[CRYSTALS] += TIME_TOWER_CRYSTALS;
                                    }
                                    None => self.players[p as usize].stock[CRYSTALS] += TIME_TOWER_CRYSTALS,
                                }
                            }
                            let x = &mut self.players[p as usize];
                            for i in 0..4 {
                                x.stock[i] += k[i];
                            }
                        }
                        self.destroy(id);
                    } else {
                        self.destroy(id);
                    }
                }
            }
            op::PRODUCE => {
                if !own(self, a(0)) {
                    return;
                }
                let k = |i: usize| a(i).clamp(0, 12) as u8;
                if a(1) == 2 && a(2) > 0 && !self.has_link(p) {
                    self.note(p, "A spy gets its time crystals from a time tower. Without one, train a spy without crystals.");
                    return;
                }
                let b = self.blds.get_mut(&(a(0) as u32)).unwrap();
                let item = match (a(1), b.kind) {
                    (0, BK::Center) => Prod::Worker,
                    (1, BK::MeleeB | BK::MagicB | BK::RangedB) => Prod::Soldier,
                    (2, BK::Combining) if b.uni => Prod::Spy(k(2).min(4)),
                    (3, BK::Combining) if a(2) + a(3) + a(4) > 0 => Prod::Forge([k(2), k(3), k(4)]),
                    _ => return,
                };
                for _ in 0..a(5).clamp(1, 10) {
                    if b.queue.len() < QUEUE_MAX && b.done {
                        b.queue.push(item.clone());
                    }
                }
            }
            op::UNQUEUE => {
                if !own(self, a(0)) {
                    return;
                }
                let id = a(0) as u32;
                let b = &self.blds[&id];
                let i = a(1).max(0) as usize;
                if i >= b.queue.len() {
                    return;
                }
                let item = b.queue[i].clone();
                let paid = i == 0 && b.prog > 0;
                let (cost, _) = self.prod_cost(&item);
                let b = self.blds.get_mut(&id).unwrap();
                b.queue.remove(i);
                if paid {
                    b.prog = 0;
                    if let Prod::Forge(n) = item {
                        for t in 0..3 {
                            b.held[t] += i32::from(n[t]);
                        }
                        b.hurt += core::mem::take(&mut b.forge_hurt);
                    }
                    let x = &mut self.players[p as usize];
                    for r in 0..4 {
                        x.stock[r] += cost[r];
                    }
                    if let Prod::Spy(k) = item {
                        self.refund_crystals(p, i32::from(k));
                    }
                }
            }
            op::RALLY => {
                if own(self, a(0)) {
                    let n = self.node_ok(a(1));
                    let b = self.blds.get_mut(&(a(0) as u32)).unwrap();
                    b.rally = n.map(|node| Rally { node, gather: a(2) == 1 });
                }
            }
            op::RESEARCH => {
                let Some(t) = Tech::of(a(0) as u8) else { return };
                let x = &mut self.players[p as usize];
                let t = t as u8;
                let known = x.tech >> t & 1 == 1
                    || x.research.iter().any(|r| r.0 == t)
                    || x.research_queue.contains(&t);
                if !known {
                    // What the item needs comes first.
                    let mut need = alloc::vec![t];
                    let mut i = 0;
                    while i < need.len() {
                        for q in TECHS[need[i] as usize].4 {
                            let q = *q as u8;
                            let has = x.tech >> q & 1 == 1
                                || x.research.iter().any(|r| r.0 == q)
                                || x.research_queue.contains(&q);
                            if !has && !need.contains(&q) {
                                need.push(q);
                            }
                        }
                        i += 1;
                    }
                    x.research_queue.extend(need.into_iter().rev());
                }
            }
            op::UNRESEARCH => {
                let t = a(0) as u8;
                let x = &mut self.players[p as usize];
                x.research_queue.retain(|q| *q != t);
                if let Some(i) = x.research.iter().position(|r| r.0 == t) {
                    x.research.remove(i);
                    for r in 0..4 {
                        x.stock[r] += TECHS[t as usize].1[r];
                    }
                }
            }
            op::GATE => {
                for i in rest(1) {
                    if let Some(b) = self.blds.get_mut(&(*i as u32)).filter(|b| b.owner == p) {
                        b.mode = a(0).clamp(0, 2) as u8;
                    }
                }
            }
            op::FARM => {
                // Granary, cells, method, and 1 if the cells are added to those that are asked for:
                // clicks that follow each other faster than the answer all count. A method below 0
                // stays as it is.
                if !own(self, a(0)) {
                    return;
                }
                let old = &self.blds[&(a(0) as u32)];
                let want = if a(3) == 1 { old.farm_want.saturating_add(a(1)) } else { a(1) };
                let m = match a(2) {
                    ..=-1 => old.method,
                    1 if self.has(p, Tech::Intensive) => Method::Intensive,
                    2 if self.has(p, Tech::Permaculture) => Method::Permaculture,
                    _ => Method::Standard,
                };
                let ok = self.has(p, Tech::Standard);
                if !ok {
                    self.note(p, "Farms need the research item Standard farming.");
                    return;
                }
                let b = self.blds.get_mut(&(a(0) as u32)).unwrap();
                b.farm_want = want.clamp(0, FARM_MAX_CELLS);
                b.method = m;
            }
            op::JOB => {
                // Fill, mine, pile cell or −1, number of cells, cells with masks, workers.
                let n = (a(3).max(0) as usize).min(c.a.len().saturating_sub(4) / 2);
                let mut prisms = BTreeMap::new();
                for i in 0..n {
                    if let Some(c) = self.cell_ok(a(4 + 2 * i)) {
                        let mut m = a(5 + 2 * i) as u16 & self.diggable(c);
                        if a(0) != 1 {
                            // There is nothing to dig above the ground.
                            m &= (1u16 << self.map.get(c).top()) - 1;
                        }
                        if m != 0 {
                            prisms.insert(c, m);
                        }
                    }
                }
                if prisms.is_empty() {
                    return;
                }
                let id = self.id();
                let pile = self.cell_ok(a(2)).unwrap_or(u32::MAX);
                let fill = a(0) == 1;
                let whole = if fill { BTreeMap::new() } else { prisms.clone() };
                self.jobs.insert(
                    id,
                    Job { id, owner: p, fill, mine: a(1) == 1, prisms, whole, pile, blocked_until: 0 },
                );
                let us = self.mine(p, rest(4 + 2 * n));
                self.put_to_job(&us, id, false);
            }
            op::UNJOB => {
                if self.jobs.get(&(a(0) as u32)).is_some_and(|j| j.owner == p) {
                    self.jobs.remove(&(a(0) as u32));
                }
            }
            op::MERGE => {
                let us: Vec<u32> = self
                    .mine(p, rest(0))
                    .into_iter()
                    .filter(|u| {
                        let u = &self.units[u];
                        u.kind == UK::Soldier && u.inside == 0 && !matches!(u.order, Order::Regroup(_))
                    })
                    .collect();
                if us.len() < 2 {
                    return;
                }
                let c = self.units[&us[0]].cell;
                if us.iter().any(|u| self.grid.dist(self.units[u].cell, c) > 3) {
                    self.note(p, "Units merge only when they stand close together.");
                    return;
                }
                let mut n = [0u8; 3];
                for u in &us {
                    for t in 0..3 {
                        n[t] = n[t].saturating_add(self.units[u].n[t]);
                    }
                }
                self.regroup(p, us, alloc::vec![n]);
            }
            op::SPLIT => {
                let us = self.mine(p, &c.a[..c.a.len().min(1)]);
                let Some(&u) = us.first() else { return };
                let x = &self.units[&u];
                if x.kind != UK::Soldier || x.inside != 0 || matches!(x.order, Order::Regroup(_)) {
                    return;
                }
                let mut into: Vec<[u8; 3]> = rest(1)
                    .chunks_exact(3)
                    .map(|k| core::array::from_fn(|i| k[i].clamp(0, 6) as u8))
                    .filter(|n: &[u8; 3]| n.iter().any(|x| *x > 0))
                    .collect();
                if into.is_empty() {
                    // Without a list the unit splits into singles.
                    for t in 0..3 {
                        for _ in 0..x.n[t] {
                            let mut n = [0; 3];
                            n[t] = 1;
                            into.push(n);
                        }
                    }
                }
                let sum: [i32; 3] =
                    core::array::from_fn(|t| into.iter().map(|n| i32::from(n[t])).sum());
                if (0..3).all(|t| sum[t] == i32::from(x.n[t])) && into.len() > 1 {
                    self.regroup(p, us, into);
                }
            }
            op::CHARGE => {
                // Spy, 0 instant or 1 timed or 2 proximity, seconds, warp centre or −1, queue,
                // number of cells, cells with masks.
                let us = self.mine(p, &c.a[..c.a.len().min(1)]);
                let Some(&u) = us.first().filter(|u| self.units[u].kind == UK::Spy && self.units[u].owner == p) else { return };
                let n = (a(5).max(0) as usize).min(c.a.len().saturating_sub(6) / 2);
                let mut prisms = BTreeMap::new();
                for i in 0..n {
                    if let Some(c) = self.cell_ok(a(6 + 2 * i)) {
                        let m = a(7 + 2 * i) as u16 & 0x7FFF;
                        if m != 0 {
                            prisms.insert(c, m);
                        }
                    }
                }
                let at = match a(1) {
                    1 => a(2).clamp(1, 600) as u32 * TPS as u32,
                    2 => u32::MAX,
                    _ => 0,
                };
                let warp = self.cell_ok(a(3));
                self.plan_charge(u, prisms, at, warp, None, a(4) == 1);
            }
            op::STASIS => {
                // Spy, cell, radius, seconds, delay in seconds.
                let us = self.mine(p, &c.a[..c.a.len().min(1)]);
                let Some(&u) = us.first().filter(|u| self.units[u].kind == UK::Spy && self.units[u].owner == p) else { return };
                let Some(cell) = self.cell_ok(a(1)) else { return };
                let m = BTreeMap::from([(cell, 1u16 << self.map.get(cell).top().min(14))]);
                let s = Some((a(2).clamp(0, 6), a(3).clamp(1, 60)));
                self.plan_charge(u, m, a(4).clamp(0, 600) as u32 * TPS as u32, None, s, false);
            }
            op::FLAG => {
                let on = a(1) == 1;
                for i in rest(2) {
                    let cloak = self.has(p, Tech::Cloaking);
                    let sab = self.has(p, Tech::Sabotage);
                    let u = self.units.get_mut(&(*i as u32));
                    let Some(u) = u.filter(|u| u.owner == p && u.kind == UK::Spy) else { continue };
                    match a(0) {
                        0 => u.cloak = on && cloak && u.level > 0,
                        1 => u.enemy_control = on,
                        2 => u.sabotage = on && sab,
                        _ => {}
                    }
                }
            }
            op::LAUNCH => {
                let us = self.mine(p, &c.a[..c.a.len().min(1)]);
                if let Some(&u) = us.first() {
                    self.launch_glider(u, a(1).clamp(0, 3) as u8);
                }
            }
            op::STEER => {
                let id = a(0) as u32;
                if let Some(u) = self.units.get_mut(&id).filter(|u| u.owner == p)
                    && let Some(f) = &mut u.fly
                {
                    let to = a(1).clamp(0, 3) as u8;
                    let turns = match (to + 4 - f.heading) % 4 {
                        0 => 0,
                        2 => 2,
                        _ => 1,
                    };
                    f.heading = to;
                    f.alt -= turns;
                }
            }
            op::LAND => {
                let id = a(0) as u32;
                if let Some(u) = self.units.get_mut(&id).filter(|u| u.owner == p)
                    && let Some(f) = &mut u.fly
                {
                    f.land = true;
                }
            }
            op::GLIDER => {
                if let Some(b) = self.blds.get(&(a(0) as u32)).filter(|b| b.owner == p && b.pad) {
                    let n = a(1).clamp(1, 6);
                    let k = GLIDER_COST * n;
                    if b.glider == 0 && (b.gliders.len() as i32) < b.h {
                        if self.pay(p, &[k, k, 0, k]) {
                            let b = self.blds.get_mut(&(a(0) as u32)).unwrap();
                            b.glider = n as u8;
                            b.glider_t = 0;
                        } else {
                            self.note(p, "A glider costs 25 food, 25 timber and 25 metal for each soldier.");
                        }
                    }
                }
            }
            op::UPGRADE => {
                if !own(self, a(0)) {
                    return;
                }
                let pad = self.has(p, Tech::Launchpad);
                let b = self.blds.get_mut(&(a(0) as u32)).unwrap();
                if b.pending() {
                    return;
                }
                b.up = match b.kind {
                    BK::Tower if !b.pad && pad => 1,
                    BK::Combining if !b.uni => 2,
                    _ => return,
                };
                b.work = 0;
                b.need = site_need(b);
            }
            op::PUMP => {
                if own(self, a(0))
                    && let (Some(f), Some(t)) = (self.cell_ok(a(1)), self.cell_ok(a(2)))
                {
                    let fuel = self.has(p, Tech::WoodPump);
                    let here = self.blds[&(a(0) as u32)].cell;
                    if self.grid.dist(here, f) > 4 || self.grid.dist(here, t) > 4 {
                        self.note(p, "A pump reaches 4 cells.");
                        return;
                    }
                    let b = self.blds.get_mut(&(a(0) as u32)).unwrap();
                    b.pump = (f, t);
                    b.burn = a(3) == 1 && fuel;
                }
            }
            op::SWAP => {
                if (0..4).contains(&a(0)) && (0..4).contains(&a(2)) {
                    self.swap(p, a(0) as usize, a(1), a(2) as usize);
                }
            }
            op::OFFER => {
                if (0..self.players.len() as i32).contains(&a(0)) {
                    let g = core::array::from_fn(|i| a(1 + i).max(0));
                    let k = core::array::from_fn(|i| a(6 + i).max(0));
                    self.make_offer(p, a(0) as u8, g, k);
                }
            }
            op::ACCEPT => self.accept(p, a(0) as u32),
            op::REFUSE => {
                let id = a(0) as u32;
                self.offers.retain(|o| o.id != id || o.from != p && o.to != p);
            }
            op::STANCE => {
                let q = a(0) as usize;
                let l = a(1).clamp(0, 2) as u8;
                if q >= self.players.len() || q == p as usize {
                    return;
                }
                let end = self.tick + 60 * TPS as u32;
                let old = self.players[p as usize].stance[q];
                if l >= old {
                    self.players[p as usize].stance[q] = l;
                    self.players[p as usize].lower[q] = (0, 0);
                    self.zone_dirty = true;
                } else {
                    self.players[p as usize].lower[q] = (l, end);
                }
                let text = ["enemy", "neutral", "ally"][l as usize];
                let name = self.players[p as usize].name.clone();
                self.note(q as u8, &alloc::format!("{name} chose the level \"{text}\" toward you."));
            }
            op::PRIORITY => {
                let mut v: Vec<u8> = Vec::new();
                for i in &c.a {
                    if (0..WORKS as i32).contains(i) && !v.contains(&(*i as u8)) {
                        v.push(*i as u8);
                    }
                }
                if v.len() == WORKS {
                    self.players[p as usize].priority = core::array::from_fn(|i| v[i]);
                }
            }
            op::OFF => self.players[p as usize].off = a(0) as u8 & 0x7F,
            op::SURRENDER => self.eliminate(p, "It surrendered."),
            op::CHAT => {
                let to = if a(0) < 0 { NOBODY } else { a(0) as u8 };
                let text = c.text.chars().take(200).collect();
                self.event(Event::Chat { from: p, to, text });
            }
            op::BLACK => {
                if (0..4).contains(&a(0)) && (0..4).contains(&a(1)) {
                    self.buy_black(p, a(0) as usize, a(1) as usize, a(2));
                }
            }
            op::MODE => {
                for i in rest(1) {
                    if let Some(u) = self.units.get_mut(&(*i as u32)).filter(|u| u.owner == p) {
                        u.mode = a(0).clamp(0, 2) as u8;
                    }
                }
            }
            op::AUTO => self.players[p as usize].ai = super::played_by(a(0).clamp(0, 3) as u8),
            op::MIND => {
                let x = &mut self.players[p as usize];
                if x.ai > 0 && let Some(m) = x.mind.get_mut(a(0).max(0) as usize) {
                    *m = a(1);
                }
            }
            op::SWITCH => self.switch_worker(p),
            op::REGROUP => {
                let us: Vec<u32> = self
                    .mine(p, rest(0))
                    .into_iter()
                    .filter(|u| {
                        let u = &self.units[u];
                        u.kind == UK::Soldier && u.inside == 0 && !matches!(u.order, Order::Regroup(_))
                    })
                    .take(60)
                    .collect();
                self.best_merge(p, us);
            }
            op::FEED => {
                if let Some(b) = self.blds.get_mut(&(a(0) as u32)).filter(|b| b.owner == p) {
                    b.feed = a(1) == 1;
                }
            }
            _ => {}
        }
    }

    /// Forms units that beat counted enemy units one against one, each at least cost of soldiers
    /// (§10.7, §10.8). Every new unit is a merge of its own; other units stay as they are.
    fn best_merge(&mut self, p: u8, us: Vec<u32>) {
        if us.len() < 2 || !self.has(p, Tech::Intelligence) {
            return;
        }
        let c = self.units[&us[0]].cell;
        if us.iter().any(|u| self.grid.dist(self.units[u].cell, c) > 6) {
            self.note(p, "Units merge only when they stand close together.");
            return;
        }
        let mut foes: Vec<[u8; 3]> = self.players[p as usize].intel.values().map(|x| x.0).collect();
        if foes.is_empty() {
            self.note(p, "No enemy unit is counted yet.");
            return;
        }
        // Small enemy units need the fewest soldiers, so most are answered in this order.
        foes.sort_unstable_by_key(|n| (n.iter().map(|x| i32::from(*x)).sum::<i32>(), *n));
        let (mut free, mut made) = (us, 0);
        // Units that already beat an enemy unit answer it as they are.
        foes.retain(|f| {
            let i = free.iter().position(|u| kept(self.units[u].n, *f) > 0);
            i.map(|i| free.remove(i)).is_none()
        });
        for f in foes {
            // Every choice of free units, by types, up to 6 soldiers of at most two types.
            let mut best: Option<((i32, i64), Vec<u32>)> = None;
            for m in 0..=6u8 {
                for g in 0..=6 - m {
                    for r in 0..=6 - m - g {
                        let n = [m, g, r];
                        let k = i32::from(m + g + r);
                        let win = kept(n, f);
                        if win <= 0 || n.iter().all(|x| *x > 0) {
                            continue;
                        }
                        if best.as_ref().is_some_and(|b| (k, -win) >= b.0) {
                            continue;
                        }
                        // The units that make up exactly these soldiers, large ones first.
                        let mut left = n;
                        let mut take = Vec::new();
                        let mut order = free.clone();
                        order.sort_by_key(|u| (-self.units[u].soldiers(), *u));
                        for u in order {
                            let x = self.units[&u].n;
                            if (0..3).all(|t| x[t] <= left[t]) {
                                (0..3).for_each(|t| left[t] -= x[t]);
                                take.push(u);
                            }
                        }
                        if left == [0; 3] && take.len() > 1 {
                            best = Some(((k, -win), take));
                        }
                    }
                }
            }
            if let Some((_, take)) = best {
                let mut n = [0; 3];
                for u in &take {
                    (0..3).for_each(|t| n[t] += self.units[u].n[t]);
                }
                free.retain(|u| !take.contains(u));
                self.regroup(p, take, alloc::vec![n]);
                made += 1;
            }
        }
        if made == 0 {
            self.note(p, "No merge of these units beats another counted enemy unit.");
        }
    }

    fn regroup(&mut self, p: u8, units: Vec<u32>, into: Vec<[u8; 3]>) {
        let n: i32 = units.iter().map(|u| self.units[u].soldiers()).sum();
        let merge = into.len() == 1;
        if merge && n <= 6 && into[0].iter().all(|x| *x > 0) {
            self.note(p, "Only the combining center makes a unit of all three types.");
            return;
        }
        let cost = if merge { [n * MERGE_COST, n * MERGE_COST, 0, n * MERGE_COST] } else { [0; 4] };
        if !self.pay(p, &cost) {
            self.note(p, "Merging costs 10 food, 10 timber and 10 metal for each soldier.");
            return;
        }
        let id = self.id();
        for u in &units {
            self.give(*u, Order::Regroup(id), false);
        }
        let left = FORGE_T * n * FIELD_MERGE / if merge { 1 } else { SPLIT_DIV } * 10 / self.speed;
        self.groups.insert(id, Regroup { id, owner: p, units, into, left });
    }

    pub fn put_to_job(&mut self, us: &[u32], job: u32, queue: bool) {
        let Some(j) = self.jobs.get(&job) else { return };
        let fill = j.fill;
        let Some((&cell, &m)) = j.prisms.iter().next() else { return };
        let li = m.trailing_zeros() as u8;
        for &u in us {
            if !matches!(self.units[&u].kind, UK::Worker | UK::Spy) {
                continue;
            }
            let w = if fill { Work::Fill { job, cell, li } } else { Work::Dig { job, cell, li } };
            self.give(u, Order::Work(w), queue);
        }
        self.spread_job(us, job);
    }

    fn order(&mut self, p: u8, v: &[i32]) {
        let a = |i: usize| v.get(i).copied().unwrap_or(-1);
        let (kind, q) = (a(0), a(1) & 1 == 1);
        let us = self.mine(p, v.get(4..).unwrap_or(&[]));
        if us.is_empty() {
            return;
        }
        let workers = |w: &World| -> Vec<u32> {
            us.iter().copied().filter(|u| matches!(w.units[u].kind, UK::Worker | UK::Spy)).collect()
        };
        match kind {
            order::STOP => {
                for u in us {
                    self.give(u, Order::None, false);
                    self.units.get_mut(&u).unwrap().carry = None;
                }
            }
            order::MOVE | order::SWEEP | order::PATROL => {
                let Some(n) = self.node_ok(a(2)) else { return };
                let mut us = us;
                // Units with many hit points stand in front.
                us.sort_by_key(|u| (-self.units[u].soldiers(), *u));
                let to = self.formation(&us, n, a(1) >> 1);
                for (u, n) in us.into_iter().zip(to) {
                    let fights = self.units[&u].kind == UK::Soldier;
                    let o = match kind {
                        order::SWEEP if fights => Order::Sweep(n),
                        order::PATROL if fights => Order::Patrol(n, self.units[&u].node()),
                        _ => Order::Move(n),
                    };
                    self.give(u, o, q);
                }
            }
            order::ATTACK_UNIT => {
                let t = a(2) as u32;
                let Some(x) = self.units.get(&t) else { return };
                if self.friends(x.owner, p) {
                    return;
                }
                for u in us {
                    self.give(u, Order::Attack(Target::Unit(t)), q);
                }
            }
            order::ATTACK_BLD => {
                let t = a(2) as u32;
                let Some(b) = self.blds.get(&t) else { return };
                if self.friends(b.owner, p) && b.owner != p {
                    return;
                }
                let c = b.cell;
                for u in us {
                    if self.units[&u].kind != UK::Spy {
                        self.give(u, Order::Attack(Target::Building(t, c)), q);
                    }
                }
            }
            order::HOLD => us.iter().for_each(|u| self.give(*u, Order::Hold, q)),
            order::ENTER => us.iter().for_each(|u| self.give(*u, Order::Enter(a(2) as u32, a(3) == 1), q)),
            order::GATHER => {
                let Some(c) = self.cell_ok(a(2)) else { return };
                let x = *self.map.get(c);
                let t = x.top();
                let res = if x.forage > 0 {
                    Some((FOOD as u8, SURFACE))
                } else if x.tree > 0 {
                    Some((TIMBER as u8, SURFACE))
                } else if a(3) >= 0 && x.kind(a(3)) >= STONE {
                    Some((x.kind(a(3)), a(3) as u8))
                } else if t > 0 && x.kind(t - 1) >= STONE {
                    Some((x.kind(t - 1), t as u8 - 1))
                } else {
                    None
                };
                let Some((res, li)) = res else { return };
                let mut taken = self.claims();
                for u in workers(self) {
                    let first = Work::Gather { res, cell: c, li };
                    let w = if taken.insert((c, li)) {
                        Some(first)
                    } else {
                        self.find_source(p, res, c, 12, &taken)
                    };
                    let w = w.unwrap_or(first);
                    if let Work::Gather { cell, li, .. } = w {
                        taken.insert((cell, li));
                    }
                    self.give(u, Order::Work(w), q);
                }
            }
            order::REBUILD => {
                let Some(c) = self.cell_ok(a(2)) else { return };
                let sites = self.rebuild(p, c);
                for (i, u) in workers(self).into_iter().enumerate() {
                    if !sites.is_empty() {
                        self.give(u, Order::Work(Work::Build(sites[i % sites.len()])), q);
                    }
                }
            }
            order::BUILD | order::REPAIR | order::CRANK => {
                let b = a(2) as u32;
                if !self.blds.get(&b).is_some_and(|b| self.friends(b.owner, p) || b.owner == NOBODY) {
                    return;
                }
                let w = match kind {
                    order::BUILD => Work::Build(b),
                    order::REPAIR => Work::Repair(b),
                    _ => Work::Crank(b),
                };
                workers(self).iter().for_each(|u| self.give(*u, Order::Work(w), q));
            }
            order::RECYCLE | order::BURN | order::PICK | order::DRY => {
                let Some(cell) = self.cell_ok(a(2)) else { return };
                let li = self.map.get(cell).top().max(1) as u8 - 1;
                if kind == order::BURN && !self.has(p, Tech::SlashBurn) {
                    self.note(p, "Burning forest needs the research item Slash and burn.");
                    return;
                }
                let w = match kind {
                    order::RECYCLE => Work::Recycle { cell, li },
                    order::BURN => Work::Burn { cell },
                    order::PICK => Work::Pick { cell },
                    _ => Work::Dry { cell },
                };
                workers(self).iter().for_each(|u| self.give(*u, Order::Work(w), q));
            }
            order::RUIN => {
                let w = Work::Ruin { ruin: a(2) as u32 };
                workers(self).iter().for_each(|u| self.give(*u, Order::Work(w), q));
            }
            order::CROSS => {
                let w = a(2) as u32;
                let Some(n) = self.node_ok(a(3)) else { return };
                if self.blds.get(&w).is_some_and(|b| matches!(b.kind, BK::Wall | BK::Gate)) {
                    for u in us {
                        if self.units[&u].kind == UK::Soldier {
                            self.give(u, Order::Cross(w, n), q);
                        }
                    }
                }
            }
            order::CONVERT_UNIT | order::CONVERT_BLD | order::HEAL | order::INSPECT | order::PHASE
            | order::JOIN | order::TOGGLE => {
                let t = a(2) as u32;
                for u in us {
                    if self.units[&u].kind != UK::Spy || self.units[&u].owner != p {
                        continue;
                    }
                    let o = match kind {
                        order::CONVERT_UNIT => Order::Convert(Target::Unit(t), 0),
                        order::CONVERT_BLD => Order::Convert(Target::Building(t, 0), a(3).max(1) as u32),
                        order::HEAL => Order::Heal(t),
                        order::INSPECT => Order::Inspect,
                        order::PHASE => match self.cell_ok(a(2) / 17).filter(|_| a(2) >= 0) {
                            Some(_) => Order::Phase(t),
                            None => continue,
                        },
                        order::JOIN if t != u => Order::Join(t),
                        order::TOGGLE => Order::Toggle(t),
                        _ => continue,
                    };
                    self.give(u, o, q);
                }
            }
            order::LEAVE => {
                for u in us {
                    if self.units[&u].inside != 0 {
                        self.step_out(u);
                        self.give(u, Order::None, false);
                    }
                }
            }
            order::FARM => {
                let g = a(2) as u32;
                for u in workers(self) {
                    let free = self.blds.get(&g).filter(|b| self.friends(b.owner, p)).and_then(|b| {
                        b.farms.iter().position(|f| {
                            !self.units.get(&f.worker).is_some_and(|w| {
                                matches!(w.order, Order::Work(Work::Farm { granary, .. }) if granary == g)
                            })
                        })
                    });
                    let Some(farm) = free else { return };
                    self.blds.get_mut(&g).unwrap().farms[farm].worker = u;
                    self.give(u, Order::Work(Work::Farm { granary: g, farm: farm as u8 }), q);
                }
            }
            order::JOB => {
                let us = workers(self);
                if self.jobs.get(&(a(2) as u32)).is_some_and(|j| j.owner == p) {
                    self.put_to_job(&us, a(2) as u32, q);
                }
            }
            order::RELEASE => {
                for u in us {
                    self.give(u, Order::None, false);
                    let t = self.tick.saturating_sub(IDLE_T);
                    self.units.get_mut(&u).unwrap().free_since = t;
                }
            }
            _ => {}
        }
    }

    /// Lays towers, gates and walls along a line of points (§18.9).
    fn wall(&mut self, p: u8, v: &[i32]) {
        // Wall height, depth, tower height, closed, number of points, points with kinds
        // (0 corner, 1 tower, 2 gate), workers.
        let a = |i: usize| v.get(i).copied().unwrap_or(-1);
        let (h, depth, th) = (a(0).clamp(1, TOWER_H_MAX), a(1).max(0), a(2).clamp(1, TOWER_H_MAX));
        let n = a(4).clamp(0, 64) as usize;
        let mut nodes = Vec::new();
        for i in 0..n {
            if let Some(c) = self.cell_ok(a(5 + 2 * i)) {
                nodes.push((c, a(6 + 2 * i)));
            }
        }
        let seg = self.id();
        let mut sites = Vec::new();
        let mut err = None;
        for &(c, k) in &nodes {
            let gate = k == 2 && self.on(c).is_some_and(|b| b.kind == BK::Wall && b.owner == p);
            if self.map.get(c).bld != 0 && !gate || k == 0 {
                continue;
            }
            let r = if k == 2 {
                self.place(p, BK::Gate, c, 0, h, 0, None, seg)
            } else {
                let turn = (0..3).find(|t| self.check_place(p, BK::Tower, c, *t, None).is_ok());
                self.place(p, BK::Tower, c, turn.unwrap_or(0), th, 0, None, seg)
            };
            match r {
                Ok(b) => sites.push(b),
                Err(e) => err = Some(e),
            }
        }
        let mut pairs: Vec<(u32, u32)> = nodes.windows(2).map(|w| (w[0].0, w[1].0)).collect();
        if a(3) == 1 && nodes.len() > 2 {
            pairs.push((nodes[nodes.len() - 1].0, nodes[0].0));
        }
        for (x, y) in pairs {
            for c in self.grid.line(x, y) {
                if self.map.get(c).bld != 0 {
                    continue;
                }
                match self.place(p, BK::Wall, c, 0, h, depth, None, seg) {
                    Ok(b) => sites.push(b),
                    Err(e) => err = Some(e),
                }
            }
        }
        if let Some(e) = err {
            self.note(p, e);
        }
        let us = self.mine(p, v.get(5 + 2 * n..).unwrap_or(&[]));
        for (i, u) in us.iter().enumerate() {
            if !sites.is_empty() {
                let b = sites[i * sites.len() / us.len()];
                self.give(*u, Order::Work(Work::Build(b)), false);
            }
        }
    }
}

/// Hit points, in thousandths, that a unit of soldiers `a` keeps after it beats `b` one against
/// one (§10.2); 0 or less if it does not beat it.
pub fn kept(a: [u8; 3], b: [u8; 3]) -> i64 {
    let size = |n: [u8; 3]| n.iter().map(|x| i64::from(*x)).sum::<i64>();
    let (x, y) = (i64::from(super::units::hit_on(a, b)), i64::from(super::units::hit_on(b, a)));
    if x == 0 || size(a) == 0 { 0 } else { 1000 - 1000 * size(b) * y / (x * size(a)) }
}

/// The cells of a formation for `n` units as axial offsets from the clicked cell, with the front
/// toward west (card Q-U2-008): 1 line, 2 triangle, 3 double line, 4 circle, 5 arc, 6 U, 7 L,
/// 8 cross.
fn pattern(shape: i32, n: i32) -> Vec<(i32, i32)> {
    const BACK: (i32, i32) = (1, 0);
    // The two ways along the front.
    const SIDE: (i32, i32) = (0, 1);
    let at = |b: i32, s: i32| (BACK.0 * b + SIDE.0 * s, BACK.1 * b + SIDE.1 * s);
    // 0, 1, −1, 2, −2 and so on.
    let swing = |i: i32| if i % 2 == 1 { i / 2 + 1 } else { -(i / 2) };
    let mut out = Vec::new();
    match shape {
        2 => {
            for k in 0..12 {
                // Rank k has k + 1 cells, half a cell to the side of the one before.
                out.extend((0..=k).map(|j| (k - j, j)).map(|(a, b)| (a + b, -b)));
            }
        }
        3 => out.extend((0..n + 1).map(|i| at(i % 2, swing(i / 2)))),
        4 | 5 => {
            let mut r = 1;
            while if shape == 4 { 6 * r } else { 3 * r + 1 } < n {
                r += 1;
            }
            // The ring of radius r, from the front cell to both sides.
            let mut ring: Vec<(i32, i32)> = Vec::new();
            let mut p = (-r, 0);
            for d in 0..6 {
                let v = super::grid::turn(1, -1, d);
                for _ in 0..r {
                    ring.push(p);
                    p = (p.0 + v.0, p.1 + v.1);
                }
            }
            let m = ring.len() as i32;
            if shape == 4 {
                let k = n.min(m);
                out.extend((0..k).map(|i| ring[(i * m / k) as usize]));
            } else {
                out.extend((0..n).map(|i| ring[swing(i).rem_euclid(m) as usize]));
            }
        }
        6 => {
            // The bottom of the U is the back; its two arms reach to the front.
            let w = (n / 3).max(2);
            let lo = -(w / 2);
            out.extend((0..=w).map(|i| at(0, lo + i)));
            for k in 1..=n {
                out.extend([at(-k, lo), at(-k, lo + w)]);
            }
        }
        7 => out.extend((0..n + 1).map(|i| if i % 2 == 0 { at(-(i / 2), 0) } else { at(0, i / 2 + 1) })),
        8 => {
            out.push((0, 0));
            for k in 1..=n {
                out.extend([at(-k, 0), at(k, 0), at(0, k), at(0, -k)]);
            }
        }
        _ => out.extend((0..n).map(|i| at(0, swing(i)))),
    }
    out
}
