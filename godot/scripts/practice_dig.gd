# Lesson 5: views of the levels, and a tunnel under a wall.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "dig"
const NAME := "Digging and tunnels"
const ABOUT := "See the ground level by level, and dig a tunnel under an enemy wall."
const MINUTES := 5
const GOAL := "Your workers walk under the wall as if it were not there. A wall that reaches deep into the ground stops such tunnels, so build your own walls deep where it matters."
const START_LANDED := true
const X := 4
const GOODS := 19


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	var out := [[p.LAND, 0, c.call(-9, 3), 8], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 26, 8], [p.STOCK, 0, 100, 200, 100, 0, 0],
		[p.BUILD, 0, R.K.CENTER, c.call(-13, 0), 0, 1, 0], [p.PUT, c.call(GOODS, 0), 1, 4, 2], [p.UNIT, 0, 2, c.call(14, 3), 0, 0, 0, -1], [p.UNIT, 0, 1, c.call(-1, 3), 0, 0, 1, -1]]
	for y in range(-3, 4):
		out.append([p.BUILD, 1, R.K.WALL, c.call(X, y), 0, 3, 1])
	return out + r.rocks(X, -3, 3)


static func view(r: Node) -> int:
	return r.cell(2, 0)


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var points := func() -> Array: return g.tool.get("points", []) if r.tool() == "tunnel" else []
	var jobs := func() -> int: return g.table(R.It.JOB).size()
	var left := func() -> int:
		var n := 0
		for j: int in g.table(R.It.JOB):
			var v: PackedInt32Array = g.table(R.It.JOB)[j]
			for i in range(5, v.size(), 2):
				for l in 15:
					n += v[i] >> l & 1
		return n
	var three := r.key_name(KEY_3) as String
	var zero := r.key_name(KEY_0) as String
	var back := r.key_name(KEY_BACKSPACE) as String
	# A point of the tunnel: where it must be, and at which floor.
	var point := func(n: int, x: int, floor_: Array, level: int, say: String) -> Dictionary:
		return {text = say, spot = func() -> int: return r.cell(x, 0),
			back = func() -> int: return 3 if r.tool() != "tunnel" and jobs.call() == 0 else -1,
			count = func() -> Array: return [points.call().size(), g.level()],
			hint = func() -> String:
				if points.call().size() > n:
					return "This point is not at the arrow. Press %s to take it back." % back if points.call()[n][0] != r.cell(x, 0) else "This point lies at the wrong level. Press %s to take it back." % back
				if g.level() != level:
					return "Press %s first." % (three if level == -3 else zero)
				return "",
			done = func() -> bool: return points.call().size() == n + 1 and points.call()[n][0] == r.cell(x, 0) and floor_.has(points.call()[n][1]) or jobs.call() > 0}
	# A place where the crystals lie open; workers may have put soil on some of them.
	var goods := func() -> int:
		for c: int in g.bridge.disc(r.cell(GOODS, 0), 1):
			var v: PackedInt32Array = g.bridge.cell(c)
			if v[1] > 0 and v[10 + v[1]] == 4:
				return c
		return r.cell(GOODS, 0)
	var worker := func() -> Vector3:
		for u: int in r.people(0):
			if g.units[u].v[12] & R.HIDDEN == 0 and g.units[u].v[7] > 6:
				return g.units[u].node.position
		return Vector3.INF
	return [
		{text = "An enemy wall stands between you and the time crystals that your scout has found. You will go under it. Press %s: the ground is cut at level -3." % three,
			start = func() -> void: g.act(R.Op.OFF, [125]),
			hint = func() -> String: return "This is level %+d. Press %s for level -3." % [g.level(), three] if g.level() != 99 and g.level() != -3 else "",
			spot = goods,
			done = func() -> bool: return g.level() == -3},
		{text = "Everything above is hidden. The ground here is black with a faint grid, because nobody has looked into it yet; the red lines show where structures stand above. Tunnels show in this view. Press %s to see the surface again." % zero,
			done = func() -> bool: return g.level() == 99},
		{text = "Now plan the tunnel. Press Tunnel.", buttons = ["Tunnel\n", "Build …"],
			hint = func() -> String: return "Press %s first: the buttons for digging show when nothing is selected." % r.key_name(KEY_ESCAPE) if g.chosen != 0 else "",
			done = func() -> bool: return r.tool() == "tunnel"},
		point.call(0, -4, [8], 99, "Click the ground at the arrow, before the wall. The tunnel starts there."),
		{text = "The next point lies deep, so choose the level first: press %s." % three,
			back = func() -> int: return 2 if r.tool() != "tunnel" else -1,
			done = func() -> bool: return g.level() == -3},
		point.call(1, 1, [4], -3, "Click at the arrow. The tunnel leads down to this point. It may fall or climb by 1 level in each cell."),
		{text = "The wall reaches 1 level into the ground, so the tunnel passes below it. The end lies at the surface: press %s." % zero,
			back = func() -> int: return 2 if r.tool() != "tunnel" else -1,
			done = func() -> bool: return g.level() == 99},
		point.call(2, 10, [6, 7, 8], 99, "Click at the arrow, behind the wall. There the tunnel comes up."),
		{text = "The whole tunnel shows in yellow. Press %s to give the order." % r.key_name(KEY_ENTER), buttons = ["Finish\n"],
			back = func() -> int: return 2 if r.tool() != "tunnel" and jobs.call() == 0 else -1,
			done = func() -> bool: return jobs.call() > 0},
		{text = "Your workers dig. They carry the soil out and pile it up beside the entrance. Press %s to watch them under the ground, and %s to come back." % [three, zero],
			count = left, hint = func() -> String: return "%d prisms of soil are left." % left.call(),
			help = "Drag a box around the workers and right-click the yellow cells.",
			done = func() -> bool: return jobs.call() == 0},
		{text = "The tunnel is open. At the surface, drag a box around some workers and right-click the time crystals, to the right behind the wall.",
			spot = func() -> Vector3: return g.place(goods.call(), 8) if not r.selected(0).is_empty() else worker.call(),
			hint = func() -> String: return "Press %s to see the surface." % zero if g.level() != 99 else ("The arrow shows the crystals now. Right-click them." if not r.selected(0).is_empty() else ""),
			count = func() -> int: return r.selected(0).size(),
			done = func() -> bool: return r.busy(0, [24]) > 0},
		{text = "They walk under the wall, mine the crystals, and carry them home the same way.",
			count = func() -> int: return g.tick / 200, spot = goods,
			back = func() -> int: return r.at - 1 if r.busy(0, [24]) == 0 and g.me[4] == 0 else -1,
			done = func() -> bool: return g.me[4] > 0},
	]
