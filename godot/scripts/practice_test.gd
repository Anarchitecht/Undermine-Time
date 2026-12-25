# Solves the lessons of the practice with real events of the mouse and the keyboard, and shows
# each instruction as a picture. The run `practice` uses it (docs/tests-client.md).
extends RefCounted

const R := preload("res://scripts/rules.gd")
const Practice := preload("res://scripts/practice.gd")

var t: Node               # the check run, with its mouse and keyboard
var run: Node
var g: Node
var stuck := false


func all(run_: Node) -> void:
	t = run_
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Practice.FILE))
	var only := OS.get_environment("LESSON")
	await t.press_text("Practice")
	await t.wait(0.4)
	await t.shot("practice_list")
	t.whole("the list of lessons")
	for i in Practice.LESSONS.size():
		var l: GDScript = Practice.LESSONS[i]
		if only != "" and l.ID != only:
			continue
		if t.main.game == null:
			await t.press_text("%d.  %s" % [i + 1, l.NAME])
		await t.until(func() -> bool: return _runner() != null and _runner().at >= 0, 20.0)
		run = _runner()
		t.check(run != null and run.lesson == l, "the lesson \"%s\" starts" % l.NAME)
		if run == null:
			return
		g = t.main.game
		g.cam.edge = false
		var began := Time.get_ticks_msec()
		await call(l.ID)
		t.check(run.over and Practice.finished(l.ID), "\"%s\": goal reached and kept, after %d s; update %d" % [l.NAME, (Time.get_ticks_msec() - began) / 1000, g.tick])
		await t.wait(0.5)
		await t.shot("%s_end" % l.ID)
		if not run.over or not Practice.finished(l.ID):
			print("stopped at: ", run.text.text, " | ", run.more.text)
			return
		if only == "" and i + 1 < Practice.LESSONS.size():
			await t.press_text("Next: ")
			await t.wait(1.0)
		else:
			await t.press_text("List of lessons")
			await t.wait(0.6)
			t.check(t.main.game == null and t.find_button("Back") != null, "the list of lessons is back")
			await t.shot("practice_done")


func _runner() -> Node:
	if t.main.game == null:
		return null
	for c in t.main.game.get_children():
		if c.get_script() == Practice.Run:
			return c
	return null


# Carries out one step: shows it, acts, and waits until the lesson goes on.
func step(act: Callable, most := 20.0, pace := 1) -> bool:
	if run.over or stuck:
		return false
	var n: int = run.at
	await t.wait(0.4)
	await t.shot("%s_%d" % [run.lesson.ID, n])
	var s: String = run.text.text
	t.apart("step %d" % n)
	# A click can go astray while other programs use the processor, so a step has two tries.
	var ok := false
	for i in 2:
		await act.call()
		t.main.bridge.pace(pace)
		ok = await t.until(func() -> bool: return run.at > n or run.over, most)
		if ok or run.at < n:
			break
		print("again: ", s.left(40), " | ", run.more.text)
	t.main.bridge.pace(1)
	t.check(ok, "step %d: %s" % [n + 1, s.left(90)])
	if not ok:
		stuck = true
		await t.shot("%s_%d_stuck" % [run.lesson.ID, n])
	return ok


func nothing() -> void:
	pass


func see(c: int) -> Vector2:
	var p: Vector3 = g.place(c, g.bridge.cell(c)[1])
	g.cam.jump(p)
	await still()
	return g.cam.unproject_position(p)


# Waits until the view stands and several pictures were drawn, however slow the machine is.
func still() -> void:
	await t.until(func() -> bool: return g.cam.target.distance_to(g.cam.goal) < 0.05, 3.0)
	for i in 4:
		await t.get_tree().process_frame
	await t.wait(0.2)


func click(c: int, which := MOUSE_BUTTON_LEFT) -> void:
	var p := await see(c)
	t.move_to(p)
	await still()
	await t.wait(0.3)
	await t.mouse(p, which)


