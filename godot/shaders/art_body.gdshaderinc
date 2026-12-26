// Structures and things (art.gdshader, art_cut.gdshader): the light of stones, boards, tiles and straw
// is read from pictures computed once at the start (crates/godot-bridge/src/look.rs, surfaces).
#include "res://shaders/art.gdshaderinc"
#include "res://shaders/patterns.gdshaderinc"

// The size of one repetition of each picture, in cell widths.
const vec2 REPEAT[6] = { vec2(4.0, 4.0), vec2(2.0, 2.472), vec2(2.32, 2.0), vec2(2.04, 2.0), vec2(2.24, 2.04), vec2(2.0, 2.472) };
uniform sampler2DArray made : filter_linear_mipmap, repeat_enable;

varying vec3 lpos;
varying vec3 spot;

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	seem = vec3(look.x, look.y, 0.0);
	bend(p, n, UV, UV2, vec4(0.0), TIME);
	int stuff = UV2.x < 0.5 ? int(UV2.y + 0.5) : 0;
	spot = vec3(stuff > 0 ? UV / REPEAT[stuff] : vec2(VERTEX.x + VERTEX.z * 1.7, VERTEX.y * 1.4) * 0.5, float(stuff));
	VERTEX = p;
	NORMAL = n;
	lpos = p;
	wy = (MODEL_MATRIX * vec4(p, 1.0)).y;
}

void fragment() {
#ifdef CUT
	if (hidden(FRAGCOORD)) {
		discard;
	}
#endif
	vec3 c = COLOR.rgb;
	if (COLOR.a < 0.375) {
		// Lit facets over a light from within, and a bright border where the face turns away.
		vec3 g = crystal(floor(COLOR.r * 2.0 + 0.5), TIME) * (0.28 + 0.85 * COLOR.g);
#ifdef CUT
		if (seem.y > 0.02 && pattern(spot.xy * 4.4, ROCK).r < seem.y * 0.11) {
			g *= 0.25;
		}
#endif
		float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0);
		g = mix(g, vec3(1.0), 0.45 * smoothstep(0.70, 1.0, COLOR.g));
		ALBEDO = g * 0.75;
		EMISSION = g * 0.42 + vec3(0.25 * rim * COLOR.g);
	} else if (COLOR.a < 0.75) {
		ALBEDO = vec3(0.0);
		EMISSION = c;
	} else {
		c *= texture(made, spot).r * 1.275;
#ifdef CUT
		if (seem.y > 0.02) {
			// Cracks show the hit points that are lost, and soot a structure near its end.
			vec4 p = pattern(spot.z > 0.5 ? spot.xy * 3.4 : spot.xy * 4.4, ROCK);
			if (p.r < seem.y * 0.11) {
				c *= 0.25;
			}
			c *= 1.0 - 0.45 * seem.y * smoothstep(0.40, 0.70, p.g);
		}
#endif
		// Less light near the ground.
		c *= clamp(0.62 + lpos.y * 0.54, 0.62, 1.0);
		if (lpos.y > look.w - 0.02) {
			// The open top of what is being built.
			c = mix(c, vec3(0.42, 0.36, 0.28), 0.75);
		}
		ALBEDO = c;
	}
	ROUGHNESS = 1.0;
}

void light() {
	float n = dot(NORMAL, LIGHT);
	float band = 0.32 * clamp(n * 8.3 - 0.33, 0.0, 1.0) + 0.30 * clamp(n * 7.1 - 3.27, 0.0, 1.0);
	// A thin bright rim on the lit side separates the shape from the ground.
	float rim = clamp(2.1 - 5.5 * dot(NORMAL, VIEW), 0.0, 1.0) * clamp(n * 3.3, 0.0, 1.0);
	DIFFUSE_LIGHT += (0.04 + (band + 0.25 * rim) * ATTENUATION) * LIGHT_COLOR / PI;
}
