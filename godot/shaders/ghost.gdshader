// Cells marked by a tool: a translucent prism with bright edges.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform bool through = true;
varying vec3 lpos;
void vertex() {
	lpos = VERTEX;
}
void fragment() {
	vec2 q = lpos.xz;
	float d = max(abs(q.x), max(abs(q.x * 0.5 + q.y * 0.8660254), abs(-q.x * 0.5 + q.y * 0.8660254)));
	bool flat_face = abs(lpos.y) < 0.001 || abs(lpos.y - 1.0) < 0.001;
	float edge = flat_face ? smoothstep(0.44, 0.47, d) : max(step(lpos.y, 0.06), step(0.94, lpos.y));
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * mix(0.34, 0.95, edge);
}
