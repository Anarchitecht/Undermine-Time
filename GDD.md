# UNDERMINE TIME
## Comprehensive Game Design Document
**Version:** Consolidated working specification  
**Genre:** Real-time strategy / base-building / tactical combat / terrain engineering  
**Primary mode:** Competitive multiplayer  
**Core premise:** A shared, physically modifiable battlefield in which players build upward, excavate downward, redirect water, manage finite resources, infiltrate enemy infrastructure, and manipulate time.

---

## How to read this document

**Rule language.** A sentence in the present tense or with "must" is a decided rule. "Open (§21)" marks something not yet decided; §21 lists every open item. "Provisional" marks a decided rule whose number may change in playtesting. A paragraph that starts "Consequence:" explains what a rule leads to and adds no rule of its own. "Real basis" paragraphs and numbered sources record where a number came from. A rule followed by a question identifier in brackets, such as (`Q-GEN-041`), is written for the recommended option of a question in `spec/questions.md` that the owner has not yet answered.

**Section numbers are permanent.** A new section takes the next free number in its chapter, and the number of a removed section is not reused. Code, tests, and other documents cite rules by section number, so a citation stays correct as the document grows.

**Numbers.** Every number a rule uses is listed in the parameter table (§23), with its status and the section that defines it. When a number changes, the defining section and §23 change together.

**Rules that span chapters.** Some topics are defined in several places:

| Topic | Sections |
|---|---|
| Sight and fog of war | §4.3 towers, §5.1 walls, §10.6 general rules, §12.2 spies, §18.5 underground and geology |
| Under-attack state and attack alert | §5.5, §5.6 ladders, §5.7 breaches, §18.8 |
| Movement speeds | §5.5 gates, §5.6 ladders, §5.7 breaches, §6.4 ramps, §7.3 water, §7.5 mud, §7.6 flooded cells, §10.5, §10.10 mutants, §13.3 gliders |
| Crossing a wall | §5.5 gates, §5.6 ladders, §5.7 breaches, §6.4 ramps, §10.10 mutants, §12.2 spy phasing, §13.5 gliders, §13.11 landing on walls |
| Damage to structures | §5.7, §6.3 burial, §6.5 undermining, §6.6 flooding, §10.10 mutants, §12.4 explosives |
| Unit size and height | §5.5 unit height and passing rule, §6.1 tunnels, §10.3 merging, §18.2 figure sizes |
| Time crystals | §5.8 ruins of a time tower, §6.2 mining, §8.1, §10.10 mutants, §12.2 spy abilities, §12.4 stasis bombs and warp explosions, §12.5 building conversion, §15 |
| Population | §4.4, §5.8 city centers, §9, §12.1 spies |
| Reversible state | §15.2, §15.3 ledger, §19.5 |
| Units without orders, and orders | §9.4 automatic assignment of workers, §10.11 soldiers, §18.10 list of orders |
| Teams and cooperation | §5.8, §5.1 passing, §5.7 breaches, §8.8 lock of a trade embargo, §10.5 passing, §10.6 shared sight |
| Pauses and the shown replay | §5.8 pauses, §15.4 shown replay, §15.8 match clock, §19.5 |

---

# 1. GAME CONCEPT

## 1.1 Overview

Undermine Time is a real-time strategy game centered on the construction and destruction of interconnected fortifications and infrastructure.

Players establish an economy, construct towers and walls, recruit workers and soldiers, research technologies, and expand their territory. They defend against conventional attacks while using excavation, water engineering, espionage, and temporal manipulation to overcome enemy defenses.

The battlefield is not static. Players can change its geometry, elevation, material composition, and water distribution.

They can build towers upward, extend walls underground, dig tunnels beneath enemy structures, move excavated material to reshape the surface, divert water into enemy tunnels, and establish channels that improve transportation. The enemy can use those channels too.

Military forces include three basic unit types that follow a transitive rock-paper-scissors combat relationship. Units can merge into stronger combined units. Towers can be garrisoned by soldiers, and their height determines both tower range and other strategic capabilities.

Spies can infiltrate enemy territory, disguise themselves as friendly units, convert enemy units, sabotage buildings, and convert enemy production buildings (§12.5).

Time Crystals allow players to rewind the shared game timeline, each player up to 10 minutes per match (§15.4).

Gliders provide aerial transportation. Any controllable unit can launch from the top of a tower that has a launchpad top, using a purchased glider. Tower height determines flight duration and the ability to clear enemy walls. Towers can also engage gliders flying at or below their own height.

The game is designed around the interaction of these systems rather than around isolated mechanics.

## 1.2 Four primary dimensions of warfare

**Fortification**

Players build towers, walls, gates, production buildings, a university, and infrastructure. Towers provide range, housing, garrison positions, and, with a launchpad top, glider launches. Walls connect towers and gates into geometric defensive networks.

**Undermining**

Players excavate tunnels to bypass walls, infiltrate enemy territory, reach underground deposits, and remove the terrain supporting enemy structures. Excavation produces displaced material that must be transported, stored, or deposited.

**Temporal warfare**

Players use Time Crystals to rewind the shared timeline. This can reverse construction, combat, excavation, flooding, sabotage, and other events. Each player has a limited allowance of rewind per match (§15.4).

**Espionage**

Spies infiltrate enemy territory, disguise themselves, convert enemy units, plant explosives, and convert enemy production buildings, alone or combined into a combo spy (§12.5).

## 1.3 The fifth strategic dimension: resource and land management

The economy is not merely a collection of resource counters.

Land fertility, finite mineral deposits, timber regeneration, recycling losses, disposal of dug soil, and water transportation all influence long-term economic capacity.

Players must consider the future consequences of their development decisions.

Intensive farming can produce more food immediately but degrade the soil. Permaculture starts lower and builds the soil up. Mining provides finite resources. Recycling recovers some materials but loses a portion each cycle. Channels improve transport but can be used or sabotaged by enemies.

The environment is part of the strategy.

---

# 2. DESIGN PRINCIPLES

## 2.1 No arbitrary construction caps where resource scaling can do the job

Tower height has no fixed gameplay maximum.

Instead, the resource cost of additional height increases progressively. This permits theoretically unbounded construction while making extreme investment increasingly expensive.

The same principle applies to wall height (§5.2) and wall depth (§5.3). Rewinds are the exception: each player may rewind at most 10 minutes per match (§15.4), at 1 crystal per second, and time worms (§15.8) punish much rewinding within a short time.

## 2.2 Physical consequences

Every action has a physical consequence in the shared world that players can see and understand.

Excavation displaces material. Depositing material changes terrain elevation. Water flows downhill. Foundations lose support when underlying material is removed. Buildings require suitable ground. Channels alter transportation and can become liabilities.

No mechanic turns a physical consequence into an abstract counter without a stated reason.

## 2.3 Multiple viable strategies

No single strategy wins every match. Players can specialize in:

- Tall towers and long-range defense.
- Dense wall networks.
- Underground infiltration and undermining.
- Water engineering and logistics.
- Sustainable economic development.
- Military specialization.
- Combined-unit development.
- Espionage.
- Aerial deployment.
- Temporal warfare.

Each strategy has counters among the others.

## 2.4 Readability

The game contains many interacting systems. Players must be able to understand the battlefield quickly.

Visual presentation, interface design, and simulation feedback show the state of structures, terrain, water, units, and resources at a glance (§18).

## 2.5 Shared authoritative simulation

In multiplayer, the world must have one authoritative state.

Every player experiences the same terrain, water, building, unit, and temporal state. Clients must not independently determine important simulation outcomes.

---

# 3. WORLD GEOMETRY AND TERRAIN

## 3.1 Vertical world structure

The terrain system has 15 discrete levels:

\[
Z\in\{-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7\}
\]

Zero represents the nominal ground surface.

Positive levels represent terrain above the nominal ground surface. Negative levels represent terrain below it, including excavated areas, tunnels, underground chambers, and deposits.

Terrain elevation and building height are separate properties.

For example, a tower can stand on terrain at elevation +2 and extend several additional levels above it. A tunnel can exist at elevation -3 beneath terrain whose surface is at +1.

Terrain elevation is bounded to −7 through +7. Structures, the units on them, and gliders occupy heights above +7 without limit, because tower and wall height has no maximum (§4.2, §5.2).

## 3.2 Terrain representation

The simulation divides the world into cells: hexagonal columns of the map, each split into the 15 levels of §3.1. The hexagons stand with a corner up and a corner down, so the cells form straight rows from left to right. The rows are numbered from 0, and every odd row is shifted half a cell to the right. Each cell shares a side with 6 neighbouring cells, and all 6 lie at the same distance. In this document a cell next to another cell, or touching it, shares a side with it. The cells form straight lines in 3 directions: along the rows, and along the two slanted directions at 60° to the rows. A cell's width is the distance between the centres of two neighbouring cells; rows lie \(\sqrt3/2\approx0.866\) cell widths apart. Every distance, range and radius counts cells: the distance between two cells is the number of steps from one to the other through neighbouring cells. A range of R reaches every cell at most R steps away. A map's width and height are counted in cells, a row counting as one cell, and a glider segment lasts the flight across the larger of the two. The volume of one cell at one level is a prism: a solid with a hexagonal top, a hexagonal bottom and six rectangular sides (`Q-GEN-076`). A prism touches 8 others across a face: the prisms of the 6 neighbouring cells at the same level, the prism above it and the prism below it. A level is not as tall as a cell is wide: a level's height is \(1/\varphi\approx0.618\) of a cell's width (provisional), where \(\varphi=(1+\sqrt5)/2\approx1.618\) is the golden ratio. A level is about 1.4 m tall, the height of a 1-soldier figure being 1.28 levels (§18.2), so a cell is about 2.27 m wide. A slope of 1 level per cell, which piles and ramps have (§6.3), therefore rises at \(\arctan(1/\varphi)\approx31.7°\) along a row or a slanted direction, close to the 32° at which dry sand comes to rest. The simulation counts whole cells and whole levels; the ratio is used only to draw the world (§19.4).

**Map size.** The map's width in cells along a row and its height in rows are set independently, in steps of one cell and one row, at match setup. A unit crosses a map at 2 cells/s (§10.5), so a map 200 cells wide takes 100 s to cross. A map of 200 rows also takes 100 s to cross: rows lie 0.866 cell widths apart, and a unit crossing them moves along the zig-zag between them, one row per step. The smallest map is 128 cells along a row and as many rows (provisional). The largest map is 512 cells along a row and as many rows (provisional), until measured server speed and memory set it (§21), since the server simulates every prism.

**Map generation.** The map generator offers two kinds of map. On a symmetric map, every player's share of the map has the same terrain, wild sources and water. The shares are made equal by a half turn about the map's centre (2 players), or by mirroring across the middle row and the middle column (2 or 4 players). For the mirror across the middle column, every odd row has one cell fewer than the even rows; on such a map, the width is the number of cells of an even row (`Q-GEN-081`). The mirror across the middle column allows every height. The half turn and the mirror across the middle row allow only some heights, and on a symmetric map match setup offers only those (`Q-GEN-077`). With full rows, a half turn needs an even number of rows, and a mirror across the middle row needs an odd number. With the shorter odd rows, a half turn and a mirror across the middle row both need an odd number of rows. A map for 4 players needs both mirrors and therefore has an odd number of rows, for example 511. On a balanced map, the shares differ in shape, but each holds identical amounts of every resource, the lodes and the pockets (§15.5) included, and identical water: the inflow of its springs and streams and the volume of its ponds and reservoirs (§7.1). A player's share is the cells whose centres lie closer to its entry point (§5.8, Start) than to any other player's. The generator places the stone that sets the population target (§9.2). Every generated map has a number. The players see it and can enter it at match setup. The generator makes the same map again from that number together with the kind of map, the width, the height and the count of players, which are chosen at match setup; the same number with another of these four gives another map.

Each cell holds, for each level:

- Material: soil, stone, metal ore, time crystal, or open space (§6.2).
- For a prism that is rubble: the stone and metal it records (§6.3).
- Water: full or dry (§7.1).
- Occupancy by a building, wall, or tunnel.
- Each player's map state: black, fog, or visible (§10.6).

Each surface cell also holds its fertility (§8.2), timber stock (§8.4), and surface condition: ordinary, farmland, or mud (§7.5). A surface cell full of water is a channel cell (§7.2); this follows from its water and is not stored separately. Structural support is not stored either: it follows from the prisms of each column (§6.5).

Movement speed follows from slope (§10.5), mud, and water (§7.3), so cells store no separate movement cost.

Godot draws the terrain smoothed. The simulation stays discrete and deterministic (§19.4).

## 3.3 Flat-terrain building requirements

Ordinary buildings can only be constructed on flat terrain.

A basic placement condition is:

\[
\max(Z_i)-\min(Z_i)=0
\]

where \(Z_i\) is the elevation of each terrain cell beneath the building footprint.

If the footprint is uneven, the player must prepare the site through excavation, fill deposition, or other earthworks.

This gives terrain preparation an economic and logistical role.

**Towers and walls are exempt.** Production buildings, the university, granaries, mines, and other ordinary buildings require flat terrain. Which ground a farm cell may take is stated in §8.2. Towers and walls do not: a tower levels its own foundation, and a wall follows the ground between its two nodes. Consequence: hills, which add sight (§10.6), can be fortified without earthwork.

## 3.4 Terrain and building separation

Terrain elevation must not be confused with structure height.

A tower's height is measured from its foundation. A wall has its own geometry and height. A glider has an airborne altitude. These are related to the terrain coordinate system but are not the same variable.

This distinction is important for:

- Tower scaling.
- Wall clearance.
- Glider flight.
- Anti-air combat.
- Water flow.
- Structural support.
- Building placement.

---

# 4. TOWERS

## 4.1 Tower purpose

Towers are the primary nodes of the fortification network.

They provide:

- Elevated firing positions.
- Tower range.
- One top position, held by one unit of any size, which fires the tower's weapon.
- Housing for workers and soldiers in its lower levels.
- Population cap.
- Glider launches, with a launchpad top (§13.6).
- Aerial deployment capability.
- Sight: each level of height above the ground looked at adds one cell of sight radius (§10.6).

Tower height is therefore a major strategic investment.

## 4.2 Tower height scaling

Tower height has no fixed gameplay maximum. Resource cost becomes the limiting factor. Towers, walls, and gates are built of stone, which is finite (§9.2), with some timber for every level and some metal for every level above 7. The cost curve applies to each resource; the amounts of each are open (§21).

Height bought with resources follows:

\[
H(R)=H_0+a\ln\left(1+\frac{R}{C}\right)
\]

where:

- \(H\) is tower height.
- \(H_0\) is initial height.
- \(R\) is the resource investment.
- \(a\) controls the rate of height increase.
- \(C\) controls the investment scale.

The inverse function gives the cost of reaching a desired height:

\[
R(H)=C\left(e^{(H-H_0)/a}-1\right)
\]

The result is unbounded but diminishing height growth. Each additional increment requires progressively greater resource investment.

The parameters must be tuned through simulation and playtesting.

## 4.3 Tower range

A tower fires exactly as far as it sees. Its range equals its sight radius (§10.6):

\[
D=R_0+h
\]

where \(R_0=6\) and \(h\) is the height of the tower's top above the ground of the target, by the rule of §10.6: the level of the tower's foundation plus its height, minus the target's ground level, and never below 0. The range is the same whatever the size of the unit in the top position. Each level the tower's top stands above the target's ground adds one cell of range and one of sight. Consequence: a tower on a hill shoots farther at a target in a valley than at one on the hill.

The logarithmic height function (§4.2) makes each further level cost more, so range also has diminishing returns on the resources invested.

Consequence: a tower never needs another unit to spot for it, and never sees an enemy it cannot hit. Units see 1 cell beyond their range (§10.6), so a tower on flat ground at height 0 would see exactly as far as a lone soldier and outrange it by 1 cell; every level of height adds one more.

## 4.4 Tower population and housing

Each tower has:

- Exactly one top position, held by one unit of any size.
- Housing in the lower levels for workers and soldiers.

The unit in the top position fires the tower's weapon (§4.5). Without a unit there, the tower cannot fire.

Tower height therefore increases the player's housing and population cap.

**Room inside.** A tower holds in its lower levels at most as many soldiers and workers as its housing, \(H+1\). A combined unit counts as its number of soldiers. A unit that would pass that number cannot enter. The unit in the top position does not count toward this number.

**Towers in water.** Water does not damage a tower. A level of a tower is below water when the water in a cell of the tower's footprint or next to it stands as high as the top of that level. A level below water gives no housing: the tower's housing is the number of its levels that are not below water, plus 1. A tower whose top position is below water gives no housing and cannot fire. A tower whose top position is above water fires as on dry ground (§4.5). The room inside falls with the housing: the units inside stay and take no damage from the water, and no unit enters while the tower holds as many soldiers and workers as its lowered room or more (`Q-GEN-064`). When the water falls, the housing returns.

Each tower level houses one unit of population, and every tower adds one more:

\[
P_{\mathrm{tower}}=H+1
\]

where \(H\) is the tower's height in levels, less its levels below water (Towers in water, above); a tower whose top position is below water houses none. A tower 7 levels tall on dry ground raises the population cap by 8. Population counts one per soldier, one per worker and one per spy (§9.2).

A player's population cap is the sum of the housing of its towers and city centers (§5.8, §9.2).

If a tower is destroyed, or while water covers some of its levels, that housing is lost. Existing workers and soldiers stay alive, and the player cannot recruit while population exceeds the new cap (§9.3).

## 4.5 Tower weapons

A soldier in the top position controls the tower's weapon.

The tower fires the attacks of the unit in its top position, with that unit's damage types and damage (§10.2), at the tower's range (§4.3). Tower height decides only the range.

The unit in the top position picks its targets by the rule of §10.11; it cannot leave the tower to chase.

This separates the defensive value of tower construction from the tactical value of its garrison.

## 4.6 Tower specialization

There are no tower classes. Height affects tower range, housing, glider flight, wall clearance, and anti-air engagement, so a player specializes a tower by its height, its garrison, and whether it carries a launchpad top (§13.6). Roles that result:

- Defensive firing tower.
- Housing tower.
- Launch tower.
- Anti-air tower.
- General-purpose fortification tower.

---

# 5. WALLS AND FORTIFICATION NETWORKS

## 5.1 Wall construction

Walls are straight segments connecting two existing nodes. A node is a tower or a gate (§5.5).

Players cannot construct arbitrary free-standing wall segments in open terrain.

Towers and gates act as nodes and walls as edges in a geometric network.

The result is a system of connected fortifications that can form polygons and enclosed areas.

**On the grid.** A wall is 1 cell thick. A segment fills the cells of the straight line between its two nodes, each cell sharing a side with the next, so a wall has no gaps in any direction. Along the rows and along the two slanted directions a wall is a straight line of cells; at other angles it steps between those directions. A segment has no greatest length. A tower stands on 4 cells in the shape of a rhombus: two cells along one of the 3 directions and two along another, in any of the 3 orientations that this gives (`Q-GEN-071`). A gate is 1 cell deep. All three sizes are provisional.

**Walking on walls.** Units walk along the tops of walls. They reach a wall top from a tower it connects to: the units manning a tower, the unit at its top and the housed units in its lower levels (§10.4), can step out onto its walls to fight and patrol, and go back in. A unit on a wall stands at the wall's height, so it sees farther (§10.6) and looks over the ground on both sides. A tower whose garrison has stepped out cannot fire until a soldier takes the top position again (§4.4).

**Wall-top traffic.** A wall top is one unit wide and fits a unit of any size. A player's own units and its teammates' units (§5.8, Teams and cooperation) pass each other on it. Enemy units cannot pass each other, so an enemy unit on a wall top blocks it until killed. Units also walk over gates, from the wall on one side to the wall on the other.

**Getting down.** A unit leaves a wall top through a tower the wall connects to, or the way it came up: a ladder (§5.6) or a ramp (§6.4). It can also jump down on either side and takes fall damage for the height of the wall top above the ground it lands on (§10.5). Consequence: a unit that lands by glider on an enemy wall can always get down into the enemy base, at a cost in hit points that grows with the wall's height: a jump from 10 levels costs half its hit points, and from 20 levels or more it dies. Besides towers, units reach a wall top by stepping off a ladder (§5.6), by landing a glider on it (§13.11), or by walking up a soil ramp (§6.4).

**Walls do not watch.** A wall has no sight of its own and does not report attacks on it. An attack on a wall counts as an attack, and sets off the attack alert, only if one of the defender's units or a structure with sight sees it (§5.5, §10.6). Units patrolling the wall top are how a defender watches a long wall between towers.

## 5.2 Wall height and cost

Walls use the same height-scaling approach as towers (§4.2) but cost less:

\[
C_{\mathrm{wall}}(H)=\beta\,C_{\mathrm{tower}}(H)
\]

where \(0<\beta<1\). The value of \(\beta\) is open (§21).

**Height is chosen per segment.** A player builds each wall segment at any height, independent of the towers or gates at its ends.

**Raising a wall.** A player can add levels to a standing wall later and pays only the difference, \(C_{\mathrm{wall}}(H+1)-C_{\mathrm{wall}}(H)\) for each level added. A wall built low and raised later costs the same in total as one built tall at once.

Consequence: a player can enclose a large perimeter cheaply early and raise the threatened segments later. A wall may stand taller than the towers it joins, so it can block those towers' sight (§10.6) and stop gliders (§13.5) that the towers alone could not.

## 5.3 Underground walls

Walls can also be extended underground.

Underground walls protect against tunneling and undermining. They can block underground movement and create deeper defensive barriers.

An underground wall can extend down to the lowest level, −7. Its depth \(D\) is counted in levels down from the surface the wall is built on. Each level of depth costs more than the level above it, exactly as a level of the wall's height does (§5.2): a wall extended \(D\) levels deep costs \(\beta\,C\left(e^{D/a}-1\right)\) on top of its surface cost. Consequence: deep walls are possible but expensive, so players protect key structures deeply and leave the rest shallow.

An underground wall extension counts as solid in its columns (§6.5), so a wall extended to −7 cannot be undermined by digging alone. It is never immune: units in a tunnel can attack its underground part, and spy charges can blow it out (§12.4).

## 5.4 Structural connections

Walls and towers form a connected network.

A destroyed tower does not automatically destroy the walls connected to it. Each cell of a wall stands or falls by its own support (§6.5). A destroyed tower does not weaken the walls joined to it: each of their cells keeps its hit points and its structural state. The same holds when a tower sinks (§6.5).

## 5.5 Gates

A gate is an opening in a wall through which units move. Gate height \(G\) is the height of the opening, in levels.

**Placement.** A player can build a gate in two ways:

- Insert it into an existing wall segment.
- Build it first as a standalone node, then connect walls to it, in the same way walls connect to towers (§5.1).

A gate's height may exceed the height of the wall it sits in.

**Access.** The owner opens and closes a gate. An open gate lets any unit pass, including enemy units, under the passing rule below. A closed gate blocks every unit. An open gate is therefore a route into the owner's zone of control as well as out of it.

**Opening and closing time.** A gate opens fast and closes slowly. It closes in \(T_{\mathrm{close}}=3\) s (provisional) and opens in a third of that:

\[
T_{\mathrm{open}}=\frac{T_{\mathrm{close}}}{3}=1\ \mathrm{s}
\]

The closing time is the number that testing tunes; the opening time follows from it. The closing time is long enough that an enemy unit following directly behind the owner's last outgoing unit can pass through before the gate shuts.

A gate cannot close while any unit is inside the opening. Closing pauses and resumes once the opening is clear.

When the owner orders a gate to close, the owner's own units in the opening move out of it automatically. Each unit leaves toward one side:

- A unit with an order to go out continues out.
- Otherwise, if the owner is under attack, the unit moves inward, into the owner's walled zone.
- Otherwise, the unit continues in its current direction of travel.

A player is under attack while any enemy unit has attacked any of that player's units or structures, or the player has seen an enemy ladder raised against one of its walls (§5.6), within the last 10 seconds. An attack on a wall counts only if one of the player's units or a structure with sight sees it (§5.1). The same state triggers the attack alert (§18.8).

Enemy units do not move aside. An enemy unit in the opening stops the gate closing until the defender kills or removes it.

Consequence: a defender cannot shut the gate behind a sortie in time to stop an enemy that follows it closely. The owner's own units never hold a gate open against a close order, but a slowed interim-sized unit takes longer to clear the opening and so delays the close. Under attack, units default to retreating inside, so a player who wants a unit to stay outside must order it out.

**Cost.** A gate of height \(G\) costs the same as a tower of height \(G\), using the tower cost function from §4.2:

\[
R_{\mathrm{gate}}(G)=C\left(e^{(G-H_0)/a}-1\right)
\]

Each additional level of opening height therefore costs more than the previous level.

**Unit height.** A unit made of \(n\) merged soldiers (§10.3) has height:

\[
S(n)=1+\left\lfloor\frac{n}{3}\right\rfloor
\]

Height rises by 1 for every 3 soldiers merged. A size of 1, or a size that is a multiple of 3, is a full size. Every other size is an interim size.

**Passing rule.** A unit of size \(n\) at a gate of height \(G\):

- \(G<S(n)\): the unit cannot pass.
- \(G=S(n)\) and full size: the unit passes at normal speed.
- \(G=S(n)\) and interim size: the unit ducks and passes at reduced speed. Units queued behind it wait, so the flow of units through the gate drops.
- \(G>S(n)\): the unit passes at normal speed.

An interim unit therefore moves at normal speed only through a gate built for the next full size.

**Ducking speed.** The largest unit that passes a gate of height \(G\) at normal speed has \(n_G\) soldiers, where \(n_1=1\) and \(n_G=3(G-1)\) for \(G\geq2\). A unit with \(k\) soldiers more than \(n_G\) passes at:

\[
v=v_0\,e^{-k}
\]

where \(v_0\) is the unit's normal speed and \(e\approx2.718\). One soldier over gives about 37% speed. Two soldiers over gives about 14% speed. Three soldiers over raises the unit's height above \(G\), so the unit is blocked.

| Soldiers merged | Unit height \(S(n)\) | Size class | Gate 1 | Gate 2 | Gate 3 |
|---|---|---|---|---|---|
| 1 | 1 | Full | Normal | Normal | Normal |
| 2 | 1 | Interim | 37% speed | Normal | Normal |
| 3 | 2 | Full | Blocked | Normal | Normal |
| 4 | 2 | Interim | Blocked | 37% speed | Normal |
| 5 | 2 | Interim | Blocked | 14% speed | Normal |
| 6 | 3 | Full | Blocked | Blocked | Normal |

The formula \(v_0e^{-k}\) is the rule. The percentages in this table and in the breach table of §5.7 are its results rounded to whole percent: 36.79% and 13.53%.

Consequence: merging trades mobility through the player's own fortifications for unit power. A unit made of one melee, one ranged, and one magic soldier has height 2 and cannot leave through a height-1 gate. A player who merges must build gates at least as tall as the largest combined unit, at tower cost per level, or that unit stays inside the walls. Interim-sized units clog narrow gates and slow every unit queued behind them.

## 5.6 Ladders

A ladder lets units cross an enemy wall without a gate. There are no built ladders: the only ladders are balanced siege brutes (§5.7) that convert themselves into ladders. All timing and damage values in this section are provisional and need playtesting.

**Which brutes convert.** Only the two balanced brutes convert:

- A Melee-magic-ranged brute reaches 3 + 1 = 4 levels and lets units of up to 3 soldiers climb.
- A 2 Melee · 2 Magic · 2 Ranged brute reaches 6 + 1 = 7 levels and lets units of up to 6 soldiers climb.

Other siege brutes, such as 2 Melee · 1 Magic · 1 Ranged, keep their structure damage bonus but cannot become ladders.

**Cost.** A siege brute pays the cost of merging (§11.2), like any combined unit, and timber on top for its ladder (amount open, §21). Siege brutes are forged only at the combining center (§11.2); merging units in the field cannot make one (§10.8).

**Ladder mode and breach mode.** Each balanced brute is in ladder mode or breach mode, which the player sets. A brute in ladder mode converts into a ladder as soon as it reaches an enemy wall segment. A brute in breach mode attacks the segment instead (§5.7). When the player orders a selected group that holds two or more siege brutes to an enemy wall, to attack it or to cross it, a panel lists the group's brutes and the player sets the mode of each balanced brute, so that, for example, one brute becomes a ladder and three attack the wall. The panel lists the brutes that are not balanced in breach mode: they cannot become ladders and always attack. The player gives the order to cross a wall by clicking the wall, as for the order to attack it (§18.10). A brute whose mode the player has not set takes ladder mode on an order to cross the wall and breach mode on an order to attack it.

**Conversion.** A brute in ladder mode converts into a ladder as soon as it reaches an enemy wall segment, with no delay. The ladder stands across the segment and reaches both sides. It cannot be placed against a tower or a gate. A unit climbing it can step off onto the wall top instead of climbing down the far side, and fight and move along the wall (§5.1). Its reach \(L\) must be at least the wall's height: \(L\geq H_{\mathrm{wall}}\). The brute converts back just as quickly, once no unit is on the ladder, and walks away as an ordinary siege brute. It can then be split into smaller units by the field rules of §10.8.

**Detection.** A ladder raised where any of the defender's units or structures can see it (§10.6) counts as an attack: it puts the defender in the under-attack state and plays the attack alert (§18.8). A ladder raised out of every defender's sight sets off nothing until a defender sees it or a unit crossing it attacks.

**Stacking.** Brutes stack on each other to reach higher. A stack of \(a\) brutes of Melee-magic-ranged and \(b\) brutes of 2 Melee · 2 Magic · 2 Ranged reaches

\[
L=3a+6b+1
\]

levels. A stack holds at most the equivalent of two 2 Melee · 2 Magic · 2 Ranged brutes, 12 brute soldiers in total (\(3a+6b\leq12\)), so the highest reach is 13 levels. The mix of brutes in the stack sets the size limit:

