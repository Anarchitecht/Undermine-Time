//! Workers: gathering, digging, building, and the automatic assignment (§6.2, §8, §9).

use super::path::{Go, Goal, Scratch};
use super::tune::*;
use super::world::*;
use alloc::collections::BTreeSet;
use alloc::vec::Vec;

/// The level index that stands for the surface of a cell in a gathering order.
pub const SURFACE: u8 = 99;

/// Timber of a tree in units, by the growth curve of §8.4: (1 − e^(−k·t))^3 of the most.
pub fn timber_of(tree: u16) -> i32 {
    use crate::num::{Fixed, Whole};
    let x = Fixed::quotient_of_wholes(Whole::new(-i64::from(tree)), Whole::new(i64::from(RIPE)));
    let one = Fixed::from_whole(Whole::new(1));
    let y = one.minus(x.exp());
    let z = y.times(y).times(y).times_whole(Whole::new(i64::from(TREE_MAX)));
    z.to_whole(crate::num::Rounding::Down).get() as i32
}

impl Work {
    /// The place that only one worker works at, if the work has one.
    fn claim(self) -> Option<(u32, u8)> {
        match self {
            Work::Gather { cell, li, .. }
            | Work::Dig { cell, li, .. }
            | Work::Fill { cell, li, .. }
            | Work::Recycle { cell, li } => Some((cell, li)),
            Work::Plant { cell, .. } | Work::Burn { cell } | Work::Dry { cell } => Some((cell, SURFACE)),
            _ => None,
        }
    }
}

impl World {
    pub fn claims(&self) -> BTreeSet<(u32, u8)> {
        self.units
            .values()
            .filter_map(|u| match u.order {
                Order::Work(w) => w.claim(),
                _ => None,
            })
            .collect()
    }

    pub fn known(&self, p: u8, c: u32, li: i32) -> bool {
        self.players.get(p as usize).is_none_or(|x| x.mem.get(c).known >> li & 1 == 1)
    }

    /// The nearest free source of a resource around a cell that the player knows.
    pub fn find_source(&self, p: u8, res: u8, at: u32, r: i32, taken: &BTreeSet<(u32, u8)>) -> Option<Work> {
        let mut best: Option<(i32, u32, u8)> = None;
        let pl = &self.players[p as usize];
        for c in self.grid.disc(at, r) {
            let d = self.grid.dist(c, at);
            if best.is_some_and(|b| d > b.0) {
                break;
            }
            if pl.mem.get(c).known >> 15 & 1 == 0 {
                continue;
            }
            let z = self.zone[c as usize];
            if z != NOBODY && z != p && !self.friends(z, p) {
                continue;
            }
            let x = self.map.get(c);
            let (li, extra) = match res as usize {
                FOOD if x.forage > 0 => (SURFACE, 0),
                TIMBER if i32::from(x.tree) >= RIPE => (SURFACE, 0),
                ROCK | METAL | CRYSTALS => {
                    let want = [0, 0, STONE, ORE, CRYSTAL][res as usize];
                    let t = x.top();
                    if t == 0 || x.kind(t - 1) != want || x.bld != 0 || x.wet(t) {
                        continue;
                    }
                    (t as u8 - 1, (ZERO + 1 - t).max(0))
                }
                _ => continue,
            };
            if taken.contains(&(c, li)) || self.bad.get(&(c, li)).is_some_and(|b| *b > self.tick) {
                continue;
            }
            let k = (d + extra, c, li);
            if best.is_none_or(|b| k < b) {
                best = Some(k);
            }
        }
        best.map(|(_, cell, li)| Work::Gather { res, cell, li })
    }

    /// The building of a player to which a worker carries a resource (§8.1).
    pub fn store_for(&self, p: u8, res: u8, at: u32) -> Option<u32> {
        let tt = res as usize == CRYSTALS
            && self.blds.values().any(|b| b.owner == p && b.kind == BK::TimeTower && b.works());
        self.blds
            .values()
            .filter(|b| b.owner == p && b.works() && b.room()[res as usize] > 0)
            .filter(|b| !tt || b.kind == BK::TimeTower)
            .min_by_key(|b| (self.grid.dist(b.cell, at), b.id))
            .map(|b| b.id)
    }

    fn set_work(&mut self, id: u32, w: Work) {
        let u = self.units.get_mut(&id).unwrap();
        u.order = Order::Work(w);
        u.t = 0;
        u.path_to = 0;
        u.path.clear();
        u.part = false;
    }

    fn bad_place(&mut self, id: u32, k: (u32, u8)) {
        self.bad.insert(k, self.tick + RETRY_T * 3);
        let u = self.units.get_mut(&id).unwrap();
        u.path_to = 0;
        u.wait = 0;
    }

