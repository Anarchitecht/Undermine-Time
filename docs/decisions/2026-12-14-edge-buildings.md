# No building except walls on the outermost cells of the map

On 2026-12-14 the owner wrote: "buildings except walls must stay at least 1 hex away from the edge or else those buildings could never be undermined".

## Reading

The outermost cells of the map are the cells that have fewer than 6 neighbouring cells inside the map. No cell of the footprint of a building may be one of these cells, so at least one cell of open map lies between every building and the edge. Walls are exempt. Towers and gates are not: §5.1 states that a wall is a straight segment between two nodes, and that a node is a tower or a gate (§5.5). So towers and gates are buildings of their own. Consequence: every wall ends at two nodes that stand at least one cell from the edge. A wall can run along the edge one cell in, and a ring of walls cannot close against the edge itself.

Reason, in the owner's words: a building on an outermost cell could never be undermined. Undermining digs out the support under a footprint, and workers reach a footprint cell only from a neighbouring cell. On an outermost cell, some of those neighbouring cells lie outside the map.

## Proposed GDD wording (for the owner's approval in task `HX-31`)

Added to §3.3, after "Towers and walls are exempt.":

> **Distance from the map edge.** No building except a wall may stand on a cell of the outermost ring of the map, the cells with fewer than 6 neighbouring cells inside the map. Consequence: every building can be undermined, because workers can reach every cell of its footprint from the cells around it.

## Effect on the specification

After approval, the rule-file task that writes building placement adds this condition to the test of a footprint. No rule file states building placement yet (`spec/index.md` lists none), so no existing rule changes.
