// The ground: grey by elevation, materials by pattern (§18.4), sight (§10.6), zones (§5.8),
// see-through ground and level views (§18.5). UV holds the cell, UV2 the material and level.
shader_type spatial;
render_mode cull_back, specular_disabled;

uniform sampler2D sight_a : filter_nearest, repeat_disable;
uniform sampler2D sight_b : filter_nearest, repeat_disable;
uniform vec3 colours[8] : source_color;
uniform int style = 0;
uniform int cut = 14;
uniform int see = 0;
uniform bool grid = false;
uniform float tear = 0.0;

varying flat ivec2 cell;
varying flat ivec2 code;
varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	cell = ivec2(UV + 0.5);
	code = ivec2(UV2 + 0.5);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = NORMAL;
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Distance to the nearest border between angular plates.
vec2 plates(vec2 p) {
	vec2 i = floor(p);
	float a = 9.0;
	float b = 9.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = i + vec2(float(x), float(y));
			vec2 o = c + vec2(hash(c), hash(c + 17.3));
			float d = distance(p, o);
			if (d < a) {
				b = a;
				a = d;
				id = hash(c + 3.1);
			} else if (d < b) {
				b = d;
			}
		}
	}
	return vec2(b - a, id);
}

const ivec2 STEP_E[6] = { ivec2(1, 0), ivec2(0, 1), ivec2(-1, 1), ivec2(-1, 0), ivec2(-1, -1), ivec2(0, -1) };
const ivec2 STEP_O[6] = { ivec2(1, 0), ivec2(1, 1), ivec2(0, 1), ivec2(-1, 0), ivec2(0, -1), ivec2(1, -1) };