    pub fn worker(&mut self, s: &mut Scratch, id: u32) {
        let u = &self.units[&id];
        // A worker under attack runs away unless it is ordered to fight (§9.1, §9.4).
        let scared = u.hit_at > 0 && self.tick < u.hit_at + 5 * TPS as u32;
        if scared && !matches!(u.order, Order::Attack(_) | Order::Enter(..) | Order::Move(_)) && u.inside == 0 {
            let safe = self
                .blds
                .values()
                .filter(|b| b.owner == u.owner && b.done && matches!(b.kind, BK::Center | BK::Tower))
                .filter(|b| self.has_room(b, u))
                .min_by_key(|b| (self.grid.dist(b.cell, u.cell), b.id))
                .map(|b| b.id);
            if let Some(b) = safe {
                let u = self.units.get_mut(&id).unwrap();
                u.order = Order::Enter(b, false);
                u.assigned = false;
                u.path_to = 0;
            }
        }
        if self.common(s, id) {
            return;
        }
        let u = &self.units[&id];
        match u.order.clone() {
            Order::Attack(t) => {
                let reach = u.range();
                let alive = match t {
                    Target::Unit(v) => self.units.get(&v).is_some_and(|v| self.sees(u.owner, v)),
                    Target::Building(b, _) => self.blds.contains_key(&b),
                };
                if !alive {
                    self.finish(id);
                } else if u.next.is_some() || !self.strike(id, t) {
                    let g = match t {
                        Target::Unit(v) => Goal::Within(self.units[&v].cell, reach),
                        Target::Building(b, _) => Goal::Beside(b),
                    };
                    if self.go(s, id, g) == Go::No {
                        self.finish(id);
                    }
                }
            }
            Order::Work(w) => {
                if u.inside != 0 {
                    self.step_out(id);
                }
                self.labour(s, id, w);
            }
            Order::None if u.carry.is_some() => {
                if u.inside != 0 {
                    // It stays until the danger is over, and in a hospital until it is healed.
                    let heals = u.hp < u.max
                        && self.blds.get(&u.inside).is_some_and(|b| b.kind == BK::Hospital && b.works());
                    if scared || heals {
                        return;
                    }
                    self.step_out(id);
                }
                self.deliver(s, id, None);
            }
            Order::None => {
                if u.next.is_some() {
                    self.advance(s, id);
                } else if (self.tick + id).is_multiple_of(20) {
                    self.spread(s, id);
                }
            }
            _ => self.finish(id),
        }
    }

    /// Carries the load to its place. Gives true once the hands are free.
    pub fn deliver(&mut self, s: &mut Scratch, id: u32, job: Option<u32>) {
        let u = &self.units[&id];
        let (p, cell) = (u.owner, u.cell);
        match u.carry {
            None => {}
            Some(Load::Res(r, n)) => {
                // A disguised spy delivers to the player in whose zone it works (§12.2).
                let z = self.zone[cell as usize];
                let p = if u.kind == UK::Spy && z != NOBODY { z } else { p };
                let Some(b) = self.store_for(p, r, cell) else {
                    self.units.get_mut(&id).unwrap().carry = None;
                    return;
                };
                match self.go(s, id, Goal::Beside(b)) {
                    Go::There => {
                        let r = r as usize;
                        let sab = self.units[&id].sabotage && self.units[&id].kind == UK::Spy;
                        let o = self.units[&id].owner;
                        if sab {
                            if self.has(o, Tech::BlackMarket) {
                                self.players[o as usize].black[r] += n;
                            }
                            self.units.get_mut(&id).unwrap().carry = None;
                            return;
                        }
                        let x = &mut self.players[p as usize];
                        let k = n.min(x.room[r] - x.stock[r]).max(0);
                        x.stock[r] += k;
                        if r == CRYSTALS && self.blds[&b].kind == BK::TimeTower {
                            self.blds.get_mut(&b).unwrap().crystals += k;
                        }
                        let u = self.units.get_mut(&id).unwrap();
                        u.delivered += k;
                        // The store is full: the rest is lost and the worker is free for other work.
                        u.carry = None;
                        let gathers = matches!(u.order, Order::Work(Work::Gather { .. } | Work::Farm { .. }));
                        if gathers && (k < n || self.site_waits(id)) {
                            self.finish(id);
                        }
                    }
                    Go::No => {
                        // No way to the store: the load is dropped here.
                        let d = self.drops.entry(cell).or_insert([0; 5]);
                        d[r as usize] += n;
                        self.units.get_mut(&id).unwrap().carry = None;
                    }
                    Go::Going => {}
                }
            }
            Some(Load::Soil(a, m)) => {
                let j = job.and_then(|j| self.jobs.get(&j));
                let pile = match j {
                    Some(j) if j.pile != u32::MAX => j.pile,
                    _ => {
                        let hold = u.home;
                        if hold & 0x8000_0000 != 0 {
                            hold & 0x7FFF_FFFF
                        } else {
                            let c = self.pile_site(p, cell, j);
                            self.units.get_mut(&id).unwrap().home = 0x8000_0000 | c;
                            c
                        }
                    }
                };
                match self.go(s, id, Goal::Pile(pile)) {
                    Go::Going => {}
                    _ => {
                        self.put_soil(pile, a, m);
                        let u = self.units.get_mut(&id).unwrap();
                        u.carry = None;
                        u.home = u.node();
                    }
                }
            }
        }
    }

    /// The nearest place where a pile covers no building of the player (§6.3).
    fn pile_site(&self, p: u8, at: u32, job: Option<&Job>) -> u32 {
        let clear = |c: u32| {
            self.grid.nbs(c).chain([c]).all(|q| {
                let x = self.map.get(q);
                x.bld == 0 && x.farm == 0 && job.is_none_or(|j| !j.whole.contains_key(&q))
            })
        };
        // The spaces that a combining center keeps for its barracks stay level if there is another place.
        let kept = self.reserved(p);
        let mut best = (i32::MAX, at);
        for c in self.grid.disc(at, 14) {
            let d = self.grid.dist(c, at);
            let x = self.map.get(c);
            if d < 5 || !clear(c) || x.wet(x.top()) || x.forage > 0 {
                continue;
            }
            let t = x.top();
            if t + 1 >= LEVELS as i32 {
                continue;
            }
            // A low place near by is best; every level of height costs as much as 3 cells.
            let own = i32::from(self.zone[c as usize] == p) * 2;
            // Beside lower ground the soil would slide off, for example into the tunnel's mouth.
            let edge = i32::from(self.grid.nbs(c).any(|q| self.map.get(q).top() < t)) * 24;
            let k = edge + d + 3 * (t - ZERO - 1).max(0) + own + i32::from(x.tree > 0) * 4 + i32::from(kept.contains(&c)) * 100;
            if k < best.0 {
                best = (k, c);
            }
        }
        best.1
    }

