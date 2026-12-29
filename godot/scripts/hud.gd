# Panels around the picture: resources, minimap, selection, command card, messages, windows.
extends CanvasLayer

const R := preload("res://scripts/rules.gd")
const Art := preload("res://scripts/art.gd")
const Look := preload("res://scripts/look.gd")
const Overlay := preload("res://scripts/overlay.gd")
const Designer := preload("res://scripts/designer.gd")
const Designs := preload("res://scripts/designs.gd")
const Mini := preload("res://scripts/minimap.gd")
const Help := preload("res://scripts/help.gd")
const Levels := preload("res://scripts/levels.gd")
const Section := preload("res://scripts/section.gd")
const Guide := preload("res://scripts/guide.gd")
const Quality := preload("res://scripts/quality.gd")
const Settings := preload("res://scripts/settings.gd")
const Chart := preload("res://scripts/chart.gd")

const KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_A, KEY_S, KEY_D, KEY_F, KEY_G, KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_Y, KEY_H, KEY_J, KEY_K, KEY_L]
const WORKS := ["Building", "Digging", "Food", "Timber", "Stone", "Metal", "Time crystals"]
const BUILD := [R.K.CENTER, R.K.COMBINING, R.K.GRANARY, R.K.MILL, R.K.QUARRY, R.K.MINE, R.K.TOWER, R.K.GATE, R.K.MELEE, R.K.MAGIC,
	R.K.RANGED, R.K.HOSPITAL, R.K.MARKET, R.K.TIME_TOWER, R.K.PUMP, R.K.SLUICE]

signal leave
signal save_match
signal again             # the same match from the start

var game: Node
var root := Control.new()
var overlay := Overlay.new()
var screen := ColorRect.new()
var gems: Array[ColorRect] = []
var stock_labels: Array[Label] = []
var pop_label: Label
var spy_label: Label
var clock_label: Label
var level_label: Label
var levels: Control
var section: Control
var side: PanelContainer
var mode_button: Button
var rewind_button: Button
var mini: Mini
var card := GridContainer.new()
var slots: Array[Button] = []
var acts: Array = []
var info := RichTextLabel.new()
var people := HFlowContainer.new()
var bar := ProgressBar.new()
var queue_row := HFlowContainer.new()
var extra := VBoxContainer.new()
var extra_key := ""
var people_key := ""
var queue_key := ""
var notes := VBoxContainer.new()
var chat_box := LineEdit.new()
var banner := Label.new()
var window: Control
var window_name := ""
var tech_buttons := {}
var designer: Designer
var page := "main"
var inspected := 0
var warp_time := 0.0
var quote_label: Label
var trade := {give = 1, get = 2, amount = 100}
var offer := {to = -1, give = [0, 0, 0, 0, 0], ask = [0, 0, 0, 0, 0]}
var design := {}
var charge_set := {mode = 0, secs = 30, warp = false}
var last_window := 0.0
var finished := false     # the match, or the player's part in it, is over
var stopped := false      # the connection to the server ended
var hosting := true
var pace := 0             # the chosen speed of a match without other people
var why: Array[String] = []   # why a slot of the card cannot be used
var idle_button: Button
var group_row := HFlowContainer.new()
var group_key := ""
var queue_bar := ProgressBar.new()
var quiet := {}           # players whose messages are not shown
var results_in := -1.0
var full := false
var narrow := false
var top_buttons: Array[Button] = []
var full_said := 0
var bottom_left: Control
var middle: Control
var guide := PanelContainer.new()
var guide_text := Label.new()
var guide_on := true
var guide_t := 1.0


func _ready() -> void:
	root.theme = Look.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/screen.gdshader")
	screen.material = sm
	screen.visible = false
	add_child(screen)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.theme = Look.theme()
	add_child(overlay)
	add_child(root)
	_top()
	_bottom()
	notes.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	notes.position = Vector2(14, 60)
	notes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(notes)
	chat_box.placeholder_text = "Message to everyone. Start with /a for allies only."
	chat_box.custom_minimum_size = Vector2(420, 0)
	chat_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	chat_box.visible = false
	chat_box.text_submitted.connect(_chat_sent)
	root.add_child(chat_box)
	banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	banner.position = Vector2(-400, 90)
	banner.custom_minimum_size.x = 800
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 26)
	banner.add_theme_constant_override("outline_size", 8)
	banner.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(banner)
	guide_on = Guide.wanted()
	guide_text.custom_minimum_size.x = 380
	guide_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_text.add_theme_font_size_override("font_size", 15)
	guide.add_child(Look.column([Look.label("Next step", 13, Look.GOLD), guide_text], 2))
	guide.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	guide.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	guide.offset_top = 56
	guide.offset_right = -8
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guide.visible = false
	root.add_child(guide)


func attach(g: Node) -> void:
	game = g
	overlay.game = g
	mini.game = g
	levels.game = g
	section.game = g
	banner.text = "One moment: the map is being made, or a saved match is computed again."


func _top() -> void:
	var items := []
	for i in 5:
		var dot := ColorRect.new()
		dot.color = R.RES_COL[i]
		dot.custom_minimum_size = Vector2(12, 12)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if i == 4:
			# Time crystals have three hues that change.
			dot.color = Color.TRANSPARENT
			for j in 3:
				var part := ColorRect.new()
				part.position.x = 4 * j
				part.size = Vector2(4, 12)
				part.mouse_filter = Control.MOUSE_FILTER_IGNORE
				dot.add_child(part)
				gems.append(part)
		var l := Look.label("0", 16)
		l.custom_minimum_size.x = 92
		l.tooltip_text = "%s: amount in store / room" % R.RES[i]
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		stock_labels.append(l)
		items.append(Look.row([dot, l], 4))
	pop_label = Look.label("", 16)
	pop_label.custom_minimum_size.x = 118
	spy_label = Look.label("", 16)
	clock_label = Look.label("0:00", 16)
	items += [pop_label, spy_label, clock_label]
	rewind_button = Look.button("Rewind", func() -> void: open("rewind"), "Turns the match back. Costs 1 time crystal for each second.")
	items += [Look.space(), rewind_button,
		Look.button("Research (N)", func() -> void: open("research")),
		Look.button("Trade (M)", func() -> void: open("trade")),
		Look.button("Players (P)", func() -> void: open("players")),
		Look.button("Workers (O)", func() -> void: open("workers")),
		Look.button("Charges (I)", func() -> void: open_designer(0), "Draw and save shapes of charges."),
		Look.button("Menu", pause_menu, "Esc")]
	top_buttons.assign(items.slice(-7))
	var p := PanelContainer.new()
	p.add_child(Look.row(items, 9))
	p.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	root.add_child(p)


func _bottom() -> void:
	# The minimap on the left.
	mini = Mini.new()
	mini.custom_minimum_size = Vector2(240, 208)
	level_label = Look.label("Surface", 14)
	level_label.tooltip_text = "Keys 1 to 7 cut the ground at level −1 to −7, with U held at +1 to +7; 0 shows the surface."
	level_label.mouse_filter = Control.MOUSE_FILTER_STOP
	var down := Look.button("−", func() -> void: _step(-1), "One level lower (Page Down)", 13)
	var up := Look.button("+", func() -> void: _step(1), "One level higher (Page Up)", 13)
	mode_button = Look.button("", func() -> void: game.next_style(), "How a view of a level looks: the level and what lies below it, the level alone, or every level at once (key left of 1)", 13)
	mode_button.custom_minimum_size.x = 122
	levels = Levels.new()
	levels.custom_minimum_size = Vector2(56, 208)
	idle_button = Look.button("Idle: 0", func() -> void: game.idle_worker(Input.is_key_pressed(KEY_SHIFT)), "Selects the next worker without work (key %s). With Shift: all of them." % Settings.key_name(KEY_PERIOD), 13)
	idle_button.custom_minimum_size.x = 62
	var p := PanelContainer.new()
	p.add_child(Look.column([Look.row([down, up, mode_button, idle_button], 4), level_label, Look.row([levels, mini], 4)], 4))
	p.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(p)
	bottom_left = p
	# The command card on the right.
	card.columns = 5
	card.add_theme_constant_override("h_separation", 4)
	card.add_theme_constant_override("v_separation", 4)
	for i in KEYS.size():
		var b := Look.button("", _press.bind(i), "", 12)
		b.custom_minimum_size = Vector2(92, 50)
		b.clip_text = false
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(b)
		slots.append(b)
	acts.resize(KEYS.size())
	why.resize(KEYS.size())
	var c := PanelContainer.new()
	c.add_child(card)
	c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE)
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(c)
	# The selection in the middle.
	info.bbcode_enabled = true
	info.fit_content = true
	info.scroll_active = false
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.custom_minimum_size = Vector2(400, 40)
	info.add_theme_font_size_override("normal_font_size", 14)
	bar.custom_minimum_size.y = 8
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	people.custom_minimum_size.x = 400
	queue_row.custom_minimum_size.x = 400
	queue_bar.custom_minimum_size.y = 5
	queue_bar.show_percentage = false
	queue_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_bar.add_theme_stylebox_override("fill", Look.flat(Look.GOLD, Look.GOLD, 0, 2, 0))
	group_row.custom_minimum_size.x = 400
	var m := PanelContainer.new()
	m.name = "Middle"
	m.add_child(Look.column([group_row, info, bar, people, queue_bar, queue_row, extra], 5))
	m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	m.position.x = 330
	m.offset_left = 330
	m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(m)
	middle = m
	# The side view, at the top beside the notes.
	section = Section.new()
	side = PanelContainer.new()
	side.name = "Side"
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_child(Look.column([Look.label("Side view through the mouse", 12, Look.DIM), section], 2))
	side.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	side.position = Vector2(500, 56)
	side.visible = false
	root.add_child(side)


# ---- called by the game ----

func begin() -> void:
	pass


func lobby(_seats: Array) -> void:
	pass


func techs_changed() -> void:
	game.card_dirty = true
	if window_name == "research":
		_mark_techs()


func note(text: String) -> void:
	_line(text, Look.GOLD)


# Says why an order was not carried out.
func refuse(text: String) -> void:
	_line(text, Look.BAD)
	game.sound.play("no")


static func many(n: int, what: String) -> String:
	return "%d %s%s" % [n, what, "" if n == 1 else "s"]


func _line(text: String, col: Color) -> void:
	for l: Label in notes.get_children():
		if l.text == text and l.modulate.a > 0.6:
			l.set_meta("until", Time.get_ticks_msec() + 6000)
			return
	var l := Look.label(text, 15, col)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.custom_minimum_size.x = 460
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_meta("until", Time.get_ticks_msec() + 7000)
	notes.add_child(l)
	if notes.get_child_count() > 9:
		notes.get_child(0).free()


func alarm(cell: int) -> void:
	mini.ping(cell, Color(1, 0.25, 0.2))
	_line("You are under attack. %s moves the view there." % Settings.key_name(KEY_SPACE), Look.BAD)


func rewinding(p: int, secs: int) -> void:
	_line("%s turns the match back by %s." % [player_name(p), R.clock(secs)], Color(0.6, 1, 1))


