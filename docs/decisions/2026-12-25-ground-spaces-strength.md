# Grass, spaces around the combining center, no easy computer player

On 2026-12-25 the owner wrote:

- "Stop with easy mode altogether. We want the computer player as good as possible"
- "In those screenshots the tunnels between building pass through other buildings"
- "The ground should not be grey anymore it's confusing with stone . Make it grass color pattern. Buildings and above ground combining center tunnels shouldn't  collide through other solid objects. City centers should have defined spaces around them for all the types of buildings that connect to it."
- "I haven't seen any digging or tunnels or earth beneath the grass"
- "The underground needs faint grid in unseen areas to be legible"
- "Take some inspiration for the underground display by studying how xcom apocalypse showed the multiple levels it's a good design and interface for levels of height. If there is something better use that, . See how rts with multiple floors work with interface and display"

## Effect

1. **Ground.** This replaces "Ground is greyscale by elevation" of §18.4 for soil. The surface of soil shows grass: green, with blades and tufts. Its lightness still rises with the elevation in 15 steps. Soil in a wall of a pit or in a tunnel is brown. Stone stays grey with plates, and metal ore, time crystal, farmland, mud and water keep their looks. The small map shows the same: green soil, grey stone.
2. **Spaces.** A combining center has six spaces for barracks, two for each type, one at each face. A tube joins only a barracks that stands on a space of its type (§11.1). This replaces "Any face takes any type" of §11.2. The buildings that connect to a center by a tube are the barracks. No rule joins a building to the city center (§11.1), so the words "city centers" are read as the combining center, which stands in the middle of these buildings.
3. **No collision.** A tube crosses one cell, which holds nothing else: no structure, no plant, and no unit walks through it. Every structure is drawn within its own cells, and a tree beside a structure keeps its branches on its own cell.
4. **Digging.** A surface that was dug, filled or blown up shows bare earth. Computer players dig tunnels under enemy walls from minute 15, and the list of next steps asks a new player to dig one. In a view of a level (§18.5) unseen ground is black with a faint grid of the cells; the grid is the same everywhere, so it tells nothing about what lies there.
5. **Display of levels.** From X-COM Apocalypse the game takes a column of numbered levels that a click selects, three ways to show a level (with everything below, alone, all at once), and three arrows for units (filled: on the level; large outline: above; small outline: below). From Dungeons 3, which has a separate small map for the ground below, it takes that the small map shows the level in view. X-COM Apocalypse has no picture of the ground from the side, and depth is what matters when a tunnel must pass under a wall, so a side view through the mouse was added. The keys and views of §18.5 stay.
6. **Computer players.** Easy is gone. Medium and hard remain, and hard is the first choice of the menu.

The details that the session chose stand in `docs/review-later.md`.