    /// Ticks (times 10) that a prism takes, or nothing if it is open.
    fn dig_time(&self, p: u8, kind: u8) -> i32 {
        let t = match kind {
            STONE => STONE_T,
            ORE => ORE_T,
            CRYSTAL => CRYSTAL_T,
            _ => return DIG_T * 10,
        };
        if self.has(p, Tech::FasterMining) { t * FASTER_MINING_PCT / 10 } else { t * 10 }
    }

    /// Timber that shores the space of a prism with ground above it (§6.2).
    fn shore(&mut self, p: u8, c: u32, li: i32) -> bool {
        if li >= self.map.get(c).top() - 1 || self.pay(p, &[0, SHORING, 0, 0]) {
            return true;
        }
        if (self.tick / DIG_T as u32).is_multiple_of(5) {
            self.note(p, "No timber is left to shore the tunnel: digging under ground waits.");
        }
        false
    }

    pub fn labour(&mut self, s: &mut Scratch, id: u32, w: Work) {
        let u = &self.units[&id];
        // In an enemy's zone a spy works for the enemy, and n + 1 times as fast as a worker (§12.2).
        let host = self.zone[u.cell as usize];
        let guest = u.kind == UK::Spy && host != NOBODY && !self.friends(host, u.owner);
        let p = match w {
            Work::Dig { job, .. } | Work::Fill { job, .. } => self.jobs.get(&job).map_or(u.owner, |j| j.owner),
            _ if guest => host,
            _ => u.owner,
        };
        let pace = self.speed * if guest { i32::from(u.spies) + 1 } else { 1 };
        let fills = matches!(w, Work::Fill { .. }) && matches!(u.carry, Some(Load::Soil(..)));
        if u.carry.is_some() && !fills {
            let job = if let Work::Dig { job, .. } = w { Some(job) } else { None };
            self.deliver(s, id, job);
            return;
        }
        // Give the hands `ticks` of work at a goal; true when it is done.
        macro_rules! at {
            ($goal:expr, $ticks10:expr, $bad:expr) => {{
                match self.go(s, id, $goal) {
                    Go::Going => return,
                    Go::No => {
                        let k: Option<(u32, u8)> = $bad;
                        if let Some(k) = k {
                            self.bad_place(id, k);
                        }
                        self.next_like(id, w);
                        return;
                    }
                    Go::There => {}
                }
                let need = $ticks10;
                let u = self.units.get_mut(&id).unwrap();
                u.t += pace;
                if u.t < need {
                    return;
                }
                u.t = 0;
            }};
        }
        match w {
            Work::Gather { res, cell, li } => {
                let x = *self.map.get(cell);
                let ok = if li == SURFACE {
                    if res as usize == FOOD { x.forage > 0 } else { i32::from(x.tree) >= RIPE }
                } else {
                    x.kind(i32::from(li)) == [0, 0, STONE, ORE, CRYSTAL][res as usize]
                };
                if !ok {
                    self.next_like(id, w);
                    return;
                }
                if li == SURFACE {
                    at!(Goal::Within(cell, 1), self.dig_time(p, STONE), Some((cell, li)));
                    let x = self.map.at(cell);
                    let n = if res as usize == FOOD {
                        let n = i32::from(x.forage).min(FORAGE_LOAD);
                        x.forage -= n as u16;
                        n
                    } else {
                        if x.wood == 0 {
                            x.wood = timber_of(x.tree) as u16;
                        }
                        let n = i32::from(x.wood).min(LOAD);
                        x.wood -= n as u16;
                        if x.wood == 0 {
                            x.tree = 0;
                        }
                        n
                    };
                    self.units.get_mut(&id).unwrap().carry = Some(Load::Res(res, n.max(1)));
                } else {
                    let l = i32::from(li);
                    at!(Goal::Reach(cell, l), self.dig_time(p, x.kind(l)), Some((cell, li)));
                    if !self.shore(p, cell, l) {
                        return;
                    }
                    let (_, a, m) = self.take_prism(cell, l);
                    self.lower_units(cell);
                    self.gain(p, a * RECYCLE_PM / 1000, m * RECYCLE_PM / 1000);
                    self.units.get_mut(&id).unwrap().carry = Some(Load::Res(res, LOADS[res as usize]));
                }
            }
            Work::Farm { granary, farm } => {
                let f = self.blds.get(&granary).filter(|b| b.done).and_then(|b| b.farms.get(farm as usize));
                let Some(&c) = f.and_then(|f| f.cells.first()) else {
                    self.finish(id);
                    return;
                };
                if f.unwrap().worker != id {
                    self.blds.get_mut(&granary).unwrap().farms[farm as usize].worker = id;
                }
                at!(Goal::Within(c, 1), 1, None);
                let f = &mut self.blds.get_mut(&granary).unwrap().farms[farm as usize];
                if f.ready >= LOAD * 1000 {
                    f.ready -= LOAD * 1000;
                    self.units.get_mut(&id).unwrap().carry = Some(Load::Res(FOOD as u8, LOAD));
                }
            }
            Work::Build(b) => {
                let Some(x) = self.blds.get(&b).filter(|x| x.pending())
                else {
                    self.next_like(id, w);
                    return;
                };
                if !x.paid && !self.pay_site(b) {
                    // The job waits for its resources; the worker looks for other work.
                    self.units.get_mut(&id).unwrap().t += 1;
                    if self.units[&id].t > TPS && !self.units[&id].assigned {
                        self.finish(id);
                    }
                    return;
                }
                match self.go(s, id, Goal::Beside(b)) {
                    Go::Going => return,
                    Go::No => {
                        self.bad_place(id, (self.blds[&b].cell, 100));
                        self.next_like(id, w);
                        return;
                    }
                    Go::There => {}
                }
                let c = self.blds[&b].cell;
                let held = self.gaps.contains_key(&c)
                    && self.units.values().any(|v| v.cell == c && v.inside == 0 && self.enemies(v.owner, p));
                // No repair while an enemy stands in the breach (§5.7).
                if !held {
                    self.build_on(b, pace);
                }
            }
            Work::Repair(b) => {
                let Some(x) = self.blds.get(&b).filter(|x| x.hp < x.max || x.broken) else {
                    self.next_like(id, w);
                    return;
                };
                let _ = x;
                at!(Goal::Beside(b), 1, None);
                let x = self.blds.get_mut(&b).unwrap();
                x.hp = (x.hp + REPAIR * HP / TPS * pace / 10).min(x.max);
                if x.hp == x.max && !x.flooded {
                    x.broken = false;
                    (x.breach, x.crowd) = (0, 0);
                }
            }
            Work::Dig { job, cell, li } => {
                let l = i32::from(li);
                let x = *self.map.get(cell);
                let live = self.jobs.get(&job).is_some_and(|j| j.prisms.get(&cell).is_some_and(|m| m >> li & 1 == 1));
                let mine = self.jobs.get(&job).is_some_and(|j| j.mine);
                let kind = x.kind(l);
                let free = self.diggable(cell) >> li & 1 == 1;
                if !live || kind == OPEN || (kind != SOIL && !mine) || !free {
                    self.job_done(job, cell, li);
                    self.next_like(id, w);
                    return;
                }
                at!(Goal::Reach(cell, l), self.dig_time(p, kind), Some((cell, li)));
                if !self.shore(p, cell, l) {
                    return;
                }
                let (k, a, m) = self.take_prism(cell, l);
                self.lower_units(cell);
                // The place chosen for the soil also holds for the last load of the job.
                // It is chosen while the job still names what was dug, so that no soil falls back.
                let at = self.units[&id].cell;
                let j = self.jobs.get(&job);
                let pile = j.map(|j| j.pile).filter(|c| *c != u32::MAX).unwrap_or_else(|| self.pile_site(p, at, j));
                self.job_done(job, cell, li);
                let load = if k == SOIL {
                    Load::Soil(a, m)
                } else {
                    self.gain(p, a * RECYCLE_PM / 1000, m * RECYCLE_PM / 1000);
                    Load::Res(k, LOADS[k as usize])
                };
                let u = self.units.get_mut(&id).unwrap();
                u.carry = Some(load);
                u.home = 0x8000_0000 | pile;
            }
            Work::Fill { job, cell, li } => {
                let l = i32::from(li);
                let live = self.jobs.get(&job).is_some_and(|j| j.prisms.get(&cell).is_some_and(|m| m >> li & 1 == 1));
                if !live || self.map.get(cell).solid(l) {
                    self.job_done(job, cell, li);
                    self.next_like(id, w);
                    return;
                }
                if self.units[&id].carry.is_none() {
                    let hold = self.units[&id].home;
                    let c = if hold & 0x8000_0000 != 0 {
                        hold & 0x7FFF_FFFF
                    } else {
                        let c = self.soil_source(p, cell, job);
                        self.units.get_mut(&id).unwrap().home = 0x8000_0000 | c;
                        c
                    };
                    let t = self.map.get(c).top();
                    at!(Goal::Reach(c, t - 1), DIG_T * 10, None);
                    if self.map.get(c).kind(t - 1) == SOIL {
                        let (_, a, m) = self.take_prism(c, t - 1);
                        self.lower_units(c);
                        self.units.get_mut(&id).unwrap().carry = Some(Load::Soil(a, m));
                    }
                    self.units.get_mut(&id).unwrap().home = 0;
                    return;
                }
                if !self.map.get(cell).solid(l - 1) {
                    self.next_like(id, w);
                    return;
                }
                at!(Goal::Within(cell, 1), FILL_T * 10, Some((cell, li)));
                if !self.clear_prism(cell, l) {
                    return;
                }
                if let Some(Load::Soil(a, m)) = self.units.get_mut(&id).unwrap().carry.take() {
                    self.fill(cell, l, a, m);
                    let f = li;
                    for v in self.units.values_mut() {
                        if v.cell == cell && v.f == f && v.fly.is_none() && v.inside == 0 {
                            v.f = f + 1;
                        }
                    }
                }
                self.job_done(job, cell, li);
                self.next_like(id, w);
            }
            Work::Recycle { cell, li } => {
                if let Some(b) = self.on(cell).filter(|b| b.owner == NOBODY).map(|b| b.id) {
                    // A worker takes a neutral building down and then clears its rubble (§5.8).
                    at!(Goal::Beside(b), RECYCLE_T * 10, Some((cell, li)));
                    self.destroy(b);
                    return;
                }
                if !self.rubble.contains_key(&(cell, li)) && !self.scrap.contains_key(&cell) {
                    self.next_like(id, w);
                    return;
                }
                at!(Goal::Within(cell, 1), RECYCLE_T * 10, Some((cell, li)));
                if let Some((size, _)) = self.scrap.remove(&cell) {
                    let n = GLIDER_COST * i32::from(size) * RECYCLE_PM / 1000;
                    let d = self.drops.entry(cell).or_insert([0; 5]);
                    d[FOOD] += n;
                    d[TIMBER] += n;
                    d[METAL] += n;
                    self.set_work(id, Work::Pick { cell });
                    return;
                }
                let r = self.rubble.get_mut(&(cell, li)).unwrap();
                let (res, n) = if r.0 > 0 { (ROCK, core::mem::take(&mut r.0)) } else { (METAL, core::mem::take(&mut r.1)) };
                if r.0 + r.1 == 0 {
                    self.rubble.remove(&(cell, li));
                    self.map.at(cell).mat[li as usize] &= !RUBBLE;
                }
                let n = (n * RECYCLE_PM / 1000).max(1);
                self.units.get_mut(&id).unwrap().carry = Some(Load::Res(res as u8, n));
            }
            Work::Plant { mill, cell } => {
                let x = self.map.get(cell);
                if x.tree > 0 || x.bld != 0 || x.farm != 0 || !self.blds.contains_key(&mill) {
                    self.next_like(id, w);
                    return;
                }
                at!(Goal::Within(cell, 1), PLANT_T * 10, Some((cell, SURFACE)));
                let x = self.map.at(cell);
                x.tree = 1;
                x.wood = 0;
                self.next_like(id, w);
            }
            Work::Burn { cell } => {
                if i32::from(self.map.get(cell).tree) < RIPE {
                    self.next_like(id, w);
                    return;
                }
                at!(Goal::Within(cell, 2), PLANT_T * 10, Some((cell, SURFACE)));
                let x = self.map.at(cell);
                let f = timber_of(x.tree) * 1000 / timber_of(RIPE as u16).max(1);
                x.fert = x.fert.max(f as u16);
                x.tree = 0;
                x.wood = 0;
                self.next_like(id, w);
            }
            Work::Crank(b) => {
                if !self.blds.contains_key(&b) {
                    self.finish(id);
                    return;
                }
                at!(Goal::Beside(b), 1, None);
                self.blds.get_mut(&b).unwrap().pump_w += pace;
            }
            Work::Ruin { ruin } => {
                let Some(r) = self.ruins.get(&ruin) else {
                    self.finish(id);
                    return;
                };
                let Some(res) = (0..5).rev().find(|i| r.goods[*i] > 0) else {
                    self.ruins.remove(&ruin);
                    self.finish(id);
                    return;
                };
                let c = *r.cells.iter().min_by_key(|c| (self.grid.dist(**c, self.units[&id].cell), **c)).unwrap();
                let t = if res != CRYSTALS {
                    2 * TPS * 10
                } else if r.time_tower.is_some() {
                    // All crystals together take as long as building a time tower (§15.7).
                    let all = BK::TimeTower.data().1 * TPS * 10;
                    (i64::from(all) * i64::from(r.goods[res].min(LOAD)) / i64::from(r.first.max(1))) as i32
                } else {
                    self.dig_time(p, CRYSTAL)
                };
                at!(Goal::Within(c, 1), t, None);
                let r = self.ruins.get_mut(&ruin).unwrap();
                let n = r.goods[res].min(LOAD);
                r.goods[res] -= n;
                self.units.get_mut(&id).unwrap().carry = Some(Load::Res(res as u8, n));
            }
            Work::Pick { cell } => {
                if !self.drops.contains_key(&cell) {
                    self.finish(id);
                    return;
                }
                at!(Goal::Within(cell, 0), TPS * 10, None);
                let Some(d) = self.drops.get_mut(&cell) else { return };
                if let Some(res) = (0..5).find(|i| d[*i] > 0) {
                    let n = d[res].min(LOAD);
                    d[res] -= n;
                    self.units.get_mut(&id).unwrap().carry = Some(Load::Res(res as u8, n));
                }
                if self.drops[&cell].iter().all(|x| *x == 0) {
                    self.drops.remove(&cell);
                }
            }
            Work::Dry { cell } => {
                at!(Goal::Within(cell, 1), DIG_T * 10, None);
                self.map.at(cell).mud = 0;
                self.finish(id);
            }
        }
    }

