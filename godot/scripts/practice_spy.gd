# Lesson 6: a spy, a charge that the player draws in three dimensions, and a wall that falls.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const Designs := preload("res://scripts/designs.gd")
const ID := "spy"
const NAME := "Spies and charges"
const ABOUT := "Train a spy, draw a charge in three dimensions, and blow up a wall."
const MINUTES := 5
const GOAL := "The wall is broken. Your design stays in the list for every later match, and a design may have any shape: a shaft, stairs, a hollow under a tower."
const START_LANDED := true
const X := 4


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	var out := [[p.LAND, 0, c.call(-9, 4), 4], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 26, 8], [p.STOCK, 0, 300, 100, 100, 0, 20],
		[p.BUILD, 0, R.K.CENTER, c.call(-12, 0), 0, 1, 0], [p.BUILD, 0, R.K.UNIVERSITY, c.call(-6, -4), 0, 1, 0],
		[p.TECH, 0, R.T.COMBINING, R.T.SHAPED], [p.UNIT, 0, 1, c.call(-1, 2), 0, 0, 1, -1]]
	for y in range(-3, 4):
		out.append([p.BUILD, 1, R.K.WALL, c.call(X, y), 0, 3, 1])
	return out + r.rocks(X, -3, 3)


static func view(r: Node) -> int:
	return r.cell(-2, 0)


