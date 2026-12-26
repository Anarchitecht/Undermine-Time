//! The reversible state of a match (§15.2): one value that is copied for a snapshot.

use super::grid::{Grid, Shared};
use super::tune::*;
use alloc::collections::{BTreeMap, BTreeSet};
use alloc::string::String;
use alloc::vec::Vec;

/// Materials of a prism (§3.2). The bit `RUBBLE` marks a prism that records stone and metal.
pub const OPEN: u8 = 0;
pub const SOIL: u8 = 1;
pub const STONE: u8 = 2;
pub const ORE: u8 = 3;
pub const CRYSTAL: u8 = 4;
pub const RUBBLE: u8 = 8;

/// Kinds of resource, in the order of every list of costs.
pub const FOOD: usize = 0;
pub const TIMBER: usize = 1;
pub const ROCK: usize = 2;
pub const METAL: usize = 3;
pub const CRYSTALS: usize = 4;

/// No owner: a neutral thing.
pub const NOBODY: u8 = 255;

/// A cell: a column of 15 prisms and what its surface holds.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Column {
    pub mat: [u8; LEVELS],
    /// Bit i: the prism of level index i is full of water.
    pub water: u16,
    /// Bit i: a wall's underground part fills the prism of level index i (§5.3).
    pub uw: u16,
    /// Fertility in thousandths (§8.2).
    pub fert: u16,
    /// Growth of the tree in thousandths of its harvest age; 0 without a tree (§8.4).
    pub tree: u16,
    /// Timber left on a cell whose felling has begun; 0 before it begins.
    pub wood: u16,
    pub forage: u16,
    /// Tenths of a second until the mud is dry (§7.5).
    pub mud: u16,
    /// The structure on the cell, or 0.
    pub bld: u32,
    /// The granary whose farm holds the cell, or 0.
    pub farm: u32,
    /// A tube between a barracks and a combining center lies on the surface: no unit walks there.
    pub tube: bool,
    /// The surface was dug, filled or blown up: bare earth instead of grass.
    pub bare: bool,
}

impl Column {
    pub const fn ground(top: i32) -> Column {
        let mut mat = [OPEN; LEVELS];
        let mut i = 0;
        while (i as i32) < top && i < LEVELS {
            mat[i] = SOIL;
            i += 1;
        }
        Column { mat, water: 0, uw: 0, fert: 1000, tree: 0, wood: 0, forage: 0, mud: 0, bld: 0, farm: 0, tube: false, bare: false }
    }
    /// The number of the floor on the highest solid prism: the level index above it.
    #[inline]
    pub fn top(&self) -> i32 {
        // The materials as one number, the lowest level in its lowest byte: the zero bytes at its
        // upper end are the open prisms on top.
        let mut b = [OPEN; 16];
        b[..LEVELS].copy_from_slice(&self.mat);
        16 - (u128::from_le_bytes(b).leading_zeros() / 8) as i32
    }
    #[inline]
    pub fn kind(&self, li: i32) -> u8 {
        if (0..LEVELS as i32).contains(&li) { self.mat[li as usize] & 7 } else { OPEN }
    }
    /// True if ground or an underground wall fills the prism; everything below level −7 is rock.
    #[inline]
    pub fn solid(&self, li: i32) -> bool {
        li < 0 || (li < LEVELS as i32 && (self.mat[li as usize] != OPEN || self.uw >> li & 1 == 1))
    }
    #[inline]
    pub fn wet(&self, li: i32) -> bool {
        (0..LEVELS as i32).contains(&li) && self.water >> li & 1 == 1
    }
    /// The level index at which a unit on floor `f` swims, or `f` on dry ground.
    #[inline]
    pub fn swim(&self, f: i32) -> i32 {
        let mut e = f;
        while self.wet(e) {
            e += 1;
        }
        e
    }
    /// True if a unit can stand on floor `f`.
    #[inline]
    pub fn floor(&self, f: i32) -> bool {
        self.solid(f - 1) && !self.solid(f)
    }
    /// Open levels above floor `f`, up to 9.
    pub fn room(&self, f: i32) -> i32 {
        (0..9).take_while(|k| !self.solid(f + k)).count() as i32
    }
    /// True if no ground lies above floor `f`.
    #[inline]
    pub fn sky(&self, f: i32) -> bool {
        f >= self.top()
    }
}

/// The kinds of structure (§16).
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
#[repr(u8)]
pub enum BK {
    Center,
    Tower,
    Wall,
    Gate,
    MeleeB,
    MagicB,
    RangedB,
    Combining,
    University,
    Granary,
    Mine,
    Quarry,
    Mill,
    Hospital,
    Market,
    Pump,
    Sluice,
    TimeTower,
    Launchpad,
}
pub const KINDS: [BK; 19] = [
    BK::Center,
    BK::Tower,
    BK::Wall,
    BK::Gate,
    BK::MeleeB,
    BK::MagicB,
    BK::RangedB,
    BK::Combining,
    BK::University,
    BK::Granary,
    BK::Mine,
    BK::Quarry,
    BK::Mill,
    BK::Hospital,
    BK::Market,
    BK::Pump,
    BK::Sluice,
    BK::TimeTower,
    BK::Launchpad,
];

