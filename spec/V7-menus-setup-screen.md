# V7 Menus and setup screen

## 1. Header

- Systems: `V-MENU`
- GDD sections: §3.2, §5.8, §18.5, §19.6
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, N1-protocol-server-bridge.md, A1-automated-build.md, A6-statistics-crash-reports.md
- Status: reviewed
- Version: 4

## 2. Function

The menus are what a person sees of the game outside a match. The game starts on a main menu, from which the person starts a match against the computer, hosts a match, joins a match, or changes the settings. On the setup screen the person chooses what match setup offers: the count of players, the teams, the kind and the size of the map, its number, the match speed, whether orders are accepted during a pause, which messages a match recording keeps, and what a surrender does. During a match, Escape opens a menu that pauses a match against the computer and lets the person leave. On the key screen the person gives every action of the game another key.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §3.2 | The simulation divides the world into cells: hexagonal columns of | Other file: `W1-terrain.md` states the cells, the levels and the columns of the map |
| §3.2 | The hexagons stand with a corner up and a corner down, | Other file: `W1-terrain.md` states the rows in which the cells stand |
| §3.2 | The rows are numbered from 0, and every odd row | Other file: `W1-terrain.md` states the row numbers and the shift of the odd rows |
| §3.2 | Each cell shares a side with 6 neighbouring cells, | Other file: `W1-terrain.md` states the neighbouring cells of a cell |
| §3.2 | In this document a cell next to another cell, | Explanation: states how the GDD uses the words "next to" and "touching"; no rule of this file reads a neighbouring cell |
| §3.2 | The cells form straight lines in 3 directions: | Other file: `W1-terrain.md` states the three directions of the straight lines of cells |
| §3.2 | A cell's width is the distance between the centres | Other file: `W1-terrain.md` states the width of a cell and the distance between rows |
| §3.2 | A radius or a range in cells is the straight | Other file: `W1-terrain.md` states the straight distance between the centres of two cells |
| §3.2 | The volume of one cell at one level is a prism: | Other file: `W1-terrain.md` states the prism |
| §3.2 | A prism touches 8 others across a face: | Other file: `W2-water.md` states the face neighbours of a prism |
| §3.2 | A level is not as tall as a cell is | Other file: `V2-terrain-water-drawing.md` states the height at which a level is drawn; the simulation counts whole levels |
| §3.2 | A level is about 1.4 m tall, the height of | Explanation: gives sizes in metres as an example; no rule reads a metre |
| §3.2 | A slope of 1 level per cell, which piles and | Explanation: a consequence of the height of a level for the angle at which a slope is drawn |
| §3.2 | The simulation counts whole cells and whole levels; the ratio | Other file: `W1-terrain.md` states that the simulation counts whole cells and whole levels |
| §3.2 | The map's width in cells along a row and its height | V-MENU.019, V-MENU.027 |
| §3.2 | A unit crosses a map at 2 cells/s (§10.5), so | Other file: `U2-movement.md` states the time that a unit needs to cross a map and holds the case with the source `GDD §3.2` for the 100 s |
| §3.2 | A map of 200 rows also takes 100 s to cross: | Other file: `U2-movement.md` states the time that a unit needs to cross the rows of a map |
| §3.2 | The smallest map is 128 cells along a row and as many rows (provisional). | V-MENU.008, V-MENU.019, V-MENU.026 |
| §3.2 | The largest map is 512 cells along a row and | V-MENU.008, V-MENU.019 |
| §3.2 | The map generator offers two kinds of map. | V-MENU.018, V-MENU.078, V-MENU.079 |
| §3.2 | On a symmetric map, every player's share of the map | Other file: `W7-map-generation.md` states the symmetric map |
| §3.2 | The shares are made equal by a half turn about | Question: Q-W1-006 and `Q-W1-007` (which symmetry a symmetric map of each count of players takes, and whether match setup offers a symmetric map for a count of players other than 2 and 4; V-MENU.077, V-MENU.078 and V-MENU.079 are written for the recommended options); `W7-map-generation.md` states how the shares are made equal |
| §3.2 | For the mirror across the middle column, every odd row | Other file: `F3-parameters-match-setup.md` states that the width of such a map is the number of cells of an even row (F-SETUP.001) |
| §3.2 | The mirror across the middle column allows every height. | Explanation: a consequence of the geometry of the rows; the mirror across the middle column sets no condition on the height, so V-MENU.077 holds the height field to the parity of the half turn or of the mirror across the middle row |
| §3.2 | The half turn and the mirror across the middle row | V-MENU.016, V-MENU.077 |
| §3.2 | With full rows, a half turn needs an even number | V-MENU.077 |
| §3.2 | With the shorter odd rows, a half turn and a | V-MENU.077 |
| §3.2 | A map for 4 players needs both mirrors and therefore | V-MENU.077 |
| §3.2 | On a balanced map, the shares differ in shape, but | Other file: `W7-map-generation.md` states the balanced map |
| §3.2 | A player's share is the cells whose centres lie closer | Other file: `W7-map-generation.md` states the share of a player |
| §3.2 | The generator places the stone that sets the population target | Other file: `W7-map-generation.md` states where the generator places stone |
| §3.2 | Every generated map has a number. | V-MENU.021 |
| §3.2 | The players see it and can enter it at | V-MENU.020, V-MENU.021, V-MENU.056 |
| §3.2 | The generator makes the same map again from that | Other file: `F3-parameters-match-setup.md` states that the map follows from the map number, the kind of map, the width, the height and the count of players (F-SETUP.010) |
| §3.2 | Each cell holds, for each level: | Other file: `W1-terrain.md` states what a cell holds for each level |
| §3.2 | Material: soil, stone, metal ore, time crystal, or open space | Other file: `W1-terrain.md` states the material of a prism |
| §3.2 | For a prism that is rubble: the stone and | Other file: `W1-terrain.md` states the record of a rubble prism |
| §3.2 | Water: full or dry (§7.1). | Other file: `W2-water.md` states the water of a prism |
| §3.2 | Occupancy by a building, wall, or tunnel. | Other file: `S1-buildings.md` states the occupancy of a prism |
| §3.2 | Each player's map state: black, fog, or visible (§10.6). | Other file: `U5-sight-fog.md` states the map state of each player |
| §3.2 | Each surface cell also holds its fertility (§8.2), timber stock | Other file: `W1-terrain.md` states what a surface cell holds |
| §3.2 | A surface cell full of water is a channel cell | Other file: `W3-channels.md` states the channel cell |
| §3.2 | Structural support is not stored either: it follows from the | Other file: `W6-structural-support.md` states that support is computed and not stored |
| §3.2 | Movement speed follows from slope (§10.5), mud, and water (§7.3), | Other file: `U2-movement.md` states the movement speed of a cell |
| §3.2 | Godot draws the terrain smoothed. | Other file: `V2-terrain-water-drawing.md` states how the terrain is drawn |
| §3.2 | The simulation stays discrete and deterministic (§19.4). | Other file: `F1-numbers-time-jobs.md` states that the simulation holds whole numbers and fixed-point numbers only (F-FIX.001) and that two runs agree in every bit (F-TICK.031) |
| §5.8 | A player's zone of control is the ground where that | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | City centers and time towers (§15.7) anchor it. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Besides anchoring the zone, a city center: | Explanation: introduces the list of four items that follows |
| §5.8 | Recruits workers. | Other file: `P1-production-combining.md` states the recruiting of workers |
| §5.8 | Carries out the player's early research, until the player builds | Other file: `P2-research.md` states the early research of a city center |
| §5.8 | Accepts every gathered ordinary resource, and time crystals while the | Other file: `E1-resources.md` states where gathered resources are accepted |
| §5.8 | Houses population and raises the population cap (§9.2), so a | Other file: `E6-population.md` states housing and the population cap |
| §5.8 | The zone spreads outward from each of the player's city | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Every area enclosed by the player's walls that contains a | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The zone is therefore everywhere between a player's walls and | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A city center or time tower that no wall encloses | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Ground outside every player's zone is neutral, and any player | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | An area counts as enclosed from the moment its | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A gate, open or closed, is part of the ring. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A breach (§5.7) opens a part of the area. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | For a breach and a city center or time | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Until the breach is repaired, every cell of the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Every other cell of the area stays in the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Wall cells that were destroyed side by side are | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A ring with several city centers or time towers | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A ring that has not yet been closed encloses nothing. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Where the 5-cell zones of two players overlap, the overlap | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Consequence: an attacker who breaches a ring can build | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A wider breach opens a wider triangle, and a | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player with no city center and no time tower | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The ground the zone covered becomes open: enemies can build | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The player can also still build there, so the player | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | An enemy who builds both a city center and a | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player who builds a time tower on the ruins | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The ruins of a time tower are the time | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | They lie on the surface of the cells of | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Where the ground under the tower was dug away, | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Workers can dig and fill the cells of the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A time tower can be built on the ruins | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Workers can mine the crystals out of the ruins | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Building there is possible once the ruins lie outside the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | In a match of two players, eliminating the enemy wins. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | In a match of more than two, it eliminates only | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The match ends when every player that is not | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Those players win, and with them every eliminated player | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player who has no time tower is eliminated when | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | When a player has no city center and no time | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | At the start of a match it starts only when | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | If the player has not completed a new city center | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Completing a city center or a time tower stops the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The countdown runs on game time and is part of | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player who is captured (Capture, above) has neither, so | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Consequence: a player cannot avoid elimination by hiding a few | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A match has 2 to 8 players. | V-MENU.008, V-MENU.011, V-MENU.012, V-MENU.013 |
| §5.8 | Each player holds a cooperation level toward each other | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009, F-SETUP.043) |
| §5.8 | War is the lowest level and shared ground the | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | The level in force between two players is the | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | Match setup can put players in teams. | V-MENU.015 |
| §5.8 | It accepts every division of the players into at | V-MENU.014, V-MENU.016, V-MENU.017 |
| §5.8 | The players of a team start with the level | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.043) |
| §5.8 | During the match a player raises or lowers its | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A raise comes into force when the other player | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A lowering comes into force at once, and both | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A raise is refused if it would leave no | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A teammate of a player is every player with | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | Every other player is its enemy. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | The team of a player is the player and | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | Teammates share sight (§10.6), cannot harm each other, pass each | Other file: `U5-sight-fog.md` states the shared sight of teammates; the rule files of combat, of movement and of victory state the other three effects and read F-SETUP.009 |
| §5.8 | Each teammate keeps its own zone of control, economy and | Other file: `S5-zone-victory.md` states that each teammate keeps its own zone of control |
| §5.8 | "Cannot harm each other" covers attacks; ground that a teammate | Other file: `U4-combat.md` states what teammates cannot do to each other |
| §5.8 | With alliance in force, neither player can build in | Other file: `S5-zone-victory.md` states where a teammate can build |
| §5.8 | With shared ground in force, each can build in | Other file: `S5-zone-victory.md` states where a teammate can build |
| §5.8 | When the level between two players falls to war, | Other file: `S5-zone-victory.md` states what follows when a cooperation level falls to war |
| §5.8 | A building that stands in an enemy's zone keeps | Other file: `S5-zone-victory.md` states what follows when a cooperation level falls to war |
| §5.8 | The cooperation levels are part of the reversible state | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.043) |
| §5.8 | Consequence: shared ground lets two bases grow into one, | Explanation: a consequence of the rules of building in the zone of a teammate |
| §5.8 | Each player starts with 3 workers (provisional) and nothing else: | Other file: `G1-gliders-anti-air.md` states the start of each player with workers on a glider |
| §5.8 | The 3 workers arrive together on one glider that enters | Other file: `G1-gliders-anti-air.md` states the starting glider |
| §5.8 | The map sets one entry point per player on its | Other file: `W7-map-generation.md` states the entry points of a map |
| §5.8 | Each entry point is as far from its nearest neighbour | Other file: `W7-map-generation.md` states the distance between entry points |
| §5.8 | Every glider enters heading into the map. | Other file: `G1-gliders-anti-air.md` states the heading of a starting glider |
| §5.8 | The player steers the glider to choose a site and | Other file: `S5-zone-victory.md` states the founding of the first city center |
| §5.8 | Each player's first city center costs nothing. | Other file: `S5-zone-victory.md` states the cost of the first city center |
| §5.8 | The cost of a city center after the first and | Other file: `S5-zone-victory.md` states the cost of every later city center |
| §5.8 | The glider stays where it landed as an ordinary glider | Other file: `G1-gliders-anti-air.md` states what the starting glider is after it has landed |
| §5.8 | A player may surrender. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023), and `V5-orders-drawing-tools.md` states the order surrender by which a person gives it in every match (§18.10) |
| §5.8 | Match setup chooses what a surrender does (`Q-F3-019`). | V-MENU.025 |
| §5.8 | With the choice "neutral", which holds unless it is | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023) |
| §5.8 | With the choice "computer", a computer player takes over | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023, F-SETUP.044) |
| §5.8 | A rewind to a moment before a surrender restores | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023, F-SETUP.044) |
| §5.8 | If the person has left the server by then, | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.045) |
| §5.8 | In a match with more than one human player, each | Other file: `F3-parameters-match-setup.md` states the pauses of a match and the direct request `resume` (F-SETUP.007, F-SETUP.024, F-SETUP.025, F-SETUP.026, F-SETUP.027, F-SETUP.028, F-SETUP.029, F-SETUP.030, F-SETUP.033, F-SETUP.036), and `V5-orders-drawing-tools.md` states the orders pause, resume and agree to end a pause by which a person gives them in every match (§18.10) |
| §5.8 | An eliminated player cannot pause. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.024) |
| §5.8 | A pause ends at the first of these moments: | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.033) |
| §5.8 | When no such other player exists, the pause ends | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.033) |
| §5.8 | No other player ends a pause. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.033) |
| §5.8 | A surrender that a player orders during a pause | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.030, F-SETUP.049) |
| §5.8 | In a match with exactly one human player, that | V-MENU.034, V-MENU.035, V-MENU.036, V-MENU.068 |
| §5.8 | A pause that is ordered while the match is | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.046) |
| §5.8 | One player can queue several of its pauses (`Q-F3-021`). | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.046) |
| §5.8 | When the running pause ends, the first queued pause | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.049) |
| §5.8 | A queued pause of a player that is eliminated | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.049) |
| §5.8 | During a pause the server refuses every order. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.030) |
| §5.8 | The players can look at the map, send messages, | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.030, F-SETUP.032, F-SETUP.033, F-SETUP.034, F-SETUP.046, F-SETUP.048) |
| §5.8 | Match setup offers the match rule "orders during a | V-MENU.023, V-MENU.026 |
| §5.8 | When a pause and a rewind are ordered for | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.028, F-SETUP.049) |
| §5.8 | No pause follows the rewind. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.027, F-SETUP.028) |
| §5.8 | During a pause that stands before a rewind, every | Other file: `N2-player-views.md` states the notice that a rewind follows a pause |
| §5.8 | A pause is the one order that a player | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.047) |
| §5.8 | The pauses a player has used are not restored | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.026) |
| §5.8 | Players can send text messages to all players or to | Other file: `F3-parameters-match-setup.md` states the text messages (F-SETUP.032, F-SETUP.034, F-SETUP.037, F-SETUP.038), and `V6-panels.md` states the panel in which a player writes and reads them |
| §5.8 | An eliminated player sends and receives messages like every | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.034) |
| §5.8 | A player can block another player: from then on | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.048) |
| §5.8 | The blocked player is not told (`Q-F3-018`). | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.048) |
| §5.8 | Match setup chooses whether a match recording keeps no | V-MENU.024, V-MENU.026, V-MENU.056 |
| §5.8 | Match setup offers a match speed that scales every economic | V-MENU.022 |
| §5.8 | The default speed uses the timings in this document, which | V-MENU.026 |
| §5.8 | Faster speeds divide those timers by a fixed factor. | Other file: `F3-parameters-match-setup.md` states the division of a timer by the factor of the match speed (F-SETUP.019, F-SETUP.021) |
| §5.8 | Match setup offers four speeds, with factors 1×, 1.5×, 2× | V-MENU.008, V-MENU.022 |
| §5.8 | Combat, the strike time and the time between hits | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.022) |
| §5.8 | When a player is eliminated, that player's units stay on | Other file: `S5-zone-victory.md` states what happens to the units of an eliminated player |
| §5.8 | Spies convert them faster than other units; the factor is | Other file: `Y3-conversion.md` states the conversion of the units of an eliminated player |
| §5.8 | An eliminated player's buildings stay standing as neutral structures that | Other file: `S5-zone-victory.md` states the neutral buildings of an eliminated player |
| §5.8 | Any player can recycle one (§8.7) or convert it with | Other file: `Y3-conversion.md` states the conversion of a neutral building |
| §5.8 | Converting a neutral building takes the time of a building | Other file: `Y3-conversion.md` states the time of that conversion |
| §5.8 | Stored resources and gliders stay inside a building and pass | Other file: `Y3-conversion.md` states what passes to the player who converts |
| §5.8 | A player who converts a neutral city center or time | Other file: `S5-zone-victory.md` states the zone of a converted city center or time tower |
| §5.8 | The time tower that eliminates a player, built on the | Other file: `S5-zone-victory.md` states the time tower on the ruins |
| §5.8 | Consequence: city centers and time towers are the structures a | Other file: `S5-zone-victory.md` states which structures a player has to defend |
| §5.8 | Destroying them all opens the enemy's land to building, and | Other file: `S5-zone-victory.md` states what follows when all of them are destroyed |
| §5.8 | Mining all the crystals of the ruins takes as | Other file: `S5-zone-victory.md` states the time tower on the ruins and the mining of the ruins |
| §5.8 | Mutants (§10.10) never strike enemy city centers, and strike an | Other file: `U8-mutants-healing.md` states what a mutant strikes |
| §18.5 | The views let a player watch and command | Other file: `V1-camera-views.md` states the views on screen |
| §18.5 | Every view obeys sight (§10.6): it never shows | Other file: `V1-camera-views.md` states that every view on screen draws only what the view of the player holds |
| §18.5 | The default view shows the world from above, | Other file: `V1-camera-views.md` states the surface view |
| §18.5 | Ground above underground cells that the player has | Other file: `V1-camera-views.md` states the see-through ground |
| §18.5 | The player switches between three settings: | Other file: `V1-camera-views.md` states the three settings of the see-through ground |
| §18.5 | Graded (default) Above every underground cell the player has | Other file: `V1-camera-views.md` states the setting "graded" |
| §18.5 | In sight only Only above underground cells that | Other file: `V1-camera-views.md` states the setting "in sight only" |
| §18.5 | Off Nowhere. | Other file: `V1-camera-views.md` states the setting "off" |
| §18.5 | Black cells never show through in any setting. | Other file: `V1-camera-views.md` states that black cells never show through |
| §18.5 | Consequence: a player can follow a tunnel raid | Explanation: a consequence of the see-through ground |
| §18.5 | An enemy tunnel shows through only once the player | Explanation: a consequence of the see-through ground above seen cells only |
| §18.5 | A level view cuts the world horizontally at | Other file: `V1-camera-views.md` states the level view |
| §18.5 | The cut level is drawn sharp, with the | Other file: `V1-camera-views.md` states how the cut level is drawn |
| §18.5 | The player picks the cut with the number keys: | Other file: `V1-camera-views.md` states the input actions of the level views and their default key combinations |
| §18.5 | 1 to 7 cut at level −1 to −7. | Other file: `V1-camera-views.md` states the input actions of the level views below ground |
| §18.5 | Holding U with 1 to 7 cuts at level | Other file: `V1-camera-views.md` states the input actions of the level views above ground, among them an input action that is held (V-MENU.058) with the default key U |
| §18.5 | 0 returns to the surface view. | Other file: `V1-camera-views.md` states the input action that returns to the surface view |
| §18.5 | Holding two or more number keys together for | Other file: `V1-camera-views.md` states several levels at once, from the input actions of the level views that are held (V-MENU.058) |
| §18.5 | Every other level is hidden entirely; the levels | Other file: `V1-camera-views.md` states several levels at once |
| §18.5 | With U held, the same works for levels | Other file: `V1-camera-views.md` states several levels at once above ground, from the input actions that are held (V-MENU.058) |
| §18.5 | A single key pressed alone acts at once, | Other file: `V1-camera-views.md` states the single key |
| §18.5 | The player switches between three styles of level view: | Other file: `V1-camera-views.md` states the three styles of level view |
| §18.5 | Cut with faded depth (default) The cut level sharp; | Other file: `V1-camera-views.md` states the style "cut with faded depth" |
| §18.5 | Cut level only The cut level and nothing else. | Other file: `V1-camera-views.md` states the style "cut level only" |
| §18.5 | All levels Every open underground cell at once, | Other file: `V1-camera-views.md` states the style "all levels" |
| §18.5 | A level view above ground cuts through towers | Other file: `V1-camera-views.md` states the level view above ground |
| §18.5 | Inside its own structures the player sees the units | Other file: `V1-camera-views.md` states the units inside the structures of the player |
| §18.5 | An enemy structure shows only its outside, because | Other file: `V1-camera-views.md` states the outside of an enemy structure |
| §18.5 | Selection and orders work in every view. | Other file: `V5-orders-drawing-tools.md` states selection and orders in every view on screen |
| §18.5 | Digging orders and underground wall placement apply to | Other file: `V5-orders-drawing-tools.md` states the cells to which digging orders and underground wall placement apply |
| §18.5 | A unit ordered to a cell on another | Other file: `U2-movement.md` states the path of a unit to a cell on another level |
| §18.5 | The view never changes by itself when the | Other file: `V1-camera-views.md` states that the view on screen does not change when a unit is selected |
| §18.5 | One key switches to a level view cut | Other file: `V1-camera-views.md` states the input action that switches to the level of the selected unit |
| §18.5 | Each underground cell is drawn by its map | Other file: `V1-camera-views.md` states how an underground cell is drawn by its map state |
| §18.5 | Visible: its material, any deposit, open space, | Other file: `V1-camera-views.md` states the drawing of a visible cell |
| §18.5 | Fog: its material, deposit, open space and structures | Other file: `V1-camera-views.md` states the drawing of a fogged cell |
| §18.5 | Black: a plain dark fill, the same for | Other file: `V1-camera-views.md` states the drawing of a black cell |
| §18.5 | An underground cell's material and any deposit in | Other file: `U5-sight-fog.md` states when the material and the deposit of an underground cell become known |
| §18.5 | With prospecting (§8.6), cells up to 2 cells | Other file: `U5-sight-fog.md` states the cells that prospecting makes known |
| §18.5 | Before that, the cell is black, even directly | Other file: `U5-sight-fog.md` states that such a cell stays black |
| §18.5 | Consequence: where to dig is a guess until | Explanation: a consequence of the discovery of geology by digging |
| §18.5 | A player cannot see in advance whether stone | Explanation: a consequence of the discovery of geology by digging |
| §18.5 | All views share one camera position and one | Other file: `V1-camera-views.md` states the one camera position and the one cell grid |
| §18.5 | The level view shows: | Explanation: introduces the list of six items that follows |
| §18.5 | Tunnel connections. | Other file: `V1-camera-views.md` states what the level view shows |
| §18.5 | Underground walls. | Other file: `V1-camera-views.md` states what the level view shows |
| §18.5 | Water levels. | Other file: `V1-camera-views.md` states what the level view shows |
| §18.5 | Flooded passages. | Other file: `V1-camera-views.md` states what the level view shows |
| §18.5 | Foundations. | Other file: `V1-camera-views.md` states what the level view shows |
| §18.5 | Excavated support areas. | Other file: `V1-camera-views.md` states what the level view shows |
| §18.5 | Every key is rebindable. | V-MENU.041, V-MENU.042, V-MENU.043, V-MENU.044, V-MENU.045, V-MENU.046, V-MENU.047, V-MENU.048, V-MENU.049, V-MENU.058, V-MENU.063, V-MENU.070 |
| §18.5 | The number keys are taken by level views, | Other file: `V5-orders-drawing-tools.md` states the input actions of the control groups and their default key combinations |
| §19.6 | The server is the only authority (§19.1). | Other file: `N1-protocol-server-bridge.md` states the server as the only authority (N-SERVER.001) |
| §19.6 | Each client sends commands and receives a view: the part | Other file: `N1-protocol-server-bridge.md` states the commands and the views (N-PROTO.008, N-SERVER.014) |
| §19.6 | A client never receives the full world. | Other file: `N1-protocol-server-bridge.md` states this sentence as a rule (N-SERVER.015) |
| §19.6 | Consequence: a modified client cannot reveal hidden units, soldiers inside | Explanation: a consequence of the views that the server sends |
| §19.6 | A design where each client runs the full simulation from | Explanation: names the design that is not used |
| §19.6 | The client does not predict outcomes ahead of the server. | Other file: `N1-protocol-server-bridge.md` states this sentence as a rule (N-BRIDGE.004) |
| §19.6 | It draws the last two views it received and moves | Other file: `N1-protocol-server-bridge.md` states the two views and the draw fraction (N-BRIDGE.005, N-BRIDGE.006) |
| §19.6 | In a real-time strategy game, a delay of about 0.1 | Explanation: gives the reason why the delay is accepted |
| §19.6 | Single-player and local matches run the same server inside the | V-MENU.009, V-MENU.010, V-MENU.028, V-MENU.050, V-MENU.051, V-MENU.053, V-MENU.054, V-MENU.057, V-MENU.062, V-MENU.072 |
| §19.6 | The network library and the online platform services (matchmaking, accounts) | Other file: `N3-network-online-services.md` states the network transport, the network library and the online services |

