# The grid of prisms around the mouse (§18.5): the column of the cell under the mouse from the lowest
# level to the surface, each level in its colour, and the prisms of the nearest cells on the level that
# the view shows. It appears in a view of a level, and while something is planned in the ground.
extends Node3D

const Art := preload("res://scripts/art.gd")
const NEAR := 3

var game: Node
var column := MeshInstance3D.new()
var patch := MeshInstance3D.new()


func _ready() -> void:
	var cells := [Vector2i.ZERO]
	column.mesh = _cage(cells, 15, 0.75)
	cells = []
	for y in range(-NEAR, NEAR + 1):
		for x in range(-NEAR, NEAR + 1):
			if absi(x + y) <= NEAR:
				cells.append(Vector2i(x, y))
	patch.mesh = _cage(cells, 1, 0.5)
	for m: MeshInstance3D in [column, patch]:
		var s := ShaderMaterial.new()
		s.shader = load("res://shaders/wire.gdshader")
		s.set_shader_parameter("pointer", true)
		s.set_shader_parameter("depth", PackedColorArray(Art.DEPTH))
		m.material_override = s
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)


# The edges of prisms, `tall` levels high, each drawn once. They fade with the distance.
static func _cage(cells: Array, tall: int, strong: float) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var done := {}
	var edge := func(p: Vector3, q: Vector3, level: int) -> void:
		var key := ((p + q) * 50.0).round()
		if done.has(key):
			return
		done[key] = true
		var far := Vector2(p.x + q.x, p.z + q.z).length() * 0.5
		var a_ := strong * clampf(1.15 - far / (NEAR + 0.6), 0.0, 1.0)
		for k: Array in [[p, -1.0], [p, 1.0], [q, 1.0], [p, -1.0], [q, 1.0], [q, -1.0]]:
			v.append(k[0])
			n.append((q - p).normalized())
			uv.append(Vector2(a_, 0))
			uv2.append(Vector2(level, k[1]))
	for c: Vector2i in cells:
		var m := Vector3(c.x + c.y * 0.5, 0, c.y * 0.8660254)
		for l in tall:
			for d in 6:
				var one := m + Vector3(cos(PI / 6 + PI / 3 * d), 0, sin(PI / 6 + PI / 3 * d)) * 0.57735
				var two := m + Vector3(cos(PI / 2 + PI / 3 * d), 0, sin(PI / 2 + PI / 3 * d)) * 0.57735
				var lo := Vector3(0, l * Art.LH, 0)
				var hi := Vector3(0, (l + 1) * Art.LH, 0)
				edge.call(one + hi, two + hi, l)
				edge.call(one + lo, one + hi, l)
				if l == 0:
					edge.call(one + lo, two + lo, l)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv2
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return out


func _process(_delta: float) -> void:
	var cut: bool = game.land.style != 0
	var plans: bool = game.tool.get("kind", "") in ["tunnel", "dig", "charge"]
	visible = game.started and game.hover.size() == 3 and (cut or plans)
	if not visible:
		return
	# The cell in the plane of the cut: there the player points.
	var c: int = game.hover[2]
	position = game.place(c, 0)
	position.y = 0.0
	var k: PackedInt32Array = game.bridge.cell(c)
	var top: int = k[1] if k[0] >> 15 & 1 == 1 else 8
	column.material_override.set_shader_parameter("roof", top)
	patch.visible = cut
	if cut:
		patch.position.y = game.land.high() * Art.LH
		patch.material_override.set_shader_parameter("base", game.land.high())
