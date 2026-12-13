# V2 Terrain and water drawing

## 1. Header

- Systems: `V-TERRAIN`
- GDD sections: §3.2, §18.4, §18.5, §18.6, §18.9
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, N1-protocol-server-bridge.md, W1-terrain.md
- Status: reviewed
- Version: 3

## 2. Function

Godot draws the ground of the map as a smoothed surface built from the hexagonal prisms that the player knows, so that slopes, pits, piles and tunnels read as shapes and not as blocks. The grey of the ground tells its level, dark at the lowest level and light at the highest, and a pattern on it tells its material and its state: soil, stone, metal ore, time crystal, rubble, farmland, depleted farmland, mud, and ground dug out under the surface. Water is drawn clear, so that the ground shows through it; its shine and a pattern that moves in the direction of its flow show where water stands and where it runs, and ground under water shows the water pattern, so that a flooded tunnel is plain to see. Ground that the player has never seen is a plain dark fill that shows no shape. Tunnels are drawn taller than their prisms, so that the figures that pass through them fit. In a level view the hexagons of the cut level carry thin light lines, drawn over the ground and under the units, and the game finds the cell of the cut level under the pointer.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §3.2 | The simulation divides the world into cells: hexagonal columns | Other file: `W1-terrain.md` states the cells and their levels, W-TERRAIN.005 and W-TERRAIN.007; V-TERRAIN.001 draws each cell as a hexagon one cell width wide |
| §3.2 | The hexagons stand with a corner up and a corner down | V-TERRAIN.001 |
| §3.2 | The rows are numbered from 0, and every odd row is shifted | V-TERRAIN.001, V-TERRAIN.027 |
| §3.2 | Each cell shares a side with 6 neighbouring cells, and all 6 | V-TERRAIN.001, V-TERRAIN.027 |
| §3.2 | In this document a cell next to another cell, or touching it | Explanation: says how the GDD uses two words; V-TERRAIN.027 names the neighbouring cells |
| §3.2 | The cells form straight lines in 3 directions: along the rows | V-TERRAIN.008, V-TERRAIN.027 |
| §3.2 | A cell's width is the distance between the centres of two | V-TERRAIN.001, V-TERRAIN.002 |
| §3.2 | A radius or a range in cells is the straight distance | Other file: `U5-sight-fog.md` states the sight radius; no rule of this file measures a radius |
| §3.2 | The volume of one cell at one level is a prism | Other file: `W1-terrain.md` states the prism, W-TERRAIN.007; V-TERRAIN.001 states its drawn shape |
| §3.2 | A prism touches 8 others across a face: the prisms | V-TERRAIN.008, V-TERRAIN.019 |
| §3.2 | A level is not as tall as a cell is | V-TERRAIN.001, V-TERRAIN.002 |
| §3.2 | A level is about 1.4 m tall, the height of | Explanation: gives sizes in metres as an example; no rule reads a metre |
| §3.2 | A slope of 1 level per cell, which piles and | Explanation: a consequence of V-TERRAIN.002, V-TERRAIN.006 and V-TERRAIN.008 for the angle of a drawn slope; case 6 checks the angle along a row and along a slanted line |
| §3.2 | The simulation counts whole cells and whole levels; the ratio | V-TERRAIN.002, V-TERRAIN.003 |
| §3.2 | The map's width in cells along a row and its height | Other file: `W1-terrain.md` states the width and the height of the map, W-TERRAIN.004 |
| §3.2 | A unit crosses a map at 2 cells/s (§10.5), so | Other file: `U2-movement.md` states the time that a unit needs to cross a map |
| §3.2 | A map of 200 rows also takes 100 s to cross | Other file: `U2-movement.md` states the steps of a unit across rows |
| §3.2 | The smallest map is 128 cells along a row and as many rows | Other file: `F3-parameters-match-setup.md` states the smallest side of a map, F-SETUP.005 |
| §3.2 | The largest map is 512 cells along a row and as many rows | Other file: `F3-parameters-match-setup.md` states the largest side of a map, F-SETUP.005 |
| §3.2 | The map generator offers two kinds of map. | Other file: `F3-parameters-match-setup.md` states the kind of map as a setup value, F-SETUP.001 |
| §3.2 | On a symmetric map, every player's share of the map | Other file: `W7-map-generation.md` states the symmetric map |
| §3.2 | The shares are made equal by a half turn | Other file: `W7-map-generation.md` states the half turn and the mirrors |
| §3.2 | For the mirror across the middle column, every odd row | Other file: `W1-terrain.md` states the cells of the map, W-TERRAIN.005; the drawn terrain holds whether the odd rows are shorter by V-TERRAIN.004, and V-TERRAIN.005 draws the missing cell of a short row as a cell outside the map |
| §3.2 | The mirror across the middle column allows every height. | Other file: `W7-map-generation.md` states the heights of a symmetric map |
| §3.2 | The half turn and the mirror across the middle row allow | Other file: `F3-parameters-match-setup.md` states the heights that match setup offers |
| §3.2 | With full rows, a half turn needs an even number | Other file: `W7-map-generation.md` states the heights of a symmetric map |
| §3.2 | With the shorter odd rows, a half turn and a mirror | Other file: `W7-map-generation.md` states the heights of a symmetric map |
| §3.2 | A map for 4 players needs both mirrors and therefore | Other file: `W7-map-generation.md` states the map for 4 players |
| §3.2 | On a balanced map, the shares differ in shape, but | Other file: `W7-map-generation.md` states the balanced map |
| §3.2 | A player's share is the cells whose centres lie closer | Other file: `W7-map-generation.md` states the share of a player |
| §3.2 | The generator places the stone that sets the population target | Other file: `W7-map-generation.md` states where the generator places stone |
| §3.2 | Every generated map has a number. | Other file: `F3-parameters-match-setup.md` states the map number, F-SETUP.001 |
| §3.2 | The players see it and can enter it at | Other file: `F3-parameters-match-setup.md` states the map number as a setup value, F-SETUP.001 |
| §3.2 | The generator makes the same map again from that | Other file: `F3-parameters-match-setup.md` states the setup values from which the map is made, F-SETUP.010 |
| §3.2 | Each cell holds, for each level: | Other file: `W1-terrain.md` states the prisms of a cell, W-TERRAIN.007 |
| §3.2 | Material: soil, stone, metal ore, time crystal, or open space | Other file: `W1-terrain.md` states the five materials, W-TERRAIN.008 |
| §3.2 | For a prism that is rubble: the stone and | Other file: `W1-terrain.md` states the record of a rubble prism, W-TERRAIN.010 |
| §3.2 | Water: full or dry (§7.1). | Other file: `W2-water.md` states the water of a prism |
| §3.2 | Occupancy by a building, wall, or tunnel. | Other file: `S1-buildings.md` states the occupancy of a prism |
| §3.2 | Each player's map state: black, fog, or visible (§10.6). | Other file: `U5-sight-fog.md` states the map state of each player |
| §3.2 | Each surface cell also holds its fertility (§8.2), timber stock | Other file: `W1-terrain.md` states the fertility, the timber stock and the surface condition of a cell, W-TERRAIN.006 and W-TERRAIN.016 |
| §3.2 | A surface cell full of water is a channel cell | Other file: `W3-channels.md` states the channel cell |
| §3.2 | Structural support is not stored either: it follows from the | Other file: `W6-structural-support.md` states that support is computed from the prisms of each column |
| §3.2 | Movement speed follows from slope (§10.5), mud, and water (§7.3), | Other file: `U2-movement.md` states the movement speed on a cell |
| §3.2 | Godot draws the terrain smoothed. | V-TERRAIN.004, V-TERRAIN.005, V-TERRAIN.006, V-TERRAIN.007, V-TERRAIN.008, V-TERRAIN.009, V-TERRAIN.018, V-TERRAIN.025, V-TERRAIN.026 |
| §3.2 | The simulation stays discrete and deterministic (§19.4). | Other file: `F1-numbers-time-jobs.md` states that the simulation holds whole numbers and fixed-point numbers only, F-FIX.001, and that two runs agree in every bit, F-TICK.031 |
| §18.4 | Ground is greyscale by elevation. | V-TERRAIN.010 |
| §18.4 | The ground's lightness states its elevation: darkest grey at | V-TERRAIN.010, V-TERRAIN.016, V-TERRAIN.017 |
| §18.4 | Neither end is pure black or white. | V-TERRAIN.011 |
| §18.4 | Hue is left to the unit symbols, so coloured | V-TERRAIN.023 |
| §18.4 | Water is crystal clear, like spring water over limestone | V-TERRAIN.012, V-TERRAIN.019, V-TERRAIN.020, V-TERRAIN.021 |
| §18.4 | Within that grey, terrain uses a stylized material system | V-TERRAIN.012, V-TERRAIN.013, V-TERRAIN.014, V-TERRAIN.016 |
| §18.4 | Soil. | V-TERRAIN.014 |
| §18.4 | Stone. | V-TERRAIN.014 |
| §18.4 | Metal ore. | V-TERRAIN.014 |
| §18.4 | Time crystal. | V-TERRAIN.014 |
| §18.4 | Excavated ground. | V-TERRAIN.015, V-TERRAIN.016 |
| §18.4 | Rubble: a surface prism of any material that records | V-TERRAIN.014 |
| §18.4 | Fertile farmland. | V-TERRAIN.014 |
| §18.4 | Depleted farmland. | V-TERRAIN.014 |
| §18.4 | Water. | V-TERRAIN.019, V-TERRAIN.020, V-TERRAIN.022 |
| §18.4 | Mud. | V-TERRAIN.014 |
| §18.4 | A player recognizes terrain changes without interface labels. | V-TERRAIN.009, V-TERRAIN.024 |
| §18.5 | The views let a player watch and command the underground | Other file: `V1-camera-views.md` states the views |
| §18.5 | Every view obeys sight (§10.6): it never shows a cell | Other file: `V1-camera-views.md` states the views; the drawn ground shows nothing that the map state hides by V-TERRAIN.005 and V-TERRAIN.018 |
| §18.5 | The default view shows the world from above, with ground | Other file: `V1-camera-views.md` states the surface view |
| §18.5 | Ground above underground cells that the player has seen is | Other file: `V1-camera-views.md` states the see-through ground |
| §18.5 | The player switches between three settings: | Other file: `V1-camera-views.md` states the settings of the see-through ground |
| §18.5 | Graded (default) \| Above every underground cell the player has seen | Other file: `V1-camera-views.md` states the setting "Graded" |
| §18.5 | In sight only \| Only above underground cells that are visible now. | Other file: `V1-camera-views.md` states the setting "In sight only" |
| §18.5 | Off \| Nowhere. | Other file: `V1-camera-views.md` states the setting "Off" |
| §18.5 | Black cells never show through in any setting. | Other file: `V1-camera-views.md` states the see-through ground |
| §18.5 | Consequence: a player can follow a tunnel raid and | Explanation: a consequence of the see-through ground |
| §18.5 | An enemy tunnel shows through only once the player has | Explanation: a consequence of the see-through ground and of the map state |
| §18.5 | A level view cuts the world horizontally at one elevation | Other file: `V1-camera-views.md` states the level views |
| §18.5 | The cut level is drawn sharp, with the grid of hexagonal | V-TERRAIN.029, V-TERRAIN.030 |
| §18.5 | The player picks the cut with the number keys: | Other file: `V1-camera-views.md` states the keys of the level views |
| §18.5 | 1 to 7 cut at level −1 to −7. | Other file: `V1-camera-views.md` states the keys of the level views |
| §18.5 | Holding U with 1 to 7 cuts at level +1 to +7. | Other file: `V1-camera-views.md` states the keys of the level views |
| §18.5 | 0 returns to the surface view. | Other file: `V1-camera-views.md` states the keys of the level views |
| §18.5 | Holding two or more number keys together for 1 s | Other file: `V1-camera-views.md` states several levels at once; the grid plane of such a view is that of V-TERRAIN.029 |
| §18.5 | Every other level is hidden entirely; the levels shown keep | Other file: `V1-camera-views.md` states several levels at once; their greys are those of V-TERRAIN.010 |
| §18.5 | With U held, the same works for levels above ground. | Other file: `V1-camera-views.md` states several levels at once |
| §18.5 | A single key pressed alone acts at once, as above. | Other file: `V1-camera-views.md` states several levels at once |
| §18.5 | The player switches between three styles of level view: | Other file: `V1-camera-views.md` states the styles of level view |
| §18.5 | Cut with faded depth (default) \| The cut level sharp | Other file: `V1-camera-views.md` states the style "Cut with faded depth" |
| §18.5 | Cut level only \| The cut level and nothing else. | Other file: `V1-camera-views.md` states the style "Cut level only" |
| §18.5 | All levels \| Every open underground cell at once, with no cut. | Other file: `V1-camera-views.md` states the style "All levels"; it has no grid plane by V-TERRAIN.029 |
| §18.5 | A level view above ground cuts through towers and other | Other file: `V1-camera-views.md` states the level views above ground |
| §18.5 | Inside its own structures the player sees the units on | Other file: `V1-camera-views.md` states what a level view shows inside structures |
| §18.5 | An enemy structure shows only its outside, because units inside | Other file: `V1-camera-views.md` states what a level view shows inside structures |
| §18.5 | Selection and orders work in every view. | Other file: `V5-orders-drawing-tools.md` states the orders in every view |
| §18.5 | Digging orders and underground wall placement apply to cells of | V-TERRAIN.028, V-TERRAIN.031 |
| §18.5 | A unit ordered to a cell on another level finds | Other file: `U2-movement.md` states the route of a unit |
| §18.5 | The view never changes by itself when the player selects | Other file: `V1-camera-views.md` states the view of a selected unit |
| §18.5 | One key switches to a level view cut at the | Other file: `V1-camera-views.md` states the view of a selected unit |
| §18.5 | Each underground cell is drawn by its map state: | Other file: `V1-camera-views.md` states the cut level; the drawn ground follows the map state by V-TERRAIN.004 and V-TERRAIN.005 |
| §18.5 | Visible: its material, any deposit, open space, water, walls | Other file: `V3-units-buildings-look.md` states how walls, foundations and units are drawn; the material, the open space and the water of a seen prism are drawn by V-TERRAIN.005, V-TERRAIN.014 and V-TERRAIN.019 |
| §18.5 | Fog: its material, deposit, open space and structures as | Other file: `V3-units-buildings-look.md` states how structures are drawn; the drawn terrain keeps what the player saw last by V-TERRAIN.004 |
| §18.5 | Black: a plain dark fill, the same for every material. | V-TERRAIN.018 |
| §18.5 | An underground cell's material and any deposit in it become | Other file: `U5-sight-fog.md` states when a prism becomes known |
| §18.5 | With prospecting (§8.6), cells up to 2 cells from | Other file: `U5-sight-fog.md` states what prospecting makes known |
| §18.5 | Before that, the cell is black, even directly under | Other file: `U5-sight-fog.md` states the black map state |
| §18.5 | Consequence: where to dig is a guess until scouting tunnels | Explanation: a consequence of the discovery of geology |
| §18.5 | A player cannot see in advance whether stone or ore | Explanation: a consequence of the discovery of geology |
| §18.5 | All views share one camera position and one cell grid | Other file: `V1-camera-views.md` states the camera of the views; every view draws a cell at the place of V-TERRAIN.001 |
| §18.5 | The level view shows: | Other file: `V1-camera-views.md` states what a level view shows |
| §18.5 | Tunnel connections. | Other file: `V1-camera-views.md` states what a level view shows; the drawn ground shows open prisms by V-TERRAIN.008 |
| §18.5 | Underground walls. | Other file: `V3-units-buildings-look.md` states how walls are drawn |
| §18.5 | Water levels. | V-TERRAIN.019 |
| §18.5 | Flooded passages. | V-TERRAIN.022 |
| §18.5 | Foundations. | Other file: `V3-units-buildings-look.md` states how foundations are drawn |
| §18.5 | Excavated support areas. | V-TERRAIN.015 |
| §18.5 | Every key is rebindable. | Other file: `V7-menus-setup-screen.md` states the rebinding of keys |
| §18.5 | The number keys are taken by level views, so F1 | Other file: `V5-orders-drawing-tools.md` states the control groups |
| §18.6 | Water flow direction is visible. | V-TERRAIN.021 |
| §18.6 | Each channel state has its own look: | V-TERRAIN.014, V-TERRAIN.019 |
| §18.6 | Filled with water. | V-TERRAIN.019, V-TERRAIN.020, V-TERRAIN.022 |
| §18.6 | Drained. | Question: Q-V2-004 |
| §18.6 | Muddy. | V-TERRAIN.014 |
| §18.6 | Recovered. | V-TERRAIN.014 |
| §18.6 | Flooding is clearly visible, in tunnels and underground buildings | V-TERRAIN.019, V-TERRAIN.022 |
| §18.9 | Long walls, tunnels, and dug volumes are drawn as | Other file: `V5-orders-drawing-tools.md` states the drawing tools |
| §18.9 | Every drawing tool shows a ghost of the result before | Other file: `V5-orders-drawing-tools.md` states the ghost of a drawing tool |
| §18.9 | Cells the order cannot use show red. | Other file: `V5-orders-drawing-tools.md` states the ghost of a drawing tool |
| §18.9 | Cells whose geology is still unknown (§18.5) show as unknown | Other file: `V5-orders-drawing-tools.md` states the ghost of a drawing tool |
| §18.9 | Holding Shift adds the shape to the end of | Other file: `V5-orders-drawing-tools.md` states the worker queue of a shape |
| §18.9 | Escape cancels; Backspace removes the last point placed. | Other file: `V5-orders-drawing-tools.md` states the keys of a drawing tool |
| §18.9 | The player clicks points along the line the wall | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | Each click places a node (§5.1): a tower, or | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | Clicking an existing node connects to it instead of placing | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | Walls join the nodes in order. | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | Clicking the first node closes the loop; Enter or a | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | While drawing, the mouse wheel sets the height of the | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | Each segment keeps its own height (§5.2), which the player | Other file: `V5-orders-drawing-tools.md` states the wall tool |
| §18.9 | The player first sets the tunnel's width and height with | Other file: `V5-orders-drawing-tools.md` states the tunnel tool |
| §18.9 | The player then clicks the start, on the surface for | Other file: `V5-orders-drawing-tools.md` states the tunnel tool |
| §18.9 | The number keys (§18.5) set the level of the next | Other file: `V5-orders-drawing-tools.md` states the tunnel tool |
| §18.9 | Enter ends the tunnel. | Other file: `V5-orders-drawing-tools.md` states the tunnel tool |
| §18.9 | In a level view, the player drags a rectangle on | Other file: `V5-orders-drawing-tools.md` states the excavation tool |
| §18.9 | The rectangle snaps as the player drags it: its top | Other file: `V5-orders-drawing-tools.md` states the excavation tool |
| §18.9 | The volume holds every cell whose centre lies inside the | Other file: `V5-orders-drawing-tools.md` states the excavation volume; the centre of a cell is that of V-TERRAIN.001 |
| §18.9 | The ghost is labelled with its size and volume, for | Other file: `V5-orders-drawing-tools.md` states the label of the ghost |
| §18.9 | Workers dig every soil cell in the volume. | Other file: `X1-digging-tunnels.md` states the digging of a volume |
| §18.9 | Stone, ore, and crystal cells are left in place unless | Other file: `X1-digging-tunnels.md` states the mining of a volume |
| §18.9 | The same tool, with F held, fills a volume with | Other file: `V5-orders-drawing-tools.md` states the fill tool |
| §18.9 | A trench dug to water fills and becomes a channel | Other file: `W3-channels.md` states the channel |
| §18.9 | Consequence: a player can lay out a ring of walls | Explanation: a consequence of the drawing tools |

