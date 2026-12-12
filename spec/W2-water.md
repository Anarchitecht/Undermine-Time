# W2 Water

## 1. Header

- Systems: `W-WATER`
- GDD sections: §7.1, §7.7
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, W1-terrain.md
- Status: reviewed
- Version: 4

## 2. Function

Water fills open space in whole prisms, the volume of one hexagonal cell at one level: each open prism of the terrain is full of water or dry. Springs and streams add water at a fixed inflow per second, and ponds and reservoirs hold only the water that flows into them. In each update the water of every body of connected water moves from its highest prisms to the lowest dry prisms that touch it, across the six sides of a prism and through its top and bottom, so water falls, runs over edges, spreads toward lower ground, collects in depressions, fills tunnels and drains toward a lower outlet; it never rises above the level of its source by flowing, and the edge of the map holds it in. An update forms again only the bodies of water near a place where the terrain or the water changed since the update before, each from the water as it stood when the update began; the water ends exactly as if every body were formed again. Soil that fills a full prism pushes its water into a dry prism of the same water at the same level or lower, and the water leaves the map where there is none. Channels, mud, flooding, sluices and pumps read and change this water by the rules of their own files.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §7.1 | Water follows ordinary gravitational principles. | W-WATER.011, W-WATER.014 |
| §7.1 | Map water sources are streams, springs, ponds, and reservoirs. | W-WATER.006 |
| §7.1 | Players can construct, deepen, redirect, connect, and block channels. | Other file: `W3-channels.md` states the channels that players build; the water in them follows W-WATER.009 to W-WATER.014 |
| §7.1 | Water can flow across the surface and through | W-WATER.004, W-WATER.010, W-WATER.011 |
| §7.1 | The relevant physical principle is hydraulic head: | Explanation: names the physical principle; W-WATER.011 to W-WATER.014 state the discrete form of it that the simulation computes |
| §7.1 | where: | Explanation: introduces the list of the symbols of the formula |
| §7.1 | \(z\) is elevation. | Explanation: a symbol of the formula; the level of a prism (W-TERRAIN.001) stands in its place in W-WATER.011 and W-WATER.014 |
| §7.1 | \(p\) is pressure. | Explanation: a symbol of the formula; the simulation stores no pressure, and W-WATER.010 to W-WATER.014 move water by the levels of its prisms alone |
| §7.1 | \(\rho\) is water density. | Explanation: a symbol of the formula; no rule reads a density |
| §7.1 | \(g\) is gravitational acceleration. | Explanation: a symbol of the formula; no rule reads an acceleration |
| §7.1 | Water flows from higher hydraulic head toward lower | W-WATER.013, W-WATER.014 |
| §7.1 | The simulation is discrete: water moves between neighbouring | W-WATER.004, W-WATER.009, W-WATER.010, W-WATER.011, W-WATER.012, W-WATER.013, W-WATER.014, W-WATER.015 |
| §7.1 | The exact cell-to-cell flow rule is open (§21) | Question: Q-W2-001 (the measurement `PP2-01` found that only rule C passes both limits; W-WATER.009 to W-WATER.014 are written for the recommended option, rule C with three changes) |
| §7.1 | Water must have finite volume. | W-WATER.005, W-WATER.008, W-WATER.014 |
| §7.1 | Diverting water into one channel reduces the amount | Explanation: a consequence of the finite volume: a move of W-WATER.014 makes one prism full and one prism dry, and only W-WATER.008 and W-WATER.014 add water from an inflow source |
| §7.1 | **Whole levels.** Water is counted in whole prisms: | W-WATER.001, W-WATER.002, W-WATER.003 |
| §7.1 | Water never rises above the water level of | W-WATER.008, W-WATER.013, W-WATER.014 |
| §7.1 | Only a pump lifts water higher (§7.9). | Other file: `W5-flooding-sluices-pumps.md` states the pump |
| §7.1 | An inflow or a sluice flow that is a | W-WATER.007, W-WATER.008, W-WATER.013, W-WATER.014 |
| §7.1 | **Renewal.** Springs and streams add water at a | W-WATER.006, W-WATER.007, W-WATER.008 |
| §7.1 | Ponds and reservoirs hold only the water that | W-WATER.006 |
| §7.1 | Whether a map's water is scarce or abundant | Other file: `W7-map-generation.md` states the map trait of scarce or abundant water and the inflow sources that the map generator places |
| §7.7 | Earthworks and water must share the same terrain | W-WATER.001, W-WATER.002, W-WATER.005 |
| §7.7 | Examples: | Explanation: introduces the list of examples that follows |
| §7.7 | Soil deposited into a channel can block it. | W-WATER.001, W-WATER.005, W-WATER.010 |
| §7.7 | Digging beneath a stream can connect it to | Explanation: an example of W-WATER.011: a removal of W-TERRAIN.012 makes an open prism, which becomes a receiver prism of the body of water that touches it |
| §7.7 | Raising ground can redirect surface drainage. | Explanation: an example of W-WATER.011: an addition of soil of W-TERRAIN.013 makes a ground prism, which is no receiver prism |
| §7.7 | Excavating a depression can create a reservoir. | Explanation: an example of W-WATER.011 and W-WATER.014: water moves to the receiver prisms with the lowest receiving levels and stays where no lower receiver prism exists |
| §7.7 | Building a berm can protect a base from | Explanation: an example of W-WATER.014: water rises no higher than the level of its source, so ground above that level keeps it out |
| §7.7 | Draining a channel can create a muddy movement | Other file: `W3-channels.md` states the mud that a drained channel leaves |
| §7.7 | Redirecting water can improve or damage transportation networks. | Explanation: a consequence of the transport by channels that `W3-channels.md` states and of the flow of W-WATER.009 to W-WATER.014 |
| §7.7 | Earthworks and channeling can therefore have major economic | Explanation: a consequence of the examples above |
| §7.7 | Consequence: water released above a low base disables | Other file: `W5-flooding-sluices-pumps.md` states the building that water covers completely; that a berm higher than the level of the source keeps the water out follows from W-WATER.014 |
| §7.7 | A farm cell under water produces nothing while | Other file: `E2-farming.md` states the farm cell under water |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `water.full` | list of param:terrain.level.count entries, each true or false; the entry at the position i, counted from 0, is the entry of the prism at the level param:terrain.level.min plus i (W-WATER.001); one for each cell | none | each entry true or false | set by W-WATER.002 | reversible |
| `water.changed` | true or false; one for each cell: true if, since the start of the last flow, the entry of `water.full` or the material of a prism of the cell changed (W-WATER.017), or the counted inflow of an inflow source whose source prism lies in the cell crossed 1 or the inflow source was added or removed (W-WATER.018); false from the start of each flow until such a change (W-WATER.019) | none | true or false | set by W-WATER.002 | reversible |
| `water.sources` | ordered map (F-STATE.007) from a row of three whole numbers (F-FIX.001), the row number, the column number and the level, to a record of two fixed-point numbers (F-FIX.002), the inflow and the counted inflow (W-WATER.006); one for the match | inflow in prisms per second, counted inflow in prisms | keys any rows of three whole numbers; each number of a record any fixed-point number | the empty ordered map | reversible |

## 5. Rules

### W-WATER.001

A full prism is an open prism (W-TERRAIN.008) whose entry of `water.full` is true. The entry of a prism of a cell at the level z is the entry of `water.full` of that cell at the position z minus param:terrain.level.min, counted from 0; a rule that changes the water of a prism changes that entry and no other. Every prism that is not a full prism is dry: an open prism whose entry is false is a dry open prism, and a ground prism is dry whatever its entry. A prism holds no part of a prism of water: water is counted in whole prisms only.

Origin: GDD §3.2, §7.1

### W-WATER.002

Match setup evaluates this rule in act (h) of F-SETUP.002, as a follower of W-TERRAIN.005 (F-TICK.023). For each cell that W-TERRAIN.005 creates, the rule adds two state entries (F-SNAP.001) to the reversible state: the entry of `water.full`, a list of param:terrain.level.count entries, each of them false; and the entry of `water.changed`, true.

