# HX-31a — Hex wordings applied to the GDD, and the GDD wording of the owner's own answers

Part A of task `HX-31` (`docs/tasks/HX-31.md`). Part B: `docs/proposals/HX-31b.md`.

This file does two things. Section 1 records the six hex wordings that the owner approved on 2026-12-12 and that this task applied to `GDD.md`. Section 4 holds the proposed GDD wording of every answer in the owner's own words of `docs/decisions/2026-12-12-open-answers.md`, section 2, except `Q-W1-007` (map shapes, task `HX-32`); the owner approves them in the cards of `docs/proposals/HX-31a-cards.json`.

## 1. Wordings applied to `GDD.md`

`docs/decisions/2026-12-12-open-answers.md`, section 1: the owner left cards 1 to 35 of `docs/questions-form-open.html` at the preselected answer and stated on 2026-12-13 that each of them is the owner's choice. Among them are the wording cards `HX2-CELLS`, `HX2-REBUILD`, `HX2-PERMA`, `HX2-GRID`, `HX2-ZOC` and `HX2-FARM`; for `HX2-FARM` the owner added: "we may need to rebalance penaltyies for hill farming and bonuses later but thats good enough for now since most of that would be simple number changes within the code". The approved text is option A of each card (the AREAS data of `docs/questions-form-open.html`).

| Card | Approved text (option A) | Where applied |
|---|---|---|
| `HX2-CELLS` | "Every distance, range and radius counts cells: the distance between two cells is the number of steps from one to the other through neighbouring cells. A range of R reaches every cell at most R steps away. A map's width and height are counted in cells, a row counting as one cell, and a glider segment lasts the flight across the larger of the two." | §3.2, word for word, in place of the sentence on straight distances between centres (`Q-GEN-073`). Consequent edits: §10.2 (range counts steps), §10.6 (sight radius counts steps; the sentence on 1.155 R rows becomes "every cell at most R steps away ... a hexagon"), §13.2 and §13.3 (\(D_{\mathrm{map}}\) is the larger of the cells along a row and the rows, `Q-GEN-078`). |
| `HX2-REBUILD` | "Cell by cell: a cell is rebuilt after it has yielded x food" | Contained in the `HX2-FARM` text: §8.2, paragraph "Rebuilding". |
| `HX2-PERMA` | "The bonus pays the rebuilding first; what is left goes to the player" | Contained in the `HX2-FARM` text: §8.2, paragraph "Rebuilding", last sentence. |
| `HX2-GRID` | "A view of several levels draws the grid at the top of the highest level it shows. On every other underground level it shows, and in the style All levels, it draws the grid in the cells where the player sees activity, and in the cells up to 2 steps around them. Activity is a unit, a building under construction, a prism being dug or filled, or moving water." | §18.5, new paragraph "Grid in views of several levels", word for word. |
| `HX2-ZOC` | "Inside a player's zone of control (§5.8) the grid lines take that player's colour; elsewhere they are white." | §18.5, new paragraph "Grid colour", word for word; §18.4 gets the exception ("Hue is left to the unit symbols and to the grid lines inside zones of control (§18.5)"); the sentence of §18.5 on the grid's colour points to the new paragraph. |
| `HX2-FARM` | The §8.3 text and the §8.2 text of option A of card `HX2-FARM` in `docs/questions-form-open.html` (granary on 7 cells, slider, a farm for every 7 cells, hill cells, rebuilding) | §8.3: new paragraph "Size and farm slider", word for word. §8.2: the text is split into the paragraphs "Farm size", "Flat and hill cells", "Yield of a cell" and "Rebuilding"; every sentence of the card stands in them. |

**Editorial changes made while applying `HX2-FARM`** (no change of meaning):

- "where \(Y_{\max}\) is now the yield of one cell" is written without "now", and the formula's lead-in says "A farm cell's yield" and "the yield of one cell of a standard farm on fresh land".
- Added for reference: "one load per trip (§6.2)"; "the slider of a granary (§8.3)"; the existing sentences on flooded farm cells and on \(Y_{\max}\) being open (§21) are kept.
- The card's explanatory sentences outside the quotation were handled so: "A permaculture farm switched to standard or intensive treats its hill cells by the hill rule above" is added to "Flat and hill cells" (it follows from the hill rule); "The rebuild amount, the rebuild cost and the building cost are numbers set later by testing" became "are open (§21)" and rows of §21 and §23; "One worker's 7 cells yield what one worker's 9-cell farm yielded before" is a target for \(Y_{\max}\), which is open, and is not written into the GDD.
- §3.3 no longer names farms among the buildings that need flat terrain and points to §8.2 (see section 2, conflict 4).
- §16, catalog rows Farm and Granary, and §21, playtesting values, follow the new rule.