## 4. State

This file stores no value.

## 5. Rules

### V-TERRAIN.001

Drawing coordinates are the coordinates of the three-dimensional scene in which Godot draws a match: the Godot axis Y points up, and one unit of length of Godot is one cell width. The centre of the cell with the column number c and the row number r (W-TERRAIN.005) is the point of the plane of the axes X and Z whose coordinate X is c, plus one half if r is odd, and whose coordinate Z is r multiplied by the row spacing (V-TERRAIN.002); this holds for every pair of a column number and a row number, a cell outside the map (W-TERRAIN.019) included. A corner of a cell is the mean of the centres of the cell and of two of its neighbouring positions (V-TERRAIN.027) that are neighbouring positions of each other, so a cell has six corners; the hexagon of the cell is the figure in the plane of the axes X and Z that joins its six corners in the order in which they follow each other around its centre. The prism of the cell at the level z occupies the solid whose section at each coordinate Y from the product of z minus 1 and the drawn level height (V-TERRAIN.002) to the product of z and the drawn level height is the hexagon of the cell; the centre of the prism is the point above the centre of the cell at the coordinate Y equal to the product of z minus one half and the drawn level height. The same holds for the prisms of the shape grid that are no prisms of the map (V-TERRAIN.005). The top of a ground prism at the level 0, the nominal ground surface, thus lies at the coordinate Y equal to 0.

Origin: GDD §3.2

### V-TERRAIN.002

A Godot floating-point number in this file is a binary floating-point number of double precision as the standard of the IEEE for floating-point arithmetic defines it, and a conversion to it rounds to the nearest such number, of two nearest to the one whose last bit is 0. A value that the scripts hand to a mesh or to a shader is converted in the same way to the nearest binary floating-point number of single precision, and a shader computes in single precision. The drawn level height is the Godot floating-point number nearest to the decimal text of the key `value` of the entry param:terrain.level.height_fraction (F-PARAM.001), in cell widths. The row spacing is the Godot floating-point number nearest to the decimal text of the key `value` of the entry param:terrain.row.spacing_fraction, in cell widths. The scripts of the Godot project convert the column number, the row number and the level of a prism to Godot floating-point numbers only to form drawing coordinates (V-TERRAIN.001) and to find the cell of a point (V-TERRAIN.028, V-TERRAIN.031), and they apply the drawn level height and the row spacing only there. No rule of the simulation reads the drawn level height, the row spacing or a drawing coordinate.

Origin: GDD §3.2

### V-TERRAIN.003

The build of the library `crates/godot-bridge` (N-BRIDGE.001) reads the parameter file of the build (F-PARAM.001) and writes the file `godot/generated/terrain_parameters.gd` before Godot loads the project. The file holds one constant for each parameter that the section "Parameters" of this file lists, and no constant of another parameter: the name of the constant is the identifier of the parameter in capital letters, with each dot replaced by an underscore, and its value is the decimal text of the key `value` of the entry, which Godot reads as the floating-point number with the smallest distance from it. The scripts and shaders of this file read each of these parameters from this file and from no other place. A changed set of a setup (F-PARAM.005) changes no constant of the file, and the bridge hands no constant of it to the simulation.

Origin: GDD §3.2

### V-TERRAIN.004

While the match scene is shown, the game process keeps the drawn terrain, and the scripts of this file read the terrain of the match from the drawn terrain and from nothing else. The drawn terrain holds: (a) the map width, the map height, and whether every row with an odd row number holds one cell fewer than a row with an even row number (the value of `terrain.short_odd_rows`, W-TERRAIN.024); (b) for each cell of the map, the map state of its surface cell, one of black, fog and visible, and, for a surface cell that is not black, the terrain elevation of the cell, its surface condition, one of ordinary, farmland and mud, and its fertility; (c) for each prism of each cell of the map, its map state, one of black, fog and visible, and, for a prism that is not black, its material (W-TERRAIN.008), whether it is a rubble prism (W-TERRAIN.010), whether it is full of water and, for a prism full of water, its flow direction, one of: none, toward the east, the west, the upper right, the upper left, the lower right and the lower left neighbouring cell (V-TERRAIN.027), upward and downward. `N2-player-views.md` states the view entries from which the game process sets these values, in the frame (N-BRIDGE.005) in which a view arrives; a cell or a prism in fog holds the values that the player saw last. In the rules of this file a cell of the map and a cell outside the map are those of W-TERRAIN.005 and W-TERRAIN.019, formed from the three values of (a) in place of `terrain.map_width`, `terrain.map_height` and `terrain.short_odd_rows`.

Origin: GDD §3.2

### V-TERRAIN.005

The shape grid is the set of prisms whose column number is from 0 minus 1 to the map width, whose row number is from 0 minus 1 to the map height, and whose level is from param:terrain.level.min minus 1 to param:terrain.level.max plus 1. Each prism of the shape grid is solid or open, by the first of these that holds. (a) A prism of a cell outside the map (W-TERRAIN.019) is open. (b) A prism at the level param:terrain.level.max plus 1 is open. (c) A prism at the level param:terrain.level.min minus 1 is solid. (d) A prism whose map state is fog or visible is solid if its material is soil, stone, metal ore or time crystal, and open if its material is open space. (e) A black prism of a cell whose surface cell is black is solid if its level is at most 0, and open otherwise. (f) A black prism of a cell whose surface cell is not black is solid if its level is at most the terrain elevation that the drawn terrain holds for the cell, and open otherwise. The shape neighbours of a prism of the shape grid are the prisms of the shape grid directly above it, directly below it, and at its level in each of its six neighbouring positions (V-TERRAIN.027); unlike its face neighbours, they include prisms of cells outside the map and prisms of the levels param:terrain.level.min minus 1 and param:terrain.level.max plus 1.

Origin: GDD §3.2
Question: Q-V2-001
Question: Q-V2-006

### V-TERRAIN.006

