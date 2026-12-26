//! The prepared start of a practice match: a list of whole numbers changes the world directly.
//! It is a command like every other, so a rewind and a saved match repeat it. The server passes
//! it on only in a practice match on one computer.

use super::grid::Grid;
use super::tune::*;
use super::world::*;
use alloc::collections::BTreeSet;
use alloc::vec::Vec;

/// What a seat holds that nobody plays: it never gives an order. Only the lessons use it.
pub const STILL: u8 = 9;

/// What a part of the list does. Each part is: what, count of its numbers, its numbers.
pub mod part {
    /// Player, cell, workers: its glider is gone; with workers it has landed there. A player
    /// other than the first gives no orders from now on.
    pub const LAND: i32 = 0;
    /// Cell, radius, level index of the surface: flat soil, and slopes of 1 level around it.
    pub const GROUND: i32 = 1;
    /// Cell, radius, what (0 trees, 1 berries, else a material), amount (growth, food, prisms).
    pub const PUT: i32 = 2;
    /// Player, kind, cell, turn, height, depth: a finished structure.
    pub const BUILD: i32 = 3;
    /// Player, kind, cell, three numbers of soldiers, cell to attack-move to or −1.
    pub const UNIT: i32 = 4;
    /// Player, five amounts.
    pub const STOCK: i32 = 5;
    /// Player, research items.
    pub const TECH: i32 = 6;
    /// Cell, radius, lowest and highest level index: open prisms there hold water.
    pub const WATER: i32 = 7;
    /// Cell, level index of the top: a column of stone, a cliff that nobody climbs.
    pub const ROCK: i32 = 8;
    /// Cell: an explosion destroys the structure there.
    pub const RUIN: i32 = 9;
}

impl World {
    pub fn prepare(&mut self, list: &[i32]) {
        let shown = self.events.len();
        let mut i = 0;
        while let (Some(&what), Some(&n)) = (list.get(i), list.get(i + 1)) {
            let from = i + 2;
            let end = from.saturating_add(n.max(0) as usize).min(list.len());
            self.prepare_part(what, &list[from..end]);
            i = end;
        }
        // The notes "complete" of structures that were there from the start are not told.
        let mut k = 0;
        self.events.retain(|e| {
            k += 1;
            k <= shown || !matches!(e, Event::Note(..))
        });
        self.zone_dirty = true;
        self.water_on = true;
    }