- Only Melee-magic-ranged brutes: units of up to 3 soldiers climb.
- Both Melee-magic-ranged and 2 Melee · 2 Magic · 2 Ranged brutes: units of up to 5 soldiers climb.
- Only 2 Melee · 2 Magic · 2 Ranged brutes: units of up to 6 soldiers climb.

A mixed stack reaches the heights between the pure stacks and passes the unit sizes between them.

| Stack | Reach | Units that can climb |
|---|---|---|
| Melee-magic-ranged | 4 | up to 3 soldiers |
| Melee-magic-ranged + Melee-magic-ranged | 7 | up to 3 soldiers |
| 2 Melee · 2 Magic · 2 Ranged | 7 | up to 6 soldiers |
| Melee-magic-ranged + 2 Melee · 2 Magic · 2 Ranged | 10 | up to 5 soldiers |
| Melee-magic-ranged × 3 | 10 | up to 3 soldiers |
| Melee-magic-ranged × 2 + 2 Melee · 2 Magic · 2 Ranged | 13 | up to 5 soldiers |
| Melee-magic-ranged × 4 | 13 | up to 3 soldiers |
| 2 Melee · 2 Magic · 2 Ranged + 2 Melee · 2 Magic · 2 Ranged | 13 | up to 6 soldiers |

**Climbing.**

- One unit climbs a ladder at a time. Units queue at its foot.
- A unit climbs a ladder at 90% of normal speed going up and 110% going down (provisional), with one level counted as one cell of distance. These are the ladder's own speeds, tuned apart from hill speed (§10.5). Every unit size climbs at the same speed. At 2 cells per second, a climb over a wall of height \(H\) takes \(H/1.8\) s up and \(H/2.2\) s down: 4.0 s over a 4-level wall and 7.1 s over a 7-level wall.
- A climbing unit cannot attack.
- A climbing unit is a target for every tower that has it in range (§4.3).

**Breaking a ladder.** A ladder has its brute's hit points and cannot attack. Defenders break it by killing the brute; towers deal it only 10% damage (§5.7), so units are the main way to break it. A unit on a broken ladder falls and takes fall damage for the levels it falls (§10.5).


Consequence: a 2 Melee · 2 Magic · 2 Ranged brute reaches the same height as two Melee-magic-ranged brutes but lets the largest units over, so the attacker's choice of brute decides both how tall a wall it can cross and how large the units are that follow. A defender raises walls past the attacker's reach, which forces the attacker to commit more brutes to one ladder and take them out of the fight. A wall taller than 13 levels cannot be climbed by ladder; it must be breached (§5.7), undermined, ramped (§6.4), or crossed by glider from a tall enough tower.

## 5.7 Destroying walls and towers

Towers, walls, gates and every other building are structures. A structure has hit points and moves through the structural states of §6.5 as it takes damage. A structure is damaged in six ways: direct attack by units, undermining (§6.5), spy explosives (§12.4), burial under soil (§6.3), flooding (§6.6), and mutant hits (§10.10). Burial destroys only ordinary buildings (§6.3); flooding damages only an ordinary building that water covers completely (§6.6), and never a tower, a wall or a gate. All values in this section are provisional and need playtesting.

**Structure hit points.** A structure's hit points rise with its height, so a taller tower or wall takes longer to destroy. Walls have a fixed number per level (rule 1 below). Hit points of towers, gates, and other buildings are open (§21); those of sluices are stated in §7.8.

**Ordinary units against structures.** Structures do not have damage-type resistances. Instead, every unit deals 25% of its normal damage to a structure. A wall of soldiers attacking a wall is slow.

**Attacking from a touching cell.** A unit attacks a structure only from a cell that shares a side with it. Attacks on units keep their range (§10.2). One unit stands on one cell (§10.5). A wall cell has 6 neighbouring cells, 2 of which are wall cells, so at most 4 units attack one cell of a wall. They stand 2 on each side of a straight wall, or 3 on one side and 1 on the other where the wall steps between directions. Workers build and repair from the same cells (§9.1).

**Siege brutes.** A unit containing at least one Melee, one Magic, and one Ranged soldier is a siege brute. Melee-magic-ranged is the smallest siege brute. 2 Melee · 2 Magic · 2 Ranged is the largest. A siege brute:

- Deals full damage to structures with the soldiers that form complete Melee-Magic-Ranged sets, 4 times what ordinary soldiers deal. Leftover soldiers outside a complete set deal the ordinary 25%. A Melee-magic-ranged brute deals 30 per second to a structure, 2 Melee · 1 Magic · 1 Ranged deals 30 + 2.5 = 32.5, and 2 Melee · 2 Magic · 2 Ranged, with two complete sets, deals 60.
- Takes 10% of tower fire after its resistances apply. Tower fire is the tower garrison's damage type (§4.5). This protection applies whether the brute is attacking or standing as a ladder.

These bonuses apply only against structures. Against units, a siege brute fights by the rules of §10.

**Tower protection targets.** The 10% value is set to meet two targets:

1. **Breach:** two brutes attacking the same cell of a wall survive the fire of the two towers at the ends of its segment long enough to destroy the cell (`Q-GEN-072`).
2. **Ladder:** a ladder survives long enough for many units to cross.

The survival time of a brute under fire from two towers is

\[
T_s=\frac{H_b}{2\,t\,D_g\,(1-r)^k}
\]

where \(H_b\) is the brute's hit points, \(t=0.1\) is the tower damage fraction, \(D_g\) is the damage per second of one tower's garrison, \(r=0.33\), and \(k\) is the number of brute soldiers resisting the garrison's damage type (1 for a Melee-magic-ranged brute, 2 for a 2 Melee · 2 Magic · 2 Ranged brute). Two brutes breach a wall within that time if the hit points of the cell they attack are at most \(2\,D_b\,T_s\), where \(D_b\) is one brute's damage per second against structures.

Example with soldiers of 100 hit points dealing 10 damage per second:

| Brute | Each tower's garrison | Brute survives | Wall hit points 2 brutes can breach |
|---|---|---|---|
| Melee-magic-ranged | 1 soldier | 224 s | 13,000 |
| Melee-magic-ranged | 3 soldiers | 75 s | 4,500 |
| Melee-magic-ranged | 6 soldiers | 37 s | 2,200 |
| 2 Melee · 2 Magic · 2 Ranged | 1 soldier | 668 s | 80,000 |
| 2 Melee · 2 Magic · 2 Ranged | 3 soldiers | 223 s | 27,000 |
| 2 Melee · 2 Magic · 2 Ranged | 6 soldiers | 111 s | 13,000 |

As a ladder, a Melee-magic-ranged brute under fire from two single-soldier garrisons stands for 224 s. Units crossing a 4-level wall take 4.0 s each, so 55 of them cross before it falls. Wall hit points per level must be set against this table so that a wall the attacker can climb is also one in which two brutes can breach a cell.

Consequence: a defender cannot hold a wall against brutes with towers alone. Heavy tower garrisons shorten a brute's survival, so they force the attacker to bring larger brutes or more of them, but the decisive defence is units that kill the brutes at the wall.

**Breaches.** Where a wall is destroyed it leaves a breach: an opening one unit wide, so units pass through it in single file. The breach is the cell of the wall whose hit points reached 0 (rule 1 below). The breach's size \(m\) is the number of soldiers in the largest siege brute that damaged the destroyed cell. A unit of \(n\) soldiers passes the breach:

- \(n\leq m\): at normal speed.
- \(n=m+k\) with \(k=1\) or \(2\): at \(v_0\,e^{-k}\), the ducking speed of §5.5, about 37% for 1 soldier over and 14% for 2 over. Units queued behind it wait.
- \(n\geq m+3\): blocked.

| Unit soldiers | Melee-magic-ranged breach (\(m=3\)) | 4-soldier brute breach | 5-soldier brute breach | 2 Melee · 2 Magic · 2 Ranged breach (\(m=6\)) |
|---|---|---|---|---|
| 1–3 | Normal | Normal | Normal | Normal |
| 4 | 37% speed | Normal | Normal | Normal |
| 5 | 14% speed | 37% speed | Normal | Normal |
| 6 | Blocked | 14% speed | 37% speed | Normal |

Consequence: a Melee-magic-ranged breach lets 4- and 5-soldier units in slowly, which a Melee-magic-ranged ladder never does, but a 6-soldier unit needs a breach made with a 6-soldier brute or a 2 Melee · 2 Magic · 2 Ranged ladder. One squeezed unit slows every unit queued behind it.

The cells of the wall that were destroyed become rubble (§6.3), which records their stone and metal; a recycle order recovers 63% of them (§8.7). A tower attached to the breached segment stays standing, and the walls on its other sides are unaffected unless they lose their own support (§6.5).

**Movement through breaches and over ladders.** Units cross both at their normal movement: through a breach at walking speed, over a ladder at ladder climbing speed (§5.6). A unit too large for the breach follows the gate ducking rule above. A unit too large for the ladder cannot climb it (§5.6).

**Breach and ladder rules.**

1. **Wall hit points.** A wall has 930 hit points per level, provisional and set against soldiers of 100 hit points dealing 10 damage per second (`Q-GEN-072`). The hit points are counted for each cell of the wall, whatever the length of its segment. Two matched brutes then break a wall as tall as their own ladder reaches in about one minute: two Melee-magic-ranged brutes break one cell of a 4-level wall (3,720 hit points) in 62 s, and two 2 Melee · 2 Magic · 2 Ranged brutes break one cell of a 7-level wall (6,510 hit points) in 54 s. When soldier damage changes (§10.2), wall hit points per level change in the same proportion.
2. **Blocking.** A unit cannot pass through an enemy unit standing in a breach. A breach is one unit wide, so one defending unit standing in it stops the attack through it until the attacker kills that unit. A player's own units and its teammates' units pass each other in a breach (§5.8).
3. **Repair.** Defender workers rebuild the destroyed cells of a wall from the rubble on site. The rubble returns the recycling fraction \(q\approx63\%\) of the stone and metal it still records (§8.7); the rest of the cost of the destroyed part comes from the player's stock. Rubble that was recycled or dug away returns nothing. Repair uses up the rubble's record, and the cells turn back into plain prisms of their material. Repair by one worker takes provisionally twice as long as the breach took to make; with several workers that time divides by their number (§9.1). Repair cannot proceed while an enemy unit stands in the breach.
4. **Breaching is heard only if seen.** The first brute strike that a defender's unit or a structure with sight sees puts the defender in the under-attack state and plays the attack alert (§18.8). A wall has no sight of its own (§5.1), so brutes at an unwatched segment breach it without warning.

**Ladders against breaches.** The two follow the two ways real armies took walled places. Escalade, going over the wall by ladder, was fast and could surprise a garrison, but the attackers climbed one at a time, could not fight while climbing, and reached the top in small numbers that the defenders could kill before the rest arrived. A breach, made by battering or mining, took long work in plain view, so the defenders knew where the attack would come and gathered there; but once open, the attackers could pour through in strength, fighting as they went.

| | Ladder | Breach |
|---|---|---|
| Time to set up | None: ready when the brute reaches the wall | About a minute of brute work under fire |
| Warning to the defender | Attack alert the moment a defender's unit or structure sees the ladder; none if it is raised out of every defender's sight | Attack alert at the first hit that a defender sees, and the defender sees where; silent at an unwatched segment |
| Where | Anywhere along any segment; several ladders split the defence | One segment, which the defender can gather at |
| Crossing | One unit per ladder at a time, slowed by the climb | Units walk through without stopping |
| Fighting while crossing | No: climbers are helpless and under tower fire for the whole climb | Yes: units fight as they pass |
| First units across | Arrive one by one and fight alone until others join | Arrive as a column that keeps coming |
| Wall height | Up to 13 levels; taller walls cannot be climbed | Any height, at more hit points per level |
| Unit size | Set by the brutes in the ladder | Set by the largest brute that made the breach; oversized units duck or are blocked |
| Brutes afterwards | Stay in place as ladders, out of the fight; killing one drops its climber | Free to move on and break the next target |
| Defender's counter | Kill the brutes; units sent to many points | Stand one strong unit in the gap, then repair it |
| What is left | The wall is unharmed: the brutes turn back into units and walk away | A gap the defender must repair; until then it is a route both ways, for the attacker's reinforcement and retreat, and for the defender's counterattack |

Consequence: at a watched wall, ladders give no warning until raised in sight and a breach warns from the first hit, but at an unwatched stretch both are silent, so a breach there combines surprise with a lasting route. A defender who wants warning must keep units on the wall tops or towers in sight of every segment. Ladders are the tool for surprise, for raids, for stretching a defender across several points, and for walls the attacker wants to capture intact. A breach is the tool for a full assault against a defender who already knows an attack is coming, for walls too tall to climb, and for keeping a lasting route in and out. A defender facing ladders must be everywhere at once; a defender facing a breach knows where to stand but must hold it.

Consequence: units that cross by a ladder can attack the same cell of the wall from the far side. With 2 attackers on each side of a cell of a straight wall, attacking from both sides breaks the cell twice as fast.

Consequence: a player who wants to break a fortification needs siege brutes, which need one soldier of each type, a combining center, and production of all three base types (§11.2). Fortification networks force the attacker to build a combined-arms army. Towers do only 10% damage to siege brutes, so a defender answers them mainly with units: Melee-magic-ranged loses to every unit of 4 or more soldiers, but 2 Melee · 2 Magic · 2 Ranged loses to no unit and must be worn down by numbers, undermining, or spies.

## 5.8 Zone of control and victory

A player's zone of control is the ground where that player can build and no enemy can build; a teammate can build there only with shared ground in force (Teams and cooperation, below). City centers and time towers (§15.7) anchor it.

**City centers.** Besides anchoring the zone, a city center:

- Recruits workers.
- Carries out the player's early research, until the player builds a first university (§11.3).
- Accepts every gathered ordinary resource, and time crystals while the player has no time tower (§15.7), and stores a bare minimum of each, far less than the resource buildings (§8.1).
- Houses population and raises the population cap (§9.2), so a player with no towers yet can support a starting population.

**Extent.** The zone spreads outward from each of the player's city centers and time towers and stops at the player's walls. Every area enclosed by the player's walls that contains a city center or a time tower lies in the zone. The zone is therefore everywhere between a player's walls and its city centers and time towers. A city center or time tower that no wall encloses gives a zone out to 5 cells around it. Ground outside every player's zone is neutral, and any player can build there.

**Closed rings.** An area counts as enclosed from the moment its ring of walls, towers and gates is first closed; a breach does not end the enclosure, and until it is repaired it puts only its open triangles outside the zone (below). A gate, open or closed, is part of the ring. A breach (§5.7) opens a part of the area. For a breach and a city center or time tower inside the ring, the open triangle is the triangle whose three corners are the centre of that city center or time tower and the two sides of the breach: the centres of the two standing wall cells, towers or gates between which the wall is missing. Until the breach is repaired, every cell of the area whose centre lies in or on an open triangle is outside the zone, except the cells within 5 cells of a city center or time tower of the ring, which stay in the zone. Every other cell of the area stays in the zone. Wall cells that were destroyed side by side are one breach. A ring with several city centers or time towers has one open triangle for each of them at each breach, and a standing wall inside the ring does not end a triangle (`Q-GEN-047`). A ring that has not yet been closed encloses nothing. Where the 5-cell zones of two players overlap, the overlap belongs to the player whose city center or time tower there was completed first.

Consequence: an attacker who breaches a ring can build in the open triangles, for example a tower, until the breach is repaired, so breach repair (§5.7) becomes urgent. A wider breach opens a wider triangle, and a breach far from the city center opens a longer one.

**Open zone.** A player with no city center and no time tower has no zone of control. The ground the zone covered becomes open: enemies can build there, inside that player's walls. The player can also still build there, so the player can restore the zone by building a city center or a time tower before an enemy acts.

**Capture.** An enemy who builds both a city center and a time tower inside the walls of a player who has neither takes control of all that player's remaining buildings and infrastructure.

**Victory.** A player who builds a time tower on the ruins of an enemy's time tower eliminates that enemy, if that enemy then has no time tower standing. The ruins of a time tower are the time crystals that the tower held when it was destroyed (§15.7, `Q-GEN-044`). They lie on the surface of the cells of its footprint. Where the ground under the tower was dug away, the crystals fall with it and land on the same footprint, on its new surface (§6.5). Workers can dig and fill the cells of the footprint by the ordinary orders to make them flat (§3.3); the crystals stay on the surface of the footprint. A time tower can be built on the ruins while the footprint is flat and the ruins hold more than the crystal cost of a time tower (§15.7). Workers can mine the crystals out of the ruins (§15.7, `Q-GEN-045`); ruins that hold that cost or less are no site for a time tower any more, and what is left of them is taken by mining only. Building there is possible once the ruins lie outside the enemy's zone: after the enemy has lost every city center and time tower, or while the ruins lie in an open triangle of a breach (Closed rings, above) and more than 5 cells from the enemy's remaining city centers and time towers. In a match of two players, eliminating the enemy wins. In a match of more than two, it eliminates only that enemy. The match ends when every player that is not eliminated is a teammate of every other player that is not eliminated, or when one player is left. Those players win, and with them every eliminated player that is a teammate of all of them (`Q-GEN-062`).

**Players without a time tower.** A player who has no time tower is eliminated when every one of its units and buildings has been destroyed, or by the countdown.

**Countdown.** When a player has no city center and no time tower, a countdown of 5 minutes starts (provisional). At the start of a match it starts only when the player's starting glider has landed. If the player has not completed a new city center when it ends, the player is eliminated. Completing a city center or a time tower stops the countdown. The countdown runs on game time and is part of the reversible state (§15.2). A player who is captured (Capture, above) has neither, so its countdown is already running, and it is eliminated when the countdown ends unless it rebuilds. Consequence: a player cannot avoid elimination by hiding a few units underground.

**Players.** A match has 2 to 8 players.

**Teams and cooperation.** Each player holds a cooperation level toward each other player, and chooses it: war, alliance or shared ground. War is the lowest level and shared ground the highest (`Q-GEN-060`). The level in force between two players is the lower of the two levels that they chose toward each other. Match setup can put players in teams. It accepts every division of the players into at least two teams, whatever the number of players of each team. The players of a team start with the level alliance toward each other, and every other pair of players starts at war. During the match a player raises or lowers its level toward another player by one order. A raise comes into force when the other player has chosen a level at least as high. A lowering comes into force at once, and both players see a notice of it (`Q-GEN-061`). A raise is refused if it would leave no two players at war among the players that are not eliminated (`Q-GEN-062`), and while a lock of a trade embargo holds between the two (§8.8).

A teammate of a player is every player with whom alliance or shared ground is in force. Every other player is its enemy. The team of a player is the player and its teammates. Teammates share sight (§10.6), cannot harm each other, pass each other on wall tops, in breaches and on open ground (§5.1, §5.7, §10.5), and win together (Victory, above). Each teammate keeps its own zone of control, economy and time crystals. "Cannot harm each other" covers attacks; ground that a teammate digs away still lets a structure collapse (§6.5), because that is a physical consequence (§2.2).

**Building in a teammate's zone.** With alliance in force, neither player can build in the other's zone of control. With shared ground in force, each can build in the other's zone every building type except a city center and a time tower (`Q-GEN-063`).

**Defection.** When the level between two players falls to war, each keeps its units and buildings where they stand, also those in the other's zone of control, and the two are enemies from that moment. A building that stands in an enemy's zone keeps working and gives its owner no zone there. The cooperation levels are part of the reversible state (§15.2). Consequence: shared ground lets two bases grow into one, and a teammate who defects then holds towers and soldiers inside the other's walls.

**Start.** Each player starts with 3 workers (provisional) and nothing else: no buildings, no resources and no crystals. The 3 workers arrive together on one glider that enters from outside the map at altitude +14 (provisional) and flies by the rules of §13.2 to §13.9. The map sets one entry point per player on its edge. Each entry point is as far from its nearest neighbour as every other entry point is from its nearest neighbour. Every glider enters heading into the map. The player steers the glider to choose a site and lands it, and the workers build the player's first city center there. Each player's first city center costs nothing. The cost of a city center after the first and the population a city center houses are open (§21). The glider stays where it landed as an ordinary glider built for a unit of 3 soldiers (§13.6).

**Surrender.** A player may surrender. Match setup chooses what a surrender does (`Q-F3-019`). With the choice "neutral", which holds unless it is changed, surrender counts as elimination: the player's units and buildings become neutral (Eliminated players' units, Eliminated players' buildings, below). With the choice "computer", a computer player takes over the player's units, buildings and stocks from the moment of the surrender and plays in its place; the player is not eliminated, and the person only watches. A rewind to a moment before a surrender restores the player as it was (§15.2). If the person has left the server by then, the same choice holds in the first tick after the rewind: with "neutral" the player is eliminated again, and with "computer" the computer player plays on.

**Pauses.** In a match with more than one human player, each player that is not eliminated may pause the match 3 times, for up to 60 s each (provisional). An eliminated player cannot pause. A pause ends at the first of these moments: the player who paused resumes; that player leaves the match or loses its connection; every other human player that is connected and not eliminated has agreed to end the pause, each by its own resume order (`Q-F3-017`); 60 s have passed. When no such other player exists, the pause ends only at one of the other moments (`Q-F3-022`). No other player ends a pause. A surrender that a player orders during a pause is refused, or, with the match rule "orders during a pause", carried out after the pause (Orders during a pause, below), so it ends no running pause; a pause of a player that has surrendered before the pause starts is dropped (Pause queue, below). In a match with exactly one human player, that player can pause as often and as long as it likes, and only its resume ends the pause (`Q-F3-023`).

**Pause queue.** A pause that is ordered while the match is paused is queued and uses one of that player's pauses. One player can queue several of its pauses (`Q-F3-021`). When the running pause ends, the first queued pause starts with a new 60 s, and the queued pauses follow each other in the order in which they were ordered. A queued pause of a player that is eliminated, surrenders, leaves the match or loses its connection before it starts is dropped and stays counted as used, and so is a pause that a player orders in the tick in which it surrenders.

**Orders during a pause.** During a pause the server refuses every order. The players can look at the map, send messages, block and unblock the messages of a player, resume their own pause, agree to end a pause and order a pause. Match setup offers the match rule "orders during a pause", which is off unless it is chosen: when it is on, the orders given during a pause are accepted and are all carried out in the first tick after the pause.

**A pause and a rewind.** When a pause and a rewind are ordered for the same tick, the pause comes first: the match pauses, and the rewind is carried out when the pause and every queued pause have ended. No pause follows the rewind. During a pause that stands before a rewind, every player sees a notice that a rewind follows. A pause is the one order that a player can give during the shown replay of a rewind (§15.4, `Q-F3-015`). The pauses a player has used are not restored by a rewind (§19.5).

**Messages.** Players can send text messages to all players or to their teammates. An eliminated player sends and receives messages like every other player. A player can block another player: from then on it receives no message of that player, to all players or to the team, until it removes the block. The blocked player is not told (`Q-F3-018`). Match setup chooses whether a match recording keeps no message, all messages, or only the messages to all players; unless it is changed, no message is kept, and every player sees the setting (`Q-F3-016`).

**Match speed.** Match setup offers a match speed that scales every economic and construction timer together: farm fertility rates and farm yield, tree growth, digging, mining, building, the repairing and the recycling of structures, production times, research, glider building, forging with the merging and splitting in the field, the timber bonus of a permaculture farm, the elimination countdown, the drying of mud, and the times of the market: the time after which a trade offer ends and the times of a trade embargo (§8.8, `Q-F3-020`). The default speed uses the timings in this document, which suit matches of 1.5 to 3 hours. Faster speeds divide those timers by a fixed factor. Match setup offers four speeds, with factors 1×, 1.5×, 2× and 2.5× (provisional). Combat, the strike time and the time between hits (§10.2), movement, healing, water flow, gates, the waiting times of a worker, time worms, the conversion by a spy and crystal costs are the same at every speed.

**Eliminated players' units.** When a player is eliminated, that player's units stay on the map as neutral units that defend themselves when attacked. Spies convert them faster than other units; the factor is open (§21).

**Eliminated players' buildings.** An eliminated player's buildings stay standing as neutral structures that no player controls. Any player can recycle one (§8.7) or convert it with a spy (§12.5). Converting a neutral building takes the time of a building conversion, costs no crystals, and is permanent, because no duration is bought and no owner can convert it back. Stored resources and gliders stay inside a building and pass to the player who converts it. A player who converts a neutral city center or time tower gains, as zone of control, the area that the eliminated player's standing walls, towers and gates enclose around it (Closed rings, above), and takes every neutral building in that area, those walls, towers and gates included. The time tower that eliminates a player, built on the ruins of that player's time tower (Victory, above), counts as converting it: its builder gains the enclosed area and its buildings at once.

Consequence: city centers and time towers are the structures a player must protect to stay in the game. Destroying them all opens the enemy's land to building, and the attacker then races the defender: the attacker to build on a time tower's ruins, the defender to rebuild a city center or time tower first, or to mine its ruins down to the crystal cost of a time tower. Mining all the crystals of the ruins takes as long as building a time tower, and mining a part of them takes that part of the time (§15.7), so the defender's workers end the site before the same number of the attacker's workers can finish a time tower on it (`Q-GEN-045`). Mutants (§10.10) never strike enemy city centers, and strike an enemy time tower only when their maker has no time tower.

---

# 6. EXCAVATION AND UNDERGROUND SYSTEMS

## 6.1 Tunnels

Workers can excavate tunnels to:

- Bypass surface walls.
- Approach enemy foundations.
- Move spies and military units.
- Connect underground facilities.
- Reach resource deposits.
- Redirect water.
- Undermine structures.

A tunnel's cost is the prisms dug to make it, length × width × height, and 1 timber for each of those prisms (§6.2). Its width in cells is the number of units that can stand side by side in it.

**Workers in tunnels.** Workers pass each other in a tunnel of any width, so a narrow tunnel never blocks digging or hauling.

Tunnel height limits which units can use a tunnel. The gate passing rule and ducking speed (§5.5) apply with tunnel height in place of gate height. A large combined unit needs a taller tunnel, which costs more excavation and produces more dug soil.

## 6.2 Digging and mining

**Excavation** means digging and mining together: removing any prism of ground, soil or not.

**Only soil is dug.** Workers dig soil: ordinary ground, farmland, and rubble of soil (§6.3). Dug soil stays soil wherever it is put. Stone, metal ore, and time crystals cannot be dug. A worker removes a prism of them only by mining it, under that resource's gathering rules (§8.1, §8.5), and mining one full prism takes much longer than digging a prism of soil. A mined prism becomes the resource, and its place becomes open space. The time to dig a prism of soil and to mine a prism of each resource are open (§21).

**One load per trip.** A prism is the volume of one cell at one level (§3.2). A worker carries one load at a time: one prism of dug soil to a pile site (§6.3), or one load of a resource to the nearest building that stores it (§8.1). A mined prism yields one load (§8.5), and food and timber are carried in loads of the same size. The size of a load in resource units is open (§21). Carrying, at 2 cells/s, moves \(N/L\) loads per second for \(N\) workers on a route of \(L\) cells.

**Shoring.** Removing a prism that has ground above it, by digging or by mining, costs 1 timber (provisional). The timber shores the space, so the sides and roof of dug space underground never slide or cave in by the pile rule (§6.3). Removing a prism with open sky above it costs no timber.

Consequence: tunnels run through soil. A route blocked by stone, ore, or crystal is either mined through slowly, which pays out the resource on the way, or dug around. Geology is hidden until a tunnel reaches it (§18.5), so a player does not know in advance whether a planned route is soil.

## 6.3 Material conservation and piles

Excavated terrain must be deposited somewhere.

It cannot simply disappear.

The material balance is:

\[
V_{\mathrm{excavated}}=
V_{\mathrm{deposited}}+
V_{\mathrm{stored}}+
V_{\mathrm{used}}
\]

Excavated material can be:

- Deposited as piles.
- Used to raise low ground.
- Built into earthworks.
- Used as fill beneath building platforms.
- Used for defensive berms.
- Stored for future construction.

Dug soil is soil. It is the same material wherever it is dug and wherever it is put; no separate material exists for dug or moved soil. Fill is soil placed to raise ground.

**Rubble.** When a wall, tower or other structure is destroyed, the prism at the surface of each cell it stood on becomes rubble, whatever its material: soil, stone, metal ore or time crystal. A rubble prism is a prism that is drawn as rubble and records the stone and metal of the structure that stood there; it keeps its material. Rubble adds no volume: the structure's material does not become prisms. A rubble prism can be built on like the plain prism of its material; a building placed on rubble keeps the record under it, to be recycled once the building is gone. A worker of any player given a recycle order mines the rubble prism (§8.7): the worker recovers the fraction \(q\approx63\%\) of the stone and metal it records, and the prism turns back into a plain prism of its material, in look and in rules, with no change of volume. A dig order moves a rubble prism of soil as plain soil, and its record is lost. A rubble prism of stone, metal ore or time crystal cannot be dug (§6.2); a worker that mines it gains its resource, and its record is lost (`Q-GEN-042`).

Excavated material keeps its volume. A block dug out occupies the same volume wherever it is put, so the game has no loose or compacted state and no compaction step.

**Moving dug soil.** Workers carry dug soil out of a tunnel through its mouth to a pile site. A worker carrying soil through water moves at the water speed (§7.3).

**Piles.** Deposited soil piles up. Soil is checked against all 6 cells next to it. It stands at most 1 level higher than any neighbouring cell (provisional). Soil above that slides one prism at a time to the lowest such neighbour, and keeps sliding until every slope meets the limit. Because all 6 neighbours lie at the same distance, one limit gives a pile the same slope along each of the 6 directions; its outline is a hexagon, whose faces between those directions rise at about 35.5°. A pile therefore spreads as it grows: a pile 3 levels high reaches 2 cells out from its top in each of the 6 directions. Slides are processed in a fixed order and at most a fixed number in each update of terrain settling (§19.4), so a large slide spreads over several updates and is seen sliding for several seconds.

