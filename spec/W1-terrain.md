# W1 Terrain

## 1. Header

- Systems: `W-TERRAIN`
- GDD sections: §3.1, §3.2, §3.4, §6.2, §8.5
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, W2-water.md
- Status: reviewed
- Version: 6

## 2. Function

The terrain is the ground of the match: a map of hexagonal cells in straight rows, each cell a column of 15 levels from −7 to +7, and in each column one prism at each level. Every cell has 6 neighbouring cells with which it shares a side, and a radius in cells is measured as the straight distance between the centres of two cells. A prism is soil, stone, metal ore, time crystal or open space, and a prism of a destroyed structure's rubble records the stone and metal of that structure. The terrain elevation of a cell, the level of its highest prism of ground, is what a player sees as the height of the ground there; the height of a tower, a wall or a glider is not part of it. Each cell also holds its fertility, its timber stock and its surface condition. Digging, mining, filling, slides and collapses change the terrain only by removing a prism, adding a prism of soil or moving a prism, so the stone, metal ore and time crystal of the map never grow, and a deposit is a group of prisms whose count grows with its depth below level 0.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §3.1 | The terrain system has 15 discrete levels: | W-TERRAIN.001, W-TERRAIN.002 |
| §3.1 | Zero represents the nominal ground surface. | W-TERRAIN.001, W-TERRAIN.003, W-TERRAIN.006 |
| §3.1 | Positive levels represent terrain above the nominal ground surface. | W-TERRAIN.001 |
| §3.1 | Negative levels represent terrain below it, including excavated areas, | W-TERRAIN.001 |
| §3.1 | Terrain elevation and building height are separate properties. | W-TERRAIN.009 |
| §3.1 | For example, a tower can stand on terrain at | Explanation: an example of W-TERRAIN.009; the height of a tower is stated by `S2-towers.md` |
| §3.1 | A tunnel can exist at elevation -3 beneath terrain | Explanation: an example of W-TERRAIN.009, by which a cell with an open prism at level −3 below its surface prism at +1 has the terrain elevation +1; case 10 computes it |
| §3.1 | Terrain elevation is bounded to −7 through +7. | Question: Q-W1-004 (§6.2 lets every prism of ground be removed, which leaves a cell without a ground prism and with a terrain elevation below −7; W-TERRAIN.009 is written for the recommended option, and W-TERRAIN.007 keeps every prism within the levels) |
| §3.1 | Structures, the units on them, and gliders occupy heights | Other file: `S2-towers.md` states the height of a tower, which has no maximum; the rule files of walls and of gliders state the height of a wall and the altitude of a glider |
| §3.2 | The simulation divides the world into cells: hexagonal columns of | W-TERRAIN.005, W-TERRAIN.007, W-TERRAIN.019 |
| §3.2 | The hexagons stand with a corner up and a | W-TERRAIN.020, W-TERRAIN.021 |
| §3.2 | The rows are numbered from 0, and every odd | W-TERRAIN.005, W-TERRAIN.020 |
| §3.2 | Each cell shares a side with 6 neighbouring cells, and | W-TERRAIN.021, W-TERRAIN.022 |
| §3.2 | In this document a cell next to another cell, or | W-TERRAIN.021 |
| §3.2 | The cells form straight lines in 3 directions: along the | Explanation: a consequence of W-TERRAIN.021: the east and the west neighbouring positions keep the row, and the two other pairs of opposite positions keep the slanted directions; the rule files of routes and of sight state their lines |
| §3.2 | A cell's width is the distance between the centres of | W-TERRAIN.020, W-TERRAIN.022 |
| §3.2 | A radius or a range in cells is the straight | W-TERRAIN.022, W-TERRAIN.023 |
| §3.2 | The volume of one cell at one level is a | W-TERRAIN.007, W-TERRAIN.019 |
| §3.2 | A prism touches 8 others across a face: the prisms | Other file: `W2-water.md` states the face neighbours of a prism, W-WATER.004 |
| §3.2 | A level is not as tall as a cell is | Other file: `V2-terrain-water-drawing.md` states the height at which a level is drawn; no rule of the simulation reads it |
| §3.2 | A level is about 1.4 m tall, the height of | Explanation: gives sizes in metres as an example; no rule reads a metre |
| §3.2 | A slope of 1 level per cell, which piles and | Explanation: a consequence of the height of a level for the angle at which a slope is drawn |
| §3.2 | The simulation counts whole cells and whole levels; the ratio | W-TERRAIN.001, W-TERRAIN.005, W-TERRAIN.022 |
| §3.2 | The map's width in cells along a row and its | W-TERRAIN.004 |
| §3.2 | A unit crosses a map at 2 cells/s (§10.5), so | Other file: `U2-movement.md` states the time that a unit needs to cross a map |
| §3.2 | A map of 200 rows also takes 100 s to | Other file: `U2-movement.md` states the steps of a unit across rows |
| §3.2 | The smallest map is 128 cells along a row and | Other file: `F3-parameters-match-setup.md` states the smallest width and height of a map, F-SETUP.005 |
| §3.2 | The largest map is 512 cells along a row and | Other file: `F3-parameters-match-setup.md` states the largest width and height of a map, F-SETUP.005 |
| §3.2 | The map generator offers two kinds of map. | Other file: `F3-parameters-match-setup.md` states the kind of map as a setup value, F-SETUP.001 and F-SETUP.010 |
| §3.2 | On a symmetric map, every player's share of the map | Other file: `W7-map-generation.md` states the symmetric map |
| §3.2 | The shares are made equal by a half turn about | Question: Q-W1-006 and Q-W1-007 (the sentence does not say which of its ways a symmetric map for 2 players takes, and only the mirror across the middle column shortens the odd rows; it names symmetric maps for 2 and for 4 players only; W-TERRAIN.024 is written for the recommended options; `W7-map-generation.md` states how the generator makes the shares equal) |
| §3.2 | For the mirror across the middle column, every odd row | W-TERRAIN.004, W-TERRAIN.005, W-TERRAIN.024 |
| §3.2 | The mirror across the middle column allows every height. | Explanation: a consequence of W-TERRAIN.005 with shorter odd rows: the mirror maps each row onto itself, whatever the count of rows |
| §3.2 | The half turn and the mirror across the middle row | Other file: `F3-parameters-match-setup.md` states the heights that match setup accepts for each kind of map and count of players (`Q-GEN-077`); W-TERRAIN.004 takes the height that match setup accepted |
| §3.2 | With full rows, a half turn needs an even number | Other file: `F3-parameters-match-setup.md` states the heights that match setup accepts (`Q-GEN-077`) |
| §3.2 | With the shorter odd rows, a half turn and a | Other file: `F3-parameters-match-setup.md` states the heights that match setup accepts (`Q-GEN-077`) |
| §3.2 | A map for 4 players needs both mirrors and therefore | W-TERRAIN.024 |
| §3.2 | On a balanced map, the shares differ in shape, but | Other file: `W7-map-generation.md` states the balanced map |
| §3.2 | A player's share is the cells whose centres lie closer | Other file: `W7-map-generation.md` states the share of a player |
| §3.2 | The generator places the stone that sets the population target | Other file: `W7-map-generation.md` states where the generator places stone |
| §3.2 | Every generated map has a number. | Other file: `F3-parameters-match-setup.md` states the map number, F-SETUP.001 and F-SETUP.010 |
| §3.2 | The players see it and can enter it at | Other file: `F3-parameters-match-setup.md` states the map number as a setup value, F-SETUP.001 |
| §3.2 | The generator makes the same map again from that | Other file: `F3-parameters-match-setup.md` states the five setup values from which the map is made, F-SETUP.010; W-TERRAIN.004, W-TERRAIN.005 and W-TERRAIN.024 read four of them and nothing else |
| §3.2 | Each cell holds, for each level: | W-TERRAIN.007 |
| §3.2 | Material: soil, stone, metal ore, time crystal, or open space | W-TERRAIN.008 |
| §3.2 | For a prism that is rubble: the stone and | W-TERRAIN.010, W-TERRAIN.011 |
| §3.2 | Water: full or dry (§7.1). | Other file: `W2-water.md` states the water of a prism |
| §3.2 | Occupancy by a building, wall, or tunnel. | Other file: `S1-buildings.md` states the occupancy of a prism |
| §3.2 | Each player's map state: black, fog, or visible (§10.6). | Other file: `U5-sight-fog.md` states the map state of each player |
| §3.2 | Each surface cell also holds its fertility (§8.2), timber stock | W-TERRAIN.006, W-TERRAIN.016 |
| §3.2 | A surface cell full of water is a channel cell | Other file: `W3-channels.md` states the channel cell |
| §3.2 | Structural support is not stored either: it follows from the | Other file: `W6-structural-support.md` states that support is computed from the prisms of each column and not stored |
| §3.2 | Movement speed follows from slope (§10.5), mud, and water (§7.3), | Other file: `U2-movement.md` states the movement speed on a cell |
| §3.2 | Godot draws the terrain smoothed. | Other file: `V2-terrain-water-drawing.md` states how the terrain is drawn |
| §3.2 | The simulation stays discrete and deterministic (§19.4). | Other file: `F1-numbers-time-jobs.md` states that the simulation holds whole numbers and fixed-point numbers only (F-FIX.001) and that two runs agree in every bit (F-TICK.031) |
| §3.4 | Terrain elevation must not be confused with structure height. | W-TERRAIN.009 |
| §3.4 | A tower's height is measured from its foundation. | Other file: `S2-towers.md` states the height of a tower |
| §3.4 | A wall has its own geometry and height. | Other file: `S3-walls.md` states the geometry and the height of a wall |
| §3.4 | A glider has an airborne altitude. | Other file: `G1-gliders-anti-air.md` states the altitude of a glider |
| §3.4 | These are related to the terrain coordinate system but | W-TERRAIN.009 |
| §3.4 | This distinction is important for: | Explanation: introduces the list that follows; each item names a system that reads the terrain elevation of W-TERRAIN.009 beside a height of its own |
| §3.4 | Tower scaling. | Other file: `S2-towers.md` states the height of a tower from its foundation |
| §3.4 | Wall clearance. | Other file: `G1-gliders-anti-air.md` states when a glider clears a wall |
| §3.4 | Glider flight. | Other file: `G1-gliders-anti-air.md` states the altitude of a glider above the ground |
| §3.4 | Anti-air combat. | Other file: `G1-gliders-anti-air.md` states the range of anti-air fire toward the ground below a glider |
| §3.4 | Water flow. | Other file: `W2-water.md` states how water flows over the prisms of the terrain |
| §3.4 | Structural support. | Other file: `W6-structural-support.md` states the support of a structure by the prisms below it |
| §3.4 | Building placement. | Other file: `S1-buildings.md` states the flat terrain that a building needs |
| §6.2 | Excavation means digging and mining together: removing any prism | W-TERRAIN.012 |
| §6.2 | Workers dig soil: ordinary ground, farmland, and rubble of | W-TERRAIN.008 |
| §6.2 | Dug soil stays soil wherever it is put. | W-TERRAIN.013, W-TERRAIN.014 |
| §6.2 | Stone, metal ore, and time crystals cannot be dug. | Other file: `X1-digging-tunnels.md` states which prisms a worker digs |
| §6.2 | A worker removes a prism of them only by | Other file: `X1-digging-tunnels.md` states mining and its time, which removes a prism by W-TERRAIN.012 |
| §6.2 | A mined prism becomes the resource, and its place | W-TERRAIN.012 |
| §6.2 | The time to dig a prism of soil and to | Other file: `X1-digging-tunnels.md` states the times of digging and of mining |
| §6.2 | A prism is the volume of one cell at one | W-TERRAIN.007 |
| §6.2 | A worker carries one load at a time: one prism | Other file: `U3-workers-unit-behaviour.md` states that a worker carries one load per trip |
| §6.2 | A mined prism yields one load (§8.5), and food and | Other file: `U3-workers-unit-behaviour.md` states the load of a worker |
| §6.2 | The size of a load in resource units is open | Other file: `U3-workers-unit-behaviour.md` states the size of a load |
| §6.2 | Carrying, at 2 cells/s, moves N/L loads per second | Explanation: a consequence of the movement speed and of one load per trip, which `U2-movement.md` and `U3-workers-unit-behaviour.md` state |
| §6.2 | Removing a prism that has ground above it, by | Other file: `X1-digging-tunnels.md` states the shoring timber of a removal |
| §6.2 | The timber shores the space, so the sides and | Other file: `W4-soil.md` states that nothing under shored space slides |
| §6.2 | Removing a prism with open sky above it costs | Other file: `X1-digging-tunnels.md` states the shoring timber of a removal |
| §6.2 | Consequence: tunnels run through soil. | Explanation: a consequence of the rules of digging and mining in `X1-digging-tunnels.md` |
| §6.2 | A route blocked by stone, ore, or crystal is | Explanation: a consequence of the rules of digging and mining in `X1-digging-tunnels.md` |
| §6.2 | Geology is hidden until a tunnel reaches it (§18.5), | Other file: `U5-sight-fog.md` states when the geology of a prism becomes known |
| §8.5 | Stone is obtained from finite deposits. | W-TERRAIN.012, W-TERRAIN.013, W-TERRAIN.014, W-TERRAIN.017 |
| §8.5 | The quarry extracts, cuts, dresses, and stores stone, up | Other file: `E4-mining-recycling.md` states the quarry |
| §8.5 | Mines extract metal ore (§8.6). | Other file: `E4-mining-recycling.md` states the mine |
| §8.5 | Deposits have finite quantities. | W-TERRAIN.012, W-TERRAIN.013, W-TERRAIN.014 |
| §8.5 | Every stone outcropping and every metal outcropping sits on | Other file: `W7-map-generation.md` states where lodes and pockets lie |
| §8.5 | A deposit is a group of prisms, and every | W-TERRAIN.017 |
| §8.5 | Deposits are small at the surface and grow geometrically | W-TERRAIN.003, W-TERRAIN.017 |
| §8.5 | \(S_0=10\) prisms, so a deposit at −7 is 1,280 | W-TERRAIN.017, W-TERRAIN.018 |
| §8.5 | Consequence: deep mining pays, at the cost of excavation, | Explanation: a consequence of W-TERRAIN.017 and of the costs of digging, shoring and flooding in other files |
| §8.5 | Stone can be recovered through recycling, but not without | Other file: `E4-mining-recycling.md` states recycling |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `terrain.map_width` | whole number (F-FIX.001), one for the match: the count of cells of a row with an even row number | cells | param:map.size.side_min to param:map.size.side_max | set by W-TERRAIN.004 | reversible |
| `terrain.map_height` | whole number (F-FIX.001), one for the match: the count of rows | none | param:map.size.side_min to param:map.size.side_max | set by W-TERRAIN.004 | reversible |
| `terrain.short_odd_rows` | true or false, one for the match: true if every row with an odd row number holds one cell fewer than a row with an even row number | none | true or false | set by W-TERRAIN.024 | reversible |
| `terrain.material` | list of param:terrain.level.count materials, each one of: soil, stone, metal ore, time crystal, open space; the entry at the position i, counted from 0, is the material of the prism at the level param:terrain.level.min plus i (W-TERRAIN.007); one for each cell | none | each entry soil, stone, metal ore, time crystal or open space | set by W-TERRAIN.005 | reversible |
| `terrain.rubble` | ordered map (F-STATE.007) from a level, a whole number (F-FIX.001), to a record of two fixed-point numbers (F-FIX.002), the stone and the metal; one for each cell | stone and metal | keys param:terrain.level.min to param:terrain.level.max; each number 0 or more | set by W-TERRAIN.005 | reversible |
| `terrain.fertility` | fixed-point number (F-FIX.002), one for each cell | none | 0 or more | set by W-TERRAIN.005 | reversible |
| `terrain.timber` | fixed-point number (F-FIX.002), one for each cell: the timber stock of the cell | timber | 0 or more | set by W-TERRAIN.005 | reversible |
| `terrain.surface_condition` | one of: ordinary, farmland, mud; one for each cell | none | ordinary, farmland or mud | set by W-TERRAIN.005 | reversible |