    /// Moves the units out of a prism that is about to be filled up to the ceiling. Gives false
    /// if one of them has no place to go.
    fn clear_prism(&mut self, c: u32, l: i32) -> bool {
        if !self.map.get(c).solid(l + 1) {
            return true;
        }
        let ids: Vec<u32> = self
            .units
            .values()
            .filter(|v| v.cell == c && i32::from(v.f) == l && v.fly.is_none() && v.inside == 0)
            .map(|v| v.id)
            .collect();
        for id in ids {
            let mut to = None;
            self.steps(self.units[&id].body(), node(c, l as u8), |n, _| to = to.or(Some(n)));
            let Some(n) = to else { return false };
            let v = self.units.get_mut(&id).unwrap();
            ((v.cell, v.f), v.next, v.path_to) = (split(n), None, 0);
            v.path.clear();
        }
        true
    }

    /// Adds recovered stone and metal to a player's pools.
    fn gain(&mut self, p: u8, s: i32, m: i32) {
        if let Some(x) = self.players.get_mut(p as usize) {
            x.stock[ROCK] = (x.stock[ROCK] + s).min(x.room[ROCK].max(x.stock[ROCK]));
            x.stock[METAL] = (x.stock[METAL] + m).min(x.room[METAL].max(x.stock[METAL]));
        }
    }

