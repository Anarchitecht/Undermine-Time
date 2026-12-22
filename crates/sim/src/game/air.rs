//! Gliders (§13), hits on them (§14.5), and fights inside a captured tower (§13.11).

use super::tune::*;
use super::world::*;

const MOVE: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

impl World {
    /// Ticks of one altitude segment: the time to fly across the map (§13.2).
    pub fn segment(&self) -> i32 {
        self.grid.w.max(self.grid.h) * 1000 / GLIDER_SPEED
    }

    pub fn under_glider(&self, x: i32, y: i32) -> Option<u32> {
        let r = y.div_euclid(1000);
        self.grid.at((x - 500 * (r & 1)).div_euclid(1000), r)
    }

    pub fn take_off(&mut self, id: u32, cell: u32, alt: i32, heading: u8, size: u8) {
        let (x, y) = self.grid.xy(cell);
        let u = self.units.get_mut(&id).unwrap();
        u.fly = Some(Flight {
            x: x * 1000 + 500 * (y & 1) + 500,
            y: y * 1000 + 500,
            alt,
            heading: heading % 4,
            t: 0,
            size,
            land: false,
        });
        (u.inside, u.cell, u.next, u.f) = (0, cell, None, ROOF);
        u.path.clear();
        u.order = Order::None;
        u.queue.clear();
    }

    /// Launches a unit from a launchpad, or from a tower top on which a glider lies.
    pub fn launch_glider(&mut self, id: u32, heading: u8) {
        let u = &self.units[&id];
        let (n, cell, p) = (u.soldiers().max(1) as u8, u.cell, u.owner);
        let Some(b) = self.on(cell).filter(|b| b.kind == BK::Tower && b.done) else { return };
        let (bid, top) = (b.id, b.top());
        if u.kind == UK::Mutant || u.kind == UK::Carrier {
            return;
        }
        if self.friends(b.owner, p) && b.pad {
            let fit = (0..b.gliders.len()).filter(|i| b.gliders[*i] >= n).min_by_key(|i| b.gliders[*i]);
            let Some(i) = fit else {
                self.note(p, "This tower has no glider large enough.");
                return;
            };
            let b = self.blds.get_mut(&bid).unwrap();
            let size = b.gliders.remove(i);
            b.inside.retain(|x| *x != id);
            if b.garrison == id {
                b.garrison = 0;
            }
            self.take_off(id, cell, top + 1, heading, size);
        } else if u.f == ROOF && self.scrap.get(&cell).is_some_and(|g| g.1 && g.0 >= n) {
            let size = self.scrap.remove(&cell).unwrap().0;
            self.take_off(id, cell, top + 1, heading, size);
        } else {
            self.note(p, "A glider starts from a tower with a launchpad top.");
        }
    }

    /// One tick of a flight.
    pub fn fly(&mut self, id: u32) {
        let seg = self.segment();
        let u = &self.units[&id];
        let mut f = u.fly.unwrap();
        let old = u.cell;
        let d = MOVE[f.heading as usize];
        (f.x, f.y) = (f.x + d.0 * GLIDER_SPEED, f.y + d.1 * GLIDER_SPEED);
        f.t += 1;
        if f.t >= seg {
            f.t = 0;
            f.alt -= 1;
        }
        let Some(c) = self.under_glider(f.x, f.y) else {
            // At the edge the glider turns back into the map.
            f = u.fly.unwrap();
            f.heading = (f.heading + 2) % 4;
            self.units.get_mut(&id).unwrap().fly = Some(f);
            return;
        };
        let ground = self.map.get(c).swim(self.map.get(c).top());
        let on = self.on(c).filter(|b| b.done || b.work > 0);
        let built = on.is_some();
        let (top, fort) = on.map_or((ground, false), |b| (b.top(), b.kind.is_fort()));
        let u = self.units.get_mut(&id).unwrap();
        if f.alt < top && built {
            // It hits the structure and falls at its foot.
            let fall = f.alt - self.map.get(old).top();
            u.cell = old;
            self.touch_down(id, old, self.map.get(old).top() as u8, false);
            if fall > 1 {
                self.hurt(id, fall * FALL_PCT, None);
            }
            return;
        }
        u.cell = c;
        u.fly = Some(f);
        if f.alt == top && fort || f.land && fort {
            self.touch_down(id, c, ROOF, true);
        } else if (f.land || f.alt <= ground) && !built {
            let g = self.map.get(c).top() as u8;
            self.touch_down(id, c, g, true);
        } else if f.alt <= top {
            // Over the roof of a building: it slides on at this height.
            u_alt(self, id, top + 1);
        }
    }

