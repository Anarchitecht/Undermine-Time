# F3 Parameters and match setup

## 1. Header

- Systems: `F-PARAM`, `F-SETUP`
- GDD sections: §3.2, §5.8, §15.8, §19.3, §23
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md
- Status: reviewed
- Version: 9

## 2. Function

Every number of the game rules stands in one parameter file, and the program reads it from there, so that a number can be changed without a change of the program. Before a match starts, match setup takes the choices for that match: how many players take part, which of them a person plays and which the computer plays, the teams, the size and the kind of the map, the match speed, whether orders are taken during a pause, which text messages a match recording keeps, and what a surrender does. Match setup refuses a set of choices that the rules do not allow, and from an allowed set it makes the start of the match. A faster match speed shortens digging, building, production and the other work of the economy, and leaves combat and movement as they are. During a match a player can surrender, pause the match, queue a pause behind a running pause, send text messages to all players or to its team, and block the messages of another player. A match clock counts the time that was played; it stands still during a pause, and a rewind does not set it back.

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
| §3.2 | The map's width in cells along a row and its height | F-SETUP.001, F-SETUP.005 |
| §3.2 | A unit crosses a map at 2 cells/s (§10.5), so | Other file: `U2-movement.md` states the time that a unit needs to cross a map and holds the case with the source `GDD §3.2` for the 100 s |
| §3.2 | A map of 200 rows also takes 100 s to cross: | Other file: `U2-movement.md` states the time that a unit needs to cross the rows of a map |
| §3.2 | The smallest map is 128 cells along a row and as many rows (provisional). | F-SETUP.005 |
| §3.2 | The largest map is 512 cells along a row and | F-SETUP.005 |
| §3.2 | The map generator offers two kinds of map. | F-SETUP.001, F-SETUP.010 |
| §3.2 | On a symmetric map, every player's share of the map | Other file: `W7-map-generation.md` states the symmetric map |
| §3.2 | The shares are made equal by a half turn about | Question: Q-W1-006 and `Q-W1-007` (which symmetry a symmetric map of each count of players takes, and whether match setup accepts a symmetric map for a count of players other than 2 and 4; F-SETUP.005 is written for the recommended options, and `W1-terrain.md` (W-TERRAIN.024) gives the rows); `W7-map-generation.md` states how the shares are made equal |
| §3.2 | For the mirror across the middle column, every odd row | F-SETUP.001 |
| §3.2 | The mirror across the middle column allows every height. | Explanation: a consequence of the geometry of the rows; the mirror across the middle column sets no condition on the height, so F-SETUP.005 checks the height only for the half turn and for the mirror across the middle row |
| §3.2 | The half turn and the mirror across the middle row | F-SETUP.005 |
| §3.2 | With full rows, a half turn needs an even number | F-SETUP.005 |
| §3.2 | With the shorter odd rows, a half turn and a | F-SETUP.005 |
| §3.2 | A map for 4 players needs both mirrors and therefore | F-SETUP.005 |
| §3.2 | On a balanced map, the shares differ in shape, but | Other file: `W7-map-generation.md` states the balanced map |
| §3.2 | A player's share is the cells whose centres lie closer | Other file: `W7-map-generation.md` states the share of a player |
| §3.2 | The generator places the stone that sets the population target | Other file: `W7-map-generation.md` states where the generator places stone |
| §3.2 | Every generated map has a number. | F-SETUP.001, F-SETUP.010 |
| §3.2 | The players see it and can enter it at | F-SETUP.001, F-SETUP.010 |
| §3.2 | The generator makes the same map again from that | F-SETUP.001, F-SETUP.005, F-SETUP.010 |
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
| §5.8 | A match has 2 to 8 players. | F-SETUP.004, F-SETUP.006, F-SETUP.041 |
| §5.8 | Each player holds a cooperation level toward each other | F-SETUP.009, F-SETUP.043 |
| §5.8 | War is the lowest level and shared ground the | F-SETUP.009 |
| §5.8 | The level in force between two players is the | F-SETUP.009 |
| §5.8 | Match setup can put players in teams. | F-SETUP.001, F-SETUP.002, F-SETUP.003, F-SETUP.004, F-SETUP.008, F-SETUP.035, F-SETUP.039, F-SETUP.040 |
| §5.8 | It accepts every division of the players into at | F-SETUP.004, F-SETUP.008 |
| §5.8 | The players of a team start with the level | F-SETUP.043 |
| §5.8 | During the match a player raises or lowers its | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A raise comes into force when the other player | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A lowering comes into force at once, and both | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A raise is refused if it would leave no | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A teammate of a player is every player with | F-SETUP.009 |
| §5.8 | Every other player is its enemy. | F-SETUP.009 |
| §5.8 | The team of a player is the player and | F-SETUP.009 |
| §5.8 | Teammates share sight (§10.6), cannot harm each other, pass each | Other file: `U5-sight-fog.md` states the shared sight of teammates; the rule files of combat, of movement and of victory state the other three effects and read F-SETUP.009 |
| §5.8 | Each teammate keeps its own zone of control, economy and | Other file: `S5-zone-victory.md` states that each teammate keeps its own zone of control |
| §5.8 | "Cannot harm each other" covers attacks; ground that a teammate | Other file: `U4-combat.md` states what teammates cannot do to each other |
| §5.8 | With alliance in force, neither player can build in | Other file: `S5-zone-victory.md` states where a teammate can build |
| §5.8 | With shared ground in force, each can build in | Other file: `S5-zone-victory.md` states where a teammate can build |
| §5.8 | When the level between two players falls to war, | Other file: `S5-zone-victory.md` states what follows when a cooperation level falls to war |
| §5.8 | A building that stands in an enemy's zone keeps | Other file: `S5-zone-victory.md` states what follows when a cooperation level falls to war |
| §5.8 | The cooperation levels are part of the reversible state | F-SETUP.043 |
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
| §5.8 | A player may surrender. | F-SETUP.023 |
| §5.8 | Match setup chooses what a surrender does (`Q-F3-019`). | F-SETUP.001, F-SETUP.042 |
| §5.8 | With the choice "neutral", which holds unless it is | F-SETUP.023 |
| §5.8 | With the choice "computer", a computer player takes over | F-SETUP.023, F-SETUP.044 |
| §5.8 | A rewind to a moment before a surrender restores | F-SETUP.023, F-SETUP.044 |
| §5.8 | If the person has left the server by then, | F-SETUP.045, F-SETUP.050, F-SETUP.051 |
| §5.8 | In a match with more than one human player, each | F-SETUP.007, F-SETUP.024, F-SETUP.025, F-SETUP.026, F-SETUP.027, F-SETUP.028, F-SETUP.029, F-SETUP.030, F-SETUP.033, F-SETUP.036 |
| §5.8 | An eliminated player cannot pause. | F-SETUP.024 |
| §5.8 | A pause ends at the first of these moments: | F-SETUP.029, F-SETUP.033 |
| §5.8 | When no such other player exists, the pause ends | F-SETUP.029, F-SETUP.033 |
| §5.8 | No other player ends a pause. | F-SETUP.029, F-SETUP.033 |
| §5.8 | A surrender that a player orders during a pause | F-SETUP.029, F-SETUP.030, F-SETUP.049 |
| §5.8 | In a match with exactly one human player, that | F-SETUP.026, F-SETUP.029, F-SETUP.033, F-SETUP.046 |
| §5.8 | A pause that is ordered while the match is | F-SETUP.046 |
| §5.8 | One player can queue several of its pauses (`Q-F3-021`). | F-SETUP.046, F-SETUP.050, F-SETUP.051 |
| §5.8 | When the running pause ends, the first queued pause | F-SETUP.049 |
| §5.8 | A queued pause of a player that is eliminated | F-SETUP.049 |
| §5.8 | During a pause the server refuses every order. | F-SETUP.030 |
| §5.8 | The players can look at the map, send messages, | F-SETUP.030, F-SETUP.032, F-SETUP.033, F-SETUP.034, F-SETUP.046, F-SETUP.048 |
| §5.8 | Match setup offers the match rule "orders during a | F-SETUP.001, F-SETUP.030, F-SETUP.042 |
| §5.8 | When a pause and a rewind are ordered for | F-SETUP.028, F-SETUP.049 |
| §5.8 | No pause follows the rewind. | F-SETUP.027, F-SETUP.028 |
| §5.8 | During a pause that stands before a rewind, every | Other file: `N2-player-views.md` states the notice that a rewind follows a pause |
| §5.8 | A pause is the one order that a player | F-SETUP.047, F-SETUP.050, F-SETUP.051 |
| §5.8 | The pauses a player has used are not restored | F-SETUP.026 |
| §5.8 | Players can send text messages to all players or to | F-SETUP.032, F-SETUP.034, F-SETUP.037, F-SETUP.038 |
| §5.8 | An eliminated player sends and receives messages like every | F-SETUP.034 |
| §5.8 | A player can block another player: from then on | F-SETUP.048 |
| §5.8 | The blocked player is not told (`Q-F3-018`). | F-SETUP.048 |
| §5.8 | Match setup chooses whether a match recording keeps no | F-SETUP.001, F-SETUP.038, F-SETUP.042 |
| §5.8 | Match setup offers a match speed that scales every economic | F-SETUP.013, F-SETUP.018, F-SETUP.019, F-SETUP.020, F-SETUP.021 |
| §5.8 | The default speed uses the timings in this document, which | F-SETUP.014 |
| §5.8 | Faster speeds divide those timers by a fixed factor. | F-SETUP.019, F-SETUP.021 |
| §5.8 | Match setup offers four speeds, with factors 1×, 1.5×, 2× | F-SETUP.001, F-SETUP.014, F-SETUP.015 |
| §5.8 | Combat, the strike time and the time between hits | F-SETUP.022 |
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
| §15.8 | Time worms open when the rewinds made within the last | Other file: `T2-time-worms.md` states when time worms open |
| §15.8 | Rewinds spread out over a match are safe; a burst | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | The sum counts every player's rewinds together, because the timeline | Other file: `T2-time-worms.md` states that the rewinds of all players are summed |
| §15.8 | The 10 minutes run on the match clock, which counts | F-SETUP.031 |
| §15.8 | The match clock does not run while the match is | F-SETUP.028, F-SETUP.031 |
| §15.8 | When the timeline tears, time worms come out of a | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | A unit that touches a portal teleports to a random | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | The portals last 100 s. | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | The first 60 s are a grace period: crossing is | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | After that, a unit that crosses loses 1% of its | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | The number and speed of the worms are open (§21). | Other file: `T2-time-worms.md` states the time worms and the portals |
| §15.8 | Consequence: a burst of rewinding throws every army around the | Other file: `T2-time-worms.md` states the time worms and the portals |
| §19.3 | The repository holds one Rust workspace and one Godot project: | Other file: `A1-automated-build.md` states the parts of the repository that the automated build builds (A-CI.004) and the dependencies among them that it checks (A-CI.032) |
| §19.3 | `crates/sim` Rust library, no standard library | Other file: `A1-automated-build.md` states the build of this part and its dependencies (A-CI.004, A-CI.032) and the build without the standard library (A-CI.021) |
| §19.3 | `crates/protocol` Rust library, no standard library | Other file: `N1-protocol-server-bridge.md` states the messages and their encoding |
| §19.3 | `crates/server` Rust program | Other file: `N1-protocol-server-bridge.md` states the match server |
| §19.3 | `crates/godot-bridge` Rust library loaded by Godot | Other file: `N1-protocol-server-bridge.md` states the bridge |
| §19.3 | `crates/sim-ffi` Rust library with a C interface | Other file: `N1-protocol-server-bridge.md` states the C interface |
| §19.3 | `godot/` Godot project | Other file: `N1-protocol-server-bridge.md` states what the bridge hands to the Godot project |
| §19.3 | The simulation needs no standard library. | Other file: `A1-automated-build.md` states the build without the standard library (A-CI.021) |
| §19.3 | Rust's standard library is the part of Rust that calls | Explanation: defines a term of the language Rust; no rule of the simulation follows from it |
| §19.3 | `crates/sim` is written without it. | Other file: `A1-automated-build.md` states the build without the standard library (A-CI.021) |
| §19.3 | Rust calls such code `no_std`: it uses only the core | Explanation: names the kind of code; the rule is the sentence before it |
| §19.3 | This costs little, because a deterministic simulation must not read | Other file: `F1-numbers-time-jobs.md` states that the rules read no clock, no random source of the operating system and no file (F-TICK.031) |
| §19.3 | The library gets each of the four things it would otherwise | Explanation: introduces the list of four items that follows |
| §19.3 | Memory: the program that embeds the library supplies the allocator. | Other file: `N1-protocol-server-bridge.md` states what the embedding program supplies |
| §19.3 | Time: the simulation counts ticks (§19.4) and never reads a clock. | Other file: `F1-numbers-time-jobs.md` states the tick and the game time (F-TICK.001, F-TICK.002) |
| §19.3 | Randomness: a seeded random generator whose state is part of | F-SETUP.011, F-SETUP.012 |
| §19.3 | The server forms the seed by chance when a | F-SETUP.011 |
| §19.3 | A match between computer players and a test name | F-SETUP.011 |
| §19.3 | Parallel work: the simulation splits a tick's work into independent jobs | Other file: `F1-numbers-time-jobs.md` states the jobs of a tick (F-JOBS.001, F-JOBS.005) |
| §19.3 | Consequence: `crates/sim` compiles for any processor that Rust's compiler supports | Explanation: follows from A-CI.021, the build without the standard library, which `A1-automated-build.md` states |
| §19.3 | Godot scripts hold no rules. | Other file: `N2-player-views.md` states that a number reaches Godot only as part of a view |
| §19.3 | GDScript, Godot's own scripting language, is used for scene logic: | Explanation: describes what the scripts of the Godot project do; they hold no rule |
| §19.3 | Any number that decides an outcome — a range, a cost, | Other file: `N2-player-views.md` states that a number reaches Godot only as part of a view |
| §19.3 | Consequence: a balance change is a change to Rust code and | Explanation: follows from the sentence before it |
| §23 | Every number the rules use, in one place. | F-PARAM.001, F-PARAM.004, F-PARAM.006, F-PARAM.007, F-PARAM.010, F-PARAM.011 |
| §23 | Status: **settled** means decided by design; **provisional** means decided but | F-PARAM.001, F-PARAM.002, F-PARAM.005, F-PARAM.008, F-PARAM.009, F-SETUP.017 |
| §23 | The defining section governs; this table must match it. | Other file: `A1-automated-build.md` states that every run of the automated build runs the tests of the tool, the comparison of the parameter file with this table among them (A-CI.025) |
| §23 | A match with at least one human player uses | F-PARAM.008 |
| §23 | Levels \| 15, from −7 to +7 | F-PARAM.001, F-PARAM.002, F-PARAM.003 |
| §23 | Prism \| volume of one cell at one | F-PARAM.002, F-PARAM.003 |
| §23 | Level height \| \(1/\varphi\) of a cell's width, about | F-PARAM.001 |
| §23 | Smallest map \| 128 cells along a row and as many rows | F-PARAM.001, F-SETUP.005 |
| §23 | Largest map \| 512 cells along a row and as many rows | F-PARAM.001, F-SETUP.005 |
| §23 | Players in a match \| 2 to 8 | F-PARAM.001, F-SETUP.004 |
| §23 | Soil pile slope \| at most 1 level above each neighbouring cell | F-PARAM.001 |
| §23 | Soil slides per update of terrain settling \| 500 | F-PARAM.001 |
| §23 | Simulation ticks \| 20 per second | F-PARAM.001 |
| §23 | Server speed requirement \| 20 times real time, with no | F-PARAM.001 |
| §23 | Tower cost to reach height \(H\) \| \(C\left(e^{(H-H_0)/a}-1\right)\) | F-PARAM.002, F-PARAM.003 |
| §23 | Tower metal cost \| metal for every level above 7 | F-PARAM.001 |
| §23 | Share of stone, timber and metal in the cost of a tower \| — | F-PARAM.002 |
| §23 | Tower range and sight \| \(6+h\); \(h\) is the height of | F-PARAM.001 |
| §23 | Tower housing \| levels not below water + 1, | F-PARAM.001 |
| §23 | Wall cost \| \(\beta\) × tower cost at the | F-PARAM.002 |
| §23 | Wall thickness \| 1 cell | F-PARAM.001 |
| §23 | Tower footprint \| 4 cells in a rhombus | F-PARAM.001 |
| §23 | Gate depth \| 1 cell | F-PARAM.001 |
| §23 | Underground wall depth cost \| \(\beta\,C\left(e^{D/a}-1\right)\) on top of the surface | F-PARAM.002, F-PARAM.003 |
| §23 | Gate cost \| tower cost at the same height | F-PARAM.002, F-PARAM.003 |
| §23 | Gate closing time \| 3 s | F-PARAM.001 |
| §23 | Gate opening time \| the closing time divided by 3 | F-PARAM.001, F-PARAM.002, F-PARAM.003 |
| §23 | Under-attack window \| 10 s since the last attack | F-PARAM.001 |
| §23 | Unit height \| \(1+\lfloor n/3\rfloor\) for \(n\) soldiers | F-PARAM.001 |
| §23 | Ducking speed \| \(v_0e^{-k}\); about 37% for 1 soldier | F-PARAM.002, F-PARAM.003 |
| §23 | Ladder reach \| brute soldiers + 1 levels; stack | F-PARAM.001, F-PARAM.002, F-PARAM.003 |
| §23 | Ladder climbing speed \| 90% up, 110% down | F-PARAM.001 |
| §23 | Largest unit on a mixed ladder stack \| 5 soldiers, on a stack that | F-PARAM.001 |
| §23 | Damage by ordinary units to structures \| 25% | F-PARAM.001 |
| §23 | Siege brute damage to structures \| full damage per complete Melee-Magic-Ranged set, | F-PARAM.002, F-PARAM.003 |
| §23 | Tower damage to siege brutes \| 10% | F-PARAM.001 |
| §23 | Wall hit points \| 930 per level | F-PARAM.001 |
| §23 | Wall repair time \| 2× the time to breach it, | F-PARAM.001 |
| §23 | Attackers on one cell of a straight wall \| 2 units from each side | F-PARAM.002, F-PARAM.003 |
| §23 | Unwalled zone radius \| 5 cells | F-PARAM.001 |
| §23 | Undermining support zone \| the footprint and a ring 1 | F-PARAM.001 |
| §23 | Roof thickness \| the structure's height in levels | F-PARAM.002, F-PARAM.003 |
| §23 | Tower sinking damage \| maximum hit points divided by 7, | F-PARAM.001 |
| §23 | Structural states \| 3 equal bands of hit points: | F-PARAM.001 |
| §23 | Time to dig a prism of soil; to mine a prism of stone, ore, crystal \| — | F-PARAM.002 |
| §23 | Load a worker carries \| 1 prism of soil or one | F-PARAM.001 |
| §23 | Size of a load \| — | F-PARAM.002 |
| §23 | Shoring \| 1 timber per prism removed under | F-PARAM.001 |
| §23 | Flooded building \| an ordinary building loses 50% of | F-PARAM.001 |
| §23 | Water depth \| steps of 1 level; never above | F-PARAM.001 |
| §23 | Movement in water \| 2× land speed | F-PARAM.001 |
| §23 | Movement in mud \| 0.5× land speed | F-PARAM.001 |
| §23 | Mud drying time \| 90 s, banks first | F-PARAM.001 |
| §23 | Flooded unit \| 7 s without damage, then 10 | F-PARAM.001 |
| §23 | Sluice discharge coefficient \(C_d\) \| 0.6 | F-PARAM.001 |
| §23 | Gravitational acceleration \(g\) \| 7.0 levels per second squared | F-PARAM.001 |
| §23 | Pump flow rate \| — | F-PARAM.002 |
| §23 | Farm yield factor \| standard 1, intensive 2, permaculture 0.6 | F-PARAM.001 |
| §23 | Fertility change \| standard −1%, intensive −2%, permaculture +2% | F-PARAM.001 |
| §23 | Barren fertility \| 0.1 | F-PARAM.001 |
| §23 | Farm \| a rhombus of 9 cells, worked by 1 worker | F-PARAM.001 |
| §23 | Yield of a standard farm on fresh land \(Y_{\max}\) \| — | F-PARAM.002 |
| §23 | Permaculture timber interval \| every 15 minutes | F-PARAM.001 |
| §23 | Permaculture timber amount \| — | F-PARAM.002 |
| §23 | Agricultural research effects \| irrigated fields +30% yield, improved seed | F-PARAM.001 |
| §23 | Tree growth rate \(k\) \| \(G F/30\) per minute; harvest age | F-PARAM.001 |
| §23 | Tree growth curve exponent \| 3 | F-PARAM.001 |
| §23 | Most timber per cell \(B_{\max}\) \| — | F-PARAM.002 |
| §23 | Burned fertility \| \(B/B_h\), \(B_h\approx0.25\,B_{\max}\) | F-PARAM.002, F-PARAM.003 |
| §23 | Forestry research multipliers \| fertilization 1.39, irrigation 1.3, orchard seed | F-PARAM.001 |
| §23 | Deposit size at level \(-d\) \| \(S_0\,2^d\) prisms; \(S_0\) = 10 | F-PARAM.001 |
| §23 | Mining research effects \| faster mining −30% time, prospecting 2 | F-PARAM.001 |
| §23 | Market price movement \(\lambda\) \| — | F-PARAM.002 |
| §23 | Price factors of a trade embargo \| 1.5× for the destroyer, multiplied for | F-PARAM.001 |
| §23 | Embargo right time \| 60 s | F-PARAM.001 |
| §23 | Embargo lock \| 30 minutes | F-PARAM.001 |
| §23 | Trade offer time \| 60 s | F-PARAM.001 |
| §23 | Trade carrier hit points and capacity \| — | F-PARAM.002 |
| §23 | Trade carrier speed \| 125% of the speed of a | F-PARAM.001 |
| §23 | Starting prices of the nonplayer market \| — | F-PARAM.002 |
| §23 | Population target \| about 300 per player | F-PARAM.001 |
| §23 | Blocked job retry \| 10 s | F-PARAM.001 |
| §23 | Delivery look-back \| 60 s | F-PARAM.001 |
| §23 | Automatic assignment interval \| 2 s | F-PARAM.001 |
| §23 | Free workers on jobs \| at most 50% | F-PARAM.001 |
| §23 | Rebalancing limit \| 20 loads | F-PARAM.001 |
| §23 | Reach of the automatic assignment \| 30 cells from a storing building | F-PARAM.001 |
| §23 | Idle time after construction \| — | F-PARAM.002 |
| §23 | Soldier hit points and damage \| 100 hit points, 10 damage per | F-PARAM.001 |
| §23 | Time between hits \(t_{\mathrm{hit}}\) \| 1 s | F-PARAM.001 |
| §23 | Strike time \(t_{\mathrm{strike}}\) \| 0.5 s | F-PARAM.001 |
| §23 | Resistance \(r\) \| 0.33 per soldier of the resisting | F-PARAM.001 |
| §23 | Range \| \(4.6+0.4n\) cells for \(n\) soldiers | F-PARAM.001 |
| §23 | Movement \| 2 cells/s | F-PARAM.001 |
| §23 | Largest step a unit walks \| 1 level up or down | F-PARAM.001 |
| §23 | Route of a unit \| a fastest route: no other route between | F-PARAM.002, F-PARAM.003 |
| §23 | Hill speed \| uphill \(1/\varphi\) of flat speed, about | F-PARAM.001 |
| §23 | Fall damage \| 5% of maximum hit points per | F-PARAM.001 |
| §23 | Fall without damage \| 1 level | F-PARAM.001 |
| §23 | Sight \| workers 5, spies 10, soldier units | F-PARAM.001 |
| §23 | Largest controllable unit \| 6 soldiers | F-PARAM.001 |
| §23 | Forging time \| 10 s per soldier; field merge | F-PARAM.001 |
| §23 | Splitting time \| the field merging time divided by | F-PARAM.001 |
| §23 | Healing time \| 90% of the time to recruit | F-PARAM.001 |
| §23 | Hospital capacity \| — | F-PARAM.002 |
| §23 | Mutant speed \| 50% of walking speed on every | F-PARAM.001 |
| §23 | Mutant damage taken \| 25% | F-PARAM.001 |
| §23 | Mutant hit on a structure \| 1/3 of its maximum hit points | F-PARAM.001 |
| §23 | Worker hit points \| 100 | F-PARAM.001 |
| §23 | Worker damage \| 9 damage per second | F-PARAM.001 |
| §23 | Spy cap \| 3 | F-PARAM.001 |
| §23 | Spy hit points \| 100 | F-PARAM.001 |
| §23 | Spy damage taken \| 50% of all damage except damage | F-PARAM.001 |
| §23 | Spy damage \| 10 damage per second, against spies | F-PARAM.001 |
| §23 | Combo spy conversion speed \| \(e^{n-1}\): 1×, 2.7×, 7.4× | F-PARAM.002, F-PARAM.003 |
| §23 | Automatic spy detection \| within 1 cell | F-PARAM.001 |
| §23 | Spy against spy \| 2× damage in own zone, 0.5× | F-PARAM.001 |
| §23 | Spy seen acting \| shown as a spy for 30 | F-PARAM.001 |
| §23 | Cloaking \| 1 crystal per second | F-PARAM.001 |
| §23 | Phasing \| \(t(t+1)/2\) crystals for \(t\) seconds inside | F-PARAM.002, F-PARAM.003 |
| §23 | Spy conversion time, units and buildings \| — | F-PARAM.002 |
| §23 | Spy explosive \| 343 blast prisms per spy | F-PARAM.001 |
| §23 | Charge shape \| a box of whole prisms, at most | F-PARAM.001 |
| §23 | Warp explosion \| 1 crystal for each warp charge | F-PARAM.001 |
| §23 | Glider cost \| 25 timber, 25 food, 25 metal | F-PARAM.001 |
| §23 | Glider speed \(v_g\) \| 4 cells per second | F-PARAM.001 |
| §23 | Glider launch altitude \| 1 level above the launch tower's | F-PARAM.001 |
| §23 | Glider altitude step \| 1 level per map-crossing time \(T\) | F-PARAM.001 |
| §23 | Glider turn \| 1 level per 90° turn | F-PARAM.001 |
| §23 | Launch time \| about 1 s | F-PARAM.001 |
| §23 | Retaking a tower \| fight starts 10 s after the | F-PARAM.001 |
| §23 | Starting units \| 3 workers on one glider | F-PARAM.001 |
| §23 | Starting glider altitude \| level +14 | F-PARAM.001 |
| §23 | Elimination countdown \| 5 minutes without a city center | F-PARAM.001 |
| §23 | Match speeds \| 1×, 1.5×, 2×, 2.5× | F-PARAM.001, F-SETUP.014, F-SETUP.015 |
| §23 | Player pauses \| 3 per player, up to 60 | F-PARAM.001, F-SETUP.024, F-SETUP.029 |
| §23 | Control groups \| 8 | F-PARAM.001 |
| §23 | Several-level view hold time \| 1 s | F-PARAM.001 |
| §23 | Rewind cost \| 1 crystal per second | F-PARAM.001 |
| §23 | Rewind allowance \| 10 minutes per player per match | F-PARAM.001 |
| §23 | Time worm trigger \| more than 5 minutes of rewinds | F-PARAM.001 |
| §23 | Time worm portals \| last 100 s; 60 s grace; | F-PARAM.001 |
| §23 | Number and speed of time worms \| — | F-PARAM.002 |
| §23 | Snapshots \| every 10 s, kept for the | F-PARAM.001 |
| §23 | Water and terrain update interval \| 4 ticks | F-PARAM.001 |
| §23 | Recycling recovery \| \(1-1/e\approx63\%\) per cycle | F-PARAM.002, F-PARAM.003 |
| §23 | Combo spy work rate under disguise \| \(n+1\) times a worker for \(n\) | F-PARAM.001 |
| §23 | Spy ability crystals \| 1 crystal per researched ability, carried | F-PARAM.001 |
| §23 | Stasis bomb \| 1 crystal per second per cell | F-PARAM.001 |
| §23 | Building conversion \| 1 crystal per second of conversion, | F-PARAM.001 |
| §23 | Mutant crystal need \| 1 crystal per second from its | F-PARAM.001 |
| §23 | Glider storage and launch queue \| 1 glider per level of tower | F-PARAM.001 |
| §23 | Glider build time \| — | F-PARAM.002 |
| §23 | Tower cost constants \(C\), \(a\), \(H_0\) \| — | F-PARAM.002 |
| §23 | Worker and soldier cost (food only); time to recruit a worker and to produce a soldier \| — | F-PARAM.002 |
| §23 | Spy cost (food only) and recruiting time \| — | F-PARAM.002 |
| §23 | Cost of merging \| — | F-PARAM.002 |
| §23 | Combining center slots \| 2 barracks of each type | F-PARAM.001 |
| §23 | Brute timber cost \| — | F-PARAM.002 |
| §23 | Research item cost and duration \| — | F-PARAM.002 |
| §23 | Time tower crystal cost \| — | F-PARAM.002 |
| §23 | City center cost and population \| — | F-PARAM.002 |
| §23 | Building heights \| — | F-PARAM.002 |
| §23 | Storage maximum of each resource building; city center minimum \| — | F-PARAM.002 |
| §23 | Amount in each wild source \| — | F-PARAM.002 |
| §23 | Pockets in each player's share \| — | F-PARAM.002 |
| §23 | Spy conversion speed against neutral units \| — | F-PARAM.002 |
| §23 | Mutant hit rate on structures \| — | F-PARAM.002 |
| §23 | Proximity mine trigger range \| — | F-PARAM.002 |
| §23 | Tower, gate, and building hit points \| — | F-PARAM.002 |
| §23 | Sluice hit points \| — | F-PARAM.002 |
| §23 | Figure height, one soldier \| 1.28 levels | F-PARAM.001 |
| §23 | Head height \| 0.24 of the figure's height | F-PARAM.001 |
| §23 | Figure height, six soldiers \| 3 levels | F-PARAM.001 |
| §23 | Smallest jump between figure sizes \| 11% | F-PARAM.001 |
| §23 | Drawn height of an opening \| \(0.6+0.8\,G\) levels for rated height \(G\) | F-PARAM.001 |
| §23 | Mutant figure height \| 2 times the height of the | F-PARAM.001 |

