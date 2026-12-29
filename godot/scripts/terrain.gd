# The ground in chunks. The bridge builds the meshes; this node keeps them and the textures of
# sight up to date, and sets which level the view shows (§18.5).
extends Node3D

const Art := preload("res://scripts/art.gd")
const Quality := preload("res://scripts/quality.gd")
const PER_FRAME := 10

# The levels that the view shows have changed.
signal cut_changed

var bridge: Object
var ground: Array[MeshInstance3D] = []
var water: Array[MeshInstance3D] = []
# The edges of tunnels and rooms, drawn through the ground.
var frames: Array[MeshInstance3D] = []
var frames_wait := {}
var wire := ShaderMaterial.new()
# The parts of tunnels around the people in them.
var room := MeshInstance3D.new()
var room_mat := ShaderMaterial.new()
var room_wait := 0.0
var room_of := PackedInt32Array([-1])
var waiting: Array[int] = []
var mat := ShaderMaterial.new()
var wet := ShaderMaterial.new()
var tex_a: ImageTexture
var tex_b: ImageTexture
var style := 0
var mask := 0x7FFF
# For each chunk its needle trees, leaf trees and bushes, or null where none stood yet.
var plants: Array = []
var plants_wait := {}
var full := false
# Stone, metal and crystals are solid shapes; the level "Fast" of the graphics paints them.
var solid := Quality.level() > 0


func _ready() -> void:
	mat.shader = load("res://shaders/terrain.gdshader")
	wet.shader = load("res://shaders/water.gdshader")
	mat.set_shader_parameter("colours", PackedColorArray(Art.COLOURS))
	mat.set_shader_parameter("depth", PackedColorArray(Art.DEPTH))
	wire.shader = load("res://shaders/wire.gdshader")
	wire.set_shader_parameter("depth", PackedColorArray(Art.DEPTH))
	room_mat.shader = load("res://shaders/room.gdshader")
	room_mat.render_priority = -1
	room_mat.set_shader_parameter("colours", PackedColorArray(Art.COLOURS))
	room_mat.set_shader_parameter("depth", PackedColorArray(Art.DEPTH))
	Art.patterns(room_mat)
	room.material_override = room_mat
	room.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(room)
	Art.patterns(mat)
	Art.patterns(wet)
	# The cut of the match before does not hold for this one.
	Art.set_cut(1000.0)


func reset() -> void:
	for m in ground + water + frames:
		m.queue_free()
	frames.clear()
	frames_wait.clear()
	ground.clear()
	water.clear()
	waiting.clear()
	for list: Array in plants:
		for m: Node in list:
			if m != null:
				m.queue_free()
	plants.clear()
	plants_wait.clear()
	tex_a = null
	tex_b = null
	var c: Vector2i = bridge.chunks()
	for i in c.x * c.y:
		plants.append([null, null, null])
		for list: Array[MeshInstance3D] in [ground, water, frames]:
			var m := MeshInstance3D.new()
			m.material_override = mat if is_same(list, ground) else (wet if is_same(list, water) else wire)
			if not is_same(list, ground):
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(m)
			list.append(m)


func show_levels(new_style: int, new_mask: int) -> void:
	if new_style == style and new_mask == mask:
		return
	style = new_style
	mask = new_mask
	var high := 14
	while high > 0 and mask >> high & 1 == 0:
		high -= 1
	mat.set_shader_parameter("style", style)
	mat.set_shader_parameter("cut", high)
	wire.set_shader_parameter("style", style)
	wire.set_shader_parameter("cut", high)
	wire.set_shader_parameter("mask", mask)
	Art.set_cut((high + 1) * Art.LH + 0.02 if style == 1 or style == 2 else 1000.0)
	waiting.assign(range(ground.size()))
	full = true
	for list: Array in plants:
		for m: MultiMeshInstance3D in list:
			if m != null:
				m.visible = plants_shown()
	room_mat.set_shader_parameter("style", style)
	room_wait = 0.0
	room_of = PackedInt32Array([-1])
	cut_changed.emit()