func chat(from: int, all: bool, text: String) -> void:
	if quiet.has(from):
		return
	var col := Art.owner_colour(from).lightened(0.35)
	_line("%s%s: %s" % [player_name(from), "" if all else " (allies)", text], col)


# The state of the match says the same; `refresh` takes it from there.
func over() -> void:
	pass


func stop(text: String) -> void:
	banner.text = text
	stopped = true


func inspect(id: int) -> void:
	inspected = id


func rubber(r: Rect2) -> void:
	overlay.box = r


func minimap(bytes: PackedByteArray, size: Vector2i) -> void:
	mini.show_map(bytes, size)


func player_name(p: int) -> String:
	if p > 7 or p < 0:
		return "Nobody"
	var v: PackedInt32Array = game.table(R.It.PLAYER).get(p, PackedInt32Array())
	if v.size() < 7:
		return "You" if p == game.player else "Player %d" % (p + 1)
	var s := ""
	for c in v.slice(6):
		s += String.chr(c)
	return s


# ---- each picture ----

func refresh(delta: float) -> void:
	for l: Label in notes.get_children():
		var left: int = l.get_meta("until") - Time.get_ticks_msec()
		l.modulate.a = clampf(left / 1500.0, 0, 1)
		if left <= 0:
			l.queue_free()
	var st: PackedInt32Array = game.status
	var back: bool = st[2] >= 0
	warp_time = move_toward(warp_time, 1.0 if back else 0.0, delta * 3.0)
	screen.visible = warp_time > 0.0
	(screen.material as ShaderMaterial).set_shader_parameter("amount", warp_time)
	var me: PackedInt32Array = game.me
	if me.size() < 30:
		return
	# With a large text the bar leaves out the keys and the room of the stores.
	var small := root.size.x < 1490.0
	if small != narrow:
		narrow = small
		for b in top_buttons:
			if b.text.contains("("):
				b.set_meta("whole", b.text)
			if b.has_meta("whole"):
				b.text = b.get_meta("whole").get_slice(" (", 0) if small else b.get_meta("whole")
		for l in stock_labels:
			l.custom_minimum_size.x = 48 if small else 92
	for j in 3:
		gems[j].color = R.crystal(j)
	for i in 5:
		stock_labels[i].text = "%d / %d" % [me[i], me[5 + i]] if me[5 + i] < 1000000 and not small else str(me[i])
		stock_labels[i].add_theme_color_override("font_color", Look.GOLD if me[i] >= me[5 + i] and me[5 + i] > 0 else Look.INK)
	pop_label.text = "People %d / %d" % [me[10], me[11]]
	pop_label.add_theme_color_override("font_color", Look.BAD if me[10] >= me[11] else Look.INK)
	spy_label.text = "Spies %d" % me[12]
	clock_label.text = R.clock(st[6])
	rewind_button.text = "Rewind"
	rewind_button.disabled = me[4] <= 0 or me[19] <= 0 or not game.blds.values().any(func(b: Dictionary) -> bool: return b.v[0] == R.K.TIME_TOWER and b.v[1] == game.player and b.v[8] == 1)
	guide_t += delta
	if guide_t > 0.7:
		guide_t = 0.0
		var step := Guide.next(game, Designs.mine.size()) if guide_on and not finished and not stopped else ""
		if step != guide_text.text:
			guide_text.text = step
			guide.reset_size()
		guide.visible = step != ""
	var text := ""
	# A rewind can bring a player back who had lost.
	var ended: bool = st[4] == 1 or (me[17] == 0 and me[16] == 1)
	if finished and not ended:
		finished = false
		if window_name == "results":
			close()
	if ended:
		var won: bool = game.table(R.It.PLAYER).get(game.player, [0, 0, 0, 0, 0, 0])[5] == 1
		text = "You have won the match." if won else ("The match is over." if st[4] == 1 and me[17] == 1 else "You have lost the match.")
		if not finished:
			finished = true
			game.sound.play("win" if won else "lose")
			results_in = 2.5
	elif back:
		text = "Time runs back: %s watched again" % R.clock(st[2])
	elif st[0] >= 0:
		text = "%s paused the match%s. %s goes on." % [player_name(st[0]), " (%d s left)" % st[1] if st[1] > 0 else "", Settings.key_name(KEY_F10)]
	elif me[16] == 0 and me[17] == 1:
		text = "Fly: W A S D     Land: E"
	elif me[15] >= 0:
		text = "You have no city center. Build one within %s." % R.clock(me[15]) if me[16] == 1 else "Choose where to settle: a worker builds the first city center. %s left." % R.clock(me[15])
	if not (stopped and text == ""):
		banner.text = text if window_name != "results" else ""
	if results_in > 0.0:
		results_in -= delta
		if results_in <= 0.0:
			open("results")
	# Without room for more people nothing new is made: say so once when it happens.
	var no_room: bool = me[11] > 0 and me[10] >= me[11] and not finished
	if no_room and not full and Time.get_ticks_msec() > full_said:
		full_said = Time.get_ticks_msec() + 90000
		_line("Every house is full. Towers and city centers make room for more people.", Look.BAD)
	full = no_room
	var idle: int = game.idle_workers().size()
	idle_button.text = "Idle: %d" % idle
	idle_button.add_theme_color_override("font_color", Look.GOLD if idle > 0 else Look.DIM)
	_groups()
	var lv: int = game.level()
	level_label.text = "Surface" if lv == 99 else ("Cut at level %+d" % lv if game.land.style != 2 else "Level %+d alone" % lv)
	mode_button.text = ["", "Level + below", "Level alone", "All levels"][game.view_style]
	side.visible = section.wanted() and window_name == "" and not finished
	if game.card_dirty:
		game.card_dirty = false
		_card()
		_middle()
	last_window += delta
	if window != null and last_window > 0.5:
		last_window = 0.0
		match window_name:
			"research":
				_mark_techs()
			"trade":
				_quote()


# ---- the command card ----

func _press(i: int) -> void:
	if acts[i] is Callable and not slots[i].disabled:
		(acts[i] as Callable).call()
		game.card_dirty = true
	elif acts[i] is Callable and why[i] != "":
		refuse(why[i])


func key(k: int) -> bool:
	match k:
		KEY_N:
			open("research")
			return true
		KEY_M:
			open("trade")
			return true
		KEY_P:
			open("players")
			return true
		KEY_O:
			open("workers")
			return true
		KEY_I:
			open_designer(0)
			return true
		KEY_PERIOD:
			game.idle_worker(Input.is_key_pressed(KEY_SHIFT))
			return true
		KEY_ENTER, KEY_KP_ENTER:
			chat_box.visible = true
			chat_box.grab_focus()
			return true
		KEY_F10:
			game.act(R.Op.RESUME if game.status[0] >= 0 else R.Op.PAUSE, [])
			return true
		KEY_ESCAPE:
			if window != null:
				close()
				return true
			if page != "main":
				page = "main"
				game.card_dirty = true
				return true
			return false
	var i := KEYS.find(k)
	if i >= 0 and acts[i] is Callable:
		_press(i)
		return true
	return false


func _step(d: int) -> void:
	game.step_level(d)


# One entry of the card: slot, text, act, tip, usable, colour.
func _put(i: int, text: String, act: Callable, tip := "", ok := true, col := Look.INK) -> void:
	var b := slots[i]
	var t := "%s\n[%s]" % [text, Settings.key_name(KEYS[i])]
	if b.text != t:
		b.text = t
	if b.tooltip_text != tip:
		b.tooltip_text = tip
	var last := tip.get_slice("\n", tip.get_slice_count("\n") - 1)
	var reason := ["Needs", "Missing", "Select", "A unit", "Every"].any(func(w: String) -> bool: return last.begins_with(w))
	why[i] = "" if ok else (last if reason else "%s: this cannot be done now." % text)
	b.disabled = not ok
	b.add_theme_color_override("font_color", col)
	b.modulate.a = 1.0
	acts[i] = act


# A button that is switched off, even for a moment, forgets that the mouse holds it. So a button
# that stays in use is never switched off here.
func _card() -> void:
	acts.fill(null)
	_fill_card()
	for i in slots.size():
		if acts[i] == null:
			slots[i].text = ""
			slots[i].tooltip_text = ""
			slots[i].disabled = true
			slots[i].modulate.a = 0.35


func _fill_card() -> void:
	if not game.tool.is_empty():
		_tool_card()
		return
	if game.selection.is_empty():
		if game.chosen_job != 0:
			_put(0, "Cancel the order", func() -> void: game.act(R.Op.UNJOB, [game.chosen_job]), "Workers stop this work. What is done stays.")
			return
		if game.chosen != 0 and game.own.has(game.chosen):
			_structure_card()
		elif game.chosen == 0:
			_build_card()
		return
	if game.pilots().size() == game.selection.size():
		_flight_card()
	elif page == "build":
		_build_card()
	elif not game.workers().is_empty():
		_worker_card()
	elif not game.soldiers().is_empty():
		_soldier_card()
	elif not game.spies().is_empty():
		_spy_card()


func _tool_card() -> void:
	var t: Dictionary = game.tool
	_put(0, "Cancel", game.end_tool, "Escape")
	match t.kind:
		"wall":
			_put(1, "Finish", func() -> void: game.finish_wall(false), "Enter, double click or right click. A click on the first point closes the ring.")
			_put(5, "Wall higher", func() -> void: t.h = mini(20, t.h + 1), "Wheel up")
			_put(6, "Wall lower", func() -> void: t.h = maxi(1, t.h - 1), "Wheel down")
			_put(7, "Tower higher", func() -> void: t.th = mini(40, t.th + 1), "Shift with the wheel")
			_put(8, "Tower lower", func() -> void: t.th = maxi(1, t.th - 1), "Shift with the wheel")
			_put(10, "Deeper", func() -> void: t.depth = mini(7, t.depth + 1), "Ctrl with the wheel: levels under the ground, which stop tunnels")
			_put(11, "Less deep", func() -> void: t.depth = maxi(0, t.depth - 1), "Ctrl with the wheel")
			_say("Click the corners: each click places a tower, with G held a gate, with Ctrl held only a corner.")
		"tunnel":
			_put(1, "Finish", game.finish_tunnel, "Enter, double click or right click")
			_put(5, "Wider", func() -> void: t.w = mini(5, t.w + 1), "Key .")
			_put(6, "Narrower", func() -> void: t.w = maxi(1, t.w - 1), "Key ,")
			_put(7, "Higher", func() -> void: t.h = mini(4, t.h + 1), "Key ]")
			_put(8, "Lower", func() -> void: t.h = maxi(1, t.h - 1), "Key [")
			_put(10, "Mines stone: " + ("yes" if t.mine else "no"), func() -> void: t.mine = not t.mine, "Workers also mine stone, ore and crystal in the way.")
			_pile_button(t)
			_say("Click the start, then points along the way. The wheel or the keys 1 to 7 set the level of the next point.")
		"dig", "fill":
			_put(5, "One level more", func() -> void: t.deep = mini(14, t.deep + 1), "Wheel up")
			_put(6, "One level less", func() -> void: t.deep = maxi(1, t.deep - 1), "Wheel down")
			if t.kind == "dig":
				_put(10, "Mines stone: " + ("yes" if t.mine else "no"), func() -> void: t.mine = not t.mine, "Workers also mine stone, ore and crystal in the volume.")
			_pile_button(t)
			_say("Drag a rectangle, set the levels with the wheel, then click to give the order.")
		"place":
			_put(1, "Turn", func() -> void: t.turn = (t.turn + 1) % 6; t.asked = -1, "Key R")
			if t.what in [R.K.TOWER, R.K.GATE]:
				_put(5, "Higher", func() -> void: t.h = mini(40 if t.what == R.K.TOWER else 3, t.h + 1), "Wheel up")
				_put(6, "Lower", func() -> void: t.h = maxi(1, t.h - 1), "Wheel down")
			if t.what == R.K.COMBINING:
				_say("Six barracks must fit around it: three at once (bright), three more after a research item (pale). Red marks what is in the way. Colours: yellow melee, magenta magic, cyan ranged.")
			elif t.what in [R.K.MELEE, R.K.MAGIC, R.K.RANGED]:
				_say("Click a marked space beside a combining center: a tube joins the two. Shift keeps the tool." + ("" if game.has(R.T.TUBES) else " A pale space opens with the research of three more barracks."))
			else:
				_say("Click a place. Shift keeps the tool.")
		"charge":
			_put(1, "Turn", func() -> void: t.turn = (t.turn + 1) % 6, "Key R")
			_put(5, "Up", func() -> void: t.up += 1, "Wheel up")
			_put(6, "Down", func() -> void: t.up -= 1, "Wheel down")
			_say("Click the prism where level 0 of the shape lies. Shift sets several charges in turn.")
		"target":
			_say(t.get("say", "Click a target."))


