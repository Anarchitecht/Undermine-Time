//! Digging, piles, slides, support and collapse (§6), and water (§7).

use super::grid::DIRS;
use super::tune::*;
use super::world::*;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::vec::Vec;

impl World {
    /// Marks a cell whose ground has changed.
    pub fn touch(&mut self, c: u32) {
        self.water_on = true;
        self.slide.insert(c);
        self.support.insert(c);
        for n in self.grid.nbs(c) {
            self.slide.insert(n);
            self.support.insert(n);
        }
    }

    /// True if the place on floor `f` of a cell is full of water up to a ceiling (§7.6).
    pub fn drowned(&self, c: u32, f: i32) -> bool {
        let x = self.map.get(c);
        x.wet(f) && !x.sky(f) && x.solid(x.swim(f))
    }

    /// The prisms of a cell that workers may dig or fill. Under a structure the prism on which it
    /// stands stays, and so does the underground part of a wall (§5.3, §6.5).
    pub fn diggable(&self, c: u32) -> u16 {
        let free = 0x7FFF & !self.map.get(c).uw;
        let Some(b) = self.on(c) else { return free };
        let low = (1u16 << (b.base - 1).clamp(0, 15)) - 1;
        let over = if b.under() { 0x7FFF & !((1u32 << (b.top() + 1).clamp(0, 15)) - 1) as u16 } else { 0 };
        free & (low | over)
    }

    /// The surface of a cell changed: what grew on it is gone.
    fn bare(&mut self, c: u32) {
        let x = self.map.at(c);
        (x.tree, x.wood, x.forage, x.bare) = (0, 0, 0, true);
        if x.farm != 0 {
            let g = core::mem::take(&mut x.farm);
            if let Some(b) = self.blds.get_mut(&g) {
                for f in &mut b.farms {
                    f.cells.retain(|q| *q != c);
                }
            }
        }
    }

    /// Takes a prism out of the ground; gives its material and the rubble it records.
    pub fn take_prism(&mut self, c: u32, li: i32) -> (u8, i32, i32) {
        let x = *self.map.get(c);
        if !(0..LEVELS as i32).contains(&li) || x.mat[li as usize] == OPEN {
            return (OPEN, 0, 0);
        }
        if li == x.top() - 1 {
            self.bare(c);
        }
        self.map.at(c).mat[li as usize] = OPEN;
        let (s, m) = self.rubble.remove(&(c, li as u8)).unwrap_or((0, 0));
        self.touch(c);
        (x.mat[li as usize] & 7, s, m)
    }

    /// Puts one prism of soil on top of a cell (§6.3). Soil on a full cell, or on a cell with a
    /// structure, goes to the nearest cell that takes it. Only soil that slides covers a building.
    pub fn put_soil(&mut self, c: u32, s: i32, m: i32) {
        self.lay_soil(c, s, m, false);
    }