impl BK {
    pub fn of(i: u8) -> Option<BK> {
        KINDS.get(i as usize).copied()
    }
    /// Structures that the ground does not have to be flat for, and that flooding never harms.
    pub fn is_fort(self) -> bool {
        matches!(self, BK::Tower | BK::Wall | BK::Gate)
    }
    pub fn barracks(self) -> Option<usize> {
        match self {
            BK::MeleeB => Some(0),
            BK::MagicB => Some(1),
            BK::RangedB => Some(2),
            _ => None,
        }
    }
    /// Cost, building time in seconds of one worker, height in levels (§16, open).
    pub fn data(self) -> (Cost, i32, i32) {
        match self {
            BK::Center => ([200, 200, 200, 0], 60, 3),
            BK::MeleeB | BK::MagicB | BK::RangedB => ([0, 80, 60, 0], 45, 2),
            BK::Combining => ([0, 100, 80, 0], 60, 2),
            BK::University => ([0, 80, 80, 20], 60, 2),
            BK::Granary => ([0, 60, 0, 0], 25, 2),
            BK::Mine => ([0, 60, 40, 0], 30, 2),
            BK::Quarry => ([0, 60, 20, 0], 30, 2),
            BK::Mill => ([0, 40, 20, 0], 25, 2),
            BK::Hospital => ([0, 80, 60, 20], 45, 2),
            BK::Market => ([0, 80, 40, 20], 40, 2),
            BK::Pump => ([0, 30, 20, 20], 20, 1),
            BK::Sluice => ([0, 30, 20, 10], 20, 1),
            BK::TimeTower => ([0, 100, 150, 50], 90, 5),
            BK::Launchpad => ([0, 60, 20, 40], 40, 0),
            BK::Tower | BK::Wall | BK::Gate => ([0; 4], 0, 0),
        }
    }
}

/// One step of a price: C·(e^(H/a) − 1) (§4.2), rounded to a whole number.
pub fn tower_stone(h: i32) -> i32 {
    use crate::num::{Fixed, Rounding, Whole};
    let e = Fixed::quotient_of_wholes(Whole::new(i64::from(h)), Whole::new(TOWER_A)).exp();
    let r = e.minus(Fixed::from_whole(Whole::new(1))).times_whole(Whole::new(TOWER_C));
    r.to_whole(Rounding::Nearest).get() as i32
}

/// The whole cost of a tower or gate of height `h` (§4.2, §5.5).
pub fn tower_cost(h: i32) -> Cost {
    let s = tower_stone(h);
    let m = (s - tower_stone(METAL_FREE.min(h))) * TOWER_METAL_PCT / 100;
    [0, s * TOWER_TIMBER_PCT / 100, s, m]
}

/// The whole cost of one cell of a wall of height `h` and depth `d` (§5.2, §5.3).
pub fn wall_cost(h: i32, d: i32) -> Cost {
    let (a, b) = (tower_cost(h), tower_cost(d));
    core::array::from_fn(|i| {
        let v = a[i] + b[i];
        (v * WALL_PCT + 50) / 100 + i32::from(i == ROCK && v > 0 && v * WALL_PCT < 50)
    })
}

/// The stage of growth of a time tower, from 0 to `TOWER_STAGES`: stage n needs 4·n² stored crystals.
pub fn tower_stage(crystals: i32) -> i32 {
    (0..TOWER_STAGES).take_while(|n| crystals >= 4 * (n + 1) * (n + 1)).count() as i32
}

/// Health of a structure at full height, in hundredths of a hit point.
pub fn max_hp(k: BK, h: i32) -> i32 {
    match k {
        BK::Tower => TOWER_HP * h.max(1),
        BK::Wall => WALL_HP * h.max(1),
        BK::Gate => GATE_HP * h.max(1),
        BK::Sluice => SLUICE_HP,
        BK::Center | BK::TimeTower => CENTER_HP,
        _ => BUILDING_HP,
    }
}

/// An item in the queue of a producing building.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Prod {
    Worker,
    Soldier,
    /// A spy with this many crystals.
    Spy(u8),
    /// A combined unit: numbers of melee, magic and ranged soldiers.
    Forge([u8; 3]),
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Default)]
pub enum Method {
    #[default]
    Standard,
    Intensive,
    Permaculture,
}

/// A farm: up to 7 cells worked by one worker (§8.2).
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Farm {
    pub cells: Vec<u32>,
    pub method: Method,
    /// Thousandths of food that wait on the farm.
    pub ready: i32,
    pub yielded: i32,
    pub timber_t: i32,
    pub worker: u32,
}