    fn touch_down(&mut self, id: u32, c: u32, f: u8, whole: bool) {
        let u = self.units.get_mut(&id).unwrap();
        let size = u.fly.take().map_or(1, |x| x.size);
        (u.cell, u.f, u.home, u.next) = (c, f, node(c, f), None);
        u.path.clear();
        u.path_to = 0;
        let (p, kind) = (u.owner, u.kind);
        self.scrap.insert(c, (size, whole));
        let first = p != NOBODY && !self.players[p as usize].landed;
        if first && kind == UK::Worker {
            self.players[p as usize].landed = true;
            for _ in 1..START_WORKERS {
                self.new_unit(p, UK::Worker, [0; 3], c, f);
            }
            self.note(p, "Your workers have landed. Build a city center: the first one is free.");
        }
    }

    /// Each hit turns the glider away from the tower (§14.5).
    pub fn deflect(&mut self, id: u32, from: u32, hits: i32) {
        let (a, b) = (self.grid.xy(from), self.grid.xy(self.units[&id].cell));
        let (dx, dy) = (b.0 - a.0, b.1 - a.1);
        let away = match (dx.abs() >= dy.abs(), dx >= 0, dy >= 0) {
            (true, true, _) => 0,
            (true, false, _) => 2,
            (false, _, true) => 1,
            _ => 3,
        };
        if let Some(f) = &mut self.units.get_mut(&id).unwrap().fly {
            for _ in 0..hits.clamp(1, 2) {
                f.heading = if f.heading == away { (away + 1) % 4 } else { away };
            }
        }
    }

    /// Building a glider, and the fight for a captured tower.
    pub fn glider_tick(&mut self, id: u32) {
        let speed = self.speed;
        let b = self.blds.get_mut(&id).unwrap();
        if b.glider != 0 {
            b.glider_t += speed;
            if b.glider_t >= GLIDER_T * i32::from(b.glider) * 10 {
                let n = core::mem::take(&mut b.glider);
                b.gliders.push(n);
                b.glider_t = 0;
                let p = b.owner;
                self.note(p, "A glider is ready.");
            }
        }
    }

    pub fn raid_tick(&mut self, id: u32) {
        let b = &self.blds[&id];
        if b.raid_t == 0 || self.tick < b.raid_t {
            return;
        }
        let (own, former) = (b.owner, b.former);
        let sum = |own_side: bool| -> i64 {
            b.inside
                .iter()
                .filter_map(|u| self.units.get(u))
                .filter(|u| (u.owner == own) == own_side)
                .map(|u| i64::from(u.hp))
                .sum()
        };
        let (d, a) = (sum(true), sum(false));
        let ids = b.inside.clone();
        let attackers_win = a > d;
        let (win, lose) = if attackers_win { (a, d) } else { (d, a) };
        for u in ids {
            let Some(u) = self.units.get_mut(&u) else { continue };
            if (u.owner != own) == attackers_win {
                u.hp = (i64::from(u.hp) * (win - lose) / win.max(1)).max(1) as i32;
            } else {
                u.hp = 0;
            }
        }
        let b = self.blds.get_mut(&id).unwrap();
        b.raid_t = 0;
        if attackers_win {
            b.garrison = 0;
            b.former = NOBODY;
            self.change_owner(id, former);
        }
    }
}

fn u_alt(w: &mut World, id: u32, alt: i32) {
    if let Some(f) = &mut w.units.get_mut(&id).unwrap().fly {
        f.alt = f.alt.max(alt);
    }
}