Origin: GDD §3.2, §7.1

### W-WATER.003

The build fails and produces no program if one of these holds. (a) The decimal text of param:water.depth.step holds a decimal point, so that the build does not read it as a whole number (F-FIX.021). (b) param:water.depth.step is not 1. The rules of this file count the depth of water in whole prisms, each of them one level deep.

Origin: GDD §7.1

### W-WATER.004

The face neighbours of the prism of a cell at the level z are the prism of that cell at the level z plus 1, the prism of that cell at the level z minus 1, and the prisms at the level z of the neighbouring cells of that cell (W-TERRAIN.021), each only if the terrain holds that prism (W-TERRAIN.007, W-TERRAIN.019). A cell outside the map, and a level below param:terrain.level.min or above param:terrain.level.max, hold no prism, so no water passes the edge of the map, the lowest level or the highest level, and no water leaves the map by a move of W-WATER.014. No result of a rule of this file depends on an order of the face neighbours or of the neighbouring cells.

Origin: GDD §7.1
Question: Q-W2-002

### W-WATER.005

In `step_water` of every tick, this rule acts on each ground prism whose entry of `water.full` is true, one after another, in prism order (W-WATER.015). Such a prism is a displaced prism of water: an addition of soil (W-TERRAIN.013) or a move (W-TERRAIN.014) to a full prism makes one. For a displaced prism D at the level z, the rule makes four changes in this order. (a) The entry of D becomes false. (b) The joined prisms of D are the full prisms that can be reached from D by steps from a prism to one of its face neighbours (W-WATER.004), where every prism after D is a full prism. (c) The candidates are the dry open prisms at the level z or below that are face neighbours of D or of a joined prism of D. (d) If there is a candidate, the entry of the candidate at the lowest level becomes true; of several candidates at that level, the candidate that comes first in prism order. If there is no candidate, no entry becomes true, and the water of D leaves the map. This rule is no rule of water flow in the sense of F-TICK.027: it is evaluated in every tick.

Origin: GDD §7.1, §7.7
Question: Q-W2-003

### W-WATER.006

An inflow source is an entry of `water.sources`. Its key is a row of three whole numbers: the row number y, the column number x and the level z. The prism of the cell (x, y) at the level z is its source prism, and z is its source level. Its value is a record of two fixed-point numbers (F-FIX.002): the inflow, in prisms per second, and the counted inflow, in prisms. The springs and the streams of the map are inflow sources; a pond and a reservoir are no inflow sources and hold only the water that flows into them. A key whose cell is a cell outside the map (W-TERRAIN.019) or whose level lies below param:terrain.level.min or above param:terrain.level.max names no prism: such an inflow source has no source prism, fills no prism (W-WATER.008) and gives no water (W-WATER.013). The rules of `W7-map-generation.md` add the inflow sources of a map to `water.sources` in act (h) of F-SETUP.002, with the inflow that the map sets.

Origin: GDD §7.1

### W-WATER.007

In `step_water` of each update tick (F-TICK.027), this rule acts on the inflow sources in ascending order of their keys. The counted inflow of an inflow source becomes the smaller of its counted inflow and the fixed-point number 1, plus the amount per update of its inflow (F-TICK.028, which converts the inflow by part (b) of F-TICK.004); an inflow below 0 enters the conversion as 0. The sum is limited as F-FIX.003 states. The inflow is no scaled rate (F-SETUP.020).

Origin: GDD §7.1
Question: Q-W2-004

### W-WATER.008

In `step_water` of each update tick (F-TICK.027), this rule acts on the inflow sources in ascending order of their keys. An inflow source whose counted inflow is 1 or more and whose source prism is a dry open prism sets the entry of `water.full` of its source prism to true, and its counted inflow falls by 1 (F-FIX.003). Every other inflow source changes no state value.

Origin: GDD §7.1
Question: Q-W2-004

### W-WATER.009

In `step_water` of each update tick (F-TICK.027), this rule, the flow, moves water by bodies of water (W-WATER.010). At its start it determines the changed cells (W-WATER.019). The first prism of a body is its prism that comes first in prism order (W-WATER.015). The flow takes the due bodies (W-WATER.016) one after another. It takes first the due body whose first prism comes first in prism order; after each body that it took, it takes the body whose first prism comes first in prism order among the bodies that are due at that moment and whose first prisms come after the first prism of the body taken last. The flow ends when no such body exists. It makes the moves of a body (W-WATER.011 to W-WATER.014) before it chooses the next body. Every other body of the flow is not taken and makes no move in this update. The flow forms only due bodies, as W-WATER.016 states, and forms no other body. The water that the flow leaves in every prism, and every counted inflow, are the same as those that the flow would leave if every body of the flow were due; the table of choices of this file shows why. The work of the flow is not parallel and is not divided into jobs (F-JOBS.001).

Origin: GDD §7.1
Question: Q-W2-001

### W-WATER.010

The bodies of water of a flow (W-WATER.009) are formed from the full prisms at the start of the flow. The body of water of a prism P that is a full prism at the start of the flow is the set of P and of every prism that can be reached from P by steps from a prism to one of its face neighbours (W-WATER.004), where every prism of the steps is a full prism at the start of the flow. Two such prisms of which one can be reached from the other have the same body, so every full prism at the start of the flow belongs to exactly one body of the flow. A body that the flow forms after moves of the same flow is formed in the same way: a prism that a move of the same flow filled is left out, and a prism that a move of the same flow emptied belongs to a body that the flow has already taken. A prism that a move of the same flow fills belongs to no body of that flow, and the set of prisms of a body does not change while the flow runs, also where a move of the body empties one of them. This rule is evaluated as a part of W-WATER.009.

Origin: GDD §7.1
Question: Q-W2-001

### W-WATER.011

The receiver prisms of a body of water are the dry open prisms that are face neighbours (W-WATER.004) of a prism of the body. The receiving level of a receiver prism at the level z is z minus 1 if its cell holds a prism at the level z minus 1 and that prism is a dry open prism, and z otherwise. The receiver prisms are ordered by ascending receiving level, then by ascending level, then in prism order (W-WATER.015). The receiver prisms, their receiving levels and their order are determined once, when the flow takes the body and before its first move, from the prisms as the moves of the bodies taken earlier in the same flow left them. This rule is evaluated as a part of W-WATER.009.

Origin: GDD §7.1
Question: Q-W2-001

### W-WATER.012

The distance of a prism of a body of water is a whole number that counts steps between face neighbours inside the body, determined once, when the flow takes the body and before its first move. The prisms of the body that are face neighbours (W-WATER.004) of the first receiver prism in the order of W-WATER.011 have the distance 1. Then, for each whole number n in ascending order, starting at 1, every prism of the body that has no distance yet and is a face neighbour of a prism of the body with the distance n has the distance n plus 1; this ends when every prism of the body has a distance. A body without a receiver prism has no distances and makes no move. This rule is evaluated as a part of W-WATER.009.

Origin: GDD §7.1
Question: Q-W2-001

### W-WATER.013

The donors of a body of water and their order are determined once, when the flow takes the body and before its first move. The donor levels are the levels of the prisms of the body and, for each inflow source whose source prism belongs to the body, its source level plus 1. The donors are listed level by level, from the highest donor level to the lowest. At each donor level, the list holds first the prisms of the body at that level, each one donor prism, in descending order of the distances of these prisms of the body (W-WATER.012), then in prism order (W-WATER.015). After them it holds, in ascending order of their keys, the inflow sources whose source prism belongs to the body and whose source level plus 1 is that donor level, each as a count of donor places equal to its counted inflow rounded down to a whole number (F-FIX.007); a counted inflow below 1 gives no donor place. The order depends on the prisms of the body, their distances, their row numbers, column numbers and levels and the keys of the inflow sources alone, and not on the prism from which a program finds the body. This rule is evaluated as a part of W-WATER.009.

Origin: GDD §7.1
Question: Q-W2-001
Question: Q-W2-004

### W-WATER.014