## 5. Rules

### W-TERRAIN.001

The levels of the terrain are the whole numbers (F-FIX.001) from param:terrain.level.min to param:terrain.level.max. Their count, param:terrain.level.count, is param:terrain.level.max minus param:terrain.level.min, plus 1 (F-PARAM.003). Level z plus 1 lies directly above level z. Level 0 is the nominal ground surface: a level above 0 lies above it, and a level below 0 lies below it. The simulation counts levels as whole numbers only.

Origin: GDD §3.1

### W-TERRAIN.002

The build fails and produces no program if one of these holds. (a) The decimal text of param:terrain.level.min or of param:terrain.level.max holds a decimal point, so that the build does not read it as a whole number (F-FIX.021). (b) param:terrain.level.min is above 0. (c) param:terrain.level.max is below 0.

Origin: GDD §3.1

### W-TERRAIN.003

The depth of the level z is the whole number 0 minus z if z is below 0, and 0 if z is 0 or above 0. The depth is computed when a rule reads it and is no state value.

Origin: GDD §3.1, §8.5
Question: Q-W1-001

### W-TERRAIN.004

Match setup evaluates this rule in act (h) of F-SETUP.002. The rule sets `terrain.map_width` to the setup value `map_width` and `terrain.map_height` to the setup value `map_height`. `terrain.map_width` is the count of cells of a row with an even row number, and `terrain.map_height` is the count of rows.

Origin: GDD §3.2
Question: Q-GEN-081

### W-TERRAIN.005

Match setup evaluates this rule in act (h) of F-SETUP.002, as a follower of W-TERRAIN.024 (F-TICK.023). The rule creates the cells of the map. The rows are the row numbers from 0 to `terrain.map_height` minus 1. A row holds one cell for each column number from 0 to `terrain.map_width` minus 1, with one exception: if `terrain.short_odd_rows` is true, a row with an odd row number holds no cell with the column number `terrain.map_width` minus 1. The rule creates the cells in ascending order of the row number and, within one row, in ascending order of the column number (F-STATE.009). For each cell it adds the state entries of `terrain.material`, `terrain.rubble`, `terrain.fertility`, `terrain.timber` and `terrain.surface_condition` (F-SNAP.001) to the reversible state, with the values of W-TERRAIN.006.

Origin: GDD §3.2
Question: Q-GEN-081

### W-TERRAIN.006

A cell that W-TERRAIN.005 creates receives these values. (a) `terrain.material`: soil at every level from param:terrain.level.min to 0, and open space at every level above 0. (b) `terrain.rubble`: the empty ordered map. (c) `terrain.fertility`: 1. (d) `terrain.timber`: 0. (e) `terrain.surface_condition`: ordinary.

Origin: GDD §3.1, §3.2, §8.2

### W-TERRAIN.007

A prism is the volume of one cell at one level. Each cell holds exactly one prism at each level, and no prism above param:terrain.level.max or below param:terrain.level.min. The material of the prism of a cell at the level z is the entry of `terrain.material` of that cell at the position z minus param:terrain.level.min, counted from 0. A rule that changes the material of a prism changes that entry and no other.

Origin: GDD §3.1, §3.2

### W-TERRAIN.008

The material of a prism is one of five: soil, stone, metal ore, time crystal and open space. A prism whose material is open space is an open prism; every other prism is a ground prism. Ordinary ground, farmland and rubble of soil are prisms of soil: neither the surface condition of a cell nor the record of a rubble prism changes the material of a prism.

Origin: GDD §3.2, §6.2

### W-TERRAIN.009

The surface prism of a cell is the ground prism of that cell with the highest level. The terrain elevation of a cell is the level of its surface prism, and the terrain elevation of a cell without a ground prism is param:terrain.level.min minus 1. The terrain elevation depends on `terrain.material` of the cell alone and on no value of a structure, a unit or a glider; it is computed when a rule reads it and is no state value.

Origin: GDD §3.1, §3.4
Question: Q-W1-004

### W-TERRAIN.010

A ground prism is a rubble prism if `terrain.rubble` of its cell holds an entry whose key is the level of the prism. The value of that entry is the record of the rubble prism: the stone and the metal that the prism records. An entry whose key is the level of an open prism makes no prism a rubble prism and is the record of no prism. The record of a prism does not change its material, and the prisms above a rubble prism do not change its record.

Origin: GDD §3.2, §6.3
Question: Q-W1-005

### W-TERRAIN.011

When a rule gives a ground prism a record of the stone s and the metal m, two fixed-point numbers (F-FIX.002), a value of s or of m below 0 is first replaced by 0. If the prism is a rubble prism, the stone of its record becomes the sum of that stone and s, and the metal of its record becomes the sum of that metal and m (F-FIX.003). If the prism is no rubble prism, `terrain.rubble` of its cell receives an entry with the level of the prism as its key and the record of the stone s and the metal m. A record that a rule gives to an open prism is not kept, and no state value changes; W-TERRAIN.019 states a record for a cell outside the map or a level outside the levels. A record is evaluated as a part of the rule that gives it, in the step of the tick of that rule.

Origin: GDD §3.2, §6.3

### W-TERRAIN.012