/// A structure.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Building {
    pub id: u32,
    pub kind: BK,
    pub owner: u8,
    /// Middle cell, or the first cell of a tower.
    pub cell: u32,
    pub cells: Vec<u32>,
    /// Floor on which it stands.
    pub base: i32,
    pub h: i32,
    pub depth: i32,
    pub want_h: i32,
    pub want_depth: i32,
    pub hp: i32,
    pub max: i32,
    pub done: bool,
    pub paid: bool,
    /// Work done and needed, in ticks of one worker.
    pub work: i32,
    pub need: i32,
    pub born: u32,
    pub queue: Vec<Prod>,
    pub prog: i32,
    pub rally: Option<Rally>,
    /// Gate or sluice: opening in ticks from 0 (closed) to `GATE_CLOSE_T` (open).
    pub open: i32,
    /// 0 closed, 1 open, 2 automatic.
    pub mode: u8,
    pub pad: bool,
    /// Sizes of the stored gliders.
    pub gliders: Vec<u8>,
    /// The size of the glider being built, or 0, and its progress.
    pub glider: u8,
    pub glider_t: i32,
    /// The unit in the top position, or 0.
    pub garrison: u32,
    pub inside: Vec<u32>,
    pub farms: Vec<Farm>,
    pub farm_want: i32,
    pub method: Method,
    /// Combining center: a university stands on it.
    pub uni: bool,
    /// Soldiers received by a combining center: melee, magic, ranged.
    pub held: [i32; 3],
    /// Barracks: the combining center that its tube reaches, and whether it feeds it.
    pub tube: u32,
    /// The cells between the two that the tube crosses.
    pub pipe: Vec<u32>,
    pub feed: bool,
    pub crystals: i32,
    pub flooded: bool,
    /// Flooded once since it was last dry and repaired.
    pub broken: bool,
    /// The owner to which the building returns, and the tick at which it does (§12.5).
    pub back: Option<(u8, u32)>,
    /// Pump: intake and outlet cell; work in ticks of one worker; burning timber.
    pub pump: (u32, u32),
    pub pump_w: i32,
    pub burn: bool,
    /// Wall or gate: destroyed part of a siege (largest brute that hit it).
    pub breach: u8,
    /// The largest other unit that hit it.
    pub crowd: u8,
    /// Hit points that the soldiers held in a combining center lack, and those of the unit in work.
    pub hurt: i32,
    pub forge_hurt: i32,
    /// Height of the gate that is built into a standing wall.
    pub gate_h: i32,
    pub last_hit: u8,
    /// Raiders fight inside a captured tower from this tick (§13.11).
    pub raid_t: u32,
    /// The segment of a wall, for selecting it as one.
    pub seg: u32,
    /// An addition that workers build: 0 none, 1 launchpad, 2 university, 3 a gate in a wall.
    pub up: u8,
    /// The player that lost a captured tower and can retake it (§13.11).
    pub former: u8,
}

impl Building {
    /// True if workers have something to build here.
    pub fn pending(&self) -> bool {
        !self.done || self.want_h > self.h || self.want_depth > self.depth || self.up != 0
    }
    /// The level index of the top.
    pub fn top(&self) -> i32 {
        self.base + self.h
    }
    pub fn full_height(&self) -> i32 {
        self.h + if self.uni { BK::University.data().2 } else { 0 }
    }
}

/// Where new units go, and what they do there.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Rally {
    pub node: u32,
    /// Gather the source on that cell.
    pub gather: bool,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
#[repr(u8)]
pub enum UK {
    Worker,
    Soldier,
    Spy,
    Mutant,
    Carrier,
}

/// What a unit attacks.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Target {
    Unit(u32),
    Building(u32, u32),
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Order {
    None,
    Move(u32),
    /// Attack-move to a node.
    Sweep(u32),
    Patrol(u32, u32),
    Attack(Target),
    Hold,
    /// Go into a tower or a hospital. The flag asks for the top position.
    Enter(u32, bool),
    /// Work: gather a source, build, dig, farm.
    Work(Work),
    /// Cross a wall by ladder at a wall cell, and go on to a node.
    Cross(u32, u32),
    /// Stand still while a merge or a split runs (group number).
    Regroup(u32),
    /// Spy orders.
    Convert(Target, u32),
    Heal(u32),
    Inspect,
    Charge(u32),
    /// Phase in a straight line to a node.
    Phase(u32),
    /// Join spies into one combo spy.
    Join(u32),
    /// Walk to a building of another player and act on it (sluice).
    Toggle(u32),
    /// Carrier: to the partner and back.
    Trade(u32),
}

/// The work of a worker.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Work {
    /// Gather this resource; the source is a cell and a level index (or 99 for the surface).
    Gather { res: u8, cell: u32, li: u8 },
    Farm { granary: u32, farm: u8 },
    Build(u32),
    Repair(u32),
    Dig { job: u32, cell: u32, li: u8 },
    Fill { job: u32, cell: u32, li: u8 },
    Recycle { cell: u32, li: u8 },
    Plant { mill: u32, cell: u32 },
    Burn { cell: u32 },
    Crank(u32),
    /// Carry crystals or stored goods out of ruins.
    Ruin { ruin: u32 },
    /// Pick up a load that lies on a cell.
    Pick { cell: u32 },
    Dry { cell: u32 },
}