**Every soil surface obeys the pile rule.** The rule applies to the soil at the top of every column under open sky, not only to deposited soil: the side of a pit or trench dug from the surface cannot stand steeper than the limit, and soil above it slides in. Stone, metal ore and time crystal never slide, and neither does anything under shored space (§6.2). Consequence: an open trench in soil can be walked down and up in steps of 1 level (§10.5), so a trench stops an army only when it is filled with water or lined by walls.

**Covered buildings collapse.** Soil piled against a building does it no harm. A building collapses and is destroyed (§6.5) only when the soil covers it: when the pile rises above the building's roof and soil comes to rest on top of it. Towers and walls never collapse from soil, however deep.

**Pile sites.** By default the workers choose the pile site: the nearest place where the pile, at its full size for the job, can never cover one of the player's own buildings. The player can instead click a pile site. If a pile there could cover one of the player's own buildings, a warning shows which ones; the player must confirm the warning to use that site.

Consequence: a player never buries its own buildings by accident. A player can bury enemy buildings deliberately, by piling soil next to them until it covers them, which takes a pile taller than the building and wide enough to reach it.

Consequence: piles beside a tunnel mouth show anyone who sees them that a tunnel exists. To hide a tunnel, a player assigns a pile site away from it and pays the extra carrying time.

**Backfilling.** Any cell that can be excavated can be filled. Backfilling a tunnel or an undermined foundation restores the ground there (§6.5).

## 6.4 Piles and terrain interaction

Piled soil changes the surface environment.

It can:

- Raise terrain.
- Block or redirect watercourses.
- Obstruct movement.
- Create elevated positions.
- Cover channel entrances.
- Alter building placement options.
- Provide fill for construction platforms.

Consequence: extensive digging changes the surface for every player, as an opportunity and as an obstacle.

**Ramps onto walls.** Soil piled against a wall up to the wall's height is a ramp. Units walk up it at hill speed (§10.5) and step onto the wall top, as from a tower (§5.1). The ramp's slope follows the pile rule of §6.3, so a ramp to a wall of height \(H\) reaches \(H\) cells out from the wall.

Consequence: a ramp is another way across a wall, beside gates, ladders (§5.6), breaches (§5.7), gliders (§13.5), and spy phasing (§12.2). It is slow, because every prism must be carried to the wall, and anyone who sees the pile growing knows where the attack will come. No wall is too tall for it, it needs no siege brute, and it lasts until the defender digs it away.

## 6.5 Undermining

Excavation beneath or near a building removes structural support.

**Support zone and roof.** A structure's support zone is the cells of its footprint and every cell that shares a side with the footprint: a ring one cell wide all around it (provisional). A tower on 4 cells (§5.1) has a support zone of 14 cells. In each column of the support zone, the roof is the top \(H\) prisms of ground below the surface the structure stands on, where \(H\) is the structure's height in levels (provisional). A gate has its own support zone. For a wall, support is counted for each cell of the wall: the support zone of a wall cell is that cell and the 6 cells around it, and a wall cell whose last supporting column breaks collapses alone.

**Support column.** A column of the support zone supports the structure while every prism in it from the bottom of the roof down to level −7 is solid: soil, stone, metal ore, time crystal, or part of a structure such as an underground wall (§5.3). One open prism anywhere below the roof breaks the column, whether or not solid ground lies between that prism and the roof.

**Collapse by undermining.** A structure stands while at least one column of its support zone supports it. A single column left standing holds the whole structure up. When the last supporting column breaks, the structure collapses at once.

**What falls.** In each column of the support zone, the solid prisms above the open prisms drop into them, so the column keeps all its material and its surface sinks by the number of open prisms it held. Nothing disappears. An ordinary building, wall cell, gate or sluice that collapses is destroyed and leaves rubble (§6.3) on the cells where it stood.

**Towers sink.** A collapse does not destroy a tower by itself. The tower sinks by as many levels as the ground under its footprint sank (the most that any of its four cells sank), keeps its height, its garrison and its housed units, and goes on working. It loses \(1/7\) of its maximum hit points, 14.285%, for each level it sinks (provisional), whatever its height. A tower whose top ends below the level of the ground around its support zone is destroyed.

**Collapse by explosives.** A spy charge (§12.4) blows out prisms of ground, which count as open prisms under the same rule. A charge that breaks the last supporting column brings the structure down at once.

Consequence: an attacker undermines by digging out a layer under the whole support zone, deeper than the structure is tall, or by digging out everything but one column and blowing that column with a charge of 1 blast prism. A taller structure needs a deeper layer. A structure so tall that its roof reaches level −7 has no ground below its roof and cannot be undermined; it can still be destroyed by attack and by spy charges. A defender extends walls deep (§5.3), whose underground part keeps its columns solid, and watches for tunnels.

Buildings move through structural states:

1. Stable.
2. Compromised.
3. Critical.
4. Collapsing.
5. Destroyed.

The state is shown only: a structure works fully in every state until it is destroyed. The state follows the structure's hit points: Stable above 2/3 of its maximum hit points, Compromised from 1/3 to 2/3, Critical below 1/3 (provisional limits). Collapsing is shown while a structure falls; in the rules it is already destroyed. A destroyed structure leaves rubble (§6.3).

Lost support never changes the state. A structure that is being undermined shows the state of its hit points until the moment it collapses. Its owner learns of the digging only by seeing the dug cells (§10.6, §18.5).

Undermining can cause towers, walls, and other buildings to collapse without direct attacks on their visible structure.

Countermeasures are underground walls (§5.3), backfilling (§6.3), which makes a broken column solid again, and counter-excavation to intercept the enemy's tunnel.

## 6.6 Underground buildings

After the subterranean building research (§11.3), a player can build ordinary buildings in excavated space. The space must be open and its floor flat (§3.3), and the building must fit under the ceiling.

An ordinary building, underground or on the surface, that water covers completely loses 50% of its maximum hit points once per flooding (provisional) and stops working. Water covers a building completely when it stands as deep as the building's height in levels (§16). It works again only after the water is drained (§7.9) and the building repaired. Water that does not rise over the building's top does it no harm. Towers, walls and gates lose no hit points from water, however deep it stands; §4.4 states what water changes for a tower. A gate under water opens and closes as on dry ground (`Q-GEN-064`). In this rule a time tower is an ordinary building (`Q-GEN-069`).

Consequence: underground buildings are hidden from the surface (§10.6) and safe from surface attack, but one breach of water into their tunnels disables every one that the water covers completely.

---

# 7. WATERCOURSES, CHANNELS, AND FLOODING

## 7.1 Gravity-driven water

Water follows ordinary gravitational principles.

Map water sources are streams, springs, ponds, and reservoirs.

Players can construct, deepen, redirect, connect, and block channels.

Water can flow across the surface and through connected underground spaces.

The relevant physical principle is hydraulic head:

\[
H=z+\frac{p}{\rho g}
\]

where:

- \(z\) is elevation.
- \(p\) is pressure.
- \(\rho\) is water density.
- \(g\) is gravitational acceleration.

Water flows from higher hydraulic head toward lower hydraulic head.

The simulation is discrete: water moves between neighbouring cells toward lower hydraulic head, collects in depressions, and fills connected underground spaces. The exact cell-to-cell flow rule is open (§21) and is chosen by measured speed in Phase 4 (§20).

Water must have finite volume. Diverting water into one channel reduces the amount available elsewhere.

**Whole levels.** Water is counted in whole prisms: each prism of open space is either full of water or dry, and the depth of water is a whole number of levels (provisional). Water never rises above the water level of its source by flowing: a spring, stream, pond or reservoir fills the cells connected to it only up to its own level. Only a pump lifts water higher (§7.9). An inflow or a sluice flow that is a fraction of a prism per second is counted up until a whole prism has built up, and that prism then moves.

**Renewal.** Springs and streams add water at a fixed inflow per second that the map sets. Ponds and reservoirs hold only the water that flows into them. Whether a map's water is scarce or abundant is a map trait that the map generator sets (§3.2).

## 7.2 Channel construction and control

**What a channel is.** A channel is any waterway. Every surface cell full of water, natural or dug, is navigable: units and workers float in it and move at water speed (§7.3). A trench or bed that held water and has drained is called a drained channel; it is not navigable. A channel built for transport is usually a trench one cell wide and as long as the route, dug with the excavation tool (§18.9) and filled by letting water in. No separate channel building or tool exists.

Players can create channels to transport water and improve logistics.

Channels can connect water sources to:

- Farms.
- Production facilities.
- Settlements.
- Reservoirs.
- Other channels.
- Underground spaces.

Players can redirect or block channels through earthworks and channel construction.

Every channel, reservoir, and sluice is part of the terrain and follows the same physical rules as the rest of it.

## 7.3 Water transport advantage

Every cell full of water, natural or dug, doubles movement speed:

\[
v_{\mathrm{water}}=2v_{\mathrm{land}}
\]

Carrying capacity is unchanged. Units and workers float in water and move through it at that speed. The only wagons and boats are trade carriers (§8.8); no unit is ever loaded into anything.

Consequence: a channel is a fast route for armies as well as goods, and the enemy can use it the same way (§7.4).

## 7.4 Enemy use of channels

Channels are not automatically exclusive to the player who constructed them.

An enemy can use any channel that holds water.

Consequence: a channel network a player builds for its own logistics also carries the enemy. A moat full of water carries an attacker at twice land speed along the wall.

A player controls channels only by physical means: blocking them with soil, redirecting them, draining them, or closing sluice gates (§7.8).

## 7.5 Draining channels and mud

An enemy can drain a channel.

After draining, the channel becomes temporarily muddy. Every surface cell that was full of water and drains becomes mud, whether it was a dug channel, a pond, or a stream bed.

Movement speed in the muddy channel is:

\[
v_{\mathrm{mud}}=0.5v_{\mathrm{land}}
\]

This makes a drained channel temporarily worse than ordinary land for movement.

**Drying.** Mud dries from the banks inward over 90 s. Each mud cell dries at a time proportional to its distance from the nearer bank, so the cells beside the banks dry first and the centre line dries last, 90 s after draining. A worker dries a mud cell at once by laying soil on it.

Consequence: a drained channel becomes passable along its edges first. A defender who needs a crossing sooner lays soil across it.

Channel states:

| State | Movement and transport |
|---|---|
| Filled with water | 2× movement speed; units float |
| Drained and muddy | ½ normal land movement speed |
| Dry and recovered | Normal land movement, subject to channel geometry |

## 7.6 Flooding tunnels

Channels can connect to tunnel networks.

Players can divert water into enemy tunnels and flood:

- Tunnels.
- Underground production facilities.
- Underground resource deposits.
- Underground defensive structures.
- Underground infiltration routes.

A unit in a flooded cell floats and moves at water speed, as in every cell full of water (§7.3).

**Ordinary buildings** that water covers completely lose 50% of their maximum hit points once per flooding and stop working until drained and repaired; towers, walls and gates lose no hit points from water (§6.6).

**Units caught by flooding.** A unit in an underground cell that fills with water takes no damage for 7 s. After that it loses 10 hit points per second until it reaches a cell with air: an unflooded underground cell or the surface. A flooded unit stops its current order and moves by the shortest route to the nearest cell with air, at water speed (§7.3); the player cannot override this.

The loss is a fixed 10 hit points per second, not a share of the unit's hit points. With soldiers of 100 hit points, a single dies 17 s after the water reaches it, and a 6-soldier unit lasts 67 s.

Consequence: flooding kills small units and workers far from an exit, while large units usually survive to reach air. A player who floods a tunnel wins most by trapping units deep inside a long tunnel with few exits.

Countermeasures are pumps (§7.9), sluice gates (§7.8), underground walls (§5.3), and drainage channels dug to lower ground.

## 7.7 Earthworks and water interaction

Earthworks and water must share the same terrain model.

Examples:

- Soil deposited into a channel can block it.
- Digging beneath a stream can connect it to a tunnel.
- Raising ground can redirect surface drainage.
- Excavating a depression can create a reservoir.
- Building a berm can protect a base from flooding.
- Draining a channel can create a muddy movement obstacle.
- Redirecting water can improve or damage transportation networks.

Earthworks and channeling can therefore have major economic and military effects.

Consequence: water released above a low base disables every building it covers completely (§6.6); a berm higher than the water level of the source keeps it out. A farm cell under water produces nothing while it is flooded and loses no fertility (§8.2).

## 7.8 Sluice gates

A sluice gate is a building on a cell of a channel, or of a trench dug for one, that opens or closes water flow through that cell. The owner changes channel routing with one action instead of earthwork (§7.2).

- An open sluice passes water the way an opening under a head difference does in nature, by the orifice equation:

\[
Q=C_d\,A\sqrt{2g\,\Delta h}
\]

  where \(Q\) is the flow rate, \(A\) is the open area of the sluice, \(\Delta h\) is the difference between the upstream and downstream water levels, \(g\) is gravitational acceleration in game units, 7.0 levels per second squared (provisional: 9.81 m/s² with a level of 1.4 m, §3.2), and \(C_d\approx0.6\) (provisional) is the discharge coefficient of a sharp-edged opening. Flow slows as the two levels approach each other and stops when they are equal.
- A closed sluice stops flow through its cell and holds water on its upstream side. Held water remains part of the finite volume (§7.1), so closing a gate moves water without creating or removing it.
- **Placement.** A sluice spans a channel between two bank cells, like a dam. The two bank cells must be at the same elevation. The channel bed between them may slope.
- **Operation.** The owner opens and closes a sluice. An enemy spy that stands at it inside the owner's zone of control (§5.8) and has not been detected can also open or close it (§12.2). Any other enemy can only destroy it. Spies do not convert sluice gates: a sluice produces nothing, and operating it undetected already gives a spy full control of it.
- A sluice is a structure with a structural state (§6.5) and can be destroyed. Its hit points are open (§21). Undermining can collapse it. Destroying a closed sluice releases the held water at once. The released water flows along hydraulic head toward the lowest connected cells (§7.6), which is often the tunnel that undermined it.
- Gate state (open or closed, held volume) is world state and is recorded for rewind with the other channel states (§15.2).

Consequence: the owner can send water to farms or production sites, or divert it away from enemy tunnels, in one action. A closed gate turns the upstream water into a flood threat that an enemy triggers by destroying the gate, or a spy triggers by opening it, so the gate's protection and spy detection near it become defensive priorities.

## 7.9 Pumps

A pump is a building that lifts water from its cell to any higher level. Its flow rate, and whether the rate depends on the lift height, are open (§21). A pump is a structure and can be destroyed, which stops the lift.

Consequence: water can reach high ground and be lifted out of flooded tunnels, and every pump that does so is a target.

---

# 8. RESOURCE ECONOMY AND SUSTAINABILITY

## 8.1 Resource categories

Ordinary resources:

- Food.
- Timber.
- Stone.
- Metal.

Special resources:

- Time Crystals.
- Explosives, supplied to each spy when it is recruited (§12.4) and not held as a general resource inventory.

**Wild sources.** Players start with no resource stock and build their first city center at no cost (§5.8). Workers gather from wild sources on the map, with no building and no research, and carry what they gather to a city center (§5.8):

| Wild source | Resource |
|---|---|
| Foraging | Food |
| Wild forest | Timber |
| Stone outcroppings | Stone |
| Metal outcroppings | Metal |
| Time crystal outcroppings | Time crystals |

Wild sources pay for a player's first research at the city center (§11.3). How much each wild source holds is open (§21), and so is whether any wild source other than time crystal (§15.5) regrows.

**Resource buildings and storage.** Each ordinary resource has one building that extracts it, processes it, and stores it. There are no separate processing or storage buildings. Every resource building has a storage maximum, and a player's storage for a resource is the sum of the maxima of the buildings that hold it.

| Resource | Building | Section |
|---|---|---|
| Food | Granary | §8.3 |
| Metal | Mine, which also smelts | §8.6 |
| Stone | Quarry, which also cuts and dresses | §8.5 |
| Timber | Lumber mill, which also cuts and stores | §8.4 |

City centers also store every resource, but only a bare minimum of each, enough to start a settlement before it has resource buildings. The storage maximum of each resource building and the city center's bare minimum are open (§21).

**Drop-off.** A worker carries what it gathers to the nearest building that stores that resource: a city center or one of the resource's own buildings. Time crystals go to the nearest of the player's time towers; only a player with no time tower drops crystals at a city center (§15.7). If that building is full, the worker goes on to the next nearest, and so on.

**Managed production is researched.** Farming, tree planting, and the other managed ways of producing resources are research items that unlock their capabilities and buildings (§11.3). Until a player researches them, the player depends on wild sources.

## 8.2 Agriculture

Farms produce food. Each farm cell has a fertility \(F\), which is 1 on fresh land. Land whose fertility is below 1 is depleted. A farm cell's yield is

\[
Y=Y_{\max}\,m\,F
\]

where \(Y_{\max}\) is the yield of one cell of a standard farm on fresh land and \(m\) is the method's yield factor. The player chooses one of three methods for each farm:

| Method | Yield factor \(m\) | Fertility over \(t\) minutes |
|---|---|---|
| Standard | 1 | \(F_0e^{-0.01t}\): falls 1% per minute |
| Intensive | 2 | \(F_0e^{-0.02t}\): falls 2% per minute |
| Permaculture | 0.6, with yield capped at \(2Y_{\max}\) | \(F_0e^{+0.02t}\): rises 2% per minute |

\(F_0\) is the fertility when the method starts. All three methods change fertility by a fixed percentage per minute, so fertility follows an exponential curve.

**Farm size.** Every 7 cells that the slider of a granary (§8.3) adds, in the order it adds them, form one farm, worked by one worker; the last farm can have fewer than 7 cells. The worker takes each load to the granary nearest to it, one load per trip (§6.2). A farm costs the same amount of timber for every cell. The player chooses the method of the cells the slider adds; each farm has one method.

**Flat and hill cells.** A permaculture farm takes cells on flat ground and on hills. A standard or intensive farm takes only flat cells, unless the player sets the slider to take hills too: a hill cell of a standard farm yields half, and of an intensive farm a quarter, of what the same cell would yield on flat ground, until it would first need rebuilding; it then becomes barren and leaves the farm. A permaculture farm switched to standard or intensive treats its hill cells by this rule.

**Yield of a cell.** Each cell yields \(Y_{\max}\,m\,F\) on its own fertility \(F\), where \(Y_{\max}\) is the yield of one cell. A farm cell under water produces nothing while it is flooded and loses no fertility (§7.7). The value of \(Y_{\max}\) is open (§21).

**Rebuilding.** After a cell has yielded the rebuild amount of food, its worker rebuilds it at once and the rebuild costs timber; while the player has less timber than that, the cell yields nothing. A permaculture farm pays its rebuilding from its own timber bonus first and adds what is left to the player's timber. The rebuild amount, the rebuild cost and the building cost of a farm cell are open (§21).

**Fresh land, compared.** Yields as a multiple of a standard farm on fresh land:

| Minutes | Standard | Intensive | Permaculture |
|---|---|---|---|
| 0 | 1.00 | 2.00 | 0.60 |
| 17 | 0.84 | 1.42 | 0.84 |
| 30 | 0.74 | 1.10 | 1.09 |
| 60 | 0.55 | 0.60 | 2.00 (cap) |
| 69 | 0.50 | 0.50 | 2.00 |

- Permaculture overtakes a standard farm at 17 minutes, is well above it at 30 minutes, and at 60 minutes reaches the yield of an intensive farm on fresh land. It then stays at that cap.
- Intensive farming yields more than standard farming for the first 69 minutes.
- Land is barren when its fertility falls to 0.1. Intensive farming makes fresh land barren after 115 minutes, standard farming after 230 minutes.

**No natural recovery.** Land does not recover fertility on its own. An unfarmed cell keeps the fertility it was left at until permaculture or slash and burn (§8.4) restores it. Depleted land also slows trees planted on it by the same factor \(F\) that scales a farm's yield (§8.4).

**Restoring land.** Permaculture and slash and burn (§8.4) restore depleted land. Permaculture works as follows. The land's fertility rises 2% per minute from whatever level it was depleted to, barren land from 0.1. Until fertility has risen enough, the yield stays at permaculture's lower factor of 0.6: land depleted to 0.2 yields 0.12 at first and reaches the cap after 141 minutes.

**Timber bonus.** A permaculture farm also yields a small amount of timber every 15 minutes. The amount is open (§21).

Consequence: intensive farming suits a short match or a rush, standard farming a middle course, and permaculture a long match. Permaculture costs early food for later abundance and is one of the two ways, with slash and burn (§8.4), to bring depleted land back.

## 8.3 Granaries

The granary is the food building: farm workers bring their food to the nearest granary, and it stores food up to its storage maximum (§8.1).

**Size and farm slider.** A granary stands on 7 cells: one cell and its 6 neighbours. The player selects a granary and drags a slider that sets how many farm cells grow from it; while dragging, the screen shows the cells, the workers they need and the cost. Each cell the slider adds is the free cell closest to the granary, counted in cells, among the cells that touch the granary or a farm cell; among equally close cells, the first clockwise from east. Moving the slider back removes the farthest cells first. A free cell is bare ground: no building, wall, water, tree or other farm on it.

**Research.** Agricultural research happens at the university; each granary adds a parallel slot for it (§11.3). Two further agricultural items exist, each researched once (provisional): **irrigated fields**, after which farms beside water (§7.2) yield 30% more; and **improved seed**, after which farms yield 20% more. More items may follow (§21). The three farming methods remain distinct strategic choices; no research makes one replace another.

## 8.4 Timber and forestry

Timber is renewable through planting. The lumber mill cuts and stores timber, up to its storage maximum (§8.1).

**Planting.** Workers assigned to a lumber mill plant trees on the empty cells nearest the mill and work outward from it.

**Growth.** Tree growth is slow and follows real plantations, with one game minute standing for one year. The timber on a cell follows the Chapman–Richards curve, a standard forestry growth model:

\[
B(t)=B_{\max}\left(1-e^{-k\,t}\right)^3,\qquad k=\frac{G\,F}{30}\ \text{per minute}
\]

where \(t\) is the minutes since planting, \(B_{\max}\) is the most timber one cell can hold (open, §21), \(G\) is the player's growth multiplier from forestry research, 1 with none, and \(F\) is the cell's fertility (§8.2), 1 on fresh land and wild forest. A cell can be cut once \(k\,t\geq1\), so the harvest age is

\[
t_h=\frac{30}{G\,F}\ \text{minutes}
\]

With \(G=1\):

| Minutes since planting | Timber, share of \(B_{\max}\) |
|---|---|
| 30 | 25%: harvestable from here |
| 33 | 30%: growth is fastest |
| 57 | 62%: most timber per minute of growth |
| 60 | 65% |
| 100 | 90% |

Trees planted on depleted farmland grow more slowly. The cell's fertility \(F\) multiplies the growth rate exactly as it multiplies a farm's yield, so with \(G=1\) the harvest age is 30 minutes on fresh land, 60 minutes at \(F=0.5\), and 300 minutes on barren land (\(F=0.1\)). Growing trees do not change \(F\).

**Slash and burn.** Forest restores land only when it is burned instead of cut. Slash and burn is a forestry research item (§11.3). With it, a player can burn any forest cell that has reached its harvest age, including wild forest. Burning yields no timber. The ash raises the cell's fertility in proportion to the timber burned, scaled so that a forest burned exactly at harvest age gives fresh land:

\[
F_{\mathrm{burn}}=\frac{B}{B_h},\qquad B_h=B_{\max}(1-e^{-1})^3\approx0.25\,B_{\max}
\]

where \(B\) is the timber on the cell when it burns and \(B_h\) is the timber any cell holds at harvest age. The cell's fertility becomes \(F_{\mathrm{burn}}\), or stays at its old value if that is higher. Cutting the forest for timber leaves fertility unchanged.

| Forest age when burned | Timber, share of \(B_{\max}\) | Fertility after burning |
|---|---|---|
| Harvest age | 25% | 1.0, fresh land |
| 1.5 × harvest age | 47% | 1.9 |
| 2 × harvest age | 65% | 2.6 |
| 3 × harvest age | 86% | 3.4 |
| Wild old forest | about 100% | about 4.0 |

Age is counted in multiples of the harvest age because the curve is the same at every growth rate: a cell on barren land with no research reaches harvest age after 300 minutes and then gives fresh land like any other.

**Farming burned land.** Fertility above 1 falls under farming by the rates of §8.2, so a burned wild forest gives a boost that farming uses up:

| Method on burned wild forest (\(F=4.0\)) | Yield at first | Back to the yield of fresh land | Barren |
|---|---|---|---|
| Standard | 4.0× | after 139 min | after 369 min |
| Intensive | 8.0× | after 69 min (\(F=1\), 2×) | after 184 min |
| Permaculture | 2.0×, the cap, at once | never: fertility keeps rising | never |

Consequence: the starting wild forest is a choice between a large timber stock and a large food boost. Burning it early lets a player start farming at up to four times fresh fertility, and intensive farming then burns through that boost at the highest yield in the game. Replanted forest burned at harvest age only restores land to fresh; letting it grow two or three times longer before burning stores more fertility, at the cost of that time.

Wild forest follows the same curve with \(G=1\), so old wild forest holds close to \(B_{\max}\).

**Real basis.** The base harvest age of 30 years matches the usual rotation of radiata pine plantations in southern Australia [1]. Fully intensive eucalyptus plantations in Brazil are cut after about 8 to 10 years [2], which the research below approaches when all of it is combined.

**Forestry research.** Each item multiplies \(G\). A larger \(G\) shortens the harvest age and speeds growth along the whole curve; \(B_{\max}\) is unchanged.

| Research | Multiplies \(G\) by | Real basis |
|---|---|---|
| Fertilization | 1.39 | Unfertilized Brazilian eucalyptus stands grew about 28% less than stands under operational fertilization, 33 versus 46 m³/ha/yr [3] |
| Irrigation | 1.3 | Irrigation raised growth by about 30% across eight Brazilian sites [3] |
| Improved trees: orchard seed | 1.2 | Improved seed gives 10–30% more volume than unimproved stock [4] |
| Improved trees: clones (replaces orchard seed) | 1.4 | Clonal and full-sib deployment adds a further 10–40% [5] |

Irrigation acts only on cells beside water (§7.2), so it links forestry to water engineering.

| Research held | \(G\) | Harvest age |
|---|---|---|
| None | 1 | 30 min |
| Fertilization | 1.39 | 21.6 min |
| Fertilization, irrigation | 1.81 | 16.6 min |
| Fertilization, irrigation, orchard seed | 2.17 | 13.8 min |
| Fertilization, irrigation, clones | 2.53 | 11.9 min |

Consequence: cutting at the harvest age gives timber soonest, and cutting at about 1.9 times it gives the most timber per minute of growth. Research shortens both. Wild forest is a large stock that planting replaces only slowly until forestry research is in place.

Sources:
[1] FAO, Australian plantation rotations: https://www.fao.org/4/ac121e/ac121e03.htm
[2] FAO, eucalypt rotations by country: https://www.fao.org/4/x8423e/X8423E08.htm
[3] Stape et al. 2010, The Brazil Eucalyptus Potential Productivity Project: https://www.fs.usda.gov/rm/pubs_other/rmrs_2010_stape_j001.pdf
[4] Deployment of genetically improved loblolly pine, Journal of Forestry 2003: https://htmlscript.auburn.edu/ws-test-subdomain/nurserycoop/membersonly/meetings/ShortCourse/2015/13-Forest%20Genetics/Deployment%20of%20Genetically%20Improved%20-%20J.For.%202003.pdf
[5] Loblolly pine genetic gain studies, USDA Forest Service: https://research.fs.usda.gov/download/treesearch/62931.pdf
[6] McKeand, success of tree breeding in the southern US: https://bioresources.cnr.ncsu.edu/BioRes_10/BioRes_10_01_McKeand_Editorial_Success_Tree_Breeding_South_US_6490.pdf

The multipliers come from summaries of these papers, not full readings. A separate single-site Brazilian study found irrigation raised growth by 52%, so the 1.3 irrigation factor is the lower, multi-site figure. The source of the 10–40% clone gain was not confirmed. The multipliers are provisional. Recheck all four against the full papers before final balancing.

## 8.5 Stone and mining

Stone is obtained from finite deposits. The quarry extracts, cuts, dresses, and stores stone, up to its storage maximum (§8.1).

Mines extract metal ore (§8.6). Deposits have finite quantities. Every stone outcropping and every metal outcropping sits on a lode, and further deposits lie in pockets fully underground (§15.5).

**Deposit size.** A deposit is a group of prisms, and every mined prism yields the same amount of its resource: one load (§6.2). Deposits are small at the surface and grow geometrically with depth: a deposit at level \(-d\) is \(S_0\,2^{d}\) prisms, so one at −7 has 128 times as many prisms as a surface deposit and lasts 128 times as long. \(S_0=10\) prisms, so a deposit at −7 is 1,280 prisms; \(S_0\) and the ratio of 2 per level are provisional. Consequence: deep mining pays, at the cost of excavation, shoring timber, carrying the dug soil, and flooding risk (§6, §7.6).

Stone can be recovered through recycling, but not without loss.

## 8.6 Metal and smelting

Metal is obtained from ore through processing.

The mine extracts ore, smelts it into metal, and stores the metal, up to its storage maximum (§8.1). Mining and metal research happens at the university; each mine adds a parallel slot for it (§11.3). Two mining items exist, for stone and metal, each researched once (provisional): **faster mining**, after which mining a prism takes 30% less time; and **prospecting**, after which every underground cell within 2 cells of an open cell in the player's sight shows its material and deposit (§18.5). More items may follow (§21).

Metal deposits are finite, but metal can be recovered from destroyed or dismantled buildings.

## 8.7 Recycling

Metal and stone can be recycled, but each cycle loses some material. Both recover the same fraction:

