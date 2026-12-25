# Lesson 8: a pump, a channel, and a flood.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "water"
const NAME := "Water"
const ABOUT := "Pump a pit dry, dig a channel, and flood the enemy's granary."
const MINUTES := 5
const GOAL := "Water runs to the lowest place it can reach. A building under water is damaged and stops working, so look at what lies lower than a lake: theirs and yours."
const START_LANDED := true
const LAKE := [-14, 6]
const LOW := [6, 6]
const PIT := [-9, -7]
const PUMP := [-9, -4]
const OUT := [-10, -1]


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	# The pit has steep sides of rock, so that its water sinks evenly wherever the pump draws it.
	var bed: Array = Array(r.game.bridge.disc(c.call(PIT[0], PIT[1]), 1))
	var rim: Array = Array(r.game.bridge.disc(c.call(PIT[0], PIT[1]), 2)).filter(func(q: int) -> bool: return not bed.has(q))
	return [[p.LAND, 0, c.call(0, -3), 8], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 26, 7],
		[p.GROUND, c.call(LAKE[0], LAKE[1]), 6, 3], [p.GROUND, c.call(LOW[0], LOW[1]), 2, 4], [p.GROUND, c.call(PIT[0], PIT[1]), 1, 5],
		[p.WATER, c.call(LAKE[0], LAKE[1]), 9, 3, 6], [p.WATER, c.call(PIT[0], PIT[1]), 1, 5, 6], [p.PUT, c.call(PIT[0], PIT[1]), 1, 4, 1],
		[p.STOCK, 0, 100, 200, 100, 50, 30], [p.BUILD, 0, R.K.CENTER, c.call(0, -8), 0, 1, 0],
		[p.BUILD, 1, R.K.GRANARY, c.call(LOW[0], LOW[1]), 0, 1, 0], [p.UNIT, 0, 2, c.call(6, 1), 0, 0, 0, -1], [p.UNIT, 0, 2, c.call(-7, 2), 0, 0, 0, -1],
		[p.TECH, 0, R.T.COMBINING, R.T.PUMP]] + rim.map(func(q: int) -> Array: return [p.ROCK, q, 7])


static func view(r: Node) -> int:
	return r.cell(-6, -3)