A group is a set of six prisms of the shape grid: the prisms of three cells that are neighbouring positions of each other (V-TERRAIN.027), at the level z and at the level z plus 1. The three cells share one corner (V-TERRAIN.001); that corner and z name the group, and z is the level of the group. An edge of a group joins the centres (V-TERRAIN.001) of two of its prisms that lie in one cell or at one level, so a group has nine edges. A crossing edge joins the centre of a solid prism to the centre of an open prism (V-TERRAIN.005). A group with at least one crossing edge has one vertex, and a group without a crossing edge has none. The vertex is the mean of the midpoints of the crossing edges, formed in this order, so that every build that forms it, in every chunk (V-TERRAIN.009), gives it the same coordinates to the last bit. (a) The doubled column of a prism with the column number c and the row number r is twice c, plus 1 if r is odd. (b) With n the count of crossing edges of the group, SX is the sum, over the crossing edges, of the doubled columns of the two prisms of the edge; SR is the sum, over the crossing edges, of the row numbers of the two prisms of the edge; SY is the sum, over the crossing edges, of the levels of the two prisms of the edge minus 1. SX, SR, SY and n are whole numbers, summed exactly as whole numbers, so that the order of the crossing edges does not change them. (c) Each of SX, SR, SY and n is converted to a Godot floating-point number (V-TERRAIN.002). The coordinate X of the vertex is SX divided by the product of n and four; its coordinate Z is SR multiplied by the row spacing, and the product divided by the product of n and two; its coordinate Y is SY multiplied by the drawn level height, and the product divided by the product of n and two. Each operation is one operation of Godot floating-point numbers, in the order stated. (d) V-TERRAIN.007 then adds the raise of a ceiling to Y as the last operation, and the scripts hand X, Y and Z to the mesh as the nearest numbers of single precision (V-TERRAIN.002).

Origin: GDD §3.2
Question: Q-V2-001

### V-TERRAIN.007

An underground run is a set of open prisms of one cell of the map at consecutive levels, each of them underground (V-TERRAIN.014), whose lowest prism has a solid prism directly below it and whose highest prism has a solid prism directly above it; its height is the count G of its prisms, and its ceiling pair is its highest prism together with the solid prism directly above it. The drawn height of the run is param:opening.draw.height_base plus param:opening.draw.height_per_level multiplied by G, in levels. If the drawn height is above G, the vertex of every group that holds both prisms of the ceiling pair is moved up along the axis Y by the drawn height minus G, multiplied by the drawn level height (V-TERRAIN.002), computed in Godot floating-point numbers in the order in which this rule states the operations. A vertex whose group holds the ceiling pairs of several runs is moved by the largest of these distances, and a vertex whose group holds no such ceiling pair is not moved.

Origin: GDD §18.2
Question: Q-V2-007

### V-TERRAIN.008

The drawn ground has one ground face for each two prisms of the shape grid that are shape neighbours (V-TERRAIN.005), of which one is solid and the other open (V-TERRAIN.005), and for which each group that holds both prisms lies wholly in the shape grid. The solid prism is the ground prism of the ground face, and the open prism is its open prism. Two prisms of one cell at the levels z and z plus 1 are held by six groups, those of the six corners of the cell at the level z, and the axis of their ground face is the level. Two prisms at the level z of two cells, of which one is a neighbouring position of the other, are held by four groups, those of the two corners that the two cells share at the levels z minus 1 and z, and the axis of their ground face is the line of the two cells (V-TERRAIN.027): the row if one cell is the east neighbouring position of the other, the rising line if one is the upper right neighbouring position of the other, and the falling line if one is the lower right neighbouring position of the other. The vertices (V-TERRAIN.006, V-TERRAIN.007) of these groups, taken in the order in which the groups follow each other around the line that joins the centres of the two prisms, are the vertices of the ground face, and their mean is its centre point. The ground face is drawn as the triangles that join its centre point to each two of its vertices that follow each other in that order, the last and the first vertex included; a triangle whose three points lie on one line is not drawn. The front face of each triangle is its side toward the open prism, and Godot draws the front face only. The drawn ground has no other face.

Origin: GDD §3.2
Question: Q-V2-001

### V-TERRAIN.009

The drawn ground and the water faces (V-TERRAIN.019) are divided into chunks. The cells of the chunk (i, j) are the cells of the map whose column number divided by param:terrain.chunk.side and rounded down is i and whose row number divided by param:terrain.chunk.side and rounded down is j, so that a chunk is a range of columns and a range of rows. The chunk holds each ground face whose ground prism is a prism of one of its cells, and each water face of a prism of one of its cells. When a value of the drawn terrain (V-TERRAIN.004) of a cell or of one of its prisms changes in a frame, the game process builds again every chunk that holds that cell or one of its neighbouring cells (V-TERRAIN.027).

Origin: GDD §3.2
Question: Q-V2-001

### V-TERRAIN.010

A grey is a ratio from 0, black, to 1, white. The colour of the grey g has the red, the green and the blue g in the colour space sRGB, and a pixel of the picture that shows it holds in each of its three colour channels g multiplied by the largest value of the channel, rounded to the nearest whole number, and of two nearest to the higher. The level grey of the level z is param:terrain.grey.lowest_fraction plus the product of param:terrain.grey.step_fraction and the difference z minus param:terrain.level.min. The level of a ground face is the level of its ground prism.

Origin: GDD §18.4
Question: Q-V2-002

### V-TERRAIN.011

The build of the library `crates/godot-bridge` (V-TERRAIN.003) fails and produces no program if one of these holds. (a) The sum of the level grey (V-TERRAIN.010) of the level param:terrain.level.max and param:terrain.pattern.amplitude_fraction, the lightest ground grey, is at least 1. (b) param:terrain.black.grey_fraction is below 0. (c) param:terrain.black.grey_fraction is at least the product of param:terrain.light.shade_factor and the difference param:terrain.grey.lowest_fraction minus param:terrain.pattern.amplitude_fraction. (d) The value of the decimal text of param:terrain.chunk.side is no whole number, or is below 1. (e) param:terrain.level.height_fraction or param:terrain.row.spacing_fraction is at most 0. (f) param:terrain.light.shade_factor is above 1. (g) param:terrain.water.opacity_fraction or param:terrain.water.overlay_fraction is below 0 or above 1. (h) param:terrain.grid.line_width is at most 0. (i) param:terrain.grid.grey_fraction is at most the lightest ground grey of (a), or above 1. (j) param:terrain.grid.opacity_fraction is at most 0 or above 1. The build computes each check exactly, on the values of the decimal texts of the keys `value` of the entries, with no rounding.

Origin: GDD §3.2, §18.4, §18.5
Question: Q-V2-002
Question: Q-V2-005
Question: Q-V2-006

### V-TERRAIN.012

Each of ten states of the ground and the water has one pattern: an image file in the folder `godot/terrain/patterns/` of the Godot project. The files are `soil.png` for soil, `stone.png` for stone, `metal_ore.png` for metal ore, `time_crystal.png` for time crystal, `excavated_ground.png` for excavated ground, `rubble.png` for rubble, `fertile_farmland.png` for fertile farmland, `depleted_farmland.png` for depleted farmland, `water.png` for water and `mud.png` for mud. In each pixel of a pattern the red, the green and the blue are equal. The pattern value of a pixel is its red divided by the largest value of its colour channel, a ratio from 0 to 1. Every pixel of `excavated_ground.png` has the pattern value 0 or 1.

Origin: GDD §18.4

### V-TERRAIN.013

The pattern coordinates of a point of a ground face or of a water face are two ratios u and v, each from 0 to 1, formed from the drawing coordinates X, Y and Z of the point by the axis of the face (V-TERRAIN.008). For the level, u is formed from X and v from Z. For the row, the rising line and the falling line, u is formed from the sum of X multiplied by 0 minus Dz and Z multiplied by Dx, and v from Y, where Dx and Dz are the coordinates X and Z of the vector from the centre of a cell to the centre of its east, its upper right or its lower right neighbouring position (V-TERRAIN.001, V-TERRAIN.027), in this order of the three axes. Each of u and v is the value it is formed from minus the largest whole number that is not above that value. The axis of a water face is formed from its prism and the neighbour toward which it faces (V-TERRAIN.019) as V-TERRAIN.008 forms the axis of a ground face from its two prisms. The pattern value of a pattern at a point is read at the pattern coordinates of the point, where u counts along the width of the image from its left edge and v along its height from its top edge, with linear filtering between pixels and with repetition across the edges of the image, so that a pattern covers one cell width in each direction and repeats.

Origin: GDD §18.4

### V-TERRAIN.014

The drawn elevation of a cell of the map is the terrain elevation that the drawn terrain holds for it if its surface cell is not black, and 0 if its surface cell is black; the drawn elevation of a cell outside the map is param:terrain.level.min minus 1. An open prism of the shape grid is in the open air if its level is above the drawn elevation of its cell, and underground otherwise. Each ground face has one pattern, by the first of these that holds. (a) The ground face has the dark fill (V-TERRAIN.018): it has no pattern. (b) The surface cell of the cell of the ground prism is not black, the level of the ground prism is the drawn elevation of that cell, the open prism of the ground face is in the open air, and the surface condition of that cell is farmland: the pattern of fertile farmland if the fertility of the cell is at least 1, and the pattern of depleted farmland if it is below 1. (c) The same holds as in (b), with the surface condition mud in place of farmland: the pattern of mud. (d) The ground prism is a rubble prism: the pattern of rubble. (e) Otherwise the pattern of the material of the ground prism: soil, stone, metal ore or time crystal.

Origin: GDD §18.4
Question: Q-V2-003
Question: Q-V2-004

### V-TERRAIN.015

A ground face whose open prism is underground (V-TERRAIN.014) carries the excavated mark, and no other ground face carries it.

Origin: GDD §18.4
Question: Q-V2-003

### V-TERRAIN.016

The ground grey of a point of a ground face that has no dark fill (V-TERRAIN.018) is formed in this order. (a) p is the pattern value of the pattern of the ground face (V-TERRAIN.014) at the point (V-TERRAIN.013); if the ground face carries the excavated mark (V-TERRAIN.015) and the pattern value of the pattern of excavated ground at the point is 1, p is 0 instead. (b) The base grey is the level grey of the level of the ground face (V-TERRAIN.010), plus param:terrain.pattern.amplitude_fraction multiplied by p, minus param:terrain.pattern.amplitude_fraction multiplied by the difference 1 minus p. (c) The ground grey is the base grey multiplied by the light factor (V-TERRAIN.017) of the triangle that holds the point. The shaders compute it in single precision (V-TERRAIN.002). The point is drawn with the colour of its ground grey (V-TERRAIN.010) if its open prism is not full of water; V-TERRAIN.022 holds otherwise.

Origin: GDD §18.4
Question: Q-V2-002
Question: Q-V2-003

### V-TERRAIN.017

The direction toward the sun is the vector of length 1 whose angle above the plane of the axes X and Z is param:terrain.sun.elevation_angle, and whose part in that plane makes the angle param:terrain.sun.azimuth_angle with the axis X, measured from the axis X toward the axis Z. The normal of a triangle of the drawn ground or of a water face is the vector of length 1 perpendicular to it that points from its back face to its front face. The light factor of a triangle or of a water face is 1 if the angle between its normal and the direction toward the sun, in degrees, rounded to the nearest whole number and of two nearest to the higher, is at most param:terrain.light.band_angle, and param:terrain.light.shade_factor otherwise.

Origin: GDD §18.4
Question: Q-V2-002

### V-TERRAIN.018

A ground face has the dark fill if its ground prism is black, or if its ground prism lies at the level param:terrain.level.min minus 1. Each point of a ground face with the dark fill is drawn with the colour of the grey param:terrain.black.grey_fraction (V-TERRAIN.010); no pattern, no light factor and no water changes it.

Origin: GDD §18.5
Question: Q-V2-006

### V-TERRAIN.019

A prism of the map that the drawn terrain holds as full of water has one water face toward each of its eight shape neighbours (V-TERRAIN.005) that is open (V-TERRAIN.005) and is not full of water. The water face is the face of its prism (V-TERRAIN.001) that it shares with that neighbour: for a prism of a neighbouring position at the same level, the rectangle above the side of its hexagon between the two corners that the two cells share; for the prism directly above or directly below, the hexagon of its cell at the top or at the bottom of its prism. The front face of a water face is its side toward the neighbour, and Godot draws the front face of a water face only. A prism full of water has no water face toward a solid prism and none toward a prism full of water, a prism of a cell outside the map counts as open and not full of water, and no other prism has a water face.

Origin: GDD §18.4
Question: Q-V2-005

### V-TERRAIN.020

The water grey at a point of a water face, or of a ground face whose open prism is full of water, is the pattern value of the pattern of water at the flowing pattern coordinates of the point (V-TERRAIN.021), multiplied by the light factor (V-TERRAIN.017) of the water face or of the triangle that holds the point. A point of a water face is drawn with the colour of the grey: its water grey multiplied by param:terrain.water.opacity_fraction, plus the grey behind it multiplied by the difference 1 minus param:terrain.water.opacity_fraction, where the grey behind it is the grey with which the picture shows the nearest point behind the water face along the line of sight.

Origin: GDD §18.4
Question: Q-V2-005

### V-TERRAIN.021

