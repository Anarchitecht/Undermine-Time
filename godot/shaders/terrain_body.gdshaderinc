// The ground: lightness by elevation, grass on the surface of soil, other materials by pattern (§18.4), sight (§10.6), zones (§5.8),
// see-through ground and level views (§18.5). UV holds the cell, UV2 the material and level.
// Solid shapes of stone, metal and crystals (solid.rs) have more bits beside the material, and their shade
// in the fraction of the level.

uniform sampler2D sight_a : filter_nearest, repeat_disable;
uniform sampler2D sight_b : filter_nearest, repeat_disable;
uniform vec3 colours[8] : source_color;
uniform int style = 0;
uniform int cut = 14;
uniform int see = 0;
uniform vec3 depth[15] : source_color;
uniform bool grid = false;
uniform float tear = 0.0;
#include "res://shaders/patterns.gdshaderinc"
#include "res://shaders/crystal.gdshaderinc"

varying flat ivec2 cell;
varying flat ivec2 code;
varying vec3 wpos;
varying vec3 wnrm;
// Bits of a solid shape: 1 a shape, 2 on a wall, 4 the ground of the joints, then the tone from 0 to 15.
varying flat int hidden;
varying flat int solid;
varying float shade_of;
#ifdef ROOM
#include "res://shaders/through.gdshaderinc"
varying flat float away;
#endif

