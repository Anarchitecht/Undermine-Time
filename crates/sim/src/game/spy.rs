//! Spies (§12), charges and stasis bombs (§12.4).

use super::path::{Go, Goal, Scratch};
use super::tune::*;
use super::world::*;
use alloc::collections::BTreeMap;
use alloc::vec::Vec;

impl World {
    /// Shows an uncloaked spy as a spy to the enemies that see it act.
    fn caught(&mut self, id: u32) {
        let u = &self.units[&id];
        let seen = (0..self.players.len() as u8)
            .any(|p| self.enemies(p, u.owner) && self.players[p as usize].vis[u.cell as usize] != 0);
        if seen && !u.cloak {
            let t = self.tick + SEEN_T;
            self.units.get_mut(&id).unwrap().seen_until = t;
        }
    }

    /// True if the player has a time tower that works: the spies draw their crystals from it (§12.2).
    pub fn has_link(&self, p: u8) -> bool {
        self.blds.values().any(|b| b.owner == p && b.kind == BK::TimeTower && b.works())
    }

    fn spend_link(&mut self, p: u8, n: i32) -> bool {
        self.has_link(p) && self.spend_crystals(p, n)
    }

    /// Once a second: what saboteurs gathered can be bought only while one of them goes on
    /// working in an enemy's zone (§12.2).
    pub fn black_tick(&mut self) {
        for p in 0..self.players.len() as u8 {
            if self.players[p as usize].black == [0; 5] {
                continue;
            }
            let works = self.units.values().any(|u| {
                let z = self.zone[u.cell as usize];
                u.owner == p
                    && u.kind == UK::Spy
                    && u.sabotage
                    && matches!(u.order, Order::Work(_))
                    && z != NOBODY
                    && !self.friends(z, p)
            });
            if !works {
                self.players[p as usize].black = [0; 5];
                self.note(p, "No saboteur works any more: the stock of the black market is gone.");
            }
        }
    }

    pub fn spy(&mut self, s: &mut Scratch, id: u32) {
        let now = self.tick;
        let u = &self.units[&id];
        let (p, cell) = (u.owner, u.cell);
        if u.cloak && (now + id).is_multiple_of(TPS as u32) && !self.spend_link(p, 1) {
            self.units.get_mut(&id).unwrap().cloak = false;
            self.note(p, "A spy is visible again: no time crystals are left.");
        }
        if (now + id).is_multiple_of(10) {
            self.detect(s, id);
        }
        let u = &self.units[&id];
        if let Order::Phase(to) = u.order {
            if u.inside != 0 {
                self.step_out(id);
            }
            self.phase(id, to);
            return;
        }
        if u.phase_t != 0 {
            // Another order ends the phasing: a solid pushes the spy out.
            self.push_out(id);
        }
        if self.common(s, id) {
            return;
        }
        let u = &self.units[&id];
        if u.strike != 0
            && let Some(t) = u.target
        {
            self.strike(id, t);
            return;
        }
        match u.order.clone() {
            Order::Attack(Target::Unit(v)) => {
                let ok = self.units.get(&v).is_some_and(|v| v.kind == UK::Spy && self.sees(p, v));
                if !ok {
                    self.finish(id);
                } else if u.next.is_some() || !self.strike(id, Target::Unit(v)) {
                    let g = Goal::Within(self.units[&v].cell, 1);
                    self.go(s, id, g);
                } else {
                    self.caught(id);
                }
            }
            Order::Convert(t, secs) => self.convert(s, id, t, secs),
            Order::Heal(v) => {
                let Some(v) = self.units.get(&v).filter(|v| v.hp < v.max) else {
                    self.finish(id);
                    return;
                };
                let (vid, c) = (v.id, v.cell);
                if self.go(s, id, Goal::Within(c, 1)) == Go::There {
                    let k = 5 * HP / TPS * i32::from(self.units[&id].spies);
                    let v = self.units.get_mut(&vid).unwrap();
                    v.hp = (v.hp + k).min(v.max);
                }
            }
            Order::Inspect => self.inspect(s, id),
            Order::Charge(c) => self.set_charge(s, id, c),
            Order::Join(v) => {
                let Some(o) = self.units.get(&v).filter(|v| v.kind == UK::Spy && v.owner == p) else {
                    self.finish(id);
                    return;
                };
                let c = o.cell;
                if self.go(s, id, Goal::Within(c, 1)) == Go::There {
                    let a = self.units.remove(&id).unwrap();
                    let o = self.units.get_mut(&v).unwrap();
                    // The combo spy holds the crystals of all (§12.2).
                    let held = i32::from(a.level) + a.goods[CRYSTALS] + i32::from(o.level) + o.goods[CRYSTALS];
                    o.goods[CRYSTALS] = held - i32::from(o.level.min(a.level));
                    o.spies = (o.spies + a.spies).min(3);
                    o.boom += a.boom;
                    o.hp += a.hp;
                    o.max += a.max;
                    o.level = o.level.min(a.level);
                }
            }
            Order::Toggle(b) => {
                // A spy works a sluice in its owner's zone while nobody recognises it (§7.8).
                let ok = self.blds.get(&b).is_some_and(|x| {
                    self.friends(x.owner, p)
                        || x.owner != NOBODY && self.zone[x.cell as usize] == x.owner && self.fooled(x.owner, u)
                });
                if !ok {
                    self.note(p, "A spy works a sluice only in the zone of its owner, and only while it is not recognised.");
                    self.finish(id);
                } else if self.go(s, id, Goal::Beside(b)) == Go::There {
                    let x = self.blds.get_mut(&b).unwrap();
                    if x.kind == BK::Sluice {
                        x.mode = u8::from(x.mode != 1);
                    }
                    self.finish(id);
                }
            }
            Order::Work(w) => {
                if u.inside != 0 {
                    self.step_out(id);
                }
                self.labour(s, id, w);
            }
            Order::None if u.carry.is_some() => self.deliver(s, id, None),
            Order::None => {
                if u.next.is_some() {
                    self.advance(s, id);
                }
            }
            _ => self.finish(id),
        }
        let _ = cell;
    }

