# Owner's answers to the questions of the switch to hexagonal cells

The owner answered the form `docs/questions-form-hex.html` on 2026-12-12 (19 of 21 questions, and the term "prism"). This file records each answer and what follows from it. The owner's own words are quoted exactly.

## 1. Answers that choose the recommended option

The rules already follow these options, so no rule changes. The questions are set to "answered".

| Question | Chosen |
|---|---|
| `Q-GEN-072` wall hit points against two brutes | option 1: 930 per level, ladder unchanged |
| `Q-GEN-074` sight method | option 1: every cell of the line is checked |
| `Q-GEN-076` term | option 1: "prism" (left at the preselected answer) |
| `Q-GEN-077` map heights at setup | option 1: only allowed heights are offered |
| `Q-GEN-082` soil piles | option 1: six-sided piles |
| `Q-GEN-084` mutual sight | option 1: eye to eye between units |
| `Q-GEN-085` routes and enemy units | option 1: routes over the terrain; a blocked unit waits 1 s, then detours within 5 cells |
| `Q-U2-010` routes of one command | option 1: each unit takes its own fastest route |
| `Q-U2-011` goal of a move order | option 1: the place clicked, at its level |
| `Q-U2-012` unreachable goal | option 1: nearest place of the unit's area, ring by ring |
| `Q-V2-008` grid lines | option 1, with the note "ZOC makes hue color of player" (section 2) |
| `Q-V2-010` grid under figures | option 1 |
| `Q-W1-006` symmetry of 2-player maps | option 1: half turn, full rows |

## 2. Answers in the owner's own words

These change rules of the GDD or need a choice the old options did not offer. By the change procedure of `CLAUDE.md`, the owner approves the new GDD wording before any rule changes. The wording and the choices are in `docs/questions-form-hex-2.html`; until the owner answers it, the work keeps the recommended option of each question.

| Question | Owner's words | Reading and follow-up |
|---|---|---|
| `Q-GEN-073` | "Range is supposed to be measured in cells." | Every distance counts steps between neighbouring cells (hex distance). Card `HX2-CELLS` gives the wording and shows the difference from round ranges: none up to 4 cells; at 8 cells, 217 against 241 cells. |
| `Q-GEN-078` | "Rows lie 0.866 cell widths apart, so a map of 128 cells by 512 rows is 443 cell widths high. Wtf are you talking about this stuff is measured in cells , use reasoning and stop being lazy" (note) | The same rule as `Q-GEN-073`: map width and height in cells, a row counting one cell; part of card `HX2-CELLS`. |
| `Q-GEN-083` | "Which ever it would kill the fastest that would reduce total damage to your units the most" | Score = damage per second the enemy deals ÷ time to kill it; chosen again at the end of each strike. Card `HX2-TARGET`. Replaces the one-on-one rule of §10.11. Its cost per tick is to be measured after approval. |
| `Q-GEN-080` | "Farm is continuous area but requires 1 worker per 7 hex and farms cost per hex to build. The build tool quantizes to adding 7 hex at a time when selecting farm area" | Plots of 7 cells (one cell and its 6 neighbours) on a fixed pattern that covers the map without gaps; one worker and one cost per plot. Card `HX2-FARM`. |
| `Q-V2-009` | "A plus all underground levels where there is activity in los" | Grid also around seen activity (units, construction, digging, moving water) on other underground levels, up to 2 cells around it. Card `HX2-GRID`. |
| `Q-V2-008` note | "ZOC makes hue color of player" | Grid lines inside a zone of control (§5.8) take its player's colour. Card `HX2-ZOC`. |
| `Q-GEN-071` | "Need number of attack surface for each configuration in every possible position with visual aid to see. I'm leaning towards one cell like age of empires" (note, no option chosen) | Attack cells for 1, 3, 4 and 7 cells in every way walls can leave the tower, computed and drawn; card `Q-GEN-071` of the second form, 1 cell recommended. |
| `Q-W1-007` | "If the map is hexagon it can be symmetrical for 6 players,there are symmetrical configurations for every number as long as you can make odd shaped maps which you can. Use geometry" | A hex grid lands on itself only under turns of 60°, 120° and 180° and under mirrors, so whatever the outline, identical shares in identical positions exist for 2, 3, 4 and 6 players (and 12), not for 5, 7 or 8. Hexagon-shaped maps give 3 and 6. The options for 5, 7 and 8 are on card `Q-W1-007` of the second form. |
| `Q-GEN-079` | "It's not rectangle anymore that only made sense when we were using cubes unless I misunderstood your lack of details. Make it make sense with hex" | Hexagon selection (all cells within r steps of a centre, painted together with Shift), diamond, or brush; card `Q-GEN-079` of the second form, hexagon recommended. |
| `Q-GEN-081` | "Whatever fixes it and players experience symmetry" | Option 1: the width counts the longer rows. Kept as a preselected small point in the second form. |