\[
M_{n+1}=qM_n,\qquad q=1-\frac1e\approx0.632
\]

Recycling 100 of a material returns 63. Recycling those 63 again returns 40. Each cycle loses the fraction \(1/e\), the same share that any exponential decay in the game loses in one time constant.

**How to recycle.** A worker ordered to rubble, a dismantled building, or a scrapped glider mines it like a deposit (§6.2) and carries the recovered material to storage. It recovers the fraction \(q\) of the stone and metal in it. Mining rubble by a recycle order removes no prism: the rubble prism turns back into a plain prism of its material (§6.3). Any player's workers can recycle rubble.

Recycling never creates an infinite material loop.

## 8.8 Market

A market lets a player trade resources.

**Trade between players.** Two players who each have a market can make trade deals with each other: any exchange of resources both agree to. A deal between players has no slippage; its terms are whatever the two players accept.

**Making a deal.** A player opens one of its markets, chooses a market of another player, the resources and amounts that it gives and those that it asks for, and sends the offer. The other player sees the offer at that market and accepts it or refuses it. An offer ends when it is accepted, when it is refused, when its sender withdraws it, or 60 s after it was sent (provisional). The goods of both sides leave storage in the moment in which the offer is accepted, and the deal is then agreed. If one side does not hold its goods in that moment, the offer is not accepted and ends. A player can have one open offer to each other player. The goods of one side of an offer cannot be more than one trade carrier holds (`Q-GEN-043`). No offer can be made between two players while a lock of a trade embargo holds between them (Trade embargo, below).

**Trade carriers.** The goods of a deal travel. When a deal is agreed, each market sends a trade carrier with its side's goods toward the other market: a wagon on land and a boat on water. A carrier moves at 125% (provisional) of the speed that a unit has on the same ground: 2.5 cells per second on flat land, where a unit moves 2, and 5 cells per second in water, where a unit moves 4 (§10.5, §7.3, `Q-GEN-053`). Hills and mud change its speed by the factors that hold for a unit. Consequence: a carrier draws away from soldiers that follow it, and it takes their hits while it is within their range (§10.2): a carrier that passes a single on flat land and is followed by it leaves the single's range of 5 cells after 10 s. Its hit points and its capacity are open (§21). The two carriers set out together and meet on the way, about halfway; there they swap goods, and each returns to its own market. The deal is complete when both are back. If a carrier is destroyed before the two have swapped goods, the deal is cancelled: the other carrier turns back and returns the goods that it set out with to its market. If a carrier is destroyed after the swap, the other carrier goes on to its market. A carrier can be attacked, but only on an attack order: soldiers without orders do not attack it (§10.11). A destroyed carrier drops its load where it stood, and any player's workers can pick it up. No player gives a carrier orders, so a carrier is not a unit (§10.1).

**Trade embargo.** The destroyer of a carrier is the player whose attack, charge or mutant dealt the damage that destroyed it. A player whose carrier was destroyed by another player while it carried goods has lost goods, and gains the right to declare a trade embargo against the destroyer. It makes no difference whether the destroyer is a party to the deal. Each owner of a destroyed carrier gains its own right, so a player who destroys both carriers of a deal faces two rights. A player whose carrier was not destroyed gains no right and pays no changed price. A right lasts 60 s (provisional), and the player uses it by one order at one of its markets (`Q-GEN-054`).

From its declaration an embargo has these effects.

- **Increase.** For 10 minutes of match clock (§15.8) the destroyer pays the nonplayer market 1.5 times its shared prices when buying (provisional). Embargoes of several players against one destroyer multiply: two embargoes give 2.25 times (`Q-GEN-055`). Only the destroyer pays the increase, not its teammates (`Q-GEN-058`).
- **Discount.** For 10 minutes of match clock the player who declared pays the nonplayer market half its shared prices when buying (provisional), until what it has saved equals its loss. The loss is the value, at the shared prices of the moment of destruction, of the load that the carrier dropped, less the value of the part of that load that workers of the declaring player or of its teammates pick up. A player has at most one discount: a further embargo that it declares while a discount runs adds its loss to the amount and starts the 10 minutes again, and the factor stays one half (`Q-GEN-056`).
- **Lock.** For 30 minutes of match clock (provisional) the two players can make no deal with each other and cannot raise the cooperation level between them (§5.8, Teams and cooperation), and the destruction of a further carrier of the declaring player by the same destroyer gives no new right (`Q-GEN-057`).

Only the destruction of a carrier gives a right; damage that does not destroy it changes nothing. A carrier that no player's attack, charge or mutant destroyed, for example one that drowned or fell with collapsing ground, gives no right (`Q-GEN-068`). Both factors change buying prices only. The stated reason for this counter (§2.2): the nonplayer market charges a player who raided a trade more and makes good the loss of the raided player, so that raiding trade has a cost.

**Trade with the nonplayer market.** A market can also trade with a nonplayer market at prices that move with every trade. Each resource \(i\) has a price \(p_i\); its starting price is open (§21). Selling a resource lowers its price and buying one raises it, exponentially in the amount traded:

- Selling \(x\) units of resource \(A\) returns a value of \(\dfrac{p_A\left(1-e^{-\lambda x}\right)}{\lambda}\), and its price falls to \(p_A e^{-\lambda x}\).
- Spending that value \(V\) on resource \(B\) buys \(y=\dfrac{1}{\lambda}\ln\!\left(1+\dfrac{\lambda V}{p_B}\right)\) units, and its price rises to \(p_B e^{\lambda y}\).

\(\lambda\) sets how fast prices move; its value is open (§21). Each unit in a trade is priced after the units before it, so a large trade gets a worse average rate than a small one: this is the slippage. Trading timber for metal lowers the price of timber and raises the price of metal for the next trade.

**Shared prices, no drift.** Every player who has a market sees and trades at one shared set of nonplayer prices, multiplied by the factors of a trade embargo for a player to whom they apply. Prices change only through trades. They never drift back toward a starting value.

Consequence: the nonplayer market converts a surplus into a shortage at a falling rate, so repeated one-way trades get steadily worse. A resource one player dumps stays cheap for every player until someone buys it back up. Trade between players has no such loss, which rewards making deals.

---

# 9. POPULATION AND WORKERS

## 9.1 Worker population

Workers perform the economic and construction tasks.

Their functions include:

- Gathering resources.
- Transporting resources.
- Constructing buildings.
- Repairing structures.
- Excavating tunnels.
- Moving dug soil.
- Depositing fill.
- Maintaining infrastructure.
- Supporting agricultural and mining operations.

**Workers on one structure.** Any number of workers can build or repair one structure. Each works from a cell that shares a side with it, so up to 2 workers work on one cell of a straight wall from each side (§5.7). The time divides by the number of workers.

**Hit points and fighting.** A worker has 100 hit points (provisional) and can attack when ordered to, at a single's range of 5 cells (§10.2). Its damage is the highest at which a worker still loses a one-on-one fight to every soldier unit: just below a single's 10 per second, 9 per second as a starting value (provisional). Its damage has no damage type, so no resistance reduces it. Without an order to attack, a worker under attack runs away (§9.4).

## 9.2 Housing

City centers house population (§5.8), so a new settlement can grow before it has towers. Lower tower levels house workers and soldiers.

Each tower contributes to the player's population cap according to its height and housing rule.

The top tower position holds one unit, which is housed there (§4.4).

**Population count.** Every soldier, worker and spy counts as one toward its owner's population cap. A disguised spy in an enemy's zone of control does not show in that enemy's population count, although the enemy sees it as one of its own workers (§12.2). A combined unit counts as the number of soldiers it is made of, so a 2 Melee · 2 Magic · 2 Ranged unit counts as 6. Merging and splitting never change a player's population. A mutant still counts its soldiers against its maker's cap until it reverts or dies.

**No fixed population cap.** Population is limited only by housing, and housing comes from towers and city centers. Towers, walls, and gates are built of stone (§4.2), and stone is finite: deposits run out (§8.5) and recycling loses 37% each time (§8.7). The stone on the map therefore limits every player's population and the length and height of walls together. A player chooses how to split its stone between towers, which house population, and walls, which enclose territory.

Consequence: a base cannot grow without end. As walls are broken and rebuilt from their rubble, stone is lost, so late in a long match a player can afford less wall than before and its borders draw in. The map's total stone sets the largest possible population, so map generation (§3.2) sets it too, and the server's performance must be designed for that number. Map generation places enough stone for about 300 population per player if spent on towers only (provisional), up to 2,400 units in a match of 8 players. A measurement of how many units a low-performance computer can simulate will confirm or change this number (§21).

## 9.3 Population loss and the population cap

Destroying a tower reduces population cap.

Existing workers and soldiers do not die when the population cap falls. Recruitment of workers, soldiers and spies stops until population is back under the cap.

## 9.4 Workers without orders

The automatic assignment gives work to the workers that have no order of the player, so that the player's economy produces as much as it can. It never changes what the player ordered.

**Assigned and free workers.** A worker is assigned when the player gave it an order that names its work: a source to gather from, a farm, a structure to build or to repair, a volume to dig or to fill, a recycle order, a kind of work by the switch order (below), or a rally point on a source (§18.10). An assigned worker keeps that work until the work is complete or the player gives it another order. The automatic assignment never moves an assigned worker. Every other worker is free: a newly recruited worker without such a rally point, a worker whose assigned work is complete, and a worker that the player released with the release order (§18.10). A free worker is idle while it has no work and is not walking to work (`Q-GEN-048`).

**Assigned gathering and farming.** An assigned worker that gathers or farms repeats its work until the source is empty. It then moves to the nearest source of the same resource that it can see and stays assigned to that resource. When it sees none, it becomes free.

**Jobs.** A job is a piece of work that the player queued with a drawing tool or a build order and gave to no worker: building, repairing, digging, filling or recycling (§18.9). Open jobs are given out in the order in which they were queued. A job that lacks a resource or that no worker can reach is a blocked job: it is set aside and tried again every 10 s (provisional), and the next job of the queue is given out.

**Supply.** The automatic assignment counts, for food, timber, stone, metal and time crystals, the supply of the player in loads (§6.2). It counts every 2 s (provisional) and whenever a worker becomes free:

\[
\text{supply}=\text{stock}+\text{delivered}-\text{demand}
\]

Stock is the amount of the resource in the player's storage. Delivered is the amount that the player's workers carried into storage in the last 60 s (provisional). Demand is the cost in that resource of everything that the player has queued and not yet paid: jobs, units in production queues and research items. The resource with the lowest supply is the resource needed most. A resource is left out of the count while its storage is full, while no source of it with a free work place lies within reach (below), and while the player has switched it off in the priority list (below).

**What a free worker does.** At each count the free workers are handled one after another, the worker created first coming first. Each does the first of these that applies:

1. A worker under attack runs to the nearest tower or city center of its player.
2. A worker that finished a construction job less than the idle time ago waits (After construction, below).
3. A worker that has no work takes the first open job of the queue that has a free work place (§9.1) and whose resources are in storage, while fewer than 50% of the player's free workers (provisional) are on jobs (`Q-GEN-049`).
4. A worker that has no work goes to the resource needed most: to the nearest source of it within reach that has a free work place. For food it takes a farm of the player that no worker works before it forages. The supply of that resource then rises, for this count, by what one worker of that resource delivered on average in the last 60 s, or by one load if none delivered, so that the workers handled in one count spread over the resources.
5. A worker for which none of these applies stays idle. The interface shows the number of idle workers.

**Rebalancing.** A free worker that the automatic assignment sent to a resource can be sent to another by it. At each count, if the highest supply is more than 20 loads (provisional) above the lowest, one free worker changes from the resource with the highest supply to the resource with the lowest: among the free workers of the first resource, the one nearest to a source of the second, after it has delivered the load that it carries. At most one worker changes at each count. A free worker on a job stays on it until the job is complete or blocked (`Q-GEN-050`).

**Reach.** The automatic assignment sends a worker only to a source that lies in the player's zone of control (§5.8) or within 30 cells (provisional) of a building of the player that stores the resource, and never to a source in an enemy's zone of control. An order of the player can send a worker to any source (`Q-GEN-051`).

**Priorities.** The player sets an order of priority among kinds of work: building, digging, and each of the five resources. Among resources of equal supply, the one higher in the list is needed most. Among resources whose supply is below 0, which are those that queued work waits for, the one higher in the list is needed most, whatever their supplies. The player can switch a kind of work off in the list; the automatic assignment then sends no free worker to it (`Q-GEN-052`).

**Switch order.** One order of the player sends one worker to the kind of work at the top of the priority list. The worker sent is an idle one if there is any; otherwise, among the free workers that gather or farm, the one that delivered the least in the last 60 s (provisional). It finds the nearest source of that work and starts, and it is then assigned to that kind of work. The switch order never sends an assigned worker.

**After construction.** A worker that finishes a construction job and has no other construction job waits idle for a set time (open, §21), so that the player can give it a new construction job nearby. During that time it is a free worker that is idle (step 2 of What a free worker does, above); when the time has passed, the automatic assignment gives it work.

Consequence: a player whose timber supply is high and whose food supply is the lowest sees every new worker and every idle worker go to farms, and one free timber worker change to food every 2 s until the two supplies are within 20 loads of each other. A worker that the player sent to a lumber mill by hand stays there. The automatic assignment builds nothing by itself: it mans the farms, sources and jobs that exist.

---

# 10. MILITARY UNITS AND COMBAT

## 10.1 Three base unit types

A **soldier** is one Melee, Ranged or Magic fighter. A **unit** is anything a player selects and orders as one body: a soldier unit of 1 to 6 soldiers, a worker, or a spy. **Hit points** are the damage a unit or structure can take before it dies or falls.

The military has three base unit types: Melee, Ranged, and Magic.

Each type defeats one other type and loses to the third, in a cycle:

- Ranged defeats Melee.
- Melee defeats Magic.
- Magic defeats Ranged.

## 10.2 Damage types and resistance

Each base type deals one damage type and resists the damage type of the type it defeats:

| Type | Deals | Resists |
|---|---|---|
| Ranged | Ranged damage | Melee damage |
| Melee | Melee damage | Magic damage |
| Magic | Magic damage | Ranged damage |

Resistance \(r=0.33\) is the fraction of incoming damage of a resisted type that each resisting soldier blocks. Resistance stacks: a unit with \(k\) soldiers that resist a damage type takes

\[
d(1-r)^k
\]

from an attack of damage \(d\) of that type, and full damage \(d\) from a type it does not resist. One Melee soldier takes 67% of magic damage, two take 45%, three take 30%.

The winner of a base matchup wins because it resists the loser's damage. In a one-on-one fight between two singles with equal hit points and damage, the winner keeps fraction \(r\), 33%, of its hit points.

**Hit points and damage.** Every soldier of every type has 100 hit points and deals 10 damage per second (provisional). These are starting values. Testing is expected to lower the damage per second so that fights last long enough to be played: at 10 per second, two singles settle a fight in about 10 s. Any change keeps the symmetry rule below.

**Hits.** A unit deals its damage in separate hits. Each attack of a unit is a row of strikes. A strike is the act that brings one hit to the target: a Melee soldier swings its whip, a Magic soldier forms and throws its blast, a Ranged soldier aims and shoots its arrow. A strike takes the strike time \(t_{\mathrm{strike}}=0.5\) s (provisional), which is the same for every unit and every damage type (`Q-GEN-041`). The first strike of an attack starts in the tick in which the unit has its target in range. The hit lands in the tick in which the strike ends, and in that tick the drawing shows the whip striking, the blast hitting or the arrow touching the target. Each further strike starts \(t_{\mathrm{hit}}\) seconds after the start of the strike before it. \(t_{\mathrm{hit}}=1\) s (provisional) and is the same for every unit, so the first hit of an attack lands 0.5 s after the target came into range and each attack then deals one hit of 10 damage every second. A hit deals the damage per second times \(t_{\mathrm{hit}}\), before resistance. Testing tunes both times (§21); \(t_{\mathrm{strike}}\) is never above \(t_{\mathrm{hit}}\). A strike that has started cannot miss: its hit lands also when the target has left the range before the strike ends. A strike is broken off, and its hit does not land, when the attacking unit dies or receives another order or another target before the strike ends. Hits that land in the same tick all land, also the hit of a unit that another hit of that tick kills.

**Fight results in this document.** Every fight result this document states, in this section, in §5.7, §10.3, §10.7, §10.8 and §10.10 and in `docs/matchups.html`, is computed for damage dealt as an even flow, which is what hits approach as \(t_{\mathrm{hit}}\) becomes short. With hits, a fight that the even flow decides by less than one hit can end differently, or with both units dead. The results are computed again with the provisional \(t_{\mathrm{hit}}\) and \(t_{\mathrm{strike}}\) (task `PP3-50` of `PLAN.md`) and each time one of them changes (§21), and the text is changed wherever a winner changes.

**Range and movement.** A one-soldier unit has a range of 5 cells and moves 2 cells per second. Melee soldiers fight with whips that reach as far as the other types' weapons, so all three types share one range. Range grows by 0.4 cells for each soldier beyond the first:

\[
R_{\mathrm{attack}}(n)=4.6+0.4\,n
\]

5 cells for 1 soldier, 5.8 for 3, 7 for 6. Range counts cells (§3.2): a target is in range when its cell lies at most \(R_{\mathrm{attack}}\) steps away. Every unit moves at the same speed whatever its size. Going uphill a unit moves at 61.8% of that speed and going downhill at 161.8% (§10.5).

**Range head start.** When a smaller unit walks up to a larger one, the larger unit starts its first strike first, earlier by the range difference divided by the speed at which the smaller one approaches: 0.2 s per soldier of difference on flat ground. Both units have the same strike time, so the first hit of the larger unit lands earlier by the same time. Fights between equal sizes run as the one-on-one exchange described here, and the hit points the winner keeps are the hit points it has after the fight. The step of 0.4 cells is set so that the head start changes none of the 195 fights in which a smaller unit beats a larger one (§10.3). The closest of them are three 5-soldier against 6-soldier fights, such as 3 Magic · 2 Ranged against 2 Magic · 4 Ranged, which the smaller unit wins by 0.217 s. On flat ground any step up to 0.43 cells keeps all 195; at 0.5 cells these three flip, and at 1 cell nine flip. The limit scales with approach speed: a unit approaching uphill (61.8% speed) keeps them only up to about 0.27 cells, and through mud (50%) only up to 0.22, so at 0.4 these three fights can flip when the smaller unit attacks uphill or through mud. This is accepted: an attacker can choose its approach.

**Symmetry.** Every rule treats the three types the same way. Rotating the type names through the cycle (Ranged to Melee, Melee to Magic, Magic to Ranged) maps every fight to another fight with the same winner and the same remaining hit points. Any new rule must keep this property.

**Why \(r=0.33\).** Resistance must stay below \(\frac13\) for every unit of 2 or 3 soldiers to beat every smaller unit. At \(r=\frac13\) each same-type triple ties with the same-type dual of the type that beats it, and above \(\frac13\) the dual wins: two stacked resistances outlast the triple's extra hit points.

## 10.3 Unit merging and mixed duals

Friendly units can merge into one stronger combined unit. Merging exchanges unit count for individual power.

**Mixed duals.** Two soldiers of different types merge into one of three mixed duals:

| Mixed dual | Deals | Resists | Weak to |
|---|---|---|---|
| Melee-ranged | Melee and ranged damage | Magic and melee damage | Ranged damage |
| Melee-magic | Melee and magic damage | Magic and ranged damage | Melee damage |
| Magic-ranged | Magic and ranged damage | Ranged and melee damage | Magic damage |

A mixed dual:

- Has double the hit points of a single.
- Keeps both resistances of the two soldiers it is made from.
- Keeps the attacks of both soldiers, so it deals both damage types.

**Same-type duals.** Two soldiers of the same type merge into Ranged-ranged, Melee-melee, or Magic-magic. A same-type dual has double hit points, two attacks of its type, and its type's resistance twice, stacked. It fights exactly as two singles of that type fighting together, held in one body.

**Matchups.** The cycles that follow from resistance are shown in the diagram below.

![Unit matchup cycles](docs/unit-matchups.svg)

- **Base cycle:** Ranged defeats Melee, Melee defeats Magic, Magic defeats Ranged.
- **Mixed dual cycle:** Melee-ranged defeats Melee-magic, Melee-magic defeats Magic-ranged, Magic-ranged defeats Melee-ranged. In each of these fights the winner resists both of the loser's damage types and the loser resists only one of the winner's.
- **Same-type dual cycle:** Ranged-ranged defeats Melee-melee, Melee-melee defeats Magic-magic, Magic-magic defeats Ranged-ranged, following the base cycle.
- **Dual against single:** every dual, mixed or same-type, defeats every single one-on-one. A same-type dual against a single of its counter type is the closest fight. Example: Melee-melee deals \(2d(1-r)\) to a Ranged soldier and takes \(d\), and keeps 63% of its hit points.
- **Counter:** each mixed dual lacks resistance to exactly one damage type. Two soldiers of that type defeat it, either as two singles or as one same-type dual. Ranged counters Melee-ranged, Melee counters Melee-magic, and Magic counters Magic-ranged. Against two soldiers of either other type, the mixed dual still wins.
- **Same-type dual against mixed dual:** a same-type dual defeats only the mixed dual it counters and loses to the other two. Ranged-ranged defeats Melee-ranged and loses to Melee-magic and Magic-ranged.

**Rule for any two units of equal size.** Add up the damage each unit deals per attack round, which is one hit of each of its attacks, after the enemy unit's stacked resistance. The unit with the higher total wins, because both have equal hit points. Example: Magic-magic against Melee-ranged. Magic-magic deals two magic attacks, each reduced once by the Melee soldier's resistance: \(2(1-r)=1.34d\). Melee-ranged deals one melee attack in full and one ranged attack reduced twice by Magic-magic's two resistances: \(d+(1-r)^2d=1.45d\). Melee-ranged wins and keeps 8% of its hit points.

**Full matchup list** at \(r=0.33\). Each row lists every unit that the row's unit beats, with the percentage of hit points it keeps after the fight, and every unit it loses to.

| Unit | Beats (hit points the unit keeps) | Loses to |
|---|---|---|
| **Ranged** | Melee (33%) | Magic, every dual, and every triple |
| **Melee** | Magic (33%) | Ranged, every dual, and every triple |
| **Magic** | Ranged (33%) | Melee, every dual, and every triple |
| **Ranged-ranged** | Ranged (75%), Melee (89%), Magic (63%), Melee-melee (55%), Melee-ranged (28%) | Magic-magic, Melee-magic, Magic-ranged, and every triple |
| **Melee-melee** | Ranged (63%), Melee (75%), Magic (89%), Magic-magic (55%), Melee-magic (28%) | Ranged-ranged, Melee-ranged, Magic-ranged, and every triple |
| **Magic-magic** | Ranged (89%), Melee (63%), Magic (75%), Ranged-ranged (55%), Magic-ranged (28%) | Melee-melee, Melee-ranged, Melee-magic, and every triple |
| **Melee-ranged** | Ranged (70%), Melee (83%), Magic (80%), Melee-melee (33%), Magic-magic (8%), Melee-magic (20%) | Ranged-ranged, Magic-ranged, and every triple |
| **Melee-magic** | Ranged (80%), Melee (70%), Magic (83%), Ranged-ranged (8%), Magic-magic (33%), Magic-ranged (20%) | Melee-melee, Melee-ranged, and every triple |
| **Magic-ranged** | Ranged (83%), Melee (80%), Magic (70%), Ranged-ranged (33%), Melee-melee (8%), Melee-ranged (20%) | Magic-magic, Melee-magic, and every triple |

Among the six duals, each mixed dual wins 3 and loses 2, and each same-type dual wins 2 and loses 3. No two different units tie.

A mixed dual defeats the two same-type duals whose damage it resists, and loses to the one whose damage it does not resist. A same-type dual defeats the mixed dual that does not resist its damage type, and the same-type dual it beats in the base cycle.

Consequence: a mixed dual beats more matchups than a same-type dual, and a same-type dual is the merged answer to one specific mixed dual. A player answers an enemy mixed dual with two soldiers of the one damage type it does not resist, as singles or as a same-type dual, or with the mixed dual that defeats it in the mixed dual cycle.

**Triples.** Three soldiers merge into one of ten triples:

- Three of one type: Melee-melee-melee, Magic-magic-magic, Ranged-ranged-ranged.
- Two of one type and one of another: Melee-melee-magic, Melee-melee-ranged, Melee-magic-magic, Magic-magic-ranged, Melee-ranged-ranged, Magic-ranged-ranged.
- One of each type: Melee-magic-ranged.

A triple has triple the hit points of a single, keeps the attacks of all three soldiers, and has every resistance its soldiers have, stacked per soldier: Magic-magic-ranged resists ranged damage twice and melee damage once. A triple has height 2 (§5.5), so it cannot pass a height-1 gate.

Every triple beats every single and every dual. Among triples, each triple beats every triple not listed in its Loses to column:

| Triple | Resists | Loses to |
|---|---|---|
| **Magic-magic-magic** | ranged ×3 | Melee-melee-melee, Melee-magic-magic, Melee-melee-magic, Melee-melee-ranged, Melee-magic-ranged |
| **Melee-melee-melee** | magic ×3 | Ranged-ranged-ranged, Magic-ranged-ranged, Melee-melee-ranged, Melee-ranged-ranged, Melee-magic-ranged |
| **Ranged-ranged-ranged** | melee ×3 | Magic-magic-magic, Magic-magic-ranged, Magic-ranged-ranged, Melee-magic-magic, Melee-magic-ranged |
| **Magic-magic-ranged** | melee, ranged ×2 | Magic-magic-magic, Melee-melee-melee, Melee-magic-magic, Melee-melee-magic, Melee-magic-ranged |
| **Magic-ranged-ranged** | melee ×2, ranged | Magic-magic-magic, Magic-magic-ranged, Melee-magic-magic, Melee-melee-magic, Melee-magic-ranged |
| **Melee-magic-magic** | magic, ranged ×2 | Melee-melee-melee, Melee-melee-magic, Melee-melee-ranged, Melee-ranged-ranged, Melee-magic-ranged |
| **Melee-melee-magic** | magic ×2, ranged | Melee-melee-melee, Ranged-ranged-ranged, Melee-melee-ranged, Melee-ranged-ranged, Melee-magic-ranged |
| **Melee-melee-ranged** | magic ×2, melee | Ranged-ranged-ranged, Magic-magic-ranged, Magic-ranged-ranged, Melee-ranged-ranged, Melee-magic-ranged |
| **Melee-ranged-ranged** | magic, melee ×2 | Magic-magic-magic, Ranged-ranged-ranged, Magic-magic-ranged, Magic-ranged-ranged, Melee-magic-ranged |
| **Melee-magic-ranged** | magic, melee, ranged | nothing |

Properties of the triples, at \(r=0.33\):

- **Melee-magic-ranged loses to nothing** of three soldiers or fewer. It resists all three damage types, so every attack against it is reduced, and it deals all three damage types.
- **Every other triple** beats 4 of the other 9 triples and loses to 5, one of which is Melee-magic-ranged. Stacked resistance makes the second and third soldier of a type add a resistance as well as an attack, so no shape of triple is stronger than another.

Consequence: apart from Melee-magic-ranged, the choice of triple is a choice of counter, not of strength. Melee-magic-ranged is the strongest unit of three soldiers or fewer and has no counter at that size by design: it is meant to be powerful. Its limits are its cost of three soldiers in one body, and its height of 2, which needs height-2 gates and tunnels.

**Units of 4 to 6 soldiers.** A controllable unit holds at most 6 soldiers. A merge of more than 6 soldiers makes a mutant (§10.10). Every mix of the three types is allowed: 15 mixes of 4 soldiers, 21 of 5, and 28 of 6, for 83 units in total across all sizes. The same rules apply at every size: hit points and attacks add up, and resistance stacks per soldier. A unit of 4 or 5 soldiers has height 2, and a unit of 6 soldiers has height 3 (§5.5). Large units are written by soldier count, for example 2 Melee · 2 Magic · 2 Ranged.

**Counters can beat larger units.** Up to 3 soldiers, every larger unit beats every smaller unit. From 4 soldiers up, a smaller unit of the right counter type can beat a larger one, because stacked resistance cuts damage faster than extra soldiers add it. Each extra resisting soldier multiplies the damage let through by 0.67, while one extra attacking soldier adds only \(\frac1n\) more damage. Example: 6 Magic against Melee units of each size:

| 6 Magic vs | Magic damage let through | Winner | Winner keeps |
|---|---|---|---|
| 3 Melee | 30% | 6 Magic | 17% |
| 4 Melee | 20% | 4 Melee | 55% |
| 5 Melee | 13.5% | 5 Melee | 81% |

Across all sizes, standing still from the start of the fight, a smaller unit beats a larger one in 195 of the fights between different sizes (all 195 also when it must first walk into range on flat ground, §10.2): 9 at 4 vs 3, 3 at 5 vs 3, 45 at 5 vs 4, 12 at 6 vs 4, and 126 at 6 vs 5. No smaller unit beats a larger unit that is twice its size or more.

Consequence: size alone does not decide a fight between large units. A player facing a large unit of one type answers it with a smaller unit stacked with resistance to that type. A large unit of one type is close to immune to the damage type it resists: 6 Melee take 9% of incoming magic damage.

**Records within each size.** Wins against the other units of the same size:

In this table, "A beats B" refers to the base cycle: Ranged beats Melee, Melee beats Magic, Magic beats Ranged.

| Size | Wins against the other units of the same size |
|---|---|
| 4 (14 enemies) | 8: one soldier of each type plus one extra, or 3 of a type plus 1 of the type that beats it. 7: 2 + 2 of two types. 6: 4 of one type, or 3 of a type plus 1 of the type it beats. |
| 5 (20 enemies) | 13: 2 · 2 · 1 of all three types. 11: 3 of a type plus 2 of the type that beats it. 10: the other mixes. 8: 5 of one type, or 4 of a type plus 1 of the type it beats. |
| 6 (27 enemies) | 27: 2 Melee · 2 Magic · 2 Ranged. 15 to 17: 3 · 2 · 1 of all three types. 11 to 14: the other mixes. 10: 6 of one type. |