    /// A spy recognises other spies beside it, and those that convert within its sight.
    fn detect(&mut self, s: &Scratch, id: u32) {
        let u = &self.units[&id];
        let (p, cell, r) = (u.owner, u.cell, u.sight());
        let now = self.tick;
        for v in self.around(s, cell, r) {
            let v = &self.units[&v];
            if v.kind != UK::Spy || v.cloak || !self.enemies(p, v.owner) {
                continue;
            }
            let near = self.grid.dist(cell, v.cell) <= 1;
            let busy = matches!(v.order, Order::Convert(..)) && v.t > 0;
            let vid = v.id;
            let v = self.units.get_mut(&vid).unwrap();
            if near {
                v.known |= 1 << p.min(7);
            } else if busy {
                v.seen_until = v.seen_until.max(now + 20);
            }
        }
    }

    /// Walks up to each person that looks like an own worker in turn (§12.2).
    fn inspect(&mut self, s: &mut Scratch, id: u32) {
        let u = &self.units[&id];
        let p = u.owner;
        let next = self
            .units
            .values()
            .filter(|v| v.id != id && matches!(v.kind, UK::Worker | UK::Spy) && !v.cloak)
            .filter(|v| (v.owner == p && v.kind == UK::Worker) || self.zone[v.cell as usize] == p)
            .filter(|v| v.inside == 0 && v.fly.is_none() && !u.asked.contains(&v.id))
            .min_by_key(|v| (self.grid.dist(v.cell, u.cell), v.id))
            .map(|v| (v.id, v.cell));
        let Some((v, c)) = next else {
            self.units.get_mut(&id).unwrap().asked.clear();
            self.finish(id);
            self.note(p, "The spy has inspected everyone.");
            return;
        };
        match self.go(s, id, Goal::Within(c, 1)) {
            Go::There => {
                let u = self.units.get_mut(&id).unwrap();
                u.t += 1;
                if u.t >= INSPECT_T {
                    u.t = 0;
                    u.asked.push(v);
                    let v = self.units.get_mut(&v).unwrap();
                    if v.kind == UK::Spy && v.owner != p {
                        v.known |= 1 << p.min(7);
                        self.note(p, "Your spy has found an enemy spy.");
                        self.alarm(p, c);
                    }
                }
            }
            Go::No => self.units.get_mut(&id).unwrap().asked.push(v),
            Go::Going => {}
        }
    }

