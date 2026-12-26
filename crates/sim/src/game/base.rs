//! Structures: placing, building, production, research, farms, forests, gates, pumps, zones,
//! elimination (§3.3, §5, §8, §11).

use super::grid::{DIRS, Grid};
use super::tune::*;
use super::world::*;
use alloc::collections::BTreeSet;
use alloc::string::String;
use alloc::vec::Vec;

/// A farm cell's distance limit from its granary.
const FARM_R: i32 = 7;

/// The cells that a structure takes. `turn` chooses the orientation of a tower's rhombus.
pub fn footprint(g: Grid, k: BK, c: u32, turn: u8) -> Option<Vec<u32>> {
    match k {
        BK::Tower => {
            let d = turn as usize % 3;
            let a = g.nb(c, d)?;
            let b = g.nb(c, d + 1)?;
            let e = g.nb(a, d + 1)?;
            Some(alloc::vec![c, a, b, e])
        }
        BK::Wall | BK::Gate | BK::Pump | BK::Sluice => Some(alloc::vec![c]),
        BK::University | BK::Launchpad => None,
        // A monument: 19 cells.
        BK::TimeTower => {
            let v = g.disc(c, 2);
            (v.len() == 1 + DIRS + 2 * DIRS).then_some(v)
        }
        _ => {
            let v = g.disc(c, 1);
            (v.len() == DIRS + 1).then_some(v)
        }
    }
}

/// A space beside a combining center, at one of its six faces, for a barracks of one type.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Plot {
    /// 0 lower right, 1 below, 2 lower left, 3 upper left, 4 above, 5 upper right.
    pub face: u8,
    /// Type of the barracks: melee, magic, ranged.
    pub t: usize,
    /// True for the three spaces that open with `Tech::Tubes`.
    pub second: bool,
    /// The cell that the tube crosses, and the middle of the barracks.
    pub lane: u32,
    pub cell: u32,
}

/// The six spaces of a combining center that stands on a cell. The first three form a triangle, one
/// for each type: magic above (north), melee to the lower right, ranged to the lower left. The other
/// three lie opposite the space of the same type. A space outside the map is left out.
pub fn plots(g: Grid, at: u32) -> Vec<Plot> {
    const TYPE: [usize; DIRS] = [0, 1, 2, 0, 1, 2];
    // A face lies between two directions, so the way out of it goes one step in each of them.
    let step = |d: usize, n: i32| (0..n).try_fold(at, |c, _| g.nb(g.nb(c, d)?, (d + 1) % DIRS));
    (0..DIRS)
        .filter_map(|d| {
            let (lane, cell) = (step(d, 1)?, step(d, PLOT / 2)?);
            (g.disc(cell, 1).len() == DIRS + 1).then_some(Plot { face: d as u8, t: TYPE[d], second: d % 2 == 1, lane, cell })
        })
        .collect()
}

impl World {
    /// The spaces of a combining center that still wait for a barracks: free, dry, level, and at
    /// most 1 level higher or lower than the center.
    pub fn open_plots(&self, b: &Building) -> Vec<Plot> {
        let clear = |c: u32| {
            let x = self.map.get(c);
            x.bld == 0 && !x.wet(x.top())
        };
        let top = |c: u32| self.map.get(c).top();
        let mut v = if b.kind == BK::Combining && !b.under() { plots(self.grid, b.cell) } else { Vec::new() };
        v.retain(|x| {
            let t = top(x.cell);
            (t - b.base).abs() <= 1
                && top(x.lane) <= t.max(b.base)
                && clear(x.lane)
                && self.grid.disc(x.cell, 1).iter().all(|c| clear(*c) && top(*c) == t)
        });
        v
    }

    /// The cells between a combining center and the barracks that stand on its spaces, complete or
    /// not: a tube crosses each of them, now or later.
    fn lanes(&self, b: &Building) -> Vec<u32> {
        if b.kind != BK::Combining || b.under() {
            return Vec::new();
        }
        let stands = |x: &Plot| self.on(x.cell).is_some_and(|q| q.cell == x.cell && q.owner == b.owner && q.kind.barracks() == Some(x.t));
        plots(self.grid, b.cell).into_iter().filter(stands).map(|x| x.lane).collect()
    }

    /// Cells of the player that stay free for barracks and their tubes.
    pub fn reserved(&self, p: u8) -> BTreeSet<u32> {
        let mut out = BTreeSet::new();
        for b in self.blds.values().filter(|b| self.friends(b.owner, p)) {
            out.extend(&b.pipe);
            out.extend(self.lanes(b));
            for x in self.open_plots(b) {
                out.insert(x.lane);
                out.extend(self.grid.disc(x.cell, 1));
            }
        }
        out
    }

    pub fn footprint(&self, k: BK, c: u32, turn: u8) -> Option<Vec<u32>> {
        footprint(self.grid, k, c, turn)
    }