## 4. State

| Name | Type | Unit | Range | Start | Kind |
|---|---|---|---|---|---|
| `setup.player_count` | whole number (F-FIX.001), one for the match | players | param:match.player.count_min to param:match.player.count_max | set by F-SETUP.006 | reversible |
| `setup.player_kind` | one of: human, computer; one for each player | none | human or computer | set by F-SETUP.007 | reversible |
| `setup.team` | whole number (F-FIX.001), one for each player | none | 0 to `setup.player_count` minus 1 | set by F-SETUP.008 | reversible |
| `setup.map_kind` | one of: symmetric, balanced; one for the match | none | symmetric or balanced | set by F-SETUP.010 | reversible |
| `setup.map_number` | whole number (F-FIX.001), one for the match | none | 0 to the largest whole number | set by F-SETUP.010 | reversible |
| `setup.seed` | whole number (F-FIX.001), one for the match | none | 0 to the largest whole number | set by F-SETUP.011 | reversible |
| `setup.speed` | one of: first, second, third, fourth; one for the match | none | first, second, third or fourth | set by F-SETUP.013 | reversible |
| `setup.pause_orders` | one of: refused, allowed; one for the match | none | refused or allowed | set by F-SETUP.042 | reversible |
| `setup.recorded_messages` | one of: none, all, public; one for the match | none | none, all or public | set by F-SETUP.042 | reversible |
| `setup.surrendered_player` | one of: neutral, computer; one for the match | none | neutral or computer | set by F-SETUP.042 | reversible |
| `setup.parameter_changes` | list of pairs, each of the identifier of an entry of the parameter file and a decimal text, in the order of the setup; one for the match | none | 0 pairs or more | set by F-SETUP.017 | reversible |
| `match.cooperation` | ordered map (F-STATE.007) from the player number of each other player of the match to one of: war, alliance, shared_ground; one for each player | none | war, alliance or shared_ground | set by F-SETUP.043 | reversible |
| `match.surrendered` | true or false, one for each player | none | true or false | false | reversible |
| `match.computer_played` | true or false, one for each player | none | true or false | false | reversible |
| `match.departed` | true or false, one for each player | none | true or false | false | ledger |
| `match.pause_ordered` | true or false, one for the match | none | true or false | false | ledger |
| `match.paused` | true or false, one for the match | none | true or false | false | ledger |
| `match.pause_player` | whole number (F-FIX.001), one for the match: the player number of the player whose pause is ordered or runs | none | 0 to `setup.player_count` minus 1 | 0 | ledger |
| `match.pause_queue` | list of player numbers, in the order in which the pauses were queued (F-SETUP.025, F-SETUP.046) | none | 0 entries or more | the empty list | ledger |
| `match.pauses_used` | whole number (F-FIX.001), one for each player | none | 0 to the largest whole number | 0 | ledger |
| `match.clock` | whole number (F-FIX.001), one for the match | ticks | 0 to the largest whole number | 0 | ledger |

## 5. Rules

### F-PARAM.001

The parameter file of a build is the file `spec/params.toml` of the repository, or, in a test build, the test parameter file of the test, which the section "Tests" of `F1-numbers-time-jobs.md` defines. When the library `crates/sim` is built, the build reads the parameter file of the build and makes one base value for each entry that has the key `value`. A base value holds six things: the identifier of the entry; the decimal text of the key `value`; the status of the entry; a mark that is true if the entry has the key `gdd_rows` and false if it has the key `origin`; the unit of the entry, which is the text of the key `unit`; and the number that the build forms from the decimal text by F-FIX.009, by F-FIX.010 or by F-FIX.021, or, for the offset and the two multipliers of the random generator, as F-TICK.024 states. A rule that converts a parameter by F-TICK.003, by F-TICK.004 or by F-TICK.028 takes the unit of the parameter from the base value and from no text of the source text: the unit states whether a duration is a duration in seconds or in minutes, and whether a rate is a rate per second or per minute. F-PARAM.011 states the texts of the unit that such a rule reads. The base values are constants of the program: no rule changes one. The build fails and produces no program if the parameter file of the build is absent or is not in the form TOML.

Origin: GDD §23

### F-PARAM.002

The build makes no base value for an entry that is marked `value_missing`, and none for an entry that is marked `formula_only`: the program holds no number and no decimal text for such an entry. An entry of one of these two kinds that no rule of the program cites does not fail the build. F-FIX.022 states the build failure for a rule that cites an entry marked `value_missing`, F-PARAM.003 states how a rule computes the number of an entry marked `formula_only`, and F-PARAM.009 states the build failure for a rule that cites such an entry.

Origin: GDD §23

### F-PARAM.003

A rule that the program holds and whose statement cites an entry marked `formula_only` computes the number of that entry itself, each time the rule is evaluated: by the formula that the statement of the rule states, from the values that the parameter set of the match (F-PARAM.006) holds for the entries that the key `derived_from` of the entry names, and from the state values and the arguments that the formula names. For an entry of `derived_from` that is itself marked `formula_only`, the rule first computes the number of that entry in the same way, through every further entry of this kind, and uses the result in the place of a value of the parameter set. The program stores no result of the formula between two evaluations. The build computes no number of an entry marked `formula_only` and makes no constant of it: where F-FIX.022 names this rule file for the computing of such an entry, the computing is the one that this rule states.

Origin: GDD §23

### F-PARAM.004

A rule whose statement cites a parameter reads, each time it is evaluated in a match, the number or the decimal text that the parameter set of the match (F-PARAM.006) holds for that entry. A rule or a value check (F-PARAM.007) that the build evaluates reads the base value. The source text of the simulation states no value of an entry of the parameter file: the base values (F-PARAM.001) are the one place at which a value of the parameter file enters the program, so that two programs that are built from the same source text with two parameter files differ in their base values and in nothing else.

Origin: GDD §23

### F-PARAM.005

The changed set of a setup is the setup value `parameter_changes` (F-SETUP.001): a list of pairs, each of the identifier of an entry and a decimal text. An empty list is a valid changed set. Match setup rejects the setup (F-SETUP.003) if one of these holds for a pair of the list. (a) The program holds no base value with the identifier of the pair. (b) The status of that base value is `decided`. (c) The mark of that base value is false: the entry has the key `origin` and no row of the parameter table. (d) The text of the pair does not have this form: the sign `-` or no sign, then at least one digit, and then either nothing or a decimal point followed by at least one digit; a digit is one of the ten characters that the character set ASCII holds as digits, and the text holds no other character. (e) An earlier pair of the list has the same identifier.

Origin: GDD §23

### F-PARAM.006

The parameter set of a match holds, for each base value of the program, the identifier, one decimal text and one number. For an entry that the changed set of the setup names (F-PARAM.005), the decimal text is the text of the pair, and the number is the number that F-FIX.009, F-FIX.010 or F-FIX.021 states for a parameter with that identifier and that decimal text. For every other entry, the decimal text and the number are those of the base value. Match setup forms the parameter set once (F-SETUP.002). After that the parameter set does not change: no rule, no command and no rewind changes it, and it is the same in every tick of the match, replayed ticks included. The unit of an entry is the unit of its base value (F-PARAM.001): a changed set changes no unit. The parameter set is no state value; `setup.parameter_changes` holds the changed set from which it was formed. The simulation holds the parameter set of a match beside the world state of that match, as a value that act (c) of F-SETUP.002 forms and that nothing changes afterwards. It is therefore no changeable value in the sense of F-STATE.003, the limit of one span that F-STATE.003 states does not hold for it, and the program does not declare it outside every function. A changed set changes no base value: the next match of the same program starts from the same base values. A program that was built with a test parameter file forms the parameter set from the base values of that file, so that a test parameter file changes the values of every match of one program, and a changed set changes the values of one match.

Origin: GDD §23

### F-PARAM.007

A value check is a part of a rule that states that the build fails for a value of a parameter. The value checks are: the limits of the largest and of the smallest whole number in F-FIX.009, in F-FIX.010 and in F-FIX.021; the whole number that F-FIX.021 requires for a parameter in a place where a rule needs a whole number; F-TICK.035; F-SNAP.008; F-SETUP.015; F-SETUP.041; and every such part of a rule of another rule file. The build evaluates each value check with the base values. Match setup evaluates each value check once more with the texts and the numbers of the parameter set of the match (F-SETUP.002), and it rejects the setup (F-SETUP.003) if at least one value check fails with them.

Origin: GDD §23

### F-PARAM.008

Match setup rejects a setup (F-SETUP.003) whose changed set holds at least one pair and whose setup value `player_kinds` holds at least one entry `human`.

Origin: GDD §23

### F-PARAM.009

The build fails and produces no program if a rule that the program holds cites an entry marked `formula_only` whose key `derived_from` names an entry marked `value_missing`, directly or through one or more further entries marked `formula_only`.

Origin: GDD §23

### F-PARAM.010

The build fails and produces no program if at least one entry of the parameter file of the build does not have the form that this rule states. An entry is a table of the parameter file that holds at least one key of its own. (a) The entry has exactly one of three keys: `value`, `value_missing` with the value true, and `formula_only` with the value true. (b) The value of the key `value` is a text in the form that part (d) of F-PARAM.005 states. (c) The entry has the key `unit`, whose value is a text. (d) The entry has the key `status`, whose value is one of the texts `decided`, `provisional` and `set`. (e) The entry has exactly one of the keys `gdd_rows` and `origin`. (f) An entry with the key `formula_only` has the key `derived_from`.

Origin: GDD §23

### F-PARAM.011

A rule that converts a parameter by F-TICK.003, by F-TICK.004 or by F-TICK.028 takes the parameter as a duration, as a rate, or as a quantity that is neither, as the statement of the rule that cites the parameter says; a factor or a divisor by which a duration or a rate is multiplied or divided is neither. The rule reads the unit of the base value of the parameter (F-PARAM.001) in this way. A parameter that is taken as a duration is a duration in seconds if its unit is the text `s`, and a duration in minutes if its unit is the text `minutes`. A parameter that is taken as a rate is a rate per second if its unit ends with the text `per second`, and a rate per minute if its unit ends with the text `per minute`. The unit of a parameter that is taken as neither is not read. The rules of this file that form a duration or a rate from a parameter before such a conversion (F-SETUP.019, F-SETUP.020, F-SETUP.021), and F-SETUP.029, which forms the pause time from a parameter, read the unit in the same way. The build fails and produces no program if a rule that the program holds takes a parameter as a duration and the unit of its base value is neither `s` nor `minutes`, or takes a parameter as a rate and the unit of its base value ends with neither `per second` nor `per minute`. The unit of an entry that no rule of the program takes as a duration or as a rate does not fail the build. This build failure is no value check (F-PARAM.007): match setup does not evaluate it again, because a changed set changes no unit (F-PARAM.006).

Origin: GDD §23

### F-SETUP.001

A setup is the set of values from which match setup makes the start of one match. It holds exactly these setup values, each under its name. `player_count` is a whole number. `player_kinds` is a list of names, each of which is `human` or `computer`. `teams` is a list of whole numbers. `map_kind` is the name `symmetric` or the name `balanced`. `map_width` is a whole number of cells along a row; on a map whose odd rows are one cell shorter than its even rows, it is the number of cells of an even row, and W-TERRAIN.024 of `W1-terrain.md` states which maps have such rows. `map_height` is a whole number of rows. `map_number` is a whole number. `seed` is a whole number. `match_speed` is one of the names `first`, `second`, `third` and `fourth`. `pause_orders` is the name `refused` or the name `allowed`. `recorded_messages` is one of the names `none`, `all` and `public`. `surrendered_player` is the name `neutral` or the name `computer`. `parameter_changes` is a list of pairs, each of two texts (F-PARAM.005). A whole number is a whole number of F-FIX.001. Match setup rejects a setup (F-SETUP.003) that lacks one of these setup values, that holds a value under another name, or that holds under one of these names a value that this rule does not allow. `N1-protocol-server-bridge.md` states who sends a setup to the server and in which form; a match file holds a setup under its key `setup`. `refused`, `none` and `neutral` are the values that a setup holds where no person has chosen another. In every form, these are values that this rule does not allow: a name that stands more than once in the setup; and, in a place where this rule names a whole number, a number above the largest whole number, a number below the smallest whole number, a number with a decimal point, and a text.

Origin: GDD §5.8
Question: Q-GEN-081

### F-SETUP.002

Match setup is evaluated once for each setup, outside a step (F-TICK.022), at the moment at which the server receives the setup; this moment lies before the server receives the first command of the match and before the first tick is computed. Match setup makes these acts in this order, each completely before the next. (a) The check of F-SETUP.001. (b) The checks of F-PARAM.005 and of F-PARAM.008. (c) The forming of the parameter set of the match (F-PARAM.006). (d) The value checks (F-PARAM.007). (e) The checks of F-SETUP.004 and of F-SETUP.005, which read the parameter set of the match. (f) F-SETUP.035 gives the state values of the match and of the players their starting values. (g) F-SETUP.006, F-SETUP.007, F-SETUP.008, F-SETUP.010, F-SETUP.011, F-SETUP.012, F-SETUP.013, F-SETUP.017, F-SETUP.042 and F-SETUP.043 set their state values, in this order. (h) The rules of other rule files whose statements say that they are evaluated in match setup are evaluated in the order that F-TICK.023 states for the rules of a step; each of them receives the setup values and the parameter set of the match. (i) F-SNAP.005 saves the full snapshot of the tick number 0. If a check of the acts (a), (b), (d) or (e) fails, match setup rejects the setup (F-SETUP.003), and no later act is made. A setup that the server receives while a match exists is rejected before act (a) (F-SETUP.039).

Origin: GDD §5.8

### F-SETUP.003

When match setup rejects a setup, no match starts from it: no state value is set for it, the program keeps no parameter set that was formed from it, no snapshot is saved, the server computes no tick for it, and the server reports the event `setup_rejected` once to the sender of the setup, which is the client that sent the setup or the program that handed the server a match file. No view of a player receives this event. A setup that the server receives after a rejected setup is a setup of its own, and match setup evaluates it from act (a) of F-SETUP.002.

Origin: GDD §5.8

### F-SETUP.004

Match setup rejects a setup (F-SETUP.003) if one of these holds. (a) `player_count` is below param:match.player.count_min or above param:match.player.count_max. (b) `player_kinds` does not hold exactly `player_count` entries. (c) `teams` does not hold exactly `player_count` entries. (d) An entry of `teams` is below 0, or is not below `player_count`. (e) No two entries of `teams` differ. Every other division of the players into teams is accepted, whatever the count of players of each team. The rule needs param:match.player.count_min and param:match.player.count_max as whole numbers (F-FIX.021). If param:match.player.count_min is above param:match.player.count_max, part (a) rejects every setup.

Origin: GDD §5.8

### F-SETUP.005

Match setup rejects a setup (F-SETUP.003) if one of these holds. (a) `map_width` is below param:map.size.side_min or above param:map.size.side_max. (b) `map_height` is below param:map.size.side_min or above param:map.size.side_max. (c) `map_number` is below 0. (d) `seed` is below 0. (e) `map_kind` is `symmetric`, `player_count` equals the count of shares that a half turn around the centre of the map makes, which is two, and `map_height` is an odd number. (f) `map_kind` is `symmetric`, `player_count` equals the count of shares that the mirror across the middle row and the mirror across the middle column make together, which is four, and `map_height` is an even number. (g) `map_kind` is `symmetric`, and `player_count` equals neither of the two counts of the parts (e) and (f). A symmetric map for two players has full rows and is made equal by the half turn, which needs an even number of rows; a symmetric map for four players has odd rows that are one cell shorter (W-TERRAIN.024) and is made equal by both mirrors, and the mirror across the middle row then needs an odd number of rows (§3.2). §3.2 names a symmetric map for no other count of players, so a match of another count of players is played on a balanced map. The width and the height are checked apart from each other, and the parts (e), (f) and (g) read no width: every pair of a width and a height within the limits of the parts (a) and (b) is accepted unless part (e), (f) or (g) rejects the setup. A balanced map accepts every height within these limits, whatever the count of players. The rule needs param:map.size.side_min and param:map.size.side_max as whole numbers (F-FIX.021): in part (a) each is a count of cells along a row, and in part (b) a count of rows. If param:map.size.side_min is above param:map.size.side_max, the parts (a) and (b) reject every setup.

Origin: GDD §3.2
Question: Q-W1-007
Question: Q-GEN-081

### F-SETUP.006

In act (g) of F-SETUP.002, match setup sets `setup.player_count` to the setup value `player_count`. The players of the match are the player numbers from 0 to `setup.player_count` minus 1 (F-TICK.008). No rule changes `setup.player_count` during the match: an eliminated player stays a player of the match.

Origin: GDD §5.8

### F-SETUP.007

In act (g) of F-SETUP.002, match setup sets `setup.player_kind` of the player with the player number n to the entry of `player_kinds` at the position n, counted from 0, for every player number of the match. A player whose `setup.player_kind` is `human` is a human player, and every other player is a computer player. The count of human players of a match is the count of players whose `setup.player_kind` is `human`. No rule changes `setup.player_kind` during the match.

Origin: GDD §5.8

### F-SETUP.008

In act (g) of F-SETUP.002, match setup sets `setup.team` of the player with the player number n to the entry of `teams` at the position n, counted from 0, for every player number of the match. No rule changes `setup.team` during the match: the value states the teams of the start of the match, from which F-SETUP.043 sets the cooperation levels.

Origin: GDD §5.8

### F-SETUP.009

Each player of a match holds a cooperation level toward each other player of the match, in `match.cooperation`. The cooperation levels are `war`, `alliance` and `shared_ground`, in ascending order. The level in force between two different players is the lower of the two levels that they hold toward each other. Two different players of a match are teammates if the level in force between them is `alliance` or `shared_ground`. A player is an enemy of every player of the match that is neither that player itself nor a teammate of it. The team of a player is the player together with its teammates. A rule of another rule file that names teammates, enemies or a team reads `match.cooperation` in this way. The rules by which a player raises or lowers a cooperation level during the match are rules of `S5-zone-victory.md`.

Origin: GDD §5.8
Question: Q-GEN-060

### F-SETUP.010

In act (g) of F-SETUP.002, match setup sets `setup.map_kind` to the setup value `map_kind` and `setup.map_number` to the setup value `map_number`. The setup values `map_width` and `map_height` become the width of the map in cells along a row and its height in rows, which are state values that `W1-terrain.md` lists (F-JOBS.001); the rules that set them and that make the cells of the map are rules of `W1-terrain.md` and of `W7-map-generation.md`, and they are evaluated in act (h) of F-SETUP.002. These rules make the map from five setup values and from the parameter set of the match, and from nothing else: `map_kind`, `map_width`, `map_height`, `map_number` and `player_count`. They read neither the setup value `seed` nor `random.state`, and they make no draw that changes `random.state` (F-TICK.024), so that two matches whose five setup values are equal and whose parameter sets are equal have the same map, whatever their seeds. No rule changes `setup.map_kind` or `setup.map_number` during the match.

Origin: GDD §3.2

### F-SETUP.011

In act (g) of F-SETUP.002, match setup sets `setup.seed` to the setup value `seed`. No rule changes `setup.seed` during the match. No player chooses the setup value `seed` of a match with at least one human player: `N1-protocol-server-bridge.md` states that the server program forms it from a random source of the operating system, outside the simulation and before match setup is evaluated, and that no client receives the seed before the match has ended.

Origin: GDD §19.3

### F-SETUP.012

In act (g) of F-SETUP.002, directly after F-SETUP.011, match setup sets `random.state` to the value of `setup.seed`. That value is not below 0 and not above the largest whole number (F-SETUP.001, F-SETUP.005), so it is a number that `random.state` can hold (F-TICK.024).

Origin: GDD §19.3

### F-SETUP.013

In act (g) of F-SETUP.002, match setup sets `setup.speed` to the setup value `match_speed`. No rule changes `setup.speed` during the match.

Origin: GDD §5.8

### F-SETUP.014

The speed factor of a match is the parameter that `setup.speed` names: param:match.speed.first_factor for `first`, param:match.speed.second_factor for `second`, param:match.speed.third_factor for `third` and param:match.speed.fourth_factor for `fourth`. A rule reads the speed factor from the parameter set of the match (F-PARAM.004). The speed `first` is the default speed.

Origin: GDD §5.8

### F-SETUP.015

The build fails and produces no program if the number that the base value of param:match.speed.first_factor, of param:match.speed.second_factor, of param:match.speed.third_factor or of param:match.speed.fourth_factor holds (F-PARAM.001) is not above 0. For a fixed-point number, this is a raw value that is not above 0.

Origin: GDD §5.8

### F-SETUP.016

In act (g) of F-SETUP.002, match setup sets `setup.victory_condition` to the setup value `victory_condition`. No rule changes `setup.victory_condition` during the match. The rules that eliminate a player under each of the two victory conditions are rules of `S5-zone-victory.md`.

Origin: GDD §5.8
Status: withdrawn
Withdrawn by: docs/decisions/2026-12-10-form-answers.md

### F-SETUP.017

In act (g) of F-SETUP.002, match setup sets `setup.parameter_changes` to the changed set of the setup (F-PARAM.005): the pairs of the list, in the order of the list. No rule changes `setup.parameter_changes` during the match.

Origin: GDD §23

### F-SETUP.018

