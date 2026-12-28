# Display of levels: wireframe, colours of levels, people in tunnels

On 2026-12-28 the owner wrote:

- "Rebuild the level display , wireframe 3d grid , and that xcom way can work"
- "The parts of tunnels that are dug with people in them should display well"

## Effect

1. **The way of X-COM Apocalypse stays:** a column of numbered levels, a cut at the level that is chosen, and three styles (the level with everything below, the level alone, all levels).
2. **Wireframe.** The edges of tunnels and rooms are drawn through the ground, each level in its own colour. A grid of prisms stands around the mouse. This also shows tunnels from the surface.
3. **The city above a cut is seen through.** This replaces "structures above the cut as outlines". The outline of the footprint stays on the cut.
4. **Units.** This replaces the outlined arrows of point 5 in `2026-12-25-ground-spaces-strength.md`. A filled arrow still marks a unit on the level in view. Units on other levels show as figures that are seen through, and a line with the number of the level leads from the cut to each unit in the ground.
5. **People in tunnels** are solid, and the space around them is lit. Both show through the ground.
6. **Unseen ground** is dark brown instead of black, with the grid in the colour of the level. Farmland, water and grass on the surface above tint it faintly, but only where the player has seen the surface.

The display uses only what the client was told, so it shows no tunnel that the player has not seen.
The details that the session chose stand in `docs/review-later.md`.