void vertex() {
	cell = ivec2(UV + 0.5);
	code = ivec2(UV2 + 0.5);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = NORMAL;
	int dir = code.x >> 10;
	solid = (code.x >> 3) & 127;
	code.x &= 7;
	// A wall is one thing: seen from behind, none of its blocks shows.
	float turn = float(dir) * 1.0471976;
	vec3 out_ = -vec3(cos(turn), 0.0, sin(turn));
	hidden = (solid & 2) == 2 && dot(CAMERA_POSITION_WORLD - wpos, out_) < 0.0 ? 1 : 0;
	shade_of = (UV2.y - floor(UV2.y + 0.5)) * 2.5;
#ifdef ROOM
	// The number of steps from the nearest person stands in the hundreds above the level.
	away = float(code.y / 200) - 1.0;
	code.y %= 200;
	POSITION = through(PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
#endif
}

// Direction to the sun (game.gd), and plates of each material in one cell width.
const vec3 SUN = vec3(-0.3531, 0.7880, 0.5043);
const float SCALE[8] = { 1.5, 1.5, 2.3, 2.9, 3.4, 1.0, 1.5, 4.6 };

void fragment() {
	if (hidden == 1) {
		discard;
	}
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
	bool shape = (solid & 1) == 1;
	bool on_wall = (solid & 2) == 2;
	bool up = shape ? !on_wall : wnrm.y > 0.3;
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
	bool wall = shape ? on_wall : abs(wnrm.y) <= 0.5;
	vec2 uv = wall ? vec2(wpos.x * 0.6 + wpos.z, wpos.y * 1.3) : wpos.xz;
	float g = 0.13 + 0.70 * float(clamp(lvl, 0, 14)) / 14.0;
	vec3 col = vec3(g);
	float glow = 0.0;
	float dark = 0.0;
	float mesh = 0.0;
	vec2 slope = vec2(0.0);
	int look = int(b.g);
	bool farm = sky && up && (look & 1) == 1;
	bool mud = sky && up && (look & 2) == 2;
	// The pattern is read once, at the scale of the material.
	vec2 at = farm ? uv * 2.0 : uv * SCALE[clamp(mat, 0, 7)];
	vec4 p = pattern(at, !farm && !shape && (mat == 2 || mat == 3 || mat == 4 || mat == 7) ? ROCK : SOIL);
	vec2 relief = p.ba - 0.5;
	// Broad, faint patches keep the patterns from showing that they repeat.
	vec4 broad = pattern(uv * 0.31 + 5.0, SOIL);
	if (mat == 6 || (sky && state == 0)) {
		// Unknown cells have the colour of the background, whatever light falls on them.
		dark = 0.7 + 0.6 * broad.r;
	} else if (shape && !farm) {
		// Blocks, nuggets and crystals: the form gives the light, so one look into a pattern is enough.
		float tone = float(solid >> 3) / 15.0;
		float ao = 1.0 - shade_of;
		if (mat == 4) {
			float gem = floor(min(tone * 3.0, 2.0));
			col = crystal(gem, TIME) * (0.42 + 0.34 * ao + 0.12 * fract(tone * 3.0));
			// The faces of a crystal mirror the sky at different angles.
			col += 0.45 * pow(max(dot(reflect(-normalize(CAMERA_POSITION_WORLD - wpos), wnrm), SUN), 0.0), 6.0);
			glow = 0.06 + 0.16 * ao;
		} else {
			// Rock of a quarry. A steep face shows the layers of the rock, a level one its weathered top.
			float steep = smoothstep(0.75, 0.45, abs(wnrm.y));
			vec2 q = steep > 0.5 ? vec2(wpos.x * 0.8 + wpos.z * 0.6, wpos.y) : wpos.xz;
			vec4 grain = pattern(q * vec2(6.0, 7.0), SOIL);
			vec4 crack = pattern(q * 5.0 + 3.0, ROCK);
			float bed_y = wpos.y - 0.07 * wpos.x - 0.05 * wpos.z + 0.05 * broad.r;
			float layer = pattern(vec2(bed_y * 26.0, 0.5 + broad.g), SOIL).r;
			vec3 stone = mix(vec3(0.45, 0.44, 0.42), vec3(0.62, 0.61, 0.58), tone);
			stone = mix(stone, vec3(0.55, 0.47, 0.36), 0.40 * smoothstep(0.52, 0.70, broad.g));
			if (mat == 3) {
				stone = mix(vec3(0.34, 0.30, 0.28), vec3(0.47, 0.43, 0.40), tone);
			}
			if (mat == 7) {
				stone *= 0.92;
			}
			stone *= 0.62 + 0.62 * grain.r + 0.10 * grain.g;
			stone *= mix(1.0, 0.50 + 0.85 * layer, steep);
			// Fine cracks, and lichen on what the weather reaches.
			stone *= mix(mat == 3 ? 0.72 : 0.86, 1.0, smoothstep(0.02, 0.09, crack.r));
			float moss = sky && up ? (1.0 - steep) * smoothstep(0.56, 0.68, grain.r * 0.4 + broad.r * 0.6) : 0.0;
			stone = mix(stone, vec3(0.45, 0.47, 0.28), (mat == 3 ? 0.25 : 0.40) * moss);
			slope = (grain.ba - 0.5) * 0.9 + (crack.ba - 0.5) * (mat == 3 ? 0.35 : 0.15);
			if (mat == 3) {
				// Seams of ore cut through all blocks as sheets that stand steeply in the rock.
				vec2 s = wpos.xz + wpos.y * vec2(0.5, 0.35);
				float bend = pattern(s * 0.9 + 9.0, SOIL).r - 0.5;
				float d = abs(fract(dot(s, vec2(0.46, 0.80)) * 0.95 + 0.9 * bend) - 0.5) / 0.95;
				float wide = 0.045 + 0.16 * smoothstep(0.35, 0.70, pattern(s * 0.7 + 1.0, SOIL).r);
				float ragged = d + 0.09 * (crack.g - 0.5) + 0.05 * (grain.g - 0.5);
				float rust = smoothstep(wide + 0.13, wide, ragged);
				float ore = smoothstep(wide, wide - 0.025, ragged);
				stone = mix(stone, vec3(0.46, 0.25, 0.13) * (0.7 + 0.6 * grain.r), 0.75 * rust);
				vec3 metal = mix(vec3(0.72, 0.42, 0.20), vec3(0.98, 0.76, 0.42), crack.g) * (0.55 + 0.65 * grain.r);
				stone = mix(stone, metal, ore);
				// Bits of bare metal glitter as the view moves.
				vec3 n = normalize(wnrm + vec3(crack.g - 0.5, 0.0, fract(crack.g * 7.0) - 0.5) * 1.3);
				float shine = pow(max(dot(reflect(-normalize(CAMERA_POSITION_WORLD - wpos), n), SUN), 0.0), 12.0);
				stone += ore * shine * vec3(1.0, 0.85, 0.60);
				glow = 0.06 * ore;
			}
			col = stone * (0.45 + 0.85 * g) * mix(0.42, 1.0, smoothstep(0.0, 0.75, ao));
		}
		if ((solid & 4) == 4) {
			// Between the shapes lies broken rock and earth.
			vec4 grit = pattern(uv * 9.0, ROCK);
			vec3 dust = mat == 3 ? vec3(0.34, 0.24, 0.17) : vec3(0.50, 0.44, 0.35);
			col = (mat == 4 ? vec3(0.22, 0.20, 0.24) : dust) * (0.35 + 0.80 * g) * (0.65 + 0.5 * grit.g) * mix(0.6, 1.0, smoothstep(0.02, 0.12, grit.r));
			slope = (grit.ba - 0.5) * 1.2;
			glow = 0.0;
		}
		if (mud) {
			col = mix(vec3(0.20, 0.155, 0.11), vec3(0.36, 0.30, 0.23), smoothstep(0.35, 0.65, p.r)) * (0.7 + 0.5 * g) * mix(0.45, 1.05, ao);
			glow = 0.0;
		}
	} else {
		if (mat == 1) {
			col *= (0.92 + 0.10 * p.r + 0.06 * p.g) * (0.955 + 0.09 * broad.r);
			slope = relief * 0.42;
			// Bare earth, with clods and crumbs where it was dug or filled. No plates: those are stone.
			vec4 clod = pattern(uv * 5.5 + 2.0, SOIL);
			bool dug = sky && up && (look & 16) == 16;
			vec3 earth = mix(vec3(0.40, 0.27, 0.17), vec3(0.62, 0.45, 0.30), smoothstep(0.25, 0.75, clod.r));
			earth *= (sky ? 0.42 + 0.78 * g : 0.75 + 0.9 * g) * (0.84 + 0.32 * p.g);
			// A slope shows the earth under the grass.
			float worn = dug ? 1.0 : smoothstep(0.93, 0.80, wnrm.y + 0.10 * (p.r - 0.5));
			if (dug) {
				slope = (clod.ba - 0.5) * 1.5 + relief * 0.8;
			}
			if (sky && up && !dug) {
				// Grass: blades in tufts of three greens. Its lightness follows the elevation.
				vec4 blade = pattern(vec2(uv.x * 9.0 + broad.g * 2.0, uv.y * 4.0), SOIL);
				vec4 tuft = pattern(uv * 1.1 + 3.0, ROCK);
				vec3 green = mix(vec3(0.42, 0.68, 0.27), vec3(0.62, 0.78, 0.35), smoothstep(0.35, 0.65, broad.r));
				green = mix(green, vec3(0.33, 0.60, 0.28), 0.55 * smoothstep(0.55, 0.75, tuft.g));
				col = green * (0.10 + 0.86 * g) * (0.78 + 0.44 * blade.r) * (0.94 + 0.12 * p.g);
				slope = relief * 0.5 + (blade.ba - 0.5) * 0.5;
				col = mix(col, earth, worn);
			} else {
				col = earth;
			}
			if (wall) {
				// Layers of soil on a face.
				col *= 0.90 + 0.10 * smoothstep(0.25, 0.75, abs(fract(wpos.y * 4.9 + broad.r * 1.6) - 0.5) * 2.0);
			}
		} else if (mat == 2) {
			col *= (0.94 + 0.30 * p.g) * mix(0.50, 1.0, smoothstep(0.02, 0.10, p.r)) * (0.95 + 0.10 * broad.r);
			slope = relief * 1.5;
		} else if (mat == 3) {
			float fleck = smoothstep(0.70, 0.74, p.g) * smoothstep(0.05, 0.12, p.r);
			col *= (0.72 + 0.2 * p.g) * mix(0.5, 1.0, smoothstep(0.02, 0.08, p.r));
			col += fleck * vec3(0.40, 0.27, 0.13) * (0.75 + 0.25 * sin(TIME * 1.5 + wpos.x * 3.0 + wpos.z * 2.0));
			slope = relief * 1.5;
		} else if (mat == 4) {
			// Crystals within crystals: small facets on large ones, each large one with one of the three hues.
			vec4 small = pattern(at * 3.1 + 7.0, ROCK);
			float gem = floor(min(p.g * 3.0, 2.0));
			if (small.g > 0.72) {
				gem += 1.0;
			}
			col = crystal(gem, TIME) * (0.62 + 0.55 * small.g) * (0.45 + 0.55 * smoothstep(0.0, 0.10, p.r));
			col *= 0.70 + 0.30 * smoothstep(0.0, 0.10, small.r);
			glow = 0.22;
			slope = relief * 1.6 + (small.ba - 0.5) * 1.2;
		} else if (mat == 5) {
			vec2 q = vec2(uv.x * 2.0 + 0.5 * mod(floor(uv.y * 3.0), 2.0), uv.y * 3.0);
			vec2 f = abs(fract(q) - 0.5);
			float r = fract(dot(floor(q), vec2(0.37, 0.61)) + 0.5 * fract(floor(q.y) * 0.29));
			col = vec3(0.52, 0.50, 0.46) * mix(0.90 + 0.18 * r, 0.52, smoothstep(0.40, 0.45, max(f.x, f.y)));
		} else if (mat == 7) {
			col *= 0.78 + 0.55 * smoothstep(0.45, 0.60, p.g);
			col *= mix(0.45, 1.0, smoothstep(0.02, 0.16, p.r));
			slope = relief * 2.4;
		}
		if (sky && up) {
			float fert = clamp(b.b / 10.0, 0.0, 1.0);
			if (farm) {
				// Rows of crops: thick and yellow on fertile ground, thin and cracked on depleted ground.
				float w = wpos.x * 22.0 + (broad.r - 0.5) * 3.0;
					float row = smoothstep(0.25, 0.75, 0.5 + 0.5 * sin(w)) * smoothstep(0.75, 0.15, p.g * (1.3 - fert));
				vec3 crop = mix(vec3(0.38, 0.31, 0.23), vec3(0.76, 0.69, 0.33) * (0.80 + 0.4 * p.g), fert * row);
				col = crop * (0.55 + 0.6 * g);
				slope = vec2(cos(w) * 0.45 * (0.3 + fert), 0.0);
				if (fert < 0.45) {
					col *= mix(0.6, 1.0, smoothstep(0.02, 0.10, abs(p.r - 0.5)));
				}
			}
			if (mud) {
				float w = p.r;
				col = mix(vec3(0.20, 0.155, 0.11), vec3(0.36, 0.30, 0.23), smoothstep(0.35, 0.65, w)) * (0.7 + 0.5 * g);
				slope *= 0.6;
			}
		}
	}
	// The outline of the hexagon in which the point lies.
	if (up) {
		float d;
		vec2 q = wpos.xz - middle_of(cell);
		int side = side_of(q, d);
		ivec2 n = cell + ((cell.y & 1) == 0 ? STEP_E[side] : STEP_O[side]);
		ivec2 size = textureSize(sight_a, 0);
		bool inside = n.x >= 0 && n.y >= 0 && n.x < size.x && n.y < size.y;
		int zone = int(a.g);
		if (sky && state != 0 && inside && d > 0.20) {
			// Little light reaches the foot of a step; its upper rim is worn and bright.
			float rise = texelFetch(sight_b, n, 0).a * 255.0 - b.a;
			if (rise > 0.5 && rise < 15.5) {
				col *= 1.0 - (0.18 + 0.08 * min(rise, 3.0)) * smoothstep(0.20, 0.52, d);
			} else if (rise < -0.5) {
				col *= 1.0 + 0.10 * smoothstep(0.38, 0.48, d);
			}
		}
		if (sky && (look & 8) == 8) {
			col *= vec3(0.86, 0.95, 0.98);
		}
		vec3 line = vec3(1.0);
		float amount = 0.0;
		float near = clamp(1.6 - fwidth(wpos.x) * 22.0, 0.0, 1.0);
		if (style != 0) {
			// Unseen ground in a view of a level: only the grid shows. A line is
			// at least about a picture point wide, so that it shows from far too.
			float w = fwidth(wpos.x) * 1.5;
			mesh = smoothstep(0.485 - w, 0.497 - 0.3 * w, d) * clamp(1.5 - w * 6.0, 0.25, 1.0);
		}
		if (grid || style != 0) {
			amount = smoothstep(0.468, 0.488, d) * 0.28 * near;
		}
		if (zone < 8 && (sky || style != 0) && !(sky && state == 0)) {
			line = colours[zone];
			amount = max(amount, smoothstep(0.462, 0.485, d) * 0.55 * near);
			// The border of a zone of control is a broad line.
			if (inside && d > 0.30) {
				int other = int(texelFetch(sight_a, n, 0).g * 255.0 + 0.5);
				if (other != zone) {
					amount = max(0.85 * smoothstep(0.36, 0.38, d), 0.30 * smoothstep(0.30, 0.42, d));
				}
			}
			col = mix(col, line * (0.35 + 0.65 * g), 0.07);
		}
		col = mix(col, line, amount);
		slope *= 1.0 - amount;
	}
	// Relief: a slope towards the sun is brighter, one away from it darker.
	float to_sun = wall ? slope.x * (wnrm.x * SUN.z - wnrm.z * SUN.x) + slope.y * SUN.y : dot(slope, SUN.xz);
	col *= clamp(1.0 + 1.25 * to_sun, 0.55, 1.45);
	// Fog: what is known but not in sight now.
	if (mat != 6) {
		bool seen = sky ? state == 2 : ((bits >> clamp(lvl, 0, 14)) & 1) == 1 || ((bits >> clamp(lvl + 1, 0, 14)) & 1) == 1;
		if (!seen) {
			col *= sky ? 0.58 : 0.5;
		}
	}
	vec3 shade = vec3(0.0);
#ifdef ROOM
	// People carry light: the space around them is bright, and fades into the dark of the tunnel.
	float lamp = 1.0 - 0.28 * away;
	col *= mix(vec3(0.62), vec3(0.86, 0.78, 0.66), lamp) * (wall ? 1.25 : 1.0);
	glow = max(glow, 0.10 + 0.22 * lamp);
	if (false) {
#else
	if (style != 0 && !sky && cut < 14) {
#endif
		if (lvl >= cut && up) {
			// The cut face of the ground is dark, so that rooms and tunnels stand out. What lies on
			// the surface above it shows faintly, so that the place is known.
			col *= 0.42;
			if (state != 0) {
				shade = (look & 8) == 8 ? vec3(0.014, 0.055, 0.085) : ((look & 1) == 1 ? vec3(0.052, 0.042, 0.010) : vec3(0.014, 0.032, 0.010));
				shade *= (look & 4) == 4 ? 1.8 : 1.0;
			}
		} else {
			// Dug space is bright, and takes the colour of its level with depth.
			float far = float(clamp(cut - lvl - 1, 0, 6));
			col = mix(col * 1.45, depth[clamp(lvl + (up ? 1 : 0), 0, 14)] * dot(col, vec3(0.4)), min(0.10 + 0.10 * far, 0.5)) * (1.0 - 0.09 * far);
		}
	}
	if (tear > 0.0) {
		float s = sin(wpos.x * 1.7 + TIME * 9.0) * sin(wpos.z * 1.3 - TIME * 7.0);
		col = mix(col, vec3(0.45, 0.75, 1.0) * dot(col, vec3(0.4)) * 2.0, tear * (0.55 + 0.45 * s));
	}
	if (dark > 0.0) {
		col = vec3(0.0);
	}
	ALBEDO = clamp(col, 0.0, 1.0);
	EMISSION = col * glow + vec3(0.0028, 0.0032, 0.0047) * dark;
	if (style != 0) {
		// Earth that nobody has looked into is plain and dark; the grid has the colour of the level.
		EMISSION += vec3(0.050, 0.038, 0.029) * dark + shade * (dark > 0.0 ? dark : 0.6) + depth[clamp(cut, 0, 14)] * 0.085 * mesh * (dark > 0.0 ? 1.0 : 0.35);
	}
	ROUGHNESS = 1.0;
#ifdef ROOM
	ALPHA = away > 2.5 ? 0.55 : 1.0;
#endif
}

void light() {
	// Two soft steps of light; level ground lies near the end of the second.
	float n = dot(NORMAL, LIGHT);
	float band = 0.42 * smoothstep(0.06, 0.34, n) + 0.46 * smoothstep(0.42, 0.94, n);
	DIFFUSE_LIGHT += (0.16 + band * ATTENUATION) * LIGHT_COLOR / PI;
}
