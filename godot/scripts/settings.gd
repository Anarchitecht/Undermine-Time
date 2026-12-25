# The player's settings, the file that keeps them (user://settings.cfg), and the page that shows
# them. The main menu and the menu of a match open the same page.
extends RefCounted

const Look := preload("res://scripts/look.gd")
const Quality := preload("res://scripts/quality.gd")
const Sound := preload("res://scripts/sound.gd")
const Guide := preload("res://scripts/guide.gd")

const FILE := "user://settings.cfg"
const START := {edge = true, camera = 1.0, wheel = 1.0, full = false, text = 1.0, bars = false, facts = true}
const SIZES := [0.85, 1.0, 1.15, 1.3]

# Every key of the game that can be changed: its usual key, and what it does. The program asks
# about the usual key everywhere; `canon` and `key` translate.
const ACTIONS := [
	["The view", [[KEY_LEFT, "Move left"], [KEY_RIGHT, "Move right"], [KEY_UP, "Move up"], [KEY_DOWN, "Move down"],
		[KEY_INSERT, "Turn left"], [KEY_DELETE, "Turn right"], [KEY_HOME, "Go to my city"], [KEY_SPACE, "Go to the last alarm"]]],
	["Levels", [[KEY_U, "Hold for levels above ground"], [KEY_8, "Level of the selected unit"], [KEY_PAGEUP, "One level higher"],
		[KEY_PAGEDOWN, "One level lower"], [KEY_QUOTELEFT, "Style of level views"], [KEY_TAB, "See-through ground"]]],
	["Windows", [[KEY_N, "Research"], [KEY_M, "Trade"], [KEY_P, "Players"], [KEY_O, "Workers"], [KEY_I, "Charges"],
		[KEY_PERIOD, "Next idle worker"], [KEY_ENTER, "Write a message"], [KEY_F10, "Pause"]]],
	["The card", [[KEY_Q, "Row 1, button 1"], [KEY_W, "Row 1, button 2"], [KEY_E, "Row 1, button 3"], [KEY_R, "Row 1, button 4"], [KEY_T, "Row 1, button 5"],
		[KEY_A, "Row 2, button 1"], [KEY_S, "Row 2, button 2"], [KEY_D, "Row 2, button 3"], [KEY_F, "Row 2, button 4"], [KEY_G, "Row 2, button 5"],
		[KEY_Z, "Row 3, button 1"], [KEY_X, "Row 3, button 2"], [KEY_C, "Row 3, button 3"], [KEY_V, "Row 3, button 4"], [KEY_B, "Row 3, button 5"],
		[KEY_Y, "Row 4, button 1"], [KEY_H, "Row 4, button 2"], [KEY_J, "Row 4, button 3"], [KEY_K, "Row 4, button 4"], [KEY_L, "Row 4, button 5"]]]]

static var values := {}
static var keys := {}        # usual key -> the key the player chose
static var back := {}        # the key the player chose -> usual key


static func _ready_values() -> void:
	if not values.is_empty():
		return
	values = START.duplicate()
	var c := ConfigFile.new()
	if c.load(FILE) != OK:
		return
	for k: String in START:
		var v: Variant = c.get_value("settings", k, START[k])
		if typeof(v) == typeof(START[k]):
			values[k] = v
	if c.has_section("keys"):
		for k: String in c.get_section_keys("keys"):
			keys[int(k)] = int(c.get_value("keys", k))
	_turn_round()


static func _turn_round() -> void:
	back.clear()
	for k: int in keys:
		back[keys[k]] = k


static func value(k: String) -> Variant:
	_ready_values()
	return values[k]


static func put(k: String, v: Variant) -> void:
	_ready_values()
	values[k] = v
	store()


static func store() -> void:
	var c := ConfigFile.new()
	for k: String in values:
		c.set_value("settings", k, values[k])
	for k: int in keys:
		c.set_value("keys", str(k), keys[k])
	c.save(FILE)


# ---- keys ----

# The usual key that the pressed key stands for, or 0.
static func canon(pressed: int) -> int:
	_ready_values()
	if pressed == KEY_KP_ENTER:
		pressed = KEY_ENTER
	if back.has(pressed):
		return back[pressed]
	return 0 if keys.has(pressed) else pressed


static func key(usual: int) -> int:
	_ready_values()
	return keys.get(usual, usual)


static func held(usual: int) -> bool:
	return Input.is_physical_key_pressed(key(usual))


# The letter that stands on the player's own keyboard at this place.
static func key_name(usual: int) -> String:
	var k := key(usual)
	if DisplayServer.get_name() != "headless":
		var l := DisplayServer.keyboard_get_label_from_physical(k)
		if l != 0:
			k = l
	var s := OS.get_keycode_string(k)
	return {"QuoteLeft": "`", "Period": ".", "PageUp": "Page Up", "PageDown": "Page Down", "Escape": "Esc"}.get(s, s)


# Gives an action a key. An action that had this key gets the old key of the first one.
static func set_key(usual: int, pressed: int) -> void:
	_ready_values()
	var old := key(usual)
	var other := canon(pressed)
	if other != 0 and other != usual:
		for g: Array in ACTIONS:
			for a: Array in g[1]:
				if a[0] == other:
					keys[other] = old
	keys[usual] = pressed
	for k: int in keys.keys():
		if keys[k] == k:
			keys.erase(k)
	_turn_round()
	store()


# ---- what the values change ----

