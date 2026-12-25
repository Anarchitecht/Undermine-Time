# Lesson 2: orders to workers, food, timber, and houses for more people.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "work"
const NAME := "Workers, food and houses"
const ABOUT := "Send workers to food and timber, make room for more people, and start a farm."
const MINUTES := 5
const GOAL := "Berries and trees feed the start, towers house your people, and a farm feeds them for good. Workers without an order find work by themselves; the window Workers (O) sets what they do first."
const START_LANDED := true


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	return [[p.LAND, 0, c.call(0, 3), 7], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 20, 8], [p.STOCK, 0, 80, 120, 160, 0, 0],
		[p.BUILD, 0, R.K.CENTER, c.call(0, 0), 0, 1, 0], [p.UNIT, 0, 1, c.call(-4, 6), 2, 2, 2, -1], [p.UNIT, 0, 2, c.call(0, -4), 0, 0, 0, -1],
		[p.PUT, c.call(-6, -3), 1, 1, 150], [p.PUT, c.call(6, -3), 2, 0, 50000], [p.PUT, c.call(9, 3), 1, 2, 2],
		[p.TECH, 0, R.T.COMBINING, R.T.TOWER, R.T.GRANARY, R.T.STANDARD]]


static func view(r: Node) -> int:
	return r.cell(0, 0)


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var center := func() -> int: return r.built(R.K.CENTER)[0]
	var granary := func() -> int: return r.built(R.K.GRANARY)[0] if not r.built(R.K.GRANARY).is_empty() else 0
	var out := [
		{text = "Your workers stand beside the city center. Click one of them.",
			start = func() -> void: g.act(R.Op.OFF, [124]),
			spot = func() -> Vector3:
				var w: Array = r.people(0)
				return g.units[w[0]].node.position if not w.is_empty() else Vector3.INF,
			hint = func() -> String: return "This is a unit of soldiers. Workers are smaller and grey." if not r.selected(1).is_empty() else "",
			done = func() -> bool: return not r.selected(0).is_empty()},
		{text = "Right-click the berries. The worker gathers them and carries the food home, again and again.",
			spot = func() -> int: return r.cell(-6, -3),
			hint = func() -> String: return "Select a worker first, with a left click." if r.selected(0).is_empty() else "",
			done = func() -> bool: return r.busy(0, [20]) > 0},
		{text = "Now several at once: hold the left mouse button and drag a box around at least three other workers.",
			spot = func() -> int: return r.cell(0, 3),
			help = "Start on empty ground at the upper left of the workers and let go at their lower right.",
			done = func() -> bool: return r.selected(0).size() > 2},
		{text = "Right-click the trees. Timber builds almost everything.",
			spot = func() -> int: return r.cell(6, -3),
			hint = func() -> String: return "Drag a box around some workers first." if r.selected(0).is_empty() else "",
			done = func() -> bool: return r.busy(0, [21]) > 1},
		{text = "More hands: click the city center, then press Worker twice.",
			spot = func() -> int: return r.cell(0, 0) if g.chosen != center.call() else -1, buttons = ["Worker\n"],
			count = func() -> int: return g.own[center.call()][31],
			hint = func() -> String: return "One is ordered. Press Worker once more." if r.people(0).size() == 7 and g.own[center.call()][31] == 1 else "",
			done = func() -> bool: return g.own[center.call()][31] > 1 or r.people(0).size() > 8 or g.own[center.call()][31] == 1 and r.people(0).size() > 7},
	]
	out += r.place(R.K.TOWER, "Tower", r.cell(-1, -8), "Look at \"People\" at the top: there is no room for the second worker. Towers house people. Press Tower.",
		"Click the ground at the arrow. The wheel changes the height; a higher tower has more room and costs more.")
	out += [r.wait_for(R.K.TOWER, "Your workers build the tower. It takes stone and timber from your store.")]
	out[-1].start = func() -> void: g.act(R.Op.OFF, [0])
	out += r.place(R.K.GRANARY, "Granary", r.cell(-8, 4), "There is room again. But berries run out, and farms do not. Press Granary.")
	out += [r.wait_for(R.K.GRANARY, "Farms grow around a granary, so it needs open ground."),
		{text = "Click the granary, then press \"Farm +7 cells\". One worker farms 7 cells.",
			spot = func() -> int: return r.cell(-8, 4) if g.chosen != granary.call() else -1, buttons = ["Farm +7"],
			done = func() -> bool: return granary.call() != 0 and g.own.has(granary.call()) and g.own[granary.call()][15] >= 7},
		{text = "Select a worker and right-click the granary, so that it farms there.",
			spot = func() -> int: return r.cell(-8, 4), count = func() -> int: return r.selected(0).size(),
			help = "Workers who have nothing to do take up a farm by themselves too. The button \"Idle\" at the lower left finds them.",
			done = func() -> bool: return r.busy(0, [25]) > 0}]
	return out