    fn convert(&mut self, s: &mut Scratch, id: u32, t: Target, secs: u32) {
        let u = &self.units[&id];
        let (p, k) = (u.owner, COMBO[u.spies.min(3) as usize]);
        let (goal, owner, base) = match t {
            Target::Unit(v) => match self.units.get(&v) {
                Some(v) if !self.friends(v.owner, p) && v.kind != UK::Mutant && v.kind != UK::Carrier => {
                    (Goal::Within(v.cell, 1), v.owner, SPY_CONVERT_T)
                }
                _ => {
                    self.finish(id);
                    return;
                }
            },
            Target::Building(b, _) => match self.blds.get(&b) {
                Some(x) if x.kind == BK::Sluice => {
                    self.note(p, "A sluice gate is not converted: a spy opens and closes it.");
                    self.finish(id);
                    return;
                }
                Some(x) if x.done && !self.friends(x.owner, p) => {
                    let short = x.owner != NOBODY
                        && (!self.has_link(p) || self.players[p as usize].stock[CRYSTALS] < secs.clamp(1, 600) as i32);
                    // Spies that stayed inside block a conversion by as few or fewer (§12.5).
                    let guard = i32::from(u.spies) <= self.guards(b, p);
                    let text = if short {
                        "A conversion needs a time tower and 1 time crystal for each second."
                    } else if guard {
                        "Enemy spies inside block the conversion. It takes more spies in one."
                    } else {
                        ""
                    };
                    if !text.is_empty() {
                        self.note(p, text);
                        self.finish(id);
                        return;
                    }
                    (Goal::Beside(b), x.owner, SPY_BUILDING_T)
                }
                _ => {
                    self.finish(id);
                    return;
                }
            },
        };
        match self.go(s, id, goal) {
            Go::There => {}
            Go::No => {
                self.finish(id);
                return;
            }
            Go::Going => return,
        }
        let need = base * 1000 / k / if owner == NOBODY { NEUTRAL_FACTOR } else { 1 };
        let u = self.units.get_mut(&id).unwrap();
        u.t += 1;
        if u.t < need {
            return;
        }
        u.t = 0;
        match t {
            Target::Unit(v) => {
                let v = self.units.get_mut(&v).unwrap();
                v.owner = p;
                v.order = Order::None;
                v.queue.clear();
                v.target = None;
                v.path.clear();
                let (c, vid, b) = (v.cell, v.id, v.inside);
                if b != 0 {
                    self.step_out(vid);
                }
                self.alarm(owner, c);
                self.note(p, "A unit has changed sides.");
            }
            Target::Building(b, _) => {
                let n = secs.clamp(1, 600) as i32;
                if owner != NOBODY && !self.spend_link(p, n) {
                    self.note(p, "The conversion needs 1 time crystal for each second.");
                    self.finish(id);
                    return;
                }
                let c = self.blds[&b].cell;
                let anchor = matches!(self.blds[&b].kind, BK::Center | BK::TimeTower);
                // The spies that held the building die inside (§12.5).
                for v in self.blds[&b].inside.clone() {
                    if let Some(v) = self.units.get_mut(&v).filter(|v| v.kind == UK::Spy && v.owner == owner) {
                        v.hp = 0;
                    }
                }
                self.change_owner(b, p);
                self.turn_out(b);
                if owner == NOBODY {
                    if anchor {
                        // The walls of an eliminated player go with its city center (§5.8).
                        self.zones();
                        let area: Vec<u32> =
                            (0..self.grid.len() as u32).filter(|c| self.zone[*c as usize] == p).collect();
                        self.take_area(p, &area);
                    }
                } else {
                    let end = self.tick + n as u32 * TPS as u32;
                    // The first owner stays the one to which the building returns; a building
                    // that comes back to it by its own spies stays with it.
                    let x = self.blds.get_mut(&b).unwrap();
                    let first = x.back.map_or(owner, |k| k.0);
                    x.back = (first != p).then_some((first, end));
                    self.alarm(owner, c);
                }
                self.note(p, "A building has changed sides.");
            }
        }
        self.finish(id);
    }

    /// The number of spies inside a structure that hold it against player `p`.
    fn guards(&self, b: u32, p: u8) -> i32 {
        let Some(b) = self.blds.get(&b) else { return 0 };
        b.inside
            .iter()
            .filter_map(|i| self.units.get(i))
            .filter(|v| v.kind == UK::Spy && v.owner == b.owner && !self.friends(v.owner, p))
            .map(|v| i32::from(v.spies))
            .sum()
    }