The moves of a body of water are made from pairs: for each whole number k from 1 to the smaller of the count of donors (W-WATER.013) and the count of receiver prisms (W-WATER.011), the k-th donor and the k-th receiver prism form the k-th pair. The pairs are taken in ascending order of k. A pair makes a move if its donor is a donor prism whose level lies above the receiving level of its receiver prism, or a donor place whose source level is not below the level of its receiver prism. The first pair that makes no move ends the moves of the body, and the pairs after it make none. A move sets the entry of `water.full` of the receiver prism to true, and then sets the entry of the donor prism to false or, for a donor place, lowers the counted inflow of its inflow source by 1 (F-FIX.003). This rule is evaluated as a part of W-WATER.009.

Origin: GDD §7.1
Question: Q-W2-001
Question: Q-W2-004

### W-WATER.015

Prism order is the order of prisms by ascending row number, then by ascending column number, then by ascending level. A prism comes first in prism order among several prisms if no other of them has a lower row number, none in the same row has a lower column number, and none in the same cell has a lower level. A rule of this file that acts on several prisms in prism order acts on them in this order, and a rule that takes one prism of several equal candidates in prism order takes the one that comes first.

Origin: GDD §7.1

### W-WATER.016

A body of water of a flow (W-WATER.010) is due at a moment of the flow of W-WATER.009 if one of its prisms lies in a changed cell or in a neighbouring cell (W-TERRAIN.021) of a changed cell at that moment. The changed cells at a moment are the cells that W-WATER.019 determined at the start of the flow, and the cells of the prisms whose entries of `water.full` a move of the same flow (W-WATER.014) changed before that moment. The flow finds the due bodies from the prisms that were full prisms at the start of the flow and lie in the changed cells and their neighbouring cells, and forms each of them from those prisms by W-WATER.010; it forms no body that has no prism there. This rule is evaluated as a part of W-WATER.009.

Origin: docs/decisions/2026-12-12-hex-switch.md

### W-WATER.017

A rule of any rule file can change the entry of `water.full` of a prism, or the material of a prism by a removal (W-TERRAIN.012), an addition of soil (W-TERRAIN.013) or a move (W-TERRAIN.014). After each such change the same rule sets `water.changed` of the cell of that prism to true. A move that changes the materials of two prisms sets it for the cell of each. A rule that leaves the entry and the material of every prism unchanged sets no `water.changed`. This rule is evaluated as a part of the rule that makes the change, in the step of the tick of that rule.

Origin: docs/decisions/2026-12-12-hex-switch.md

### W-WATER.018

A rule sets `water.changed` of the cell of the source prism of an inflow source to true after it makes one of these changes. (a) W-WATER.007 raises the counted inflow of the inflow source from below 1 to 1 or more. (b) A rule of another rule file raises the counted inflow of the inflow source from below 1 to 1 or more, lowers it from 1 or more to below 1, adds the inflow source to `water.sources` or removes it from `water.sources`. W-WATER.008 and W-WATER.014 set no `water.changed` by this rule: they lower a counted inflow only together with a change of an entry of `water.full`, which W-WATER.017 marks. An inflow source without a source prism sets no `water.changed`. This rule is evaluated as a part of the rule that makes the change, in the step of the tick of that rule.

Origin: docs/decisions/2026-12-12-hex-switch.md

### W-WATER.019

At the start of the flow of W-WATER.009, before the flow takes its first body, the flow reads `water.changed` of every cell. The cells whose value is true are the changed cells of the flow from its start. The flow then sets `water.changed` of every cell to false. Changes made after this moment, the moves of the same flow included, set it to true again by W-WATER.017 and W-WATER.018. This rule is evaluated as a part of W-WATER.009.

Origin: docs/decisions/2026-12-12-hex-switch.md

## 6. Parameters

- param:terrain.level.min
- param:terrain.level.max
- param:terrain.level.count
- param:water.depth.step

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| W-WATER.017 | is changed by | W-TERRAIN.012 | `water.changed` |
| W-WATER.017 | is changed by | W-TERRAIN.013 | `water.changed` |
| W-WATER.017 | is changed by | W-TERRAIN.014 | `water.changed` |

## 9. Tests

A probe, a test parameter file, a test build and a raw value in a name are those that section 9 of `F1-numbers-time-jobs.md` and section 9 of `F2-state-snapshots.md` define. The base setup is the one that section 9 of `F3-parameters-match-setup.md` defines. The terrain test parameter file, the column probe, the operation probe, the cell (x, y), a level written with its sign, and the names `x_y`, `at_z` and `minus_z` are those that section 9 of `W1-terrain.md` defines.

**The water build.** A water build is a test build that holds the rules of `F1-numbers-time-jobs.md`, of `F2-state-snapshots.md`, of `F3-parameters-match-setup.md`, of `W1-terrain.md` and of this file, the probes of its case, and no rule of another rule file. It is built with the terrain test parameter file, with the further values that the case states. That file, like every test parameter file, holds `sim.slow_update.interval` as 4 ticks, so the update ticks are the ticks whose numbers are multiples of 4.

**The water match.** A match of a water build from the base setup with `map_kind` balanced and with the `map_width` and the `map_height` that the case states. `terrain.short_odd_rows` is false in it (W-TERRAIN.024), so every row holds `map_width` cells. Its server is started without clients (F-SETUP.036). Every cell holds the values of W-TERRAIN.006, soil from −7 to 0 and open space above 0, where the column probe does not change them, and every entry of `water.full` is false, where the water probe does not change it.

**The water probe.** A probe that match setup evaluates in act (h) of F-SETUP.002 as a follower of W-WATER.002 (F-TICK.023). It sets the entries of `water.full` of the prisms that the case names to true, and it adds to `water.sources` the inflow sources that the case names, each with its key, its inflow and its counted inflow; a counted inflow that the case does not state is 0. It changes nothing else. An inflow source "at the cell (x, y) and the level z" has the key of the row number y, the column number x and the level z.

**What a test counts.** `full_x_y_at_z` is 1 if the prism of the cell (x, y) at the level z is a full prism (W-WATER.001), and 0 otherwise. `entry_x_y_at_z` is 1 if the entry of `water.full` of that prism is true, and 0 if it is false. `full_prisms_x_y` is the count of full prisms of the cell (x, y), and `full_prisms` the count of full prisms of the map. `water_entries_x_y` is the count of entries of `water.full` of the cell (x, y). `counted_raw_x_y_at_z` is the raw value of the counted inflow of the inflow source at the cell (x, y) and the level z; the raw value of one prism is two to the power `sim.fixed.fraction_bit_count` (F-FIX.002). `changed_x_y` is 1 if `water.changed` of the cell (x, y) is true, and 0 if it is false. `bodies_taken_in_tick_n` is the count of the body count probe in the flow of the update tick n, and `bodies_taken_with_every_body_in_tick_n` the same count in the comparison match. `prisms_that_differ` is the count of prisms whose entries of `water.full` differ between the water match and the comparison match after the same tick. `full_prisms_with_every_body` is `full_prisms` of the comparison match. A name that ends with `after_tick_n` is read after the tick n; every other name of a case that computes ticks is read after the last tick that the case computes. A name that starts with `build_failures` is 1 if the build fails and produces no program, and 0 if it produces a program.

**Cells on hexagonal ground.** Every odd row of the map is shifted half a cell to the right, and the neighbouring cells of a cell are those of W-TERRAIN.021: in a map of one row, the neighbouring cells of a cell are the cells beside it in its row only.

**The timed operation probe.** A probe evaluated in `step_terrain` of the tick that the case names. It applies, in the order in which the case lists them, the removals (W-TERRAIN.012), the additions of soil (W-TERRAIN.013) and the moves (W-TERRAIN.014) that the case names, and nothing else.

**The body count probe.** A probe evaluated as a part of W-WATER.009 in every update tick. It counts the bodies of water that the flow takes (W-WATER.009) and changes no state value.

**The every-body probe and the comparison match.** The every-body probe is a probe evaluated as a part of W-WATER.009 in every update tick, at the start of the flow and directly before W-WATER.019 reads `water.changed`: it sets `water.changed` of every cell to true, so that every body of water is due (W-WATER.016) and the flow forms and takes every body. The comparison match of a case is the water match of the case in a second water build that also holds the every-body probe; it starts from the same state and computes the ticks that the case states.