static func use(window: Window) -> void:
	_ready_values()
	window.content_scale_factor = values.text
	var now := window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	if now != values.full:
		window.mode = Window.MODE_FULLSCREEN if values.full else Window.MODE_MAXIMIZED


# ---- the page ----

static func _slider(k: String, low: float, high: float, step: float, window: Window) -> Control:
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = value(k)
	s.custom_minimum_size = Vector2(200, 24)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.focus_mode = Control.FOCUS_NONE
	s.name = k
	var l := Look.label("%d %%" % roundi(s.value * 100), 14, Look.DIM)
	l.custom_minimum_size.x = 52
	s.value_changed.connect(func(v: float) -> void:
		l.text = "%d %%" % roundi(v * 100)
		put(k, v)
		use(window))
	return Look.row([s, l], 10)


static func _check(text: String, on: bool, then: Callable, name := "") -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = on
	c.focus_mode = Control.FOCUS_NONE
	if name != "":
		c.name = name
	c.toggled.connect(then)
	return c


# `quality` is called with the level of graphics; `steps` with the choice about the next step.
static func page(window: Window, quality := Callable(), steps := Callable()) -> Control:
	_ready_values()
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 10)
	var line := func(text: String, c: Control) -> void:
		var l := Look.label(text, 15)
		l.custom_minimum_size.x = 190
		g.add_child(l)
		g.add_child(c)
	line.call("Graphics", Look.pick(Quality.NAMES, Quality.level(), func(i: int) -> void:
		Quality.keep(i)
		if quality.is_valid():
			quality.call(i)))
	line.call("Picture", Look.pick(["In a window", "Full screen"], 1 if value("full") else 0, func(i: int) -> void:
		put("full", i == 1)
		use(window)))
	line.call("Size of the text", Look.pick(["Small", "Normal", "Large", "Very large"], maxi(0, SIZES.find(value("text"))), func(i: int) -> void:
		put("text", SIZES[i])
		use(window)))
	line.call("Speed of the view", _slider("camera", 0.4, 2.5, 0.1, window))
	line.call("Speed of the zoom", _slider("wheel", 0.4, 2.5, 0.1, window))
	# The three volumes are kept by the script of the sounds.
	var sounds: Array = Sound.here.rows() if Sound.here != null else []
	for r: Control in sounds:
		r.get_child(0).custom_minimum_size.x = 208
		r.get_child(1).custom_minimum_size.x = 200
	return Look.column(sounds + [g,
		_check("The view moves at the edge of the screen", value("edge"), func(x: bool) -> void: put("edge", x), "edge"),
		_check("Bars of hit points on every unit and structure", value("bars"), func(x: bool) -> void: put("bars", x), "bars"),
		_check("Facts beside the mouse", value("facts"), func(x: bool) -> void: put("facts", x), "facts"),
		_check("Show the next step to new players", Guide.wanted(), func(x: bool) -> void:
			Guide.want(x)
			if steps.is_valid():
				steps.call(x), "steps")], 10)


# The page of the keys: a click on a key, then the new key.
static func keys_page() -> Control:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 26)
	var buttons := {}
	var show := func() -> void:
		for k: int in buttons:
			buttons[k].text = key_name(k)
			buttons[k].add_theme_color_override("font_color", Look.GOLD if keys.has(k) else Look.INK)
	for g: Array in ACTIONS:
		var grid := GridContainer.new()
		grid.columns = 4 if g[1].size() > 12 else 2
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 3)
		for a: Array in g[1]:
			var b := Catch.new()
			b.usual = a[0]
			b.show_all = show
			b.custom_minimum_size = Vector2(84, 22)
			b.focus_mode = Control.FOCUS_NONE
			b.add_theme_font_size_override("font_size", 13)
			b.add_theme_stylebox_override("normal", Look.flat(Color(0.15, 0.18, 0.23), Color(0.30, 0.37, 0.46), 1, 4, 2))
			b.add_theme_stylebox_override("hover", Look.flat(Color(0.22, 0.28, 0.36), Color(0.55, 0.68, 0.82), 1, 4, 2))
			buttons[a[0]] = b
			grid.add_child(b)
			grid.add_child(Look.label(a[1], 13))
		var box := Look.column([Look.label(g[0], 16, Look.GOLD), grid])
		if cols.get_child_count() == 2 and cols.get_child(1).get_child_count() < 3:
			cols.get_child(1).add_child(box)
		else:
			cols.add_child(box)
	show.call()
	return Look.column([Look.label("Click a key, then press the new one. Esc keeps the old one. Two actions with the same key change places.\nFixed: 0 to 7 show levels, F1 to F8 select groups, Ctrl with 1 to 8 or F1 to F8 sets them.", 13, Look.DIM), cols,
		Look.button("All keys as at first", func() -> void:
			keys.clear()
			_turn_round()
			store()
			show.call())], 10)


# A button that waits for a key.
class Catch extends Button:
	const FIXED := [KEY_0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]
	static var waiting: Button
	var usual := 0
	var show_all: Callable

	func _pressed() -> void:
		show_all.call()
		waiting = self
		text = "press …"

	func _input(e: InputEvent) -> void:
		if waiting != self or not is_visible_in_tree() or not (e is InputEventKey and e.pressed):
			return
		get_viewport().set_input_as_handled()
		if FIXED.has(e.physical_keycode):
			return
		waiting = null
		if e.physical_keycode != KEY_ESCAPE:
			load("res://scripts/settings.gd").set_key(usual, e.physical_keycode)
		show_all.call()