## 4. State

This file stores no value.

## 5. Rules

### V-MENU.001

The screens of this file are the main menu, the setup screen, the join screen, the lobby screen, the settings screen, the key screen, the match scene, the in-match menu and the question "Leave the match?" (V-MENU.038). At each moment the game shows one base screen: the main menu, the setup screen, the join screen, the lobby screen, the settings screen, the key screen or the match scene. While the match scene is the base screen, at most one of the in-match menu, the question "Leave the match?", the settings screen and the key screen stands over it. The shown screen that stands over every other shown screen stands in front, and only the screen that stands in front handles input events. A rule of this file that shows a screen over the match scene replaces the screen that stood over the match scene; a rule that shows a screen in every other way makes it the base screen, and every other screen of this file is then no longer shown.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.002

A rule of this file acts at the moment at which Godot hands a script of the game an input event or at which the bridge emits a signal (N-BRIDGE.005), and it ends before the script handles the next input event or signal. A person chooses an entry of a screen when Godot emits the signal `pressed` of the button of that entry. A disabled entry emits no signal `pressed`, so choosing it changes nothing.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.003

When the game process starts without the two arguments of A-CI.028, the game first reads the settings file (V-MENU.049) and then shows the main menu.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.004

The main menu holds five entries, in this order: "Play against the computer", "Host a match", "Join a match", "Settings" and "Quit".

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.005

On the main menu, choosing "Play against the computer" shows the setup screen in computer mode (V-MENU.009), choosing "Host a match" starts hosting (V-MENU.050), choosing "Join a match" shows the join screen (V-MENU.055), and choosing "Settings" shows the settings screen (V-MENU.041).

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.006

Choosing "Quit" on the main menu ends the game process: the script calls the method `quit` of the scene tree of Godot. N-BRIDGE.008 states what the bridge does when the game process ends.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.007

The settings screen and the key screen each hold the entry "Back". Choosing "Back" on the key screen shows the settings screen in the place of the key screen: over the match scene if the key screen stood over it, and as the base screen otherwise. Choosing "Back" on the settings screen shows the screen from which the settings screen was opened: the main menu (V-MENU.005), or the in-match menu over the match scene (V-MENU.037).

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.008

Each time the setup screen or the lobby screen is shown, its script calls the method `setup_limits` of `MatchBridge`. The method has no argument and returns a Godot `Dictionary` with these keys, each a Godot `String`, in this order; each value is the base value (F-PARAM.001) with which the bridge was built. (a) `count_min`, a Godot `int`: the number of param:match.player.count_min. (b) `count_max`, an `int`: the number of param:match.player.count_max. (c) `side_min`, an `int`: the number of param:map.size.side_min. (d) `side_max`, an `int`: the number of param:map.size.side_max. (e) `number_max`, an `int`: the number of param:map.number.offered_max. (f) `speed_factors`, a Godot `Array` of four Godot `String` values: the decimal texts of param:match.speed.first_factor, param:match.speed.second_factor, param:match.speed.third_factor and param:match.speed.fourth_factor, in this order. The setup screen and the lobby screen take these limits from the dictionary and from nowhere else; the rules of this file name them by their keys.

Origin: GDD §5.8

### V-MENU.009

The setup screen has two modes: computer mode, for a match against the computer, in which one person plays against computer players on the in-process server (N-BRIDGE.002); and host mode, for a hosted match (V-MENU.050). It shows one player row for each player number from 0 to the chosen count of players minus 1, in ascending order of the player numbers; the player row of the player number n is the row n. Each player row shows the kind of its player and its team selector (V-MENU.015).

