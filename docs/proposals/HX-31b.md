# HX-31, part B: GDD wording of the owner's answers, for approval

This file proposes GDD wording for the owner's own answers in section 2 of `docs/decisions/2026-12-14-rest-answers.md` and for the edge rule of `docs/decisions/2026-12-14-edge-buildings.md`. The owner approves or changes each wording on a card of `docs/proposals/HX-31b-cards.json`; no rule of `GDD.md` changes before that. Part A of `HX-31` applies the hex wordings that the owner approved on 2026-12-12 and records the task (`docs/tasks/HX-31.md`).

Not covered here: the trade answers `Q-GEN-054` to `Q-GEN-058` (task `HX-34`) and the water answers `Q-W2-002` to `Q-W2-004` (task `HX-33`).

## Cards

| Card | Questions | GDD sections | Options |
|---|---|---|---|
| `Q-GEN-047` | Q-GEN-047, Q-GEN-025 | GDD §5.8 (Closed rings, Victory) | 2 |
| `HX31-EDGE` | docs/decisions/2026-12-14-edge-buildings.md | GDD §3.3, §5.1, §6.5 | 1 |
| `Q-GEN-042` | Q-GEN-042 (with Q-W1-003, Q-W1-005) | GDD §6.3 | 2 |
| `HX31-RUINS` | Q-GEN-044, Q-GEN-045, Q-GEN-046 | GDD §15.7, §5.8 (Victory, Consequence) | 2 |
| `HX31-WATERTOWER` | Q-GEN-064, Q-GEN-069 | GDD §4.4, §6.6 | 1 |
| `Q-W1-001` | Q-W1-001 | GDD §8.5, §15.5 | 1 |
| `HX31-COOP` | Q-GEN-060, Q-GEN-061, Q-GEN-063 | GDD §5.8 (Teams and cooperation, Building in a teammate's zone, Defection), §22 | 1 |
| `HX31-PAUSE` | Q-F3-022, Q-F3-023 | GDD §5.8 (Pauses) | 1 |
| `Q-F2-005` | Q-F2-005 | GDD §15.4, §19.5 | 1 |
| `Q-N1-004` | Q-N1-004 | GDD §5.8, §19.6 | 1 |
| `Q-V2-002` | Q-V2-002 | GDD §18.4 | 2 |
| `Q-V2-005` | Q-V2-005 | GDD §18.4 | 1 |

The pictures are inline SVG in the field `fig` of the cards. They are drawn by a program from the rules stated on the card, so the cells they show are the cells the rule gives.

## Q-GEN-047: After a breach, the zone of control pulls back from the hole in a rounded area, and walls inside the ring stop it.

Source: Q-GEN-047, Q-GEN-025; GDD §5.8 (Closed rings, Victory).

### What you said

- "no you dont really understand this one. basically whatever is open, the zone of control retreats from the open spot into your defenses. i dont know how to tell you to do that , rise of nations did it . ZOC is only between wall and your centers but if you shade in that area it means any holes leaves lobes of missing ZOC. you need to write this in a clear way that explains what im talking about"
- Earlier, on Q-GEN-025: "Between the city center and all walls that is zoc . Between hole and city center is not zoc." and "the entire area of the triangle would not be in ZOC except within the city centers natural minimum 5 squares ."
- The GDD now (§5.8): each breach opens one triangle from every city center and time tower of the ring to the two sides of the hole, and walls inside the ring do not stop it.

Effect in play: An attacker who breaks one wall cell can build in a rounded area about 6 cells deep behind the hole, instead of a long triangle up to the city center, and walls inside the ring keep the ground behind them.

### Proposed GDD wording (option 1, recommended)

> **Closed rings.** An area counts as enclosed from the moment its ring of walls, towers and gates is first closed. A gate, open or closed, is part of the ring. A ring that has not yet been closed encloses nothing. A breach (§5.7) does not end the enclosure; until it is repaired, it takes its breach lobe out of the zone. The cells of a breach are the cells of the ring whose wall, tower or gate has been destroyed; destroyed cells side by side are one breach. The breach lobe is every cell of the area that meets two conditions. (a) A walk from a cell of the breach reaches it in at most 6 steps (provisional), each step from a cell to a neighbouring cell of the area, and no step enters a cell on which a standing wall, tower or gate stands. (b) Its centre lies at most 6 cell widths, in a straight line, from the centre of a cell of the breach. Cells within 5 cells of a city center or time tower of the ring stay in the zone. Every other cell of the area stays in the zone. Each open breach has its own lobe, and a cell that lies in any lobe is outside the zone (`Q-GEN-047`). Where the 5-cell zones of two players overlap, the overlap belongs to the player whose city center or time tower there was completed first.
>
> Consequence: the zone pulls back from every hole into the defences. A breach of one cell takes out a rounded area 6 cells deep and about 12 cells wide along the wall, 57 cells on open ground. A wider breach takes out a wider area, not a deeper one. A wall inside the ring stops the lobe: the ground behind it stays in the zone unless a walk of 6 steps reaches it around the end of that wall. An attacker who breaches a ring can build in the lobe, for example a tower, until the breach is repaired, so breach repair (§5.7) becomes urgent.
>
> In Victory, "while the ruins lie in an open triangle of a breach" becomes "while the ruins lie in a breach lobe".

Why recommended: It draws what you described: every hole takes a rounded area of one fixed depth out of the zone, which a player can judge at a glance, and inner walls hold it back.

### Option 2: Deeper lobe for a wider breach

As option 1, but the lobe grows deeper with the width of the breach: the 6 steps of (a) and the 6 cell widths of (b) become 6 for a breach of 1 cell and 1 more for every further cell of the breach. Effect: a breach of 3 cells takes out 116 cells on open ground instead of 69, so widening a breach pays, and repairing one cell of a wide breach makes its lobe smaller.

### Decisions taken without asking

- The lobe is computed on cells, so that a program gets the same answer on every machine (§19.4): a breadth-first walk of at most D steps from the cells of the breach through the cells of the enclosed area, entering no cell of a standing wall, tower or gate, combined with a straight-line limit of D cell widths. The straight-line limit makes the lobe round; a walk alone gives a six-sided shape. For two cells whose axial coordinates differ by (dq, dr), the squared straight distance in cell widths is dq² + dq·dr + dr², a whole number, so the test is dq² + dq·dr + dr² ≤ D², with no square root and no floating-point number.
- D = 6 cells, provisional, new parameter `zone.breach.depth` (status provisional, §5.8). Reason: 6 is the base range R_0 of a tower (§4.3, `tower.range.base`), so a defending tower 2 levels high beside the breach reaches every cell of the lobe; the lobe of a one-cell breach, 57 cells on open ground, holds a tower of 4 cells and room around it; and the lobe stays clear of the 5 protected cells around a city center in every ring whose wall lies more than 11 cells from it.
- The 5 cells around each city center and time tower stay in the zone. The owner gave them in the answer to Q-GEN-025 ("except within the city centers natural minimum 5 squares") and did not withdraw them in the note on Q-GEN-047.
- Only standing walls, towers and gates stop the walk. Other buildings, terrain heights and water do not, because the owner names "your defenses" and a wall is the defence the zone is bounded by (§5.8, Extent).
- The walk stays inside the enclosed area and the cells of its own breach. It cannot leave through the breach and enter again through another one.
- A destroyed tower or gate of the ring opens a breach in the same way as a destroyed wall cell. An open gate is no breach, because §5.8 counts a gate, open or closed, as part of the ring.
- The term "open triangle" leaves the GDD and the glossary; the new term is "breach lobe". The glossary entries "breach", "closed ring" and "open triangle" change with the GDD (applying task).
- The claim that the game Rise of Nations works this way is the owner's. It was not checked and is not used as a source.
- A second option exists because the owner's words do not say whether a wider hole bites deeper. It is offered with its effect.

### Evidence

- Cell counts, from the program that draws the pictures (`dq² + dq·dr + dr² ≤ D²` and a breadth-first walk of D steps): with D = 6, a breach of 1 cell removes 57 cells and a breach of 3 cells 69 cells on open ground; with option 2, a breach of 3 cells (D = 8) removes 116 cells. The lobe of a 1-cell breach is 6 cells deep and 12 cells wide in the row next to the wall.
- Pictures: ring of radius 12 cells, one city center in the middle, towers at the six corners drawn as one cell each for clarity (a tower stands on 4 cells, §5.1).

## HX31-EDGE: No building except walls, towers and gates on the outermost ring of map cells; ground beyond the edge counts as dug out.

Source: docs/decisions/2026-12-14-edge-buildings.md; GDD §3.3, §5.1, §6.5.

### What you said

- "buildings except walls must stay at least 1 hex away from the edge or else those buildings could never be undermined"
- "a tower aghainst the edge of the map counts as that off screen hex being missing so that they can be undermined along the edge of the map"

Effect in play: Every building can be undermined, also at the edge, and a ring of walls can run along the edge and still be undermined from the map side.

### Proposed GDD wording (option 1, recommended)

> Added to §3.3, after "Towers and walls are exempt.":
>
> **Distance from the map edge.** No building may stand on a cell of the outermost ring of the map, the cells with fewer than 6 neighbouring cells inside the map. Walls, and the towers and gates that are their nodes (§5.1), are exempt and can be built up to the edge. Consequence: every other building can be undermined, because workers can reach every cell of its footprint from the cells around it. A ring of walls can close against the map edge.
>
> Added to §6.5, after the paragraph "Support column":
>
> **Support at the map edge.** A cell of a support zone that lies outside the map counts as a broken column. Consequence: a tower, gate or wall at the edge is undermined by breaking the columns of its support zone that lie inside the map.

Why recommended: It is your rule in GDD words; towers and gates are exempt with the walls because a wall can only run between them (§5.1).

### Decisions taken without asking

- The wording is the one recorded in `docs/decisions/2026-12-14-edge-buildings.md`, unchanged. Towers and gates are exempt because a wall is a segment between two of them (§5.1), so a wall can reach the edge only if they can.

### Evidence

- Picture: a strip of the map at its top edge. The tower on the left has a support zone of its 4 cells and the 8 cells around them; 3 of those 8 lie outside the map and count as broken columns.

## Q-GEN-042: Rubble keeps the stone and metal it holds until a worker mines it, wherever it is moved.

Source: Q-GEN-042 (with Q-W1-003, Q-W1-005); GDD §6.3.

### What you said

- "the rubble soil with the ore retains it until mined and it stays looking like rubble , and remains mineable. moving it doesn't erase the resources it contains"
- The GDD now (§6.3): "A dig order moves a rubble prism of soil as plain soil, and its record is lost." A worker that mines a rubble prism of stone, ore or crystal "gains its resource, and its record is lost".

Effect in play: Stone and metal from destroyed structures are never lost by moving the rubble or by mining it with the wrong order.

### Proposed GDD wording (option 1, recommended)

> §6.3, Rubble: the last two sentences ("A dig order moves a rubble prism of soil as plain soil, and its record is lost. A rubble prism of stone, metal ore or time crystal cannot be dug (§6.2); a worker that mines it gains its resource, and its record is lost") are replaced by:
>
> A rubble prism keeps its record and its look of rubble until a worker recycles it or mines it. Moving it does not erase the record: a rubble prism that slides by the pile rule, drops in a collapse (§6.5), is covered by soil, or, being soil, is dug and carried to a pile, lands as a rubble prism with the same record. A rubble prism of stone, metal ore or time crystal cannot be dug (§6.2); a worker that mines it gains its resource and also recovers the fraction q of the stone and metal it records, as a recycle order does (`Q-GEN-042`).

Why recommended: You wrote that rubble "retains it until mined" and that moving it "doesn't erase the resources it contains"; option 1 keeps both, option 2 still loses them on a dig and on mining.

### Option 2: Record lost on mining and digging

Rubble keeps its record when it slides, drops or is covered (as decided in Q-W1-003 and Q-W1-005), and rubble of stone, metal ore or time crystal keeps its material and look until mined. Mining it gives only its resource, and the record is lost; a dig order still moves rubble of soil as plain soil without its record. Effect: a player who wants the stone and metal must give the recycle order before the mining or dig order; one wrong order loses them.

### Decisions taken without asking

- "The resources it contains" is read as the record of stone and metal of the destroyed structure, because the question asked about that record. Option 2 is the narrower reading of the table in `docs/decisions/2026-12-14-rest-answers.md` (the prism keeps its own material); both are put to the owner because the words carry both.

### Evidence

- §6.3 today loses the record on a dig order and on mining; Q-W1-003 and Q-W1-005 (owner, 2026-12-14) keep it on sliding, dropping and covering.

## HX31-RUINS: Ruins of a time tower: who may build on them, how long mining them takes, and no other building on them while a crystal is left.

Source: Q-GEN-044, Q-GEN-045, Q-GEN-046; GDD §15.7, §5.8 (Victory, Consequence).

### What you said

- Q-GEN-044: "C but the original owner can build using the time crystals in the ruins from their own tower if there are enough"
- Q-GEN-045: "um it takes however long it takes to mine time crystals normally except they are accessible at the footprint of the collapsed pile of time tower adjacent hex's rather than having to be dug out of ground and mined like others"
- Q-GEN-046: "not until all the time crystals are mined"
- The GDD now (§15.7): mining all the crystals of the ruins takes one worker as long as building a time tower, whatever their number.

Effect in play: Ruins are mined at the ordinary speed of time crystal, reached from the cells around them; the former owner can always rebuild on its own ruins when they pay for the tower.

### Proposed GDD wording (option 1, recommended)

> §15.7, Crystal storage, acts (a) and (b) and the sentence after them become:
>
> (a) A player who builds a time tower on the ruins captures every crystal in them: the crystal cost of the new time tower is paid out of them, and the rest is stored in the new time tower. An enemy of the former owner may do this while the ruins hold more than the crystal cost of a time tower (§5.8). The former owner may do this on the ruins of its own time tower while they hold at least that cost, whatever time towers it has (`Q-GEN-044`). (b) Workers of any player, the former owner included, mine the crystals out of the ruins and carry them to their player's storage (§8.1). They mine them as they mine time crystal in the ground: each load of crystals takes the time of mining one prism of time crystal (§6.2), and the time divides by the number of workers (§9.1). A worker reaches the ruins from any cell next to their footprint and digs nothing to reach them (`Q-GEN-045`). No building other than a time tower can be placed on the footprint while the ruins hold a crystal (`Q-GEN-046`).
>
> §5.8, Victory: "while the footprint is flat and the ruins hold more than the crystal cost of a time tower (§15.7)" gains ", or, for the former owner, at least that cost". §5.8, last Consequence: the sentence "Mining all the crystals of the ruins takes as long as building a time tower ... (`Q-GEN-045`)" is replaced by: "Mining the ruins down to the crystal cost of a time tower takes as long as mining that many crystals out of the ground, so the defender sends enough workers to finish before the attacker's workers complete a time tower there (`Q-GEN-045`)."

Why recommended: Your word "but" makes the former owner an exception to option C: it rebuilds whenever the ruins pay the cost, also after a tower that stored nothing.

### Option 2: Same limit for the former owner

As option 1, but the former owner, like every other player, may build only while the ruins hold more than the cost. Effect: a time tower that falls with no crystals stored leaves ruins that hold exactly its cost; nobody can build there, and the former owner gets those crystals back only by mining them.

### Decisions taken without asking

- "Enough" for the former owner is read as "at least the cost": the ruins pay for the tower. Because this departs from option C by one crystal, the stricter reading is offered as option 2.
- "However long it takes to mine time crystals normally" is stated per load, because §6.2 and §8.5 count mining in prisms and loads: one mined prism yields one load. The size of a load in crystals is open (§21).
- The consequence in §5.8 that the defender always ends the site first held only under the old rule (mining time tied to building time). It is replaced by a sentence without that claim.

## HX31-WATERTOWER: Towers under water: the units inside get out of the water by themselves, and a time tower under water takes no damage but stops working.

Source: Q-GEN-064, Q-GEN-069; GDD §4.4, §6.6.

### What you said

- Q-GEN-064: "they leave the flooded tower to higher ground like wall top or just exit and swim to wherever you send them. they automatically try not to be under and drown"
- Q-GEN-069: "it takes no damage from water but it stops working"
- The GDD now: the units inside a flooded tower stay where they are (§4.4), and a time tower that water covers loses half its hit points like an ordinary building (§6.6).

Effect in play: Flooding a tower drives its garrison up or out instead of trapping it, and flooding a time tower shuts it off without destroying it.

### Proposed GDD wording (option 1, recommended)

> §4.4, Towers in water: the sentence "The room inside falls with the housing: the units inside stay and take no damage from the water, and no unit enters while the tower holds as many soldiers and workers as its lowered room or more (`Q-GEN-064`)." becomes:
>
> The room inside falls with the housing. Units in a level below water leave that level by themselves and keep out of the water: each goes up to a level above the water or steps out onto a wall top above the water, and if neither has room, it leaves the tower and moves through the water at water speed (§7.3) to the nearest dry ground. The player can instead order those units out of the tower to any place; they move there through the water. No unit enters while the tower holds as many soldiers and workers as its lowered room or more (`Q-GEN-064`).
>
> §6.6: the sentence "In this rule a time tower is an ordinary building (`Q-GEN-069`)." becomes:
>
> A time tower loses no hit points from water either. While water covers it completely, it stops working: no crystal is added to it or taken from it, so its crystals pay for no rewind and no spy ability. It still stands, anchors the zone of control and counts as a standing time tower (§5.8). It works again as soon as water no longer covers it completely (`Q-GEN-069`).

Why recommended: It states both answers; what "stops working" means is taken from what a time tower does (§15.7): it stores crystals.

### Decisions taken without asking

- Units with no order go to the nearest dry ground when no dry level or wall top has room; the owner's "wherever you send them" is the player's order.
- The GDD term for moving in water is "moves at water speed" (§7.3, §7.6); "swim" is written that way.
- A time tower under water still anchors the zone and counts for victory: the owner said it takes no damage, and only its working stops. Its working is storing crystals and paying for rewinds and spy abilities (§15.4, §15.7).
- The gate keeps option 1 of Q-GEN-064 (no damage, opens and closes), as the table of the decisions file states; the owner said nothing about gates.

## Q-W1-001: Stone and metal outcroppings are 7 cells one level high; a time crystal outcropping is 1 cell one level high.

Source: Q-W1-001; GDD §8.5, §15.5.

### What you said

- "7 hex patch +1 high is stone and metal deposits , time crystals are 1 hex +1 high"

Effect in play: Outcroppings stand out on the map as small raised patches, and their size tells stone and metal apart from time crystal.

### Proposed GDD wording (option 1, recommended)

> Added to §8.5, after "Every stone outcropping and every metal outcropping sits on a lode, and further deposits lie in pockets fully underground (§15.5).":
>
> **Outcroppings.** A stone or metal outcropping is a patch of 7 cells, one cell and its 6 neighbouring cells, standing one level above the ground around it. A time crystal outcropping is 1 cell standing one level above the ground around it. The outcropping is the top of its lode. Below it, each level of the lode holds the deposit of that level by the deposit size below, and a level at or above level 0 counts as level 0. The map places an outcropping only where the ground around it lies at level +6 or lower (§3.1) (`Q-W1-001`).

Why recommended: It is your answer; the lode below keeps the deposit sizes of §8.5 that the rule files already use.

### Decisions taken without asking

- The question asked how large a deposit is at level 0 and above. The owner answered with the shape of the outcropping. The lode under it keeps §8.5, with levels at or above 0 counted as level 0 (option 1 of the question, which W-TERRAIN.003 already uses), because the owner did not ask to change the deposit sizes.
- An outcropping is never placed on ground at level +7, because it would stand at +8, above the highest level (§3.1). This follows from §3.1 and needs no question.

## HX31-COOP: Three cooperation levels: ally, neutral, enemy; a lowering takes effect after 60 s; allies may build everything in each other's zone.

Source: Q-GEN-060, Q-GEN-061, Q-GEN-063; GDD §5.8 (Teams and cooperation, Building in a teammate's zone, Defection), §22.

### What you said

- Q-GEN-060: "Ally , neutral, enemy."
- Q-GEN-061: option 2, a lowering comes into force after a notice time.
- Q-GEN-063: option 2, every building type.
- The GDD now (§5.8): the levels war, alliance and shared ground; a lowering comes into force at once; no city center or time tower in a teammate's zone.

Effect in play: Neighbours can keep peace without sharing sight, nobody is attacked by a former ally without 60 s of warning, and allies can found city centers inside each other's walls.

### Proposed GDD wording (option 1, recommended)

> §5.8, Teams and cooperation, first paragraph, becomes:
>
> **Teams and cooperation.** Each player holds a cooperation level toward each other player, and chooses it: enemy, neutral or ally. Enemy is the lowest level and ally the highest (`Q-GEN-060`). The level in force between two players is the lower of the two levels that they chose toward each other. Enemies fight. Neutral players cannot attack or otherwise harm each other, by sabotage or by conversion with a spy included, and share nothing; in every other rule each counts as the other's enemy. Allies share sight, cannot harm each other, pass each other, win together, and build in each other's zone (below). Match setup can put players in teams. It accepts every division of the players into at least two teams, whatever the number of players of each team. The players of a team start as allies of each other, and every other pair of players starts as enemies. During the match a player raises or lowers its level toward another player by one order. A raise comes into force when the other player has chosen a level at least as high. A lowering comes into force 60 s (provisional) after the order. Both players see a notice of it at once, and the old level holds until it comes into force (`Q-GEN-061`). A raise is refused if it would leave no two players enemies among the players that are not eliminated (`Q-GEN-062`), and while a lock of a trade embargo holds between the two (§8.8).
>
> In the second paragraph, "every player with whom alliance or shared ground is in force" becomes "every ally", and "Every other player is its enemy" becomes "Every other player counts as its enemy, with the exception for neutral players above".
>
> **Building in a teammate's zone.** Allies can build in each other's zone of control every building type, city centers and time towers included (`Q-GEN-063`). Where the zones of two players overlap, each cell of the overlap belongs to the player whose city center or time tower that gives the cell its zone was completed first. This sentence replaces the sentence on overlapping 5-cell zones in Closed rings.
>
> **Defection.** "When the level between two players falls to war" becomes "When the level between two players falls below ally"; the rest of the paragraph stays. In the first paragraph of §5.8, "a teammate can build there only with shared ground in force" becomes "an ally can build there". In §22, "from war to shared ground" becomes "from enemy to ally".

Why recommended: It is your three levels with your two choices; the sentence on overlapping zones extends the rule the GDD already has for two players' 5-cell zones.

### Decisions taken without asking

- Neutral players count as enemies in every rule except harm: they do not share sight, do not pass each other on wall tops, cannot build in each other's zone and do not win together. This is the reading in the decisions file ("share nothing").
- An ally's city center or time tower can now stand inside another player's ring. The GDD's rule for overlapping 5-cell zones (completed first wins the cell) is extended to every overlap of two players' zones; that is the effect that the question itself named for option 2.
- New parameter `cooperation.lowering.notice_time` = 60 s, provisional (from the option the owner chose).
- Term: the owner's word "neutral" names the middle level. The GDD also uses "neutral" for the units and buildings of an eliminated player and for ground outside every zone. One term per concept (CLAUDE.md, Writing) asks the applying task to rename those two uses, for example "ownerless" units and buildings and "unclaimed" ground, in wording only, with no rule changed. This is a wording matter, not a game rule, so it is not put to the owner.

## HX31-PAUSE: A player with no other person left to play against pauses without limit, as in a match against the computer.

Source: Q-F3-022, Q-F3-023; GDD §5.8 (Pauses).

### What you said

- Q-F3-022: "this question makes no sense. who are you pausing if nobody is playing"
- Q-F3-023: "any amount the human thats not playing other humans wants the human can pause however long ."
- And: "The point of limiting pause is so humans can't ruin games with other humans."

Effect in play: The limits of 60 s and 3 pauses apply only while another person is in the match.

### Proposed GDD wording (option 1, recommended)

> §5.8, Pauses: "When no such other player exists, the pause ends only at one of the other moments (`Q-F3-022`)." becomes:
>
> When no such other player exists, a pause works as in a match with exactly one human player: it ends only when the player who paused resumes, leaves the match or loses its connection, and it does not count against that player's 3 pauses (`Q-F3-022`).
>
> The sentence "In a match with exactly one human player, that player can pause as often and as long as it likes, and only its resume ends the pause (`Q-F3-023`)." stays as it is.

Why recommended: It follows the purpose you gave: a limit that protects other people has nothing to do when no other person plays.

### Decisions taken without asking

- The sentence for a match with exactly one human player already states the owner's answer to Q-F3-023; only its question mark is removed.

## Q-F2-005: Every rewind shows the 10 s of play before the moment it returns to, then control returns.

Source: Q-F2-005; GDD §15.4, §19.5.

### What you said

- "man you were the one that said you rewind further back than the time by 10s . if you do that play those 10s that wentr further back than the player wanted so they can see it before resuming control"
- The GDD now (§15.4): the replay runs from the last snapshot to the moment, from 0 to 10 s depending on where the snapshot lies.

Effect in play: Every rewind has the same 10 s lead-in, so every player sees what happened just before play resumes.

### Proposed GDD wording (option 1, recommended)

> §15.4, Request: the sentence "The server restores the last snapshot before the moment to which the rewind goes and then shows every player the game time from that snapshot up to that moment, at most 10 s, ..." becomes:
>
> The server restores the last snapshot at or before 10 s before the moment to which the rewind goes, computes the game time from it up to 10 s before that moment without showing it, and then shows every player the last 10 s of game time up to that moment, at the speed of play, with everything that was seen and heard in that time (§19.5, `Q-F2-005`). When that moment lies less than 10 s after the start of the match, the shown replay starts at the start of the match.
>
> §19.5: "A rewind replays at most 10 s of game time." becomes "A rewind shows 10 s of game time, less only near the start of the match (§15.4); the ticks between the restored snapshot and the start of the shown replay are computed without waiting and are not shown."

Why recommended: It is option 2 of the question, which you chose in your words.

### Decisions taken without asking

- F-SNAP.022 of `F2-state-snapshots.md` changes with this wording (applying task).

## Q-N1-004: After a match ends, the world stops and every player can look at the whole map.

Source: Q-N1-004; GDD §5.8, §19.6.

### What you chose

- Option 3: the server stops computing ticks, keeps the match, and sends every player a view of the whole map.

Effect in play: After the result, players see everything the opponents had hidden, on a world that no longer moves.

### Proposed GDD wording (option 1, recommended)

> Added to §5.8 after the paragraph Victory:
>
> **After the end.** When the match ends, the server computes no more ticks. It keeps the match as it stood in its last tick until the last player has left, and sends every player a view of the whole map: every cell, unit and building, also what that player did not see during the match (`Q-N1-004`).
>
> §19.6: "A client never receives the full world." becomes "During a match a client never receives the full world; after the end it receives the whole map (§5.8)."

Why recommended: It is the option you chose, written into the two sections it touches.

### Decisions taken without asking

- N-SERVER.024 changes with this wording (applying task).

## Q-V2-002: Each of the 15 ground greys stays visibly different from the next, also with its surface pattern.

Source: Q-V2-002; GDD §18.4.

### What you said

- Option A, with the note: "A . but make sure the grey change is distinguishable to human for each level"

Effect in play: A player reads the level of every spot of ground from its grey; material patterns become fainter.

### Proposed GDD wording (option 1, recommended)

> §18.4, after "Neither end is pure black or white.":
>
> Every level stays distinguishable from the levels next to it: under the same light, the lightest point of a level, with its surface pattern, is darker than the darkest point of the level above it.
>
> Values for the rule file `V2-terrain-water-drawing.md` (provisional): the greys stay at 0.15 to 0.85 in steps of 0.05, the shade factor stays 0.8, and the surface pattern changes the grey of its level by at most 0.0125, a quarter of the step, instead of 0.06.

Why recommended: With the pattern of option A (0.06), which is larger than the step of 0.05, the lightest point of a level is lighter than the darkest point of the level above, so the check you asked for fails; 0.0125 gives equal visibility to the step and to the pattern.

### Option 2: Keep the stronger pattern

Add no sentence, and keep the pattern at 0.06. Effect: the patterns of materials are stronger, and each level still differs from the next by its average grey, but the light streaks of one level are as light as the ground of the level above, so a single spot of ground does not show its level.

### Decisions taken without asking

- The check compares points under the same light. A face in shade (0.8) has the grey of a lower level in full light by design; flat ground is always in full light with the sun 60° high (V-TERRAIN.017), so the level of flat ground reads from its grey.
- Option A stated "at most 0.06, less than the step between two levels"; 0.06 is more than the step 0.05. The proposal corrects the number, which is what the owner's note asks.

### Evidence

- CIE L* (lightness, 0 black to 100 white) of each grey, computed from the sRGB values of V-TERRAIN.010 with the sRGB transfer function and the CIE 1976 formula: level −7 (0.15) has L* 15.3, level +7 (0.85) has L* 86.6.
- Between the plain greys of neighbouring levels: ΔL* 4.6 to 6.0 in full light, 3.8 to 4.9 in shade. Each average level is distinguishable.
- With the pattern ±0.06: the lightest point of a level is lighter than the darkest point of the level above by 6.4 to 8.4 L*; the ranges of neighbouring levels overlap.
- With the pattern ±0.0125: the darkest point of a level is lighter than the lightest point of the level below by at least 2.3 L* in full light and 1.9 in shade, and the pattern itself spans at least 2.3 L* in full light and 1.9 in shade. With ±0.02 the gap is only 0.9 L*; with ±0.01 the pattern spans only 1.8 L*. ±0.0125 is the value at which the gap and the pattern are equal.
- Threshold: a difference of about 2 L* between patches side by side is commonly taken as visible. This is unverified: no primary source was checked in this task. The art test of gap GP-01 is where the owner judges the look.
- V-TERRAIN.011 (c) stays met: the dark fill 0.04 is below 0.8 × (0.15 − 0.0125) = 0.11.

## Q-V2-005: Water is clear blue-green: the grey ground shows through it, tinted.

Source: Q-V2-005; GDD §18.4.

### What you said

- Option 1, with the note: "water is not pure clear in the sea or crystal river over limestone, it has bluish greenish polarized photo color. the color of water"
- The GDD now (§18.4): "Water is crystal clear".

Effect in play: Water reads at a glance on every level of ground, and the level under it still reads from its grey.

### Proposed GDD wording (option 1, recommended)

> §18.4: "Water is crystal clear, like spring water over limestone or sea over a white sand beach: the grey ground beneath shows through, and the water itself shows by surface shine, ripples, and flow (§18.6)." becomes:
>
> Water is clear and blue-green, the colour of sea over a white sand beach or of a river over limestone: the grey ground beneath shows through it, tinted blue-green, and the water itself shows by surface shine, ripples, and flow (§18.6).
>
> In the first paragraph of §18.4, "Hue is left to the unit symbols" becomes "Apart from water, hue is left to the unit symbols".
>
> Values for the rule file `V2-terrain-water-drawing.md` (provisional): the water colour is sRGB (0.10, 0.60, 0.62), which is #1A999E. Ground under water shows it at 0.30 strength, and the water surface adds it at 0.25 strength, the strengths that option 1 already gives the grey water pattern.

Why recommended: It gives water the colour you described while each of the 15 levels under it stays distinguishable.

### Decisions taken without asking

- The colour is a blend over the grey, so the order of the 15 greys is kept under water: a lighter level stays lighter.
- The strengths 0.30 and 0.25 are those of option 1 of Q-V2-005, which the owner chose; only the grey of the water becomes the colour.
- Unit symbols carry the hues of the game (§18.4). The task that chooses player colours should keep them apart from this blue-green; this is noted for that task and is not a rule here.

### Evidence

- Computed in CIE L*a*b* (D65 white) from sRGB, blending in sRGB values as V-TERRAIN.020 and V-TERRAIN.022 do:
- Ground under water (0.30): ΔL* between neighbouring levels 3.3 to 3.8; chroma C* 13.3 to 14.1 at every level, hue angle 201° to 202° (blue-green).
- Pond floor seen through the water surface (0.30, then 0.25): ΔL* between neighbouring levels 2.5 to 2.7; chroma C* 19.6 to 20.4.
- Every water-covered level differs from every dry grey by ΔE*ab 13.3 or more (tunnel walls) and 19.7 or more (pond floor), so water is never taken for dry ground.

## Effect on the specification after approval

- New parameters, provisional: `zone.breach.depth` = 6 cells (§5.8), `cooperation.lowering.notice_time` = 60 s (§5.8). Changed value, provisional: `terrain.pattern.amplitude_fraction` 0.06 to 0.0125 (if option 1 of `Q-V2-002`). New value: the water colour sRGB (0.10, 0.60, 0.62) for `V2-terrain-water-drawing.md`.
- Glossary: "open triangle" is replaced by "breach lobe"; "breach" and "closed ring" change with it; "war", "alliance" and "shared ground" are replaced by "enemy", "neutral" and "ally"; "rubble" (record kept when dug and carried).
- Rule files with rules that cite the changed text: `F2-state-snapshots.md` (F-SNAP.022, the shown replay), `N1-protocol-server-bridge.md` (N-SERVER.024, the end of a match), `V2-terrain-water-drawing.md` (V-TERRAIN.010, .016, .020, .022), `W1-terrain.md` (W-TERRAIN.003, .014, outcroppings and rubble). The applying session lists them from `spec/index.md` by the change procedure of `CLAUDE.md`.

## How the numbers were computed

- Lightness: sRGB value c to linear light by the sRGB transfer function (c/12.92 at or below 0.04045, else ((c+0.055)/1.055)^2.4), then CIE 1976 L* = 116·Y^(1/3) − 16 (Y above 216/24389), with a* and b* from X, Y, Z of the sRGB primaries and the D65 white. These are the standard formulas of IEC 61966-2-1 and CIE 15; they were applied from memory of the standards and not checked against the documents in this task.
- Breach lobes: breadth-first walk on axial hex coordinates, and the straight-line test dq² + dq·dr + dr² ≤ D².