`Q-GEN-078` was the question in which the first form spoke of cell widths and rows 0.866 apart; the owner counts in cells. Every later question to the owner states distances in cells.

## 3. Granary and farm (owner's message of 2026-12-12)

The owner wrote, after the first form: "ok a granary is going to be 7 cells circular hex form. the UI should be able to select the granary then drag slider to expand out cells that are bare ground as close to the granary as possible, showing how many cells and how many workers it would take and how much it would cost. if there is already farm there it extends it out from the edge closest to granary each new cell of expansion  closest to the granary as possible. farms need to be rebuilt every x amount of food harvested and that costs timber but its automatic unless you are short timber, permaculture farms can be made on hills not just flat and they produce their own replacement timber bonus. normal farm draw from the granary skips all non flat surfaces."

This replaces the plots of 7 cells proposed for `Q-GEN-080` (card `HX2-FARM` of `docs/questions-form-hex-2.html`, first version). Together with the earlier answer ("1 worker per 7 hex", "cost per hex"), the card `HX2-FARM` now gives the GDD wording for §8.2 and §8.3 for approval, with a picture of the order in which the slider adds cells. Three points that the message leaves open are cards of their own, each with a recommended option:

- `HX2-FLAT`: what flat means for a standard or intensive farm (recommended: the granary's ground level).
- `HX2-REBUILD`: rebuilding cell by cell or the whole farm at once (recommended: cell by cell).
- `HX2-PERMA`: how the timber bonus pays a permaculture farm's rebuilding (recommended: the bonus pays first, the rest goes to the player).

The wording fills two points without a card, and the owner can correct either in the notes of `HX2-FARM`:

- Among equally close cells the slider takes the first clockwise from east, so a ring fills evenly.
- One worker's 7 cells yield what one worker's farm of 9 cells yielded before.

The rebuild amount of food, the rebuild cost in timber and the building cost per cell are numbers set later by testing.

## 4. Correction by the owner: every 7 cells are a farm

The owner wrote: "\"Each granary has one farm.\" false, every 7 cells is a farm and they can all drop at any nearest granary to the worker on those 7 cells. this doesnt conflict with anything else i told you. standard and intensive farm can be set to farm on non-flat but they yield half as much food for standard and 1/4 the food for intensive one time then convert it to barrens"

The wording of card `HX2-FARM` now states:

- Every 7 cells that the slider adds, in the order it adds them, form one farm with one worker, and the worker takes each load to the granary nearest to it.
- The player can set the slider of a standard or intensive farm to take hill cells. Such a cell yields half (standard) or a quarter (intensive) of its flat yield until it would first need rebuilding. It then becomes barren and leaves the farm.

This settles the point of the card `HX2-METHOD`, which is removed: each farm of 7 cells has one method, and a permaculture farm switched to standard or intensive treats its hill cells by the hill rule. One reading in the wording, correctable in the notes of `HX2-FARM`: "one time" is read as the stretch until the cell's first rebuilding.

## 5. One form for every open question

At the owner's request ("just give me the questionaire with everything we need to answer") `docs/questions-form-open.html` holds every open question of `spec/questions.md` in one form: the cards of `docs/questions-form-hex-2.html` first, then the 87 older open questions of the rule files, grouped by game area, with the recommended answer preselected on every card. Option numbers of `spec/questions.md` appear there as letters, the recommended option as A. Left out, because they change nothing the owner sees or hears (`CLAUDE.md`, "What the owner is asked"): `Q-F1-006`, `Q-F1-007` and `Q-F1-008`. They stay open with their recommended options.