/// What a worker carries.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Load {
    Res(u8, i32),
    /// One prism of soil, with the stone and metal that it records as rubble.
    Soil(i32, i32),
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Flight {
    /// Position in thousandths of a cell width: x along the row, y across the rows.
    pub x: i32,
    pub y: i32,
    pub alt: i32,
    /// 0 east, 1 south, 2 west, 3 north (§13.9).
    pub heading: u8,
    /// Ticks since the last drop.
    pub t: i32,
    pub size: u8,
    pub land: bool,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Unit {
    pub id: u32,
    pub owner: u8,
    pub kind: UK,
    /// Numbers of melee, magic and ranged soldiers.
    pub n: [u8; 3],
    pub hp: i32,
    pub max: i32,
    /// Column and floor. Floor 16 is the top of the structure on the cell.
    pub cell: u32,
    pub f: u8,
    pub next: Option<(u32, u8)>,
    pub prog: i32,
    pub need: i32,
    /// The rest of the route, last node first.
    pub path: Vec<u32>,
    pub path_to: u32,
    /// The route ends at the nearest place that can be reached, not at the goal.
    pub part: bool,
    pub wait: i32,
    /// The building that the unit is in, or 0.
    pub inside: u32,
    pub fly: Option<Flight>,
    pub order: Order,
    pub queue: Vec<Order>,
    /// The player gave the present work (§9.4).
    pub assigned: bool,
    pub carry: Option<Load>,
    /// Ticks of work done on the present load.
    pub t: i32,
    pub free_since: u32,
    pub delivered: i32,
    // Combat.
    pub target: Option<Target>,
    /// The tick at which the present strike started, or 0; the tick of the next strike.
    pub strike: u32,
    pub ready: u32,
    /// Damage on its way to the unit.
    pub doomed: i32,
    pub home: u32,
    pub hit_at: u32,
    pub last_hit: u8,
    // Water.
    pub drown: i32,
    // Siege brute: 0 not set, 1 ladder, 2 breach; the wall cell on which it stands as a ladder.
    pub mode: u8,
    pub ladder: u32,
    /// The ladder on which the unit climbs, and the progress.
    pub climb: u32,
    pub climb_t: i32,
    // Spy.
    pub level: u8,
    pub spies: u8,
    pub cloak: bool,
    pub phase_t: i32,
    pub enemy_control: bool,
    pub detect: bool,
    pub sabotage: bool,
    pub boom: i32,
    pub seen_until: u32,
    /// Bit p: player p knows this spy.
    pub known: u8,
    // Mutant.
    pub made: u32,
    pub eaten: i32,
    pub parts: Vec<[u8; 3]>,
    // Carrier: goods aboard, deal, and whether it has swapped.
    pub goods: [i32; 5],
    pub deal: u32,
    pub swapped: bool,
    pub stasis: u32,
    pub portal: u32,
    /// People that a detecting spy has inspected.
    pub asked: Vec<u32>,
}

impl Unit {
    pub fn soldiers(&self) -> i32 {
        i32::from(self.n[0]) + i32::from(self.n[1]) + i32::from(self.n[2])
    }
    /// The number that the unit counts toward its owner's population (§9.2).
    pub fn pop(&self) -> i32 {
        match self.kind {
            UK::Worker => 1,
            UK::Spy => i32::from(self.spies),
            UK::Carrier => 0,
            _ => self.soldiers(),
        }
    }
    /// Complete sets of one soldier of each type (§5.7).
    pub fn sets(&self) -> i32 {
        i32::from(self.n[0].min(self.n[1]).min(self.n[2]))
    }
    pub fn is_brute(&self) -> bool {
        self.kind == UK::Soldier && self.sets() > 0
    }
    pub fn balanced(&self) -> bool {
        self.is_brute() && self.n[0] == self.n[1] && self.n[1] == self.n[2]
    }
    /// Height in levels for gates and tunnels (§5.5).
    pub fn height(&self) -> i32 {
        if self.kind == UK::Soldier { 1 + self.soldiers() / 3 } else { 1 }
    }
    pub fn range(&self) -> i32 {
        RANGE[self.soldiers().clamp(0, 6) as usize]
    }
    /// Base sight radius (§10.6).
    pub fn sight(&self) -> i32 {
        match self.kind {
            UK::Worker | UK::Carrier => 5,
            UK::Spy => 10,
            _ => self.range() + 1,
        }
    }
    pub fn node(&self) -> u32 {
        node(self.cell, self.f)
    }
    pub fn moving(&self) -> bool {
        self.next.is_some() || !self.path.is_empty()
    }
}

/// A place where a unit can stand: a cell and a floor; floor 16 is the top of a structure.
pub const ROOF: u8 = 16;
#[inline]
pub fn node(c: u32, f: u8) -> u32 {
    c * 17 + u32::from(f)
}
#[inline]
pub fn split(n: u32) -> (u32, u8) {
    (n / 17, (n % 17) as u8)
}

/// A volume that workers dig or fill (§18.9).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Job {
    pub id: u32,
    pub owner: u8,
    pub fill: bool,
    /// Mine stone, ore and crystal in the volume too.
    pub mine: bool,
    /// Prisms that are left, as cell and mask of level indices.
    pub prisms: BTreeMap<u32, u16>,
    /// The whole volume of a dig: soil that slides into it is dug out again.
    pub whole: BTreeMap<u32, u16>,
    /// The cell on which the soil is piled, or `u32::MAX` for the workers' choice.
    pub pile: u32,
    pub blocked_until: u32,
}