    /// Straight through walls and ground, at walking speed (§12.2).
    fn phase(&mut self, id: u32, to: u32) {
        let (goal, gf) = split(to);
        let u = &self.units[&id];
        let (p, cell) = (u.owner, u.cell);
        let gz = if gf == ROOF { self.map.get(goal).top() } else { i32::from(gf) };
        let z = if u.f == ROOF { self.map.get(cell).top() } else { i32::from(u.f) };
        if u.phase_t == 0 && (!self.has(p, Tech::Phasing) || u.level < 2) {
            self.note(p, "Phasing needs its research and a spy with 2 crystals.");
            self.finish(id);
            return;
        }
        let solid = self.map.get(cell).solid(z)
            || u.f != ROOF && self.on(cell).is_some_and(|b| z >= b.base && z < b.top());
        let u = self.units.get_mut(&id).unwrap();
        u.path.clear();
        if solid {
            u.phase_t = u.phase_t.max(0) + 1;
            let k = u.phase_t;
            if k % TPS == 1 && !self.spend_link(p, k / TPS + 1) {
                // Without crystals the solid pushes the spy out at the surface.
                self.push_out(id);
                self.finish(id);
                self.note(p, "The spy ran out of time crystals inside a solid.");
                return;
            }
            self.caught(id);
        } else {
            // In the open: phasing goes on, and the next solid is paid for from its first second.
            u.phase_t = -1;
        }
        let u = self.units.get_mut(&id).unwrap();
        u.prog += WALK;
        if u.prog < STEP {
            return;
        }
        u.prog = 0;
        u.next = None;
        let d = self.grid.dist(cell, goal);
        let nz = z + (gz - z).clamp(-1, 1) * i32::from((gz - z).abs() >= d.min(1));
        let line = self.grid.line(cell, goal);
        let c = line.get(1).copied().unwrap_or(goal);
        let u = self.units.get_mut(&id).unwrap();
        u.cell = c;
        u.f = nz as u8;
        if c == goal && (nz == gz || d == 0 && nz == gz) {
            self.push_out(id);
            self.finish(id);
        }
    }

    /// Ends the phasing of a spy: one inside a solid comes out on top of it.
    fn push_out(&mut self, id: u32) {
        let (c, f) = split(self.units[&id].node());
        let x = self.map.get(c);
        let house = self.on(c).is_some_and(|b| !b.under() && f != ROOF && i32::from(f) >= b.base);
        let (q, g) = if house || f != ROOF && x.solid(i32::from(f)) { split(self.foot(c)) } else { (c, f) };
        let u = self.units.get_mut(&id).unwrap();
        (u.cell, u.f, u.phase_t, u.next) = (q, g, 0, None);
        self.lower_units(q);
    }

    // ---- charges ----

    /// Plans a charge; the spy then goes to it and sets it.
    #[allow(clippy::too_many_arguments)]
    pub fn plan_charge(
        &mut self,
        id: u32,
        prisms: BTreeMap<u32, u16>,
        at: u32,
        warp: Option<u32>,
        stasis: Option<(i32, i32)>,
        queue: bool,
    ) {
        let u = &self.units[&id];
        let (p, cell) = (u.owner, u.cell);
        let n: i32 = prisms.values().map(|m| m.count_ones() as i32).sum();
        let err = if stasis.is_none() && (n == 0 || n > u.boom) {
            Some("The charge holds more prisms than the spy has explosive for.")
        } else if stasis.is_none() && !is_box(self, &prisms) && !self.has(p, Tech::Shaped) {
            Some("Free shapes need the research item Shaped charges.")
        } else if warp.is_some() && (!self.has(p, Tech::Warp) || u.level < 4) {
            Some("A warp explosion needs its research and a spy with 4 crystals.")
        } else if stasis.is_some() && (!self.has(p, Tech::Stasis) || u.level < 3) {
            Some("A stasis bomb needs its research and a spy with 3 crystals.")
        } else {
            None
        };
        if let Some(e) = err {
            self.note(p, e);
            return;
        }
        // The spot: a prism of the shape that the spy can touch.
        let mut spot = (*prisms.keys().next().unwrap_or(&cell), 255u8);
        let mut best = i32::MAX;
        for (&c, &m) in &prisms {
            let x = self.map.get(c);
            for li in 0..LEVELS as i32 {
                if m >> li & 1 == 0 {
                    continue;
                }
                let open = !x.solid(li + 1) || self.grid.nbs(c).any(|q| !self.map.get(q).solid(li));
                let d = self.grid.dist(c, cell) * 4 + i32::from(!x.solid(li)) - li;
                if open && d < best {
                    best = d;
                    spot = (c, li as u8);
                }
            }
        }
        if spot.1 == 255 && stasis.is_none() {
            self.note(p, "No part of the shape can be reached: dig to it, or phase.");
            return;
        }
        let c = self.id();
        self.charges.insert(c, Charge { id: c, owner: p, cell: spot.0, prisms, at, spot, warp, stasis, armed: false });
        let u = self.units.get_mut(&id).unwrap();
        if queue && u.order != Order::None {
            u.queue.push(Order::Charge(c));
        } else {
            u.order = Order::Charge(c);
            u.queue.clear();
            u.path_to = 0;
        }
    }

