//! Sight, fog and memory (§10.6), and the count of enemy units (§10.7).

use super::path::Scratch;
use super::tune::*;
use super::view::item;
use super::world::*;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::vec::Vec;

/// The bit of the surface in a cell's sight.
const TOP: u16 = 1 << 15;

/// A step of a line of sight as an axial offset from the observer. A position between two cells
/// is rounded toward zero, which depends on the sign of each coordinate: bit 0 of the index is
/// set for a negative first coordinate, bit 1 for a negative second one.
pub type Ray = [(i8, i8); 4];

/// The lines of length `far` to every cell of the rim, one after another, clockwise from east.
fn rays(far: i32) -> Vec<Ray> {
    const V: [(i32, i32); 6] = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)];
    let mut out = Vec::with_capacity((6 * far * far) as usize);
    let (mut q, mut s) = (far, 0);
    for k in 0..6 {
        let d = V[(k + 2) % 6];
        for _ in 0..far {
            for i in 1..=far {
                out.push(core::array::from_fn(|sign| {
                    let f = |v: i32, neg: bool| {
                        let v = i64::from(v) * i64::from(i) * 1024;
                        let n = i64::from(far);
                        (if neg { -(-v).div_euclid(n) } else { v.div_euclid(n) }) as i32
                    };
                    let (x, y) = (f(q, sign & 1 != 0) + 1, f(s, sign & 2 != 0) + 2);
                    let w = -x - y;
                    let rd = |v: i32| (v + 512).div_euclid(1024);
                    let (mut rx, mut ry, rw) = (rd(x), rd(y), rd(w));
                    let (ex, ey, ew) = ((rx * 1024 - x).abs(), (ry * 1024 - y).abs(), (rw * 1024 - w).abs());
                    if ex > ey && ex > ew {
                        rx = -ry - rw;
                    } else if ey >= ew {
                        ry = -rx - rw;
                    }
                    (rx as i8, ry as i8)
                }));
            }
            q += d.0;
            s += d.1;
        }
    }
    out
}

impl World {
    /// Brings the heights of the ground in the working memory up to date, and gives the height
    /// that blocks sight on each cell.
    fn skyline(&self, s: &mut Scratch) -> Vec<u8> {
        let n = self.grid.len();
        if s.tops.len() != n || s.tops_age.is_empty() {
            s.tops = alloc::vec![0; n];
            s.tops_age = alloc::vec![0; n.div_ceil(64)];
        }
        for ((to, age), (now, part)) in s.tops.chunks_mut(64).zip(&mut s.tops_age).zip(self.map.parts()) {
            if *age != now {
                *age = now;
                for (t, x) in to.iter_mut().zip(part) {
                    *t = x.top() as u8;
                }
            }
        }
        let mut tall = s.tops.clone();
        for b in self.blds.values().filter(|b| b.done && !b.under()) {
            for c in b.cells.iter().filter(|c| self.map.get(**c).bld == b.id) {
                tall[*c as usize] = b.top().clamp(0, 255) as u8;
            }
        }
        tall
    }

    /// Marks what an observer sees. With `only`, it sees nothing outside the zone of that player
    /// and nothing farther than `r0`.
    #[allow(clippy::too_many_arguments)]
    fn look(&self, s: &mut Scratch, vis: &mut [u16], c: u32, eye: i32, r0: i32, low: i32, tall: &[u8], only: Option<u8>) {
        let z = eye - 1;
        vis[c as usize] |= TOP;
        let far = (r0 + (z - low).max(0)).min(120);
        if far <= 0 {
            return;
        }
        if s.rays.len() <= far as usize {
            s.rays.resize(far as usize + 1, Vec::new());
        }
        if s.rays[far as usize].is_empty() {
            s.rays[far as usize] = rays(far);
        }
        let (q0, s0) = self.grid.axial(c);
        // Far from the zero lines every step has the signs of the observer.
        let near = q0.abs() < far || s0 < far;
        let sign = usize::from(q0 < 0) | usize::from(s0 < 0) << 1;
        let (w, h) = (self.grid.w, self.grid.h);
        let steps = if only.is_some() { r0.min(far) } else { far };
        for ray in s.rays[far as usize].chunks_exact(far as usize) {
            // Highest slope so far as a fraction.
            let (mut hn, mut hd) = (-1000i32, 1i32);
            let end = ray[far as usize - 1][0];
            for i in 1..=steps {
                let k = if near {
                    usize::from(q0 * far + i32::from(end.0) * i < 0) | usize::from(s0 * far + i32::from(end.1) * i < 0) << 1
                } else {
                    sign
                };
                let d = ray[i as usize - 1][k];
                let (q, y) = (q0 + i32::from(d.0), s0 + i32::from(d.1));
                let x = q + (y - (y & 1)) / 2;
                if x < 0 || y < 0 || x >= w || y >= h {
                    break;
                }
                let c = (y * w + x) as usize;
                let g = i32::from(s.tops[c]);
                let t = i32::from(tall[c]) - eye;
                if i <= r0 + (z - g).max(0) && t * hd >= hn * i && only.is_none_or(|p| self.zone[c] == p) {
                    vis[c] |= TOP;
                }
                if t * hd > hn * i {
                    (hn, hd) = (t, i);
                }
                // Nothing beyond can be seen over a rise of 8 levels beside the observer.
                if hn > 15 * hd {
                    break;
                }
            }
        }
    }