/// What a destroyed structure left behind: goods that any worker can carry off.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Ruin {
    pub id: u32,
    pub cells: Vec<u32>,
    pub goods: [i32; 5],
    /// Crystals that the ruins held at first (§15.7).
    pub first: i32,
    /// The former owner, for the ruins of a time tower.
    pub time_tower: Option<u8>,
}

/// A cell of a wall or a gate that was destroyed (§5.7).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Gap {
    pub owner: u8,
    /// Soldiers of the largest unit that made the breach; 0 lets every unit through.
    pub size: u8,
    pub h: i32,
    pub depth: i32,
    pub seg: u32,
    pub gate: bool,
}

/// An explosive charge or a stasis bomb (§12.4).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Charge {
    pub id: u32,
    pub owner: u8,
    pub cell: u32,
    pub prisms: BTreeMap<u32, u16>,
    /// The tick at which it explodes; `u32::MAX` for a proximity mine.
    pub at: u32,
    /// The prism at which the spy sets the charge: cell and level index.
    pub spot: (u32, u8),
    /// Landing centre of a warp explosion.
    pub warp: Option<u32>,
    /// Stasis bomb: radius and duration in seconds.
    pub stasis: Option<(i32, i32)>,
    pub armed: bool,
}

/// A hit on its way (§10.2).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Shot {
    pub at: u32,
    pub from: u32,
    pub owner: u8,
    pub target: Target,
    /// Hits of melee, magic and ranged damage; damage without a type.
    pub n: [u8; 3],
    pub plain: i32,
    pub tower: bool,
    pub spy: bool,
    pub origin: u32,
    pub doomed: i32,
}

/// Units that merge or split in the field (§10.8).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Regroup {
    pub id: u32,
    pub owner: u8,
    pub units: Vec<u32>,
    pub into: Vec<[u8; 3]>,
    pub left: i32,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Offer {
    pub id: u32,
    pub from: u8,
    pub to: u8,
    pub market: u32,
    pub other: u32,
    pub give: [i32; 5],
    pub ask: [i32; 5],
    pub ends: u32,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Embargo {
    pub owner: u8,
    pub destroyer: u8,
    pub allies: u8,
    pub ends: u32,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Worm {
    pub cell: u32,
    /// The direction in which it crawls, 0 to 5.
    pub dir: u8,
    pub ends: u32,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Portal {
    pub cell: u32,
    pub opened: u32,
}

/// What a player remembers of a cell (§10.6).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Memory {
    pub column: Column,
    /// Bit i: the prism of level index i is known. Bit 15: the surface has been seen.
    pub known: u16,
}

/// A structure as a player last saw it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Seen {
    pub kind: BK,
    pub owner: u8,
    pub cell: u32,
    pub cells: Vec<u32>,
    pub base: i32,
    pub h: i32,
    pub depth: i32,
    pub hp: i32,
    pub max: i32,
    pub done: bool,
    /// How far a gate is open, or the stage of growth of a time tower.
    pub open: i32,
    pub garrison: [u8; 3],
    pub pad: bool,
    pub glider: bool,
    pub uni: bool,
    pub tube: u32,
    pub part: u8,
    pub seg: u32,
}

/// Kinds of automatic work in the priority list (§9.4): building, digging, five resources.
pub const WORKS: usize = 7;

#[derive(Clone)]
pub struct Player {
    pub alive: bool,
    /// 0 a person, 1 the computer player, `practice::STILL` a seat that never gives an order.
    pub ai: u8,
    pub name: String,
    pub stock: [i32; 5],
    pub half: [i32; 4],
    pub room: [i32; 5],
    pub pop: i32,
    pub cap: i32,
    pub spies: i32,
    /// Bit i: research item i is known.
    pub tech: u64,
    /// Research items in work, with progress in ticks.
    pub research: Vec<(u8, i32)>,
    pub research_queue: Vec<u8>,
    /// Chosen level toward each player: 0 enemy, 1 neutral, 2 ally (card HX31-COOP), and the
    /// tick at which a lowering takes effect.
    pub stance: [u8; 8],
    pub lower: [(u8, u32); 8],
    /// Ticks until elimination, or −1.
    pub countdown: i32,
    pub landed: bool,
    pub under_attack: u32,
    /// The cell of the last attack alert.
    pub alarm_at: u32,
    /// Order of priority of the kinds of work, and the kinds that are switched off.
    pub priority: [u8; WORKS],
    pub off: u8,
    pub vis: Vec<u16>,
    pub mem: Shared<Memory>,
    pub seen: BTreeMap<u32, Seen>,
    /// The zone of each cell when the player last saw it.
    pub zones: Vec<u8>,
    /// Loads, ruins and wrecks as last seen: kind of item and number, with cell and values.
    pub left: BTreeMap<(u8, u32), (u32, Vec<i32>)>,
    /// Counted enemy units: composition, and the tick at which each was last seen (§10.7).
    pub intel: BTreeMap<u32, ([u8; 3], u32)>,
    pub black: [i32; 5],
    /// Destroyed parts of closed rings (§5.8).
    pub breaches: BTreeSet<u32>,
    pub entry: u32,
    pub won: bool,
    /// Crystals spent since the start; a rewind takes back none of them (§15.3).
    pub spent: i32,
    /// What a computer player keeps in mind (`ai::mind`).
    pub mind: [i32; super::ai::mind::SLOTS],
}

/// What players see and hear happen.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Event {
    /// A text for one player, or for all with `NOBODY`.
    Note(u8, String),
    /// Attack alert for a player at a cell.
    Alarm(u8, u32),
    /// `at` holds the sight bits of its two ends (see `World::sight_bit`).
    Shot { from: u32, to: u32, origin: u32, cell: u32, kind: u8, ticks: u8, at: (u8, u8) },
    Blast { cell: u32, li: u8, n: u16 },
    Collapse { cell: u32, kind: u8 },
    /// Soil slid: the first cell that gave way, and the number of prisms in this update.
    Slide { cell: u32, n: u16 },
    Death { cell: u32, unit: u32, at: u8 },
    Portal { cell: u32 },
    Rewind { player: u8, seconds: i32 },
    Chat { from: u8, to: u8, text: String },
    End,
}