A scaled duration is the duration of one of these activities, and of no other. This rule names the entries of the parameter file that state such a duration or from which a rule forms one; it reads no value of them. (a) The digging of a prism of soil and the mining of a prism of stone, of metal ore or of time crystal: `excavation.soil.prism_time`, `excavation.stone.prism_time`, `excavation.ore.prism_time`, `excavation.crystal.prism_time`. (b) The building and the raising of a structure by workers; the parameter file has no entry for these durations yet. (c) The recruiting of a worker or of a spy and the producing of a soldier: `worker.production.time`, `soldier.melee.production_time`, `soldier.ranged.production_time`, `soldier.magic.production_time`, `spy.production.time`. (d) Forging: `unit.forge.soldier_time`. (e) The research of one item: `research.item.time`. (f) The building of a glider: `glider.build.time`. (g) The growth of a tree to its harvest age: `forest.growth.harvest_time`. (h) The time between two timber bonuses of a permaculture farm: `farm.permaculture.timber_interval`. (i) The merging of units in the field and the splitting of a unit, whose durations a rule forms from the forging time with `unit.merge.field_time_factor` and `unit.split.merge_time_divisor`. (j) The repairing of a structure by workers, whose duration a rule forms with `structure.wall.repair_time_factor`. (k) The recycling of a structure; the parameter file has no entry for this duration yet. (l) The elimination countdown: `match.elimination.countdown_time`. (m) The drying of mud: `water.mud.drying_time`. (n) The times of the market: the time after which a trade offer ends, `trade.offer.time`; the time for which the price factors of a trade embargo hold, `trade.broken_deal.price_time`; the time within which a trade embargo is declared, `trade.embargo.right_time`; and the time of the lock of a trade embargo, `trade.embargo.lock_time`. A duration of one of these activities is a scaled duration also where a rule forms it by multiplying or dividing another duration by a quantity that is no duration, whether or not that other duration is a scaled duration. The duration of every other activity is no scaled duration, also where a rule forms it from a scaled duration: the rule then takes the scaled duration as the parameter set of the match states it, with no division by the speed factor. The healing time, which a rule forms with `unit.heal.time_percent` from the time to recruit or to produce a unit, is such a duration.

Origin: GDD §5.8
Question: Q-F3-020

### F-SETUP.019

A rule that starts a timer from a scaled duration (F-SETUP.018) converts the duration to ticks in this way, and not by F-TICK.003 alone. (a) A scaled duration that is formed from parameters alone is formed in seconds, exactly, from the decimal texts of the parameter set of the match; it is divided exactly by the decimal text of the speed factor (F-SETUP.014), and the exact quotient is converted by part (a) of F-TICK.003. (b) Every other scaled duration is a fixed-point number that a rule computed: as its last operation the rule divides it by the number of the speed factor (F-FIX.006), and the quotient is converted by part (b) of F-TICK.003. (c) A sum of scaled durations is one scaled duration: the sum is formed first and is then divided once, by part (a) if every term is formed from parameters alone and by part (b) in every other case. A sum of a scaled duration and a duration that is no scaled duration is converted in two parts: the scaled term by this rule and the other term by F-TICK.003, and the two counts of ticks are then added, limited as F-FIX.018 states.

Origin: GDD §5.8

### F-SETUP.020

A scaled rate is one of these rates, and no other. This rule names the entries of the parameter file that state such a rate; it reads no value of them. (a) The fertility change of a farm: `farm.standard.fertility_change_percent`, `farm.intensive.fertility_change_percent`, `farm.permaculture.fertility_change_percent`. (b) The rate at which a farm yields food; the entry `farm.standard.yield_max` has no unit yet, and `E2-farming.md` states the rate. A rate that a rule forms from a scaled duration (F-SETUP.018), such as the growth rate of a tree from its harvest age, is formed from the duration after the division of F-SETUP.019 and before the conversion to ticks. For a duration of part (a) of F-SETUP.019 the rate is formed exactly from the exact quotient in seconds and is converted by part (a) of F-TICK.004. For a duration of part (b) of F-SETUP.019 the rate is formed from the fixed-point quotient and is converted by part (b) of F-TICK.004. In a rule that is evaluated in update ticks only, F-TICK.028 converts the rate in the place of F-TICK.004. Such a rate is no scaled rate and is not multiplied by the speed factor.

Origin: GDD §5.8

### F-SETUP.021

A rule that uses a scaled rate (F-SETUP.020) converts the rate to an amount in this way, and not by F-TICK.004 or F-TICK.028 alone. (a) A scaled rate that is formed from parameters alone is formed exactly from the decimal texts of the parameter set of the match, as part (a) of F-TICK.004 states; it is multiplied exactly by the decimal text of the speed factor (F-SETUP.014), and the exact product is converted by part (a) of F-TICK.004, or by F-TICK.028 in a rule that is evaluated in update ticks only. (b) Every other scaled rate is a fixed-point number that a rule computed: as its last operation the rule multiplies it by the number of the speed factor (F-FIX.005), and the product is converted by part (b) of F-TICK.004, or by F-TICK.028.

Origin: GDD §5.8

### F-SETUP.022

A rule converts with the speed factor only a scaled duration (F-SETUP.018) and a scaled rate (F-SETUP.020). Every other duration is converted by F-TICK.003, and every other rate by F-TICK.004 or by F-TICK.028, with no speed factor. No count of hit points, no damage, no strike time, no time between two hits, no healing time (F-SETUP.018), no speed of movement, no rate of water flow, no time of a gate, no waiting time of a worker, no time of a time worm, no time of the conversion by a spy, no range and no cost in time crystals is multiplied or divided by the speed factor.

Origin: GDD §5.8

### F-SETUP.023

In `step_commands`, a command `surrender` of a player whose `match.surrendered` and `match.computer_played` are both false sets one of the two values of that player to true: `match.surrendered` if `setup.surrendered_player` is `neutral`, and `match.computer_played` if it is `computer` (F-SETUP.044). A command `surrender` of a player of whom one of the two values is true is rejected: no state value changes. Both are values of the reversible state, so a rewind to a tick before the command restores the value false. The rule that eliminates a player whose `match.surrendered` is true is a rule of `S5-zone-victory.md`.

Origin: GDD §5.8
Question: Q-F3-019

### F-SETUP.024

In `step_commands`, a command `pause` of a player is rejected, and no state value changes, if one of these holds. (a) The count of human players (F-SETUP.007) is 0. (b) `match.surrendered` or `match.computer_played` of the player is true. (c) The count of human players is above 1, and `match.pauses_used` of the player is not below param:match.pause.player_count_max. (d) The count of human players is 1, and `match.pause_ordered` is true. In a match with exactly one human player, part (c) rejects no command. The command of a computer player is treated like the command of a human player. The rule that rejects the command of an eliminated player is a rule of `S5-zone-victory.md` (F-TICK.008), so that an eliminated player orders no pause. The rule needs param:match.pause.player_count_max as a whole number (F-FIX.021).

Origin: GDD §5.8

### F-SETUP.025

In `step_commands`, a command `pause` that F-SETUP.024 does not reject does one of two things. If `match.pause_ordered` is false, the command sets `match.pause_ordered` to true and `match.pause_player` to the player number of the command. If `match.pause_ordered` is true, the pause is queued: the player number of the command is added to the end of `match.pause_queue`. A player whose pause is ordered or queued in this tick can queue a further pause in the same tick.

Origin: GDD §5.8
Question: Q-F3-021

### F-SETUP.026

This rule follows F-SETUP.025 in `step_commands`. When F-SETUP.025 has set `match.pause_ordered` to true or has queued a pause for the command of a player and the count of human players (F-SETUP.007) is above 1, `match.pauses_used` of that player rises by 1, limited as F-FIX.018 states. A queued pause is counted from the moment at which it is queued and stays counted when it is dropped (F-SETUP.049). In a match with exactly one human player, `match.pauses_used` does not change. `match.pauses_used` is a value of the ledger: a rewind does not lower it.

Origin: GDD §5.8

### F-SETUP.027

In `step_control` of every tick, `match.paused` receives the value that `match.pause_ordered` has, and `match.pause_ordered` then becomes false. Both are values of the ledger, so in a replayed tick the program leaves both changes out (F-SNAP.015), and a rewind changes neither value.

Origin: GDD §5.8

### F-SETUP.028

Directly after `step_snapshot` of a tick that is not a replayed tick has ended, before the reading of F-SNAP.009 and before the server receives a waiting command (F-TICK.034), the server reads `match.paused`, outside a step. If the value is false, nothing follows from the reading. If the value is true, a pause starts at this moment (F-SETUP.049), and the match is paused: the server computes no tick until this pause and every queued pause have ended (F-SETUP.029, F-SETUP.049). The reading of F-SNAP.009 follows the reading that finds the value false, or the end of the last of these pauses. A rewind that was ordered in the tick is therefore carried out after the pause, and no pause follows that rewind: the server makes no further reading of `match.paused` before the next tick that is not a replayed tick has been computed. The reading changes no state value. While the match is paused, `sim.tick`, `match.clock` and every value of the reversible state keep their values, because no tick is computed. The match is also paused from the start of a pause of F-SETUP.047 to the end of that pause and of every queued pause. F-SETUP.036 states the server for which a pause ends at the moment at which it starts. `N2-player-views.md` states the notice that every player sees while the match is paused and `snapshot.rewind_pending` is true.

Origin: GDD §5.8
Question: Q-F3-015

### F-SETUP.029

A pause of a server that is started with clients (F-SETUP.036) ends at the first of these moments. (a) The server handles a direct request `resume` that ends the pause (F-SETUP.033). (b) In a match whose count of human players (F-SETUP.007) is above 1: the real time of the pause is not below the pause time. (c) In a match whose count of human players is above 1: the connection of the client of the pause player (F-SETUP.049) ends; `N1-protocol-server-bridge.md` states when a connection ends. (d) The moment at which the pause starts, in the cases of part (a) of F-SETUP.049. The real time of the pause is counted from the start of the pause, in whole nanoseconds that have fully passed, with a clock of the operating system that never goes backwards; it is a whole number (F-FIX.001), limited as F-FIX.018 states. Each pause has a real time of its own. The server program holds the reading of the clock outside the library `crates/sim`: it is no state value, no rule of the simulation reads it, and F-STATE.003, which limits the changeable values of the simulation, does not hold for this value of the server program. The pause time in nanoseconds is the exact decimal text of param:match.pause.time_max in seconds, multiplied exactly by one thousand million, which is the count of nanoseconds of one second, rounded up to a whole number (F-FIX.007) and then limited as F-FIX.018 states; a parameter whose unit is `minutes` (F-PARAM.011) is first multiplied exactly by sixty. A pause time that is not above 0 ends the pause at its start, because the real time 0 is not below it. When a pause ends, F-SETUP.049 states what follows. The ending changes neither `match.paused` nor `match.pause_ordered`: `match.paused` stays true until F-SETUP.027 is evaluated in the next tick that is not a replayed tick. In a match with exactly one human player, the parts (b) and (c) end no pause.

Origin: GDD §5.8
Question: Q-F3-023

### F-SETUP.030

While the match is paused (F-SETUP.028), the server treats a command that reaches it from the client of a player in one of three ways. (a) A command `pause` is handled as F-SETUP.046 states. (b) If `setup.pause_orders` is `refused`, the server rejects every other command: it does not add the command to `command.stored`, `command.arrival_count` does not change, the simulation does not apply the command, and no state value changes. (c) If `setup.pause_orders` is `allowed`, every other command waits behind the commands that wait already, as F-TICK.034 states for a command that reaches the server while a tick is computed. The server takes it with the waiting commands when the match is no longer paused (F-TICK.034, F-SNAP.021): if no rewind is carried out before that moment, the command receives the stamp of the first tick after the pause, and if a rewind is carried out, the command is rejected as part (a) of F-SNAP.021 states. For the time in which the match is paused, this rule holds in place of F-TICK.033, F-TICK.006 and F-TICK.005. A command of a match recording is received as F-TICK.007 states, or waits as F-SNAP.020 states if the match is paused during a rewind. A direct request is no command (F-SETUP.032), and this rule does not hold for it.

Origin: GDD §5.8

### F-SETUP.031

In `step_control` of every tick, `match.clock` rises by 1, limited as F-FIX.018 states. `match.clock` is a value of the ledger: in a replayed tick the program leaves the change out (F-SNAP.015), and a rewind does not lower the value. No tick is computed while the match is paused (F-SETUP.028), so the value does not rise during a pause. The match clock in seconds is `match.clock` divided exactly by param:sim.tick.rate.

Origin: GDD §15.8

### F-SETUP.032

A direct request is what a client sends to the server and the server handles itself, without the simulation: the server does not stamp it, does not add it to `command.stored` and does not change `command.arrival_count`, and no rule applies it in a tick. There are four direct requests: `resume` (F-SETUP.033), `message` (F-SETUP.034), `block` and `unblock` (F-SETUP.048). A direct request waits if it reaches the server in one of these times. (a) From the start of `step_commands` of a tick that is not a replayed tick to the end of the reading of F-SETUP.028 that follows that tick. (b) From the reading of F-SNAP.009 that finds `snapshot.rewind_pending` true to the moment at which F-SNAP.019 has been evaluated for that rewind. (c) From the start of a replayed tick to its end. (d) From the moment at which the server takes the first waiting command (F-TICK.034, F-SNAP.021) to the moment at which it has taken the last, and while F-SETUP.045 is evaluated. The server handles a waiting direct request directly after the time in which it reached the server has ended: before it computes the next tick or the next replayed tick, before it makes the reading of F-SNAP.009, and before it compares the real time of a pause with the pause time (F-SETUP.029). A direct request that reaches the server at every other moment at which a match exists (F-SETUP.039) is handled at the moment at which it reaches the server: these moments are the time before `step_commands` of the first tick, the time in which the match is paused, the time between two replayed ticks, and the time from the end of the acts that follow a tick to the start of `step_commands` of the next tick. Direct requests are handled one after another, in the order in which they reached the server; a direct request that reaches the server while waiting direct requests are handled is handled after the last of them. The server program holds a waiting direct request outside the library `crates/sim`: it is no state value, no snapshot holds it, and F-STATE.003 does not hold for it. The handling of a direct request changes no state value. A match recording holds no direct request.

Origin: GDD §5.8

### F-SETUP.033

The direct request `resume` has no argument. The client of every player of the match can send it. When the server handles a `resume` that F-SETUP.037 does not reject while the match is paused (F-SETUP.028), one of these follows. (a) In a match with exactly one human player, the pause ends (F-SETUP.029) if the sender is that human player, whichever player is the pause player (F-SETUP.049). (b) In a match with more than one human player, the pause ends if the sender is the pause player. (c) In a match with more than one human player, a sender that is a waiting player of the pause agrees to end the pause: the server adds the sender to the set of the players that have agreed and reports the event `pause_agreed` once to the view of each player of the match, in ascending order of the player numbers. If the sender is in the set already, nothing happens. (d) A `resume` of every other sender does nothing. A waiting player of a pause is a human player that is not the pause player, that no rule of `S5-zone-victory.md` has eliminated, whose `match.surrendered` and `match.computer_played` are false, and the connection of whose client lasts (`N1-protocol-server-bridge.md`). The pause ends when the count of its waiting players is above 0 and every waiting player is in the set. The server makes this comparison after each `resume` of part (c) and after each end of a connection during the pause. The server program holds the set outside the library `crates/sim`: it is no state value, no snapshot holds it, and F-STATE.003 does not hold for it; the set is empty when a pause starts (F-SETUP.049). When the server handles a `resume` while the match is not paused, nothing happens.

Origin: GDD §5.8
Question: Q-F3-017
Question: Q-F3-022

### F-SETUP.034

The direct request `message` has two arguments: `recipients`, which is the name `all` or the name `team`, and `text`, whose form `N1-protocol-server-bridge.md` states. The client of every player of the match can send it, the client of an eliminated player included. When the server handles a `message` of a player that F-SETUP.037 does not reject, it reports the event `message_received` once to the view of each recipient, in ascending order of the player numbers of the recipients. For `all`, the recipients are all players of the match, except each player whose block set holds the sender (F-SETUP.048). For `team`, the recipients are the sender and the teammates of the sender (F-SETUP.009), except each teammate whose block set holds the sender. In both cases an eliminated player is a recipient like every other player, and the sender is a recipient of its own message.

Origin: GDD §5.8

### F-SETUP.035

In act (f) of F-SETUP.002, match setup gives a starting value to each state value that meets three conditions: its row of a section "State" states a starting value; that row names neither a rule nor a rule file that sets the value; and its owner (F-SNAP.001) is the match or a player. A value whose owner is the match receives its starting value once. A value whose owner is a player receives it once for each player number from 0 to `player_count` minus 1. A state value whose owner is a cell or a thing receives no value in act (f): the rule that creates the cell or the thing states its values (F-STATE.010). A state value whose row names a rule or a rule file receives its value from the rule that the row names or that the named file states: `random.state` from F-SETUP.012, `snapshot.stored` from F-SNAP.005, and the values whose names start with `setup.` from the rules of act (g).

Origin: GDD §5.8

### F-SETUP.036

The server program is started for a match in one of two ways, and the way does not change during the match: with clients, or without clients. A server that is started without clients takes the commands of the match from a match recording and from no client, and it receives no direct request. For such a server every pause ends at the moment at which it starts, a pause that starts from `match.pause_queue` included (F-SETUP.049), or, at the place of a recorded act, directly after the last recorded act of that place (F-SETUP.051): the server does not wait, reads no clock and goes on with the act that follows the reading of F-SETUP.028. For a server that is started with clients, a pause lasts until F-SETUP.029 ends it, also where that server receives a command of a match recording.

Origin: GDD §5.8

### F-SETUP.037

The server rejects a direct request if one of these holds. (a) The request is a `resume` that carries an argument. (b) The request is a `message` that lacks the argument `recipients` or the argument `text`, or that carries a further argument. (c) The `recipients` of a `message` is neither the name `all` nor the name `team`. (d) The `text` of a `message` does not have the form that `N1-protocol-server-bridge.md` states. (e) The request has a name other than `resume`, `message`, `block` and `unblock`. (f) The request is a `block` or an `unblock` that lacks the argument `player` or that carries a further argument. (g) The `player` of a `block` or of an `unblock` is no whole number (F-FIX.001), is the player number of the sender, or is no player number of the match (F-SETUP.006). For a rejected direct request the server reports no event, no state value and no block set changes, no player agrees, and a pause does not end.

Origin: GDD §5.8

### F-SETUP.038

The server keeps the messages that `setup.recorded_messages` names, of the requests `message` that F-SETUP.037 does not reject. For `none` it keeps no message: after it has reported the events of a `message` (F-SETUP.034), the program holds neither the text nor a record that the message was sent. For `all` it keeps every message. For `public` it keeps every message whose `recipients` is `all`, and no other. A kept message holds the value that `sim.tick` has when the server handles the request, the player number of the sender, the name of its `recipients` and its text. A block set (F-SETUP.048) does not change which messages are kept. The server program holds the kept messages outside the library `crates/sim`: no state value holds a message, no snapshot holds one, a rewind removes none, and F-STATE.003 does not hold for them. `A3-saving-recordings-spectators.md` states the form in which a match recording holds the kept messages and who reads them, and `N2-player-views.md` states how every player sees the value of `setup.recorded_messages`.

Origin: GDD §5.8
Question: Q-F3-016

### F-SETUP.039

A match exists from the moment at which act (i) of F-SETUP.002 has ended for a setup to the moment at which that match ends. A match ends when a rule of `S5-zone-victory.md` ends it or when the server program removes it; `N1-protocol-server-bridge.md` states when the server program removes a match. Match setup rejects (F-SETUP.003) every setup that the server receives while a match exists, at whatever moment the setup reaches the server and before act (a) of F-SETUP.002. This rejection reads and changes nothing of the match that exists: its state values, its parameter set, its snapshots and its stored commands stay, and the server goes on computing its ticks.

Origin: GDD §5.8

### F-SETUP.040

While no match exists (F-SETUP.039), the server rejects every command that reaches it, of a client and of a match recording, and every direct request: it stores nothing, reports no event and sets no state value. For this time, this rule holds in the place of F-TICK.033, F-TICK.006, F-TICK.005, F-TICK.007 and F-SETUP.032.

Origin: GDD §5.8

### F-SETUP.041

The build fails and produces no program if param:match.player.count_min is below 1 or param:map.size.side_min is below 1.

Origin: GDD §5.8

### F-SETUP.042

In act (g) of F-SETUP.002, match setup sets `setup.pause_orders` to the setup value `pause_orders`, `setup.recorded_messages` to the setup value `recorded_messages` and `setup.surrendered_player` to the setup value `surrendered_player`. No rule changes one of the three values during the match.

Origin: GDD §5.8

### F-SETUP.043

In act (g) of F-SETUP.002, after F-SETUP.008, match setup sets `match.cooperation` of every player toward every other player of the match: to `alliance` if the values of `setup.team` of the two players are equal, and to `war` in every other case. `match.cooperation` is a value of the reversible state, so a rewind restores the cooperation levels of the tick to which it goes.

Origin: GDD §5.8

### F-SETUP.044

A player whose `match.computer_played` is true is played by the computer: from the tick that follows the tick in which the value became true, the commands of that player are the commands that the computer player of `A2-computer-players-balance-matches.md` gives for it, with the units, the buildings and the stocks of that player. The surrender does not eliminate the player. The server rejects every command that reaches it from the client of that player, with the effects that part (b) of F-SETUP.030 states for a rejected command, and it handles the direct requests of that client as F-SETUP.032 states. `setup.player_kind` of the player does not change, so the count of human players (F-SETUP.007) stays as it is.

Origin: GDD §5.8
Question: Q-F3-019

### F-SETUP.045

`match.departed` of a player is true if the connection of the client of that player has ended while `match.surrendered` or `match.computer_played` of the player was true. The server sets the value to true, outside a step, at the moment at which such a connection ends; `N1-protocol-server-bridge.md` states when a connection ends. No rule sets the value to false, and it is a value of the ledger, so a rewind does not change it. Directly after a rewind that was carried out has ended (F-SNAP.014), and before the server takes the waiting commands (F-SNAP.021), the server sets, outside a step and for each player in ascending order of the player numbers whose `match.departed` is true and whose `match.surrendered` and `match.computer_played` are both false, one of these two values to true, as F-SETUP.023 states for a command `surrender`. This act is no part of the rewind: F-SNAP.016 states the reversible state of the moment before it.

Origin: GDD §5.8
Question: Q-F3-019

### F-SETUP.046

While the match is paused (F-SETUP.028) on a server that is started with clients, a command `pause` that reaches the server from the client of a player does not wait and receives no stamp: the server handles it at the moment at which it reaches the server, outside a step, does not add it to `command.stored` and does not change `command.arrival_count`. The command is rejected, and no state value changes, if one of these holds. (a) The count of human players (F-SETUP.007) is 1. (b) `match.surrendered` or `match.computer_played` of the player is true, or a rule of `S5-zone-victory.md` has eliminated the player. (c) `match.pauses_used` of the player is not below param:match.pause.player_count_max. Every other such command queues a pause: the player number is added to the end of `match.pause_queue`, and `match.pauses_used` of the player rises by 1, limited as F-FIX.018 states. A player can queue several pauses, and the pause player can queue a pause. A command `pause` of a match recording that reaches the server while the match is paused is received as F-SETUP.030 states for a command of a match recording.

Origin: GDD §5.8
Question: Q-F3-021

### F-SETUP.047

During the shown replay of a rewind (F-SNAP.014) on a server that is started with clients, a command `pause` that reaches the server from the client of a player while the match is not paused does not wait (F-SNAP.020) and receives no stamp. If it reaches the server while a replayed tick is computed, the server handles it directly after that replayed tick has ended; in every other case the server handles it at the moment at which it reaches the server. The server handles it outside a step, does not add it to `command.stored` and does not change `command.arrival_count`. The command is rejected, and no state value changes, if one of these holds. (a) `match.surrendered` or `match.computer_played` of the player is true, or a rule of `S5-zone-victory.md` has eliminated the player. (b) The count of human players (F-SETUP.007) is above 1, and `match.pauses_used` of the player is not below param:match.pause.player_count_max. Every other such command sets `match.pause_player` to the player number of the command and starts a pause at that moment (F-SETUP.049); in a match whose count of human players is above 1, `match.pauses_used` of the player rises by 1, limited as F-FIX.018 states. The match is paused, and the server computes no replayed tick until this pause and every queued pause have ended. The server then goes on with the rewind where it stood. The rule changes neither `match.paused` nor `match.pause_ordered`. A command `pause` that reaches the server while the match is paused during the shown replay is handled as F-SETUP.046 states.

Origin: GDD §5.8
Question: Q-F3-015

### F-SETUP.048

The direct requests `block` and `unblock` each have one argument, `player`, which is a player number. The client of every player of the match can send them, the client of an eliminated player included. The server program holds for each player of the match a block set: the set of the player numbers of the players whose messages that player does not receive (F-SETUP.034). Every block set is empty when the match starts. When the server handles a `block` that F-SETUP.037 does not reject, it adds the named player to the block set of the sender. When it handles an `unblock` that F-SETUP.037 does not reject, it removes the named player from the block set of the sender. A `block` of a player that the set holds and an `unblock` of a player that the set does not hold do nothing. The server reports no event for either request: the named player is not told. The server program holds the block sets outside the library `crates/sim`: they are no state value, no snapshot holds them, a rewind does not change them, and F-STATE.003 does not hold for them.

Origin: GDD §5.8
Question: Q-F3-018

### F-SETUP.049