    /// Checks a place for a structure (§3.3, §5.8): its cells and its floor, or the reason
    /// against it. `level` is the floor in dug space, or `None` on the surface.
    pub fn check_place(
        &self,
        p: u8,
        k: BK,
        c: u32,
        turn: u8,
        level: Option<i32>,
    ) -> Result<(Vec<u32>, i32), &'static str> {
        if let Some(t) = tech_of(k)
            && !self.has(p, t)
        {
            return Err("This building is not researched yet.");
        }
        let made = self.check_site(p, k, c, turn, level)?;
        if k == BK::Combining && level.is_none() {
            self.check_group(p, c, made.1)?;
        }
        Ok(made)
    }

    /// Whether six barracks and their tubes fit around a combining center on a cell (§11.2).
    fn check_group(&self, p: u8, c: u32, base: i32) -> Result<(), &'static str> {
        const NO: &str = "Its six barracks and their tubes do not fit around it here.";
        let v = plots(self.grid, c);
        if v.len() < DIRS {
            return Err("The map edge is too near for its six barracks.");
        }
        let mem = &self.players[p as usize].mem;
        let dark = |q: &u32| mem.get(*q).known >> 15 == 0;
        if v.iter().any(|x| dark(&x.lane) || self.grid.disc(x.cell, 1).iter().any(dark)) {
            return Err("Not all the ground for its six barracks has been seen.");
        }
        let kept = self.reserved(p);
        for x in v {
            // The barracks of a center that was destroyed get their tubes back from a new one.
            let old = self.on(x.cell).filter(|b| {
                b.cell == x.cell && b.owner == p && b.kind.barracks() == Some(x.t) && b.tube == 0 && !b.under()
            });
            let floor = match old {
                Some(b) => b.base,
                // A hospital stands for any ordinary building that is no barracks: no other center
                // has the space either.
                None => self.check_site(p, BK::Hospital, x.cell, 0, None).map_err(|_| NO)?.1,
            };
            let y = self.map.get(x.lane);
            let z = self.zone[x.lane as usize];
            let mine = z == NOBODY || self.friends(z, p);
            let fits = (floor - base).abs() <= 1 && y.top() <= floor.max(base);
            if !fits || !mine || y.bld != 0 || y.wet(y.top()) || kept.contains(&x.lane) {
                return Err(NO);
            }
        }
        Ok(())
    }

    /// The part of `check_place` that looks at the ground alone.
    fn check_site(&self, p: u8, k: BK, c: u32, turn: u8, level: Option<i32>) -> Result<(Vec<u32>, i32), &'static str> {
        let cells = self.footprint(k, c, turn).ok_or("There is no room at the map edge.")?;
        if k == BK::Gate
            && let Some(b) = self.on(c).filter(|b| b.owner == p && b.kind == BK::Wall)
        {
            // A gate goes into a standing wall (§5.5).
            return if b.done && !b.pending() { Ok((cells, b.base)) } else { Err("This wall is not complete.") };
        }
        let fort = k.is_fort();
        if level.is_some() && (fort || !self.has(p, Tech::Subterranean)) {
            return Err("Only researched ordinary buildings stand in dug space.");
        }
        let top = |c: u32| self.map.get(c).top();
        let base = level.unwrap_or_else(|| {
            if fort { cells.iter().map(|c| top(*c)).max().unwrap_or(0) } else { top(c) }
        });
        for &q in &cells {
            let mem = self.players[p as usize].mem.get(q);
            if mem.known >> 15 == 0 {
                return Err("This ground has not been seen.");
            }
            let x = self.map.get(q);
            if x.bld != 0 {
                return Err("Another structure stands there.");
            }
            if self.blds.get(&x.farm).is_some_and(|b| b.owner != p && b.owner != NOBODY) {
                return Err("Another player farms this ground.");
            }
            if !fort && self.grid.is_edge(q) {
                return Err("No building stands on the edge of the map.");
            }
            match level {
                Some(l) => {
                    if !x.floor(l) || x.sky(l) || x.room(l) < k.data().2.min(8) {
                        return Err("The dug space is too low or its floor is not flat.");
                    }
                }
                None => {
                    if !fort && x.top() != base {
                        return Err("The ground is not flat.");
                    }
                    if fort && base - x.top() > 2 {
                        return Err("The ground is too steep.");
                    }
                    if x.wet(x.top()) && k != BK::Sluice && k != BK::Wall {
                        return Err("The ground is under water.");
                    }
                }
            }
            if self.ruins.values().any(|r| {
                r.goods[CRYSTALS] > 0 && r.time_tower.is_some() && r.cells.contains(&q)
            }) && k != BK::TimeTower
            {
                return Err("Time crystals lie in the ruins there.");
            }
            let z = self.zone[q as usize];
            if z != NOBODY && z != p {
                let ally = self.friends(z, p) && !matches!(k, BK::Center | BK::TimeTower);
                if !ally {
                    return Err("This ground belongs to another player.");
                }
            }
        }
        if level.is_some() {
            // One cell holds one structure, so a building below would take the space from the barracks.
            let kept = self.reserved(p);
            if cells.iter().any(|c| kept.contains(c)) {
                return Err("The ground above is kept for the barracks of a combining center.");
            }
        } else {
            let fits = |x: &Plot| x.cell == c && k.barracks() == Some(x.t);
            let own = || self.blds.values().filter(|b| self.friends(b.owner, p));
            if own().any(|b| b.pipe.iter().chain(&self.lanes(b)).any(|c| cells.contains(c))) {
                return Err("The tube of a barracks runs there.");
            }
            let open: Vec<Plot> = own().flat_map(|b| self.open_plots(b)).collect();
            if open.iter().any(|x| fits(x) && x.second) && !self.has(p, Tech::Tubes) {
                return Err("This space opens with the research of three more barracks.");
            }
            if !open.iter().any(fits)
                && let Some(x) = open.iter().find(|x| {
                    cells.contains(&x.lane) || cells.iter().any(|c| self.grid.dist(*c, x.cell) <= 1)
                })
            {
                return Err([
                    "This space of the combining center is for a melee barracks.",
                    "This space of the combining center is for a magic barracks.",
                    "This space of the combining center is for a ranged barracks.",
                ][x.t]);
            }
        }
        // No pit opens within 2 cells of a structure, so an ordinary building there would lock up the
        // crystals. The player sees them on the surface.
        let mem = &self.players[p as usize].mem;
        let shines = |c: &u32| {
            let x = mem.get(*c);
            let t = x.column.top();
            x.known >> 15 == 1 && t > 0 && x.known >> (t - 1) & 1 == 1 && x.column.kind(t - 1) == CRYSTAL
        };
        // A pump or a sluice gate serves a pit from its rim, and a tower on ruins takes them over (§5.8).
        let claims = k == BK::TimeTower && self.ruin_at(&cells).is_some();
        let free = if matches!(k, BK::Pump | BK::Sluice) { 0 } else { 2 };
        if !fort && !claims && level.is_none() && cells.iter().any(|c| self.grid.disc(*c, free).iter().any(shines)) {
            return Err("Time crystals lie there. Leave 2 cells free around them, or nobody can mine them.");
        }
        if k == BK::TimeTower {
            let has = self.blds.values().any(|b| b.owner == p && b.kind == BK::TimeTower);
            let ruin = self.ruin_at(&cells);
            let enough = ruin.is_some_and(|r| {
                let n = self.ruins[&r].goods[CRYSTALS];
                n > TIME_TOWER_CRYSTALS
                    || n == TIME_TOWER_CRYSTALS && self.ruins[&r].time_tower == Some(p)
            });
            if ruin.is_some() && !enough {
                return Err("The ruins hold too few crystals for a time tower.");
            }
            if has && !enough {
                return Err("You have a time tower already.");
            }
            if !enough && self.players[p as usize].stock[CRYSTALS] < TIME_TOWER_CRYSTALS {
                return Err("A time tower costs 50 time crystals.");
            }
        }
        if k == BK::Sluice {
            let bank = |d: usize| {
                let (a, b) = (self.grid.nb(c, d), self.grid.nb(c, d + 3));
                matches!((a, b), (Some(a), Some(b)) if top(a) == top(b) && top(a) > top(c))
            };
            if !(0..3).any(bank) {
                return Err("A sluice stands in a channel between two banks of equal height.");
            }
        }
        Ok((cells, base))
    }

    pub fn ruin_at(&self, cells: &[u32]) -> Option<u32> {
        self.ruins
            .values()
            .find(|r| r.time_tower.is_some() && r.cells.iter().any(|c| cells.contains(c)))
            .map(|r| r.id)
    }

    pub fn is_free(&self, p: u8, k: BK) -> bool {
        k == BK::Center && !self.blds.values().any(|b| b.owner == p && b.kind == BK::Center)
    }

    /// Places a building site.
    #[allow(clippy::too_many_arguments)]
    pub fn place(
        &mut self,
        p: u8,
        k: BK,
        c: u32,
        turn: u8,
        h: i32,
        depth: i32,
        level: Option<i32>,
        seg: u32,
    ) -> Result<u32, &'static str> {
        let (cells, base) = self.check_place(p, k, c, turn, level)?;
        let h = if k.is_fort() { h.clamp(1, TOWER_H_MAX) } else { k.data().2 };
        let old = self.map.get(c).bld;
        if k == BK::Gate && old != 0 {
            let b = self.blds.get_mut(&old).unwrap();
            (b.up, b.gate_h, b.work) = (3, h, 0);
            b.need = site_need(b);
            return Ok(old);
        }
        let depth = if k == BK::Wall { depth.clamp(0, base) } else { 0 };
        let id = self.id();
        let mut b = Building {
            id,
            kind: k,
            owner: p,
            cell: c,
            cells: cells.clone(),
            base,
            h,
            depth,
            want_h: h,
            want_depth: depth,
            hp: 1,
            max: max_hp(k, h),
            done: false,
            paid: false,
            work: 0,
            need: 1,
            born: self.tick,
            queue: Vec::new(),
            prog: 0,
            rally: None,
            open: 0,
            mode: 2,
            pad: false,
            gliders: Vec::new(),
            glider: 0,
            glider_t: 0,
            garrison: 0,
            inside: Vec::new(),
            farms: Vec::new(),
            farm_want: 0,
            method: Method::Standard,
            uni: false,
            held: [0; 3],
            tube: 0,
            pipe: Vec::new(),
            feed: true,
            crystals: 0,
            flooded: false,
            broken: false,
            back: None,
            pump: (0, 0),
            pump_w: 0,
            burn: false,
            breach: 0,
            crowd: 0,
            hurt: 0,
            forge_hurt: 0,
            gate_h: 0,
            last_hit: NOBODY,
            raid_t: 0,
            seg: if level.is_some() { u32::MAX } else { seg },
            up: 0,
            former: NOBODY,
        };
        b.need = site_need(&b);
        if self.gaps.get(&c).is_some_and(|g| g.owner == p) {
            // The repair of a breach takes twice the time in which two brutes make it (§5.7).
            b.need = b.need.max(b.max / (REPAIR * HP) * TPS * 10);
        }
        if self.is_free(p, k) {
            b.paid = true;
        }
        for &q in &cells {
            let x = self.map.at(q);
            x.bld = id;
        }
        self.blds.insert(id, b);
        Ok(id)
    }

    /// What is still to be paid for a site, or for a raise of a standing structure.
    pub fn site_cost(&self, b: &Building) -> Cost {
        if b.up == 3 {
            return tower_cost(b.gate_h);
        }
        if b.up != 0 {
            return if b.up == 1 { BK::Launchpad } else { BK::University }.data().0;
        }
        if !b.done {
            if b.kind == BK::Center && self.is_first_center(b) {
                return [0; 4];
            }
            let mut c = match b.kind {
                BK::Wall => wall_cost(b.want_h, b.want_depth),
                BK::Tower | BK::Gate => tower_cost(b.want_h),
                k => k.data().0,
            };
            // The rubble in a breach pays a part of the repair (§5.7).
            let (r, m) = if b.paid { (0, 0) } else { self.gap_rubble(b) };
            c[ROCK] = (c[ROCK] - r * RECYCLE_PM / 1000).max(0);
            c[METAL] = (c[METAL] - m * RECYCLE_PM / 1000).max(0);
            return c;
        }
        let mut c = [0; 4];
        match b.kind {
            BK::Wall => {
                let (n, o) = (wall_cost(b.want_h, b.want_depth), wall_cost(b.h, b.depth));
                for i in 0..4 {
                    c[i] = (n[i] - o[i]).max(0);
                }
            }
            BK::Tower | BK::Gate if b.want_h > b.h => {
                let (n, o) = (tower_cost(b.want_h), tower_cost(b.h));
                for i in 0..4 {
                    c[i] = (n[i] - o[i]).max(0);
                }
            }
            _ => {}
        }
        c
    }

    /// Stone and metal that the rubble under the site of a repaired breach records.
    fn gap_rubble(&self, b: &Building) -> (i32, i32) {
        let k = (b.cell, (b.base - 1).max(0) as u8);
        match self.gaps.get(&b.cell) {
            Some(g) if g.owner == b.owner => self.rubble.get(&k).copied().unwrap_or((0, 0)),
            _ => (0, 0),
        }
    }

    /// Lays sites for the destroyed cells of walls and gates that belong together with the one
    /// nearest to cell `c`, at most 3 cells away: the same height and depth as before. Gives the sites.
    pub fn rebuild(&mut self, p: u8, c: u32) -> Vec<u32> {
        let own = self.gaps.iter().filter(|(_, g)| g.owner == p).map(|(q, _)| (self.grid.dist(*q, c), *q));
        let c = own.min().filter(|(d, _)| *d <= 3).map_or(c, |(_, q)| q);
        if self.gaps.get(&c).is_none_or(|g| g.owner != p) {
            self.note(p, "Click a destroyed cell of your own wall.");
        }
        let mut todo = alloc::vec![c];
        let mut out = Vec::new();
        let mut i = 0;
        while i < todo.len() {
            let c = todo[i];
            i += 1;
            let Some(g) = self.gaps.get(&c).copied().filter(|g| g.owner == p) else { continue };
            for q in self.grid.nbs(c) {
                if !todo.contains(&q) && self.gaps.contains_key(&q) {
                    todo.push(q);
                }
            }
            let k = if g.gate { BK::Gate } else { BK::Wall };
            match self.place(p, k, c, 0, g.h, g.depth, None, g.seg) {
                Ok(b) => out.push(b),
                Err(e) => self.note(p, e),
            }
        }
        out
    }

    fn is_first_center(&self, b: &Building) -> bool {
        !self.blds.values().any(|x| x.owner == b.owner && x.kind == BK::Center && x.id < b.id)
    }

    pub fn pay_site(&mut self, id: u32) -> bool {
        let b = &self.blds[&id];
        let (p, c) = (b.owner, self.site_cost(b));
        let crystals = b.kind == BK::TimeTower && !b.done;
        let ruin = if crystals { self.ruin_at(&b.cells) } else { None };
        if !self.can_pay(p, &c) {
            return false;
        }
        if crystals {
            match ruin {
                Some(r) => self.ruins.get_mut(&r).unwrap().goods[CRYSTALS] -= TIME_TOWER_CRYSTALS,
                None => {
                    let x = &mut self.players[p as usize];
                    if x.stock[CRYSTALS] < TIME_TOWER_CRYSTALS {
                        return false;
                    }
                    x.stock[CRYSTALS] -= TIME_TOWER_CRYSTALS;
                }
            }
        }
        self.pay(p, &c);
        let b = &self.blds[&id];
        if !b.done && self.gap_rubble(b) != (0, 0) {
            let k = (b.cell, b.base as u8 - 1);
            self.rubble.remove(&k);
            self.map.at(k.0).mat[k.1 as usize] &= !RUBBLE;
        }
        self.blds.get_mut(&id).unwrap().paid = true;
        true
    }

    /// Clears what stands on the cells of a site: plants, farm cells, mud and wrecks.
    fn clear_site(&mut self, cells: &[u32]) {
        for &q in cells {
            let x = self.map.at(q);
            (x.tree, x.wood, x.forage, x.mud) = (0, 0, 0, 0);
            let g = core::mem::take(&mut x.farm);
            if let Some(g) = self.blds.get_mut(&g) {
                for f in &mut g.farms {
                    f.cells.retain(|z| *z != q);
                }
            }
            self.scrap.remove(&q);
        }
    }

    /// Work of one worker for one tick on a site.
    pub fn build_on(&mut self, id: u32, pace: i32) {
        // The first stroke clears the ground, so an order alone destroys nothing.
        if let Some(b) = self.blds.get(&id).filter(|b| !b.done && b.work == 0) {
            let cells = b.cells.clone();
            self.clear_site(&cells);
        }
        let b = self.blds.get_mut(&id).unwrap();
        b.work += pace;
        if !b.done {
            b.hp = (i64::from(b.max) * i64::from(b.work.min(b.need)) / i64::from(b.need)).max(1) as i32;
        }
        if b.work < b.need {
            return;
        }
        b.work = 0;
        b.paid = false;
        if b.up == 3 {
            b.kind = BK::Gate;
            (b.want_h, b.open, b.mode, b.breach, b.crowd) = (b.gate_h, 0, 2, 0, 0);
        }
        let (p, kind, cells, base) = (b.owner, b.kind, b.cells.clone(), b.base);
        if b.done {
            // A raise, a launchpad top or a university is complete.
            let old = b.max;
            match core::mem::take(&mut b.up) {
                1 => b.pad = true,
                2 => b.uni = true,
                _ => (b.h, b.depth) = (b.want_h, b.want_depth),
            }
            b.max = max_hp(kind, b.h);
            b.hp = (b.hp + b.max - old).max(1);
            b.need = 0;
        } else {
            b.done = true;
            b.hp = b.max;
            b.need = 0;
            if kind == BK::Gate {
                b.open = 0;
            }
        }
        let (h, depth) = (b.h, b.depth);
        for &c in &cells {
            if depth > 0 {
                let mut m = 0u16;
                for l in (base - depth).max(0)..base {
                    m |= 1 << l;
                }
                self.map.at(c).uw = m;
            }
            // A tower levels its own foundation.
            while self.map.get(c).top() < base && kind.is_fort() {
                let l = self.map.get(c).top();
                let x = self.map.at(c);
                x.mat[l as usize] = SOIL;
                x.water &= !(1 << l);
            }
        }
        // Units on the site step aside.
        let on: Vec<u32> = self
            .units
            .values()
            .filter(|u| cells.contains(&u.cell) && u.inside == 0 && u.f < ROOF && u.fly.is_none())
            .filter(|u| i32::from(u.f) >= base.min(self.map.get(u.cell).top()))
            .map(|u| u.id)
            .collect();
        for u in on {
            if kind == BK::Gate || kind == BK::Sluice {
                break;
            }
            let to = self.door(&self.blds[&id], p);
            let x = self.units.get_mut(&u).unwrap();
            if let Some(n) = to {
                (x.cell, x.f) = split(n);
            } else {
                x.f = ROOF;
            }
            x.next = None;
            x.path.clear();
            x.path_to = 0;
        }
        for &c in &cells {
            // The site of a player who is gone can still be finished by an ally.
            if let Some(x) = self.players.get_mut(p as usize) {
                x.breaches.remove(&c);
            }
            self.gaps.remove(&c);
            self.touch(c);
        }
        self.water_on = true;
        self.zone_dirty = true;
        if kind == BK::TimeTower
            && p != NOBODY
            && let Some(r) = self.ruin_at(&cells)
        {
            // The builder takes the crystals of the ruins and ends their former owner (§5.8).
            let r = self.ruins.remove(&r).unwrap();
            self.blds.get_mut(&id).unwrap().crystals += r.goods[CRYSTALS];
            self.players[p as usize].stock[CRYSTALS] += r.goods[CRYSTALS];
            // The ruins of a neutral tower have no player to end.
            if let Some(v) = r.time_tower
                && v != NOBODY
                && v != p
                && !self.friends(v, p)
                && !self.blds.values().any(|b| b.owner == v && b.kind == BK::TimeTower && b.done)
            {
                self.eliminate(v, "A time tower stands on the ruins of its time tower.");
                let z = self.zone_of(&self.blds[&id].cells.clone(), p);
                self.take_area(p, &z.unwrap_or_default());
            }
        }
        if kind == BK::Combining || kind.barracks().is_some() {
            self.link_tubes();
        }
        if h > 0 && p != NOBODY && !matches!(kind, BK::Wall) {
            let name = if self.blds[&id].uni { BK::University } else { kind };
            self.note(p, &alloc::format!("{} complete.", kind_name(name)));
        }
    }

    /// Marks the cells of a tube, or takes the mark away. A plant in its way goes.
    pub fn lay(&mut self, cells: &[u32], on: bool) {
        for c in cells {
            let x = self.map.at(*c);
            x.tube = on;
            if on {
                (x.tree, x.wood, x.forage) = (0, 0, 0);
            }
        }
    }

    /// Joins barracks to combining centers by tubes (§11.1, §11.2): a barracks that stands on the
    /// space of a center for its type.
    pub fn link_tubes(&mut self) {
        let ids: Vec<u32> = self.blds.values().filter(|b| b.kind.barracks().is_some()).map(|b| b.id).collect();
        let mut spaces: Vec<(u32, u8, Plot)> = Vec::new();
        for b in self.blds.values().filter(|b| b.kind == BK::Combining && b.done && !b.under()) {
            spaces.extend(plots(self.grid, b.cell).into_iter().map(|x| (b.id, b.owner, x)));
        }
        for id in ids {
            let b = &self.blds[&id];
            let to = spaces.iter().find(|(c, o, x)| {
                let base = self.blds[c].base;
                b.done
                    && *o == b.owner
                    && x.cell == b.cell
                    && b.kind.barracks() == Some(x.t)
                    && (!x.second || self.has(*o, Tech::Tubes))
                    && (base - b.base).abs() <= 1
                    && self.map.get(x.lane).bld == 0
                    && self.map.get(x.lane).top() <= base.max(b.base)
            });
            let (tube, pipe) = to.map_or((0, Vec::new()), |(c, _, x)| (*c, alloc::vec![x.lane]));
            let old = core::mem::replace(&mut self.blds.get_mut(&id).unwrap().pipe, pipe.clone());
            self.blds.get_mut(&id).unwrap().tube = tube;
            if old != pipe {
                self.lay(&old, false);
                self.lay(&pipe, true);
            }
        }
    }

    // ---- production ----

    pub fn prod_cost(&self, i: &Prod) -> (Cost, i32) {
        match i {
            Prod::Worker => ([WORKER_FOOD, 0, 0, 0], WORKER_T),
            Prod::Soldier => ([SOLDIER_FOOD, 0, 0, 0], SOLDIER_T),
            Prod::Spy(_) => ([SPY_FOOD, 0, 0, 0], SPY_T),
            Prod::Forge(n) => {
                let k: i32 = n.iter().map(|x| i32::from(*x)).sum();
                let brute = if n.iter().all(|x| *x > 0) { BRUTE_TIMBER } else { 0 };
                ([k * MERGE_COST, k * MERGE_COST + brute, 0, k * MERGE_COST], FORGE_T * k)
            }
        }
    }

    /// Production, gates, gliders and pumps: one tick of every structure.
    pub fn buildings_tick(&mut self) {
        let ids: Vec<u32> = self.blds.keys().copied().collect();
        for id in ids {
            let Some(b) = self.blds.get(&id) else { continue };
            if !b.done {
                continue;
            }
            if let Some((o, t)) = b.back
                && self.tick >= t
            {
                self.change_owner(id, o);
                self.blds.get_mut(&id).unwrap().back = None;
            }
            let b = &self.blds[&id];
            if matches!(b.kind, BK::Gate | BK::Sluice) {
                self.gate_tick(id);
            }
            let b = &self.blds[&id];
            if b.pad {
                self.glider_tick(id);
            }
            let b = &self.blds[&id];
            if b.kind == BK::Pump && b.works() {
                self.pump_tick(id);
            }
            let b = &self.blds[&id];
            if b.kind == BK::Hospital && b.works() && self.tick.is_multiple_of(10) {
                for u in b.inside.clone() {
                    let Some(u) = self.units.get_mut(&u) else { continue };
                    let k = u.soldiers().max(1);
                    let t = if k > 1 { FORGE_T * k + SOLDIER_T } else { SOLDIER_T } * HEAL_PCT / 100;
                    u.hp = (u.hp + u.max / (t / 10).max(1)).min(u.max);
                    let well = u.hp == u.max && u.order == Order::None && u.kind != UK::Spy;
                    let id = u.id;
                    if well {
                        self.step_out(id);
                    }
                }
            }
            let b = &self.blds[&id];
            if b.kind == BK::Tower && !b.inside.is_empty() && self.tick.is_multiple_of(20) {
                self.empty_wet_tower(id);
            }
            let b = &self.blds[&id];
            if !b.queue.is_empty() && b.works() && b.owner != NOBODY {
                self.produce(id);
            }
        }
    }

    fn empty_wet_tower(&mut self, id: u32) {
        let b = &self.blds[&id];
        let room = self.tower_room(b);
        let mut held: i32 = 0;
        let mut out = Vec::new();
        for u in &b.inside {
            if *u == b.garrison && room > 0 {
                continue;
            }
            held += self.units.get(u).map_or(0, Unit::pop);
            if held > room {
                out.push(*u);
            }
        }
        for u in out {
            self.step_out(u);
        }
    }

    /// True if an item of a queue has its place in the population, its soldiers and its crystals.
    fn can_start(&self, b: &Building, item: &Prod) -> bool {
        let pl = &self.players[b.owner as usize];
        match item {
            Prod::Forge(n) => (0..3).all(|i| b.held[i] >= i32::from(n[i])),
            Prod::Spy(k) => {
                pl.pop < pl.cap && pl.spies < SPY_MAX && pl.stock[CRYSTALS] >= i32::from(*k)
            }
            _ => pl.pop < pl.cap,
        }
    }

    fn produce(&mut self, id: u32) {
        let b = &self.blds[&id];
        let p = b.owner;
        if b.prog == 0 {
            // An item that has to wait lets the next one that can start go first.
            let Some(i) = b.queue.iter().position(|q| self.can_start(b, q)) else { return };
            if i > 0 {
                let b = self.blds.get_mut(&id).unwrap();
                let q = b.queue.remove(i);
                b.queue.insert(0, q);
            }
        }
        let b = &self.blds[&id];
        let item = b.queue[0].clone();
        let (cost, time) = self.prod_cost(&item);
        if b.prog == 0 {
            let pop = i32::from(!matches!(item, Prod::Forge(_)));
            if !self.pay(p, &cost) {
                return;
            }
            if let Prod::Spy(k) = item {
                self.spend_crystals(p, i32::from(k));
                self.players[p as usize].spies += 1;
            }
            if let Prod::Forge(n) = item {
                let b = self.blds.get_mut(&id).unwrap();
                // The missing hit points of the held soldiers go evenly into the new units.
                let k: i32 = n.iter().map(|x| i32::from(*x)).sum();
                b.forge_hurt = b.hurt / b.held.iter().sum::<i32>().max(1) * k;
                b.hurt -= b.forge_hurt;
                for i in 0..3 {
                    b.held[i] -= i32::from(n[i]);
                }
            }
            self.players[p as usize].pop += pop;
        }
        let speed = self.speed;
        let b = self.blds.get_mut(&id).unwrap();
        b.prog += speed;
        if b.prog < time * 10 {
            return;
        }
        b.prog = 0;
        b.queue.remove(0);
        let (kind, tube, feed, cell, rally) = (b.kind, b.tube, b.feed, b.cell, b.rally);
        let door = self.door(&self.blds[&id], p).unwrap_or_else(|| self.surface(cell));
        let (c, f) = split(door);
        let u = match item {
            Prod::Worker => self.new_unit(p, UK::Worker, [0; 3], c, f),
            Prod::Soldier => {
                let t = kind.barracks().unwrap_or(0);
                if tube != 0 && feed && self.blds.contains_key(&tube) {
                    self.blds.get_mut(&tube).unwrap().held[t] += 1;
                    return;
                }
                let mut n = [0; 3];
                n[t] = 1;
                self.new_unit(p, UK::Soldier, n, c, f)
            }
            Prod::Spy(k) => {
                let u = self.new_unit(p, UK::Spy, [0; 3], c, f);
                self.units.get_mut(&u).unwrap().level = k;
                u
            }
            Prod::Forge(n) => {
                if n.iter().map(|x| i32::from(*x)).sum::<i32>() > 6 {
                    // The soldiers in the center are singles, so singles come back.
                    let parts = (0..3).flat_map(|t| {
                        let mut one = [0; 3];
                        one[t] = 1;
                        core::iter::repeat_n(one, n[t] as usize)
                    });
                    self.make_mutant(p, parts.collect(), c, f);
                    return;
                }
                let u = self.new_unit(p, UK::Soldier, n, c, f);
                let lost = core::mem::take(&mut self.blds.get_mut(&id).unwrap().forge_hurt);
                self.units.get_mut(&u).unwrap().hp -= lost;
                u
            }
        };
        if let Some(r) = rally {
            let taken = self.claims();
            let (rc, _) = split(r.node);
            let work = if r.gather && kind == BK::Center {
                (0..5u8).find_map(|res| self.find_source(p, res, rc, 2, &taken))
            } else {
                None
            };
            let u = self.units.get_mut(&u).unwrap();
            u.order = match work {
                Some(w) => {
                    u.assigned = true;
                    Order::Work(w)
                }
                None if r.gather => Order::None,
                None => Order::Move(r.node),
            };
        }
    }

    /// Takes crystals from a player's time towers or city centers.
    pub fn spend_crystals(&mut self, p: u8, n: i32) -> bool {
        if self.players[p as usize].stock[CRYSTALS] < n {
            return false;
        }
        self.players[p as usize].stock[CRYSTALS] -= n;
        self.players[p as usize].spent += n;
        self.empty_towers(p, n);
        true
    }

    /// Takes crystals that left the stock out of the player's time towers.
    pub fn empty_towers(&mut self, p: u8, n: i32) {
        let mut left = n;
        for b in self.blds.values_mut().filter(|b| b.owner == p && b.kind == BK::TimeTower) {
            let k = left.min(b.crystals);
            b.crystals -= k;
            left -= k;
        }
    }

    /// Puts crystals into the stock and into the player's time tower.
    pub fn store_crystals(&mut self, p: u8, n: i32) {
        self.players[p as usize].stock[CRYSTALS] += n;
        if let Some(b) = self.blds.values_mut().find(|b| b.owner == p && b.kind == BK::TimeTower && b.done) {
            b.crystals += n;
        }
    }

    /// Gives back crystals that `spend_crystals` took.
    pub fn refund_crystals(&mut self, p: u8, n: i32) {
        self.players[p as usize].spent -= n;
        self.store_crystals(p, n);
    }

    fn gate_tick(&mut self, id: u32) {
        let b = &self.blds[&id];
        let (c, base, was) = (b.cell, b.base, b.open);
        let blocked = self
            .units
            .values()
            .any(|u| u.cell == c && u.f as i32 == base && u.inside == 0 || u.next.is_some_and(|n| n.0 == c && n.1 as i32 == base));
        let want = match b.mode {
            0 => false,
            1 => true,
            _ => {
                b.kind == BK::Gate
                    && self.units.values().any(|u| {
                        self.opens_for(b, &u.body())
                            && u.kind != UK::Mutant
                            && (u.next.is_some_and(|n| n.0 == c)
                                || self.grid.dist(u.cell, c) <= 2 && u.path.iter().rev().take(3).any(|n| *n == node(c, base as u8)))
                    })
            }
        };
        if !want && blocked && b.kind == BK::Gate {
            self.clear_gate(id);
        }
        let b = self.blds.get_mut(&id).unwrap();
        if want {
            b.open = (b.open + 3).min(GATE_CLOSE_T);
        } else if !blocked {
            b.open = (b.open - 1).max(0);
        }
        if (was == 0) != (b.open == 0) {
            self.water_on = true;
        }
    }

    /// Units of the owner and its allies that stand in the opening of a closing gate go inward
    /// (§5.5).
    fn clear_gate(&mut self, id: u32) {
        let b = &self.blds[&id];
        let (c, base, owner) = (b.cell, b.base, b.owner);
        let who: Vec<u32> = self
            .units
            .values()
            .filter(|u| u.cell == c && i32::from(u.f) == base && u.inside == 0 && !u.moving())
            .filter(|u| self.friends(u.owner, owner) && u.kind != UK::Mutant && !matches!(u.order, Order::Regroup(_)))
            .map(|u| u.id)
            .collect();
        for id in who {
            let mut best = None;
            for q in self.grid.nbs(c) {
                let x = self.map.get(q);
                if x.bld != 0 || x.tube || (x.swim(x.top()) - base).abs() > 1 {
                    continue;
                }
                let busy = self.units.values().any(|v| v.cell == q && v.inside == 0 && !v.moving());
                let k = (busy, self.zone[q as usize] != owner, q);
                if best.is_none_or(|b| k < b) {
                    best = Some(k);
                }
            }
            let Some((_, _, q)) = best else { continue };
            let to = self.surface(q);
            let u = self.units.get_mut(&id).unwrap();
            if u.order == Order::Move(to) {
                continue;
            }
            if u.order != Order::None {
                let o = core::mem::replace(&mut u.order, Order::None);
                u.queue.insert(0, o);
            }
            (u.order, u.path_to, u.wait, u.strike) = (Order::Move(to), 0, 0, 0);
        }
    }

    fn pump_tick(&mut self, id: u32) {
        let b = &self.blds[&id];
        let (from, to) = b.pump;
        if from == to || b.owner == NOBODY {
            return;
        }
        let x = self.map.get(from);
        let Some(low) = (0..LEVELS as i32).rev().find(|l| x.wet(*l)) else { return };
        let y = self.map.get(to);
        let out = y.swim(y.top());
        let lift = (out - low).max(1);
        if out > ZERO + 7 || out <= low {
            return;
        }
        let b = self.blds.get_mut(&id).unwrap();
        if b.burn {
            let ok = !self.tick.is_multiple_of(80) || {
                let p = b.owner;
                self.pay(p, &[0, 1, 0, 0])
            };
            if ok {
                self.blds.get_mut(&id).unwrap().pump_w += 8 * self.speed;
            }
        }
        let b = self.blds.get_mut(&id).unwrap();
        if b.pump_w >= CRANK_T * lift * 10 {
            b.pump_w -= CRANK_T * lift * 10;
            self.drain(from, low);
            self.wetten(to, out);
            self.water_on = true;
        }
    }

    // ---- research (§11.3) ----

    /// The research places of each branch.
    pub fn all_slots(&self, p: u8) -> [i32; 5] {
        let (mut uni, mut center) = (false, false);
        let mut n = [1, 0, 0, 0, 1];
        for b in self.blds.values().filter(|b| b.owner == p && b.works()) {
            uni |= b.uni;
            match b.kind {
                BK::Center => center = true,
                BK::Granary => n[1] += 1,
                BK::Mill => n[2] += 1,
                BK::Mine | BK::Quarry => n[3] += 1,
                _ => {}
            }
        }
        if uni || (center && !self.had_university(p)) { n } else { [0; 5] }
    }

    fn had_university(&self, p: u8) -> bool {
        self.players[p as usize].tech >> 63 & 1 == 1
    }

    pub fn research_tick(&mut self) {
        for b in self.blds.values() {
            if b.uni && b.owner != NOBODY {
                self.players[b.owner as usize].tech |= 1 << 63;
            }
        }
        for p in 0..self.players.len() as u8 {
            let slots = self.all_slots(p);
            // Start what is queued.
            let mut i = 0;
            while i < self.players[p as usize].research_queue.len() {
                let t = self.players[p as usize].research_queue[i];
                let (_, cost, _, branch, pre, _) = TECHS[t as usize];
                let kind = |b: u8| if b == 4 { 0 } else { b };
                let busy = self.players[p as usize]
                    .research
                    .iter()
                    .filter(|r| kind(TECHS[r.0 as usize].3) == kind(branch))
                    .count() as i32;
                let ready = pre.iter().all(|x| self.has(p, *x));
                if ready && busy < slots[branch as usize] && self.pay(p, &cost) {
                    let x = &mut self.players[p as usize];
                    x.research_queue.remove(i);
                    x.research.push((t, 0));
                    continue;
                }
                i += 1;
            }
            let speed = self.speed;
            let mut done = Vec::new();
            for (t, n) in &mut self.players[p as usize].research {
                if slots[TECHS[*t as usize].3 as usize] > 0 {
                    *n += speed;
                }
                if *n >= TECHS[*t as usize].2 * TPS * 10 {
                    done.push(*t);
                }
            }
            for t in done {
                let x = &mut self.players[p as usize];
                x.tech |= 1 << t;
                x.research.retain(|r| r.0 != t);
                self.note(p, &alloc::format!("Research complete: {}.", TECHS[t as usize].0));
                if t == Tech::Tubes as u8 {
                    self.link_tubes();
                }
            }
        }
    }

    // ---- farms and forests: once a second ----

    pub fn farms_tick(&mut self) {
        let ids: Vec<u32> =
            self.blds.values().filter(|b| b.kind == BK::Granary && b.done).map(|b| b.id).collect();
        for id in ids {
            self.grow_farm(id);
            let b = &self.blds[&id];
            let p = b.owner;
            if p == NOBODY {
                continue;
            }
            let (wet, seed) = (self.has(p, Tech::IrrigatedFields), self.has(p, Tech::ImprovedSeed));
            for i in 0..self.blds[&id].farms.len() {
                let f = &self.blds[&id].farms[i];
                let (m, cells) = (f.method, f.cells.clone());
                let manned = self.units.get(&f.worker).is_some_and(|u| {
                    u.order == Order::Work(Work::Farm { granary: id, farm: i as u8 })
                });
                if !manned || f.ready > 4 * LOAD * 1000 {
                    continue;
                }
                // Cells that have yielded the rebuild amount yield nothing until timber for their
                // rebuilding is there (§8.2).
                let n = cells.len() as i32;
                if f.yielded >= FARM_REBUILD_FOOD * 1000 * n.max(1) {
                    if !self.pay(p, &[0, n * FARM_REBUILD_TIMBER, 0, 0]) {
                        continue;
                    }
                    self.blds.get_mut(&id).unwrap().farms[i].yielded = 0;
                    if m != Method::Permaculture {
                        // Hill cells wear out at the first rebuilding and leave the farm (§8.2).
                        for &c in &cells {
                            let t = self.map.get(c).top();
                            if !self.grid.nbs(c).any(|q| self.map.get(q).top() == t) {
                                let x = self.map.at(c);
                                (x.fert, x.farm) = (x.fert.min(100), 0);
                                self.blds.get_mut(&id).unwrap().farms[i].cells.retain(|q| *q != c);
                            }
                        }
                    }
                }
                let mut sum = 0i64;
                for c in cells {
                    let x = *self.map.get(c);
                    if x.wet(x.top()) {
                        continue;
                    }
                    let flat = self.grid.nbs(c).any(|q| self.map.get(q).top() == x.top());
                    let fert = i64::from(x.fert);
                    let mut y = match m {
                        Method::Standard => fert * if flat { 1000 } else { 500 },
                        Method::Intensive => fert * if flat { 2000 } else { 500 },
                        Method::Permaculture => (fert * 600).min(2_000_000),
                    } / 1000;
                    if wet && self.beside_water(c) {
                        y = y * 13 / 10;
                    }
                    if seed {
                        y = y * 12 / 10;
                    }
                    sum += y;
                    // Fertility changes by 1 % or 2 % a minute, in steps drawn once a second.
                    let rate = match m {
                        Method::Standard => -1,
                        Method::Intensive => -2,
                        Method::Permaculture => 2,
                    } * self.speed;
                    let d = fert * i64::from(rate);
                    let r = i64::from(self.rand(60_000));
                    let step = (d.abs() + r) / 60_000 * d.signum();
                    let x = self.map.at(c);
                    x.fert = (fert + step).clamp(1, 6000) as u16;
                }
                let speed = i64::from(self.speed);
                let f = &mut self.blds.get_mut(&id).unwrap().farms[i];
                let y = (sum * i64::from(FARM_YIELD) * speed / 600_000) as i32;
                f.ready += y;
                f.yielded += y;
                f.timber_t += speed as i32;
                let n = f.cells.len() as i32;
                let bonus = m == Method::Permaculture && f.timber_t >= 15 * 60 * 10;
                if bonus {
                    f.timber_t = 0;
                }
                let x = &mut self.players[p as usize];
                if bonus {
                    x.stock[TIMBER] = (x.stock[TIMBER] + n * PERMA_TIMBER).min(x.room[TIMBER].max(x.stock[TIMBER]));
                }
            }
        }
    }

    pub fn beside_water(&self, c: u32) -> bool {
        self.grid.disc(c, 2).into_iter().any(|q| {
            let x = self.map.get(q);
            x.wet(x.top())
        })
    }

    /// Adds or removes farm cells until the farms have the size that the slider asks for (§8.3).
    fn grow_farm(&mut self, id: u32) {
        let b = &self.blds[&id];
        let p = b.owner;
        if p == NOBODY {
            return;
        }
        let have: i32 = b.farms.iter().map(|f| f.cells.len() as i32).sum();
        let (want, method, cell) = (b.farm_want, b.method, b.cell);
        if have > want {
            let last = b.farms.iter().flat_map(|f| f.cells.iter()).copied().max_by_key(|c| (self.grid.dist(*c, cell), *c));
            if let Some(c) = last {
                for f in &mut self.blds.get_mut(&id).unwrap().farms {
                    f.cells.retain(|q| *q != c);
                }
                self.map.at(c).farm = 0;
            }
        }
        for _ in 0..7 {
            let b = &self.blds[&id];
            let have: i32 = b.farms.iter().map(|f| f.cells.len() as i32).sum();
            if have >= want || !self.can_pay(p, &[0, FARM_TIMBER, 0, 0]) {
                break;
            }
            let Some(c) = self.next_farm_cell(b, method) else { break };
            self.pay(p, &[0, FARM_TIMBER, 0, 0]);
            self.map.at(c).farm = id;
            let b = self.blds.get_mut(&id).unwrap();
            match b.farms.iter_mut().find(|f| f.cells.len() < 7) {
                Some(f) => f.cells.push(c),
                None => b.farms.push(Farm { cells: alloc::vec![c], method, ..Farm::default() }),
            }
        }
        for f in &mut self.blds.get_mut(&id).unwrap().farms {
            f.method = method;
        }
    }

    pub fn next_farm_cell(&self, b: &Building, m: Method) -> Option<u32> {
        let kept = self.reserved(b.owner);
        self.grid.disc(b.cell, FARM_R).into_iter().filter(|c| !kept.contains(c)).find(|c| {
            let x = self.map.get(*c);
            let t = x.top();
            let z = self.zone[*c as usize];
            t > 0
                && x.bld == 0
                && x.farm == 0
                && x.tree == 0
                && x.forage == 0
                && x.fert > 100
                && !x.wet(t)
                && x.kind(t - 1) == SOIL
                && (z == NOBODY || z == b.owner)
                && self.grid.nbs(*c).any(|q| q != *c && (self.map.get(q).bld == b.id || self.map.get(q).farm == b.id))
                && (m == Method::Permaculture || self.grid.nbs(*c).any(|q| self.map.get(q).top() == t))
        })
    }

    /// Growth of every tree, every 10 seconds (§8.4).
    pub fn forest_tick(&mut self) {
        for c in 0..self.grid.len() as u32 {
            let x = self.map.get(c);
            if x.tree == 0 || x.tree >= WILD_TREE as u16 || x.wood > 0 {
                continue;
            }
            let z = self.zone[c as usize];
            let mut g = 1000i32;
            if z != NOBODY {
                if self.has(z, Tech::Fertilization) {
                    g = g * 139 / 100;
                }
                if self.has(z, Tech::Clones) {
                    g = g * 14 / 10;
                } else if self.has(z, Tech::OrchardSeed) {
                    g = g * 12 / 10;
                }
                if self.has(z, Tech::TreeIrrigation) && self.beside_water(c) {
                    g = g * 13 / 10;
                }
            }
            let x = self.map.at(c);
            // k·t rises by G·F/30 a minute; one harvest age is 10,000 units.
            let d = i64::from(g) * i64::from(x.fert) * i64::from(self.speed) / 180_000;
            x.tree = (i64::from(x.tree) + d.max(1)).min(i64::from(WILD_TREE)) as u16;
        }
    }

    // ---- population and storage ----

    pub fn count_players(&mut self) {
        let mut room = alloc::vec![[0i32; 5]; self.players.len()];
        let mut cap = alloc::vec![0i32; self.players.len()];
        let mut pop = alloc::vec![0i32; self.players.len()];
        let mut spies = alloc::vec![0i32; self.players.len()];
        for b in self.blds.values() {
            if b.owner == NOBODY || !b.done {
                continue;
            }
            let p = b.owner as usize;
            if b.works() {
                let r = b.room();
                for i in 0..5 {
                    room[p][i] = room[p][i].saturating_add(r[i]);
                }
            }
            match b.kind {
                BK::Center => cap[p] += CENTER_HOUSING,
                BK::Tower => cap[p] += self.tower_room(b),
                BK::Combining => pop[p] += b.held.iter().sum::<i32>(),
                _ => {}
            }
            if b.prog > 0 {
                pop[p] += match b.queue.first() {
                    Some(Prod::Forge(n)) => n.iter().map(|x| i32::from(*x)).sum(),
                    Some(q) => {
                        spies[p] += i32::from(matches!(q, Prod::Spy(_)));
                        1
                    }
                    None => 0,
                };
            }
        }
        for u in self.units.values() {
            let p = if u.kind == UK::Mutant { u.level } else { u.owner };
            if let Some(x) = pop.get_mut(p as usize) {
                *x += u.pop();
                if u.kind == UK::Spy {
                    spies[p as usize] += i32::from(u.spies);
                }
            }
        }
        for (p, x) in self.players.iter_mut().enumerate() {
            (x.room, x.cap, x.pop, x.spies) = (room[p], cap[p], pop[p], spies[p]);
        }
    }

    // ---- zones of control (§5.8) ----

    /// The cells enclosed by a player's walls around a structure, or nothing if they are open.
    fn zone_of(&self, cells: &[u32], p: u8) -> Option<Vec<u32>> {
        let most = self.grid.len() * ENCLOSED_MAX_PCT as usize / 100;
        let mut seen = alloc::vec![false; self.grid.len()];
        cells.iter().for_each(|c| seen[*c as usize] = true);
        let mut out: Vec<u32> = cells.to_vec();
        let br = &self.players[p as usize].breaches;
        let mut i = 0;
        while i < out.len() {
            let c = out[i];
            i += 1;
            let ring = br.contains(&c)
                || self.on(c).is_some_and(|b| b.kind.is_fort() && b.done && self.friends(b.owner, p));
            if ring {
                continue;
            }
            for q in self.grid.nbs(c) {
                if !core::mem::replace(&mut seen[q as usize], true) {
                    if self.on(q).is_some_and(|b| {
                        b.done && matches!(b.kind, BK::Center | BK::TimeTower) && !self.friends(b.owner, p)
                    }) {
                        return None;
                    }
                    out.push(q);
                }
            }
            if out.len() > most {
                return None;
            }
        }
        Some(out)
    }

    pub fn zones(&mut self) {
        let mut zone = alloc::vec![NOBODY; self.grid.len()];
        let mut anchors: Vec<(u32, u32)> = self
            .blds
            .values()
            .filter(|b| b.done && b.owner != NOBODY && matches!(b.kind, BK::Center | BK::TimeTower))
            .map(|b| (b.born, b.id))
            .collect();
        anchors.sort_unstable();
        let mut areas = Vec::new();
        for (_, id) in &anchors {
            let b = &self.blds[id];
            for c in self.grid.disc(b.cell, ZONE_R) {
                if zone[c as usize] == NOBODY {
                    zone[c as usize] = b.owner;
                }
            }
            areas.push((b.owner, self.zone_of(&b.cells, b.owner)));
        }
        for (p, a) in areas {
            match a {
                None => {}
                Some(a) => {
                    let out = self.lobes(p, &a);
                    for c in a {
                        if zone[c as usize] == NOBODY && !out.contains(&c) {
                            zone[c as usize] = p;
                        }
                    }
                }
            }
        }
        // Destroyed forts that no longer belong to a closed ring are forgotten.
        self.zone = zone;
        self.zone_dirty = false;
    }

    /// The cells that open breaches take out of an enclosed area (card Q-GEN-047).
    fn lobes(&self, p: u8, area: &[u32]) -> BTreeSet<u32> {
        let br = &self.players[p as usize].breaches;
        let mut out = BTreeSet::new();
        if br.is_empty() {
            return out;
        }
        let inside: BTreeSet<u32> = area.iter().copied().collect();
        for &b in br.iter().filter(|b| inside.contains(b)) {
            let mut wave = alloc::vec![b];
            out.insert(b);
            for _ in 0..LOBE_R {
                let mut next = Vec::new();
                for c in wave {
                    for q in self.grid.nbs(c) {
                        let wall = self.on(q).is_some_and(|b| b.kind.is_fort() && b.done);
                        if inside.contains(&q) && !wall && out.insert(q) {
                            next.push(q);
                        }
                    }
                }
                wave = next;
            }
        }
        out
    }

    /// Takes every neutral building of an area, and its walls (§5.8).
    pub fn take_area(&mut self, p: u8, area: &[u32]) {
        let ids: BTreeSet<u32> = area.iter().map(|c| self.map.get(*c).bld).filter(|b| *b != 0).collect();
        for id in ids {
            if self.blds.get(&id).is_some_and(|b| b.owner == NOBODY) {
                self.change_owner(id, p);
            }
        }
    }

    pub fn change_owner(&mut self, id: u32, p: u8) {
        let Some(b) = self.blds.get(&id) else { return };
        let old = b.owner;
        if old == p {
            return;
        }
        let share: [i32; 5] = core::array::from_fn(|i| {
            if old == NOBODY && i == CRYSTALS && b.kind == BK::TimeTower {
                return b.crystals; // What lies in a neutral tower passes to the converter (§5.8).
            }
            let Some(x) = self.players.get(old as usize) else { return 0 };
            if i == CRYSTALS && b.kind == BK::TimeTower {
                b.crystals.min(x.stock[CRYSTALS].max(0))
            } else {
                x.share(b, i)
            }
        });
        if let Some(x) = self.players.get_mut(old as usize) {
            for i in 0..5 {
                x.stock[i] -= share[i];
            }
        }
        if let Some(x) = self.players.get_mut(p as usize) {
            for i in 0..5 {
                x.stock[i] += share[i];
            }
        }
        // The converter keeps the better research of the two (§12.5).
        let t = tech_of(b.kind);
        let b = self.blds.get_mut(&id).unwrap();
        b.owner = p;
        b.queue.clear();
        b.prog = 0;
        if let Some(t) = t
            && p != NOBODY
            && (old == NOBODY || self.has(old, t))
        {
            self.players[p as usize].tech |= 1 << t as u8;
        }
        self.link_tubes();
        self.count_players();
        self.zone_dirty = true;
    }

    // ---- elimination and victory (§5.8) ----

    pub fn eliminate(&mut self, p: u8, why: &str) {
        if !self.players[p as usize].alive {
            return;
        }
        self.players[p as usize].alive = false;
        let name = self.players[p as usize].name.clone();
        self.note(NOBODY, &alloc::format!("{name} is eliminated. {why}"));
        for u in self.units.values_mut().filter(|u| u.owner == p) {
            u.owner = NOBODY;
            u.order = Order::None;
            u.queue.clear();
            u.target = None;
        }
        for b in self.blds.values_mut().filter(|b| b.owner == p) {
            b.owner = NOBODY;
            b.queue.clear();
            b.prog = 0;
        }
        for b in self.blds.values_mut() {
            if let Some((o, _)) = &mut b.back
                && *o == p
            {
                *o = NOBODY;
            }
        }
        self.groups.retain(|_, g| g.owner != p);
        self.jobs.retain(|_, j| j.owner != p);
        self.zone_dirty = true;
    }

    /// The enemy that has a city center and a time tower inside the walls of player `p` (§5.8).
    fn captor(&self, p: u8) -> Option<u8> {
        if !self.blds.values().any(|b| b.owner == p && b.kind.is_fort()) {
            return None;
        }
        let most = self.grid.len() * ENCLOSED_MAX_PCT as usize / 100;
        let br = &self.players[p as usize].breaches;
        let within = |b: &Building| {
            let mut seen: BTreeSet<u32> = b.cells.iter().copied().collect();
            let mut out = b.cells.clone();
            let mut i = 0;
            while i < out.len() && out.len() <= most {
                for q in self.grid.nbs(out[i]) {
                    let ring = br.contains(&q)
                        || self.on(q).is_some_and(|b| b.kind.is_fort() && b.done && b.owner == p);
                    if !ring && seen.insert(q) {
                        out.push(q);
                    }
                }
                i += 1;
            }
            out.len() <= most
        };
        (0..self.players.len() as u8).filter(|q| self.enemies(*q, p) && self.players[*q as usize].alive).find(|q| {
            [BK::Center, BK::TimeTower]
                .iter()
                .all(|k| self.blds.values().any(|b| b.owner == *q && b.done && b.kind == *k && within(b)))
        })
    }

    pub fn judge(&mut self) {
        for p in 0..self.players.len() as u8 {
            let x = &self.players[p as usize];
            if !x.alive || !x.landed {
                continue;
            }
            let anchors = |k: BK| {
                self.blds.values().any(|b| b.owner == p && b.done && b.kind == k)
            };
            let safe = anchors(BK::Center) || anchors(BK::TimeTower);
            let left = self.units.values().any(|u| u.owner == p)
                || self.blds.values().any(|b| b.owner == p && b.kind != BK::Wall);
            if safe {
                self.players[p as usize].countdown = -1;
            } else if !left {
                self.eliminate(p, "It has lost everything.");
            } else {
                // An enemy with a city center and a time tower inside its walls captures it.
                if let Some(q) = self.captor(p) {
                    let ids: Vec<u32> = self.blds.values().filter(|b| b.owner == p).map(|b| b.id).collect();
                    for id in ids {
                        self.change_owner(id, q);
                    }
                    self.jobs.retain(|_, j| j.owner != p);
                    let (a, b) = (self.players[q as usize].name.clone(), self.players[p as usize].name.clone());
                    self.note(NOBODY, &alloc::format!("{a} captures every building of {b}."));
                }
                let x = &mut self.players[p as usize];
                if x.countdown < 0 {
                    x.countdown = COUNTDOWN * 10;
                    self.note(p, "Build a city center within 5 minutes, or you are eliminated.");
                }
                let s = self.speed;
                let x = &mut self.players[p as usize];
                x.countdown -= s * TPS;
                if x.countdown <= 0 {
                    self.eliminate(p, "It had no city center and no time tower for 5 minutes.");
                }
            }
        }
        let alive: Vec<u8> =
            (0..self.players.len() as u8).filter(|p| self.players[*p as usize].alive).collect();
        let one = alive.iter().all(|a| alive.iter().all(|b| self.friends(*a, *b)));
        if one && self.players.len() > 1 {
            self.over = true;
            self.winner = alive.first().copied();
            for p in 0..self.players.len() as u8 {
                let won = self.players[p as usize].alive
                    || !alive.is_empty() && alive.iter().all(|a| self.friends(*a, p));
                self.players[p as usize].won = won;
            }
            self.event(Event::End);
        }
    }
}