### Case 1: the water of a new cell

- Rules: W-WATER.001, W-WATER.002
- Start: the water match with `map_width` 3 and `map_height` 2
- Action: match setup is evaluated. The test reads the cell (2, 1) and counts the full prisms of the map
- Expected: water_entries_2_1 = 15; computed W2.py
- Expected: entry_2_1_at_minus_7 = 0; computed W2.py
- Expected: entry_2_1_at_7 = 0; computed W2.py
- Expected: full_prisms = 0 prisms; computed W2.py
- Expected: changed_2_1 = 1; computed W2.py

### Case 2: full prisms and ground prisms

- Rules: W-WATER.001
- Start: the water match with `map_width` 3 and `map_height` 2. The water probe sets the entries of the prisms of the cell (0, 0) at +1 and at 0 and of the prism of the cell (1, 1) at +7 to true. The prism of the cell (0, 0) at 0 is soil
- Action: match setup is evaluated. The test reads the three prisms and counts the full prisms of the map
- Expected: full_0_0_at_1 = 1; computed W2.py
- Expected: full_0_0_at_0 = 0; computed W2.py
- Expected: entry_0_0_at_0 = 1; computed W2.py
- Expected: full_1_1_at_7 = 1; computed W2.py
- Expected: full_prisms = 2 prisms; computed W2.py

### Case 3: the depth step

- Rules: W-WATER.003
- Start: four water builds whose parameter files hold `water.depth.step` with the decimal texts 1, 0, 2 and 1.0
- Action: each build is made
- Expected: build_failures_with_step_1 = 0; computed W2.py
- Expected: build_failures_with_step_0 = 1; computed W2.py
- Expected: build_failures_with_step_2 = 1; computed W2.py
- Expected: build_failures_with_step_with_point = 1; computed W2.py

### Case 4: a prism of water falls one level in each update

- Rules: W-WATER.009, W-WATER.010, W-WATER.011, W-WATER.014
- Start: the water match with `map_width` 1 and `map_height` 1. The water probe sets the entry of the prism of the cell (0, 0) at +4 to true
- Action: 16 ticks are computed
- Expected: full_0_0_at_4_after_tick_3 = 1; computed W2.py
- Expected: full_0_0_at_4_after_tick_4 = 0; computed W2.py
- Expected: full_0_0_at_3_after_tick_4 = 1; computed W2.py
- Expected: full_0_0_at_2_after_tick_8 = 1; computed W2.py
- Expected: full_0_0_at_1_after_tick_12 = 1; computed W2.py
- Expected: full_0_0_at_1_after_tick_16 = 1; computed W2.py
- Expected: full_prisms_after_tick_16 = 1 prisms; computed W2.py

### Case 5: the edges of the map and of the levels

- Rules: W-WATER.004, W-WATER.011, W-WATER.014
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cells (0, 0) and (2, 0) to open space at every level; the cell (1, 0) keeps soil from −7 to 0. The water probe sets the entries of the prisms of the cell (0, 0) at −7 and at +7 and of the prism of the cell (2, 0) at −6 to true
- Action: 8 ticks are computed
- Expected: full_0_0_at_minus_7 = 1; computed W2.py
- Expected: full_0_0_at_7 = 0; computed W2.py
- Expected: full_0_0_at_5 = 1; computed W2.py
- Expected: full_2_0_at_minus_7 = 1; computed W2.py
- Expected: full_2_0_at_minus_6 = 0; computed W2.py
- Expected: full_prisms = 3 prisms; computed W2.py

### Case 6: a layer of water on flat ground and a pit at a corner

- Rules: W-WATER.004, W-WATER.011, W-WATER.014
- Start: the water match with `map_width` 2 and `map_height` 2. The column probe sets the cell (1, 1) to soil from −7 to −5 and open space above −5. The water probe sets the entry of the prism of the cell (0, 0) at +1 to true
- Action: 8 ticks are computed
- Expected: full_0_0_at_1 = 1; computed W2.py
- Expected: full_prisms_1_1 = 0 prisms; computed W2.py
- Expected: full_prisms = 1 prisms; computed W2.py

### Case 7: water runs over an edge

- Rules: W-WATER.011, W-WATER.014
- Start: the water match with `map_width` 2 and `map_height` 1. The column probe sets the cell (1, 0) to soil from −7 to −3 and open space above −3. The water probe sets the entry of the prism of the cell (0, 0) at +1 to true
- Action: 16 ticks are computed
- Expected: full_0_0_at_1_after_tick_4 = 0; computed W2.py
- Expected: full_1_0_at_1_after_tick_4 = 1; computed W2.py
- Expected: full_1_0_at_minus_2_after_tick_16 = 1; computed W2.py
- Expected: full_prisms_after_tick_16 = 1 prisms; computed W2.py

### Case 8: two shafts joined at the bottom

- Rules: W-WATER.010, W-WATER.011, W-WATER.012, W-WATER.013, W-WATER.014
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cells (0, 0) and (2, 0) to soil from −7 to −4 and open space above −4, and the cell (1, 0) to soil at every level except −3, where it holds open space. The water probe sets the entries of the prisms of the cell (0, 0) from −3 to +1 and of the prism of the cell (1, 0) at −3 to true
- Action: 16 ticks are computed
- Expected: full_0_0_at_1_after_tick_4 = 0; computed W2.py
- Expected: full_2_0_at_minus_3_after_tick_4 = 1; computed W2.py
- Expected: full_prisms_0_0_after_tick_16 = 3 prisms; computed W2.py
- Expected: full_prisms_2_0_after_tick_16 = 2 prisms; computed W2.py
- Expected: full_1_0_at_minus_3_after_tick_16 = 1; computed W2.py
- Expected: full_0_0_at_minus_1_after_tick_16 = 1; computed W2.py
- Expected: full_2_0_at_minus_2_after_tick_16 = 1; computed W2.py
- Expected: full_prisms_after_tick_16 = 6 prisms; computed W2.py

### Case 9: a flat channel drains toward its outlet

- Rules: W-WATER.012, W-WATER.013, W-WATER.014
- Start: the water match with `map_width` 4 and `map_height` 1. The column probe sets the cell (0, 0) to soil from −7 to −4 and open space above −4, and the cells (1, 0), (2, 0) and (3, 0) to soil from −7 to −1 and open space above −1. The water probe sets the entries of the prisms of the cells (1, 0), (2, 0) and (3, 0) at 0 to true
- Action: 24 ticks are computed
- Expected: full_0_0_at_0_after_tick_4 = 1; computed W2.py
- Expected: full_1_0_at_0_after_tick_4 = 1; computed W2.py
- Expected: full_3_0_at_0_after_tick_4 = 0; computed W2.py
- Expected: full_prisms_0_0_after_tick_24 = 3 prisms; computed W2.py
- Expected: full_0_0_at_minus_3_after_tick_24 = 1; computed W2.py
- Expected: full_0_0_at_0_after_tick_24 = 0; computed W2.py
- Expected: full_prisms_after_tick_24 = 3 prisms; computed W2.py

### Case 10: a flooded tunnel under a roof drains into a shaft

- Rules: W-WATER.010, W-WATER.013, W-WATER.014
- Start: the water match with `map_width` 4 and `map_height` 1. The column probe sets the cell (0, 0) to soil at −7 and open space above −7, and the cells (1, 0), (2, 0) and (3, 0) to soil at every level except −3, where they hold open space. The water probe sets the entries of the prisms of the cells (1, 0), (2, 0) and (3, 0) at −3 to true
- Action: 20 ticks are computed
- Expected: full_3_0_at_minus_3_after_tick_4 = 0; computed W2.py
- Expected: full_0_0_at_minus_3_after_tick_4 = 1; computed W2.py
- Expected: full_prisms_0_0_after_tick_20 = 3 prisms; computed W2.py
- Expected: full_0_0_at_minus_6_after_tick_20 = 1; computed W2.py
- Expected: full_0_0_at_minus_4_after_tick_20 = 1; computed W2.py
- Expected: full_0_0_at_minus_3_after_tick_20 = 0; computed W2.py
- Expected: full_1_0_at_minus_3_after_tick_20 = 0; computed W2.py
- Expected: full_prisms_after_tick_20 = 3 prisms; computed W2.py