The pause player of a pause is the player of `match.pause_player` at the moment at which the pause starts. When a pause starts, the set of the players that have agreed (F-SETUP.033) is empty, and the real time of the pause is 0 (F-SETUP.029). (a) In a match whose count of human players (F-SETUP.007) is above 1, a pause whose pause player is a human player ends at the moment at which it starts if `match.surrendered` or `match.computer_played` of the pause player is true, if a rule of `S5-zone-victory.md` has eliminated the pause player, or if the connection of the client of the pause player has ended. Such a pause is dropped, and it stays counted in `match.pauses_used`. (b) When a pause ends and `match.pause_queue` is not empty, the server removes the first entry of `match.pause_queue` and sets `match.pause_player` to it, and a new pause starts at that moment; no tick and no replayed tick is computed between the two pauses. (c) When a pause ends and `match.pause_queue` is empty, the match is no longer paused, and the server goes on with the act that follows: the reading of F-SNAP.009 after a pause of F-SETUP.028, and the rewind after a pause of F-SETUP.047. The server changes `match.pause_player` and `match.pause_queue` outside a step. Both are values of the ledger: a rewind changes neither, and a replayed tick leaves out the changes that F-SETUP.025 makes to them (F-SNAP.015).

Origin: GDD §5.8

### F-SETUP.050

A match recording holds, besides the stored commands, two kinds of act that a server that is started with clients makes outside a step and that change a state value without a stored command: each end of a connection by which F-SETUP.045 sets `match.departed` of a player to true, and each command `pause` that F-SETUP.046 or F-SETUP.047 handles and does not reject. A recorded act is an act of these two kinds. For each recorded act the recording holds its kind, the player number and its place. The place is the tick number of the last tick that is not a replayed tick and that the server has computed; the act of N-SERVER.012 after that tick in which the server makes the act, one of the acts (c) to (g); and, for an act during the rewind of act (e), the count of the replayed ticks of that rewind that have ended. Recorded acts with the same place stand in the order in which the server made them. `A3-saving-recordings-spectators.md` states the form in which a match recording holds them.

Origin: GDD §5.8

### F-SETUP.051

A server that is started without clients (F-SETUP.036) makes each recorded act of its match recording (F-SETUP.050) at its place, in the order of the recording: after the tick that the place names, in the act of N-SERVER.012 that it names, and during a rewind directly after the replayed tick that it names, also where N-SERVER.012 states no other act of this server after a replayed tick. It makes the changes of state values that the server that made the recording made. For an end of a connection it sets `match.departed` of the player to true. For a `pause` it makes the changes of `match.pause_queue`, `match.pause_player` and `match.pauses_used` that a rule states for a command that it does not reject: F-SETUP.046 if a pause runs at that moment, and F-SETUP.047 otherwise. It applies no part of those two rules that rejects a command. A pause that runs at the place of a recorded act, or that such an act starts, ends directly after the last recorded act of that place, and not at the moment of its start that F-SETUP.036 states.

Origin: GDD §5.8

## 6. Parameters

- param:match.player.count_min
- param:match.player.count_max
- param:map.size.side_min
- param:map.size.side_max
- param:match.speed.first_factor
- param:match.speed.second_factor
- param:match.speed.third_factor
- param:match.speed.fourth_factor
- param:match.pause.player_count_max
- param:match.pause.time_max
- param:sim.tick.rate

## 7. Commands and events

### Command: `surrender`

- Given by: every player of the match that is not eliminated
- Arguments: none
- Rejected by: F-SETUP.023 for a player that has surrendered already; F-SETUP.030 while the match is paused; F-SETUP.044 for the client of a player that the computer plays; F-SETUP.040 while no match exists. The rule that rejects the command of an eliminated player is a rule of `S5-zone-victory.md` (F-TICK.008)

### Command: `pause`

- Given by: every player of the match that is not eliminated
- Arguments: none
- Rejected by: F-SETUP.024; F-SETUP.046 while the match is paused; F-SETUP.047 during the shown replay of a rewind; F-SETUP.044 for the client of a player that the computer plays; F-SETUP.040 while no match exists. The rule that rejects the command of an eliminated player is a rule of `S5-zone-victory.md` (F-TICK.008)

### Event: `setup_rejected`

- Reported to: the sender of the setup, which is the client that sent the setup or the program that handed the server a match file; the view of no player
- Content: none
- Reported by: F-SETUP.003

### Event: `message_received`

- Reported to: the view of each recipient of the message
- Content: sender (player number of the player who sent the message), recipients (the name `all` or the name `team`), text (the text of the message)
- Reported by: F-SETUP.034; F-SETUP.037 states the requests for which no event is reported

### Event: `pause_agreed`

- Reported to: the view of each player of the match
- Content: player (player number of the player who agreed to end the pause)
- Reported by: F-SETUP.033

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| F-SETUP.006 | is read by | F-TICK.007 | `setup.player_count` |
| F-SETUP.006 | is read by | F-TICK.008 | `setup.player_count` |
| F-SETUP.006 | is read by | F-SNAP.007 | `setup.player_count` |
| F-SETUP.012 | changes | F-TICK.024 | `random.state` |
| F-SETUP.035 | changes | F-TICK.001 | `sim.tick` |
| F-SETUP.035 | changes | F-TICK.006 | `command.arrival_count` |
| F-SETUP.035 | changes | F-TICK.005 | `command.stored` |
| F-SETUP.035 | changes | F-STATE.010 | `state.next_identifier` |
| F-SETUP.035 | changes | F-SNAP.009 | `snapshot.rewind_pending` |
| F-SETUP.035 | changes | F-SNAP.009 | `snapshot.rewind_target` |
| F-SETUP.035 | changes | F-SNAP.014 | `snapshot.replaying` |
| F-SETUP.035 | changes | F-SNAP.018 | `snapshot.rewinds` |
| F-SETUP.035 | changes | F-SNAP.019 | `snapshot.discarded_commands` |
| F-SETUP.006 | is read by | W-TERRAIN.024 | `setup.player_count` |
| F-SETUP.010 | is read by | W-TERRAIN.024 | `setup.map_kind` |

## 9. Tests

A probe, a test parameter file and a raw value in a name are those that section 9 of `F1-numbers-time-jobs.md` defines. The small test parameter file, a test build, the probe values `probe.value` and `probe.thing_value`, a probe thing and the probe commands of the kinds `add` and `order` are those that section 9 of `F2-state-snapshots.md` defines.

**The setup test parameter file.** It is the small test parameter file in which `map.size.side_max` is 256 cells. The number 256 is a starting value of the cases and states nothing about the game; `params.toml` holds 512 cells since the owner's answer of 2026-12-10 to Q-F3-001. Every case builds the program with the setup test parameter file, with the further values that the case states. Where a case says that the parameter file of a build marks an entry `value_missing`, or states another status, another unit or another key for an entry, the file of that build differs from the setup test parameter file in that entry too.

**The foundation build.** A foundation build is a test build that holds the rules of `F1-numbers-time-jobs.md`, of `F2-state-snapshots.md` and of this file, the probes of its case, and no rule of another rule file. No rule of a foundation build cites an entry that only rules of other rule files cite, such as `gate.close.time`, `gate.open.time` and `tower.build.cost_scale`. Every case of this file is built as a foundation build, except the cases 22, 29 and 31, whose lines `Start:` name the rule files that they need.

**Several matches of one program.** Where a case starts a further match in one program, the test first ends the match that exists (F-SETUP.039). No rule of a foundation build ends a match, so the test has the server program remove the match.

**The base setup.** It holds these setup values: `player_count` 2; `player_kinds` human, human; `teams` 0, 1; `map_kind` symmetric; `map_width` 128; `map_height` 128; `map_number` 7; `seed` 1234567; `match_speed` first; `pause_orders` refused; `recorded_messages` none; `surrendered_player` neutral; `parameter_changes` empty. The computer setup is the base setup with the `player_kinds` computer, computer. A case that names a setup value states the setup that differs from the base setup, or from the computer setup where the case says so, in that value and in no other.

**The map in a test build.** The rule files of the map do not exist yet. In a foundation build no rule of act (h) of F-SETUP.002 makes a cell, so the map has no cell, as in the cases of `F2-state-snapshots.md`. The lines of case 22 that read the width, the height and the cells of the map need `W1-terrain.md` and `W7-map-generation.md`; their test in code is written when these files exist.

**The pause match.** Several cases start from it. It is a match of the base setup, with the kinds of players that the case states. A pause match of more than two players has `map_kind` balanced, because part (g) of F-SETUP.005 rejects a symmetric map for three players; no rule of the pause cases reads the kind of the map. The commands `pause` and `surrender` reach the server as commands of a match recording (F-TICK.007), each with the stamp, the player number and the arrival number that the case states, unless the case says that a client sends them. The server of a case is started without clients (F-SETUP.036), unless the case says that it is started with clients; for a server that is started with clients a pause lasts until F-SETUP.029 ends it. Where a case says that a connection ends, the test gives the server the end of the connection of the client of that player in the place of `N1-protocol-server-bridge.md`.

**The test clock.** In a test build the clock that F-SETUP.029 names is a clock that the test sets. The test sets it to a count of nanoseconds since the start of the running pause and lets the server check the end of the pause.

**What a test counts.** A value that is true or false is written as 1 or 0. A name that starts with started is 1 if match setup starts a match from the setup that the name describes, and 0 if match setup rejects it; started_with_first_setup is this number for the first setup of a case that states several. matches_started is the count of matches that started. build_failures is 1 if the build fails and produces no program, and 0 if it produces a program. waits is the count of readings of F-SETUP.028 that found `match.paused` true; a name such as waits_after_tick_5 is 1 if the reading after that tick found it true. pauses_rejected and surrenders_rejected are the counts of commands that F-SETUP.024 and F-SETUP.023 rejected. pauses_used is `match.pauses_used`. pauses_started is the count of pauses that have started (F-SETUP.049), and queue_entries is the count of entries of `match.pause_queue`. A name that starts with ended is 1 if the match is no longer paused, and 0 if a pause runs. agreed_events is the count of events `pause_agreed` that views have received. A name that ends with ticks is the count of ticks to which a rule converts a duration; close_ticks is the count for `gate.close.time`, which is no scaled duration and stands in the cases for a parameter that a rule reads. state_differences is the count of state entries of the reversible state and of the ledger whose value differs from the value before the action. view_events is the count of events `message_received` that views have received. setup_rejected_events is the count of events `setup_rejected` that the sender of the setups of the case has received. A name that ends with entries is the count of state entries of the named state value. state_entries, snapshots, commands_stored, replayed_ticks and the arrival counts are those of `F2-state-snapshots.md`.

### Case 1: the base values of a build

- Rules: F-PARAM.001, F-PARAM.011
- Start: the setup test parameter file. `tower.range.base` has the value 6 and the status `decided`; `unit.range.per_soldier` has the value 0.4; `ladder.climb.up_percent` has the value 90; `gate.close.time` has the status `provisional`; `sim.job.region_size` has the key `origin` and no key `gdd_rows`; `gate.close.time` has the value 3 and the unit `s`. A probe stands in the place of a rule that cites `gate.close.time` and converts it by part (a) of F-TICK.003. A second build: the same file, in which the entry `gate.close.time` states the unit `minutes`
- Action: the build builds the program. The test reads the base values: the number of `tower.range.base`, which is a whole number (F-FIX.021); the raw values of the two fixed-point numbers (F-FIX.009, F-FIX.010); the status of two entries, written as 1 for `decided`; and the mark of two entries. In each of the two builds the probe is evaluated once in a match of the base setup: 3 s are 60 ticks, and 3 minutes are 3600 ticks
- Expected: value_of_tower_range_base = 6; computed F3.py
- Expected: raw_of_unit_range_per_soldier = 1717986918; computed F3.py
- Expected: raw_of_ladder_climb_up_percent = 3865470566; computed F3.py
- Expected: decided_mark_of_tower_range_base = 1; computed F3.py
- Expected: decided_mark_of_gate_close_time = 0; computed F3.py
- Expected: rows_mark_of_tower_range_base = 1; computed F3.py
- Expected: rows_mark_of_sim_job_region_size = 0; computed F3.py
- Expected: close_ticks_with_unit_s = 60; computed F3.py
- Expected: close_ticks_with_unit_minutes = 3600; computed F3.py

### Case 2: a build without a parameter file

- Rules: F-PARAM.001
- Start: three builds. First: no parameter file exists at the place of the parameter file of the build. Second: the file at that place holds the one line `value = = 3`, which is not in the form TOML. Third: the setup test parameter file
- Action: the build builds the program three times
- Expected: build_failures_without_file = 1; computed F3.py
- Expected: build_failures_with_file_not_toml = 1; computed F3.py
- Expected: build_failures_with_file = 0; computed F3.py

### Case 3: entries without a base value

- Rules: F-PARAM.002
- Start: a foundation build. The parameter file of the build marks `gate.close.time` `value_missing`. `gate.open.time` is marked `formula_only` in `params.toml`. A foundation build holds no rule that cites `gate.close.time` or `gate.open.time`
- Action: the build builds the program. The test reads whether the program holds a base value for each of three entries
- Expected: build_failures = 0; computed F3.py
- Expected: base_value_of_gate_close_time = 0; computed F3.py
- Expected: base_value_of_gate_open_time = 0; computed F3.py
- Expected: base_value_of_gate_open_time_divisor = 1; computed F3.py

### Case 4: a rule computes the number of a formula entry

- Rules: F-PARAM.003, F-PARAM.006
- Start: a probe stands in the place of a rule that cites `gate.open.time`, which is marked `formula_only` with the formula T_open = T_close / 3 and the `derived_from` entries `gate.close.time` (3 s) and `gate.open.time_divisor` (3). In each evaluation the probe forms the exact quotient of the two decimal texts of the parameter set and converts it by part (a) of F-TICK.003. First match: the computer setup. Second match of the same program: the computer setup with the `parameter_changes` (`gate.close.time`, 6.5). The sentence of F-PARAM.003 about an entry of `derived_from` that is itself marked `formula_only` needs the formula of `tower.build.cost`, which `S2-towers.md` states; that file does not exist yet, and the test in code of that sentence is written with a rule that cites `gate.build.cost` when the file exists
- Action: the probe is evaluated once in each match. 3 / 3 is 1 s, which is 20 ticks. 6.5 / 3 is 2.1666... s, which is 43.33... ticks and is rounded up to 44
- Expected: open_ticks = 20; computed F3.py
- Expected: open_ticks_with_changed_set = 44; computed F3.py

### Case 5: a formula entry that reaches an entry without a value

- Rules: F-PARAM.009
- Start: three foundation builds, each with a probe that stands in the place of a rule that cites one entry marked `formula_only`. First: the probe cites `gate.open.time`, and the parameter file of the build marks `gate.close.time` `value_missing`. Second: the probe cites `gate.build.cost`, whose `derived_from` names the entry `tower.build.cost` marked `formula_only`, whose `derived_from` names `tower.build.cost_scale`, which `params.toml` marks `value_missing`. Third: the probe cites `ladder.reach.max`, whose `derived_from` reaches neither of the two entries, and both are marked `value_missing`
- Action: the build builds the program three times
- Expected: build_failures_of_gate_open_time = 1; computed F3.py
- Expected: build_failures_of_gate_build_cost = 1; computed F3.py
- Expected: build_failures_of_ladder_reach_max = 0; computed F3.py

### Case 6: a rule reads the parameter set and no number of the source text

- Rules: F-PARAM.004
- Start: a probe stands in the place of a rule that cites `gate.close.time` and converts it by part (a) of F-TICK.003. Two builds from the same source text: the first with the setup test parameter file, in which `gate.close.time` is 3 s; the second with the setup test parameter file in which `gate.close.time` is 5 s
- Action: each program starts a match of the base setup, and the probe is evaluated once
- Expected: close_ticks_of_first_build = 60; computed F3.py
- Expected: close_ticks_of_second_build = 100; computed F3.py

### Case 7: a changed set holds for one match

- Rules: F-PARAM.005, F-PARAM.006
- Start: the probe of case 6 in one program. First match: the computer setup with the `parameter_changes` (`gate.close.time`, 4.5). Second match of the same program, after the first: the computer setup
- Action: the probe is evaluated once in each match. 4.5 s are 90 ticks, 3 s are 60 ticks. After the first match the test reads the base value of `gate.close.time` and converts it
- Expected: started_with_first_setup = 1; computed F3.py
- Expected: close_ticks_of_first_match = 90; computed F3.py
- Expected: close_ticks_of_second_match = 60; computed F3.py
- Expected: base_ticks_after_first_match = 60; computed F3.py

### Case 8: the changed sets that match setup rejects

- Rules: F-PARAM.005
- Start: the computer setup with each of these `parameter_changes`, one setup for each: (`gate.close.speed`, 4), an identifier that `params.toml` does not hold; (`glider.build.time`, 30), an entry marked `value_missing`; (`gate.open.time`, 2), an entry marked `formula_only`; (`tower.range.base`, 7), status `decided`; (`sim.job.region_size`, 16), an entry with the key `origin`; (`gate.close.time`, 4), status `provisional`; the same pair in a build whose parameter file states the status `set` for `gate.close.time`; (`gate.close.time`, 1e3); (`gate.close.time`, the empty text); (`gate.close.time`, +2); (`gate.close.time`, .5); (`gate.close.time`, 5.); (`mine.research.faster_mining_percent`, -12.5); the three pairs (`gate.close.time`, 4), (`glider.move.speed`, 5), (`gate.close.time`, 4); the two pairs (`gate.close.time`, 4), (`glider.move.speed`, 5); (`gate.close.time`, the text of the one character with the Unicode number U+0663, the Arabic-Indic digit three, which is no digit of the character set ASCII)
- Action: match setup is evaluated for each setup
- Expected: started_with_unknown_identifier = 0; computed F3.py
- Expected: started_with_entry_without_value = 0; computed F3.py
- Expected: started_with_formula_entry = 0; computed F3.py
- Expected: started_with_decided_entry = 0; computed F3.py
- Expected: started_with_origin_entry = 0; computed F3.py
- Expected: started_with_provisional_entry = 1; computed F3.py
- Expected: started_with_set_entry = 1; computed F3.py
- Expected: started_with_exponent_text = 0; computed F3.py
- Expected: started_with_empty_text = 0; computed F3.py
- Expected: started_with_plus_sign = 0; computed F3.py
- Expected: started_with_no_digit_before_point = 0; computed F3.py
- Expected: started_with_no_digit_after_point = 0; computed F3.py
- Expected: started_with_negative_text = 1; computed F3.py
- Expected: started_with_entry_twice = 0; computed F3.py
- Expected: started_with_two_entries = 1; computed F3.py
- Expected: started_with_digit_outside_ascii = 0; computed F3.py

### Case 9: the numbers of a changed set

- Rules: F-PARAM.006
- Start: the computer setup with one pair of `parameter_changes` in each of five matches: (`match.speed.third_factor`, 3) in a test build in which a probe needs this parameter as a whole number (F-FIX.021); (`match.speed.third_factor`, 2.25); (`ladder.climb.up_percent`, 95); (`gate.close.time`, 0.1); (`mine.research.faster_mining_percent`, -12.5)
- Action: the test reads the number that the parameter set holds for the entry of the pair, as a raw value in the last four matches, and the decimal text that the parameter set holds in the fourth match. 95 percent is the raw value of 0.95 (F-FIX.010); the raw value of 0.1 is rounded by the default rounding, and the decimal text stays exact
- Expected: number_of_third_factor_as_whole_number = 3; computed F3.py
- Expected: raw_of_third_factor = 9663676416; computed F3.py
- Expected: raw_of_ladder_climb_up_percent = 4080218931; computed F3.py
- Expected: raw_of_gate_close_time = 429496730; computed F3.py
- Expected: raw_of_faster_mining_percent = -536870912; computed F3.py
- Expected: text_kept_for_gate_close_time = 0.1; computed F3.py

### Case 10: the parameter set after a rewind

- Rules: F-PARAM.006
- Start: the probe of case 6, evaluated in `step_work` of every tick; it writes its count of ticks into `probe.value`. The computer setup with the `parameter_changes` (`gate.close.time`, 4.5). A probe command of the kind `order` with the stamp 27 and the content 17
- Action: 27 ticks are computed, the rewind to the tick 17 is carried out, and 1 more tick is computed. The test reads `probe.value` after the tick 27, after the replayed tick 15 and after the tick 18
- Expected: close_ticks_before_rewind = 90; computed F3.py
- Expected: close_ticks_in_replayed_tick = 90; computed F3.py
- Expected: close_ticks_after_rewind = 90; computed F3.py

### Case 11: the value checks at match setup

- Rules: F-PARAM.007
- Start: the computer setup with one pair of `parameter_changes` in each setup, in a test build whose parameter file gives every entry of the pairs a value, the status `provisional` and the key `gdd_rows`: (`sim.tick.rate`, 0) and (`sim.tick.rate`, 1) for F-TICK.035; (`snapshot.save.interval`, 0), which is 0 ticks, and (`snapshot.save.interval`, 0.01), which is rounded up to 1 tick at 20 ticks per second, for F-SNAP.008; (`snapshot.keep.window_time`, 0.04), (`snapshot.keep.window_time`, 0.05) and (`rewind.player.allowance_time`, 0.06) against the 0.05 minutes of the other entry, for F-SNAP.008; (`sim.slow_update.interval`, 2.5), (`sim.slow_update.interval`, 2) and (`sim.slow_update.interval`, 0) for F-FIX.021 and F-TICK.035; (`soil.slide.tick_count_max`, 9223372036854775808) and (`soil.slide.tick_count_max`, 9223372036854775807) for the limit of F-FIX.021; (`gate.close.time`, 2147483648.5) and (`gate.close.time`, 2147483647.5) for the limit of F-FIX.009; (`match.speed.second_factor`, 0), (`match.speed.second_factor`, 0.0000000001), whose raw value is 0, (`match.speed.second_factor`, 0.0000000002), whose raw value is 1, and (`match.speed.fourth_factor`, -1) for F-SETUP.015; (`map.size.side_min`, 100.5) and (`match.pause.player_count_max`, 2.5) for the whole numbers that F-SETUP.005 and F-SETUP.024 need (F-FIX.021); (`map.size.side_min`, 0) and (`map.size.side_min`, 1) for F-SETUP.041
- Action: match setup is evaluated for each setup
- Expected: started_with_tick_rate_0 = 0; computed F3.py
- Expected: started_with_tick_rate_1 = 1; computed F3.py
- Expected: started_with_snapshot_interval_0 = 0; computed F3.py
- Expected: started_with_snapshot_interval_of_1_tick = 1; computed F3.py
- Expected: started_with_window_below_allowance = 0; computed F3.py
- Expected: started_with_window_equal_to_allowance = 1; computed F3.py
- Expected: started_with_allowance_above_window = 0; computed F3.py
- Expected: started_with_update_interval_with_point = 0; computed F3.py
- Expected: started_with_update_interval_2 = 1; computed F3.py
- Expected: started_with_update_interval_0 = 0; computed F3.py
- Expected: started_with_slides_above_largest = 0; computed F3.py
- Expected: started_with_slides_at_largest = 1; computed F3.py
- Expected: started_with_close_time_above_largest = 0; computed F3.py
- Expected: started_with_close_time_below_largest = 1; computed F3.py
- Expected: started_with_speed_factor_0 = 0; computed F3.py
- Expected: started_with_speed_factor_of_raw_0 = 0; computed F3.py
- Expected: started_with_speed_factor_of_raw_1 = 1; computed F3.py
- Expected: started_with_speed_factor_below_0 = 0; computed F3.py
- Expected: started_with_smallest_side_with_point = 0; computed F3.py
- Expected: started_with_pause_limit_with_point = 0; computed F3.py
- Expected: started_with_smallest_side_0 = 0; computed F3.py
- Expected: started_with_smallest_side_1 = 1; computed F3.py

### Case 12: a changed set and a human player

- Rules: F-PARAM.008
- Start: three setups. First: the base setup with the `player_kinds` computer, human and the `parameter_changes` (`gate.close.time`, 4). Second: the computer setup with the same `parameter_changes`. Third: the base setup, with two human players and an empty changed set
- Action: match setup is evaluated for each setup
- Expected: started_with_one_human = 0; computed F3.py
- Expected: started_with_no_human = 1; computed F3.py
- Expected: started_with_humans_and_empty_set = 1; computed F3.py

### Case 13: the form of a setup

- Rules: F-SETUP.001
- Start: fifteen setups: the base setup; the base setup without `seed`; the base setup without `parameter_changes`; the base setup with one further value under the name `difficulty`; `player_count` as the text "2"; `match_speed` fifth; `map_kind` hand_made; `pause_orders` sometimes; `recorded_messages` team; `surrendered_player` removed; the base setup with one further value under the name `victory_condition`, the name `standard`, which no setup holds since the owner's answer of 2026-12-10 to Q-GEN-033; `player_kinds` human, robot; `seed` -9223372036854775808, which is below the smallest whole number; a setup that holds the name `seed` twice, each time with the value 1234567; `player_count` as the number 2.0, a number with a decimal point. The setup with the `seed` below the smallest whole number is also rejected by part (d) of F-SETUP.005, because every whole number of a setup has a lower limit in act (e); the cases of case 19 with a value above the largest whole number prove the range of a whole number in this rule
- Action: match setup is evaluated for each setup
- Expected: started_with_base_setup = 1; computed F3.py
- Expected: started_without_seed = 0; computed F3.py
- Expected: started_without_parameter_changes = 0; computed F3.py
- Expected: started_with_further_name = 0; computed F3.py
- Expected: started_with_count_as_text = 0; computed F3.py
- Expected: started_with_fifth_speed = 0; computed F3.py
- Expected: started_with_other_map_kind = 0; computed F3.py
- Expected: started_with_other_pause_orders = 0; computed F3.py
- Expected: started_with_other_recorded_messages = 0; computed F3.py
- Expected: started_with_other_surrendered_player = 0; computed F3.py
- Expected: started_with_victory_condition = 0; computed F3.py
- Expected: started_with_other_player_kind = 0; computed F3.py
- Expected: started_with_seed_below_smallest_whole_number = 0; computed F3.py
- Expected: started_with_seed_twice = 0; computed F3.py
- Expected: started_with_count_with_point = 0; computed F3.py