A removal of a ground prism removes the entry of the prism from `terrain.rubble` of its cell if the prism is a rubble prism, and then sets the material of the prism to open space. Every ground prism can be removed, whatever its level, its material and the prisms above it. A removal is evaluated as a part of the rule that applies it, in the step of the tick of that rule. A removal of an open prism changes no state value; W-TERRAIN.019 states a removal for a cell outside the map or a level outside the levels.

Origin: GDD §6.2, §6.3
Question: Q-W1-004

### W-TERRAIN.013

An addition of soil to an open prism removes from `terrain.rubble` of its cell the entry whose key is the level of the prism, if the cell holds one, and then sets the material of the prism to soil. An addition of soil is evaluated as a part of the rule that applies it, in the step of the tick of that rule. An addition of soil to a ground prism changes no state value; W-TERRAIN.019 states an addition of soil for a cell outside the map or a level outside the levels.

Origin: GDD §6.2
Question: Q-W1-005

### W-TERRAIN.014

A move of a ground prism A to an open prism B makes three changes in this order. (a) If `terrain.rubble` of the cell of B holds an entry whose key is the level of B, that entry is removed. (b) If A is a rubble prism, its entry is removed from `terrain.rubble` of its cell, and `terrain.rubble` of the cell of B receives an entry with the level of B as its key and the record of A. (c) The material of B is set to the material of A, and then the material of A to open space. A move is evaluated as a part of the rule that applies it, in the step of the tick of that rule. A move from an open prism, and a move to a ground prism, change no state value; W-TERRAIN.019 states a move for a cell outside the map or a level outside the levels.

Origin: GDD §6.3, §6.5
Question: Q-W1-003
Question: Q-W1-005

### W-TERRAIN.016

When a removal, an addition of soil or a move changes the terrain elevation of a cell, the same removal, addition or move then sets `terrain.timber` of that cell to 0 and `terrain.surface_condition` of that cell to ordinary; `terrain.fertility` of the cell keeps its value. The terrain elevation before and after is read by W-TERRAIN.009, before and after the change of `terrain.material`. A move that changes the terrain elevation of two cells does so for each of the two.

Origin: GDD §3.2, §7.5, §8.2
Question: Q-W1-002

### W-TERRAIN.017

The deposit size at the level z is the count of prisms of one deposit at the level z: param:deposit.size.surface_amount multiplied by param:deposit.size.depth_factor to the power of the depth of the level z (W-TERRAIN.003); a power with the exponent 0 is 1. The power and the product are exact: they are formed from the exact values of the decimal texts of the two parameters, without rounding and without limiting (F-FIX.018). The exact product is then rounded down to a whole number (F-FIX.007), and a whole number above the largest whole number is replaced by the largest whole number. The terrain holds a deposit as its prisms alone and stores no count and no amount of a deposit.

Origin: GDD §8.5
Question: Q-W1-001

### W-TERRAIN.018

The build fails and produces no program if param:deposit.size.surface_amount is below 0 or param:deposit.size.depth_factor is below 0.

Origin: GDD §8.5

### W-TERRAIN.019

A cell outside the map is a pair of a column number and a row number, two whole numbers (F-FIX.001), for which W-TERRAIN.005 creates no cell: a pair whose row number is below 0 or not below `terrain.map_height`, a pair whose column number is below 0 or not below `terrain.map_width`, and, if `terrain.short_odd_rows` is true, a pair whose row number is odd and whose column number is `terrain.map_width` minus 1. Such a cell has no prism and no terrain elevation (W-TERRAIN.009), and no cell has a prism at a level below param:terrain.level.min or above param:terrain.level.max (W-TERRAIN.007). A removal (W-TERRAIN.012), an addition of soil (W-TERRAIN.013) or a record (W-TERRAIN.011) for a cell outside the map or for such a level changes no state value, and a move (W-TERRAIN.014) changes no state value if the cell or the level of one of its two prisms is such a cell or such a level. This rule is evaluated as a part of the rule that applies the removal, the addition of soil, the record or the move, in the step of the tick of that rule.

Origin: GDD §3.1, §3.2
Question: Q-GEN-081

### W-TERRAIN.020

The axial coordinates of the cell with the column number x and the row number y are the two whole numbers q and r (F-FIX.001): r is y, and q is x minus the whole quotient of y and two (F-FIX.008). The coordinate range is the set of pairs of a column number and a row number each of which is 0 minus param:map.size.side_max or above and param:map.size.side_max or below, the parameter read as a whole number (F-FIX.021); it holds every cell of a map (F-SETUP.005) and every neighbouring position of such a cell (W-TERRAIN.021), a cell outside the map (W-TERRAIN.019) included. The axial coordinates are defined for every pair of the coordinate range, and their values are exact (F-FIX.018). A rule reads them for no pair outside the coordinate range. With them, every row with an odd row number lies half a cell width to the right of the rows with an even row number: the centre of a cell lies q plus one half of r cell widths to the right of the centre of the cell (0, 0) along the rows, and r rows below it. The axial coordinates are computed when a rule reads them and are no state value.

Origin: GDD §3.2; docs/decisions/2026-12-12-hex-switch.md

### W-TERRAIN.021

The neighbouring positions of the cell with the column number x and the row number y, a pair of the coordinate range of W-TERRAIN.020, are six pairs of a column number and a row number, in this order: east, west, upper right, upper left, lower right, lower left. In axial coordinates (W-TERRAIN.020) they differ from the cell by (+1, 0), (−1, 0), (+1, −1), (0, −1), (0, +1) and (−1, +1) in (q, r). In column numbers and row numbers: east is (x plus 1, y) and west is (x minus 1, y); if y is even, upper right is (x, y minus 1), upper left (x minus 1, y minus 1), lower right (x, y plus 1) and lower left (x minus 1, y plus 1); if y is odd, upper right is (x plus 1, y minus 1), upper left (x, y minus 1), lower right (x plus 1, y plus 1) and lower left (x, y plus 1). The neighbouring cells of a cell are those of its neighbouring positions that are cells of the map, in the same order; a neighbouring position that is a cell outside the map (W-TERRAIN.019) is no neighbouring cell. A cell shares a side with each of its neighbouring cells and with no other cell of the map. The column numbers and the row numbers of the neighbouring positions are formed exactly (F-FIX.018). The neighbouring positions and the neighbouring cells are computed when a rule reads them and are no state value.

Origin: GDD §3.2; docs/decisions/2026-12-12-hex-switch.md

### W-TERRAIN.022

The squared centre distance of a cell A and a cell B is the whole number dq multiplied by dq, plus dq multiplied by dr, plus dr multiplied by dr, where dq is the axial coordinate q of B minus that of A, and dr is the axial coordinate r of B minus that of A (W-TERRAIN.020). Its values are exact (F-FIX.018): no difference, product or sum of the formula is limited. It is the square of the straight distance between the centres of the two cells, measured in cell widths: the six neighbouring positions of a cell (W-TERRAIN.021) have the squared centre distance 1 from it. It is defined for every two pairs of the coordinate range of W-TERRAIN.020, cells outside the map included, and it is computed when a rule reads it and is no state value.

Origin: GDD §3.2
Question: Q-GEN-073

### W-TERRAIN.023

A cell B lies within the radius R of a cell A, for two pairs A and B of the coordinate range of W-TERRAIN.020 and a radius R in cells that is a whole number or a fixed-point number (F-FIX.001, F-FIX.002), if R is 0 or above 0 and the squared centre distance of A and B (W-TERRAIN.022) is at most the exact value of R multiplied by R. That product is formed exactly from the value of R and is neither rounded (F-FIX.005 does not apply) nor limited. The comparison is made between the two exact values: neither the squared centre distance nor a whole number R is converted to a fixed-point number (F-FIX.002 and F-FIX.020 do not apply). For a radius below 0, no cell lies within it. A cell B whose squared centre distance from A is above the product does not lie within the radius R of A.

Origin: GDD §3.2; docs/decisions/2026-12-12-hex-switch.md
Question: Q-GEN-073

### W-TERRAIN.024

Match setup evaluates this rule in act (h) of F-SETUP.002, as a follower of W-TERRAIN.004 (F-TICK.023). The rule sets `terrain.short_odd_rows` to true if `setup.map_kind` (F-SETUP.010) is symmetric and `setup.player_count` (F-SETUP.006) is not two, and to false otherwise. A symmetric map for two players is made by the half turn around the centre of the map and keeps full rows (Q-W1-006); a symmetric map for four players is made by both mirrors and has the shorter odd rows. §3.2 names a symmetric map for no other count of players, and match setup accepts a symmetric map for two and for four players only (Q-W1-007); `F3-parameters-match-setup.md` states that rejection. So in a match the rule sets true exactly for a symmetric map for four players.

Origin: GDD §3.2
Question: Q-W1-007
Question: Q-GEN-081

## 6. Parameters

- param:terrain.level.min
- param:terrain.level.max
- param:terrain.level.count
- param:deposit.size.surface_amount
- param:deposit.size.depth_factor
- param:map.size.side_max

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| W-TERRAIN.004 | is read by | F-JOBS.001 | `terrain.map_width` |
| W-TERRAIN.004 | is read by | F-JOBS.001 | `terrain.map_height` |
| W-TERRAIN.024 | is read by | F-JOBS.001 | `terrain.short_odd_rows` |
| W-TERRAIN.024 | reads | F-SETUP.010 | `setup.map_kind` |
| W-TERRAIN.024 | reads | F-SETUP.006 | `setup.player_count` |
| W-TERRAIN.012 | changes | W-WATER.017 | `water.changed` |
| W-TERRAIN.013 | changes | W-WATER.017 | `water.changed` |
| W-TERRAIN.014 | changes | W-WATER.017 | `water.changed` |
| W-TERRAIN.005 | is read by | U-MOVE.012 | `terrain.surface_condition` |
| W-TERRAIN.009 | is read by | U-MOVE.002 | `terrain.material` |
| W-TERRAIN.009 | is read by | U-MOVE.021 | `terrain.material` |
| W-TERRAIN.019 | is read by | U-MOVE.002 | `terrain.map_width` |
| W-TERRAIN.019 | is read by | U-MOVE.002 | `terrain.map_height` |
| W-TERRAIN.019 | is read by | U-MOVE.002 | `terrain.short_odd_rows` |
| W-TERRAIN.019 | is read by | U-MOVE.016 | `terrain.map_width` |
| W-TERRAIN.019 | is read by | U-MOVE.016 | `terrain.map_height` |
| W-TERRAIN.019 | is read by | U-MOVE.016 | `terrain.short_odd_rows` |

## 9. Tests

A probe, a test parameter file, a test build and a raw value in a name are those that section 9 of `F1-numbers-time-jobs.md` and section 9 of `F2-state-snapshots.md` define. The setup test parameter file, the base setup and the computer setup are those that section 9 of `F3-parameters-match-setup.md` defines.

