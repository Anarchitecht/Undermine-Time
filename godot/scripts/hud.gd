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
const Guide := preload("res://scripts/guide.gd")
const Quality := preload("res://scripts/quality.gd")

const KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T, KEY_A, KEY_S, KEY_D, KEY_F, KEY_G, KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_Y, KEY_H, KEY_J, KEY_K, KEY_L]
const LETTERS := "QWERTASDFGZXCVBYHJKL"
const WORKS := ["Building", "Digging", "Food", "Timber", "Stone", "Metal", "Time crystals"]
const BUILD := [R.K.CENTER, R.K.COMBINING, R.K.GRANARY, R.K.MILL, R.K.QUARRY, R.K.MINE, R.K.TOWER, R.K.GATE, R.K.MELEE, R.K.MAGIC,
	R.K.RANGED, R.K.HOSPITAL, R.K.MARKET, R.K.TIME_TOWER, R.K.PUMP, R.K.SLUICE]

signal leave
signal save_match

var game: Node
var root := Control.new()
var overlay := Overlay.new()
var screen := ColorRect.new()
var stock_labels: Array[Label] = []
var pop_label: Label
var spy_label: Label
var clock_label: Label
var level_label: Label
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
var finished := false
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


func _top() -> void:
	var items := []
	for i in 5:
		var dot := ColorRect.new()
		dot.color = R.RES_COL[i]
		dot.custom_minimum_size = Vector2(12, 12)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var l := Look.label("0", 16)
		l.custom_minimum_size.x = 92
		l.tooltip_text = "%s: amount in store / room" % R.RES[i]
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		stock_labels.append(l)
		items.append(Look.row([dot, l], 5))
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
		Look.button("Menu", pause_menu)]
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
	var surf := Look.button("Surface", func() -> void: game.show_level(99), "Key 0", 13)
	var idle := Look.button("Idle worker", func() -> void: game.idle_worker(), "Selects a worker without work (.)", 13)
	var p := PanelContainer.new()
	p.add_child(Look.column([Look.row([down, up, surf, idle], 4), level_label, mini], 4))
	p.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(p)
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
	var m := PanelContainer.new()
	m.name = "Middle"
	m.add_child(Look.column([info, bar, people, queue_row, extra], 5))
	m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	m.position.x = 268
	m.offset_left = 268
	m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(m)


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
	_line("You are under attack. Space moves the view there.", Look.BAD)


func rewinding(p: int, secs: int) -> void:
	_line("%s turns the match back by %s." % [player_name(p), R.clock(secs)], Color(0.6, 1, 1))


func chat(from: int, all: bool, text: String) -> void:
	var col := Art.owner_colour(from).lightened(0.35)
	_line("%s%s: %s" % [player_name(from), "" if all else " (allies)", text], col)


func over() -> void:
	finished = true


func stop(text: String) -> void:
	banner.text = text
	finished = true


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
	for i in 5:
		stock_labels[i].text = "%d / %d" % [me[i], me[5 + i]] if me[5 + i] < 1000000 else str(me[i])
		stock_labels[i].add_theme_color_override("font_color", Look.GOLD if me[i] >= me[5 + i] and me[5 + i] > 0 else Look.INK)
	pop_label.text = "People %d / %d" % [me[10], me[11]]
	pop_label.add_theme_color_override("font_color", Look.BAD if me[10] >= me[11] else Look.INK)
	spy_label.text = "Spies %d" % me[12]
	clock_label.text = R.clock(st[6])
	rewind_button.text = "Rewind"
	rewind_button.disabled = me[4] <= 0 or me[19] <= 0
	guide_t += delta
	if guide_t > 0.7:
		guide_t = 0.0
		var step := Guide.next(game, Designs.mine.size()) if guide_on and not finished else ""
		if step != guide_text.text:
			guide_text.text = step
			guide.reset_size()
		guide.visible = step != ""
	var text := ""
	if st[4] == 1 or (me[17] == 0 and me[16] == 1):
		var won: bool = game.table(R.It.PLAYER).get(game.player, [0, 0, 0, 0, 0, 0])[5] == 1
		text = "You have won the match." if won else ("The match is over." if st[4] == 1 and me[17] == 1 else "You have lost the match.")
		if not finished:
			finished = true
			game.sound.play("win" if won else "fall")
	elif back:
		text = "Time runs back: %s watched again" % R.clock(st[2])
	elif st[0] >= 0:
		text = "%s paused the match (%d s left). F10 goes on." % [player_name(st[0]), st[1]]
	elif me[16] == 0 and me[17] == 1:
		text = "Fly: W A S D     Land: E"
	elif me[15] >= 0:
		text = "You have no city center. Build one within %s." % R.clock(me[15]) if me[16] == 1 else "Choose where to settle: a worker builds the first city center. %s left." % R.clock(me[15])
	if not (finished and text == ""):
		banner.text = text
	var lv: int = game.level()
	level_label.text = "Surface" if lv == 99 else ("Cut at level %+d" % lv if game.land.style != 2 else "Level %+d alone" % lv)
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
			game.idle_worker()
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
	var l: int = game.level()
	if d > 0:
		game.show_level(99 if l == 99 or l >= 7 else l + 1)
	else:
		game.show_level(-1 if l == 99 else maxi(-7, l - 1))