- **2 Melee · 2 Magic · 2 Ranged beats every other unit of every size, by design.** It is meant to be the most powerful unit in the game. It plays the role at size 6 that Melee-magic-ranged plays at size 3, which beats every unit of 3 soldiers or fewer but no larger unit.
- **A unit of one type is the weakest of its size**, because it resists only one damage type.

**Fight reference.** `docs/matchups.html` lists every fight between all 83 units of 1 to 6 soldiers, with the hit points the winner keeps. Open it in a browser; GitHub shows only its source. The cards below cover units of 1 to 3 soldiers:

- [Singles](docs/cards-singles.svg)
- [Duals](docs/cards-duals.svg)
- [Triples](docs/cards-triples.svg)

**Costs of merging:**

- Fewer individual units.
- Less territorial coverage.
- Fewer towers can be garrisoned.
- Reduced ability to flank or occupy multiple positions.
- Unit height rises by 1 for every 3 soldiers merged. Taller units need taller gates and tunnels (§5.5).

## 10.4 Tower garrisons

One unit of any size holds the top position of each tower and fires its weapon (§4.5). Workers and soldiers are housed in the lower levels (§4.4). The unit in the top position is the tower's garrison. Units in the lower levels are housed units.

## 10.5 Military movement

Units can travel by land, through tunnels, through channels where appropriate, and by glider.

Every unit moves 2 cells per second on flat ground, whatever its size. A step to a neighbouring cell 1 level higher or lower can be walked; a difference of 2 levels or more is a cliff, which no path crosses. Every step goes to one of the 6 neighbouring cells and is one cell width long. A route that does not run along a row or a slanted direction steps between two of them and is up to 15.5% longer than the straight distance. A unit's route is a fastest route: no other route between the same two cells takes less time (`Q-GEN-075`, answered in `docs/decisions/2026-12-12-hex-switch.md`, section 6). Going uphill a unit moves at \(1/\varphi\approx61.8\%\) of its flat speed, 1.236 cells per second, and going downhill at \(\varphi\approx161.8\%\), 3.236 cells per second (provisional; \(\varphi\) as in §3.2). The two factors multiply to 1. Over equal distances up and down, the average speed is \(2/\sqrt5\approx89.4\%\) of flat speed, 1.789 cells per second.

**Room on open ground.** Each unit stands on one cell, whatever its size, and a cell holds at most one standing unit. A player's own units and its teammates' units pass through each other's cells but do not stop there; enemy units block each other, as on wall tops (§5.1). Whether units larger than a given size take more than one cell and block by size is open (§21).

**Falling.** A unit whose ground is dug away, slides or caves in falls to the ground below it. A fall of 1 level does no damage (provisional). A unit that falls or jumps 2 levels or more loses 5% of its maximum hit points for each level it falls, the first level included. The same rate applies to every fall: from a broken ladder (§5.6), a glider hitting a wall (§13.5), a jump from a wall top (§5.1), or ground that gives way. A unit jumps only from a wall top (§5.1); it never jumps down a cliff. Climbing a ladder has its own speed (§5.6).

Movement must account for terrain state.

Ordinary land, mud and water have different movement speeds (§7.3, §7.5); a flooded tunnel is water (§7.6).

## 10.6 Line of sight and fog of war

Line of sight decides what a player can see of the enemy. An enemy unit or structure appears on a player's map only while it lies within the sight radius of one of the player's units or structures and the straight line between them is not blocked.

Teammates share sight: each sees what any of them sees (§5.8).

**Sight radius.** An observer sees out to

\[
R_{\mathrm{sight}}=R_0+h
\]

cells, counted as steps between neighbouring cells (§3.2), where \(R_0\) is the base sight radius of the observer's type and \(h\) is the observer's height above the ground it looks at: the level of the ground the observer stands on, plus the height of the tower level or wall top it stands on, minus the level of the ground in the cell looked at. Where that ground is as high as the observer or higher, \(h=0\): the observer sees out to \(R_0\) toward it and no farther. Each level the observer stands above the ground it looks at adds one cell of sight radius toward that ground. A sight radius of \(R\) reaches every cell at most \(R\) steps away, along a row and across the rows alike, so over level ground the area seen is a hexagon. Higher ground between the observer and a cell hides that cell (Blocking, below). Example: a unit standing on level −5 in a cavern sees farther across floors at −6 and −7; a unit on +6 gains nothing toward a rise of +7 in front of it and does not see past it.

**Base sight radii.** Workers have \(R_0=5\) and spies 10, twice a worker's. A soldier unit sees 1 cell beyond its range (§10.2): \(R_0=5.6+0.4\,n\), 6 for 1 soldier, 6.8 for 3, 8 for 6. Towers see \(6+h\) (§4.3). Buildings that do not fire see 5 cells, as far as the workers who staff them. Building sight follows three rules:

- **Occupied building.** A building with workers or units inside sees as far as its occupant with the longest sight: 5 for a worker, 10 for a spy, range + 1 for a soldier unit. This holds anywhere, inside an enemy base included.
- **Empty building in the zone.** An empty building inside its owner's zone of control (§5.8) sees 5 cells, but only cells inside that zone: it never sees past the player's walls.
- **Empty building outside every zone.** Sees nothing.

Towers follow only their own rule, not the three above: a tower with a unit in its top position sees its full \(6+h\), beyond the walls too (§4.3), and a tower with no unit there sees nothing, in the zone or not, whoever is housed inside. Walls never have sight (§5.1).

**Blocking.** Sight is blocked by terrain and structures that rise above the straight line between observer and target, so a higher observer looks over walls that block a lower one. The line from the observer to a cell passes through the cells of the straight hex line between their centres, and the cell is seen if no cell on that line rises above it (`Q-GEN-074`). A unit sees another unit if the line from its eye to the other unit's eye is clear; the ground of a cell is seen by the line from the eye to that ground (`Q-GEN-084`).

**Hidden positions.**

- Units inside a structure, such as workers and soldiers in a tower's lower levels, are not visible. The enemy sees only the structure. A tower's garrison is visible. A spy inside an enemy structure is the exception (§12.2).
- Units underground are not visible from the surface. An underground observer sees through open space only, out to its sight radius by the rule above. An underground cell's material and deposit become known when an open cell beside it is in sight (§18.5).

**Map states.** For each player, every surface cell and every underground prism is in one of three states:

| State | Meaning | What the player sees |
|---|---|---|
| Black | Never seen | Nothing, not even terrain |
| Fog | Seen before, not in sight now | Terrain and structures as they were when last seen; no units |
| Visible | In sight now | Everything |

The map starts black for every player except the cells in sight of the player's starting glider and its workers (§5.8).

**Towers fire exactly as far as they see.** A tower's range equals its sight, \(6+h\) (§4.3).

Consequence: height buys sight as well as range, so towers and hills serve as observation posts. Soldiers inside towers and underground are invisible to the enemy, so a player can hide the size and make-up of an army. Intelligence (§10.7) counts only what a player has seen.

## 10.7 Intelligence

Intelligence technology, researched at the university (§11.3), counts the enemy units a player has seen and recommends a counter army in the combining center interface (§11.2). It has no upgrades: the count stays exact and covers only what the player has seen.

**Counting.**

- Each enemy unit is counted once, the first time it enters the player's sight, under its composition, such as 2 Melee · 1 Ranged. Seeing the same unit again does not add to the count.
- A counted unit leaves the count when the player sees it die, or sees it merge into a larger unit. The larger unit is then counted as a new unit.
- A unit that dies, merges, or is converted out of the player's sight stays in the count.
- Only enemy soldiers are counted. Workers, and spies disguised as workers (§12.2), are not.
- Before the player researches intelligence, only the player's spies record what they see. When the research finishes, everything the spies recorded enters the count. From then on, every unit, building, and tower of the player reports what it sees to the count, spies included (§12.2).
- Each count entry shows how long ago a unit of that composition was last seen.

**Recommendation.** For each counted enemy unit, the recommendation picks the unit with the fewest soldiers that beats it in the fight model of §10.2, with ties broken by the most hit points kept. No unit beats 2 Melee · 2 Magic · 2 Ranged, and one of its own kind only ties it, so the recommendation answers it with two of its own kind. The interface lists the recommended units and their numbers, the total Melee, Magic, and Ranged soldiers they need, and which counted enemy units each one answers.

Example. The count holds 4 × 3 Ranged, 2 × Melee-magic-ranged, and 1 × 2 Melee · 2 Magic · 2 Ranged. The recommendation is:

| Counted enemy unit | Recommended answer | Hit points kept |
|---|---|---|
| 3 Ranged × 4 | 3 Magic × 4 | 70% |
| Melee-magic-ranged × 2 | 2 Melee · 1 Magic · 1 Ranged × 2 | 50% |
| 2 Melee · 2 Magic · 2 Ranged × 1 | 2 Melee · 2 Magic · 2 Ranged × 2 | — |

Soldiers needed: 8 Melee, 18 Magic, and 6 Ranged.

The recommendation uses one-on-one fight results. It does not account for terrain, towers, or units fighting together.

Consequence: the recommendation is only as correct as the player's sight. A defender who keeps soldiers in towers or underground shows a smaller or different army and leads the attacker's intelligence to recommend the wrong counter. A player improves the count with scouting, high observers, and spies.

## 10.8 Field merging and splitting

A player can select a group of units anywhere on the map and regroup its soldiers into new units, by merging units, splitting them, or both.

**Rules.**

- The combining center forges a unit in 10 s per soldier in it: a dual in 20 s, a triple in 30 s, a 6-soldier unit in 60 s (§11.2).
- Merging takes twice as long as the combining center takes to forge the same new unit from fresh soldiers.
- A unit can be split into any smaller units made of its soldiers. Splitting takes a quarter of the time of merging the same unit in the field, which is half the time the combining center takes to forge it (provisional). A 6-soldier unit takes 120 s to merge in the field and 30 s to split.
- Merging in the field costs the same food, timber and metal as merging at the combining center (§11.2). Splitting costs nothing.
- Units that are merging or splitting cannot move or attack. Enemies can attack them.
- Field regrouping cannot make a siege brute, a unit that holds at least one Melee, one Magic, and one Ranged soldier. Siege brutes are forged only at the combining center (§5.6, §11.2). Splitting a brute can keep each complete Melee-Magic-Ranged set in it as a brute, because the larger brute's cost already pays for them: a 2 Melee · 2 Magic · 2 Ranged brute can split into two Melee-magic-ranged brutes, and a 2 Melee · 1 Magic · 1 Ranged brute into one Melee-magic-ranged brute and a Melee soldier.

**Merge interface.** When a group is selected, the interface lists every way to regroup its soldiers into new units of at most 6 soldiers that are not siege brutes, plus, for a selected brute, its splits that keep brutes. Intelligence (§10.7) ranks the list. The best grouping is the one whose new units, each paired with a different counted enemy unit, beat the most counted enemy units. Ties go to the grouping that keeps the most hit points in those fights. The player either auto-merges, which applies the best grouping, or picks any grouping from the list. With an empty intelligence count, the list is not ranked.

Example. The selected group is 2 Melee and 8 Magic singles. The count holds 2 × 3 Ranged and 1 × Melee-magic-ranged. The 161 allowed groupings include:

| Rank | Grouping | Counted enemy units beaten |
|---|---|---|
| 1 | 3 Magic, 3 Magic, 2 Melee · 2 Magic | 3 of 3 |
| 2 | 3 Magic, 1 Melee · 3 Magic, 1 Melee · 2 Magic | 3 of 3, fewer hit points kept |
| — | 1 Melee · 4 Magic, 1 Melee · 4 Magic | 2 of 3 |

Without siege brutes, the best field answer to Melee-magic-ranged is 2 Melee · 2 Magic, which keeps 47% of its hit points. No unit merged in the field beats 2 Melee · 2 Magic · 2 Ranged.

Consequence: field merging lets an army reshape itself against what intelligence has seen, but the army stands unable to fight for twice the forging time, so merging in contact with the enemy is dangerous. Answers that need a siege brute must come from the combining center.

## 10.9 Healing

Damage to units stays until healed. Two things heal units:

- **Hospital.** A building that heals units inside it.
- **Spy as field medic.** A spy can heal units in the field (§12.6).

**Healing time.** A unit heals from any damage to full hit points in 90% of the time it takes to recruit or produce a new unit of the same composition, so healing is 10% faster than replacing. A hospital heals every unit inside it at once, up to its capacity, which is open (§21). A field medic heals one unit at a time.

## 10.10 Mutants

A merge of more than 6 soldiers, in the field or at the combining center, makes a mutant instead of a unit. The maker loses all control of it, and it turns against its maker.

**Path.**

1. The mutant walks in a straight line to the maker's nearest city center, destroys it, and eats the crystals stored there, up to the number it needs (below). It then walks to the next nearest city center, until the maker has none left.
2. It then walks to the nearest of the maker's time towers (§15.7), its prime target, destroys it, and eats the time crystals stored there, up to the number it needs. If the maker has another time tower, it goes on to the next nearest.
3. If the maker's time towers held fewer crystals than it needs, the mutant eats them all and goes on destroying the maker's remaining structures, nearest first, until it has eaten the rest or is killed. If the maker later stores crystals in a rebuilt time tower, the mutant goes there, destroys the tower, and eats them.
4. If the maker has no time tower at all, the mutant instead walks to the nearest enemy time tower, destroys it, and eats the crystals stored there.
5. Once it has eaten the number it needs, it reverts into the units it was merged from, at full hit points, and they rejoin the maker.

**Crystals needed.** A mutant needs one crystal for each second between its making and its arrival at the time tower it targets. Crystals it eats at city centers on the way count toward that number. At a city center, the number is the seconds since its making plus the seconds it would still take to walk on to the time tower along its path, at its speed; if it has eaten that many, it reverts there. One crystal also buys one second of rewind (§15.4). A mutant made far from its target, or slowed on the way, needs more crystals, so it is more likely to empty the tower and go on destroying.

**Movement.** No terrain stops a mutant. It walks over ground, swims through water, and climbs cliffs and walls, at 50% of normal walking speed on every terrain.

**Strength.**

- Its attacks are the attacks of all its soldiers under the fight model of §10.2, as for any unit: a 3 Melee · 3 Magic · 3 Ranged mutant deals 3 attacks of each damage type.
- Its look is described in §18.2. Its resistances are the stacked resistances of all its soldiers (§10.2). On top of them it takes only 25% of all damage (provisional), from units and towers alike. This replaces the 10% tower protection of siege brutes.
- Killing a mutant kills all its soldiers; nothing reverts.

With soldiers of 100 hit points dealing 10 damage per second:

| Mutant | One-on-one | 2 Melee · 2 Magic · 2 Ranged units needed to kill it together |
|---|---|---|
| 7 Melee | Loses to 6 Ranged | 3 |
| 3 Melee · 2 Magic · 2 Ranged | Beats every unit | 4 |
| 3 Melee · 3 Magic · 3 Ranged | Beats every unit | 5 |

A mutant of mixed types beats every unit one-on-one and takes several of the strongest units to kill. A mutant of one type still loses to a 6-soldier unit of its counter type.

**Destruction.** The mutant kills every unit and smashes every structure in its path, of any player, except enemy city centers and enemy time towers, which it walks around unless an enemy time tower is its target. It hits every structure that stands in its path; the rate of its hits is open (§21). Each mutant hit removes 1/3 of a structure's maximum hit points, and hits add up, so three hits destroy any building, wall, or tower. For a wall, a hit removes 1/3 of the maximum hit points of the cell of the wall that the mutant hits, and a cell of a wall that a mutant destroys leaves a breach that every unit passes at normal speed (§5.7). Against units, a mutant fights by the rules of §10.2 with the hit points and attacks of all its soldiers.

Consequence: a mutant destroys its maker's city centers and time towers and eats the maker's crystals. That leaves the maker with no zone of control (§5.8) and open to elimination unless the maker kills the mutant first or rebuilds.

A mutant made where its straight path home crosses enemy territory smashes enemy walls, towers, and buildings on the way, at that cost to its maker. A maker with an empty time tower loses every structure the mutant reaches until the maker kills it or stores new crystals for it to eat.

**Rewind.** Crystals a mutant eats return only if the game is rewound to a time before the mutant was made (§15.3).

## 10.11 Soldier behaviour without orders

A soldier unit that has no order attacks enemy units in its range. Among them it picks the one it beats one-on-one (§10.3) with the most hit points kept; among equals, the closest. When that enemy dies, it picks the next by the same rule. When it beats none of the enemies in range, it attacks the one that would keep the fewest hit points against it; among equals, the closest.

**Chasing.** The unit follows an enemy that moves out of its range. Inside its player's zone of control (§5.8) it follows the enemy anywhere. Outside the zone it follows only while the enemy stays within the unit's sight radius (§10.6) of the cell where the chase began; the same limit, measured from that cell, applies to an enemy that leaves the zone while it is chased. The unit then returns to that cell.

**Hold position.** A unit given the order hold position (§18.10) attacks enemies in range and never moves.

**Attack-move.** A unit on an attack-move order (§18.10) picks its targets by the same rule.

**Spies and workers.** A spy attacks only spies (§12.1). A worker attacks only when ordered to (§9.1).

---

# 11. PRODUCTION BUILDINGS AND THE COMBINING CENTER

## 11.1 Production buildings

Each base unit type has its own production building.

The production architecture includes:

1. Melee barracks.
2. Ranged barracks.
3. Magic barracks.
4. Combining center.
5. University.

Each base production building is a barracks and produces the soldiers of its type. A barracks is shaped as its type's symbol in its type's colour (§18.2): the Melee barracks a yellow diamond building, the Magic barracks a magenta circular building, the Ranged barracks a cyan triangular building. A barracks can connect to a face of the combining center through a tube, a physical passage that carries its units into the center (§11.2).

**Cost.** A worker and a single of each base type cost food only. The amounts, the time to recruit a worker and the time to produce a single are open (§21).

## 11.2 Combining center

The combining center produces combined units.

The combining center is a black hexagon, matching the symbol of 2 Melee · 2 Magic · 2 Ranged (§18.2). Each of its six faces connects by a tube to one barracks (§11.1). The center has slots for two barracks of each type: two Melee, two Ranged, and two Magic. Any face takes any type. A full center therefore connects six barracks in the proportions of 2 Melee · 2 Magic · 2 Ranged.

**Feeding.** Connected barracks produce their units and feed them through their tubes into the combining center. The center also makes combined units from units that walk in from the field or arrive from any other source. Unconnected barracks still produce their base units into the field. Every barracks produces at the same default rate, so two barracks of one type produce twice as many units per unit of time.

**Forging time.** The center forges a combined unit in 10 s per soldier in it: 20 s for a dual, 60 s for a 6-soldier unit. Field merging takes twice as long and splitting half as long (§10.8).

**Cost of merging.** Merging soldiers into a combined unit costs food, timber and metal (amounts open, §21), at the center and in the field alike (§10.8).

**Types it can merge.** The center merges only the soldiers it has received, from its barracks or from any other source. A center with Melee and Ranged barracks but no Magic barracks can still make units that hold Magic soldiers once Magic units walk in, but not before. A siege brute needs the center to have received at least one soldier of each type.

**Stacking.** The university stacks on top of the combining center (§11.3). Undermining the combining center (§6.5) destroys the whole stack: center and university. The height of the stack, for the roof of §6.5 and for flooding (§6.6), is the height of the center and the university together.

This creates a spatial investment and defensive trade-off.

Siege brutes, units holding at least one soldier of each type, are forged only here, and pay timber for their ladder on top of the cost of merging (§5.6). The combining center interface shows the intelligence recommendation (§10.7). A merge of more than 6 soldiers here also makes a mutant (§10.10).

## 11.3 University

The university is the only research building. It is not a separate building: it stacks on top of the combining center (§11.2). There are no research wings.

**Building research.** Every building type except the city center must be researched at the university before a player can build it. The tech tree therefore holds one research item for each building type: tower, wall, gate, each barracks, combining center, granary, mine, quarry, lumber mill, sluice gate, pump, hospital, market, time tower, and any later building. A separate item, subterranean building, allows ordinary buildings in excavated space (§6.6).

**Production research.** Besides building types, the tree holds the managed-production items of §8: the three farming methods (§8.2), and the forestry items fertilization, irrigation, orchard seed, clones, and slash and burn (§8.4). Each lumber mill a player owns adds one parallel slot for forestry research, by the parallel research rule below. The tree also holds the agricultural items irrigated fields and improved seed (§8.3) and the mining items faster mining and prospecting (§8.6).

**Order of research.** The combining center is researched first: every other building type needs it researched before. Each production item needs at least one building of its resource: a granary for food items, a quarry or a mine for mining items, a lumber mill for forestry items.

**City centers research first.** Until a player builds a first university, the player's city centers carry out the early research. A new player researches the combining center at a city center, builds it, and puts the university on top. From then on all research happens in a university. A player whose university is destroyed cannot research at all until it builds another one, on a combining center.

**One tech tree.** Every research item, of every kind, is in the university's tech tree window. The cost and the duration of each research item are open (§21).

**Parallel research.** Each resource building a player owns lets the university research one item related to that building's resource at the same time. A player with 3 mines can research 3 metal items at once, and with 2 granaries 2 food items. Research not related to a resource building runs one item at a time.

Consequence: undermining the combining center, which destroys the university stacked on it (§11.2), stops the player's research until it rebuilds both. Economic expansion also speeds up research in the matching branch.

Research items beyond those listed in this section and in §8, §12, and §13 are open (§21).

---

# 12. SPIES AND ESPIONAGE

## 12.1 Spy population cap

The maximum spy population is three. Spies are recruited at the university. A spy costs food only, as a single does (§11.1), plus one time crystal for each researched ability (§12.2). Its food cost and its recruiting time are values of their own and are open (§21). Each spy also counts 1 toward its owner's population cap (§9.2).

**Hit points and fighting.** A spy has 100 hit points and takes 50% of all damage, from attacks, flooding (§7.6) and falls (§10.5) alike, except damage dealt by spies (provisional). A spy attacks only spies, at 10 damage per second before the zone factor of §12.2 (provisional). Consequence: a spy cannot attack a worker, so a worker ordered to attack a spy is not attacked back.

Spies are specialized infiltration units rather than ordinary frontline combat units.

**Combo spies.** Two or three spies can combine into one combo spy. To every other player, a combo spy looks like one ordinary worker. A combo of \(n\) spies converts units and buildings \(e^{\,n-1}\) times as fast as one spy (§12.3, §12.5) and works \(n+1\) times as fast as a worker (§12.2):

| Spies | Conversion speed | Work rate under disguise |
|---|---|---|
| 1 | 1× | 2× a worker |
| 2 | \(e\approx2.7\)× | 3× |
| 3 | \(e^2\approx7.4\)× | 4× |

A combo spy counts as its number of spies toward the cap of three.

## 12.2 Disguise

The enemy sees a spy as one of the enemy's own workers. A spy can therefore enter an enemy's zone of control and stay in the enemy base without being detected.

**Detection mode.** A spy set to detection mode inspects people one by one and recognises any spy it inspects. It walks up to each person in turn, either along the shortest route that visits them all or under the player's manual control. Spies are the only units that can recognise a spy that does nothing a worker would not do (Seen acting, below).

**Automatic detection.** A spy also recognises, without inspecting, any spy that comes within one cell of it.

**Active spies are visible to spies.** A spy sees every enemy spy within its sight that is converting a unit or a building. A spy that is not converting is recognised only by inspection or within one cell.

**Spy against spy.** A spy that attacks another spy has a strong advantage inside its own player's zone of control (§5.8), an even match outside every zone, and a disadvantage inside the other spy's zone. Provisionally, a spy deals double damage to spies in its own zone and half damage to spies in the enemy's zone.

**Seen acting.** Any of a player's units that sees an enemy spy phase through a solid, set a charge (§12.4) or attack shows that spy to its player as a spy for 30 s (provisional). A cloaked spy cannot be seen acting.

**Cloaking and phasing.** A spy can cloak, becoming invisible, and phase through walls and other solids. Both spend time crystals while in use:

- **Cloaking** costs 1 crystal per second.
- **Phasing** costs 1 crystal for the first second inside a solid, 2 for the second, 3 for the third, and so on: \(t(t+1)/2\) crystals for \(t\) seconds. The cost is counted separately for each solid the spy passes through and for each spy.

**Solids.** Walls, gates, towers, buildings and unexcavated ground each count as a solid. A spy phasing through ground moves through it at walking speed, in any direction. A body of connected ground counts as one solid, so the cost grows with every second spent inside: 10 s inside, about 20 cells, costs 55 crystals.

**Crystal link.** Cloaking, phasing, stasis bombs and warp explosions (§12.4) are each researched. A spy draws the crystals for them from its player's time towers (§15.7), through crystal it carries:

- Once an ability is researched, each new spy costs one time crystal on top of its other resources for each researched ability, and holds those crystals.
- The abilities are researched in order: cloaking, then phasing, then stasis bombs, then warp explosions (`Q-GEN-070`). A spy holding 1 crystal can cloak, 2 can also phase, 3 can also set stasis bombs, and 4 can also set warp charges.
- When a spy dies, the crystals it held drop where it died, and any player's workers can scavenge them.
- The held crystals link the spy to the supply in its player's time towers, and every crystal its abilities spend comes from that supply.

A player with no time tower has no supply, so its spies cannot use these abilities.

A cloaked spy is fully invisible to every enemy, including enemy spies: neither automatic detection within one cell nor detection mode finds it. Cloaking is therefore the counter to spy detection, at 1 crystal per second.

**Sight.** A spy has base sight radius 10, twice a worker's 5 (§10.6). The spy's owner sees through the spy at the spy's full sight radius. The enemy, who takes the spy for a worker, sees through it only at a worker's sight radius. Enemy units the spy sees are counted in its owner's intelligence (§10.7).

**Enemy control.** The spy's owner switches enemy control on or off for each spy:

- On: the enemy can select the spy and give it worker orders, and the spy carries them out as a worker would. The spy's owner cannot give it orders.
- Off: the spy's owner controls the spy, and the spy ignores the enemy's orders.

With enemy control on, the spy can stay in the enemy base indefinitely, behaving as an ordinary worker under the enemy's own commands, while its owner watches through it. A worker that ignores orders is a sign of a spy with enemy control off.

**Inside structures.** A spy inside any building sees the enemy units inside that building. A spy inside a tower also gives its owner that tower's sight.

**Work under disguise.** A spy that works as a worker in an enemy's zone of control gathers twice as fast as a worker, and what it gathers goes to the enemy, as a worker's would. A combo spy works faster still (§12.1). Two researches change this:

- **Sabotage.** The spy works but destroys what it gathers, so nothing reaches the enemy's economy.
- **Black market.** Once researched, what a sabotaging spy gathers builds up as stock that the spy's owner can buy at the nonplayer market price (§8.8) with no slippage. The stock stays available while that spy lives and keeps working in the enemy's zone.

**Sluices.** A spy inside an enemy's zone of control that has not been detected can open and close the enemy's sluice gates (§7.8).

Consequence: a spy's larger sight makes it the best source of intelligence inside an enemy base, where soldiers hidden from outside observers can be seen and counted. A spy housed in an enemy tower sees its garrison, its housed units, and its view; it takes room there like a worker (§4.4). Until sabotage is researched, a hidden spy pays for its cover by boosting the enemy's economy.

## 12.3 Unit conversion

Spies can convert enemy units.

Conversion requires the spy to stay next to the target and takes time.

A converted unit changes allegiance while retaining its original unit type and combat characteristics.

A combo spy converts faster, by the factor \(e^{\,n-1}\) (§12.1). The base time for one spy is open (§21).

A converted unit stays converted until an enemy spy converts it back.

## 12.4 Explosive sabotage

Each newly recruited spy starts with a fixed volume of explosive, \(V_0=7^3=343\) blast prisms. One blast prism is one prism of the world (§3.2). The spy divides it into charges of the shapes that this section allows. The total of all charges a spy ever sets cannot exceed \(V_0\), and the explosive cannot be replenished: a new spy is the only way to get more.

A charge is set in one of three ways:

- **Timed mine:** explodes after a delay the player sets.
- **Proximity mine:** explodes when a unit comes within its trigger range, which is open (§21).
- **Instant detonation:** explodes at once.

**Stasis bombs.** A spy can also make stasis bombs. A stasis bomb stops time for every unit within its radius for a duration: soldiers, workers, spies, and mutants alike are held in place. Units held in stasis can still be damaged, so a stasis bomb holds enemies still while other units attack them. It costs 1 time crystal per second per cell of area, drawn from the player's time towers through the spy's crystal link (§12.2): a stasis covering \(A\) cells for \(T\) seconds costs \(A\,T\) crystals.

**Charge shapes.** A charge has a shape: a box of whole prisms, \(a\) cells wide along a row, \(b\) rows deep and \(c\) levels high. The player chooses each of the three numbers from 1 to 7 (provisional limit, `Q-GEN-065`) and places the box in the world as an excavation volume is drawn (§18.9); the box must hold the prism in which the spy sets the charge. A charge uses \(a\,b\,c\) blast prisms and destroys exactly the prisms of its box. No number is rounded: a column 3 cells wide along a row, 3 rows deep and 7 levels high uses 63 blast prisms and destroys those 63 prisms. A charge whose box holds more prisms than the spy has blast prisms left cannot be set. A spy's full 343 prisms clear a box 7 cells wide along a row, 7 rows deep, and 7 levels high: enough to bring down the largest structure and cave in a whole area. A charge of 1 prism clears one prism.