#[derive(Clone)]
pub struct World {
    pub tick: u32,
    pub grid: Grid,
    pub rng: u64,
    /// Tenths of the match speed factor (§5.8): 10, 15, 20 or 25.
    pub speed: i32,
    pub map: Shared<Column>,
    pub rubble: BTreeMap<(u32, u8), (i32, i32)>,
    pub springs: Vec<(u32, u8)>,
    pub spring_acc: i32,
    /// The spring cell that gives the next prism.
    pub spring_at: u32,
    /// The middle of each outcropping, with its material (§15.5).
    pub lodes: Vec<(u32, u8)>,
    pub units: BTreeMap<u32, Unit>,
    pub blds: BTreeMap<u32, Building>,
    pub jobs: BTreeMap<u32, Job>,
    pub ruins: BTreeMap<u32, Ruin>,
    /// Destroyed cells of walls and gates that nobody has built on since.
    pub gaps: BTreeMap<u32, Gap>,
    pub drops: BTreeMap<u32, [i32; 5]>,
    pub charges: BTreeMap<u32, Charge>,
    pub shots: Vec<Shot>,
    pub groups: BTreeMap<u32, Regroup>,
    pub offers: Vec<Offer>,
    pub deals: BTreeMap<u32, [u32; 2]>,
    pub embargoes: Vec<Embargo>,
    /// Goods and value reserves of the nonplayer market.
    pub market: [(i64, i64); 4],
    pub worms: Vec<Worm>,
    pub portals: Vec<Portal>,
    pub scrap: BTreeMap<u32, (u8, bool)>,
    pub players: Vec<Player>,
    pub zone: Vec<u8>,
    pub next_id: u32,
    // Work that a change of the ground has caused.
    pub water_on: bool,
    pub slide: BTreeSet<u32>,
    pub support: BTreeSet<u32>,
    pub zone_dirty: bool,
    /// Sources and places that no worker could reach, and until when they are left out.
    pub bad: BTreeMap<(u32, u8), u32>,
    pub winner: Option<u8>,
    pub over: bool,
    /// What happened in the present tick.
    pub events: Vec<Event>,
}

