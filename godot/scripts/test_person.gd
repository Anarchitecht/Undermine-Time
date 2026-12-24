# Plays whole matches the way a person does: every act is a movement of the mouse, a click or a
# key, and every button is found by its text on the screen. The runs `person_easy`,
# `person_medium` and `person_hard` start in the main menu and end with the match
# (docs/tests-client.md). A step that a person could not carry out is printed as "STUCK".
extends "res://scripts/test_run.gd"

var g: Node
var h: Node
var speed := 4
var home := -1
var tried := {}          # what was done once, or when it was tried last
var stuck := {}
var pictures := 0
var hot := false


# ---- hands ----

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func to(p: Vector2) -> void:
	get_viewport().warp_mouse(p)
	await frames(2)


func press_at(p: Vector2, right := false, twice := false) -> void:
	await to(p)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
		e.position = p
		e.global_position = p
		e.pressed = down
		e.double_click = twice and down
		e.button_mask = (MOUSE_BUTTON_MASK_RIGHT if right else MOUSE_BUTTON_MASK_LEFT) if down else 0
		Input.parse_input_event(e)
		await frames(1)


func hold(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)
	await frames(1)


func type(k: Key, shift := false) -> void:
	if shift:
		await hold(KEY_SHIFT, true)
	await hold(k, true)
	await hold(k, false)
	if shift:
		await hold(KEY_SHIFT, false)


func drag(a: Vector2, b: Vector2) -> void:
	await to(a)
	for step in 3:
		var p := [a, b, b][step] as Vector2
		if step == 1:
			await to(b)
			var m := InputEventMouseMotion.new()
			m.position = b
			m.global_position = b
			m.relative = b - a
			m.button_mask = MOUSE_BUTTON_MASK_LEFT
			Input.parse_input_event(m)
		else:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.position = p
			e.global_position = p
			e.pressed = step == 0
			Input.parse_input_event(e)
		await frames(2)


func no(text: String) -> void:
	if not stuck.has(text):
		stuck[text] = 0
		print("STUCK   ", clock(), " ", text)
	stuck[text] += 1


func clock() -> String:
	return R.clock(g.status[6]) if g != null else "menu"


func see(name: String) -> void:
	pictures += 1
	await shot("%02d_%s" % [pictures, name])


# The button on the screen whose text begins so, or nothing.
func button(text: String) -> Button:
	var last: Button = null
	for b: Button in main.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text.to_lower().begins_with(text.to_lower()) and not b.is_queued_for_deletion():
			last = b
	return last


func tap(text: String, right := false) -> bool:
	var b := button(text)
	if b == null:
		no("no button \"%s\"" % text)
		return false
	if b.disabled:
		no("the button \"%s\" is grey" % text)
		return false
	var p := b.get_global_rect().get_center()
	if not get_viewport().get_visible_rect().has_point(p):
		no("the button \"%s\" lies outside the screen" % text)
		return false
	await to(p)
	var top := get_viewport().gui_get_hovered_control()
	if top != b:
		no("the button \"%s\" is covered by %s" % [text, top])
		return false
	await press_at(p, right)
	return true


# Brings a cell of the map under the mouse. False if the view does not let a person point at it.
func aim(cell: int) -> bool:
	for k in 2:
		var p: Vector2 = g.cam.unproject_position(g.place(cell, g.bridge.cell(cell)[1]))
		var free := get_viewport().get_visible_rect().grow(-30).has_point(p)
		if free:
			await to(p)
			await frames(1)
			free = get_viewport().gui_get_hovered_control() == null
		if free and g.hover.size() == 3 and g.hover[0] == cell:
			return true
		if k == 0:
			# A click on the small map moves the view there.
			var at: Vector3 = g.place(cell, 0)
			var spot: Vector2 = h.mini.global_position + h.mini._at(at)
			await press_at(spot)
			for i in 40:
				await frames(1)
				if g.cam.target.distance_to(g.cam.goal) < 0.05:
					break
	return false


func clear_hand() -> void:
	for i in 3:
		if not g.tool.is_empty() or h.window != null or not g.selection.is_empty() or g.chosen != 0:
			await type(KEY_ESCAPE)


func pick_structure(id: int) -> bool:
	if g.chosen == id:
		return true
	await clear_hand()
	var c: int = g.blds[id].v[2]
	await aim(c)
	if g.hover_bld != id:
		no("the mouse over the cell of the %s does not mean it" % g.kinds[g.blds[id].v[0]][0])
		return false
	await press_at(get_viewport().get_mouse_position())
	return g.chosen == id


# ---- what the player knows ----

