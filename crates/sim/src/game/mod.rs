//! The rules of the playable game (`docs/decisions/2026-12-22-playable-game-first.md`).
//!
//! `World` is the whole state of a match in one value. A tick changes it from commands and
//! nothing else, so equal commands give equal worlds. `Match` adds snapshots, the command log
//! and the ledger that make rewinds (§15).

pub mod ai;
pub mod air;
pub mod base;
pub mod cmd;
pub mod grid;
pub mod ground;
pub mod mapgen;
pub mod market;
pub mod path;
pub mod play;
pub mod practice;
pub mod sight;
pub mod spy;
pub mod time;
pub mod tune;
pub mod units;
pub mod view;
pub mod work;
pub mod world;

use alloc::collections::{BTreeMap, BTreeSet};
use alloc::string::String;
use alloc::vec::Vec;
use grid::{Grid, Shared};
use path::Scratch;
use tune::*;
use world::*;

/// One player as match setup lists it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Seat {
    pub name: String,
    /// 0 a person, 1 the computer.
    pub ai: u8,
    pub team: u8,
}

/// What match setup chooses.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Setup {
    pub number: u32,
    pub w: i32,
    pub h: i32,
    pub spring: i32,
    /// Match speed in tenths: 10, 15, 20 or 25 (§5.8).
    pub speed: i32,
    pub seats: Vec<Seat>,
}

/// Who plays a seat: 0 a person, 1 the computer. Older setups and saved matches hold 2 and 3 for
/// computer players of two strengths, which the game no longer has (owner, 2026-12-26).
pub fn played_by(ai: u8) -> u8 {
    ai.min(1)
}

impl World {
    pub fn new(s: &Setup) -> World {
        let (w, h) = (s.w.clamp(40, 200), s.h.clamp(40, 200) & !1);
        let n = s.seats.len();
        let made = mapgen::make(&mapgen::MapSetup { number: s.number, w, h, players: n, spring: s.spring });
        let grid = Grid { w, h };
        let blank = Memory { column: Column::ground(0), known: 0 };
        let players = s
            .seats
            .iter()
            .enumerate()
            .map(|(i, seat)| Player {
                alive: true,
                ai: played_by(seat.ai),
                name: seat.name.clone(),
                stock: [0; 5],
                half: [0; 4],
                room: [0; 5],
                pop: 0,
                cap: 0,
                spies: 0,
                tech: 0,
                research: Vec::new(),
                research_queue: Vec::new(),
                stance: core::array::from_fn(|j| {
                    let same = s.seats.get(j).is_some_and(|o| o.team != 0 && o.team == seat.team);
                    if same || i == j { 2 } else { 0 }
                }),
                lower: [(0, 0); 8],
                countdown: -1,
                landed: false,
                under_attack: 0,
                alarm_at: 0,
                priority: [0, 1, 2, 3, 4, 5, 6],
                off: 0,
                vis: alloc::vec![0; grid.len()],
                mem: Shared::new(grid.len(), blank),
                seen: BTreeMap::new(),
                zones: alloc::vec![NOBODY; grid.len()],
                left: BTreeMap::new(),
                intel: BTreeMap::new(),
                black: [0; 5],
                breaches: BTreeSet::new(),
                entry: made.entries[i],
                won: false,
                spent: 0,
                mind: [0; ai::mind::SLOTS],
            })
            .collect();
        let g = RESERVE * n as i64;
        let mut x = World {
            tick: 0,
            grid,
            rng: u64::from(s.number) << 8,
            speed: s.speed.clamp(10, 25),
            map: made.map,
            rubble: BTreeMap::new(),
            springs: made.springs,
            lodes: made.lodes,
            spring_acc: 0,
            spring_at: 0,
            units: BTreeMap::new(),
            blds: BTreeMap::new(),
            jobs: BTreeMap::new(),
            ruins: BTreeMap::new(),
            gaps: BTreeMap::new(),
            drops: BTreeMap::new(),
            charges: BTreeMap::new(),
            shots: Vec::new(),
            groups: BTreeMap::new(),
            offers: Vec::new(),
            deals: BTreeMap::new(),
            embargoes: Vec::new(),
            market: core::array::from_fn(|i| (g, g * PRICES[i])),
            worms: Vec::new(),
            portals: Vec::new(),
            scrap: BTreeMap::new(),
            players,
            zone: alloc::vec![NOBODY; grid.len()],
            next_id: 0,
            water_on: true,
            slide: BTreeSet::new(),
            support: BTreeSet::new(),
            zone_dirty: true,
            bad: BTreeMap::new(),
            winner: None,
            over: false,
            events: Vec::new(),
        };
        x.springs.sort_unstable();
        for p in 0..n as u8 {
            let c = x.players[p as usize].entry;
            let f = x.map.get(c).top() as u8;
            let u = x.new_unit(p, UK::Worker, [0; 3], c, f);
            let (cx, cy) = x.grid.xy(c);
            let (dx, dy) = (cx - x.grid.w / 2, cy - x.grid.h / 2);
            let head = match (dx.abs() >= dy.abs(), dx < 0, dy < 0) {
                (true, true, _) => 0,
                (true, false, _) => 2,
                (false, _, true) => 1,
                _ => 3,
            };
            x.take_off(u, c, ZERO + 1 + START_ALT, head, START_WORKERS as u8);
        }
        x
    }

    /// One tick of the match (§19.4): 1/20 of a second.
    pub fn step(&mut self, s: &mut Scratch) {
        self.tick += 1;
        let now = self.tick;
        self.index_units(s);
        s.budget = PATH_TICK;
        self.units_tick(s);
        self.land_shots();
        self.charges_tick();
        self.regroup_tick();
        self.buildings_tick();
        self.research_tick();
        if now.is_multiple_of(SLOW) {
            self.flow();
        }
        if !self.slide.is_empty() {
            self.settle();
        }
        if !self.support.is_empty() {
            self.check_support();
        }
        self.worms_tick();
        self.reap();
        if now.is_multiple_of(10) {
            self.count_players();
        }
        if now.is_multiple_of(20) {
            self.farms_tick();
            self.black_tick();
            self.dry();
            let blds: Vec<u32> = self.blds.values().filter(|b| b.raid_t != 0).map(|b| b.id).collect();
            for b in blds {
                self.raid_tick(b);
            }
            for p in 0..self.players.len() as u8 {
                if now / 20 % 2 == u32::from(p) % 2 && self.players[p as usize].alive {
                    self.assign(p);
                }
                for q in 0..8 {
                    let (l, t) = self.players[p as usize].lower[q];
                    if t != 0 && now >= t {
                        self.players[p as usize].stance[q] = l;
                        self.players[p as usize].lower[q] = (0, 0);
                        self.zone_dirty = true;
                    }
                }
            }
            self.offers.retain(|o| o.ends > now);
            self.embargoes.retain(|e| e.ends > now);
            self.bad.retain(|_, t| *t > now);
            if !self.over {
                self.judge();
            }
        }
        if now.is_multiple_of(200) {
            self.forest_tick();
        }
        if self.zone_dirty {
            self.zones();
        }
        for p in 0..self.players.len() as u8 {
            if (now + u32::from(p) * 3).is_multiple_of(10) || now == 1 {
                self.sight(s, p);
            }
        }
    }
}
