//! Time worms and portals (§15.8).

use super::tune::*;
use super::world::*;
use alloc::vec::Vec;

impl World {
    /// The timeline tears: worms come out of one wormhole at a random place, each its own way.
    pub fn tear(&mut self) {
        let cell = self.rand(self.grid.len() as u32);
        for i in 0..WORMS {
            let ends = self.tick + WORM_T;
            self.worms.push(Worm { cell, dir: (i % 6) as u8, ends });
        }
        self.note(NOBODY, "Too many rewinds: the timeline tears, and time worms open portals.");
    }

    pub fn worms_tick(&mut self) {
        let now = self.tick;
        if !self.worms.is_empty() && now.is_multiple_of(WORM_STEP) {
            let mut worms = core::mem::take(&mut self.worms);
            worms.retain(|w| w.ends > now);
            for w in &mut worms {
                // It crawls on, now and then a little to one side, and turns back at the map edge.
                w.dir = (w.dir + [0, 0, 0, 0, 1, 5][self.rand(6) as usize]) % 6;
                match self.grid.nb(w.cell, w.dir as usize) {
                    Some(c) => w.cell = c,
                    None => w.dir = (w.dir + 2 + self.rand(3) as u8) % 6,
                }
                if !self.portals.iter().any(|p| p.cell == w.cell) {
                    self.portals.push(Portal { cell: w.cell, opened: now });
                }
            }
            self.worms = worms;
        }
        if self.portals.is_empty() {
            return;
        }
        self.portals.retain(|p| now < p.opened + PORTAL_T);
        let cells: Vec<Portal> = self.portals.clone();
        let ids: Vec<u32> = self
            .units
            .values()
            .filter(|u| u.inside == 0 && u.fly.is_none() && u.portal != u.cell + 1 && u.stasis <= now)
            // A portal lies on the surface: a tunnel under it is not touched.
            .filter(|u| self.sight_bit(u) == 15)
            .filter(|u| cells.iter().any(|p| p.cell == u.cell))
            .map(|u| u.id)
            .collect();
        for id in ids {
            let here = self.units[&id].cell;
            let from = cells.iter().find(|p| p.cell == here).copied().unwrap();
            let k = self.rand(cells.len() as u32) as usize;
            let mut to = cells[k];
            if to.cell == here {
                to = cells[(k + 1) % cells.len()];
            }
            // At a portal under a building the unit comes out beside it.
            let (c, f) = split(self.foot(to.cell));
            let late = (now - from.opened).saturating_sub(PORTAL_GRACE) as i32 / TPS;
            if let Some(u) = self.units.get_mut(&id) {
                (u.cell, u.f, u.next, u.portal) = (c, f, None, c + 1);
                u.path.clear();
                u.path_to = 0;
                u.home = node(c, f);
            }
            self.event(Event::Portal { cell: here });
            self.hurt(id, late, None);
        }
        for u in self.units.values_mut() {
            if u.portal != 0 && !cells.iter().any(|p| p.cell == u.cell) {
                u.portal = 0;
            }
        }
    }
}
