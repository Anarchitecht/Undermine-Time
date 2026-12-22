//! Time worms and portals (§15.8).

use super::tune::*;
use super::world::*;
use alloc::vec::Vec;

impl World {
    /// The timeline tears: worms start at random places.
    pub fn tear(&mut self) {
        let n = self.grid.len() as u32;
        for _ in 0..WORMS {
            let cell = self.rand(n);
            let ends = self.tick + 30 * TPS as u32;
            self.worms.push(Worm { cell, ends });
        }
        self.note(NOBODY, "Too many rewinds: the timeline tears, and time worms open portals.");
    }

    pub fn worms_tick(&mut self) {
        let now = self.tick;
        if !self.worms.is_empty() && now.is_multiple_of(WORM_STEP) {
            let mut worms = core::mem::take(&mut self.worms);
            worms.retain(|w| w.ends > now);
            for w in &mut worms {
                let d = self.rand(6) as usize;
                if let Some(c) = self.grid.nb(w.cell, d) {
                    w.cell = c;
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
            .filter(|u| u.inside == 0 && u.fly.is_none() && u.portal != u.cell + 1)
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
            let f = if self.map.get(to.cell).bld != 0 { ROOF } else { self.map.get(to.cell).top() as u8 };
            let late = (now - from.opened).saturating_sub(PORTAL_GRACE) as i32 / TPS;
            if let Some(u) = self.units.get_mut(&id) {
                (u.cell, u.f, u.next, u.portal) = (to.cell, f, None, to.cell + 1);
                u.path.clear();
                u.path_to = 0;
                u.home = node(to.cell, f);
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