### Case 14: the order of the acts of match setup

- Rules: F-SETUP.002
- Start: two setups for the acts (c) and (e): the computer setup with `map_width` 64, `map_height` 100 and the `parameter_changes` (`map.size.side_min`, 64), and the same setup with an empty changed set. A third match for the acts (f) to (i): the base setup, in a test build with three probes that are evaluated in match setup and that carry, for the order of F-TICK.023, the rule identifiers F-FIX.012, F-TICK.003 and F-FIX.004; the statement of the third names the second as the rule that it follows. Each of the three appends a number of its own to `probe.list`: the probe with the identifier F-FIX.012 the number 12, the probe with F-TICK.003 the number 3 and the probe with F-FIX.004 the number 4. The probe with the identifier F-FIX.012 also sets `probe.value` to 5, creates one probe thing and makes one draw below 1000 (F-TICK.025). A probe in `step_work` raises `probe.value` by 1 in every tick. A probe command of the kind `order` with the stamp 3 and the content 0
- Action: match setup is evaluated for the two setups. In the third match, match setup is evaluated, 3 ticks are computed and the rewind to the tick 0 is carried out. The check of act (e) reads the changed smallest side, so act (c) came before it. position_of_f_fix_012, position_of_f_tick_003 and position_of_f_fix_004 are the positions of the numbers 12, 3 and 4 in `probe.list`, counted from 1. The probe thing receives the identifier 1, so act (f) had set `state.next_identifier` to 1 before act (h). The draw starts from the `random.state` 1234567, so F-SETUP.012 came before act (h). The snapshot of the tick 0 holds `probe.value` 5, so act (i) came after act (h)
- Expected: started_with_changed_smallest_side = 1; computed F3.py
- Expected: started_without_changed_smallest_side = 0; computed F3.py
- Expected: position_of_f_tick_003 = 2; computed F3.py
- Expected: position_of_f_fix_004 = 3; computed F3.py
- Expected: position_of_f_fix_012 = 1; computed F3.py
- Expected: identifier_of_probe_thing = 1; computed F3.py
- Expected: next_identifier_after_setup = 2; computed F3.py
- Expected: number_drawn_in_setup = 350; computed F3.py
- Expected: probe_value_after_3_ticks = 8; computed F3.py
- Expected: probe_value_after_rewind_to_tick_0 = 5; computed F3.py

### Case 15: a rejected setup

- Rules: F-SETUP.003
- Start: the base setup with `player_count` 1. Then, to the same server, the base setup
- Action: match setup is evaluated for the first setup; the test reads the count of matches, of state entries, of snapshots, of events `setup_rejected` that the sender of the two setups has received, and of ticks. Then match setup is evaluated for the second setup
- Expected: matches_started = 0; computed F3.py
- Expected: state_entries = 0; computed F3.py
- Expected: snapshots = 0; computed F3.py
- Expected: setup_rejected_events = 1; computed F3.py
- Expected: ticks_computed = 0; computed F3.py
- Expected: matches_started_by_second_setup = 1; computed F3.py
- Expected: setup_rejected_events_after_second_setup = 1; computed F3.py

### Case 16: the limits of the count of players

- Rules: F-SETUP.004
- Start: six setups on a balanced map (`map_kind` balanced), with all players human and each player in a team of its own: `player_count` 1, 2, 3, 7, 8 and 9, with as many entries of `player_kinds` and with the `teams` 0, 1, 2 and so on up to the count minus 1. A second build, whose test parameter file states `match.player.count_min` as 3: the base setup, with 2 players in 2 teams, which only part (a) of F-SETUP.004 rejects, and the setup of 3 players of the first build
- Action: match setup is evaluated for each setup. The test reads the two limits from the parameter set
- Expected: started_one_below_smallest_count = 0; computed F3.py
- Expected: started_at_smallest_count = 1; computed F3.py
- Expected: started_one_above_smallest_count = 1; computed F3.py
- Expected: started_one_below_largest_count = 1; computed F3.py
- Expected: started_at_largest_count = 1; computed F3.py
- Expected: started_one_above_largest_count = 0; computed F3.py
- Expected: smallest_count = 2; computed F3.py
- Expected: largest_count = 8; computed F3.py
- Expected: started_below_changed_smallest_count = 0; computed F3.py
- Expected: started_at_changed_smallest_count = 1; computed F3.py

### Case 17: the lists of a setup and the team numbers

- Rules: F-SETUP.004
- Start: setups with `player_count` 3 and `map_kind` balanced. First: `player_kinds` human, computer, human and `teams` 2, 0, 1. Then the first setup with 2 entries of `player_kinds`; with 4 entries of `player_kinds`; with the `teams` 2, 0; with the `teams` 2, 0, 1, 1; with the `teams` -1, 0, 1; with the `teams` 0, 0, 1; with the `teams` 2, 2, 1; with the `teams` 3, 0, 1
- Action: match setup is evaluated for each setup
- Expected: started_with_3_players = 1; computed F3.py
- Expected: started_with_2_kinds = 0; computed F3.py
- Expected: started_with_4_kinds = 0; computed F3.py
- Expected: started_with_2_teams_entries = 0; computed F3.py
- Expected: started_with_4_teams_entries = 0; computed F3.py
- Expected: started_with_team_number_below_0 = 0; computed F3.py
- Expected: started_with_team_number_0 = 1; computed F3.py
- Expected: started_with_team_number_count_minus_1 = 1; computed F3.py
- Expected: started_with_team_number_count = 0; computed F3.py

### Case 18: all players in one team

- Rules: F-SETUP.004
- Start: four setups: the base setup with the `teams` 0, 0; a setup of 3 players with `map_kind` balanced and the `teams` 1, 1, 1; with the `teams` 1, 0, 1; with the `teams` 1, 2, 0
- Action: match setup is evaluated for each setup
- Expected: started_with_2_players_of_one_team = 0; computed F3.py
- Expected: started_with_3_players_of_one_team = 0; computed F3.py
- Expected: started_with_teams_of_2_and_1 = 1; computed F3.py
- Expected: started_with_3_teams_of_1 = 1; computed F3.py

### Case 19: the limits of the map, of the map number and of the seed

- Rules: F-SETUP.001, F-SETUP.005
- Start: the base setup with these values, one setup for each. `map_width` 127, 128, 129, 255, 256 and 257 with `map_height` 200. `map_height` 127, 128, 129, 255, 256 and 257 with `map_width` 200 and `map_kind` balanced, whose height the parts (e), (f) and (g) of F-SETUP.005 do not read. `map_number` -1, 0, 1, 9223372036854775806, 9223372036854775807 and 9223372036854775808. `seed` -1, 0, 1, 9223372036854775806, 9223372036854775807 and 9223372036854775808. The number 9223372036854775808 is above the largest whole number, so F-SETUP.001 rejects the setup; no check of act (e) rejects it
- Action: match setup is evaluated for each setup. The test reads the smallest side from the parameter set
- Expected: started_with_width_one_below_smallest = 0; computed F3.py
- Expected: started_with_width_at_smallest = 1; computed F3.py
- Expected: started_with_width_one_above_smallest = 1; computed F3.py
- Expected: started_with_width_one_below_largest = 1; computed F3.py
- Expected: started_with_width_at_largest = 1; computed F3.py
- Expected: started_with_width_one_above_largest = 0; computed F3.py
- Expected: started_with_height_one_below_smallest = 0; computed F3.py
- Expected: started_with_height_at_smallest = 1; computed F3.py
- Expected: started_with_height_one_above_smallest = 1; computed F3.py
- Expected: started_with_height_one_below_largest = 1; computed F3.py
- Expected: started_with_height_at_largest = 1; computed F3.py
- Expected: started_with_height_one_above_largest = 0; computed F3.py
- Expected: started_with_map_number_below_0 = 0; computed F3.py
- Expected: started_with_map_number_0 = 1; computed F3.py
- Expected: started_with_map_number_1 = 1; computed F3.py
- Expected: started_with_map_number_one_below_largest = 1; computed F3.py
- Expected: started_with_largest_map_number = 1; computed F3.py
- Expected: started_with_map_number_above_largest = 0; computed F3.py
- Expected: started_with_seed_below_0 = 0; computed F3.py
- Expected: started_with_seed_0 = 1; computed F3.py
- Expected: started_with_seed_1 = 1; computed F3.py
- Expected: started_with_seed_one_below_largest = 1; computed F3.py
- Expected: started_with_largest_seed = 1; computed F3.py
- Expected: started_with_seed_above_largest = 0; computed F3.py
- Expected: smallest_side = 128; computed F3.py

### Case 20: the players of a match

- Rules: F-SETUP.006, F-SETUP.007, F-SETUP.008
- Start: the base setup with `player_count` 4, `player_kinds` computer, human, human, computer, `teams` 2, 0, 2, 1 and `map_height` 129, an odd number of rows (F-SETUP.005, part (f))
- Action: match setup is evaluated and 100 ticks are computed. The test reads `setup.player_count`, `setup.player_kind` of each player, written as 1 for human, `setup.team` of each player and the count of human players
- Expected: matches_started = 1; computed F3.py
- Expected: player_count = 4; computed F3.py
- Expected: human_mark_of_player_0 = 0; computed F3.py
- Expected: human_mark_of_player_1 = 1; computed F3.py
- Expected: human_mark_of_player_2 = 1; computed F3.py
- Expected: human_mark_of_player_3 = 0; computed F3.py
- Expected: team_of_player_0 = 2; computed F3.py
- Expected: team_of_player_1 = 0; computed F3.py
- Expected: team_of_player_2 = 2; computed F3.py
- Expected: team_of_player_3 = 1; computed F3.py
- Expected: human_players = 2; computed F3.py
- Expected: player_count_after_100_ticks = 4; computed F3.py

### Case 21: teammates, enemies and the cooperation levels

- Rules: F-SETUP.009, F-SETUP.043
- Start: the match of case 20, with the teams 2, 0, 2, 1. No rule of `S5-zone-victory.md` exists in the test build; where the case names a changed level, the test sets that entry of `match.cooperation` before it reads. Four further starts, each from the levels that match setup has set: the level of the player 0 toward the player 2 is `shared_ground`; both levels between the players 0 and 2 are `shared_ground`; the level of the player 2 toward the player 0 is `war`; the level of the player 1 toward the player 3 is `alliance`, and the level of the player 3 toward the player 1 stays `war`
- Action: the test reads, for each player, the count of its teammates and of its enemies, and for the player 0 the player numbers of its teammate and of its enemies in ascending order. It reads the count of the entries of `match.cooperation` of all players with the level `alliance` and with the level `war` after match setup: the players 0 and 2 hold `alliance` toward each other, and each of the other entries is `war`. From each further start it reads the numbers that the line names; a mark of shared ground is 1 if the level in force between the two players is `shared_ground`
- Expected: teammates_of_player_0 = 1; computed F3.py
- Expected: enemies_of_player_0 = 2; computed F3.py
- Expected: teammates_of_player_1 = 0; computed F3.py
- Expected: enemies_of_player_1 = 3; computed F3.py
- Expected: teammates_of_player_2 = 1; computed F3.py
- Expected: enemies_of_player_2 = 2; computed F3.py
- Expected: teammates_of_player_3 = 0; computed F3.py
- Expected: enemies_of_player_3 = 3; computed F3.py
- Expected: teammate_of_player_0 = 2; computed F3.py
- Expected: first_enemy_of_player_0 = 1; computed F3.py
- Expected: second_enemy_of_player_0 = 3; computed F3.py
- Expected: alliance_levels_after_setup = 2; computed F3.py
- Expected: war_levels_after_setup = 10; computed F3.py
- Expected: teammates_of_player_0_with_one_level_raised = 1; computed F3.py
- Expected: shared_ground_mark_of_players_0_and_2_with_one_level_raised = 0; computed F3.py
- Expected: shared_ground_mark_of_players_0_and_2_with_both_levels_raised = 1; computed F3.py
- Expected: teammates_of_player_0_with_one_level_lowered = 0; computed F3.py
- Expected: enemies_of_player_2_with_one_level_lowered = 3; computed F3.py
- Expected: teammates_of_player_1_with_one_level_raised = 0; computed F3.py

### Case 22: the map values of a match

- Rules: F-SETUP.010
- Start: the base setup with `map_kind` balanced, `map_number` 987654321987, `map_width` 130 and `map_height` 250. A second match of the base setup. A third match: the first setup with `seed` 99. The lines map_width, map_height and map_differences_with_other_seed need the rules of `W1-terrain.md` and of `W7-map-generation.md`, which do not exist yet; their test in code is written when these files exist, in a build that holds them
- Action: match setup is evaluated for each setup. The test reads `setup.map_kind`, written as 1 for balanced, and `setup.map_number`, the width and the height of the map of the first match, and the count of cells of the map of the third match whose state entries differ from those of the same cell of the first match
- Expected: started_with_first_setup = 1; computed F3.py
- Expected: balanced_mark = 1; computed F3.py
- Expected: map_number = 987654321987; computed F3.py
- Expected: balanced_mark_of_second_match = 0; computed F3.py
- Expected: map_width = 130; computed F3.py
- Expected: map_height = 250; computed F3.py
- Expected: map_differences_with_other_seed = 0; computed F3.py

### Case 23: the seed and the first draws

- Rules: F-SETUP.011, F-SETUP.012
- Start: the base setup with `seed` 42. A probe in `step_work` makes one draw below 1000 (F-TICK.025) in each of the ticks 1 and 2. A second match: the base setup with `seed` 9223372036854775807
- Action: match setup is evaluated, and 2 ticks are computed in the first match. The test reads `setup.seed` and `random.state` after match setup, the two numbers drawn, and both values after the tick 2
- Expected: seed = 42; computed F3.py
- Expected: random_state_after_setup = 42; computed F3.py
- Expected: first_number_drawn = 741; computed F3.py
- Expected: second_number_drawn = 159; computed F3.py
- Expected: seed_after_2_draws = 42; computed F3.py
- Expected: random_state_after_2_draws = 4354685564936845396; computed F3.py
- Expected: random_state_with_largest_seed = 9223372036854775807; computed F3.py

### Case 24: the speed of a match and its factor

- Rules: F-SETUP.013, F-SETUP.014
- Start: four matches of the base setup with the `match_speed` first, second, third and fourth. A fifth match: the computer setup with `match_speed` third and the `parameter_changes` (`match.speed.third_factor`, 2.25)
- Action: match setup is evaluated for each setup, and the test reads the speed factor of each match. In the third match 50 ticks are computed, and the test reads whether `setup.speed` is third
- Expected: speed_factor_of_first = 1; computed F3.py
- Expected: speed_factor_of_second = 1.5; computed F3.py
- Expected: speed_factor_of_third = 2; computed F3.py
- Expected: speed_factor_of_fourth = 2.5; computed F3.py
- Expected: speed_factor_with_changed_third_factor = 2.25; computed F3.py
- Expected: third_mark_after_50_ticks = 1; computed F3.py

### Case 25: a speed factor that is not above 0

- Rules: F-SETUP.015
- Start: six builds, each with the setup test parameter file and one further value: `match.speed.second_factor` 0; 0.0000000001, whose raw value is 0; 0.0000000002, whose raw value is 1; -0.0000000002, whose raw value is -1; 0.5; and `match.speed.fourth_factor` 0
- Action: the build builds the program six times
- Expected: build_failures_with_factor_0 = 1; computed F3.py
- Expected: build_failures_with_factor_of_raw_0 = 1; computed F3.py
- Expected: build_failures_with_factor_of_raw_1 = 0; computed F3.py
- Expected: build_failures_with_factor_of_raw_minus_1 = 1; computed F3.py
- Expected: build_failures_with_factor_below_1 = 0; computed F3.py
- Expected: build_failures_with_fourth_factor_0 = 1; computed F3.py

### Case 26: the three choices of a match and the stored changed set

- Rules: F-SETUP.042, F-SETUP.017
- Start: the computer setup with `pause_orders` allowed, `recorded_messages` public, `surrendered_player` computer and the `parameter_changes` (`glider.move.speed`, 5), (`gate.close.time`, 4), in this order. A second match of the base setup
- Action: match setup is evaluated for each setup. The test reads `setup.pause_orders`, `setup.recorded_messages` and `setup.surrendered_player`, each written as a mark that is 1 if the value is the name in the name of the line, the count of pairs of `setup.parameter_changes` and the position of each pair, counted from 1
- Expected: started_with_first_setup = 1; computed F3.py
- Expected: pause_orders_allowed_mark = 1; computed F3.py
- Expected: recorded_messages_public_mark = 1; computed F3.py
- Expected: surrendered_player_computer_mark = 1; computed F3.py
- Expected: pairs_stored = 2; computed F3.py
- Expected: position_of_glider_move_speed = 1; computed F3.py
- Expected: position_of_gate_close_time = 2; computed F3.py
- Expected: pause_orders_allowed_mark_of_second_match = 0; computed F3.py
- Expected: recorded_messages_none_mark_of_second_match = 1; computed F3.py
- Expected: surrendered_player_computer_mark_of_second_match = 0; computed F3.py
- Expected: pairs_stored_in_second_match = 0; computed F3.py

### Case 27: a scaled duration of parameters

- Rules: F-SETUP.019
- Start: four matches of the base setup, one for each speed, with the speed factors 1, 1.5, 2 and 2.5. A probe stands in the place of the rules that start timers: from a digging time of 3 s, the value that the test parameter file of this case states for `excavation.soil.prism_time`; from `unit.forge.soldier_time`, 10 s; from a duration of 1 s; from `forest.growth.harvest_time`, 30 minutes; from the product of the digging time of 3 s and `unit.merge.field_time_factor`, 2; from a duration of 0.22 s; from the sum of two scaled durations of 0.1 s each; and from the sum of a scaled duration of 0.1 s and a duration of 0.1 s that is no scaled duration
- Action: the probe converts each duration by part (a) of F-SETUP.019. 3 s are 60 ticks; divided by 1.5 they are 40, by 2 they are 30, by 2.5 they are 24. 10 s divided by 1.5 are 6.66... s, which is 133.33... ticks and is rounded up to 134. 1 s divided by 1.5 is 13.33... ticks, rounded up to 14. 30 minutes divided by 2.5 are 720 s. 6 s divided by 2 are 3 s. 0.22 s divided by 1.5 are 2.93... ticks, rounded up to 3; a program that converts 0.22 s to 5 ticks first and then divides gives 4. The sum 0.2 s divided by 1.5 is 2.66... ticks, rounded up to 3 (part (c)). In the mixed sum the scaled term gives 1.33... ticks, rounded up to 2, the other term gives 2 ticks, and the sum is 4
- Expected: dig_ticks_at_first = 60; computed F3.py
- Expected: dig_ticks_at_second = 40; computed F3.py
- Expected: dig_ticks_at_third = 30; computed F3.py
- Expected: dig_ticks_at_fourth = 24; computed F3.py
- Expected: forge_ticks_at_first = 200; computed F3.py
- Expected: forge_ticks_at_second = 134; computed F3.py
- Expected: forge_ticks_at_third = 100; computed F3.py
- Expected: forge_ticks_at_fourth = 80; computed F3.py
- Expected: ticks_of_1_second_at_second = 14; computed F3.py
- Expected: ticks_of_harvest_time_at_fourth = 14400; computed F3.py
- Expected: ticks_of_product_at_third = 60; computed F3.py
- Expected: ticks_of_22_hundredths_at_second = 3; computed F3.py
- Expected: ticks_of_sum_of_scaled_durations_at_second = 3; computed F3.py
- Expected: ticks_of_mixed_sum_at_second = 4; computed F3.py

### Case 28: a scaled duration that a rule computed

- Rules: F-SETUP.019
- Start: four matches of the base setup, one for each speed. A probe holds a computed scaled duration, the fixed-point number with the raw value 1417339208, which is 0.33 s after the default rounding
- Action: the probe divides the number by the number of the speed factor (F-FIX.006) and converts the quotient by part (b) of F-TICK.003. At the speed second the quotient has the raw value 944892805
- Expected: raw_of_duration = 1417339208; computed F3.py
- Expected: ticks_at_first = 7; computed F3.py
- Expected: ticks_at_second = 4; computed F3.py
- Expected: ticks_at_third = 3; computed F3.py
- Expected: ticks_at_fourth = 3; computed F3.py
- Expected: raw_of_quotient_at_second = 944892805; computed F3.py

### Case 29: the durations and the rates that the speed scales

- Rules: F-SETUP.018, F-SETUP.020, F-SETUP.022
- Start: two matches of the base setup, with the `match_speed` first and fourth, in a build that holds the rules that start a timer from each of the entries below or form an amount per tick from it. The rule file whose rule cites an entry stands in brackets after the entry or after the group of entries; the file names are those of `PLAN.md` Part 5.5. `F2-state-snapshots.md` and this file exist. None of the other rule files that this line names exists yet, and the test in code of a line is written when the rule file of its entry exists. The test parameter file gives each entry that has no value in `params.toml` a value, and each duration is at least 2 ticks at the speed first. The 20 entries that the parts (a), (c) to (h) and (l) to (n) of F-SETUP.018 name as a scaled duration: `excavation.soil.prism_time`, `excavation.stone.prism_time`, `excavation.ore.prism_time` and `excavation.crystal.prism_time` (`X1-digging-tunnels.md`); `worker.production.time`, `soldier.melee.production_time`, `soldier.ranged.production_time`, `soldier.magic.production_time` and `unit.forge.soldier_time` (`P1-production-combining.md`); `spy.production.time` (`Y1-spies-detection.md`); `research.item.time` (`P2-research.md`); `glider.build.time` (`G1-gliders-anti-air.md`); `forest.growth.harvest_time` (`E3-forestry.md`); `farm.permaculture.timber_interval` (`E2-farming.md`); `match.elimination.countdown_time` (`S5-zone-victory.md`); `water.mud.drying_time` (`W3-channels.md`); `trade.offer.time`, `trade.broken_deal.price_time`, `trade.embargo.right_time` and `trade.embargo.lock_time` (`E5-market.md`). The 3 entries that part (a) of F-SETUP.020 names as a scaled rate: `farm.standard.fertility_change_percent`, `farm.intensive.fertility_change_percent` and `farm.permaculture.fertility_change_percent` (`E2-farming.md`). `farm.standard.yield_max`, which part (b) of F-SETUP.020 names, has no unit yet and no line in this case. The 3 timers that the parts (i) and (j) of F-SETUP.018 name, each formed with one of 3 further entries: the merging in the field of a unit of 6 soldiers, which is 6 times `unit.forge.soldier_time`, 10 s, times `unit.merge.field_time_factor`, 2, which gives 120 s; the splitting of that unit, which is the 120 s divided by `unit.split.merge_time_divisor`, 4, which gives 30 s (both `U6-intelligence-field-merging.md`); and the repairing, by one worker, of a wall whose breach took 10 s, which is the 10 s times `structure.wall.repair_time_factor`, 2, which gives 20 s (`S4-structure-damage.md`). 15 entries that F-SETUP.018 and F-SETUP.020 do not name: `gate.close.time` (`S6-gates-attack-alert.md`); `match.pause.time_max` (this file, F-SETUP.029, which forms the pause time in nanoseconds); `rewind.player.allowance_time` and `rewind.use.cost_rate` (`T1-crystals-rewind.md`); `worker.job.retry_interval` (`U3-workers-unit-behaviour.md`); `snapshot.save.interval` (`F2-state-snapshots.md`); `spy.conversion.unit_time` (`Y3-conversion.md`); `glider.launch.time` (`G1-gliders-anti-air.md`); `soldier.hit.interval`, `soldier.strike.time` and `soldier.base.damage_rate` (`U4-combat.md`); `unit.flood.grace_time` (`W5-flooding-sluices-pumps.md`); `time_worm.portal.open_time` (`T2-time-worms.md`); `unit.move.speed` (`U2-movement.md`); `unit.heal.time_percent` (`U8-mutants-healing.md`)
- Action: in each of the two matches, the rule of the named rule file starts its timer from the entry, or with the entry, or forms its amount per tick. The scaled mark of an entry or of a timer is 1 if the count of ticks of the timer at the speed fourth is below the count at the speed first, or if the amount per tick at the speed fourth is farther from 0 than at the speed first; it is 0 if the two matches give the same number. For `match.pause.time_max` the number is the pause time in nanoseconds. scaled_durations and scaled_rates are the counts of the durations and of the rates among the 41 lines whose mark is 1.
- Expected: scaled_mark_of_excavation_soil_prism_time = 1; computed F3.py
- Expected: scaled_mark_of_excavation_stone_prism_time = 1; computed F3.py
- Expected: scaled_mark_of_excavation_ore_prism_time = 1; computed F3.py
- Expected: scaled_mark_of_excavation_crystal_prism_time = 1; computed F3.py
- Expected: scaled_mark_of_worker_production_time = 1; computed F3.py
- Expected: scaled_mark_of_soldier_melee_production_time = 1; computed F3.py
- Expected: scaled_mark_of_soldier_ranged_production_time = 1; computed F3.py
- Expected: scaled_mark_of_soldier_magic_production_time = 1; computed F3.py
- Expected: scaled_mark_of_spy_production_time = 1; computed F3.py
- Expected: scaled_mark_of_unit_forge_soldier_time = 1; computed F3.py
- Expected: scaled_mark_of_research_item_time = 1; computed F3.py
- Expected: scaled_mark_of_glider_build_time = 1; computed F3.py
- Expected: scaled_mark_of_forest_growth_harvest_time = 1; computed F3.py
- Expected: scaled_mark_of_farm_permaculture_timber_interval = 1; computed F3.py
- Expected: scaled_mark_of_match_elimination_countdown_time = 1; computed F3.py
- Expected: scaled_mark_of_water_mud_drying_time = 1; computed F3.py
- Expected: scaled_mark_of_trade_offer_time = 1; computed F3.py
- Expected: scaled_mark_of_trade_broken_deal_price_time = 1; computed F3.py
- Expected: scaled_mark_of_trade_embargo_right_time = 1; computed F3.py
- Expected: scaled_mark_of_trade_embargo_lock_time = 1; computed F3.py
- Expected: scaled_mark_of_farm_standard_fertility_change_percent = 1; computed F3.py
- Expected: scaled_mark_of_farm_intensive_fertility_change_percent = 1; computed F3.py
- Expected: scaled_mark_of_farm_permaculture_fertility_change_percent = 1; computed F3.py
- Expected: scaled_mark_of_field_merge_timer = 1; computed F3.py
- Expected: scaled_mark_of_split_timer = 1; computed F3.py
- Expected: scaled_mark_of_wall_repair_timer = 1; computed F3.py
- Expected: scaled_mark_of_gate_close_time = 0; computed F3.py
- Expected: scaled_mark_of_match_pause_time_max = 0; computed F3.py
- Expected: scaled_mark_of_rewind_player_allowance_time = 0; computed F3.py
- Expected: scaled_mark_of_worker_job_retry_interval = 0; computed F3.py
- Expected: scaled_mark_of_snapshot_save_interval = 0; computed F3.py
- Expected: scaled_mark_of_spy_conversion_unit_time = 0; computed F3.py
- Expected: scaled_mark_of_glider_launch_time = 0; computed F3.py
- Expected: scaled_mark_of_soldier_hit_interval = 0; computed F3.py
- Expected: scaled_mark_of_soldier_strike_time = 0; computed F3.py
- Expected: scaled_mark_of_unit_flood_grace_time = 0; computed F3.py
- Expected: scaled_mark_of_time_worm_portal_open_time = 0; computed F3.py
- Expected: scaled_mark_of_unit_move_speed = 0; computed F3.py
- Expected: scaled_mark_of_rewind_use_cost_rate = 0; computed F3.py
- Expected: scaled_mark_of_soldier_base_damage_rate = 0; computed F3.py
- Expected: scaled_mark_of_unit_heal_time_percent = 0; computed F3.py
- Expected: scaled_durations = 23; computed F3.py
- Expected: scaled_rates = 3; computed F3.py