**The terrain test parameter file.** It is the setup test parameter file in which `map.size.side_min` is 1 cell. The number 1 is a starting value of the cases; it lets a case start a match on a map of a few cells. `map.size.side_max` keeps the 256 cells of the setup test parameter file, so the coordinate range of W-TERRAIN.020 is, in a terrain build, the pairs whose column number and row number each lie from −256 to 256.

**The terrain build.** A terrain build is a test build that holds the rules of `F1-numbers-time-jobs.md`, of `F2-state-snapshots.md`, of `F3-parameters-match-setup.md` and of this file, the probes of its case, and no rule of another rule file. It is built with the terrain test parameter file, with the further values that the case states. No rule of `W7-map-generation.md` is part of it, so every cell holds the values of W-TERRAIN.006 until a probe changes them.

**The terrain match.** It is a match of a terrain build from the base setup with `map_width` 3 and `map_height` 2, unless the case states other values. Its server is started without clients (F-SETUP.036). The base setup holds `map_kind` symmetric and `player_count` 2, so `terrain.short_odd_rows` is false in the terrain match (W-TERRAIN.024).

**The geometry match.** It is the terrain match with `map_kind` balanced, `map_width` 5 and `map_height` 5. Its rows 0 to 4 hold 5 cells each.

**The geometry probe.** A probe evaluated in `step_terrain` of the tick 1. For the cells and the pairs of a column number and a row number that the case names, it reads the axial coordinates of W-TERRAIN.020, the neighbouring positions and the neighbouring cells of W-TERRAIN.021, the squared centre distance of W-TERRAIN.022 and the result of W-TERRAIN.023, and it changes no state value.

**The column probe.** A probe that match setup evaluates in act (h) of F-SETUP.002 as a follower of W-TERRAIN.005 (F-TICK.023). It sets the state values of the cells that the case names to the values that the case states, and changes nothing else. A level whose material the case does not state keeps the material of W-TERRAIN.006.

**The operation probe.** A probe evaluated in `step_terrain` of the tick 1. It applies, in the order in which the case lists them, the removals (W-TERRAIN.012), the additions of soil (W-TERRAIN.013), the moves (W-TERRAIN.014) and the records (W-TERRAIN.011) that the case names, and nothing else. A case with the operation probe computes 1 tick after match setup and reads the state values after that tick.

**Cells and levels in a case.** The cell (x, y) is the cell with the column number x and the row number y. A level is written with its sign, as in the GDD: −3 is the level 0 minus 3.

**What a test counts.** A material is written as a number: soil 0, stone 1, metal ore 2, time crystal 3, open space 4. A surface condition is written as a number: ordinary 0, farmland 1, mud 2. In a name, `x_y` names the cell (x, y), `at_z` the level z and `minus_z` the level 0 minus z. A name `material_x_y_at_z` is the material of the prism of the cell (x, y) at the level z. `elevation_x_y` is the terrain elevation of W-TERRAIN.009. `soil_prisms_x_y`, `ground_prisms_x_y` and `open_prisms_x_y` count prisms of the cell (x, y); `soil_prisms`, `stone_prisms`, `metal_ore_prisms`, `time_crystal_prisms` and `open_prisms` count prisms of the whole map. `rubble_entries_x_y` is the count of entries of `terrain.rubble` of the cell, and `rubble_stone_x_y_at_z` and `rubble_metal_x_y_at_z` are the two numbers of the record of the prism. `fertility_x_y`, `timber_x_y` and `condition_x_y` are `terrain.fertility`, `terrain.timber` and `terrain.surface_condition` of the cell. `cells` is the count of cells of the map, and `highest_column` and `highest_row` are the highest column number and the highest row number of a cell. `level_count` is the count of levels of W-TERRAIN.001; `material_entries` is the count of entries of `terrain.material` of the cell (2, 1); `lowest_prism_level` and `highest_prism_level` are the lowest and the highest level at which the cell (2, 1) has a prism. A name that starts with `depth_of_level` is the depth of W-TERRAIN.003, and a name that starts with `deposit_size` is the deposit size of W-TERRAIN.017. A name that starts with `build_failures` is 1 if the build fails and produces no program, and 0 if it produces a program. A name that starts with `started` is 1 if match setup starts a match, and 0 if it rejects the setup. True is written as 1 and false as 0. In a name of the cases 26 to 30, `minus_` followed by a number in place of x or y names 0 minus that number: `minus_1` is −1. `axial_q_x_y` and `axial_r_x_y` are the axial coordinates of W-TERRAIN.020. `position_k_column_x_y` and `position_k_row_x_y` are the column number and the row number of the k-th neighbouring position of the cell (x, y) in the order of W-TERRAIN.021, counted from 1. `neighbouring_cells_x_y` is the count of neighbouring cells of the cell (x, y), and `neighbouring_cells_of_inner_cell` is the same count for the cell (2, 2) of case 28, whose six neighbouring positions are all cells of the map; `neighbouring_cell_k_column_x_y` and `neighbouring_cell_k_row_x_y` are the column number and the row number of its k-th neighbouring cell, counted from 1. `squared_distance_x_y_to_u_v` is the squared centre distance of W-TERRAIN.022 of the cell (x, y) and the cell (u, v). `within_x_y_to_u_v_radius_` followed by a radius is 1 if the cell (u, v) lies within that radius of the cell (x, y) by W-TERRAIN.023, and 0 if not; in it, `2` is the whole number 2, `2_minus_unit` and `2_plus_unit` are 2 minus and 2 plus the smallest unit of F-FIX.002, `1_75` is 1.75, `0` is the whole number 0, and `minus_unit` and `plus_unit` are 0 minus and 0 plus the smallest unit. `highest_column_in_row_1` is the highest column number of a cell whose row number is 1.

### Case 1: the levels of a cell

- Rules: W-TERRAIN.001, W-TERRAIN.007
- Start: the terrain match
- Action: match setup is evaluated. The test reads the count of levels, the count of entries of `terrain.material` of the cell (2, 1), and the lowest and the highest level at which the cell (2, 1) has a prism
- Expected: level_count = 15 levels; GDD §3.1
- Expected: material_entries = 15; computed W1.py
- Expected: lowest_prism_level = -7 levels; computed W1.py
- Expected: highest_prism_level = 7 levels; computed W1.py

### Case 2: other limits of the levels

- Rules: W-TERRAIN.001, W-TERRAIN.006, W-TERRAIN.007
- Start: the terrain match, in a terrain build whose parameter file holds `terrain.level.min` −3 and `terrain.level.max` 5
- Action: match setup is evaluated. The test reads the values of case 1 and counts the prisms of the cell (2, 1)
- Expected: level_count = 9 levels; computed W1.py
- Expected: material_entries = 9; computed W1.py
- Expected: lowest_prism_level = -3 levels; computed W1.py
- Expected: highest_prism_level = 5 levels; computed W1.py
- Expected: soil_prisms_2_1 = 4 prisms; computed W1.py
- Expected: open_prisms_2_1 = 5 prisms; computed W1.py

### Case 3: the lowest level at its limit

- Rules: W-TERRAIN.001, W-TERRAIN.002, W-TERRAIN.006
- Start: three terrain builds whose parameter files hold `terrain.level.min` 0, 1 and −1, each with `terrain.level.max` 7. In the build with 0, the terrain match
- Action: each build is made; in the build with 0, match setup is evaluated and the test reads the cell (2, 1)
- Expected: build_failures_with_lowest_0 = 0; computed W1.py
- Expected: build_failures_with_lowest_1 = 1; computed W1.py
- Expected: build_failures_with_lowest_minus_1 = 0; computed W1.py
- Expected: level_count_with_lowest_0 = 8 levels; computed W1.py
- Expected: soil_prisms_2_1_with_lowest_0 = 1 prisms; computed W1.py
- Expected: elevation_2_1_with_lowest_0 = 0 levels; computed W1.py

### Case 4: the highest level at its limit

- Rules: W-TERRAIN.002, W-TERRAIN.006
- Start: three terrain builds whose parameter files hold `terrain.level.max` 0, −1 and 1, each with `terrain.level.min` −7. In the build with 0, the terrain match
- Action: each build is made; in the build with 0, match setup is evaluated and the test reads the cell (2, 1)
- Expected: build_failures_with_highest_0 = 0; computed W1.py
- Expected: build_failures_with_highest_minus_1 = 1; computed W1.py
- Expected: build_failures_with_highest_1 = 0; computed W1.py
- Expected: open_prisms_2_1_with_highest_0 = 0 prisms; computed W1.py
- Expected: elevation_2_1_with_highest_0 = 0 levels; computed W1.py

### Case 5: a level parameter with a decimal point

- Rules: W-TERRAIN.002
- Start: two terrain builds: one whose parameter file holds `terrain.level.min` with the decimal text -7.0, and one whose parameter file holds `terrain.level.max` with the decimal text 7.5
- Action: each build is made
- Expected: build_failures_with_lowest_with_point = 1; computed W1.py
- Expected: build_failures_with_highest_with_point = 1; computed W1.py

### Case 6: the depth of a level

- Rules: W-TERRAIN.003
- Start: a terrain build
- Action: the test reads the depth of the levels −7, −1, 0, +1 and +7
- Expected: depth_of_level_minus_7 = 7 levels; computed W1.py
- Expected: depth_of_level_minus_1 = 1 levels; computed W1.py
- Expected: depth_of_level_0 = 0 levels; computed W1.py
- Expected: depth_of_level_1 = 0 levels; computed W1.py
- Expected: depth_of_level_7 = 0 levels; computed W1.py

### Case 7: the width and the height of the map

- Rules: W-TERRAIN.004, W-TERRAIN.005
- Start: three terrain matches with `map_kind` balanced, the first with `map_width` 130 and `map_height` 250, the second with `map_width` 250 and `map_height` 130, the third with `map_width` 1 and `map_height` 1
- Action: match setup is evaluated for each match, and in the first match 3 ticks are computed. The test reads `terrain.map_width`, `terrain.map_height`, the count of cells and the highest column number and row number of a cell: in the first match after the tick 3, in the other two after match setup
- Expected: terrain.map_width = 130 cells; computed W1.py
- Expected: terrain.map_height = 250 rows; computed W1.py
- Expected: cells = 32500 cells; computed W1.py
- Expected: highest_column = 129; computed W1.py
- Expected: highest_row = 249; computed W1.py
- Expected: map_width_of_second_match = 250 cells; computed W1.py
- Expected: map_height_of_second_match = 130 rows; computed W1.py
- Expected: cells_of_second_match = 32500 cells; computed W1.py
- Expected: highest_column_of_second_match = 249; computed W1.py
- Expected: highest_row_of_second_match = 129; computed W1.py
- Expected: map_width_of_third_match = 1 cells; computed W1.py
- Expected: map_height_of_third_match = 1 rows; computed W1.py
- Expected: cells_of_third_match = 1 cells; computed W1.py
- Expected: highest_column_of_third_match = 0; computed W1.py
- Expected: highest_row_of_third_match = 0; computed W1.py