### Case 11: two bodies of water in one update

- Rules: W-WATER.009, W-WATER.010, W-WATER.011
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cells (0, 0) and (2, 0) to soil from −7 to −1 and open space above −1, and the cell (1, 0) to soil from −7 to −4 and open space above −4. The water probe sets the entries of the prisms of the cells (0, 0) and (2, 0) at 0 and at +1 to true
- Action: 20 ticks are computed
- Expected: full_0_0_at_1_after_tick_4 = 0; computed W2.py
- Expected: full_1_0_at_0_after_tick_4 = 1; computed W2.py
- Expected: full_1_0_at_1_after_tick_4 = 0; computed W2.py
- Expected: full_2_0_at_1_after_tick_4 = 1; computed W2.py
- Expected: full_prisms_after_tick_4 = 4 prisms; computed W2.py
- Expected: full_prisms_1_0_after_tick_20 = 4 prisms; computed W2.py
- Expected: full_1_0_at_minus_3_after_tick_20 = 1; computed W2.py
- Expected: full_0_0_at_0_after_tick_20 = 0; computed W2.py
- Expected: full_2_0_at_0_after_tick_20 = 0; computed W2.py
- Expected: full_prisms_after_tick_20 = 4 prisms; computed W2.py

### Case 12: the first prism of a spring

- Rules: W-WATER.006, W-WATER.007, W-WATER.008
- Start: the water match with `map_width` 1 and `map_height` 1. The water probe adds an inflow source at the cell (0, 0) and the level +1 with the inflow 1 prism per second
- Action: 60 ticks are computed
- Expected: full_0_0_at_1_after_tick_20 = 0; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_20 = 4294967295; computed W2.py
- Expected: full_0_0_at_1_after_tick_24 = 1; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_24 = 858993458; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_60 = 5153960755; computed W2.py
- Expected: full_prisms_after_tick_60 = 1 prisms; computed W2.py

### Case 13: a spring fills a bowl up to its own level

- Rules: W-WATER.007, W-WATER.008, W-WATER.013, W-WATER.014
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cell (0, 0) to soil from −7 to −1 and open space above −1, the cell (1, 0) to soil from −7 to −3 and open space above −3, and the cell (2, 0) to soil from −7 to +1 and open space above +1. The water probe adds an inflow source at the cell (0, 0) and the level 0 with the inflow 10 prisms per second
- Action: 16 ticks are computed
- Expected: full_0_0_at_0_after_tick_4 = 1; computed W2.py
- Expected: full_1_0_at_0_after_tick_4 = 1; computed W2.py
- Expected: counted_raw_0_0_at_0_after_tick_4 = 0; computed W2.py
- Expected: full_1_0_at_minus_2_after_tick_16 = 1; computed W2.py
- Expected: full_1_0_at_0_after_tick_16 = 1; computed W2.py
- Expected: full_0_0_at_1_after_tick_16 = 0; computed W2.py
- Expected: full_1_0_at_1_after_tick_16 = 0; computed W2.py
- Expected: full_prisms_after_tick_16 = 4 prisms; computed W2.py
- Expected: counted_raw_0_0_at_0_after_tick_16 = 12884901888; computed W2.py

### Case 14: inflows below 0, at 0 and above 0

- Rules: W-WATER.007
- Start: the water match with `map_width` 1 and `map_height` 1. The water probe adds three inflow sources at the cell (0, 0): at the level +1 with the inflow −1 prism per second, at the level +3 with the inflow 0, and at the level +5 with the inflow 1 prism per second
- Action: 8 ticks are computed
- Expected: counted_raw_0_0_at_1 = 0; computed W2.py
- Expected: counted_raw_0_0_at_3 = 0; computed W2.py
- Expected: counted_raw_0_0_at_5 = 1717986918; computed W2.py
- Expected: full_prisms = 0 prisms; computed W2.py

### Case 15: soil fills full prisms

- Rules: W-WATER.005, W-WATER.015
- Start: the water match with `map_width` 7 and `map_height` 1. The column probe sets the cells (0, 0) and (3, 0) to soil from −7 to 0, the cells (1, 0), (2, 0), (4, 0) and (6, 0) to soil from −7 to −3, and the cell (5, 0) to soil from −7 to −2, each with open space above. The water probe sets the entries of the prisms of the cell (1, 0) at −2 and at −1, of the cell (4, 0) at −2 and of the cell (6, 0) at −2 and at −1 to true. The operation probe adds soil to the prisms of the cell (1, 0) at −1, of the cell (4, 0) at −2 and of the cell (6, 0) at −1, in this order
- Action: 1 tick is computed
- Expected: entry_1_0_at_minus_1 = 0; computed W2.py
- Expected: full_1_0_at_minus_2 = 1; computed W2.py
- Expected: full_2_0_at_minus_2 = 1; computed W2.py
- Expected: full_2_0_at_minus_1 = 0; computed W2.py
- Expected: entry_4_0_at_minus_2 = 0; computed W2.py
- Expected: full_prisms_4_0 = 0 prisms; computed W2.py
- Expected: entry_6_0_at_minus_1 = 0; computed W2.py
- Expected: full_5_0_at_minus_1 = 1; computed W2.py
- Expected: full_6_0_at_minus_2 = 1; computed W2.py
- Expected: full_prisms = 4 prisms; computed W2.py

### Case 16: an inflow source under soil

- Rules: W-WATER.007, W-WATER.008
- Start: the water match with `map_width` 1 and `map_height` 1. The water probe adds an inflow source at the cell (0, 0) and the level 0, a prism of soil, with the inflow 10 prisms per second
- Action: 8 ticks are computed
- Expected: full_prisms = 0 prisms; computed W2.py
- Expected: counted_raw_0_0_at_0 = 12884901888; computed W2.py

### Case 17: two displaced prisms of water in one tick

- Rules: W-WATER.005
- Start: the water match with `map_width` 4 and `map_height` 1. The column probe sets the cell (0, 0) to soil from −7 to −2, and the cells (1, 0), (2, 0) and (3, 0) to soil from −7 to −3, each with open space above. The water probe sets the entries of the prisms of the cell (1, 0) at −2 and at −1 and of the prism of the cell (3, 0) at −2 to true. The operation probe adds soil to the prism of the cell (1, 0) at −1 and then to the prism of the cell (3, 0) at −2
- Action: 1 tick is computed
- Expected: entry_1_0_at_minus_1 = 0; computed W2.py
- Expected: entry_3_0_at_minus_2 = 0; computed W2.py
- Expected: full_1_0_at_minus_2 = 1; computed W2.py
- Expected: full_2_0_at_minus_2 = 1; computed W2.py
- Expected: full_0_0_at_minus_1 = 0; computed W2.py
- Expected: full_2_0_at_minus_1 = 0; computed W2.py
- Expected: full_3_0_at_minus_1 = 0; computed W2.py
- Expected: full_prisms = 2 prisms; computed W2.py

### Case 18: two receiver prisms at one receiving level

- Rules: W-WATER.011, W-WATER.014, W-WATER.015
- Start: the water match with `map_width` 3 and `map_height` 3. The column probe sets the cells (1, 0) and (0, 1) to soil from −7 to −1 and open space above −1. The water probe sets the entry of the prism of the cell (1, 1) at +1 to true
- Action: 4 ticks are computed
- Expected: full_1_1_at_1 = 0; computed W2.py
- Expected: full_1_0_at_1 = 1; computed W2.py
- Expected: full_0_1_at_1 = 0; computed W2.py
- Expected: full_prisms = 1 prisms; computed W2.py

### Case 19: two donor prisms at one distance