const FORMS := ["none", "line", "triangle", "double line", "circle", "arc", "U", "L", "cross"]


# Where the dug soil goes: the workers' choice, or the cell of the next click (§6.3).
func _pile_button(t: Dictionary) -> void:
	if t.kind == "fill":
		return
	var c: int = t.get("pile", -1)
	_put(11, "Soil: " + ("workers choose" if c < 0 else "your place"), func() -> void:
		if c >= 0:
			t.pile = -1
			return
		_target("Click where the soil is piled. A pile beside an enemy structure can cover it.", func() -> void:
			var at: int = game.hover[0]
			game.start_tool(t)
			var near: Array = game.own.keys().filter(func(b: int) -> bool:
				return game.blds.has(b) and not game.blds[b].v[0] in [R.K.TOWER, R.K.WALL, R.K.GATE] and game.bridge.dist(game.blds[b].v[2], at) <= 8)
			if not near.is_empty():
				_sure("A large pile here can cover and destroy your %s. Pile the soil here?" % game.kinds[game.blds[near[0]].v[0]][0].to_lower(), func() -> void: t.pile = at)
			else:
				t.pile = at),
		"The workers carry the soil to a place near by where it covers nothing of yours, or to the place that you click.")


var stasis_r := 1
var stasis_t := 5
var convert_t := 60
var tool_text := ""


func _say(s: String) -> void:
	tool_text = s


func _afford(c: Array) -> bool:
	var s: PackedInt32Array = game.stock()
	for i in c.size():
		if s[i] < c[i]:
			return false
	return true


# "Missing: 50 timber."
func _lacks(c: Array) -> String:
	var st: PackedInt32Array = game.stock()
	var out := [0, 0, 0, 0, 0]
	for i in c.size():
		out[i] = maxi(0, c[i] - st[i])
	return "Missing: %s." % R.cost_text(out)


func _cost_of(k: int, h: int) -> PackedInt32Array:
	if k == R.K.CENTER and not game.blds.values().any(func(b: Dictionary) -> bool: return b.v[0] == R.K.CENTER and b.v[1] == game.player):
		return PackedInt32Array([0, 0, 0, 0])  # Without a city center the next one is free.
	return game.bridge.tower_cost(h) if k in [R.K.TOWER, R.K.GATE] else game.kinds[k][1]


# " Missing: 50 timber." or nothing.
func lacking(cost: Array) -> String:
	return "" if _afford(cost) else "  " + _lacks(cost)


# The words beside a structure that is being placed.
func place_text(k: int, h: int) -> String:
	var c := Array(_cost_of(k, h))
	return "%s%s: %s%s" % [game.kinds[k][0].capitalize(), ", height %d (wheel)" % h if k in [R.K.TOWER, R.K.GATE] else "", R.cost_text(c), lacking(c)]


# Texts of the server that say why something was not done.
static func is_refusal(t: String) -> bool:
	for w: String in ["costs ", "needs ", " need ", "only when", "is full", "cannot ", "No part", "Not enough", "holds at most", "forbids", "reaches 4", "There is no", "Another structure",
			"ground is", " too ", "not researched", "has no ", "already", "belongs to another", "not been seen", "No building", "Only researched", "does not hold", "starts from a tower", "stands in a channel"]:
		if w in t:
			return true
	return false


func _build_card() -> void:
	for i in BUILD.size():
		var k: int = BUILD[i]
		var d: Array = game.kinds[k]
		var need: int = d[4]
		var ok: bool = need < 0 or game.has(need)
		var h := 5 if k == R.K.TOWER else 1
		var cost := _cost_of(k, h)
		var tip := "%s\n%s\nCost: %s%s" % [d[0].capitalize(), Help.KINDS[k], R.cost_text(cost), " at height %d" % h if k in [R.K.TOWER, R.K.GATE] else ""]
		if not ok:
			tip += "\nNeeds the research item %s." % game.techs[need][0]
		elif not _afford(cost):
			tip += "\n" + _lacks(cost) + " The site waits until you have it."
		_put(i, d[0].capitalize(), func() -> void: game.start_tool({kind = "place", what = k, h = h, level = -1}), tip, ok, Look.INK if _afford(cost) else Look.BAD)
	_put(16, "Walls", func() -> void: game.start_tool({kind = "wall", h = 3, th = 5, depth = 1}), "Draws a line of walls with towers and gates." + _need(R.T.WALL), game.has(R.T.WALL))
	_put(17, "Tunnel", func() -> void: game.start_tool({kind = "tunnel", w = 1, h = 2, floor = 7, mine = true}), "Draws a tunnel through the ground.")
	_put(18, "Dig", func() -> void: game.start_tool({kind = "dig", deep = 1, mine = true}), "Digs a volume out.")
	_put(19, "Fill", func() -> void: game.start_tool({kind = "fill", deep = 1, mine = false}), "Fills a volume with soil.")


func _target(say: String, then: Callable, radius := 0) -> void:
	game.start_tool({kind = "target", radius = radius, say = say, then = then})


# Asks for a structure of one of these kinds (every kind if the list is empty). A click on
# something else says what is wanted and asks again.
func _on_bld(say: String, kinds: Array, act: Callable) -> void:
	_target(say, func() -> void:
		if game.hover_bld != 0 and game.blds.has(game.hover_bld) and (kinds.is_empty() or kinds.has(game.blds[game.hover_bld].v[0])):
			act.call()
		else:
			refuse(say)
			_on_bld(say, kinds, act))


# Asks for a cell that passes the test; the test gets the facts of the cell.
func _on_cell(say: String, test: Callable, act: Callable) -> void:
	_target(say, func() -> void:
		if game.hover.size() == 3 and test.call(game.bridge.cell(game.hover[0])):
			act.call()
		else:
			refuse(say)
			_on_cell(say, test, act))


func _need(t: int) -> String:
	return "" if game.has(t) else "\nNeeds the research item %s." % game.techs[t][0]


static func _source(c: PackedInt32Array) -> bool:
	return c[5] > 0 or c[6] > 0 or [2, 3, 4].any(func(k: int) -> bool: return c.slice(11).has(k))


# The selected units sit in gliders: W, A, S and D set the direction, E lands.
func _flight_card() -> void:
	for x: Array in [[1, "North", 3], [5, "West", 2], [6, "South", 1], [7, "East", 0]]:
		_put(x[0], "Fly " + x[1], func() -> void:
			for i: int in game.pilots():
				game.act(R.Op.STEER, [i, x[2]]), "A right click on the ground flies that way too. Each turn costs 1 level of height.")
	_put(2, "Land here", func() -> void:
		for i: int in game.pilots():
			game.act(R.Op.LAND, [i]), "Comes down on the ground below. The first landing decides where you settle.", true, Look.GOLD)


func _worker_card() -> void:
	_put(0, "Build …", func() -> void: page = "build", "Structures, walls, tunnels, digging. The selected workers do the work.")
	_put(1, "Move", func() -> void: _target("Click where to go.", func() -> void: game.order(R.Do.MOVE, game.hover[0] * 17 + game.hover[1])), "Right click also moves, gathers, builds and repairs.")
	_put(2, "Repair", func() -> void: _on_bld("Click a damaged structure.", [], func() -> void:
		if game.blds[game.hover_bld].v[6] >= game.blds[game.hover_bld].v[7]:
			refuse("This structure is not damaged.")
		else:
			game.order(R.Do.REPAIR, game.hover_bld, 0, game.workers())), "Restores the hit points of a structure.")
	_put(3, "Stop", func() -> void: game.order(R.Do.STOP))
	_put(4, "Automatic", func() -> void: game.order(R.Do.RELEASE, 0, 0, game.workers()), "The workers take up work by themselves again, in the order of the Workers window.")
	_put(5, "Gather", func() -> void: _on_cell("Click a bush, a tree, stone, ore or crystal.", _source, func() -> void:
		game.order(R.Do.GATHER, game.hover[0], game.land.high() if game.land.style == 1 else -1, game.workers())))
	_put(6, "Farm", func() -> void: _on_bld("Click a granary.", [R.K.GRANARY], func() -> void:
		game.order(R.Do.FARM, game.hover_bld, 0, game.workers())), "The workers farm the cells of a granary." + _need(R.T.STANDARD), game.has(R.T.STANDARD))
	_put(7, "Recycle", func() -> void: _on_cell("Click rubble.", func(c: PackedInt32Array) -> bool: return c[10 + maxi(1, c[1])] == 7, func() -> void:
		game.order(R.Do.RECYCLE, game.hover[0], 0, game.workers())), "Takes stone and metal out of rubble.")
	_put(8, "Burn forest", func() -> void: _on_cell("Click a tree.", func(c: PackedInt32Array) -> bool: return c[5] > 0, func() -> void:
		game.order(R.Do.BURN, game.hover[0], 0, game.workers())), "Burns the trees; their ash feeds the soil." + _need(R.T.SLASH), game.has(R.T.SLASH))
	_put(9, "Dry mud", func() -> void: _on_cell("Click mud.", func(c: PackedInt32Array) -> bool: return c[7] != 0, func() -> void:
		game.order(R.Do.DRY, game.hover[0], 0, game.workers())), "Mud slows units down.")
	_put(10, "Go inside", func() -> void: _on_bld("Click a tower or a hospital.", [R.K.TOWER, R.K.HOSPITAL], func() -> void:
		game.order(R.Do.ENTER, game.hover_bld)))
	_put(11, "Leave", func() -> void: game.order(R.Do.LEAVE), "Leaves the structure.")
	_put(12, "Rebuild wall", func() -> void: _target("Click a destroyed cell of your wall.", func() -> void: game.order(R.Do.REBUILD, game.hover[0], 0, game.workers())), "Closes a breach and all destroyed cells beside it, as they stood before. The rubble pays a part of the cost. An enemy in the breach stops the work.")