# One entry of the card: slot, text, act, tip, usable, colour.
func _put(i: int, text: String, act: Callable, tip := "", ok := true, col := Look.INK) -> void:
	var b := slots[i]
	b.text = "%s\n[%s]" % [text, LETTERS[i]]
	b.tooltip_text = tip
	b.disabled = not ok
	b.add_theme_color_override("font_color", col)
	b.modulate.a = 1.0
	acts[i] = act


func _card() -> void:
	for i in slots.size():
		slots[i].text = ""
		slots[i].tooltip_text = ""
		slots[i].disabled = true
		slots[i].modulate.a = 0.35
		acts[i] = null
	if not game.tool.is_empty():
		_tool_card()
		return
	if game.selection.is_empty():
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
			_say("Click a place. Shift keeps the tool.")
		"charge":
			_put(1, "Turn", func() -> void: t.turn = (t.turn + 1) % 6, "Key R")
			_put(5, "Up", func() -> void: t.up += 1, "Wheel up")
			_put(6, "Down", func() -> void: t.up -= 1, "Wheel down")
			_say("Click the prism where level 0 of the shape lies. Shift sets several charges in turn.")
		"target":
			_say(t.get("say", "Click a target."))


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


func _build_card() -> void:
	for i in BUILD.size():
		var k: int = BUILD[i]
		var d: Array = game.kinds[k]
		var need: int = d[4]
		var ok: bool = need < 0 or game.has(need)
		var h := 5 if k == R.K.TOWER else 1
		var cost: PackedInt32Array = game.bridge.tower_cost(h) if k in [R.K.TOWER, R.K.GATE] else d[1]
		if k == R.K.CENTER and not game.blds.values().any(func(b: Dictionary) -> bool: return b.v[0] == R.K.CENTER and b.v[1] == game.player):
			cost = PackedInt32Array([0, 0, 0, 0])  # Without a city center the next one is free.
		var tip := "%s\n%s\nCost: %s%s" % [d[0].capitalize(), Help.KINDS[k], R.cost_text(cost), " at height %d" % h if k in [R.K.TOWER, R.K.GATE] else ""]
		if not ok:
			tip += "\nNeeds the research item %s." % game.techs[need][0]
		_put(i, d[0].capitalize(), func() -> void: game.start_tool({kind = "place", what = k, h = h, level = -1}), tip, ok, Look.INK if _afford(cost) else Look.BAD)
	_put(16, "Walls", func() -> void: game.start_tool({kind = "wall", h = 3, th = 5, depth = 1}), "Draws a line of walls with towers and gates.", game.has(R.T.WALL))
	_put(17, "Tunnel", func() -> void: game.start_tool({kind = "tunnel", w = 1, h = 2, floor = 7, mine = true}), "Draws a tunnel through the ground.")
	_put(18, "Dig", func() -> void: game.start_tool({kind = "dig", deep = 1, mine = true}), "Digs a volume out.")
	_put(19, "Fill", func() -> void: game.start_tool({kind = "fill", deep = 1, mine = false}), "Fills a volume with soil.")