### Case 8: the starting values of a cell

- Rules: W-TERRAIN.005, W-TERRAIN.006
- Start: the terrain match
- Action: match setup is evaluated. The test reads the cell (2, 1) and counts the prisms of the map
- Expected: cells = 6 cells; computed W1.py
- Expected: soil_prisms_2_1 = 8 prisms; computed W1.py
- Expected: open_prisms_2_1 = 7 prisms; computed W1.py
- Expected: material_2_1_at_minus_1 = 0; computed W1.py
- Expected: material_2_1_at_0 = 0; computed W1.py
- Expected: material_2_1_at_1 = 4; computed W1.py
- Expected: rubble_entries_2_1 = 0; computed W1.py
- Expected: fertility_2_1 = 1; computed W1.py
- Expected: timber_2_1 = 0 timber; computed W1.py
- Expected: condition_2_1 = 0; computed W1.py
- Expected: elevation_2_1 = 0 levels; computed W1.py
- Expected: soil_prisms = 48 prisms; computed W1.py
- Expected: stone_prisms = 0 prisms; computed W1.py

### Case 9: the materials of the prisms

- Rules: W-TERRAIN.007, W-TERRAIN.008
- Start: the terrain match with the column probe. The cell (0, 0) holds stone at −7, metal ore at −6, time crystal at −5, soil from −4 to 0 and open space above 0; its `terrain.surface_condition` is farmland, and its prism at 0 has the record of the stone 8 and the metal 2
- Action: match setup is evaluated. The test reads the cell (0, 0), and the entry of `terrain.material` of the cell (0, 0) at the position 0 and at the position 14
- Expected: first_material_entry_0_0 = 1; computed W1.py
- Expected: last_material_entry_0_0 = 4; computed W1.py
- Expected: material_0_0_at_minus_7 = 1; computed W1.py
- Expected: material_0_0_at_minus_6 = 2; computed W1.py
- Expected: material_0_0_at_minus_5 = 3; computed W1.py
- Expected: material_0_0_at_minus_4 = 0; computed W1.py
- Expected: material_0_0_at_0 = 0; computed W1.py
- Expected: material_0_0_at_1 = 4; computed W1.py
- Expected: ground_prisms_0_0 = 8 prisms; computed W1.py
- Expected: open_prisms_0_0 = 7 prisms; computed W1.py
- Expected: soil_prisms_0_0 = 5 prisms; computed W1.py

### Case 10: the terrain elevation of a cell

- Rules: W-TERRAIN.009
- Start: the terrain match with the column probe. The cell (0, 0) holds soil from −7 to +1, except open space at −3, and open space above +1; its prism at +1 has the record of the stone 4 and the metal 0, its `terrain.surface_condition` is mud and its `terrain.timber` is 3. The cell (1, 0) holds soil at −7 and open space at every other level. The cell (2, 0) holds open space at every level. The cell (0, 1) holds soil at every level. The cell (1, 1) holds soil from −7 to +6 and open space at +7. The cell (2, 1) holds soil at −7 and −6, open space from −5 to +3, stone at +4 and open space above +4
- Action: match setup is evaluated. The test reads the terrain elevation of each cell
- Expected: elevation_0_0 = 1 levels; computed W1.py
- Expected: elevation_1_0 = -7 levels; computed W1.py
- Expected: elevation_2_0 = -8 levels; computed W1.py
- Expected: elevation_0_1 = 7 levels; computed W1.py
- Expected: elevation_1_1 = 6 levels; computed W1.py
- Expected: elevation_2_1 = 4 levels; computed W1.py

### Case 11: the record of a rubble prism

- Rules: W-TERRAIN.010, W-TERRAIN.011
- Start: the terrain match with the operation probe. It gives, in this order: the prism of the cell (0, 0) at 0 the record of the stone 30 and the metal 4.5; the same prism the record of the stone 12.25 and the metal 0; the prism of the cell (1, 0) at 0 the record of the stone 7 and the metal 2; the prism of the cell (2, 0) at +3, an open prism, the record of the stone 5 and the metal 5; the prism of the cell (0, 1) at −2 the record of the stone −6 and the metal 3; the prism of the cell (1, 0) at 0 the record of the stone −3 and the metal 1; the prism of the cell (1, 1) at 0 the record of the stone 0 minus the smallest unit of F-FIX.002 and the metal of the smallest unit; the prism of the cell (2, 1) at 0 the record of the stone of the smallest unit and the metal 0 minus the smallest unit
- Action: 1 tick is computed
- Expected: rubble_entries_0_0 = 1; computed W1.py
- Expected: rubble_stone_0_0_at_0 = 42.25 stone; computed W1.py
- Expected: rubble_metal_0_0_at_0 = 4.5 metal; computed W1.py
- Expected: rubble_stone_1_0_at_0 = 7 stone; computed W1.py
- Expected: rubble_metal_1_0_at_0 = 3 metal; computed W1.py
- Expected: rubble_entries_2_0 = 0; computed W1.py
- Expected: rubble_stone_0_1_at_minus_2 = 0 stone; computed W1.py
- Expected: rubble_metal_0_1_at_minus_2 = 3 metal; computed W1.py
- Expected: rubble_stone_1_1_at_0 = 0 stone; computed W1.py
- Expected: rubble_metal_1_1_at_0 = 0.00000000023283064365386962890625 metal; computed W1.py
- Expected: rubble_stone_2_1_at_0 = 0.00000000023283064365386962890625 stone; computed W1.py
- Expected: rubble_metal_2_1_at_0 = 0 metal; computed W1.py
- Expected: material_0_0_at_0 = 0; computed W1.py
- Expected: elevation_0_0 = 0 levels; computed W1.py

### Case 12: a removal

- Rules: W-TERRAIN.012, W-TERRAIN.016
- Start: the terrain match with the column probe and the operation probe. The column probe gives the prism of the cell (0, 0) at 0 the record of the stone 9 and the metal 1, and sets the cell (0, 0) to the surface condition farmland, the timber 2.5 and the fertility 0.5, and the cell (1, 0) to the surface condition mud, the timber 1 and the fertility 0.75. The operation probe removes, in this order: the prism of the cell (0, 0) at 0; the prism of the cell (1, 0) at −3; the prism of the cell (2, 0) at +2, an open prism
- Action: 1 tick is computed
- Expected: material_0_0_at_0 = 4; computed W1.py
- Expected: rubble_entries_0_0 = 0; computed W1.py
- Expected: elevation_0_0 = -1 levels; computed W1.py
- Expected: timber_0_0 = 0 timber; computed W1.py
- Expected: condition_0_0 = 0; computed W1.py
- Expected: fertility_0_0 = 0.5; computed W1.py
- Expected: material_1_0_at_minus_3 = 4; computed W1.py
- Expected: elevation_1_0 = 0 levels; computed W1.py
- Expected: condition_1_0 = 2; computed W1.py
- Expected: timber_1_0 = 1 timber; computed W1.py
- Expected: fertility_1_0 = 0.75; computed W1.py
- Expected: open_prisms_2_0 = 7 prisms; computed W1.py
- Expected: elevation_2_0 = 0 levels; computed W1.py

### Case 13: the removal of the last ground prism

- Rules: W-TERRAIN.009, W-TERRAIN.012
- Start: the terrain match with the column probe and the operation probe. The column probe sets the cell (0, 0) to soil at −7 and open space at every other level, and the cell (1, 0) to stone at −7 and open space at every other level. The operation probe removes, in this order: the prism of the cell (0, 0) at −7; the prism of the cell (1, 0) at −7; the prism of the cell (2, 0) at −7, below seven prisms of soil
- Action: 1 tick is computed
- Expected: ground_prisms_0_0 = 0 prisms; computed W1.py
- Expected: elevation_0_0 = -8 levels; computed W1.py
- Expected: material_1_0_at_minus_7 = 4; computed W1.py
- Expected: elevation_1_0 = -8 levels; computed W1.py
- Expected: material_2_0_at_minus_7 = 4; computed W1.py
- Expected: ground_prisms_2_0 = 7 prisms; computed W1.py
- Expected: elevation_2_0 = 0 levels; computed W1.py

### Case 14: an addition of soil

- Rules: W-TERRAIN.013, W-TERRAIN.016
- Start: the terrain match with the column probe and the operation probe. The column probe sets the cell (0, 0) to the surface condition mud, the timber 4 and the fertility 2.5, and the cell (1, 0) to open space at −2, the surface condition farmland and the timber 0.5. The operation probe adds soil, in this order: to the prism of the cell (0, 0) at +1; to the prism of the cell (1, 0) at −2; to the prism of the cell (2, 0) at 0, a ground prism
- Action: 1 tick is computed
- Expected: material_0_0_at_1 = 0; computed W1.py
- Expected: elevation_0_0 = 1 levels; computed W1.py
- Expected: condition_0_0 = 0; computed W1.py
- Expected: timber_0_0 = 0 timber; computed W1.py
- Expected: fertility_0_0 = 2.5; computed W1.py
- Expected: rubble_entries_0_0 = 0; computed W1.py
- Expected: material_1_0_at_minus_2 = 0; computed W1.py
- Expected: elevation_1_0 = 0 levels; computed W1.py
- Expected: condition_1_0 = 1; computed W1.py
- Expected: timber_1_0 = 0.5 timber; computed W1.py
- Expected: soil_prisms_2_0 = 8 prisms; computed W1.py
- Expected: elevation_2_0 = 0 levels; computed W1.py

### Case 15: a move of a prism