    fn set_charge(&mut self, s: &mut Scratch, id: u32, cid: u32) {
        let Some(c) = self.charges.get(&cid).filter(|c| !c.armed) else {
            self.finish(id);
            return;
        };
        let (cell, li) = (c.spot.0, i32::from(c.spot.1));
        let near = self.grid.dist(self.units[&id].cell, cell) <= 1;
        let g = if li < LEVELS as i32 && self.map.get(cell).solid(li) && self.map.get(cell).bld == 0 {
            Goal::Reach(cell, li)
        } else {
            Goal::Within(cell, 1)
        };
        match self.go(s, id, g) {
            Go::Going => return,
            Go::No if !near => {
                let p = self.units[&id].owner;
                self.charges.remove(&cid);
                self.note(p, "The spy cannot reach the place of the charge.");
                self.finish(id);
                return;
            }
            _ => {}
        }
        let u = self.units.get_mut(&id).unwrap();
        u.t += 1;
        if u.t < 2 * TPS {
            return;
        }
        u.t = 0;
        let p = u.owner;
        let c = self.charges.get(&cid).unwrap();
        let n: i32 = c.prisms.values().map(|m| m.count_ones() as i32).sum();
        if let Some((r, secs)) = c.stasis {
            let area = 3 * r * (r + 1) + 1;
            if !self.spend_link(p, area * secs) {
                self.charges.remove(&cid);
                self.note(p, "Not enough time crystals for this stasis bomb.");
                self.finish(id);
                return;
            }
        } else {
            let u = self.units.get_mut(&id).unwrap();
            if u.boom < n {
                self.charges.remove(&cid);
                self.finish(id);
                return;
            }
            u.boom -= n;
        }
        let now = self.tick;
        let c = self.charges.get_mut(&cid).unwrap();
        c.armed = true;
        if c.at != u32::MAX {
            c.at += now;
        }
        self.caught(id);
        self.finish(id);
    }

    pub fn charges_tick(&mut self) {
        let now = self.tick;
        let ids: Vec<u32> = self
            .charges
            .values()
            .filter(|c| c.armed)
            .filter(|c| {
                c.at <= now
                    || c.at == u32::MAX
                        && self.units.values().any(|u| {
                            self.enemies(u.owner, c.owner)
                                && u.fly.is_none()
                                && self.grid.dist(u.cell, c.cell) <= PROXIMITY
                                && (i32::from(u.f.min(LEVELS as u8)) - i32::from(c.spot.1)).abs() <= 3
                        })
            })
            .map(|c| c.id)
            .collect();
        for id in ids {
            let c = self.charges.remove(&id).unwrap();
            if let Some((r, secs)) = c.stasis {
                let end = now + (secs * TPS) as u32;
                for u in self.units.values_mut() {
                    if self.grid.dist(u.cell, c.cell) <= r {
                        u.stasis = end;
                    }
                }
                self.event(Event::Blast { cell: c.cell, li: 255, n: r as u16 });
            } else {
                self.explode(&c);
            }
        }
        if now.is_multiple_of(200) {
            // A plan whose spy is gone is dropped.
            let live: Vec<u32> = self
                .units
                .values()
                .flat_map(|u| core::iter::once(&u.order).chain(&u.queue))
                .filter_map(|o| if let Order::Charge(c) = o { Some(*c) } else { None })
                .collect();
            self.charges.retain(|id, c| c.armed || live.contains(id));
        }
    }