# A box around units that stand near a cell.
func box(c: int, size := 170.0) -> void:
	var p := await see(c)
	await drag(p - Vector2(size, size), p + Vector2(size, size) * 0.67)


func drag(a: Vector2, b: Vector2) -> void:
	t.move_to(a)
	await t.wait(0.1)
	t.button(a, true)
	for i in 6:
		t.move_to(a.lerp(b, i / 5.0), MOUSE_BUTTON_MASK_LEFT)
		await t.wait(0.05)
	t.button(b, false)
	await t.wait(0.3)


func press(text: String) -> void:
	await t.press_text(text)
	await t.wait(0.2)


func structure(kind: int) -> int:
	var b: Array = run.built(kind)
	return g.blds[b[0]].v[2] if not b.is_empty() else -1


# ---- the lessons ----

func land() -> void:
	await step(func() -> void:
		for i in 60:
			if run.at > 0 or run.over:
				return
			t.tap(OS.find_keycode_from_string(run.lesson._key(run).left(1)))
			await t.wait(0.5))
	await step(func() -> void: t.tap(KEY_E))
	await step(func() -> void: await press("City Center"))
	await step(func() -> void: await click(run.memory.c))
	await step(nothing, 60.0, 2)
	await step(func() -> void: await click(run.memory.c))
	await step(func() -> void: await click(run.memory.c - 5 - 2 * run.W, MOUSE_BUTTON_RIGHT))
	await step(func() -> void: await press("Worker\n"), 30.0, 2)


func work() -> void:
	await step(func() -> void:
		await see(run.cell(0, 3))
		await t.mouse(t.spot_of(run.people(0)[0])))
	await step(func() -> void: await click(run.cell(-6, -3), MOUSE_BUTTON_RIGHT))
	await step(func() -> void: await box(run.cell(0, 3)))
	await step(func() -> void: await click(run.cell(6, -3), MOUSE_BUTTON_RIGHT))
	await step(func() -> void:
		await click(run.cell(0, 0))
		await press("Worker\n")
		await press("Worker\n"))
	await place("Tower", run.cell(-1, -8))
	await step(nothing, 60.0, 2)
	await place("Granary", run.cell(-8, 4))
	await step(nothing, 60.0, 2)
	await step(func() -> void:
		await click(run.cell(-8, 4))
		await press("Farm +7"))
	await step(func() -> void:
		await see(run.cell(0, 3))
		for i in 6:
			var w: int = run.people(0)[i]
			if g.units[w].v[12] & R.HIDDEN == 0:
				g.cam.jump(g.where(w))
				await t.wait(0.3)
				await t.mouse(t.spot_of(w))
				if not run.selected(0).is_empty():
					break
		await click(run.cell(-8, 4), MOUSE_BUTTON_RIGHT))


# The two steps that place a structure.
func place(name: String, c: int) -> void:
	await step(func() -> void:
		if g.chosen != 0 or not g.selection.is_empty():
			t.tap(KEY_ESCAPE)
			await t.wait(0.3)
		await press(name + "\n"))
	await step(func() -> void: await click(c))


func soldier(n: Array) -> void:
	var u: int = run.people(1, n)[0]
	g.cam.jump(g.where(u))
	await t.wait(0.4)
	await t.mouse(t.spot_of(u))