### Case 30: a scaled rate

- Rules: F-SETUP.020, F-SETUP.021
- Start: four matches of the base setup, one for each speed. A probe stands in the place of the rule of the fertility change: `farm.standard.fertility_change_percent` is -1 percent per minute and `farm.permaculture.fertility_change_percent` is 2 percent per minute. A second probe holds a computed scaled rate, the fixed-point number with the raw value 30064771, which is 0.007 per second after the default rounding. A third probe forms a rate from a scaled duration of 10 s that is formed from parameters alone: 1 divided by the duration
- Action: the first probe forms the exact rate per second from the decimal texts, multiplies it exactly by the speed factor and converts the product to an amount per tick by part (a) of F-TICK.004, and at the speed second also to an amount per update tick by F-TICK.028 with the update interval of 4 ticks. The second probe multiplies its number by the number of the speed factor 2.5 (F-FIX.005) and converts the product by part (b) of F-TICK.004. At the speed second the third probe divides 10 s exactly by 1.5, forms the rate 1 divided by that exact quotient, which is 0.15 per second, and converts it by part (a) of F-TICK.004; a program that forms the rate from the 134 ticks of the duration gives the raw value 32051995
- Expected: raw_of_standard_change_per_tick_at_first = -35791; computed F3.py
- Expected: raw_of_standard_change_per_tick_at_second = -53687; computed F3.py
- Expected: raw_of_standard_change_per_tick_at_third = -71583; computed F3.py
- Expected: raw_of_standard_change_per_tick_at_fourth = -89478; computed F3.py
- Expected: raw_of_permaculture_change_per_tick_at_fourth = 178957; computed F3.py
- Expected: raw_of_standard_change_per_update_at_second = -214748; computed F3.py
- Expected: raw_of_computed_rate = 30064771; computed F3.py
- Expected: raw_of_computed_rate_per_tick_at_fourth = 3758096; computed F3.py
- Expected: raw_of_rate_from_scaled_duration_per_tick_at_second = 32212255; computed F3.py

### Case 31: what the speed does not scale

- Rules: F-SETUP.022
- Start: two matches of the base setup, with the `match_speed` first and fourth, in a build that holds the rules of `S6-gates-attack-alert.md`, `U4-combat.md`, `T1-crystals-rewind.md`, `U2-movement.md` and `U8-mutants-healing.md` that cite the entries of this case. None of these rule files exists yet; the test in code of each line is written when the rule file of its entry exists. The test parameter file states `worker.production.time` as 20 s
- Action: in each match, the rules of these files convert `gate.close.time` (3 s), `soldier.hit.interval` (1 s), `soldier.strike.time` (0.5 s) and the healing time of a worker to ticks, and `rewind.use.cost_rate` (1 time crystal per second) and `unit.move.speed` (2 cells per second) to an amount for each tick. The healing time of a worker is `unit.heal.time_percent`, 90 percent, of 20 s: 18 s, which are 360 ticks at every speed
- Expected: close_ticks_at_first = 60; computed F3.py
- Expected: raw_of_crystals_per_tick_at_first = 214748365; computed F3.py
- Expected: raw_of_cells_per_tick_at_first = 429496730; computed F3.py
- Expected: hit_ticks_at_first = 20; computed F3.py
- Expected: strike_ticks_at_first = 10; computed F3.py
- Expected: heal_ticks_at_first = 360; computed F3.py
- Expected: close_ticks_at_fourth = 60; computed F3.py
- Expected: raw_of_crystals_per_tick_at_fourth = 214748365; computed F3.py
- Expected: raw_of_cells_per_tick_at_fourth = 429496730; computed F3.py
- Expected: hit_ticks_at_fourth = 20; computed F3.py
- Expected: strike_ticks_at_fourth = 10; computed F3.py
- Expected: heal_ticks_at_fourth = 360; computed F3.py

### Case 32: surrender

- Rules: F-SETUP.023
- Start: the pause match with two human players. Three commands `surrender`: stamp 4, player 1, arrival number 0; stamp 9, player 1, arrival number 1; stamp 12, player 0, arrival number 0. Two probe commands of the kind `order` of the player 0: the first has the stamp 14, the arrival number 1 and the content 11, and the server receives it before the first tick; the second has the stamp 12, the arrival number 2 and the content 3, and the server receives it after the first rewind has ended, when `sim.tick` is 11. No rule of `S5-zone-victory.md` exists in the test build
- Action: 14 ticks are computed; the test reads the values of the tick 14 after `step_snapshot` of that tick and before the reading of F-SNAP.009. That reading carries out the rewind to the tick 11: it restores the snapshot of the tick 10, which holds `match.surrendered` true for the player 1 and false for the player 0, replays the tick 11 and removes the commands with the stamps 12 and 14 from `command.stored`. The server then receives the second command `order`, 1 tick is computed, and the rewind to the tick 3 is carried out: it restores the snapshot of the tick 0, which holds false for both players, and replays the ticks 1 to 3
- Expected: surrendered_mark_of_player_1_after_tick_3 = 0; computed F3.py
- Expected: surrendered_mark_of_player_1_after_tick_4 = 1; computed F3.py
- Expected: surrendered_mark_of_player_0_after_tick_4 = 0; computed F3.py
- Expected: surrendered_mark_of_player_1_after_tick_9 = 1; computed F3.py
- Expected: surrenders_rejected_after_tick_9 = 1; computed F3.py
- Expected: surrendered_mark_of_player_0_after_tick_14 = 1; computed F3.py
- Expected: surrendered_mark_of_player_0_after_rewind_to_tick_11 = 0; computed F3.py
- Expected: surrendered_mark_of_player_1_after_rewind_to_tick_11 = 1; computed F3.py
- Expected: surrendered_mark_of_player_1_after_rewind_to_tick_3 = 0; computed F3.py

### Case 33: a pause

- Rules: F-SETUP.025, F-SETUP.026, F-SETUP.027, F-SETUP.028
- Start: the pause match with 3 players of the kinds human, computer, human and the teams 0, 1, 2. One command `pause`: stamp 5, player 2, arrival number 0
- Action: 6 ticks are computed, and the test makes the reading of F-SETUP.028 after each. In `step_commands` of the tick 5 the command sets `match.pause_ordered` to true and `match.pause_player` to 2 and raises `match.pauses_used` of the player 2; in `step_control` of the tick 5 `match.paused` becomes true and `match.pause_ordered` false. Between the reading after the tick 5 and the end of the pause the test reads the count of ticks computed, `sim.tick` and `match.clock`. In `step_control` of the tick 6 `match.paused` becomes false
- Expected: paused_after_tick_4 = 0; computed F3.py
- Expected: waits_after_tick_4 = 0; computed F3.py
- Expected: pause_ordered_after_tick_5 = 0; computed F3.py
- Expected: paused_after_tick_5 = 1; computed F3.py
- Expected: pauses_used_of_player_2 = 1; computed F3.py
- Expected: pauses_used_of_player_0 = 0; computed F3.py
- Expected: pauses_used_of_player_1 = 0; computed F3.py
- Expected: waits_after_tick_5 = 1; computed F3.py
- Expected: ticks_computed_in_the_pause = 0; computed F3.py
- Expected: sim_tick_in_the_pause = 5; computed F3.py
- Expected: match_clock_in_the_pause = 5; computed F3.py
- Expected: paused_after_tick_6 = 0; computed F3.py
- Expected: waits_after_tick_6 = 0; computed F3.py
- Expected: pauses_used_of_player_2_after_tick_6 = 1; computed F3.py

### Case 34: the limit of the pauses of a player

- Rules: F-SETUP.024, F-SETUP.026
- Start: the pause match with two human players, four times. `match.pauses_used` of the player 1 starts at 2, at 3 and at 4, and one command `pause` of the player 1 has the stamp 1. In the fourth match `match.pauses_used` of the player 1 starts at 3, and one command `pause` of the player 0 has the stamp 1
- Action: 1 tick is computed in each match. The test reads `match.paused` and `match.pauses_used` of the player who gave the command, and the limit from the parameter set
- Expected: paused_one_below_limit = 1; computed F3.py
- Expected: pauses_used_one_below_limit = 3; computed F3.py
- Expected: paused_at_limit = 0; computed F3.py
- Expected: pauses_used_at_limit = 3; computed F3.py
- Expected: paused_one_above_limit = 0; computed F3.py
- Expected: pauses_used_one_above_limit = 4; computed F3.py
- Expected: paused_by_player_0_with_player_1_at_limit = 1; computed F3.py
- Expected: pauses_used_of_player_0 = 1; computed F3.py
- Expected: pause_limit = 3; computed F3.py

### Case 35: the count of human players

- Rules: F-SETUP.024, F-SETUP.026, F-SETUP.029
- Start: four pause matches, each with commands `pause` of one player with the stamps 1, 3, 5 and so on and the arrival numbers 0, 1, 2 and so on. First: two computer players; 1 command of the player 0. Second: the kinds computer, human; 5 commands of the player 1. Third: the kinds computer, human; 1 command of the player 0. Fourth: the kinds human, human, computer and the teams 0, 1, 0; 5 commands of the player 2
- Action: 2 ticks are computed for each command, and the test makes the reading of F-SETUP.028 after each tick
- Expected: waits_with_no_human = 0; computed F3.py
- Expected: pauses_rejected_with_no_human = 1; computed F3.py
- Expected: waits_with_one_human = 5; computed F3.py
- Expected: pauses_used_with_one_human = 0; computed F3.py
- Expected: pauses_rejected_with_one_human = 0; computed F3.py
- Expected: waits_of_computer_player_with_one_human = 1; computed F3.py
- Expected: waits_of_computer_player_with_two_humans = 3; computed F3.py
- Expected: pauses_used_of_computer_player_with_two_humans = 3; computed F3.py
- Expected: pauses_rejected_with_two_humans = 2; computed F3.py

### Case 36: pauses close together, and a pause that is queued in the tick of another

- Rules: F-SETUP.024, F-SETUP.025, F-SETUP.026, F-SETUP.027, F-SETUP.049
- Start: the pause match with 3 human players and the teams 0, 1, 2. Four commands `pause`: stamp 7, player 0, arrival number 0; stamp 7, player 2, arrival number 0; stamp 8, player 1, arrival number 0; stamp 9, player 1, arrival number 1. A second pause match with the kinds human, computer and two commands `pause` with the stamp 1 and the arrival number 0, one of each player
- Action: 9 ticks are computed, and the test makes the reading of F-SETUP.028 after each. In the tick 7 the order of F-TICK.008 applies the command of the player 2 before the command of the player 0, so the command of the player 2 orders the pause and the command of the player 0 queues a pause. At the reading after the tick 7 the pause of the player 2 starts and ends, and the queued pause of the player 0 starts and ends, because the server is started without clients (F-SETUP.036). In the tick 8 and in the tick 9 `match.pause_ordered` is false when the command of the player 1 is applied, and each command orders a pause, also where `match.paused` is still true. In the second match the tick 1 is computed: the command of the player 1 is applied first, and part (d) of F-SETUP.024 rejects the command of the player 0
- Expected: player_of_first_command_of_tick_7 = 2; computed F3.py
- Expected: paused_after_tick_7 = 1; computed F3.py
- Expected: pause_player_after_tick_7 = 2; computed F3.py
- Expected: queue_entries_after_tick_7 = 1; computed F3.py
- Expected: pauses_used_of_player_0_after_tick_7 = 1; computed F3.py
- Expected: pauses_used_of_player_2_after_tick_7 = 1; computed F3.py
- Expected: pauses_started_after_tick_7 = 2; computed F3.py
- Expected: pause_player_of_second_pause = 0; computed F3.py
- Expected: queue_entries_after_the_pauses_of_tick_7 = 0; computed F3.py
- Expected: paused_after_tick_8 = 1; computed F3.py
- Expected: pauses_used_of_player_1_after_tick_8 = 1; computed F3.py
- Expected: paused_after_tick_9 = 1; computed F3.py
- Expected: pauses_used_of_player_1_after_tick_9 = 2; computed F3.py
- Expected: pauses_rejected = 0; computed F3.py
- Expected: waits = 3; computed F3.py
- Expected: pauses_rejected_with_one_human = 1; computed F3.py
- Expected: queue_entries_with_one_human = 0; computed F3.py

### Case 37: the time of a pause

- Rules: F-SETUP.029
- Start: the pause match with two human players and a server that is started with clients; a client sends a `pause` that receives the stamp 5. The test clock. `match.pause.time_max` is 60 s. A second match with the kinds human, computer. A third match: `match.pause.time_max` is 0.0000000015 s in the test parameter file of the build, which is 1.5 nanoseconds. A fourth match: `match.pause.time_max` is 10000000000 s in the test parameter file of the build, which is more nanoseconds than the largest whole number. A fifth match: `match.pause.time_max` is 0 s in the test parameter file of the build
- Action: 5 ticks are computed, and the match is paused. The test sets the test clock to 59999999999, to 60000000000 and to 60000000001 nanoseconds, each in a match of its own, and reads whether the pause has ended. In the second match it sets the clock to 600000000000 nanoseconds. In the third match it sets the clock to 1 and to 2 nanoseconds. In the fourth match it reads the pause time. In the fifth match the test clock stays at 0, and the test reads whether the pause has ended at its start, the reading of F-SETUP.028. When a pause has ended, the test reads `match.paused` before the next tick and after it
- Expected: pause_time_in_nanoseconds = 60000000000; computed F3.py
- Expected: ended_one_nanosecond_below_pause_time = 0; computed F3.py
- Expected: ended_at_pause_time = 1; computed F3.py
- Expected: ended_one_nanosecond_above_pause_time = 1; computed F3.py
- Expected: ended_with_one_human_at_ten_times_pause_time = 0; computed F3.py
- Expected: pause_time_in_nanoseconds_with_short_pause_time = 2; computed F3.py
- Expected: ended_at_1_nanosecond_with_short_pause_time = 0; computed F3.py
- Expected: ended_at_2_nanoseconds_with_short_pause_time = 1; computed F3.py
- Expected: pause_time_in_nanoseconds_with_long_pause_time = 9223372036854775807; computed F3.py
- Expected: ended_at_the_reading_with_pause_time_0 = 1; computed F3.py
- Expected: paused_at_the_end_of_the_pause = 1; computed F3.py
- Expected: paused_after_the_next_tick = 0; computed F3.py

### Case 38: the request to resume, and the agreement to end a pause

- Rules: F-SETUP.029, F-SETUP.032, F-SETUP.033, F-SETUP.037
- Start: the pause match with two human players and a server that is started with clients; the client of the player 0 sends a `pause` that receives the stamp 5, so that the player 0 is the pause player. Three matches: in the first the client of the player 0 sends `resume` during the pause, in the second the client of the player 1. The third match has the kinds human, computer, and the client of the player 0 sends `resume`. A fourth match is not paused, and the client of the player 0 sends `resume` after the reading of F-SETUP.028 that follows the tick 3. In a fifth match the `resume` of the client of the player 1 reaches the server while the tick 5 is computed, the tick in which the command `pause` is applied. In a sixth match the client of the player 1 sends, during the pause, a `resume` that carries one argument, the whole number 1. In a seventh match the `resume` of the client of the player 1 reaches the server after `step_snapshot` of the tick 5 has ended and before the reading of F-SETUP.028 that follows the tick 5; no rewind is pending and no command waits. Six matches with 3 human players and the teams 0, 1, 2, in each of which the player 0 is the pause player. Eighth match: the client of the player 1 sends `resume` twice, then the client of the player 2 once. Ninth: the connection of the player 2 has ended before the pause, and the client of the player 1 sends `resume`. Tenth: the client of the player 1 sends `resume`, and then the connection of the player 2 ends. Eleventh: `match.surrendered` of the player 2 is true, and the client of the player 2 sends `resume`. Twelfth: the connections of the players 1 and 2 have ended before the pause. Two matches in which a computer player is the pause player. Thirteenth: the kinds human, computer; the player 1 is the pause player, and the client of the player 0 sends `resume`. Fourteenth: the kinds human, human, computer and the teams 0, 1, 2; the player 2 is the pause player, and the clients of the players 0 and 1 send `resume` in this order
- Action: 5 ticks are computed in each of the first three matches, the test clock stays at 0, and the server handles the `resume`; the test reads whether the pause has ended and, in the first match, `match.paused` directly after the handling. In the second match the player 1 is the one waiting player of the pause, so its `resume` is an agreement that ends the pause, and each of the 2 views receives the event `pause_agreed`. In the fourth match the test reads the count of ticks that the handling made the server compute, and the state differences. In the fifth match the server handles the waiting `resume` directly after the reading of F-SETUP.028 that follows the tick 5 and that finds `match.paused` true, so the pause ends. In the sixth match F-SETUP.037 rejects the request, and the pause lasts. In the seventh match the `resume` waits as in the fifth match (F-SETUP.032): the server handles it directly after the reading that finds `match.paused` true, so the pause ends. A program that handles this `resume` at the moment at which it reaches the server finds no pause, and the pause then lasts. In the eighth match the test reads whether the pause has ended after the first `resume`, the events `pause_agreed` after the first and after the second `resume` of the player 1, and whether the pause has ended after the `resume` of the player 2. In the ninth match the player 1 is the one waiting player. In the tenth match the end of the connection leaves the player 1 as the one waiting player, and it has agreed. In the eleventh match the player 2 is no waiting player. In the twelfth match the pause has no waiting player; the test clock stays at 0, and the pause lasts. In the thirteenth match part (a) of F-SETUP.033 ends the pause. In the fourteenth match both human players are waiting players, and the test reads whether the pause has ended after each `resume`
- Expected: ended_by_resume_of_player_0 = 1; computed F3.py
- Expected: ended_by_resume_of_player_1 = 1; computed F3.py
- Expected: agreed_events_of_resume_of_player_1 = 2; computed F3.py
- Expected: ended_by_resume_with_one_human = 1; computed F3.py
- Expected: paused_directly_after_resume = 1; computed F3.py
- Expected: ticks_computed_by_resume_outside_a_pause = 0; computed F3.py
- Expected: state_differences_by_resume_outside_a_pause = 0; computed F3.py
- Expected: ended_by_resume_sent_during_the_tick_of_the_pause = 1; computed F3.py
- Expected: ended_by_resume_with_an_argument = 0; computed F3.py
- Expected: ended_by_first_of_two_agreements = 0; computed F3.py
- Expected: agreed_events_of_first_agreement = 3; computed F3.py
- Expected: agreed_events_after_second_resume_of_the_same_player = 3; computed F3.py
- Expected: ended_by_second_of_two_agreements = 1; computed F3.py
- Expected: ended_by_agreement_of_the_one_connected_player = 1; computed F3.py
- Expected: ended_when_the_player_that_has_not_agreed_disconnects = 1; computed F3.py
- Expected: ended_by_resume_of_surrendered_player = 0; computed F3.py
- Expected: agreed_events_of_surrendered_player = 0; computed F3.py
- Expected: ended_with_no_waiting_player = 0; computed F3.py
- Expected: ended_by_resume_of_the_one_human_in_a_pause_of_a_computer_player = 1; computed F3.py
- Expected: ended_by_first_agreement_in_a_pause_of_a_computer_player = 0; computed F3.py
- Expected: ended_by_second_agreement_in_a_pause_of_a_computer_player = 1; computed F3.py
- Expected: ended_by_resume_sent_after_the_tick_of_the_pause_and_before_the_reading = 1; computed F3.py

### Case 39: commands during a pause

- Rules: F-SETUP.030
- Start: the pause match with two human players and a server that is started with clients. The client of the player 1 sends a `pause` that receives the stamp 5 and the arrival number 0. During the pause, in this order: the client of the player 0 sends a probe command of the kind `add`; a probe command of the kind `add` of a match recording reaches the server with the stamp 9, the player 0 and the arrival number 5; the client of the player 1 sends `resume`. After the tick 6 the client of the player 0 sends a probe command of the kind `add`. A second match with `pause_orders` allowed: the client of the player 1 sends a `pause` that receives the stamp 5 and the arrival number 0; during the pause the client of the player 0 sends a probe command of the kind `add`, and then the client of the player 1 sends `resume`; no rewind is pending
- Action: the test reads the count of stored commands before the pause, after the first command of the pause and after the command of the match recording, and the arrival counts of both players. After the tick 6 the command of the player 0 is received and receives the stamp 7. In the second match the command of the player 0 waits during the pause and is stored in no list; after the pause the server takes it as F-TICK.034 states, and it receives the stamp 6, the first tick after the pause
- Expected: commands_stored_before_the_pause = 1; computed F3.py
- Expected: commands_stored_in_the_pause = 1; computed F3.py
- Expected: arrival_count_of_player_0_in_the_pause = 0; computed F3.py
- Expected: arrival_count_of_player_1_in_the_pause = 1; computed F3.py
- Expected: commands_stored_with_recorded_command = 2; computed F3.py
- Expected: commands_stored_after_the_pause = 3; computed F3.py
- Expected: arrival_count_of_player_0_after_the_pause = 1; computed F3.py
- Expected: stamp_of_command_after_the_pause = 7; computed F3.py
- Expected: commands_stored_in_the_pause_with_orders_allowed = 1; computed F3.py
- Expected: commands_waiting_in_the_pause_with_orders_allowed = 1; computed F3.py
- Expected: commands_stored_after_the_pause_with_orders_allowed = 2; computed F3.py
- Expected: stamp_of_command_of_the_pause_with_orders_allowed = 6; computed F3.py
- Expected: arrival_count_of_player_0_after_the_pause_with_orders_allowed = 1; computed F3.py

### Case 40: a pause and a rewind in one tick

- Rules: F-SETUP.027, F-SETUP.028
- Start: the pause match with two human players. Commands of a match recording: a `pause` with the stamp 12, the player 0 and the arrival number 0; a `pause` with the stamp 27, the player 1 and the arrival number 0; a probe command of the kind `order` with the stamp 27, the player 0, the arrival number 1 and the content 17
- Action: 27 ticks are computed with the reading of F-SETUP.028 after each. After the tick 27 the reading of the pause comes first: it finds `match.paused` true while `sim.tick` is 27, and the pause starts and ends (F-SETUP.036). Then the reading of F-SNAP.009 carries out the rewind to the tick 17: it restores the snapshot of the tick 10 and replays 7 ticks, and the replay leaves out every change of `match.pause_ordered`, `match.paused`, `match.pause_player`, `match.pause_queue`, `match.pauses_used` and `match.clock`. `match.paused` is still true after the rewind, and the server makes no reading of it before the next tick: waits_between_rewind_and_next_tick is the count of readings that found a pause between the end of the rewind and the end of the next tick. 1 more tick is computed, and the reading after it finds `match.paused` false. waits is the count of all readings of the match that found a pause
- Expected: waits_before_tick_27 = 1; computed F3.py
- Expected: paused_after_tick_27 = 1; computed F3.py
- Expected: sim_tick_at_the_reading_of_the_pause = 27; computed F3.py
- Expected: waits_after_tick_27 = 1; computed F3.py
- Expected: sim_tick_after_rewind = 17; computed F3.py
- Expected: paused_after_rewind = 1; computed F3.py
- Expected: pause_ordered_after_rewind = 0; computed F3.py
- Expected: pauses_used_of_player_0_after_rewind = 1; computed F3.py
- Expected: pauses_used_of_player_1_after_rewind = 1; computed F3.py
- Expected: match_clock_after_rewind = 27; computed F3.py
- Expected: replayed_ticks = 7; computed F3.py
- Expected: waits_between_rewind_and_next_tick = 0; computed F3.py
- Expected: sim_tick_after_next_tick = 18; computed F3.py
- Expected: paused_after_next_tick = 0; computed F3.py
- Expected: waits_after_next_tick = 0; computed F3.py
- Expected: pauses_used_of_player_1_after_next_tick = 1; computed F3.py
- Expected: waits = 2; computed F3.py

