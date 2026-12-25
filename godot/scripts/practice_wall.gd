# Lesson 4: walls with towers and a gate, soldiers in a tower, and a small raid.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "wall"
const NAME := "Walls and towers"
const ABOUT := "Close a valley with a wall, a gate and towers, and hold it against a raid."
const MINUTES := 6
const GOAL := "The raid is beaten. Walls stop an army, a gate lets your own people through, and soldiers in towers shoot further than soldiers on the ground."
const START_LANDED := true
const X := 10
const UP := -4
const DOWN := 4


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	var out := [[p.LAND, 0, c.call(3, 2), 8], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 26, 8], [p.STOCK, 0, 200, 900, 1000, 300, 0],
		[p.BUILD, 0, R.K.CENTER, c.call(-2, 0), 0, 1, 0], [p.TECH, 0, R.T.COMBINING, R.T.TOWER, R.T.WALL, R.T.GATE]]
	for y in 3:
		out.append([p.UNIT, 0, 1, c.call(6, -1 + y), 0, 0, 1, -1])
	return out + r.rocks(X, UP, DOWN + 1)


static func view(r: Node) -> int:
	return r.cell(6, 0)


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var forts := func(done: bool) -> int: return r.built(R.K.WALL, done).size() + r.built(R.K.GATE, done).size() + r.built(R.K.TOWER, done).size()
	var points := func() -> Array: return g.tool.get("points", []) if r.tool() == "wall" else []
	# A corner of the line: the one before it must stand, and this one is clicked at the arrow.
	var corner := func(n: int, y: int, kind: int, say: String) -> Dictionary:
		return {text = say, spot = func() -> int: return r.cell(X, y),
			back = func() -> int: return 0 if r.tool() != "wall" else (r.at - 1 if points.call().size() < n else -1),
			count = func() -> int: return points.call().size(),
			hint = func() -> String:
				if points.call().size() <= n:
					return ""
				if points.call()[n][0] != r.cell(X, y):
					return "That was beside the arrow. %s takes the last point back." % r.key_name(KEY_BACKSPACE)
				return "This is a tower. Press %s, then hold %s while you click." % [r.key_name(KEY_BACKSPACE), r.key_name(KEY_G)],
			done = func() -> bool: return points.call().size() == n + 1 and points.call()[n][0] == r.cell(X, y) and points.call()[n][1] == kind}
	var gate := func() -> int: return r.built(R.K.GATE)[0] if not r.built(R.K.GATE).is_empty() else 0
	var inside := func() -> int:
		var n := 0
		for b: int in r.built(R.K.TOWER):
			n += g.hud._inside(b).size()
		return n
	return [
		{text = "Rocks close your valley, except for one gap. A raid will come through it. Press Walls.",
			buttons = ["Walls\n", "Build …"], spot = func() -> int: return r.cell(X, 0),
			hint = func() -> String: return "Press %s first: the buttons for building show when nothing is selected." % r.key_name(KEY_ESCAPE) if g.chosen != 0 else "",
			done = func() -> bool: return r.tool() == "wall"},
		corner.call(0, UP, 1, "Click the ground at the arrow, beside the rocks. A tower will stand at each point that you click."),
		corner.call(1, 0, 2, "Now hold the key %s and click at the arrow: this point becomes a gate." % r.key_name(KEY_G)),
		corner.call(2, DOWN, 1, "Let go of %s and click at the last arrow, for the second tower." % r.key_name(KEY_G)),
		{text = "The wall stands between the points. The wheel would change its height. Press %s to give the order." % r.key_name(KEY_ENTER),
			buttons = ["Finish\n"], back = func() -> int: return 0 if r.tool() != "wall" and forts.call(false) == 0 else -1,
			done = func() -> bool: return forts.call(false) > 0},
		{text = "Your workers build the wall. The gate opens by itself for your people, and closes behind them.",
			count = func() -> int: return forts.call(true),
			hint = func() -> String: return "%d of %d parts stand." % [forts.call(true), forts.call(false)],
			help = "Drag a box around your workers and right-click a part that is not finished.",
			spot = func() -> Vector3:
				for k: int in [R.K.TOWER, R.K.GATE, R.K.WALL]:
					for b: int in r.built(k, false):
						if g.blds[b].v[8] == 0:
							return g.blds[b].node.position
				return Vector3.INF,
			done = func() -> bool: return forts.call(false) > 0 and forts.call(true) == forts.call(false)},
		{text = "Drag a box around your three soldiers and right-click the tower at the arrow. They go inside and shoot from the top.",
			spot = func() -> int: return r.cell(X, UP), count = func() -> int: return r.selected(1).size() + 10 * inside.call(),
			hint = func() -> String: return "%d inside." % inside.call() if inside.call() > 0 else "",
			done = func() -> bool: return inside.call() > 0 and r.busy(1, [7]) == 0},
		{text = "Click the gate and press Closed, so that nobody slips through.",
			spot = func() -> int: return r.cell(X, 0) if g.chosen != gate.call() else -1, buttons = ["Closed"],
			done = func() -> bool: return gate.call() != 0 and g.own.has(gate.call()) and g.own[gate.call()][5] == 0},
		{text = "Here they come, from the right. Your tower shoots by itself; watch the wall.",
			start = func() -> void:
				for i in 3:
					r.add([r.Part.UNIT, 1, 1, r.cell(X + 13 + i % 2, -2 + 2 * i), 1, 0, 0, r.cell(3, 0)])
				r.memory.seen = false
				r.memory.quiet = g.tick + 200,
			spot = func() -> int: return r.cell(X, 0),
			count = func() -> int: return g.tick / 100,
			hint = func() -> String:
				if not r.enemies().is_empty():
					r.memory.seen = true
					r.memory.quiet = g.tick
				return "%d enemies are in sight." % r.enemies().size() if not r.enemies().is_empty() else "",
			lost = func() -> String: return "The raid destroyed your city center. Put the soldiers into the tower before it comes." if r.built(R.K.CENTER).is_empty() else "",
			done = func() -> bool: return r.memory.seen and g.tick > r.memory.quiet + 160},
	]