    fn explode(&mut self, c: &Charge) {
        let warp = c.warp.filter(|w| {
            let ok = self.zone[*w as usize] == c.owner && self.map.get(*w).bld == 0;
            ok && self.spend_link(c.owner, 1)
        });
        let mut soil = 0;
        let mut hit: BTreeMap<u32, i32> = BTreeMap::new();
        let mut n = 0u16;
        for (&q, &m) in &c.prisms {
            if let Some(b) = self.on(q) {
                let k = (0..32).filter(|l| *l < 15 && m >> l & 1 == 1 && *l >= b.base && *l < b.top()).count();
                if k > 0 {
                    *hit.entry(b.id).or_insert(0) += k as i32;
                }
            }
            let x = self.map.at(q);
            x.uw &= !m;
            for li in (0..LEVELS as i32).rev() {
                if m >> li & 1 == 1 {
                    n += 1;
                    let (k, ..) = self.take_prism(q, li);
                    soil += i32::from(k != OPEN);
                }
            }
            let ids: Vec<u32> = self
                .units
                .values()
                .filter(|u| u.cell == q && u.fly.is_none() && u.inside == 0)
                .filter(|u| {
                    // The prism in which it stands, or the one under its feet.
                    let z = if u.f == ROOF { self.level_of(u.node()) } else { i32::from(u.f) };
                    (z - 1..=z).any(|l| (0..LEVELS as i32).contains(&l) && m >> l & 1 == 1)
                })
                .map(|u| u.id)
                .collect();
            for u in ids {
                self.hurt(u, 70, Some(c.owner));
                let o = self.units[&u].owner;
                self.alarm(o, q);
            }
        }
        for (b, k) in hit {
            let Some(b) = self.blds.get_mut(&b) else { continue };
            // A structure loses the hit points of the part that the blast takes away.
            let all = b.cells.len() as i32 * b.h.max(1);
            b.hp -= (i64::from(b.max) * i64::from(k) * 2 / i64::from(all.max(1))) as i32;
            b.last_hit = c.owner;
            let (id, o, cell, dead) = (b.id, b.owner, b.cell, b.hp <= 0);
            self.alarm(o, cell);
            if dead {
                self.destroy(id);
            }
        }
        for &q in c.prisms.keys() {
            self.lower_units(q);
        }
        if let Some(w) = warp {
            for _ in 0..soil {
                self.put_soil(w, 0, 0);
                self.settle();
            }
            self.event(Event::Portal { cell: w });
        } else {
            // One prism on each cell of the ring around the footprint, then on the next ring
            // outward, until every prism has landed (§12.4).
            let mut done: BTreeMap<u32, ()> = c.prisms.keys().map(|q| (*q, ())).collect();
            let mut ring: Vec<u32> = c.prisms.keys().copied().collect();
            while soil > 0 && !ring.is_empty() {
                let mut next = Vec::new();
                for q in ring {
                    for z in self.grid.nbs(q) {
                        if done.insert(z, ()).is_none() {
                            next.push(z);
                        }
                    }
                }
                for &q in &next {
                    if soil > 0 && self.map.get(q).bld == 0 {
                        self.put_soil(q, 0, 0);
                        soil -= 1;
                    }
                }
                ring = next;
            }
        }
        self.event(Event::Blast { cell: c.cell, li: c.spot.1, n });
    }
}

/// True if a set of prisms is a box of whole rows, columns and levels (§12.4).
pub fn is_box(w: &World, p: &BTreeMap<u32, u16>) -> bool {
    let Some(m) = p.values().next() else { return false };
    if p.values().any(|x| x != m) || (m >> m.trailing_zeros()).count_ones() != 16 - (m >> m.trailing_zeros()).leading_zeros() {
        return false;
    }
    let mut rows: BTreeMap<i32, (i32, i32, i32)> = BTreeMap::new();
    for c in p.keys() {
        let (x, y) = w.grid.xy(*c);
        let r = rows.entry(y).or_insert((x, x, 0));
        *r = (r.0.min(x), r.1.max(x), r.2 + 1);
    }
    let n = rows.values().next().unwrap().2;
    let (a, b) = (*rows.keys().next().unwrap(), *rows.keys().last().unwrap());
    let lo = rows.values().map(|r| r.0).min().unwrap();
    b - a + 1 == rows.len() as i32
        && rows.values().all(|r| r.2 == n && r.1 - r.0 + 1 == n && r.0 - lo <= 1)
}
