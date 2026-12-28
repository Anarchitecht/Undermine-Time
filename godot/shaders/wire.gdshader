// Edges of tunnels and rooms, drawn through the ground in the colour of their level (§18.5), and the
// grid of prisms around the mouse. NORMAL is the direction of an edge, UV its cell, UV2 its level
// (plus 100 for the lines between the cells of a floor) and the side of the strip.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 1;

uniform sampler2D sight_a : filter_nearest, repeat_disable;
uniform vec3 depth[15] : source_color;
uniform int style = 0;
uniform int cut = 14;
uniform int mask = 32767;
uniform int see = 0;
// For the grid around the mouse: UV.x is how strong a line is, and `base` is added to its level.
uniform bool pointer = false;
uniform int base = 0;
uniform int roof = 15;
varying flat vec4 colour;
varying float across;

void vertex() {
	int code = int(UV2.x + 0.5);
	bool faint = code >= 100;
	int lvl = (faint ? code - 100 : code) + (pointer ? base : 0);
	float a = 1.0;
	float wide = 1.6;
	if (pointer) {
		a = lvl < roof ? UV.x : 0.0;
	} else {
		ivec2 cell = ivec2(UV + 0.5);
		vec4 s = floor(texelFetch(sight_a, cell, 0) * 255.0 + 0.5);
		int bits = int(s.b) | (int(s.a) << 8);
		bool seen = ((bits >> clamp(lvl, 0, 14)) & 1) == 1;
		if (style == 0) {
			a = see == 2 || (see == 1 && !seen) ? 0.0 : 0.95;
			// On bright ground a line needs a dark border.
			wide = 4.6;
		} else if (style == 1) {
			if (lvl == cut) {
				a = 1.0;
				wide = 2.4;
			} else {
				a = lvl < cut ? 0.70 * pow(0.86, float(cut - lvl - 1)) : 0.26;
			}
		} else {
			a = ((mask >> clamp(lvl, 0, 14)) & 1) == 1 || style == 3 ? 0.8 : 0.0;
		}
		a *= (seen ? 1.0 : 0.6) * (faint ? 0.35 : 1.0);
	}
	across = sign(UV2.y);
	colour = vec4(depth[clamp(lvl, 0, 14)], a);
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 q = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX + NORMAL * 0.05, 1.0);
	vec2 along = (q.xy / q.w - p.xy / p.w) * VIEWPORT_SIZE;
	along = length(along) > 1e-5 ? normalize(along) : vec2(1.0, 0.0);
	// On a tall picture a line has more picture points.
	wide *= max(1.0, VIEWPORT_SIZE.y / 900.0);
	p.xy += vec2(-along.y, along.x) * sign(UV2.y) * wide / VIEWPORT_SIZE * p.w;
	POSITION = a > 0.0 ? p : vec4(0.0, 0.0, 9.0, 1.0);
}

void fragment() {
	ALPHA = colour.a;
	ALBEDO = style == 0 && !pointer ? colour.rgb * (1.0 - smoothstep(0.35, 0.6, abs(across))) : colour.rgb;
	ALPHA *= style == 0 && !pointer ? 1.0 - 0.45 * smoothstep(0.35, 0.6, abs(across)) : 1.0;
}