The flowing pattern coordinates of a point of a water face, or of a ground face whose open prism is full of water, are the pattern coordinates (V-TERRAIN.013) of the point P minus D, for the axis of its face. D is the vector of the flow direction of the prism full of water, the prism of the water face or the open prism of the ground face, multiplied by the flow distance. The vector of a flow direction toward a neighbouring cell is the vector from the centre of a cell to the centre of its neighbouring position of that name (V-TERRAIN.001, V-TERRAIN.027), with the coordinate Y equal to 0; the vector of upward is (0, 1, 0), that of downward (0, 0 minus 1, 0), and that of none (0, 0, 0). The flow distance is param:terrain.water.flow_speed multiplied by the time in seconds since the match scene was first shown: the reading of the clock of N-BRIDGE.006 in the present frame minus its reading in the frame in which the match scene was first shown, a count of nanoseconds, divided by one thousand million. The scripts compute D in Godot floating-point numbers (V-TERRAIN.002) and hand a shader only the shift of D: for the axis of the face, the two values from which V-TERRAIN.013 forms u and v, formed from D in place of the point, each reduced to its part after the decimal point (the value minus the largest whole number that is not above it). The shader forms u and v of the point from the values formed from P, each minus its reduced shift, before the reduction of V-TERRAIN.013; because each value is linear in the coordinates and V-TERRAIN.013 keeps only the part after the decimal point, this gives the pattern coordinates of P minus D.

Origin: GDD §18.6
Question: Q-V2-005

### V-TERRAIN.022

A point of a ground face that has no dark fill (V-TERRAIN.018) and whose open prism is full of water is drawn with the colour of the grey: its ground grey (V-TERRAIN.016) multiplied by the difference 1 minus param:terrain.water.overlay_fraction, plus its water grey (V-TERRAIN.020) multiplied by param:terrain.water.overlay_fraction. This holds for an open prism in the open air and for an underground open prism alike, in a tunnel, a chamber or the space of an underground building.

Origin: GDD §18.6
Question: Q-V2-005

### V-TERRAIN.023

Every colour that the scripts and shaders of this file draw has equal red, green and blue: the drawn ground, the dark fill, the water and the grid lines carry no hue.

Origin: GDD §18.4

### V-TERRAIN.024

The scripts and shaders of this file draw no text and no symbol: the drawn ground and the water faces show each state of the terrain by their shape, their grey and their pattern alone.

Origin: GDD §18.4

### V-TERRAIN.025

The game process keeps these values outside the library `crates/sim`, and no other value of this file: the drawn terrain (V-TERRAIN.004), the chunks as they were built (V-TERRAIN.009), and the reading of the clock in the frame in which the match scene was first shown (V-TERRAIN.021). None of these values is a state value: no section "State" lists it, the state registry (F-STATE.002) has no entry for it, no snapshot holds it, no rule of the simulation reads it, and a rewind changes the drawn terrain only through the views that follow the rewind.

Origin: GDD §3.2

### V-TERRAIN.026

The game process builds a chunk (V-TERRAIN.009) on a thread other than the thread on which Godot draws, from a copy of the values of the drawn terrain (V-TERRAIN.004) that the build reads, taken in the frame (N-BRIDGE.005) in which the build starts; a value that a later view changes while the build runs does not change that build. The chunks that the changes of one frame build again form the set of that frame, and their builds start in that frame. Godot draws each chunk as it was built before until a set that holds it is replaced, and draws no chunk that has no earlier build. A set is replaced in the first frame in which the builds of all its chunks are complete and every set of an earlier frame is replaced or is replaced in the same frame. In that frame each chunk of the set is replaced by its new build; sets replaced in one frame are applied in the order of their frames, so that of two builds of one chunk the build of the later frame is drawn.

Origin: GDD §3.2
Question: Q-V2-001

### V-TERRAIN.027

The scripts of this file compute the axial coordinates of a cell as W-TERRAIN.020 states them, and the neighbouring positions of a cell with their names east, west, upper right, upper left, lower right and lower left as W-TERRAIN.021 states them, for every pair of a column number and a row number, a cell outside the map (W-TERRAIN.019) included. Around a cell, its neighbouring positions follow each other in the order east, lower right, lower left, west, upper left, upper right.

Origin: GDD §3.2

### V-TERRAIN.028

The cell of a point with the drawing coordinates X and Z is formed in this order. (a) rf is Z divided by the row spacing (V-TERRAIN.002), and qf is X minus one half of rf. (b) a is qf, b is rf, and d is 0 minus qf minus rf. (c) Each of a, b and d is rounded to the nearest whole number, and of two nearest to the higher, which gives A, B and D. (d) If the sum of A, B and D is not 0, the one of A, B and D that differs most from the value it was rounded from is replaced by 0 minus the sum of the other two; of several that differ by the same amount, the first in the order A, B, D is replaced. (e) The cell of the point is the cell with the axial coordinates (A, B) (V-TERRAIN.027): its row number is B, and its column number is A plus B halved and rounded down. The scripts compute (a) to (d) in Godot floating-point numbers (V-TERRAIN.002). The cell of a point can be a cell outside the map (W-TERRAIN.019).

Origin: GDD §18.5

### V-TERRAIN.029

The grid plane of a level view is the plane in which the coordinate Y is the product of z and the drawn level height (V-TERRAIN.002), where z is the level at which the view cuts or, for a view that shows several levels at once, the highest level that it shows. A level view in the style "All levels" and the surface view have no grid plane. While a level view with a grid plane is shown, Godot draws its grid lines: the points of the grid plane whose distance in that plane from the nearest side of the hexagon (V-TERRAIN.001) of a cell of the map is at most one half of param:terrain.grid.line_width. A side of a hexagon is the line between two of its corners that follow each other. Where a grid line and a ground face or a water face lie on one line of sight, the picture shows the grid line, whichever of the two is nearer to the camera; where a grid line and a figure that `V3-units-buildings-look.md` draws lie on one line of sight, the picture shows the figure.

Origin: GDD §18.5
Question: Q-V2-009

### V-TERRAIN.030

A point of a grid line (V-TERRAIN.029) is drawn with the colour (V-TERRAIN.010) of the grey: param:terrain.grid.grey_fraction multiplied by param:terrain.grid.opacity_fraction, plus the grey behind it multiplied by the difference 1 minus param:terrain.grid.opacity_fraction, where the grey behind it is the grey with which the picture shows that point without the grid lines.

Origin: GDD §18.5

### V-TERRAIN.031

The pointer line is the half-line in drawing coordinates, a starting point (Ox, Oy, Oz) and a direction (Dx, Dy, Dz), that `V1-camera-views.md` forms from the camera and the place of the pointer on the screen. While a level view with a grid plane (V-TERRAIN.029) is shown, with the coordinate Y of the grid plane P, t is P minus Oy, divided by Dy; the point under the pointer has the coordinate X equal to Ox plus the product of t and Dx and the coordinate Z equal to Oz plus the product of t and Dz, computed in Godot floating-point numbers (V-TERRAIN.002) in this order. The cell under the pointer is the cell of that point (V-TERRAIN.028); `V5-orders-drawing-tools.md` applies digging orders and the placement of underground walls to it. If Dy is 0, or t is below 0, the pointer line does not meet the grid plane, and no cell is under the pointer.

Origin: GDD §18.5
Question: Q-V2-009

## 6. Parameters

- param:terrain.level.height_fraction
- param:terrain.row.spacing_fraction
- param:terrain.level.min
- param:terrain.level.max
- param:terrain.chunk.side
- param:terrain.grey.lowest_fraction
- param:terrain.grey.step_fraction
- param:terrain.pattern.amplitude_fraction
- param:terrain.black.grey_fraction
- param:terrain.sun.elevation_angle
- param:terrain.sun.azimuth_angle
- param:terrain.light.band_angle
- param:terrain.light.shade_factor
- param:terrain.water.opacity_fraction
- param:terrain.water.overlay_fraction
- param:terrain.water.flow_speed
- param:terrain.grid.line_width
- param:terrain.grid.grey_fraction
- param:terrain.grid.opacity_fraction
- param:opening.draw.height_base
- param:opening.draw.height_per_level

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

This file has no interaction.

## 9. Tests

A probe and a test parameter file are those that section 9 of `F1-numbers-time-jobs.md` defines. A test build of this file is a build of the Godot project and of the bridge with the parameter file `spec/params.toml`, unless the case names a test parameter file; the build writes the file of V-TERRAIN.003 from it.

**Terrain cases.** Every case except case 4 runs in Godot, in a scene of the test that holds the scripts and shaders of this file and no node `MatchBridge`. A case that reads no pixel runs Godot without a window. A case that reads a pixel draws its picture as the tool `tools/picture/render.sh` draws a scene (`docs/measurements/PP0-06.md`): under a virtual screen, with the renderer `gl_compatibility`, because Godot without a window draws no picture. The probe terrain stands in for the drawn terrain (V-TERRAIN.004): the test sets its values directly, and no view sets them. The tests in code are written when the Godot project exists. Case 4 starts the local match of the bridge cases of `N1-protocol-server-bridge.md` and needs the view entries of `N2-player-views.md`; its test in code is written when that file exists. Cases 29 and 37 draw a level view, which `V1-camera-views.md` defines, and case 37 places a probe figure that stands for a figure of `V3-units-buildings-look.md`; their tests in code are written when `V1-camera-views.md` exists. Whether the ten patterns are clearly distinguishable, whether the grid lines are thinner than the outlines of the unit symbols of `V3-units-buildings-look.md`, and whether the owner accepts the look of the ground, of the water and of the grid lines, is no case of this file: the owner judges it in the art test of gap `GP-01` (`PLAN.md` Part 1.2).

**The base probe terrain** of a map of w by h cells has the map width w and the map height h, and its odd rows are not shorter, so that every row holds w cells; every surface cell and every prism is visible; each cell holds the values that W-TERRAIN.006 gives a new cell: soil at every level from param:terrain.level.min to 0 and open space above 0, no rubble prism, the terrain elevation 0, the surface condition ordinary and the fertility 1; no prism is full of water. A case states its probe terrain as the base probe terrain and the prisms and cells that differ from it. A prism is named (c, r, z) by the column number, the row number and the level. "The prism (c, r, z) dug" means that the material of the prism is open space and that the terrain elevation of the cell is the level of its highest ground prism (W-TERRAIN.009). A black prism or a black surface cell holds no other value.

**Probe patterns.** In a test build each pattern of V-TERRAIN.012 is replaced by a probe pattern: an image of one pixel in a format of one floating-point channel, whose pattern value is the value that the case states for that pattern; where the case states none, the value is 0.5, and 0 for the pattern of excavated ground.

**The test clock.** In a test build the clock of N-BRIDGE.006 is a probe clock that the test sets. The match scene is first shown at the reading 0.

**What a test reads.** The test reads the drawn ground after every chunk is built: each ground face with its ground prism, its open prism, its axis, its vertices in their order, its pattern, its excavated mark and whether it has the dark fill, and each water face. Two groups (V-TERRAIN.006) are named in the cases: the group b(c, r, z) is the group of the level z whose three cells are the cell (c, r), its lower left and its lower right neighbouring position, the corner below the centre of the cell; the group e(c, r, z) is the group of the level z whose three cells are the cell (c, r), its east and its lower right neighbouring position. vertex_x_of_group_b_1_1_0 is the coordinate X of the vertex of the group b(1, 1, 0), and minus_1 in a name stands for 0 minus 1. A name that holds z_thirds is the coordinate Z divided by one third of the row spacing, so that the coordinate Z of the centre of the row r reads 3 r. A pattern is named by a number: 0 no pattern (the dark fill), 1 soil, 2 stone, 3 metal ore, 4 time crystal, 5 rubble, 6 fertile farmland, 7 depleted farmland, 8 mud. A material is named by the number of section 9 of `W1-terrain.md`: soil 0, stone 1, metal ore 2, time crystal 3, open space 4. A mark is 1 if the ground face carries it and 0 otherwise. The top face of the cell (c, r) is the ground face whose ground prism is the prism of that cell at its drawn elevation (V-TERRAIN.014) and whose open prism is the prism directly above it; the ceiling face and the floor face of an open prism are the ground faces whose open prism it is and whose ground prism lies directly above it or directly below it. A count of ground faces counts each ground face once. The crossing edges and the sums SX, SR and SY of a group are those of V-TERRAIN.006, which a script of the test reads from the function that forms the vertex.

**Tolerances.** The scripts and shaders compute in floating-point numbers, and the expected numbers are exact. A coordinate, a ratio or a grey that a test reads from the program passes if it differs from the expected number by at most 1/1000. A grey that a test reads from a pixel of the picture is the value of the red channel divided by its largest value, and passes if it differs from the expected number by at most one step of the channel. A count, a pattern number, a mark, a material number, a column number, a row number and the result of a build pass only if they equal the expected number.

**Pictures.** A case that reads a pixel draws the probe terrain with a camera of the test that looks straight down along the axis Y with an orthographic projection, onto a picture of 300 by 300 pixels that shows the square of the plane of the axes X and Z from X = -0.5 and Z = -0.5 to X = 2.5 and Z = 2.5, with nothing else in the scene and with the background grey 0.

### Case 1: the drawn level height and the row spacing

- Rules: V-TERRAIN.002
- Start: a test build
- Action: a script of the test reads the drawn level height and the row spacing
- Expected: drawn_level_height = 0.618 cell widths; computed V2.py
- Expected: level_height_of_the_gdd = 0.618 cell widths; GDD §3.2
- Expected: row_spacing = 0.866 cell widths; computed V2.py
- Expected: row_spacing_of_the_gdd = 0.866 cell widths; GDD §3.2

### Case 2: the prism of a cell