    pub fn job_done(&mut self, job: u32, cell: u32, li: u8) {
        if let Some(j) = self.jobs.get_mut(&job) {
            if let Some(m) = j.prisms.get_mut(&cell) {
                *m &= !(1 << li);
                if *m == 0 {
                    j.prisms.remove(&cell);
                }
            }
            if j.prisms.is_empty() {
                self.jobs.remove(&job);
            }
        }
    }

    /// The nearest soil that a worker may take for filling.
    fn soil_source(&self, p: u8, at: u32, job: u32) -> u32 {
        let j = self.jobs.get(&job);
        if let Some(j) = j
            && j.pile != u32::MAX
        {
            return j.pile;
        }
        let kept = self.reserved(p);
        let mut best = (i32::MAX, at);
        for c in self.grid.disc(at, 16) {
            let x = self.map.get(c);
            let t = x.top();
            let d = self.grid.dist(c, at);
            let ok = d >= 3
                && t > 1
                && x.kind(t - 1) == SOIL
                && x.bld == 0
                && x.farm == 0
                && x.tree == 0
                && !x.wet(t)
                && self.grid.nbs(c).all(|q| self.map.get(q).bld == 0)
                && j.is_none_or(|j| !j.prisms.contains_key(&c));
            let k = d - 4 * (t - ZERO - 1) + 6 * i32::from(self.zone[c as usize] == p) + 100 * i32::from(kept.contains(&c));
            if ok && k < best.0 {
                best = (k, c);
            }
        }
        best.1
    }