- Rules: W-TERRAIN.014, W-TERRAIN.016
- Start: the terrain match with the column probe and the operation probe. The column probe sets the cell (0, 0) to soil from −7 to +2 and open space above +2, with the record of the stone 6 and the metal 3 at +2, the surface condition farmland and the timber 1.5; the cell (1, 0) to the surface condition mud; and the cell (2, 0) to soil from −7 to −2, open space at −1, stone at 0 and open space above 0. The operation probe moves, in this order: the prism of the cell (0, 0) at +2 to the prism of the cell (1, 0) at +1; the prism of the cell (2, 0) at 0 to the prism of the cell (2, 0) at −1; the prism of the cell (2, 1) at +3, an open prism, to the prism of the cell (1, 1) at +1; the prism of the cell (0, 1) at 0 to the prism of the cell (1, 1) at 0, a ground prism
- Action: 1 tick is computed
- Expected: material_0_0_at_2 = 4; computed W1.py
- Expected: material_1_0_at_1 = 0; computed W1.py
- Expected: rubble_entries_0_0 = 0; computed W1.py
- Expected: rubble_stone_1_0_at_1 = 6 stone; computed W1.py
- Expected: rubble_metal_1_0_at_1 = 3 metal; computed W1.py
- Expected: elevation_0_0 = 1 levels; computed W1.py
- Expected: elevation_1_0 = 1 levels; computed W1.py
- Expected: condition_0_0 = 0; computed W1.py
- Expected: timber_0_0 = 0 timber; computed W1.py
- Expected: condition_1_0 = 0; computed W1.py
- Expected: material_2_0_at_minus_1 = 1; computed W1.py
- Expected: material_2_0_at_0 = 4; computed W1.py
- Expected: elevation_2_0 = -1 levels; computed W1.py
- Expected: stone_prisms = 1 prisms; computed W1.py
- Expected: material_1_1_at_1 = 4; computed W1.py
- Expected: material_0_1_at_0 = 0; computed W1.py
- Expected: elevation_0_1 = 0 levels; computed W1.py
- Expected: elevation_1_1 = 0 levels; computed W1.py

### Case 16: the counts of the prisms of a resource

- Rules: W-TERRAIN.012, W-TERRAIN.013, W-TERRAIN.014
- Start: the terrain match with the column probe and the operation probe. The column probe sets the cell (0, 0) to stone from −7 to −5, metal ore at −4, time crystal at −3, soil from −2 to 0 and open space above 0. The operation probe, in this order: removes the prism of the cell (0, 0) at −5; adds soil to the prism of the cell (0, 0) at −5; moves the prism of the cell (0, 0) at 0 to the prism of the cell (1, 0) at +1; moves the prism of the cell (0, 0) at −3 to the prism of the cell (2, 0) at +1
- Action: 1 tick is computed. The test counts the prisms of each material on the map
- Expected: stone_prisms = 2 prisms; computed W1.py
- Expected: metal_ore_prisms = 1 prisms; computed W1.py
- Expected: time_crystal_prisms = 1 prisms; computed W1.py
- Expected: soil_prisms = 44 prisms; computed W1.py
- Expected: open_prisms = 42 prisms; computed W1.py
- Expected: material_0_0_at_minus_5 = 0; computed W1.py
- Expected: material_2_0_at_1 = 3; computed W1.py

### Case 17: the deposit sizes of §8.5

- Rules: W-TERRAIN.003, W-TERRAIN.017
- Start: a terrain build
- Action: the test reads the deposit size at the levels −7, −6, −1, 0, +1 and +7, and divides the deposit size at −7 by the deposit size at 0
- Expected: deposit_size_at_level_minus_7 = 1280 prisms; GDD §8.5
- Expected: deposit_size_at_level_0 = 10 prisms; GDD §8.5
- Expected: deposit_size_ratio = 128; GDD §8.5
- Expected: deposit_size_minus_7 = 1280 prisms; computed W1.py
- Expected: deposit_size_minus_6 = 640 prisms; computed W1.py
- Expected: deposit_size_minus_1 = 20 prisms; computed W1.py
- Expected: deposit_size_0 = 10 prisms; computed W1.py
- Expected: deposit_size_1 = 10 prisms; computed W1.py
- Expected: deposit_size_7 = 10 prisms; computed W1.py
- Expected: size_ratio_minus_7_to_0 = 128; computed W1.py

### Case 18: a deposit size with a factor that is no whole number

- Rules: W-TERRAIN.017
- Start: a terrain build whose parameter file holds `deposit.size.surface_amount` 3 and `deposit.size.depth_factor` 1.5
- Action: the test reads the deposit size at the levels −1, −2, −7, 0 and +1. The exact products are 4.5, 6.75, 51.2578125, 3 and 3
- Expected: deposit_size_minus_1 = 4 prisms; computed W1.py
- Expected: deposit_size_minus_2 = 6 prisms; computed W1.py
- Expected: deposit_size_minus_7 = 51 prisms; computed W1.py
- Expected: deposit_size_0 = 3 prisms; computed W1.py
- Expected: deposit_size_1 = 3 prisms; computed W1.py

### Case 19: exact decimal texts and the exponent 0

- Rules: W-TERRAIN.017
- Start: three terrain builds: two whose parameter files hold `deposit.size.surface_amount` 10, the first with `deposit.size.depth_factor` 1.7 and the second with `deposit.size.depth_factor` 0; and a third whose parameter file holds `deposit.size.surface_amount` 1.7 and `deposit.size.depth_factor` 10. The fixed-point number of 1.7 (F-FIX.009) lies below 1.7, so a product formed from it lies below 17 at the level −1, in the first and in the third build
- Action: the test reads the deposit size at the levels −1 and −2 in the first build, at the levels 0 and −1 in the second, and at the level −1 in the third
- Expected: deposit_size_minus_1 = 17 prisms; computed W1.py
- Expected: deposit_size_minus_2 = 28 prisms; computed W1.py
- Expected: deposit_size_0_with_factor_0 = 10 prisms; computed W1.py
- Expected: deposit_size_minus_1_with_factor_0 = 0 prisms; computed W1.py
- Expected: deposit_size_minus_1_with_amount_with_point = 17 prisms; computed W1.py

### Case 20: the largest deposit size

- Rules: W-TERRAIN.017
- Start: four terrain builds: the first with `deposit.size.surface_amount` 9223372036854775807 and `deposit.size.depth_factor` 1; the second with 4611686018427387904 and 2; the third with 4611686018427387903 and 2; the fourth with 0.25 and 4294967296
- Action: the test reads the deposit size at the level −1 in the first three builds and at the level −2 in the fourth. The exact products of the first three are the largest whole number, the largest whole number plus 1, and the largest whole number minus 1. In the fourth, the exact power is 18446744073709551616, above the largest whole number, and the exact product is 4611686018427387904
- Expected: deposit_size_at_largest = 9223372036854775807 prisms; computed W1.py
- Expected: deposit_size_above_largest = 9223372036854775807 prisms; computed W1.py
- Expected: deposit_size_below_largest = 9223372036854775806 prisms; computed W1.py
- Expected: deposit_size_with_power_above_largest = 4611686018427387904 prisms; computed W1.py

### Case 21: deposit parameters below 0

- Rules: W-TERRAIN.018
- Start: six terrain builds: three whose parameter files hold `deposit.size.surface_amount` 0, −1 and 1, and three whose parameter files hold `deposit.size.depth_factor` 0, −1 and 1. Two more setups in a terrain build: the computer setup with the `parameter_changes` (`deposit.size.surface_amount`, -1), and the computer setup with the `parameter_changes` (`deposit.size.depth_factor`, 0)
- Action: each build is made; match setup is evaluated for each of the two setups
- Expected: build_failures_with_surface_amount_0 = 0; computed W1.py
- Expected: build_failures_with_surface_amount_minus_1 = 1; computed W1.py
- Expected: build_failures_with_surface_amount_1 = 0; computed W1.py
- Expected: build_failures_with_depth_factor_0 = 0; computed W1.py
- Expected: build_failures_with_depth_factor_minus_1 = 1; computed W1.py
- Expected: build_failures_with_depth_factor_1 = 0; computed W1.py
- Expected: started_with_surface_amount_minus_1 = 0; computed W1.py
- Expected: started_with_depth_factor_0 = 1; computed W1.py

### Case 22: the terrain elevation of a cell without a ground prism, with other limits of the levels

- Rules: W-TERRAIN.009
- Start: the terrain match with the column probe, in a terrain build whose parameter file holds `terrain.level.min` −3 and `terrain.level.max` 5. The column probe sets the cell (0, 0) to open space at every level
- Action: match setup is evaluated. The test reads the terrain elevation of the cells (0, 0) and (1, 0)
- Expected: elevation_0_0 = -4 levels; computed W1.py
- Expected: elevation_1_0 = 0 levels; computed W1.py

### Case 23: prisms that the terrain does not hold

- Rules: W-TERRAIN.019
- Start: the terrain match with the operation probe. The operation probe, in this order: removes the prism of the cell (3, 0) at 0; removes the prism of the cell (0, 0) at −8; adds soil to the prism of the cell (0, 0) at +8; adds soil to the prism of the cell (0, 2) at +1; gives the prism of the cell (0, 2) at 0 the record of the stone 5 and the metal 5; gives the prism of the cell (1, 0) at −8 the record of the stone 5 and the metal 5; moves the prism of the cell (1, 0) at 0 to the prism of the cell (−1, 0) at +1; moves the prism of the cell (2, 0) at −8 to the prism of the cell (2, 0) at +1
- Action: 1 tick is computed. The test reads the cells (0, 0), (0, 1), (1, 0) and (2, 0), and counts the prisms of the map
- Expected: soil_prisms = 48 prisms; computed W1.py
- Expected: open_prisms = 42 prisms; computed W1.py
- Expected: material_0_0_at_0 = 0; computed W1.py
- Expected: material_0_0_at_1 = 4; computed W1.py
- Expected: material_0_0_at_minus_7 = 0; computed W1.py
- Expected: material_0_0_at_7 = 4; computed W1.py
- Expected: material_0_1_at_1 = 4; computed W1.py
- Expected: material_1_0_at_0 = 0; computed W1.py
- Expected: material_2_0_at_0 = 0; computed W1.py
- Expected: material_2_0_at_1 = 4; computed W1.py
- Expected: material_2_0_at_minus_7 = 0; computed W1.py
- Expected: rubble_entries_0_0 = 0; computed W1.py
- Expected: rubble_entries_0_1 = 0; computed W1.py
- Expected: rubble_entries_1_0 = 0; computed W1.py

### Case 24: entries of `terrain.rubble` at the level of an open prism, and covered rubble prisms

- Rules: W-TERRAIN.010, W-TERRAIN.013, W-TERRAIN.014
- Start: the terrain match with the column probe and the operation probe. The column probe gives the prism of the cell (0, 0) at 0 the record of the stone 2 and the metal 7, the prism of the cell (1, 0) at 0 the record of the stone 8 and the metal 2, and the prism of the cell (1, 1) at 0 the record of the stone 4 and the metal 4. It also gives `terrain.rubble` of three cells an entry at +1, the level of an open prism: the cell (0, 0) the stone 5 and the metal 1, the cell (2, 0) the stone 6 and the metal 0, and the cell (2, 1) the stone 3 and the metal 3. The operation probe, in this order: adds soil to the prism of the cell (0, 0) at +1; moves the prism of the cell (1, 0) at 0 to the prism of the cell (2, 0) at +1; moves the prism of the cell (0, 1) at 0 to the prism of the cell (2, 1) at +1; moves the prism of the cell (0, 1) at −1 to the prism of the cell (1, 1) at +1
- Action: 1 tick is computed
- Expected: rubble_entries_0_0 = 1; computed W1.py
- Expected: rubble_stone_0_0_at_0 = 2 stone; computed W1.py
- Expected: rubble_metal_0_0_at_0 = 7 metal; computed W1.py
- Expected: material_0_0_at_1 = 0; computed W1.py
- Expected: rubble_entries_1_0 = 0; computed W1.py
- Expected: rubble_entries_2_0 = 1; computed W1.py
- Expected: rubble_stone_2_0_at_1 = 8 stone; computed W1.py
- Expected: rubble_metal_2_0_at_1 = 2 metal; computed W1.py
- Expected: rubble_entries_2_1 = 0; computed W1.py
- Expected: material_2_1_at_1 = 0; computed W1.py
- Expected: rubble_entries_1_1 = 1; computed W1.py
- Expected: rubble_stone_1_1_at_0 = 4 stone; computed W1.py
- Expected: rubble_metal_1_1_at_0 = 4 metal; computed W1.py
- Expected: material_1_1_at_1 = 0; computed W1.py