**Numbers changed (`spec/params.toml`, same commit).** `farm.field.cells` 9 → 7, status decided (the owner set 7); `farm.field.workers` status decided; new: `farm.hill.standard_yield_percent` 50 and `farm.hill.intensive_yield_percent` 25 (provisional, the owner's note on rebalancing), `farm.rebuild.food`, `farm.rebuild.timber`, `farm.build.timber` (value missing), `granary.footprint.cells` 7 (decided). §23 rows changed or added: Farm; Yield of one standard farm cell on fresh land; Hill farm yield; Farm rebuild amount; Farm rebuild cost; Farm building cost per cell; Granary footprint.

The change lines are in `spec/changes.md` (four lines dated 2026-12-14, "GDD §..."). The commit cites `docs/decisions/2026-12-12-open-answers.md`.

## 2. Conflicts between the approved wordings and the GDD

Each wording was applied as approved. These conflicts remain; none is decided here.

1. **Ranges and sight radii that are not whole numbers.** §10.2 gives a unit's range as \(4.6+0.4\,n\) cells (5, 5.4, 5.8, 6.2, 6.6, 7) and §10.6 sight as \(5.6+0.4\,n\). Counted in steps (`HX2-CELLS`), a range of 5.8 reaches the same cells as 5: units of 1, 2 and 3 soldiers reach 5 steps, of 4 and 5 soldiers 6 steps, of 6 soldiers 7 steps. The paragraph "Range head start" (0.2 s per soldier of difference; 195 fights kept by a step of 0.4 cells) no longer holds as written: between two units whose ranges reach the same number of steps neither has a head start. This needs a question on the ranges by size (an exclusive task writes `Q-GEN` questions; recorded here and in the task file).
2. **Rules written for centre distances.** `W-TERRAIN.022` and `W-TERRAIN.023` define the radius as a squared centre distance (`Q-GEN-073`, option 1). They contradict §3.2 now and must be rewritten for steps.
3. **Grid colour and player colours.** §18.5 required the grid in a colour that differs from the unit symbols; a player's colour can now be the grid's colour inside that player's zone, and the sleeves of that player's units (§18.2) have the same colour. Readability of units on the grid inside a zone is a point for the drawing rules (`V2`).
4. **Farms on hills and §3.3.** §3.3 listed farms among the buildings that need flat terrain. `HX2-FARM` lets farm cells take hills; §3.3 now points to §8.2. A farm cell is one cell, so the footprint test of §3.3 says nothing about it; what "flat" means for a farm cell is card `HX31a-FLAT`.
5. **Barren hill cells.** `HX2-FARM`: a hill cell "becomes barren and leaves the farm". §8.2 calls land barren at fertility 0.1. The wording does not say whether the cell's fertility is set to 0.1; the rule file `E2` decides it from §8.2 (barren means fertility 0.1).

## 3. Rules that cite a changed section

From `spec/index.md` after this change. The rule files are not changed here; later rule-file tasks correct them by the change procedure. The rules most directly affected are marked in bold in the list after the table.

| Section | Rules citing it | Rules |
|---|---|---|
| §3.2 | 41 | `E-RES.020`, `F-SETUP.005`, `F-SETUP.010`, `U-MOVE.003`, `U-MOVE.026`, `V-MENU.018`, `V-MENU.019`, `V-MENU.020`, `V-MENU.021`, `V-MENU.027`, `V-MENU.077`, `V-MENU.078`, `V-MENU.079`, `V-TERRAIN.001`, `V-TERRAIN.002`, `V-TERRAIN.003`, `V-TERRAIN.004`, `V-TERRAIN.005`, `V-TERRAIN.006`, `V-TERRAIN.008`, `V-TERRAIN.009`, `V-TERRAIN.011`, `V-TERRAIN.025`, `V-TERRAIN.026`, `V-TERRAIN.027`, `W-TERRAIN.004`, `W-TERRAIN.005`, `W-TERRAIN.006`, `W-TERRAIN.007`, `W-TERRAIN.008`, `W-TERRAIN.010`, `W-TERRAIN.011`, `W-TERRAIN.016`, `W-TERRAIN.019`, `W-TERRAIN.020`, `W-TERRAIN.021`, `W-TERRAIN.022`, `W-TERRAIN.023`, `W-TERRAIN.024`, `W-WATER.001`, `W-WATER.002` |
| §3.3 | 0 | none |
| §8.2 | 2 | `W-TERRAIN.006`, `W-TERRAIN.016` |
| §8.3 | 0 | none |
| §10.2 | 7 | `U-UNIT.010`, `U-UNIT.011`, `U-UNIT.012`, `U-UNIT.013`, `U-UNIT.014`, `U-UNIT.018`, `U-UNIT.021` |
| §10.6 | 0 | none |
| §13.2 | 0 | none |
| §13.3 | 0 | none |
| §16 | 0 | none |
| §18.4 | 12 | `V-TERRAIN.010`, `V-TERRAIN.011`, `V-TERRAIN.012`, `V-TERRAIN.013`, `V-TERRAIN.014`, `V-TERRAIN.015`, `V-TERRAIN.016`, `V-TERRAIN.017`, `V-TERRAIN.019`, `V-TERRAIN.020`, `V-TERRAIN.023`, `V-TERRAIN.024` |
| §18.5 | 21 | `U-MOVE.016`, `U-MOVE.017`, `U-MOVE.027`, `V-MENU.041`, `V-MENU.042`, `V-MENU.043`, `V-MENU.044`, `V-MENU.045`, `V-MENU.046`, `V-MENU.047`, `V-MENU.048`, `V-MENU.049`, `V-MENU.058`, `V-MENU.063`, `V-MENU.070`, `V-TERRAIN.011`, `V-TERRAIN.018`, `V-TERRAIN.028`, `V-TERRAIN.029`, `V-TERRAIN.030`, `V-TERRAIN.031` |
| §21 | 0 | none |
| §23 | 12 | `F-PARAM.001`, `F-PARAM.002`, `F-PARAM.003`, `F-PARAM.004`, `F-PARAM.005`, `F-PARAM.006`, `F-PARAM.007`, `F-PARAM.008`, `F-PARAM.009`, `F-PARAM.010`, `F-PARAM.011`, `F-SETUP.017` |

Most directly affected: **`W-TERRAIN.022`, `W-TERRAIN.023`** (radius as centre distance; conflict 2); **`U-UNIT.014`** (range by size; conflict 1); **`V-TERRAIN.028` to `V-TERRAIN.031`** and the `V-MENU` rules of level views (grid of several levels, grid colour); `W-TERRAIN.006` and `W-TERRAIN.016` (surface cell values, farmland). No rule file cites §8.3, §10.6, §13.2 or §13.3 yet; the rule files for farms (`E2`), sight and gliders are written later on the GDD as it now stands. The `F-PARAM` rules and `F-SETUP.017` cite §23 as a whole and need no change for new rows.

## 4. Proposed GDD wording of the owner's own answers

One card for each rule; related small answers share a card. Each card gives option 0 "Approve this wording" with the exact proposed GDD text. A second option appears only where the owner's words allow a second reading with another effect in play (`Q-GEN-079`, `Q-GEN-070`, `Q-E1-001`). The owner's words are quoted exactly from `docs/decisions/2026-12-12-open-answers.md`, section 2, except that the word the owner rejected for the volume of one cell at one level is left out as "[…]" (the brief forbids the word in any file).

### Q-GEN-083: A soldier attacks the enemy whose death saves it the most damage, counted type against type, and never wastes strikes on an enemy already doomed

- Sources: HX2-TARGET, Q-GEN-083; §10.11, §10.2. Section to change: §10.11.
- What the owner said and what the GDD says now:
  - HX2-TARGET: "A. but make sure you are doing this based on each type to each type math. the amount of  damage a melee troop does to magic might mean a quicker kill than to a ranged unit with less hp for example. this keeps battles where types are fighting each other diversely . we also might need it to auto consider overkill where the next hits from one of th emany attacking a single unit would kill it so that the other units switch early and don't waste attacks on an oppoonent unit thats already died from previous shots when those attacking units switch because the opponents energy was low. Solve this overkill problem."
  - You approved: score = damage per second the enemy deals ÷ seconds this unit needs to kill it; choose again at the end of every strike.
- Effect: Decides what every unit without orders shoots at, and stops several units from killing the same enemy twice over.
- Proposed wording (option 0): §10.11, first paragraph, replaced by: "A soldier unit that has no order attacks the enemy unit in its range with the highest score: the damage per second that the enemy deals to the unit, divided by the time the unit needs to kill the enemy from the enemy's present hit points. Both numbers count each type against each type (§10.2): the enemy's damage per second is the damage of each of its soldiers after the resistance of the unit's soldiers, and the time to kill is the enemy's hit points divided by the unit's damage per second after the resistance of the enemy's soldiers. Among equal scores, the closest. The unit chooses again when a strike ends, and when its target dies, leaves its range or is no longer seen." New paragraph: "Overkill. Each enemy unit carries the damage of the hits already on their way to it: the hits of strikes that have started and not ended, and the hits in flight (§10.2), after its resistance. An enemy whose present hit points that damage covers is left out of every choice, so a unit that had chosen it and has not started its strike chooses again at once. A unit whose every enemy in range is left out starts no strike, and chooses again as soon as one of them is no longer covered." Example: a Melee single facing a Magic single at 100 hit points and a Ranged single at 50 attacks the Ranged one: it deals the Melee single 10 per second and dies in 7.5 s (score 1.34), while the Magic one deals 6.7 per second and dies in 10 s (score 0.67).
- Why option 0: It is your rule with both of your additions, and a strike that has started is never thrown away.
- Decided without asking:
  - Hits in flight (Q-GEN-041) count toward overkill like strikes under way, because both are damage that will land.
  - A unit whose every enemy in range is already covered waits instead of striking, because a strike at a covered enemy is the waste the owner wants solved; it chooses again when a covering hit is broken off (§10.2: a strike breaks off when its unit dies or gets another order).

### HX31a-FLAT: A cell counts as flat for a farm when a neighbouring cell lies at its own level

- Sources: HX2-FLAT, Q-GEN-080; §8.2, §3.3. Section to change: §8.2.
- What the owner said and what the GDD says now:
  - HX2-FLAT: "any cell thats flat, like there could be 1 cell row flat between other ones going at angle up/down. like a terrace."
  - §8.2 now (wording HX2-FARM, applied): a standard or intensive farm takes only flat cells unless the player sets the slider to take hills too; a permaculture farm takes both.
- Effect: Decides which cells the slider of a granary skips. On a walkable slope (at most 1 level per cell) every cell has a neighbour at its own level along the slope's contour, so every step of such a slope is a terrace one cell wide and counts as flat; hills are peaks, pits and cells where the ground steps in every direction.
- Proposed wording (option 0): §8.2, at the start of the paragraph "Flat and hill cells": "A cell is flat for a farm when at least one of its 6 neighbouring cells has its ground at the same level, so a terrace one cell wide counts as flat. A cell with no neighbour at its own level, such as a peak, the bottom of a pit, or a cell where the ground steps up or down in every direction, is on a hill."
- Why option 0: It is your terrace rule: any row of cells at one level counts, however narrow.
- Decided without asking:
  - The card states plainly that every step of a walkable slope counts as flat: this follows from the owner's terrace of one cell between rising and falling ground, because a slope of whole levels is made of such terraces. The owner's note on HX2-FARM allows rebalancing the hill numbers later.
- Picture: in the card.

### Q-GEN-079: Digging tools: hexagons, lines for tunnels, and a column template for each building

- Sources: Q-GEN-079; §18.9, §6.5. Section to change: §18.9.
- What the owner said and what the GDD says now:
  - Q-GEN-079: "A. but need lines also for tunnels as selectable choice , click and drag lines . vertical columns also. lets say make a vertical column for each building type shape that fits the required footprint to undermine it . and one that leaves a single column under the center of the building so you can later detonate that column and blow up the building . so like the 7 hex would dig out the 6 surrounds except the surface ones that would expose you and keep the 7th center one all the way up from the bottom. you have to be able to adjust the vertical column size from 1 to 15 levels if we include 0."
  - §18.9 now: the player drags a rectangle that snaps to rows; §6.5: a structure falls when every column of its support zone (its footprint and the ring of cells around it) is broken below its roof, except that one column left standing holds it up.
- Effect: Sets how the player draws every dig, and lets one template prepare a building for a single charge.
- Proposed wording (option 0): §18.9, paragraph "Excavation volumes", replaced by: "In a level view, the player picks one of three tools and draws on the cut level; moving the mouse up or down, or the wheel, then sets the height of the volume in levels downward from the cut, from 1 to 15. Hexagon: the player clicks a centre cell and drags outward; the volume holds every cell within r steps of the centre (§3.2): 1, 7, 19, 37 or 61 cells for r = 0 to 4. Holding Shift while clicking adds another hexagon to the same volume, so the player paints any shape. Line: the player clicks a start cell and drags to an end cell; the volume holds the cells of the straight line of cells between their centres (the line of §10.6), as wide as the player sets with the bracket keys, 1 cell unless set otherwise. Holding Shift adds a further line from the end cell, so a tunnel route is drawn piece by piece. Column template: for each building type the tool offers a template of the cells that undermining it needs (§6.5): its support zone, the footprint and the ring around it. A template has two kinds: whole, which takes every cell of the template, and pillar, which leaves the centre cell of the footprint solid from the bottom of the column to the top, so a charge of 1 blast prism can later bring the building down (§12.4). For a footprint without a single centre cell, the pillar is the footprint cell nearest the footprint's middle, among equals the first clockwise from east. A template never removes the top prism of ground of its cells, so the cavity stays hidden from the surface; its top is the cut level, or the prism below the top prism where the cut is higher. The ghost is labelled with its cells, levels and prisms, for example 'r 2: 19 cells × 3 levels = 57 prisms'." The rest of the paragraph (soil dug, mining turned on, filling with F, trenches to water) stays.
- Other reading: The template covers the footprint only. As above, but the template is the building's footprint without the ring: a building on 7 cells gets 6 dug columns and the pillar, as in your example. Effect: the ring of 12 columns around it still holds the building up (§6.5), so it falls only after the player also digs the ring.
- Why option 0: Only the support zone, footprint and ring, brings the building down with one charge on the pillar, which is the purpose you gave.
- Decided without asking:
  - The line tool takes its width from the bracket keys, as the tunnel tool of §18.9 does; the owner's words give lines for tunnels and no width.
  - Every tool reaches 1 to 15 levels, the owner's range for columns, because the world has 15 levels (§3.1).
  - The pillar of a footprint without a centre cell is fixed by a stated rule, so every footprint has one.
- Picture: in the card.

### Q-GEN-065: A charge takes any shape the digging tools draw, in prisms

- Sources: Q-GEN-065; §12.4. Section to change: §12.4.
- What the owner said and what the GDD says now:
  - Q-GEN-065: "hex prisms not […]" (own answer), with the same note as `Q-GEN-079` (the word after "not" is left out here), with the same note as Q-GEN-079.
- Effect: Lets a spy shape a charge exactly as workers shape a dig: a hexagon, a line, or a column under a building.
- Proposed wording (option 0): §12.4, first sentence: "Each newly recruited spy starts with a fixed volume of explosive, V0 = 343 blast prisms." Paragraph "Charge shapes" replaced by: "A charge has any shape that the excavation tools of §18.9 draw, in prisms: hexagons, lines and column templates, joined into one volume in which every cell touches another cell of the charge, with a height of 1 to 15 levels. The player places it as an excavation volume is drawn; the volume must hold the prism in which the spy sets the charge. A charge uses as many blast prisms as its volume holds and destroys exactly those prisms; nothing is rounded. A charge whose volume holds more prisms than the spy has blast prisms left cannot be set. A hexagon of radius 1 and 7 levels uses 49 blast prisms; a line of 10 cells and 1 level uses 10; a hexagon of radius 3 and 9 levels uses 333 of a spy's 343. A charge of 1 prism clears one prism."
- Why option 0: It is your answer: the shapes of the digging tool, counted in prisms.
- Decided without asking:
  - The cells of one charge must touch each other, because a spy sets a charge at one place; Shift-painted pieces far apart would be several charges.
  - The old limit of 7 per side is dropped: the spy's 343 blast prisms already limit every charge.
- Picture: in the card.

### Q-GEN-041: Each hit flies to its target: a strike time, then a flight time that grows with every cell of distance

- Sources: Q-GEN-041; §10.2, §23. Section to change: §10.2.
- What the owner said and what the GDD says now:
  - Q-GEN-041: Chose A and wrote: "strike flight time based on distance so each hex adds"
- Effect: A unit far from its target lands each hit a little later than one close by; the three types stay equal.
- Proposed wording (option 0): §10.2, paragraph "Hits": the sentences on the strike time and on when the hit lands are replaced by: "A strike takes the strike time t_strike = 0.5 s (provisional), the same for every unit and every damage type. When the strike ends, the whip, blast or arrow travels from the attacker's cell to the target's cell at the flight speed of 20 cells per second (provisional), the same for every type, so each cell of distance adds 0.05 s. The hit lands when it reaches the target: t_strike plus the distance in cells (§3.2) between the two cells when the strike ends, divided by the flight speed, after the strike started. In that tick the drawing shows the whip striking, the blast hitting or the arrow touching the target. A hit in flight lands whatever the attacker or the target does meanwhile." The first hit of an attack then lands 0.55 s after the target came into range at 1 cell and 0.75 s at 5 cells; each attack still deals one hit every t_hit. §23 gains the row "Flight speed of a hit | 20 cells per second | provisional | §10.2".
- Why option 0: Every hex of distance adds time, as you asked, and one speed for all three types keeps the symmetry rule of §10.2.
- Decided without asking:
  - Flight speed 20 cells per second, provisional, the example of option 3 of Q-GEN-041; testing tunes it.
  - The distance is taken when the strike ends, and a hit in flight always lands, so a moving target cannot dodge a hit already thrown; this keeps the rule of §10.2 that a started strike cannot miss.

### Q-GEN-067: Warp explosion: the soil falls from a portal above a centre the player picks in their own zone

- Sources: Q-GEN-067; §12.4, §6.3. Section to change: §12.4.
- What the owner said and what the GDD says now:
  - Q-GEN-067: "The player can select the area  they will fall from sky from portal that opens up in the same fotprint as the LxW of the explosion, and they land with the natural angle of repose at the center point chosen. the blasts removed soil can only land in your ZOC but the blast can be in enemy or neutral terrain", note: "hex prism not […]!!!! why are you doing this repeatedly?"
  - §12.4 now: the soil arrives on a footprint of the same shape in the player's zone; if that footprint is not wholly in the zone or holds a structure, the charge explodes as a regular blast and the crystal is not spent.
- Effect: The player sees a portal open over their base and the blasted soil pour down into a mound around the chosen cell.
- Proposed wording (option 0): §12.4, paragraph "Warp explosion", from "When the player sets the charge" to the end, replaced by: "When the player sets the charge, it chooses a landing centre: a cell in its own zone of control (§5.8). The blast itself can lie in any zone, own, enemy or neutral. At the explosion, the prisms inside the charge become open space and nothing lands around the blast. A portal of the same footprint as the charge opens in the sky, placed so that the cell in which the spy set the charge lies above the landing centre, and the soil falls through it: the prisms of each column of the charge come down on the cell under the matching cell of the portal, and the soil then settles at its angle of repose by the pile rule (§6.3), 1 level per cell, around the landing centre. Stone, metal ore and time crystal in the blast become soil too, and a structure loses the part of it inside the blast, as in a regular blast. A unit under the portal stands on the new top of the soil (§10.5). The ghost of the order shows the settled pile. If, at the moment of the explosion, the settled pile would not lie wholly in the player's zone of control, or the portal's footprint holds a structure, the charge explodes as a regular blast and the crystal is not spent."
- Why option 0: It follows your words: you pick the centre, the portal has the blast's footprint, the soil rests at its angle of repose, and it lands only in your zone.
- Decided without asking:
  - The portal is placed by the cell in which the spy set the charge, because a charge of any shape (Q-GEN-065) needs one stated point to put over the landing centre.
  - "Can only land in your ZOC" is read as the whole settled pile, so no soil ends outside the zone; if the zone has changed by the time of the explosion, the existing fallback (a regular blast, the crystal kept) applies.
- Picture: in the card.

### Q-GEN-070: A spy is made with 1 to 4 crystals from the time tower, and that number is its level for life

- Sources: Q-GEN-070; §12.1, §12.2, §12.4. Section to change: §12.1, §12.2.
- What the owner said and what the GDD says now:
  - Q-GEN-070: "the spies can be selected 1-4 crystals when making them and that is their permanent ability level. they draw power from the time tower and use its stored crystals. i think these things can be parallel branches on the tech tree or maybe two branches we will figure that out later. for now just put them in the sequence you mentioned.", note: "dead spys crystals are recoverable"
  - §12.2 now: each new spy costs one crystal for each researched ability, and holds those crystals; a spy holding 1 crystal can cloak, 2 can also phase, 3 can also set stasis bombs, 4 can also set warp charges.
- Effect: The player decides per spy how much to invest; a cheap spy can only cloak, a level-4 spy can do everything.
- Proposed wording (option 0): §12.1: "A spy costs food only, as a single does (§11.1), plus the time crystals it is made with (§12.2)." §12.2, Crystal link, first two items replaced by: "When the player makes a spy, it chooses how many time crystals the spy holds, from 1 to 4. They are taken from the store of the player's time towers (§15.7). The number is the spy's level for its whole life: a spy of level 1 can cloak, 2 can also phase, 3 can also set stasis bombs, and 4 can also set warp charges, each ability once it is researched. The abilities are researched in order: cloaking, then phasing, then stasis bombs, then warp explosions." The items on a dead spy's crystals and on the supply stay. The marks (Q-GEN-070) in §12.2 and §12.4 are removed.
- Other reading: Only up to the abilities researched. As above, but the player can choose only from 1 up to the number of abilities researched, and a spy made while none is researched holds no crystal. Effect: no crystal waits in a spy for an ability not yet researched, but a spy made early never gains a later ability.
- Why option 0: It takes your "1-4" and "permanent" literally: a level-4 spy made early uses each ability as soon as it is researched.
- Decided without asking:
  - Recovering a dead spy's crystals is already in §12.2 and stays.

### Q-U2-003: Hill speeds: 119 % downhill, 66.1 % uphill, so up and down together average 85 %; the same in water

- Sources: Q-U2-003, Q-U2-006; §10.5, §7.3, §10.2, §19.7, §23. Section to change: §10.5, §7.3.
- What the owner said and what the GDD says now:
  - Q-U2-003: "tighten the uphill down hill numbers so it is only 19% faster downhill and balances with the uphill such that everything ends up 15% slower vs flat. harmonic mean"
  - Q-U2-006: "hill factor applies in water too but with the new numbers i gave"
  - §10.5 now: uphill 61.8 %, downhill 161.8 %.
- Effect: Hills slow every walk: a hill climbed and descended costs 15 % more time than the same distance on flat ground, in water too.
- Proposed wording (option 0): §10.5: "Going uphill a unit moves at 119/180, about 66.1 %, of its flat speed, about 1.322 cells per second, and going downhill at 119 %, 2.38 cells per second (provisional). Over equal distances up and down the average speed, the harmonic mean of the two, is 85 % of flat speed, 1.7 cells per second. The hill factors apply in water too (§7.3)." §7.3 gains: "On a step 1 level up or down, the hill factors of §10.5 multiply this speed: up a stream about 132.2 % of flat land speed, down a stream 238 %." §10.2 reads 66.1 % and 119 % where it reads 61.8 % and 161.8 %, and a unit approaching uphill keeps the 195 fights only up to about 0.28 cells. §19.7: 10 cells up and 10 back down take the time of 23.53 cells on flat ground. §23, row Hill speed: "uphill 119/180 of flat speed, about 66.1 %; downhill 119 %", provisional; spec/params.toml changes in the same commit.
- Why option 0: These are your numbers, worked out exactly: 2 / (180/119 + 100/119) = 0.85.
- Decided without asking:
  - Uphill factor solved exactly from the harmonic mean: 1/u = 2/0.85 − 1/1.19 = 180/119, so u = 119/180 = 0.66111…
  - The numbers stay provisional (a balance change), as the owner's other hill numbers.

### Q-U2-007: Ground never rises: soil is only put on top, and a unit stands on the new top

- Sources: Q-U2-007; §10.5, §6.3. Section to change: §10.5.
- What the owner said and what the GDD says now:
  - Q-U2-007: "ground cant rise. it can be deposited upon. try to stick to something approximating reality rather than suggesting ground can rise under buildings . it can only be stacked upon."
- Effect: Soil laid, slid or warped onto a unit's cell leaves the unit standing on the soil; no rule lifts ground from below.
- Proposed wording (option 0): §10.5, after the paragraph "Falling": "Soil put on a unit's cell. Ground never rises: soil is only put on top of the ground, by workers (§6.2), by a slide (§6.3) or by a warp explosion (§12.4). A unit on a cell that receives soil stands on the new top of the soil and takes no damage. A building that the soil covers collapses as §6.3 states."
- Why option 0: It states what you said, and keeps the existing rule for buildings covered by soil.
- Decided without asking:
  - No damage to the unit: the owner's words give no damage, and the earlier recommended option, which the rule files are written for, had none.

### Q-U2-008: Formations: a move order carries a formation the player picks, and every unit gets its own goal cell

- Sources: Q-U2-008; §10.5, §18.10. Section to change: §10.5.
- What the owner said and what the GDD says now:
  - Q-U2-008: "A but with chosen orderly formation player can select . line triangle circle arc U double line L cross etc..."
  - Option A: a unit whose goal cell is taken walks on to the nearest free place it reaches soonest.
- Effect: Groups arrive in the shape the player picked instead of a cluster.
- Proposed wording (option 0): §10.5, new paragraph: "Formations. A move order, an attack-move order and a patrol order carry a formation that the player chooses: none, line, double line, triangle, circle, arc, U, L or cross, and others that the interface may add. The formation is a pattern of cells, one for each unit of the order, placed on the cell the player clicked and turned so that its front faces the direction from the middle of the group to that cell, the nearest of the 6 directions. Each unit takes the cell of the pattern nearest to it, the unit nearest the clicked cell choosing first. A unit whose cell is a cliff, water it may not enter, a wall or a cell where a unit stands walks on to the nearest free place, as a unit without a formation does. With none, every unit goes to the clicked cell and stops at the nearest free place." §18.10 lists the formation as a choice of these orders.
- Why option 0: It is option A with your formations on top, and option A also settles a pattern cell that is blocked.
- Decided without asking:
  - Attack-move and patrol carry the formation too, because they are moves; hold position and stop do not move.
  - The front of a formation faces the direction of the move, rounded to one of the 6 directions of the grid, because the owner named shapes and no turning control.
  - Units fill the pattern nearest first, so no unit crosses the group to reach its cell; units stand on neighbouring cells, the closest a pattern can be (§10.5: one standing unit per cell).
- Picture: in the card.

### Q-E1-001: A city center stores enough of each resource to pay for the start of a settlement

- Sources: Q-E1-001; §8.1, §5.8, §23. Section to change: §8.1.
- What the owner said and what the GDD says now:
  - Q-E1-001: "city center needs to store resources at an amount of each needed to reach the point it can build the buildings required to bootstrap. this has t be holistically measured across all bnuildings in relation to each other and tech tree sequence"
  - §8.1 now: city centers store a bare minimum of each resource, enough to start a settlement; the amount is open.
- Effect: Sets how much a player can save before building the first granary, lumber mill, quarry and mine.
- Proposed wording (option 0): §8.1: "A city center's room for each ordinary resource is the largest amount of that resource that any one item of the start costs. The items of the start are the research of the combining center, and the research and the building of the first granary, lumber mill, quarry and mine, in the order of research (§11.3). The amounts are computed from the costs of all buildings and research items together once those costs are set, and are open until then (§21)." Effect: each item of the start can be paid from a city center alone, one after another; a player spends before saving for the next item.
- Other reading: Sum of the start. As above, but the room is the sum of what all items of the start cost in that resource. Effect: a player can save the whole start before building anything, so a city center holds several times more and resource buildings are needed later.
- Why option 0: It gives exactly the room the start needs and no more, so resource buildings stay the way to store more.
- Decided without asking:
  - The items of the start are fixed as the first resource building of each ordinary resource and the research they need, because these are the buildings after which a player no longer depends on the city center's room (§8.1).

### Q-E1-004: Gathering a load of wild food or wild timber takes as long as mining one prism of stone

- Sources: Q-E1-004; §8.1, §6.2. Section to change: §8.1.
- What the owner said and what the GDD says now:
  - Q-E1-004: Chose C.
- Effect: Every wild source takes the same time per load, set by one number.
- Proposed wording (option 0): §8.1, paragraph "Wild sources", gains: "A worker gathers one load from foraging or from wild forest in the time it takes to mine one prism of stone (§6.2)." In spec/params.toml the two gathering times become formulas equal to the mining time of stone.
- Why option 0: It is the option you chose.

### Q-E1-007: One store per resource: all buildings that store it share one pool, and workers drop at the nearest

- Sources: Q-E1-007, Q-E1-008; §8.1, §5.8, §9.4. Section to change: §8.1.
- What the owner said and what the GDD says now:
  - Q-E1-007: "the buildings have a global total per resource. so all granary share food storage. for example having 3 granaries would mean total of 1 granary X3. so if one granary is 100 then having 3 granaries all share a pool of 300 and deposited resources divide among them. this will save from complicated walking to nearest building with space which only adds micromanagement to the gameplay and not fun"
  - Q-E1-008: Chose C.
  - §8.1 now: a worker goes to the nearest building that stores the resource; if it is full, to the next nearest.
- Effect: Workers never walk past a full granary; costs come out of every building evenly.
- Proposed wording (option 0): §8.1, paragraph "Resource buildings and storage", last sentence and paragraph "Drop-off" replaced by: "Every resource building has a storage maximum. A player holds each ordinary resource in one pool: the room of the pool is the sum of the storage maxima of the player's buildings that store the resource, city centers included, and the pool's stock is shared among those buildings in proportion to their storage maxima. Drop-off. A worker carries what it gathers to the nearest building of its player that stores that resource, whatever that building holds, and the load goes into the pool. While the pool is full, a worker that arrives keeps its load and waits at the building until the pool has room. Time crystals go to the nearest of the player's time towers; only a player with no time tower drops crystals at a city center (§15.7). Paying. A cost is paid from the pool, each building giving in proportion to its stock. When a building is converted (§5.8, §12.5), its share of each pool at that moment leaves its owner's pool and joins the converter's."
- Why option 0: It is your pool, with your option C for paying; with shares in proportion to room, paying in proportion to stock keeps the shares even.
- Decided without asking:
  - A worker reaching a full pool waits with its load at that building: the owner's purpose is no walking between buildings, and §9.4 already stops sending workers to a resource whose storage is full.
  - A converted building takes its share to the converter, which is §5.8 ("Stored resources ... pass to the player who converts it") applied to the pool.

### Q-E1-009: A destroyed storing building keeps its share; a third of its food and timber is lost, the rest can be carried off by anyone

- Sources: Q-E1-009; §8.1, §15.7, §23. Section to change: §8.1.
- What the owner said and what the GDD says now:
  - Q-E1-009: "B with 33% of the timber or food lost to damage. the rest raidable", note: "make sure when building is destroyed the players resources arent still being deposited in it from the total pool it just has what the portion was at time of full hp loss, minus 33% destruction"
- Effect: Raiding a granary pays the raider, and the defender can recover what is left after the fight.
- Proposed wording (option 0): §8.1, new paragraph: "Destroyed storing buildings. When a building that stores resources is destroyed, it keeps the share of each pool that it held at that moment and leaves the pools: their room falls by its storage maximum and their stock by its share, and no load goes into it afterwards. 33 % of its timber and food is lost (provisional); the rest of its timber and food, and all its stone and metal, lie in its ruins. Workers of any player carry them away, one load per trip, to their own storage, as the crystals of a time tower (§15.7)." §23 gains the row "Loss of stored food and timber in a destroyed building | 33% | provisional | §8.1".
- Why option 0: It is your option B with your 33 % and your note on the pool.
- Decided without asking:
  - Stone and metal lose nothing, because the owner named only timber and food.
  - The 33 % is provisional, a number testing may tune.

### Q-GEN-049: Automatic assignment: no idle workers, and no worker is taken off work it is doing

- Sources: Q-GEN-048, Q-GEN-049, Q-GEN-050; §9.4, §23. Section to change: §9.4.
- What the owner said and what the GDD says now:
  - Q-GEN-048: "ive already answered this question"
  - Q-GEN-049: "No idle workers they take any job thats open but not in a way that takes them off a job they are already assigned to"
  - Q-GEN-050: "your suggestion would require there to be empty space for workers on farms which usually require being built and such. so thats complicated . only idle resource capacity should be taken by idle workers based on whats needed most"
  - §9.4 now: free workers take jobs only while fewer than 50 % of them are on jobs, and one free worker moves every 2 s from the resource with the most supply to the one with the least.
- Effect: Every worker without work takes the next open job, then the resource needed most; working workers are never pulled away.
- Proposed wording (option 0): §9.4, step 3 of "What a free worker does": "A worker that has no work takes the first open job of the queue that has a free work place (§9.1) and whose resources are in storage." The paragraph "Rebalancing" is replaced by: "No moving of working workers. The automatic assignment never takes a worker off work it is doing, whether the player or the automatic assignment gave it that work: a free worker that gathers, farms or works on a job stays there until its source is empty, its job is complete or blocked, or the player orders otherwise. Only workers without work fill open work places: open jobs first, then the resource needed most." The consequence paragraph drops "and one free timber worker change to food every 2 s until the two supplies are within 20 loads of each other". The mark (Q-GEN-048) is removed; that rule stays as it is. §23 loses the rows "Free workers on jobs" and "Rebalancing limit".
- Why option 0: It follows your two answers, and the first point is the one you had already answered: it stays as written.
- Decided without asking:
  - Q-GEN-048 needs no change: the owner had already left the design to the sessions (Q-GEN-026), and the GDD is written for it; only its mark goes.
  - "Every free worker takes an open job" is read together with Q-GEN-050: it is the workers without work that take jobs; a worker already gathering is not pulled off to a new job.

## 5. Evidence and numbers

- Hill speeds (`Q-U2-003`): the harmonic mean of u and 1.19 is 0.85 when 1/u = 2/0.85 − 1/1.19 = 40/17 − 100/119 = 180/119, so u = 119/180 = 0.661111. Flat speed 2 cells per second gives 1.3222 uphill, 2.38 downhill, 1.7 on average. 10 cells up and 10 down: 10 × 180/119 + 10 × 100/119 = 2800/119 = 23.53 flat cells (before: 22.36). In water a step up is 2 × 0.6611 = 1.3222 times flat land speed (132.2 %), a step down 2 × 1.19 = 2.38 (238 %). The limit of the range step for an uphill approach scales with the approach speed: 0.43 × 0.661 = 0.284 cells.
- Flight time (`Q-GEN-041`): at 20 cells per second each cell adds 1/20 = 0.05 s; first hit at 1 cell 0.5 + 0.05 = 0.55 s, at 5 cells 0.5 + 0.25 = 0.75 s. These are the numbers of option 3 of `Q-GEN-041` in `spec/questions.md`.
- Target score example (`Q-GEN-083`): resistance r = 0.33 (§10.2). Melee resists magic damage, Ranged resists melee damage. Magic single against the Melee single: 10 × 0.67 = 6.7 per second; the Melee single kills it (melee damage, not resisted by Magic) in 100 / 10 = 10 s; score 0.67. Ranged single at 50 hit points: 10 per second (ranged damage, not resisted by Melee); killed in 50 / 6.7 = 7.46 s; score 1.34.
- Hexagon sizes (`Q-GEN-079`, `Q-GEN-065`): a hexagon of radius r holds 3r(r+1)+1 cells: 1, 7, 19, 37, 61 for r = 0 to 4. Charge examples: 7 × 7 = 49; 10 × 1 = 10; 37 × 9 = 333 ≤ 343.
- Support zone of a building on 7 cells (`Q-GEN-079`): the footprint (a hexagon of radius 1) and the ring around it, together a hexagon of radius 2, 19 cells; the pillar kind digs 18 columns and keeps 1.
- No claim about the outside world is made in this file.