    /// The next free prism of a job: exposed, and high ones first (low ones first for a fill).
    fn next_prism(&self, j: &Job, at: u32, taken: &BTreeSet<(u32, u8)>) -> Option<Work> {
        let mut best: Option<(i32, u32, u8)> = None;
        for (&c, &m) in &j.prisms {
            let x = self.map.get(c);
            let m = m & self.diggable(c);
            // A face under water up to the ceiling cannot be worked at.
            let face = |q: u32, l: i32| !self.map.get(q).solid(l) && !self.drowned(q, l);
            for li in 0..LEVELS as u8 {
                let l = i32::from(li);
                if m >> li & 1 == 0
                    || taken.contains(&(c, li))
                    || self.bad.get(&(c, li)).is_some_and(|b| *b > self.tick)
                {
                    continue;
                }
                let d = self.grid.dist(c, at);
                let k = if j.fill {
                    if x.solid(l) || !x.solid(l - 1) {
                        continue;
                    }
                    d + l * 4
                } else {
                    if x.kind(l) == OPEN || (x.kind(l) != SOIL && !j.mine) {
                        continue;
                    }
                    // A tunnel that climbs is also dug from below, by a worker under the prism.
                    let below = x.floor(l - 1) && face(c, l - 1);
                    if !below && !face(c, l + 1) && !self.grid.nbs(c).any(|q| face(q, l)) {
                        continue;
                    }
                    d - l * 2
                };
                if best.is_none_or(|b| (k, c, li) < b) {
                    best = Some((k, c, li));
                }
            }
        }
        best.map(|(_, cell, li)| {
            if j.fill { Work::Fill { job: j.id, cell, li } } else { Work::Dig { job: j.id, cell, li } }
        })
    }

    /// Goes on with work of the same kind, or ends the order.
    fn next_like(&mut self, id: u32, w: Work) {
        let u = &self.units[&id];
        let (p, at) = (u.owner, u.cell);
        let taken = self.claims();
        let next = match w {
            Work::Gather { res, cell, .. } => {
                let z = self.zone[at as usize];
                let who = if u.kind == UK::Spy && z != NOBODY { z } else { p };
                self.find_source(who, res, cell, 12, &taken).or_else(|| {
                    self.store_for(who, res, at)
                        .and_then(|b| self.find_source(who, res, self.blds[&b].cell, REACH, &taken))
                })
            }
            Work::Dig { job, .. } | Work::Fill { job, .. } => {
                self.jobs.get(&job).and_then(|j| self.next_prism(j, at, &taken))
            }
            Work::Build(_) => self.open_site(p, at, false),
            Work::Repair(_) => None,
            // The rest of the rubble of the same structure.
            Work::Recycle { cell, .. } => self.grid.disc(cell, 6).into_iter().find_map(|c| {
                let li = self.map.get(c).top() as u8;
                (li > 0
                    && self.rubble.contains_key(&(c, li - 1))
                    && self.map.get(c).bld == 0
                    && self.known(p, c, 15)
                    && !taken.contains(&(c, li - 1)))
                .then(|| Work::Recycle { cell: c, li: li - 1 })
            }),
            Work::Plant { mill, .. } => self.plant_site(mill, &taken),
            Work::Burn { cell } => self
                .grid
                .nbs(cell)
                .find(|c| {
                    i32::from(self.map.get(*c).tree) >= RIPE && !taken.contains(&(*c, SURFACE)) && u.assigned
                })
                .map(|cell| Work::Burn { cell }),
            _ => None,
        };
        match next {
            Some(n) if n != w => {
                let keep = self.units[&id].carry;
                self.set_work(id, n);
                self.units.get_mut(&id).unwrap().carry = keep;
            }
            _ => self.finish(id),
        }
    }

    /// Gives each worker of a job a prism of its own.
    pub fn spread_job(&mut self, us: &[u32], job: u32) {
        let mut taken = self.claims();
        for &u in us {
            let Some(j) = self.jobs.get(&job) else { return };
            let x = &self.units[&u];
            if !matches!(x.order, Order::Work(Work::Dig { .. } | Work::Fill { .. })) {
                continue;
            }
            if let Some(w) = self.next_prism(j, x.cell, &taken) {
                if let Some(k) = w.claim() {
                    taken.insert(k);
                }
                self.units.get_mut(&u).unwrap().order = Order::Work(w);
            }
        }
    }

    pub fn plant_site(&self, mill: u32, taken: &BTreeSet<(u32, u8)>) -> Option<Work> {
        let b = self.blds.get(&mill)?;
        if !self.has(b.owner, Tech::Planting) {
            return None;
        }
        let kept = self.reserved(b.owner);
        self.grid
            .disc(b.cell, PLANT_RADIUS)
            .into_iter()
            .skip(19)
            .filter(|c| !kept.contains(c))
            .find(|c| {
                let x = self.map.get(*c);
                let t = x.top();
                t > 0
                    && x.tree == 0
                    && x.bld == 0
                    && x.farm == 0
                    && x.forage == 0
                    && x.water == 0
                    && x.kind(t - 1) == SOIL
                    && !taken.contains(&(*c, SURFACE))
            })
            .map(|cell| Work::Plant { mill, cell })
    }