static func _wet(r: Node) -> int:
	var n := 0
	for c: int in r.game.bridge.disc(r.cell(PIT[0], PIT[1]), 1):
		var w: int = r.game.bridge.cell(c)[2]
		while w:
			n += w & 1
			w >>= 1
	return n


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var pump := func() -> int: return r.built(R.K.PUMP)[0] if not r.built(R.K.PUMP).is_empty() else 0
	var set_ := func() -> bool: return g.own.has(pump.call()) and g.own[pump.call()][19] != g.own[pump.call()][20]
	var wet_from := func() -> bool: return Array(g.bridge.disc(r.cell(PIT[0], PIT[1]), 1)).has(g.own[pump.call()][19])
	var pit: int = r.cell(PIT[0], PIT[1])
	var low: int = r.cell(LOW[0], LOW[1])
	var a: int = r.cell(LOW[0] - 11, LOW[1])
	var b: int = r.cell(LOW[0] - 4, LOW[1])
	var jobs := func() -> int: return g.table(R.It.JOB).size()
	var open := func() -> bool: return Array(g.bridge.line(a, b)).all(func(c: int) -> bool: return g.bridge.cell(c)[1] < 6)
	var harmed := func() -> bool:
		var f: int = g.bridge.on(low)
		return f == 0 or (g.blds.has(f) and g.blds[f].v[6] < g.blds[f].v[7])
	var covers := func() -> bool:
		if r.tool() != "dig" or g.tool.points.size() < 2:
			return false
		var v: Dictionary = g.volume()
		return Array(g.bridge.line(a, b)).all(func(c: int) -> bool: return v.get(c, 0) >> 5 & 1 or g.bridge.cell(c)[1] < 6)
	var out: Array = r.place(R.K.PUMP, "Pump", r.cell(PUMP[0], PUMP[1]), "Water has filled the pit where your time crystals lie. A pump lifts it out. Press Pump.",
		"Click the ground at the arrow, between the pit and the lake. A pump reaches 4 cells.")
	out[0].start = func() -> void: g.act(R.Op.OFF, [124])
	out += [r.wait_for(R.K.PUMP, "Your workers build the pump."),
		{text = "Click the pump and press \"Pump from …\".", buttons = ["Pump from"],
			spot = func() -> int: return r.cell(PUMP[0], PUMP[1]) if g.chosen != pump.call() else -1,
			hint = func() -> String: return "The pump draws from a place without water now. Choose the water in the pit." if set_.call() and r.tool() == "" and not wet_from.call() else "",
			done = func() -> bool: return r.tool() == "target" or set_.call() and wet_from.call()},
		{text = "Click the water in the pit, then the lake: the water goes there.",
			spot = func() -> Vector3: return g.place(pit, 6) if g.tool.get("say", "").contains("pump away") else g.place(r.cell(OUT[0], OUT[1]), 7),
			hint = func() -> String: return "Now click the lake at the arrow." if g.tool.get("say", "").contains("water goes") else "",
			back = func() -> int: return r.at - 1 if r.tool() == "" and (not set_.call() or not wet_from.call()) and r.time > 1.5 else -1,
			done = func() -> bool: return set_.call() and wet_from.call()},
		{text = "A pump needs hands. Drag a box around some workers and right-click the pump. Up to 4 of them crank it.",
			spot = func() -> int: return r.cell(PUMP[0], PUMP[1]) if not r.selected(0).is_empty() else r.cell(0, -3),
			count = func() -> int: return r.selected(0).size(),
			done = func() -> bool: return r.busy(0, [33]) > 0},
		{text = "The water goes down. A higher lift takes longer.",
			spot = func() -> Vector3: return g.place(pit, 6), count = func() -> int: return _wet(r),
			hint = func() -> String: return "%d prisms of water are left in the pit." % _wet(r),
			help = "Workers must crank the pump: select them and right-click it.",
			done = func() -> bool: return _wet(r) < 8},
		{start = func() -> void: g.order(R.Do.RELEASE, 0, 0, r.people(0)),
			text = "Enough for now: your workers let go of the pump. The enemy's granary stands in a hollow, lower than the lake. A channel will bring the water there. Press Dig.", buttons = ["Dig\n", "Build …"],
			hint = func() -> String: return "Press %s first: the buttons for digging show when nothing is selected." % r.key_name(KEY_ESCAPE) if g.chosen != 0 else "",
			spot = func() -> int: return low, done = func() -> bool: return r.tool() == "dig"},
		{text = "Hold the left button at the arrow, in the shallow water of the lake. Drag over the land into the hollow, and let go at the next arrow.",
			spot = func() -> int: return a if g.tool.get("points", []).is_empty() else b,
			hint = func() -> String:
				if r.tool() == "dig" and g.tool.points.size() == 2 and not covers.call():
					return "The channel must begin in the water and end in the hollow. Press %s to draw it again." % r.key_name(KEY_BACKSPACE)
				return "Drag to the arrow, and let go." if r.tool() == "dig" and g.tool.points.size() == 1 else "",
			back = func() -> int: return r.at - 1 if r.tool() != "dig" and jobs.call() == 0 and not open.call() else -1,
			done = func() -> bool: return covers.call() or open.call() or jobs.call() > 0},
		{text = "The channel becomes as deep as the ground of the lake where you began, so the water can run along it. Click once more to give the order.",
			spot = func() -> int: return b,
			back = func() -> int: return r.at - 2 if r.tool() != "dig" and jobs.call() == 0 and not open.call() and r.time > 1.5 else -1,
			done = func() -> bool: return jobs.call() > 0 or open.call()},
		{text = "Your workers dig. When the last prism is out, the water comes.",
			spot = func() -> int: return low, count = func() -> int: return g.tick / 200,
			hint = func() -> String: return "The channel is open. The water runs." if open.call() else "",
			back = func() -> int: return 7 if jobs.call() == 0 and not open.call() and g.tick > r.memory.get("dig", g.tick) + 60 else -1,
			start = func() -> void: r.memory.dig = g.tick,
			help = "Drag a box around the workers and right-click the yellow cells.",
			done = harmed}]
	return out