### Case 25: a move that changes the terrain elevation of one of its two cells

- Rules: W-TERRAIN.014, W-TERRAIN.016
- Start: the terrain match with the column probe and the operation probe. The column probe sets the cell (0, 0) to the surface condition mud and the timber 2; the cell (1, 0) to open space at −3, the surface condition farmland and the timber 1.5; the cell (2, 0) to the surface condition farmland and the timber 3; and the cell (2, 1) to the surface condition mud and the timber 4. The operation probe, in this order: moves the prism of the cell (0, 0) at 0 to the prism of the cell (1, 0) at −3, below the surface prism of that cell; moves the prism of the cell (2, 0) at −5, below the surface prism of that cell, to the prism of the cell (2, 1) at +1
- Action: 1 tick is computed
- Expected: elevation_0_0 = -1 levels; computed W1.py
- Expected: condition_0_0 = 0; computed W1.py
- Expected: timber_0_0 = 0 timber; computed W1.py
- Expected: elevation_1_0 = 0 levels; computed W1.py
- Expected: condition_1_0 = 1; computed W1.py
- Expected: timber_1_0 = 1.5 timber; computed W1.py
- Expected: material_1_0_at_minus_3 = 0; computed W1.py
- Expected: elevation_2_0 = 0 levels; computed W1.py
- Expected: condition_2_0 = 1; computed W1.py
- Expected: timber_2_0 = 3 timber; computed W1.py
- Expected: material_2_0_at_minus_5 = 4; computed W1.py
- Expected: elevation_2_1 = 1 levels; computed W1.py
- Expected: condition_2_1 = 0; computed W1.py
- Expected: timber_2_1 = 0 timber; computed W1.py

### Case 26: the axial coordinates of a cell

- Rules: W-TERRAIN.020
- Start: the geometry match with the geometry probe
- Action: 1 tick is computed. The geometry probe reads the axial coordinates of the cells (0, 0), (3, 1), (3, 2), (0, 3) and (4, 4), and of the pairs (−1, −1), (0, 255), (−256, −256) and (256, 256), cells outside the map; the last two are the two ends of the coordinate range of W-TERRAIN.020 in a terrain build
- Expected: axial_q_0_0 = 0; computed W1.py
- Expected: axial_r_0_0 = 0; computed W1.py
- Expected: axial_q_3_1 = 3; computed W1.py
- Expected: axial_r_3_1 = 1; computed W1.py
- Expected: axial_q_3_2 = 2; computed W1.py
- Expected: axial_r_3_2 = 2; computed W1.py
- Expected: axial_q_0_3 = -1; computed W1.py
- Expected: axial_r_0_3 = 3; computed W1.py
- Expected: axial_q_4_4 = 2; computed W1.py
- Expected: axial_r_4_4 = 4; computed W1.py
- Expected: axial_q_minus_1_minus_1 = 0; computed W1.py
- Expected: axial_r_minus_1_minus_1 = -1; computed W1.py
- Expected: axial_q_0_255 = -127; computed W1.py
- Expected: axial_r_0_255 = 255; computed W1.py
- Expected: axial_q_minus_256_minus_256 = -128; computed W1.py
- Expected: axial_r_minus_256_minus_256 = -256; computed W1.py
- Expected: axial_q_256_256 = 128; computed W1.py
- Expected: axial_r_256_256 = 256; computed W1.py

### Case 27: the neighbouring positions of a cell in an even row and of a cell in an odd row

- Rules: W-TERRAIN.021
- Start: the geometry match with the geometry probe
- Action: 1 tick is computed. The geometry probe reads the six neighbouring positions of the cell (2, 2) and of the cell (2, 1), in their order
- Expected: position_1_column_2_2 = 3; computed W1.py
- Expected: position_1_row_2_2 = 2; computed W1.py
- Expected: position_2_column_2_2 = 1; computed W1.py
- Expected: position_2_row_2_2 = 2; computed W1.py
- Expected: position_3_column_2_2 = 2; computed W1.py
- Expected: position_3_row_2_2 = 1; computed W1.py
- Expected: position_4_column_2_2 = 1; computed W1.py
- Expected: position_4_row_2_2 = 1; computed W1.py
- Expected: position_5_column_2_2 = 2; computed W1.py
- Expected: position_5_row_2_2 = 3; computed W1.py
- Expected: position_6_column_2_2 = 1; computed W1.py
- Expected: position_6_row_2_2 = 3; computed W1.py
- Expected: position_1_column_2_1 = 3; computed W1.py
- Expected: position_1_row_2_1 = 1; computed W1.py
- Expected: position_2_column_2_1 = 1; computed W1.py
- Expected: position_2_row_2_1 = 1; computed W1.py
- Expected: position_3_column_2_1 = 3; computed W1.py
- Expected: position_3_row_2_1 = 0; computed W1.py
- Expected: position_4_column_2_1 = 2; computed W1.py
- Expected: position_4_row_2_1 = 0; computed W1.py
- Expected: position_5_column_2_1 = 3; computed W1.py
- Expected: position_5_row_2_1 = 2; computed W1.py
- Expected: position_6_column_2_1 = 2; computed W1.py
- Expected: position_6_row_2_1 = 2; computed W1.py

### Case 28: the neighbouring cells at the edge of the map

- Rules: W-TERRAIN.019, W-TERRAIN.021
- Start: the geometry match with the geometry probe
- Action: 1 tick is computed. The geometry probe reads the neighbouring cells of the cells (0, 0), (4, 1), (0, 1), (4, 4), (2, 2) and (0, 2)
- Expected: neighbouring_cells_0_0 = 2; computed W1.py
- Expected: neighbouring_cells_4_1 = 3; computed W1.py
- Expected: neighbouring_cells_0_1 = 5; computed W1.py
- Expected: neighbouring_cells_4_4 = 3; computed W1.py
- Expected: neighbouring_cells_2_2 = 6; computed W1.py
- Expected: neighbouring_cells_of_inner_cell = 6; GDD §3.2
- Expected: neighbouring_cells_0_2 = 3; computed W1.py
- Expected: neighbouring_cell_1_column_0_0 = 1; computed W1.py
- Expected: neighbouring_cell_1_row_0_0 = 0; computed W1.py
- Expected: neighbouring_cell_2_column_0_0 = 0; computed W1.py
- Expected: neighbouring_cell_2_row_0_0 = 1; computed W1.py
- Expected: neighbouring_cell_1_column_4_1 = 3; computed W1.py
- Expected: neighbouring_cell_1_row_4_1 = 1; computed W1.py
- Expected: neighbouring_cell_2_column_4_1 = 4; computed W1.py
- Expected: neighbouring_cell_2_row_4_1 = 0; computed W1.py
- Expected: neighbouring_cell_3_column_4_1 = 4; computed W1.py
- Expected: neighbouring_cell_3_row_4_1 = 2; computed W1.py

### Case 29: the squared centre distance and the radius

- Rules: W-TERRAIN.022, W-TERRAIN.023
- Start: the geometry match with the geometry probe. The radii are the whole numbers 2 and 0, and the fixed-point numbers 1.75, 2 minus the smallest unit of F-FIX.002, 2 plus the smallest unit, 0 minus the smallest unit, and the smallest unit
- Action: 1 tick is computed. The geometry probe reads the squared centre distance of the cell (2, 1) and each of its six neighbouring positions, and of the pairs of cells that the names state, the pairs (0, 255), (−256, −256) and (256, 256) outside the map included; and for the pairs and the radii that the names state, whether the second cell lies within the radius of the first
- Expected: squared_distance_2_1_to_3_1 = 1; computed W1.py
- Expected: squared_distance_2_1_to_1_1 = 1; computed W1.py
- Expected: squared_distance_2_1_to_3_0 = 1; computed W1.py
- Expected: squared_distance_2_1_to_2_0 = 1; computed W1.py
- Expected: squared_distance_2_1_to_3_2 = 1; computed W1.py
- Expected: squared_distance_2_1_to_2_2 = 1; computed W1.py
- Expected: squared_distance_0_0_to_0_2 = 3; computed W1.py
- Expected: squared_distance_0_0_to_2_0 = 4; computed W1.py
- Expected: squared_distance_0_0_to_1_1 = 3; computed W1.py
- Expected: squared_distance_0_0_to_4_4 = 28; computed W1.py
- Expected: squared_distance_4_0_to_0_4 = 28; computed W1.py
- Expected: squared_distance_0_0_to_0_255 = 48769; computed W1.py
- Expected: squared_distance_minus_256_minus_256_to_256_256 = 458752; computed W1.py
- Expected: within_0_0_to_2_0_radius_2 = 1; computed W1.py
- Expected: within_0_0_to_2_0_radius_2_minus_unit = 0; computed W1.py
- Expected: within_0_0_to_2_0_radius_2_plus_unit = 1; computed W1.py
- Expected: within_0_0_to_1_1_radius_1_75 = 1; computed W1.py
- Expected: within_0_0_to_0_2_radius_1_75 = 1; computed W1.py
- Expected: within_0_0_to_2_0_radius_1_75 = 0; computed W1.py
- Expected: within_2_2_to_2_2_radius_0 = 1; computed W1.py
- Expected: within_2_2_to_2_2_radius_minus_unit = 0; computed W1.py
- Expected: within_2_2_to_2_2_radius_plus_unit = 1; computed W1.py
- Expected: within_2_2_to_3_2_radius_0 = 0; computed W1.py

### Case 30: shorter odd rows