Origin: GDD §19.6

### V-MENU.010

In computer mode exactly one player row is the person row, whose player is the human player that the person plays, and every other player row is a computer row, whose player is a computer player. The person row shows the text "You", and each computer row shows the text "Computer" and the entry "Play this player". Choosing "Play this player" on a computer row makes that row the person row and the former person row a computer row; no team number changes.

Origin: GDD §19.6
Question: Q-V7-008

### V-MENU.011

The count field of the setup screen holds the chosen count of players. It is a number field of Godot (`SpinBox`) with the lowest value `count_min`, the highest value `count_max` and a step of 1. A whole number text is a text that consists of one or more decimal digits, with at most one sign "+" or "-" directly before the first digit, and of nothing else; its number is the whole number that the digits form, taken below 0 if the sign is "-". When the person confirms a typed text, by the key Enter or by moving the focus away, the field holds the number of the text if the text is a whole number text and its number is from `count_min` to `count_max`, `count_min` if that number is below `count_min`, and `count_max` if it is above `count_max`. Every other text, the empty text included, leaves the field unchanged. If `count_min` is above `count_max`, the field holds `count_min`, and V-MENU.016 disables "Start".

Origin: GDD §5.8
Question: Q-V7-008

### V-MENU.012

When the chosen count of players rises, the setup screen adds one player row for each new player number at the end, in ascending order. Each new player row is a computer row, and its team number is its player number.

Origin: GDD §5.8
Question: Q-V7-008

### V-MENU.013

When the chosen count of players falls, the setup screen removes every player row whose player number is not below the new count. If the person row (computer mode) or the host row (host mode, V-MENU.051) is removed, the row 0 becomes the person row or the host row; a joined person who held the row 0 then waits (V-MENU.066).

Origin: GDD §5.8
Question: Q-V7-008

### V-MENU.014

When the chosen count of players falls, each remaining player row whose team number is not below the new count gets the team number that equals its player number, after V-MENU.013. Every other team number stays.

Origin: GDD §5.8
Question: Q-V7-008

### V-MENU.015

The team selector of a player row offers the team numbers from 0 to the chosen count of players minus 1, in ascending order, and shows each team number t as the number t plus 1. The team number of a player row is the team number chosen in its selector.

Origin: GDD §5.8

### V-MENU.016

The entry "Start" of the setup screen is enabled while all of these hold, and disabled at every other time. (a) `count_min` is not above `count_max`, `side_min` is not above `side_max`, and, while V-MENU.077 applies, the lowest value of the height field is not above its highest value. (b) At least two player rows have different team numbers. (c) No waiting start exists (V-MENU.029). (d) In host mode, every person row is held by a joined person (V-MENU.052). Every division of the players into teams for which (b) holds is accepted, whatever the count of players of each team.

Origin: GDD §5.8

### V-MENU.017

While every player row of the setup screen has the same team number, the setup screen shows the notice "All players are in one team. Put a player in another team to start." At every other time it does not show it.

Origin: GDD §5.8
Question: Q-V7-008

### V-MENU.018

The map kind selector of the setup screen offers two entries, in this order: "Symmetric", for the name `symmetric` of the setup value `map_kind`, and "Balanced", for the name `balanced`.

Origin: GDD §3.2

### V-MENU.019

The width field and the height field of the setup screen are two number fields of the kind of V-MENU.011. The width field holds the width of the map in cells along a row, with a step of one cell, and the height field holds its height in rows, with a step of one row. Each has the lowest value `side_min` and the highest value `side_max`, and the person chooses each apart from the other. A confirmed whole number text (V-MENU.011) gives its number if that number is from `side_min` to `side_max`, `side_min` if it is below `side_min`, and `side_max` if it is above `side_max`; a confirmed text that is no whole number text leaves the field unchanged. If `side_min` is above `side_max`, both fields hold `side_min`, and V-MENU.016 disables "Start". While V-MENU.077 applies, that rule and not this one states the lowest value, the highest value, the step and the confirmed numbers of the height field.

Origin: GDD §3.2
Question: Q-V7-008

### V-MENU.020

The map number field of the setup screen is a text field. When the person confirms a text in it, by the key Enter or by moving the focus away, the field takes the number that the text forms as the map number if the text consists of one or more decimal digits and of nothing else and that number is not above `number_max`; it then shows the number without leading zeros. Every other text, the empty text included, is replaced by the map number that the field held before.

Origin: GDD §3.2
Question: Q-V7-003
Question: Q-V7-008

### V-MENU.021

When the setup screen is shown from the main menu, and each time the person chooses its entry "New number", the setup screen draws a map number and shows it in the map number field: a whole number from 0 to `number_max`, each with the same chance, given by the method `randi_range` of a `RandomNumberGenerator` of Godot that the game seeds once at the start of the game process by its method `randomize`. The draw takes nothing from `random.state` (F-TICK.024), and the map number reaches the match only as the setup value `map_number`.

Origin: GDD §3.2
Question: Q-V7-003

### V-MENU.022

The speed selector of the setup screen offers four entries, in this order, for the names `first`, `second`, `third` and `fourth` of the setup value `match_speed`. The entry n shows the n-th text of `speed_factors`, followed by the sign "×".

Origin: GDD §5.8

### V-MENU.023

The check box "Orders during a pause" of the setup screen gives the setup value `pause_orders` the name `allowed` while it is checked and the name `refused` while it is not checked.

Origin: GDD §5.8

### V-MENU.024

The selector "Messages kept in the recording" of the setup screen offers three entries, in this order: "None", for the name `none` of the setup value `recorded_messages`; "All messages", for `all`; and "Only messages to all players", for `public`.

Origin: GDD §5.8

### V-MENU.025

The selector "After a surrender" of the setup screen offers two entries, in this order: "Neutral", for the name `neutral` of the setup value `surrendered_player`, and "Computer player", for `computer`.

Origin: GDD §5.8

### V-MENU.026

When the setup screen is shown from the main menu, it holds these choices. The count of players is `count_min`. The row 0 is the person row (computer mode) or the host row (host mode), and every other player row is a computer row. The team number of each player row is its player number. The map kind selector shows "Symmetric" if V-MENU.078 enables that entry at the count `count_min`, and "Balanced" otherwise. The width and the height are `side_min`; if V-MENU.077 applies to these choices, the height field then receives `side_min` by that rule. The map number is drawn (V-MENU.021). The speed selector shows its first entry. The check box "Orders during a pause" is not checked. The selector of V-MENU.024 shows "None", and the selector of V-MENU.025 shows "Neutral".

Origin: GDD §5.8
Question: Q-V7-002
Question: Q-F3-016

### V-MENU.027

The setup values of the setup screen are a Godot `Dictionary` with these keys, each a Godot `String`, in this order. (a) `player_count`, a Godot `int`: the chosen count of players. (b) `player_kinds`, a Godot `Array` with one `String` for each player row, in ascending order of the player numbers: `human` for the person row of computer mode, for the host row and for each person row of host mode, and `computer` for each computer row. (c) `teams`, an `Array` with the team number of each player row as an `int`, in the same order. (d) `map_kind`, a `String`. (e) `map_width` and (f) `map_height`, each an `int`. (g) `map_number`, an `int`. (h) `match_speed`, (i) `pause_orders`, (j) `recorded_messages` and (k) `surrendered_player`, each a `String`. (l) `parameter_changes`, an empty `Array`. The dictionary holds no key `seed`: the server forms the seed (N-SERVER.007).

Origin: GDD §3.2

### V-MENU.028

Choosing "Start" on the setup screen in computer mode calls `start_local` of `MatchBridge` with the setup values of V-MENU.027. If the method returns true, a waiting start exists from this moment (V-MENU.029). If it returns false, no waiting start exists, and the setup screen shows the notice of a rejected setup (V-MENU.030).

Origin: GDD §19.6

### V-MENU.029

A waiting start is the time from a call of `start_local` that returned true (V-MENU.028), or from the sending of a setup in host mode (V-MENU.053), to the first of these moments: the bridge emits `view_received` (V-MENU.032); the bridge emits `event_received` with the name `setup_rejected` (V-MENU.030); the person chooses "Back" (V-MENU.031, V-MENU.054). While a waiting start exists, the setup screen shows the notice "Starting the match".

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.030

When the bridge emits `event_received` with the name `setup_rejected` while the setup screen is shown, the waiting start ends, and the setup screen shows the notice "The match could not start with these choices." and keeps every choice. The notice stays until the person changes a choice or chooses "Start".

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.031

Choosing "Back" on the setup screen in computer mode first shows the main menu and then calls `end_match` of `MatchBridge`. The signals that the bridge emits during that call change no screen of this file (V-MENU.032, V-MENU.040).

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.032

When the bridge emits `view_received` while a waiting start exists on the setup screen or while the lobby screen is shown (V-MENU.056), the waiting start ends, and the game shows the match scene: the drawing of the views that `V1-camera-views.md` and the other rule files of presentation state. The match is a match against the computer if the setup screen was in computer mode, a hosted match if it was in host mode, and a joined match if the lobby screen was shown; a hosted match and a joined match are network matches. A signal `view_received` at every other moment at which the match scene is not shown changes no screen.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.033

While the match scene stands in front, an input event that acts as the input action `menu_open` (V-MENU.070) shows the in-match menu over the match scene. The in-match menu holds three entries, in this order: "Back to the match", "Settings" and "Leave the match". While the in-match menu stands in front, such an input event chooses "Back to the match". Choosing "Back to the match" closes the in-match menu.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.034

In a match against the computer, the game process holds the menu pause, which is ordered or not ordered; it is not ordered when V-MENU.032 shows the match scene. When V-MENU.033 shows the in-match menu in a match against the computer and the latest view of the bridge (N-BRIDGE.006) does not show that the match is paused, by the view entry that `N2-player-views.md` states for it, the script calls `send_command` of `MatchBridge` with the name `pause` and an empty `Dictionary`, and the menu pause becomes ordered. When that latest view shows that the match is paused, the script calls nothing. The script also calls nothing when the in-match menu stands in front again after "Stay" (V-MENU.038) or after the settings screen (V-MENU.007), and whenever the in-match menu is shown in a network match. In every match the person orders a pause, a resume, an agreement to end a pause and a surrender by the orders of `V5-orders-drawing-tools.md` (§18.10).

Origin: GDD §5.8
Question: Q-V7-005
Question: Q-F3-023

### V-MENU.035

When the person chooses "Back to the match" in a match against the computer while the menu pause is ordered and the latest view of the bridge shows that the match is paused, the script calls `send_request` of `MatchBridge` with the name `resume` and an empty `Dictionary`, and the menu pause is no longer ordered. In every other case choosing "Back to the match" calls nothing, and the menu pause stays as it is.

Origin: GDD §5.8
Question: Q-V7-005

### V-MENU.036

In a match against the computer, while the match scene stands in front and the menu pause is ordered, at each signal `view_received` whose view shows that the match is paused, the script calls `send_request` of `MatchBridge` with the name `resume` and an empty `Dictionary`, and the menu pause is no longer ordered. While a screen stands over the match scene, or while the menu pause is not ordered, such a signal calls nothing; a pause that the person orders by the order `pause` of `V5-orders-drawing-tools.md` therefore lasts until the person orders a resume.

Origin: GDD §5.8
Question: Q-V7-005

### V-MENU.037

Choosing "Settings" in the in-match menu shows the settings screen over the match scene. The script calls no method of `MatchBridge` when the settings screen or the key screen is shown or closed over the match scene.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.038

Choosing "Leave the match" in the in-match menu shows the question "Leave the match?" over the match scene, with the entries "Leave" and "Stay". Choosing "Stay" shows the in-match menu over the match scene again.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.039

Choosing "Leave" on the question "Leave the match?" first shows the main menu and then ends the match for the game (V-MENU.072). The signals that the bridge emits while the match is ended change no screen of this file; if A-TELEM.008 shows the end screen at one of them, the end screen stands over the main menu (V-MENU.060).

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001
Question: Q-A6-001

### V-MENU.040

When the bridge emits `match_removed` while the match scene is shown, every screen of this file that stands over the match scene closes, and the match scene keeps the last picture that it drew. If the latest view of the bridge holds an event `match_statistics`, A-TELEM.008 shows the end screen over the match scene, and when the person presses its button, the script shows the main menu and then ends the match for the game (V-MENU.072). Otherwise the script shows the main menu at once and then ends the match for the game.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-N1-004
Question: Q-A6-001

### V-MENU.041

The settings screen holds the entry "Keys" first, then the entries that other rule files give it, in the alphabetical order of the names of their rule files, and last the entry "Back" (V-MENU.007). Choosing "Keys" shows the key screen in the place of the settings screen: over the match scene if the settings screen stood over it, and as the base screen otherwise.

Origin: GDD §18.5
Question: Q-V7-008

### V-MENU.042

An input action is a name to which the key layout gives one key combination (V-MENU.043). The action list holds every input action of the game: the input actions of the rule files, in the alphabetical order of the names of the rule files, and within one rule file in the order of its rules.

Origin: GDD §18.5

### V-MENU.043

A key combination is one key that is not a modifier key, named by its place on the keyboard as the value `physical_keycode` of Godot names it, together with the set of the modifier keys that are held with it. The modifier keys are Ctrl, Shift, Alt and Meta. An input event matches the key combination of an input action when it is a press of a key that Godot does not mark as an echo, its `physical_keycode` is the key of the combination, and each of its flags `ctrl_pressed`, `shift_pressed`, `alt_pressed` and `meta_pressed` is true exactly for the modifier keys of the combination.

Origin: GDD §18.5
Question: Q-V7-007

### V-MENU.044

The key screen shows one row for each input action of the action list, in its order, and below the rows the entries "Default keys" and "Back". A row shows the text of its input action and the text of its key combination: the names "Ctrl", "Shift", "Alt" and "Meta" of the modifier keys of the combination, in this order, each followed by the sign "+", and then the text that `OS.get_keycode_string` gives for the key that `DisplayServer.keyboard_get_label_from_physical` returns for the place of the key.

Origin: GDD §18.5
Question: Q-V7-007
Question: Q-V7-008

### V-MENU.045

Choosing the key combination of a row on the key screen starts the capture for its input action, and the row shows "Press a key". During the capture, the first input event that is a press of a key that is not a modifier key, and that Godot does not mark as an echo, ends the capture and gives the input action the key combination of that key with the modifier keys held at that moment (V-MENU.046). A press of a modifier key ends nothing. A press of a mouse button ends the capture and changes nothing, and the key screen handles no input event from that press to the release of the same mouse button, so that the release chooses no entry. During the capture no input event acts as an input action, `menu_open` included.

