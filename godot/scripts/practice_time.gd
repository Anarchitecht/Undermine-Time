# Lesson 7: the time tower and a rewind.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "time"
const NAME := "Turning time back"
const ABOUT := "Build a time tower, and undo a disaster."
const MINUTES := 4
const GOAL := "The disaster did not happen. A rewind costs 1 time crystal for each second, the whole match goes back, and your opponents may act otherwise the second time too. Only your spent crystals stay spent."
const START_LANDED := true
const FARM := [-8, 3]


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	return [[p.LAND, 0, c.call(3, 3), 10], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 22, 8], [p.STOCK, 0, 200, 250, 250, 100, 180],
		[p.BUILD, 0, R.K.CENTER, c.call(0, 0), 0, 1, 0], [p.BUILD, 0, R.K.GRANARY, c.call(FARM[0], FARM[1]), 0, 1, 0],
		[p.UNIT, 0, 1, c.call(-1, 5), 1, 0, 0, -1], [p.UNIT, 0, 1, c.call(0, 6), 1, 0, 0, -1],
		[p.UNIT, 0, 2, c.call(4, -4), 0, 0, 0, -1], [p.TECH, 0, R.T.COMBINING, R.T.TIME_TOWER, R.T.GRANARY]]


static func view(r: Node) -> int:
	return r.cell(0, 0)


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var farm: int = r.cell(FARM[0], FARM[1])
	var ago := func() -> int: return (g.tick - r.memory.get("boom", g.tick)) / 20 + 3
	# A match that was turned back to a time before the granary fell.
	var earlier := func() -> bool: return r.memory.has("boom") and g.tick < r.memory.boom and r.structure_on(farm) != 0 and g.status[2] < 0
	var out: Array = r.place(R.K.TIME_TOWER, "Time tower", r.cell(7, 0), "With time crystals and a time tower you can turn the whole match back. The tower costs 50 of your 180 crystals. Press Time tower.")
	out += [r.wait_for(R.K.TIME_TOWER, "Ten workers build it quickly."),
		{text = "The tower stands. Your granary is at the arrow. Watch it.",
			start = func() -> void:
				r.memory.t = g.tick
				r.memory.erase("boom"),
			spot = func() -> int: return farm,
			done = func() -> bool:
				if not r.memory.has("boom"):
					if g.tick > r.memory.t + 160:
						r.memory.boom = g.tick
						r.add([r.Part.RUIN, farm])
					return false
				return r.structure_on(farm) == 0 and g.tick > r.memory.boom + 50},
		{text = "An enemy spy has blown up your granary! Undo it: press Rewind at the top.", buttons = ["Rewind"], rewind = true,
			done = func() -> bool: return g.hud.window_name == "rewind" or g.status[2] >= 0 or earlier.call()},
		{text = "The slider sets how far time goes back. It must reach a moment before the explosion. Press Rewind below it.", buttons = ["Rewind"], rewind = true,
			hint = func() -> String:
				if g.status[2] >= 0:
					return "Time runs back."
				return "The explosion was %d seconds ago." % ago.call(),
			back = func() -> int: return r.at - 1 if g.hud.window_name != "rewind" and g.status[2] < 0 and not earlier.call() and g.tick > r.memory.boom + 50 and r.structure_on(farm) == 0 and r.time > 3.0 else -1,
			lost = func() -> String: return "Too few time crystals are left to go back that far." if g.me[4] < ago.call() and g.status[2] < 0 and not earlier.call() else "",
			done = earlier},
		{text = "The granary stands again, and you know what is coming. Drag a box around your two soldiers and right-click the ground beside the granary, to guard it.",
			spot = func() -> int: return farm + 2, count = func() -> int: return r.selected(1).size(),
			hint = func() -> String: return "They are on their way." if r.busy(1, [1, 2]) > 0 else "",
			done = func() -> bool: return r.people(1).any(func(u: int) -> bool: return g.bridge.dist(g.units[u].v[6], farm) < 5)}]
	return out