- Rules: W-TERRAIN.004, W-TERRAIN.005, W-TERRAIN.019, W-TERRAIN.021, W-TERRAIN.024
- Start: four terrain matches with `map_width` 5 and the geometry probe. The first: `map_kind` symmetric, `player_count` 4 with the `player_kinds` human, human, human, human and the `teams` 0, 1, 2, 3, and `map_height` 5, with the operation probe, which removes, in this order, the prism of the cell (4, 1) at 0 and the prism of the cell (3, 1) at 0. The second: as the first with `map_kind` balanced and without the operation probe. The third: the base setup with `map_height` 4. The fourth: as the second with `player_count` 3, the `player_kinds` human, human, human and the `teams` 0, 1, 2
- Action: match setup is evaluated for each match, and 1 tick is computed. The test reads `terrain.short_odd_rows`, the count of cells, the highest column number of a cell in the row 1, and the count of neighbouring cells of the cells (4, 0) and (3, 1); in the first match also the prisms of the map and the cell (3, 1)
- Expected: short_odd_rows = 1; computed W1.py
- Expected: cells = 23 cells; computed W1.py
- Expected: highest_column_in_row_1 = 3; computed W1.py
- Expected: neighbouring_cells_4_0 = 2; computed W1.py
- Expected: neighbouring_cells_3_1 = 5; computed W1.py
- Expected: short_odd_rows_of_second_match = 0; computed W1.py
- Expected: cells_of_second_match = 25 cells; computed W1.py
- Expected: highest_column_in_row_1_of_second_match = 4; computed W1.py
- Expected: neighbouring_cells_4_0_of_second_match = 3; computed W1.py
- Expected: neighbouring_cells_3_1_of_second_match = 6; computed W1.py
- Expected: short_odd_rows_of_third_match = 0; computed W1.py
- Expected: cells_of_third_match = 20 cells; computed W1.py
- Expected: highest_column_in_row_1_of_third_match = 4; computed W1.py
- Expected: neighbouring_cells_4_0_of_third_match = 3; computed W1.py
- Expected: neighbouring_cells_3_1_of_third_match = 6; computed W1.py
- Expected: short_odd_rows_of_fourth_match = 0; computed W1.py
- Expected: cells_of_fourth_match = 25 cells; computed W1.py
- Expected: highest_column_in_row_1_of_fourth_match = 4; computed W1.py
- Expected: neighbouring_cells_4_0_of_fourth_match = 3; computed W1.py
- Expected: neighbouring_cells_3_1_of_fourth_match = 6; computed W1.py
- Expected: soil_prisms = 183 prisms; computed W1.py
- Expected: elevation_3_1 = -1 levels; computed W1.py

## 10. Questions for the owner

- Q-W1-001 (written for the recommended option)
- Q-W1-002 (written for the recommended option)
- Q-W1-003 (written for the recommended option)
- Q-W1-004 (written for the recommended option)
- Q-W1-005 (written for the recommended option)
- Q-W1-006
- Q-W1-007 (written for the recommended option)
- Q-GEN-073 (written for the recommended option)
- Q-GEN-076
- Q-GEN-077
- Q-GEN-081 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| A cell that match setup creates is a column of soil from the lowest level to level 0 with open space above, fertility 1, no timber, the surface condition ordinary and no rubble prism | W-TERRAIN.006 | In every match the rules of `W7-map-generation.md` follow W-TERRAIN.005 in act (h) of F-SETUP.002 and set the cells to the generated map; a player sees only the generated map. The start is the flat ground of the nominal ground surface on fresh land (§3.1, §8.2), which the tests of other rule files can use in a build without map generation |
| The terrain elevation, the surface prism, the depth of a level, the axial coordinates, the neighbouring positions and cells, and the squared centre distance are computed each time a rule reads them and are not stored | W-TERRAIN.003, W-TERRAIN.009, W-TERRAIN.020, W-TERRAIN.021, W-TERRAIN.022 | A stored value would hold the same number as the computed one, since each follows from `terrain.material`, from the level, or from the column numbers and row numbers alone |
| The materials of a cell are one list with one entry for each level, and the records of its rubble prisms are one ordered map keyed by the level | W-TERRAIN.007, W-TERRAIN.010 | The form in which a value is held changes no number that a rule reads |
| A removal of an open prism, an addition of soil to a ground prism, a move from an open prism or to a ground prism, and a record given to an open prism change no state value | W-TERRAIN.011, W-TERRAIN.012, W-TERRAIN.013, W-TERRAIN.014 | The rules of other rule files apply an operation to a prism that the state of the cell names: digging and mining remove a ground prism, a pile site adds soil to an open prism, a slide and a collapse move a ground prism into an open one, and §6.3 gives a record to the prism at the surface of a cell. The rule only keeps a program equal to another when a rule names another prism |
| A removal, an addition of soil, a move or a record for a cell outside the map or for a level outside the levels changes no state value | W-TERRAIN.019 | The rules of other rule files apply an operation to a prism of a cell of the map, which the state of that cell names. The rule only keeps a program equal to another when a rule names a cell or a level that the terrain does not hold. What lies beyond the edge of the map for a rule that reads the neighbour of a cell is stated by the file of that rule |
| An entry of `terrain.rubble` whose key is the level of an open prism makes no prism a rubble prism, and an addition of soil to that prism or a move into it removes the entry before the prism becomes a ground prism | W-TERRAIN.010, W-TERRAIN.013, W-TERRAIN.014 | No rule of a match makes such an entry: a record given to an open prism is not kept (W-TERRAIN.011), and a removal and a move take the entry away with the material of the prism (W-TERRAIN.012, W-TERRAIN.014). Such an entry exists only in a state that a probe of a test or a restored byte sequence (N-FFI.009) sets, and the rule keeps two programs equal there |
| A number of a record below 0 is replaced by 0 | W-TERRAIN.011 | A record holds the stone and the metal of a structure, which are never below 0 |
| The deposit size is formed exactly from the decimal texts of its two parameters and then rounded down | W-TERRAIN.017 | With the values of `params.toml`, 10 prisms and the ratio 2, the exact product is a whole number at every level, so neither the rounding nor the form of the factor changes a deposit. Another value comes only from a changed set, which only a match without a human player holds (F-PARAM.008) |
| The terrain stores a deposit as its prisms, and no count of a deposit | W-TERRAIN.017 | A player sees and mines the prisms; the count of prisms of a deposit is the count that `W7-map-generation.md` places |
| The build stops for level parameters that are no whole numbers or that leave out level 0, and for deposit parameters below 0 | W-TERRAIN.002, W-TERRAIN.018 | A failed build never reaches a player. The level parameters have the status `decided` and cannot be changed for a match (F-PARAM.005) |
| An upper neighbouring position has the row number of the cell minus 1: the centre of a cell with a higher row number lies below the centre of a cell with a lower row number | W-TERRAIN.020, W-TERRAIN.021 | Which end of the map holds the row 0 changes no set of neighbouring cells and no squared centre distance; it changes only the names "upper" and "lower" and the side on which the view draws the row 0 |
| A removal, an addition of soil and a move set the timber stock and the surface condition after they have changed the material | W-TERRAIN.016 | The removal, the addition or the move is one part of one rule; no other rule is evaluated between the two changes |

## 12. Change history

- Version 1, 2026-12-10: first version, task `PP3-01a`.
- Version 2, 2026-12-10: corrected after the review `docs/tasks/PP3-01b-review.md`, task `PP3-01d`: two rows of the coverage table; the limits for other rule files removed from W-TERRAIN.004 and W-TERRAIN.005, and the rule with the number 015, which stated such a limit for `terrain.material`, deleted; W-TERRAIN.019 for cells outside the map and levels outside the levels; W-TERRAIN.010, W-TERRAIN.012, W-TERRAIN.013 and W-TERRAIN.014 for entries of `terrain.rubble` at the level of an open cube and for covered rubble cubes (`Q-W1-005`); the step of W-TERRAIN.011; cases 11, 16, 19 and 20 changed and cases 22 to 25 added; status "reviewed".
- Version 3, 2026-12-12: rewritten for hexagonal cells and the term "prism" (`docs/decisions/2026-12-12-hex-switch.md`), task `HX-08a`; status "draft". "Prism" replaces "cube" in every rule, case and row. W-TERRAIN.004, W-TERRAIN.005 and W-TERRAIN.019 changed for the width of an even row, the shorter odd rows and the order in which the cells are created; W-TERRAIN.007 defines the prism. New rules W-TERRAIN.020 (axial coordinates), W-TERRAIN.021 (the six neighbouring positions and the neighbouring cells), W-TERRAIN.022 (squared centre distance), W-TERRAIN.023 (within a radius) and W-TERRAIN.024 (shorter odd rows) with the state value `terrain.short_odd_rows`; new question `Q-W1-006`; the rules carry the open questions `Q-GEN-073`, `Q-GEN-076`, `Q-GEN-077` and `Q-GEN-081`. The coverage table follows the sentences of §3.2, §6.2 and §8.5 as task `HX-05` rewrote them. Case 7 uses balanced maps; cases 26 to 30 added.
- Version 4, 2026-12-12: corrected after the review `docs/tasks/HX-08-review.md`, task `HX-08d`: the decision of the hex switch added to the origins of W-TERRAIN.020, W-TERRAIN.021 and W-TERRAIN.023, and the choice of the order of the neighbouring positions narrowed to the direction of the row numbers; W-TERRAIN.024 states the counts of players of §3.2, with the new question `Q-W1-007`, and the fourth match of case 30 is a balanced map; the coordinate range of W-TERRAIN.020 bounds W-TERRAIN.020 to W-TERRAIN.023, whose values are exact, and W-TERRAIN.023 compares exact values without conversion; cases 26 and 29 read the ends of the coordinate range in place of the pair (0, 511); case 28 states the 6 neighbouring cells of §3.2; `terrain.map_height` counts rows with the unit `none`; status "reviewed".
- Version 5, 2026-12-12: task `HX-14` (exclusive): section 8 lists the interactions with `F1-numbers-time-jobs.md` (F-JOBS.001 reads `terrain.map_width`, `terrain.map_height` and `terrain.short_odd_rows`), with `F3-parameters-match-setup.md` (W-TERRAIN.024 reads `setup.map_kind` and `setup.player_count`) and with `W2-water.md` (a removal, an addition of soil and a move set `water.changed` by W-WATER.017), each with its mirror in the other file; the header names `W2-water.md` among the files this file needs. No rule and no case changed; the status stays "reviewed".
- Version 6, 2026-12-12: task `HX-14` (exclusive): section 8 lists the interactions with `U2-movement.md`: U-MOVE.002 and U-MOVE.021 read `terrain.material` through W-TERRAIN.009, U-MOVE.002 and U-MOVE.016 read `terrain.map_width`, `terrain.map_height` and `terrain.short_odd_rows` through W-TERRAIN.019, and U-MOVE.012 reads `terrain.surface_condition`, each with its mirror in `U2-movement.md`. No rule and no case changed; the status stays "reviewed".