- Rules: V-TERRAIN.001, V-TERRAIN.002, V-TERRAIN.027
- Start: the base probe terrain of 4 by 4 cells
- Action: a script of the test forms the centres of the cells (2, 1), (2, 2) and (0, -1), the six corners of the cell (2, 1), the coordinates Y of the bottom and of the top of a prism at the level -3, and the coordinate Y of the top of the prism (0, 0, 3). The corners are named by their place around the centre: lower right, bottom, lower left, upper left, top and upper right
- Expected: centre_x_of_cell_2_1 = 2.5; computed V2.py
- Expected: centre_z_thirds_of_cell_2_1 = 3; computed V2.py
- Expected: centre_x_of_cell_2_2 = 2; computed V2.py
- Expected: centre_z_thirds_of_cell_2_2 = 6; computed V2.py
- Expected: centre_x_of_cell_0_minus_1 = 0.5; computed V2.py
- Expected: corner_lower_right_x_of_cell_2_1 = 3; computed V2.py
- Expected: corner_lower_right_z_thirds_of_cell_2_1 = 4; computed V2.py
- Expected: corner_bottom_x_of_cell_2_1 = 2.5; computed V2.py
- Expected: corner_bottom_z_thirds_of_cell_2_1 = 5; computed V2.py
- Expected: corner_lower_left_x_of_cell_2_1 = 2; computed V2.py
- Expected: corner_lower_left_z_thirds_of_cell_2_1 = 4; computed V2.py
- Expected: corner_upper_left_x_of_cell_2_1 = 2; computed V2.py
- Expected: corner_upper_left_z_thirds_of_cell_2_1 = 2; computed V2.py
- Expected: corner_top_x_of_cell_2_1 = 2.5; computed V2.py
- Expected: corner_top_z_thirds_of_cell_2_1 = 1; computed V2.py
- Expected: corner_upper_right_x_of_cell_2_1 = 3; computed V2.py
- Expected: corner_upper_right_z_thirds_of_cell_2_1 = 2; computed V2.py
- Expected: prism_y_low_of_level_minus_3 = -2.472; computed V2.py
- Expected: prism_y_high_of_level_minus_3 = -1.854; computed V2.py
- Expected: top_of_surface_prism_at_elevation_3 = 1.854; computed V2.py

### Case 3: the parameter file of the Godot project

- Rules: V-TERRAIN.003
- Start: a test build
- Action: the test reads `godot/generated/terrain_parameters.gd` and lists the files of `godot/`. generated_constants is the count of constants of the file; constants_of_entries_not_in_section_6 the count of its constants whose name is not formed from a parameter of section 6 of this file
- Expected: generated_constants = 21; computed V2.py
- Expected: constant_terrain_level_height_fraction = 0.618; computed V2.py
- Expected: constant_terrain_row_spacing_fraction = 0.866; computed V2.py
- Expected: parameter_files_named_params_toml_in_godot = 0; computed V2.py
- Expected: constants_of_entries_not_in_section_6 = 0; computed V2.py

### Case 4: the drawn terrain follows the views and is no state value

- Rules: V-TERRAIN.004, V-TERRAIN.025
- Start: the local match of the bridge cases of `N1-protocol-server-bridge.md` (section 9 of that file, N-BRIDGE.002), in which the prism (5, 5, 0) is visible to the player and holds soil; a probe of the simulation sets its material to open space in the tick 2
- Action: the server computes the ticks 1 to 3, and the bridge hands their views to the scripts in three frames. state_values_changed_by_drawing is the count of state values that differ after the tick 3 between this run and a run of the same match without the scripts of this file; snapshot_entries_of_drawn_terrain is the count of state entries (F-STATE.002) that hold a value of the drawn terrain
- Expected: drawn_material_of_prism_5_5_0 = 4; computed V2.py
- Expected: state_values_changed_by_drawing = 0; computed V2.py
- Expected: snapshot_entries_of_drawn_terrain = 0; computed V2.py

### Case 5: flat ground

- Rules: V-TERRAIN.005, V-TERRAIN.006, V-TERRAIN.008
- Start: the base probe terrain of 3 by 3 cells
- Action: the chunks are built. ground_faces is the count of ground faces; ground_faces_between_levels_0_and_1 the count of ground faces whose ground prism is at the level 0 and whose open prism is at the level 1; vertices_of_x the count of vertices of the ground face x
- Expected: vertex_x_of_group_b_1_1_0 = 1.5; computed V2.py
- Expected: vertex_y_of_group_b_1_1_0 = 0; computed V2.py
- Expected: vertex_z_thirds_of_group_b_1_1_0 = 5; computed V2.py
- Expected: vertex_x_of_group_e_1_1_0 = 2; computed V2.py
- Expected: vertex_y_of_group_e_1_1_0 = 0; computed V2.py
- Expected: vertex_z_thirds_of_group_e_1_1_0 = 4; computed V2.py
- Expected: vertex_x_of_group_b_0_minus_1_0 = 0.5; computed V2.py
- Expected: vertex_y_of_group_b_0_minus_1_0 = -0.1545; computed V2.py
- Expected: vertex_z_thirds_of_group_b_0_minus_1_0 = -0.75; computed V2.py
- Expected: crossing_edges_of_group_b_1_1_0 = 3; computed V2.py
- Expected: sum_x_of_group_b_1_1_0 = 18; computed V2.py
- Expected: sum_r_of_group_b_1_1_0 = 10; computed V2.py
- Expected: sum_y_of_group_b_1_1_0 = 0; computed V2.py
- Expected: crossing_edges_of_group_b_0_minus_1_0 = 4; computed V2.py
- Expected: sum_x_of_group_b_0_minus_1_0 = 8; computed V2.py
- Expected: sum_r_of_group_b_0_minus_1_0 = -2; computed V2.py
- Expected: sum_y_of_group_b_0_minus_1_0 = -2; computed V2.py
- Expected: ground_faces = 185; computed V2.py
- Expected: ground_faces_between_levels_0_and_1 = 9; computed V2.py
- Expected: vertices_of_top_face_of_cell_1_1 = 6; computed V2.py
- Expected: vertices_of_face_between_cells_2_1_and_3_1_at_level_0 = 4; computed V2.py

### Case 6: the slope of a ramp of one level per cell

- Rules: V-TERRAIN.006, V-TERRAIN.008
- Start: first, the base probe terrain of 6 by 3 cells, in which each cell with the axial coordinate q (W-TERRAIN.020: the column number minus the row number halved and rounded down) holds soil at every level from param:terrain.level.min to q minus 2 and open space above it, and has the terrain elevation q minus 2, so that the levels of the cells lie on one plane that rises by one level per cell along a row; second, the base probe terrain of 3 by 6 cells, in which each cell of the row number r holds soil at every level from param:terrain.level.min to r minus 2 and open space above it, and has the terrain elevation r minus 2
- Action: the chunks are built. On the first terrain, rise_per_cell is the coordinate Y of the vertex of the group b(3, 1, 1) minus that of the group b(2, 1, 0), divided by the coordinate X of the first minus that of the second, and the slope angle is its arc tangent in degrees; the plane offset of a vertex is its coordinate Y minus the drawn level height multiplied by the difference X minus Z divided by twice the row spacing; vertices_of_open_air_faces_of_groups_in_map is the count of the vertices of the groups whose three cells are cells of the map and that hold a vertex of a ground face whose open prism is in the open air (V-TERRAIN.014), each vertex once, and vertices_of_open_air_faces_off_the_plane the count of these whose plane offset differs from that of the vertex of the group b(2, 1, 0). On the second terrain, the slanted slope angle is the arc tangent, in degrees, of the coordinate Y of the vertex of the group e(1, 3, 1) minus that of the group e(1, 2, 0), divided by the distance between the two vertices in the plane of the axes X and Z. Each angle is rounded to the nearest multiple of 0.1 or of 0.01, of two nearest to the higher
- Expected: vertex_x_of_group_b_2_1_0 = 2.5625; computed V2.py
- Expected: vertex_y_of_group_b_2_1_0 = -0.1545; computed V2.py
- Expected: vertex_x_of_group_b_3_1_1 = 3.5625; computed V2.py
- Expected: vertex_y_of_group_b_3_1_1 = 0.4635; computed V2.py
- Expected: rise_per_cell = 0.618; computed V2.py
- Expected: vertices_of_open_air_faces_of_groups_in_map = 40; computed V2.py
- Expected: vertices_of_open_air_faces_off_the_plane = 0; computed V2.py
- Expected: slope_angle_rounded_to_tenths = 31.7 degrees; GDD §3.2
- Expected: slope_angle_rounded_to_hundredths = 31.72 degrees; computed V2.py
- Expected: vertex_y_of_group_e_1_2_0 = 0.1545; computed V2.py
- Expected: vertex_y_of_group_e_1_3_1 = 0.7725; computed V2.py
- Expected: slanted_slope_angle_rounded_to_tenths = 31.7 degrees; GDD §3.2
- Expected: slanted_slope_angle_rounded_to_hundredths = 31.72 degrees; computed V2.py

### Case 7: the front faces point to the open prism

- Rules: V-TERRAIN.008
- Start: the base probe terrain of 3 by 3 cells with the prism (1, 1, -1) dug
- Action: the chunks are built. ground_faces_with_front_toward_open_prism is the count of ground faces each of whose triangles has a normal (V-TERRAIN.017) whose angle with the line from the centre of the ground prism to the centre of the open prism is below 90 degrees
- Expected: ground_faces = 193; computed V2.py
- Expected: ground_faces_with_front_toward_open_prism = 193; computed V2.py

### Case 8: the edge of the map and the level below the lowest level

- Rules: V-TERRAIN.005, V-TERRAIN.008, V-TERRAIN.018
- Start: the base probe terrain of 1 by 1 cell with the prism of the cell (0, 0) at the level param:terrain.level.min dug
- Action: the chunks are built. ground_faces_with_ground_prism_below_lowest_level is the count of ground faces whose ground prism lies at the level param:terrain.level.min minus 1; ground_faces_with_open_prism_outside_map the count of ground faces whose open prism is a prism of a cell outside the map
- Expected: ground_faces = 45; computed V2.py
- Expected: ground_faces_with_ground_prism_below_lowest_level = 1; computed V2.py
- Expected: ground_faces_with_open_prism_outside_map = 42; computed V2.py
- Expected: pattern_of_face_below_lowest_level = 0; computed V2.py

### Case 9: a cell that the player has never seen

- Rules: V-TERRAIN.005, V-TERRAIN.014, V-TERRAIN.018
- Start: the base probe terrain of 3 by 3 cells, in which the surface cell of the cell (1, 1) and each prism of that cell are black
- Action: the chunks are built. grey_of_top_face_of_cell_1_1 is the grey of the centre point of that ground face; ground_faces_with_ground_prism_in_cell_1_1 is the count of ground faces whose ground prism is a prism of the cell (1, 1)
- Expected: vertex_y_of_group_b_1_1_0 = 0; computed V2.py
- Expected: pattern_of_top_face_of_cell_1_1 = 0; computed V2.py
- Expected: grey_of_top_face_of_cell_1_1 = 0.04; computed V2.py
- Expected: ground_faces_with_ground_prism_in_cell_1_1 = 1; computed V2.py

### Case 10: black prisms under a surface that the player has seen

- Rules: V-TERRAIN.005, V-TERRAIN.018
- Start: the base probe terrain of 3 by 3 cells, in which the cell (1, 1) holds soil also at the levels 1 and 2 and the prism (1, 1, -2) is dug, so that the cell has the terrain elevation 2; the prisms (1, 1, -1) and (1, 1, 1) are black, and the surface cell of the cell (1, 1) is visible; the probe pattern of soil has the value 1
- Action: the chunks are built. dark_ground_faces is the count of ground faces that have the dark fill; grey_of_dark_ground_face the grey of the centre point of such a ground face; ground_faces_of_open_prism_1_1_minus_2 the count of ground faces whose open prism is the prism (1, 1, -2)
- Expected: dark_ground_faces = 7; computed V2.py
- Expected: grey_of_dark_ground_face = 0.04; computed V2.py
- Expected: ground_faces_with_ground_prism_in_cell_1_1 = 15; computed V2.py
- Expected: ground_faces_of_open_prism_1_1_minus_2 = 8; computed V2.py

### Case 11: the greys of the levels

- Rules: V-TERRAIN.010, V-TERRAIN.016
- Start: the base probe terrain of 3 by 3 cells; the probe pattern of soil has the value 0.5
- Action: a script of the test reads the level greys of the levels -7, 0 and 7; count_of_level_greys is the count of different level greys of the levels param:terrain.level.min to param:terrain.level.max. The test draws the picture and reads the pixel at the centre of the cell (1, 1)
- Expected: grey_of_level_minus_7 = 0.15; computed V2.py
- Expected: grey_of_level_0 = 0.5; computed V2.py
- Expected: grey_of_level_7 = 0.85; computed V2.py
- Expected: count_of_level_greys = 15; computed V2.py
- Expected: pixel_grey_of_top_face_of_cell_1_1 = 0.5; computed V2.py

### Case 12: the build check of the lightest ground

