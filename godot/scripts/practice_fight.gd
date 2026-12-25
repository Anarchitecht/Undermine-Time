# Lesson 3: the three types of soldiers, who beats whom, and combined units.
extends RefCounted

const R := preload("res://scripts/rules.gd")
const ID := "fight"
const NAME := "Soldiers"
const ABOUT := "Melee, magic and ranged: who beats whom, and how to combine them."
const MINUTES := 5
const GOAL := "Ranged beats melee, melee beats magic, magic beats ranged. One soldier of each type in one unit makes a siege brute, which breaks towers and walls."
const START_LANDED := true
const FOES := [[-7, -13], [0, -16], [7, -13]]
const MINE := [2, 0, 1]      # who fights the melee, the magic and the ranged enemy
const COLOUR := ["yellow", "magenta", "cyan"]


static func start(r: Node) -> Array:
	var p: Dictionary = r.Part
	var c := func(x: int, y: int) -> int: return r.cell(x, y)
	var out := [[p.LAND, 0, c.call(-4, 1), 4], [p.LAND, 1, 0, 0], [p.GROUND, c.call(0, 0), 24, 8], [p.STOCK, 0, 280, 200, 200, 200, 0],
		[p.BUILD, 0, R.K.CENTER, c.call(0, 0), 0, 1, 0], [p.BUILD, 0, R.K.COMBINING, c.call(0, 7), 0, 1, 0],
		[p.BUILD, 0, R.K.MELEE, c.call(2, 11), 0, 1, 0], [p.BUILD, 0, R.K.MAGIC, c.call(4, 7), 0, 1, 0], [p.BUILD, 0, R.K.RANGED, c.call(-2, 11), 0, 1, 0],
		[p.BUILD, 1, R.K.TOWER, c.call(8, -6), 0, 2, 0], [p.UNIT, 0, 2, c.call(0, -9), 0, 0, 0, -1],
		[p.TECH, 0, R.T.COMBINING, R.T.TOWER, R.T.MELEE, R.T.MAGIC, R.T.RANGED]]
	for t in 3:
		var n := [0, 0, 0]
		n[t] = 1
		out.append([p.UNIT, 0, 1, c.call(-3 + 3 * t, -5)] + n + [-1])
	return out


static func view(r: Node) -> int:
	return r.cell(0, -6)


static func _one(t: int) -> Array:
	var n := [0, 0, 0]
	n[t] = 1
	return n


# A fight of one soldier against the enemy that it beats.
static func _fight(r: Node, foe: int, say: String) -> Dictionary:
	var g: Node = r.game
	var t: int = MINE[foe]
	return {text = say,
		# One enemy at a time: two at once would beat a single soldier.
		start = func() -> void: r.add([r.Part.UNIT, 1, 1, r.cell(FOES[foe][0], FOES[foe][1])] + _one(foe) + [-1]),
		spot = func() -> Vector3:
			var mine: Array = r.people(1, _one(t))
			var them: Array = r.people(1, _one(foe), 1)
			if not mine.is_empty() and not g.selection.has(mine[0]) and g.units[mine[0]].v[19] == 0:
				return g.units[mine[0]].node.position
			return g.units[them[0]].node.position if not them.is_empty() else Vector3.INF,
		count = func() -> Array: return [g.selection.duplicate(), r.people(1, _one(foe), 1).map(func(u: int) -> int: return g.units[u].v[5])],
		hint = func() -> String:
			for u: int in r.selected(1):
				var n: Array = Array(g.units[u].v.slice(2, 5))
				if n != _one(t):
					return "The %s soldier is not the right one here: it would lose, or win only just." % R.TYPES[n.find(1)].to_lower()
			var them: Array = r.people(1, _one(foe), 1)
			if not them.is_empty() and g.units[them[0]].v[5] < 100:
				return "They fight. The enemy has %d %% of its hit points left." % g.units[them[0]].v[5]
			if not r.selected(1).is_empty():
				return "Right-click the enemy at the arrow."
			return "",
		lost = func() -> String: return "Your %s soldier has fallen. Try it again: send each soldier only against the type it beats." % R.TYPES[t].to_lower() if r.people(1, _one(t)).is_empty() else "",
		done = func() -> bool:
			# The enemy counts as beaten only after it was in sight.
			if not r.people(1, _one(foe), 1).is_empty():
				r.memory[foe] = true
				return false
			return r.memory.has(foe)}