**Regular blast.** The prisms inside the box become open space. Their material is thrown out and lands as soil above ground: on the surface of the cells around the footprint of the box, one prism on each cell of the ring of cells next to the footprint, in a fixed order, then on the next ring outward, until every prism has landed (`Q-GEN-066`). It then settles by the pile rule (§6.3). Stone, metal ore and time crystal in the blast become soil too. Each structure loses the part of it inside the blast, and the support rule (§6.5) then decides whether the rest stands. The regular blast needs no research.

**Warp explosion.** The warp explosion is a researched spy ability, the fourth after stasis bombs (§12.2, `Q-GEN-070`). A warp charge has a shape like every charge and uses the same blast prisms. Its explosion costs 1 time crystal, whatever its shape, drawn through the spy's crystal link (§12.2). When the player sets the charge, it chooses a target place in its own zone of control (§5.8). The prisms inside the box become open space, and nothing lands around the blast. The material arrives as soil at the target: the prisms of each column of the box are put down on the surface of the matching cell of a footprint of the same width along a row and depth in rows, and the soil then settles by the pile rule (§6.3). Stone, metal ore and time crystal in the blast become soil too, and a structure loses the part of it inside the blast, as in a regular blast. If, at the moment of the explosion, the target footprint does not lie wholly in the player's zone of control or holds a structure, the charge explodes as a regular blast and the crystal is not spent (`Q-GEN-067`).

A spy can spend its explosive as one large charge or many small ones, each a regular blast or, once researched, a warp explosion.

This is especially effective when combined with undermining.

For example, workers dig out everything below a tower's roof except one column (§6.5), and a spy blows that column with a charge of 1 blast prism. The tower's ground gives way at once.

## 12.5 Building conversion

Spies can temporarily convert an enemy building. The converted building changes allegiance and produces for the converting player.

**Who converts.** One spy can convert a building, or a combo spy of two or three. A combo converts \(e^{\,n-1}\) times as fast as one spy (§12.1): 1×, 2.7×, or 7.4×. The time one spy takes is open (§21).

**Cost and duration.** The converting player chooses at the start how long the building stays converted and pays 1 time crystal per second of it, up front, through the spy's crystal link (§12.2).

**Interrupting.** Killing the converting spy stops the conversion only while it is still in progress. Once the conversion has taken hold, killing spies no longer ends it. The owner can then end it in two ways:

- Convert the building back with the owner's own spies and crystals.
- Destroy the building.

**Production.** The building keeps its production type, rate, and capacity. The converting player pays for what it produces. The building produces with the better of the two players' research for that building type.

**Research capture.** When a building changes hands by conversion, the player who takes it keeps that building type's research level permanently, whenever it is higher than the player's own. If the owner converts the building back while the converter's level is higher, the owner gains the converter's level in the same way.

**After the conversion.** The converting player chooses what the spies do:

- **Stay inside.** The spies stay inside the building and block it from being converted back, unless a conversion by more spies than those inside succeeds. Those spies then die inside. Destroying the building also kills them.
- **Leave.** The spies leave, still disguised and free.

Consequence: conversion is a crystal-for-time trade decided up front. The defender must catch the spy before the conversion takes hold; after that, only counter-conversion or demolition works. Conversion can also steal technology in both directions.

## 12.6 Field medic

A spy can act as a field medic and heal units in the field (§10.9).

---

# 13. GLIDERS AND AERIAL DEPLOYMENT

## 13.1 Core concept

Flying units use hang-glider-style equipment.

A glider must be launched from the top of a tower. Units cannot launch gliders from arbitrary ground locations. The starting glider of §5.8 is the one exception: it enters from outside the map.

Any controllable unit can be transported by glider: workers, spies, soldiers, combined units, and siege brutes. Mutants cannot, because no player controls them.

Each launched unit requires a glider, which has a resource cost.

Gliders allow players to cross walls, bypass ground defenses, reach distant locations, and deploy units behind enemy fortifications.

## 13.2 Tower height determines flight duration

Glider altitude is an elevation, counted in levels on the same scale as terrain: a tower's top stands at its foundation's terrain elevation plus its height, and so does a wall's top. A glider launches from the top of a tower and first flies one level above that tower's top. The starting glider (§5.8) first flies at altitude +14 instead and then descends by the same rule.

It remains at that altitude for a defined period \(T\).

The duration \(T\) is exactly the time a glider takes to fly across the larger of the map's width and height, counted in cells (§3.2), from one edge to the opposite edge.

After this period, the glider drops one level and continues gliding for another period \(T\).

This sequence repeats until the glider lands or exhausts its available altitude.

Thus, tower height determines the number of altitude segments and total flight time.

A simplified model is:

\[
T_{\mathrm{total}}=N_H T
\]

where:

- \(N_H\) is the number of altitude segments: one for each level from one above the launch tower's top down to one above the ground beneath the glider.
- \(T\) is the edge-to-edge flight duration.

The glider lands when its altitude reaches the ground beneath it. Over flat ground at the tower's foundation elevation, a tower of height \(H\) gives \(H+1\) segments.

## 13.3 Horizontal movement

The horizontal distance covered in each segment is:

\[
D_{\mathrm{segment}}=v_gT
\]

where \(v_g\) is horizontal glider speed. A glider flies \(v_g=4\) cells per second (provisional), twice walking speed. A segment therefore lasts \(T=D_{\mathrm{map}}/4\): 50 s on a map whose width or height, the larger of the two, is 200 cells.

The initial segment is calibrated so that:

\[
v_gT=D_{\mathrm{map}}
\]

where \(D_{\mathrm{map}}\) is the larger of the map's width and height, both counted in cells: the width is its number of cells along a row, and the height is its number of rows, a row counting as one cell (§3.2).

The initial flight segment can therefore cross the map in either direction, along its longer side included, in the absence of obstacles.

Each additional altitude segment provides another interval of horizontal gliding.

## 13.4 Flight trajectory

A simplified altitude function is:

\[
Z(t)=Z_{\mathrm{launch}}+1-
\left\lfloor\frac{t}{T}\right\rfloor
\]

where:

- \(Z(t)\) is glider altitude.
- \(Z_{\mathrm{launch}}\) is the elevation of the launch tower's top.
- \(T\) is the duration of each altitude segment.

The glider descends one level at each segment boundary.

The flight ends when it reaches a valid landing surface or its available altitude is exhausted.

A glider lands on terrain, or on top of a tower, wall, or gate (§13.11). A land command brings it down where it is (§13.9).

## 13.5 Wall clearance

A glider reaching a wall compares its current altitude \(Z\) with the elevation of the wall's top \(E_{\mathrm{wall}}\) (§13.2):

- \(Z>E_{\mathrm{wall}}\): it passes over, or lands on the wall top if ordered (§13.11).
- \(Z=E_{\mathrm{wall}}\): it lands on the wall top.
- \(Z<E_{\mathrm{wall}}\): it hits the wall.

A gate counts as wall at its own height: where a gate is taller than its wall, the gate's top is the elevation the glider must clear at that point. On its first segment a glider flies one level above its launch tower's top, so it clears any wall whose top is no higher than that tower's top on level ground, and every descent lowers the walls it can clear.

This makes tower height strategically important for aerial deployment.

Consequence: a player facing tall walls invests in at least one exceptionally tall launch tower.

**Hitting a wall.** A glider that flies into a wall falls to the ground at the wall's foot. Its unit takes fall damage for each level it falls (§10.5), and the glider is ruined, good only as scrap (§13.6). The player controls the glider, so before reaching the wall the player can instead search along it for a lower crossing, turn back, fly elsewhere, or land.

## 13.6 Glider cost

Every launched unit requires a glider.

**Cost.** A glider costs 25 timber, 25 food, and 25 metal for each soldier in the unit it is built for (provisional). A glider for a worker or a spy costs the same as one for a single.

**Building gliders.** Only a tower with a launchpad top builds and launches gliders. The launchpad top is built onto the top of a tower. The tower stores at most one glider per level of its height, and holds a launch queue of as many units as it has stored gliders: a tower of height \(H\) stores up to \(H\) gliders and queues up to \(H\) units. A tower cannot fire while it builds a glider (§13.8).

**Reuse and salvage.** A glider that lands safely can fly again, carrying a unit of the size it was built for or smaller, from any launch tower. A glider carries one unit of any size; its cost follows the unit's soldier count. The starting glider of §5.8 is the one exception: it carries 3 workers, and after landing it counts as a glider built for a unit of 3 soldiers. A ruined or unwanted glider can be scavenged by any player's worker for the recycling fraction of its resources, \(1-1/e\approx63\%\) (§8.7).

## 13.7 Launch rate and launchpads

Launching itself is quick, about 1 s (provisional), so queued units launch back to back. The limit on launches is the time the tower takes to build each glider, which is open (§21), and the number it can store, one per level of height (§13.6).

This creates an incentive to construct multiple launch towers.

One very tall tower provides greater flight duration and wall clearance, but it does not necessarily provide sufficient launch throughput for a large force.

Multiple launch towers build gliders in parallel, so their launch capacity adds up.

## 13.8 Tower weapon lockout during glider building

A tower cannot fire while it builds a glider. Launching a stored glider does not stop the tower firing.

This creates a direct tactical trade-off:

- Keep the tower firing.
- Stop firing to build gliders for a later launch.

Every player who sees the tower sees when it is building a glider (§18.7).

## 13.9 Aerial steering

A glider flies in one of four headings, at right angles to each other. Each 90° turn costs one level of altitude. A land command brings the glider down where it is, in a short smooth arc.

Consequence: a glider that turns often lands sooner, so long flights must be planned in straight lines.

## 13.10 Glider interaction with other systems

Gliders use the same world coordinates as towers, walls, terrain, and units.

They interact with:

- Tower height.
- Wall height.
- Terrain elevation.
- Structure collision.
- Unit transport.
- Spy disguise and infiltration.
- Anti-air fire.
- Temporal rewind.

Glider position, altitude, glider building, and flight state are reversible world state (§15.2).

## 13.11 Landing on towers and walls

**Walls.** A glider can land on the top of any wall or gate, friendly or enemy, if it reaches the wall no lower than the wall's top (§13.5). The unit then stands on the wall top and moves and fights by the rules of §5.1. Its glider stays where it landed.

**Towers.** A glider can land on top of any tower, an enemy's included. A unit that lands on an enemy tower chooses one of two actions:

- **Relaunch.** If the tower has a launchpad top (§13.6), the unit launches again from it, and its flight starts over as if launched from that tower (§13.2).
- **Take the tower.** It fights the tower's garrison by the rules of §10. If it wins, it goes inside and controls the tower, its weapon included, until the enemy retakes it.

**Retaking a tower.** The owner sends units into the tower, up to its room inside (§4.4). The fight inside starts 10 s after the first of them enters, so the owner can bring in several. It is fought by the rules of §10, with the hit points and attacks of all the defenders added together.

**The glider on top.** The raiding unit leaves its glider on the tower's top. It can go back out to the glider and fly away. If the enemy retakes the tower first, the enemy can use the glider.

Consequence: tall enemy towers become stepping stones for deep raids, and a lightly held tower can be captured from the air. A glider that reaches an enemy wall high enough can land on it instead of crossing, and its unit can fight along the wall top toward the towers.

---

# 14. ANTI-AIR COMBAT

## 14.1 Tower engagement rule

Towers can shoot at gliders flying at an altitude equal to or lower than the elevation of the tower's top (§13.2).

Towers cannot shoot at gliders flying higher than themselves.

The altitude condition is:

\[
Z_{\mathrm{glider}}\leq H_{\mathrm{tower}}
\]

where:

- \(Z_{\mathrm{glider}}\) is the glider's current altitude.
- \(H_{\mathrm{tower}}\) is the elevation of the tower's top: terrain elevation at its foundation plus its height.

A glider above the tower's height cannot be engaged by that tower.

A glider at the same height or lower can be engaged, subject to ordinary firing conditions.

## 14.2 Complete engagement conditions

A tower can engage a glider only if:

1. The glider's altitude is at or below the elevation of the tower's top (§13.2).
2. The glider is within the tower's range, counted toward the ground below the glider (§4.3).
3. The tower has a unit in its top position.
4. The tower is not building a glider.
5. The tower has a valid line of sight.

## 14.3 Strategic implications

Tall towers provide both aerial launch capability and anti-air coverage.

Shorter towers cannot engage gliders flying above them.

As gliders descend through their flight profile, more towers can turn them off course (§14.5).

High-altitude flight therefore provides temporary protection, not complete immunity.

Consequence: an attacker flies high over the outer towers and descends only after clearing the defensive network.

A defender can invest in tall towers to protect the airspace above important facilities.

## 14.4 Height as a central strategic investment

Tower height now influences:

- Tower range and sight.
- Housing and population cap.
- Glider launch altitude.
- Glider flight duration.
- Ability to clear enemy walls.
- Ability to engage enemy gliders.

This makes tower height one of the game's most important investment decisions.

## 14.5 Effect of a hit on a glider

A glider has no hit points, and tower fire does not harm the unit it carries. Each hit turns the glider to a new heading (§13.9): the one of its four headings that points most directly away from the tower. If that is the heading it already flies, it turns 90° clockwise instead. The forced turn costs no altitude. The player must turn the glider back toward its target, and each 90° turn the player makes costs one level of altitude (§13.9), so a glider that is hit lands sooner and may then hit a wall (§13.5). The rule is provisional. Whether a later research item lets towers drop a glider one level per hit is open (§21). Every hit of the tower's garrison turns the glider (§10.2), so a unit with two attacks turns it twice per hit interval.

---

# 15. TIME CRYSTALS AND TEMPORAL WARFARE

## 15.1 Time Crystals

Time Crystals are a special resource.

The fundamental rule is:

**One Time Crystal provides one second of rewind.**

Players can spend stored crystals to rewind the shared game timeline.

They can use this to reverse the consequences of a siege, failed attack, building collapse, excavation, flooding, or other events.

## 15.2 Shared timeline

Rewind affects the shared world, not only the player initiating it.

Reversible world state includes:

- Tower construction and destruction.
- Wall construction and destruction.
- Excavation.
- Soil deposition and rubble records.
- Building damage.
- Structural collapse.
- Unit positions.
- Unit hit points.
- Worker assignments, and the amounts delivered that the automatic assignment counts (§9.4).
- Ordinary resource inventories.
- Spy identities and conversions.
- Water movement and flooding.
- Channel states.
- Sluice gate states and held water.
- Gate open or closed states.
- Ladder positions and stacks, climbing units, and structure hit points.
- Units in the middle of merging, and mutants with their path state.
- City centers, time towers and the crystals in their ruins, zones of control, and elimination countdowns (§5.8).
- The cooperation levels that the players chose, and surrenders (§5.8).
- Trade carriers, their loads, trade offers, and the rights, price factors, saved amounts and locks of trade embargoes (§8.8).
- Building conversion.
- Glider positions and flight states.
- Glider building.
- Other reversible simulation changes.

Each player's map state (the black, fog, and visible states of §10.6) and intelligence count (§10.7) are part of the rewound state: they return to what they were at the rewind point. Players keep only what they remember themselves.

Every player must see the same restored world.

## 15.3 Persistent crystal expenditure

Time Crystal expenditure is recorded outside the reversible world state, in the ledger (§19.5).

Otherwise, rewinding could restore the crystals used to initiate the rewind, allowing repeated use without a real temporal cost.

The crystal expenditure ledger must persist across rewinds within the match.

Crystals a mutant eats (§10.10) count as spent, except that a rewind to a time before the mutant was made restores them.

## 15.4 Rewind requests

**Request.** A player requests a rewind of \(X\) seconds and pays \(X\) crystals. The world rewinds \(X\) seconds, counted back from the moment of the request. No other player can cancel or shorten a rewind. There is no waiting pause before a rewind. When a rewind is carried out, every player sees a notice of the rewind and of who made it. The server restores the last snapshot before the moment to which the rewind goes and then shows every player the game time from that snapshot up to that moment, at most 10 s, at the speed of play, with everything that was seen and heard in that time (§19.5, `Q-F2-005`). This is the shown replay. No player gives orders during it; a player can pause during it and can send messages (§5.8). Play starts again, and the players' control with it, at the moment to which the rewind goes.

**Allowance.** Each player may rewind at most 10 minutes, 600 s, in total per match (provisional). The seconds of every request that goes ahead count against the requester's allowance; a request longer than the allowance left cannot be made. The count is kept in the ledger (§19.5), so a rewind does not restore it. Too much rewinding by all players together within 10 minutes still opens time worms (§15.8).

**Crystals stay spent.** Every crystal spent on a request that goes ahead stays spent. Requests dropped as simultaneous (below) are refunded and do not count against the allowance.

A player with no time tower cannot request a rewind (§15.7).

**Simultaneous requests.** Requests that arrive in the same server tick resolve as one: the longest request goes ahead, and the others are dropped and their crystals refunded. Of equally long requests, one is picked at random. Only one request is live at a time because, after a rewind, the world that a second request referred to no longer exists.

Consequence: a rewind always happens once it is paid for, so a player answers an enemy's rewind only with a rewind of its own, out of its own allowance and crystals.

## 15.5 Crystal acquisition

Time Crystals are scarce and separate from ordinary construction materials.

Time crystal outcroppings are the first source: workers gather them with no building and no research (§8.1).

Time crystal also occurs underground and is mined there (§6.2). Every outcropping, of time crystal, of stone and of metal (§8.1), sits on top of an underground lode of its material that runs downward and grows larger at each deeper level, by the deposit rule of §8.5. The map also holds pockets. A pocket is a deposit of stone, of metal ore or of time crystal that lies fully underground, with no outcropping above it; its size follows the deposit rule of §8.5 for its level. The map generator places the pockets at random and gives every player's share (§3.2) the same number of pockets of each material at each level; on a symmetric map the pockets of every share lie at the same places of the share (`Q-GEN-059`). The number of pockets in each share is open (§21). A pocket is found only under ground: by a tunnel that reaches it (§18.5) or by the prospecting research item (§8.6). Outcroppings, lodes and pockets are the only sources of time crystals, and no source regrows: the total of time crystals on a map is fixed when the map is made. Consequence: an outcropping shows where a lode lies, while pockets and other geology stay hidden until dug (§18.5).

## 15.6 Temporal architecture

The server resolves every rewind by restoring a snapshot and replaying the recorded commands (§19.5). Clients never restore their own world state. Every system's state must be part of the reversible state from the start, because a system added without it cannot be rewound.

## 15.7 Time tower

A player may build a time tower on clear ground only while it has none. A player may also build a time tower on the ruins of an enemy's time tower (§5.8), while the ruins hold more than the crystal cost of a time tower, whatever time towers it already has, so a player can hold more than one. A player's time towers store its time crystals.

**Crystal storage.**

- Time crystals are stored only in the player's time towers, except while a player has none (below), and except the crystals each spy holds for its abilities (§12.2). When a time tower is destroyed, the crystals it stored, less those that a mutant ate (§10.10), and the crystals that its building cost lie in its ruins (§5.8, `Q-GEN-044`). While they lie there they pay for no rewind and no spy ability. They are not part of the record of the rubble (§6.3): recycling the rubble does not take them. Two acts take them. (a) A player who builds a time tower on the ruins captures every crystal in them: the crystal cost of the new time tower is paid out of them, and the rest is stored in the new time tower. A player may do this on the ruins of an enemy's time tower (§5.8) and on the ruins of its own time tower, whatever time towers it has. (b) Workers of any player, the former owner included, mine the crystals out of the ruins and carry them to their player's storage (§8.1). Mining out all the crystals that the ruins held when the tower was destroyed takes one worker as long as building a time tower takes one worker; a part of the crystals takes the same part of that time, and the time divides by the number of workers (§9.1, `Q-GEN-045`). No building other than a time tower can be placed on a footprint that holds ruins (`Q-GEN-046`).
- An enemy who builds a time tower on the ruins of a player's time tower wins the crystals that the ruins still hold, and eliminates the player if the player then has no time tower standing (§5.8).
- A player with no time tower stores crystals in city centers until there are enough to build one. City centers together hold at most the crystal cost of a time tower, which is open (§21).
- A player with no time tower cannot rewind (§15.4). Crystals in city centers serve only to build a time tower.
- A mutant that destroys a city center eats the crystals stored there, up to the number it needs (§10.10). A mutant that reaches a time tower destroys it and eats the crystals stored there, up to the number it needs (§10.10).
- Each time tower anchors the player's zone of control together with city centers (§5.8). A player who builds a time tower on the ruins of an enemy's time tower eliminates that enemy by the rule of §5.8.

## 15.8 Time worms

Time worms open when the rewinds made within the last 10 minutes of the match add up to more than 5 minutes. Rewinds spread out over a match are safe; a burst of rewinding tears the timeline. The sum counts every player's rewinds together, because the timeline is shared (§15.2). The 10 minutes run on the match clock, which counts real time played and only moves forward, so rewinding cannot remove earlier rewinds from the window. The match clock does not run while the match is paused (§5.8), nor during the shown replay of a rewind (§15.4).

When the timeline tears, time worms come out of a wormhole and move at random across the map, and every cell a worm touches gets a portal. A unit that touches a portal teleports to a random other portal.

The portals last 100 s. The first 60 s are a grace period: crossing is harmless. After that, a unit that crosses loses 1% of its maximum hit points for each second since the grace period ended, so a crossing 30 s after the grace period costs 30% and the last crossings cost close to 40%.

The number and speed of the worms are open (§21).

Consequence: a burst of rewinding throws every army around the map for almost two minutes, which a player can exploit or must survive.
---

# 16. BUILDING AND INFRASTRUCTURE CATALOG

The building types are listed below. Every type except the city center must be researched before it can be built (§11.3).

| Building | Primary function |
|---|---|
| Tower | Defense, range, sight, garrison; with a launchpad top, builds, stores, and launches gliders (§13.6); houses population of its levels not below water plus one, and none when its top position is below water (§4.4) |
| Wall | Surface and underground fortification |
| Gate | Opening in a wall; its height limits which unit sizes pass and at what speed; costs as much as a tower of equal height |
| Melee barracks | Yellow diamond building; produces Melee units |
| Ranged barracks | Cyan triangular building; produces Ranged units |
| Magic barracks | Magenta circular building; produces Magic units |
| Tube | Passage connecting a barracks to a combining center face; carries units into the center |
| City center | Anchors the zone of control; recruits workers; drop-off point for all resources; houses population; stores crystals before a time tower exists; researches until a university exists; the only building that needs no research (§5.8, §11.3) |
| Time tower | Stores time crystals; anchors the zone of control; its ruins hold its crystals and are the victory site (§5.8, §15.7) |
| Combining center | Black hexagon; each face connects by a tube to one barracks, two of each type; university stacks on top; produces combined units; only place to forge siege brutes |
| University | The only research building; recruits spies; stacks on top of the combining center (§11.3, §12.1) |
| Launchpad top | Built on top of a tower; lets the tower build, store, and launch gliders, one stored per level of height (§13.6) |
| Farm | Every 7 cells that a granary's slider adds, worked by one worker; standard, intensive, or permaculture (§8.2, §8.3) |
| Granary | Food building on 7 cells: its slider sets the farm cells that grow from it; receives food from farms, stores food, adds an agricultural research slot; storage maximum (§8.3) |
| Mine | Extracts metal ore, smelts it, stores metal, adds a mining research slot; storage maximum |
| Quarry | Extracts, cuts, and stores stone; storage maximum |
| Lumber mill | Cuts and stores timber; its workers plant trees around it (§8.4); storage maximum |
| Hospital | Heals units (§10.9) |
| Market | Trades resources with other players' markets, by trade offers and trade carriers, and with the nonplayer market; a trade embargo is declared here (§8.8) |
| Pump | Lifts water to any higher level (§7.9) |
| Sluice gate | Controls flow through a channel; holds water upstream when closed; spans two level bank cells |

Other built features, which are terrain rather than buildings:

- Channels (§7.2) and drainage channels (§7.6).
- Reservoirs (§7.7).
- Tunnels and underground chambers (§6.1).
- Pile sites (§6.3).
- Earthworks: berms and ramps (§6.4).

Every ordinary building needs flat terrain (§3.3). Towers and walls are exempt.

Each ordinary building has a height in levels, which sets its roof for undermining (§6.5) and the depth of water that covers it completely (§6.6). The heights are open (§21). Water damages no tower, wall or gate (§6.6).

---

# 17. LOGISTICS AND TRANSPORTATION

## 17.1 Land transport

Land transport is the baseline transportation system.

It is affected by terrain and surface conditions.

Ordinary ground has the baseline movement and carrying characteristics.

Mud reduces movement speed to half the normal land value.

Trade carriers travel as wagons on land, at 125% of the speed of a unit (§8.8).

## 17.2 Water transport

Water doubles movement speed (§7.3). Units and workers float in it without vessels. Trade carriers travel as boats on water, at 125% of the speed of a unit in water (§8.8).

Channels also create a vulnerability because enemies can use or drain them.

## 17.3 Underground transport

Tunnels provide concealed movement and access routes.

Their capacity depends on tunnel dimensions.

Flooding can obstruct or disable underground transport.

## 17.4 Aerial transport

Gliders transport individual units from launchpad tops.

Each unit requires a glider, and each launch tower builds gliders one at a time.

Flight duration and altitude depend on tower height.

Gliders cross walls whose top is below their current altitude (§13.5).

Towers whose top is at or above a glider's altitude can turn it off course (§14.5).

## 17.5 Logistics as a strategic system

The player must choose between:

- Land transport.
- Water transport.
- Underground routes.
- Aerial deployment.

Each has different costs, capacity, vulnerabilities, and tactical applications.

---

# 18. GRAPHICS AND VISUAL DIRECTION

## 18.1 Style

The art direction is stylized 3D with restrained cel shading and simplified, highly readable units.

The game contains many interacting systems. A highly realistic visual style would increase production costs and make it harder to communicate the state of the battlefield at typical RTS camera distances.

A stylized visual language can communicate information efficiently.

## 18.2 Units

Units are simple but identifiable.

Avoid featureless blobs. Use distinctive silhouettes, colors, equipment, and animation.

Examples:

- Melee: broad, heavy silhouette carrying a long whip.
- Ranged: narrow silhouette with a visible ranged weapon.
- Magic: distinctive headpiece, staff, or energy effect.
- Combined units: recognizable combinations of their component types.
- Workers: visibly distinct from soldiers.
- Spies: seen by the enemy as the enemy's own workers (§12.2).

At normal RTS zoom levels, silhouette and color are more important than detailed faces or clothing.

**Type symbol.** Every soldier unit is a human figure that carries a symbol on the front and the back of its torso, drawn as large as the torso allows. The symbol's colour and shape state the unit's make-up, so a player reads any of the 83 units at a glance. Every symbol has a dark outline. Workers carry no symbol, so a spy passing as a worker carries none either.

**Player colour.** A unit's arm and leg sleeves are its player's colour. The torso symbol states the unit's type and the sleeves state its owner, so the two never compete for one colour.

**Figure size.** Each soldier added to a unit makes its figure clearly larger than a unit with one soldier fewer, so units of the same type and neighbouring sizes are easy to tell apart side by side. The whole figure scales with its height, so the head and the torso symbol grow too. A head is 0.24 of the figure's height. The height \(h(n)\) of a unit of \(n\) soldiers, in wall levels, follows three rules, chosen by comparing drawn figures at normal camera distance:

- A 1-soldier figure is 1.28 levels tall. Smaller figures were too small to read.
- The 2-soldier figure is taller than the 1-soldier figure by exactly one of its own heads: \(h(2)=h(1)/0.76\). A larger first jump made the smallest unit look too small beside the next one.
- The 6-soldier figure is exactly 3 levels tall, the height of a height-3 gate. Every jump is at least 11%, because a smaller jump makes neighbouring sizes look the same.

From 2 soldiers on, the percentage jump falls by the same 3.05 points at each step and ends at exactly 11% for 5 to 6 soldiers:

| Soldiers | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Height \(h(n)\), levels | 1.28 | 1.68 | 2.02 | 2.37 | 2.70 | 3.00 |
| Jump from \(n-1\) | | +31.6% | +20.2% | +17.1% | +14.1% | +11.0% |

**Gate and tunnel openings.** An opening of rated height \(G\) is drawn

\[
D(G)=0.6+0.8\,G
\]

levels tall: 1.4, 2.2 and 3.0 levels for gates of height 1, 2 and 3. Walls, towers and terrain are drawn at their rated heights, so gates of height 1 and 2 stand taller than a wall of the same height, as §5.5 allows. The rule applies to tunnels too, with tunnel height in place of \(G\).

Drawing every opening at exactly its rated height fails: a 1-soldier figure (1.28 levels) would stand taller than the height-1 gate it passes at normal speed, and a 3-soldier figure (2.02 levels) taller than the height-2 gate it passes at normal speed. No uniform enlargement of the level fixes both, because gate 1 needs openings at least 1.28 times rated height and gate 2 needs less than 1.185 times. With \(D(G)\), every unit that passes at normal speed fits under the opening, and every unit that ducks or is blocked reaches above it:

| Gate | Opening | Fits (normal speed) | Too tall (ducks or blocked) |
|---|---|---|---|
| 1 | 1.4 | 1 soldier, 1.28 | 2 soldiers, 1.68 |
| 2 | 2.2 | 3 soldiers, 2.02 | 4 soldiers, 2.37 |
| 3 | 3.0 | 6 soldiers, 3.00 | none |

Passage itself still follows the soldier-count rule of §5.5; the drawing only makes it visible.

**Mutants.** A mutant (§10.10) is a naked, flesh-coloured, deformed figure, bristling with veins and lumps. It has no torso symbol and no player-coloured sleeves, because no player controls it. A mutant is drawn at twice the height of a 6-soldier figure, 6 levels, whatever number of soldiers it holds, so it stands twice as tall as any controllable unit.

**Symbol colour.** The three base types are the paint primaries:

