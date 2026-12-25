# The look of every panel, button and text.
extends RefCounted

const INK := Color(0.93, 0.95, 0.98)
const DIM := Color(0.66, 0.71, 0.78)
const GOOD := Color(0.52, 0.93, 0.62)
const BAD := Color(1.0, 0.45, 0.38)
const GOLD := Color(1.0, 0.82, 0.42)

static var _theme: Theme


static func flat(bg: Color, border := Color(0.32, 0.40, 0.50), width := 1, radius := 5, pad := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font_size = 15
	t.set_stylebox("panel", "PanelContainer", flat(Color(0.075, 0.09, 0.12, 0.93)))
	t.set_stylebox("normal", "Button", flat(Color(0.15, 0.18, 0.23), Color(0.30, 0.37, 0.46), 1, 4, 5))
	t.set_stylebox("hover", "Button", flat(Color(0.22, 0.28, 0.36), Color(0.55, 0.68, 0.82), 1, 4, 5))
	t.set_stylebox("pressed", "Button", flat(Color(0.20, 0.38, 0.48), Color(0.60, 0.90, 1.0), 1, 4, 5))
	t.set_stylebox("disabled", "Button", flat(Color(0.10, 0.12, 0.15), Color(0.18, 0.22, 0.27), 1, 4, 5))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.49, 0.55))
	t.set_color("font_color", "Label", INK)
	for c: String in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", c, flat(Color(0.05, 0.06, 0.08), Color(0.30, 0.37, 0.46), 1, 4, 6))
		t.set_stylebox("focus", c, flat(Color(0.05, 0.06, 0.08), Color(0.55, 0.80, 1.0), 1, 4, 6))
	t.set_stylebox("panel", "TooltipPanel", flat(Color(0.04, 0.05, 0.07, 0.97), Color(0.45, 0.55, 0.66), 1, 4, 8))
	t.set_color("font_color", "TooltipLabel", INK)
	t.set_stylebox("panel", "ItemList", flat(Color(0.05, 0.06, 0.08), Color(0.30, 0.37, 0.46), 1, 4, 4))
	t.set_stylebox("background", "ProgressBar", flat(Color(0.05, 0.06, 0.08), Color(0.25, 0.30, 0.37), 1, 3, 0))
	t.set_stylebox("fill", "ProgressBar", flat(Color(0.30, 0.62, 0.80), Color(0.30, 0.62, 0.80), 0, 3, 0))
	for x: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		t.set_stylebox(x, "CheckBox", StyleBoxEmpty.new())
	t.set_color("font_color", "CheckBox", INK)
	t.set_color("font_pressed_color", "CheckBox", INK)
	t.set_color("font_hover_color", "CheckBox", Color.WHITE)
	t.set_color("font_hover_pressed_color", "CheckBox", Color.WHITE)
	t.set_icon("unchecked", "CheckBox", _tick(false))
	t.set_icon("checked", "CheckBox", _tick(true))
	_theme = t
	return t


# The box of a choice: a frame, and a bright square when it is on.
static func _tick(on: bool) -> ImageTexture:
	var i := Image.create(18, 18, false, Image.FORMAT_RGBA8)
	i.fill(Color(0.55, 0.65, 0.77))
	i.fill_rect(Rect2i(1, 1, 16, 16), Color(0.05, 0.06, 0.08))
	if on:
		i.fill_rect(Rect2i(4, 4, 10, 10), Color(0.45, 0.85, 1.0))
	return ImageTexture.create_from_image(i)


static func label(text: String, size := 15, col := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


# A small explanation that breaks into lines of this width.
static func text(words: String, width: int) -> Label:
	var l := label(words, 13, DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	return l


static func button(text: String, act: Callable, tip := "", size := 15) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	b.pressed.connect(act)
	return b


static func row(items: Array, gap := 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	for i: Control in items:
		h.add_child(i)
	return h


static func column(items: Array, gap := 6) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	for i: Control in items:
		v.add_child(i)
	return v


# Puts a window in the middle; it keeps that place when its size changes.
static func centre(p: Control) -> void:
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH


static func space() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func spin(value: int, low: int, high: int, step := 1, then := Callable()) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = value
	s.custom_minimum_size.x = 86
	if then.is_valid():
		s.value_changed.connect(func(v: float) -> void: then.call(int(v)))
	return s


static func pick(items: Array, chosen: int, then := Callable()) -> OptionButton:
	var o := OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	for i: String in items:
		o.add_item(i)
	o.selected = chosen
	if then.is_valid():
		o.item_selected.connect(func(i: int) -> void: then.call(i))
	return o