impl World {
    pub fn id(&mut self) -> u32 {
        self.next_id += 1;
        self.next_id
    }
    pub fn event(&mut self, e: Event) {
        self.events.push(e);
    }
    pub fn note(&mut self, p: u8, t: &str) {
        self.events.push(Event::Note(p, t.into()));
    }
    /// A random whole number below `n`, from the generator that is part of the state (§19.3).
    pub fn rand(&mut self, n: u32) -> u32 {
        self.rng = self.rng.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.rng;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        ((z ^ (z >> 31)) % u64::from(n.max(1))) as u32
    }
    /// The level in force between two players: 0 enemies, 1 neutral, 2 allies.
    pub fn level(&self, a: u8, b: u8) -> u8 {
        if a == b {
            return 2;
        }
        let g = |x: u8, y: u8| {
            self.players.get(x as usize).map_or(1, |p| p.stance.get(y as usize).copied().unwrap_or(1))
        };
        g(a, b).min(g(b, a))
    }
    pub fn friends(&self, a: u8, b: u8) -> bool {
        a == b || (a != NOBODY && b != NOBODY && self.level(a, b) == 2)
    }
    pub fn enemies(&self, a: u8, b: u8) -> bool {
        a != NOBODY && b != NOBODY && a != b && self.level(a, b) == 0
    }
    /// The zone of a cell as a player knows it: of ground out of sight the one that it last saw.
    pub fn shown_zone(&self, p: u8, c: u32) -> u8 {
        let x = &self.players[p as usize];
        let (z, old) = (self.zone[c as usize], x.zones[c as usize]);
        if self.friends(z, p) || x.vis[c as usize] != 0 || self.friends(old, p) { z } else { old }
    }
    /// The structure on a cell.
    pub fn on(&self, c: u32) -> Option<&Building> {
        match self.map.get(c).bld {
            0 => None,
            b => self.blds.get(&b),
        }
    }
    /// The height at which a node lies: level index of the floor, or of the water's surface.
    pub fn level_of(&self, n: u32) -> i32 {
        let (c, f) = split(n);
        if f == ROOF {
            self.on(c).map_or_else(|| self.map.get(c).top(), Building::top)
        } else {
            self.map.get(c).swim(i32::from(f))
        }
    }
    pub fn surface(&self, c: u32) -> u32 {
        node(c, self.map.get(c).top() as u8)
    }
    pub fn has(&self, p: u8, tech: Tech) -> bool {
        self.players.get(p as usize).is_some_and(|x| x.tech >> tech as u8 & 1 == 1)
    }
    pub fn can_pay(&self, p: u8, c: &Cost) -> bool {
        self.players.get(p as usize).is_some_and(|x| (0..4).all(|i| x.stock[i] >= c[i]))
    }
    pub fn pay(&mut self, p: u8, c: &Cost) -> bool {
        if !self.can_pay(p, c) {
            return false;
        }
        let x = &mut self.players[p as usize];
        for i in 0..4 {
            x.stock[i] -= c[i];
            x.half[i] = (x.half[i] - c[i]).max(0);
        }
        true
    }
}