- Rules: V-TERRAIN.011
- Start: three test parameter files with terrain.grey.lowest_fraction 0.2 and terrain.pattern.amplitude_fraction 0.1, 0.09 and 0.11
- Action: the library `crates/godot-bridge` is built with each; build_fails_with_amplitude_x is 1 if the build with the amplitude x fails and 0 otherwise
- Expected: build_fails_with_amplitude_0_1 = 1; computed V2.py
- Expected: build_fails_with_amplitude_0_09 = 0; computed V2.py
- Expected: build_fails_with_amplitude_0_11 = 1; computed V2.py

### Case 13: the build check of the dark fill against the darkest ground

- Rules: V-TERRAIN.011
- Start: three test parameter files with terrain.grey.lowest_fraction 0.15, terrain.pattern.amplitude_fraction 0.05, terrain.light.shade_factor 0.8, and terrain.black.grey_fraction 0.08, 0.079 and 0.081
- Action: the library `crates/godot-bridge` is built with each; build_fails_with_dark_fill_x is 1 if the build with the dark fill x fails and 0 otherwise
- Expected: build_fails_with_dark_fill_0_08 = 1; computed V2.py
- Expected: build_fails_with_dark_fill_0_079 = 0; computed V2.py
- Expected: build_fails_with_dark_fill_0_081 = 1; computed V2.py

### Case 14: the build check of a dark fill below 0

- Rules: V-TERRAIN.011
- Start: three test parameter files with terrain.black.grey_fraction 0, -0.01 and 0.01
- Action: as case 13
- Expected: build_fails_with_dark_fill_0 = 0; computed V2.py
- Expected: build_fails_with_dark_fill_minus_0_01 = 1; computed V2.py
- Expected: build_fails_with_dark_fill_0_01 = 0; computed V2.py

### Case 15: the pattern images

- Rules: V-TERRAIN.012, V-TERRAIN.023
- Start: a test build with the pattern images of the Godot project in place of the probe patterns
- Action: the test counts the files of `godot/terrain/patterns/` with the names of V-TERRAIN.012, the pixels of these files whose red, green and blue are not equal, and the pixels of `excavated_ground.png` whose pattern value is neither 0 nor 1
- Expected: pattern_files = 10; computed V2.py
- Expected: pixels_with_unequal_channels = 0; computed V2.py
- Expected: excavated_pixels_other_than_0_and_1 = 0; computed V2.py

### Case 16: the pattern coordinates

- Rules: V-TERRAIN.013
- Start: a test build
- Action: a script of the test forms the pattern coordinates of the point with X 2.25, Y -0.309 and Z 1.75, once for each of the four axes: the level, the row, the rising line and the falling line
- Expected: u_for_axis_level = 0.25; computed V2.py
- Expected: v_for_axis_level = 0.75; computed V2.py
- Expected: u_for_axis_row = 0.75; computed V2.py
- Expected: v_for_axis_row = 0.691; computed V2.py
- Expected: u_for_axis_rising = 0.8235; computed V2.py
- Expected: v_for_axis_rising = 0.691; computed V2.py
- Expected: u_for_axis_falling = 0.9265; computed V2.py
- Expected: v_for_axis_falling = 0.691; computed V2.py

### Case 17: the patterns of the materials

- Rules: V-TERRAIN.014
- Start: the base probe terrain of 4 by 1 cells, in which the prisms (0, 0, 0), (1, 0, 0), (2, 0, 0) and (3, 0, 0) hold soil, stone, metal ore and time crystal
- Action: the chunks are built
- Expected: pattern_of_top_face_of_cell_0_0 = 1; computed V2.py
- Expected: pattern_of_top_face_of_cell_1_0 = 2; computed V2.py
- Expected: pattern_of_top_face_of_cell_2_0 = 3; computed V2.py
- Expected: pattern_of_top_face_of_cell_3_0 = 4; computed V2.py

### Case 18: rubble, farmland and mud

- Rules: V-TERRAIN.014
- Start: the base probe terrain of 5 by 1 cells; the prism (0, 0, 0) is a rubble prism; the cells (1, 0), (2, 0) and (3, 0) have the surface condition farmland and the fertility 1, 0.99 and 1.01; the cell (4, 0) has the surface condition mud, and its prism (4, 0, 0) is a rubble prism
- Action: the chunks are built
- Expected: pattern_of_top_face_of_cell_0_0 = 5; computed V2.py
- Expected: pattern_of_top_face_of_cell_1_0 = 6; computed V2.py
- Expected: pattern_of_top_face_of_cell_2_0 = 7; computed V2.py
- Expected: pattern_of_top_face_of_cell_3_0 = 6; computed V2.py
- Expected: pattern_of_top_face_of_cell_4_0 = 8; computed V2.py

### Case 19: a tunnel under farmland

- Rules: V-TERRAIN.014, V-TERRAIN.015
- Start: the base probe terrain of 3 by 3 cells with the prism (1, 1, -1) dug; the cell (1, 1) has the surface condition farmland
- Action: the chunks are built. The top face is that of the cell (1, 1); the ceiling face and the floor face are those of the prism (1, 1, -1)
- Expected: pattern_of_top_face = 6; computed V2.py
- Expected: excavated_mark_of_top_face = 0; computed V2.py
- Expected: pattern_of_ceiling_face = 1; computed V2.py
- Expected: excavated_mark_of_ceiling_face = 1; computed V2.py
- Expected: pattern_of_floor_face = 1; computed V2.py
- Expected: excavated_mark_of_floor_face = 1; computed V2.py

### Case 20: a pit open to the sky

- Rules: V-TERRAIN.014, V-TERRAIN.015
- Start: the base probe terrain of 3 by 3 cells with the prism (1, 1, 0) dug, so that the cell (1, 1) has the terrain elevation -1
- Action: the chunks are built. ground_faces_of_open_prism_1_1_0 is the count of ground faces whose open prism is the prism (1, 1, 0), and excavated_marks_of_ground_faces_of_open_prism_1_1_0 the count of those that carry the excavated mark; the floor face is that of the prism (1, 1, 0)
- Expected: ground_faces_of_open_prism_1_1_0 = 7; computed V2.py
- Expected: excavated_marks_of_ground_faces_of_open_prism_1_1_0 = 0; computed V2.py
- Expected: pattern_of_floor_face = 1; computed V2.py

### Case 21: the ground grey of a point

- Rules: V-TERRAIN.016
- Start: the base probe terrain of 3 by 3 cells with the prism (1, 1, -1) dug. First the probe pattern of soil has the value 1, then 0. For the ceiling face of the prism (1, 1, -1) the probe patterns of soil and of excavated ground have the value 1
- Action: a script of the test reads the ground grey of the centre point of the top face of the cell (1, 1) with each value, and of the centre point of the ceiling face
- Expected: ground_grey_of_top_face_with_pattern_value_1 = 0.56; computed V2.py
- Expected: ground_grey_of_top_face_with_pattern_value_0 = 0.44; computed V2.py
- Expected: ground_grey_of_ceiling_face = 0.352; computed V2.py

### Case 22: the light factor

- Rules: V-TERRAIN.017
- Start: the probe terrain of case 21; three probe triangles whose normals make the angles 44, 45 and 46 degrees with the direction toward the sun, each formed by turning the direction toward the sun by that angle; a probe triangle whose normal is the vector (1, 0, 0)
- Action: a script of the test reads the light factor of each probe triangle and of each triangle of the top face of the cell (1, 1) and of the ceiling face of the prism (1, 1, -1); the triangles of each of these two ground faces have one light factor
- Expected: light_factor_at_44_degrees = 1; computed V2.py
- Expected: light_factor_at_45_degrees = 1; computed V2.py
- Expected: light_factor_at_46_degrees = 0.8; computed V2.py
- Expected: light_factor_of_top_face = 1; computed V2.py
- Expected: light_factor_of_ceiling_face = 0.8; computed V2.py
- Expected: light_factor_of_face_toward_east = 0.8; computed V2.py

### Case 23: a pond

- Rules: V-TERRAIN.019
- Start: the base probe terrain of 3 by 3 cells with the prism (1, 1, 0) dug and full of water, with no flow direction
- Action: the chunks are built. water_face_y is the coordinate Y of the water face of the prism (1, 1, 0) toward the prism (1, 1, 1)
- Expected: water_faces = 1; computed V2.py
- Expected: water_face_y = 0; computed V2.py

### Case 24: water beside a dry open prism

- Rules: V-TERRAIN.019
- Start: the base probe terrain of 4 by 3 cells with the prisms (1, 1, 0) and (2, 1, 0) dug; the prism (1, 1, 0) is full of water, with no flow direction
- Action: the chunks are built
- Expected: water_faces = 2; computed V2.py

### Case 25: the grey of a pond

- Rules: V-TERRAIN.020, V-TERRAIN.022
- Start: the probe terrain of case 23; the probe pattern of water has the value 1, and that of soil the value 0.5
- Action: a script of the test reads the grey of the centre point of the floor face of the prism (1, 1, 0) (V-TERRAIN.022); the test draws the picture and reads the pixel at the centre of the cell (1, 1)
- Expected: floor_grey_under_water = 0.615; computed V2.py
- Expected: pixel_grey_of_pond_centre = 0.71125; computed V2.py

### Case 26: the water pattern moves in the flow direction

- Rules: V-TERRAIN.021, V-TERRAIN.013
- Start: the probe terrain of case 24; the flow direction of the prism (1, 1, 0) is set to the value that each line names
- Action: a script of the test forms the flowing pattern coordinates of the centre of the water face of the prism (1, 1, 0) toward the prism (1, 1, 1), at Y 0 above the centre of the cell (1, 1): with no flow direction at the clock reading 1 s; toward the east neighbour at 1 s and at 0.5 s; toward the lower right neighbour at 1 s and at 150000.1 s; downward at 1 s. It forms those of the centre of the water face toward the prism (2, 1, 0), the midpoint of the centres of the two prisms: with no flow direction and downward, each at 1 s; downward and upward, each at 0.5 s
- Expected: x_of_centre_of_top_water_face = 1.5; computed V2.py
- Expected: u_no_flow = 0.5; computed V2.py
- Expected: v_no_flow = 0.866; computed V2.py
- Expected: u_east_after_1_s = 0; computed V2.py
- Expected: v_east_after_1_s = 0.866; computed V2.py
- Expected: u_east_after_half_s = 0.25; computed V2.py
- Expected: v_east_after_half_s = 0.866; computed V2.py
- Expected: u_lower_right_after_1_s = 0.25; computed V2.py
- Expected: v_lower_right_after_1_s = 0.433; computed V2.py
- Expected: u_downward_top_face = 0.5; computed V2.py
- Expected: v_downward_top_face = 0.866; computed V2.py
- Expected: u_lower_right_after_150000_1_s = 0.475; computed V2.py
- Expected: v_lower_right_after_150000_1_s = 0.8227; computed V2.py
- Expected: x_of_centre_of_side_water_face = 2; computed V2.py
- Expected: u_side_face_no_flow = 0.866; computed V2.py
- Expected: v_side_face_no_flow = 0.691; computed V2.py
- Expected: u_side_face_downward = 0.866; computed V2.py
- Expected: v_side_face_downward = 0.191; computed V2.py
- Expected: v_side_face_downward_after_half_s = 0.941; computed V2.py
- Expected: v_side_face_upward_after_half_s = 0.441; computed V2.py

### Case 27: a flooded tunnel

- Rules: V-TERRAIN.019, V-TERRAIN.022
- Start: the base probe terrain of 4 by 3 cells with the prisms (1, 1, -2) and (2, 1, -2) dug and full of water, with no flow direction
- Action: the chunks are built. ground_faces_of_tunnel is the count of ground faces whose open prism is one of the two prisms; ground_faces_with_water_overlay the count of ground faces to whose points V-TERRAIN.022 applies
- Expected: water_faces = 0; computed V2.py
- Expected: ground_faces_of_tunnel = 14; computed V2.py
- Expected: ground_faces_with_water_overlay = 14; computed V2.py

### Case 28: the chunks built after a change

- Rules: V-TERRAIN.009, V-TERRAIN.026
- Start: the base probe terrain of 70 by 70 cells with every chunk built; five runs, in which the prism at the level 0 of the cell (30, 1), (31, 1), (32, 1), (33, 1) or (32, 31) is dug in one frame. A sixth run digs the prism (32, 31, 0) in one frame, and a probe holds the build of the chunk (1, 0) three frames longer than the builds of the chunks (0, 0) and (1, 1) of the same change. A seventh run digs the prism (31, 1, 0) in one frame and the prism (31, 1, -1) in the next frame, and a probe holds the builds of the first change two frames longer than those of the second
- Action: the test counts the chunks that are built after the change in each of the first five runs, and the frames in which the scene shows no drawn ground for a cell of a chunk that is being built. In the sixth run it counts the frames in which a chunk built after the change is drawn while another chunk of the same change is drawn as it was built before (frames_with_chunks_of_one_change_replaced_apart), and the vertices of the groups on the borders of the chunks (0, 0), (1, 0) and (1, 1) that the triangles of two chunks hold with coordinates that differ in any bit (vertices_differing_between_two_chunks). In the seventh run it counts, after all builds are complete, the chunks that are drawn as the first change built them (drawn_chunks_of_the_first_change_after_the_second)
- Expected: chunks_built_for_cell_30_1 = 1; computed V2.py
- Expected: chunks_built_for_cell_31_1 = 2; computed V2.py
- Expected: chunks_built_for_cell_32_1 = 2; computed V2.py
- Expected: chunks_built_for_cell_33_1 = 1; computed V2.py
- Expected: chunks_built_for_cell_32_31 = 3; computed V2.py
- Expected: frames_without_drawn_chunk = 0; computed V2.py
- Expected: frames_with_chunks_of_one_change_replaced_apart = 0; computed V2.py
- Expected: vertices_differing_between_two_chunks = 0; computed V2.py
- Expected: drawn_chunks_of_the_first_change_after_the_second = 0; computed V2.py

