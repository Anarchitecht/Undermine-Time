# Questions the session answered, for the owner's review

This file holds every question that was open on 2026-12-22 or came up after it, with the answer that the session chose and that the game follows (`docs/decisions/2026-12-22-playable-game-first.md`). The owner reviews it when the game is playable. An answer is changed by one line to a session: the identifier and the new answer.

## 1. The 45 cards of the approval form

The answer to each card is its first option. The full wording is in `docs/approval-form.html`.

| Question | Answer that the game follows | Options not taken |
|---|---|---|
| `Q-GEN-083` | A soldier attacks the enemy whose death saves it the most damage, counted type against type, and never wastes strikes on an enemy already doomed. | none |
| `HX31a-FLAT` | A cell counts as flat for a farm when a neighbouring cell lies at its own level. | none |
| `Q-GEN-079` | Digging tools: hexagons, lines for tunnels, and a column template for each building. | The template covers the footprint only |
| `Q-GEN-065` | A charge takes any shape the digging tools draw, in prisms. | none |
| `Q-GEN-041` | Each hit flies to its target: a strike time, then a flight time that grows with every cell of distance. | none |
| `Q-GEN-067` | Warp explosion: the soil falls from a portal above a centre the player picks in their own zone. | none |
| `Q-GEN-070` | A spy is made with 1 to 4 crystals from the time tower, and that number is its level for life. | Only up to the abilities researched |
| `Q-U2-003` | Hill speeds: 119 % downhill, 66.1 % uphill, so up and down together average 85 %; the same in water. | none |
| `Q-U2-007` | Ground never rises: soil is only put on top, and a unit stands on the new top. | none |
| `Q-U2-008` | Formations: a move order carries a formation the player picks, and every unit gets its own goal cell. | none |
| `Q-E1-001` | A city center stores enough of each resource to pay for the start of a settlement. | Sum of the start |
| `Q-E1-004` | Gathering a load of wild food or wild timber takes as long as mining one prism of stone. | none |
| `Q-E1-007` | One store per resource: all buildings that store it share one pool, and workers drop at the nearest. | none |
| `Q-E1-009` | A destroyed storing building keeps its share; a third of its food and timber is lost, the rest can be carried off by anyone. | none |
| `Q-GEN-049` | Automatic assignment: no idle workers, and no worker is taken off work it is doing. | none |
| `HX31-RANGE` | Unit ranges in whole cells, and the head start of a larger unit. | One more cell of range for each soldier: 5 to 10 cells; Whole-cell ranges rounded down, no head start |
| `Q-GEN-047` | After a breach, the zone of control pulls back from the hole in a rounded area, and walls inside the ring stop it. | Deeper lobe for a wider breach |
| `HX31-EDGE` | No building except walls, towers and gates on the outermost ring of map cells; ground beyond the edge counts as dug out. | none |
| `Q-GEN-042` | Rubble keeps the stone and metal it holds until a worker mines it, wherever it is moved. | Record lost on mining and digging |
| `HX31-RUINS` | Ruins of a time tower: who may build on them, how long mining them takes, and no other building on them while a crystal is left. | Same limit for the former owner |
| `HX31-WATERTOWER` | Towers under water: the units inside get out of the water by themselves, and a time tower under water takes no damage but stops working. | none |
| `Q-W1-001` | Stone and metal outcroppings are 7 cells one level high; a time crystal outcropping is 1 cell one level high. | none |
| `HX31-COOP` | Three cooperation levels: ally, neutral, enemy; a lowering takes effect after 60 s; allies may build everything in each other's zone. | none |
| `HX31-PAUSE` | A player with no other person left to play against pauses without limit, as in a match against the computer. | none |
| `Q-F2-005` | Every rewind shows the 10 s of play before the moment it returns to, then control returns. | none |
| `Q-N1-004` | After a match ends, the world stops and every player can look at the whole map. | none |
| `Q-V2-002` | Each of the 15 ground shades (green since 2026-12-25) stays visibly different from the next, also with its surface pattern. | Keep the stronger pattern |
| `Q-V2-005` | Water is clear blue-green: the ground shows through it, tinted. | none |
| `HX33-SPRING` | Springs are pools of 1 to 217 cells whose water stands at level −1, and the inflow grows with the size. | Size is area only |
| `HX33-LEVEL` | No water stands above level −1 unless a pump lifts it; channels, moats and farms beside water still work. | none |
| `Q-W2-002` | The map edge holds water in, and water is never lost by standing. | The edge drains water above level −1 |
| `HX33-PUMP` | A pump lifts water only while workers crank it, and a higher lift costs more work. | Same cost at every height |
| `HX33-FUEL` | A research item lets a pump burn timber instead of being cranked. | A worker feeds the fire |
| `HX33-STORE` | Water is stored in any room that holds it and released at once for a flood greater than any spring. | none |
| `HX33-SETUP` | Match setup offers one spring size from 1 to 217 cells, 19 by default. | A smallest and a largest size |
| `HX34-FORMULA` | The nonplayer market sets its prices by the constant-product rule of Uniswap, in whole numbers. | Keep the exponential formula of §8.8 |
| `HX34-RESERVES` | The market starts with 2,500 units of each ordinary resource for each player, and its prices never drift back. | The same reserves of 5,000 units in every match |
| `HX34-EMBARGO` | A destroyed carrier brings a trade embargo by itself, and the embargo with its lock lasts 5 minutes. | The lock lasts 5 minutes, the price factors keep their 10 minutes |
| `HX34-DISCOUNT` | The raided player buys at half price for 5 minutes, but goods bought at half price sell back only at half. | Half price on purchases, and every sale at the full price |
| `HX34-INCREASE` | The destroyer and its allies pay 1.5 times per embargo, multiplied, until an ally leaves the alliance. | An ally that leaves the alliance never pays that embargo again |
| `HX32-MAP36` | Symmetric maps for 3 and 6 players: a hexagon cut into 3 rhombi or 6 triangles. | Keep only the balanced map for 3 and 6 players |
| `HX32-MAP5` | Symmetric map for 5 players: 5 equal triangles joined in a ring around a rock centre cell. | Flat: 5 of the 6 triangles of a hexagon |
| `HX32-MAP7` | Symmetric map for 7 players: 7 equal triangles joined in a ring around a rock centre cell. | Flat: 7 equal rectangles in a row |
| `HX32-MAP8` | Symmetric map for 8 players: 8 equal triangles joined in a ring around a rock centre cell. | Flat: 8 equal rectangles in a row |
| `HX31-SHAPED` | Shaped charges: a spy research item that lets you draw any charge shape. | Presets also joinable without research; the research adds only cell-by-cell drawing and different heights per part |