    fn lay_soil(&mut self, c: u32, s: i32, m: i32, slides: bool) {
        let mut to = None;
        'find: for r in 0..12 {
            let mut ring = Vec::new();
            self.grid.ring(c, r, &mut ring);
            for q in ring {
                let shut = self.on(q).is_some_and(|b| {
                    // Soil comes to rest on a building only when it slides from a higher pile
                    // beside it (§6.3).
                    let high = self.grid.nbs(q).any(|n| self.map.get(n).top() > b.top());
                    !b.under() && (!slides || b.kind.is_fort() || !high)
                });
                if !shut && self.map.get(q).top() < LEVELS as i32 {
                    to = Some(q);
                    break 'find;
                }
            }
        }
        let Some(c) = to else { return };
        if let Some(b) = self.on(c).filter(|b| !b.under()).map(|b| b.id) {
            self.destroy(b);
        }
        self.bare(c);
        let li = self.map.get(c).top();
        self.fill(c, li, s, m);
        if slides {
            for j in self.jobs.values_mut() {
                if j.whole.get(&c).is_some_and(|m| m >> li & 1 == 1) {
                    *j.prisms.entry(c).or_insert(0) |= 1 << li;
                }
            }
        }
        let f = li as u8;
        for u in self.units.values_mut() {
            if u.cell == c && u.f >= f && u.f < ROOF && u.fly.is_none() && u.inside == 0 {
                u.f = f + 1;
            }
        }
    }

    /// Fills one open prism with soil; its water leaves it.
    pub fn fill(&mut self, c: u32, li: i32, s: i32, m: i32) {
        let x = self.map.at(c);
        x.mat[li as usize] = SOIL | if s + m > 0 { RUBBLE } else { 0 };
        let wet = x.water >> li & 1 == 1;
        x.water &= !(1 << li);
        x.mud = 0;
        if s + m > 0 {
            self.rubble.insert((c, li as u8), (s, m));
        }
        if wet {
            self.displace(c, li);
        }
        self.touch(c);
    }

    /// Water that soil has displaced goes to the lowest dry prism at the edge of its body of
    /// water, so that filling a bed makes the water around it rise (§7.1).
    fn displace(&mut self, c: u32, li: i32) {
        let next = |w: &World, c: u32, l: i32| -> Vec<(u32, i32)> {
            let mut v: Vec<(u32, i32)> = w.grid.nbs(c).map(|q| (q, l)).collect();
            v.extend([(c, l - 1), (c, l + 1)]);
            v.retain(|(q, k)| (0..LEVELS as i32).contains(k) && !w.dams(*q, *k));
            v
        };
        let mut seen: BTreeMap<(u32, i32), ()> = BTreeMap::from([((c, li), ())]);
        let mut list = alloc::vec![(c, li)];
        let mut best: Option<(i32, u32)> = None;
        let mut i = 0;
        while i < list.len() && list.len() < 3000 {
            let (q, l) = list[i];
            i += 1;
            for (z, k) in next(self, q, l) {
                if self.map.get(z).wet(k) {
                    if seen.insert((z, k), ()).is_none() {
                        list.push((z, k));
                    }
                } else if self.airy(z, k) && best.is_none_or(|b| (k, z) < b) {
                    best = Some((k, z));
                }
            }
        }
        // Displaced water does not rise over the natural level −1 (card HX33-LEVEL).
        if let Some((l, z)) = best.filter(|b| b.0 < ZERO || li >= ZERO) {
            self.wetten(z, l);
        }
    }

    /// Terrain settling (§6.3): soil slides to the lowest neighbour until every slope is at most
    /// 1 level, at most `SLIDES_MAX` slides in one update.
    pub fn settle(&mut self) {
        let mut n = 0;
        let mut first = 0;
        // The soil of the spaces that a combining center keeps for its barracks is packed: it does
        // not slide into a pit beside it (§11.2).
        let mut packed = BTreeSet::new();
        if !self.slide.is_empty() {
            for b in self.blds.values().filter(|b| b.kind == BK::Combining) {
                for x in self.open_plots(b) {
                    packed.insert(x.lane);
                    packed.extend(self.grid.disc(x.cell, 1));
                }
            }
        }
        while let Some(c) = self.slide.pop_first() {
            if packed.contains(&c) {
                continue;
            }
            let x = *self.map.get(c);
            let t = x.top();
            if t == 0
                || x.mat[t as usize - 1] & 7 != SOIL
                || self.on(c).is_some_and(|b| !b.under())
            {
                continue;
            }
            // The timber of a dug space holds its roof: up to 3 levels over it never slide (§6.2).
            // So does the roof of a space that workers are about to dig.
            let plan = self.jobs.values().filter_map(|j| j.whole.get(&c)).fold(0, |m, p| m | p);
            let open = |l: i32| x.mat[l as usize] == OPEN || plan >> l & 1 == 1;
            if !open(t - 1) && (1..=ROOF_HELD).any(|k| t > k && open(t - 1 - k)) {
                continue;
            }
            let low = self
                .grid
                .nbs(c)
                .filter_map(|q| match self.on(q) {
                    Some(b) if b.kind.is_fort() || b.kind == BK::Sluice => None,
                    Some(b) if !b.under() => Some((b.top(), q)),
                    _ => Some((self.map.get(q).top(), q)),
                })
                .min();
            if let Some((h, q)) = low
                && t - h > 1
            {
                let (_, s, m) = self.take_prism(c, t - 1);
                // Soil that has slid away needs no digging any more.
                let jobs: Vec<u32> = self.jobs.values().filter(|j| !j.fill).map(|j| j.id).collect();
                for j in jobs {
                    self.job_done(j, c, t as u8 - 1);
                }
                self.lay_soil(q, s, m, true);
                self.lower_units(c);
                if n == 0 {
                    first = c;
                }
                n += 1;
                if n >= SLIDES_MAX {
                    break;
                }
            }
        }
        if n > 0 {
            self.event(Event::Slide { cell: first, n: n as u16 });
        }
    }

    /// Units whose ground is gone fall to the ground below and take fall damage (§10.5).
    pub fn lower_units(&mut self, c: u32) {
        let x = *self.map.get(c);
        let ids: Vec<u32> = self
            .units
            .values()
            .filter(|u| {
                u.cell == c && u.fly.is_none() && u.inside == 0 && u.f < ROOF && u.phase_t == 0
            })
            .filter(|u| !x.solid(i32::from(u.f) - 1))
            .map(|u| u.id)
            .collect();
        for id in ids {
            let f = i32::from(self.units[&id].f);
            let mut g = f;
            while g > 0 && !x.solid(g - 1) {
                g -= 1;
            }
            let wet = x.wet(g);
            let u = self.units.get_mut(&id).unwrap();
            u.f = g as u8;
            u.next = None;
            if f - g > 1 && !wet {
                self.hurt(id, (f - g) * FALL_PCT, None);
            }
        }
    }

    /// Damage as a share of the greatest hit points, in percent.
    pub fn hurt(&mut self, id: u32, pct: i32, by: Option<u8>) {
        if let Some(u) = self.units.get_mut(&id) {
            let half = if u.kind == UK::Spy { 2 } else { 1 };
            u.hp -= u.max / 100 * pct / half;
            if let Some(p) = by {
                u.last_hit = p;
            }
        }
    }

    // ---- support (§6.5) ----

    /// The footprint of a structure and the ring around it.
    pub fn support_zone(&self, cells: &[u32]) -> (Vec<u32>, bool) {
        let mut z: Vec<u32> = cells.to_vec();
        let mut edge = false;
        for &c in cells {
            for d in 0..DIRS {
                match self.grid.nb(c, d) {
                    Some(q) if !z.contains(&q) => z.push(q),
                    None => edge = true,
                    _ => {}
                }
            }
        }
        (z, edge)
    }

    /// True if a column holds up a structure of height `h` that stands on floor `base`.
    pub fn holds(&self, c: u32, base: i32, h: i32) -> bool {
        let x = self.map.get(c);
        (0..(base - h).max(0)).all(|li| x.solid(li))
    }

    pub fn check_support(&mut self) {
        let mut ids: Vec<u32> = Vec::new();
        while let Some(c) = self.support.pop_first() {
            let b = self.map.get(c).bld;
            if b != 0 && !ids.contains(&b) {
                ids.push(b);
            }
            for q in self.grid.nbs(c) {
                let b = self.map.get(q).bld;
                if b != 0 && !ids.contains(&b) {
                    ids.push(b);
                }
            }
        }
        ids.sort_unstable();
        for id in ids {
            let Some(b) = self.blds.get(&id) else { continue };
            if b.under() {
                continue;
            }
            let (z, _) = self.support_zone(&b.cells);
            if z.iter().any(|c| self.holds(*c, b.base, b.full_height())) {
                continue;
            }
            self.collapse(id, &z);
        }
    }

    fn collapse(&mut self, id: u32, zone: &[u32]) {
        let b = self.blds[&id].clone();
        let mut sunk = 0;
        for &c in zone {
            let on = self.map.get(c).bld;
            if on != 0 && on != id {
                continue;
            }
            let k = self.compact(c, b.base);
            if b.cells.contains(&c) {
                sunk = sunk.max(k);
            }
        }
        let base = b.base - sunk;
        let around = zone
            .iter()
            .filter(|c| !b.cells.contains(c))
            .map(|c| self.map.get(*c).top())
            .max()
            .unwrap_or(0);
        self.event(Event::Collapse { cell: b.cell, kind: b.kind as u8 });
        if b.kind != BK::Tower || base + b.h < around || base <= 0 {
            self.destroy(id);
            return;
        }
        // A tower sinks and goes on working; its four cells become level again.
        for &c in &b.cells {
            while self.map.get(c).top() > base {
                let t = self.map.get(c).top();
                let (_, s, m) = self.take_prism(c, t - 1);
                let out = zone.iter().copied().find(|q| self.map.get(*q).bld == 0);
                if let Some(q) = out {
                    self.put_soil(q, s, m);
                }
            }
        }
        let t = self.blds.get_mut(&id).unwrap();
        t.base = base;
        t.hp -= t.max / 7 * sunk;
        if t.hp <= 0 {
            self.destroy(id);
        }
    }

    /// Lets the solid prisms of a column drop into its open prisms; gives the levels it sank.
    fn compact(&mut self, c: u32, base: i32) -> i32 {
        let x = *self.map.get(c);
        if x.uw != 0 {
            return 0;
        }
        let t = x.top().min(base.max(x.top()));
        let mut mat = [OPEN; LEVELS];
        let (mut k, mut wet) = (0usize, 0);
        let mut moved: Vec<((u32, u8), (i32, i32))> = Vec::new();
        for li in 0..t as usize {
            if x.mat[li] == OPEN {
                wet += i32::from(x.water >> li & 1 == 1);
                continue;
            }
            mat[k] = x.mat[li];
            if k != li
                && let Some(r) = self.rubble.remove(&(c, li as u8))
            {
                moved.push(((c, k as u8), r));
            }
            k += 1;
        }
        let sunk = t - k as i32;
        if sunk == 0 {
            return 0;
        }
        self.bare(c);
        let y = self.map.at(c);
        y.mat = mat;
        y.water = 0;
        for i in 0..wet {
            if k as i32 + i < ZERO {
                y.water |= 1 << (k as i32 + i);
            }
        }
        self.rubble.extend(moved);
        for u in self.units.values_mut() {
            if u.cell != c || u.fly.is_some() || u.inside != 0 || u.f == ROOF {
                continue;
            }
            // Units under the falling ground lose half their hit points and end on top.
            if i32::from(u.f) < t {
                u.hp -= u.max / 2;
            }
            u.f = k as u8;
            u.next = None;
        }
        self.touch(c);
        sunk
    }

    /// Destroys a structure and leaves rubble and ruins (§6.3, card Q-E1-009).
    pub fn destroy(&mut self, id: u32) {
        let Some(b) = self.blds.remove(&id) else { return };
        let cost = self.value(&b);
        let n = b.cells.len() as i32;
        for (i, &c) in b.cells.iter().enumerate() {
            let x = self.map.at(c);
            if x.bld == id {
                x.bld = 0;
            }
            if b.depth > 0 {
                x.uw = 0;
            }
            let t = x.top();
            let share = |v: i32| v / n + i32::from((i as i32) < v % n);
            if b.done && t > 0 && share(cost[ROCK]) + share(cost[METAL]) > 0 && !b.under() {
                x.mat[t as usize - 1] |= RUBBLE;
                let r = self.rubble.entry((c, t as u8 - 1)).or_insert((0, 0));
                r.0 += share(cost[ROCK]);
                r.1 += share(cost[METAL]);
            }
            self.touch(c);
        }
        let mut goods = self.leave_store(&b);
        goods[CRYSTALS] += b.crystals;
        if let Some(x) = self.players.get_mut(b.owner as usize) {
            x.stock[CRYSTALS] = (x.stock[CRYSTALS] - b.crystals).max(0);
        }
        if b.kind == BK::TimeTower && b.done {
            goods[CRYSTALS] += TIME_TOWER_CRYSTALS;
        }
        if goods.iter().any(|g| *g > 0) {
            let id = self.id();
            let tt = (b.kind == BK::TimeTower).then_some(b.owner);
            self.ruins.insert(id, Ruin { id, cells: b.cells.clone(), goods, first: goods[CRYSTALS], time_tower: tt });
        }
        for f in b.farms.iter().flat_map(|f| f.cells.iter()) {
            self.map.at(*f).farm = 0;
        }
        for u in self.units.values_mut() {
            if u.inside == id || (u.f == ROOF && b.cells.contains(&u.cell)) {
                if u.kind == UK::Spy && u.inside == id && b.back.is_some() {
                    // Spies that stayed inside a converted building die with it (§12.5).
                    u.hp = 0;
                }
                let fall = if u.f == ROOF || b.garrison == u.id { b.h } else { 0 };
                u.inside = 0;
                u.next = None;
                u.path.clear();
                u.f = self.map.get(u.cell).top() as u8;
                if fall > 1 {
                    u.hp -= u.max / 100 * FALL_PCT * fall;
                }
            }
            if u.ladder == id {
                u.ladder = 0;
            }
            if u.climb != 0 && u.cell == b.cell {
                u.climb = 0;
            }
        }
        if b.kind.is_fort() && b.done && b.owner != NOBODY {
            let p = &mut self.players[b.owner as usize];
            p.breaches.extend(b.cells.iter().copied());
            if b.kind != BK::Tower {
                let gate = b.kind == BK::Gate;
                let g = Gap { owner: b.owner, size: 0, h: b.h, depth: b.depth, seg: b.seg, gate };
                self.gaps.insert(b.cell, g);
            }
        }
        self.lay(&b.pipe, false);
        if b.tube != 0 || b.kind == BK::Combining {
            self.link_tubes();
        }
        self.zone_dirty = true;
        self.event(Event::Collapse { cell: b.cell, kind: b.kind as u8 });
    }

    /// Goods of a storing building that leave the pools of its owner.
    fn leave_store(&mut self, b: &Building) -> [i32; 5] {
        let mut out = [0; 5];
        if !b.done || b.owner == NOBODY {
            return out;
        }
        let p = &mut self.players[b.owner as usize];
        for i in 0..4 {
            let s = p.share(b, i);
            if s > 0 {
                p.stock[i] -= s;
                if b.works() {
                    p.room[i] = (p.room[i] - b.room()[i]).max(0);
                }
                out[i] = if i <= TIMBER { s * (100 - STORE_LOSS_PCT) / 100 } else { s };
            }
        }
        out
    }

    /// The whole cost of a structure as it stands.
    pub fn value(&self, b: &Building) -> Cost {
        match b.kind {
            BK::Wall => wall_cost(b.h, b.depth),
            BK::Tower | BK::Gate => {
                let mut c = tower_cost(b.h);
                if b.pad {
                    add(&mut c, &BK::Launchpad.data().0);
                }
                c
            }
            k => {
                let mut c = k.data().0;
                if b.uni {
                    add(&mut c, &BK::University.data().0);
                }
                c
            }
        }
    }

    // ---- water (§7) ----

    /// True if a structure keeps water out of a prism.
    pub fn dams(&self, c: u32, li: i32) -> bool {
        self.on(c).is_some_and(|b| {
            b.done
                && li >= b.base
                && li < b.top()
                && match b.kind {
                    BK::Tower | BK::Wall => true,
                    BK::Gate => b.open == 0,
                    _ => false,
                }
                || b.done && b.kind == BK::Sluice && b.open == 0 && li >= b.base - 7
        })
    }

    fn airy(&self, c: u32, li: i32) -> bool {
        let x = self.map.get(c);
        (0..LEVELS as i32).contains(&li) && !x.solid(li) && !x.wet(li) && !self.dams(c, li)
    }

    /// One update of the water: every body of water moves whole prisms from its highest level
    /// into the lower open prisms that touch it, and springs fill open prisms up to level −1.
    pub fn flow(&mut self) {
        self.spring_acc += self.springs.len() as i32 * SPRING_PM * SLOW as i32 * self.speed / 10;
        // Each whole prism of inflow comes out of one spring cell, in turn (§7.1).
        let mut give: Vec<u32> = Vec::new();
        while self.spring_acc >= 1000 * TPS {
            self.spring_acc -= 1000 * TPS;
            let n = self.springs.len();
            let c = self.springs[self.spring_at as usize % n].0;
            self.spring_at = (self.spring_at + 1) % n as u32;
            // A spring cell that has run dry fills from its ground up.
            let mut l = ZERO - 1;
            if self.airy(c, l) {
                while self.airy(c, l - 1) {
                    l -= 1;
                }
                self.wetten(c, l);
                self.water_on = true;
            } else {
                give.push(c);
            }
        }
        if !self.water_on && give.is_empty() {
            return;
        }
        let n = self.grid.len();
        let mut mark = alloc::vec![0u16; n];
        let mut any = false;
        for start in 0..n as u32 {
            let w = self.map.get(start).water & !mark[start as usize];
            if w == 0 {
                continue;
            }
            for l0 in 0..LEVELS as i32 {
                if w >> l0 & 1 == 0 || mark[start as usize] >> l0 & 1 == 1 {
                    continue;
                }
                // One connected body of water.
                let mut body: Vec<(u32, i32)> = alloc::vec![(start, l0)];
                mark[start as usize] |= 1 << l0;
                let mut open: BTreeMap<(i32, u32), ()> = BTreeMap::new();
                // Dry prisms that water runs along to lower ground, without filling them.
                let mut run: Vec<(u32, i32)> = Vec::new();
                let mut fed = 0;
                let mut i = 0;
                while i < body.len() {
                    let (c, l) = body[i];
                    i += 1;
                    if l == ZERO - 1 {
                        fed += give.iter().filter(|g| **g == c).count();
                    }
                    if self.dams(c, l) {
                        continue;
                    }
                    let push = |q: u32, k: i32, m: &mut Vec<u16>, b: &mut Vec<(u32, i32)>| {
                        if (0..LEVELS as i32).contains(&k)
                            && self.map.get(q).wet(k)
                            && m[q as usize] >> k & 1 == 0
                        {
                            m[q as usize] |= 1 << k;
                            b.push((q, k));
                        }
                    };
                    push(c, l + 1, &mut mark, &mut body);
                    push(c, l - 1, &mut mark, &mut body);
                    if self.airy(c, l - 1) {
                        open.insert((l - 1, c), ());
                    }
                    if self.airy(c, l + 1) {
                        open.insert((l + 1, c), ());
                    }
                    for q in self.grid.nbs(c) {
                        push(q, l, &mut mark, &mut body);
                        if self.airy(q, l) {
                            // Water falls to the lowest open prism below the opening.
                            let mut k = l;
                            while self.airy(q, k - 1) {
                                k -= 1;
                            }
                            open.insert((k, q), ());
                            if k == l {
                                run.push((q, l));
                            }
                        }
                    }
                }
                // A bed whose ground is only 1 level lower than the surface of the water lets the
                // water pass to lower ground behind it. Only below level 0: there is no such run over
                // open land, onto which a pump lifted the water.
                let mut passed: BTreeSet<(u32, i32)> = run.iter().copied().collect();
                while let Some((c, l)) = run.pop() {
                    for q in self.grid.nbs(c) {
                        if l >= ZERO || !self.airy(q, l) || !passed.insert((q, l)) {
                            continue;
                        }
                        let mut k = l;
                        while self.airy(q, k - 1) {
                            k -= 1;
                        }
                        if k < l {
                            open.insert((k, q), ());
                        } else {
                            run.push((q, l));
                        }
                    }
                }
                if open.is_empty() {
                    continue;
                }
                body.sort_unstable_by_key(|(c, l)| (-*l, *c));
                let mut src = body.iter().copied();
                let mut cur = src.next();
                for &(l, q) in open.keys() {
                    if fed > 0 && l < ZERO {
                        fed -= 1;
                        self.wetten(q, l);
                        any = true;
                        continue;
                    }
                    let Some((c, k)) = cur else { break };
                    if k <= l {
                        break;
                    }
                    self.drain(c, k);
                    self.wetten(q, l);
                    any = true;
                    cur = src.next();
                }
            }
        }
        self.water_on = any;
    }

    pub fn wetten(&mut self, c: u32, li: i32) {
        let x = self.map.at(c);
        x.water |= 1 << li;
        x.mud = 0;
        if li >= x.top() {
            (x.tree, x.wood, x.forage) = (0, 0, 0);
        }
    }

    pub fn drain(&mut self, c: u32, li: i32) {
        let x = self.map.at(c);
        x.water &= !(1 << li);
        if li == x.top() {
            x.mud = MUD_NEW;
        }
    }

    /// The depth of water over the ground of a cell, in levels.
    pub fn depth(&self, c: u32) -> i32 {
        let x = self.map.get(c);
        x.swim(x.top()) - x.top()
    }

    /// Sets the time at which each newly drained cell is dry: in proportion to its distance from
    /// the nearer bank, 90 s for the centre of the bed (§7.5).
    fn set_mud(&mut self, start: u32) {
        let bed = |w: &World, c: u32| {
            let x = w.map.get(c);
            x.mud > 0 || x.wet(x.top())
        };
        let mut far: BTreeMap<u32, i32> = BTreeMap::from([(start, 0)]);
        let mut list = alloc::vec![start];
        let mut i = 0;
        while i < list.len() {
            for q in self.grid.nbs(list[i]) {
                if bed(self, q) && far.insert(q, 0).is_none() {
                    list.push(q);
                }
            }
            i += 1;
        }
        let mut wave: Vec<u32> =
            list.iter().copied().filter(|c| self.grid.nbs(*c).any(|q| !bed(self, q))).collect();
        let mut d = 0;
        while !wave.is_empty() {
            d += 1;
            wave.iter().for_each(|c| *far.get_mut(c).unwrap() = d);
            let mut next = Vec::new();
            for c in wave {
                for q in self.grid.nbs(c) {
                    if far.get(&q) == Some(&0) {
                        far.insert(q, -1);
                        next.push(q);
                    }
                }
            }
            wave = next;
        }
        for (c, k) in far {
            if self.map.get(c).mud == MUD_NEW {
                self.map.at(c).mud = (MUD_T * k.max(1) / d.max(1)) as u16;
            }
        }
    }

    /// Once a second: mud dries from the banks inward (§7.5), flooded buildings stop (§6.6).
    pub fn dry(&mut self) {
        for c in 0..self.grid.len() as u32 {
            if self.map.get(c).mud == MUD_NEW {
                self.set_mud(c);
            }
            if self.map.get(c).mud > 0 {
                let x = self.map.at(c);
                x.mud = x.mud.saturating_sub(self.speed as u16);
            }
        }
        let ids: Vec<u32> = self.blds.keys().copied().collect();
        for id in ids {
            let b = &self.blds[&id];
            let deep = b
                .cells
                .iter()
                .map(|c| {
                    let x = self.map.get(*c);
                    (0..b.h.max(1)).take_while(|k| x.wet(b.base + k)).count() as i32
                })
                .min()
                .unwrap_or(0);
            let covered = !b.kind.is_fort() && b.h > 0 && deep >= b.h && b.kind != BK::Sluice;
            let b = self.blds.get_mut(&id).unwrap();
            if covered && !b.flooded && b.kind != BK::TimeTower && !b.broken {
                b.hp -= b.max / 2;
                b.broken = true;
            }
            b.flooded = covered;
            if b.hp <= 0 {
                self.destroy(id);
            }
        }
    }
}