### Case 29: no hue in the picture

- Rules: V-TERRAIN.023
- Start: a test build with the pattern images of the Godot project in place of the probe patterns; the probe terrain of case 23, in which the cells (0, 0), (1, 0) and (2, 0) have the materials and the states of the cells (0, 0) to (2, 0) of case 18, and the prism (1, 1, 0) flows toward the east neighbour; a level view that cuts at the level 0 minus 1
- Action: the test draws the picture at the clock readings 0 s and 1 s in the surface view and once in the level view, and counts the pixels of the three pictures whose red, green and blue are not equal
- Expected: pixels_with_unequal_channels = 0; computed V2.py

### Case 30: no labels

- Rules: V-TERRAIN.024
- Start: the probe terrain of case 18
- Action: the chunks are built; the test counts the nodes of the scene that the scripts of this file add and that draw text: nodes of the Godot classes `Label`, `Label3D` and `RichTextLabel`
- Expected: text_nodes_of_terrain_drawing = 0; computed V2.py

### Case 31: the drawn height of a tunnel

- Rules: V-TERRAIN.007
- Start: four probe terrains, each the base probe terrain of 5 by 3 cells in which the prisms of the cells (1, 1), (2, 1) and (3, 1) at the levels -1 to 0 minus G are dug, for the tunnel heights G of 1, 2, 3 and 4
- Action: the chunks are built
- Expected: vertex_y_of_group_e_1_1_minus_1_for_height_1 = -0.5253; computed V2.py
- Expected: vertex_y_of_group_e_1_1_0_for_height_1 = 0; computed V2.py
- Expected: vertex_y_of_group_e_1_1_minus_2_for_height_1 = -1.0815; computed V2.py
- Expected: vertex_y_of_group_e_1_1_minus_1_for_height_2 = -0.6489; computed V2.py
- Expected: vertex_y_of_group_e_1_1_minus_1_for_height_3 = -0.7725; computed V2.py
- Expected: vertex_y_of_group_e_1_1_minus_1_for_height_4 = -0.7725; computed V2.py

### Case 32: the build check of the chunk side, of the drawn level height and of the row spacing

- Rules: V-TERRAIN.011
- Start: ten test parameter files, each with one value changed: terrain.chunk.side 1, 0, 2 and 1.5; terrain.level.height_fraction 0, -0.001 and 0.001; terrain.row.spacing_fraction 0, -0.001 and 0.001
- Action: the library `crates/godot-bridge` is built with each; build_fails_with_chunk_side_x, build_fails_with_level_height_x and build_fails_with_row_spacing_x are 1 if the build with the value x fails and 0 otherwise
- Expected: build_fails_with_chunk_side_1 = 0; computed V2.py
- Expected: build_fails_with_chunk_side_0 = 1; computed V2.py
- Expected: build_fails_with_chunk_side_2 = 0; computed V2.py
- Expected: build_fails_with_chunk_side_1_5 = 1; computed V2.py
- Expected: build_fails_with_level_height_0 = 1; computed V2.py
- Expected: build_fails_with_level_height_minus_0_001 = 1; computed V2.py
- Expected: build_fails_with_level_height_0_001 = 0; computed V2.py
- Expected: build_fails_with_row_spacing_0 = 1; computed V2.py
- Expected: build_fails_with_row_spacing_minus_0_001 = 1; computed V2.py
- Expected: build_fails_with_row_spacing_0_001 = 0; computed V2.py

### Case 33: the build check of the shade factor and of the shares of water

- Rules: V-TERRAIN.011
- Start: fifteen test parameter files, each with one value changed: terrain.light.shade_factor 1, 0.99 and 1.01; terrain.water.opacity_fraction 1, 0.99, 1.01, 0, -0.01 and 0.01; terrain.water.overlay_fraction 1, 0.99, 1.01, 0, -0.01 and 0.01
- Action: the library `crates/godot-bridge` is built with each; build_fails_with_shade_x, build_fails_with_opacity_x and build_fails_with_overlay_x are 1 if the build with the value x fails and 0 otherwise
- Expected: build_fails_with_shade_1 = 0; computed V2.py
- Expected: build_fails_with_shade_0_99 = 0; computed V2.py
- Expected: build_fails_with_shade_1_01 = 1; computed V2.py
- Expected: build_fails_with_opacity_1 = 0; computed V2.py
- Expected: build_fails_with_opacity_0_99 = 0; computed V2.py
- Expected: build_fails_with_opacity_1_01 = 1; computed V2.py
- Expected: build_fails_with_opacity_0 = 0; computed V2.py
- Expected: build_fails_with_opacity_minus_0_01 = 1; computed V2.py
- Expected: build_fails_with_opacity_0_01 = 0; computed V2.py
- Expected: build_fails_with_overlay_1 = 0; computed V2.py
- Expected: build_fails_with_overlay_0_99 = 0; computed V2.py
- Expected: build_fails_with_overlay_1_01 = 1; computed V2.py
- Expected: build_fails_with_overlay_0 = 0; computed V2.py
- Expected: build_fails_with_overlay_minus_0_01 = 1; computed V2.py
- Expected: build_fails_with_overlay_0_01 = 0; computed V2.py

### Case 34: water at the edge of the map

- Rules: V-TERRAIN.019
- Start: the base probe terrain of 1 by 1 cell with the prism (0, 0, 0) dug and full of water, with no flow direction
- Action: the chunks are built. water_faces_toward_cells_outside_map is the count of water faces whose neighbour is a prism of a cell outside the map
- Expected: water_faces = 7; computed V2.py
- Expected: water_faces_toward_cells_outside_map = 6; computed V2.py

### Case 35: the six neighbouring positions

- Rules: V-TERRAIN.027
- Start: a test build
- Action: a script of the test forms the column number and the row number of each of the six neighbouring positions of the cell (1, 1), in an odd row, and of the cell (1, 2), in an even row; a name such as column_of_east_neighbour_of_1_1 reads the east neighbouring position
- Expected: column_of_east_neighbour_of_1_1 = 2; computed V2.py
- Expected: row_of_east_neighbour_of_1_1 = 1; computed V2.py
- Expected: column_of_lower_right_neighbour_of_1_1 = 2; computed V2.py
- Expected: row_of_lower_right_neighbour_of_1_1 = 2; computed V2.py
- Expected: column_of_lower_left_neighbour_of_1_1 = 1; computed V2.py
- Expected: row_of_lower_left_neighbour_of_1_1 = 2; computed V2.py
- Expected: column_of_west_neighbour_of_1_1 = 0; computed V2.py
- Expected: row_of_west_neighbour_of_1_1 = 1; computed V2.py
- Expected: column_of_upper_left_neighbour_of_1_1 = 1; computed V2.py
- Expected: row_of_upper_left_neighbour_of_1_1 = 0; computed V2.py
- Expected: column_of_upper_right_neighbour_of_1_1 = 2; computed V2.py
- Expected: row_of_upper_right_neighbour_of_1_1 = 0; computed V2.py
- Expected: column_of_east_neighbour_of_1_2 = 2; computed V2.py
- Expected: row_of_east_neighbour_of_1_2 = 2; computed V2.py
- Expected: column_of_lower_right_neighbour_of_1_2 = 1; computed V2.py
- Expected: row_of_lower_right_neighbour_of_1_2 = 3; computed V2.py
- Expected: column_of_lower_left_neighbour_of_1_2 = 0; computed V2.py
- Expected: row_of_lower_left_neighbour_of_1_2 = 3; computed V2.py
- Expected: column_of_west_neighbour_of_1_2 = 0; computed V2.py
- Expected: row_of_west_neighbour_of_1_2 = 2; computed V2.py
- Expected: column_of_upper_left_neighbour_of_1_2 = 0; computed V2.py
- Expected: row_of_upper_left_neighbour_of_1_2 = 1; computed V2.py
- Expected: column_of_upper_right_neighbour_of_1_2 = 1; computed V2.py
- Expected: row_of_upper_right_neighbour_of_1_2 = 1; computed V2.py

### Case 36: the cell of a point

- Rules: V-TERRAIN.028
- Start: a test build
- Action: a script of the test forms the cell of each of five points, given by X and Z: (2.5, 0.866), the centre of the cell (2, 1); (0.45, 0.2165); (0.05, 0.6495); (0.5, 0), where A and D of V-TERRAIN.028 differ from their values by the same amount; and (-0.6, 0), outside the map
- Expected: column_of_point_2_5_0_866 = 2; computed V2.py
- Expected: row_of_point_2_5_0_866 = 1; computed V2.py
- Expected: column_of_point_0_45_0_2165 = 0; computed V2.py
- Expected: row_of_point_0_45_0_2165 = 0; computed V2.py
- Expected: column_of_point_0_05_0_6495 = 0; computed V2.py
- Expected: row_of_point_0_05_0_6495 = 1; computed V2.py
- Expected: column_of_point_0_5_0 = 0; computed V2.py
- Expected: row_of_point_0_5_0 = 0; computed V2.py
- Expected: column_of_point_minus_0_6_0 = -1; computed V2.py
- Expected: row_of_point_minus_0_6_0 = 0; computed V2.py

### Case 37: the grid lines of a level view

- Rules: V-TERRAIN.029, V-TERRAIN.030
- Start: the base probe terrain of 3 by 3 cells; a level view that cuts at the level 0 minus 1. Behind the grid plane a probe face drawn in the colour of the level grey of the level 0 (V-TERRAIN.010), and then a probe face drawn in the colour of the grey of the dark fill (V-TERRAIN.018). A probe figure that stands for a figure of `V3-units-buildings-look.md`: an opaque horizontal square of one fifth of a cell width a side in the grey 0.3, centred below the point X 0.5, Z 0 of the grid plane, at one half of the drawn level height below the grid plane
- Action: a script of the test reads the coordinate Y of the grid plane of the level view that cuts at the level 0 minus 1, of a level view that shows the levels -2, -3 and -4 at once, and the count of grid planes of a level view in the style "All levels" and of the surface view. It counts the sides of the hexagons of the cells of the map, each side once (grid_sides), and tests whether each of four points of the grid plane lies on a grid line: Z 0 and X 0.514 and 0.516, at one half of the line width minus and plus 0.001 from the side between the cells (0, 0) and (1, 0); X 0.5 and Z 0, on that side; and the centre of the cell (1, 1). on_grid_line_x is 1 if the point lies on a grid line and 0 otherwise. It reads the grey of a point of a grid line in front of each probe face. The test draws the picture of the level view with the probe figure and reads the pixel at X 0.5, Z 0
- Expected: grid_sides = 38; computed V2.py
- Expected: x_of_point_below_half_width = 0.514; computed V2.py
- Expected: x_of_point_above_half_width = 0.516; computed V2.py
- Expected: on_grid_line_below_half_width = 1; computed V2.py
- Expected: on_grid_line_above_half_width = 0; computed V2.py
- Expected: on_grid_line_at_side_between_cells_0_0_and_1_0 = 1; computed V2.py
- Expected: on_grid_line_at_centre_of_cell_1_1 = 0; computed V2.py
- Expected: grey_of_grid_line_over_level_grey_0 = 0.75; computed V2.py
- Expected: grey_of_grid_line_over_dark_fill = 0.52; computed V2.py
- Expected: grid_plane_y_of_cut_at_minus_1 = -0.618; computed V2.py
- Expected: grid_plane_y_of_levels_minus_2_to_minus_4 = -1.236; computed V2.py
- Expected: grid_planes_of_all_levels_view = 0; computed V2.py
- Expected: grid_planes_of_surface_view = 0; computed V2.py
- Expected: pixel_grey_of_probe_figure_on_grid_line = 0.3; computed V2.py

### Case 38: the build check of the grid lines

- Rules: V-TERRAIN.011
- Start: thirteen test parameter files, each with one value changed: terrain.grid.line_width 0, -0.001 and 0.001; terrain.grid.grey_fraction equal to the lightest ground grey of V-TERRAIN.011 (a), 0.001 below it, 0.001 above it, 1 and 1.001; terrain.grid.opacity_fraction 0, -0.01, 0.01, 1 and 1.01
- Action: the library `crates/godot-bridge` is built with each; build_fails_with_grid_width_x, build_fails_with_grid_grey_x and build_fails_with_grid_opacity_x are 1 if the build with the value x fails and 0 otherwise
- Expected: lightest_ground_grey = 0.91; computed V2.py
- Expected: build_fails_with_grid_width_0 = 1; computed V2.py
- Expected: build_fails_with_grid_width_minus_0_001 = 1; computed V2.py
- Expected: build_fails_with_grid_width_0_001 = 0; computed V2.py
- Expected: build_fails_with_grid_grey_lightest_ground = 1; computed V2.py
- Expected: build_fails_with_grid_grey_below_lightest_ground = 1; computed V2.py
- Expected: build_fails_with_grid_grey_above_lightest_ground = 0; computed V2.py
- Expected: build_fails_with_grid_grey_1 = 0; computed V2.py
- Expected: build_fails_with_grid_grey_above_1 = 1; computed V2.py
- Expected: build_fails_with_grid_opacity_0 = 1; computed V2.py
- Expected: build_fails_with_grid_opacity_minus_0_01 = 1; computed V2.py
- Expected: build_fails_with_grid_opacity_0_01 = 0; computed V2.py
- Expected: build_fails_with_grid_opacity_1 = 0; computed V2.py
- Expected: build_fails_with_grid_opacity_1_01 = 1; computed V2.py