void fragment() {
	int lvl = code.y;
	bool sky = lvl >= 100;
	if (sky) {
		lvl -= 100;
	}
	vec4 a = floor(texelFetch(sight_a, cell, 0) * 255.0 + 0.5);
	vec4 b = floor(texelFetch(sight_b, cell, 0) * 255.0 + 0.5);
	int state = int(a.r);
	int bits = int(a.b) | (int(a.a) << 8);
	int mat = code.x;
	bool up = wnrm.y > 0.3;
	if (style == 0 && sky && up && see != 2 && state != 0) {
		// Ordered dither: the ground stays in the opaque pass.
		int h = int(b.r);
		float keep = h == 2 ? 0.45 : (h == 1 && see == 0 ? 0.75 : 1.0);
		if (keep < 1.0) {
			ivec2 p = ivec2(FRAGCOORD.xy) & ivec2(3);
			int k = ((p.x ^ p.y) & 1) * 8 + (p.y & 1) * 4 + (((p.x >> 1) ^ (p.y >> 1)) & 1) * 2 + ((p.y >> 1) & 1);
			if ((float(k) + 0.5) / 16.0 > keep) {
				discard;
			}
		}
	}
	vec2 uv = abs(wnrm.y) > 0.5 ? wpos.xz : vec2(wpos.x * 0.6 + wpos.z, wpos.y * 1.3);
	float g = 0.13 + 0.70 * float(clamp(lvl, 0, 14)) / 14.0;
	vec3 col = vec3(g);
	float glow = 0.0;
	if (mat == 6 || (sky && state == 0)) {
		col = vec3(0.022, 0.022, 0.028) * (0.8 + 0.4 * noise(uv * 2.0));
	} else {
		if (mat == 1) {
			col *= 0.93 + 0.14 * noise(uv * 3.0) * (0.6 + 0.4 * noise(uv * 11.0));
			if (!sky) {
				col *= 0.94 + 0.08 * step(0.5, fract((uv.x + uv.y) * 3.0));
			}
		} else if (mat == 2) {
			vec2 p = plates(uv * 2.3);
			col *= (0.92 + 0.42 * p.y) * mix(0.45, 1.0, smoothstep(0.03, 0.09, p.x));
		} else if (mat == 3) {
			vec2 p = plates(uv * 2.9 + 7.0);
			float fleck = step(0.62, noise(uv * 9.0));
			col *= (0.72 + 0.2 * p.y) * mix(0.5, 1.0, smoothstep(0.02, 0.07, p.x));
			col += fleck * vec3(0.36, 0.25, 0.13) * (0.7 + 0.3 * sin(TIME * 1.5 + wpos.x * 3.0 + wpos.z * 2.0));
		} else if (mat == 4) {
			vec2 p = plates(uv * 3.4 + 3.0);
			col = mix(vec3(0.35, 0.8, 0.9), vec3(0.85, 1.0, 1.0), p.y) * (0.55 + 0.45 * smoothstep(0.0, 0.12, p.x));
			glow = 0.35 + 0.15 * sin(TIME * 2.0 + p.y * 9.0);
		} else if (mat == 5) {
			vec2 q = vec2(uv.x * 2.0 + 0.5 * mod(floor(uv.y * 3.0), 2.0), uv.y * 3.0);
			vec2 f = fract(q);
			col = vec3(0.52, 0.50, 0.46) * (min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) < 0.07 ? 0.55 : 0.95 + 0.1 * hash(floor(q)));
		} else if (mat == 7) {
			vec2 p = plates(uv * 4.6 + 1.0);
			col *= p.y > 0.55 ? 1.3 : 0.8;
			col *= mix(0.55, 1.0, smoothstep(0.02, 0.1, p.x));
		}
		if (sky && up) {
			int look = int(b.g);
			float fert = b.b / 10.0;
			if ((look & 1) == 1) {
				float row = 0.5 + 0.5 * sin(wpos.x * 22.0);
				vec3 crop = mix(vec3(0.42, 0.36, 0.28), vec3(0.72, 0.68, 0.36), clamp(fert, 0.0, 1.0) * row);
				col = crop * (0.55 + 0.6 * g);
				if (fert < 0.45) {
					col *= mix(0.6, 1.0, smoothstep(0.0, 0.08, plates(uv * 2.0).x));
				}
			}
			if ((look & 2) == 2) {
				float w = noise(uv * 2.4);
				col = mix(vec3(0.24, 0.19, 0.14), vec3(0.36, 0.30, 0.23), w) * (0.7 + 0.5 * g);
			}
		}
	}
	// The outline of the hexagon in which the point lies.
	vec2 mid = vec2(float(cell.x) + 0.5 + 0.5 * float(cell.y & 1), float(cell.y) * 0.8660254 + 0.57735);
	vec2 q = wpos.xz - mid;
	if (up) {
		float e0 = abs(q.x);
		float e1 = abs(q.x * 0.5 + q.y * 0.8660254);
		float e2 = abs(-q.x * 0.5 + q.y * 0.8660254);
		float d = max(e0, max(e1, e2));
		int zone = int(a.g);
		vec3 line = vec3(1.0);
		float amount = 0.0;
		float near = clamp(1.6 - fwidth(wpos.x) * 22.0, 0.0, 1.0);
		if (grid || style != 0) {
			amount = smoothstep(0.468, 0.488, d) * 0.28 * near;
		}
		if (zone < 8 && (sky || style != 0) && !(sky && state == 0)) {
			line = colours[zone];
			amount = max(amount, smoothstep(0.462, 0.485, d) * 0.55 * near);
			// The border of a zone of control is a broad line.
			int side = 0;
			if (e0 >= e1 && e0 >= e2) {
				side = q.x > 0.0 ? 0 : 3;
			} else if (e1 >= e2) {
				side = q.x * 0.5 + q.y * 0.8660254 > 0.0 ? 1 : 4;
			} else {
				side = -q.x * 0.5 + q.y * 0.8660254 > 0.0 ? 2 : 5;
			}
			ivec2 n = cell + ((cell.y & 1) == 0 ? STEP_E[side] : STEP_O[side]);
			ivec2 size = textureSize(sight_a, 0);
			if (n.x >= 0 && n.y >= 0 && n.x < size.x && n.y < size.y) {
				int other = int(texelFetch(sight_a, n, 0).g * 255.0 + 0.5);
				if (other != zone && d > 0.36) {
					amount = 0.85;
				}
			}
			col = mix(col, line * (0.35 + 0.65 * g), 0.07);
		}
		col = mix(col, line, amount);
	}
	// Fog: what is known but not in sight now.
	if (mat != 6) {
		bool seen = sky ? state == 2 : ((bits >> clamp(lvl, 0, 14)) & 1) == 1 || ((bits >> clamp(lvl + 1, 0, 14)) & 1) == 1;
		if (!seen) {
			col *= sky ? 0.58 : 0.5;
		}
	}
	if (style == 1) {
		col *= 1.0 - 0.12 * float(clamp(cut - lvl, 0, 6));
	}
	if (tear > 0.0) {
		float s = sin(wpos.x * 1.7 + TIME * 9.0) * sin(wpos.z * 1.3 - TIME * 7.0);
		col = mix(col, vec3(0.45, 0.75, 1.0) * dot(col, vec3(0.4)) * 2.0, tear * (0.55 + 0.45 * s));
	}
	ALBEDO = clamp(col, 0.0, 1.0);
	EMISSION = col * glow;
	ROUGHNESS = 1.0;
}

void light() {
	float n = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float band = 0.18 + 0.42 * smoothstep(0.10, 0.16, n) + 0.40 * smoothstep(0.52, 0.60, n);
	DIFFUSE_LIGHT += band * LIGHT_COLOR / PI;
}