impl Player {
    /// The part of a stock that lies in one storing building of the player: its share of the
    /// room of all. The room of a building that does not work is missing from the player's sum.
    pub fn share(&self, b: &Building, i: usize) -> i32 {
        let r = i64::from(b.room()[i]);
        let all = i64::from(self.room[i]) + if b.works() { 0 } else { r };
        let have = i64::from(self.stock[i].max(0));
        if r == 0 || all == 0 { 0 } else { (have * r / all).min(have) as i32 }
    }
}

impl Building {
    /// True for a building that stands in dug space (§6.6).
    pub fn under(&self) -> bool {
        self.seg == u32::MAX
    }
    /// Room for each resource (§8.1).
    pub fn room(&self) -> [i32; 5] {
        let mut r = [0; 5];
        match self.kind {
            BK::Center => {
                r = [CENTER_STORE; 5];
                r[CRYSTALS] = TIME_TOWER_CRYSTALS;
            }
            BK::Granary => r[FOOD] = STORE,
            BK::Mill => r[TIMBER] = STORE,
            BK::Quarry => r[ROCK] = STORE,
            BK::Mine => r[METAL] = STORE,
            BK::TimeTower => r[CRYSTALS] = i32::MAX / 4,
            _ => {}
        }
        r
    }
    pub fn works(&self) -> bool {
        self.done && !self.flooded && !self.broken
    }
}

pub fn add(a: &mut Cost, b: &Cost) {
    for i in 0..4 {
        a[i] += b[i];
    }
}