### Case 39: a map whose odd rows are one cell shorter

- Rules: V-TERRAIN.004, V-TERRAIN.005, V-TERRAIN.008, V-TERRAIN.029
- Start: first, the base probe terrain of 3 by 3 cells in which every row with an odd row number holds one cell fewer, so that the pair (2, 1) is a cell outside the map; second, the base probe terrain of 3 by 3 cells
- Action: the chunks are built for each terrain. ground_faces_with_ground_prism_in_cell_2_1 and ground_faces_with_open_prism_in_cell_2_1 are the counts of ground faces whose ground prism, or whose open prism, is a prism of the pair (2, 1); grid_sides is the count of sides of the hexagons of the cells of the map, each side once; cell_2_1_in_map is 1 if the pair (2, 1) is a cell of the map and 0 otherwise. A name that ends with with_full_rows reads the second terrain
- Expected: ground_faces = 184; computed V2.py
- Expected: ground_faces_with_ground_prism_in_cell_2_1 = 0; computed V2.py
- Expected: ground_faces_with_open_prism_in_cell_2_1 = 24; computed V2.py
- Expected: grid_sides = 35; computed V2.py
- Expected: cell_2_1_in_map = 0; computed V2.py
- Expected: ground_faces_with_full_rows = 185; computed V2.py
- Expected: ground_faces_with_ground_prism_in_cell_2_1_with_full_rows = 25; computed V2.py
- Expected: ground_faces_with_open_prism_in_cell_2_1_with_full_rows = 1; computed V2.py
- Expected: grid_sides_with_full_rows = 38; computed V2.py
- Expected: cell_2_1_in_map_with_full_rows = 1; computed V2.py

### Case 40: the cell under the pointer in a level view

- Rules: V-TERRAIN.031, V-TERRAIN.029
- Start: a test build; a probe pointer line with the starting point (1.3, 2, 0) and the direction (0, -1, 1), which meets the plane of the axes X and Z at an angle of 45 degrees
- Action: a script of the test forms the point under the pointer and the cell under the pointer for the grid plane of a level view that cuts at the level 0 minus 1, and the cell under the pointer for the grid plane of a level view that shows the levels -2, -3 and -4 at once. It counts the cells under the pointer for the cut at the level 0 minus 1 and two other probe pointer lines from the same starting point: one with the direction (1, 0, 0), parallel to the grid plane, and one with the direction (0, 1, 1), away from it
- Expected: x_of_point_under_pointer = 1.3; computed V2.py
- Expected: z_of_point_under_pointer = 2.618; computed V2.py
- Expected: column_under_pointer = 1; computed V2.py
- Expected: row_under_pointer = 3; computed V2.py
- Expected: column_under_pointer_for_levels_minus_2_to_minus_4 = 1; computed V2.py
- Expected: row_under_pointer_for_levels_minus_2_to_minus_4 = 4; computed V2.py
- Expected: cells_under_pointer_parallel_to_plane = 0; computed V2.py
- Expected: cells_under_pointer_pointing_up = 0; computed V2.py

## 10. Questions for the owner

- Q-GEN-076
- Q-V2-001 (written for the recommended option)
- Q-V2-002 (written for the recommended option)
- Q-V2-003 (written for the recommended option)
- Q-V2-004 (written for the recommended option)
- Q-V2-005 (written for the recommended option)
- Q-V2-006 (written for the recommended option)
- Q-V2-007 (written for the recommended option)
- Q-V2-008
- Q-V2-009 (written for the recommended option)
- Q-V2-010

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| The centre of the cell (c, r) lies at X equal to c, plus one half in an odd row, and at Z equal to r times the row spacing; a corner is the mean of the centres of three cells, and the prism at the level z runs from the product of z minus 1 and the drawn level height to the product of z and the drawn level height, so that the nominal ground surface lies at the coordinate Y equal to 0 | V-TERRAIN.001 | Every prism is placed the same way, so each prism keeps its place beside its neighbours; the camera (`V1-camera-views.md`) shows the same picture wherever the origin of the coordinates lies |
| The row spacing is the decimal text 0.866 of `spec/params.toml`, written with three decimal places as the drawn level height, and not the square root of 3 divided by 2 | V-TERRAIN.002 | The two differ by less than 0.00003 cell widths per row, less than 0.02 cell widths across 512 rows, far below one pixel at any distance of the camera |
| The base values of the parameters of section 6 reach the scripts through a file that the build of the bridge writes, and not through the bridge at run time | V-TERRAIN.002, V-TERRAIN.003 | The scripts draw with the same numbers either way, and no rule of the simulation reads them |
| The drawn terrain, the built chunks and one clock reading are kept by the game process outside `crates/sim` | V-TERRAIN.004, V-TERRAIN.025 | No rule of the simulation reads them, so the course of a match is the same |
| The build of the bridge stops for greys that would make the lightest ground white, put the dark fill below black, or make the dark fill not darker than the lowest level with its darkest pattern in shade; for a chunk side that is no whole number of at least 1; for a drawn level height or a row spacing of at most 0; for a shade factor above 1; for a share of water outside 0 to 1; and for grid lines of no width, not lighter than the lightest ground, or with a share outside 0 to 1 | V-TERRAIN.011 | A failed build never reaches a player, and the values of `spec/params.toml` pass the checks. The drawing parameters have the key `origin`, so no changed set of a setup can change them (F-PARAM.005) |
| The ten patterns are image files with fixed names in the folder `godot/terrain/patterns/` | V-TERRAIN.012 | No player sees a file name or a folder; what a player sees is the image, whose look the owner judges in the art test of gap `GP-01` |
| The level below the lowest level counts as solid and the level above the highest level as open | V-TERRAIN.005 | No prism exists at these levels (W-TERRAIN.007); a dug prism at the lowest level shows a floor, below which nothing can be dug or built |
| A ground face is drawn as triangles from the mean of its vertices, four for a face between two cells and six for a face between two levels, and not split along a diagonal | V-TERRAIN.008 | Every split joins the same vertices of the same two prisms; the split changes neither the level, nor the pattern, nor the prisms that a player reads from the face |
| A ground face belongs to the chunk of the cell of its ground prism, a water face to that of the cell of its prism, and a change builds again the chunks of the changed cell and of its neighbouring cells | V-TERRAIN.009 | The drawn ground is the same for every division into chunks, to the last bit, because every chunk forms a shared vertex from the same whole numbers by the same operations (V-TERRAIN.006); the division decides only how much is built again |
| The vertex of a group is formed from three whole sums and the count of its crossing edges, converted to floating-point numbers once and then multiplied and divided in a fixed order | V-TERRAIN.006 | The vertex is the mean of the midpoints of the crossing edges, as before, up to the rounding of a 64-bit number, far below one pixel; the fixed form only makes two chunks place a shared vertex at the same point, so no gap opens between them |
| The scripts compute in 64-bit floating-point numbers, hand meshes and shaders the nearest 32-bit numbers, and the shaders compute in 32-bit numbers | V-TERRAIN.002, V-TERRAIN.006, V-TERRAIN.016, V-TERRAIN.028, V-TERRAIN.031 | The difference between the two widths is far below one pixel for every coordinate of a map of at most 512 by 512 cells and for every grey; the widths only make two programs agree |
| A pixel value that lies halfway between two whole numbers is rounded to the higher | V-TERRAIN.010 | The two values differ by one step of a colour channel, which no player sees |
| The checks of the build are computed exactly on the decimal texts | V-TERRAIN.011 | A failed build never reaches a player; exact checks only make a value at a limit fail or pass the same way in every build |
| The scripts hand the shaders the shift of the water pattern reduced to its part after the decimal point | V-TERRAIN.021 | The pattern repeats once per cell width, so the reduction changes no pattern coordinate; it keeps the pattern from moving in visible jumps in a long match, where a 32-bit number holds the whole flow distance with steps above one thousandth of a cell width |
| A build reads a copy of the drawn terrain taken in the frame in which it starts; the chunks built for the changes of one frame are replaced together, after the last of their builds and after every earlier set, and of two builds of one chunk the later is drawn | V-TERRAIN.026 | A change shows at most the duration of the slowest build later than it would show chunk by chunk, a few frames; the rule keeps a gap or a step from showing between a new chunk and an old chunk |
| A pointer line that is parallel to the grid plane or points away from it gives no cell | V-TERRAIN.031 | The camera of a level view looks down onto the grid plane, so every place of the pointer on the drawn world meets it; the case only fixes what a program does with a line that no camera of the game forms |
| The pattern coordinates come from the coordinate along the face and the height, or from X and Z for a face between two levels, with linear filtering and one repetition per cell width | V-TERRAIN.013 | Each pattern keeps its own look on every face; on a slope it is stretched, and the state that it shows does not change |
| The angle between a normal and the direction toward the sun is rounded to whole degrees before it is compared | V-TERRAIN.017 | The rounding moves the edge between light and shade by at most half a degree of the slope of a face; a player reads no state from that edge |
| The water pattern starts at the moment at which the match scene is first shown | V-TERRAIN.021 | The pattern shows the direction of the flow by its movement; where it stands at a moment tells nothing about the match |
| The greys of the ground and of the water are computed in floating-point numbers | V-TERRAIN.016, V-TERRAIN.020, V-TERRAIN.022 | The difference from the exact grey is far below one step of a colour channel of the picture |
| The neighbouring positions follow each other around a cell in the order east, lower right, lower left, west, upper left, upper right | V-TERRAIN.027 | The names and the order decide only how the drawing finds corners and faces; every order finds the same corners and draws the same faces |
| A point that lies on the side between two hexagons, where A and D of the rounding differ from their values by the same amount, belongs to the cell that the order A, B, D gives | V-TERRAIN.028 | Such a point is a line without width; a pointer that a player moves never rests on it for more than one frame, and a move of a fraction of a pixel picks the cell on either side |
| A point at exactly one half of the line width from a side is part of the grid line, and Godot decides it in floating-point numbers | V-TERRAIN.029 | The edge of a line moves by far less than one pixel; a player sees the line, not the floating-point rounding of its edge |

## 12. Change history

- Version 1, 2026-12-11: first version, task `PP4-03a`.
- Version 2, 2026-12-12: rewritten for hexagonal cells and the term "prism", task `HX-11a` (`docs/decisions/2026-12-12-hex-switch.md`): V-TERRAIN.001, V-TERRAIN.002, V-TERRAIN.004 to V-TERRAIN.009, V-TERRAIN.011, V-TERRAIN.013, V-TERRAIN.014, V-TERRAIN.019 and V-TERRAIN.021 changed for hexagonal prisms, a smoothing over groups of six prisms in place of the surface nets of eight cubes, ground faces of four and six vertices in place of quads, eight face neighbours and six flow directions toward neighbouring cells; the other rules write "prism" and "ground face"; V-TERRAIN.027 (neighbouring positions around a cell), V-TERRAIN.028 (the cell of a point), V-TERRAIN.029 and V-TERRAIN.030 (the grid lines of a level view) added; §18.5 and §18.9 added to the header; cases 1 to 34 rewritten and cases 35 to 38 added; question `Q-V2-008`.
- Version 3, 2026-12-12: corrected after the review `docs/tasks/HX-11-review.md`, task `HX-11` step d, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). V-TERRAIN.004 holds whether the odd rows are shorter, and the cells of the map follow from it (difference 2); V-TERRAIN.005 defines the shape neighbours, which V-TERRAIN.008 and V-TERRAIN.019 use (difference 4); V-TERRAIN.006 forms a vertex from three whole sums in a fixed order (difference 3); V-TERRAIN.026 builds from a copy and replaces the chunks of one frame together (differences 5 and 10); V-TERRAIN.029 states the grid plane of each view and draws the grid lines in front of the ground and behind the figures (differences 6 and 7, questions `Q-V2-009` and `Q-V2-010`); new rule V-TERRAIN.031, the cell under the pointer (difference 1); V-TERRAIN.002, V-TERRAIN.010, V-TERRAIN.011, V-TERRAIN.016, V-TERRAIN.021 and V-TERRAIN.028 state the width of the numbers, the tie of a pixel, exact checks and the reduced shift of the water pattern (difference 10). Case 6 uses a terrain whose levels lie on a plane (difference 8); cases 5, 26, 28 and 37 have new lines, cases 39 and 40 are new; the paragraph "Terrain cases" names cases 29 and 37 (difference 9).