func ready_list(kind: int) -> Array:
	return mine(kind).filter(func(b: int) -> bool: return g.blds[b].v[8] == 1 and g.own.has(b))


func secs(name: String, every: int) -> bool:
	if g.status[6] - tried.get(name, -9999) < every:
		return false
	tried[name] = g.status[6]
	return true


func rich(c: Array, spare := 0) -> bool:
	for i in mini(4, c.size()):
		if c[i] > 0 and g.me[i] < c[i] + spare:
			return false
	return c.size() < 5 or g.me[4] >= c[4]


func enemies(kind := -1) -> Array:
	return g.blds.keys().filter(func(b: int) -> bool:
		return g.hostile(g.blds[b].v[1]) and (g.blds[b].v[0] == kind if kind >= 0 else g.blds[b].v[0] != R.K.WALL))


func over() -> bool:
	return g.status[4] == 1 or g.me[17] == 0


# ---- what a person does ----

func start(strength: int) -> void:
	main.set_up.seats = [[strength, 0]]
	main.set_up.size = 80
	main.set_up.number = 2
	await tap("Play against the computer")
	await see("setup")
	await tap("Start")
	await wait(2.0)
	g = main.game
	h = main.hud
	check(g != null and g.started, "the match starts from the menu")
	# The edge of the screen would move the view while the mouse rests on the minimap.
	await see("arrival")


# Flies until trees, berries and stone lie close together, and lands.
func land() -> void:
	var t := 0.0
	while g.me[16] == 0 and t < 60.0:
		var u: Dictionary = g.units[g.pilots()[0]] if not g.pilots().is_empty() else {}
		if u.is_empty():
			break
		var c: int = u.v[6]
		var s: Vector2i = g.bridge.size()
		var at := Vector2i(c % s.x, c / s.x)
		var have := {food = 0, tree = 0, stone = 0}
		var top: int = g.bridge.cell(c)[1]
		var flat := true
		for q: int in g.bridge.disc(c, 14):
			var x: PackedInt32Array = g.bridge.cell(q)
			have.food += int(x[6] > 0)
			have.tree += int(x[5] > 0)
			have.stone += int(x[1] > 0 and x[10 + x[1]] == 2)
			if g.bridge.dist(q, c) < 4 and (x[1] != top or x[2] != 0):
				flat = false
		if flat and have.food >= 3 and have.tree >= 5 and (have.stone > 0 or t > 8.0) or t > 20.0 and flat:
			print("lands at ", c, " ", have)
			await type(KEY_E)
			await wait(1.0)
			continue
		var way: int = u.v[17]
		var m := 14
		if way == 0 and at.x > s.x - m or way == 2 and at.x < m:
			await type(KEY_S if at.y < s.y / 2 else KEY_W)
		elif way == 1 and at.y > s.y - m or way == 3 and at.y < m:
			await type(KEY_D if at.x < s.x / 2 else KEY_A)
		await wait(0.4)
		t += 0.4
	check(g.me[16] == 1, "the glider landed")


# A place for a structure as a person looks for it: the green mark near a cell.
func site(kind: int, near: int, low: int, high: int) -> int:
	for c: int in g.bridge.disc(near, high):
		if g.bridge.dist(c, near) < low:
			continue
		var ok := true
		for q: int in g.bridge.disc(c, 2):
			var x: PackedInt32Array = g.bridge.cell(q)
			if x[0] == 0 or g.bridge.on(q) != 0 or x[6] > 0 or x[8] > 0 or (x[1] > 0 and x[10 + x[1]] in [2, 3, 4]):
				ok = false
				break
		if not ok:
			continue
		var got := [null]
		g.ask(0, [kind, c, 0, -1], func(_v: PackedInt32Array, t: String) -> void: got[0] = t)
		while got[0] == null:
			await frames(1)
		if got[0] == "":
			return c
	return -1


func build(kind: int, near: int, low := 4, high := 16) -> bool:
	var name: String = g.kinds[kind][0].capitalize()
	var c := await site(kind, near, low, high)
	if c < 0:
		no("no room for a %s within %d cells" % [name, high])
		return false
	await clear_hand()
	if not await tap(name + "\n"):
		return false
	if g.tool.get("kind", "") != "place":
		no("the button %s puts nothing in the hand" % name)
		return false
	if not await aim(c):
		no("a free place for a %s cannot be pointed at" % name)
		await clear_hand()
		return false
	for i in 20:
		await frames(1)
		if g.tool.get("base", null) != null or g.tool.text != "":
			break
	var n := mine(kind).size()
	await press_at(get_viewport().get_mouse_position())
	for i in 30:
		await frames(1)
		if mine(kind).size() > n:
			print("        ", clock(), " site: ", name)
			return true
	no("a click on a green place for a %s builds nothing (%s)" % [name, g.tool.get("text", "")])
	await clear_hand()
	return false