    /// An observer in dug space sees through open prisms only.
    fn look_under(&self, vis: &mut [u16], c: u32, f: i32, r: i32) {
        let mut seen: BTreeSet<(u32, i32)> = BTreeSet::new();
        let mut wave = alloc::vec![(c, f)];
        seen.insert((c, f));
        for _ in 0..=r {
            let mut next = Vec::new();
            for (c, l) in wave {
                let x = self.map.get(c);
                if x.sky(l) {
                    vis[c as usize] |= TOP;
                } else {
                    vis[c as usize] |= 1 << l;
                }
                let mut go = |q: u32, k: i32, next: &mut Vec<(u32, i32)>| {
                    // A structure on the surface is seen and hides what lies behind it.
                    let wall = q != c
                        && self.on(q).is_some_and(|b| b.done && !b.under() && k >= b.base && k < b.top());
                    if wall {
                        vis[q as usize] |= TOP;
                    } else if (0..LEVELS as i32).contains(&k)
                        && !self.map.get(q).solid(k)
                        && k <= self.map.get(q).top() + 1
                        && seen.insert((q, k))
                    {
                        next.push((q, k));
                    }
                };
                go(c, l + 1, &mut next);
                go(c, l - 1, &mut next);
                for q in self.grid.nbs(c) {
                    go(q, l, &mut next);
                }
            }
            wave = next;
        }
    }

    /// Computes what one player sees, and what it remembers from then on.
    pub fn sight(&mut self, s: &mut Scratch, p: u8) {
        let n = self.grid.len();
        let mut tall = self.skyline(s);
        let low = i32::from(s.tops.iter().copied().min().unwrap_or(0));
        let mut vis = alloc::vec![0u16; n];
        if self.over {
            vis.fill(u16::MAX);
        }
        let mut eyes: BTreeMap<(u32, i32), i32> = BTreeMap::new();
        let mut deep: BTreeMap<(u32, i32), i32> = BTreeMap::new();
        for u in self.units.values().filter(|u| self.friends(u.owner, p)) {
            if u.inside != 0 && self.blds.get(&u.inside).is_none_or(|b| b.kind == BK::Tower) {
                // The people inside a tower see nothing; a spy inside shares the tower's sight.
                if u.kind == UK::Spy && let Some(b) = self.blds.get(&u.inside) {
                    eyes.insert((b.cell, b.top() + 1), 6);
                }
                continue;
            }
            if let Some(f) = u.fly {
                eyes.insert((u.cell, f.alt + 1), u.sight());
                continue;
            }
            let x = self.map.get(u.cell);
            let z = i32::from(u.f);
            if u.f != ROOF && !x.sky(z) {
                let e = deep.entry((u.cell, x.swim(z).min(x.top()))).or_insert(0);
                *e = (*e).max(u.sight());
            } else {
                let e = eyes.entry((u.cell, self.level_of(u.node()) + 1)).or_insert(0);
                *e = (*e).max(u.sight());
            }
        }
        // A player sees through a spy that works in its zone as through a worker (§12.2).
        for u in self.units.values().filter(|u| u.kind == UK::Spy && !u.cloak && u.inside == 0) {
            if self.zone[u.cell as usize] == p && self.fooled(p, u) && u.fly.is_none() {
                let x = self.map.get(u.cell);
                if u.f == ROOF || x.sky(i32::from(u.f)) {
                    let e = eyes.entry((u.cell, self.level_of(u.node()) + 1)).or_insert(0);
                    *e = (*e).max(5);
                }
            }
        }
        for b in self.blds.values().filter(|b| self.friends(b.owner, p) && b.kind != BK::Wall) {
            for c in &b.cells {
                vis[*c as usize] |= TOP;
            }
            if !b.done {
                continue;
            }
            if b.kind == BK::Tower {
                if b.garrison != 0 && b.glider == 0 {
                    eyes.insert((b.cell, b.top() + 1), 6);
                }
            } else if b.under() {
                deep.insert((b.cell, b.base), 5);
            } else if b.kind != BK::Gate
                && self.zone[b.cell as usize] == b.owner {
                    // An empty building sees only cells of its zone.
                    // The building itself does not stand in the way of its own look.
                    b.cells.iter().for_each(|c| tall[*c as usize] = b.base as u8);
                    self.look(s, &mut vis, b.cell, b.base + 2, 5, b.base, &tall, Some(b.owner));
                    b.cells.iter().for_each(|c| tall[*c as usize] = b.top() as u8);
                }
        }
        for ((c, e), r) in eyes {
            // Who stands on a structure looks down from its edge: it does not hide its own foot.
            let on = self.on(c).filter(|b| b.done && !b.under() && e > b.top());
            for q in on.iter().flat_map(|b| &b.cells) {
                tall[*q as usize] = s.tops[*q as usize];
            }
            self.look(s, &mut vis, c, e, r, low, &tall, None);
            for q in on.iter().flat_map(|b| b.cells.iter().map(move |q| (b, q))).filter(|x| self.map.get(*x.1).bld == x.0.id) {
                tall[*q.1 as usize] = q.0.top().clamp(0, 255) as u8;
            }
        }
        for ((c, f), r) in deep {
            self.look_under(&mut vis, c, f, r);
        }
        self.remember(s, p, &vis);
        for u in self.units.values() {
            if u.kind != UK::Soldier || !self.enemies(p, u.owner) {
                continue;
            }
            if self.sees_with(&vis, p, u) {
                self.players[p as usize].intel.insert(u.id, (u.n, self.tick));
            }
        }
        self.players[p as usize].vis = vis;
    }