- Rules: W-WATER.012, W-WATER.013, W-WATER.014, W-WATER.015
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cell (1, 0) to soil from −7 to −2 and open space above −2. The water probe sets the entries of the prisms of the cells (0, 0), (1, 0) and (2, 0) at +1 to true
- Action: 4 ticks are computed
- Expected: full_0_0_at_1 = 0; computed W2.py
- Expected: full_1_0_at_1 = 1; computed W2.py
- Expected: full_2_0_at_1 = 1; computed W2.py
- Expected: full_1_0_at_0 = 1; computed W2.py
- Expected: full_prisms = 3 prisms; computed W2.py

### Case 20: two inflow sources in one body of water

- Rules: W-WATER.013, W-WATER.014
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cell (2, 0) to soil from −7 to −1 and open space above −1. The water probe sets the entries of the prisms of the cells (0, 0) and (1, 0) at +1 to true, and adds two inflow sources, at the cell (0, 0) and the level +1 and at the cell (1, 0) and the level +1, each with the inflow 0 and the counted inflow 1 prism
- Action: 4 ticks are computed
- Expected: counted_raw_0_0_at_1 = 0; computed W2.py
- Expected: counted_raw_1_0_at_1 = 4294967296; computed W2.py
- Expected: full_2_0_at_1 = 1; computed W2.py
- Expected: full_0_0_at_2 = 0; computed W2.py
- Expected: full_prisms = 3 prisms; computed W2.py

### Case 21: an inflow of one prism in each update

- Rules: W-WATER.007, W-WATER.008
- Start: the water match with `map_width` 1 and `map_height` 1. The water probe adds an inflow source at the cell (0, 0) and the level +1 with the inflow 5 prisms per second
- Action: 16 ticks are computed
- Expected: full_0_0_at_1_after_tick_4 = 1; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_4 = 0; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_8 = 4294967296; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_12 = 8589934592; computed W2.py
- Expected: counted_raw_0_0_at_1_after_tick_16 = 8589934592; computed W2.py
- Expected: full_prisms_after_tick_16 = 1 prisms; computed W2.py

### Case 22: inflow sources outside the map and outside the levels

- Rules: W-WATER.006, W-WATER.007, W-WATER.008
- Start: the water match with `map_width` 1 and `map_height` 1. The water probe adds two inflow sources, each with the inflow 10 prisms per second: one at the cell (1, 0), a cell outside the map, and the level 0, and one at the cell (0, 0) and the level +8, above the highest level
- Action: 8 ticks are computed
- Expected: counted_raw_1_0_at_0 = 12884901888; computed W2.py
- Expected: counted_raw_0_0_at_8 = 12884901888; computed W2.py
- Expected: full_prisms = 0 prisms; computed W2.py

### Case 23: receiving levels stay as they were when the body was formed

- Rules: W-WATER.011, W-WATER.014
- Start: the water match with `map_width` 2 and `map_height` 1. The column probe sets the cell (0, 0) to soil from −7 to −3 and the cell (1, 0) to soil from −7 to −4, each with open space above. The water probe sets the entries of the prisms of the cell (0, 0) at −2, −1 and 0 to true
- Action: 4 ticks are computed
- Expected: full_0_0_at_0 = 0; computed W2.py
- Expected: full_0_0_at_minus_1 = 0; computed W2.py
- Expected: full_0_0_at_minus_2 = 1; computed W2.py
- Expected: full_1_0_at_minus_2 = 1; computed W2.py
- Expected: full_1_0_at_minus_1 = 1; computed W2.py
- Expected: full_prisms = 3 prisms; computed W2.py

### Case 24: a donor prism and a donor place at one donor level

- Rules: W-WATER.013, W-WATER.014
- Start: the water match with `map_width` 2 and `map_height` 1. The column probe sets the cell (0, 0) to soil from −7 to −3 and the cell (1, 0) to soil from −7 to −4, each with open space above. The water probe sets the entries of the prisms of the cell (0, 0) at −2 and −1 to true, and adds an inflow source at the cell (0, 0) and the level −2 with the inflow 0 and the counted inflow 1 prism
- Action: 4 ticks are computed
- Expected: counted_raw_0_0_at_minus_2 = 4294967296; computed W2.py
- Expected: full_0_0_at_minus_1 = 0; computed W2.py
- Expected: full_1_0_at_minus_2 = 1; computed W2.py
- Expected: full_1_0_at_minus_1 = 0; computed W2.py
- Expected: full_prisms = 2 prisms; computed W2.py


### Case 25: the neighbouring cells of a cell in an odd row and of a cell in an even row

- Rules: W-WATER.004, W-WATER.011, W-WATER.014
- Start: the water match with `map_width` 7 and `map_height` 4. The column probe sets the cells (0, 0), (0, 2), (6, 1) and (6, 3), none of which is a neighbouring cell of the cell (1, 1) or of the cell (5, 2), to soil from −7 to −3 and open space above −3. The water probe sets the entries of the prisms of the cell (1, 1), in an odd row, and of the cell (5, 2), in an even row, from +1 to +6 to true
- Action: 4 ticks are computed
- Expected: full_1_0_at_1 = 1; computed W2.py
- Expected: full_2_0_at_1 = 1; computed W2.py
- Expected: full_0_1_at_1 = 1; computed W2.py
- Expected: full_2_1_at_1 = 1; computed W2.py
- Expected: full_1_2_at_1 = 1; computed W2.py
- Expected: full_2_2_at_1 = 0; computed W2.py
- Expected: full_prisms_1_1 = 1 prisms; computed W2.py
- Expected: full_1_1_at_1 = 1; computed W2.py
- Expected: full_4_1_at_1 = 1; computed W2.py
- Expected: full_5_1_at_1 = 1; computed W2.py
- Expected: full_4_2_at_1 = 1; computed W2.py
- Expected: full_6_2_at_1 = 1; computed W2.py
- Expected: full_4_3_at_1 = 1; computed W2.py
- Expected: full_5_3_at_1 = 0; computed W2.py
- Expected: full_prisms_5_2 = 1 prisms; computed W2.py
- Expected: full_prisms_0_0 = 0 prisms; computed W2.py
- Expected: full_prisms_0_2 = 0 prisms; computed W2.py
- Expected: full_prisms_6_1 = 0 prisms; computed W2.py
- Expected: full_prisms_6_3 = 0 prisms; computed W2.py
- Expected: full_prisms = 12 prisms; computed W2.py

### Case 26: the flags of changed cells

- Rules: W-WATER.002, W-WATER.017, W-WATER.019
- Start: the water match with `map_width` 3 and `map_height` 1. The column probe sets the cell (0, 0) to soil from −7 to −1 and open space above −1. The water probe sets the entry of the prism of the cell (0, 0) at 0 to true. In the tick 5 the timed operation probe adds soil to the prism of the cell (1, 0) at 0, a prism of soil, and then removes the prism of the cell (2, 0) at 0
- Action: 8 ticks are computed
- Expected: changed_0_0_after_tick_3 = 1; computed W2.py
- Expected: changed_0_0_after_tick_4 = 0; computed W2.py
- Expected: changed_2_0_after_tick_4 = 0; computed W2.py
- Expected: changed_1_0_after_tick_5 = 0; computed W2.py
- Expected: changed_2_0_after_tick_5 = 1; computed W2.py
- Expected: changed_0_0_after_tick_5 = 0; computed W2.py
- Expected: changed_2_0_after_tick_8 = 0; computed W2.py
- Expected: full_0_0_at_0_after_tick_8 = 1; computed W2.py

### Case 27: a map on which most water stands still

