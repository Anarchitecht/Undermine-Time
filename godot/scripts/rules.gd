# Names and numbers of the commands and items, as the simulation counts them.
extends RefCounted

enum Op { ORDER, PLACE, WALL, RAISE, DEMOLISH, PRODUCE, UNQUEUE, RALLY, RESEARCH, UNRESEARCH, GATE, FARM,
	JOB, UNJOB, MERGE, SPLIT, CHARGE, STASIS, FLAG, LAUNCH, STEER, LAND, GLIDER, UPGRADE, PUMP, SWAP, OFFER,
	ACCEPT, REFUSE, STANCE, PRIORITY, OFF, SURRENDER, CHAT, REWIND, PAUSE, RESUME, BLACK, MODE, FEED, AUTO,
	SWITCH, REGROUP }
enum Do { STOP, MOVE, SWEEP, PATROL, ATTACK_UNIT, ATTACK_BLD, HOLD, ENTER, GATHER, BUILD, REPAIR, RECYCLE,
	BURN, CRANK, RUIN, PICK, CROSS, CONVERT_UNIT, CONVERT_BLD, HEAL, INSPECT, PHASE, JOIN, TOGGLE, LEAVE,
	FARM, JOB, RELEASE, DRY, REBUILD }
enum It { ME, PLAYER, UNIT, BUILDING, OWN, JOB, CHARGE, DROP, RUIN, PORTAL, WORM, SCRAP, MARKET, OFFER,
	EMBARGO, STATUS, INTEL }
enum K { CENTER, TOWER, WALL, GATE, MELEE, MAGIC, RANGED, COMBINING, UNIVERSITY, GRANARY, MINE, QUARRY,
	MILL, HOSPITAL, MARKET, PUMP, SLUICE, TIME_TOWER, LAUNCHPAD }
enum T { COMBINING, GRANARY, MILL, QUARRY, MINE, TOWER, WALL, GATE, MELEE, MAGIC, RANGED, HOSPITAL, MARKET,
	SLUICE, PUMP, TIME_TOWER, LAUNCHPAD, SUBTERRANEAN, INTELLIGENCE, STANDARD, INTENSIVE, PERMACULTURE,
	IRRIGATED, SEED, PLANTING, FERTILIZATION, TREE_IRRIGATION, ORCHARD, CLONES, SLASH, FASTER, PROSPECTING,
	WOOD_PUMP, CLOAKING, PHASING, STASIS, WARP, SHAPED, SABOTAGE, BLACK, TUBES }

const WORKS := 1
const CARRIES := 2
const CLOAKED := 4
const FROZEN := 8
const CAUGHT := 16
const FIGHTS := 32
const CLIMBS := 64
const LADDER := 128
const FLIES := 256
const ON_TOP := 512
const HIDDEN := 1024

# What people cost, as the simulation counts it (crates/sim/src/game/tune.rs).
const WORKER := [40, 0, 0, 0]
const SOLDIER := [60, 0, 0, 0]
const SPY := [100, 0, 0, 0]
const MERGE := 10            # food, timber and metal for each soldier of a joined unit
const BRUTE_TIMBER := 30

const RES := ["Food", "Timber", "Stone", "Metal", "Time crystals"]

# The colour of time crystals now, for one of their three hues: as in shaders/crystal.gdshaderinc.
static func crystal(k: int) -> Color:
	var a := TAU * (k / 3.0 + 0.55 + Time.get_ticks_msec() / 180000.0)
	var b := 0.77 + 0.07 * cos(a - 1.9)
	var x := 0.165 * cos(a)
	var y := 0.165 * sin(a)
	var l := pow(b + 0.3963378 * x + 0.2158038 * y, 3.0)
	var m := pow(b - 0.1055613 * x - 0.0638542 * y, 3.0)
	var s := pow(b - 0.0894842 * x - 1.2914855 * y, 3.0)
	var c := Color(4.0767417 * l - 3.3077116 * m + 0.2309699 * s, -1.2684380 * l + 2.6097574 * m - 0.3413194 * s, -0.0041961 * l - 0.7034186 * m + 1.7076147 * s)
	c = c.clamp()
	return Color(pow(c.r, 0.4545), pow(c.g, 0.4545), pow(c.b, 0.4545))


const RES_COL: Array[Color] = [Color(0.95, 0.45, 0.35), Color(0.74, 0.52, 0.30), Color(0.78, 0.78, 0.80), Color(0.85, 0.62, 0.42), Color(0.45, 0.95, 1.0)]
const TYPES := ["Melee", "Magic", "Ranged"]
const ORDERS := {0: "No order", 1: "Moves", 2: "Attack-move", 3: "Patrols", 4: "Attacks", 6: "Holds position",
	7: "Goes in", 8: "Crosses a wall", 9: "Merges or splits", 10: "Converts", 11: "Heals", 12: "Inspects", 13: "Sets a charge",
	14: "Phases", 15: "Joins a spy", 16: "Works a sluice", 17: "Trades", 20: "Gathers food", 21: "Gathers timber",
	22: "Mines stone", 23: "Mines ore", 24: "Mines crystal", 25: "Farms", 26: "Builds", 27: "Repairs", 28: "Digs",
	29: "Fills", 30: "Recycles", 31: "Plants trees", 32: "Burns forest", 33: "Cranks a pump", 34: "Clears a ruin",
	35: "Picks up a load", 36: "Dries mud"}


# "2 Melee · 1 Ranged", or the name of the single type.
static func army_name(m: int, g: int, r: int) -> String:
	var n := [m, g, r]
	if m + g + r == 1:
		return TYPES[n.find(1)] + " soldier"
	var parts: Array[String] = []
	for i in 3:
		if n[i] > 0:
			parts.append("%d %s" % [n[i], TYPES[i]])
	var s := " · ".join(parts)
	return s + (" (siege brute)" if mini(m, mini(g, r)) > 0 else "")


# What it costs to join soldiers into one unit.
static func merge_cost(n: Array) -> Array:
	var k: int = n[0] + n[1] + n[2]
	return [k * MERGE, k * MERGE + (BRUTE_TIMBER if n.min() > 0 else 0), 0, k * MERGE]


# Everything that a unit has cost: kind 0 worker, 1 soldiers, 2 spy.
static func unit_cost(kind: int, n: Array) -> Array:
	if kind != 1:
		return WORKER if kind == 0 else SPY
	var k: int = n[0] + n[1] + n[2]
	var c := merge_cost(n) if k > 1 else [0, 0, 0, 0]
	for i in 4:
		c[i] += k * SOLDIER[i]
	return c


static func clock(s: int) -> String:
	return "%d:%02d" % [s / 60, s % 60]


static func cost_text(c: Array) -> String:
	var out: Array[String] = []
	for i in c.size():
		if c[i] > 0:
			out.append("%d %s" % [c[i], RES[i].to_lower()])
	return ", ".join(out) if not out.is_empty() else "free"
