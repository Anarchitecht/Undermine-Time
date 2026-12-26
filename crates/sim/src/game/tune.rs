//! Every number of the playable game, each with the section of the GDD it belongs to.
//! The numbers that the GDD leaves open (§21) are listed in `docs/review-later.md`.
//! Times are in ticks unless the name says otherwise; hit points are in hundredths.

/// Ticks per second (§19.4).
pub const TPS: i32 = 20;
/// Levels of the terrain, −7 to +7 (§3.1).
pub const LEVELS: usize = 15;
/// The index of level 0.
pub const ZERO: i32 = 7;
/// Hundredths of a hit point in one hit point.
pub const HP: i32 = 100;

// ---- movement (§10.5, card Q-U2-003) ----
/// Progress units of one step to a neighbouring cell.
pub const STEP: i32 = 18000;
/// Progress in one tick on flat ground: 2 cells per second.
pub const WALK: i32 = 1800;
pub const UP_NUM: i32 = 119;
pub const UP_DEN: i32 = 180;
pub const DOWN_PCT: i32 = 119;
/// Ladder speeds in percent (§5.6).
pub const LADDER_UP: i32 = 90;
pub const LADDER_DOWN: i32 = 110;
pub const FALL_PCT: i32 = 5;
/// Most nodes one route search visits, and all searches of one tick together.
pub const PATH_MAX: usize = 24000;
pub const PATH_TICK: usize = 60000;

// ---- soldiers (§10.2) ----
pub const SOLDIER_HP: i32 = 100 * HP;
/// Damage of one hit of one soldier.
pub const HIT: i32 = 10 * HP;
pub const WORKER_HIT: i32 = 9 * HP;
pub const STRIKE_T: i32 = 10;
pub const HIT_T: i32 = 20;
/// Flight speed of a hit, cells per second (card Q-GEN-041).
pub const HIT_SPEED: i32 = 20;
/// 0.67 to the power k, in ten-thousandths.
pub const RESIST: [i32; 13] =
    [10000, 6700, 4489, 3008, 2015, 1350, 905, 606, 406, 272, 182, 122, 82];
/// Whole-cell ranges for 1 to 6 soldiers (card HX31-RANGE).
pub const RANGE: [i32; 7] = [5, 5, 5, 5, 6, 6, 7];
/// Head start of the larger unit for each soldier of difference (card HX31-RANGE).
pub const HEAD_START: i32 = 4;
pub const ORDINARY_STRUCT_PCT: i32 = 25;
pub const BRUTE_TOWER_PCT: i32 = 10;
/// Hit points that one worker repairs in one second.
pub const REPAIR: i32 = 30;
pub const UNDER_ATTACK_T: u32 = 200;
/// So long after a hit a unit that attacks a structure looks for soldiers to strike back at.
pub const ANSWER_T: u32 = 3 * TPS as u32;

// ---- production (§11, open) ----
pub const WORKER_FOOD: i32 = 40;
pub const WORKER_T: i32 = 12 * TPS;
pub const SOLDIER_FOOD: i32 = 60;
pub const SOLDIER_T: i32 = 20 * TPS;
pub const SPY_FOOD: i32 = 100;
pub const SPY_T: i32 = 40 * TPS;
/// Merging, for each soldier of the new unit.
pub const MERGE_COST: i32 = 10;
pub const BRUTE_TIMBER: i32 = 30;
pub const FORGE_T: i32 = 10 * TPS;
/// Merging in the field takes this many times the forging time, and splitting a quarter of the
/// merging time (§10.8).
pub const FIELD_MERGE: i32 = 2;
pub const SPLIT_DIV: i32 = 4;
pub const QUEUE_MAX: usize = 10;