static func _order(r: Node, t: int, say: String) -> Dictionary:
	var g: Node = r.game
	var k: int = R.K.MELEE + t
	return {text = say, buttons = [R.TYPES[t] + " soldier\n"],
		spot = func() -> int: return g.blds[r.built(k)[0]].v[2] if g.chosen != r.built(k)[0] else -1,
		done = func() -> bool: return g.own[r.built(k)[0]][31] > 0 or g.own[r.built(R.K.COMBINING)[0]][9 + t] > 0}


static func steps(r: Node) -> Array:
	var g: Node = r.game
	var hall := func() -> int: return r.built(R.K.COMBINING)[0]
	var held := func() -> int: return g.own[hall.call()][9] + g.own[hall.call()][10] + g.own[hall.call()][11]
	return [
		_fight(r, 0, "An enemy stands north of your city, and you have one soldier of each type. Ranged beats melee: click your ranged soldier (cyan), then right-click the enemy at the arrow."),
		_fight(r, 1, "The next enemy fights with magic, and melee beats magic. Click your melee soldier (yellow), then right-click the magic enemy (magenta)."),
		_fight(r, 2, "Magic beats ranged. Send your magic soldier (magenta) against the last enemy."),
		_order(r, 0, "Several soldiers can form one unit. Click the melee barracks and order a soldier."),
		_order(r, 1, "Click the magic barracks and order a soldier there too."),
		_order(r, 2, "And one in the ranged barracks. Tubes bring the new soldiers into the combining center."),
		{text = "Each soldier takes 20 seconds. Wait until the combining center holds one of each type.",
			spot = func() -> int: return r.cell(0, 7), count = held,
			hint = func() -> String: return "%d of 3 soldiers have arrived." % held.call(),
			done = func() -> bool: return range(9, 12).all(func(i: int) -> bool: return g.own[hall.call()][i] > 0)},
		{text = "Click the combining center and press \"Combine …\".", buttons = ["Combine …"],
			spot = func() -> int: return r.cell(0, 7) if g.chosen != hall.call() else -1,
			done = func() -> bool: return g.hud.window_name == "combine"},
		{text = "Melee, magic and ranged must stand at 1 each; the small arrows change a number. Then press Order.", buttons = ["Order"],
			back = func() -> int: return r.at - 1 if g.hud.window_name != "combine" and g.own[hall.call()][31] == 0 else -1,
			done = func() -> bool: return g.own[hall.call()][31] > 0 and Array(g.own[hall.call()].slice(33, 36)) == [1, 1, 1],
			hint = func() -> String: return "This order holds other numbers. Click it in the queue to take it back, and order 1, 1 and 1." if g.own[hall.call()][31] > 0 else ""},
		{text = "The order is given. Close the window.", buttons = ["Close"],
			done = func() -> bool: return g.hud.window_name == ""},
		{text = "The three become one siege brute. It is stronger than three single soldiers, and it can break towers.",
			spot = func() -> int: return r.cell(0, 7), count = func() -> int: return g.own[hall.call()][36] if g.own[hall.call()][31] > 0 else 0,
			hint = func() -> String: return "%d %%" % g.own[hall.call()][36] if g.own[hall.call()][31] > 0 else "",
			done = func() -> bool: return not r.people(1, [1, 1, 1]).is_empty()},
		{text = "Click the brute, then right-click the enemy tower.",
			spot = func() -> Vector3:
				var b: Array = r.people(1, [1, 1, 1])
				if not b.is_empty() and not g.selection.has(b[0]) and g.units[b[0]].v[19] == 0:
					return g.units[b[0]].node.position
				return g.place(r.cell(8, -6), 8),
			count = func() -> int:
				var b: int = r.structure_on(r.cell(8, -6))
				return g.blds[b].v[6] if g.blds.has(b) else 0,
			hint = func() -> String:
				var b: int = r.structure_on(r.cell(8, -6))
				return "The tower has %d of %d hit points left." % [g.blds[b].v[6], g.blds[b].v[7]] if g.blds.has(b) and g.blds[b].v[6] < g.blds[b].v[7] else "",
			help = "The brute has a yellow, a magenta and a cyan part. Click it first, then right-click the tower.",
			lost = func() -> String: return "Your brute has fallen." if r.people(1, [1, 1, 1]).is_empty() else "",
			done = func() -> bool: return r.structure_on(r.cell(8, -6)) == 0},
	]