    fn prepare_part(&mut self, what: i32, v: &[i32]) {
        let a = |i: usize| v.get(i).copied().unwrap_or(-1);
        let g: Grid = self.grid;
        let cell = |i: usize| u32::try_from(a(i)).ok().filter(|c| (*c as usize) < g.len());
        let count = self.players.len();
        let who = |i: usize| usize::try_from(a(i)).ok().filter(|p| *p < count);
        match what {
            part::LAND => {
                let (Some(p), Some(c)) = (who(0), cell(1)) else { return };
                self.units.retain(|_, u| usize::from(u.owner) != p || u.fly.is_none());
                if p > 0 {
                    self.players[p].ai = STILL;
                }
                let n = a(2).clamp(0, 30) as usize;
                self.players[p].landed |= n > 0;
                let free = g.disc(c, 3).into_iter().filter(|q| self.map.get(*q).bld == 0).take(n);
                for q in free.collect::<Vec<u32>>() {
                    let f = self.map.get(q).top() as u8;
                    self.new_unit(p as u8, UK::Worker, [0; 3], q, f);
                }
            }
            part::GROUND => {
                let Some(c) = cell(0) else { return };
                let (r, top) = (a(1).clamp(0, 60), a(2).clamp(1, LEVELS as i32 - 1));
                for q in g.disc(c, (r + LEVELS as i32).min(80)) {
                    let d = g.dist(c, q);
                    let x = self.map.at(q);
                    let old = x.top();
                    let t = old.clamp(top - (d - r).max(0), top + (d - r).max(0));
                    if x.bld != 0 || d > r && t == old {
                        continue;
                    }
                    let (bld, fert) = (x.bld, x.fert);
                    *x = Column::ground(t);
                    (x.bld, x.fert) = (bld, fert.max(1000));
                    self.touch(q);
                }
                self.springs.retain(|s| g.dist(s.0, c) > r);
                self.units.values_mut().filter(|u| u.fly.is_none() && u.f < ROOF).for_each(|u| {
                    u.f = self.map.get(u.cell).top() as u8;
                });
            }
            part::PUT => {
                let Some(c) = cell(0) else { return };
                let n = a(3).clamp(0, 60_000);
                for q in g.disc(c, a(1).clamp(0, 20)) {
                    let x = self.map.at(q);
                    if x.bld != 0 {
                        continue;
                    }
                    match a(2) {
                        0 => x.tree = n as u16,
                        1 => x.forage = n as u16,
                        m => {
                            let t = x.top();
                            for l in (t - n).max(0)..t {
                                x.mat[l as usize] = m.clamp(1, i32::from(CRYSTAL)) as u8;
                            }
                        }
                    }
                }
            }
            part::BUILD => {
                let (Some(p), Some(k), Some(c)) = (who(0), BK::of(a(1).clamp(0, 99) as u8), cell(2)) else {
                    return;
                };
                self.stand(p, k, c, a(3).max(0) as u8, a(4).max(1), a(5).max(0));
            }
            part::UNIT => {
                let (Some(p), Some(c)) = (who(0), cell(2)) else { return };
                let n: [u8; 3] = core::array::from_fn(|t| a(3 + t).clamp(0, 2) as u8);
                let kind = match a(1) {
                    0 => UK::Worker,
                    2 => UK::Spy,
                    _ if n != [0; 3] => UK::Soldier,
                    _ => return,
                };
                if self.map.get(c).bld != 0 {
                    return;
                }
                let f = self.map.get(c).top() as u8;
                let n = if kind == UK::Soldier { n } else { [0; 3] };
                let u = self.new_unit(p as u8, kind, n, c, f);
                if let Some(to) = cell(6) {
                    let to = self.surface(to);
                    self.units.get_mut(&u).unwrap().order = Order::Sweep(to);
                }
            }
            part::STOCK => {
                let Some(p) = who(0) else { return };
                for i in 0..5 {
                    self.players[p].stock[i] = a(1 + i).clamp(0, 100_000);
                }
            }
            part::TECH => {
                let Some(p) = who(0) else { return };
                for t in v.iter().skip(1).filter_map(|t| Tech::of((*t).clamp(0, 255) as u8)) {
                    self.players[p].tech |= 1 << t as u8;
                }
            }
            part::WATER => {
                let Some(c) = cell(0) else { return };
                for q in g.disc(c, a(1).clamp(0, 40)) {
                    for l in a(2).clamp(0, LEVELS as i32)..=a(3).clamp(-1, LEVELS as i32 - 1) {
                        if !self.map.get(q).solid(l) {
                            self.wetten(q, l);
                        }
                    }
                }
            }
            part::ROCK => {
                let Some(c) = cell(0).filter(|c| self.map.get(*c).bld == 0) else { return };
                let fert = self.map.get(c).fert;
                let x = self.map.at(c);
                *x = Column::ground(a(1).clamp(1, LEVELS as i32));
                x.mat.iter_mut().filter(|m| **m != OPEN).for_each(|m| *m = STONE);
                x.fert = fert;
                self.touch(c);
            }
            part::RUIN => {
                let Some(c) = cell(0) else { return };
                if let Some(b) = self.on(c).map(|b| b.id) {
                    let li = self.map.get(c).top() as u8;
                    self.destroy(b);
                    self.event(Event::Blast { cell: c, li, n: 60 });
                }
            }
            _ => {}
        }
    }

    /// A finished structure of a player, whatever it has researched or seen.
    fn stand(&mut self, p: usize, k: BK, c: u32, turn: u8, h: i32, depth: i32) {
        let uni = k == BK::University;
        let k = if uni { BK::Combining } else { k };
        let Some(cells) = self.footprint(k, c, turn) else { return };
        let tech = core::mem::replace(&mut self.players[p].tech, u64::MAX);
        // A combining center asks to see the ground of its barracks too.
        let near = self.grid.disc(c, if k == BK::Combining { PLOT + 1 } else { 0 });
        let cells: Vec<u32> = cells.into_iter().chain(near).collect::<BTreeSet<u32>>().into_iter().collect();
        let known: Vec<u16> = cells.iter().map(|q| self.players[p].mem.get(*q).known).collect();
        for q in &cells {
            self.players[p].mem.at(*q).known |= 1 << 15;
        }
        let crystals = core::mem::replace(&mut self.players[p].stock[CRYSTALS], TIME_TOWER_CRYSTALS);
        let made = self.place(p as u8, k, c, turn, h, depth, None, 0);
        self.players[p].tech = tech;
        self.players[p].stock[CRYSTALS] = crystals;
        for (q, n) in cells.iter().zip(known) {
            self.players[p].mem.at(*q).known = n;
        }
        let Ok(b) = made else { return };
        let need = self.blds[&b].need;
        self.build_on(b, need);
        if uni && let Some(b) = self.blds.get_mut(&b) {
            b.uni = true;
        }
    }
}