// ---- work (§6.2, open) ----
/// Units of a resource in one load, and in one mined prism.
pub const LOAD: i32 = 10;
/// Units of each resource in one load.
pub const LOADS: [i32; 5] = [LOAD, LOAD, 30, 30, LOAD];
pub const DIG_T: i32 = 2 * TPS;
pub const STONE_T: i32 = 6 * TPS;
pub const ORE_T: i32 = 6 * TPS;
pub const CRYSTAL_T: i32 = 15 * TPS;
pub const FILL_T: i32 = TPS;
pub const RECYCLE_T: i32 = 10 * TPS;
pub const FASTER_MINING_PCT: i32 = 70;
pub const SHORING: i32 = 1;
/// Levels of ground over a dug space that its timber holds.
pub const ROOF_HELD: i32 = 3;
pub const IDLE_T: u32 = 40;
pub const RETRY_T: u32 = 200;
pub const REACH: i32 = 30;
/// The recycling fraction 1 − 1/e in thousandths (§8.7).
pub const RECYCLE_PM: i32 = 632;
pub const SLIDES_MAX: usize = 500;
/// Share of food and timber lost when a storing building falls, percent (card Q-E1-009).
pub const STORE_LOSS_PCT: i32 = 33;

// ---- food and timber (§8.2 to §8.4, open) ----
/// Food of one fresh standard farm cell in one minute, in thousandths.
pub const FARM_YIELD: i32 = 5000;
pub const FARM_TIMBER: i32 = 2;
/// Food a cell yields before it is rebuilt, and the timber of a rebuild.
pub const FARM_REBUILD_FOOD: i32 = 100;
pub const FARM_REBUILD_TIMBER: i32 = 1;
pub const PERMA_TIMBER: i32 = 1;
pub const FARM_MAX_CELLS: i32 = 70;
pub const FORAGE: i32 = 150;
/// Food in one load from the wild.
pub const FORAGE_LOAD: i32 = 15;
pub const TREE_MAX: i32 = 60;
/// Growth of a tree whose age is its harvest age (k·t = 1), in ten-thousandths.
pub const RIPE: i32 = 10000;
pub const WILD_TREE: i32 = 50000;
pub const PLANT_T: i32 = 5 * TPS;
pub const PLANT_RADIUS: i32 = 6;

// ---- storage (§8.1, open) ----
pub const CENTER_STORE: i32 = 300;
pub const STORE: i32 = 1000;
pub const CENTER_HOUSING: i32 = 15;
pub const TIME_TOWER_CRYSTALS: i32 = 50;
/// Stages in which a time tower grows with the crystals in it; everyone who sees it sees its stage.
pub const TOWER_STAGES: i32 = 12;

// ---- market (§8.8, cards HX34) ----
pub const RESERVE: i64 = 2500;
pub const PRICES: [i64; 4] = [100, 100, 150, 200];
pub const CARRIER_HP: i32 = 200 * HP;
pub const CARRIER_LOAD: i32 = 500;
pub const CARRIER_PCT: i32 = 125;
pub const OFFER_T: u32 = 60 * TPS as u32;
pub const EMBARGO_T: u32 = 300 * TPS as u32;

// ---- structures (§4.2, §5.2, §5.7, open) ----
/// Tower cost C·(e^(H/a) − 1) with C = 60 and a = 6, for heights 0 to 40.
pub const TOWER_C: i64 = 60;
pub const TOWER_A: i64 = 6;
pub const TOWER_H_MAX: i32 = 40;
/// Timber for each unit of stone, percent; metal for the levels above 7, percent.
pub const TOWER_TIMBER_PCT: i32 = 30;
pub const TOWER_METAL_PCT: i32 = 30;
pub const METAL_FREE: i32 = 7;
/// One wall cell costs this share of a tower of the same height, percent.
pub const WALL_PCT: i32 = 10;
pub const WALL_HP: i32 = 930 * HP;
pub const TOWER_HP: i32 = 2000 * HP;
pub const GATE_HP: i32 = 930 * HP;
pub const SLUICE_HP: i32 = 1000 * HP;
pub const BUILDING_HP: i32 = 3000 * HP;
pub const CENTER_HP: i32 = 6000 * HP;
pub const GATE_CLOSE_T: i32 = 60;
pub const ZONE_R: i32 = 5;
pub const LOBE_R: i32 = 6;
/// An area larger than this share of the map does not count as enclosed, percent.
pub const ENCLOSED_MAX_PCT: i32 = 40;
/// Distance from the middle of a combining center to the middle of a space for a barracks.
pub const PLOT: i32 = 4;