/// Work in tenths of a tick that a site needs.
pub fn site_need(b: &Building) -> i32 {
    let secs = match b.kind {
        _ if b.up == 3 => 10 + 4 * b.gate_h,
        _ if b.up != 0 => if b.up == 1 { BK::Launchpad } else { BK::University }.data().1,
        BK::Tower | BK::Gate => 10 + 4 * b.want_h,
        BK::Wall => 2 + b.want_h + b.want_depth,
        k => k.data().1,
    };
    secs * TPS * 10
}

pub fn kind_name(k: BK) -> String {
    String::from(match k {
        BK::Center => "City center",
        BK::Tower => "Tower",
        BK::Wall => "Wall",
        BK::Gate => "Gate",
        BK::MeleeB => "Melee barracks",
        BK::MagicB => "Magic barracks",
        BK::RangedB => "Ranged barracks",
        BK::Combining => "Combining center",
        BK::University => "University",
        BK::Granary => "Granary",
        BK::Mine => "Mine",
        BK::Quarry => "Quarry",
        BK::Mill => "Lumber mill",
        BK::Hospital => "Hospital",
        BK::Market => "Market",
        BK::Pump => "Pump",
        BK::Sluice => "Sluice gate",
        BK::TimeTower => "Time tower",
        BK::Launchpad => "Launchpad",
    })
}