func plants_shown() -> bool:
	return style == 0 or (style == 1 and high() >= 7)


func high() -> int:
	var h := 14
	while h > 0 and mask >> h & 1 == 0:
		h -= 1
	return h


# Lights the space around people in tunnels: `people` holds the cell and the floor of each.
func light_rooms(people: PackedInt32Array, delta: float) -> void:
	room_wait -= delta
	if room_wait > 0.0:
		return
	room_wait = 0.15
	# Digging changes the space while the people stand still, so it is built again as long as there are any.
	if people.is_empty() and room_of.is_empty():
		return
	room_of = people
	_lay(room, bridge.rooms(people, high() if style == 1 else 14))


# Rebuilds what changed, the chunks near the camera first.
func refresh(eye: Vector3) -> void:
	bridge.solid(solid)
	for i: int in bridge.dirty():
		if not waiting.has(i):
			waiting.append(i)
		# An edge depends on the neighbours of its cell, which may lie in the next chunk.
		frames_wait[i] = true
	var s: Array = bridge.sight()
	if s.size() == 2:
		var size: Vector2i = bridge.size()
		var a := Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGBA8, s[0])
		var b := Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGBA8, s[1])
		if tex_a == null:
			tex_a = ImageTexture.create_from_image(a)
			tex_b = ImageTexture.create_from_image(b)
			mat.set_shader_parameter("sight_a", tex_a)
			mat.set_shader_parameter("sight_b", tex_b)
			wet.set_shader_parameter("sight_a", tex_a)
			wet.set_shader_parameter("sight_b", tex_b)
			wire.set_shader_parameter("sight_a", tex_a)
			room_mat.set_shader_parameter("sight_a", tex_a)
			room_mat.set_shader_parameter("sight_b", tex_b)
			Art.plant_material().set_shader_parameter("sight_a", tex_a)
		else:
			tex_a.update(a)
			tex_b.update(b)
	if not waiting.is_empty():
		var cols: int = bridge.chunks().x
		var far := func(i: int) -> float:
			return Vector2(((i % cols) + 0.5) * 16.0 - eye.x, ((i / cols) + 0.5) * 13.86 - eye.z).length_squared()
		waiting.sort_custom(func(a: int, b: int) -> bool: return far.call(a) < far.call(b))
		var n := waiting.size() if full else mini(PER_FRAME, waiting.size())
		full = false
		for i in waiting.slice(0, n):
			if i < ground.size():
				var m: Array = bridge.mesh(i, style, mask)
				_lay(ground[i], m[0])
				_lay(water[i], m[1])
		waiting = waiting.slice(n)
	for i: int in frames_wait.keys().slice(0, PER_FRAME):
		frames_wait.erase(i)
		if i < frames.size():
			_lay(frames[i], bridge.edges(i))
	for i: int in bridge.plants_dirty():
		plants_wait[i] = true
	# At most 6 chunks in a picture, so that a new match does not stop the picture.
	for i: int in plants_wait.keys().slice(0, 6):
		plants_wait.erase(i)
		_plants(i)


func _lay(node: MeshInstance3D, arrays: Array) -> void:
	if arrays.is_empty():
		node.mesh = null
		return
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	node.mesh = m


func _plants(chunk: int) -> void:
	if chunk >= plants.size():
		return
	var lists: Array = bridge.forest(chunk)
	for i in 3:
		var numbers: PackedFloat32Array = lists[i]
		var m: MultiMeshInstance3D = plants[chunk][i]
		if m == null:
			if numbers.is_empty():
				continue
			m = MultiMeshInstance3D.new()
			m.multimesh = MultiMesh.new()
			m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			m.multimesh.use_colors = true
			m.multimesh.use_custom_data = true
			m.multimesh.mesh = Art.thing(["needle", "leaf", "bush"][i])
			m.material_override = Art.plant_material()
			m.visible = plants_shown()
			add_child(m)
			plants[chunk][i] = m
		m.multimesh.instance_count = numbers.size() / 20
		if not numbers.is_empty():
			m.multimesh.buffer = numbers
