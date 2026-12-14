# No building except walls on the outermost cells of the map

On 2026-12-14 the owner wrote: "buildings except walls must stay at least 1 hex away from the edge or else those buildings could never be undermined".

## Reading

The outermost cells of the map are the cells that have fewer than 6 neighbouring cells inside the map. No cell of the footprint of a building may be one of these cells, so at least one cell of open map lies between every building and the edge.

Walls are exempt and can be built up to the edge and along it. §5.1 states that every wall is a straight segment between two nodes, and that a node is a tower or a gate (§5.5). Towers and gates are therefore exempt as well, because a wall can reach the edge only if its nodes can stand there. The first record of this file (commit `af55a1f`) kept towers and gates off the edge ring, which stopped walls from reaching the edge. That was the opposite of the owner's rule, and this text replaces it.

The owner then wrote: "a tower aghainst the edge of the map counts as that off screen hex being missing so that they can be undermined along the edge of the map". §6.5 gives every structure a support zone: its footprint and the ring of cells around it. A structure stands while at least one column of that zone is solid from the bottom of its roof down to level −7. Reading: for a tower, gate or wall cell on or next to the edge ring, every cell of its support zone that lies outside the map counts as a broken column. An attacker therefore undermines it by breaking only the columns of its support zone that lie inside the map.

Reason for the edge rule, in the owner's words: a building on an outermost cell could never be undermined. Undermining digs out the support under a footprint, and workers reach a footprint cell only from a neighbouring cell. On an outermost cell, some of those neighbouring cells lie outside the map.

## Proposed GDD wording (for the owner's approval in task `HX-31`)

Added to §3.3, after "Towers and walls are exempt.":

> **Distance from the map edge.** No building may stand on a cell of the outermost ring of the map, the cells with fewer than 6 neighbouring cells inside the map. Walls, and the towers and gates that are their nodes (§5.1), are exempt and can be built up to the edge. Consequence: every other building can be undermined, because workers can reach every cell of its footprint from the cells around it. A ring of walls can close against the map edge.

Added to §6.5, after the paragraph "Support column":

> **Support at the map edge.** A cell of a support zone that lies outside the map counts as a broken column. Consequence: a tower, gate or wall at the edge is undermined by breaking the columns of its support zone that lie inside the map.

## Effect on the specification

After approval, the rule-file task that writes building placement adds this condition to the test of a footprint. No rule file states building placement yet (`spec/index.md` lists none), so no existing rule changes.