Origin: GDD §18.5
Question: Q-V7-008

### V-MENU.046

When the capture gives an input action the key combination that it has, the key layout does not change. When the capture gives an input action a key combination that other input actions of the action list have, each of these takes the former key combination of the input action, and the input action takes the new one. When no other input action has it, the input action takes it, and its former key combination belongs to no input action. After each of the last two, V-MENU.048 writes the settings file.

Origin: GDD §18.5
Question: Q-V7-004

### V-MENU.047

Choosing "Default keys" on the key screen gives every input action of the action list its default key combination, and V-MENU.048 then writes the settings file.

Origin: GDD §18.5
Question: Q-V7-004

### V-MENU.048

After each change of the key layout by V-MENU.046 or V-MENU.047, the game writes the settings file: the file `user://settings.cfg`, in the form of a `ConfigFile` of Godot, whose section `keys` holds one key for each input action of the action list, in its order. The key is the name of the input action, and its value is a Godot `Array` of five values: the `physical_keycode` of the key of the combination as an `int`, and then one `bool` for each of Ctrl, Shift, Alt and Meta, in this order, true if the key combination holds that modifier key. If the write fails, the key screen shows the notice "The keys could not be saved.", and the key layout keeps the change until the game process ends.

Origin: GDD §18.5
Question: Q-V7-008

### V-MENU.049

When the game process starts (V-MENU.003), every input action of the action list has its default key combination. If the file `user://settings.cfg` exists and Godot reads it as a `ConfigFile`, then, for each input action of the action list, in its order, whose name is a key of the section `keys` with a valid value, the input action takes the key combination of that value as V-MENU.046 states for a capture, without writing the file. A valid value is a Godot `Array` of five values whose first value is an `int` that is above 0, that is not one of the modifier keys, and for which `OS.get_keycode_string` gives a text that is not empty, and whose other four values are each a `bool`. Every other key and every other section of the file changes nothing.

Origin: GDD §18.5
Question: Q-V7-004

### V-MENU.050

Choosing "Host a match" on the main menu starts hosting: the script has the bridge start a server inside the game process of the person, on the network transport, and connect the game to it, by the methods that `N3-network-online-services.md` states. The connection of the game of the host is the setup connection of that server (N-SERVER.005). When hosting has started, the setup screen is shown in host mode (V-MENU.009). When hosting fails, the main menu stays shown with the notice "The match could not be hosted." (V-MENU.076).

Origin: GDD §19.6
Question: Q-N1-002
Question: Q-V7-008

### V-MENU.051

In host mode exactly one player row is the host row, whose player the person who hosts plays; it shows the text "You". Every other player row has a kind selector with the entries "Computer" and "Person": it is a computer row while its selector shows "Computer" and a person row while it shows "Person". A computer row also shows the entry "Play this player", which makes it the host row and the former host row a computer row, as V-MENU.010 states for the person row.

Origin: GDD §19.6
Question: Q-V7-006

### V-MENU.052

In host mode, a joined person is a person whose game the server has welcomed on the network transport (N-SERVER.003) on a connection other than the connection of the game of the host (V-MENU.050), from that welcome to the end of that connection. A person row is free while no joined person holds it. When a person joins, the person takes the free person row with the smallest player number; a joined person who finds no free person row waits. The waiting persons are ordered by the moments at which the server welcomed their games, the earliest first.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-006

### V-MENU.053

Choosing "Start" on the setup screen in host mode sends the setup values of V-MENU.027 to the server as a `setup` protocol message with one seat for each human player, in ascending order of the player numbers: the connection number of the setup connection for the host row, and the connection number of the joined person who holds it for each person row (N-SERVER.006). The script sends it by the method that `N3-network-online-services.md` states, and a waiting start then exists (V-MENU.029).

Origin: GDD §19.6
Question: Q-N1-002

### V-MENU.054

Choosing "Back" on the setup screen in host mode first shows the main menu and then ends hosting: the script calls `end_match` of `MatchBridge` and then ends the server on the network transport as `N3-network-online-services.md` states. The signals that the bridge emits during these calls change no screen of this file.

Origin: GDD §19.6

### V-MENU.055

The join screen holds a text field for the address of the host, the entry "Connect" and the entry "Back". Choosing "Connect" has the bridge connect the game to the server at that address, by the method that `N3-network-online-services.md` states, which also states the form of the address; while the connection is being made, "Connect" is disabled. When the server has welcomed the game, the lobby screen is shown. When the server refuses the game (N-SERVER.003), the script first ends that connection by the method that `N3-network-online-services.md` states. When the connection fails, or when the server has refused the game, the join screen shows the notice "No match was found at this address.", and "Connect" is enabled again; the next choice of "Connect" makes a new connection. Choosing "Back" ends a connection that is being made and shows the main menu.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.056

The lobby screen shows the setup values that the host has chosen, as `N3-network-online-services.md` hands them to the game of a joined person: the player rows with the kind and the team number of each, the row that the person holds or that the person waits (V-MENU.073), the map kind, the width, the height, the map number, the match speed as the text of its entry (V-MENU.022), whether orders are accepted during a pause, which messages a match recording keeps, and what a surrender does. No value on it can be changed. It holds the entry "Leave": choosing it shows the main menu and then ends the connection by the method that `N3-network-online-services.md` states. The match scene is shown at the first view (V-MENU.032).

Origin: GDD §5.8
Question: Q-N1-002
Question: Q-F3-016

### V-MENU.057

The game process keeps these values outside the library `crates/sim`, and no other value of this file: the screens that are shown and the screen that opened the settings screen; the notice that each screen shows; the limits that `setup_limits` returned (V-MENU.008); the mode and the choices of the setup screen; whether a waiting start exists; whether the match is a match against the computer, a hosted match or a joined match; the menu pause (V-MENU.034); the joined persons in the order of the welcomes of their games, the rows that they hold and the waiting persons (V-MENU.052); the typed address of the join screen and whether a connection is being made (V-MENU.055); the setup values that the lobby screen shows and whether the host has started the match (V-MENU.056, V-MENU.073); whether the bridge has emitted `match_removed` for the match of the match scene (V-MENU.071); the key layout, whether a capture runs, with its input action, and whether the key screen waits for the release of a mouse button (V-MENU.045); the held input actions (V-MENU.058); and the `RandomNumberGenerator` of V-MENU.021. None of these values is a state value: no section "State" lists it, the state registry (F-STATE.002) has no entry for it, no snapshot holds it, no rule of the simulation reads it, and a rewind does not change it.

Origin: GDD §19.6

### V-MENU.058

While the match scene stands in front, an input action is held from an input event that acts as that input action (V-MENU.070) to the first later input event that is a release of the key of its key combination. A release of a modifier key ends no hold. When a screen other than the match scene comes to stand in front, no input action is held any more, and an input action is held again only from a new input event that acts as it.

Origin: GDD §18.5

### V-MENU.059

While a screen stands over the match scene, the match scene goes on drawing the views that the bridge emits, under that screen.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.060

The end screen (A-TELEM.008) and the crash notice (A-TELEM.013) stand over the screen that stands in front at the moment at which they are shown, and they stand in front themselves until the person presses their button.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-A6-001
Question: Q-A6-002

### V-MENU.061

When the game process starts with the two arguments of A-CI.028, A-CI.028 holds, and the game shows no screen of this file.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-001

### V-MENU.062

The game holds one node `MatchBridge` from the start of the game process to its end, for every kind of match, and every rule of this file calls the methods of that node. The scripts of the screens are scripts of the Godot project and reach a match only through that node (N-BRIDGE.007).

Origin: GDD §19.6

### V-MENU.063

This file has one input action: `menu_open`, with the text "Open the menu", which the key screen shows for it, and the default key combination Escape without a modifier key.

Origin: GDD §18.5
Question: Q-V7-001

### V-MENU.064

While a person row is free and a person waits, the waiting person who stands first in the order of V-MENU.052 takes the free person row with the smallest player number.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-006

### V-MENU.065

When the connection of a joined person ends, the person is no longer a joined person: the person row that the person held becomes free, or, if the person waited, the person no longer waits.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-006

### V-MENU.066

When the person row that a joined person holds becomes a computer row (V-MENU.051), the host row (V-MENU.013) or a removed row (V-MENU.013), the person waits, at the place in the order of V-MENU.052 that the moment of the welcome of its game gives.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-006

### V-MENU.067

In host mode each person row shows the text by which `N3-network-online-services.md` names the joined person who holds it, or the text "Free" while it is free, and the setup screen shows the count of the waiting persons.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-006
Question: Q-V7-008

### V-MENU.068

In a match against the computer, a view that does not show the match paused closes no screen of this file. When the server rejects the pause of V-MENU.034 (F-SETUP.024), the in-match menu therefore stays in front, and the match goes on under it (V-MENU.059), until the person chooses one of its entries (V-MENU.033).

Origin: GDD §5.8
Question: Q-V7-005

### V-MENU.069

When the connection of the game of a joined person ends while the lobby screen is shown, the game shows the main menu with the notice "The connection to the host has ended." (V-MENU.076). `N3-network-online-services.md` states the signal by which the bridge reports that the connection has ended.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.070

An input event acts as an input action when it matches the key combination of that input action (V-MENU.043) at a moment at which the rules of the rule file of that input action give the input action an effect, and no input action that stands earlier in the action list matches it and has an effect at that moment. The input action `menu_open` has an effect at the moments that V-MENU.033 states.

Origin: GDD §18.5
Question: Q-V7-004

### V-MENU.071

When the connection of the game ends while the match scene of a joined match is shown and before the bridge has emitted `match_removed` for that match, every screen of this file that stands over the match scene closes, and the game shows the main menu with the notice "The connection to the host has ended." (V-MENU.076). After the signal `match_removed`, the end of the connection changes no screen.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.072

The script ends the match for the game according to the kind of match. In a match against the computer, it calls `end_match` of `MatchBridge`. In a hosted match, it calls `end_match` and then ends the server on the network transport as `N3-network-online-services.md` states, as V-MENU.054 does. In a joined match, it ends the connection by the method that `N3-network-online-services.md` states.

Origin: GDD §19.6
Question: Q-V7-008

### V-MENU.073

While the lobby screen is shown and the person waits (V-MENU.052), the lobby screen shows the notice "You wait for a free row." From the moment at which `N3-network-online-services.md` hands the game the report that the host has started the match while the person waits, the lobby screen shows the notice "The match started without you." in its place.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-006
Question: Q-V7-008

### V-MENU.074

When the bridge emits `match_removed` while the lobby screen is shown, the game shows the main menu with the notice "The match has ended." (V-MENU.076) and then ends the connection by the method that `N3-network-online-services.md` states.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.075

While a waiting start exists, every entry, every selector, the check box and every field of the setup screen other than the entry "Back" are disabled, "Start" included (V-MENU.016).

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.076

A rule that shows the main menu with a notice, or that gives the shown main menu a notice (V-MENU.050, V-MENU.069, V-MENU.071, V-MENU.074), replaces every earlier notice of the main menu by that notice. The notice stays until the person chooses an entry of the main menu.

Origin: docs/decisions/2026-12-10-specification-model.md
Question: Q-V7-008

### V-MENU.077

While the map kind selector of the setup screen shows "Symmetric", the height field (V-MENU.019) holds numbers of one parity only, which part (e) or part (f) of F-SETUP.005 accepts. If the chosen count of players equals the count of shares that a half turn around the centre of the map makes, which is two, the field holds even numbers; if it equals the count of shares that the mirror across the middle row and the mirror across the middle column make together, which is four, the field holds odd numbers. At every other count of players the selector does not show "Symmetric" (V-MENU.078, V-MENU.079). Its lowest value is then `side_min`, plus 1 if `side_min` has the other parity; its highest value is `side_max`, minus 1 if `side_max` has the other parity; and its step is two rows. A number n that the field receives gives the lowest value if n is below the lowest value, the highest value if n is above the highest value, n if n has the parity of the field, and n plus 1 otherwise. The field receives the number of a confirmed whole number text (V-MENU.011); a confirmed text that is no whole number text leaves the field unchanged. At each moment at which the person chooses "Symmetric", and at each moment at which the count of players changes while the selector shows "Symmetric", the field receives the number that it holds. While the selector shows "Balanced", V-MENU.019 states the height field, and the field keeps the number that it held when the person chose "Balanced". If the lowest value is above the highest value, the field holds the lowest value, and V-MENU.016 disables "Start".

Origin: GDD §3.2
Question: Q-V7-008
Question: Q-W1-007

### V-MENU.078

While the chosen count of players equals neither of the two counts of V-MENU.077, the count of shares of the half turn and the count of shares of both mirrors, the entry "Symmetric" of the map kind selector is disabled, because part (g) of F-SETUP.005 rejects a symmetric map for such a count of players. At every other time the entry is enabled, unless V-MENU.075 disables the selector.

Origin: GDD §3.2
Question: Q-V7-008
Question: Q-W1-007

### V-MENU.079

While the map kind selector shows "Symmetric", at each moment at which the chosen count of players changes to a count at which V-MENU.078 disables the entry "Symmetric", the selector shows "Balanced", and the height field keeps the number that it holds (V-MENU.019). At each moment at which the count of players changes to a count at which the entry "Symmetric" is enabled, the selector keeps the entry that it shows.

Origin: GDD §3.2
Question: Q-V7-008
Question: Q-W1-007

## 6. Parameters

- param:match.player.count_min
- param:match.player.count_max
- param:map.size.side_min
- param:map.size.side_max
- param:map.number.offered_max
- param:match.speed.first_factor
- param:match.speed.second_factor
- param:match.speed.third_factor
- param:match.speed.fourth_factor

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

This file has no interaction.

## 9. Tests

A probe and a test parameter file are those that section 9 of `F1-numbers-time-jobs.md` defines. A test build of this file is a build of the Godot project and of the bridge with the parameter file `spec/params.toml`, unless the case names a test parameter file.

**Menu cases.** Every case runs in Godot with no window and starts the game process without the two arguments of A-CI.028, unless the case states otherwise. A script of the test hands the game input events and records what the screens show. "The person chooses" an entry means that the script of the test makes Godot emit the signal `pressed` of the button of that entry. "The person types" a text into a field means that the script of the test sets the text of the field and then hands Godot a press of the key Enter. "The person presses" a key means one input event of a press of that key with the modifier keys that the case names, and none where it names none; "the person releases" a key means one input event of a release of that key. "The person clicks" an entry with the left mouse button means a press and then a release of the left mouse button with the mouse over that entry. The tests in code are written when the Godot project exists.