// ---- water (§7, cards HX33) ----
/// Prisms a spring cell adds in one second, in thousandths.
pub const SPRING_PM: i32 = 20;
/// Tenths of a second until the centre of a drained bed is dry, and the mark of a cell that has
/// just drained.
pub const MUD_T: i32 = 900;
pub const MUD_NEW: u16 = 901;
pub const FLOOD_GRACE: i32 = 7 * TPS;
/// Hit points (hundredths) an underwater unit loses in one tick after the grace time.
pub const FLOOD_HIT: i32 = 10 * HP / TPS;
/// Ticks one worker cranks to lift one prism one level.
pub const CRANK_T: i32 = 8 * TPS;
pub const PUMP_WORKERS: usize = 4;
/// Water moves this many cells for each slow update through open space.
pub const SLOW: u32 = 4;

// ---- hospital (open) ----
pub const HOSPITAL_CAP: usize = 12;
pub const HEAL_PCT: i32 = 90;

// ---- spies (§12) ----
pub const SPY_MAX: i32 = 3;
pub const SPY_CONVERT_T: i32 = 20 * TPS;
pub const SPY_BUILDING_T: i32 = 40 * TPS;
pub const NEUTRAL_FACTOR: i32 = 3;
pub const EXPLOSIVE: i32 = 343;
pub const PROXIMITY: i32 = 2;
pub const SEEN_T: u32 = 30 * TPS as u32;
pub const INSPECT_T: i32 = 2 * TPS;
/// e^(n−1) in thousandths for 1 to 3 spies.
pub const COMBO: [i32; 4] = [1000, 1000, 2718, 7389];

