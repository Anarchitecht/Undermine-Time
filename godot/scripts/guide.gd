# Says what to do next, from what the player already owns. Each step is a text and a test; the
# first step whose test fails is shown.
extends RefCounted

const FILE := "user://guide.cfg"
const R := preload("res://scripts/rules.gd")


static func _done(g: Node, kind: int) -> int:
	var n := 0
	for b: int in g.blds:
		var v: PackedInt32Array = g.blds[b].v
		if v[0] == kind and v[1] == g.player and v[8] == 1:
			n += 1
	return n


# A site of this kind stands and is not finished.
static func _site(g: Node, kind: int) -> bool:
	return g.blds.values().any(func(b: Dictionary) -> bool: return b.v[0] == kind and b.v[1] == g.player and b.v[8] == 0)


static func _people(g: Node, kind: int, size := 1) -> int:
	var n := 0
	for u: int in g.units:
		var v: PackedInt32Array = g.units[u].v
		if v[0] == g.player and v[1] == kind and (kind != 1 or v[2] + v[3] + v[4] >= size):
			n += 1
	return n


# The text of the next step, or "" when every step is done.
static func next(g: Node, designs: int) -> String:
	if g.me.size() < 30 or g.me[17] == 0:
		return ""
	if g.me[16] == 0:
		return "Look for trees, berries (red), stone (grey) and ore (brown) close together, and land there. The minimap shows them. Your first city stands where you land."
	for k: int in [R.K.CENTER, R.K.COMBINING, R.K.GRANARY, R.K.TOWER, R.K.TIME_TOWER]:
		if _done(g, k) == 0 and _site(g, k):
			return "Your workers go to the site of the %s and build it. A click on the site shows what is missing." % g.kinds[k][0].to_lower()
	if _done(g, R.K.CENTER) == 0:
		return "Place a city center near trees, berries and stone: button City Center at the lower right, then click the ground."
	# me[10] people of me[11] that the structures can house.
	if g.me[10] >= g.me[11] and g.has(R.T.TOWER) and not _site(g, R.K.TOWER):
		return "Every place for people is taken (People, at the top). Build a tower: it houses more."
	if _people(g, 0) < 8 and _done(g, R.K.COMBINING) == 0:
		return "Click the city center and order workers until you have 8. They look for work by themselves."
	if not g.has(R.T.COMBINING):
		return "Open Research (N) and start Combining center. Every other structure depends on it."
	if _done(g, R.K.COMBINING) == 0:
		return "Build the combining center. It needs level, free ground for six barracks around it: choose a place where nothing shows red."
	if not g.has(R.T.STANDARD):
		return "Research Granary and Standard farming. Berries run out; farms do not."
	if _done(g, R.K.GRANARY) == 0:
		return "Build a granary on flat ground: farms grow around it."
	if not g.own.values().any(func(o: PackedInt32Array) -> bool: return o.size() > 15 and o[15] > 0):
		return "Click the granary and press Farm +7 cells 3 times. One worker farms 7 cells."
	if not g.has(R.T.TOWER) or not g.has(R.T.QUARRY):
		return "Research Quarry and Tower."
	if _done(g, R.K.TOWER) == 0:
		return "Build a tower. It houses people, and soldiers on top shoot far."
	if not g.table(R.It.JOB).is_empty():
		g.set_meta("dug", true)
	# The step goes after 2 minutes too: nobody has to dig.
	if not g.has_meta("dig_at"):
		g.set_meta("dig_at", g.status[6])
	if not g.has_meta("dug") and g.status[6] < g.get_meta("dig_at") + 120:
		return "Dig: press Tunnel (J), click a start on the grass, press 3 for the depth, click further points, then Enter. The keys 1 to 7 show the earth at each level, 0 the surface. Tunnels lead under walls and to ore."
	if _done(g, R.K.MELEE) + _done(g, R.K.MAGIC) + _done(g, R.K.RANGED) < 3:
		return "Research the three barracks and build each on a marked space beside the combining center. Tubes join them by themselves."
	if _people(g, 1, 3) == 0:
		return "Order soldiers in the barracks, then click the combining center and combine them into a larger unit."
	if _done(g, R.K.TIME_TOWER) == 0:
		return "Bring time crystals (they shine in three colours that change slowly) home, then research and build a time tower. It lets you turn the match back."
	if g.me[12] == 0 and g.table(R.It.CHARGE).is_empty():
		if not g.blds.values().any(func(b: Dictionary) -> bool: return b.v[0] == R.K.COMBINING and b.v[1] == g.player and b.v[15] == 1):
			return "Click the combining center and press Add university. It trains spies."
		return "Click the combining center and train a spy."
	if designs == 0:
		return "Open Charges (I), draw the shape of a charge level by level, and save it under a name."
	var brutes := 0
	for u: int in g.units:
		var v: PackedInt32Array = g.units[u].v
		if v[0] == g.player and v[1] == 1 and mini(v[2], mini(v[3], v[4])) > 0:
			brutes += 1
	if brutes < 6:
		return "Combine 6 siege brutes before you attack: 1 or 2 soldiers of each of the three kinds in one unit. They break structures 4 times as fast, and fire from towers hardly hurts them. You have %d." % brutes
	if not g.blds.values().any(func(b: Dictionary) -> bool: return b.v[1] != g.player and b.v[1] < 8):
		return "Find the enemy: send one soldier to the dark parts of the small map. A click with the right button there gives the order."
	return "Send the spy to place a charge under an enemy tower, then select the army, press Attack-move and click in the enemy city. A player who has neither a city center nor a time tower for 5 minutes loses."


static func wanted() -> bool:
	var c := ConfigFile.new()
	return c.load(FILE) != OK or c.get_value("guide", "on", true)


static func want(on: bool) -> void:
	var c := ConfigFile.new()
	c.set_value("guide", "on", on)
	c.save(FILE)