**The probe bridge.** In a test build the node `MatchBridge` is replaced by the probe bridge: a node of the test that has the methods and the signals of `MatchBridge` (N-BRIDGE.001), the method `setup_limits` (V-MENU.008), and the methods and the signals that `N3-network-online-services.md` adds: the methods for starting hosting, ending the server, connecting, ending a connection and sending a setup, and the signals that report that hosting has started or has failed, that the server has welcomed a game, that the server has refused the game, that a connection has failed, that a connection has ended, the setup values that the lobby screen shows, and that the host has started the match. It records each call with its arguments and changes nothing else. `start_local` returns true, unless the case states false. `setup_limits` returns the base values of the parameter file of the test build. The probe bridge emits a signal only where the case states it, in a frame (N-BRIDGE.005), or, where the case says so, during a call of `end_match`. Where the case names a method or a signal of `N3-network-online-services.md` by what it does, the test in code is written when that file exists.

**Probe views.** A probe view is a `MatchView` that the probe bridge emits with `view_received`. Its view entries hold one probe entry `paused`, which stands for the view entry by which `N2-player-views.md` shows that the match is paused; the case states 1 or 0, and a probe view of which the case states nothing holds 0. The tests in code of the cases 30 to 34, 58 and 59 are written when `N2-player-views.md` exists.

**The probe end screen.** In a test build the end screen of A-TELEM.008 is replaced by the probe end screen: a screen with one button, which is shown at the moments at which A-TELEM.008 shows the end screen and which "the person chooses" as an entry. A probe view holds an event `match_statistics` (N-BRIDGE.009) only where the case states it, and then with the `tick_rate` 1 and every list empty.

**The test random source.** In a test build the `RandomNumberGenerator` of V-MENU.021 is replaced by a probe that records the lower and the upper limit of each draw and returns the numbers that the case states, in their order. Where the case states none, it returns 0.

**The test settings folder.** In a test build the folder `user://` is a folder of the test. It holds no file at the start of a case, unless the case states a settings file in it. Where a case says that the write fails, the test makes every write into the folder fail.

**The test action lists.** In a test build the action list (V-MENU.042) holds four input actions, in this order: `menu_open`; and the probe actions `probe_a`, `probe_b` and `probe_c`, with the texts "Probe A", "Probe B" and "Probe C" and the default key combinations A, B and Ctrl with C. Where the case names the second test action list, the action list holds these four and then the probe action `probe_d`, with the text "Probe D" and the default key combination A. Each probe action has an effect while the match scene stands in front, and at no other moment.

**Key numbers.** A key is named in a line `Expected:` by a key number: 1 for the key at the place of A, 2 for B, 3 for C, 4 for Escape and 5 for D, each the place of that key on a US keyboard. The modifier keys of a key combination are named by a sum: 1 for Ctrl, 2 for Shift, 4 for Alt and 8 for Meta.

**The base states.** **The base setup screen**: the main menu is shown with no settings file, the test random source returns 4321, and the person chooses "Play against the computer". **The base match against the computer** is the base setup screen after the person has chosen "Start" and the probe bridge has emitted one probe view. **The base hosted match** is the setup screen in host mode of the first start of case 49 after the person has chosen "Start" and the probe bridge has emitted one probe view. **The base joined match** is the match scene that the lobby screen showed at a probe view (case 54).

**What a test counts.** A name that starts with shown is 1 if the named screen, question or entry is shown, and 0 otherwise. A name that ends with calls is the count of calls: of the named method of the probe bridge; of the method `quit` of the scene tree (quit_calls); of the test random source (draw_calls); or of a method of `N3-network-online-services.md`, named by what it does: host_start_calls for starting hosting, host_end_calls for ending the server, connect_calls for connecting, connect_end_calls for ending a connection, and setup_send_calls for sending a setup. A name that holds notice is 1 if the named notice is shown, and 0 otherwise. A name that holds enabled is 1 if the named entry or field is enabled, and 0 otherwise. computer_mode and host_mode are 1 if the setup screen is in that mode; match_against_the_computer and joined_match are 1 if the match of the match scene is of that kind (V-MENU.032). menu_pause is 1 while the menu pause is ordered (V-MENU.034). capture_runs is 1 while a capture runs. rows is the count of player rows, computer_rows the count of computer rows, person_row the player number of the person row and host_row that of the host row. team_of_row_n is the team number of the row n as its setup value. free_person_rows is the count of free person rows, holder_of_row_n the connection number of the joined person who holds the row n, and waiting_persons the count of the waiting persons (V-MENU.052). A name that starts with sent names a value of the dictionary of the last call of `start_local`, or of the setup that the setup screen sent in host mode; a name of the form sent_x_is_y is 1 if the value under the key x is the name y, and 0 otherwise. A name that starts with key_of names the key number of the key combination of the input action, and a name that starts with modifiers_of the sum of its modifier keys. A name of the form probe_x_acts is the count of input events that acted as the probe action `probe_x` (V-MENU.070), and a name that starts with probe_x_held is 1 if `probe_x` is held (V-MENU.058), and 0 otherwise. file_writes is the count of writes of the settings file. A position is counted from 1.

### Case 1: the main menu at the start

- Rules: V-MENU.001, V-MENU.003, V-MENU.004, V-MENU.062
- Start: a test build; no settings file
- Action: the game process starts
- Expected: shown_main_menu = 1; computed V7.py
- Expected: shown_match_scene = 0; computed V7.py
- Expected: main_menu_entries = 5; computed V7.py
- Expected: position_of_entry_play = 1; computed V7.py
- Expected: position_of_entry_quit = 5; computed V7.py
- Expected: bridge_nodes = 1; computed V7.py

### Case 2: the game started with the arguments of the automated build

- Rules: V-MENU.061
- Start: a test build; a match file of the test and the path of a count file
- Action: the game process starts with the two arguments of A-CI.028, the paths of the match file and of the count file
- Expected: shown_main_menu = 0; computed V7.py
- Expected: start_match_file_calls = 1; computed V7.py

### Case 3: the entries of the main menu

- Rules: V-MENU.002, V-MENU.005, V-MENU.007, V-MENU.041
- Start: the state of case 1
- Action: the person chooses "Settings", then "Back" on the settings screen, then "Join a match", then "Back" on the join screen, then "Play against the computer"
- Expected: shown_settings_screen_after_settings = 1; computed V7.py
- Expected: shown_main_menu_after_first_back = 1; computed V7.py
- Expected: shown_join_screen_after_join = 1; computed V7.py
- Expected: shown_main_menu_after_second_back = 1; computed V7.py
- Expected: shown_setup_screen_after_play = 1; computed V7.py
- Expected: computer_mode = 1; computed V7.py

### Case 4: Quit

- Rules: V-MENU.006
- Start: the state of case 1
- Action: the person chooses "Quit"
- Expected: quit_calls = 1; computed V7.py

### Case 5: the starting choices of the setup screen

- Rules: V-MENU.008, V-MENU.009, V-MENU.010, V-MENU.016, V-MENU.017, V-MENU.021, V-MENU.026
- Start: the state of case 1; the test random source returns 4321
- Action: the person chooses "Play against the computer"
- Expected: setup_limits_calls = 1; computed V7.py
- Expected: rows = 2 players; computed V7.py
- Expected: person_row = 0; computed V7.py
- Expected: computer_rows = 1; computed V7.py
- Expected: team_of_row_0 = 0; computed V7.py
- Expected: team_of_row_1 = 1; computed V7.py
- Expected: map_kind_entry = 1; computed V7.py
- Expected: map_width = 128 cells; computed V7.py
- Expected: map_height = 128 rows; computed V7.py
- Expected: map_number = 4321; computed V7.py
- Expected: draw_calls = 1; computed V7.py
- Expected: draw_lower_limit = 0; computed V7.py
- Expected: draw_upper_limit = 999999; computed V7.py
- Expected: speed_entry = 1; computed V7.py
- Expected: pause_orders_checked = 0; computed V7.py
- Expected: recorded_messages_entry = 1; computed V7.py
- Expected: surrender_entry = 1; computed V7.py
- Expected: start_enabled = 1; computed V7.py
- Expected: one_team_notice = 0; computed V7.py

### Case 6: the count of players at its upper limit

- Rules: V-MENU.011, V-MENU.012
- Start: the base setup screen
- Action: the person types 8 into the count field; then 9; then 7
- Expected: rows_after_typing_the_upper_limit = 8 players; GDD §5.8
- Expected: computer_rows_after_typing_the_upper_limit = 7; computed V7.py
- Expected: team_of_last_row_after_typing_the_upper_limit = 7; computed V7.py
- Expected: rows_after_typing_one_more = 8 players; computed V7.py
- Expected: rows_after_typing_one_less = 7 players; computed V7.py

### Case 7: the count of players at its lower limit

- Rules: V-MENU.011, V-MENU.012, V-MENU.013
- Start: the base setup screen after the person has typed 3 into the count field
- Action: the person types 2 into the count field; then 1; then 3
- Expected: rows_after_typing_the_lower_limit = 2 players; GDD §5.8
- Expected: rows_after_typing_one_less = 2 players; computed V7.py
- Expected: rows_after_typing_one_more = 3 players; computed V7.py
- Expected: team_of_last_row_after_typing_one_more = 2; computed V7.py

### Case 8: whole number texts

- Rules: V-MENU.011, V-MENU.019, V-MENU.077
- Start: the base setup screen
- Action: the person types into the count field, one after another, "x", "3.7", "2+3" and " 4" (a space before the digit); then "+4"; then "-3". The person types "12a" into the width field and the empty text into the height field
- Expected: rows_after_texts_that_are_no_whole_number_text = 2 players; computed V7.py
- Expected: rows_after_plus_four = 4 players; computed V7.py
- Expected: rows_after_minus_three = 2 players; computed V7.py
- Expected: map_width = 128 cells; computed V7.py
- Expected: map_height = 130 rows; computed V7.py

### Case 9: the limits come from the bridge

- Rules: V-MENU.008, V-MENU.011, V-MENU.016, V-MENU.019
- Start: first start: a test parameter file in which `match.player.count_max` has the value 5; the base setup screen. Second start: a test parameter file in which `match.player.count_min` has the value 3 and `match.player.count_max` the value 2; the base setup screen. Third start: a test parameter file in which `map.size.side_min` has the value 300 and `map.size.side_max` the value 200; the base setup screen
- Action: with the first start the person types 8 into the count field; with the second start nothing; with the third start the person types 250 into the width field
- Expected: rows = 5 players; computed V7.py
- Expected: start_enabled = 1; computed V7.py
- Expected: rows_with_the_lower_limit_above_the_upper = 3 players; computed V7.py
- Expected: start_enabled_with_the_lower_limit_above_the_upper = 0; computed V7.py
- Expected: map_width_with_the_lower_side_above_the_upper = 300 cells; computed V7.py
- Expected: start_enabled_with_the_lower_side_above_the_upper = 0; computed V7.py

### Case 10: player rows added

- Rules: V-MENU.012
- Start: the base setup screen
- Action: the person types 4 into the count field
- Expected: rows = 4 players; computed V7.py
- Expected: computer_rows = 3; computed V7.py
- Expected: person_row = 0; computed V7.py
- Expected: team_of_row_2 = 2; computed V7.py
- Expected: team_of_row_3 = 3; computed V7.py

### Case 11: player rows removed, and the team numbers that change

- Rules: V-MENU.013, V-MENU.014, V-MENU.015, V-MENU.016, V-MENU.017
- Start: the base setup screen after the person has typed 4 into the count field, has chosen in the team selectors of the rows 0, 1, 2 and 3 the shown numbers 2, 4, 1 and 3, and has chosen "Play this player" on the row 3
- Action: the person types 2 into the count field
- Expected: team_selector_entries_before = 4; computed V7.py
- Expected: rows = 2 players; computed V7.py
- Expected: person_row = 0; computed V7.py
- Expected: team_of_row_0 = 1; computed V7.py
- Expected: team_of_row_1 = 1; computed V7.py
- Expected: team_selector_entries_after = 2; computed V7.py
- Expected: start_enabled = 0; computed V7.py
- Expected: one_team_notice = 1; computed V7.py

### Case 12: the team selector

- Rules: V-MENU.015
- Start: the base setup screen after the person has typed 3 into the count field
- Action: the person chooses the shown number 3 in the team selector of the row 1
- Expected: team_selector_entries = 3; computed V7.py
- Expected: shown_number_of_first_entry = 1; computed V7.py
- Expected: shown_number_of_last_entry = 3; computed V7.py
- Expected: team_of_row_1 = 2; computed V7.py

### Case 13: all players in one team

- Rules: V-MENU.002, V-MENU.016, V-MENU.017
- Start: the base setup screen
- Action: the person chooses the shown number 1 in the team selector of the row 1; the script of the test then clicks the entry "Start" with the mouse; the person then chooses the shown number 2 in the team selector of the row 1
- Expected: start_enabled = 0; computed V7.py
- Expected: one_team_notice = 1; computed V7.py
- Expected: start_local_calls = 0; computed V7.py
- Expected: start_enabled_after_second_choice = 1; computed V7.py
- Expected: one_team_notice_after_second_choice = 0; computed V7.py

### Case 14: the person plays another player

- Rules: V-MENU.010, V-MENU.027
- Start: the base setup screen after the person has typed 3 into the count field
- Action: the person chooses "Play this player" on the row 2, and then "Start"
- Expected: person_row = 2; computed V7.py
- Expected: computer_rows = 2; computed V7.py
- Expected: team_of_row_0 = 0; computed V7.py
- Expected: team_of_row_2 = 2; computed V7.py
- Expected: position_of_human_entry = 3; computed V7.py
- Expected: sent_human_entries = 1; computed V7.py

### Case 15: the map kind, the speed, the check box and the two selectors

- Rules: V-MENU.018, V-MENU.022, V-MENU.023, V-MENU.024, V-MENU.025, V-MENU.028
- Start: the base setup screen
- Action: the person chooses "Balanced", the third entry of the speed selector, the check box "Orders during a pause", "Only messages to all players" and "Computer player", and then "Start"
- Expected: sent_map_kind_is_balanced = 1; computed V7.py
- Expected: sent_match_speed_is_third = 1; computed V7.py
- Expected: sent_pause_orders_is_allowed = 1; computed V7.py
- Expected: sent_recorded_messages_is_public = 1; computed V7.py
- Expected: sent_surrendered_player_is_computer = 1; computed V7.py

### Case 16: the speed selector shows the speed factors

