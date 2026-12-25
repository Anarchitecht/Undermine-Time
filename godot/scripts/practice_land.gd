# Lesson 1: the glider, the landing, the first city center, the first worker.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "land"
const NAME := "Landing and the first city"
const ABOUT := "Fly the glider to a good place, land, and build a city center."
const MINUTES := 3
const GOAL := "Your city stands beside food, timber and stone, and it makes workers. Where you land decides how short their ways are."
const START_LANDED := false


static func start(_r: Node) -> Array:
	return []


# The place to settle: on the way of the glider, a little to the side.
static func _choose(r: Node) -> void:
	var g: Node = r.game
	var u: int = g.pilots()[0] if not g.pilots().is_empty() else r.people(0)[0]
	var v: PackedInt32Array = g.units[u].v
	var x: int = v[6] % r.W
	var y: int = v[6] / r.W
	# 12 cells toward the middle of the map along the way of the glider, and 9 across it.
	var side := func(k: int) -> int: return 1 if k < r.W / 2 else -1
	if v[17] % 2 == 0:
		x += 13 * side.call(x)
		y += 10 * side.call(y)
	else:
		x += 10 * side.call(x)
		y += 13 * side.call(y)
	x = clampi(x, 12, r.W - 13)
	y = clampi(y, 12, r.W - 13)
	var c: int = y * r.W + x
	r.memory.c = c
	var p: Dictionary = r.Part
	for part: Array in [[p.LAND, 1, c, 0], [p.GROUND, c, 8, 8], [p.PUT, c - 5 - 2 * r.W, 1, 1, 150], [p.PUT, c + 5 - 2 * r.W, 1, 0, 50000],
			[p.PUT, c + 4 + 4 * r.W, 1, 2, 2], [p.STOCK, 0, 100, 0, 0, 0, 0]]:
		r.add(part)


static func _glider(r: Node) -> Vector3:
	var g: Node = r.game
	for u: int in r.people(0):
		if g.units[u].v[12] & R.FLIES:
			return g.units[u].node.position
	return Vector3.INF


static func _way(r: Node) -> Vector2:
	var a := _glider(r)
	var b: Vector3 = r.game.place(r.memory.c, 8)
	return Vector2(b.x - a.x, b.z - a.z) if a != Vector3.INF else Vector2.ZERO


# The key that brings the glider nearer.
static func _key(r: Node) -> String:
	var w := _way(r)
	if absf(w.x) > absf(w.y):
		return "%s (east)" % r.key_name(KEY_D) if w.x > 0 else "%s (west)" % r.key_name(KEY_A)
	return "%s (south)" % r.key_name(KEY_S) if w.y > 0 else "%s (north)" % r.key_name(KEY_W)


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var place := func() -> int: return r.memory.get("c", -1)
	var center := func() -> int:
		var b: Array = r.built(R.K.CENTER, false)
		return b[0] if not b.is_empty() else 0
	return [
		{text = "Your first three workers arrive in a glider. Fly it to the yellow arrow: there, berries, trees and stone lie close together. W, A, S and D set the direction.",
			start = func() -> void: _choose(r),
			spot = place, count = func() -> int: return int(_way(r).length() / 4.0),
			hint = func() -> String:
				var u: Array = g.pilots()
				if u.is_empty():
					return ""
				var w := _way(r)
				var d := Vector2([1, 0, -1, 0][g.units[u[0]].v[17]], [0, 1, 0, -1][g.units[u[0]].v[17]])
				return "Press %s." % _key(r) if w.normalized().dot(d) < 0.5 else "Good: the glider flies toward the arrow.",
			done = func() -> bool: return g.me[16] == 1 or (r.memory.has("c") and _way(r).length() < 6.0)},
		{text = "The place lies below you. Press %s to land." % r.key_name(KEY_E),
			spot = place, buttons = ["Land here"], help = "The button \"Land here\" at the lower right does the same.",
			done = func() -> bool: return g.me[16] == 1},
		{text = "Your workers build the city center, and the first one is free. Press the marked button.",
			buttons = ["City center", "Build …"], help = "The buttons at the lower right show what can be built. The letter on a button is its key.",
			done = func() -> bool: return r.tool() == "place" and g.tool.what == R.K.CENTER or center.call() != 0},
		{text = "Click the ground at the arrow. Green cells show that the center fits there.",
			spot = place, buttons = [],
			hint = func() -> String: return "Red: %s" % g.tool.text if r.tool() == "place" and not g.tool.good and g.tool.text != "" else ("Press the button City center again." if r.tool() == "" else ""),
			done = func() -> bool: return center.call() != 0},
		{text = "Your workers go there and build it. Workers without other work take up new sites by themselves.",
			spot = func() -> int: return g.blds[center.call()].v[2] if center.call() != 0 else -1,
			count = func() -> int: return g.own[center.call()][1] if g.own.has(center.call()) else 0,
			hint = func() -> String: return "%d %% are built." % g.own[center.call()][1] if g.own.has(center.call()) and g.own[center.call()][1] > 0 else "",
			help = "Drag a box around the workers with the left mouse button, then right-click the site.",
			done = func() -> bool: return not r.built(R.K.CENTER).is_empty()},
		{text = "The city center stands. Click it.",
			spot = func() -> int: return g.blds[center.call()].v[2] if center.call() != 0 else -1,
			done = func() -> bool: return g.chosen != 0 and g.chosen == center.call()},
		{text = "Right-click the berries: new workers will go there and gather.",
			spot = func() -> int: return r.memory.c - 5 - 2 * r.W,
			hint = func() -> String: return "Click the city center first." if g.chosen != center.call() else "",
			done = func() -> bool: return g.own.has(center.call()) and g.own[center.call()][6] >= 0},
		{text = "Now make a worker. It costs 40 food and takes 12 seconds.",
			buttons = ["Worker\n"], spot = func() -> int: return g.blds[center.call()].v[2] if center.call() != 0 and g.chosen != center.call() else -1,
			hint = func() -> String:
				if g.own.has(center.call()) and g.own[center.call()][31] > 0:
					return "The worker is being made: %d %%." % g.own[center.call()][36]
				return "Click the city center first." if g.chosen != center.call() else "",
			count = func() -> int: return g.own[center.call()][36] if g.own.has(center.call()) and g.own[center.call()][31] > 0 else 0,
			done = func() -> bool: return r.people(0).size() > 3},
	]


static func view(r: Node) -> int:
	return r.cell(0, 0)
