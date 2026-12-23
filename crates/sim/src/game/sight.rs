//! Sight, fog and memory (§10.6), and the count of enemy units (§10.7).

use super::path::Scratch;
use super::tune::*;
use super::view::item;
use super::world::*;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::vec::Vec;

/// The bit of the surface in a cell's sight.
const TOP: u16 = 1 << 15;

impl World {
    /// The height that blocks sight on a cell.
    fn skyline(&self, c: u32) -> i32 {
        self.on(c).filter(|b| b.done && !b.under()).map_or_else(|| self.map.get(c).top(), Building::top)
    }

    fn look(&self, vis: &mut [u16], c: u32, eye: i32, r0: i32, low: i32, tall: &[i32]) {
        let z = eye - 1;
        vis[c as usize] |= TOP;
        let far = r0 + (z - low).max(0);
        let mut rim = Vec::new();
        // The rays go to the rim of a disc that may reach past the map's edge.
        let (q0, s0) = self.grid.axial(c);
        const V: [(i32, i32); 6] = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)];
        let (mut q, mut s) = (q0 + far, s0);
        for k in 0..6 {
            let d = V[(k + 2) % 6];
            for _ in 0..far {
                rim.push((q, s));
                q += d.0;
                s += d.1;
            }
        }
        for (q, s) in rim {
            // Highest slope so far as a fraction.
            let (mut hn, mut hd) = (-1000i32, 1i32);
            for i in 1..=far {
                let f = |a: i32, b: i32| {
                    let v = i64::from(a) * i64::from(far) * 1024 + i64::from(b - a) * i64::from(i) * 1024;
                    (v / i64::from(far)) as i32
                };
                let (x, y) = (f(q0, q) + 1, f(s0, s) + 2);
                let w = -x - y;
                let rd = |v: i32| (v + 512).div_euclid(1024);
                let (mut rx, mut ry, rw) = (rd(x), rd(y), rd(w));
                let (ex, ey, ew) = ((rx * 1024 - x).abs(), (ry * 1024 - y).abs(), (rw * 1024 - w).abs());
                if ex > ey && ex > ew {
                    rx = -ry - rw;
                } else if ey >= ew {
                    ry = -rx - rw;
                }
                let Some(c) = self.grid.of_axial(rx, ry) else { break };
                let g = self.map.get(c).top();
                let t = tall[c as usize];
                if i <= r0 + (z - g).max(0) && (t - eye) * hd >= hn * i {
                    vis[c as usize] |= TOP;
                }
                if (t - eye) * hd > hn * i {
                    (hn, hd) = (t - eye, i);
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
        let mut tall: Vec<i32> = (0..n as u32).map(|c| self.skyline(c)).collect();
        let low = (0..n as u32).map(|c| self.map.get(c).top()).min().unwrap_or(0);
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
                    let mut one = alloc::vec![0u16; n];
                    // The building itself does not stand in the way of its own look.
                    b.cells.iter().for_each(|c| tall[*c as usize] = b.base);
                    self.look(&mut one, b.cell, b.base + 2, 5, b.base, &tall);
                    b.cells.iter().for_each(|c| tall[*c as usize] = b.top());
                    for c in self.grid.disc(b.cell, 5) {
                        if self.zone[c as usize] == b.owner {
                            vis[c as usize] |= one[c as usize];
                        }
                    }
                }
        }
        for ((c, e), r) in eyes {
            self.look(&mut vis, c, e, r, low, &tall);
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
                let t = self.map.get(c).top();
                know[c as usize] |= TOP | high(t - 1);
                for q in self.grid.nbs(c) {
                    let u = self.map.get(q).top();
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
                    open: b.open,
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