## 2. The open questions of `spec/questions.md`

| Question | Answer |
|---|---|
| `Q-F1-006` A shift of the random generator below 0 | The build fails (option 1). |
| `Q-F1-007` Two commands of one player with the same stamp and arrival number | They are applied in the order in which the server received them (option 1). |
| `Q-F1-008` What a parallel job may write | Only values of the cell that it is going through (option 1). The playable game computes each tick on one thread. |
| `Q-A1-002` The speed requirement of the server | The server stays at least 20 times faster than real time (option 1). |

## 3. Choices made while building the game

The GDD and the specification leave these points open, or the playable game departs from them. Each line states what the game does now.

| Topic | What the game does |
|---|---|
| Charge shapes | A charge takes any set of prisms on any levels, connected or not. The player draws it level by level and saves it under a name in `user://charges.json`. Ten ready-made shapes are included. |
| Research for shapes | Block shapes need no research. Every other shape needs the research item Shaped charges. |
| Balance numbers | Every number in `crates/sim/src/game/tune.rs` that the GDD does not give was chosen for the first playable game. |
| Gates | A new gate opens and closes by itself (mode Automatic). |
| Enclosed area | Walls enclose an area only if it covers at most 40 % of the map. |
| Wall cost | A wall is paid for by the cell. |
| Mining | A worker carries 30 units of stone or metal in one load, and digs down to known deposits without an order. |
| Full stores | The part of a load that does not fit is lost. |
| Barracks tubes and spaces | A space is a barracks' 7 cells; its middle lies 4 steps from the middle of the center, and the tube crosses the one cell between them. Where a barracks may stand, and in which order, is the decision of the owner of 2026-12-26; which type stands at which face is a choice of the session. A barracks on an open space of its type gets a tube without an order. No unit walks through the cell of a tube. Fields and planted trees leave the spaces free. A barracks elsewhere works without a tube: its soldiers come out into the field. When the player places a combining center or a barracks, or selects a center, the spaces show in the colours of the types: pale before the research, red where something is in the way. A barracks moves onto the nearest open space of its type within 3 cells of the pointer. A combining center in dug space needs no such room, because no tube leads there. |
| Use of the second three barracks | A center forges 6 soldiers a minute (§11.2), and three barracks train 9. The second three barracks therefore feed no more combined units; they add single soldiers, and the other center can wait. If the research should pay off more, the center would have to forge faster. |
| Buildings beside time crystals | No ordinary building stands within 2 cells of time crystals that the player sees on the surface, because no pit opens that near a structure and the crystals could not be mined. A pump or a sluice gate may stand beside them. Walls, towers and gates, and a time tower on ruins, are free of the rule. |
| Size of a time tower | It stands on 19 cells: one ring of cells more than the largest building, which stands on 7. A cell with n rings around it has 1 + 3·n·(n + 1) cells: 1, 7, 19, 37, 61, 91, 127. It never covers more than these 19. It still costs the same and has the same hit points and the same 5 levels for the rules of water and collapse. An explosion has to take 48 of its 95 prisms to destroy it at once, before 18 of 35. |
| Growth of a time tower | It grows in height alone: it covers the same 19 cells, and is drawn 4.1 cell widths wide, at every stage. It is 6.6 cell widths high when it is empty and grows by 0.65 for each of 12 stages. Stage n needs 4·n² stored crystals: 4, 16, 36, 64, 100 and so on up to 576. Spent crystals make it lower. Every player who sees the tower sees its stage, and so about how many crystals it holds; a player who no longer sees it keeps the last picture. |
| Whose time tower it is | The tower consists of crystals alone and has no flag. The border and the grid of the zone around it have the colour of its player, and so has the minimap. |
| Colours of time crystals | Three hues a third of the colour circle apart, in the ground, in baskets, in ruins and in the tower. They move round the circle together, once a minute. A crystal is known by its shape and its three hues together, not by one colour. |
| Digging near the spaces for barracks | Workers without an order open no pit within 2 cells of a space that a combining center keeps, and take soil from it or put soil on it only when there is no other place. |
| Water and shallow beds | Water never rises above the surface of its lake (§7.1). A bed whose floor lies at the lowest level of that surface leads the water on to lower ground, also without a spring. This holds only below level 0: water that a pump lifted onto open land stays where it is. A volume to dig that begins or ends in a lake becomes deep enough for the water by itself. |
| Food from the wild | A worker carries 15 food from berries, not 10. With it a computer player had 21 workers after 5 minutes instead of 20 and 30 soldiers after 12 minutes instead of 26. The food in the bushes is the same, so they are empty sooner. |
| Soil of the spaces for barracks | The soil of a space that a combining center keeps for a barracks, and of the cell between the two, does not slide into a pit beside it. Otherwise the space closes without an act of the player: in 14 minutes of 6 matches this happened 8 times. |
| The foot of a tower | A unit on top of a tower or a wall looks down from its edge, so the structure under it does not hide the cells beside it. Before, enemies that stood right behind a tower as seen from its middle cell attacked it without being shot. |
| Next man in the top of a tower | When the unit in the top position dies, a soldier from the lower levels takes the position at once, except while an enemy stands on the tower. A right click on a tower sends the first soldier to the top and the others to the lower levels; the button "Go inside" sends all to the lower levels. |
| Captured towers | The tower changes its owner. The former owner can take it back. |
| Cave-ins | A unit under a cave-in loses half of its hit points. Columns that carry another structure do not sink. Walls stop slides. |
| Research places | City centers do the research until the first university stands. |
| Maps | Maps for 3 and for 5 to 8 players are balanced rectangles, not the symmetric maps of section 1. The map for 4 players is mirrored only approximately in odd rows. Sizes run from 40 to 200 cells. |
| Cooperation levels | Lowering a level takes effect after 60 s. |
| Sight under the ground | A unit sees the open prisms within its sight radius, counted in steps. |
| Gliders | A glider turns back at the map edge. A landed glider can only be recycled, or launched again from the top of a tower. |
| Charge damage | A blast takes 70 % of the hit points of units, and from a structure twice the share of its prisms that was blasted. |
| Merging in the field | Units merge only within 3 cells of each other. |
| Breaches | A breach made by ordinary units lets units through by the size of the largest of them, as a breach made by siege brutes does. Charges, mutants and undermining leave a hole that every unit passes. The limit ends when no wall stands beside the hole. |
| Repair of a breach | The order Rebuild wall lays the destroyed cells beside each other as they stood before. One worker repairs 30 hit points in a second, half of what two matched brutes destroy. |
| Gates in walls | A gate that is built into a standing wall costs the full price of a gate. The wall stays until the gate is complete. |
| Jumping from walls | A unit with an order jumps from a wall top only if no other way leads to its goal. |
| Soldiers sent into a combining center | The missing hit points of the soldiers held there are spread evenly over the units that it makes. |
| Best merge | The computer forms, for each counted enemy unit, the smallest unit of whole selected units that beats it, small enemy units first. It does not compare every possible grouping. |
| Workers in danger | A worker under attack passes over a tower or city center that is full. A worker that fled keeps its load and delivers it once it was not hit for 5 s. |
| Building sites | Plants, wrecks and farm cells under a site vanish when the work starts, not when the site is placed. Nobody builds on the farm cells of another player. |
| Trade beyond the room | A trade with the nonplayer market that brings more than the stores have room for does not take place. |
| Buildings that nobody reaches | Units on an attack-move leave out a structure to which one of them found no way for 30 s, and attack another. |
| Attack-move beside walls | Units on an attack-move attack an enemy wall only if no way leads to their goal. Other enemy structures within 6 cells they attack. |
| Soldiers sent at a structure | A unit that was sent at a building or a tower and is hit strikes back at the enemy soldiers in its range, and then goes on with the structure. Sent at a wall or a gate it does not, because defenders on the wall would stop every breach. A unit that finds every place beside the structure taken attacks another structure within 6 cells of it meanwhile. When the structure has fallen, the units go on with the structures near them. |
| Shapes of formations | Line, triangle, double line, circle, arc, U, L and cross. Each unit goes to the nearest free place of the shape. |
| Recycling neutral structures | The Recycle order takes down a neutral structure and gives a part of its stone and metal, as rubble does. |
| Pumps | A pump reaches 4 cells. |
| Intelligence | Facts about other players are recorded from the start and shown after the research. |
| Embargo | A destroyed carrier brings the embargo without an order. |
| Saved matches | A saved match holds the setup and every command. Loading computes the match again up to that moment, so a match saved by another version may not load. |
| Seats | A seat without a person at the start goes to the computer. A seat whose player lost the connection does nothing until that player joins again from the same program or under the same name; nobody else gets it. A player can hand the seat to the computer and take it back. |
| Network | The connection is not encrypted. Two programs play together only if the source text of their rules and messages is equal. |
| Open matches | A match opened for others answers programs that look for it, but only on addresses of a home network, and tells them the name of the host, the map and the free seats. |
| Lobby | Players choose a free seat, which gives the colour and the place on the map, and a team. The host sets the computer players and can send a player away. The mark "ready" is only shown: the host starts when it wants. |
| Automatic saves | Every 3 minutes, when the match is closed, and at its end. The last 3 automatic and the last 10 finished matches stay; files that the player saved are never deleted. |
| Recordings | Every saved match can be watched from its start at up to 64 times the speed, from the view of each player. |
| Rewind | Crystals that were spent on the rewind but did not exist in the earlier world are not charged. |
| Ground views | A view of a level shows structures and people above the cut seen through, with the footprint of each structure as an outline on the cut. "Level alone" leaves them out. |
| Edges of tunnels | The edges of every known open prism under the ground are drawn through the ground, from the surface too, in the colour of their level: yellow at -1, then green, blue, and violet at -7. The key Tab, which sets where the ground is see-through, also sets these edges. |
| People in tunnels | The space within 3 steps of a person in a tunnel is lit and drawn through the ground, and the person is solid; this holds for enemies in sight too. In a view of a level it holds for people on that level and below. Structures hide the lit space, and people behind a structure are only seen through. |
| Grid around the mouse | In a view of a level, and at the surface while a tunnel, a pit or a charge is planned, the column of the cell under the mouse shows from level -7 to the surface, each level in its colour. In a view of a level the cells within 3 steps show as prisms of that level. |
| Computer players: one strength | Every computer player is the same (decision of the owner, 2026-12-26). It decides once a second, as a person can. It builds a large city first, with a second city center from minute 6 as soon as a barracks is placed, begins walls at minute 18, and sends the first wave with 24 soldiers. It attacks city centers and time towers with charges and calls no more units to a defence than it needs. In an old setup or saved match the numbers 1, 2 and 3 all mean this player. |
| Computer players: economy | Workers are divided by need: each second the computer compares what the city uses in a minute with what is in store and moves workers from what is plentiful to what is short. Workers run from enemy soldiers within 8 cells. The city grows in groups of one combining center and three barracks on its spaces, up to 4 groups. |
| Computer players: army | They count the enemy units they saw in the last 8 minutes and make the unit that does best against them. A group withdraws when it has less than 34 % of the strength on the spot, and rests for a minute, or for 10 s from minute 20 on if its city is full of people. They raid farms and mines and land units of 3 by glider. They surround the city with walls 2 levels high, corner towers and gates, half a side at a time. From minute 15 they dig under enemy walls: a ramp at each end and a tunnel 3 levels high under 2 levels of ground, wide enough for a unit of 6. |
| Computer players: dealings | They accept trades at market value, from an enemy at 1.25 times the value. Their own offers ask an enemy for 0.8 times the value and an ally for 0.75 times. They answer peace with peace, and become the ally of the first player that asks while two enemies are left; then they send up to 5 units to its attacked city. |
| Computer players: hunger | A computer player without workers and without the food for one swaps its other goods for food at the market. |
| Computer players: end | It goes back in time when the last city center fell less than 40 s ago, as often as its crystals and its allowance last. A computer player without workers and without means to train one, or for 2 minutes without a city center and with fewer than 6 soldiers, surrenders. |
| Waiting items | An item in the queue of a structure that has to wait for housing, soldiers or crystals lets the next item that can start go first. |
| Eliminated players | The workers and spies of an eliminated player stand still until somebody converts them. |
| First flight | The view follows the first glider until it lands. W, A, S and D set its direction, E lands. |
| Next step | A box at the upper right states the next step for a new player. The match menu switches it off. |
| Trees | Trees and bushes were known to the program but never drawn, because a list was copied before it was filled. They are drawn now: needle trees and leaf trees stand in groves, sway, and are dimmed where the player has no sight. They have no dark outline, so that figures and structures stand out before them. |
| Relief of the ground | The surface of soil is grass, whose lightness rises with the elevation; soil below the surface is brown (decision of the owner, 2026-12-25). Where the surface was dug, filled or blown up it stays bare brown earth without grass, for the rest of the match, so that a pit, a pile and the mouth of a tunnel are visible. Slopes towards the sun are brighter, and the foot of a step is darker. |
| Size of structures | Every structure is drawn within its cells, so that no two solid things overlap. Towers are 16 % narrower than before, and some buildings are turned by 15 or 30 degrees. A tree beside a structure is at most 0.9 of the usual size. A ramp for gliders and a flag still reach over the border, above the walls. |
| Colours | The colours of figures and structures were darkened twice by mistake. They now have the values written in `godot/scripts/art.gd`; the combining center is a dark grey hexagon with visible edges. |
| Stone, metal ore and crystals | They are solid shapes in the mesh of the ground (requests of the owner, 2026-12-29). Stone is an outcrop as in a quarry: blocks between cracks that run in two main directions, in 4 steps up to about 0.45 cell widths high, highest in the middle of a deposit, with loose boulders in earth at its border and layers on steep faces. Metal ore is dark rock cut by seams of copper-coloured ore with a border of rust; the seams go on through the walls of pits and tunnels. Time crystals are spikes up to 0.44 cell widths high, lower in the middle of a cell. People stand on top of the blocks. Rubble is made of smaller loose stones. Parallax, which moves the points of a painted surface with the direction of the view, was not used: it leaves outlines flat and reads a texture several times for each picture point. Ground under a structure, steps lower than 0.25 cell widths and the cut face of a level view stay painted, and so does everything at the level "Fast" of the graphics. |
| Levels of graphics | The match menu offers Fast (no smoothing of edges, coarse shadows), Normal and Fine (more smoothing, sharper shadows, glow). Normal is the start value. |
| Cost of a picture | Measured on 2026-12-23 without a graphics card, 3 times in turn on the same saved match: city 309 to 259 ms, wide view 237 to 208 ms, near view 346 to 241 ms, forest 266 to 234 ms. The saving comes from one shadow picture in place of two, back faces that are not drawn, and patterns that are computed once at the start. |
| Digging under structures | The prism directly under a structure and the underground part of a wall cannot be dug. Everything deeper can, also under structures of other players. |
| Soil that slides into a dig | Soil that slides into the volume of a dig order is dug out again until the volume is open. |
| Mouth of a tunnel | A worker puts soil on a pile only from the surface, so it carries the soil out through the mouth. |
| Units under water | Such a unit takes no other order until it has air. Workers take no work at a face that lies under water up to the ceiling. |
| Springs | Every whole prism of inflow comes from one spring cell in turn, so each spring gives its own share. A spring cell that ran dry fills again. |
| Spies in structures | A spy that is not recognised can enter every structure of an enemy, and automatic gates open for it. A recognised or cloaked spy cannot. |
| Sight through an enemy spy | A player sees through a disguised spy only while the spy is in the player's zone. |
| Spies without crystals | A spy can be trained without time crystals. Spies with crystals, and every crystal that spies spend, need a working time tower. |
| Buildings on loan | A converted building cannot be demolished by the converter. If a third player converts it, it still returns to its first owner. |
| Work speed of spies | A spy works faster than a worker only in the zone of an enemy. |
| Time worms | All worms come out of one place. Each crawls on in one direction and turns now and then. Every further rewind within the 10 minutes brings worms again. |
| Portals under buildings | A unit that comes out at a portal under a building stands beside the building. Units in tunnels do not touch portals. |
| Pockets of ore | Every share of a map gets its pockets at the same levels. |
| Sources on maps | A source for which one share has no place at all is left out of every share. |
| Open sluice gates | Water passes an open sluice gate as fast as it passes any open cell, up to 5 prisms a second. The formula of §7.8 is not used: with a difference of 1 to 4 levels it gives 2 to 4 prisms a second. |
| Sound | The GDD names only the attack alert (§18.8). The game also has sounds for selection and orders by kind of unit, work, fights, explosions by size, time, surroundings and music, all computed by formulas. The menu has a volume for effects, for surroundings and for music. Nobody has listened to them: they were checked by numbers only. |
| Sound of a cave-in | The simulation tells a cave-in only when a structure loses its support, so only then is it heard. |
| Groups | Ctrl with 1 to 8, or with F1 to F8, sets a group of units or structures. F1 to F8, or Alt with 1 to 8, selects it, and a second press moves the view there. The numbers 0 to 7 alone show levels (§18.5). A unit belongs to one group. |
| Level of a unit | Key 8 cuts the ground at the level of the selected unit and goes back (§18.5). |
| Keys | Every key except the numbers 0 to 7 and F1 to F8 can be changed in Settings, Keys. |
| Numbers of a match | The server keeps 9 numbers of each player every 5 s: people, workers, soldiers, structures, cells of ground, goods in store, research, units lost, structures lost. During the match a player gets only its own; at the end every player sees all of them as a table and as curves. |
| Hidden messages | A player can hide the messages of another player in the window Players. The other player is not told. |
| Walls | A wall one cell thick is drawn straight and 0.58 cell widths thick between its neighbours, not along the edges of its hexagons. It is joined to towers. |
| Building sites | A structure grows from the ground up behind a scaffold; its unfinished top is flat and brown. A site that is not paid yet is half transparent and has no scaffold. |
| Movements | The figure of an own worker shows the work that its order names (pickaxe, axe, hammer, shovel, gathering, cranking). Of other players only that they work is known, so they show a pickaxe. |
| Deaths | The figure of a dead unit falls and lies for 3 s. This has no effect on the rules. |
| Working structures | Wheels turn and chimneys smoke while a structure of the player works. Of other players the program does not know it: their mines, quarries and mills always turn, and their other structures show no smoke. |
| Fairness of maps | On maps for 3 and 5 to 8 players every seat gets each source at the same distance from its base site, if its share has a place there; otherwise at the nearest distance that has one. The shape of the hills differs between seats. |
| Practice | The main menu offers 8 short lessons. Command 100 prepares their ground, goods, units and structures; the server takes it only in a practice match on the own computer. |
| Digging upwards | A worker also digs the prism right above its head, so that a tunnel can climb to the surface. Soil that slides out of a planned prism counts as dug. |
| Builders | When a site can be paid and nobody goes to it, a worker that gathers without an order of its player builds after it has brought its load, until a third of the workers build. Before, no site was built while every worker had work. This differs from the answer to `Q-GEN-049` that no worker is taken off its work. |
| Column of levels | Beside the small map stand 15 blocks, from +7 to -7; block 0 is the surface. A block shows how many own units (green) and enemies in sight (red) are on that level, and a bar for the dug prisms that the player knows. Units on the surface count for block 0 at every height of the hills, flying units for +7. A click shows the level, the wheel over the column and Ctrl with the wheel move by one level. |
| Side view | In a level view, and while a tunnel, a pit, a filling or a charge is planned, a panel at the top shows the ground cut through the row of cells under the mouse, 45 cells wide; for a tunnel it follows the planned way and shows the planned prisms in yellow. Ground that nobody has looked into shows as a faint grid. |
| Small map in a level view | It shows what is known of that level: dug prisms bright, soil, stone and ore dark, unknown ground nearly black. |
| Research tree | The window Research shows a tree with the combining center in the middle, because every other item needs it: farming, forestry, ground and water on the left; defence, army, time, sight, spies and trade on the right. A line leads from each item to the items that need it. The pictures are taken once from the models of the game. The line of text at the bottom replaces the small windows at the mouse. |
| Signs of the university | The university has no flag and no building of its own (§11.3): its roof shows open books for the research and an eye for the training of spies, and a telescope looks out of its dome. There is no separate building for spies, because §12.1 trains them at the university. |