func _target(say: String, then: Callable, radius := 0) -> void:
	game.start_tool({kind = "target", radius = radius, say = say, then = then})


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
	var ws: Array[int] = game.workers()
	_put(0, "Build …", func() -> void: page = "build", "Structures, walls, tunnels, digging. The selected workers do the work.")
	_put(1, "Move", func() -> void: _target("Click where to go.", func() -> void: game.order(R.Do.MOVE, game.hover[0] * 17 + game.hover[1])), "Right click also moves, gathers, builds and repairs.")
	_put(2, "Repair", func() -> void: _target("Click a damaged structure.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.REPAIR, game.hover_bld, 0, ws)))
	_put(3, "Stop", func() -> void: game.order(R.Do.STOP))
	_put(4, "Automatic", func() -> void: game.order(R.Do.RELEASE, 0, 0, ws), "The workers take up work by themselves again, in the order of the Workers window.")
	_put(5, "Gather", func() -> void: _target("Click a bush, a tree, stone, ore or crystal.", func() -> void:
		game.order(R.Do.GATHER, game.hover[0], game.land.high() if game.land.style == 1 else -1, ws)))
	_put(6, "Farm", func() -> void: _target("Click a granary.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.FARM, game.hover_bld, 0, ws)), "", game.has(R.T.STANDARD))
	_put(7, "Recycle", func() -> void: _target("Click rubble.", func() -> void: game.order(R.Do.RECYCLE, game.hover[0], 0, ws)), "Takes stone and metal out of rubble.")
	_put(8, "Burn forest", func() -> void: _target("Click a ripe tree.", func() -> void: game.order(R.Do.BURN, game.hover[0], 0, ws)), "", game.has(R.T.SLASH))
	_put(9, "Dry mud", func() -> void: _target("Click mud.", func() -> void: game.order(R.Do.DRY, game.hover[0], 0, ws)))
	_put(10, "Go inside", func() -> void: _target("Click a tower or a hospital.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.ENTER, game.hover_bld)))
	_put(11, "Leave", func() -> void: game.order(R.Do.LEAVE), "Leaves the structure.")


func _soldier_card() -> void:
	var ss: Array[int] = game.soldiers()
	_put(0, "Attack-move", func() -> void: _target("Click where to go; the units fight on the way.", func() -> void: game.order(R.Do.SWEEP, game.hover[0] * 17 + game.hover[1])))
	_put(1, "Patrol", func() -> void: _target("Click the other end of the way.", func() -> void: game.order(R.Do.PATROL, game.hover[0] * 17 + game.hover[1])))
	_put(2, "Hold", func() -> void: game.order(R.Do.HOLD), "Stays and fights only what is in range.")
	_put(3, "Stop", func() -> void: game.order(R.Do.STOP))
	_put(4, "Formation: " + ["block", "line", "wedge"][game.formation], func() -> void: game.formation = (game.formation + 1) % 3)
	var men := [0, 0, 0]
	for i in ss:
		for t in 3:
			men[t] += game.units[i].v[2 + t]
	var n: int = men[0] + men[1] + men[2]
	_put(5, "Merge", func() -> void: game.act(R.Op.MERGE, ss), "Joins the units into one: %s.\nCost: %d food, timber and metal. Units of 2 to 6 soldiers stand within 3 cells of each other." % [R.army_name(men[0], men[1], men[2]), n * 10], ss.size() > 1 and n <= 6)
	_put(6, "Split", func() -> void:
		for i in ss:
			if game.units[i].v[2] + game.units[i].v[3] + game.units[i].v[4] > 1:
				game.act(R.Op.SPLIT, [i]), "Divides each unit into single soldiers.", n > ss.size())
	_put(7, "Go inside", func() -> void: _target("Click a tower or a hospital.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.ENTER, game.hover_bld, 0)))
	_put(8, "Tower top", func() -> void: _target("Click a tower.", func() -> void:
		if game.hover_bld != 0: game.order(R.Do.ENTER, game.hover_bld, 1)), "Climbs to the roof, where gliders start.")
	_put(9, "Leave", func() -> void: game.order(R.Do.LEAVE))
	_put(10, "Cross wall", func() -> void: _target("Click the wall to cross with a ladder.", func() -> void:
		if game.hover_bld != 0:
			var from: Vector3 = game.units[ss[0]].node.position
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
		_target("Click the middle of the stasis bomb.", func() -> void: game.act(R.Op.STASIS, [id, game.hover[0], stasis_r, stasis_t, 0]), stasis_r), "Stops time for every unit within %d cells for %d seconds.\nCost: %d time crystals, 1 for each cell and second." % [stasis_r, stasis_t, (3 * stasis_r * (stasis_r + 1) + 1) * stasis_t], game.has(R.T.STASIS) and lvl >= 3)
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
				_put(0, "Worker", func() -> void: produce.call(0), "Cost: 40 food, 12 s. Shift orders 5.", true, Look.INK if _afford([40]) else Look.BAD)
			R.K.MELEE, R.K.MAGIC, R.K.RANGED:
				_put(0, R.TYPES[k - R.K.MELEE] + " soldier", func() -> void: produce.call(1), "Cost: 60 food, 20 s. Shift orders 5.", true, Look.INK if _afford([60]) else Look.BAD)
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
				_put(0, "Farm +7 cells", func() -> void: game.act(R.Op.FARM, [id, o[15] + 7, o[16]]), "2 timber for each cell.", game.has(R.T.STANDARD))
				_put(1, "Farm −7 cells", func() -> void: game.act(R.Op.FARM, [id, maxi(0, o[15] - 7), o[16]]), "", o[15] > 0)
				for m in 3:
					_put(5 + m, (["Standard", "Intensive", "Permaculture"][m]) + (" √" if o[16] == m else ""), func() -> void: game.act(R.Op.FARM, [id, o[15], m]), game.techs[R.T.STANDARD + m][1], game.has(R.T.STANDARD + m))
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
					_put(0, "Launchpad", func() -> void: game.act(R.Op.UPGRADE, [id]), "Cost: %s. The tower cannot fire while it builds gliders." % R.cost_text(game.kinds[R.K.LAUNCHPAD][1]), game.has(R.T.LAUNCHPAD) and o[4] == 0)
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
		pk = str(g.keys()) + str(g.values().map(func(a: Array) -> int: return a.size()))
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
			qk = str(o.slice(31, 32 + 5 * n)) + str(game.chosen)
			if qk != queue_key:
				_empty(queue_row)
				for i in n:
					var q := o.slice(32 + 5 * i, 37 + 5 * i)
					var s: String = ["Worker", "Soldier", "Spy %d" % q[1], R.army_name(q[1], q[2], q[3])][q[0]]
					queue_row.add_child(Look.button("%s%s" % [s, " %d %%" % q[4] if i == 0 else ""], func() -> void: game.act(R.Op.UNQUEUE, [game.chosen, i]), "Click takes it off the queue.", 12))
			var inside := _inside(game.chosen)
			pk = str(inside)
			if pk != people_key:
				_empty(people)
				for u in inside:
					if game.units.has(u):
						var w: PackedInt32Array = game.units[u].v
						var s: String = "Worker" if w[1] == 0 else ("Spy" if w[1] == 2 else R.army_name(w[2], w[3], w[4]))
						people.add_child(Look.button("%s %d %%" % [s, w[5]], func() -> void: game.order(R.Do.LEAVE, 0, 0, [u] as Array[int]), "Click sends it out.", 12))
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
	bar.visible = part >= 0.0
	bar.value = part * 100.0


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
	match name:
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
			_open("help", "How to play", Help.page())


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
				x.custom_minimum_size = Vector2(176, 34)
				tech_buttons[i] = x
				cells.add_child(x)
		items.append(cells)
		cols.append(Look.column(items))
	_open("research", "Research", Look.column([Look.row(cols, 12),
		Look.label("A click starts an item, with everything it needs before it. A second click stops it and returns its cost. Each city center researches 1 item until the first university stands; after that each university does.", 13, Look.DIM)]))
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
	var rows := [Look.label("Workers without an order take the first work on this list that is there to do.", 14, Look.DIM)]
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
		rows.append(Look.row([Look.label("%d." % (i + 1)), on, up, down]))
	var all: Array[int] = []
	for id: int in game.units:
		if game.units[id].v[0] == game.player and game.units[id].v[1] == 0:
			all.append(id)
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
	var n := [1, 1, 0]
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
	var fast := Look.pick(["Speed ×1", "Speed ×2", "Speed ×4", "Speed ×8"], 0, func(i: int) -> void: game.bridge.pace([1, 2, 4, 8][i]))
	var vol := HSlider.new()
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = game.sound.volume
	vol.custom_minimum_size.x = 160
	vol.value_changed.connect(func(v: float) -> void: game.sound.volume = v)
	var edge := CheckBox.new()
	edge.text = "The view moves at the edge of the screen"
	edge.button_pressed = game.cam.edge
	edge.focus_mode = Control.FOCUS_NONE
	edge.toggled.connect(func(x: bool) -> void: game.cam.edge = x)
	var steps := CheckBox.new()
	steps.text = "Show the next step"
	steps.button_pressed = guide_on
	steps.focus_mode = Control.FOCUS_NONE
	steps.toggled.connect(func(x: bool) -> void:
		guide_on = x
		guide_t = 1.0
		Guide.want(x))
	_open("menu", "Menu", Look.column([
		Look.button("Pause or go on (F10)", func() -> void: game.act(R.Op.RESUME if game.status[0] >= 0 else R.Op.PAUSE, [])),
		Look.button("How to play (F1 in the main menu)", func() -> void: open("help")),
		Look.button("Save the match", func() -> void: save_match.emit(); close()),
		Look.row([Look.label("Speed without other people"), fast]),
		Look.row([Look.label("My seat is played by"), Look.pick(["me", "the computer: easy", "the computer: medium", "the computer: hard"], game.table(R.It.PLAYER)[game.player][1], func(i: int) -> void: game.act(R.Op.AUTO, [i]))]),
		Look.row([Look.label("Graphics"), Look.pick(Quality.NAMES, Quality.level(), func(i: int) -> void:
			Quality.keep(i)
			Quality.use(i, get_viewport(), game.sun, game.env))]),
		Look.row([Look.label("Sound"), vol]), edge, steps,
		Look.button("Give up", func() -> void: _sure("Give up the match?", func() -> void: game.act(R.Op.SURRENDER, []))),
		Look.button("Leave for the main menu", func() -> void: leave.emit())], 8))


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
