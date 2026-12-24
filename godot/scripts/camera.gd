# The camera: a point on the ground, a turn angle, a tilt and a distance. Arrow keys and the
# screen edge move it, the wheel zooms, the middle button turns it, Insert and Delete turn it.
extends Camera3D

const Settings := preload("res://scripts/settings.gd")

var target := Vector3(20, 4, 20)
var goal := target
var yaw := 0.0
var pitch := 0.95
var dist := 26.0
var goal_dist := 26.0
var limit := Vector2(96, 83)
var edge := true      # false holds the view still in the check runs
var shake := 0.0


func _ready() -> void:
	fov = 45.0
	near = 0.2
	far = 700.0


func jump(p: Vector3) -> void:
	goal = p
	target = p


func _process(delta: float) -> void:
	var mv := Vector2.ZERO
	if get_viewport().gui_get_focus_owner() == null:
		mv.x = float(Settings.held(KEY_RIGHT)) - float(Settings.held(KEY_LEFT))
		mv.y = float(Settings.held(KEY_DOWN)) - float(Settings.held(KEY_UP))
		if Settings.held(KEY_INSERT):
			yaw += 1.6 * delta
		if Settings.held(KEY_DELETE):
			yaw -= 1.6 * delta
	if edge and Settings.value("edge") and mv == Vector2.ZERO and get_window().has_focus():
		var m := get_viewport().get_mouse_position()
		var s := get_viewport().get_visible_rect().size
		if Rect2(Vector2(-2, -2), s + Vector2(4, 4)).has_point(m):
			mv.x = float(m.x >= s.x - 3) - float(m.x <= 2)
			mv.y = float(m.y >= s.y - 3) - float(m.y <= 2)
	if mv != Vector2.ZERO:
		pan(mv.normalized() * goal_dist * 1.05 * Settings.value("camera") * delta)
	goal.x = clampf(goal.x, 0, limit.x)
	goal.z = clampf(goal.z, 0, limit.y)
	target = target.lerp(goal, 1.0 - exp(-18.0 * delta))
	dist = lerpf(dist, goal_dist, 1.0 - exp(-14.0 * delta))
	var dir := Vector3(cos(pitch) * sin(yaw), sin(pitch), cos(pitch) * cos(yaw))
	shake = maxf(0.0, shake - delta * 1.6)
	var off := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake * 0.6
	position = target + dir * dist + off
	look_at(target + off * 0.5, Vector3.UP)


func pan(mv: Vector2) -> void:
	goal += Vector3(cos(yaw), 0, -sin(yaw)) * mv.x + Vector3(sin(yaw), 0, cos(yaw)) * mv.y


func zoom(steps: float) -> void:
	goal_dist = clampf(goal_dist * pow(0.87, steps * Settings.value("wheel")), 5.0, 110.0)


func drag(rel: Vector2) -> void:
	yaw -= rel.x * 0.006
	pitch = clampf(pitch + rel.y * 0.005, 0.25, 1.5)
