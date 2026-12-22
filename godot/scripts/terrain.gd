# The ground in chunks. The bridge builds the meshes; this node keeps them and the textures of
# sight up to date, and sets which level the view shows (§18.5).
extends Node3D

const Art := preload("res://scripts/art.gd")
const PER_FRAME := 10

var bridge: Object
var ground: Array[MeshInstance3D] = []
var water: Array[MeshInstance3D] = []
var waiting: Array[int] = []
var mat := ShaderMaterial.new()
var wet := ShaderMaterial.new()
var tex_a: ImageTexture
var tex_b: ImageTexture
var style := 0
var mask := 0x7FFF
var trees := {}
var plants_at := 0.0
var full := false


func _ready() -> void:
	mat.shader = load("res://shaders/terrain.gdshader")
	wet.shader = load("res://shaders/water.gdshader")
	mat.set_shader_parameter("colours", PackedColorArray(Art.COLOURS))
	for n: String in ["bush", "tree1", "tree2", "tree3"]:
		var m := MultiMeshInstance3D.new()
		m.multimesh = MultiMesh.new()
		m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		m.multimesh.mesh = Art.thing(n)
		m.material_override = Art.material()
		add_child(m)
		trees[n] = m


func reset() -> void:
	for m in ground + water:
		m.queue_free()
	ground.clear()
	water.clear()
	waiting.clear()
	tex_a = null
	tex_b = null
	var c: Vector2i = bridge.chunks()
	for i in c.x * c.y:
		for list: Array[MeshInstance3D] in [ground, water]:
			var m := MeshInstance3D.new()
			m.material_override = mat if list == ground else wet
			if list == water:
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
	Art.set_cut((high + 1) * Art.LH + 0.02 if style == 1 or style == 2 else 1000.0)
	waiting.assign(range(ground.size()))
	full = true
	for n: String in trees:
		trees[n].visible = style == 0 or (style == 1 and high >= 7)


func high() -> int:
	var h := 14
	while h > 0 and mask >> h & 1 == 0:
		h -= 1
	return h


# Rebuilds what changed, the chunks near the camera first.
func refresh(eye: Vector3) -> void:
	for i: int in bridge.dirty():
		if not waiting.has(i):
			waiting.append(i)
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
	plants_at -= get_process_delta_time()
	if plants_at <= 0.0 and bridge.plants_changed():
		plants_at = 0.5
		_plants()


func _lay(node: MeshInstance3D, arrays: Array) -> void:
	if arrays.is_empty():
		node.mesh = null
		return
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	node.mesh = m


func _plants() -> void:
	var p: PackedFloat32Array = bridge.plants()
	var lists := [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
	for i in range(0, p.size(), 5):
		var c := int(p[i + 4])
		var r := (c * 7919 % 628) * 0.01
		var s := 0.88 + (c * 131 % 25) * 0.01
		var x := p[i] + ((c * 37 % 21) - 10) * 0.012
		var z := p[i + 2] + ((c * 53 % 21) - 10) * 0.012
		(lists[int(p[i + 3])] as PackedFloat32Array).append_array(PackedFloat32Array([
			cos(r) * s, 0, sin(r) * s, x, 0, s, 0, p[i + 1], -sin(r) * s, 0, cos(r) * s, z]))
	var names := ["bush", "tree1", "tree2", "tree3"]
	for i in 4:
		var mm: MultiMesh = trees[names[i]].multimesh
		mm.instance_count = 0
		mm.instance_count = lists[i].size() / 12
		if mm.instance_count > 0:
			mm.buffer = lists[i]