func fight() -> void:
	for foe in 3:
		await step(func() -> void:
			await soldier(run.lesson._one(run.lesson.MINE[foe]))
			var them: int = run.people(1, run.lesson._one(foe), 1)[0]
			g.cam.jump(g.where(them))
			await t.wait(0.4)
			await t.mouse(t.spot_of(them), MOUSE_BUTTON_RIGHT), 40.0, 2)
	for k in 3:
		await step(func() -> void:
			await click(structure(R.K.MELEE + k))
			await press(R.TYPES[k] + " soldier\n"))
	await step(nothing, 60.0, 2)
	await step(func() -> void:
		await click(structure(R.K.COMBINING))
		await press("Combine …"))
	await step(func() -> void:
		for s: SpinBox in g.hud.window.find_children("*", "SpinBox", true, false):
			for i in absi(int(s.value) - 1):
				# The upper half of the arrows adds one, the lower half takes one away.
				var b: Rect2 = s.get_global_rect()
				await t.mouse(Vector2(b.end.x - 6, b.position.y + b.size.y * (0.25 if s.value < 1 else 0.75)))
		await press("Order"))
	await step(func() -> void: await press("Close"))
	await step(nothing, 60.0, 2)
	await step(func() -> void:
		await soldier([1, 1, 1])
		await click(run.cell(8, -6), MOUSE_BUTTON_RIGHT), 90.0, 4)


func hold(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)


func wall() -> void:
	var l: GDScript = run.lesson
	await step(func() -> void: await press("Walls\n"))
	# A wrong click is noticed and can be taken back.
	await click(run.cell(6, 0))
	await t.wait(0.6)
	t.check(run.more.text.begins_with("That was beside"), "a click beside the arrow is noticed: " + run.more.text)
	t.tap(KEY_BACKSPACE)
	await step(func() -> void: await click(run.cell(l.X, l.UP)))
	await step(func() -> void:
		hold(KEY_G, true)
		await click(run.cell(l.X, 0))
		hold(KEY_G, false))
	await step(func() -> void: await click(run.cell(l.X, l.DOWN)))
	await step(func() -> void: t.tap(KEY_ENTER))
	await step(nothing, 90.0, 3)
	await step(func() -> void:
		await box(run.cell(6, 0), 100.0)
		await click(run.cell(l.X, l.UP), MOUSE_BUTTON_RIGHT), 30.0, 2)
	await step(func() -> void:
		# A worker may stand in the gate and take the click; then another part of the gate is clicked.
		await click(run.cell(l.X, 0))
		var p: Vector2 = g.cam.unproject_position(run._spot(run.steps[run.at]))
		for d: int in [15, 30, 45, 60]:
			if g.chosen != 0:
				break
			await t.mouse(p - Vector2(0, d))
			await t.wait(0.3)
		await press("Closed"))
	await step(nothing, 120.0, 2)


func dig() -> void:
	await step(func() -> void: t.tap(KEY_3))
	await step(func() -> void: t.tap(KEY_0))
	await step(func() -> void: await press("Tunnel\n"))
	await step(func() -> void: await click(run.cell(-4, 0)))
	await step(func() -> void: t.tap(KEY_3))
	await step(func() -> void:
		await see(run.cell(1, 0))
		await t.mouse(g.cam.unproject_position(run._spot({spot = func() -> int: return run.cell(1, 0)}))))
	await step(func() -> void: t.tap(KEY_0))
	await step(func() -> void: await click(run.cell(10, 0)))
	await step(func() -> void: t.tap(KEY_ENTER))
	await step(func() -> void: t.tap(KEY_3), 150.0, 3)
	await step(func() -> void:
		t.tap(KEY_0)
		await t.wait(0.5)
		var at: Vector3 = run._spot(run.steps[run.at])
		g.cam.jump(at)
		await still()
		var p: Vector2 = g.cam.unproject_position(at)
		await drag(p - Vector2(60, 60), p + Vector2(60, 60))
		at = run._spot(run.steps[run.at])
		g.cam.jump(at)
		await still()
		await t.mouse(g.cam.unproject_position(at), MOUSE_BUTTON_RIGHT))
	await step(nothing, 120.0, 3)