    /// The nearest structure that waits for work of the player's workers.
    pub fn open_site(&self, p: u8, at: u32, free: bool) -> Option<Work> {
        let mut crew: alloc::collections::BTreeMap<u32, i32> = alloc::collections::BTreeMap::new();
        for u in self.units.values() {
            if let Order::Work(Work::Build(b)) = u.order {
                *crew.entry(b).or_insert(0) += 1;
            }
        }
        self.blds
            .values()
            .filter(|b| b.owner == p && b.pending())
            .filter(|b| self.bad.get(&(b.cell, 100)).is_none_or(|t| *t <= self.tick))
            .filter(|b| b.paid || self.can_pay(p, &self.site_cost(b)))
            .filter(|b| {
                let n = crew.get(&b.id).copied().unwrap_or(0);
                n < if b.kind == BK::Wall { 1 } else if free { 4 } else { 8 }
            })
            .min_by_key(|b| (b.born / 200, self.grid.dist(b.cell, at), b.id))
            .map(|b| Work::Build(b.id))
    }

    /// True if a site that can be paid waits for its first builder, and this worker gathers
    /// without an order of its player. It then builds after its load, unless a third of the
    /// workers build already. Without this rule no site would be built while all have work.
    fn site_waits(&self, id: u32) -> bool {
        let u = &self.units[&id];
        let p = u.owner;
        if u.assigned || !u.queue.is_empty() || u.kind != UK::Worker || self.players[p as usize].off & 1 != 0 {
            return false;
        }
        let (mut all, mut busy) = (0, BTreeSet::new());
        let mut builders = 0;
        for u in self.units.values().filter(|u| u.owner == p && u.kind == UK::Worker) {
            all += 1;
            if let Order::Work(Work::Build(b)) = u.order {
                builders += 1;
                busy.insert(b);
            }
        }
        builders * 3 < all
            && self.blds.values().any(|b| {
                b.owner == p
                    && b.pending()
                    && !busy.contains(&b.id)
                    && self.bad.get(&(b.cell, 100)).is_none_or(|t| *t <= self.tick)
                    && (b.paid || self.can_pay(p, &self.site_cost(b)))
            })
    }

    /// The automatic assignment (§9.4, card Q-GEN-049).
    pub fn assign(&mut self, p: u8) {
        let free: Vec<u32> = self
            .units
            .values()
            .filter(|u| {
                // A spy under enemy control takes up work as the enemy's workers do (§12.2).
                let guest = u.kind == UK::Spy
                    && u.enemy_control
                    && !u.cloak
                    && u.inside == 0
                    && self.zone[u.cell as usize] == p
                    && self.fooled(p, u);
                (u.owner == p && u.kind == UK::Worker || guest)
                    && u.order == Order::None
                    && u.carry.is_none()
                    && u.climb == 0
                    && u.fly.is_none()
                    && self.tick >= u.free_since + IDLE_T
                    // A hospital lets a worker go when it is healed.
                    && !(u.hp < u.max
                        && self.blds.get(&u.inside).is_some_and(|b| b.kind == BK::Hospital && b.works()))
                    && (u.hit_at == 0 || self.tick > u.hit_at + 10 * TPS as u32)
            })
            .map(|u| u.id)
            .collect();
        if free.is_empty() {
            return;
        }
        let mut taken = self.claims();
        let pl = &self.players[p as usize];
        let off = pl.off;
        let prio = pl.priority;
        let rank = |k: usize| prio.iter().position(|x| *x as usize == k).unwrap_or(9) as i32;
        // Supply of each resource, with what its workers will bring.
        let mut supply = [0i32; 5];
        for i in 0..5 {
            supply[i] = pl.stock[i] * if i == CRYSTALS { 5 } else { 1 };
        }
        for u in self.units.values().filter(|u| u.owner == p) {
            if let Order::Work(Work::Gather { res, .. }) = u.order {
                supply[res as usize] += 4 * LOAD;
            }
            if let Order::Work(Work::Farm { .. }) = u.order {
                supply[FOOD] += 4 * LOAD;
            }
        }
        for b in self.blds.values().filter(|b| b.owner == p && !b.paid) {
            let c = self.site_cost(b);
            for i in 0..4 {
                supply[i] -= c[i].min(200);
            }
        }
        for id in free.into_iter().take(12) {
            let at = self.units[&id].cell;
            let mut work = None;
            if off & 1 == 0 {
                work = self.open_site(p, at, true);
            }
            if work.is_none() && off & 2 == 0 {
                work = self
                    .jobs
                    .values()
                    .filter(|j| j.owner == p)
                    .find_map(|j| self.next_prism(j, at, &taken));
            }
            if work.is_none() && !self.is_attacked(p) {
                work = self
                    .blds
                    .values()
                    .filter(|b| b.owner == p && b.done && (b.hp < b.max || b.broken) && !b.flooded)
                    .find(|b| {
                        !self.units.values().any(|u| u.order == Order::Work(Work::Repair(b.id)))
                    })
                    .map(|b| Work::Repair(b.id));
            }
            if work.is_none() {
                let mut order: Vec<usize> = (0..5).filter(|i| off >> (i + 2) & 1 == 0).collect();
                let pl = &self.players[p as usize];
                order.retain(|i| pl.stock[*i] < pl.room[*i]);
                // Among the resources that queued work waits for, the list of the player decides.
                order.sort_by_key(|i| (supply[*i].max(-1), rank(i + 2)));
                for res in order {
                    work = self.source_for(p, res, at, &taken);
                    if work.is_none() && res >= ROCK {
                        work = self.uncover(p, res as u8, at, &taken);
                    }
                    if work.is_some() {
                        supply[res] += 4 * LOAD;
                        break;
                    }
                }
            }
            if work.is_none() {
                work = self
                    .blds
                    .values()
                    .filter(|b| b.owner == p && b.kind == BK::Mill && b.works())
                    .find_map(|b| self.plant_site(b.id, &taken));
            }
            if let Some(w) = work {
                if let Some(k) = w.claim() {
                    taken.insert(k);
                }
                if let Work::Farm { granary, farm } = w {
                    self.blds.get_mut(&granary).unwrap().farms[farm as usize].worker = id;
                }
                self.set_work(id, w);
                self.units.get_mut(&id).unwrap().assigned = false;
            }
        }
    }