- Rules: V-MENU.008, V-MENU.022
- Start: the base setup screen
- Action: the test reads the texts of the entries of the speed selector, each without its sign "×"
- Expected: speed_entries = 4; computed V7.py
- Expected: entry_texts_that_end_with_the_sign = 4; computed V7.py
- Expected: shown_factor_of_entry_1 = 1; GDD §5.8
- Expected: shown_factor_of_entry_2 = 1.5; GDD §5.8
- Expected: shown_factor_of_entry_3 = 2; GDD §5.8
- Expected: shown_factor_of_entry_4 = 2.5; GDD §5.8

### Case 17: the width at its lower limit

- Rules: V-MENU.019
- Start: the base setup screen
- Action: the person types 128 into the width field; then 127; then 129
- Expected: map_width_after_typing_the_limit = 128 cells; GDD §3.2
- Expected: map_width_after_typing_one_less = 128 cells; computed V7.py
- Expected: map_width_after_typing_one_more = 129 cells; computed V7.py
- Expected: map_height = 128 rows; computed V7.py

### Case 18: the height at its upper limit

- Rules: V-MENU.019
- Start: the base setup screen, on which the person chooses "Balanced", so that V-MENU.077 does not apply
- Action: the person types 512 into the height field; then 513; then 511
- Expected: map_height_after_typing_the_limit = 512 rows; GDD §3.2
- Expected: map_height_after_typing_one_more = 512 rows; computed V7.py
- Expected: map_height_after_typing_one_less = 511 rows; computed V7.py
- Expected: map_width = 128 cells; computed V7.py

### Case 19: the map number at its upper limit

- Rules: V-MENU.020
- Start: the base setup screen
- Action: the person types "999999" into the map number field; then "1000000"; then "999998"
- Expected: map_number_after_typing_the_limit = 999999; computed V7.py
- Expected: map_number_after_typing_one_more = 999999; computed V7.py
- Expected: map_number_after_typing_one_less = 999998; computed V7.py

### Case 20: the map number at its lower limit, and other texts

- Rules: V-MENU.020
- Start: the base setup screen
- Action: the person types into the map number field, one after another, "0", "-1", "1", "12a", "007" and the empty text
- Expected: map_number_after_zero = 0; computed V7.py
- Expected: map_number_after_minus_one = 0; computed V7.py
- Expected: map_number_after_one = 1; computed V7.py
- Expected: map_number_after_letters = 1; computed V7.py
- Expected: map_number_after_leading_zeros = 7; computed V7.py
- Expected: map_number_after_empty_text = 7; computed V7.py

### Case 21: a new map number

- Rules: V-MENU.021
- Start: the base setup screen; the test random source returns 4321 and then 17
- Action: the person chooses "New number"
- Expected: map_number = 17; computed V7.py
- Expected: draw_calls = 2; computed V7.py
- Expected: draw_lower_limit = 0; computed V7.py
- Expected: draw_upper_limit = 999999; computed V7.py

### Case 22: the setup values that "Start" sends

- Rules: V-MENU.027, V-MENU.028
- Start: the base setup screen
- Action: the person chooses "Start"
- Expected: start_local_calls = 1; computed V7.py
- Expected: sent_keys = 12; computed V7.py
- Expected: position_of_key_player_count = 1; computed V7.py
- Expected: position_of_key_map_number = 7; computed V7.py
- Expected: position_of_key_match_speed = 8; computed V7.py
- Expected: position_of_key_parameter_changes = 12; computed V7.py
- Expected: sent_keys_named_seed = 0; computed V7.py
- Expected: sent_player_count = 2 players; computed V7.py
- Expected: sent_player_kinds_entries = 2; computed V7.py
- Expected: position_of_human_entry = 1; computed V7.py
- Expected: sent_team_of_player_1 = 1; computed V7.py
- Expected: sent_map_width = 128 cells; computed V7.py
- Expected: sent_map_height = 128 rows; computed V7.py
- Expected: sent_map_number = 4321; computed V7.py
- Expected: sent_parameter_changes_entries = 0; computed V7.py
- Expected: sent_map_kind_is_symmetric = 1; computed V7.py
- Expected: sent_match_speed_is_first = 1; computed V7.py
- Expected: sent_pause_orders_is_refused = 1; computed V7.py
- Expected: sent_recorded_messages_is_none = 1; computed V7.py
- Expected: sent_surrendered_player_is_neutral = 1; computed V7.py

### Case 23: the waiting start and the first view

- Rules: V-MENU.029, V-MENU.032, V-MENU.075
- Start: the base setup screen
- Action: the person chooses "Start"; in the next frame the probe bridge emits one probe view
- Expected: start_enabled_while_waiting = 0; computed V7.py
- Expected: count_field_enabled_while_waiting = 0; computed V7.py
- Expected: back_enabled_while_waiting = 1; computed V7.py
- Expected: starting_notice = 1; computed V7.py
- Expected: shown_match_scene = 1; computed V7.py
- Expected: shown_setup_screen = 0; computed V7.py
- Expected: match_against_the_computer = 1; computed V7.py

### Case 24: start_local returns false

- Rules: V-MENU.028
- Start: the base setup screen; `start_local` of the probe bridge returns false
- Action: the person chooses "Start"
- Expected: rejected_notice = 1; computed V7.py
- Expected: starting_notice = 0; computed V7.py
- Expected: start_enabled = 1; computed V7.py

### Case 25: a rejected setup

- Rules: V-MENU.030, V-MENU.075
- Start: the base setup screen
- Action: the person chooses "Start"; the probe bridge emits `event_received` with the name `setup_rejected` and an empty `Dictionary`; the person then types 200 into the width field and chooses "Start"
- Expected: rejected_notice = 1; computed V7.py
- Expected: start_enabled = 1; computed V7.py
- Expected: count_field_enabled = 1; computed V7.py
- Expected: map_number = 4321; computed V7.py
- Expected: rows = 2 players; computed V7.py
- Expected: rejected_notice_after_a_change = 0; computed V7.py
- Expected: start_local_calls = 2; computed V7.py

### Case 26: a view while no waiting start exists

- Rules: V-MENU.032
- Start: first start: the state of case 1. Second start: the base setup screen
- Action: with each start, the probe bridge emits one probe view
- Expected: shown_main_menu = 1; computed V7.py
- Expected: shown_match_scene = 0; computed V7.py
- Expected: shown_setup_screen_after_the_second_view = 1; computed V7.py

### Case 27: Back during a waiting start

- Rules: V-MENU.029, V-MENU.031
- Start: the base setup screen after the person has chosen "Start"
- Action: the person chooses "Back"; during the call of `end_match` the probe bridge emits one probe view and then `match_removed`
- Expected: end_match_calls = 1; computed V7.py
- Expected: shown_main_menu = 1; computed V7.py
- Expected: shown_match_scene = 0; computed V7.py
- Expected: shown_end_screen = 0; computed V7.py

### Case 28: the in-match menu opens and closes

- Rules: V-MENU.001, V-MENU.033
- Start: the base match against the computer
- Action: the person presses Escape; then Escape again; then Escape with Shift
- Expected: shown_in_match_menu = 1; computed V7.py
- Expected: in_match_menu_entries = 3; computed V7.py
- Expected: position_of_entry_leave = 3; computed V7.py
- Expected: shown_in_match_menu_after_second_escape = 0; computed V7.py
- Expected: shown_in_match_menu_after_escape_with_shift = 0; computed V7.py

### Case 29: the in-match menu orders a pause

- Rules: V-MENU.034
- Start: the base match against the computer
- Action: the person presses Escape
- Expected: send_command_calls = 1; computed V7.py
- Expected: sent_command_is_pause = 1; computed V7.py
- Expected: sent_command_arguments = 0; computed V7.py
- Expected: menu_pause = 1; computed V7.py

### Case 30: a resume after a view of the pause

- Rules: V-MENU.035, V-MENU.036
- Start: the base match against the computer
- Action: the person presses Escape; the probe bridge emits a probe view with `paused` 1; the person chooses "Back to the match"
- Expected: send_request_calls_while_the_menu_is_shown = 0; computed V7.py
- Expected: send_request_calls = 1; computed V7.py
- Expected: sent_request_is_resume = 1; computed V7.py
- Expected: sent_request_arguments = 0; computed V7.py
- Expected: menu_pause_after_back = 0; computed V7.py

### Case 31: a pause that starts after "Back to the match"

- Rules: V-MENU.035, V-MENU.036
- Start: the base match against the computer
- Action: the person presses Escape and then chooses "Back to the match"; the probe bridge then emits a probe view with `paused` 0, a probe view with `paused` 1 and a probe view with `paused` 1
- Expected: send_request_calls_after_back = 0; computed V7.py
- Expected: menu_pause_after_back = 1; computed V7.py
- Expected: send_request_calls_after_first_view = 0; computed V7.py
- Expected: send_request_calls_after_second_view = 1; computed V7.py
- Expected: send_request_calls_after_third_view = 1; computed V7.py

### Case 32: the menu shown again orders no second pause

- Rules: V-MENU.034, V-MENU.036, V-MENU.038
- Start: the base match against the computer
- Action: the person presses Escape and chooses "Leave the match", "Stay" and "Settings"; the probe bridge emits a probe view with `paused` 1; the person chooses "Back" on the settings screen and then "Back to the match"
- Expected: send_command_calls = 1; computed V7.py
- Expected: send_request_calls_while_the_settings_screen_is_shown = 0; computed V7.py
- Expected: send_request_calls = 1; computed V7.py

### Case 33: the menu opened twice before the pause

- Rules: V-MENU.034, V-MENU.035, V-MENU.036
- Start: the base match against the computer
- Action: the person presses Escape, chooses "Back to the match" and presses Escape; the probe bridge emits a probe view with `paused` 1; the person chooses "Back to the match"; the probe bridge emits a probe view with `paused` 1
- Expected: send_command_calls = 2; computed V7.py
- Expected: send_request_calls_while_the_menu_is_shown = 0; computed V7.py
- Expected: send_request_calls_after_back = 1; computed V7.py
- Expected: send_request_calls_after_the_last_view = 1; computed V7.py

### Case 34: no pause and no resume in a network match

- Rules: V-MENU.034, V-MENU.035, V-MENU.036
- Start: first start: the base joined match. Second start: the base hosted match
- Action: with each start, the person presses Escape; the probe bridge emits a probe view with `paused` 1; the person chooses "Back to the match"; the probe bridge emits a probe view with `paused` 1
- Expected: send_command_calls = 0; computed V7.py
- Expected: send_request_calls = 0; computed V7.py
- Expected: send_command_calls_in_the_hosted_match = 0; computed V7.py
- Expected: send_request_calls_in_the_hosted_match = 0; computed V7.py

### Case 35: the settings during a match

- Rules: V-MENU.007, V-MENU.037, V-MENU.041, V-MENU.059
- Start: the base match against the computer
- Action: the person presses Escape, chooses "Settings", "Keys", "Back" on the key screen and "Back" on the settings screen
- Expected: shown_settings_screen = 1; computed V7.py
- Expected: shown_match_scene = 1; computed V7.py
- Expected: shown_key_screen = 1; computed V7.py
- Expected: shown_match_scene_under_the_key_screen = 1; computed V7.py
- Expected: shown_settings_screen_after_back_on_the_key_screen = 1; computed V7.py
- Expected: shown_in_match_menu_after_back = 1; computed V7.py
- Expected: send_command_calls = 1; computed V7.py
- Expected: send_request_calls = 0; computed V7.py

### Case 36: leaving a match

- Rules: V-MENU.038, V-MENU.039
- Start: the base match against the computer
- Action: the person presses Escape, chooses "Leave the match", "Stay", "Leave the match" and "Leave"; during the call of `end_match` the probe bridge emits `match_removed`
- Expected: shown_leave_question = 1; computed V7.py
- Expected: shown_in_match_menu_after_stay = 1; computed V7.py
- Expected: end_match_calls_after_stay = 0; computed V7.py
- Expected: shown_main_menu = 1; computed V7.py
- Expected: end_match_calls = 1; computed V7.py
- Expected: shown_end_screen = 0; computed V7.py

### Case 37: the end of a match

- Rules: V-MENU.040
- Start: the base match against the computer, whose probe view holds an event `match_statistics`; the person has pressed Escape
- Action: the probe bridge emits `match_removed`; the person then chooses the button of the probe end screen
- Expected: shown_end_screen = 1; computed V7.py
- Expected: shown_in_match_menu = 0; computed V7.py
- Expected: shown_match_scene = 1; computed V7.py
- Expected: end_match_calls_before_the_choice = 0; computed V7.py
- Expected: shown_main_menu = 1; computed V7.py
- Expected: end_match_calls = 1; computed V7.py

### Case 38: the settings screen

- Rules: V-MENU.007, V-MENU.041
- Start: the state of case 1
- Action: the person chooses "Settings", "Keys", "Back" on the key screen and "Back" on the settings screen
- Expected: position_of_entry_keys = 1; computed V7.py
- Expected: shown_key_screen = 1; computed V7.py
- Expected: shown_settings_screen_after_first_back = 1; computed V7.py
- Expected: shown_main_menu_after_second_back = 1; computed V7.py

### Case 39: the key screen and the default key layout

- Rules: V-MENU.042, V-MENU.044, V-MENU.049, V-MENU.063
- Start: the state of case 1
- Action: the person chooses "Settings" and "Keys"
- Expected: key_rows = 4; computed V7.py
- Expected: position_of_row_menu_open = 1; computed V7.py
- Expected: key_of_menu_open = 4; computed V7.py
- Expected: modifiers_of_menu_open = 0; computed V7.py
- Expected: key_of_probe_a = 1; computed V7.py
- Expected: key_of_probe_c = 3; computed V7.py
- Expected: modifiers_of_probe_c = 1; computed V7.py

### Case 40: a key combination matches only with its modifier keys

- Rules: V-MENU.043, V-MENU.070
- Start: the base match against the computer
- Action: the person presses C; then C with Ctrl; then C with Ctrl and Shift; then Escape with Shift; then Escape
- Expected: probe_c_acts = 1; computed V7.py
- Expected: shown_in_match_menu_after_escape_with_shift = 0; computed V7.py
- Expected: shown_in_match_menu_after_escape = 1; computed V7.py

### Case 41: a capture with a modifier key

- Rules: V-MENU.045, V-MENU.046, V-MENU.048
- Start: the key screen of case 39
- Action: the person chooses the key combination of the row of `probe_b`, presses Shift, and then presses D with Shift
- Expected: capture_runs_after_shift = 1; computed V7.py
- Expected: key_of_probe_b = 5; computed V7.py
- Expected: modifiers_of_probe_b = 2; computed V7.py
- Expected: capture_runs = 0; computed V7.py
- Expected: file_writes = 1; computed V7.py