    fn sees_with(&self, vis: &[u16], p: u8, u: &Unit) -> bool {
        if u.inside != 0 && self.blds.get(&u.inside).is_none_or(|b| b.garrison != u.id) {
            return self.looks_into(p, u.inside);
        }
        vis[u.cell as usize] >> self.sight_bit(u) & 1 == 1
    }

    fn remember(&mut self, s: &mut Scratch, p: u8, vis: &[u16]) {
        while s.dirty.len() < self.players.len() {
            s.dirty.push(Vec::new());
        }
        let deep = if self.has(p, Tech::Prospecting) { 2 } else { 1 };
        // Prisms that become known in this look, for each cell.
        let mut know = alloc::vec![0u16; self.grid.len()];
        for c in 0..self.grid.len() as u32 {
            let v = vis[c as usize];
            if v == 0 {
                continue;
            }
            if v & TOP != 0 {
                let t = i32::from(s.tops[c as usize]);
                know[c as usize] |= TOP | high(t - 1);
                for q in self.grid.nbs(c) {
                    let u = i32::from(s.tops[q as usize]);
                    if u > t {
                        // The side of a rise shows its materials.
                        know[q as usize] |= high(t) & !high(u);
                    }
                }
            }
            let mut m = v & !TOP;
            while m != 0 {
                let l = m.trailing_zeros() as i32;
                m &= m - 1;
                for q in self.grid.disc(c, deep) {
                    let d = deep - self.grid.dist(c, q);
                    for k in (l - d).max(0)..=(l + d).min(LEVELS as i32 - 1) {
                        know[q as usize] |= 1 << k;
                    }
                }
                know[c as usize] |= high(l - 1) & !high(l + 2);
            }
        }
        for c in 0..self.grid.len() as u32 {
            let k = know[c as usize];
            if k == 0 {
                continue;
            }
            let x = *self.map.get(c);
            let old = *self.players[p as usize].mem.get(c);
            let mut new = old;
            new.known |= k;
            for l in 0..LEVELS {
                if k >> l & 1 == 1 {
                    new.column.mat[l] = x.mat[l];
                    let b = 1 << l;
                    new.column.water = new.column.water & !b | x.water & b;
                    new.column.uw = new.column.uw & !b | x.uw & b;
                }
            }
            if k & TOP != 0 {
                let y = &mut new.column;
                (y.fert, y.tree, y.wood, y.forage, y.mud, y.farm) =
                    (x.fert, x.tree / 500 * 500 + u16::from(x.tree > 0), x.wood.min(1), x.forage / 10, x.mud.min(1), x.farm);
                // The rest of a felled forest looks the same until it is gone.
                if y.wood == 0 && x.wood > 0 {
                    y.wood = 1;
                }
                y.fert = x.fert / 100 * 100;
                y.bare = x.bare;
            }
            if new != old {
                *self.players[p as usize].mem.at(c) = new;
                s.dirty[p as usize].push(c);
            }
        }
        // Zones, and things that lie on the ground.
        let zone = &self.zone;
        let pl = &mut self.players[p as usize];
        for (c, z) in pl.zones.iter_mut().enumerate() {
            if vis[c] != 0 {
                *z = zone[c];
            }
        }
        let see = |c: u32| vis[c as usize] >> 15 & 1 == 1;
        pl.left.retain(|_, v| !see(v.0));
        for (c, d) in self.drops.iter().filter(|x| see(*x.0)) {
            pl.left.insert((item::DROP, *c), (*c, d.to_vec()));
        }
        for r in self.ruins.values().filter(|r| see(r.cells[0])) {
            let mut v = r.goods.to_vec();
            v.push(r.time_tower.map_or(-1, i32::from));
            v.extend(r.cells.iter().map(|c| *c as i32));
            pl.left.insert((item::RUIN, r.id), (r.cells[0], v));
        }
        for (c, s) in self.scrap.iter().filter(|x| see(*x.0)) {
            pl.left.insert((item::SCRAP, *c), (*c, alloc::vec![i32::from(s.0), i32::from(s.1)]));
        }
        // Structures.
        let mut gone = Vec::new();
        for (id, b) in &self.players[p as usize].seen {
            let now = self.blds.get(id);
            let look = b.cells.iter().any(|c| vis[*c as usize] != 0);
            if now.is_none() && (look || self.friends(b.owner, p)) {
                gone.push(*id);
            }
        }
        for id in gone {
            self.players[p as usize].seen.remove(&id);
        }
        let mut new = Vec::new();
        for b in self.blds.values() {
            let own = self.friends(b.owner, p);
            let level = if b.under() { 1u16 << b.base.min(14) } else { TOP };
            if !own && !b.cells.iter().any(|c| vis[*c as usize] & level != 0) {
                continue;
            }
            let garrison = self.units.get(&b.garrison).map_or([0; 3], |u| u.n);
            new.push((
                b.id,
                Seen {
                    kind: b.kind,
                    owner: b.owner,
                    cell: b.cell,
                    cells: b.cells.clone(),
                    base: b.base,
                    h: b.h,
                    depth: if own { b.depth } else { 0 },
                    hp: b.hp,
                    max: b.max,
                    done: b.done,
                    open: if b.kind == BK::TimeTower { tower_stage(b.crystals) } else { b.open },
                    garrison,
                    pad: b.pad,
                    glider: b.glider != 0,
                    uni: b.uni,
                    tube: b.tube,
                    part: if b.done { 0 } else { (i64::from(b.work) * 100 / i64::from(b.need.max(1))) as u8 },
                    seg: b.seg,
                },
            ));
        }
        self.players[p as usize].seen.extend(new);
    }
}