### Case 41: a server that is started without clients

- Rules: F-SETUP.036
- Start: the pause match with two human players and a server that is started without clients. One command `pause` of a match recording: stamp 5, player 1, arrival number 0. The test clock stays at 0
- Action: 12 ticks are computed. The test reads the count of nanoseconds of the test clock for which the server waited
- Expected: ticks_computed = 12; computed F3.py
- Expected: nanoseconds_waited = 0; computed F3.py
- Expected: pauses_used_of_player_1 = 1; computed F3.py
- Expected: paused_after_tick_5 = 1; computed F3.py
- Expected: paused_after_tick_6 = 0; computed F3.py

### Case 42: the match clock

- Rules: F-SETUP.031
- Start: the pause match with two human players and a server that is started with clients. A `pause` of the player 0 receives the stamp 12. A probe command of the kind `order` with the stamp 27 and the content 17
- Action: 12 ticks are computed, and the match is paused; the test reads `match.clock` during the pause. The client of the player 1 sends `resume`. 15 more ticks are computed, the rewind to the tick 17 is carried out, and 3 more ticks are computed. The match clock in seconds is 30 / 20, and the game time is 20 / 20
- Expected: match_clock_after_tick_12 = 12; computed F3.py
- Expected: match_clock_in_the_pause = 12; computed F3.py
- Expected: match_clock_after_tick_27 = 27; computed F3.py
- Expected: match_clock_after_rewind = 27; computed F3.py
- Expected: sim_tick_after_rewind = 17; computed F3.py
- Expected: match_clock_after_3_more_ticks = 30; computed F3.py
- Expected: sim_tick_after_3_more_ticks = 20; computed F3.py
- Expected: match_clock_in_seconds = 1.5; computed F3.py
- Expected: game_time_in_seconds = 1; computed F3.py

### Case 43: a direct request

- Rules: F-SETUP.032
- Start: a match of the base setup. After the reading of F-SETUP.028 that follows the tick 3, the client of the player 0 sends a `message` with the recipients all. While the tick 4 is computed, the client of the player 1 sends a `message` with the recipients all. While the tick 6 is computed, the client of the player 1 sends a further `message` with the recipients all. After `step_snapshot` of the tick 6 has ended and before the reading of F-SETUP.028 that follows the tick 6, the client of the player 0 sends a further `message` with the recipients all; no rewind is pending and no command waits
- Action: the server handles the first request at the moment at which it reaches the server; the test reads the stored commands, the arrival counts, the state differences and the events. The server handles the second request directly after the reading of F-SETUP.028 that follows the tick 4; the test reads its events and the state differences that the tick 4 has against the same tick of a match without the request. The ticks 5 and 6 are computed. Both requests of the tick 6 wait, and the server handles them directly after the reading of F-SETUP.028 that follows the tick 6, in the order in which they reached the server: first the request of the player 1, then the request of the player 0. The test reads the count of events `message_received` of these two requests that views have received before the end of that reading and after the handling of both, and the sender in the content of the first and of the third of these events. A program that handles the request of the player 0 at the moment at which it reaches the server reports 2 events before the reading and the sender 0 in the first event
- Expected: commands_stored = 0; computed F3.py
- Expected: arrival_count_of_player_0 = 0; computed F3.py
- Expected: arrival_count_of_player_1 = 0; computed F3.py
- Expected: state_differences = 0; computed F3.py
- Expected: view_events = 2; computed F3.py
- Expected: events_of_request_sent_during_tick = 2; computed F3.py
- Expected: state_differences_after_one_tick = 0; computed F3.py
- Expected: events_of_tick_6_before_the_reading = 0; computed F3.py
- Expected: events_of_tick_6_after_the_handling = 4; computed F3.py
- Expected: sender_of_first_event_of_tick_6 = 1; computed F3.py
- Expected: sender_of_third_event_of_tick_6 = 0; computed F3.py

### Case 44: the recipients of a message

- Rules: F-SETUP.034, F-SETUP.037, F-SETUP.038
- Start: the match of case 20, with the teams 2, 0, 2, 1 and a server that is started with clients. After the tick 3 the client of the player 1 sends a `pause`, which receives the stamp 4; 4 ticks are computed, and the match is paused. During the pause the clients send these requests, in this order. Requests `message` with a text: of the player 3 with the recipients all; of the player 0 with team; of the player 2 with team; of the player 1 with team; of the player 0 with the name enemies; of the player 0 with all. Then, of the player 0: a `message` with the recipients all and without the argument `text`; a `message` with the recipients all, a text and a third argument, the whole number 1; a `message` with a text and without the argument `recipients`; a request with the name `shout`; and a `message` with the recipients all and a `text` that does not have the form that `N1-protocol-server-bridge.md` states. That rule file does not exist yet, so no text in another form can be stated here; the test in code of the line events_of_message_with_text_in_another_form is written when the file exists
- Action: the server handles each request. The test reads the count of events of each, the player numbers of the recipients in the order of the events, the sender in the content of an event of the first request, the count of stored commands after the last request, and the state differences between the moment before the first request and the moment after the last
- Expected: events_of_all = 4; computed F3.py
- Expected: events_of_team_of_player_0 = 2; computed F3.py
- Expected: first_recipient_of_team_of_player_2 = 0; computed F3.py
- Expected: second_recipient_of_team_of_player_2 = 2; computed F3.py
- Expected: events_of_team_of_player_1 = 1; computed F3.py
- Expected: recipient_of_team_of_player_1 = 1; computed F3.py
- Expected: events_of_other_name = 0; computed F3.py
- Expected: events_in_a_pause = 4; computed F3.py
- Expected: sender_of_event = 3; computed F3.py
- Expected: events_of_message_without_text = 0; computed F3.py
- Expected: events_of_message_with_third_argument = 0; computed F3.py
- Expected: events_of_message_without_recipients = 0; computed F3.py
- Expected: events_of_request_with_other_name = 0; computed F3.py
- Expected: events_of_message_with_text_in_another_form = 0; computed F3.py
- Expected: commands_stored = 1; computed F3.py
- Expected: state_differences = 0; computed F3.py

### Case 45: the starting values of a match

- Rules: F-SETUP.035
- Start: the base setup with `player_count` 3, the `player_kinds` human, computer, human, the `teams` 0, 1, 2 and `map_kind` balanced
- Action: match setup is evaluated. The test reads, before the first tick, the values that act (f) of F-SETUP.002 has set, the count of state entries of each value whose owner is a player, the count of state entries whose owner is a cell or a thing, `random.state`, which F-SETUP.012 sets and act (f) does not, and the count of snapshots
- Expected: sim_tick_after_setup = 0; computed F3.py
- Expected: next_identifier_after_setup = 1; computed F3.py
- Expected: commands_stored = 0; computed F3.py
- Expected: arrival_count_entries = 3; computed F3.py
- Expected: arrival_count_of_player_2 = 0; computed F3.py
- Expected: surrendered_entries = 3; computed F3.py
- Expected: surrendered_mark_of_player_2 = 0; computed F3.py
- Expected: pauses_used_entries = 3; computed F3.py
- Expected: pauses_used_of_player_2 = 0; computed F3.py
- Expected: match_clock_after_setup = 0; computed F3.py
- Expected: paused_after_setup = 0; computed F3.py
- Expected: pause_ordered_after_setup = 0; computed F3.py
- Expected: pause_player_after_setup = 0; computed F3.py
- Expected: pause_queue_entries = 0; computed F3.py
- Expected: computer_played_entries = 3; computed F3.py
- Expected: computer_played_mark_of_player_2 = 0; computed F3.py
- Expected: departed_entries = 3; computed F3.py
- Expected: departed_mark_of_player_2 = 0; computed F3.py
- Expected: entries_of_cells_and_things = 0; computed F3.py
- Expected: random_state_after_setup = 1234567; computed F3.py
- Expected: snapshots = 1; computed F3.py

### Case 46: the form of an entry and the lower limits that stop the build

- Rules: F-PARAM.010, F-PARAM.011, F-SETUP.004, F-SETUP.005, F-SETUP.024, F-SETUP.041
- Start: builds with the setup test parameter file, each with one difference. For F-PARAM.010, the entry `gate.close.time`: its `value` is the number 3 and no text; its `value` is the text "3s"; it has the key `value` and the key `value_missing` with the value true; it has none of the keys `value`, `value_missing` and `formula_only`; it has no key `unit`; it has no key `status`; its `status` is the text "open"; it has the key `gdd_rows` and the key `origin`; it has neither of the two; and the entry `gate.open.time`, marked `formula_only`, has no key `derived_from`. Then the setup test parameter file with no difference. For F-SETUP.041: `match.player.count_min` is 0; is 1; `map.size.side_min` is 0; is 1. For the whole numbers that F-SETUP.004, F-SETUP.005 and F-SETUP.024 need (F-FIX.021): `match.player.count_min` is 2.5; `map.size.side_max` is 256.5; `match.pause.player_count_max` is 3.5. A build in which `match.player.count_min` is 9, above `match.player.count_max`, and the base setup. For F-PARAM.011, builds with a probe that stands in the place of a rule that cites `gate.close.time`, takes it as a duration and converts it by part (a) of F-TICK.003: the entry states the unit `ticks`; the unit `hours`; the unit `min`; the unit `seconds`; the unit `minutes`. A build without that probe, in which the entry `gate.close.time` states the unit `hours` and no rule takes the entry as a duration. Builds with a probe that stands in the place of a rule that cites `unit.move.speed`, takes it as a rate and converts it by part (a) of F-TICK.004: the entry states the unit `cells`; the unit `cells per second squared`; the unit `cells per minute`. A last build, in which the entry `match.pause.time_max`, which F-SETUP.029 takes as a duration, states the unit `ticks`
- Action: the build builds the program for each start. In the build with `match.player.count_min` 9, match setup is evaluated for the base setup
- Expected: build_failures_with_value_that_is_no_text = 1; computed F3.py
- Expected: build_failures_with_value_in_another_form = 1; computed F3.py
- Expected: build_failures_with_value_and_value_missing = 1; computed F3.py
- Expected: build_failures_with_none_of_the_three_keys = 1; computed F3.py
- Expected: build_failures_without_unit = 1; computed F3.py
- Expected: build_failures_without_status = 1; computed F3.py
- Expected: build_failures_with_other_status = 1; computed F3.py
- Expected: build_failures_with_rows_and_origin = 1; computed F3.py
- Expected: build_failures_with_neither_rows_nor_origin = 1; computed F3.py
- Expected: build_failures_without_derived_from = 1; computed F3.py
- Expected: build_failures_with_setup_test_parameter_file = 0; computed F3.py
- Expected: build_failures_with_smallest_count_0 = 1; computed F3.py
- Expected: build_failures_with_smallest_count_1 = 0; computed F3.py
- Expected: build_failures_with_smallest_side_0 = 1; computed F3.py
- Expected: build_failures_with_smallest_side_1 = 0; computed F3.py
- Expected: build_failures_with_smallest_count_with_point = 1; computed F3.py
- Expected: build_failures_with_largest_side_with_point = 1; computed F3.py
- Expected: build_failures_with_pause_limit_with_point = 1; computed F3.py
- Expected: build_failures_with_smallest_count_above_largest = 0; computed F3.py
- Expected: started_with_smallest_count_above_largest = 0; computed F3.py
- Expected: build_failures_with_duration_unit_ticks = 1; computed F3.py
- Expected: build_failures_with_duration_unit_hours = 1; computed F3.py
- Expected: build_failures_with_duration_unit_min = 1; computed F3.py
- Expected: build_failures_with_duration_unit_seconds = 1; computed F3.py
- Expected: build_failures_with_duration_unit_minutes = 0; computed F3.py
- Expected: build_failures_with_unit_hours_and_no_converting_rule = 0; computed F3.py
- Expected: build_failures_with_rate_unit_cells = 1; computed F3.py
- Expected: build_failures_with_rate_unit_cells_per_second_squared = 1; computed F3.py
- Expected: build_failures_with_rate_unit_cells_per_minute = 0; computed F3.py
- Expected: build_failures_with_pause_time_unit_ticks = 1; computed F3.py

### Case 47: the match clock and the used pauses at the largest whole number

- Rules: F-SETUP.026, F-SETUP.031
- Start: the pause match with two human players, four times. In the first match `match.clock` starts at 9223372036854775806, and in the second at 9223372036854775807, the largest whole number. The third and the fourth match are built with a test parameter file in which `match.pause.player_count_max` is 9223372036854775807; `match.pauses_used` of the player 1 starts at 9223372036854775806 in the third match and at 9223372036854775807 in the fourth, and one command `pause` of the player 1 has the stamp 1
- Action: 1 tick is computed in each match. In the fourth match part (c) of F-SETUP.024 rejects the command, because the value is not below the limit
- Expected: match_clock_from_one_below_largest = 9223372036854775807; computed F3.py
- Expected: match_clock_from_largest = 9223372036854775807; computed F3.py
- Expected: pauses_used_from_one_below_largest = 9223372036854775807; computed F3.py
- Expected: paused_from_one_below_largest = 1; computed F3.py
- Expected: pauses_used_from_largest = 9223372036854775807; computed F3.py
- Expected: paused_from_largest = 0; computed F3.py

### Case 48: a server without a match, and a setup while a match exists

- Rules: F-SETUP.039, F-SETUP.040
- Start: a server that is started with clients and that has received no setup. A client sends a probe command of the kind `add`, a `message` with the recipients all and a `resume`; a probe command of the kind `add` of a match recording reaches the server with the stamp 1, the player 0 and the arrival number 0. Then the server receives the base setup. After the tick 3 it receives the base setup with `seed` 5, and while the tick 4 is computed it receives the base setup with `seed` 6
- Action: the test reads the stored commands, the events `message_received` and the state entries before the first setup. Match setup is evaluated for the first setup, and 3 ticks are computed. The second setup is rejected; the test reads the state differences that the rejection made. The tick 4 is computed, the third setup is rejected, and 2 more ticks are computed
- Expected: commands_stored_without_a_match = 0; computed F3.py
- Expected: view_events_without_a_match = 0; computed F3.py
- Expected: state_entries_without_a_match = 0; computed F3.py
- Expected: matches_started = 1; computed F3.py
- Expected: setup_rejected_events = 2; computed F3.py
- Expected: state_differences_by_rejected_setup = 0; computed F3.py
- Expected: seed_after_rejected_setups = 1234567; computed F3.py
- Expected: sim_tick_at_the_end = 6; computed F3.py
- Expected: snapshots = 1; computed F3.py

### Case 49: a surrender with the choice computer, and a player that has departed

- Rules: F-SETUP.023, F-SETUP.044, F-SETUP.045
- Start: four pause matches with 3 human players and the teams 0, 1, 2, each with these commands of the player 1: a `surrender` with the stamp 4 and the arrival number 0, a `pause` with the stamp 6 and the arrival number 1, and a `surrender` with the stamp 9 and the arrival number 2; and a probe command of the kind `order` of the player 0 with the stamp 14, the arrival number 0 and the content 3. First match: `surrendered_player` computer; after `step_snapshot` of the tick 14 and before the reading of F-SETUP.028, the connection of the client of the player 1 ends. Second match: `surrendered_player` computer, and no connection ends. Third match: `surrendered_player` neutral, and the connection of the player 1 ends at the same moment as in the first match. Fourth match: `surrendered_player` neutral, and no connection ends. No rule of `S5-zone-victory.md` and no rule of `A2-computer-players-balance-matches.md` exists in the test build
- Action: 14 ticks are computed in each match. In the first match the `surrender` of the tick 4 sets `match.computer_played` of the player 1 and not `match.surrendered`; part (b) of F-SETUP.024 rejects the `pause`, F-SETUP.023 rejects the second `surrender`, and the count of human players stays 3. The end of the connection sets `match.departed` of the player 1. The rewind to the tick 3 restores the snapshot of the tick 0 and replays 3 ticks; the reversible state then holds false for the player 1, and F-SETUP.045 sets `match.computer_played` of the player 1 to true again. In the second match the value stays false after the rewind. In the third and in the fourth match the same holds for `match.surrendered`
- Expected: computer_played_mark_of_player_1_after_tick_14 = 1; computed F3.py
- Expected: surrendered_mark_of_player_1_after_tick_14 = 0; computed F3.py
- Expected: pauses_rejected = 1; computed F3.py
- Expected: surrenders_rejected = 1; computed F3.py
- Expected: human_players = 3; computed F3.py
- Expected: computer_played_mark_of_player_1_after_rewind_to_tick_3 = 1; computed F3.py
- Expected: computer_played_mark_of_player_0_after_rewind_to_tick_3 = 0; computed F3.py
- Expected: departed_mark_of_player_1_after_rewind = 1; computed F3.py
- Expected: computer_played_mark_of_connected_player_after_rewind_to_tick_3 = 0; computed F3.py
- Expected: surrendered_mark_with_neutral_after_tick_14 = 1; computed F3.py
- Expected: computer_played_mark_with_neutral_after_tick_14 = 0; computed F3.py
- Expected: surrendered_mark_with_neutral_after_rewind_to_tick_3 = 1; computed F3.py
- Expected: surrendered_mark_of_connected_player_with_neutral_after_rewind_to_tick_3 = 0; computed F3.py

### Case 50: the pause queue on a server with clients

- Rules: F-SETUP.046, F-SETUP.049, F-SETUP.029, F-SETUP.033
- Start: the pause match with 3 human players, the teams 0, 1, 2 and a server that is started with clients. `match.pauses_used` starts at 0 for the player 0 and for the player 1 and at 3, the limit, for the player 2. The client of the player 0 sends a `pause` that receives the stamp 5; 5 ticks are computed, and the pause of the player 0 runs, so that `match.pauses_used` of the player 0 is 1. During this pause the clients send, in this order: a `pause` of the player 1, a second `pause` of the player 1, a `pause` of the player 0, a `pause` of the player 2, and a `resume` of the player 2. The test clock. Second match, with `match.pauses_used` 0 for every player: the pause of the player 0 runs; the client of the player 1 sends a `pause`, then the connection of the player 1 ends, then the client of the player 0 sends `resume`. Third match: the kinds human, computer; the pause of the player 0 runs, and the client of the player 0 sends a `pause`
- Action: in the first match the test reads the entries of `match.pause_queue`, the commands that F-SETUP.046 rejected and `match.pauses_used` of each player; the `pause` of the player 2 is rejected by part (c). The `resume` of the player 2 is one of two agreements, and the pause lasts. The test sets the test clock to one nanosecond below the pause time and to the pause time: the first pause ends, and the pause of the player 1 starts with a real time of its own and with no player that has agreed. The test sets the test clock to one nanosecond below the pause time; the clients of the players 2 and 0 send `resume` in this order, and the second pause ends when both have agreed. The third pause is the second pause of the player 1; the connection of the player 1 ends, which ends it by part (c) of F-SETUP.029. The fourth pause is the pause of the player 0, and the `resume` of the player 0 ends it. No tick is computed from the start of the first pause to the end of the fourth. In the second match the end of the connection of the player 1 ends no pause, because the player 2 has not agreed. After the `resume` of the player 0 the queued pause of the player 1 starts and is dropped by part (a) of F-SETUP.049; it stays counted. In the third match part (a) of F-SETUP.046 rejects the command
- Expected: queue_entries = 3; computed F3.py
- Expected: pauses_rejected = 1; computed F3.py
- Expected: pauses_used_of_player_0 = 2; computed F3.py
- Expected: pauses_used_of_player_1 = 2; computed F3.py
- Expected: pauses_used_of_player_2 = 3; computed F3.py
- Expected: ended_by_one_of_two_agreements = 0; computed F3.py
- Expected: pauses_started_one_nanosecond_below_pause_time = 1; computed F3.py
- Expected: pauses_started_at_pause_time = 2; computed F3.py
- Expected: pause_player_of_second_pause = 1; computed F3.py
- Expected: queue_entries_in_second_pause = 2; computed F3.py
- Expected: ended_at_the_start_of_second_pause = 0; computed F3.py
- Expected: pauses_started_one_nanosecond_below_pause_time_of_second_pause = 2; computed F3.py
- Expected: pauses_started_after_agreement_of_player_2_in_second_pause = 2; computed F3.py
- Expected: pauses_started_after_agreement_of_player_0_in_second_pause = 3; computed F3.py
- Expected: pause_player_of_third_pause = 1; computed F3.py
- Expected: pauses_started_after_connection_of_pause_player_ended = 4; computed F3.py
- Expected: pause_player_of_fourth_pause = 0; computed F3.py
- Expected: ended_after_fourth_pause = 1; computed F3.py
- Expected: queue_entries_at_the_end = 0; computed F3.py
- Expected: ended_when_queued_player_disconnects = 0; computed F3.py
- Expected: pauses_dropped = 1; computed F3.py
- Expected: ended_after_dropped_pause = 1; computed F3.py
- Expected: pauses_used_of_player_of_dropped_pause = 1; computed F3.py
- Expected: pauses_rejected_with_one_human = 1; computed F3.py
- Expected: queue_entries_with_one_human = 0; computed F3.py

### Case 51: a pause during the shown replay of a rewind

- Rules: F-SETUP.047, F-SETUP.046, F-SETUP.049
- Start: the pause match with two human players and a server that is started with clients. A probe command of the kind `order` of the player 0 with the stamp 27 and the content 17. While the replayed tick 13 is computed, the client of the player 1 sends a `pause`, and the client of the player 0 sends a probe command of the kind `add`. During the pause the client of the player 0 sends a `pause`; then the client of the player 1 sends `resume`, and then the client of the player 0 sends `resume`. Second match: `match.pauses_used` of the player 1 starts at 3, the limit. Third match: the kinds human, computer, and `match.pauses_used` of the player 0, who sends the `pause`, starts at 3
- Action: 27 ticks are computed, and the rewind to the tick 17 restores the snapshot of the tick 10. The server handles the `pause` of the player 1 directly after the replayed tick 13 has ended: 3 replayed ticks are computed before the pause, `match.pauses_used` of the player 1 rises, `match.paused` stays false, and no command is stored. The `pause` of the player 0 is queued (F-SETUP.046). The `resume` of the player 1 ends its pause, the queued pause of the player 0 starts, and the `resume` of the player 0 ends it. The server then computes the replayed ticks 14 to 17. The command `add` waited (F-SNAP.020) and is rejected after the rewind (F-SNAP.021). In the second match part (b) of F-SETUP.047 rejects the `pause`. In the third match the limit rejects no command
- Expected: replayed_ticks_before_the_pause = 3; computed F3.py
- Expected: pauses_accepted = 1; computed F3.py
- Expected: pauses_used_of_player_1 = 1; computed F3.py
- Expected: sim_tick_in_the_pause = 13; computed F3.py
- Expected: paused_value_in_the_pause = 0; computed F3.py
- Expected: commands_stored_by_the_pause = 0; computed F3.py
- Expected: queue_entries_in_the_pause = 1; computed F3.py
- Expected: pause_player_of_queued_pause = 0; computed F3.py
- Expected: ended_after_both_pauses = 1; computed F3.py
- Expected: replayed_ticks = 7; computed F3.py
- Expected: sim_tick_after_rewind = 17; computed F3.py
- Expected: commands_rejected_after_rewind = 1; computed F3.py
- Expected: pauses_accepted_at_the_limit = 0; computed F3.py
- Expected: pauses_accepted_with_one_human = 1; computed F3.py

### Case 52: a block and its removal

- Rules: F-SETUP.048, F-SETUP.034, F-SETUP.037
- Start: the match of case 20, with the teams 2, 0, 2, 1 and a server that is started with clients. The clients send these requests, in this order, each with a text where it is a `message`. A `block` of the player 0 with the `player` 3. A `message` of the player 3 with the recipients all. A `message` of the player 1 with the recipients all. A `block` of the player 2 with the `player` 0. A `message` of the player 0 with the recipients team. A `message` of the player 2 with the recipients team. Of the player 3: a `block` with the `player` 3; a `block` with the `player` 4; a `block` with the `player` −1; a `block` without the argument `player`; a `block` with the `player` 1 and a second argument, the whole number 1. A second `block` of the player 0 with the `player` 3. Then 14 ticks are computed and a rewind to the tick 3 is carried out. Then, of the player 0: an `unblock` with the `player` 1, an `unblock` with the `player` 3. A `message` of the player 3 with the recipients all
- Action: the server handles each request. A line that starts with rejected is 1 if F-SETUP.037 rejects the request. The test reads the count of events `message_received` of each message and the first recipient in the order of the events: the player 0 receives no message of the player 3, the player 2 receives no message of its teammate 0, and the player 0 still receives the message of the player 2. events_of_block_requests is the count of events that any view received for the requests `block` and `unblock`; state_differences compares the moment before the first request with the moment after the second `block` of the player 0. The rewind changes no block set. The `unblock` of the player 1, which the set does not hold, changes nothing; after the `unblock` of the player 3 the player 0 receives the message of the player 3
- Expected: rejected_block_of_player_3_by_player_0 = 0; computed F3.py
- Expected: events_of_all_of_blocked_player = 3; computed F3.py
- Expected: first_recipient_of_all_of_blocked_player = 1; computed F3.py
- Expected: events_of_all_of_other_player = 4; computed F3.py
- Expected: rejected_block_of_player_0_by_player_2 = 0; computed F3.py
- Expected: events_of_team_of_player_0 = 1; computed F3.py
- Expected: recipient_of_team_of_player_0 = 0; computed F3.py
- Expected: events_of_team_of_player_2 = 2; computed F3.py
- Expected: rejected_block_of_the_sender = 1; computed F3.py
- Expected: rejected_block_of_player_4 = 1; computed F3.py
- Expected: rejected_block_of_player_below_0 = 1; computed F3.py
- Expected: rejected_block_without_player = 1; computed F3.py
- Expected: rejected_block_with_second_argument = 1; computed F3.py
- Expected: rejected_second_block_of_player_3_by_player_0 = 0; computed F3.py
- Expected: block_set_entries_of_player_0 = 1; computed F3.py
- Expected: block_set_entries_of_player_3 = 0; computed F3.py
- Expected: events_of_block_requests = 0; computed F3.py
- Expected: state_differences = 0; computed F3.py
- Expected: block_set_entries_of_player_0_after_rewind = 1; computed F3.py
- Expected: rejected_unblock_of_player_1_by_player_0 = 0; computed F3.py
- Expected: block_set_entries_of_player_0_after_unblock_of_player_1 = 1; computed F3.py
- Expected: rejected_unblock_of_player_3_by_player_0 = 0; computed F3.py
- Expected: events_of_all_after_unblock = 4; computed F3.py