func _soldier_card() -> void:
	var ss: Array[int] = game.soldiers()
	_put(0, "Attack-move", func() -> void: _target("Click where to go; the units fight on the way.", func() -> void: game.order(R.Do.SWEEP, game.hover[0] * 17 + game.hover[1])))
	_put(1, "Patrol", func() -> void: _target("Click the other end of the way.", func() -> void: game.order(R.Do.PATROL, game.hover[0] * 17 + game.hover[1])))
	_put(2, "Hold", func() -> void: game.order(R.Do.HOLD), "Stays and fights only what is in range.")
	_put(3, "Stop", func() -> void: game.order(R.Do.STOP))
	_put(4, "Formation: " + FORMS[game.formation], func() -> void: game.formation = (game.formation + 1) % FORMS.size(), "The shape in which the units arrive.")
	var men := [0, 0, 0]
	for i in ss:
		for t in 3:
			men[t] += game.units[i].v[2 + t]
	var n: int = men[0] + men[1] + men[2]
	var tip := "Joins the units into one: %s.\nCost: %s. They must stand within 3 cells of each other. It takes %d s." % [R.army_name(men[0], men[1], men[2]), R.cost_text(R.merge_cost(men)), n * 20]
	if ss.size() < 2:
		tip = "Select 2 or more units of soldiers to join them."
	elif n > 6:
		tip = "A unit holds at most 6 soldiers; %d are selected." % n
	elif men.min() > 0:
		tip = "Only the combining center joins all three types in one unit: send the soldiers into it."
	_put(5, "Merge", func() -> void: game.act(R.Op.MERGE, game.soldiers()), tip, ss.size() > 1 and n <= 6 and men.min() == 0)
	_put(6, "Split", func() -> void:
		for i in ss:
			if game.units[i].v[2] + game.units[i].v[3] + game.units[i].v[4] > 1:
				game.act(R.Op.SPLIT, [i]), "Divides each unit into single soldiers. It takes 5 s for each soldier." if n > ss.size() else "Every selected unit is a single soldier already.", n > ss.size())
	_put(7, "Go inside", func() -> void: _on_bld("Click a tower, a hospital or a combining center.", [R.K.TOWER, R.K.HOSPITAL, R.K.COMBINING], func() -> void:
		game.order(R.Do.ENTER, game.hover_bld, 0)), "They stay in the lower levels of a tower, unseen, and do not shoot. Soldiers in a combining center can be joined into larger units.")
	_put(8, "Tower top", func() -> void: _on_bld("Click a tower.", [R.K.TOWER], func() -> void:
		game.order(R.Do.ENTER, game.hover_bld, 1)), "One unit climbs to the top: the tower shoots with its attacks, and gliders start there. A right click on a tower does the same.")
	_put(14, "Best merge", func() -> void: game.act(R.Op.REGROUP, game.soldiers()), "Regroups the selected units, which stand within 6 cells of each other, into the units that beat the most enemy units counted by the intelligence. Cost: 10 food, timber and metal for each soldier in a new unit.", ss.size() > 1 and game.has(R.T.INTELLIGENCE))
	_put(9, "Leave", func() -> void: game.order(R.Do.LEAVE))
	_put(10, "Cross wall", func() -> void: _on_bld("Click the wall to cross with a ladder.", [R.K.WALL, R.K.GATE], func() -> void:
		var now: Array[int] = game.soldiers()
		if now.is_empty():
			return
		var from: Vector3 = game.units[now[0]].node.position
		var at: Vector3 = game.blds[game.hover_bld].node.position
		var over: Vector3 = at + (at - from).normalized() * 2.0
		var c: int = game.bridge.cell_at(over.x, over.z)
		if c >= 0:
			game.order(R.Do.CROSS, game.hover_bld, c * 17 + game.bridge.cell(c)[1])), "Only siege brutes (all three types) carry a ladder for others.")
	var mode: int = game.units[ss[0]].v[27] if game.units[ss[0]].v.size() > 27 else 0
	_put(11, "Brute: " + ["fights", "ladder", "breaches"][mode], func() -> void: game.act(R.Op.MODE, [(mode + 1) % 3] + ss), "What a siege brute does at a wall.")
	var fly := false
	for i in ss:
		fly = fly or game.units[i].v[12] & R.FLIES != 0
	_put(12, "Launch glider", func() -> void: page = "launch", "From the roof of a tower with a launchpad and a finished glider.")
	if fly or page == "launch":
		for h in 4:
			_put(15 + h, ["East", "South", "West", "North"][h], func() -> void:
				for i in ss:
					game.act(R.Op.STEER if game.units[i].v[12] & R.FLIES else R.Op.LAUNCH, [i, h])
				page = "main", "Flies this way; each turn costs 1 level of height.")
		_put(19, "Land", func() -> void:
			for i in ss: game.act(R.Op.LAND, [i]), "Comes down here.", fly)
	_put(13, "Recycle wreck", func() -> void: _target("Click a landed glider.", func() -> void: game.order(R.Do.RECYCLE, game.hover[0])), "")