/// Bits from a level index up to the highest prism.
fn high(l: i32) -> u16 {
    if l >= LEVELS as i32 { 0 } else { (0x7FFF_u16 >> l.max(0)) << l.max(0) }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::game::grid::Grid;

    /// The table of the lines gives the same cells as the interpolation between the observer and
    /// the rim, for observers near the zero lines and far from them.
    #[test]
    fn the_table_gives_the_cells_of_the_lines() {
        let g = Grid { w: 60, h: 50 };
        for far in 1..=14 {
            let table = rays(far);
            let mut rim = Vec::new();
            const V: [(i32, i32); 6] = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)];
            let (mut q, mut s) = (far, 0);
            for k in 0..6 {
                for _ in 0..far {
                    rim.push((q, s));
                    q += V[(k + 2) % 6].0;
                    s += V[(k + 2) % 6].1;
                }
            }
            for c in (0..g.len() as u32).step_by(7) {
                let (q0, s0) = g.axial(c);
                for (n, (dq, ds)) in rim.iter().enumerate() {
                    for i in 1..=far {
                        let f = |a: i32, d: i32| {
                            ((i64::from(a) * i64::from(far) + i64::from(d) * i64::from(i)) * 1024 / i64::from(far)) as i32
                        };
                        let (x, y) = (f(q0, *dq) + 1, f(s0, *ds) + 2);
                        let w = -x - y;
                        let rd = |v: i32| (v + 512).div_euclid(1024);
                        let (mut rx, mut ry, rw) = (rd(x), rd(y), rd(w));
                        let (ex, ey, ew) = ((rx * 1024 - x).abs(), (ry * 1024 - y).abs(), (rw * 1024 - w).abs());
                        if ex > ey && ex > ew {
                            rx = -ry - rw;
                        } else if ey >= ew {
                            ry = -rx - rw;
                        }
                        let sign = usize::from(q0 * far + dq * i < 0) | usize::from(s0 * far + ds * i < 0) << 1;
                        let d = table[n * far as usize + i as usize - 1][sign];
                        assert_eq!((q0 + i32::from(d.0), s0 + i32::from(d.1)), (rx, ry));
                    }
                }
            }
        }
    }
}