### Case 42: a capture ended by the mouse

- Rules: V-MENU.045
- Start: the key screen of case 39
- Action: the person chooses the key combination of the row of `probe_b` and then clicks the entry "Back" with the left mouse button
- Expected: key_of_probe_b = 2; computed V7.py
- Expected: modifiers_of_probe_b = 0; computed V7.py
- Expected: capture_runs = 0; computed V7.py
- Expected: file_writes = 0; computed V7.py
- Expected: shown_key_screen = 1; computed V7.py
- Expected: shown_settings_screen = 0; computed V7.py

### Case 43: Escape is captured

- Rules: V-MENU.045, V-MENU.046
- Start: the key screen of case 39
- Action: the person chooses the key combination of the row of `probe_a` and then presses Escape
- Expected: key_of_probe_a = 4; computed V7.py
- Expected: key_of_menu_open = 1; computed V7.py
- Expected: shown_key_screen = 1; computed V7.py
- Expected: shown_settings_screen = 0; computed V7.py

### Case 44: the own key combination, and two input actions that exchange their key combinations

- Rules: V-MENU.046
- Start: the key screen of case 39
- Action: the person chooses the key combination of the row of `probe_a` and presses A; then chooses the key combination of the row of `probe_b` and presses A; then chooses the key combination of the row of `probe_a` and presses C
- Expected: key_of_probe_a_after_its_own_key = 1; computed V7.py
- Expected: file_writes_after_its_own_key = 0; computed V7.py
- Expected: key_of_probe_b_after_the_second_capture = 1; computed V7.py
- Expected: key_of_probe_a_after_the_second_capture = 2; computed V7.py
- Expected: key_of_probe_a = 3; computed V7.py
- Expected: modifiers_of_probe_a = 0; computed V7.py
- Expected: key_of_probe_c = 3; computed V7.py
- Expected: modifiers_of_probe_c = 1; computed V7.py
- Expected: key_of_probe_b = 1; computed V7.py
- Expected: file_writes = 2; computed V7.py

### Case 45: the default keys

- Rules: V-MENU.047
- Start: the state at the end of case 44
- Action: the person chooses "Default keys"
- Expected: key_of_probe_a = 1; computed V7.py
- Expected: modifiers_of_probe_a = 0; computed V7.py
- Expected: key_of_probe_b = 2; computed V7.py
- Expected: file_writes = 3; computed V7.py

### Case 46: the settings file

- Rules: V-MENU.048
- Start: first start: the state at the end of case 41. Second start: the key screen of case 39, and the write fails
- Action: with the first start the test reads the settings file as a `ConfigFile`; with the second start the person makes the capture of case 41
- Expected: stored_keys = 4; computed V7.py
- Expected: position_of_stored_probe_b = 3; computed V7.py
- Expected: stored_values_of_probe_b = 5; computed V7.py
- Expected: stored_shift_of_probe_b = 1; computed V7.py
- Expected: stored_ctrl_of_probe_b = 0; computed V7.py
- Expected: save_failed_notice = 0; computed V7.py
- Expected: save_failed_notice_when_the_write_fails = 1; computed V7.py
- Expected: key_of_probe_b_when_the_write_fails = 5; computed V7.py

### Case 47: the settings file is read at the start

- Rules: V-MENU.003, V-MENU.046, V-MENU.049
- Start: a settings file whose section `keys` holds, in this order: `menu_open` with the key A and four false values; `probe_b` with the text "B"; `probe_c` with the key B and four false values; and `probe_unknown` with the key D and four false values
- Action: the game process starts, and the person chooses "Settings" and "Keys"
- Expected: key_of_menu_open = 1; computed V7.py
- Expected: modifiers_of_menu_open = 0; computed V7.py
- Expected: key_of_probe_a = 4; computed V7.py
- Expected: modifiers_of_probe_a = 0; computed V7.py
- Expected: key_of_probe_b = 3; computed V7.py
- Expected: modifiers_of_probe_b = 1; computed V7.py
- Expected: key_of_probe_c = 2; computed V7.py
- Expected: modifiers_of_probe_c = 0; computed V7.py
- Expected: file_writes = 0; computed V7.py
- Expected: shown_main_menu = 1; computed V7.py

### Case 48: a settings file that Godot cannot read

- Rules: V-MENU.049
- Start: a file `user://settings.cfg` that holds the text "keys" and nothing else
- Action: the game process starts
- Expected: key_of_menu_open = 4; computed V7.py
- Expected: key_of_probe_a = 1; computed V7.py
- Expected: file_writes = 0; computed V7.py

### Case 49: hosting a match

- Rules: V-MENU.005, V-MENU.026, V-MENU.050, V-MENU.051, V-MENU.076
- Start: first start: the state of case 1; the probe bridge reports that hosting has started. Second start: the state of case 1; the probe bridge reports that hosting has failed
- Action: with each start, the person chooses "Host a match". With the second start the person then chooses "Settings" and "Back" on the settings screen
- Expected: host_start_calls = 1; computed V7.py
- Expected: shown_setup_screen = 1; computed V7.py
- Expected: host_mode = 1; computed V7.py
- Expected: host_row = 0; computed V7.py
- Expected: computer_rows = 1; computed V7.py
- Expected: start_enabled = 1; computed V7.py
- Expected: shown_main_menu_when_hosting_fails = 1; computed V7.py
- Expected: hosting_failed_notice_when_hosting_fails = 1; computed V7.py
- Expected: hosting_failed_notice_after_settings_and_back = 0; computed V7.py

### Case 50: joined persons take the person rows

- Rules: V-MENU.016, V-MENU.051, V-MENU.052, V-MENU.064, V-MENU.065, V-MENU.066, V-MENU.067
- Start: the setup screen in host mode of case 49 after the person has typed 4 into the count field and has chosen "Person" on the rows 1 and 3
- Action: the probe bridge reports that the games with the connection numbers 0, 1, 2 and 3 have been welcomed, in this order, the connection 0 being the connection of the game of the host; it then reports that the connection 1 has ended; the person then chooses "Computer" on the row 3
- Expected: free_person_rows = 2; computed V7.py
- Expected: start_enabled_before_joining = 0; computed V7.py
- Expected: holder_of_row_1 = 1; computed V7.py
- Expected: holder_of_row_3 = 2; computed V7.py
- Expected: start_enabled_after_two_joined = 1; computed V7.py
- Expected: waiting_persons = 1; computed V7.py
- Expected: holder_of_row_1_after_connection_1_ended = 3; computed V7.py
- Expected: waiting_persons_after_connection_1_ended = 0; computed V7.py
- Expected: waiting_persons_after_row_3_became_a_computer_row = 1; computed V7.py
- Expected: start_enabled = 1; computed V7.py

### Case 51: "Start" in host mode

- Rules: V-MENU.027, V-MENU.052, V-MENU.053
- Start: the setup screen in host mode of case 49 after the person has typed 3 into the count field and has chosen "Person" on the row 2; the probe bridge has reported that the games with the connection numbers 0 and 1 have been welcomed, in this order, the connection 0 being the connection of the game of the host
- Action: the person chooses "Start"
- Expected: setup_send_calls = 1; computed V7.py
- Expected: seats = 2; computed V7.py
- Expected: first_seat = 0; computed V7.py
- Expected: second_seat = 1; computed V7.py
- Expected: sent_human_entries = 2; computed V7.py
- Expected: position_of_second_human_entry = 3; computed V7.py
- Expected: start_enabled_while_waiting = 0; computed V7.py

### Case 52: "Back" in host mode

- Rules: V-MENU.054
- Start: the setup screen in host mode of case 49
- Action: the person chooses "Back"
- Expected: shown_main_menu = 1; computed V7.py
- Expected: end_match_calls = 1; computed V7.py
- Expected: host_end_calls = 1; computed V7.py

### Case 53: the join screen

- Rules: V-MENU.055
- Start: first start: the state of case 1. Second start: the state of case 1, and the probe bridge reports that the connection has failed. Third start: the state of case 1. Fourth start: the state of case 1, and the probe bridge reports that the server has refused the game
- Action: with each start, the person chooses "Join a match", types "probe-host" into the address field and chooses "Connect". With the first start the probe bridge then reports that the server has welcomed the game; with the third start the person chooses "Back" before any report; with the fourth start the person chooses "Connect" again after the report
- Expected: connect_calls = 1; computed V7.py
- Expected: connect_enabled_while_connecting = 0; computed V7.py
- Expected: shown_lobby_screen = 1; computed V7.py
- Expected: no_match_notice_when_the_connection_fails = 1; computed V7.py
- Expected: connect_enabled_when_the_connection_fails = 1; computed V7.py
- Expected: connect_end_calls_after_back = 1; computed V7.py
- Expected: shown_main_menu_after_back = 1; computed V7.py
- Expected: connect_end_calls_when_refused = 1; computed V7.py
- Expected: no_match_notice_when_refused = 1; computed V7.py
- Expected: connect_calls_after_the_refusal = 2; computed V7.py

### Case 54: the lobby screen

- Rules: V-MENU.008, V-MENU.032, V-MENU.056
- Start: the lobby screen of the first start of case 53; the probe bridge hands it the setup values of the base setup screen with the width 300, the name `public` for `recorded_messages` and the name `third` for `match_speed`, and the row 1 as the row that the person holds
- Action: the test reads the lobby screen and tries to change each of its fields; the probe bridge then emits one probe view. Second action, from the same start: the person chooses "Leave"
- Expected: setup_limits_calls = 1; computed V7.py
- Expected: lobby_map_width = 300 cells; computed V7.py
- Expected: lobby_recorded_messages_is_public = 1; computed V7.py
- Expected: lobby_shown_factor = 2; computed V7.py
- Expected: lobby_fields_that_can_be_changed = 0; computed V7.py
- Expected: shown_match_scene = 1; computed V7.py
- Expected: joined_match = 1; computed V7.py
- Expected: match_against_the_computer = 0; computed V7.py
- Expected: connect_end_calls_after_leave = 1; computed V7.py
- Expected: shown_main_menu_after_leave = 1; computed V7.py

### Case 55: the values of this file stay outside the simulation

- Rules: V-MENU.057
- Start: the base match against the computer after the capture of case 41; the person has pressed Escape
- Action: the probe bridge emits a probe view whose rewind count is 1 above that of the view before
- Expected: key_of_probe_b = 5; computed V7.py
- Expected: shown_in_match_menu = 1; computed V7.py
- Expected: menu_pause = 1; computed V7.py

### Case 56: the end of a match without statistics

- Rules: V-MENU.040
- Start: the base match against the computer, whose probe view holds no event `match_statistics`; the person has pressed Escape
- Action: the probe bridge emits `match_removed`
- Expected: shown_end_screen = 0; computed V7.py
- Expected: shown_in_match_menu = 0; computed V7.py
- Expected: shown_main_menu = 1; computed V7.py
- Expected: end_match_calls = 1; computed V7.py

### Case 57: leaving a match whose latest view holds the statistics

- Rules: V-MENU.001, V-MENU.039, V-MENU.060
- Start: the base match against the computer, whose probe view holds an event `match_statistics`
- Action: the person presses Escape and chooses "Leave the match" and "Leave"; during the call of `end_match` the probe bridge emits `match_removed`. Second action: the person chooses the button of the probe end screen
- Expected: shown_end_screen_over_the_main_menu = 1; computed V7.py
- Expected: end_match_calls = 1; computed V7.py
- Expected: shown_main_menu_after_the_button = 1; computed V7.py
- Expected: end_match_calls_after_the_button = 1; computed V7.py

### Case 58: a pause that the menu did not order lasts

- Rules: V-MENU.034, V-MENU.035, V-MENU.036
- Start: the base match against the computer
- Action: the probe bridge emits a probe view with `paused` 1, which stands for a pause that the person has ordered by the order `pause` of `V5-orders-drawing-tools.md`; the person then presses Escape and chooses "Back to the match"
- Expected: send_request_calls_after_the_view = 0; computed V7.py
- Expected: send_command_calls_when_the_menu_opens = 0; computed V7.py
- Expected: menu_pause = 0; computed V7.py
- Expected: send_request_calls_after_back = 0; computed V7.py

### Case 59: the in-match menu stays while the views do not show the pause

- Rules: V-MENU.034, V-MENU.035, V-MENU.068
- Start: the base match against the computer
- Action: the person presses Escape; the probe bridge emits two probe views with `paused` 0 and then a probe view with `paused` 1; the person then chooses "Back to the match"
- Expected: shown_in_match_menu_after_two_views = 1; computed V7.py
- Expected: send_request_calls_after_two_views = 0; computed V7.py
- Expected: send_request_calls_after_the_view_of_the_pause = 0; computed V7.py
- Expected: send_request_calls_after_back = 1; computed V7.py

### Case 60: held input actions

- Rules: V-MENU.058
- Start: the base match against the computer
- Action: the person presses A; presses B; releases B; presses C with Ctrl; releases Ctrl; releases A. Second action, from the same start: the person presses A, presses Escape and presses Escape again
- Expected: probe_a_held_after_its_press = 1; computed V7.py
- Expected: probe_a_held_after_the_release_of_b = 1; computed V7.py
- Expected: probe_b_held_after_its_release = 0; computed V7.py
- Expected: probe_c_held_after_the_release_of_ctrl = 1; computed V7.py
- Expected: probe_a_held_after_its_release = 0; computed V7.py
- Expected: probe_a_held_after_the_menu_opened = 0; computed V7.py
- Expected: probe_a_held_after_the_menu_closed = 0; computed V7.py

### Case 61: an input event that matches two input actions

- Rules: V-MENU.046, V-MENU.047, V-MENU.070
- Start: first start: a test build with the second test action list; the base match against the computer. Second start: a test build with the second test action list; the state of case 1
- Action: with the first start the person presses A. With the second start the person chooses "Settings" and "Keys", chooses the key combination of the row of `probe_b` and presses A, and then chooses "Default keys"
- Expected: probe_a_acts = 1; computed V7.py
- Expected: probe_d_acts = 0; computed V7.py
- Expected: key_of_probe_b = 1; computed V7.py
- Expected: key_of_probe_a = 2; computed V7.py
- Expected: key_of_probe_d = 2; computed V7.py
- Expected: key_of_probe_a_after_default_keys = 1; computed V7.py
- Expected: key_of_probe_d_after_default_keys = 1; computed V7.py

### Case 62: the order of the waiting persons