func research(list: Array) -> void:
	var s: Dictionary = h._tech_state()
	var want := []
	for t: int in list:
		if not g.has(t) and not s.now.has(t) and not s.queue.has(t):
			want.append(t)
	if want.is_empty() or s.queue.size() + s.now.size() >= 3:
		return
	await clear_hand()
	if not await tap("Research (N)"):
		return
	for t: int in want.slice(0, 2):
		await tap(g.techs[t][0])
	await clear_hand()


const PLAN := [R.T.COMBINING, R.T.GRANARY, R.T.STANDARD, R.T.MILL, R.T.QUARRY, R.T.TOWER, R.T.MELEE, R.T.MAGIC, R.T.RANGED,
	R.T.MINE, R.T.WALL, R.T.GATE, R.T.MARKET, R.T.TIME_TOWER, R.T.SHAPED, R.T.LAUNCHPAD, R.T.PLANTING, R.T.PUMP, R.T.FASTER, R.T.HOSPITAL]


func economy() -> void:
	var people := men(0).size()
	var centers := ready_list(R.K.CENTER)
	if centers.is_empty():
		if mine(R.K.CENTER).is_empty() and not men(0).is_empty() and secs("center", 10):
			await build(R.K.CENTER, g.units[men(0)[0]].v[6], 0, 20)
		return
	home = g.blds[centers[0]].v[2]
	var goal := 9 if not g.has(R.T.COMBINING) else (16 if ready_list(R.K.GRANARY).is_empty() else 34)
	if people < goal and g.me[10] < g.me[11] and g.me[0] >= 40 and g.own[centers[0]][31] < 2:
		if await pick_structure(centers[0]):
			await type(KEY_Q, g.me[0] >= 260 and g.me[11] - g.me[10] >= 5)
	if secs("research", 8):
		await research(PLAN)
	var open: int = g.blds.keys().filter(func(b: int) -> bool: return g.blds[b].v[1] == g.player and g.blds[b].v[8] == 0 and g.blds[b].v[0] != R.K.WALL).size()
	if open < 3 and secs("build", 5):
		var center: int = g.blds[ready_list(R.K.COMBINING)[0]].v[2] if not ready_list(R.K.COMBINING).is_empty() else home
		if g.has(R.T.TOWER) and g.me[10] + 6 >= g.me[11] and g.me[11] < 140:
			if rich(Array(g.bridge.tower_cost(5))):
				await build(R.K.TOWER, home, 6, 18)
			return
		for x: Array in [[R.K.COMBINING, 1], [R.K.GRANARY, 1], [R.K.MILL, 1], [R.K.QUARRY, 1], [R.K.MELEE, 1], [R.K.RANGED, 1], [R.K.MAGIC, 1], [R.K.MINE, 1],
				[R.K.GRANARY, 2], [R.K.MELEE, 2], [R.K.RANGED, 2], [R.K.MAGIC, 2], [R.K.MARKET, 1], [R.K.TIME_TOWER, 1], [R.K.GRANARY, 3]]:
			var need: int = g.kinds[x[0]][4]
			if mine(x[0]).size() >= x[1] or (need >= 0 and not g.has(need)):
				continue
			if rich(Array(g.kinds[x[0]][1])):
				var army: bool = x[0] in [R.K.MELEE, R.K.MAGIC, R.K.RANGED]
				await build(x[0], center if army else home, 3 if army else 5, 8 if army else 16)
			break
	for b: int in ready_list(R.K.GRANARY):
		if g.own[b][15] < 28 and g.has(R.T.STANDARD) and g.me[1] >= 30 and secs("farm%d" % b, 6):
			if await pick_structure(b):
				await type(KEY_Q)
	if g.table(R.It.PLAYER).size() > 0 and secs("idle", 45):
		await clear_hand()


func soldiers_made() -> void:
	for k: int in [R.K.MELEE, R.K.MAGIC, R.K.RANGED]:
		for b: int in ready_list(k):
			if g.own[b][31] == 0 and g.me[0] >= 60 and g.me[10] < g.me[11] and men(0).size() >= 12:
				if await pick_structure(b):
					await type(KEY_Q, g.me[0] > 500 and g.me[11] - g.me[10] > 6)
	for b: int in ready_list(R.K.COMBINING):
		var o: PackedInt32Array = g.own[b]
		if o[9] >= 1 and o[10] >= 1 and o[11] >= 1 and o[31] < 2 and rich([30, 60, 0, 30]):
			await combine(b)