static func _levels(d: Node) -> int:
	var seen := {}
	for q: Vector3i in d.prisms:
		seen[q.z] = true
	return seen.size()


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var h: Node = r.hud
	var hall := func() -> int: return r.built(R.K.COMBINING)[0]
	var open := func() -> bool: return h.window_name == "designer" and is_instance_valid(h.designer)
	var wall := func() -> int: return r.structure_on(r.cell(X, 0))
	var walls := func() -> Array: return g.blds.keys().filter(func(b: int) -> bool: return g.blds[b].v[0] == R.K.WALL)
	# One piece is enough: a piece in a new hole stays on the map until somebody looks into the hole.
	var broken := func() -> bool: return r.memory.get("walls", []).any(func(b: int) -> bool: return not g.blds.has(b))
	var spy_text := func() -> String:
		var o: PackedInt32Array = g.own[hall.call()]
		return "The spy is being trained: %d %%." % o[36] if o[31] > 0 else ("The spy is ready." if not r.people(2).is_empty() else "")
	var closed := func(k: int) -> Callable: return func() -> int: return k if not open.call() else -1
	var saved := func() -> bool:
		var d := Designs.find(Designs.last)
		return open.call() and Designs.mine.has(d) and d.prisms.size() == h.designer.prisms.size() and _levels(h.designer) > 2
	return [
		{text = "The enemy's wall bars your way, and a spy will open it. Click the combining center: the university on top of it trains spies.",
			spot = func() -> int: return r.cell(-6, -4),
			done = func() -> bool: return g.chosen == hall.call()},
		{text = "Press Spy. It costs 100 food, and training takes 40 seconds.", buttons = ["Spy\n"],
			spot = func() -> int: return r.cell(-6, -4) if g.chosen != hall.call() else -1,
			done = func() -> bool: return g.own[hall.call()][31] > 0 or not r.people(2).is_empty()},
		{text = "Meanwhile you draw the charge. Press Charges (%s) at the top." % r.key_name(KEY_I), buttons = ["Charges ("],
			hint = spy_text, done = open},
		{text = "Press New for an empty drawing.", buttons = ["New"], back = closed.call(2),
			done = func() -> bool: return open.call() and h.designer.prisms.is_empty()},
		{text = "The large board is one level of the ground, seen from above. Hold the left mouse button and draw at least 7 cells around its middle. The right button removes cells.",
			back = closed.call(2), count = func() -> int: return h.designer.prisms.size() if open.call() else 0,
			hint = func() -> String: return "%d cells so far." % h.designer.prisms.size() if open.call() and not h.designer.prisms.is_empty() else "",
			help = "The box \"Brush\" at the right draws 7 or 19 cells at once.",
			done = func() -> bool: return open.call() and h.designer.prisms.size() > 6},
		{text = "Now the third dimension. Press \"Copy to the level below\" twice, so that the charge is 3 levels deep. The wheel goes from level to level.",
			buttons = ["Copy to the level below"], back = closed.call(2),
			count = func() -> int: return _levels(h.designer) if open.call() else 0,
			hint = func() -> String: return "%d of 3 levels." % _levels(h.designer) if open.call() else "",
			done = func() -> bool: return open.call() and _levels(h.designer) > 2},
		{text = "Click the box under the list, write a name, and press Save.", buttons = ["Save"], back = closed.call(2),
			hint = func() -> String: return "Write a name first, for example Wall breaker." if open.call() and h.designer.name_box.text == "" else "",
			done = saved},
		{text = "Saved. Close the window and wait until the spy is ready.", buttons = ["Close"], hint = spy_text,
			count = func() -> int: return g.own[hall.call()][36] if g.own[hall.call()][31] > 0 else 0,
			spot = func() -> int: return r.cell(-6, -4) if not open.call() else -1,
			back = func() -> int: return 0 if g.own[hall.call()][31] == 0 and r.people(2).is_empty() else -1,
			done = func() -> bool: return not open.call() and not r.people(2).is_empty()},
		{text = "Click your spy. Your enemies take it for one of their own workers.",
			spot = func() -> Vector3: return g.units[r.people(2)[0]].node.position if not r.people(2).is_empty() else Vector3.INF,
			done = func() -> bool: return not r.selected(2).is_empty()},
		{text = "Press the button with the name of your design. \"Charge …\" would open the drawing again.",
			buttons = [Designs.last + "\n", "Place on the map", "Charge …"],
			back = func() -> int: return 8 if r.selected(2).is_empty() and not open.call() else -1,
			hint = func() -> String: return "Press \"Place on the map\"." if open.call() else "",
			start = func() -> void: r.steps[r.at].buttons[0] = Designs.last + "\n",
			done = func() -> bool: return r.tool() == "charge"},
		{text = "The shape would explode in the ground, below the wall. Lift it into the wall: turn the mouse wheel up by 2 steps, or press Up twice.",
			buttons = ["Up"], spot = func() -> int: return r.cell(X, 0),
			back = func() -> int: return 8 if r.tool() != "charge" else -1,
			hint = func() -> String: return "It is %d level%s higher now." % [g.tool.get("up", 0), "" if g.tool.get("up", 0) == 1 else "s"] if g.tool.get("up", 0) != 0 else "",
			done = func() -> bool: return r.tool() == "charge" and g.tool.up in [2, 3]},
		{text = "Click the foot of the wall at the arrow. Red marks what will explode: it must cover the wall.",
			spot = func() -> int: return r.cell(X, 0),
			back = func() -> int: return 8 if r.tool() != "charge" and g.table(R.It.CHARGE).is_empty() and wall.call() != 0 else -1,
			done = func() -> bool: return not g.table(R.It.CHARGE).is_empty()},
		{text = "The spy walks there, sets the charge, and runs. The charge explodes when it is far enough away.",
			spot = func() -> int: return r.cell(X, 0), count = func() -> int: return g.tick / 200,
			back = func() -> int: return 8 if g.table(R.It.CHARGE).is_empty() and not broken.call() and not r.people(2).is_empty() and g.tick > r.memory.set + 100 else -1,
			start = func() -> void:
				r.memory.set = g.tick
				r.memory.walls = walls.call(),
			lost = func() -> String: return "Your spy is gone, and the wall still stands." if r.people(2).is_empty() and g.table(R.It.CHARGE).is_empty() and not broken.call() else "",
			done = broken},
	]