- Rules: W-WATER.009, W-WATER.016, W-WATER.017, W-WATER.019
- Start: the water match with `map_width` 10 and `map_height` 6, and its comparison match. The column probe sets the cells (x, y) with x from 0 to 3 and y from 0 to 3 to soil from −7 to −3 and open space above −3, the cells (x, y) with x from 6 to 8 and y from 1 to 3 to soil from −7 to −2 and open space above −2, and the cell (5, 2) to soil from −7 to −1 and open space above −1. The water probe sets the entries of the prisms at −2, −1 and 0 of the cells (x, y) with x from 0 to 3 and y from 0 to 3 to true, a lake full to its brim, and adds an inflow source at the cell (5, 2) and the level 0 with the inflow 5 prisms per second. In the tick 21 the timed operation probe adds soil to the prism of the cell (1, 1) at 0
- Action: 60 ticks are computed in both matches
- Expected: prisms_that_differ_after_tick_20 = 0 prisms; computed W2.py
- Expected: prisms_that_differ_after_tick_60 = 0 prisms; computed W2.py
- Expected: bodies_taken_in_tick_4 = 2 bodies; computed W2.py
- Expected: bodies_taken_in_tick_20 = 1 bodies; computed W2.py
- Expected: bodies_taken_with_every_body_in_tick_20 = 2 bodies; computed W2.py
- Expected: bodies_taken_in_tick_24 = 3 bodies; computed W2.py
- Expected: bodies_taken_in_tick_28 = 2 bodies; computed W2.py
- Expected: bodies_taken_with_every_body_in_tick_28 = 3 bodies; computed W2.py
- Expected: full_prisms_0_0_after_tick_60 = 3 prisms; computed W2.py
- Expected: entry_1_1_at_0_after_tick_60 = 0; computed W2.py
- Expected: full_prisms_1_1_after_tick_60 = 2 prisms; computed W2.py
- Expected: full_7_2_at_minus_1_after_tick_60 = 1; computed W2.py
- Expected: full_prisms_after_tick_60 = 62 prisms; computed W2.py
- Expected: full_prisms_with_every_body_after_tick_60 = 62 prisms; computed W2.py

### Case 28: a move of the same flow makes a later body due

- Rules: W-WATER.009, W-WATER.010, W-WATER.011, W-WATER.016
- Start: the water match with `map_width` 4 and `map_height` 2, and its comparison match. The column probe sets the cells (0, 0), (1, 0), (2, 0) and (3, 0) to soil from −7 to −1 and open space above −1, and the cells (1, 1), (2, 1) and (3, 1) to soil from −7 to +1 and open space above +1; the cell (0, 1) keeps soil from −7 to 0. The water probe sets the entries of the prisms of the cells (0, 0), (1, 0), (2, 0) and (3, 0) at 0 and of the prism of the cell (0, 1) at +1 to true. In the tick 5 the timed operation probe removes the prism of the cell (3, 0) at −1, in a cell that is no neighbouring cell of the cell (0, 1)
- Action: 8 ticks are computed in both matches
- Expected: full_prisms_after_tick_4 = 5 prisms; computed W2.py
- Expected: full_0_1_at_1_after_tick_4 = 1; computed W2.py
- Expected: full_3_0_at_minus_1_after_tick_8 = 1; computed W2.py
- Expected: full_0_0_at_0_after_tick_8 = 0; computed W2.py
- Expected: full_0_1_at_1_after_tick_8 = 0; computed W2.py
- Expected: full_0_0_at_1_after_tick_8 = 1; computed W2.py
- Expected: bodies_taken_in_tick_8 = 2 bodies; computed W2.py
- Expected: prisms_that_differ_after_tick_8 = 0 prisms; computed W2.py
- Expected: full_prisms_after_tick_8 = 5 prisms; computed W2.py

### Case 29: a counted inflow that reaches 1 makes its body due

- Rules: W-WATER.007, W-WATER.013, W-WATER.014, W-WATER.016, W-WATER.018
- Start: the water match with `map_width` 8 and `map_height` 1, and its comparison match. The column probe sets the cells (0, 0), (1, 0), (3, 0), (4, 0), (6, 0) and (7, 0) to soil from −7 to −1 and open space above −1. The water probe sets the entries of the prisms of the cells (0, 0), (3, 0) and (6, 0) at 0 to true and adds three inflow sources at the level 0, each with the inflow 1 prism per second: at the cell (0, 0) with the counted inflow 1 minus twice the amount per update a of that inflow (F-TICK.028), at the cell (3, 0) with a counted inflow whose raw value is 1 below that of the first, and at the cell (6, 0) with a counted inflow whose raw value is 1 above that of the first
- Action: 12 ticks are computed in the water match and 8 in the comparison match
- Expected: counted_raw_0_0_at_0_after_tick_4 = 3435973837; computed W2.py
- Expected: full_1_0_at_0_after_tick_4 = 0; computed W2.py
- Expected: changed_0_0_after_tick_4 = 0; computed W2.py
- Expected: full_1_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: full_4_0_at_0_after_tick_8 = 0; computed W2.py
- Expected: full_7_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: counted_raw_0_0_at_0_after_tick_8 = 0; computed W2.py
- Expected: counted_raw_3_0_at_0_after_tick_8 = 4294967295; computed W2.py
- Expected: counted_raw_6_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: prisms_that_differ_after_tick_8 = 0 prisms; computed W2.py
- Expected: full_4_0_at_0_after_tick_12 = 1; computed W2.py
- Expected: full_prisms_after_tick_12 = 6 prisms; computed W2.py

### Case 30: a body formed after a move of the same flow leaves out the prism that the move filled

- Rules: W-WATER.009, W-WATER.010, W-WATER.016
- Start: the water match with `map_width` 4 and `map_height` 1, and its comparison match. The column probe sets the cells (0, 0) and (2, 0) to soil from −7 to −1 and open space above −1, the cell (1, 0) to soil from −7 to −4, open space from −3 to −1, soil at 0 and at +1 and open space above +1, and the cell (3, 0) to soil from −7 to +1 and open space above +1. The water probe sets the entries of the prisms of the cells (0, 0) and (2, 0) at 0 and at +1 to true. In the tick 5 the timed operation probe removes, in this order, the prisms of the cell (1, 0) at +1 and at 0 and the prisms of the cell (3, 0) at +1 and at 0
- Action: 20 ticks are computed in both matches
- Expected: bodies_taken_in_tick_4 = 2 bodies; computed W2.py
- Expected: full_prisms_after_tick_4 = 4 prisms; computed W2.py
- Expected: full_1_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: full_0_0_at_1_after_tick_8 = 0; computed W2.py
- Expected: full_1_0_at_minus_1_after_tick_8 = 0; computed W2.py
- Expected: full_3_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: full_2_0_at_1_after_tick_8 = 0; computed W2.py
- Expected: full_2_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: bodies_taken_in_tick_8 = 2 bodies; computed W2.py
- Expected: prisms_that_differ_after_tick_8 = 0 prisms; computed W2.py
- Expected: prisms_that_differ_after_tick_20 = 0 prisms; computed W2.py
- Expected: full_prisms_after_tick_20 = 4 prisms; computed W2.py
- Expected: full_prisms_with_every_body_after_tick_20 = 4 prisms; computed W2.py

### Case 31: a move of a ground prism marks the cells of both prisms

- Rules: W-WATER.016, W-WATER.017
- Start: the water match with `map_width` 6 and `map_height` 1, and its comparison match. The column probe sets the cell (0, 0) to soil from −7 to −1 and open space above −1, and the cell (1, 0) to soil from −7 to −2, open space at −1, soil at 0 and open space above 0. The water probe sets the entry of the prism of the cell (0, 0) at 0 to true. In the tick 5 the timed operation probe moves the prism of the cell (1, 0) at 0 to the prism of the cell (5, 0) at +1, in a cell that is no neighbouring cell of the cell (1, 0) and whose neighbouring cell (4, 0) holds no water
- Action: 12 ticks are computed in both matches
- Expected: full_0_0_at_0_after_tick_4 = 1; computed W2.py
- Expected: changed_1_0_after_tick_5 = 1; computed W2.py
- Expected: changed_5_0_after_tick_5 = 1; computed W2.py
- Expected: changed_0_0_after_tick_5 = 0; computed W2.py
- Expected: changed_3_0_after_tick_5 = 0; computed W2.py
- Expected: full_0_0_at_0_after_tick_8 = 0; computed W2.py
- Expected: full_1_0_at_0_after_tick_8 = 1; computed W2.py
- Expected: bodies_taken_in_tick_8 = 1 bodies; computed W2.py
- Expected: prisms_that_differ_after_tick_8 = 0 prisms; computed W2.py
- Expected: full_1_0_at_minus_1_after_tick_12 = 1; computed W2.py
- Expected: prisms_that_differ_after_tick_12 = 0 prisms; computed W2.py
- Expected: full_prisms_after_tick_12 = 1 prisms; computed W2.py