| Type | Colour | Shape |
|---|---|---|
| Melee | Yellow | Diamond: a square standing on a corner, with points up, down, left, and right |
| Magic | Magenta | Circle |
| Ranged | Cyan | Triangle pointing down |

A combined unit mixes the colours as paint mixes: each type removes one colour of light. With \(m\), \(g\), and \(r\) the numbers of Melee, Magic, and Ranged soldiers and \(M\) the largest of the three, the symbol's red, green, and blue light levels, from 0 to 1, are

\[
\text{red}=1-\frac{r}{M},\qquad \text{green}=1-\frac{g}{M},\qquad \text{blue}=1-\frac{m}{M}
\]

Two types give the colour between them: Melee-ranged green, Melee-magic red, Magic-ranged blue. All three give black, so Melee-magic-ranged and 2 Melee · 2 Magic · 2 Ranged are black and every siege brute is dark.

The colour wheel then shows who beats whom: each colour beats the colour one third of the wheel behind it, on the wheel red, yellow, green, cyan, blue, magenta. Cyan Ranged beats yellow Melee, yellow Melee beats magenta Magic, and magenta Magic beats cyan Ranged. Among duals, green beats red, red beats blue, and blue beats green.

Melee and Ranged, which counter each other, differ along the blue-yellow direction, which red-green colour blindness preserves.