### Case 53: the messages that the server keeps

- Rules: F-SETUP.038
- Start: three matches of the base setup with `player_count` 3, the `player_kinds` human, human, human, the `teams` 0, 0, 1 and `map_kind` balanced, on a server that is started with clients: with `recorded_messages` none, all and public. In each match the clients send, each with a text: after the tick 3 a `message` of the player 0 with the recipients all and a `message` of the player 1 with the recipients team; after the tick 5 a `message` of the player 2 with the recipients all and a `message` of the player 2 with the name enemies, which F-SETUP.037 rejects. In the match with all, 14 ticks are computed and a rewind to the tick 3 is carried out
- Action: the server handles each request. The test reads the count of kept messages of each match, and the tick and the sender of the kept messages that the lines name, in the order in which the server kept them. The rewind removes no kept message. state_differences compares the moment before the first request with the moment after the last, in the match with all
- Expected: messages_kept_with_none = 0; computed F3.py
- Expected: messages_kept_with_all = 3; computed F3.py
- Expected: messages_kept_with_public = 2; computed F3.py
- Expected: tick_of_first_message_kept_with_all = 3; computed F3.py
- Expected: sender_of_second_message_kept_with_all = 1; computed F3.py
- Expected: tick_of_second_message_kept_with_public = 5; computed F3.py
- Expected: sender_of_second_message_kept_with_public = 2; computed F3.py
- Expected: messages_kept_with_all_after_rewind = 3; computed F3.py
- Expected: state_differences = 0; computed F3.py

### Case 54: the elimination countdown, the drying of mud and the times of the market at two speeds

- Rules: F-SETUP.018, F-SETUP.019
- Start: two matches of the base setup, with the `match_speed` first and fourth, in a build that holds the rules of `S5-zone-victory.md`, `W3-channels.md` and `E5-market.md` that start a timer from the entries of this case. None of these rule files exists yet; the test in code of each line is written when the rule file of its entry exists. The entries have the values of `params.toml`: `match.elimination.countdown_time` 5 minutes, `water.mud.drying_time` 90 s, `trade.offer.time` 60 s, `trade.broken_deal.price_time` 10 minutes, `trade.embargo.right_time` 60 s, `trade.embargo.lock_time` 30 minutes
- Action: in each match the rule of the named rule file converts the duration to ticks by part (a) of F-SETUP.019; a duration in minutes is first multiplied exactly by sixty (F-PARAM.011)
- Expected: ticks_of_match_elimination_countdown_time_at_first = 6000; computed F3.py
- Expected: ticks_of_match_elimination_countdown_time_at_fourth = 2400; computed F3.py
- Expected: ticks_of_water_mud_drying_time_at_first = 1800; computed F3.py
- Expected: ticks_of_water_mud_drying_time_at_fourth = 720; computed F3.py
- Expected: ticks_of_trade_offer_time_at_first = 1200; computed F3.py
- Expected: ticks_of_trade_offer_time_at_fourth = 480; computed F3.py
- Expected: ticks_of_trade_broken_deal_price_time_at_first = 12000; computed F3.py
- Expected: ticks_of_trade_broken_deal_price_time_at_fourth = 4800; computed F3.py
- Expected: ticks_of_trade_embargo_right_time_at_first = 1200; computed F3.py
- Expected: ticks_of_trade_embargo_right_time_at_fourth = 480; computed F3.py
- Expected: ticks_of_trade_embargo_lock_time_at_first = 36000; computed F3.py
- Expected: ticks_of_trade_embargo_lock_time_at_fourth = 14400; computed F3.py

### Case 55: the acts of the server outside a step in a match recording

- Rules: F-SETUP.050, F-SETUP.051, F-SETUP.045, F-SETUP.046, F-SETUP.047, F-SETUP.036
- Start: three match recordings that a server that is started with clients made: of the first match of case 49, of the first match of case 50 and of the first match of case 51. Each recording is computed again by a server that is started without clients, from the same setup and the same starting values of the case
- Action: the test reads the recorded acts of each recording with their places, and the state values of the server without clients at the moments at which case 49, case 50 and case 51 read them. In the first recording the end of the connection of the player 1 is handled in act (c) after the tick 14; in the second the three `pause` commands that F-SETUP.046 does not reject are recorded with the place of act (d) after the tick 5, and the rejected `pause` of the player 2 is not recorded; in the third the `pause` of the player 1 and the queued `pause` of the player 0 have the place of act (e) after the tick 27 with 3 replayed ticks. Every pause of the server without clients ends directly after the last recorded act of its place
- Expected: recorded_acts_of_first_recording = 1; computed F3.py
- Expected: tick_of_place_of_departure = 14; computed F3.py
- Expected: departed_mark_of_player_1_in_first_replay = 1; computed F3.py
- Expected: computer_played_mark_of_player_1_after_rewind_in_first_replay = 1; computed F3.py
- Expected: recorded_acts_of_second_recording = 3; computed F3.py
- Expected: pauses_used_of_player_0_in_second_replay = 2; computed F3.py
- Expected: pauses_used_of_player_1_in_second_replay = 2; computed F3.py
- Expected: pauses_used_of_player_2_in_second_replay = 3; computed F3.py
- Expected: pauses_started_in_second_replay = 4; computed F3.py
- Expected: queue_entries_at_the_end_of_second_replay = 0; computed F3.py
- Expected: recorded_acts_of_third_recording = 2; computed F3.py
- Expected: replayed_ticks_of_place_of_third_recording = 3; computed F3.py
- Expected: pauses_used_of_player_1_in_third_replay = 1; computed F3.py
- Expected: pauses_used_of_player_0_in_third_replay = 1; computed F3.py
- Expected: pauses_started_in_third_replay = 2; computed F3.py

### Case 56: the height of a symmetric map

- Rules: F-SETUP.005
- Start: the base setup with `player_count` 4, `player_kinds` human, human, human, human and `teams` 0, 1, 2, 3, and with these values, one setup for each. `map_height` 128, 129, 130, 255, 256 and 257; `map_kind` balanced with `map_height` 128 and with `map_height` 129. Then the base setup with `player_count` 3, `player_kinds` human, human, human and `teams` 0, 1, 2, with `map_height` 128, with `map_height` 129, and with `map_kind` balanced and `map_height` 128. Then the base setup with `player_count` 5, `player_kinds` human, human, human, human, human and `teams` 0, 1, 2, 3, 4, with `map_height` 128, with `map_height` 129, and with `map_kind` balanced and `map_height` 129. Then the base setup with `player_count` 8, eight entries human of `player_kinds`, `teams` 0, 1, 2, 3, 4, 5, 6, 7 and `map_height` 129. Then the base setup, of two players, with `map_height` 128, 129 and 256. Last, the first setup of this case with `map_width` 129 and `map_height` 128, and with `map_width` 129 and `map_height` 129. The setup test parameter file holds 256 for `map.size.side_max`, so 255 is the largest odd height and 257 is above the largest height
- Action: match setup is evaluated for each setup. The expected numbers follow the order of the setups
- Expected: started_with_even_height_one_below_smallest_odd = 0; computed F3.py
- Expected: started_with_smallest_odd_height = 1; computed F3.py
- Expected: started_with_even_height_one_above_smallest_odd = 0; computed F3.py
- Expected: started_with_largest_odd_height = 1; computed F3.py
- Expected: started_with_even_height_at_largest = 0; computed F3.py
- Expected: started_with_odd_height_one_above_largest = 0; computed F3.py
- Expected: started_with_balanced_map_and_even_height = 1; computed F3.py
- Expected: started_with_balanced_map_and_odd_height = 1; computed F3.py
- Expected: started_with_three_players_and_even_height = 0; computed F3.py
- Expected: started_with_three_players_and_odd_height = 0; computed F3.py
- Expected: started_with_three_players_on_balanced_map = 1; computed F3.py
- Expected: started_with_five_players_and_even_height = 0; computed F3.py
- Expected: started_with_five_players_and_odd_height = 0; computed F3.py
- Expected: started_with_five_players_on_balanced_map = 1; computed F3.py
- Expected: started_with_eight_players_and_odd_height = 0; computed F3.py
- Expected: started_with_two_players_and_even_height = 1; computed F3.py
- Expected: started_with_two_players_and_odd_height = 0; computed F3.py
- Expected: started_with_two_players_and_largest_even_height = 1; computed F3.py
- Expected: started_with_odd_width_and_even_height = 0; computed F3.py
- Expected: started_with_odd_width_and_odd_height = 1; computed F3.py

## 10. Questions for the owner

- Q-GEN-037
- Q-GEN-060 (written for the recommended option)
- Q-GEN-076
- Q-GEN-077
- Q-GEN-081 (written for the recommended option)
- Q-F3-001
- Q-F3-002
- Q-F3-003
- Q-F3-004
- Q-F3-005
- Q-F3-006
- Q-F3-007
- Q-F3-008
- Q-F3-009
- Q-F3-010
- Q-F3-011
- Q-F3-012
- Q-F3-013
- Q-F3-014
- Q-F3-015 (written for the recommended option)
- Q-F3-016 (written for the recommended option)
- Q-F3-017 (written for the recommended option)
- Q-F3-018 (written for the recommended option)
- Q-F3-019 (written for the recommended option)
- Q-F3-020 (written for the recommended option)
- Q-F3-021 (written for the recommended option)
- Q-F3-022 (written for the recommended option)
- Q-F3-023 (written for the recommended option)
- Q-W1-006
- Q-W1-007 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| The build turns each entry of the parameter file that has a value into a constant of the program, with its decimal text, its status, its unit and a mark for its row of the parameter table. A rule that converts a duration or a rate takes the unit from this constant. Each row of the table of §23 is stated by this one rule and not by a rule for each row | F-PARAM.001, F-PARAM.002 | The rule that uses a number is a rule of the file of its system and is tested there. A player sees a number only through that rule |
| A rule that converts a duration reads the unit `s` as seconds and the unit `minutes` as minutes. A rule that converts a rate reads a unit that ends with `per second` as a rate per second and a unit that ends with `per minute` as a rate per minute. The build stops if a rule converts a parameter with another unit | F-PARAM.011 | A failed build never reaches a player. Every entry of the parameter file of the repository whose identifier ends with `time` has the unit `s` or `minutes`, so the game is built from units that the rule reads; the rule only keeps a program equal to another when a test parameter file states another unit |
| The number of an entry that is a formula is computed by the rule that cites it, each time the rule is evaluated, and is stored nowhere | F-PARAM.003 | The result is the same number as a stored result would be. Computed at the time of use, it follows a changed set without a second rule |
| The build stops for a parameter file with an entry that is not in the form of an entry, for a smallest count of players below 1 and for a smallest side of the map below 1. The limits of the count of players, of the sides of the map and of the pauses are read as whole numbers | F-PARAM.010, F-SETUP.004, F-SETUP.005, F-SETUP.024, F-SETUP.041 | A failed build never reaches a player. The values of §23 are whole numbers, and a changed set with another value starts no match (F-PARAM.007) |
| A setup can carry a changed set: other values for entries whose status is not `decided` and that have a row in the table of §23. The changed set holds for one match | F-PARAM.005, F-PARAM.006, F-SETUP.017 | §23 says that a provisional value is expected to change in playtesting, and `PLAN.md` plans balance matches between computer players with changed values. No screen of the game offers a changed set, and by the owner's answer to Q-F3-003 a match with a human player has none (F-PARAM.008), so a player never meets a changed value |
| An entry with the key `origin` and an entry with the status `decided` cannot be changed for a match | F-PARAM.005 | A `decided` value is a settled rule of the game. An entry with `origin` is a value of the program, such as the size of a job region, whose change the tests of its own rule file have to follow |
| The parameter set is no state value; the changed set is one. The simulation holds the parameter set beside the world state of the match | F-PARAM.006, F-SETUP.017 | The parameter set never changes during a match and is formed again from the base values and from `setup.parameter_changes`, which a snapshot and a recording hold. A player sees neither |
| Match setup evaluates every value check again with the parameter set of the match | F-PARAM.007 | A changed value that the build would have refused is refused before the match starts. No match starts with it |
| A setup is a set of thirteen named values with fixed kinds, and a setup with a value too few, too many, twice or of another kind is rejected as a whole. The sender of the setup, and no view, learns of the rejection | F-SETUP.001, F-SETUP.003 | The setup screen offers only allowed values. The rejection only keeps a program equal to another when a setup comes from a file or from a tool |
| A setup that reaches the server while a match exists is rejected and changes nothing of that match. While no match exists, the server rejects every command and every direct request | F-SETUP.039, F-SETUP.040 | The game sends a setup only before a match and a command only in a match. The two rules only keep a program equal to another when a tool sends something at another moment |
| Match setup has a fixed order of acts; the snapshot of the tick 0 is saved last | F-SETUP.002, F-SETUP.035 | Every order that sets each value before it is read gives the same start. The order makes two programs agree in every bit, which F-TICK.031 requires |
| A team of the start of a match is named by a whole number below the count of players, and two players with equal numbers start with the level `alliance` toward each other. The level that a player holds toward another is one state value for each pair of players, in the reversible state | F-SETUP.004, F-SETUP.008, F-SETUP.009, F-SETUP.043 | A player sees the teams on the setup screen and not their numbers. By the owner's answer to Q-F3-002 every division into at least two teams is allowed. A rule that names teammates reads the levels, so it follows a level that changes during the match |
| The seed of the random generator is a setup value of its own, beside the map number | F-SETUP.011, F-SETUP.012 | §3.2 gives a map a number from which the generator makes the same map again. A second number for the draws of the match lets two matches on the same map differ, and lets a recorded match be computed again. By the owner's answer to Q-F3-014 the server forms the seed by chance and no player learns it before the match has ended, so no player can use it |
| The speeds are named first, second, third and fourth, and each has its own entry for its factor | F-SETUP.013, F-SETUP.014 | The names are names of the program. The setup screen shows each speed by its factor |
| A speed factor that is not above 0 stops the build | F-SETUP.015 | A failed build never reaches a player |
| A scaled duration is divided by the speed factor before it is converted to ticks, and a scaled rate is multiplied by it before it is converted; the exact result is rounded once | F-SETUP.019, F-SETUP.021 | Dividing the count of ticks afterwards would round twice. The difference is at most one tick, 0.05 s at the provisional tick rate |
| A sum of scaled durations is divided once; a sum of a scaled duration and another duration is converted in two parts. A rate that a rule forms from a scaled duration is formed from the divided duration before it is converted to ticks | F-SETUP.019, F-SETUP.020 | Each of the other orders rounds at another place. The difference is at most one tick for a duration, and for a rate it is below the share of one tick in the duration |
| A pause is ordered by a command in a tick and starts when that tick has ended. The server holds the pause with two values of the ledger and reads one of them after each tick. The player of the running pause and the queued pauses are values of the ledger too | F-SETUP.025, F-SETUP.027, F-SETUP.028, F-SETUP.046, F-SETUP.049 | The tick lasts 0.05 s at the provisional tick rate. A command gives every program the same tick for the pause, and a recorded match holds it. The values are in the ledger so that a rewind neither removes a pause that stands nor gives back a pause that was used (Q-GEN-037) |
| The time of a pause is measured in nanoseconds of real time by the server program, outside the simulation, as a whole number that is limited at the largest whole number | F-SETUP.029 | A pause computes no tick, so no count of ticks can measure it. The world state does not change during the pause, so the measured time changes no result of the match. The largest whole number of nanoseconds is more than 290 years |
| The server program is started with clients or without clients, and a server that is started without clients does not wait in a pause | F-SETUP.036 | No person waits for such a server. The state after each tick is the same with and without the wait |
| The request to resume, a text message, a block and the removal of a block are direct requests: the server handles them without the simulation. A resume and a pause that is ordered during a pause or during the shown replay of a rewind change values of the ledger only; a message and a block change no state value | F-SETUP.032, F-SETUP.033, F-SETUP.034, F-SETUP.038, F-SETUP.046, F-SETUP.047, F-SETUP.048 | A resume and such a pause have to act while no tick is computed, and a message and a block change nothing in the world. By the owner's answer to Q-F3-009 match setup chooses which messages a recording keeps |
| The players that have agreed to end a pause, the block sets of the players and the kept messages are held by the server program outside the world state. A rewind changes none of them | F-SETUP.033, F-SETUP.038, F-SETUP.048 | None of them changes a result of the simulation. A block that a rewind removed would show a player messages that the player had blocked |
| A player whose connection has ended holds the value `match.departed` in the ledger, and the server sets the surrender of that player again directly after a rewind and before the next tick | F-SETUP.045 | §5.8 says that the choice of match setup holds in the first tick after the rewind. Set before that tick, the value holds in it on every machine; a command of a player that is no longer connected does not exist |
| A pause of a player who has surrendered or whose connection has ended is dropped at the moment at which it would start, and not at the moment at which the player leaves | F-SETUP.049 | The queue holds the pause until its turn in both cases, and no player sees the queue entry of another player change. The pause stays counted in both cases |
| A direct request that reaches the server from the start of a tick to the reading of the pause that follows the tick is handled directly after that reading, before the next tick. Every other direct request is handled when it reaches the server | F-SETUP.032 | The request waits for at most one tick, 0.05 s at the provisional tick rate, for the replayed ticks of a rewind and for the receiving of the waiting commands. A resume that was sent during the tick of the pause command, or after that tick and before the reading that starts the pause, ends that pause, as the player who sent it wanted. Two requests are handled in the order in which they reached the server, at whatever moments they reached it |
| A direct request in another form than the four that the rules state is rejected with no event | F-SETUP.037 | The client of the game sends only the four requests in their stated form. The rejection only keeps a program equal to another when a tool sends something else |
| The sender of a message is one of its recipients and receives the event | F-SETUP.034 | The player sees the own message on the screen in both cases: shown by the own client at once, or shown when the event arrives. With the event the player sees it at the moment at which the other players see it |
| The match clock is a count of ticks in the ledger | F-SETUP.031 | §15.8 says that the match clock counts real time played and does not run during a pause. Every tick that is not a replayed tick is 0.05 s of play at the provisional tick rate, and no tick is computed in a pause. A count of ticks is the same on every machine; a count of real nanoseconds would not be |
| A match recording holds the end of a connection of a player who has surrendered and each `pause` that is handled outside a step, with its place in the acts of N-SERVER.012; a server without clients makes them at that place, and its pauses end after the last act of their place | F-SETUP.050, F-SETUP.051 | A player sees no difference: the replay of a recording reaches, in every tick, the state values that the match had (§19.4, "a match recording replays exactly"), whichever form `A3-saving-recordings-spectators.md` gives the recording. A server without clients waits for no pause (F-SETUP.036) |
| The width and the height of the map are not state values of this file | F-SETUP.010 | F-JOBS.001 states that `W1-terrain.md` lists them. One file lists a value |

## 12. Change history

- Version 1, 2026-12-09: first version, task `PP1-04a`.
- Version 2, 2026-12-09: corrected after the reviews `docs/tasks/PP1-04b-review.md` and `docs/tasks/PP1-04c-review.md`, task `PP1-04d`. Rules F-PARAM.009, F-PARAM.010 and F-SETUP.035 to F-SETUP.041 added; cases 45 to 48 added; five questions `Q-F3-010` to `Q-F3-014` added; §19.3 added to the header with its rows of the coverage table.
- Version 3, 2026-12-10: corrected after the closing review `docs/tasks/PP1-04e-review.md`, task `PP1-04f`. Rule F-PARAM.011 added for the texts of a unit that a converting rule reads; F-SETUP.032 states one span of time in which a direct request waits; the coverage rows of §19.3 that name `A1-automated-build.md` carry its rule identifiers; cases 29, 38, 43, 44 and 46 received lines.
- Version 4, 2026-12-10: status "reviewed" after the second closing review `docs/tasks/PP1-04g-review.md`, task `PP1-04g`. No rule and no case changed.
- Version 5, 2026-12-10: brought in line with the owner's answers of 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`, `docs/decisions/2026-12-10-gdd-changes-applied.md`) by the change procedure, task `PP1-22`. Status "draft" until the closing review. Rule F-SETUP.016 withdrawn. Rules F-SETUP.001, F-SETUP.002, F-SETUP.008, F-SETUP.009, F-SETUP.018, F-SETUP.022 to F-SETUP.026, F-SETUP.028 to F-SETUP.030, F-SETUP.032 to F-SETUP.034 and F-SETUP.036 to F-SETUP.038 changed. Rules F-SETUP.042 to F-SETUP.049 added: three further choices of a match, the cooperation levels, the surrender with the choice computer, the player whose connection has ended, the pause queue, the pause during the shown replay of a rewind, and the block. Cases 13, 21, 26, 29, 31, 33 and 36 to 40 changed; cases 49 to 54 added. The coverage table follows the sentences of the changed GDD. Question `Q-F3-022` added.
- Version 6, 2026-12-10: corrected after the reviews `docs/tasks/PP1-21b-review.md` and `docs/tasks/PP1-21c-review.md`, task `PP1-21d`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). New rules F-SETUP.050 and F-SETUP.051: a match recording holds the end of a connection of F-SETUP.045 and each `pause` of F-SETUP.046 and F-SETUP.047 with its place, and a server without clients makes them at that place (difference 5 of `PP1-21c`), with case 55, a row of section 11 and rows of the coverage table. F-SETUP.036 names the end of a pause of F-SETUP.051. F-SETUP.029 carries the mark of the new question `Q-F3-023`, whether the limit of 60 s holds in a match with exactly one human player (difference 12 of `PP1-21b`). The coverage table follows the sentences of §5.8 that `PP1-21d` changed or added: the enclosure of a ring from its first closing, the pause with no other waiting player (`Q-F3-022`), the surrender during a pause, the blocking and unblocking of messages during a pause, and the mining of the ruins (differences 3, 4, 12, 13, 14 and 20 of `PP1-21b`); the row of the charge shape in §23 follows its new text (difference 21 of `PP1-21b`). Case 49 is separated from case 48 by an empty line (difference 6 of `PP1-21c`).
- Version 7, 2026-12-12: hexagonal cells (`docs/decisions/2026-12-12-hex-switch.md`), step a of task `HX-13`; status "draft" until the review of step b and the correction of step d. The coverage table follows the sentences of §3.2 and the rows of §23 as tasks `HX-05` and `HX-07` rewrote them: 46 rows of §3.2 in place of 30 (hexagonal cells, rows, prism, map size along a row and in rows, the symmetries of a symmetric map), and the rows of §23 "Prism", "Smallest map", "Largest map", "Soil pile slope", "Tower footprint", "Wall hit points" (930 per level in place of 1,400), "Attackers on one cell of a straight wall", "Time to dig a prism", "Load a worker carries", "Shoring", "Farm", "Deposit size", "Spy explosive", "Charge shape" and the new row "Route of a unit". Changed rules: F-SETUP.001 (the width counts cells along a row, on a map with shorter odd rows those of an even row, `Q-GEN-081`; the height counts rows), F-SETUP.005 (new parts (e) and (f): a symmetric map for two players has an even height and a symmetric map for every other count of players an odd height, `Q-GEN-077`, `Q-W1-006`; the limits count cells along a row and rows), F-SETUP.010 (width and height in those units) and F-SETUP.018 (prism). Case 20 starts with `map_height` 129; the setups of more than two players in the cases 16, 17, 18, 45 and 53, and the heights of case 19, are on a balanced map, so that each case still tests its own rule; no expected number of these cases changed; new case 56. `Q-GEN-076`, `Q-GEN-077`, `Q-GEN-081` and `Q-W1-006` in section 10; F-SETUP.018 carries `Q-GEN-076`.
- Version 8, 2026-12-12: corrected after the review `docs/tasks/HX-13-review.md`, step d of task `HX-13`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). F-SETUP.005 accepts a symmetric map for two and for four players only: part (f) reads four players, and the new part (g) rejects a symmetric map for every other count of players (difference 2, `Q-W1-007`); it carries the mark of `Q-GEN-081` (difference 4). F-SETUP.001 names W-TERRAIN.024 of `W1-terrain.md` as the rule that states which maps have shorter odd rows (difference 3). A pause match of more than two players has `map_kind` balanced, so that the cases 33, 35, 36, 38, 49 and 50 start (difference 1); `spec/calc/F3.py` checks that every pause match starts. Case 56 expects 0 for three players on a symmetric map with an odd height and has five new lines for three, five and eight players; case 19 names part (g) beside the parts (e) and (f). The row of §3.2 on the mirror across the middle column is an explanation (difference 5). `Q-W1-007` in section 10 and in the row of §3.2 on the half turn.
- Version 9, 2026-12-12: task `HX-14` (exclusive): section 8 lists the two interactions of W-TERRAIN.024 of `W1-terrain.md`, which reads `setup.player_count` (F-SETUP.006) and `setup.map_kind` (F-SETUP.010); `W1-terrain.md` version 5 mirrors them. No rule and no case changed; the status stays "reviewed".