macro_rules! techs {
    ($($id:ident $name:literal $cost:expr, $secs:literal, $branch:literal, [$($pre:ident)*], $text:literal;)*) => {
        /// The research items (§11.3).
        #[derive(Clone, Copy, Debug, PartialEq, Eq)]
        #[repr(u8)]
        pub enum Tech { $($id),* }
        /// Name, cost, seconds, branch (0 general, 1 food, 2 timber, 3 stone and metal, 4 spies),
        /// items needed before, and what the item does.
        pub const TECHS: &[(&str, Cost, i32, u8, &[Tech], &str)] =
            &[$(($name, $cost, $secs, $branch, &[$(Tech::$pre),*], $text)),*];
        const ALL: &[Tech] = &[$(Tech::$id),*];
        impl Tech {
            pub fn of(i: u8) -> Option<Tech> { ALL.get(i as usize).copied() }
        }
    };
}
techs! {
    Combining "Combining center" [60, 60, 0, 0], 20, 0, [], "Builds the combining center, which every other item needs.";
    Granary "Granary" [30, 40, 0, 0], 15, 0, [Combining], "Builds granaries, from which farms grow.";
    Mill "Lumber mill" [30, 40, 0, 0], 15, 0, [Combining], "Builds lumber mills, which store timber and plant trees.";
    Quarry "Quarry" [30, 40, 0, 0], 15, 0, [Combining], "Builds quarries, which store stone.";
    Mine "Mine" [30, 40, 20, 0], 15, 0, [Combining], "Builds mines, which store metal.";
    Tower "Tower" [40, 60, 40, 0], 20, 0, [Combining], "Builds towers: range, sight and housing.";
    Wall "Wall" [30, 40, 40, 0], 15, 0, [Tower], "Builds walls between towers and gates.";
    Gate "Gate" [30, 40, 40, 0], 15, 0, [Tower], "Builds gates.";
    Melee "Melee barracks" [60, 60, 0, 0], 20, 0, [Combining], "Builds melee barracks.";
    Magic "Magic barracks" [60, 60, 0, 0], 20, 0, [Combining], "Builds magic barracks.";
    Ranged "Ranged barracks" [60, 60, 0, 0], 20, 0, [Combining], "Builds ranged barracks.";
    Hospital "Hospital" [80, 60, 40, 0], 30, 0, [Combining], "Builds hospitals, which heal units.";
    Market "Market" [60, 80, 40, 0], 30, 0, [Combining], "Builds markets.";
    Sluice "Sluice gate" [40, 60, 40, 20], 25, 0, [Combining], "Builds sluice gates.";
    Pump "Pump" [40, 60, 40, 40], 30, 0, [Combining], "Builds pumps, which lift water.";
    TimeTower "Time tower" [100, 100, 100, 40], 40, 0, [Combining], "Builds time towers, which store time crystals and allow rewinds.";
    Launchpad "Launchpad" [80, 120, 40, 60], 40, 0, [Tower], "Builds launchpad tops, which build and launch gliders.";
    Subterranean "Subterranean building" [80, 100, 80, 20], 40, 0, [Combining], "Allows buildings in dug space.";
    Intelligence "Intelligence" [150, 80, 40, 40], 45, 0, [Combining], "Counts the enemy units seen and recommends an army against them.";
    Standard "Standard farming" [30, 30, 0, 0], 10, 1, [Granary], "Farms with a normal yield; land wears out by 1 % a minute.";
    Intensive "Intensive farming" [80, 60, 0, 20], 25, 1, [Standard], "Double yield; land wears out by 2 % a minute.";
    Permaculture "Permaculture" [60, 80, 0, 0], 30, 1, [Standard], "0.6 of the yield, which rises by 2 % a minute up to double.";
    IrrigatedFields "Irrigated fields" [100, 80, 20, 0], 40, 1, [Standard], "Farm cells beside water yield 30 % more.";
    ImprovedSeed "Improved seed" [150, 60, 0, 20], 45, 1, [Standard], "Farms yield 20 % more.";
    Planting "Tree planting" [40, 40, 0, 0], 15, 2, [Mill], "Lumber mill workers plant trees.";
    Fertilization "Fertilization" [80, 60, 0, 0], 30, 2, [Planting], "Trees grow 1.39 times as fast.";
    TreeIrrigation "Irrigation" [60, 80, 20, 0], 30, 2, [Planting], "Trees beside water grow 1.3 times as fast.";
    OrchardSeed "Orchard seed" [80, 60, 0, 0], 30, 2, [Planting], "Trees grow 1.2 times as fast.";
    Clones "Clones" [120, 80, 0, 40], 45, 2, [OrchardSeed], "Trees grow 1.4 times as fast, in place of orchard seed.";
    SlashBurn "Slash and burn" [40, 40, 0, 0], 20, 2, [Mill], "Burn ripe forest to make its land fertile.";
    FasterMining "Faster mining" [100, 80, 60, 60], 45, 3, [Mine], "Mining takes 30 % less time.";
    Prospecting "Prospecting" [100, 60, 60, 40], 45, 3, [Mine], "Shows the ground 2 cells deep around open underground cells.";
    WoodPump "Wood-fired pump" [40, 120, 40, 60], 40, 3, [Pump], "Pumps burn timber instead of being cranked.";
    Cloaking "Cloaking" [120, 40, 20, 40], 40, 4, [Combining], "Spies become invisible for 1 crystal a second.";
    Phasing "Phasing" [160, 40, 40, 60], 50, 4, [Cloaking], "Spies walk through walls and ground.";
    Stasis "Stasis bombs" [200, 40, 40, 80], 60, 4, [Phasing], "Spies set bombs that stop time for units.";
    Warp "Warp explosions" [240, 60, 60, 100], 60, 4, [Stasis], "A blast whose soil falls in your own zone.";
    Shaped "Shaped charges" [120, 40, 40, 60], 45, 4, [Combining], "Draw charges of any shape in three dimensions.";
    Sabotage "Sabotage" [100, 40, 20, 20], 30, 4, [Combining], "Disguised spies destroy what they gather.";
    BlackMarket "Black market" [140, 40, 40, 40], 40, 4, [Sabotage Market], "Buy what your saboteurs gathered.";
    Tubes "Three more barracks" [80, 100, 60, 0], 30, 0, [Combining], "Opens the other three spaces around every combining center: two barracks of each type in place of one.";
}

/// The research item that a building type needs.
pub fn tech_of(k: BK) -> Option<Tech> {
    Some(match k {
        BK::Center => return None,
        BK::Tower => Tech::Tower,
        BK::Wall => Tech::Wall,
        BK::Gate => Tech::Gate,
        BK::MeleeB => Tech::Melee,
        BK::MagicB => Tech::Magic,
        BK::RangedB => Tech::Ranged,
        BK::Combining | BK::University => Tech::Combining,
        BK::Granary => Tech::Granary,
        BK::Mine => Tech::Mine,
        BK::Quarry => Tech::Quarry,
        BK::Mill => Tech::Mill,
        BK::Hospital => Tech::Hospital,
        BK::Market => Tech::Market,
        BK::Pump => Tech::Pump,
        BK::Sluice => Tech::Sluice,
        BK::TimeTower => Tech::TimeTower,
        BK::Launchpad => Tech::Launchpad,
    })
}
