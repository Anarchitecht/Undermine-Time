# Six barracks around a combining center, one computer player

On 2026-12-26 the owner wrote:

- "When the combining center is built it has to have a footprint available to fit all 6 buildings that connect to it and it needs to have the first set be triangular pattern layout like one building on north face of hexagon one on the south west one on the south east, then when the tech to attach more is researched do the other three slots open up."
- "And we don't need any difficulty levels except the hardest computer player but not from you giving them advantages or handicaps , just from pure good programming"

## Effect

1. **Room for six.** A combining center on the surface is built only where its six barracks and their six tubes fit: ground that the player has seen, dry, without structures, not the edge of the map, not in the zone of another player who is no ally, and not on a space of another center. Each space is flat and at most 1 level higher or lower than the center. From then on nothing else can be built on the spaces. This replaces the rule of 2026-12-25 that one space was enough.
2. **Triangle.** The barracks stand before the faces of the hexagon. The first three form a triangle, one of each type: magic to the north, melee to the south east, ranged to the south west. The other three stand opposite the barracks of the same type: magic south, melee north west, ranged north east.
3. **Research.** The other three open with a new research item, "Three more barracks": 80 food, 100 timber, 60 stone, 30 s, needed before: the combining center. It opens them at every center of the player. This adds an item to the tech tree of §11.3.
4. **One computer player.** Medium is gone, so there is no choice of strength in the menu, in the waiting page or in a match. This replaces point 6 of `2026-12-25-ground-spaces-strength.md` and the difficulty levels of task `AL1-10`.
5. **Neither advantage nor handicap.** The computer has the goods, costs, speeds and commands of a person, and decides from what its player has seen. A review of its program on 2026-12-26 found places where it read the true map instead: buried ore, zones and buildings out of sight, ground that nobody had seen during the first landing, and orders of enemy units. All of them now read the player's memory. The test `a_computer_player_knows_only_what_its_player_sees` removes everything hidden from the world and requires the same commands. The review also found limits that made the weaker strength play worse; they went with it.

The details that the session chose stand in `docs/review-later.md`.