    /// Sends one worker to the kind of work at the top of the priority list: an idle one, or the
    /// free gatherer that has delivered the least (§9.4).
    pub fn switch_worker(&mut self, p: u8) {
        let taken = self.claims();
        let kind = self.players[p as usize].priority[0];
        let who = self
            .units
            .values()
            .filter(|u| {
                u.owner == p && u.kind == UK::Worker && !u.assigned && u.fly.is_none() && u.climb == 0
            })
            .filter(|u| match u.order {
                Order::None => true,
                Order::Work(Work::Gather { res, .. }) => res + 2 != kind,
                Order::Work(Work::Farm { .. }) => kind != FOOD as u8 + 2,
                _ => false,
            })
            .min_by_key(|u| (u.order != Order::None, u.delivered, u.id))
            .map(|u| (u.id, u.cell));
        let Some((id, at)) = who else {
            self.note(p, "No worker is free to change its work.");
            return;
        };
        let work = match kind {
            0 => self.open_site(p, at, false),
            1 => self.jobs.values().filter(|j| j.owner == p).find_map(|j| self.next_prism(j, at, &taken)),
            k => self.source_for(p, usize::from(k) - 2, at, &taken),
        };
        let Some(w) = work else {
            self.note(p, "There is no such work now.");
            return;
        };
        if let Work::Farm { granary, farm } = w {
            self.blds.get_mut(&granary).unwrap().farms[farm as usize].worker = id;
        }
        self.set_work(id, w);
        self.units.get_mut(&id).unwrap().assigned = true;
    }

    /// Digs down to a known deposit that soil covers: one column at a time (§6.2).
    fn uncover(&mut self, p: u8, res: u8, at: u32, taken: &BTreeSet<(u32, u8)>) -> Option<Work> {
        let store = self.store_for(p, res, at)?;
        let mid = self.blds[&store].cell;
        let want = [0, 0, STONE, ORE, CRYSTAL][res as usize];
        // Nor in or beside the spaces that a combining center keeps for its barracks (§11.2).
        let kept = self.reserved(p);
        let near = |c: u32| self.grid.disc(c, 2).iter().any(|q| kept.contains(q));
        let mut best: Option<(i32, u32, i32)> = None;
        for c in self.grid.disc(mid, REACH) {
            let x = self.map.get(c);
            let k = self.players[p as usize].mem.get(c);
            let t = x.top();
            if k.known >> 15 & 1 == 0 || x.bld != 0 || x.wet(t) {
                continue;
            }
            let Some(l) = (0..t).rev().find(|l| k.known >> l & 1 == 1 && k.column.mat[*l as usize] & 7 == want)
            else {
                continue;
            };
            let z = self.zone[c as usize];
            let busy = taken.iter().any(|q| q.0 == c)
                || self.bad.get(&(c, t as u8 - 1)).is_some_and(|b| *b > self.tick)
                || z != NOBODY && z != p;
            // No pit opens beside a structure.
            if busy || t - 1 - l > 4 || near(c) || self.grid.disc(c, 2).iter().any(|q| self.map.get(*q).bld != 0) {
                continue;
            }
            let k = self.grid.dist(c, mid) + 4 * (t - 1 - l) + (ZERO + 1 - t).max(0) * 2;
            if best.is_none_or(|b| (k, c, l) < b) {
                best = Some((k, c, l));
            }
        }
        if best.is_none() {
            // The outcropping showed where the lode lies: dig there, the highest column first.
            for (m, _) in self.lodes.iter().filter(|x| x.1 == want) {
                let seen = self.players[p as usize].mem.get(*m).known >> 15 & 1 == 1;
                let d = self.grid.dist(*m, mid);
                if !seen || d > REACH {
                    continue;
                }
                for c in self.grid.disc(*m, 2) {
                    let x = self.map.get(c);
                    let t = x.top();
                    let z = self.zone[c as usize];
                    let busy = taken.iter().any(|q| q.0 == c)
                        || self.bad.get(&(c, t as u8 - 1)).is_some_and(|b| *b > self.tick)
                        || z != NOBODY && z != p
                        || self.grid.disc(c, 2).iter().any(|q| self.map.get(*q).bld != 0);
                    if busy || t < 2 || x.wet(t) || near(c) || !(0..t).any(|l| x.kind(l) == want) {
                        continue;
                    }
                    let k = 1000 + d * 8 - t * 4;
                    if best.is_none_or(|b| (k, c, t - 1) < b) {
                        best = Some((k, c, t - 1));
                    }
                }
            }
        }
        let (_, c, l) = best?;
        let t = self.map.get(c).top();
        let m = (l..t).fold(0u16, |m, i| m | 1 << i);
        let id = self.id();
        let prisms = alloc::collections::BTreeMap::from([(c, m)]);
        self.jobs.insert(
            id,
            Job { id, owner: p, fill: false, mine: true, prisms, whole: Default::default(), pile: u32::MAX, blocked_until: 0 },
        );
        Some(Work::Dig { job: id, cell: c, li: t as u8 - 1 })
    }

    fn source_for(&self, p: u8, res: usize, at: u32, taken: &BTreeSet<(u32, u8)>) -> Option<Work> {
        if res == FOOD {
            for b in self.blds.values().filter(|b| b.owner == p && b.kind == BK::Granary && b.works()) {
                for (i, f) in b.farms.iter().enumerate() {
                    let busy = self.units.get(&f.worker).is_some_and(|u| {
                        u.order == Order::Work(Work::Farm { granary: b.id, farm: i as u8 })
                    });
                    if !busy && !f.cells.is_empty() {
                        return Some(Work::Farm { granary: b.id, farm: i as u8 });
                    }
                }
            }
        }
        let store = self.store_for(p, res as u8, at)?;
        self.find_source(p, res as u8, self.blds[&store].cell, REACH, taken)
    }
}
