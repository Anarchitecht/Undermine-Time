# The three levels of graphics, and the file that keeps the choice.
extends RefCounted

const FILE := "user://graphics.cfg"
const NAMES := ["Fast", "Normal", "Fine"]


static func level() -> int:
	var c := ConfigFile.new()
	return clampi(c.get_value("graphics", "level", 1), 0, 2) if c.load(FILE) == OK else 1


static func keep(n: int) -> void:
	var c := ConfigFile.new()
	c.set_value("graphics", "level", n)
	c.save(FILE)


# Fast: jagged edges and coarse shadows. Normal: the edges of shapes are smoothed with 2
# samples. Fine: 4 samples, sharper shadows, and bright things shine on their surroundings.
static func use(n: int, view: Viewport, sun: DirectionalLight3D, e: Environment) -> void:
	view.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][n]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][n], true)
	# One shadow picture: game.gd fits it to the view, so a second one would hold the same things.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	e.glow_enabled = n == 2
	e.glow_intensity = 0.5
	e.glow_bloom = 0.0
	e.glow_hdr_threshold = 0.92