## 10. Questions for the owner

- Q-W2-001 (written for the recommended option)
- Q-W2-002 (written for the recommended option)
- Q-W2-003 (written for the recommended option)
- Q-W2-004 (written for the recommended option)
- Q-GEN-076

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| Of several candidates at the lowest level for the water of a displaced prism, the candidate that comes first in prism order receives it | W-WATER.005 | All candidates lie at the same level and touch the same water; the water stands at the same level whichever prism receives it, and the next update moves it on by the same rules |
| The water of a displaced prism is placed in the tick in which its prism becomes a ground prism, in every tick, and not only in update ticks | W-WATER.005 | The water would wait less than one update otherwise, and it is shown in no prism in between; the prisms that the flow of the next update moves are the same in both cases |
| Displaced prisms of one tick are treated one after another in prism order | W-WATER.005 | Two displaced prisms of one tick come from earthworks of the same tick, and no player controls which of them the simulation treats first; the order decides at most where one prism of water goes, as the same earthworks one tick apart would decide it |
| Prism order is by row number, then column number, then level, in the offset coordinates in which the state holds the cells | W-WATER.015 | It decides only between candidates that the rules make equal in every value a player sees: the same level and the same receiving level, or the same level and the same distance |
| The bodies of water of one update are formed from the full prisms at the start of the flow, also a body that the flow forms after moves of the same flow, and the due bodies are taken in prism order of their first prisms; a prism that a move filled belongs to no body of that update | W-WATER.009, W-WATER.010 | The order decides only which of two bodies that touch the same dry prism fills it in one update; the other body moves its water in the next update, and the water of both comes to rest at the same levels. A move of one body fills a prism that was dry at the start and empties a prism of that body, so the prisms of every other body are the same whether the bodies are formed together at the start or one after another with the filled prisms left out |
| Of several receiver prisms with the same receiving level and the same level, the prism that comes first in prism order comes first | W-WATER.011 | The receiver prisms lie at the same level and touch the same body, and each receives at most one prism in one update; the body reaches the same levels in both orders |
| Of several donor prisms at the same level and the same distance, the prism that comes first in prism order gives first, whatever prism a program starts from when it finds the body | W-WATER.013 | The donor prisms lie at the same level of the same body; which of them becomes dry first changes the surface of the water by no level. An order that followed the search of the body would make the water depend on where the search starts; the measurement `docs/measurements/hex-speed-gaps.md`, scenario 3, found that such an order gives other water when only changed bodies are formed again |
| The inflow sources of one body give their donor places in ascending order of their keys, and the inflow sources are counted and fill their source prisms in the same order | W-WATER.007, W-WATER.008, W-WATER.013 | The order changes only which counted inflow is lowered first; the same count of prisms enters the same body, and no player sees a counted inflow |
| An inflow below 0 enters the count as 0 and removes no water | W-WATER.007 | §7.1 names springs and streams only as sources that add water, so no map sets an inflow below 0; the rule states only what the simulation does with such a value |
| The work of the flow is not divided into jobs | W-WATER.009 | Jobs change how fast a tick is computed, not what it computes; the measurement of Phase 4 (§20) checks the time |
| An update takes only the bodies of water that are due, and forms only those, each from the full prisms at the start of the flow: a body with a prism in a changed cell or in a neighbouring cell of a changed cell, where a changed cell is a cell in which an entry of `water.full` or a material changed since the start of the last flow, a cell of the source prism of an inflow source whose counted inflow crossed 1 or that was added or removed, or a cell in which a move of the same flow, made earlier in that flow, changed an entry | W-WATER.009, W-WATER.010, W-WATER.016, W-WATER.017, W-WATER.018, W-WATER.019 | The water and the counted inflows are the same, after every tick, as when every body is formed and taken in every update. Proof sketch: (a) a body makes a move only if its first pair makes one (W-WATER.014), and the first pair depends only on the entries and materials of the prisms of the body, of their face neighbours and of the prisms directly below those, and on which inflow sources of the body have a counted inflow of 1 or more; all these prisms lie in the cells of the body and their neighbouring cells. (b) Take a body B that is not due when the flow passes its first prism. None of these prisms changed from the start of the previous flow up to that moment, and no inflow source of B was added or removed and no counted inflow of B rose from below 1 to 1 or more, because W-WATER.018 would have marked its cell. A counted inflow of 1 or more falls below 1 only by a move of B or by a rule of another rule file that W-WATER.018 obliges to mark the cell: W-WATER.007 adds an amount of 0 or more to at least 1, and W-WATER.008 acts only on a dry source prism, which belongs to no body. At the start of the flow no face neighbour of B is full, or it would belong to B, and this held at the start of the previous flow too, so B was a body of the previous flow with the same prisms. It made no move then, because a move changes a receiver prism, which lies in a cell of B or in a neighbouring cell. Its first pair now reads the same values, so B makes no move now either, also when every body is taken. (c) A body that makes no move changes no state value, so leaving it out changes nothing that a later body reads. (d) Of the bodies whose first prisms come after that of the body taken last, the flow takes the first one that is due; the bodies whose first prisms lie between are not due at that moment, and no move happens between, so the flow takes the same bodies in the same order as a flow that reaches every body in prism order of first prisms and takes each one that is due when it reaches it. (e) A body that the flow forms after moves of the same flow, from the full prisms at the start of the flow, is the body that forming every body at the start gives (W-WATER.010); a body formed from the full prisms of that later moment can hold a prism that a move filled and so join two bodies, which gives other water (case 30). By induction over the updates, and over the bodies of one flow in their order, both methods make the same moves; in the first update every cell is changed (W-WATER.002). The proof rests on three facts outside the moves of this file: every rule of every rule file that changes an entry of `water.full` or a material marks its cell (W-WATER.017); every rule of another rule file that makes a change of part (b) of W-WATER.018 marks the cell of the source prism; and a rewind restores `water.changed` together with the water (row below). The marking by cells, with the neighbouring cells, covers the prism directly below a receiver prism, which lies outside the face neighbours of the body; cases 27 to 31 compare both methods |
| A flag `water.changed` is kept for each cell, and not for each prism, and it is part of the reversible state | W-WATER.002, W-WATER.017, W-WATER.018, W-WATER.019 | The flags change no water (row above); a rewind restores them with the water, so a replay takes the same bodies and gives the same snapshots |

## 12. Change history

- Version 1, 2026-12-11: first version, task `PP3-03a`.
- Version 2, 2026-12-12: rewritten for hexagonal cells, task `HX-09` step a: "cube" becomes "prism"; W-WATER.004 states the neighbouring cells in offset coordinates; W-WATER.009 and W-WATER.010 form the bodies from the full prisms at the start of the flow; ties in prism order (W-WATER.015, new); only due bodies are taken (W-WATER.016 to W-WATER.019, new; state value `water.changed`); cases 25 to 29 added, case 1 extended.
- Version 3, 2026-12-12: corrected after the review `docs/tasks/HX-09-review.md`, task `HX-09` step d; status reviewed. W-WATER.009, W-WATER.010 and W-WATER.016 form only due bodies, each from the full prisms at the start of the flow, and take them in prism order of their first prisms; W-WATER.012 and W-WATER.013 name the distance of a prism of a body; W-WATER.018 also obliges rules of other rule files that add or remove an inflow source or move a counted inflow across 1; the row of `water.changed` and the proof of section 11 corrected; the timed operation probe also applies moves; cases 30 and 31 added.
- Version 4, 2026-12-12: task `HX-14` (exclusive): section 8 lists the three interactions of W-WATER.017 with `W1-terrain.md`: a removal (W-TERRAIN.012), an addition of soil (W-TERRAIN.013) and a move (W-TERRAIN.014) that change the material of a prism set `water.changed` of its cell; `W1-terrain.md` version 5 mirrors them. No rule and no case changed; the status stays "reviewed".