func spy() -> void:
	await step(func() -> void: await click(run.cell(-6, -4)))
	await step(func() -> void: await press("Spy\n"))
	await step(func() -> void: t.tap(KEY_I))
	await step(func() -> void: await press("New"))
	await step(func() -> void:
		var d: Node = g.hud.designer
		for x in range(-2, 3):
			for y in range(-1, 1):
				await t.mouse(d.board.get_global_rect().get_center() + Vector2(x + y * 0.5, y * 0.866) * d._size()))
	await step(func() -> void:
		await press("Copy to the level below")
		await press("Copy to the level below"))
	await step(func() -> void:
		var d: Node = g.hud.designer
		await t.mouse(d.name_box.get_global_rect().get_center())
		for c in "Breaker":
			for down in [true, false]:
				var e := InputEventKey.new()
				e.keycode = OS.find_keycode_from_string(c.to_upper())
				e.unicode = c.unicode_at(0)
				e.pressed = down
				Input.parse_input_event(e)
			await t.wait(0.05)
		await press("Save"))
	await step(func() -> void: await press("Close"), 60.0, 2)
	await step(func() -> void:
		g.cam.jump(g.where(run.people(2)[0]))
		await t.wait(0.4)
		await t.mouse(t.spot_of(run.people(2)[0])))
	await step(func() -> void: await press("Breaker\n"))
	await step(func() -> void:
		await see(run.cell(4, 0))
		for i in 2:
			await t.mouse(g.cam.unproject_position(g.place(run.cell(4, 0), 8)), MOUSE_BUTTON_WHEEL_UP))
	await step(func() -> void: await click(run.cell(4, 0)))
	await step(nothing, 60.0, 2)
	t.check(FileAccess.get_file_as_string("user://charges.json").contains("Breaker"), "the design is kept under its name")


func time() -> void:
	await place("Time Tower", run.cell(7, 0))
	await step(nothing, 60.0, 2)
	await step(nothing, 30.0)
	await step(func() -> void: await press("Rewind"))
	await step(func() -> void: await t.mouse(t.find_button("Rewind", g.hud.window).get_global_rect().get_center()), 60.0)
	await step(func() -> void:
		await box(run.cell(-1, 5), 90.0)
		await click(run.cell(-6, 3), MOUSE_BUTTON_RIGHT), 30.0, 2)


func water() -> void:
	var l: GDScript = run.lesson
	await place("Pump", run.cell(l.PUMP[0], l.PUMP[1]))
	await step(nothing, 60.0, 2)
	await step(func() -> void:
		await click(run.cell(l.PUMP[0], l.PUMP[1]))
		await press("Pump from"))
	await step(func() -> void:
		await see(run.cell(l.PIT[0], l.PIT[1]))
		await t.mouse(g.cam.unproject_position(run._spot(run.steps[run.at])))
		await t.shot("water_to")
		await click(run.cell(l.OUT[0], l.OUT[1])))
	await step(func() -> void:
		await box(run.cell(-3, -3), 330.0)
		await click(run.cell(l.PUMP[0], l.PUMP[1]), MOUSE_BUTTON_RIGHT), 30.0, 2)
	await step(nothing, 120.0, 4)
	await step(func() -> void:
		t.tap(KEY_ESCAPE)
		await t.wait(0.3)
		await press("Dig\n"))
	await step(func() -> void:
		await see(run.cell(l.LOW[0] - 7, l.LOW[1]))
		var a: Vector2 = g.cam.unproject_position(g.place(run.cell(l.LOW[0] - 11, l.LOW[1]), 6))
		var b: Vector2 = g.cam.unproject_position(g.place(run.cell(l.LOW[0] - 4, l.LOW[1]), 6))
		t.move_to(a)
		await t.wait(0.2)
		t.button(a, true)
		for i in 5:
			t.move_to(a.lerp(b, i / 4.0), MOUSE_BUTTON_MASK_LEFT)
			await t.wait(0.12)
		t.button(b, false))
	await step(func() -> void: await click(run.cell(l.LOW[0] - 4, l.LOW[1])))
	await step(nothing, 120.0, 3)