// ---- computer players ----
/// A computer player without a city center surrenders after this many seconds without an army.
pub const AI_HOPE: i32 = 120;
/// Soldiers of the first wave; later waves are larger, by one soldier for each 3 minutes at most.
pub const AI_WAVE: i32 = 24;
/// Minute at which walls start, minute of the first tunnel, minute of the first launchpad, and
/// minutes between two raids.
pub const AI_WALLS_AT: i32 = 18;
pub const AI_TUNNEL_AT: i32 = 15;
pub const AI_AIR_AT: i32 = 30;
pub const AI_RAID: i32 = 6;
/// The charge of a computer player: greatest number of prisms, and seconds until it explodes.
pub const SPY_BLOCK: i32 = 81;
pub const SPY_FUSE: i32 = 8;
/// Greatest population that the towers of a computer player are built for. With 260 it won no more
/// matches than with 180.
pub const AI_PEOPLE: i32 = 180;
/// Ticks for which a computer player counts an enemy unit that it has seen.
pub const AI_RECALL: u32 = 480 * TPS as u32;
/// What a complete set of three types is worth beside the result of fights, in quarter percents.
pub const AI_SET: i32 = 24;
/// Share in the strength of both sides, percent: below the first a group withdraws, from the
/// second on the city's units meet an attack, at the third no further unit is called.
pub const AI_YIELD: i32 = 34;
pub const AI_STAND: i32 = 38;
pub const AI_SURE: i32 = 70;
/// Seconds without attacks after a group withdrew.
pub const AI_REST: i32 = 60;
/// The same for a city that is full of people, from minute 20.
pub const AI_REST_FULL: i32 = 10;
/// Units with less than this share of their hit points go into a hospital, percent.
pub const AI_HURT: i32 = 55;
/// Before this minute single soldiers merge into units of 3, later into units of 6.
pub const AI_SMALL: i32 = 12;
/// Soldiers of a raid.
pub const AI_PARTY: i32 = 9;
/// Seconds that a rewind goes back before the start of the attack.
pub const AI_BACK: i32 = 45;
/// Workers of a city.
pub const AI_WORKERS: i32 = 60;
/// From this number of workers on, the food goes to the first army until it has this many soldiers.
pub const AI_FEW: i32 = 36;
pub const AI_FIRST_ARMY: i32 = 20;
/// Minute from which it wants a second city center.
pub const AI_CENTER_AT: i32 = 6;
/// Timber, stone, metal and crystal that a city uses in a minute beside its army, and timber and
/// stone for each soldier that it can train in that minute.
pub const AI_TIMBER: i32 = 100;
pub const AI_TIMBER_MAN: i32 = 20;
pub const AI_STONE: i32 = 60;
pub const AI_STONE_MAN: i32 = 10;
pub const AI_METAL: i32 = 20;
pub const AI_CRYSTAL: i32 = 40;
/// The reserve of each resource that the workers fill, and the store at which they stop.
pub const AI_STORE: [i32; 5] = [150, 200, 150, 100, 60];
pub const AI_PLENTY: i32 = 600;
/// Worth of a landing place at which a glider lands at once; it falls to 0 within a minute.
pub const AI_SITE: i32 = 1500;
/// Workers run from enemy soldiers within this distance.
pub const AI_FLEE: i32 = 8;
/// Farthest combining center from the city center.
pub const AI_CITY: i32 = 24;
/// Workers before the first soldier.
pub const AI_FIRST: i32 = 12;
/// Singles of one type that wait in a combining center, and that stand in the field.
pub const AI_HELD: i32 = 3;
pub const AI_SINGLES: i32 = 12;
/// Farm cells of one granary.
pub const AI_FIELD: i32 = 49;
/// Groups of one combining center and three barracks.
pub const AI_GROUPS: usize = 4;
/// Height of the walls and of the towers at their corners, and what stays in store beside them.
pub const AI_WALL_H: i32 = 2;
pub const AI_CORNER_H: i32 = 4;
pub const AI_WALL_SPARE: i32 = 30;
/// Radius of the ring of walls: least, greatest, and the one that is preferred.
pub const RING_MIN: i32 = 11;
pub const RING_MAX: i32 = 18;
pub const RING_BEST: i32 = 14;

// ---- gliders (§13) ----
pub const GLIDER_COST: i32 = 25;
pub const GLIDER_T: i32 = 20 * TPS;
/// Progress of a glider in one tick: 4 cells per second, in 1/1000 cells.
pub const GLIDER_SPEED: i32 = 200;
pub const START_ALT: i32 = 14;
pub const RETAKE_T: i32 = 10 * TPS;

// ---- mutants (§10.10) ----
pub const MUTANT_PCT: i32 = 25;
pub const MUTANT_HIT_T: i32 = 2 * TPS;

// ---- time (§15) ----
pub const REWIND_MAX: i32 = 600;
pub const WORM_WINDOW: u32 = 600 * TPS as u32;
pub const WORM_LIMIT: i32 = 300;
pub const WORMS: usize = 5;
/// How long a worm crawls, and the ticks it needs for one cell.
pub const WORM_T: u32 = 30 * TPS as u32;
pub const WORM_STEP: u32 = 5;
pub const PORTAL_T: u32 = 100 * TPS as u32;
pub const PORTAL_GRACE: u32 = 60 * TPS as u32;
pub const SNAP_T: u32 = 10 * TPS as u32;
pub const COUNTDOWN: i32 = 300 * TPS;
pub const PAUSE_T: i32 = 60 * TPS;
pub const PAUSES: i32 = 3;
pub const START_WORKERS: usize = 3;

// ---- deposits (§8.5, §15.5) ----
pub const DEPOSIT_S0: i32 = 24;
/// Largest deposit of one level as a share of one player's share of the map, in thousandths.
pub const DEPOSIT_CAP_PM: i32 = 60;
pub const POCKETS: i32 = 3;

/// Cost of one item: food, timber, stone, metal.
pub type Cost = [i32; 4];