- Rules: V-MENU.052, V-MENU.064, V-MENU.066
- Start: the setup screen in host mode of case 49 after the person has typed 3 into the count field and has chosen "Person" on the rows 1 and 2
- Action: the probe bridge reports that the games with the connection numbers 0, 1, 2, 3 and 4 have been welcomed, in this order, the connection 0 being the connection of the game of the host; the person then chooses "Computer" on the row 1, and then "Person" on the row 1
- Expected: holder_of_row_2 = 2; computed V7.py
- Expected: waiting_persons_after_row_1_became_a_computer_row = 3; computed V7.py
- Expected: holder_of_row_1_after_row_1_became_a_person_row_again = 1; computed V7.py
- Expected: waiting_persons = 2; computed V7.py

### Case 63: the end of the connection and of the match on the lobby screen

- Rules: V-MENU.069, V-MENU.074, V-MENU.076
- Start: first start: the lobby screen of the first start of case 53. Second start: the lobby screen of the first start of case 53
- Action: with the first start the probe bridge reports that the connection has ended. With the second start the probe bridge emits `match_removed`
- Expected: shown_main_menu = 1; computed V7.py
- Expected: connection_ended_notice = 1; computed V7.py
- Expected: shown_main_menu_after_match_removed = 1; computed V7.py
- Expected: match_ended_notice_after_match_removed = 1; computed V7.py
- Expected: connect_end_calls_after_match_removed = 1; computed V7.py

### Case 64: a waiting person when the host starts the match

- Rules: V-MENU.056, V-MENU.073
- Start: the lobby screen of the first start of case 53; the probe bridge hands it the setup values of the base setup screen, in which the person holds no row and waits
- Action: the probe bridge reports that the host has started the match
- Expected: waiting_notice_before_the_start = 1; computed V7.py
- Expected: started_without_you_notice = 1; computed V7.py
- Expected: waiting_notice = 0; computed V7.py
- Expected: shown_lobby_screen = 1; computed V7.py

### Case 65: the end of the connection in a joined match

- Rules: V-MENU.040, V-MENU.071, V-MENU.072
- Start: first start: the base joined match; the person has pressed Escape. Second start: the base joined match, whose probe view holds no event `match_statistics`
- Action: with the first start the probe bridge reports that the connection has ended. With the second start the probe bridge emits `match_removed` and then reports that the connection has ended
- Expected: shown_in_match_menu = 0; computed V7.py
- Expected: shown_main_menu = 1; computed V7.py
- Expected: connection_ended_notice = 1; computed V7.py
- Expected: shown_main_menu_after_match_removed = 1; computed V7.py
- Expected: end_match_calls_after_match_removed = 0; computed V7.py
- Expected: connect_end_calls_after_match_removed = 1; computed V7.py
- Expected: connection_ended_notice_after_match_removed = 0; computed V7.py

### Case 66: leaving a hosted match and a joined match

- Rules: V-MENU.039, V-MENU.072
- Start: first start: the base hosted match. Second start: the base joined match
- Action: with each start, the person presses Escape and chooses "Leave the match" and "Leave"; during the call of `end_match` the probe bridge emits `match_removed`
- Expected: end_match_calls_in_the_hosted_match = 1; computed V7.py
- Expected: host_end_calls_in_the_hosted_match = 1; computed V7.py
- Expected: end_match_calls_in_the_joined_match = 0; computed V7.py
- Expected: connect_end_calls_in_the_joined_match = 1; computed V7.py
- Expected: shown_main_menu_in_the_joined_match = 1; computed V7.py

### Case 67: the height field and the map kind of a symmetric map

- Rules: V-MENU.077, V-MENU.078, V-MENU.079, V-MENU.016, V-MENU.019, V-MENU.026
- Start: first start: the base setup screen, whose map kind selector shows "Symmetric", whose count of players is 2 and whose height field holds 128. Second start: a test parameter file in which `map.size.side_max` has the value 128; the base setup screen. Third start: a test parameter file in which `map.size.side_max` has the value 129; the base setup screen. Fourth start: a test parameter file in which `match.player.count_min` has the value 3; the base setup screen
- Action: with the first start the person types 3 into the count field; then 4; then chooses "Symmetric"; then types into the height field, one after another, 130, 128, 131, 129, 510, 131, 511, 131, 512, 131, 513, 131 and "x"; the person then types 512 into the height field, chooses "Balanced" and types 512 again; then chooses "Symmetric"; then types 2 into the count field and 129 into the height field; then types 5 into the count field and chooses "Symmetric". With the second and with the third start the person types 4 into the count field. With the fourth start the person does nothing. balanced_shown is 1 while the map kind selector shows "Balanced", and 0 while it shows "Symmetric"; symmetric_enabled is 1 while the entry "Symmetric" is enabled, and 0 while it is disabled. height_step is the step of the height field, in rows. A name that starts with map_height_after_typing is read after the text that it names, and the readings follow the order of the texts; the first text 131 gives map_height_after_typing_an_odd_number, and the later texts 131 are typed so that each reading starts from 131 and are not read
- Expected: balanced_shown_with_three_players = 1; computed V7.py
- Expected: symmetric_enabled_with_three_players = 0; computed V7.py
- Expected: map_height_with_three_players = 128 rows; computed V7.py
- Expected: balanced_shown_after_four_players = 1; computed V7.py
- Expected: symmetric_enabled_with_four_players = 1; computed V7.py
- Expected: map_height_after_four_players = 128 rows; computed V7.py
- Expected: map_height_after_symmetric_with_four_players = 129 rows; computed V7.py
- Expected: height_step_with_four_players = 2 rows; computed V7.py
- Expected: map_height_after_typing_an_even_number = 131 rows; computed V7.py
- Expected: map_height_after_typing_side_min = 129 rows; computed V7.py
- Expected: map_height_after_typing_an_odd_number = 131 rows; computed V7.py
- Expected: map_height_after_typing_the_smallest_odd_number = 129 rows; computed V7.py
- Expected: map_height_after_typing_the_even_number_below_the_largest_odd_number = 511 rows; computed V7.py
- Expected: map_height_after_typing_the_largest_odd_number = 511 rows; computed V7.py
- Expected: map_height_after_typing_side_max = 511 rows; computed V7.py
- Expected: map_height_after_typing_one_above_side_max = 511 rows; computed V7.py
- Expected: map_height_after_a_text_that_is_no_whole_number_text = 131 rows; computed V7.py
- Expected: start_enabled = 1; computed V7.py
- Expected: map_height_after_balanced = 511 rows; computed V7.py
- Expected: height_step_with_balanced = 1 rows; computed V7.py
- Expected: map_height_after_typing_side_max_on_balanced = 512 rows; computed V7.py
- Expected: map_height_after_symmetric_again = 511 rows; computed V7.py
- Expected: balanced_shown_with_two_players = 0; computed V7.py
- Expected: height_step_with_two_players = 2 rows; computed V7.py
- Expected: map_height_after_two_players = 512 rows; computed V7.py
- Expected: map_height_after_typing_an_odd_number_with_two_players = 130 rows; computed V7.py
- Expected: balanced_shown_with_five_players = 1; computed V7.py
- Expected: symmetric_enabled_with_five_players = 0; computed V7.py
- Expected: map_height_with_five_players = 130 rows; computed V7.py
- Expected: height_step_with_five_players = 1 rows; computed V7.py
- Expected: balanced_shown_after_choosing_symmetric_with_five_players = 1; computed V7.py
- Expected: map_height_with_no_odd_height = 129 rows; computed V7.py
- Expected: start_enabled_with_no_odd_height = 0; computed V7.py
- Expected: map_height_with_one_odd_height = 129 rows; computed V7.py
- Expected: height_step_with_one_odd_height = 2 rows; computed V7.py
- Expected: start_enabled_with_one_odd_height = 1; computed V7.py
- Expected: balanced_shown_at_the_start_with_three_players = 1; computed V7.py
- Expected: symmetric_enabled_at_the_start_with_three_players = 0; computed V7.py

## 10. Questions for the owner

- Q-V7-001 (written for the recommended option)
- Q-V7-002 (written for the recommended option)
- Q-V7-003 (written for the recommended option)
- Q-V7-004 (written for the recommended option)
- Q-V7-005 (written for the recommended option)
- Q-V7-006 (written for the recommended option)
- Q-V7-007 (written for the recommended option)
- Q-V7-008 (written for the recommended option)
- Q-GEN-077
- Q-W1-006
- Q-W1-007 (written for the recommended option)
- Q-N1-002 (written for the recommended option)
- Q-N1-004 (written for the recommended option)
- Q-F3-016 (written for the recommended option)
- Q-F3-023 (written for the recommended option)
- Q-A6-001 (written for the recommended option)
- Q-A6-002 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| A rule of this file acts when Godot hands the script an input event or the bridge emits a signal, and ends before the next | V-MENU.002 | Each input event and each signal is handled in less than one picture of the screen; the order of two that come in one frame changes nothing that a person sees |
| The base values of the limits reach the screens through one method of the bridge, `setup_limits`, and not through a copy of the parameter file in the Godot project | V-MENU.008 | The screens show the same limits either way; a copy could differ from the build of the simulation, which the method rules out |
| The map number is drawn by a random number generator of Godot that is seeded from the clock at the start of the game process | V-MENU.021 | The drawn number is shown before the match and is part of the setup; which generator draws it changes neither the chance of a number nor the map |
| The dictionary of the setup values names its keys in the order of F-SETUP.001, and `parameter_changes` is an empty list | V-MENU.027 | Match setup reads the values by their names; a person cannot give a changed set in a match with a human player (F-PARAM.008) |
| The script shows the main menu before it ends the match or the connection, so that the signals of these calls change no screen of this file | V-MENU.031, V-MENU.039, V-MENU.040, V-MENU.054, V-MENU.056, V-MENU.074 | The calls end before the next picture is drawn; the person sees the main menu in both orders |
| The resume of the menu pause is sent when a view shows the match paused, at "Back to the match" or later, and not at a fixed moment | V-MENU.035, V-MENU.036 | A resume that reaches the server before the pause has started does nothing (F-SETUP.033); sent at a view that shows the pause, it ends the pause in every order of the messages, so the match runs again after "Back to the match", as the recommended option of Q-V7-005 states |
| A held input action stops being held when another screen comes to stand in front, and the release of a modifier key ends no hold | V-MENU.058 | The release of a key that a screen over the match scene took is not handed to the match scene; without this choice an input action would stay held after the screen closes. A modifier key is no key of a key combination (V-MENU.043), and the person releases the held key itself to end the hold |
| The settings file is `user://settings.cfg` in the form of a Godot `ConfigFile`, with one array of five values for each input action | V-MENU.048 | The person sees the keys on the key screen and not the file; the file holds the same key layout in every form |
| A value of the settings file that is not valid is left out, and the input action keeps the key combination it has | V-MENU.049 | Only a file that a person or another program has changed by hand holds such a value; the key screen shows the key layout that results |
| The values of this file are kept in the game process outside `crates/sim` | V-MENU.057 | No rule of the simulation reads them, so the course of a match is the same |

## 12. Change history

- Version 1, 2026-12-10: first version, task `PP4-01a`.
- Version 2, 2026-12-11: corrected after the review `docs/tasks/PP4-01b-review.md`, task `PP4-01d`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). The orders surrender, pause, resume and agree to end a pause are given to `V5-orders-drawing-tools.md` in every match (V-MENU.034). New rules: V-MENU.058 (held input actions), V-MENU.059 to V-MENU.067 (parts split off from V-MENU.001, V-MENU.003, V-MENU.042 and V-MENU.052), V-MENU.068 (a rejected pause), V-MENU.069, V-MENU.071, V-MENU.072, V-MENU.073 and V-MENU.074 (the ends of connections and matches in network matches), V-MENU.070 (which input action an input event acts as), V-MENU.075 (the choices while a waiting start exists) and V-MENU.076 (the notices of the main menu). V-MENU.034 to V-MENU.036 state the menu pause. V-MENU.011 defines a whole number text, V-MENU.045 the mouse during a capture, V-MENU.046 the capture of the own key combination and of a key combination that several input actions have, V-MENU.052 the connection of the game of the host, and V-MENU.055 the refused connection. The terms "local match", "local mode", "team" (the number) and "a start waits" are replaced by "match against the computer", "computer mode", "team number" and "waiting start". Rules that state no sentence of the GDD name the decision `docs/decisions/2026-12-10-specification-model.md` as their origin. New question Q-V7-008; the two rows of section 11 on the number fields moved into it. Case 55 no longer counts the entries of the state registry. New cases 58 to 66.
- Version 3, 2026-12-12: hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`), step a of task `HX-13`; status "draft" until the review of step b and the correction of step d. The coverage table follows the 46 sentences of §3.2 as tasks `HX-05` and `HX-07` rewrote them. Changed rules: V-MENU.016 (part (a) reads the limits of V-MENU.077), V-MENU.019 (the width field counts cells along a row and the height field rows) and V-MENU.026 (the starting height passes through V-MENU.077). New rule V-MENU.077: on a symmetric map the height field holds even numbers for two players and odd numbers for every other count of players, as parts (e) and (f) of F-SETUP.005 accept (`Q-GEN-077`, `Q-V7-008`, `Q-W1-006`). Case 8 expects the height 130: the count 4 typed in it makes the height odd (129), and the count 2 typed after it makes it even again (130). Case 18 chooses "Balanced", so that the height 511 stays a possible reading; heights in the cases have the unit rows; new case 67. `Q-GEN-077` and `Q-W1-006` in section 10.
- Version 4, 2026-12-12: corrected after the review `docs/tasks/HX-13-review.md`, step d of task `HX-13`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). The setup screen offers "Symmetric" for two and for four players only, as part (g) of F-SETUP.005 accepts (difference 2, `Q-W1-007`): V-MENU.077 holds even heights for two and odd heights for four players; new rules V-MENU.078 (the entry "Symmetric" is disabled at every other count of players) and V-MENU.079 (a change of the count to such a count shows "Balanced" and keeps the height); V-MENU.026 opens the screen on "Balanced" if "Symmetric" is disabled at `count_min`. Case 67 reads the map kind at three, four and five players, chooses "Symmetric" after the count 4, and has a third start in which the lowest and the highest height are equal (difference 7) and a fourth start with `count_min` 3; `map_height_with_three_players` and `map_height_after_four_players` read 128, the height that "Balanced" keeps. The row of §3.2 on the mirror across the middle column is an explanation (difference 5); the row on the two kinds of map cites V-MENU.078 and V-MENU.079. `Q-W1-007` in section 10 and in the row of §3.2 on the half turn; `Q-V7-008` names the two new rules.
