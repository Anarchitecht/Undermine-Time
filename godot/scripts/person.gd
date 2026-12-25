# Plays the program from a file: `godot -- --test person <folder>` (docs/tests-client.md). While the
# program runs, somebody writes steps into `<folder>/steps.txt`, one in each line. The program
# carries them out with real events of the mouse and the keyboard, deletes the file, and writes
# what happened into `<folder>/done.txt`. The steps:
#   click X Y [right] [twice] [shift] [ctrl]     press TEXT        a button by its text
#   drag X Y X2 Y2      point X Y    wheel N     key NAME [shift] [ctrl]     hold NAME SECONDS
#   write TEXT          pace N       wait SECONDS       until MINUTES:SECONDS (of the match)
#   picture NAME        words        what the screen says        end
extends "res://scripts/test_run.gd"

var log_lines: PackedStringArray = []


func run_person() -> void:
	load("res://scripts/quality.gd").keep(0)
	var file := out + "/steps.txt"
	while true:
		if not FileAccess.file_exists(file):
			# Few pictures while nobody acts leave the processor to other programs.
			Engine.max_fps = 4
			await wait(0.1)
			continue
		Engine.max_fps = 0
		var steps := FileAccess.get_file_as_string(file).split("\n", false)
		DirAccess.remove_absolute(file)
		log_lines.clear()
		var go_on := true
		for s: String in steps:
			go_on = await step(s.strip_edges())
			if not go_on:
				break
		var f := FileAccess.open(out + "/done.part", FileAccess.WRITE)
		f.store_string("\n".join(log_lines) + "\n")
		f.close()
		DirAccess.rename_absolute(out + "/done.part", out + "/done.txt")
		if not go_on:
			return


# Real time: on a slow machine the clock of the pictures runs behind it.
func wait(s: float) -> void:
	var end := Time.get_ticks_msec() + int(s * 1000)
	while true:
		await get_tree().process_frame
		if Time.get_ticks_msec() >= end:
			return


func tell(text: String) -> void:
	log_lines.append(text)


func held(k: Key, down: bool, ctrl := false, shift := false) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.ctrl_pressed = ctrl
	e.shift_pressed = shift
	e.pressed = down
	Input.parse_input_event(e)
	await get_tree().process_frame


func step(line: String) -> bool:
	var a := line.split(" ", false)
	if a.is_empty():
		return true
	var n := func(i: int) -> float: return a[i].to_float() if a.size() > i else 0.0
	var g: Node = main.game
	match a[0]:
		"click":
			var shift := a.has("shift")
			var ctrl := a.has("ctrl")
			if shift:
				await held(KEY_SHIFT, true)
			if ctrl:
				await held(KEY_CTRL, true)
			await mouse(Vector2(n.call(1), n.call(2)), MOUSE_BUTTON_RIGHT if a.has("right") else MOUSE_BUTTON_LEFT, 0.1, a.has("twice"))
			if shift:
				await held(KEY_SHIFT, false)
			if ctrl:
				await held(KEY_CTRL, false)
		"press":
			var text := line.substr(6)
			# An open window comes before the card behind it.
			var h: Node = main.hud
			var b: Button = find_button(text, h.window) if h != null and h.window != null else null
			if b == null:
				b = find_button(text)
			tell("%s: %s" % [line, "no such button" if b == null else ("grey" if b.disabled else "pressed")])
			if b != null:
				await mouse(b.get_global_rect().get_center())
		"point":
			await move_to(Vector2(n.call(1), n.call(2)))
			await wait(0.6)
		"drag":
			var from := Vector2(n.call(1), n.call(2))
			var till := Vector2(n.call(3), n.call(4))
			for p: Vector2 in [from, (from + till) * 0.5, till]:
				move_to(p, 0 if p == from else MOUSE_BUTTON_MASK_LEFT)
				await wait(0.12)
				if p == from:
					button(from, true)
					await wait(0.12)
			button(till, false)
			await wait(0.15)
		"wheel":
			for i in absi(int(n.call(1))):
				var p := get_viewport().get_mouse_position()
				await button(p, true, MOUSE_BUTTON_WHEEL_UP if n.call(1) > 0 else MOUSE_BUTTON_WHEEL_DOWN)
				await button(p, false, MOUSE_BUTTON_WHEEL_UP if n.call(1) > 0 else MOUSE_BUTTON_WHEEL_DOWN)
		"key":
			for k: Array in [["shift", KEY_SHIFT], ["ctrl", KEY_CTRL]]:
				if a.has(k[0]):
					await held(k[1], true)
			await tap(OS.find_keycode_from_string(a[1]), a.has("ctrl"), a.has("shift"))
			for k: Array in [["shift", KEY_SHIFT], ["ctrl", KEY_CTRL]]:
				if a.has(k[0]):
					await held(k[1], false)
			await wait(0.2)
		"hold":
			await held(OS.find_keycode_from_string(a[1]), true)
			await wait(n.call(2))
			await held(OS.find_keycode_from_string(a[1]), false)
		"write":
			for c in line.substr(6):
				var e := InputEventKey.new()
				e.unicode = c.unicode_at(0)
				e.pressed = true
				Input.parse_input_event(e)
				await get_tree().process_frame
		"pace":
			main.bridge.pace(int(n.call(1)))
		"wait":
			await wait(n.call(1))
		"until":
			var t := a[1].split(":")
			var goal := t[0].to_int() * 60 + t[1].to_int()
			while main.game != null and main.game.status[6] < goal and main.game.status[4] == 0:
				await get_tree().process_frame
		"picture":
			await shot(a[1])
		"words":
			words(main, a.has("all"))
			if g != null:
				tell("(%d pictures a second)" % Engine.get_frames_per_second())
		"end":
			return false
		_:
			tell("unknown step: " + line)
	return true


# Every text that stands on the screen, with the middle of each button.
func words(n: Node, all := false) -> void:
	if n is Control and not n.is_visible_in_tree():
		return
	var text := ""
	if n is Button:
		var c: Vector2 = n.get_global_rect().get_center()
		if n.text.strip_edges() != "" and (all or not n.disabled):
			text = "[%s]%s at %d %d" % [n.text.replace("\n", " "), " grey" if n.disabled else "", c.x, c.y]
	elif n is RichTextLabel:
		text = n.get_parsed_text()
	elif n is Label or n is LineEdit:
		text = n.text
	if text.strip_edges() != "":
		tell(text)
	for c in n.get_children(true):
		words(c, all)
