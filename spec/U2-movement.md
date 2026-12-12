# U2 Movement of units

## 1. Header

- Systems: `U-MOVE`
- GDD sections: §5.5, §10.5, §17.1
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, W1-terrain.md, U1-units.md
- Status: reviewed
- Version: 4

## 2. Function

This file states how a unit walks on the hexagonal cells of the map. A unit stands on one cell at a time and walks in steps to one of the 6 neighbouring cells; it walks 2 cells per second on flat ground whatever its size, slower uphill and in mud, faster downhill, and never across a cliff. A player orders units to a place, on the ground or in a tunnel, and each unit takes a fastest route there over the terrain as it is, through tunnels where they lead; among equally fast routes a fixed order picks one, so two programs give every unit the same route. A unit that cannot reach the goal walks to the place of its own area nearest to it and stops; it searches again when its route closes, and stops on a cell that no other unit stands on. Enemy units block each other: a unit whose next cell an enemy unit holds waits, and after a short wait goes around the enemy near it; a player's own units and its teammates' units walk through each other. A unit passes an opening, such as a gate, only if it is not taller than the opening, and a unit that ducks in an opening slows down and makes the units behind it wait. A unit whose ground gives way falls and loses hit points for a fall of 2 levels or more.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §5.5 | A gate is an opening in a wall through which units move. | Other file: `S6-gates-attack-alert.md` states the gate; U-MOVE.007 states how a unit passes an opening |
| §5.5 | Gate height \(G\) is the height of the opening, in levels. | Other file: `S6-gates-attack-alert.md` states the gate height |
| §5.5 | A player can build a gate in two ways: | Other file: `S6-gates-attack-alert.md` states the placement of a gate |
| §5.5 | Insert it into an existing wall segment. | Other file: `S6-gates-attack-alert.md` states the placement of a gate |
| §5.5 | Build it first as a standalone node, then connect walls to it, | Other file: `S6-gates-attack-alert.md` states the placement of a gate |
| §5.5 | A gate's height may exceed the height of the wall it sits in. | Other file: `S6-gates-attack-alert.md` states the gate height |
| §5.5 | The owner opens and closes a gate. | Other file: `S6-gates-attack-alert.md` states who opens and closes a gate |
| §5.5 | An open gate lets any unit pass, including enemy units, under | U-MOVE.002, U-MOVE.007 |
| §5.5 | A closed gate blocks every unit. | U-MOVE.002, U-MOVE.006 |
| §5.5 | An open gate is therefore a route into the owner's zone | Explanation: consequence of U-MOVE.002 and U-MOVE.007 for an open gate |
| §5.5 | A gate opens fast and closes slowly. | Other file: `S6-gates-attack-alert.md` states the opening time and the closing time |
| §5.5 | It closes in \(T_{\mathrm{close}}=3\) s (provisional) and opens in a third | Other file: `S6-gates-attack-alert.md` states the opening time and the closing time |
| §5.5 | The closing time is the number that testing tunes; the opening | Other file: `S6-gates-attack-alert.md` states the opening time and the closing time |
| §5.5 | The closing time is long enough that an enemy unit following | Other file: `S6-gates-attack-alert.md` states the opening time and the closing time |
| §5.5 | A gate cannot close while any unit is inside the opening. | Other file: `S6-gates-attack-alert.md` states the closing of a gate |
| §5.5 | Closing pauses and resumes once the opening is clear. | Other file: `S6-gates-attack-alert.md` states the closing of a gate |
| §5.5 | When the owner orders a gate to close, the owner's own units | Other file: `S6-gates-attack-alert.md` states how units leave a closing gate |
| §5.5 | Each unit leaves toward one side: | Other file: `S6-gates-attack-alert.md` states how units leave a closing gate |
| §5.5 | A unit with an order to go out continues out. | Other file: `S6-gates-attack-alert.md` states how units leave a closing gate |
| §5.5 | Otherwise, if the owner is under attack, the unit moves inward, | Other file: `S6-gates-attack-alert.md` states how units leave a closing gate |
| §5.5 | Otherwise, the unit continues in its current direction of travel. | Other file: `S6-gates-attack-alert.md` states how units leave a closing gate |
| §5.5 | A player is under attack while any enemy unit has attacked | Other file: `S6-gates-attack-alert.md` states the under-attack state |
| §5.5 | An attack on a wall counts only if one of the player's | Other file: `S6-gates-attack-alert.md` states the under-attack state |
| §5.5 | The same state triggers the attack alert (§18.8). | Other file: `S6-gates-attack-alert.md` states the under-attack state and the attack alert |
| §5.5 | Enemy units do not move aside. | Other file: `S6-gates-attack-alert.md` states the closing of a gate |
| §5.5 | An enemy unit in the opening stops the gate closing until | Other file: `S6-gates-attack-alert.md` states the closing of a gate |
| §5.5 | Consequence: a defender cannot shut the gate behind a sortie in | Explanation: consequence of the closing of a gate, which `S6-gates-attack-alert.md` states |
| §5.5 | The owner's own units never hold a gate open against a | Explanation: consequence of the closing of a gate and of the ducking factor of U-MOVE.013 |
| §5.5 | Under attack, units default to retreating inside, so a player who | Explanation: consequence of how units leave a closing gate, which `S6-gates-attack-alert.md` states |
| §5.5 | A gate of height \(G\) costs the same as a tower of | Other file: `S6-gates-attack-alert.md` states the cost of a gate |
| §5.5 | Each additional level of opening height therefore costs more than the | Explanation: consequence of the cost of a gate, which `S6-gates-attack-alert.md` states |
| §5.5 | A unit made of \(n\) merged soldiers (§10.3) has height: | Other file: `U1-units.md` states the unit height (U-UNIT.015, U-UNIT.017) |
| §5.5 | Height rises by 1 for every 3 soldiers merged. | Other file: `U1-units.md` states the unit height (U-UNIT.015) |
| §5.5 | A size of 1, or a size that is a multiple of 3, is a full size. | Other file: `U1-units.md` states the size class (U-UNIT.016, U-UNIT.017) |
| §5.5 | Every other size is an interim size. | Other file: `U1-units.md` states the size class (U-UNIT.016) |
| §5.5 | A unit of size \(n\) at a gate of height \(G\): | U-MOVE.007 |
| §5.5 | \(G<S(n)\): the unit cannot pass. | U-MOVE.006, U-MOVE.007 |
| §5.5 | \(G=S(n)\) and full size: the unit passes at normal speed. | U-MOVE.007, U-MOVE.010, U-MOVE.013 |
| §5.5 | \(G=S(n)\) and interim size: the unit ducks and passes at reduced speed. | U-MOVE.007, U-MOVE.013 |
| §5.5 | Units queued behind it wait, so the flow of units through | U-MOVE.024 |
| §5.5 | \(G>S(n)\): the unit passes at normal speed. | U-MOVE.007, U-MOVE.013 |
| §5.5 | An interim unit therefore moves at normal speed only through a | Explanation: consequence of U-MOVE.007 and the unit height of U-UNIT.015 |
| §5.5 | The largest unit that passes a gate of height \(G\) at normal | U-MOVE.007 |
| §5.5 | A unit with \(k\) soldiers more than \(n_G\) passes at: | U-MOVE.007, U-MOVE.010, U-MOVE.013 |
| §5.5 | One soldier over gives about 37% speed. | Explanation: a result of U-MOVE.013, rounded to whole percent; case 10 |
| §5.5 | Two soldiers over gives about 14% speed. | Explanation: a result of U-MOVE.013, rounded to whole percent; case 10 |
| §5.5 | Three soldiers over raises the unit's height above \(G\), so the unit | Explanation: consequence of U-MOVE.007 and the unit height of U-UNIT.015; case 9 |
| §5.5 | 1 \| 1 | U-MOVE.007, U-MOVE.013 |
| §5.5 | 2 \| 1 | U-MOVE.007, U-MOVE.013 |
| §5.5 | 3 \| 2 | U-MOVE.007, U-MOVE.013 |
| §5.5 | 4 \| 2 | U-MOVE.007, U-MOVE.013 |
| §5.5 | 5 \| 2 | U-MOVE.007, U-MOVE.013 |
| §5.5 | 6 \| 3 | U-MOVE.007, U-MOVE.013 |
| §5.5 | The formula \(v_0e^{-k}\) is the rule. | U-MOVE.013 |
| §5.5 | The percentages in this table and in the breach table of | Explanation: the results of U-MOVE.013, rounded to whole percent; case 10 |
| §5.5 | Consequence: merging trades mobility through the player's own fortifications for | Explanation: consequence of U-MOVE.007 and the unit height of U-UNIT.015 |
| §5.5 | A unit made of one melee, one ranged, and one magic soldier | U-MOVE.007 |
| §5.5 | A player who merges must build gates at least as tall | Explanation: consequence of U-MOVE.007 and of the cost of a gate, which `S6-gates-attack-alert.md` states |
| §5.5 | Interim-sized units clog narrow gates and slow every unit queued behind | Explanation: consequence of U-MOVE.013 and U-MOVE.024 |
| §10.5 | Units can travel by land, through tunnels, through channels where | U-MOVE.002 |
| §10.5 | Units can travel by land, through tunnels, through channels where | Other file: `W3-channels.md` states travel through channels; U-MOVE.010 takes its water speed as a movement factor |
| §10.5 | Units can travel by land, through tunnels, through channels where | Other file: `G1-gliders-anti-air.md` states travel by glider |
| §10.5 | Every unit moves 2 cells per second on flat ground, whatever | U-MOVE.009, U-MOVE.010, U-MOVE.023, U-MOVE.030 |
| §10.5 | A step to a neighbouring cell 1 level higher or lower | U-MOVE.003, U-MOVE.005, U-MOVE.006, U-MOVE.027, U-MOVE.031 |
| §10.5 | Every step goes to one of the 6 neighbouring cells and | U-MOVE.003, U-MOVE.004, U-MOVE.029 |
| §10.5 | A route that does not run along a row or a | Explanation: consequence of U-MOVE.003 and U-MOVE.004 and of the straight distance between cell centres of W-TERRAIN.022; case 31 |
| §10.5 | A unit's route is a fastest route: no other route | U-MOVE.016, U-MOVE.017, U-MOVE.018, U-MOVE.019, U-MOVE.023, U-MOVE.025, U-MOVE.027 |
| §10.5 | Going uphill a unit moves at | U-MOVE.011 |
| §10.5 | The two factors multiply to 1. | Explanation: a result of the two parameters of U-MOVE.011; case 3 |
| §10.5 | Over equal distances up and down, the average speed is | Explanation: a result of the two parameters of U-MOVE.011; case 3 |
| §10.5 | Each unit stands on one cell, whatever its size, and a | U-MOVE.001, U-MOVE.015, U-MOVE.020 |
| §10.5 | A player's own units and its teammates' units pass through each | U-MOVE.008, U-MOVE.015, U-MOVE.024, U-MOVE.032 |
| §10.5 | Whether units larger than a given size take more than one | Question: Q-U2-002 |
| §10.5 | A unit whose ground is dug away, slides or caves in | U-MOVE.021 |
| §10.5 | A fall of 1 level does no damage (provisional). | U-MOVE.014 |
| §10.5 | A unit that falls or jumps 2 levels or more loses | U-MOVE.014 |
| §10.5 | The same rate applies to every fall: from a broken ladder | U-MOVE.014 |
| §10.5 | A unit jumps only from a wall top (§5.1); it never | U-MOVE.005, U-MOVE.006 |
| §10.5 | Climbing a ladder has its own speed (§5.6). | Other file: `U7-siege-brutes.md` states the ladder and its climbing speed |
| §10.5 | Movement must account for terrain state. | U-MOVE.018, U-MOVE.019, U-MOVE.021, U-MOVE.022, U-MOVE.024, U-MOVE.025, U-MOVE.026, U-MOVE.027, U-MOVE.028, U-MOVE.031 |
| §10.5 | Ordinary land, mud and water have different movement speeds (§7.3, | U-MOVE.009, U-MOVE.010, U-MOVE.011, U-MOVE.012 |
| §17.1 | Land transport is the baseline transportation system. | Explanation: an overview of §17; this file states movement on land |
| §17.1 | It is affected by terrain and surface conditions. | U-MOVE.011, U-MOVE.012 |
| §17.1 | Ordinary ground has the baseline movement and carrying characteristics. | U-MOVE.010 |
| §17.1 | Mud reduces movement speed to half the normal land value. | U-MOVE.012 |
| §17.1 | Trade carriers travel as wagons on land, at 125% of the | Other file: `E5-market.md` states the trade carrier and its speed |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `unit.cell_x` | whole number (F-FIX.001), one for each unit: the column number of the cell of its place | cells | 0 to `terrain.map_width` minus 1 | set by the rule that creates the unit (U-MOVE.001, F-STATE.010) | reversible |
| `unit.cell_y` | whole number (F-FIX.001), one for each unit: the row number of the cell of its place | cells | 0 to `terrain.map_height` minus 1 | set by the rule that creates the unit (U-MOVE.001, F-STATE.010) | reversible |
| `unit.level` | whole number (F-FIX.001), one for each unit: the level of its place | levels | the levels of the walkable places of U-MOVE.002 | set by the rule that creates the unit (U-MOVE.001, F-STATE.010) | reversible |
| `unit.next_x` | whole number (F-FIX.001), one for each unit: the column number of the cell of its next place | cells | 0 to `terrain.map_width` minus 1 | `unit.cell_x` (U-MOVE.001) | reversible |
| `unit.next_y` | whole number (F-FIX.001), one for each unit: the row number of the cell of its next place | cells | 0 to `terrain.map_height` minus 1 | `unit.cell_y` (U-MOVE.001) | reversible |
| `unit.next_level` | whole number (F-FIX.001), one for each unit: the level of its next place | levels | the levels of the walkable places of U-MOVE.002 | `unit.level` (U-MOVE.001) | reversible |
| `unit.step_progress` | fixed-point number (F-FIX.002), one for each unit: the time of its step that it has walked (U-MOVE.023) | ticks | 0 or more | 0 (U-MOVE.001) | reversible |
| `unit.route` | list (F-STATE.007) of places, each a column number, a row number and a level, three whole numbers (F-FIX.001); one for each unit: the places that it walks through after its next place, in the order of its steps | none | places of cells of the map | the empty list (U-MOVE.001) | reversible |
| `unit.move_order` | one of: none, move, room; one for each unit | none | none, move or room | none (U-MOVE.001) | reversible |
| `unit.goal_x` | whole number (F-FIX.001), one for each unit: the column number of the goal of its last command `move` | cells | 0 to `terrain.map_width` minus 1 | `unit.cell_x` (U-MOVE.001) | reversible |
| `unit.goal_y` | whole number (F-FIX.001), one for each unit: the row number of the goal of its last command `move` | cells | 0 to `terrain.map_height` minus 1 | `unit.cell_y` (U-MOVE.001) | reversible |
| `unit.goal_level` | whole number (F-FIX.001), one for each unit: the level of the goal of its last command `move` | levels | param:terrain.level.min to param:terrain.level.max | `unit.level` (U-MOVE.001) | reversible |
| `unit.wait_ticks` | whole number (F-FIX.001), one for each unit: the count of ticks that it has waited before a place that an enemy unit holds (U-MOVE.024) | ticks | 0 to param:unit.detour.wait_time converted to ticks (F-TICK.003) | 0 (U-MOVE.001) | reversible |

## 5. Rules

### U-MOVE.001

A place is a cell together with a level. Each unit has a place, the cell with the column number `unit.cell_x` and the row number `unit.cell_y` at the level `unit.level`, and a next place, the cell with the column number `unit.next_x` and the row number `unit.next_y` at the level `unit.next_level`. A unit whose next place differs from its place is in a step from its place to its next place. A unit whose next place equals its place stands on its place. Each unit is in one cell, whatever its size. A rule that creates a unit (F-STATE.010) states its place, and the unit receives its place as its next place, `unit.step_progress` 0, `unit.wait_ticks` 0, `unit.route` the empty list, `unit.move_order` none, and as `unit.goal_x`, `unit.goal_y` and `unit.goal_level` the column number and the row number of the cell of its place and the level of its place.

Origin: GDD §10.5
Question: Q-U2-002

### U-MOVE.002

A walkable place is a place on which a unit can stand. The walkable places of a cell of the map are (a) its ground place, the place of that cell at its terrain elevation (W-TERRAIN.009), and (b) every place of that cell below its ground place that a rule of another rule file makes a walkable place: the floor of a tunnel (`X1-digging-tunnels.md`). The ground place of a cell is open unless a rule of another rule file closes the cell to units: a building (`S1-buildings.md`), a tower (`S2-towers.md`), a wall segment (`S3-walls.md`) or a closed gate (§5.5). A walkable place of part (b) is open unless the rule that makes it walkable closes it. A cell outside the map (W-TERRAIN.019) has no place, so no step leads into it.

Origin: GDD §10.5, §5.5

### U-MOVE.003

The neighbouring cells of a cell are the neighbouring cells of W-TERRAIN.021, at most six, in the order of that rule: east, west, upper right, upper left, lower right, lower left. A step goes from a place to a place of a neighbouring cell of the cell of that place, and to no place of any other cell. The neighbouring places of a place are the walkable places (U-MOVE.002) of the neighbouring cells of its cell, in the order of the neighbouring cells and, within one cell, in ascending order of level. A rule of this file that goes through the neighbouring cells or the neighbouring places of a place takes them in these orders.

Origin: GDD §10.5, §3.2

### U-MOVE.004

The length of every step is the fixed-point number of the whole number 1 (F-FIX.020), in cells: one cell width, the distance between the centres of two neighbouring cells (W-TERRAIN.022).

Origin: GDD §10.5

### U-MOVE.005

A step from a place to another place is within the step limit if the difference of the levels of the two places, taken without its sign, is at most param:unit.move.step_levels_max. A larger difference is a cliff, and no step crosses it, upward or downward.

Origin: GDD §10.5

### U-MOVE.006

A step of a unit from a place A to a place B is possible if all of these hold: (a) the cell of B is a neighbouring cell of the cell of A (U-MOVE.003); (b) B is a walkable place of its cell, and B is open (U-MOVE.002); (c) the step from A to B is within the step limit (U-MOVE.005); (d) if B is an opening, the unit height of the unit is not above its opening height (U-MOVE.007). A unit starts no step that is not possible (U-MOVE.024), and a route search uses no such step (U-MOVE.027).

Origin: GDD §10.5, §5.5

### U-MOVE.007

An opening is a walkable place that a rule of another rule file makes an opening and gives an opening height G, a whole number of levels: the ground place of the cell of a gate (§5.5) or of a breach (§5.7), and a walkable place of a tunnel (`X1-digging-tunnels.md`). Passing rule: a unit can step into an opening only if its unit height (U-UNIT.015, U-UNIT.017) is not above G (U-MOVE.006). The value n_G is the largest size n from 1 to param:unit.size.soldiers_max for which a soldier unit of size n has full size (U-UNIT.016) and a unit height that is not above G, and 0 if no size has both. The ducking count of a unit in that opening is its size (U-UNIT.004) minus n_G, and 0 if this difference is below 0. A unit ducks in an opening if its ducking count in that opening is above 0.

Origin: GDD §5.5, §6.1

### U-MOVE.008

A unit holds its place and its next place. An enemy unit of a unit is a unit whose owner (U-UNIT.002) is an enemy of the owner of that unit (F-SETUP.009). A unit of the same owner, or of a teammate of the owner, is no enemy unit.

Origin: GDD §10.5

### U-MOVE.009

A step from a place A to a place B has two halves: the place of the first half is A, and the place of the second half is B; the cell of a half is the cell of its place. A unit in a step is in the first half of its step while `unit.step_progress` is below the half time of the first half of the step (U-MOVE.025), and in the second half otherwise.

Origin: GDD §10.5, §17.1

### U-MOVE.010

The amount per tick of a half of a step of a unit is a fixed-point number of cells. It is the rate in cells per second that is the product of param:unit.move.speed, the hill factor of the step (U-MOVE.011), the mud factor of the half (U-MOVE.012) and every movement factor that a rule of another rule file states for that half, converted to an amount per tick by part (a) of F-TICK.004. A movement factor of another rule file is a parameter: the water speed of `W3-channels.md` is one. If the place of the half is an opening, the amount per tick is then multiplied by the ducking factor of the unit in that opening (U-MOVE.013) by F-FIX.005. The size of the unit changes the amount per tick only through the ducking factor. The flat amount is the amount per tick of a half for which every factor is 1.

Origin: GDD §10.5, §17.1

### U-MOVE.011

The hill factor of a step from a place A to a place B is param:unit.move.uphill_percent if the level of B is above the level of A, param:unit.move.downhill_percent if it is below the level of A, and 1 if the two levels are equal. In a half of a step for which a rule of another rule file states the water speed (`W3-channels.md`), the hill factor is 1.

Origin: GDD §10.5
Question: Q-U2-003
Question: Q-U2-006

### U-MOVE.012

The mud factor of a half of a step is param:unit.move.mud_factor if the place of the half is the ground place of its cell (U-MOVE.002) and `terrain.surface_condition` of that cell is mud, and 1 otherwise.

Origin: GDD §17.1, §10.5

### U-MOVE.013

The ducking factor of a unit in an opening is the exponential (F-FIX.012) of the fixed-point number (F-FIX.020) of 0 minus the ducking count of the unit in that opening (U-MOVE.007).

Origin: GDD §5.5, §6.1

### U-MOVE.014

When a rule states that a unit falls a count L of levels, and L is above param:unit.fall.free_levels, that rule deals the unit damage without a damage type (U-UNIT.013). The damage is the exact product of L, the exact value of the decimal text of param:unit.fall.damage_percent divided exactly by one hundred, and the maximum hit points of the unit (U-UNIT.007), rounded once to a fixed-point number by F-FIX.019. A fall of at most param:unit.fall.free_levels levels deals no damage. The rule holds for every fall: the fall of U-MOVE.021, and the falls that rules of other rule files state, a jump from a wall top (`S3-walls.md`), a fall from a broken ladder (`U7-siege-brutes.md`) and a glider hitting a wall (`G1-gliders-anti-air.md`). It is evaluated as a part of the rule that states the fall, in the step of that rule.

Origin: GDD §10.5, §5.1

### U-MOVE.015

When a rule of this file evaluates this rule for a unit, `unit.move_order` of the unit changes in this way. (a) If another unit stands on the place of the unit, `unit.move_order` becomes room. (b) Otherwise `unit.move_order` becomes none. The rule is evaluated as a part of the rule that evaluates it, in the step of that rule.

Origin: GDD §10.5
Question: Q-U2-008

### U-MOVE.016

In `step_commands`, a command `move` whose goal cell is a cell outside the map (W-TERRAIN.019), or whose goal level is below param:terrain.level.min or above param:terrain.level.max, is rejected, and no state value changes.

Origin: GDD §10.5, §18.5

### U-MOVE.017

In `step_commands`, when a command `move` that U-MOVE.016 does not reject is applied, the units of the command are the units that exist, whose identifier the argument `units` names and whose owner is the player who gave the command. Each such unit counts once, however often the argument names it, and an identifier that names no such unit is left out. For each unit of the command, `unit.move_order` becomes move, and `unit.goal_x`, `unit.goal_y` and `unit.goal_level` become the column number and the row number of the goal cell and the goal level.

Origin: GDD §10.5, §18.5

### U-MOVE.018

In `step_commands`, after U-MOVE.017, each unit of the command receives a route, one unit after another in ascending order of their identifiers (F-STATE.011): the result of a route search (U-MOVE.027) of the unit from its next place toward the goal of the command. Each unit searches for itself; no unit takes its route from another unit of the command. `unit.route` becomes the route, and `unit.wait_ticks` becomes 0. If the route is empty and the unit stands, U-MOVE.015 is evaluated for the unit.

Origin: GDD §10.5

### U-MOVE.019

In `step_behaviour`, each unit whose `unit.move_order` is move, which stands and whose `unit.route` is empty receives a new route, one unit after another in ascending order of their identifiers: the result of a route search (U-MOVE.027) from its place toward the goal whose cell has the column number `unit.goal_x` and the row number `unit.goal_y` and whose level is `unit.goal_level`. `unit.route` becomes that route. If the route is empty, U-MOVE.015 is evaluated for the unit.

Origin: GDD §10.5
Question: Q-U2-005

### U-MOVE.020

In `step_behaviour`, after U-MOVE.019, each unit whose `unit.move_order` is room, which stands and whose `unit.route` is empty makes a room search, one unit after another in ascending order of their identifiers. A room search is the route search of U-MOVE.027 from the place of the unit whose targets are the open walkable places (U-MOVE.002) that no other unit holds (U-MOVE.008); U-MOVE.028 does not hold for it. If a target is reachable from the place of the unit, `unit.route` becomes the route of the room search, and U-MOVE.015 is evaluated for the unit if that route is empty. If no target is reachable, `unit.move_order` becomes none.

Origin: GDD §10.5
Question: Q-U2-008

### U-MOVE.021

In `step_movement`, for each unit, one unit after another in ascending order of their identifiers, with E the terrain elevation of the cell of its place (W-TERRAIN.009): (a) if `unit.level` is above E, the unit falls: `unit.level` becomes E, `unit.next_level` becomes E too if the unit stands, and U-MOVE.014 is evaluated for a fall of the count of levels by which `unit.level` was above E; (b) if `unit.level` is below E, `unit.level` becomes E, and `unit.next_level` becomes E too if the unit stands; the unit takes no damage. The rule does not hold for a unit whose place is a walkable place of part (b) of U-MOVE.002, nor for a unit that a rule of another rule file holds at a place that is not walkable: on a wall top, on a ladder or in a tower.

Origin: GDD §10.5
Question: Q-U2-007

### U-MOVE.022

In `step_movement`, after U-MOVE.021, for each unit in a step, one unit after another in ascending order of their identifiers: if its next place is no walkable place of part (b) of U-MOVE.002, `unit.next_level` becomes the terrain elevation of the cell of its next place (W-TERRAIN.009). Then, if the step from its place to its next place is not possible for the unit (U-MOVE.006), the step is broken off: the next place of the unit becomes its place, `unit.step_progress` becomes 0 and `unit.route` becomes the empty list.

Origin: GDD §10.5
Question: Q-U2-005

### U-MOVE.023

In `step_movement`, after U-MOVE.022, for each unit in a step, one unit after another in ascending order of their identifiers: `unit.step_progress` rises by the fixed-point number of the whole number 1 (F-FIX.020), one tick. If `unit.step_progress` is then not below the step time of the unit for the step from its place to its next place (U-MOVE.025), read after the rise, the unit completes the step: its place becomes its next place, and `unit.step_progress` becomes `unit.step_progress` minus that step time (F-FIX.003). If the unit has completed the step and `unit.route` is empty, U-MOVE.015 is evaluated for the unit.

Origin: GDD §10.5, §17.1

### U-MOVE.024

In `step_movement`, after U-MOVE.023, for each unit that stands, one unit after another in ascending order of their identifiers: if `unit.route` is empty, `unit.step_progress` and `unit.wait_ticks` become 0. Otherwise, with B the first place of `unit.route`: (a) if the step from the place of the unit to B is not possible for the unit (U-MOVE.006), `unit.route` becomes the empty list, and `unit.step_progress` and `unit.wait_ticks` become 0; (b) otherwise, if an enemy unit holds B (U-MOVE.008), the unit waits: `unit.step_progress` becomes 0; then, if `unit.wait_ticks` is below param:unit.detour.wait_time converted to ticks by part (a) of F-TICK.003, `unit.wait_ticks` rises by 1 and `unit.route` keeps its places, and otherwise U-MOVE.032 is evaluated for the unit and `unit.wait_ticks` becomes 0; (c) otherwise, if B is an opening and another unit that ducks in that opening (U-MOVE.007) holds B, the unit waits: `unit.route` keeps its places, and `unit.step_progress` and `unit.wait_ticks` become 0; (d) otherwise the unit starts a step: its next place becomes B, B leaves `unit.route`, `unit.step_progress` keeps its value and `unit.wait_ticks` becomes 0.

Origin: GDD §10.5, §5.5
Question: Q-U2-005
Question: Q-U2-009

### U-MOVE.025

The half time of a half of a step of a unit (U-MOVE.009) is a fixed-point number of ticks: the quotient (F-FIX.006) of half the length of the step and the amount per tick of the half (U-MOVE.010), with the factors that hold when a rule reads the half time. Half the length is half the exact value of the length (U-MOVE.004), rounded to a fixed-point number by F-FIX.019. The step time of a unit for a step from a place P to a place Q is the sum (F-FIX.003) of the half time of the first half and the half time of the second half of the step. Every half time, and so every step time, is above 0: a half time is at least the quotient of half the length and the largest fixed-point number, because an amount per tick is at most the largest fixed-point number (F-FIX.018) and a quotient by 0 is the largest fixed-point number (F-FIX.006), and U-MOVE.030 makes that quotient above 0.

Origin: GDD §10.5

### U-MOVE.026

The hex distance from one cell to another cell is a whole number (F-FIX.001). With dq the axial coordinate q of the second cell minus that of the first, and dr the axial coordinate r of the second cell minus that of the first (W-TERRAIN.020), it is the whole quotient (F-FIX.008) of S and two, where S is the sum of three values, dq, dr, and dq plus dr, each taken without its sign. Every difference and sum of the formula is formed exactly (F-FIX.018), and S is always even. It is the count of steps between the two cells along neighbouring cells on a map on which every step is possible.

Origin: GDD §10.5, §3.2

### U-MOVE.027

A route search of a unit from a start place toward one or more targets finds a route: a list of places in the order of the steps that lead to them, the first place one step from the start place. The goal of a command `move` is a goal cell and a goal level; the target of a route search toward a goal is the walkable place (U-MOVE.002) of the goal cell whose level is the goal level if the goal cell has one, and otherwise the ground place of the goal cell. A rule that makes a search with other targets names them. The search reads the walkable places, the terrain, the openings and the movement factors as they stand when the rule that makes the search is evaluated, so a change made earlier in the same tick holds for it; it counts no unit, except where the rule that makes the search names units. (a) A search step is a step from a place P to a place Q that is possible for the unit (U-MOVE.006); a rule that makes a search with fewer search steps names them. The time of a chain of search steps is the sum (F-FIX.003) of the step times of the unit (U-MOVE.025) of its steps, and a chain of no step has the time 0. The possible steps and the step times of a unit depend on the unit only through its size (U-UNIT.004, U-MOVE.007, U-MOVE.013), so units of the same size receive the same route from the same start place toward the same targets, and a worker and a spy receive the route of a single (U-UNIT.017). (b) A place is reachable from the start place if a chain of search steps leads from the start place to it; the start place is reachable from itself. (c) The remaining time of a place P is the smallest time of a chain of search steps from P to a target; a target has the remaining time 0, and a place from which no such chain leads has no remaining time. (d) If a target is reachable from the start place, the route is built one place after another, from the start place on: while the last place P so far is no target, the next place is the first place Q in the order of the neighbouring places of P (U-MOVE.003) for which the step from P to Q is a search step, Q has a remaining time, and the step time of the unit from P to Q plus the remaining time of Q equals the remaining time of P. The route is the list of these places without the start place; it is the empty list if the start place is a target. Every step time is above 0 (U-MOVE.025), so the remaining time falls with every place of the route, and the route ends. Its time is the remaining time of the start place, so no chain of search steps from the start place to a target takes less time; a unit that walks it while the step times stay as the search read them completes its last step in the first tick in which it could complete the last step of any such chain (U-MOVE.023). The route is a fastest route. (e) U-MOVE.028 states the route of a search from whose start place no target is reachable. A route search changes no state value; it is evaluated as a part of the rule that makes it, in the step of that rule.

Origin: GDD §10.5, §18.5; docs/decisions/2026-12-12-hex-switch.md

### U-MOVE.028

When no target of a route search toward a goal is reachable from its start place (U-MOVE.027), the substitute place is the first place, in the following order, that lies in the start area of the start place (U-MOVE.031): the cells of the map in ascending order of their hex distance to the goal cell (U-MOVE.026), the cells of one hex distance in ascending order of row number and then of column number, and the walkable places of one cell in ascending order of level. The route of the search is then the route that part (d) of U-MOVE.027 builds with the substitute place as the only target. The route is the empty list if the start area of the start place is empty, if the substitute place is the start place, or if the substitute place is not reachable from the start place. A room search (U-MOVE.020) and a detour search (U-MOVE.032) have no substitute place.

Origin: GDD §10.5
Question: Q-U2-005

### U-MOVE.029

The centre of a unit, its position between the centres of two cells, is a point given by two fixed-point numbers of cell widths, cq and cr. Here q and r are the axial coordinates (W-TERRAIN.020) of the cell of its place, q' and r' those of the cell of its next place, and s is the share of the step that the unit has walked: 0 for a unit that stands; for a unit in the first half of its step (U-MOVE.009), the product (F-FIX.005) of the quotient (F-FIX.006) of `unit.step_progress` and the half time of the first half (U-MOVE.025) and one half; and for a unit in the second half, one half plus the product of the quotient of `unit.step_progress` minus the half time of the first half (F-FIX.003) and the half time of the second half, and one half. One half is the fixed-point number of the exact value one half, which F-FIX.019 forms without rounding. Then cq is the fixed-point number of q (F-FIX.020) plus the product (F-FIX.005) of the fixed-point number of q' minus q and s; and cr is the fixed-point number of r plus the product of the fixed-point number of r' minus r and s. The point lies cq plus one half of cr cell widths to the right of the centre of the cell with the column number 0 and the row number 0, along the rows, and cr rows below it (W-TERRAIN.020); for a unit that stands it is the centre of the cell of its place. The centre is computed when a rule reads it and is no state value.

Origin: GDD §10.5

### U-MOVE.030

The build fails and produces no program if one of these holds: (a) the decimal text of param:unit.move.step_levels_max, of param:unit.fall.free_levels or of param:unit.detour.distance_max holds a decimal point, so that the build does not read it as a whole number (F-FIX.021); (b) the exact value of the decimal text of param:unit.move.speed, param:unit.move.uphill_percent, param:unit.move.downhill_percent or param:unit.move.mud_factor is 0 or below 0; (c) param:unit.move.step_levels_max or param:unit.fall.free_levels is below 0, param:unit.detour.distance_max is below 1, or the exact value of the decimal text of param:unit.fall.damage_percent or of param:unit.detour.wait_time is below 0; (d) the flat amount (U-MOVE.010) is 0; (e) the quotient (F-FIX.006) of half the length of a step (U-MOVE.025) and the largest fixed-point number (F-FIX.002) is 0.

Origin: GDD §10.5

### U-MOVE.031

Two walkable places of two neighbouring cells (U-MOVE.002, U-MOVE.003) are joined if both are open and the difference of their levels, taken without its sign, is at most param:unit.move.step_levels_max. The area of a walkable place is the set of the walkable places to which a chain of joined pairs leads from it, the place itself included. The start area of a walkable place P is the area of P if P is open; if P is not open, it is the union of the areas of the open walkable places of the neighbouring cells of P whose levels differ from the level of P, taken without sign, by at most param:unit.move.step_levels_max, and it is empty if there is no such place. The joining counts no unit and no opening height, so every search step (U-MOVE.027) from a place P leads into the start area of P, and no place outside the start area of a start place is reachable from that start place for any unit. The area number of a walkable place is the row number, the column number and the level of the first place of its area, in ascending order of row number, then of column number, then of level. The areas, the start areas and the area numbers are computed when a rule reads them, from the walkable places, the terrain elevations and the closed cells as they stand at that moment, so a change made earlier in the same tick holds for the reading. They are no state value.

Origin: GDD §10.5; docs/decisions/2026-12-12-hex-switch.md

### U-MOVE.032

When U-MOVE.024 evaluates this rule for a unit, with D the value of param:unit.detour.distance_max and C the cell of the place of the unit: the detour target is the first place of `unit.route` whose cell has the hex distance D from C (U-MOVE.026), or the last place of `unit.route` if no place of it has that hex distance. The detour search is a route search (U-MOVE.027) of the unit from its place toward the detour target in which a search step goes only into a place whose cell has a hex distance of at most D from C and that no enemy unit of the unit holds (U-MOVE.008). If the detour target is reachable in the detour search, `unit.route` becomes the route of the detour search followed by the places that `unit.route` holds after the detour target, in their order; otherwise `unit.route` keeps its places. The rule is evaluated as a part of U-MOVE.024, in its step.

Origin: GDD §10.5

## 6. Parameters

- param:unit.move.speed
- param:unit.move.uphill_percent
- param:unit.move.downhill_percent
- param:unit.move.mud_factor
- param:unit.move.step_levels_max
- param:unit.size.soldiers_max
- param:unit.fall.damage_percent
- param:unit.fall.free_levels
- param:unit.detour.wait_time
- param:unit.detour.distance_max
- param:terrain.level.min
- param:terrain.level.max

## 7. Commands and events

### Command: `move`

- Given by: a player, for units that it owns (U-MOVE.017)
- Arguments: `units`, a list of unit identifiers, each a whole number (F-FIX.001), with any count of entries; `goal`, the place that the player selects: a goal cell given by a column number and a row number, two whole numbers (F-FIX.001), and a goal level, a whole number (F-FIX.001) from param:terrain.level.min to param:terrain.level.max
- Rejected by: U-MOVE.016

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| U-MOVE.002 | reads | W-TERRAIN.009 | `terrain.material` |
| U-MOVE.002 | reads | W-TERRAIN.019 | `terrain.map_width` |
| U-MOVE.002 | reads | W-TERRAIN.019 | `terrain.map_height` |
| U-MOVE.002 | reads | W-TERRAIN.019 | `terrain.short_odd_rows` |
| U-MOVE.007 | reads | U-UNIT.004 | `unit.melee_soldiers` |
| U-MOVE.007 | reads | U-UNIT.004 | `unit.ranged_soldiers` |
| U-MOVE.007 | reads | U-UNIT.004 | `unit.magic_soldiers` |
| U-MOVE.008 | reads | U-UNIT.002 | `unit.owner` |
| U-MOVE.012 | reads | W-TERRAIN.005 | `terrain.surface_condition` |
| U-MOVE.014 | changes | U-UNIT.013 | `unit.hit_points` |
| U-MOVE.016 | reads | W-TERRAIN.019 | `terrain.map_width` |
| U-MOVE.016 | reads | W-TERRAIN.019 | `terrain.map_height` |
| U-MOVE.016 | reads | W-TERRAIN.019 | `terrain.short_odd_rows` |
| U-MOVE.017 | reads | U-UNIT.002 | `unit.owner` |
| U-MOVE.021 | reads | W-TERRAIN.009 | `terrain.material` |
| U-MOVE.027 | reads | U-UNIT.004 | `unit.melee_soldiers` |
| U-MOVE.027 | reads | U-UNIT.004 | `unit.ranged_soldiers` |
| U-MOVE.027 | reads | U-UNIT.004 | `unit.magic_soldiers` |

## 9. Tests

A probe, a test parameter file and "raw" in a name are those that section 9 of `F1-numbers-time-jobs.md` defines. A test build and the start of a case are those that section 9 of `F2-state-snapshots.md` defines: the match has 2 players, with the player numbers 0 and 1, and no thing exists before the first probe of a case. A case that names no parameter file builds the program with the test parameter file in which the case names no entry; the entries that this file cites have the same values in it as in `params.toml`.

**The map and the units of a case.** The map has the width and the height that the case states (W-TERRAIN.004, W-TERRAIN.005), and `terrain.short_odd_rows` is false (W-TERRAIN.024), so every row holds the width of the case in cells. The text x_y names the cell with the column number x and the row number y; a row with an odd row number lies half a cell width to the right of the rows with an even row number (W-TERRAIN.020), and the neighbouring cells of a cell are those of W-TERRAIN.021. Where a case states nothing else, every cell has the terrain elevation 0 and the surface condition ordinary, no cell is closed to units, no cell is an opening, no cell has a walkable place of part (b) of U-MOVE.002, and the players 0 and 1 hold `war` toward each other (F-SETUP.009). "Teammates" in a case means that the players 0 and 1 hold `alliance` toward each other. A command `move` of a case whose goal names a cell and no level has as its goal level the terrain elevation of that cell at the start of the case, the level of the ground place that the player selects in the surface view. A case writes a unit as its name, its soldiers and its cell: "A, 2 Melee, on 1_1". A unit of a case is a soldier unit of the player 0 with its maximum hit points (U-UNIT.007), unless the case states another owner or a worker.

**The probes of this file.** The rules of other files that create units, change the terrain, close cells, make openings, make walkable places below the ground, state the water speed and state falls do not exist yet or are not part of a test build (`P1-production-combining.md`, `X1-digging-tunnels.md`, `W4-soil.md`, `S1-buildings.md`, `S3-walls.md`, `S6-gates-attack-alert.md`, `W3-channels.md`). The cases use probes in their place. (a) The terrain probe is evaluated in `step_work` of the tick 1 for the terrain of the start, and in `step_terrain` of a tick that the case names for a change. It removes the ground prisms of a cell from the top down (W-TERRAIN.012) or adds soil from the bottom up (W-TERRAIN.013) until the terrain elevation of the cell is the level that the case states. (b) The mud probe is evaluated in `step_work` of the tick 1, after the terrain probe, and sets `terrain.surface_condition` of the cells that the case names to mud. (c) The creating probe is evaluated in `step_work` of the tick 1, after the mud probe. It creates the units that the case lists, one after another in the order of the case, each with the next letter of the alphabet as its name, from A, so that the identifiers of A, B, C rise in this order; each unit has the ground place of its cell as its place (U-MOVE.001). (d) The structure probe closes the cells that the case names to units and makes the cells that the case names openings with the opening height that the case states, from the tick 1 on (U-MOVE.002, U-MOVE.007). (e) The water probe states, for every half of a step whose cell the case names as a cell of water, a movement factor with the value of the entry `unit.move.water_factor` of the parameter file, as the water speed of `W3-channels.md` (U-MOVE.010, U-MOVE.011). (f) The fall probe is evaluated in `step_combat` of the tick 2 and states, one after another in the order of the case, that a unit falls the count of levels that the case states (U-MOVE.014). (g) A command of a case reaches the server with the stamp that the case states (F-TICK.033) and is applied in `step_commands` of the tick with that number. (h) The tunnel probe makes the places that the case names, each a cell and a level below the terrain elevation of that cell, open walkable places of part (b) of U-MOVE.002 and openings with the opening height that the case states, from the tick 1 on, as the floor of a tunnel of `X1-digging-tunnels.md`.

**What a test reads.** A value named "after the tick n" is read after `step_snapshot` of the tick n. cell_x_of_a, cell_y_of_a, level_of_a, next_x_of_a, next_y_of_a, progress_raw_of_a, goal_x_of_a, goal_y_of_a, goal_level_of_a and wait_ticks_of_a are `unit.cell_x`, `unit.cell_y`, `unit.level`, `unit.next_x`, `unit.next_y`, the raw value of `unit.step_progress` (a time in ticks), `unit.goal_x`, `unit.goal_y`, `unit.goal_level` and `unit.wait_ticks` of the unit A. The detour tick of A is the tick in which U-MOVE.024 evaluates U-MOVE.032 for A; a value named "after the detour tick" is read after `step_snapshot` of that tick, and "one tick before" or "two ticks before" the detour tick after `step_snapshot` of the tick 1 or 2 earlier. route_places_of_a is the count of places of `unit.route`. planned_places_of_a is that count plus 1 if A is in a step; planned_cell_x_i_of_a, planned_cell_y_i_of_a and planned_level_i_of_a are the column number, the row number and the level of the i-th of the planned places, counted from 1, where the next place of A comes first if A is in a step and the places of `unit.route` follow. move_order_of_a is 0 for none, 1 for move and 2 for room. hit_points_raw_of_a is the raw value of `unit.hit_points`, and lost_fraction_of_a is the maximum hit points of A minus its hit points, divided by its maximum hit points. A tick "in which" a unit reaches a cell or starts a step is the first tick after which the value shows it, and arrival_tick_of_a is the first tick after which A stands on the cell that the case names. step_possible_to_x_y is 1 if the step of A from its place to the ground place of the cell x_y is possible (U-MOVE.006) and 0 if not, and step_possible_of_b_to_x_y the same for the unit B; passes_size_n_height_g is the same for the step of a unit of n Melee soldiers from 0_0 into the opening 1_0 of the opening height g. length_raw_to_x_y is the raw value of the length of the step from the place of A to the ground place of x_y (U-MOVE.004), and neighbouring_cells_of_x_y the count of neighbouring cells of x_y (U-MOVE.003). A name that holds amount_raw is the raw value of the amount per tick (U-MOVE.010) of the half of a step that the case names, and a name that holds step_time_raw is the raw value of the step time (U-MOVE.025) that the case names; route_time_raw is the raw value of the sum of the step times of the steps of a route. ducking_soldiers_size_n_height_g is the ducking count (U-MOVE.007), and ducking_factor_raw the raw value of the ducking factor (U-MOVE.013). centre_q_raw_of_a and centre_r_raw_of_a are the raw values of cq and cr of the centre of A (U-MOVE.029). same_area_x_y_and_u_v is 1 if the ground places of x_y and u_v have the same area number (U-MOVE.031) and 0 if not; area_row_of_x_y, area_column_of_x_y and area_level_of_x_y are the three numbers of the area number of the ground place of x_y. route_steps_from_x_y_to_u_v is the count of places of the route of a route search (U-MOVE.027) of A from the ground place of x_y toward the cell u_v, and squared_centre_distance_from_x_y_to_u_v is the squared centre distance of W-TERRAIN.022. In a case of the build, build_failures is 1 if the build fails and produces no program, and 0 if it produces a program. A speed is an amount per tick multiplied exactly by param:sim.tick.rate, in cells per second, and a percentage of the flat speed is the ratio of an amount to the flat amount times 100. A number that the GDD states is compared with the result of the rules after that result is rounded by the default rounding (F-FIX.004) to the count of decimal places that the GDD writes; a name that holds whole_percent or speed_percent is rounded to whole percent in the same way.

### Case 1: every unit walks at the same speed on flat ground

- Rules: U-MOVE.009, U-MOVE.010
- Start: a map of 4 by 1 cells; A, 1 Melee, on 0_0; B, 6 Melee, on 1_0; C, a worker, on 2_0
- Action: the test reads the amount per tick of the first half of a step of each unit to the cell east of it
- Expected: flat_amount_raw_of_a = 429496730; computed U2.py
- Expected: flat_amount_raw_of_b = 429496730; computed U2.py
- Expected: flat_amount_raw_of_c = 429496730; computed U2.py
- Expected: flat_speed_of_a = 2 cells per second; GDD §10.5

### Case 2: a unit walks three cells on flat ground

- Rules: U-MOVE.001, U-MOVE.015, U-MOVE.017, U-MOVE.018, U-MOVE.023, U-MOVE.024
- Start: a map of 6 by 3 cells; A, 1 Melee, on 1_1
- Action: the player 0 gives the command `move` with the units A and the goal 4_1 and the stamp 2; the ticks up to 33 are computed
- Expected: route_places_of_a_after_tick_2 = 2; computed U2.py
- Expected: move_order_of_a_after_tick_2 = 1; computed U2.py
- Expected: cell_x_of_a_after_tick_11 = 1; computed U2.py
- Expected: cell_x_of_a_after_tick_12 = 2; computed U2.py
- Expected: progress_raw_of_a_after_tick_12 = 40; computed U2.py
- Expected: cell_x_of_a_after_tick_31 = 3; computed U2.py
- Expected: cell_x_of_a_after_tick_32 = 4; computed U2.py
- Expected: progress_raw_of_a_after_tick_32 = 0; computed U2.py
- Expected: move_order_of_a_after_tick_32 = 0; computed U2.py

### Case 3: the hill speeds

- Rules: U-MOVE.010, U-MOVE.011
- Start: a map of 3 by 1 cells; 0_0 at the level −1, 1_0 at the level 0, 2_0 at the level 1; A, 1 Melee, on 1_0
- Action: the test reads the amount per tick of the first half of the step of A to 2_0 (uphill) and to 0_0 (downhill), the speeds and the percentages of the flat speed. The product of the hill factors is the product of the two amounts divided by the square of the flat amount, rounded to whole. The average is the speed over equal distances up and down: twice the product of the two amounts divided by their sum. The last value is the count of cells on flat ground that A walks in the time of 10 cells uphill and 10 cells downhill, rounded to 2 decimal places
- Expected: uphill_amount_raw = 265428979; computed U2.py
- Expected: downhill_amount_raw = 694925708; computed U2.py
- Expected: uphill_speed = 1.236 cells per second; GDD §10.5
- Expected: downhill_speed = 3.236 cells per second; GDD §10.5
- Expected: uphill_percent_of_flat_speed = 61.8; GDD §10.5
- Expected: downhill_percent_of_flat_speed = 161.8; GDD §10.5
- Expected: product_of_the_hill_factors = 1; GDD §10.5
- Expected: average_percent_of_flat_speed = 89.4; GDD §10.5
- Expected: average_speed = 1.789 cells per second; GDD §10.5
- Expected: flat_cells_in_the_time_of_ten_cells_up_and_down = 22.36 cells; computed U2.py

### Case 4: two levels up and two levels down in steps of one level

- Rules: U-MOVE.005, U-MOVE.011, U-MOVE.023
- Start: a map of 4 by 2 cells; 1_0 and 1_1 at the level 1, 2_0, 2_1, 3_0 and 3_1 at the level 2; A, 1 Melee, on 0_0; B, 1 Melee, on 2_1
- Action: the player 0 gives, with the stamp 2, the command `move` with the units A and the goal 2_0, and the command `move` with the units B and the goal 0_1
- Expected: arrival_tick_of_a = 35; computed U2.py
- Expected: arrival_tick_of_b = 15; computed U2.py
- Expected: level_of_a = 2 levels; computed U2.py
- Expected: level_of_b = 0 levels; computed U2.py

### Case 5: the step limit

- Rules: U-MOVE.005, U-MOVE.006
- Start: a map of 5 by 5 cells; 3_2 at the level 1, 2_1 at the level 2, 2_3 at the level −2, 1_2 at the level 0; A, 1 Melee, on 2_2. The four cells are neighbouring cells of 2_2: east, upper right, lower right and west. The last value is read with a test parameter file in which `unit.move.step_levels_max` is 2
- Action: the test reads whether the step of A to each of the four cells is possible
- Expected: step_possible_to_3_2 = 1; computed U2.py
- Expected: step_possible_to_1_2 = 1; computed U2.py
- Expected: step_possible_to_2_1 = 0; computed U2.py
- Expected: step_possible_to_2_3 = 0; computed U2.py
- Expected: step_possible_to_2_1_with_two_levels = 1; computed U2.py

### Case 7: the edge of the map

- Rules: U-MOVE.002, U-MOVE.003
- Start: a map of 5 by 5 cells
- Action: the test reads the counts of neighbouring cells of six cells
- Expected: neighbouring_cells_of_0_0 = 2; computed U2.py
- Expected: neighbouring_cells_of_0_1 = 5; computed U2.py
- Expected: neighbouring_cells_of_0_2 = 3; computed U2.py
- Expected: neighbouring_cells_of_2_2 = 6; computed U2.py
- Expected: neighbouring_cells_of_4_1 = 3; computed U2.py
- Expected: neighbouring_cells_of_4_4 = 3; computed U2.py

### Case 8: mud

- Rules: U-MOVE.009, U-MOVE.010, U-MOVE.012, U-MOVE.023
- Start: a map of 4 by 1 cells; 1_0 is mud; A, 1 Melee, on 0_0
- Action: the test reads the amount per tick of the second half of the step of A into 1_0 and its ratio to the flat amount, rounded to 2 decimal places. Then the player 0 gives the command `move` with the units A and the goal 2_0 and the stamp 2
- Expected: mud_half_amount_raw = 214748365; computed U2.py
- Expected: mud_fraction_of_land_speed = 0.5; GDD §17.1
- Expected: arrival_tick_at_1_0 = 17; computed U2.py
- Expected: arrival_tick_at_2_0 = 32; computed U2.py

### Case 9: the passing rule at openings of the heights 1 to 3

- Rules: U-MOVE.006, U-MOVE.007, U-MOVE.013
- Start: for each size n from 1 to 6 and each opening height g from 1 to 3, a map of 3 by 1 cells in which 1_0 is an opening of the opening height g, and a unit of n Melee on 0_0
- Action: the test reads whether the step into 1_0 is possible; for a step that is possible, the amount per tick of its second half as a percentage of the flat amount, rounded to whole percent, and the ducking count
- Expected: passes_size_1_height_1 = 1; GDD §5.5
- Expected: speed_percent_size_1_height_1 = 100; computed U2.py
- Expected: ducking_soldiers_size_1_height_1 = 0; computed U2.py
- Expected: passes_size_1_height_2 = 1; GDD §5.5
- Expected: speed_percent_size_1_height_2 = 100; computed U2.py
- Expected: ducking_soldiers_size_1_height_2 = 0; computed U2.py
- Expected: passes_size_1_height_3 = 1; GDD §5.5
- Expected: speed_percent_size_1_height_3 = 100; computed U2.py
- Expected: ducking_soldiers_size_1_height_3 = 0; computed U2.py
- Expected: passes_size_2_height_1 = 1; GDD §5.5
- Expected: speed_percent_size_2_height_1 = 37; GDD §5.5
- Expected: ducking_soldiers_size_2_height_1 = 1; computed U2.py
- Expected: passes_size_2_height_2 = 1; GDD §5.5
- Expected: speed_percent_size_2_height_2 = 100; computed U2.py
- Expected: ducking_soldiers_size_2_height_2 = 0; computed U2.py
- Expected: passes_size_2_height_3 = 1; GDD §5.5
- Expected: speed_percent_size_2_height_3 = 100; computed U2.py
- Expected: ducking_soldiers_size_2_height_3 = 0; computed U2.py
- Expected: passes_size_3_height_1 = 0; GDD §5.5
- Expected: passes_size_3_height_2 = 1; GDD §5.5
- Expected: speed_percent_size_3_height_2 = 100; computed U2.py
- Expected: ducking_soldiers_size_3_height_2 = 0; computed U2.py
- Expected: passes_size_3_height_3 = 1; GDD §5.5
- Expected: speed_percent_size_3_height_3 = 100; computed U2.py
- Expected: ducking_soldiers_size_3_height_3 = 0; computed U2.py
- Expected: passes_size_4_height_1 = 0; GDD §5.5
- Expected: passes_size_4_height_2 = 1; GDD §5.5
- Expected: speed_percent_size_4_height_2 = 37; GDD §5.5
- Expected: ducking_soldiers_size_4_height_2 = 1; computed U2.py
- Expected: passes_size_4_height_3 = 1; GDD §5.5
- Expected: speed_percent_size_4_height_3 = 100; computed U2.py
- Expected: ducking_soldiers_size_4_height_3 = 0; computed U2.py
- Expected: passes_size_5_height_1 = 0; GDD §5.5
- Expected: passes_size_5_height_2 = 1; GDD §5.5
- Expected: speed_percent_size_5_height_2 = 14; GDD §5.5
- Expected: ducking_soldiers_size_5_height_2 = 2; computed U2.py
- Expected: passes_size_5_height_3 = 1; GDD §5.5
- Expected: speed_percent_size_5_height_3 = 100; computed U2.py
- Expected: ducking_soldiers_size_5_height_3 = 0; computed U2.py
- Expected: passes_size_6_height_1 = 0; GDD §5.5
- Expected: passes_size_6_height_2 = 0; GDD §5.5
- Expected: passes_size_6_height_3 = 1; GDD §5.5
- Expected: speed_percent_size_6_height_3 = 100; computed U2.py
- Expected: ducking_soldiers_size_6_height_3 = 0; computed U2.py

### Case 10: the ducking factor

- Rules: U-MOVE.010, U-MOVE.013
- Start: the ducking counts 1 and 2; a map of 3 by 1 cells in which 1_0 is an opening of the opening height 1, and a worker on 0_0
- Action: the test reads the ducking factor for the ducking counts 1 and 2, the flat amount multiplied by each factor (F-FIX.005), these amounts as percentages of the flat amount, rounded to 2 decimal places and to whole percent, and the amount per tick of the second half of the step of the worker into 1_0
- Expected: ducking_factor_raw_one_soldier_over = 1580030169; computed U2.py
- Expected: ducking_factor_raw_two_soldiers_over = 581260615; computed U2.py
- Expected: ducking_amount_raw_one_soldier_over = 158003017; computed U2.py
- Expected: ducking_amount_raw_two_soldiers_over = 58126062; computed U2.py
- Expected: ducking_percent_one_soldier_over = 36.79; GDD §5.5
- Expected: ducking_percent_two_soldiers_over = 13.53; GDD §5.5
- Expected: ducking_whole_percent_one_soldier_over = 37; GDD §5.5
- Expected: ducking_whole_percent_two_soldiers_over = 14; GDD §5.5
- Expected: amount_raw_of_a_worker_in_an_opening_of_height_1 = 429496730; computed U2.py
### Case 11: the units behind a unit that ducks wait

- Rules: U-MOVE.007, U-MOVE.018, U-MOVE.024
- Start: a map of 6 by 3 cells; 2_0 and 2_2 closed to units; 2_1 an opening of the opening height 1; A, 2 Melee, on 1_1; B, 1 Melee, on 0_1. The cells 2_0, 2_1 and 2_2 hold every neighbouring cell of 1_1 in the column 2, so every route from the column 1 to the column 3 passes 2_1
- Action: the player 0 gives the command `move` with the units B, A and the goal 5_1 and the stamp 2
- Expected: route_places_of_b_after_tick_2 = 4; computed U2.py
- Expected: tick_in_which_a_reaches_3_1 = 40; computed U2.py
- Expected: tick_in_which_b_starts_its_step_into_2_1 = 40; computed U2.py
- Expected: route_places_of_b_after_tick_12 = 4; computed U2.py
- Expected: tick_in_which_b_reaches_2_1 = 50; computed U2.py
- Expected: tick_in_which_a_reaches_5_1 = 60; computed U2.py

### Case 12: two units ordered to the same cell

- Rules: U-MOVE.015, U-MOVE.020, U-MOVE.024, U-MOVE.027
- Start: a map of 5 by 3 cells; A, 1 Melee, on 1_1; B, 1 Melee, on 0_1
- Action: the player 0 gives the command `move` with the units A, B and the goal 3_1 and the stamp 2. The six neighbouring cells of 3_1 are free when B reaches 3_1, and the step to each takes the same time, so the order of U-MOVE.003 decides: east, 4_1
- Expected: route_places_of_b_after_tick_2 = 2; computed U2.py
- Expected: cell_x_of_b_after_tick_32 = 3; computed U2.py
- Expected: move_order_of_b_after_tick_32 = 2; computed U2.py
- Expected: move_order_of_a_after_tick_32 = 0; computed U2.py
- Expected: next_x_of_b_after_tick_33 = 4; computed U2.py
- Expected: next_y_of_b_after_tick_33 = 1; computed U2.py
- Expected: cell_x_of_b_after_tick_43 = 4; computed U2.py
- Expected: cell_y_of_b_after_tick_43 = 1; computed U2.py
- Expected: move_order_of_b_after_tick_43 = 0; computed U2.py
- Expected: cell_x_of_a_after_tick_43 = 3; computed U2.py
- Expected: cell_y_of_a_after_tick_43 = 1; computed U2.py

### Case 13: an enemy unit blocks a place, a unit of a teammate does not

- Rules: U-MOVE.003, U-MOVE.008, U-MOVE.024, U-MOVE.027, U-MOVE.032
- Start: a map of 5 by 3 cells; A, 1 Melee, on 0_1; B, 1 Melee, of the player 1, on 2_1. The names that end with enemy are read in a match in which the players 0 and 1 hold `war`; the names that end with teammate in a match of teammates. The names that end with goal_held are read in a third run in the match with `war`, in which the goal is 2_1, the cell of B
- Action: the player 0 gives the command `move` with the units A and the goal 4_1 (2_1 in the third run) and the stamp 2; the planned places are read after the tick 2. The route search counts no unit, so both runs plan the same route through 2_1. In the run with `war` A stands on 1_1 and waits while B holds 2_1; after param:unit.detour.wait_time of waiting its detour search goes around B and rejoins the route at 4_1, the last place of the route, at the hex distance 3 from 1_1. In the third run the detour target is 2_1, which B holds, so A keeps its route and waits again
- Expected: planned_places_of_a_enemy = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_enemy = 1; computed U2.py
- Expected: planned_cell_y_1_of_a_enemy = 1; computed U2.py
- Expected: planned_cell_x_2_of_a_enemy = 2; computed U2.py
- Expected: planned_cell_y_2_of_a_enemy = 1; computed U2.py
- Expected: planned_cell_x_3_of_a_enemy = 3; computed U2.py
- Expected: planned_cell_y_3_of_a_enemy = 1; computed U2.py
- Expected: planned_cell_x_4_of_a_enemy = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_enemy = 1; computed U2.py
- Expected: tick_in_which_a_reaches_1_1_enemy = 12; computed U2.py
- Expected: detour_tick_of_a_enemy = 32; computed U2.py
- Expected: wait_ticks_of_a_two_ticks_before_the_detour_tick_enemy = 19; computed U2.py
- Expected: wait_ticks_of_a_one_tick_before_the_detour_tick_enemy = 20; computed U2.py
- Expected: wait_ticks_of_a_after_the_detour_tick_enemy = 0; computed U2.py
- Expected: cell_x_of_a_after_the_detour_tick_enemy = 1; computed U2.py
- Expected: planned_places_of_a_after_the_detour_tick_enemy = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_after_the_detour_tick_enemy = 2; computed U2.py
- Expected: planned_cell_y_1_of_a_after_the_detour_tick_enemy = 0; computed U2.py
- Expected: planned_cell_x_2_of_a_after_the_detour_tick_enemy = 3; computed U2.py
- Expected: planned_cell_y_2_of_a_after_the_detour_tick_enemy = 0; computed U2.py
- Expected: planned_cell_x_3_of_a_after_the_detour_tick_enemy = 4; computed U2.py
- Expected: planned_cell_y_3_of_a_after_the_detour_tick_enemy = 0; computed U2.py
- Expected: planned_cell_x_4_of_a_after_the_detour_tick_enemy = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_after_the_detour_tick_enemy = 1; computed U2.py
- Expected: cell_x_of_a_after_tick_80_enemy = 4; computed U2.py
- Expected: planned_places_of_a_teammate = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_teammate = 1; computed U2.py
- Expected: planned_cell_y_1_of_a_teammate = 1; computed U2.py
- Expected: planned_cell_x_2_of_a_teammate = 2; computed U2.py
- Expected: planned_cell_y_2_of_a_teammate = 1; computed U2.py
- Expected: planned_cell_x_3_of_a_teammate = 3; computed U2.py
- Expected: planned_cell_y_3_of_a_teammate = 1; computed U2.py
- Expected: planned_cell_x_4_of_a_teammate = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_teammate = 1; computed U2.py
- Expected: cell_x_of_a_after_tick_80_teammate = 4; computed U2.py
- Expected: route_places_of_a_after_the_detour_tick_goal_held = 1; computed U2.py
- Expected: wait_ticks_of_a_after_the_detour_tick_goal_held = 0; computed U2.py
- Expected: cell_x_of_a_after_tick_80_goal_held = 1; computed U2.py
- Expected: wait_ticks_of_a_after_tick_80_goal_held = 6; computed U2.py

### Case 14: a cliff closes the route

- Rules: U-MOVE.006, U-MOVE.019, U-MOVE.024, U-MOVE.028, U-MOVE.031
- Start: a map of 5 by 1 cells; A, 1 Melee, on 0_0
- Action: the player 0 gives the command `move` with the units A and the goal 4_0 and the stamp 2; the terrain probe sets the terrain elevation of 2_0 to −2 in `step_terrain` of the tick 5. In the tick 13 the goal lies in another area than A, and the substitute place is the place of A
- Expected: cell_x_of_a_after_tick_12 = 1; computed U2.py
- Expected: route_places_of_a_after_tick_12 = 0; computed U2.py
- Expected: move_order_of_a_after_tick_12 = 1; computed U2.py
- Expected: move_order_of_a_after_tick_13 = 0; computed U2.py
- Expected: cell_x_of_a_after_tick_40 = 1; computed U2.py

### Case 15: the next place becomes a cliff during a step

- Rules: U-MOVE.006, U-MOVE.022
- Start: a map of 5 by 1 cells; A, 1 Melee, on 0_0
- Action: the player 0 gives the command `move` with the units A and the goal 4_0 and the stamp 2; the terrain probe sets the terrain elevation of 1_0 to −2 in `step_terrain` of the tick 4
- Expected: progress_raw_of_a_after_tick_4 = 8589934592; computed U2.py
- Expected: progress_raw_of_a_after_tick_5 = 0; computed U2.py
- Expected: next_x_of_a_after_tick_5 = 0; computed U2.py
- Expected: move_order_of_a_after_tick_6 = 0; computed U2.py
- Expected: cell_x_of_a_after_tick_30 = 0; computed U2.py

### Case 16: units fall when the ground gives way

- Rules: U-MOVE.014, U-MOVE.021
- Start: a map of 7 by 1 cells; A, 1 Melee, on 0_0; B, 1 Melee, on 2_0; C, 1 Melee, on 4_0; D, 6 Melee, on 6_0. The last value is read for a unit E, 1 Melee, on 0_0 of a map of 3 by 1 cells, with a test parameter file in which `unit.fall.free_levels` is 0
- Action: in `step_terrain` of the tick 2 the terrain probe sets the terrain elevation of 0_0 to −1, of 2_0 to −2 and of 6_0 to −2; for the unit E, of 0_0 to −1
- Expected: level_of_a_after_tick_2 = 0; computed U2.py
- Expected: level_of_a_after_tick_3 = -1; computed U2.py
- Expected: hit_points_raw_of_a_after_tick_3 = 429496729600; computed U2.py
- Expected: level_of_b_after_tick_3 = -2; computed U2.py
- Expected: hit_points_raw_of_b_after_tick_3 = 386547056640; computed U2.py
- Expected: level_of_c_after_tick_3 = 0; computed U2.py
- Expected: hit_points_raw_of_c_after_tick_3 = 429496729600; computed U2.py
- Expected: level_of_d_after_tick_3 = -2; computed U2.py
- Expected: hit_points_raw_of_d_after_tick_3 = 2319282339840; computed U2.py
- Expected: hit_points_raw_of_e_with_no_free_level = 408021893120; computed U2.py

### Case 17: the damage of falls of 1, 2, 10, 20 and 21 levels

- Rules: U-MOVE.014
- Start: a map of 6 by 1 cells; A, 1 Melee, on 0_0; B, 1 Melee, on 1_0; C, 1 Melee, on 2_0; D, 4 Melee, on 3_0; E, 1 Melee, on 4_0; F, 1 Melee, on 5_0
- Action: the fall probe states falls of 10 levels for A, 20 for B, 21 for C, 10 for D, 1 for E and 2 for F; the values are read after the tick 2
- Expected: hit_points_raw_of_e = 429496729600; computed U2.py
- Expected: hit_points_raw_of_f = 386547056640; computed U2.py
- Expected: lost_fraction_of_f = 0.1; computed U2.py
- Expected: hit_points_raw_of_a = 214748364800; computed U2.py
- Expected: hit_points_raw_of_b = 0; computed U2.py
- Expected: hit_points_raw_of_c = 0; computed U2.py
- Expected: hit_points_raw_of_d = 858993459200; computed U2.py
- Expected: lost_fraction_of_a = 0.5; GDD §5.1
- Expected: lost_fraction_of_b = 1; GDD §5.1

### Case 18: the ground rises under a unit

- Rules: U-MOVE.021
- Start: a map of 3 by 1 cells; A, 1 Melee, on 1_0
- Action: in `step_terrain` of the tick 2 the terrain probe sets the terrain elevation of 1_0 to 2
- Expected: level_of_a_after_tick_3 = 2; computed U2.py
- Expected: hit_points_raw_of_a_after_tick_3 = 429496729600; computed U2.py
### Case 21: the units and the goal of a command

- Rules: U-MOVE.001, U-MOVE.002, U-MOVE.016, U-MOVE.017
- Start: a map of 4 by 2 cells; A, 1 Melee, on 0_0; B, 1 Melee, of the player 1, on 1_0; C, 1 Melee, on 0_1
- Action: the player 0 gives with the stamp 2, in this order, the command `move` with the units listed as the identifiers of B, A, 99 and A and the goal 3_0; the command `move` with the units C and the goal 4_0; the command `move` with the units C and the goal at the column number 0 and the row number −1; the command `move` with the units C and the goal 1_1 at the level param:terrain.level.max plus 1; the command `move` with the units C and the goal 1_1 at the level param:terrain.level.min minus 1. No unit has the identifier 99
- Expected: move_order_of_a = 1; computed U2.py
- Expected: goal_x_of_a = 3; computed U2.py
- Expected: goal_level_of_a = 0 levels; computed U2.py
- Expected: move_order_of_b = 0; computed U2.py
- Expected: move_order_of_c = 0; computed U2.py
- Expected: goal_x_of_c = 0; computed U2.py
- Expected: goal_y_of_c = 1; computed U2.py
- Expected: goal_level_of_c = 0 levels; computed U2.py

### Case 22: the centre of a unit

- Rules: U-MOVE.004, U-MOVE.023, U-MOVE.029
- Start: a map of 5 by 6 cells; A, 1 Melee, on 1_1; B, 1 Melee, on 1_3. The axial coordinates (q, r) are (1, 1) for 1_1, (2, 1) for 2_1, (0, 3) for 1_3 and (0, 4) for 2_4, which is the lower right neighbouring cell of 1_3
- Action: the player 0 gives with the stamp 2 the command `move` with the units A and the goal 2_1, and the command `move` with the units B and the goal 2_4
- Expected: progress_raw_of_a_after_tick_6 = 17179869184; computed U2.py
- Expected: centre_q_raw_of_a_after_tick_6 = 6012954216; computed U2.py
- Expected: centre_r_raw_of_a_after_tick_6 = 4294967296; computed U2.py
- Expected: progress_raw_of_b_after_tick_6 = 17179869184; computed U2.py
- Expected: centre_q_raw_of_b_after_tick_6 = 0; computed U2.py
- Expected: centre_r_raw_of_b_after_tick_6 = 14602888808; computed U2.py
- Expected: centre_q_raw_of_a_after_tick_12 = 8589934592; computed U2.py
- Expected: centre_r_raw_of_b_after_tick_12 = 17179869184; computed U2.py
- Expected: centre_q_raw_of_b_after_tick_12 = 0; computed U2.py

### Case 23: the build checks the parameters of this file

- Rules: U-MOVE.030
- Start: the parameter file `params.toml`, and test parameter files that each change one entry of it: `unit.move.speed` 0 and 0.000000001; `unit.move.uphill_percent` 0; `unit.move.downhill_percent` 0; `unit.move.mud_factor` −0.5; `unit.move.step_levels_max` −1, 1.5 and 0; `unit.fall.free_levels` −1 and 0; `unit.fall.damage_percent` −5; `unit.detour.distance_max` 0, 1 and 1.5; `unit.detour.wait_time` −1 and 0
- Action: the program is built with each parameter file
- Expected: build_failures = 0; computed U2.py
- Expected: build_failures_speed_0 = 1; computed U2.py
- Expected: build_failures_speed_tiny = 1; computed U2.py
- Expected: build_failures_uphill_0 = 1; computed U2.py
- Expected: build_failures_downhill_0 = 1; computed U2.py
- Expected: build_failures_mud_below_0 = 1; computed U2.py
- Expected: build_failures_step_max_below_0 = 1; computed U2.py
- Expected: build_failures_step_max_with_point = 1; computed U2.py
- Expected: build_failures_step_max_0 = 0; computed U2.py
- Expected: build_failures_free_levels_below_0 = 1; computed U2.py
- Expected: build_failures_free_levels_0 = 0; computed U2.py
- Expected: build_failures_fall_percent_below_0 = 1; computed U2.py
- Expected: build_failures_detour_distance_0 = 1; computed U2.py
- Expected: build_failures_detour_distance_1 = 0; computed U2.py
- Expected: build_failures_detour_distance_with_point = 1; computed U2.py
- Expected: build_failures_wait_time_below_0 = 1; computed U2.py
- Expected: build_failures_wait_time_0 = 0; computed U2.py

### Case 24: an enemy unit steps into the route

- Rules: U-MOVE.008, U-MOVE.024, U-MOVE.027, U-MOVE.032
- Start: a map of 5 by 3 cells; A, 1 Melee, on 0_1; B, 1 Melee, of the player 1, on 2_0
- Action: with the stamp 2, the player 0 gives the command `move` with the units A and the goal 4_1, and the player 1 the command `move` with the units B and the goal 2_1; the commands of the player 0 are applied first in the tick 2 (F-TICK.008). B holds 2_1 from the tick 2, when it starts its step into it; A reaches 1_1, keeps its route and waits, and its detour search leads around B
- Expected: planned_places_of_a_after_tick_2 = 4; computed U2.py
- Expected: cell_x_of_a_after_tick_12 = 1; computed U2.py
- Expected: cell_x_of_b_after_tick_12 = 2; computed U2.py
- Expected: cell_y_of_b_after_tick_12 = 1; computed U2.py
- Expected: route_places_of_a_after_tick_12 = 3; computed U2.py
- Expected: wait_ticks_of_a_after_tick_13 = 2; computed U2.py
- Expected: detour_tick_of_a = 32; computed U2.py
- Expected: planned_places_of_a_after_the_detour_tick = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_after_the_detour_tick = 2; computed U2.py
- Expected: planned_cell_y_1_of_a_after_the_detour_tick = 0; computed U2.py
- Expected: planned_cell_x_2_of_a_after_the_detour_tick = 3; computed U2.py
- Expected: planned_cell_y_2_of_a_after_the_detour_tick = 0; computed U2.py
- Expected: planned_cell_x_3_of_a_after_the_detour_tick = 4; computed U2.py
- Expected: planned_cell_y_3_of_a_after_the_detour_tick = 0; computed U2.py
- Expected: planned_cell_x_4_of_a_after_the_detour_tick = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_after_the_detour_tick = 1; computed U2.py
- Expected: arrival_tick_of_a_at_4_1 = 73; computed U2.py

### Case 25: the movement factor of another file and the hill factor in water

- Rules: U-MOVE.010, U-MOVE.011
- Start: a map of 4 by 1 cells; 2_0 at the level −1; 1_0 and 2_0 cells of water for the water probe; A, 1 Melee, on 0_0
- Action: the test reads the amount per tick of the second half of the step from 0_0 into 1_0, of the first half of the same step, of the second half of the step from 1_0 down into 2_0, and of the second half of the step from 2_0 up into 3_0
- Expected: amount_raw_into_water = 858993459; computed U2.py
- Expected: amount_raw_out_of_dry_ground = 429496730; computed U2.py
- Expected: amount_raw_down_a_step_in_water = 858993459; computed U2.py
- Expected: amount_raw_up_a_step_out_of_water = 265428979; computed U2.py

### Case 26: no free place

- Rules: U-MOVE.015, U-MOVE.018, U-MOVE.020
- Start: a map of 1 by 1 cells; A, 1 Melee, on 0_0; B, 1 Melee, on 0_0
- Action: the player 0 gives the command `move` with the units B and the goal 0_0 and the stamp 2
- Expected: move_order_of_b_after_tick_2 = 0; computed U2.py
- Expected: move_order_of_b_after_tick_3 = 0; computed U2.py
- Expected: move_order_of_a_after_tick_3 = 0; computed U2.py
### Case 27: the step time

- Rules: U-MOVE.009, U-MOVE.011, U-MOVE.012, U-MOVE.025
- Start: a map of 8 by 8 cells; 2_1 at the level 1; 0_1 is mud; A, 1 Melee, on 1_1. The cells 1_2, 2_2, 2_1 and 0_1 are the lower left, lower right, east and west neighbouring cells of 1_1
- Action: the test reads the step times of A to the four cells, and of a step from the place of 2_1 down to the place of A
- Expected: step_time_raw_to_1_2 = 42949672920; computed U2.py
- Expected: step_time_raw_to_2_2 = 42949672920; computed U2.py
- Expected: step_time_raw_to_2_1 = 69497852658; computed U2.py
- Expected: step_time_raw_to_0_1 = 64424509380; computed U2.py
- Expected: step_time_raw_from_2_1_to_1_1 = 26544915322; computed U2.py

### Case 28: units at normal speed pass each other in an opening

- Rules: U-MOVE.024
- Start: the map of case 11; A, 1 Melee, on 1_1; B, 1 Melee, on 0_1
- Action: the player 0 gives the command `move` with the units A, B and the goal 5_1 and the stamp 2
- Expected: tick_in_which_a_starts_its_step_into_2_1 = 2; computed U2.py
- Expected: tick_in_which_a_reaches_3_1 = 22; computed U2.py
- Expected: tick_in_which_b_starts_its_step_into_2_1 = 12; computed U2.py

### Case 29: how long a unit that ducks holds an opening

- Rules: U-MOVE.007, U-MOVE.013, U-MOVE.024
- Start: the map of case 11 with the opening height 2; A, 5 Melee, on 1_1; B, 1 Melee, on 0_1. The last value is read in the start of case 11
- Action: the player 0 gives the command `move` with the units A, B and the goal 5_1 and the stamp 2. The time in which A holds 2_1 is the count of ticks from the tick in which A starts its step into 2_1 to the tick in which it reaches 3_1, divided by param:sim.tick.rate
- Expected: tick_in_which_a_starts_its_step_into_2_1 = 2; computed U2.py
- Expected: tick_in_which_a_reaches_3_1 = 86; computed U2.py
- Expected: tick_in_which_b_starts_its_step_into_2_1 = 86; computed U2.py
- Expected: seconds_in_which_a_holds_2_1 = 4.2 s; computed U2.py
- Expected: seconds_in_which_a_holds_2_1_with_one_soldier_over = 1.9 s; computed U2.py
### Case 30: steps to the six neighbouring cells

- Rules: U-MOVE.002, U-MOVE.003, U-MOVE.004, U-MOVE.006
- Start: a map of 5 by 5 cells; 1_2 closed to units; A, 1 Melee, on 2_2; B, 1 Melee, on 2_1. The neighbouring cells of 2_2 are 3_2, 1_2, 2_1, 1_1, 2_3 and 1_3; those of 2_1 are 3_1, 1_1, 3_0, 2_0, 3_2 and 2_2
- Action: the test reads whether steps of A and of B are possible, and the lengths of two steps of A
- Expected: step_possible_to_3_2 = 1; computed U2.py
- Expected: step_possible_to_2_1 = 1; computed U2.py
- Expected: step_possible_to_1_1 = 1; computed U2.py
- Expected: step_possible_to_2_3 = 1; computed U2.py
- Expected: step_possible_to_1_3 = 1; computed U2.py
- Expected: step_possible_to_3_1 = 0; computed U2.py
- Expected: step_possible_to_3_3 = 0; computed U2.py
- Expected: step_possible_to_1_2 = 0; computed U2.py
- Expected: step_possible_of_b_to_3_0 = 1; computed U2.py
- Expected: step_possible_of_b_to_2_0 = 1; computed U2.py
- Expected: step_possible_of_b_to_1_0 = 0; computed U2.py
- Expected: step_possible_of_b_to_3_2 = 1; computed U2.py
- Expected: step_possible_of_b_to_1_2 = 0; computed U2.py
- Expected: length_raw_to_3_2 = 4294967296; computed U2.py
- Expected: length_raw_to_2_1 = 4294967296; computed U2.py

### Case 31: a route between two directions of cells is longer than the straight distance

- Rules: U-MOVE.003, U-MOVE.004, U-MOVE.027
- Start: a map of 6 by 3 cells; A, 1 Melee, on 0_0
- Action: the test reads the routes of route searches of A toward 1_1 and toward 4_0, and the squared centre distance from 0_0 to 1_1. The last value is the count of steps of the route to 1_1 divided by the square root of that squared centre distance, minus 1, times 100, rounded to 1 decimal place
- Expected: route_steps_from_0_0_to_1_1 = 2; computed U2.py
- Expected: squared_centre_distance_from_0_0_to_1_1 = 3; computed U2.py
- Expected: route_longer_than_straight_percent = 15.5; GDD §10.5
- Expected: route_steps_from_0_0_to_4_0 = 4; computed U2.py

### Case 32: the order among fastest routes

- Rules: U-MOVE.003, U-MOVE.010, U-MOVE.012, U-MOVE.018, U-MOVE.023, U-MOVE.025, U-MOVE.027
- Start: four runs. A: a map of 6 by 5 cells; A, 1 Melee, on 0_0. B: a map of 6 by 3 cells; 2_1 and 3_1 are mud; A, 1 Melee, on 1_1, here named B. C: a map of 6 by 5 cells; A, 1 Melee, on 3_2, here named C. D: a map of 6 by 3 cells; 2_1 is mud; A, 1 Melee, on 1_1, here named D
- Action: with the stamp 2 the player 0 gives the command `move` with the units A and the goal 3_2 in the run A, 4_1 in the run B, 0_0 in the run C and 3_1 in the run D; the planned places are read after the tick 2. Six routes of 4 steps lead from 0_0 to 3_2 and back; through the mud of the run B the route of 3 steps takes longer than a route of 4 steps around it; in the run D the route of 2 steps through the mud and the route of 3 steps through 2_0 and 3_0 take the same time, and the order of U-MOVE.003 takes the step east first. D arrives in the first tick after the tick 2 in which the ticks walked reach the time of its route (U-MOVE.023)
- Expected: planned_places_of_a = 4; computed U2.py
- Expected: planned_cell_x_1_of_a = 1; computed U2.py
- Expected: planned_cell_y_1_of_a = 0; computed U2.py
- Expected: planned_cell_x_2_of_a = 2; computed U2.py
- Expected: planned_cell_y_2_of_a = 0; computed U2.py
- Expected: planned_cell_x_3_of_a = 2; computed U2.py
- Expected: planned_cell_y_3_of_a = 1; computed U2.py
- Expected: planned_cell_x_4_of_a = 3; computed U2.py
- Expected: planned_cell_y_4_of_a = 2; computed U2.py
- Expected: planned_places_of_b = 4; computed U2.py
- Expected: planned_cell_x_1_of_b = 2; computed U2.py
- Expected: planned_cell_y_1_of_b = 0; computed U2.py
- Expected: planned_cell_x_2_of_b = 3; computed U2.py
- Expected: planned_cell_y_2_of_b = 0; computed U2.py
- Expected: planned_cell_x_3_of_b = 4; computed U2.py
- Expected: planned_cell_y_3_of_b = 0; computed U2.py
- Expected: planned_cell_x_4_of_b = 4; computed U2.py
- Expected: planned_cell_y_4_of_b = 1; computed U2.py
- Expected: planned_places_of_c = 4; computed U2.py
- Expected: planned_cell_x_1_of_c = 2; computed U2.py
- Expected: planned_cell_y_1_of_c = 2; computed U2.py
- Expected: planned_cell_x_2_of_c = 1; computed U2.py
- Expected: planned_cell_y_2_of_c = 2; computed U2.py
- Expected: planned_cell_x_3_of_c = 0; computed U2.py
- Expected: planned_cell_y_3_of_c = 1; computed U2.py
- Expected: planned_cell_x_4_of_c = 0; computed U2.py
- Expected: planned_cell_y_4_of_c = 0; computed U2.py
- Expected: planned_places_of_d = 2; computed U2.py
- Expected: planned_cell_x_1_of_d = 2; computed U2.py
- Expected: planned_cell_y_1_of_d = 1; computed U2.py
- Expected: planned_cell_x_2_of_d = 3; computed U2.py
- Expected: planned_cell_y_2_of_d = 1; computed U2.py
- Expected: route_time_raw_of_d = 128849018760; computed U2.py
- Expected: route_time_raw_of_d_around_the_mud = 128849018760; computed U2.py
- Expected: arrival_tick_of_d = 32; computed U2.py

### Case 33: a goal in another area

- Rules: U-MOVE.019, U-MOVE.026, U-MOVE.027, U-MOVE.028, U-MOVE.031
- Start: three runs on a map of 6 by 3 cells in which 3_0, 3_1 and 3_2 are closed to units. A: A, 1 Melee, on 0_1. B: A, 1 Melee, on 0_2, here named B. C: A, 1 Melee, on 0_0, here named C. The places of the area of the start places nearest to 5_2 are those of 2_1 and 2_2, both at the hex distance 3; 2_0 lies at the hex distance 4
- Action: the test reads the areas before the tick 2. With the stamp 2 the player 0 gives the command `move` with the units A and the goal 5_2 in each run; the planned places are read after the tick 2, and the place and the order of A after the tick 60. Of the cells at the hex distance 3, 2_1 has the smaller row number, so every run leads to 2_1, also B, which would reach 2_2 sooner, and C, which would reach 2_0 sooner
- Expected: same_area_0_1_and_5_1 = 0; computed U2.py
- Expected: same_area_0_1_and_2_2 = 1; computed U2.py
- Expected: area_row_of_5_1 = 0; computed U2.py
- Expected: area_column_of_5_1 = 4; computed U2.py
- Expected: area_level_of_5_1 = 0; computed U2.py
- Expected: planned_places_of_a = 2; computed U2.py
- Expected: planned_cell_x_1_of_a = 1; computed U2.py
- Expected: planned_cell_y_1_of_a = 1; computed U2.py
- Expected: planned_cell_x_2_of_a = 2; computed U2.py
- Expected: planned_cell_y_2_of_a = 1; computed U2.py
- Expected: cell_x_of_a_after_tick_60 = 2; computed U2.py
- Expected: cell_y_of_a_after_tick_60 = 1; computed U2.py
- Expected: move_order_of_a_after_tick_60 = 0; computed U2.py
- Expected: planned_places_of_b = 3; computed U2.py
- Expected: planned_cell_x_1_of_b = 1; computed U2.py
- Expected: planned_cell_y_1_of_b = 2; computed U2.py
- Expected: planned_cell_x_2_of_b = 2; computed U2.py
- Expected: planned_cell_y_2_of_b = 2; computed U2.py
- Expected: planned_cell_x_3_of_b = 2; computed U2.py
- Expected: planned_cell_y_3_of_b = 1; computed U2.py
- Expected: planned_places_of_c = 3; computed U2.py
- Expected: planned_cell_x_1_of_c = 1; computed U2.py
- Expected: planned_cell_y_1_of_c = 0; computed U2.py
- Expected: planned_cell_x_2_of_c = 2; computed U2.py
- Expected: planned_cell_y_2_of_c = 0; computed U2.py
- Expected: planned_cell_x_3_of_c = 2; computed U2.py
- Expected: planned_cell_y_3_of_c = 1; computed U2.py

### Case 34: a route through a tunnel

- Rules: U-MOVE.002, U-MOVE.006, U-MOVE.007, U-MOVE.016, U-MOVE.017, U-MOVE.021, U-MOVE.022, U-MOVE.027, U-MOVE.028, U-MOVE.031
- Start: four runs on a map of 6 by 3 cells in which 3_0, 3_1 and 3_2 are closed to units and 3_1 has the terrain elevation 1; the tunnel probe makes the place of 3_1 at the level −1 a walkable place and an opening of the opening height 1. A: A, 1 Melee, on 0_1. B: A, 3 Melee, on 0_1, here named B, whose unit height 2 is above the opening height. C and D: A, 1 Melee, on 0_1, here named C and D
- Action: with the stamp 2 the player 0 gives the command `move` with the units A and the goal 5_1 in the runs A and B, the goal 3_1 at the level −1 in the run C, and the goal 5_1 at the level −3, where 5_1 has no walkable place, in the run D; the planned places are read after the tick 2. In the run B the goal lies in the area of B, so the substitute place is the ground place of 5_1 itself, which B cannot reach, and the route is empty
- Expected: same_area_0_1_and_5_1 = 1; computed U2.py
- Expected: planned_places_of_a = 5; computed U2.py
- Expected: planned_cell_x_1_of_a = 1; computed U2.py
- Expected: planned_cell_y_1_of_a = 1; computed U2.py
- Expected: planned_cell_x_2_of_a = 2; computed U2.py
- Expected: planned_cell_y_2_of_a = 1; computed U2.py
- Expected: planned_cell_x_3_of_a = 3; computed U2.py
- Expected: planned_cell_y_3_of_a = 1; computed U2.py
- Expected: planned_cell_x_4_of_a = 4; computed U2.py
- Expected: planned_cell_y_4_of_a = 1; computed U2.py
- Expected: planned_cell_x_5_of_a = 5; computed U2.py
- Expected: planned_cell_y_5_of_a = 1; computed U2.py
- Expected: planned_level_3_of_a = -1; computed U2.py
- Expected: level_of_a_after_tick_30 = -1; computed U2.py
- Expected: arrival_tick_of_a = 55; computed U2.py
- Expected: planned_places_of_b = 0; computed U2.py
- Expected: move_order_of_b_after_tick_2 = 0; computed U2.py
- Expected: planned_places_of_c = 3; computed U2.py
- Expected: planned_cell_x_1_of_c = 1; computed U2.py
- Expected: planned_cell_y_1_of_c = 1; computed U2.py
- Expected: planned_cell_x_2_of_c = 2; computed U2.py
- Expected: planned_cell_y_2_of_c = 1; computed U2.py
- Expected: planned_cell_x_3_of_c = 3; computed U2.py
- Expected: planned_cell_y_3_of_c = 1; computed U2.py
- Expected: planned_level_3_of_c = -1; computed U2.py
- Expected: cell_x_of_c_after_tick_60 = 3; computed U2.py
- Expected: level_of_c_after_tick_60 = -1; computed U2.py
- Expected: move_order_of_c_after_tick_60 = 0; computed U2.py
- Expected: planned_places_of_d = 5; computed U2.py
- Expected: planned_cell_x_1_of_d = 1; computed U2.py
- Expected: planned_cell_y_1_of_d = 1; computed U2.py
- Expected: planned_cell_x_2_of_d = 2; computed U2.py
- Expected: planned_cell_y_2_of_d = 1; computed U2.py
- Expected: planned_cell_x_3_of_d = 3; computed U2.py
- Expected: planned_cell_y_3_of_d = 1; computed U2.py
- Expected: planned_cell_x_4_of_d = 4; computed U2.py
- Expected: planned_cell_y_4_of_d = 1; computed U2.py
- Expected: planned_cell_x_5_of_d = 5; computed U2.py
- Expected: planned_cell_y_5_of_d = 1; computed U2.py
- Expected: planned_level_5_of_d = 0; computed U2.py

### Case 35: each unit of a command takes its own fastest route

- Rules: U-MOVE.017, U-MOVE.018, U-MOVE.027
- Start: a map of 8 by 5 cells; A, 1 Melee, on 0_0; B, 1 Melee, on 0_4; C, 6 Melee, on 1_4
- Action: the player 0 gives the command `move` with the units C, B, A and the goal 7_2 and the stamp 2; the planned places are read after the tick 2
- Expected: planned_places_of_a = 8; computed U2.py
- Expected: planned_cell_x_1_of_a = 1; computed U2.py
- Expected: planned_cell_y_1_of_a = 0; computed U2.py
- Expected: planned_cell_x_2_of_a = 2; computed U2.py
- Expected: planned_cell_y_2_of_a = 0; computed U2.py
- Expected: planned_cell_x_3_of_a = 3; computed U2.py
- Expected: planned_cell_y_3_of_a = 0; computed U2.py
- Expected: planned_cell_x_4_of_a = 4; computed U2.py
- Expected: planned_cell_y_4_of_a = 0; computed U2.py
- Expected: planned_cell_x_5_of_a = 5; computed U2.py
- Expected: planned_cell_y_5_of_a = 0; computed U2.py
- Expected: planned_cell_x_6_of_a = 6; computed U2.py
- Expected: planned_cell_y_6_of_a = 0; computed U2.py
- Expected: planned_cell_x_7_of_a = 6; computed U2.py
- Expected: planned_cell_y_7_of_a = 1; computed U2.py
- Expected: planned_cell_x_8_of_a = 7; computed U2.py
- Expected: planned_cell_y_8_of_a = 2; computed U2.py
- Expected: planned_places_of_b = 8; computed U2.py
- Expected: planned_cell_x_1_of_b = 1; computed U2.py
- Expected: planned_cell_y_1_of_b = 4; computed U2.py
- Expected: planned_cell_x_2_of_b = 2; computed U2.py
- Expected: planned_cell_y_2_of_b = 4; computed U2.py
- Expected: planned_cell_x_3_of_b = 3; computed U2.py
- Expected: planned_cell_y_3_of_b = 4; computed U2.py
- Expected: planned_cell_x_4_of_b = 4; computed U2.py
- Expected: planned_cell_y_4_of_b = 4; computed U2.py
- Expected: planned_cell_x_5_of_b = 5; computed U2.py
- Expected: planned_cell_y_5_of_b = 4; computed U2.py
- Expected: planned_cell_x_6_of_b = 6; computed U2.py
- Expected: planned_cell_y_6_of_b = 4; computed U2.py
- Expected: planned_cell_x_7_of_b = 6; computed U2.py
- Expected: planned_cell_y_7_of_b = 3; computed U2.py
- Expected: planned_cell_x_8_of_b = 7; computed U2.py
- Expected: planned_cell_y_8_of_b = 2; computed U2.py
- Expected: planned_places_of_c = 7; computed U2.py
- Expected: planned_cell_x_1_of_c = 2; computed U2.py
- Expected: planned_cell_y_1_of_c = 4; computed U2.py
- Expected: planned_cell_x_2_of_c = 3; computed U2.py
- Expected: planned_cell_y_2_of_c = 4; computed U2.py
- Expected: planned_cell_x_3_of_c = 4; computed U2.py
- Expected: planned_cell_y_3_of_c = 4; computed U2.py
- Expected: planned_cell_x_4_of_c = 5; computed U2.py
- Expected: planned_cell_y_4_of_c = 4; computed U2.py
- Expected: planned_cell_x_5_of_c = 6; computed U2.py
- Expected: planned_cell_y_5_of_c = 4; computed U2.py
- Expected: planned_cell_x_6_of_c = 6; computed U2.py
- Expected: planned_cell_y_6_of_c = 3; computed U2.py
- Expected: planned_cell_x_7_of_c = 7; computed U2.py
- Expected: planned_cell_y_7_of_c = 2; computed U2.py

### Case 36: a route search reads the terrain of the tick of the search

- Rules: U-MOVE.019, U-MOVE.027, U-MOVE.031
- Start: a map of 5 by 1 cells; 2_0 at the level −2; A, 1 Melee, on 0_0
- Action: the terrain probe sets the terrain elevation of 2_0 to 0 in `step_terrain` of the tick 2; the player 0 gives the command `move` with the units A and the goal 4_0 and the stamp 3
- Expected: same_area_0_0_and_4_0_after_tick_1 = 0; computed U2.py
- Expected: same_area_0_0_and_4_0_after_tick_2 = 1; computed U2.py
- Expected: planned_places_of_a_after_tick_3 = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_after_tick_3 = 1; computed U2.py
- Expected: planned_cell_y_1_of_a_after_tick_3 = 0; computed U2.py
- Expected: planned_cell_x_2_of_a_after_tick_3 = 2; computed U2.py
- Expected: planned_cell_y_2_of_a_after_tick_3 = 0; computed U2.py
- Expected: planned_cell_x_3_of_a_after_tick_3 = 3; computed U2.py
- Expected: planned_cell_y_3_of_a_after_tick_3 = 0; computed U2.py
- Expected: planned_cell_x_4_of_a_after_tick_3 = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_after_tick_3 = 0; computed U2.py

### Case 37: the limits of the half of a step and of the end of a step

- Rules: U-MOVE.009, U-MOVE.023, U-MOVE.025, U-MOVE.029
- Start: a test parameter file in which `unit.move.speed` is 2.5, so that the flat amount is exact and the half time of a half on flat ground is exactly 4 ticks and the step time exactly 8 ticks; a map of 4 by 1 cells; A, 1 Melee, on 0_0
- Action: the player 0 gives the command `move` with the units A and the goal 1_0 and the stamp 2. A starts its step in the tick 2 and walks one tick of it in each later tick. After the tick 6 the time walked equals the half time of the first half, and after the tick 10 it equals the step time; the ticks 5 and 7 are one tick below and above the first limit, and the tick 9 one tick below the second. Case 2 holds a step whose time walked passes the step time
- Expected: progress_raw_of_a_after_tick_5 = 12884901888; computed U2.py
- Expected: centre_q_raw_of_a_after_tick_5 = 1610612736; computed U2.py
- Expected: progress_raw_of_a_after_tick_6 = 17179869184; computed U2.py
- Expected: centre_q_raw_of_a_after_tick_6 = 2147483648; computed U2.py
- Expected: progress_raw_of_a_after_tick_7 = 21474836480; computed U2.py
- Expected: centre_q_raw_of_a_after_tick_7 = 2684354560; computed U2.py
- Expected: cell_x_of_a_after_tick_9 = 0; computed U2.py
- Expected: progress_raw_of_a_after_tick_9 = 30064771072; computed U2.py
- Expected: cell_x_of_a_after_tick_10 = 1; computed U2.py
- Expected: progress_raw_of_a_after_tick_10 = 0; computed U2.py

### Case 38: the route depends on the size of the unit

- Rules: U-MOVE.007, U-MOVE.013, U-MOVE.025, U-MOVE.027
- Start: three runs on a map of 6 by 3 cells in which 2_1 is an opening of the opening height 1. A: A, 1 Melee, on 0_1. B: A, 2 Melee, on 0_1, here named B, which ducks in the opening with the ducking count 1. C: A, 3 Melee, on 0_1, here named C, whose unit height 2 is above the opening height
- Action: with the stamp 2 the player 0 gives the command `move` with the units A and the goal 5_1 in each run; the planned places are read after the tick 2. The route through the opening has 5 steps, the route around it 6. A takes the opening; B takes the route around, which takes less time for it than the route through the opening at the ducking speed; C cannot pass the opening
- Expected: planned_places_of_a = 5; computed U2.py
- Expected: planned_cell_x_1_of_a = 1; computed U2.py
- Expected: planned_cell_y_1_of_a = 1; computed U2.py
- Expected: planned_cell_x_2_of_a = 2; computed U2.py
- Expected: planned_cell_y_2_of_a = 1; computed U2.py
- Expected: planned_cell_x_3_of_a = 3; computed U2.py
- Expected: planned_cell_y_3_of_a = 1; computed U2.py
- Expected: planned_cell_x_4_of_a = 4; computed U2.py
- Expected: planned_cell_y_4_of_a = 1; computed U2.py
- Expected: planned_cell_x_5_of_a = 5; computed U2.py
- Expected: planned_cell_y_5_of_a = 1; computed U2.py
- Expected: planned_places_of_b = 6; computed U2.py
- Expected: planned_cell_x_1_of_b = 1; computed U2.py
- Expected: planned_cell_y_1_of_b = 1; computed U2.py
- Expected: planned_cell_x_2_of_b = 2; computed U2.py
- Expected: planned_cell_y_2_of_b = 0; computed U2.py
- Expected: planned_cell_x_3_of_b = 3; computed U2.py
- Expected: planned_cell_y_3_of_b = 0; computed U2.py
- Expected: planned_cell_x_4_of_b = 4; computed U2.py
- Expected: planned_cell_y_4_of_b = 0; computed U2.py
- Expected: planned_cell_x_5_of_b = 5; computed U2.py
- Expected: planned_cell_y_5_of_b = 0; computed U2.py
- Expected: planned_cell_x_6_of_b = 5; computed U2.py
- Expected: planned_cell_y_6_of_b = 1; computed U2.py
- Expected: route_time_raw_of_b = 257698037520; computed U2.py
- Expected: route_time_raw_of_b_through_the_opening = 288548007130; computed U2.py
- Expected: planned_places_of_c = 6; computed U2.py
- Expected: planned_cell_x_1_of_c = 1; computed U2.py
- Expected: planned_cell_y_1_of_c = 1; computed U2.py
- Expected: planned_cell_x_2_of_c = 2; computed U2.py
- Expected: planned_cell_y_2_of_c = 0; computed U2.py
- Expected: planned_cell_x_3_of_c = 3; computed U2.py
- Expected: planned_cell_y_3_of_c = 0; computed U2.py
- Expected: planned_cell_x_4_of_c = 4; computed U2.py
- Expected: planned_cell_y_4_of_c = 0; computed U2.py
- Expected: planned_cell_x_5_of_c = 5; computed U2.py
- Expected: planned_cell_y_5_of_c = 0; computed U2.py
- Expected: planned_cell_x_6_of_c = 5; computed U2.py
- Expected: planned_cell_y_6_of_c = 1; computed U2.py

### Case 39: a route from a place that is not open

- Rules: U-MOVE.027, U-MOVE.028, U-MOVE.031
- Start: two runs on a map of 5 by 1 cells. A: 0_0 is closed to units; A, 1 Melee, on 0_0. B: 0_0 and 3_0 are closed to units; A, 1 Melee, on 0_0, here named B. The place of A is not open, so its area holds only itself, and its start area is the area of the ground place of 1_0
- Action: the test reads the areas before the tick 2. With the stamp 2 the player 0 gives the command `move` with the units A and the goal 3_0 in the run A and 4_0 in the run B; the planned places are read after the tick 2. In the run B the goal lies outside the start area of B, and the first place of the start area in the rings around 4_0 is the ground place of 2_0, at the hex distance 2
- Expected: same_area_0_0_and_1_0 = 0; computed U2.py
- Expected: planned_places_of_a = 3; computed U2.py
- Expected: planned_cell_x_1_of_a = 1; computed U2.py
- Expected: planned_cell_y_1_of_a = 0; computed U2.py
- Expected: planned_cell_x_2_of_a = 2; computed U2.py
- Expected: planned_cell_y_2_of_a = 0; computed U2.py
- Expected: planned_cell_x_3_of_a = 3; computed U2.py
- Expected: planned_cell_y_3_of_a = 0; computed U2.py
- Expected: planned_places_of_b = 2; computed U2.py
- Expected: planned_cell_x_1_of_b = 1; computed U2.py
- Expected: planned_cell_y_1_of_b = 0; computed U2.py
- Expected: planned_cell_x_2_of_b = 2; computed U2.py
- Expected: planned_cell_y_2_of_b = 0; computed U2.py

### Case 40: the reach of the detour search

- Rules: U-MOVE.024, U-MOVE.032
- Start: the start of case 13 in the match with `war`, in three runs with test parameter files in which `unit.detour.distance_max` is 1, 2 and 3
- Action: the player 0 gives the command `move` with the units A and the goal 4_1 and the stamp 2; the planned places are read after the detour tick. With the hex distance 1 the detour target is 2_1, which B holds, so A keeps its route; with 2 the detour target is 3_1, and the detour passes 3_0 at the hex distance 2 from 1_1; with 3 the detour target is 4_1
- Expected: planned_places_of_a_after_the_detour_tick_with_distance_1 = 3; computed U2.py
- Expected: planned_cell_x_1_of_a_after_the_detour_tick_with_distance_1 = 2; computed U2.py
- Expected: planned_cell_y_1_of_a_after_the_detour_tick_with_distance_1 = 1; computed U2.py
- Expected: planned_cell_x_2_of_a_after_the_detour_tick_with_distance_1 = 3; computed U2.py
- Expected: planned_cell_y_2_of_a_after_the_detour_tick_with_distance_1 = 1; computed U2.py
- Expected: planned_cell_x_3_of_a_after_the_detour_tick_with_distance_1 = 4; computed U2.py
- Expected: planned_cell_y_3_of_a_after_the_detour_tick_with_distance_1 = 1; computed U2.py
- Expected: planned_places_of_a_after_the_detour_tick_with_distance_2 = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_after_the_detour_tick_with_distance_2 = 2; computed U2.py
- Expected: planned_cell_y_1_of_a_after_the_detour_tick_with_distance_2 = 0; computed U2.py
- Expected: planned_cell_x_2_of_a_after_the_detour_tick_with_distance_2 = 3; computed U2.py
- Expected: planned_cell_y_2_of_a_after_the_detour_tick_with_distance_2 = 0; computed U2.py
- Expected: planned_cell_x_3_of_a_after_the_detour_tick_with_distance_2 = 3; computed U2.py
- Expected: planned_cell_y_3_of_a_after_the_detour_tick_with_distance_2 = 1; computed U2.py
- Expected: planned_cell_x_4_of_a_after_the_detour_tick_with_distance_2 = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_after_the_detour_tick_with_distance_2 = 1; computed U2.py
- Expected: planned_places_of_a_after_the_detour_tick_with_distance_3 = 4; computed U2.py
- Expected: planned_cell_x_1_of_a_after_the_detour_tick_with_distance_3 = 2; computed U2.py
- Expected: planned_cell_y_1_of_a_after_the_detour_tick_with_distance_3 = 0; computed U2.py
- Expected: planned_cell_x_2_of_a_after_the_detour_tick_with_distance_3 = 3; computed U2.py
- Expected: planned_cell_y_2_of_a_after_the_detour_tick_with_distance_3 = 0; computed U2.py
- Expected: planned_cell_x_3_of_a_after_the_detour_tick_with_distance_3 = 4; computed U2.py
- Expected: planned_cell_y_3_of_a_after_the_detour_tick_with_distance_3 = 0; computed U2.py
- Expected: planned_cell_x_4_of_a_after_the_detour_tick_with_distance_3 = 4; computed U2.py
- Expected: planned_cell_y_4_of_a_after_the_detour_tick_with_distance_3 = 1; computed U2.py


## 10. Questions for the owner

- Q-U2-001
- Q-U2-002 (written for the recommended option)
- Q-U2-003 (written for the recommended option)
- Q-U2-004
- Q-U2-005 (written for the recommended option)
- Q-U2-006 (written for the recommended option)
- Q-U2-007 (written for the recommended option)
- Q-U2-008 (written for the recommended option)
- Q-U2-009 (written for the recommended option)
- Q-U2-010
- Q-U2-011
- Q-U2-012
- Q-GEN-075
- Q-GEN-085

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| A step has two halves, and each half has the speed of its own place: the first half that of the place the unit leaves, the second half that of the place it enters | U-MOVE.009, U-MOVE.010 | The middle of a step is the side that the two cells share, so a unit walks each cell at the speed of that cell, as §7.3, §7.5 and §17.1 give a speed to a cell. Any other split moves the place of a change of speed by less than half a cell |
| The hill factor of a step 1 level up or down holds for both halves of the step | U-MOVE.011 | The step is the slope; §10.5 gives one speed for going uphill and one for going downhill, and with both halves at that speed the numbers of §10.5 (1.236 and 3.236 cells per second) hold for every step (case 3) |
| A unit counts the time that it has walked in a step in ticks; the step ends in the first tick in which that time reaches the step time read in that tick, so a factor that changes during a step changes the end of the step from that tick on | U-MOVE.023, U-MOVE.025 | The end of every step moves by less than one tick, 0.05 s at the tick rate of §19.4, against a walk that adds a distance in each tick, and a unit still walks 2 cells per second on flat ground (§10.5). With it, the route that takes the least time (U-MOVE.027) also arrives in the first tick (case 32) |
| A unit that completes a step keeps the part of the tick that it did not need, for its next step | U-MOVE.023, U-MOVE.024 | Without it a unit would lose a part of a tick at every step and walk slower than 2 cells per second (§10.5). With it, 3 cells take 30 ticks (case 2) |
| The ducking factor holds in the halves of steps whose place is the opening: the second half of the step into the opening and the first half of the step out of it | U-MOVE.010, U-MOVE.013 | A unit then walks one cell, the depth of a gate (`gate.passage.depth`), at the ducking speed of §5.5. The ducking speed of §5.5 is a speed in the opening; the rule only fixes where the opening starts and ends, which is the side of its cell |
| The units of one evaluation are taken in ascending order of their identifiers | U-MOVE.018, U-MOVE.019, U-MOVE.020, U-MOVE.021, U-MOVE.022, U-MOVE.023, U-MOVE.024 | A unit whose step another unit of the same tick blocks waits at most one tick, 0.05 s at the tick rate of §19.4 |
| Among the fastest routes, a route search takes at each place the first neighbouring place in the order east, west, upper right, upper left, lower right, lower left, and the lower level first within one cell | U-MOVE.003, U-MOVE.027 | Every route that the order can give is a fastest route (§10.5), so the unit reaches its goal in the same time whichever of the tied routes it takes. The order makes the route the same on every computer of the match (§19.4) |
| A route lists its places with their levels at the time of the search; when the terrain elevation of a cell of the route changes, the step into it is not possible, the route is cleared and the unit searches again in the next tick | U-MOVE.006, U-MOVE.019, U-MOVE.024 | The new search finds the same cells where the changed step is still within the step limit. The unit loses at most one tick, 0.05 s at the tick rate of §19.4, and the part of the tick it carried over |
| A route search reads the walkable places, the terrain and the openings as they stand when the rule that makes it is evaluated, so a change made earlier in the same tick holds for it | U-MOVE.027, U-MOVE.031 | A search that read the state of the tick before would differ only for a change of the same tick, by one tick, 0.05 s at the tick rate of §19.4 (case 36) |
| A unit whose waiting ends makes its detour search in the step of movement and starts the first step of the detour in the next tick | U-MOVE.024, U-MOVE.032 | The unit starts the detour one tick later, 0.05 s at the tick rate of §19.4, after a wait of param:unit.detour.wait_time; the place of the detour is the same |
| Mud lies only on the ground place of a cell; a walkable place below the ground of a mud cell has the speed of ordinary land | U-MOVE.012 | §17.1 gives mud to the surface of a cell. A tunnel below a muddy cell lies under the mud, and its floor is not wet earth |
| A cell outside the map has no place, so no unit steps beyond the edge of the map | U-MOVE.002, U-MOVE.003 | The map of §3.2 has no cells beyond its edge; a unit cannot stand where no cell is |
| A command `move` whose units are all left out changes no state value and is not rejected | U-MOVE.017 | Both ways change no state value; the player sees no unit move in either |
| A unit in a step falls or rises with the ground of the cell of its place, the cell that it leaves; the ground of the cell that it enters changes only the level of its next place, and a step that becomes a cliff is broken off | U-MOVE.021, U-MOVE.022 | A step lasts 0.5 s on flat ground. When the ground of the cell entered gives way by 1 level, the unit steps down into it and the step goes on; when it gives way by more, the step is broken off and the unit stays on the cell it left, as before the step |
| The centre of a unit moves on the straight line between the middles of the cells of its place and its next place, in axial coordinates; in each half of the step it moves by the share of the half time of that half that the unit has walked | U-MOVE.029 | The centre is read by the rules of other files, such as the drawing of a unit; between two cells it lies on the line on which the unit walks, and its end points are the middles of the cells of §3.2 |
| The rounding of half the length of a step is the rounding of F-FIX.019 | U-MOVE.025 | The length of every step is one cell width, and its half is exact; the rounding changes no value |

## 12. Change history

- Version 1, 2026-12-11: first version, task `PP3-04a`.
- Version 2, 2026-12-12: rewritten for hexagonal cells and fastest routes, task `HX-10` step a (`docs/decisions/2026-12-12-hex-switch.md`, sections 1 and 6). A step goes to one of the 6 neighbouring cells and has the length of one cell width; no step is diagonal. The route search finds a fastest route by the step times, with a stated order among routes of the same time, and the areas of U-MOVE.031 refuse a goal in another area at once. The estimate, the node limit, the join of the lead unit and `unit.route_cut` are removed; U-MOVE.026 states the hex distance, U-MOVE.028 the substitute place by hex distance and U-MOVE.031 the areas. Floors of tunnels are walkable places. Cases 6, 19 and 20 are deleted; cases 30 to 36 are new.
- Version 3, 2026-12-12: corrected after the review `docs/tasks/HX-10-review.md` (16 differences), task `HX-10` step d; status reviewed. A route search counts no unit; a unit whose next place an enemy unit holds waits and then makes the detour search of the new rule U-MOVE.032 (`Q-GEN-085`). The goal of a command `move` carries a level, so a unit can be ordered into a tunnel (`Q-U2-011`). The substitute place is the first place of the start area in the rings of cells around the goal cell (`Q-U2-012`), and the new start area of U-MOVE.031 covers a start place that is not open. A unit counts the time walked in a step in ticks, so that the fastest route by step times also arrives first; the state values `unit.goal_level` and `unit.wait_ticks` are new, and `unit.step_progress` is a time. U-MOVE.027 states that a route depends on the unit only through its size. The sentences about programs that keep times are removed. Coverage rows of §10.5 corrected. Cases 13 and 24 are rewritten, cases 21, 23, 32, 33 and 34 extended, case 1 takes its speed from §10.5, and cases 37 to 40 are new.
- Version 4, 2026-12-12: task `HX-14` (exclusive): section 8 lists the interactions with `W1-terrain.md` (U-MOVE.002 and U-MOVE.021 read `terrain.material` through the terrain elevation of W-TERRAIN.009; U-MOVE.002 and U-MOVE.016 read `terrain.map_width`, `terrain.map_height` and `terrain.short_odd_rows` through W-TERRAIN.019; U-MOVE.012 reads `terrain.surface_condition`) and with `U1-units.md` (U-MOVE.008 and U-MOVE.017 read `unit.owner`; U-MOVE.007 and U-MOVE.027 read the three soldier counts through the size of U-UNIT.004; U-MOVE.014 changes `unit.hit_points` by U-UNIT.013), each with its mirror in the other file (difference 15 of `docs/tasks/HX-10-review.md`). No rule and no case changed; the status stays "reviewed".