# Orders a siege brute: one soldier of each type.
func combine(b: int) -> void:
	if not await pick_structure(b) or not await tap("Combine"):
		return
	var box: Array = h.window.find_children("*", "SpinBox", true, false)
	if box.size() == 3 and box[2].value == 0:
		await press_at((box[2] as SpinBox).get_line_edit().get_global_rect().get_center())
		await type(KEY_A)
		(box[2] as SpinBox).get_line_edit().select_all()
		for down in [true, false]:
			var e := InputEventKey.new()
			e.keycode = KEY_1
			e.physical_keycode = KEY_1
			e.unicode = 49
			e.pressed = down
			Input.parse_input_event(e)
			await frames(1)
		await type(KEY_ENTER)
	if secs("combine_picture", 9999):
		await see("combine")
	await tap("Order")
	await clear_hand()


# The army stands around the combining center. Enough of it goes for the enemy.
func fight() -> void:
	var army := men(1).filter(func(u: int) -> bool: return not g.units[u].v[12] & R.HIDDEN)
	var power := 0
	for u: int in army:
		power += g.units[u].v[2] + g.units[u].v[3] + g.units[u].v[4]
	var danger := 0
	for u: int in g.units:
		if g.hostile(g.units[u].v[0]) and g.units[u].v[1] == 1 and g.bridge.dist(g.units[u].v[6], home) < 22:
			danger = g.units[u].v[6]
	if danger == 0 and power < (4 if hot else 16):
		hot = false
		return
	if army.is_empty() or not secs("fight", 6 if danger else 12):
		return
	hot = danger == 0
	# A person draws a box around the soldiers in view, then around the next ones.
	var list: Array[int] = []
	list.assign(army)
	var first: int = g.units[list[0]].v[6]
	await clear_hand()
	await aim(first)
	var a := Vector2(270, 60)
	await drag(a, Vector2(1330, 640))
	if g.soldiers().is_empty():
		no("a box around soldiers selects none")
		return
	var goal := danger
	if goal == 0:
		var best := 1 << 30
		for b: int in enemies():
			var d: int = g.bridge.dist(g.blds[b].v[2], first)
			if g.blds[b].v[0] in [R.K.CENTER, R.K.TIME_TOWER]:
				d -= 14
			if d < best:
				best = d
				goal = g.blds[b].v[2]
	if goal == 0:
		# Nobody is known: look at a part of the map that is still dark.
		var s: Vector2i = g.bridge.size()
		for i in 60:
			var c := randi_range(4, s.x - 5) + randi_range(4, s.y - 5) * s.x
			if g.bridge.cell(c)[0] == 0 or i > 40:
				goal = c
				break
	await type(KEY_Q)
	if g.tool.get("kind", "") != "target":
		no("Q with soldiers selected does not start an attack-move")
		return
	if not await aim(goal):
		# A high structure hides the cell: any ground beside it will do.
		pass
	await press_at(get_viewport().get_mouse_position())
	if secs("attack_picture", 200):
		print("        ", clock(), " ", g.selection.size(), " units attack, power ", power, ", known enemy structures ", enemies().size())
		await see("attack")


func say(text: String) -> void:
	print("        %s %s   workers %d soldiers %d people %d/%d stock %s" % [clock(), text, men(0).size(), men(1).size(), g.me[10], g.me[11], g.stock()])


func match_against(strength: int, minutes: int) -> void:
	await start(strength)
	await land()
	g.cam.edge = false
	main.bridge.pace(speed)
	await see("landed")
	var guide := ""
	var last := 0
	while not over() and g.status[6] < minutes * 60:
		await economy()
		await soldiers_made()
		await fight()
		await extras()
		if h.guide_text.text != guide:
			guide = h.guide_text.text
			print("guide   ", clock(), " ", guide)
		if g.status[6] >= last + 120:
			last = g.status[6]
			say("")
			g.go_home()
			await wait(0.5)
			await see("minute%d" % (last / 60))
		await frames(1)
	say("the end")
	await wait(1.0)
	await see("end")
	print("stuck: ", stuck)
	var won: bool = g.table(R.It.PLAYER)[g.player][5] == 1
	check(won, "victory against strength %d at %s" % [strength, clock()])


func extras() -> void:
	pass


func run_person_easy() -> void:
	await match_against(1, 45)


func run_person_medium() -> void:
	await match_against(2, 60)


func run_person_hard() -> void:
	await match_against(3, 60)