func _spy_card() -> void:
	var ss: Array[int] = game.spies()
	var id: int = ss[0]
	var v: PackedInt32Array = game.units[id].v
	var lvl := v[23]
	_put(0, "Charge …", func() -> void: open_designer(id), "Opens the designs: choose or draw a shape in three dimensions.\nExplosive left: %d prisms." % v[22], v[22] > 0)
	var d := Designs.find(Designs.last)
	if not d.is_empty():
		_put(1, d.name, func() -> void: take_design(id, d), "Places this design again (%d prisms)." % d.prisms.size(), d.prisms.size() <= v[22])
	_put(2, "Stasis bomb", func() -> void:
		_target("Click the middle of the stasis bomb.", func() -> void: game.act(R.Op.STASIS, [id, game.hover[0], stasis_r, stasis_t, 0]), stasis_r), "Stops time for every unit within %d cells for %d seconds.\nCost: %d time crystals, 1 for each cell and second." % [stasis_r, stasis_t, (3 * stasis_r * (stasis_r + 1) + 1) * stasis_t] + "\nNeeds the research item Stasis bombs and a spy made with 3 time crystals.", game.has(R.T.STASIS) and lvl >= 3)
	if game.has(R.T.STASIS) and lvl >= 3:
		_put(16, "Stasis: %d cells" % stasis_r, func() -> void: stasis_r = stasis_r % 4 + 1, "The radius of the next stasis bomb.")
		_put(17, "Stasis: %d s" % stasis_t, func() -> void: stasis_t = {2: 5, 5: 10, 10: 20, 20: 2}[stasis_t], "The duration of the next stasis bomb.")
	_put(3, "Stop", func() -> void: game.order(R.Do.STOP))
	_put(4, "Move", func() -> void: _target("Click where to go.", func() -> void: game.order(R.Do.MOVE, game.hover[0] * 17 + game.hover[1])))
	var cloak: bool = v[12] & R.CLOAKED != 0
	_put(5, "Cloak: " + ("on" if cloak else "off"), func() -> void: game.act(R.Op.FLAG, [0, 0 if cloak else 1] + ss), "Invisible for 1 time crystal a second.", game.has(R.T.CLOAKING) and lvl >= 1)
	_put(6, "Enemy control: " + ("yes" if v[25] else "no"), func() -> void: game.act(R.Op.FLAG, [1, 0 if v[25] else 1] + ss), "Yes: the spy does the work the enemy gives it, so the enemy notices nothing.")
	_put(7, "Sabotage: " + ("on" if v[26] else "off"), func() -> void: game.act(R.Op.FLAG, [2, 0 if v[26] else 1] + ss), "What the spy gathers for the enemy is destroyed.", game.has(R.T.SABOTAGE))
	_put(8, "Phase", func() -> void: _target("Click the place on the other side.", func() -> void: game.order(R.Do.PHASE, game.hover[0] * 17 + game.hover[1])), "Walks through walls and ground.", game.has(R.T.PHASING) and lvl >= 2)
	_put(9, "Inspect", func() -> void: game.order(R.Do.INSPECT), "Looks for enemy spies among the workers near it.")
	_put(10, "Convert", func() -> void: _target("Click an enemy unit or structure.", func() -> void:
		if game.hover_unit != 0: game.order(R.Do.CONVERT_UNIT, game.hover_unit)
		elif game.hover_bld != 0: game.order(R.Do.CONVERT_BLD, game.hover_bld, convert_t)), "The target changes sides, a structure for %d seconds at 1 time crystal a second from your time tower. Spies that go inside it then hold it against a conversion back." % convert_t)
	_put(15, "Converts %d s" % convert_t, func() -> void: convert_t = {15: 30, 30: 60, 60: 120, 120: 300, 300: 15}[convert_t], "How long the next converted structure stays yours, and its cost in time crystals.")
	_put(11, "Heal", func() -> void: _target("Click a unit of yours.", func() -> void:
		if game.hover_unit != 0: game.order(R.Do.HEAL, game.hover_unit)))
	_put(12, "Join spies", func() -> void:
		for i in ss.slice(1): game.order(R.Do.JOIN, id, 0, [i] as Array[int]), "Joins 2 or 3 spies into one: they convert 2.7 or 7.4 times as fast and keep the explosive of all.", ss.size() > 1)
	_put(13, "Sluice", func() -> void: _target("Click a sluice gate.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.TOGGLE, game.hover_bld)), "Opens or closes a sluice gate of the enemy.")
	_put(14, "Go inside", func() -> void: _target("Click a structure.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.ENTER, game.hover_bld)), "Also into a structure of an enemy that takes the spy for a worker: you see who is inside, and in a tower what the tower sees.")
	_put(18, "Leave", func() -> void: game.order(R.Do.LEAVE), "Comes out of the structure.")


func _structure_card() -> void:
	var id: int = game.chosen
	var all: Array = [id] + game.chosen_more
	var v: PackedInt32Array = game.blds[id].v
	var o: PackedInt32Array = game.own[id]
	var k := v[0]
	var produce := func(what: int, a := 0, b := 0, c := 0) -> void:
		var n := 5 if Input.is_key_pressed(KEY_SHIFT) else 1
		for i: int in all:
			game.act(R.Op.PRODUCE, [i, what, a, b, c, n])
	if v[8] == 1:
		match k:
			R.K.CENTER:
				_put(0, "Worker", func() -> void: produce.call(0), "Makes 1 worker in 12 s. Cost: 40 food. With Shift: 5." + ("" if _afford(R.WORKER) else "\n" + _lacks(R.WORKER)), true, Look.INK if _afford([40]) else Look.BAD)
			R.K.MELEE, R.K.MAGIC, R.K.RANGED:
				_put(0, R.TYPES[k - R.K.MELEE] + " soldier", func() -> void: produce.call(1), "Makes 1 soldier in 20 s. Cost: 60 food. With Shift: 5." + ("" if _afford(R.SOLDIER) else "\n" + _lacks(R.SOLDIER)), true, Look.INK if _afford([60]) else Look.BAD)
				_put(1, "Feeds the center: " + ("yes" if o[13] else "no"), func() -> void: game.act(R.Op.FEED, [id, 0 if o[13] else 1]), "Yes: new soldiers go through the tube into the combining center.", o[12] != 0)
			R.K.COMBINING:
				_put(0, "Combine …", func() -> void: open("combine"), "Orders units of several soldiers from the soldiers held here.")
				if v[15] == 1:
					var tower: bool = game.own.keys().any(func(b: int) -> bool: return game.blds.has(b) and game.blds[b].v[0] == R.K.TIME_TOWER and game.blds[b].v[8] == 1)
					_put(4, "Spy", func() -> void: produce.call(2, 0), "Cost: 100 food, 40 s. It sets charges, converts, heals, gathers and looks into structures.")
					for n in range(1, 5):
						_put(4 + n, "Spy, %d crystals" % n, func() -> void: produce.call(2, n), "Cost: 100 food and %d time crystals, 40 s. Needs a time tower, from which the spy draws its crystals.\n1: cloaking, 2: phasing, 3: stasis bombs, 4: warp explosions (each with its research)." % n, tower)
					_put(9, "Research", func() -> void: open("research"))
				else:
					_put(5, "Add university", func() -> void: game.act(R.Op.UPGRADE, [id]), "Cost: %s. Makes spies and allows more research at once." % R.cost_text(game.kinds[R.K.UNIVERSITY][1]), o[4] == 0)
			R.K.GRANARY:
				_put(0, "Farm +7 cells", func() -> void: game.act(R.Op.FARM, [id, 7, -1, 1]), "2 timber for each cell." + _need(R.T.STANDARD), game.has(R.T.STANDARD))
				_put(1, "Farm −7 cells", func() -> void: game.act(R.Op.FARM, [id, -7, -1, 1]), "", o[15] > 0)
				for m in 3:
					_put(5 + m, (["Standard", "Intensive", "Permaculture"][m]) + (" √" if o[16] == m else ""), func() -> void: game.act(R.Op.FARM, [id, 0, m, 1]), game.techs[R.T.STANDARD + m][1] + _need(R.T.STANDARD + m), game.has(R.T.STANDARD + m))
			R.K.GATE, R.K.SLUICE:
				for m in 3:
					_put(m, ["Closed", "Open", "Automatic"][m] + (" √" if o[5] == m else ""), func() -> void: game.act(R.Op.GATE, [m] + all), ["", "", "Opens for your own and allied units."][m], k == R.K.GATE or m < 2)
			R.K.PUMP:
				_put(0, "Pump from …", func() -> void: _target("Click the water to pump away.", func() -> void:
					var from: int = game.hover[0]
					_target("Click where the water goes.", func() -> void: game.act(R.Op.PUMP, [id, from, game.hover[0], o[21]]))), "Lifts water from one cell to another within 4 cells.")
				_put(1, "Burns timber: " + ("yes" if o[21] else "no"), func() -> void: game.act(R.Op.PUMP, [id, o[19], o[20], 0 if o[21] else 1]), "", game.has(R.T.WOOD_PUMP) and o[19] >= 0)
			R.K.MARKET:
				_put(0, "Trade", func() -> void: open("trade"))
			R.K.TIME_TOWER:
				_put(0, "Rewind", func() -> void: open("rewind"))
			R.K.TOWER:
				if v[13] == 0:
					_put(0, "Launchpad", func() -> void: game.act(R.Op.UPGRADE, [id]), "Cost: %s. The tower cannot fire while it builds gliders." % R.cost_text(game.kinds[R.K.LAUNCHPAD][1]) + _need(R.T.LAUNCHPAD), game.has(R.T.LAUNCHPAD) and o[4] == 0)
				else:
					for n in range(1, 7):
						_put(n - 1 if n < 6 else 9, "Glider for %d" % n, func() -> void: game.act(R.Op.GLIDER, [id, n]), "Cost: %d food, timber and metal." % (25 * n))
		if k in [R.K.TOWER, R.K.WALL, R.K.GATE]:
			var top := 3 if k == R.K.GATE else 40
			var cost: PackedInt32Array = game.bridge.tower_cost(o[2] + 1) if k != R.K.WALL else game.bridge.wall_cost(o[2] + 1, o[3])
			_put(10, "Raise by 1", func() -> void: game.act(R.Op.RAISE, [o[2] + 1, -1] + all), "To height %d; a structure of that height costs %s, and what stands is subtracted." % [o[2] + 1, R.cost_text(cost)], o[2] < top)
			if k == R.K.WALL:
				_put(11, "Deeper by 1", func() -> void: game.act(R.Op.RAISE, [o[2], o[3] + 1] + all), "Stops tunnels one level further down.")
				_put(12, "Whole wall", func() -> void: _whole_wall(id), "Selects every wall cell joined to this one.")
		if v[10] + v[11] + v[12] > 0 or _inside(id).size() > 0:
			_put(13, "All out", func() -> void:
				var ids: Array[int] = []
				for b: int in all:
					ids.append_array(_inside(b))
				game.order(R.Do.LEAVE, 0, 0, ids), "Everyone inside leaves.")
	_put(14, "Demolish" if v[8] == 1 else "Cancel site", func() -> void: _sure("Demolish %d structure%s?" % [all.size(), "" if all.size() == 1 else "s"], func() -> void: game.act(R.Op.DEMOLISH, all)), "Its rubble keeps part of the stone and metal." if v[8] == 1 else "Returns what was paid.")


func _whole_wall(id: int) -> void:
	var seen := {id: true}
	var next: Array[int] = [id]
	while not next.is_empty() and seen.size() < 300:
		var b: int = next.pop_back()
		for d in 6:
			var c: int = game.bridge.neighbour(game.blds[b].v[2], d)
			var n: int = game.bridge.on(c) if c >= 0 else 0
			if n != 0 and not seen.has(n) and game.own.has(n) and game.blds.has(n) and game.blds[n].v[0] == R.K.WALL:
				seen[n] = true
				next.append(n)
	game.chosen_more.assign(seen.keys().filter(func(x: int) -> bool: return x != id))


func _inside(id: int) -> Array[int]:
	var out: Array[int] = []
	var o: PackedInt32Array = game.own.get(id, PackedInt32Array())
	if o.size() < 34:
		# A spy inside an enemy structure shows the people in it.
		for u: int in game.units:
			var v: PackedInt32Array = game.units[u].v
			if v[11] == id and v[12] & (R.HIDDEN | R.ON_TOP):
				out.append(u)
		return out
	var i := 31
	i += 1 + o[i] * 5
	if i < o.size():
		for j in o[i]:
			out.append(o[i + 1 + j])
	return out


# ---- the selection ----

func _middle() -> void:
	var text := ""
	var part := -1.0
	var ids: Array[int] = game.selection
	var pk := ""
	var qk := ""
	var ek := ""
	if not game.tool.is_empty():
		text = tool_text
	elif ids.size() == 1:
		text = _unit_text(ids[0])
		part = game.units[ids[0]].v[5] / 100.0
	elif ids.size() > 1:
		var g := {}
		for i in ids:
			var v: PackedInt32Array = game.units[i].v
			var n: String = R.army_name(v[2], v[3], v[4]) if v[1] == 1 else ["Worker", "", "Spy", "Mutant", "Carrier"][v[1]]
			if not g.has(n):
				g[n] = []
			g[n].append(i)
		text = "[b]%d units[/b]" % ids.size()
		pk = str(g)
		if pk != people_key:
			_empty(people)
			for n: String in g:
				people.add_child(Look.button("%d × %s" % [g[n].size(), n], func() -> void:
					var pick: Array[int] = []
					pick.assign(g[n])
					game.choose(pick.filter(func(i: int) -> bool: return game.units.has(i))), "Selects only these.", 12))
	elif game.chosen != 0 and game.blds.has(game.chosen):
		var v: PackedInt32Array = game.blds[game.chosen].v
		text = _structure_text(game.chosen)
		part = float(v[6]) / maxf(1, v[7])
		if game.own.has(game.chosen):
			var o: PackedInt32Array = game.own[game.chosen]
			var n: int = o[31]
			# The progress is not part of the key: buttons that are made again while the mouse
			# holds one lose the click.
			qk = "%d" % game.chosen
			for i in n:
				qk += str(o.slice(32 + 5 * i, 36 + 5 * i))
			if n > 0:
				qk += "."
			else:
				qk = ""
			if qk != queue_key:
				_empty(queue_row)
				for i in n:
					queue_row.add_child(_at_once(Look.button(_item(o, i), func() -> void: game.act(R.Op.UNQUEUE, [game.chosen, i]), "A click takes it off the queue and returns its cost.", 12)))
			if n > 0:
				queue_bar.value = o[36]
				var b: Button = queue_row.get_child(0)
				var t := "%s  %d %%" % [_item(o, 0), o[36]] if o[36] > 0 else _item(o, 0)
				if b.text != t:
					b.text = t
				if o[36] == 0:
					var wait := _waits(o)
					if wait != "":
						text += "\n[color=#ffd16b]%s[/color]" % wait
			var inside := _inside(game.chosen)
			pk = str(inside)
			if pk != people_key:
				_empty(people)
				for u in inside:
					if game.units.has(u):
						var w: PackedInt32Array = game.units[u].v
						var s: String = "Worker" if w[1] == 0 else ("Spy" if w[1] == 2 else R.army_name(w[2], w[3], w[4]))
						people.add_child(_at_once(Look.button("%s %d %%" % [s, w[5]], func() -> void: game.order(R.Do.LEAVE, 0, 0, [u] as Array[int]), "Click sends it out.", 12)))
	elif game.chosen_job != 0 and game.table(R.It.JOB).has(game.chosen_job):
		text = _job_text(game.table(R.It.JOB)[game.chosen_job])
	elif inspected != 0 and game.units.has(inspected):
		text = _unit_text(inspected)
		part = game.units[inspected].v[5] / 100.0
	else:
		text = _ground_text()
	if pk == "" and people_key != "":
		_empty(people)
	if qk == "" and queue_key != "":
		_empty(queue_row)
	people_key = pk
	queue_key = qk
	extra_key = ek
	info.text = text
	queue_bar.visible = qk != "" and queue_bar.value > 0.0
	bar.visible = part >= 0.0
	bar.value = part * 100.0


# These buttons are made again when an item is finished, so they act when they are pressed.
func _at_once(b: Button) -> Button:
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	return b


func _item(o: PackedInt32Array, i: int) -> String:
	var q := o.slice(32 + 5 * i, 37 + 5 * i)
	return ["Worker", "Soldier", "Spy %d" % q[1], R.army_name(q[1], q[2], q[3])][q[0]]


# Why the first item of a queue does not start.
func _waits(o: PackedInt32Array) -> String:
	var n := [o[33], o[34], o[35]]
	var cost: Array = [R.WORKER, R.SOLDIER, R.SPY + [n[0]], R.merge_cost(n)][o[32]]
	if not _afford(cost):
		return "Waits. " + _lacks(cost)
	if o[32] == 3:
		for t in 3:
			if o[9 + t] < n[t]:
				return "Waits for %d more %s." % [n[t] - o[9 + t], R.TYPES[t]]
	elif game.me[10] >= game.me[11]:
		return "Waits for housing: city centers and towers house people."
	return ""


func _job_text(v: PackedInt32Array) -> String:
	var n := 0
	for i in range(5, v.size(), 2):
		for l in 15:
			n += v[i] >> l & 1
	return "[b]%s[/b]\n%s left. Workers take this up by themselves; a right click on it sends the selected ones." % ["Fill" if v[0] == 1 else "Dig", many(n, "prism")]


# ---- what the mouse rests on ----

# The facts about the unit or structure under the mouse: the first line is its name.
func facts() -> Array:
	if game.hover_unit != 0 and game.units.has(game.hover_unit):
		var v: PackedInt32Array = game.units[game.hover_unit].v
		var own: bool = v[0] == game.player and v.size() > 31
		var out := [R.army_name(v[2], v[3], v[4]) if v[1] == 1 else ["Worker", "", "Spy", "Mutant", "Trade carrier"][v[1]]]
		if v[0] != game.player:
			out.append(_owner(v[0]))
		out.append("Hit points %d / %d" % [v[29], v[30]] if own else "Hit points %d %%" % v[5])
		if v[1] < 3:
			out.append("Cost " + R.cost_text(R.unit_cost(v[1], [v[2], v[3], v[4]])))
		if own:
			out.append(R.ORDERS.get(v[19], "Works"))
		return out
	if game.hover_bld != 0 and game.blds.has(game.hover_bld):
		var v: PackedInt32Array = game.blds[game.hover_bld].v
		var out := [game.kinds[v[0]][0].capitalize()]
		if v[1] != game.player:
			out.append(_owner(v[1]))
		out.append("Hit points %d / %d" % [v[6], v[7]])
		if v[0] in [R.K.TOWER, R.K.WALL, R.K.GATE]:
			out.append("Height %d%s" % [v[4], ", depth %d" % v[5] if v[0] == R.K.WALL else ""])
		var c: PackedInt32Array = game.kinds[v[0]][1]
		if v[0] in [R.K.TOWER, R.K.GATE]:
			c = game.bridge.tower_cost(maxi(1, v[4]))
		elif v[0] == R.K.WALL:
			c = game.bridge.wall_cost(maxi(1, v[4]), v[5])
		out.append("Cost " + R.cost_text(c))
		if v[8] == 0:
			var o: PackedInt32Array = game.own.get(game.hover_bld, PackedInt32Array())
			out.append("Under construction" + (", %d %%" % o[1] if o.size() > 1 else ""))
		return out
	return []


func _owner(p: int) -> String:
	if p > 7 or p < 0:
		return "Belongs to nobody"
	return "%s, %s" % [player_name(p), "enemy" if game.hostile(p) else ["enemy", "neutral", "ally"][game.table(R.It.PLAYER)[p][4]]]


# The groups that hold something: a click selects one, a second click goes there.
func _groups() -> void:
	var parts := []
	for i in 8:
		var n: int = game.group_units(i).size()
		var m: int = game.group_blds(i).size()
		if n + m > 0:
			parts.append([i, "%s  %d" % [Settings.key_name(KEY_F1 + i), n if n > 0 else m]])
	var k := str(parts)
	if k == group_key:
		return
	group_key = k
	# Buttons are kept where they are: only the text changes while a group loses units.
	while group_row.get_child_count() > parts.size():
		var last := group_row.get_child(-1)
		group_row.remove_child(last)
		last.queue_free()
	for j in parts.size():
		if j >= group_row.get_child_count():
			var b := Look.button("", func() -> void: game.group_key(group_row.get_child(j).get_meta("group"), false), "A click selects the group, a second click moves the view there.", 12)
			group_row.add_child(b)
		group_row.get_child(j).text = parts[j][1]
		group_row.get_child(j).set_meta("group", parts[j][0])


func _empty(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


func _unit_text(id: int) -> String:
	var v: PackedInt32Array = game.units[id].v
	var own: bool = v[0] == game.player
	var name: String = R.army_name(v[2], v[3], v[4]) if v[1] == 1 else ["Worker", "", "Spy", "Mutant", "Trade carrier"][v[1]]
	var t := "[b]%s[/b]  %s" % [name, "" if own else player_name(v[0]) if v[0] < 8 else "belongs to nobody"]
	if own and v.size() > 31:
		t += "\n%s%s" % [R.ORDERS.get(v[19], "Works"), ", %d more orders" % v[21] if v[21] > 0 else ""]
		t += "   Hit points %d / %d" % [v[29], v[30]]
		if v[1] == 1:
			t += "   Range %d" % v[31]
		if v[12] & R.CARRIES:
			t += "   Carries " + (R.RES[v[18]].to_lower() if v[18] < 5 else "soil")
		if v[1] == 2:
			t += "\nExplosive %d prisms   Time crystals %d   Spies in one %d" % [v[22], v[23], v[24]]
			t += "\nThe enemy sees this spy as its own worker."
		if v[12] & R.FLIES:
			t += "\nHeight %d levels" % v[16]
	else:
		t += "\nHit points %d %%" % v[5]
	return t


func _structure_text(id: int) -> String:
	var v: PackedInt32Array = game.blds[id].v
	var t := "[b]%s[/b]  %s" % [game.kinds[v[0]][0].capitalize(), "" if v[1] == game.player else player_name(v[1])]
	if game.chosen_more.size() > 0:
		t += "  and %d more" % game.chosen_more.size()
	t += "   Hit points %d / %d" % [v[6], v[7]]
	if v[8] == 1:
		t += "   " + ("[color=#ff7755]Critical[/color]" if v[6] * 3 < v[7] else ("[color=#ffcc66]Compromised[/color]" if v[6] * 3 <= v[7] * 2 else "Stable"))
	if v[0] in [R.K.TOWER, R.K.WALL, R.K.GATE]:
		t += "   Height %d" % v[4]
		if v[0] == R.K.WALL:
			t += ", depth %d" % v[5]
	var o: PackedInt32Array = game.own.get(id, PackedInt32Array())
	if o.size() < 34:
		return t
	if v[8] == 0 or o[2] > v[4] or o[3] > v[5] or o[4] != 0:
		t += "\nUnder construction: %d %%" % o[1]
		if o[0] == 0:
			t += "   Waits for %s" % R.cost_text(o.slice(24, 28))
		else:
			t += "   A worker does the work; a right click with a worker helps."
	if o[7] & 1:
		t += "\n[color=#ff8866]Flooded: it does not work.[/color]"
	match v[0]:
		R.K.COMBINING:
			t += "\nSoldiers held: %d Melee, %d Magic, %d Ranged" % [o[9], o[10], o[11]]
		R.K.TOWER:
			t += "\nRoom for %d soldiers. Soldiers inside shoot further with every level of height." % o[22]
			var g := _gliders(id)
			if v[13] == 1:
				t += "\nGliders ready: %s%s" % [", ".join(g) if not g.is_empty() else "none", "   Next: %d %%" % o[18] if o[17] > 0 else ""]
		R.K.GRANARY:
			t += "\nFarm: %d of %d cells" % [o[14], o[15]]
		R.K.TIME_TOWER:
			t += "\nTime crystals in this tower: %d" % o[8]
		R.K.CENTER, R.K.MELEE, R.K.MAGIC, R.K.RANGED:
			t += "\nA right click on the map sets the rally point."
			if v[0] != R.K.CENTER and v[8] == 1 and o[12] == 0:
				t += "\nNo tube: only a barracks on a space of a combining center gets one. Send its soldiers there with Go inside."
	return t


func _gliders(id: int) -> Array:
	var o: PackedInt32Array = game.own[id]
	var i := 31
	i += 1 + o[i] * 5
	i += 1 + o[i]
	var out := []
	if i < o.size():
		for j in o[i]:
			out.append("for %d" % o[i + 1 + j])
	return out


func _ground_text() -> String:
	if game.hover.size() != 3:
		return ""
	var c: PackedInt32Array = game.bridge.cell(game.hover[0])
	if c[0] == 0:
		return "Unknown ground"
	var names := {0: "open", 1: "soil", 2: "stone", 3: "metal ore", 4: "time crystal", 5: "masonry", 6: "unknown", 7: "rubble"}
	var top := c[1]
	var t := "Level %+d: %s" % [top - 7, names.get(c[10 + maxi(1, top)], "soil")]
	if game.land.style != 0:
		t = "Level %+d: %s" % [game.land.high() - 7, names.get(c[11 + game.land.high()], "soil")]
	if c[5] > 0:
		t += "   Tree"
	if c[6] > 0:
		t += "   Berries: %d food" % c[6]
	if c[2] != 0:
		t += "   Water"
	if c[7] != 0:
		t += "   Mud"
	if c[9] < 8:
		t += "   Zone of %s" % player_name(c[9])
	return t + "\nNothing is selected: the card on the right builds. Workers take new sites by themselves."


# ---- windows ----

func close() -> void:
	if window != null:
		window.queue_free()
		window = null
	window_name = ""


func _open(name: String, title: String, body: Control) -> void:
	close()
	var p := PanelContainer.new()
	p.add_child(Look.column([Look.row([Look.label(title, 20), Look.space(), Look.button("Close", close)]), body], 12))
	_centre(p, name)


func _centre(p: Control, name: String) -> void:
	window = p
	window_name = name
	root.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH


func open(name: String) -> void:
	if window_name == name:
		close()
		return
	if game.me.size() < 37 and name != "help":
		return
	match name:
		"results":
			_results()
		"research":
			_research()
		"trade":
			_trade()
		"players":
			_players()
		"workers":
			_workers()
		"rewind":
			_rewind()
		"combine":
			_combine()
		"help":
			_open("help", "How to play", Help.page(minf(560.0, get_window().get_visible_rect().size.y - 190.0)))


# A paused match takes no orders, so the pause of the player ends first.
func _give_up() -> void:
	if game.status[0] >= 0:
		game.act(R.Op.RESUME, [])
	game.act(R.Op.SURRENDER, [])


func _sure(text: String, act: Callable) -> void:
	_open("sure", text, Look.row([Look.button("Yes", func() -> void: close(); act.call(), "", 17), Look.button("No", close, "", 17)], 12))


func _research() -> void:
	tech_buttons.clear()
	var cols := []
	var heads := ["Structures", "Farming", "Forestry", "Mining and water", "Spies"]
	for b in 5:
		var items: Array = [Look.label(heads[b], 16, Look.GOLD)]
		var cells := GridContainer.new()
		cells.columns = 2 if b == 0 else 1
		for i in game.techs.size():
			if game.techs[i][4] == b:
				var x := Look.button(game.techs[i][0], _tech.bind(i), "", 14)
				x.custom_minimum_size = Vector2(168, 34)
				tech_buttons[i] = x
				cells.add_child(x)
		items.append(cells)
		cols.append(Look.column(items))
	_open("research", "Research", Look.column([Look.row(cols, 8),
		Look.text("A click starts an item, with everything it needs before it. A second click stops it and returns its cost. Each city center researches 1 item until the first university stands; after that each university does.", 1000)]))
	_mark_techs()


func _tech(i: int) -> void:
	if game.has(i):
		return
	var on := false
	var s := _tech_state()
	on = s.now.has(i) or s.queue.has(i)
	game.act(R.Op.UNRESEARCH if on else R.Op.RESEARCH, [i])
	game.sound.play("click")


func _tech_state() -> Dictionary:
	var me: PackedInt32Array = game.me
	var out := {now = {}, queue = {}}
	if me.size() < 44:
		return out
	var i := 42
	for j in me[i]:
		out.now[me[i + 1 + 2 * j]] = me[i + 2 + 2 * j]
	i += 1 + 2 * me[i]
	for j in me[i]:
		out.queue[me[i + 1 + j]] = j + 1
	return out


func _mark_techs() -> void:
	var s := _tech_state()
	for i: int in tech_buttons:
		var b: Button = tech_buttons[i]
		var t: Array = game.techs[i]
		var need := []
		for p: int in t[5]:
			if not game.has(p):
				need.append(game.techs[p][0])
		b.text = t[0]
		var col := Look.INK
		if game.has(i):
			col = Look.GOOD
			b.text += " √"
		elif s.now.has(i):
			col = Look.GOLD
			b.text += "  %d %%" % s.now[i]
		elif s.queue.has(i):
			col = Color(0.65, 0.85, 1.0)
			b.text += "  (%d.)" % s.queue[i]
		elif not need.is_empty():
			col = Color(0.55, 0.60, 0.67)
		b.add_theme_color_override("font_color", col)
		b.tooltip_text = "%s\nCost: %s, %d s%s" % [t[1], R.cost_text(t[2]), t[3], "\nNeeds: " + ", ".join(need) if not need.is_empty() else ""]


func _trade() -> void:
	var names := R.RES.slice(0, 4)
	quote_label = Look.label("", 15, Look.GOLD)
	var swap := Look.row([Look.label("Give"), Look.spin(trade.amount, 10, 2000, 10, func(v: int) -> void: trade.amount = v; _quote()),
		Look.pick(names, trade.give, func(i: int) -> void: trade.give = i; _quote()), Look.label("for"),
		Look.pick(names, trade.get, func(i: int) -> void: trade.get = i; _quote()), quote_label,
		Look.button("Swap", func() -> void: game.act(R.Op.SWAP, [trade.give, trade.amount, trade.get]); _quote())])
	var rows := [Look.label("The market that belongs to no player", 16, Look.GOLD),
		Look.label("Prices rise when many buy and fall when many sell. It needs a market of yours.", 13, Look.DIM), swap]
	if game.has(R.T.BLACK):
		var black: PackedInt32Array = game.me.slice(21, 25)
		var get := [1]
		var pay := [2]
		var n := [100]
		rows += [Look.label("Black market: what your saboteurs gathered: %s" % R.cost_text(black), 16, Look.GOLD),
			Look.row([Look.label("Buy"), Look.spin(100, 10, 2000, 10, func(v: int) -> void: n[0] = v), Look.pick(names, 1, func(i: int) -> void: get[0] = i), Look.label("with"),
				Look.pick(names, 2, func(i: int) -> void: pay[0] = i), Look.button("Buy", func() -> void: game.act(R.Op.BLACK, [pay[0], get[0], n[0]]))])]
	rows.append(Look.label("Trade with a player", 16, Look.GOLD))
	var who := []
	var ids := []
	for p: int in game.table(R.It.PLAYER):
		if p != game.player and game.table(R.It.PLAYER)[p][0] == 1:
			who.append(player_name(p))
			ids.append(p)
	if not ids.is_empty():
		offer.to = ids[0]
		var g := [Look.label("I give")]
		var a := [Look.label("I ask")]
		for i in 5:
			for side: Array in [[g, "give"], [a, "ask"]]:
				var l := Look.label(R.RES[i], 13, R.RES_COL[i])
				side[0].append(l)
				side[0].append(Look.spin(0, 0, 2000, 10, func(v: int) -> void: offer[side[1]][i] = v))
		offer.give = [0, 0, 0, 0, 0]
		offer.ask = [0, 0, 0, 0, 0]
		rows += [Look.row([Look.label("To"), Look.pick(who, 0, func(i: int) -> void: offer.to = ids[i])]), Look.row(g, 4), Look.row(a, 4),
			Look.button("Make the offer", func() -> void: game.act(R.Op.OFFER, [offer.to] + offer.give + offer.ask), "Carriers bring the goods from market to market; enemies can attack them. An offer ends after 60 seconds.")]
	for id: int in game.table(R.It.OFFER):
		var v: PackedInt32Array = game.table(R.It.OFFER)[id]
		var text := "%s gives %s and asks %s" % [player_name(v[0]), _five(v.slice(3, 8)), _five(v.slice(8, 13))]
		var row := [Look.label(text, 14)]
		if v[1] == game.player:
			row.append(Look.button("Accept", func() -> void: game.act(R.Op.ACCEPT, [id]); open("trade")))
		row.append(Look.button("Refuse" if v[1] == game.player else "Withdraw", func() -> void: game.act(R.Op.REFUSE, [id]); open("trade")))
		rows.append(Look.row(row))
	_open("trade", "Trade", Look.column(rows, 8))
	_quote()


func _five(v: PackedInt32Array) -> String:
	return R.cost_text(Array(v))


func _quote() -> void:
	if quote_label == null or not is_instance_valid(quote_label):
		return
	game.ask(1, [trade.give, trade.amount, trade.get], func(v: PackedInt32Array, t: String) -> void:
		if is_instance_valid(quote_label):
			quote_label.text = "= %d" % v[0] if v.size() > 0 else t)


func _players() -> void:
	var rows := []
	for p: int in game.table(R.It.PLAYER):
		var v: PackedInt32Array = game.table(R.It.PLAYER)[p]
		var dot := ColorRect.new()
		dot.color = Art.owner_colour(p)
		dot.custom_minimum_size = Vector2(18, 18)
		var n := Look.label("%s%s%s" % [player_name(p), "" if v[1] == 0 else " (computer)", "" if v[0] == 1 else " – out"], 15)
		n.custom_minimum_size.x = 230
		var row := [dot, n]
		if p != game.player and v[0] == 1:
			row.append(Look.label("In force: " + ["enemy", "neutral", "ally"][v[4]], 14, [Look.BAD, Look.DIM, Look.GOOD][v[4]]))
			row.append(Look.label("   You choose"))
			row.append(Look.pick(["enemy", "neutral", "ally"], v[2], func(i: int) -> void: game.act(R.Op.STANCE, [p, i])))
			row.append(Look.label("   " + ["enemy", "neutral", "ally"][v[3]] + " toward you", 14, Look.DIM))
		if p != game.player and v[1] == 0:
			row.append(Look.button("Show messages" if quiet.has(p) else "Hide messages", func() -> void:
				if quiet.has(p):
					quiet.erase(p)
				else:
					quiet[p] = true
				_again("players")))
		rows.append(Look.row(row))
	rows.append(Look.label("The lower of both choices is in force. A choice for a lower level takes effect after 60 seconds.", 13, Look.DIM))
	if game.has(R.T.INTELLIGENCE):
		rows.append(Look.label("Intelligence: enemy units seen", 16, Look.GOLD))
		var need := [0, 0, 0]
		var list := []
		for id: int in game.table(R.It.INTEL):
			var v: PackedInt32Array = game.table(R.It.INTEL)[id]
			list.append("%d × %s (%s ago)" % [v[3], R.army_name(v[0], v[1], v[2]), R.clock(v[4])])
			# Each type beats the next: ranged beats melee, melee beats magic, magic beats ranged.
			need[2] += v[0] * v[3]
			need[0] += v[1] * v[3]
			need[1] += v[2] * v[3]
		rows.append(Look.label("\n".join(list.slice(0, 14)) if not list.is_empty() else "None yet.", 14))
		if not list.is_empty():
			rows.append(Look.label("Recommended against them: %d Melee, %d Magic, %d Ranged" % need, 15, Look.GOOD))
	_open("players", "Players", Look.column(rows, 8))


func _workers() -> void:
	var me: PackedInt32Array = game.me
	var order: Array = Array(me.slice(30, 37))
	var off := me[20]
	# How many workers do each kind of work now.
	var busy := [0, 0, 0, 0, 0, 0, 0]
	for id: int in game.units:
		var v: PackedInt32Array = game.units[id].v
		if v[0] == game.player and v[1] == 0 and v.size() > 19:
			var k: int = {26: 0, 27: 0, 28: 1, 29: 1, 20: 2, 25: 2, 21: 3, 31: 3, 32: 3, 22: 4, 23: 5, 24: 6}.get(v[19], -1)
			if k >= 0:
				busy[k] += 1
	var rows := [Look.text("Workers without an order build and dig first, then gather what is lowest in your stores. This list decides between equal needs and between resources that open work waits for. Work without a mark gets no worker. A worker keeps gathering until you press the button below, or until a site waits for a builder.", 480)]
	for i in 7:
		var w: int = order[i]
		var on := CheckBox.new()
		on.text = WORKS[w]
		on.focus_mode = Control.FOCUS_NONE
		on.custom_minimum_size.x = 200
		on.button_pressed = off >> w & 1 == 0
		on.toggled.connect(func(_x: bool) -> void:
			game.act(R.Op.OFF, [off ^ 1 << w])
			_again("workers"))
		var up := Look.button("Up", func() -> void:
			if i > 0:
				order[i] = order[i - 1]
				order[i - 1] = w
				game.act(R.Op.PRIORITY, order)
				_again("workers"))
		var down := Look.button("Down", func() -> void:
			if i < 6:
				order[i] = order[i + 1]
				order[i + 1] = w
				game.act(R.Op.PRIORITY, order)
				_again("workers"))
		rows.append(Look.row([Look.label("%d." % (i + 1)), on, up, down, Look.label("   %s now" % many(busy[w], "worker"), 14, Look.INK if busy[w] > 0 else Look.DIM)]))
	var all: Array[int] = []
	for id: int in game.units:
		if game.units[id].v[0] == game.player and game.units[id].v[1] == 0:
			all.append(id)
	rows.append(Look.button("Send one worker to the first work of the list", func() -> void: game.act(R.Op.SWITCH, []), "An idle worker, or the automatic worker that has brought the least. It stays at this work until it gets another order."))
	rows.append(Look.button("Every worker takes up automatic work", func() -> void: game.order(R.Do.RELEASE, 0, 0, all)))
	_open("workers", "Work of the workers", Look.column(rows, 6))


func _again(name: String) -> void:
	await get_tree().create_timer(0.35).timeout
	if window_name == name:
		close()
		open(name)


func _rewind() -> void:
	var me: PackedInt32Array = game.me
	var most := mini(me[4], me[19])
	if most <= 0:
		note("A rewind needs a time tower and time crystals.")
		return
	var s := HSlider.new()
	s.min_value = 1
	s.max_value = most
	s.value = mini(30, most)
	s.custom_minimum_size.x = 460
	s.focus_mode = Control.FOCUS_NONE
	var l := Look.label("", 17)
	var show := func(v: float) -> void: l.text = "Back by %s for %d time crystals" % [R.clock(int(v)), int(v)]
	s.value_changed.connect(show)
	show.call(s.value)
	_open("rewind", "Turn the match back", Look.column([
		Look.label("The whole match returns to the earlier moment. Every player sees what happened since then once more,\nand may give other orders from there on. Your crystals stay spent.", 14, Look.DIM), l, s,
		Look.button("Rewind", func() -> void: game.act(R.Op.REWIND, [int(s.value)]); close(), "", 18)], 10))


func _combine() -> void:
	var id: int = game.chosen
	if not game.own.has(id):
		return
	var o: PackedInt32Array = game.own[id]
	var n := [1, 1, 1]
	var l := Look.label("", 17)
	var spins := []
	var go := Look.button("Order", func() -> void: pass, "", 17)
	var show := func() -> void:
		var k: int = n[0] + n[1] + n[2]
		l.text = "%s\nCost: %s" % [R.army_name(n[0], n[1], n[2]) if k > 0 else "No soldiers", R.cost_text([k * 10, k * 10 + (30 if n.min() > 0 else 0), 0, k * 10])]
		go.disabled = k < 1 or k > 6
	for t in 3:
		spins.append(Look.label(R.TYPES[t], 15, [Art.YELLOW, Art.MAGENTA, Art.CYAN][t]))
		spins.append(Look.spin(n[t], 0, 6, 1, func(v: int) -> void: n[t] = v; show.call()))
	go.pressed.connect(func() -> void: game.act(R.Op.PRODUCE, [id, 3, n[0], n[1], n[2], 1]))
	show.call()
	_open("combine", "Combine soldiers", Look.column([
		Look.label("Held in this center: %d Melee, %d Magic, %d Ranged. Barracks joined by a tube send their new soldiers here." % [o[9], o[10], o[11]], 14, Look.DIM),
		Look.row(spins), l, go], 10))


func open_designer(spy: int) -> void:
	if window_name == "designer":
		close()
		return
	close()
	designer = Designer.new()
	designer.closed.connect(close)
	designer.use.connect(func(d: Dictionary, mode: int, secs: int, warp: bool) -> void:
		charge_set = {mode = mode, secs = secs, warp = warp}
		close()
		take_design(spy, d))
	_centre(designer, "designer")
	var room := 343
	var warp := false
	if spy != 0 and game.units.has(spy):
		room = game.units[spy].v[22]
		warp = game.has(R.T.WARP) and game.units[spy].v[23] >= 4
	designer.setup(spy != 0, room, warp, game.has(R.T.SHAPED))
	if Designs.last != "":
		designer.open(Designs.last)
	else:
		designer.open("Ball")


func take_design(spy: int, d: Dictionary) -> void:
	if spy == 0 or not game.units.has(spy):
		return
	game.start_tool({kind = "charge", spy = spy, name = d.name, shape = d.prisms, room = game.units[spy].v[22], up = 0,
		mode = charge_set.mode, secs = charge_set.secs, warp = charge_set.warp})


func pause_menu() -> void:
	if window_name == "menu":
		close()
		return
	var wide := func(b: Button) -> Button:
		b.custom_minimum_size = Vector2(0, 36)
		return b
	var items: Array = [wide.call(Look.button("Back to the match (Esc)", close, "", 17))]
	if game.started and not finished:
		items.append(wide.call(Look.button("Go on (%s)" % Settings.key_name(KEY_F10) if game.status[0] >= 0 else "Pause (%s)" % Settings.key_name(KEY_F10),
			func() -> void: game.act(R.Op.RESUME if game.status[0] >= 0 else R.Op.PAUSE, []); close(), "", 17)))
	if hosting and game.started:
		items.append(wide.call(Look.button("Save the match", func() -> void: save_match.emit(); close(), "", 17)))
	items += [wide.call(Look.button("How to play", func() -> void: open("help"), "", 17)),
		wide.call(Look.button("Settings", settings, "", 17))]
	if game.started:
		var seats: Dictionary = game.table(R.It.PLAYER)
		if seats.values().filter(func(v: PackedInt32Array) -> bool: return v[1] == 0).size() <= 1 and hosting:
			items.append(Look.row([Look.label("Speed without other people"), Look.space(), Look.pick(["× 1", "× 2", "× 4", "× 8"], pace, func(i: int) -> void:
				pace = i
				game.bridge.pace([1, 2, 4, 8][i]))]))
		items.append(Look.row([Look.label("My seat is played by"), Look.space(), Look.pick(["me", "the computer"],
			mini(1, seats.get(game.player, PackedInt32Array([0, 0]))[1]), func(i: int) -> void: game.act(R.Op.AUTO, [i]))]))
		if finished:
			items.append(wide.call(Look.button("Numbers of the match", func() -> void: open("results"), "", 17)))
		else:
			items.append(wide.call(Look.button("Give up", func() -> void: _sure("Give up the match?", func() -> void: _give_up()), "", 17)))
	items.append(wide.call(Look.button("Main menu", _leave, "", 17)))
	var v := Look.column(items, 8)
	v.custom_minimum_size.x = 420
	_open("menu", "Menu", v)


# A match that is still running can be saved on the way out.
func _leave() -> void:
	if finished or stopped or not game.started:
		leave.emit()
		return
	var row := []
	if hosting:
		row.append(Look.button("Save and leave", func() -> void:
			game.saved.connect(func(_b: PackedByteArray) -> void: leave.emit(), CONNECT_ONE_SHOT | CONNECT_DEFERRED)
			save_match.emit(), "", 17))
	row += [Look.button("Leave" if not hosting else "Leave without saving", func() -> void: leave.emit(), "", 17), Look.button("Stay", close, "", 17)]
	_open("leave", "Leave the match?", Look.row(row, 12))


func settings() -> void:
	_open("settings", "Settings", Look.column([Settings.page(get_window(), func(i: int) -> void:
			Quality.use(i, get_viewport(), game.sun, game.env)
			game.land.solid = i > 0,
		func(x: bool) -> void:
			guide_on = x
			guide_t = 1.0),
		Look.row([Look.button("Keys …", func() -> void: _open("keys", "Keys", Settings.keys_page())), Look.space(), Look.button("Back", pause_menu)])], 14))


# ---- the end of the match ----

const COLUMNS := ["People", "Workers", "Soldiers", "Structures", "Ground", "In store", "Research", "Units lost", "Structures lost"]
const CURVES := [0, 2, 3, 4, 5, 7]


func _results() -> void:
	game.ask(2, [], func(v: PackedInt32Array, _t: String) -> void: _show_results(v))


func _show_results(v: PackedInt32Array) -> void:
	if v.size() < 3 or v[0] == 0:
		return
	var people := v[0]
	var wide := v[1]
	var times := []
	var rows := []           # for each player, for each column, the numbers over time
	for p in people:
		var a := []
		for c in wide:
			a.append([])
		rows.append(a)
	var i := 3
	for k in v[2]:
		times.append(v[i] / 20)
		for p in people:
			for c in wide:
				rows[p][c].append(v[i + 1 + p * wide + c])
		i += 1 + people * wide
	# Before the end a player sees only its own numbers.
	var who: Array = range(people).filter(func(p: int) -> bool: return not times.is_empty() and rows[p][0][-1] >= 0)
	var chart := Chart.new()
	var pick := func(c: int) -> void:
		chart.show_lines(times, who.map(func(p: int) -> Dictionary: return {name = player_name(p), col = Art.owner_colour(p), v = rows[p][c]}))
	var grid := GridContainer.new()
	grid.columns = 2 + COLUMNS.size()
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 6)
	for t: String in ["", "Player"] + COLUMNS:
		var h := Look.label(t, 13, Look.DIM)
		if t != "Player":
			h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(h)
	for p: int in who:
		var dot := ColorRect.new()
		dot.color = Art.owner_colour(p)
		dot.custom_minimum_size = Vector2(8, 22)
		grid.add_child(dot)
		var q: PackedInt32Array = game.table(R.It.PLAYER).get(p, PackedInt32Array([1, 0, 0, 0, 0, 0]))
		grid.add_child(Look.label(player_name(p) + (", won" if q[5] == 1 else (", out" if q[0] == 0 else "")), 15, Look.GOLD if q[5] == 1 else Look.INK))
		for c in COLUMNS.size():
			# What a player lost adds up; of the rest the table shows the highest value.
			var n: int = rows[p][c][-1] if c >= 7 else rows[p][c].max()
			var l := Look.label(str(n), 15)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			grid.add_child(l)
	var tabs := []
	var group := ButtonGroup.new()
	for c: int in CURVES:
		var b := Look.button(COLUMNS[c], pick.bind(c), "", 13)
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = c == 0
		tabs.append(b)
	pick.call(0)
	var over: bool = game.status[4] == 1
	var won: bool = game.table(R.It.PLAYER).get(game.player, [0, 0, 0, 0, 0, 0])[5] == 1
	var note_ := "The table shows the highest value of each column, and everything that was lost." + ("" if over else " The numbers of the others show when the match is over.")
	var ends := [Look.button("Watch the map" if over else "Keep watching", close, "", 17), Look.space()]
	if hosting:
		ends.append(Look.button("Play again", func() -> void: again.emit(), "Starts a new match with the same choices.", 17))
	ends.append(Look.button("Main menu", _leave if not over else func() -> void: leave.emit(), "", 17))
	_open("results", "Victory" if won else ("Defeat" if game.me[17] == 0 or over else "The match so far"),
		Look.column([Look.label("Length of the match: %s" % R.clock(game.status[6]), 14, Look.DIM), grid, Look.label(note_, 13, Look.DIM), Look.row(tabs), chart, Look.row(ends, 10)], 10))


func _chat_sent(text: String) -> void:
	chat_box.text = ""
	chat_box.visible = false
	chat_box.release_focus()
	if text.strip_edges() == "":
		return
	if text.begins_with("/a "):
		for p: int in game.table(R.It.PLAYER):
			if p != game.player and game.table(R.It.PLAYER)[p][4] == 2:
				game.act(R.Op.CHAT, [p], text.substr(3))
	else:
		game.act(R.Op.CHAT, [-1], text)
