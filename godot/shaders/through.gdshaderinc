// Moves a point nearer in the depth buffer, before everything that is drawn in the usual way. Points
// treated so keep their order among themselves. Godot counts depth from 1 (near) to 0 (far); in this
// renderer z / w runs from 1 to -1.
vec4 through(vec4 p) {
	p.z = 0.9 * p.w + 0.09 * min(p.w, 1.0);
	return p;
}