**Symbol shape.** The shape is built in three steps. First remove the complete Melee-Magic-Ranged sets: \(k\) is the smallest of \(m\), \(g\), and \(r\), and \(m'=m-k\), \(g'=g-k\), \(r'=r-k\) are the soldiers left over.

1. **Kite.** The leftover Melee and Ranged soldiers set a four-pointed outline with points at \((0,1)\), \((1,y)\), \((0,-1)\), and \((-1,y)\), where \(y=r'/(m'+r')\). All Melee gives the diamond (\(y=0\)); all Ranged gives the downward triangle (\(y=1\)); a mix gives a kite whose side points rise as Ranged grows.
2. **Rounding.** The leftover Magic share \(t=g'/(m'+g'+r')\) moves the outline toward a circle: in every direction from the centre, the outline's distance is \((1-t)\) times the kite's distance plus \(t\) times the circle's.
3. **Hexagon.** The share of soldiers in complete sets, \(h=3k/(m+g+r)\), moves the outline the same way toward a regular hexagon with points up and down. Melee-magic-ranged and 2 Melee · 2 Magic · 2 Ranged have \(h=1\) and are perfect hexagons.

So Melee-ranged units are kites, Melee-magic units rounded diamonds, Magic-ranged units rounded triangles, and siege brutes lean toward the hexagon. Colour and shape both come from three soldier counts through two formulas, so all 83 symbols need no hand-drawn art. `docs/unit-symbols.html` draws every symbol by size; open it in a browser, where its first colour system is this one.

## 18.3 Buildings

Buildings use a consistent modular architectural language, and their shapes show their function.

Towers show their height and garrison state. Walls visibly connect their nodes.

Production buildings take the shape and colour of their type's symbol (§18.2): barracks are yellow diamond, magenta circular, and cyan triangular buildings, connected by tubes to the faces of the combining center, a black hexagon. The university stacks on top of the combining center.

The combining center reads as the center of a production complex.


Resource buildings show their purpose by their shape and the activity around them.

Sluice gates show their open or closed state and the water level on each side.

## 18.4 Terrain

**Ground is greyscale by elevation.** The ground's lightness states its elevation: darkest grey at the lowest level, \(Z=-7\), and lightest grey at the highest, \(Z=+7\), in 15 even steps (§3.1). Neither end is pure black or white. Hue is left to the unit symbols and to the grid lines inside zones of control (§18.5), so coloured symbols stand out on any ground, and their dark outlines keep them readable on light ground.

Water is crystal clear, like spring water over limestone or sea over a white sand beach: the grey ground beneath shows through, and the water itself shows by surface shine, ripples, and flow (§18.6).

Within that grey, terrain uses a stylized material system with clearly distinguishable states, shown by surface pattern rather than hue:

- Soil.
- Stone.
- Metal ore.
- Time crystal.
- Excavated ground.
- Rubble: a surface prism of any material that records stone and metal (§6.3).
- Fertile farmland.
- Depleted farmland.
- Water.
- Mud.

A player recognizes terrain changes without interface labels.

## 18.5 Underground and level views

The views let a player watch and command the underground and the inside of structures without losing track of the surface. Every view obeys sight (§10.6): it never shows a cell, unit or material that the player's map state hides.

**Surface view.** The default view shows the world from above, with ground opaque except where the see-through setting below makes it transparent.

**See-through ground.** Ground above underground cells that the player has seen is drawn partly transparent, so tunnels, chambers and the units in them show through the surface. The player switches between three settings:

| Setting | Where the ground is see-through |
|---|---|
| Graded (default) | Above every underground cell the player has seen, own or enemy. Most transparent above visible cells, where units show; less transparent above fogged cells, where units do not show. |
| In sight only | Only above underground cells that are visible now. |
| Off | Nowhere. |

Black cells never show through in any setting.

Consequence: a player can follow a tunnel raid and a surface fight on one screen. An enemy tunnel shows through only once the player has seen it.

**Level views.** A level view cuts the world horizontally at one elevation and removes everything above the cut. The cut level is drawn sharp, with the grid of hexagonal cells shown in lines thinner than the outlines of the unit symbols (§18.2), in the colours that the paragraph "Grid colour" below states. The player picks the cut with the number keys:

- **1 to 7** cut at level −1 to −7.
- **Holding U with 1 to 7** cuts at level +1 to +7.
- **0** returns to the surface view.

**Several levels at once.** Holding two or more number keys together for 1 s (provisional) shows those levels together: holding 2, 3 and 4 shows levels −2, −3 and −4. Every other level is hidden entirely; the levels shown keep their greyscale by elevation (§18.4), so they can be told apart. With U held, the same works for levels above ground. A single key pressed alone acts at once, as above.

The player switches between three styles of level view:

| Style | What shows |
|---|---|
| Cut with faded depth (default) | The cut level sharp; levels below it faded, deeper ones darker. Surface units and buildings show as outlines. |
| Cut level only | The cut level and nothing else. |
| All levels | Every open underground cell at once, with no cut. Ground colour (§18.4) tells the depths apart. Overlapping tunnels at different depths cover each other. |

**Grid in views of several levels.** A view of several levels draws the grid at the top of the highest level it shows. On every other underground level it shows, and in the style All levels, it draws the grid in the cells where the player sees activity, and in the cells up to 2 steps around them. Activity is a unit, a building under construction, a prism being dug or filled, or moving water.

**Grid colour.** Inside a player's zone of control (§5.8) the grid lines take that player's colour; elsewhere they are white.

A level view above ground cuts through towers and other structures. Inside its own structures the player sees the units on each level. An enemy structure shows only its outside, because units inside structures are hidden (§10.6), except where a spy inside sees them (§12.2).

**Commands in level views.** Selection and orders work in every view. Digging orders and underground wall placement apply to cells of the cut level. A unit ordered to a cell on another level finds its own path through tunnel mouths and ramps.

**Selected units.** The view never changes by itself when the player selects a unit. One key switches to a level view cut at the level of the selected unit, and switches back.

**What the cut level shows.** Each underground cell is drawn by its map state:

- **Visible:** its material, any deposit, open space, water, walls, foundations and units.
- **Fog:** its material, deposit, open space and structures as last seen; no units.
- **Black:** a plain dark fill, the same for every material.

**Geology is discovered by digging.** An underground cell's material and any deposit in it become known when an open cell beside it is in sight of one of the player's units. With prospecting (§8.6), cells up to 2 cells from such an open cell become known. Before that, the cell is black, even directly under the player's own base. Consequence: where to dig is a guess until scouting tunnels reach the area. A player cannot see in advance whether stone or ore that must be mined (§6.2) or a large deep deposit (§8.5) lies ahead.

**Spatial alignment.** All views share one camera position and one cell grid, so a cell stays at the same place on screen when the player changes view.

The level view shows:

- Tunnel connections.
- Underground walls.
- Water levels.
- Flooded passages.
- Foundations.
- Excavated support areas.

**Key layout.** Every key is rebindable. The number keys are taken by level views, so F1 to F8 select control groups 1 to 8, and Ctrl with F1 to F8 assigns the selected units to them (provisional).

## 18.6 Water and surface-state feedback

Water flow direction is visible. Each channel state has its own look:

- Filled with water.
- Drained.
- Muddy.
- Recovered.

Flooding is clearly visible, in tunnels and underground buildings as well as on the surface.

## 18.7 Combat and structural effects

Visual effects show game state:

- Cracks and deformation show the structural state, which follows hit points only (§6.5).
- Dust and falling debris show a collapse while it happens. Lost support shows nothing before the collapse (§6.5).
- Rising water indicates flooding.
- Mud coloration indicates reduced movement.
- Temporal distortion indicates rewind.
- Glider-building effects indicate that a tower cannot fire.
- Glider altitude and trajectory are readable.

No effect hides simulation state that the player's sight reaches, and no effect shows what the player's sight does not reach (§10.6).

## 18.8 Attack alert

The attack alert, a sound, plays when a player enters the under-attack state (§5.5): an enemy attacks one of the player's units or structures, or the player sees an enemy ladder raised against one of its walls, after 10 seconds with neither. An attack on a wall counts only if the player sees it (§5.1). The sound does not repeat while attacks continue, so it marks the start of each engagement rather than every hit. The sound plays only for the attacked player.

## 18.9 Drawing walls, tunnels, and excavations

Long walls, tunnels, and dug volumes are drawn as shapes, not ordered cell by cell. Every drawing tool shows a ghost of the result before the player confirms it, labelled with its dimensions, its number of prisms or wall levels, its resource cost, shoring timber included (§6.2), and its pile site with the pile it will make. Cells the order cannot use show red. Cells whose geology is still unknown (§18.5) show as unknown, and the cost covers only the cells that are known. Holding Shift adds the shape to the end of the worker queue instead of replacing it. Escape cancels; Backspace removes the last point placed.

**Walls.** The player clicks points along the line the wall should follow. Each click places a node (§5.1): a tower, or a gate if the player holds G while clicking. Clicking an existing node connects to it instead of placing one. Walls join the nodes in order. Clicking the first node closes the loop; Enter or a double click ends an open line. While drawing, the mouse wheel sets the height of the segment being drawn, and the wheel with Ctrl sets its depth underground (§5.3). Each segment keeps its own height (§5.2), which the player can change afterwards by selecting segments and using the wheel again.

**Tunnels.** The player first sets the tunnel's width and height with the bracket keys; the preview shows which unit sizes fit through it (§6.1). The player then clicks the start, on the surface for a new mouth or on an existing tunnel, and clicks points along the route. The number keys (§18.5) set the level of the next point; between two points at different levels the tunnel slopes evenly. Enter ends the tunnel.

**Excavation volumes.** In a level view, the player drags a rectangle on the cut level, then moves the mouse up or down, or uses the wheel, to set the depth \(z\) in levels downward from the cut. The rectangle snaps as the player drags it: its top and bottom sides lie halfway between two rows, and its width is a whole number \(x\) of cell widths. The volume holds every cell whose centre lies inside the rectangle or on its left side, so each of its \(y\) rows holds \(x\) cells (`Q-GEN-079`). The ghost is labelled with its size and volume, for example 8 × 5 × 3 = 120 prisms. Workers dig every soil cell in the volume. Stone, ore, and crystal cells are left in place unless the player turns on mining for the order (§6.2), in which case the workers mine them and their loads go to storage. The same tool, with F held, fills a volume with soil instead (§6.3). A trench dug to water fills and becomes a channel (§7.2).

Consequence: a player can lay out a ring of walls, a tunnel to an enemy foundation, or a basement for an underground building (§6.6) in one action, and sees its full cost and its pile before committing a worker.

## 18.10 Orders

A player can give units these orders: move; attack, a unit, a structure or a trade carrier (§8.8); attack-move; patrol; hold position (§10.11); stop; gather; build; dig; fill; repair; recycle (§8.7); enter, a tower or a building; leave; launch glider; land (§13.9); merge and split (§10.8); and a rally point for new units. Special orders stated in their own rules: jump down from a wall top (§5.1); open and close a gate (§5.5); cross a wall by ladder, and set a brute's ladder mode or breach mode (§5.6); open and close a sluice (§7.8); choose a farm's method (§8.2); burn a forest cell (§8.4); make, accept, refuse and withdraw a trade offer and declare a trade embargo (§8.8); the workers' switch order, release order and priority list (§9.4); start a research item (§11.3); combine spies into a combo spy (§12.1); detection mode and enemy control of spies (§12.2); cloak, phase, set a charge with its shape, as a regular blast or as a warp explosion with its target, set a stasis bomb, and convert, with the time a building stays converted (§12); heal as a field medic (§12.6); turn a glider (§13.9); relaunch from an enemy tower or take it (§13.11); surrender, pause, resume, agree to end a pause, set the cooperation level toward a player, and block and unblock the messages of a player (§5.8); request a rewind (§15.4); and the drawing tools of §18.9.

---

# 19. TECHNICAL ARCHITECTURE

## 19.1 Core simulation systems

The simulation consists of these systems:

- Terrain representation.
- Elevation and excavation.
- Material conservation and piles.
- Water flow and flooding.
- Sluice gate state and held volume.
- Structural support and collapse.
- Building placement.
- Unit movement.
- Land, water, underground, and aerial transport.
- Resource production and processing.
- Military combat.
- Line of sight, fog of war, and the black map.
- Intelligence count and counter recommendation.
- Unit merging, field merging, and mutants.
- Zone of control and victory.
- Production and research.
- Espionage and sabotage.
- Temporary building conversion.
- Temporal history and rewind.
- Market trading, trade offers, trade carriers, and trade embargoes.
- Automatic assignment of workers, and behaviour of soldiers without orders.
- Teams, cooperation levels, match start, pauses, and elimination.
- Population and housing.
- Healing and hospitals.
- Gliders and anti-air.
- Time worms.
- Multiplayer authority.

The server resolves:

- Terrain modification.
- Excavation.
- Soil deposition.
- Water movement.
- Sluice gate operation.
- Gate opening and closing, and unit passage through gates and tunnels.
- Building placement.
- Structural collapse.
- Unit movement.
- Combat.
- Merging, splitting, and mutants.
- Research.
- Trade offers, trades, and trade embargoes.
- Automatic assignment of workers.
- Cooperation levels and pauses.
- Healing.
- Spy conversion.
- Building conversion.
- Zone of control, capture, and victory.
- Glider launch and flight.
- Time Crystal expenditure.
- Rewind resolution and the shown replay.
- What each player sees.

## 19.2 Engine and language

The game uses Godot for everything the player sees and hears, and Rust for every rule that decides an outcome. The Rust rules live in a library that has no dependency on Godot. Godot calls that library through godot-rust, a maintained project that lets Rust code register classes and functions that Godot calls directly.

The split has three consequences:

- The rules run without Godot, so the same code serves as the game's simulation, the headless multiplayer server, and the automated tests. Claude can build and test the rules in a cloud session that has no graphics.
- Godot never decides an outcome. It only draws the state it receives and turns player input into commands. A modified client therefore cannot change the result of a fight or reveal hidden units (§19.6).
- If godot-rust ever stops working on a platform, only the thin layer between Godot and Rust changes. The rules and their tests stay (§19.8).

**Versions.** The project pins one Godot version, one godot-rust version, and one Rust compiler version together. At the start these are Godot 4.7, godot-rust 0.5 and the Rust stable release current at that time. godot-rust publishes a minor release about every 6 months and supports each Godot version for 1–2 years. Upgrades happen together, at most once per godot-rust minor release, and only after the full test suite passes on the new versions. godot-rust occasionally changes its interface between minor releases and publishes a migration guide for each change, so an upgrade is a planned task, not a routine update.

## 19.3 Code layout

The repository holds one Rust workspace and one Godot project:

| Part | Kind | Contents | Depends on |
|---|---|---|---|
| `crates/sim` | Rust library, no standard library | Every game rule: terrain, excavation, water, structures, units, combat, sight, economy, research, espionage, gliders, zones, victory, rewind. | Nothing outside the Rust core language, memory allocation, and other libraries that also need no standard library. |
| `crates/protocol` | Rust library, no standard library | The command and view message types that pass between server and client, and their encoding. | `sim` |
| `crates/server` | Rust program | The headless match server: runs `sim`, receives commands, sends each player its view, keeps the snapshots of §19.5. | `sim`, `protocol`, a network library |
| `crates/godot-bridge` | Rust library loaded by Godot | Godot classes that connect to a server, send commands, and hand each received view to Godot scripts. Runs an in-process server for single-player and local matches. | `protocol`, `server`, godot-rust |
| `crates/sim-ffi` | Rust library with a C interface | About ten C functions over `sim`: create a match, apply a command, step a tick, save a snapshot, restore a snapshot, read a player's view. Unused on PC; kept compiling for the console path of §19.8. | `sim` |
| `godot/` | Godot project | Scenes, meshes, materials, shaders, animation, audio, user interface, camera, input. Scripts in GDScript. | `godot-bridge` |

**The simulation needs no standard library.** Rust's standard library is the part of Rust that calls the operating system for files, threads, clocks and networking. `crates/sim` is written without it. Rust calls such code `no_std`: it uses only the core language and memory allocation. This costs little, because a deterministic simulation must not read the clock, the operating system's random source, or the file system anyway. The library gets each of the four things it would otherwise take from the operating system as follows:

- **Memory:** the program that embeds the library supplies the allocator.
- **Time:** the simulation counts ticks (§19.4) and never reads a clock.
- **Randomness:** a seeded random generator whose state is part of the world state, so a replay from a snapshot draws the same numbers (`Q-F1-006`). The server forms the seed by chance when a match with at least one human player is set up, and no player learns it before the match has ended. A match between computer players and a test name their seed.
- **Parallel work:** the simulation splits a tick's work into independent jobs and asks the embedding program to run them (§19.4).

Consequence: `crates/sim` compiles for any processor that Rust's compiler supports, with or without an operating system, which keeps consoles open (§19.8).

**Godot scripts hold no rules.** GDScript, Godot's own scripting language, is used for scene logic: which mesh to show, which animation to play, which panel to open. Any number that decides an outcome — a range, a cost, a damage value, a timer — lives in `crates/sim` and reaches Godot only as part of a view. Consequence: a balance change is a change to Rust code and its tests, never to a scene file.

## 19.4 Simulation tick and determinism

**Tick.** The simulation advances in fixed steps called ticks, 20 per second of game time (provisional). Every timer, speed and rate in this document converts to whole ticks or to amounts per tick: a unit at 2 cells/s moves 0.1 cell per tick, and the 10 s forging time is 200 ticks. Godot draws at the display's frame rate and places each object between its positions at the last two ticks, so motion looks smooth at any frame rate.

**Determinism.** The same starting state and the same commands always produce the same state, bit for bit, on every machine. Determinism is required for three things: a rewind restores a snapshot and replays the recorded commands (§19.5), a match recording replays exactly, and a test that passes once passes always. The simulation achieves determinism with four rules:

- **No floating-point numbers in the rules.** Floating-point results can differ between processors and compiler settings. The simulation uses fixed-point numbers: integers that count fixed fractions of a unit, for example 1/65,536 of a cell. Functions such as the exponentials in tower cost (§4.2), market prices and spy conversion speed are computed by fixed-point routines in `crates/sim` or read from precomputed tables. Godot converts positions to floating point only for drawing, and applies the ratio of level height to cell width (§3.2) only there.
- **Ordered collections only.** The rules iterate over lists and ordered maps, never over hash maps, whose order of iteration can differ between runs.
- **Commands are stamped with a tick.** The server applies each command at the start of its tick, in a fixed order by player and arrival, so simultaneous commands resolve the same way on replay. The first player changes with every tick: in tick \(n\) the player whose number is the remainder of \(n\) divided by the count of players comes first, and the others follow in ascending number; the commands of one player are applied in the order of their arrival (`Q-F1-007`). Simultaneous rewind requests (§15.4) follow from this rule.
- **Parallel jobs write separate data.** A job — for example the water flow of one map region — reads the state as it is at the moment at which the jobs of its rule start, with what the earlier steps of the same tick changed, and writes only its own region (`Q-F1-008`). No job reads what another job of the same rule writes. The results merge in a fixed order. The outcome is therefore the same with 1 thread or 16, and the embedding program chooses the thread count.

**Speed requirement.** The server must step the simulation at least 20 times faster than real time with no rendering. A rewind does not need this speed, because its replay is shown at the speed of play (§19.5). The requirement stays as the measure by which the largest map and the population are set (§3.2, §21) (`Q-A1-002`).

**Slow systems.** Water flow and terrain settling may update every few ticks instead of every tick, on a fixed schedule, so they stay deterministic. The interval is 4 ticks, which gives 5 updates per second (provisional), until the measurement in Phase 4 (§20) sets it. Soil sliding (§6.3) is terrain settling: slides are processed only in the ticks in which terrain settling updates, at most a fixed number in each such tick, in a fixed order, so that a large slide costs the same time per update as a small one. The number is 500 (provisional), which is 2,500 slides per second at an interval of 4 ticks, until the measurement sets it (§21).

## 19.5 Rewind: snapshots and replay

The world state is split into two parts:

- **Reversible state:** everything §15.2 lists, including each player's map state and intelligence count, and the random generator's state.
- **Ledger:** what a rewind must not undo — the crystal expenditure ledger (§15.3), each player's rewind seconds used (§15.4), the pauses each player has used, the running pause with its player, and the pause queue (§5.8), the match clock that counts real time played (§15.8), and the time-worm window. The ledger is stored apart from the reversible state and only moves forward.

The server keeps every command the players gave, stamped with its tick, for the whole match. It saves a snapshot of the reversible state every 10 s (provisional) and keeps those of the last 10 minutes of game time for each player of the match: 20 minutes in a match of 2 players, 80 minutes in a match of 8. Each snapshot stores only what changed since the previous one. To rewind to tick \(t\), the server restores the last snapshot at or before \(t\) and replays the recorded commands up to \(t\). Commands after \(t\) are discarded, because the players act again from the restored world. A discarded command is never applied again. The server keeps it in a separate list, together with a record of each rewind: the tick in which it was carried out and the tick to which it went. A match recording can therefore show the match with its rewinds. A command that a player gave before its game showed the rewind is not carried out: the server rejects every command that waited during the tick of the rewind, that reached it during the rewind, or that a client sent before it received the first view after the rewind.

One rewind goes back at most 10 minutes from the moment of its request, because that is a player's whole allowance (§15.4). Rewinds of several players that follow each other go back at most the sum of their allowances, which is the time whose snapshots the server keeps. A rewind replays at most 10 s of game time. The server computes the replayed ticks at the speed of play, one tick in the real time of one tick, and sends every player its view and the events of each replayed tick, so that the players see and hear that time again (§15.4). During the shown replay the server rejects every command of a client except a pause (§5.8). A server that runs without clients, in a test or in a match between computer players, computes the replayed ticks without waiting.

Consequence: rewind needs no separate undo code in each system. Every system is rewindable as long as its state is part of the reversible state and its rules are deterministic, which the tests of §19.7 check.

## 19.6 Multiplayer

The server is the only authority (§19.1). Each client sends commands and receives a view: the part of the world that its player sees, with fogged cells as last seen and black cells empty (§10.6). A client never receives the full world. Consequence: a modified client cannot reveal hidden units, soldiers inside towers, or tunnels, because their data never reaches it. A design where each client runs the full simulation from shared commands, common in other strategy games, would send every player the whole world and is therefore not used.

The client does not predict outcomes ahead of the server. It draws the last two views it received and moves smoothly between them, and a command takes effect one round trip after the player gives it. In a real-time strategy game, a delay of about 0.1 s between order and visible response is common and accepted.

Single-player and local matches run the same server inside the game process, through `godot-bridge`, so there is one code path for every kind of match.

The network library and the online platform services (matchmaking, accounts) are chosen in Phase 12 (§20, §21).

## 19.7 Tests

`crates/sim` carries the tests. Every number this document states as a result of its rules becomes a test, so a rule change that alters a stated result fails a test that cites the section. Examples:

- **Range head start (§10.2):** with damage dealt as an even flow, all 195 fights in which a smaller unit beats a larger one on flat ground keep their winner. The test is restated from the list computed with hits (§10.2).
- **Siege brute damage (§5.7):** Melee-magic-ranged deals 30/s, 2 Melee · 1 Magic · 1 Ranged 32.5/s, 2 Melee · 2 Magic · 2 Ranged 60/s.
- **Ladders (§5.6, §5.7):** a unit crosses a 4-level ladder in 4.0 s and a 7-level ladder in 7.1 s; 55 units cross a 4-level ladder before its brute falls.
- **Forging (§10.8):** a 6-soldier unit merges in 120 s and splits in 30 s.
- **Burning (§8.4):** burning at harvest age gives fertility 1.0, at twice harvest age 2.6, wild forest about 4.0.
- **Rewind (§15):** stepping a match, rewinding to tick \(t\) and comparing with a saved copy of tick \(t\) gives identical reversible state, and the ledger is unchanged; simultaneous requests resolve to the longest; a player cannot rewind more than 600 s in total in a match, and a rewind does not restore that count; time worms open after more than 5 minutes of rewinds within 10 minutes.
- **Undermining (§6.5):** a structure with one supporting column stands, and falls in the tick in which that column breaks; a tower that sinks 2 levels loses 2/7 of its maximum hit points.
- **Hill speed (§10.5):** a unit walks 10 cells uphill and 10 cells back down in the time it walks 22.36 cells on flat ground.

Two further tests run on every change:

- **Determinism:** the same recorded match runs on Windows, macOS and Linux, and the state at every tick compares equal across all three.
- **No standard library:** `crates/sim` and `crates/protocol` compile for `aarch64-unknown-none`, a 64-bit ARM processor with no operating system. Any code that needs the standard library fails this build on the day it is added (§19.8).

The automated build also starts the Godot project with no window and runs a short scripted match, which checks that the bridge loads and that views reach Godot.

## 19.8 Platforms

| Platform | Path | Status |
|---|---|---|
| Windows, macOS, Linux | Godot export with `godot-bridge` | Supported by Godot and godot-rust. |
| PlayStation, Xbox, Switch | Port by a Godot console porting company | Needs checking under a console licence. |
| Web, Android, iOS | — | Not targets. godot-rust support there is experimental. |

**Consoles.** Console development tools are confidential, so whether godot-rust runs on them cannot be confirmed publicly; godot-rust's documentation says it cannot support consoles without access to those tools. The two possible obstacles and their answers:

- **Rust's standard library may not exist for a console.** `crates/sim` does not use it (§19.3). It needs only Rust's compiler to produce code for the console's processor: PlayStation 5 and Xbox Series use 64-bit x86, the same family as PC, and Switch uses 64-bit ARM. The networking in `crates/server` does use the standard library and would be rewritten over the console's own network interface.
- **A console may not load libraries at runtime**, and godot-rust is loaded at runtime. The answer is `crates/sim-ffi`: it is compiled into a static library, and a small C++ Godot module calls its C functions. A module is compiled into the engine itself, and console porting companies build Godot from source, so the module needs no runtime loading.

Two checks remain that only a licensed porting company can make, and they are the first task of a console port: whether Rust compiler output links with each console's toolkit, and whether the company compiles custom modules into its Godot build. If Rust proved impossible on one console, only `crates/sim` would need translating to C++; the tests, the protocol and the Godot project stay.

**Web, Android and iOS** remain possible later by the same module path, because Rust's own support for those platforms is established; only godot-rust's is experimental.

---

# 20. DEVELOPMENT ROADMAP

`PLAN.md` holds the plan of work that is in force: its stages, milestones and tasks. The phases below list the systems of the game by subject and are kept in line with the rules of this document.

## Phase 0 — Engine foundation

- Create the Rust workspace and Godot project of §19.3, with Godot, godot-rust and Rust versions pinned.
- Implement the tick loop, fixed-point numbers, the seeded random generator, and tick-stamped commands.
- Implement snapshot save and restore, command replay, and the ledger, on a minimal world of one unit on flat ground.
- Implement the in-process server and the view sent to Godot; draw the one unit moving.
- Set up the automated build: tests, the three-platform determinism check, the no-standard-library build, and the headless Godot match.

## Phase 1 — World geometry

- Implement terrain cells.
- Implement the 15 levels.
- Implement terrain materials.
- Implement building flatness checks.
- Implement map generation: symmetric and balanced maps, entry points, lodes and pockets, the map number (§3.2, §15.5).
- Implement the surface view, see-through ground, and level views with their key controls (§18.5).

## Phase 2 — Construction and fortification

- Implement towers.
- Implement logarithmic height scaling.
- Implement tower range from height (§4.3).
- Implement tower housing, its loss below water, and garrison.
- Implement walls between towers and gates.
- Implement underground wall construction.
- Implement gates: opening height, tower-equal cost, passing rule by unit height.
- Implement ladders: conversion at the wall, stacking up to 13 levels, size limits, ladder mode and breach mode, climbing at ladder speed, stepping off onto wall tops, conversion back to a siege brute, fall damage.
- Implement structure hit points, siege brutes, and wall breaches.
- Implement city centers, time towers, zones of control, closed rings, open zones, capture, and victory.
- Implement the start by glider, teams and cooperation levels, the elimination countdown, surrender, pauses with the pause queue, and messages with blocking (§5.8).

## Phase 3 — Excavation and material conservation

- Implement tunnels.
- Implement digging of soil, slow mining of stone, ore and crystals, shoring, and one-load worker trips.
- Implement soil surfaces that slide to their slope limit, and piles that collapse buildings they cover.
- Implement rubble and its record of stone and metal.
- Implement automatic safe pile sites and manual sites with the burial warning.
- Implement the drawing tools for walls, tunnels, and excavation volumes (§18.9).
- Implement underground buildings, flooding damage to them, and unit escape from flooding.
- Implement displaced material.
- Implement transport and deposition of dug soil.
- Implement fill.
- Implement soil ramps onto walls (§6.4).
- Implement pile effects on building placement and water flow.

## Phase 4 — Water and transportation

- Implement water sources.
- Implement gravity-driven surface flow.
- Implement channels.
- Implement water redirection.
- Implement sluice gates: open and closed state, flow by head difference, release of held volume on destruction.
- Implement underground flooding.
- Implement water transport.
- Implement channel draining and mud.
- Implement channel access and enemy exploitation.
- Implement pumps.
- Measure water and terrain update cost on a full-size map; choose the flow rule and update interval (§19.4).

## Phase 5 — Structural integrity

- Implement support zones, roofs, and support columns.
- Implement structural states.
- Implement undermining.
- Implement collapse, falling ground, and sinking towers.
- Implement repairs and countermeasures.

## Phase 6 — Economy

- Implement food, timber, stone, and metal.
- Implement farms and soil fertility.
- Implement standard, intensive, and permaculture farming.
- Implement tree planting and forest growth.
- Implement finite mining deposits.
- Implement smelting.
- Implement recycling losses.
- Implement wild-source gathering, the quarry and lumber mill, and research slots from resource buildings.
- Implement forestry research and slash and burn.
- Implement recycling.
- Implement the automatic assignment of workers, the priority list, the switch order, and the release order (§9.4).

## Phase 7 — Production and research

- Implement the three barracks.
- Implement the hexagonal combining center with six faces connected by tubes to barracks, two of each type, unit feeding, type limits, and the stacked university.
- Implement the university's tech tree and parallel slots.
- Implement production queues and costs.

## Phase 8 — Military

- Implement three base unit types.
- Implement damage types and resistance.
- Implement tower garrisons and firing.
- Implement merging up to 6 soldiers per unit.
- Implement field merging and splitting with the intelligence-ranked grouping list.
- Implement mutants.
- Implement combined-unit types.
- Implement battlefield movement and combat by hits.
- Implement soldier behaviour without orders and the orders of §18.10 (§10.11).
- Implement line of sight, fog of war, and the black map.
- Implement the intelligence count and counter recommendation.

## Phase 9 — Gliders and aerial combat

- Implement launchpad tops.
- Implement glider cost.
- Implement glider building time, storage, and the launch queue.
- Implement tower weapon lockout during glider building.
- Implement altitude segments.
- Implement edge-to-edge flight calibration.
- Implement wall clearance.
- Implement landing on terrain, towers, walls, and gates; tower capture and retaking.
- Implement glider steering.
- Implement altitude-based anti-air engagement and the turning of gliders by hits (§14.5).

## Phase 10 — Espionage

- Implement spy disguise as an enemy worker.
- Implement spy sight and the enemy control switch.
- Implement spy detection, including detection by seen acts (§12.2).
- Implement unit conversion.
- Implement the spy explosive volume, charge shapes, regular blasts and warp explosions, and timed, proximity, and instant charges.
- Implement spy detection mode, automatic detection within one cell, spy duels by zone, cloaking, phasing, stasis bombs, and field medic healing.
- Implement hospitals.
- Implement markets, trade offers, player trade deals with trade carriers, trade embargoes, and nonplayer trade with exponential prices.
- Implement sabotage.
- Implement building conversion by single and combo spies.
- Implement temporary enemy-building production.

## Phase 11 — Temporal warfare

- Implement state history and snapshots.
- Implement one-second-per-crystal rewind.
- Implement persistent crystal expenditure.
- Implement shared timeline restoration and the shown replay.
- Implement the rewind allowance.
- Implement time worms and portals.
- Test interactions with terrain, water, structures, units, gliders, and espionage.

## Phase 12 — Multiplayer and balancing

- Choose the network library and online platform services.
- Implement the networked server and per-player views over the network.
- Optimize terrain and water updates.
- Test large fortification networks.
- Test extensive excavation.
- Test flooding and water transport.
- Test aerial deployment and anti-air.
- Test temporal exploits.
- Balance costs, production rates, combat, and logistics.

---

# 21. OPEN DESIGN DECISIONS

The following details need to be settled before the specification becomes a final implementation contract. Design decisions change how a system works. Playtesting values are numbers a prototype can start with as placeholders and tune in play; several already have provisional values in the sections cited. §23 lists every provisional value with its status.

## Design decisions

- The largest map width and height (§3.2), 512 cells along a row and as many rows provisional, set by measured server speed and memory.
- Population the map's stone allows, 300 per player provisional, to be confirmed by measuring how many units a low-performance computer can simulate (§9.2).
- Research items beyond those listed in §8, §11.3, §12 and §13 (§11.3).
- Fight results with hits: every fight table of this document, computed again with the provisional \(t_{\mathrm{hit}}\) and \(t_{\mathrm{strike}}\) and each time one of them changes (§10.2).
- Whether the human chain returns. It was removed on 2026-12-09: workers standing at equal distances along a route and handing loads on with no time lost move no more loads than the same workers carrying at the rate of §6.2. It is considered again only if testing shows that carrying limits digging at a full dig face.
- Whether units larger than a given size take more than one cell and block by size (§10.5).
- Whether a later research item lets towers drop a glider one level per hit (§14.5).
- The questions of `spec/questions.md` that the owner has not yet answered. Each is marked by its identifier in the section it concerns.

## Playtesting values

- Food, timber and metal cost of merging (§11.2), and the extra timber of a brute's ladder (§5.6).
- Hit points of towers, gates, sluices, and buildings (§5.7, §7.8); ordinary damage to structures (25%), siege brute damage (4×), and brute protection from towers (10%) (§5.7).
- Wall hit points per level (930) and repair time (2× the breach time) (§5.7).
- Support ring (1 cell), roof thickness (the structure's height), tower sinking damage (1/7 per level), and the limits between structural states (§6.5).
- Pump flow rate, and whether it depends on the lift height (§7.9).
- Yield of one cell of a standard farm on fresh land, \(Y_{\max}\); the rebuild amount, the rebuild cost and the building cost of a farm cell; the hill yields of standard and intensive farms (§8.2).
- Timber a permaculture farm yields every 15 minutes (§8.2).
- Most timber one cell can hold, \(B_{\max}\) (§8.4).
- Surface deposit size \(S_0\) (10 prisms), and the ratio of 2 per level of depth (§8.5).
- Effects of the agricultural and mining research items (§8.3, §8.6); forestry research multipliers (§8.4); cost and duration of every research item (§11.3).
- Mutant damage taken (25%), derived from a target such as the share of mutants that reach the maker's time tower against a given defence (§10.10).
- Crystal cost of a time tower, which also caps crystal storage in city centers (§15.7).
- Hospital capacity (§10.9).
- \(\beta\), the fraction of tower cost that a wall costs (§5.2).
- How much each wild source holds, and whether any wild source other than time crystal regrows, and the number and the levels of the pockets in each player's share (§8.1, §15.5).
- Storage maximum of each resource building, and the city center's bare minimum (§8.1).
- Nonplayer market price-movement rate \(\lambda\) (§8.8); the starting price of each resource; the price factors of a trade embargo, how long they last, how long the right to declare lasts (60 s) and how long the lock lasts (30 minutes); hit points, speed (125% of unit speed) and capacity of a trade carrier; the time after which a trade offer ends (60 s) (§8.8).
- Time one spy takes to convert a unit, and a building (§12.3, §12.5).
- How much faster spies convert an eliminated player's neutral units (§5.8).
- Tower cost constants \(C\), \(a\), \(H_0\), and the share of stone, timber, and metal (above level 7) in each level's cost (§4.2).
- Food cost of workers and of each soldier type, the time to recruit a worker and the time to produce a soldier (§11.1); food cost and recruiting time of a spy (§12.1).
- Soldier hit points (100), soldier damage per second (10), the time between hits, \(t_{\mathrm{hit}}\) (1 s), and the strike time, \(t_{\mathrm{strike}}\) (0.5 s) (§10.2).
- Worker hit points (100) and worker damage (9 per second) (§9.1); spy hit points (100), spy damage (10 per second) and spy damage taken (50%) (§12.1); spy against spy, 2× and 0.5× by zone (§12.2).
- Time a launch tower takes to build one glider (§13.7); glider speed (§13.3); the heading a hit gives a glider (§14.5).
- Rate of a mutant's hits on structures (§10.10).
- Trigger range of a proximity mine (§12.4).
- Largest side of a charge, 7 cells and 7 levels (§12.4).
- Time a spy seen acting stays shown as a spy (§12.2).
- Number and speed of time worms (§15.8).
- Rewind allowance per player (§15.4).
- Time to dig a prism of soil and to mine a prism of stone, ore, and crystal (§6.2).
- Size of a load in resource units (§6.2).
- Soil pile slope, 1 level above each neighbouring cell (§6.3); shoring timber per underground prism (§6.2).
- Level height as a fraction of cell width, and the hill speed factors (§3.2, §10.5).
- Smallest map, 128 cells along a row and as many rows (§3.2).
- Wall thickness (1 cell), tower footprint (4 cells in a rhombus, `Q-GEN-071`) and gate depth (1 cell) (§5.1).
- Gate closing time, 3 s (§5.5).
- Ladder climbing speed, 90% up and 110% down (§5.6).
- Attackers on one cell of a straight wall, 2 from each side (§5.7).
- Damage to an ordinary building that water covers completely, 50% (§6.6); height in levels of each ordinary building (§16).
- Water counted in whole levels (§7.1); gravitational acceleration \(g\) (7.0 levels per second squared) and discharge coefficient \(C_d\) (0.6) of a sluice (§7.8).
- Fall without damage, 1 level (§10.5).
- Splitting time, a quarter of the field merging time (§10.8).
- Glider cost, 25 of each resource per soldier (§13.6); launch time, about 1 s (§13.7).
- Hold time of the several-level view (1 s) and the keys of the control groups (§18.5).
- Idle time of a worker after construction before it is free; blocked job retry (10 s); the look-back for deliveries (60 s); the interval of the automatic assignment (2 s), its share of free workers on jobs (50%), its rebalancing limit (20 loads) and its reach (30 cells) (§9.4).
- Cost of city centers after the first and of the time tower, and the population a city center houses (§5.8, §15.7).
- Number of starting workers, starting altitude of the first glider, the elimination countdown, the match speed factors, and the number and length of player pauses (§5.8).

## Technical decisions

- Cell-to-cell water flow rule, chosen by measured speed in Phase 4 (§7.1).

- Network library and online platform services: matchmaking, accounts, store integration (§19.6, Phase 12).

## Technical values

- Tick rate, 20 per second (§19.4).
- Snapshot interval, 10 s (§19.5).
- Water and terrain update interval, 4 ticks (§19.4).
- Soil slides processed in each update of terrain settling, 500 (§19.4).

---

# 22. GAME IDENTITY AND DESIGN SUMMARY

Undermine Time is a strategy game about the consequences of modifying a shared physical world.

Its defining systems are interconnected:

- Towers create vertical fortifications, housing, tower range, and launchpad tops for gliders.
- Walls connect towers and gates into defensive networks above and below ground.
- Gates limit which combined units can leave a fortification, and cost as much as towers of equal height.
- Balanced siege brutes convert into ladders and stack up to 13 levels; units climb over one at a time under tower fire.
- Siege brutes, units with one soldier of each type, break walls and towers and shrug off tower fire. Ladders suit raids; breaches, sized by the brute that made them, suit full assaults.
- Sight grows by one cell per level of height above the ground looked at. The map starts black, and fog shows only what was last seen.
- Intelligence counts each enemy unit a player has seen and recommends a counter army, so hidden soldiers lead it to wrong answers.
- Excavation creates tunnels but also produces displaced material.
- Dug soil changes the surface and must be deposited somewhere.
- Water follows gravity through channels and tunnels.
- Sluice gates let the owner route water in one action and hold water upstream when closed.
- Channels improve logistics, and enemies can use them too.
- Drained channels create temporary muddy terrain.
- Undermining removes the ground that supports a structure, unseen from above, and collapses it when the last supporting column breaks.
- Farms can be intensified at the cost of long-term soil fertility.
- Forestry can provide renewable timber.
- Mining consumes finite deposits.
- Recycling recovers materials with losses.
- Barracks, the combining center, and the university stacked on it determine military capabilities.
- Combining centers create combined units and are the only place to forge siege brutes.
- Each soldier unit wears a torso symbol whose paint-mixed colour and blended shape state its make-up, on greyscale ground that grows lighter with elevation.
- Units merge in the field at twice the forging time of 10 s per soldier, guided by intelligence. Units also split. A merge of more than 6 soldiers makes a hard-to-kill mutant that crosses any terrain and smashes its way home to destroy its maker's city centers and time towers.
- City centers and time towers anchor a zone of control. A player who loses them all opens their land to enemy building, and an enemy who builds a time tower on the ruins of theirs, which hold its crystals, eliminates them. A breach in a ring of walls opens the triangle of ground between the breach and each city center and time tower of the ring, except the ground within 5 cells of them.
- Three base types form a cycle: Ranged beats Melee, Melee beats Magic, Magic beats Ranged. Each type resists the damage of the type it beats.
- Combined units of up to 6 soldiers add up hit points, attacks, and stacked resistances. Up to 3 soldiers the larger unit always wins; from 4 soldiers up a smaller counter unit can beat a larger one.
- Spies pass as enemy workers, can even take the enemy's orders, see twice as far as workers, and infiltrate, convert, sabotage, and convert enemy production buildings for a time.
- Gliders provide aerial deployment, but require tower investment, and sufficiently tall enemy towers turn them off course.
- Time Crystals allow players to reverse events, each player up to 10 minutes per match. After a rewind, every player watches the last seconds before the restored moment again before control returns.
- Each player arrives by glider with three workers and chooses where to found its first city center.
- Workers without orders are assigned automatically to the resource that is short and to open jobs; workers that the player placed stay where they were placed.
- Players choose a cooperation level toward each other, from war to shared ground, and can defect during a match. Destroying a trade carrier lets its owner declare a trade embargo against the destroyer.
- Spy charges have exact box shapes. A regular blast throws the soil onto the surface around it, and a warp explosion moves the soil into the player's own zone of control for one time crystal.

The battlefield is not a static board. It is an evolving system of terrain, structures, materials, water, logistics, units, and time.

**The central premise of Undermine Time is that players do not merely fight over territory. They engineer the conditions under which territory can be occupied, defended, supplied, attacked, and ultimately transformed.**

---

# 23. PARAMETER TABLE

Every number the rules use, in one place. Status: **settled** means decided by design; **provisional** means decided but expected to change in playtesting; **open** means no value yet (§21). The defining section governs; this table must match it. A match with at least one human player uses the values of this table as they stand; only a match between computer players can use changed values of provisional numbers.

## World

| Parameter | Value | Status | Section |
|---|---|---|---|
| Levels | 15, from −7 to +7 | settled | §3.1 |
| Prism | volume of one cell at one level | settled | §3.2 |
| Level height | \(1/\varphi\) of a cell's width, about 0.618 | provisional | §3.2 |
| Smallest map | 128 cells along a row and as many rows | provisional | §3.2 |
| Largest map | 512 cells along a row and as many rows | provisional | §3.2 |
| Players in a match | 2 to 8 | settled | §5.8 |
| Soil pile slope | at most 1 level above each neighbouring cell | provisional | §6.3 |
| Soil slides per update of terrain settling | 500 | provisional | §19.4 |
| Simulation ticks | 20 per second | provisional | §19.4 |
| Server speed requirement | 20 times real time, with no rendering | settled | §19.4 |

## Towers, walls, gates

| Parameter | Value | Status | Section |
|---|---|---|---|
| Tower cost to reach height \(H\) | \(C\left(e^{(H-H_0)/a}-1\right)\) | settled form; \(C\), \(a\), \(H_0\) open | §4.2 |
| Tower metal cost | metal for every level above 7 | settled | §4.2 |
| Share of stone, timber and metal in the cost of a tower | — | open | §4.2 |
| Tower range and sight | \(6+h\); \(h\) is the height of the tower's top above the target's ground and never negative | settled | §4.3 |
| Tower housing | levels not below water + 1, and none when the top position is below water; also the most soldiers and workers the tower holds in its lower levels | settled | §4.4 |
| Wall cost | \(\beta\) × tower cost at the same height | \(\beta\) open | §5.2 |
| Wall thickness | 1 cell | provisional | §5.1 |
| Tower footprint | 4 cells in a rhombus | provisional | §5.1 |
| Gate depth | 1 cell | provisional | §5.1 |
| Underground wall depth cost | \(\beta\,C\left(e^{D/a}-1\right)\) on top of the surface cost; \(D\) counted from the surface the wall is built on | settled form | §5.3 |
| Gate cost | tower cost at the same height | settled | §5.5 |
| Gate closing time | 3 s | provisional | §5.5 |
| Gate opening time | the closing time divided by 3 | settled | §5.5 |
| Under-attack window | 10 s since the last attack or seen ladder | settled | §5.5 |
| Unit height | \(1+\lfloor n/3\rfloor\) for \(n\) soldiers | settled | §5.5 |
| Ducking speed | \(v_0e^{-k}\); about 37% for 1 soldier over and about 14% for 2; the formula governs | settled | §5.5 |
| Ladder reach | brute soldiers + 1 levels; stack of at most 12 brute soldiers, 13 levels | settled | §5.6 |
| Ladder climbing speed | 90% up, 110% down | provisional | §5.6 |
| Largest unit on a mixed ladder stack | 5 soldiers, on a stack that holds both kinds of balanced brute | settled | §5.6 |
| Damage by ordinary units to structures | 25% | provisional | §5.7 |
| Siege brute damage to structures | full damage per complete Melee-Magic-Ranged set, 4× ordinary | provisional | §5.7 |
| Tower damage to siege brutes | 10% | provisional | §5.7 |
| Wall hit points | 930 per level | provisional | §5.7 |
| Wall repair time | 2× the time to breach it, for one worker | provisional | §5.7 |
| Attackers on one cell of a straight wall | 2 units from each side | provisional | §5.7 |
| Unwalled zone radius | 5 cells | settled | §5.8 |
| Undermining support zone | the footprint and a ring 1 cell wide | provisional | §6.5 |
| Roof thickness | the structure's height in levels | provisional | §6.5 |
| Tower sinking damage | maximum hit points divided by 7, for each level sunk | provisional | §6.5 |
| Structural states | 3 equal bands of hit points: Stable the highest, Compromised the middle, Critical the lowest | provisional | §6.5 |

## Digging, piles, water

| Parameter | Value | Status | Section |
|---|---|---|---|
| Time to dig a prism of soil; to mine a prism of stone, ore, crystal | — | open | §6.2 |
| Load a worker carries | 1 prism of soil or one load of a resource | settled | §6.2 |
| Size of a load | — | open | §6.2 |
| Shoring | 1 timber per prism removed under ground | provisional | §6.2 |
| Flooded building | an ordinary building loses 50% of maximum hit points once per flooding, when water covers it completely; towers, walls and gates lose none | provisional | §6.6 |
| Water depth | steps of 1 level; never above the level of its source unless a pump lifts it | provisional | §7.1 |
| Movement in water | 2× land speed | settled | §7.3 |
| Movement in mud | 0.5× land speed | settled | §7.5 |
| Mud drying time | 90 s, banks first | settled | §7.5 |
| Flooded unit | 7 s without damage, then 10 hit points per second | settled | §7.6 |
| Sluice discharge coefficient \(C_d\) | 0.6 | provisional | §7.8 |
| Gravitational acceleration \(g\) | 7.0 levels per second squared | provisional | §7.8 |
| Pump flow rate | — | open | §7.9 |

## Economy

| Parameter | Value | Status | Section |
|---|---|---|---|
| Farm yield factor | standard 1, intensive 2, permaculture 0.6 capped at 2 | settled | §8.2 |
| Fertility change | standard −1%, intensive −2%, permaculture +2% per minute | settled | §8.2 |
| Barren fertility | 0.1 | settled | §8.2 |
| Farm | 7 cells, worked by 1 worker; the last farm of a granary can have fewer | settled | §8.2 |
| Yield of one standard farm cell on fresh land \(Y_{\max}\) | — | open | §8.2 |
| Hill farm yield | standard 50%, intensive 25% of the yield on flat ground | provisional | §8.2 |
| Farm rebuild amount | — | open | §8.2 |
| Farm rebuild cost | — | open | §8.2 |
| Farm building cost per cell | — | open | §8.2 |
| Granary footprint | 7 cells: a cell and its neighbours | settled | §8.3 |
| Permaculture timber interval | every 15 minutes | settled | §8.2 |
| Permaculture timber amount | — | open | §8.2 |
| Agricultural research effects | irrigated fields +30% yield, improved seed +20% yield | provisional | §8.3 |
| Tree growth rate \(k\) | \(G F/30\) per minute; harvest age \(30/(GF)\) minutes | settled | §8.4 |
| Tree growth curve exponent | 3 | settled | §8.4 |
| Most timber per cell \(B_{\max}\) | — | open | §8.4 |
| Burned fertility | \(B/B_h\), \(B_h\approx0.25\,B_{\max}\) | settled | §8.4 |
| Forestry research multipliers | fertilization 1.39, irrigation 1.3, orchard seed 1.2, clones 1.4 | provisional | §8.4 |
| Deposit size at level \(-d\) | \(S_0\,2^d\) prisms; \(S_0\) = 10 | provisional | §8.5 |
| Mining research effects | faster mining −30% time, prospecting 2 cells | provisional | §8.6 |
| Market price movement \(\lambda\) | — | open | §8.8 |
| Price factors of a trade embargo | 1.5× for the destroyer, multiplied for each embargo; 0.5× for the player who declared, until the saving equals the loss; on buying prices, for 10 minutes | provisional | §8.8 |
| Embargo right time | 60 s | provisional | §8.8 |
| Embargo lock | 30 minutes | provisional | §8.8 |
| Trade offer time | 60 s | provisional | §8.8 |
| Trade carrier hit points and capacity | — | open | §8.8 |
| Trade carrier speed | 125% of the speed of a unit on the same ground | provisional | §8.8 |
| Starting prices of the nonplayer market | — | open | §8.8 |
| Population target | about 300 per player | provisional | §9.2 |
| Blocked job retry | 10 s | provisional | §9.4 |
| Delivery look-back | 60 s | provisional | §9.4 |
| Automatic assignment interval | 2 s | provisional | §9.4 |
| Free workers on jobs | at most 50% | provisional | §9.4 |
| Rebalancing limit | 20 loads | provisional | §9.4 |
| Reach of the automatic assignment | 30 cells from a storing building | provisional | §9.4 |
| Idle time after construction | — | open | §9.4 |

## Units

| Parameter | Value | Status | Section |
|---|---|---|---|
| Soldier hit points and damage | 100 hit points, 10 damage per second, every type | provisional | §10.2 |
| Time between hits \(t_{\mathrm{hit}}\) | 1 s | provisional | §10.2 |
| Strike time \(t_{\mathrm{strike}}\) | 0.5 s | provisional | §10.2 |
| Resistance \(r\) | 0.33 per soldier of the resisting type | settled | §10.2 |
| Range | \(4.6+0.4n\) cells for \(n\) soldiers | settled | §10.2 |
| Movement | 2 cells/s | settled | §10.5 |
| Largest step a unit walks | 1 level up or down | settled | §10.5 |
| Route of a unit | a fastest route: no other route between the same two cells takes less time | settled | §10.5 |
| Hill speed | uphill \(1/\varphi\) of flat speed, about 61.8%; downhill \(\varphi\) times flat speed, about 161.8% | provisional | §10.5 |
| Fall damage | 5% of maximum hit points per level, the first level included, for a fall longer than the fall without damage | settled | §10.5 |
| Fall without damage | 1 level | provisional | §10.5 |
| Sight | workers 5, spies 10, soldier units range + 1, empty buildings in the zone 5 | settled | §10.6 |
| Largest controllable unit | 6 soldiers | settled | §10.3 |
| Forging time | 10 s per soldier; field merge 2× | settled | §10.8, §11.2 |
| Splitting time | the field merging time divided by 4 | provisional | §10.8 |
| Healing time | 90% of the time to recruit or produce the unit | settled | §10.9 |
| Hospital capacity | — | open | §10.9 |
| Mutant speed | 50% of walking speed on every terrain | settled | §10.10 |
| Mutant damage taken | 25% | provisional | §10.10 |
| Mutant hit on a structure | 1/3 of its maximum hit points | settled | §10.10 |
| Worker hit points | 100 | provisional | §9.1 |
| Worker damage | 9 damage per second | provisional | §9.1 |

## Spies, gliders, time

| Parameter | Value | Status | Section |
|---|---|---|---|
| Spy cap | 3 | settled | §12.1 |
| Spy hit points | 100 | provisional | §12.1 |
| Spy damage taken | 50% of all damage except damage dealt by spies | provisional | §12.1 |
| Spy damage | 10 damage per second, against spies only | provisional | §12.1 |
| Combo spy conversion speed | \(e^{n-1}\): 1×, 2.7×, 7.4× | settled | §12.1 |
| Automatic spy detection | within 1 cell | settled | §12.2 |
| Spy against spy | 2× damage in own zone, 0.5× in the enemy's zone | provisional | §12.2 |
| Spy seen acting | shown as a spy for 30 s | provisional | §12.2 |
| Cloaking | 1 crystal per second | settled | §12.2 |
| Phasing | \(t(t+1)/2\) crystals for \(t\) seconds inside one solid | settled | §12.2 |
| Spy conversion time, units and buildings | — | open | §12.3, §12.5 |
| Spy explosive | 343 blast prisms per spy | settled | §12.4 |
| Charge shape | a box of whole prisms, at most 7 cells wide along a row and as many rows deep, and at most 7 levels high | provisional | §12.4 |
| Warp explosion | 1 crystal for each warp charge | settled | §12.4 |
| Glider cost | 25 timber, 25 food, 25 metal per soldier | provisional | §13.6 |
| Glider speed \(v_g\) | 4 cells per second | provisional | §13.3 |
| Glider launch altitude | 1 level above the launch tower's top | settled | §13.2 |
| Glider altitude step | 1 level per map-crossing time \(T\) | settled | §13.2 |
| Glider turn | 1 level per 90° turn | settled | §13.9 |
| Launch time | about 1 s | provisional | §13.7 |
| Retaking a tower | fight starts 10 s after the first unit enters | settled | §13.11 |
| Starting units | 3 workers on one glider | provisional | §5.8 |
| Starting glider altitude | level +14 | provisional | §5.8 |
| Elimination countdown | 5 minutes without a city center or time tower | provisional | §5.8 |
| Match speeds | 1×, 1.5×, 2×, 2.5× | provisional | §5.8 |
| Player pauses | 3 per player, up to 60 s each | provisional | §5.8 |
| Control groups | 8 | provisional | §18.5 |
| Several-level view hold time | 1 s | provisional | §18.5 |
| Rewind cost | 1 crystal per second | settled | §15.4 |
| Rewind allowance | 10 minutes per player per match | provisional | §15.4 |
| Time worm trigger | more than 5 minutes of rewinds within 10 minutes of match clock | settled | §15.8 |
| Time worm portals | last 100 s; 60 s grace; then 1% of maximum hit points per second since grace ended | settled | §15.8 |
| Number and speed of time worms | — | open | §15.8 |
| Snapshots | every 10 s, kept for the last 10 minutes of game time for each player of the match | provisional | §19.5 |
| Water and terrain update interval | 4 ticks | provisional | §19.4 |

## Values defined elsewhere

| Parameter | Value | Status | Section |
|---|---|---|---|
| Recycling recovery | \(1-1/e\approx63\%\) per cycle | settled | §8.7 |
| Combo spy work rate under disguise | \(n+1\) times a worker for \(n\) spies | settled | §12.1 |
| Spy ability crystals | 1 crystal per researched ability, carried by each new spy | settled | §12.2 |
| Stasis bomb | 1 crystal per second per cell of area | settled | §12.4 |
| Building conversion | 1 crystal per second of conversion, paid up front | settled | §12.5 |
| Mutant crystal need | 1 crystal per second from its making to its arrival | settled | §10.10 |
| Glider storage and launch queue | 1 glider per level of tower height | settled | §13.6 |
| Glider build time | — | open | §13.7 |
| Tower cost constants \(C\), \(a\), \(H_0\) | — | open | §4.2 |
| Worker and soldier cost (food only); time to recruit a worker and to produce a soldier | — | open | §11.1 |
| Spy cost (food only) and recruiting time | — | open | §12.1 |
| Cost of merging | — | open | §11.2 |
| Combining center slots | 2 barracks of each type | settled | §11.2 |
| Brute timber cost | — | open | §5.6 |
| Research item cost and duration | — | open | §11.3 |
| Time tower crystal cost | — | open | §15.7 |
| City center cost and population | — | open | §5.8 |
| Building heights | — | open | §16 |
| Storage maximum of each resource building; city center minimum | — | open | §8.1 |
| Amount in each wild source | — | open | §8.1 |
| Pockets in each player's share | — | open | §15.5 |
| Spy conversion speed against neutral units | — | open | §5.8 |
| Mutant hit rate on structures | — | open | §10.10 |
| Proximity mine trigger range | — | open | §12.4 |
| Tower, gate, and building hit points | — | open | §5.7 |
| Sluice hit points | — | open | §7.8 |

## Drawing

| Parameter | Value | Status | Section |
|---|---|---|---|
| Figure height, one soldier | 1.28 levels | settled | §18.2 |
| Head height | 0.24 of the figure's height | settled | §18.2 |
| Figure height, six soldiers | 3 levels | settled | §18.2 |
| Smallest jump between figure sizes | 11% | settled | §18.2 |
| Drawn height of an opening | \(0.6+0.8\,G\) levels for rated height \(G\) | settled | §18.2 |
| Mutant figure height | 2 times the height of the largest figure | settled | §18.2 |
