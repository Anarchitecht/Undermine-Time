# The player's charge designs, kept in user://charges.json, and the shapes the game offers.
# A design is a name and a list of prisms. A prism is [q, r, level]: q and r count cells from
# the middle of the shape along two axes of the hexagonal grid, level counts from the prism that
# the player clicks (0), upward positive.
extends RefCounted

const FILE := "user://charges.json"

static var mine: Array = []        # {name, prisms}
static var loaded := false
static var last := ""


static func _len(q: int, r: int) -> int:
	return (absi(q) + absi(r) + absi(q + r)) / 2


static func _disc(n: int) -> Array:
	var out := []
	for q in range(-n, n + 1):
		for r in range(-n, n + 1):
			if _len(q, r) <= n:
				out.append([q, r])
	return out


static func _pile(shape: Callable, low: int, high: int) -> Array:
	var out := []
	for l in range(high, low - 1, -1):
		for c: Array in shape.call(l):
			out.append([c[0], c[1], l])
	return out


static func ready_made() -> Array:
	var rows := func(w: int, h: int) -> Array:
		var out := []
		for r in h:
			var y: int = r - h / 2
			for x in w:
				out.append([x - w / 2 - (y - (y & 1)) / 2, y])
		return out
	return [
		{name = "Block 5 × 5 × 3", prisms = _pile(func(_l: int) -> Array: return rows.call(5, 5), -2, 0)},
		{name = "Block 7 × 7 × 7", prisms = _pile(func(_l: int) -> Array: return rows.call(7, 7), -6, 0)},
		{name = "Shaft 1 × 1 × 7", prisms = _pile(func(_l: int) -> Array: return [[0, 0]], -6, 0)},
		{name = "Trench 1 × 13 × 3", prisms = _pile(func(_l: int) -> Array: return rows.call(13, 1), -2, 0)},
		{name = "Pit, 3 rings", prisms = _pile(func(_l: int) -> Array: return _disc(3), -3, 0)},
		{name = "Ball", prisms = _pile(func(l: int) -> Array: return _disc(4 - absi(l + 4)) if absi(l + 4) < 5 else [], -8, 0)},
		{name = "Funnel", prisms = _pile(func(l: int) -> Array: return _disc(maxi(0, 4 + l)), -6, 0)},
		{name = "Hollow under a tower", prisms = _pile(func(l: int) -> Array: return _disc(3) if l < -1 else [[0, 0]], -4, 0)},
		{name = "Ring", prisms = _pile(func(_l: int) -> Array: return _disc(3).filter(func(c: Array) -> bool: return _len(c[0], c[1]) == 3), -3, 0)},
		{name = "Stairs", prisms = _stairs()},
	]


# A way 3 cells wide that leads down by 1 level for each cell.
static func _stairs() -> Array:
	var out := []
	for i in 7:
		for w in 3:
			for h in 3:
				out.append([i - (w - 1), w - 1, -i + h - 1])
	return out


static func load_all() -> void:
	if loaded:
		return
	loaded = true
	if FileAccess.file_exists(FILE):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
		if v is Array:
			for d: Variant in v:
				if d is Dictionary and d.has("name") and d.get("prisms") is Array:
					var p := []
					for x: Variant in d.prisms:
						if x is Array and x.size() == 3:
							p.append([int(x[0]), int(x[1]), int(x[2])])
					mine.append({name = str(d.name), prisms = p})


static func store() -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(mine))


static func save_as(name: String, prisms: Array) -> void:
	load_all()
	for d: Dictionary in mine:
		if d.name == name:
			d.prisms = prisms.duplicate(true)
			store()
			return
	mine.append({name = name, prisms = prisms.duplicate(true)})
	store()


static func remove(name: String) -> void:
	mine = mine.filter(func(d: Dictionary) -> bool: return d.name != name)
	store()


static func all() -> Array:
	load_all()
	return mine + ready_made()


static func find(name: String) -> Dictionary:
	for d: Dictionary in all():
		if d.name == name:
			return d
	return {}
