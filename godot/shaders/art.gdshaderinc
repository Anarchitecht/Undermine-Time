// Figures and structures: vertex colours, parts that move, cuts of the level views.
// UV2.x is the part, UV2.y the material of a structure, or 100 + 10 * weapons + height of a figure.
// The alpha of a vertex colour below 0.75 marks a plain colour that shines by itself. Below 0.375 it
// marks a time crystal: red is its hue (0, 0.5, 1), green its lightness. Below 0.19 it has an outline.
#include "res://shaders/crystal.gdshaderinc"
uniform float cut_y = 1000.0;
uniform vec4 look = vec4(1.0, 0.0, 0.0, 1000.0);   // solidity, damage, 1 when wheels turn, height built
// Figures are drawn many at a time. Each brings in INSTANCE_CUSTOM: phase; walk, or the time since a
// strike or a death from 0 to 1; act, plus 20 when frozen; solidity, plus the flash of a hit.

varying flat vec3 seem;   // solidity, damage, flash
varying float wy;

vec3 turn_x(vec3 p, float y, float a) {
	p.y -= y;
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x, c * p.y - s * p.z + y, s * p.y + c * p.z);
}

vec3 turn_y(vec3 p, float x, float a) {
	p.x -= x;
	float c = cos(a);
	float s = sin(a);
	return vec3(c * p.x + s * p.z + x, p.y, -s * p.x + c * p.z);
}

#ifdef FIGURE

void bend(inout vec3 p, inout vec3 n, vec2 uv, vec2 uv2, vec4 pose, float t) {
	int limb = int(uv2.x + 0.5);
	int gear = int((uv2.y - 100.0) / 10.0);
	float h = uv2.y - 100.0 - 10.0 * float(gear);
	bool lash = (gear & 1) == 1;
	bool magic = (gear & 2) == 2;
	bool bow = gear == 4 || gear == 5;
	if (pose.z > 19.5) {
		pose.z -= 20.0;
		t = 0.0;
	}
	int act = int(pose.z + 0.5);
	float b = pose.y;                       // share of a strike or of a fall
	float w = (act == 2 || act == 9) ? 0.0 : pose.y;
	// Long legs take slower steps.
	float th = t * 8.0 / sqrt(h) + pose.x;
	float s = sin(th);
	float c = cos(th);

	// Angles: legs and knees, arms and elbows, arms inwards, held things, body.
	vec2 leg = vec2(s, -s) * w * 1.05;
	vec2 knee = vec2(0.06) + w * 1.9 * max(vec2(-c, c), 0.0);
	vec2 arm = vec2(-s, s) * w * 0.85;
	vec2 elbow = vec2(-0.18 - 0.75 * w) + vec2(-1.0, 1.0) * s * w * 0.35;
	vec2 inward = vec2(0.0);
	vec2 held = vec2(9.0);                  // 9: held things turn with the hand
	float lean = 0.16 * w;
	float twist = 0.22 * s * w;
	float nod = 0.0;
	float gaze = w > 0.0 || act != 0 ? 0.0 : 0.55 * sin(t * 0.7 + pose.x) * smoothstep(0.1, 0.6, sin(t * 0.31 + pose.x * 2.0));
	float low = 0.0;
	float pull = 0.0;
	float coil = -2.3;
	float aim = 1.25;
	float beat = fract(t * 0.85 + pose.x * 0.159);
	bool stand = false;

	if (magic) {
		arm.x *= 0.35;
		elbow.x = -0.55;
		arm.x -= 0.25;
		held.x = 0.05 - 0.12 * s * w;
	} else if (bow) {
		held.x = 0.35 + arm.x * 0.5;
	}
	if (act == 1) {
		// The pickaxe goes up slowly and comes down fast.
		float r = smoothstep(0.05, 0.55, beat) - smoothstep(0.58, 0.70, beat);
		arm = vec2(mix(-0.85, -2.45, r));
		elbow = vec2(mix(-0.25, -1.0, r));
		inward = vec2(0.50, -0.50);
		held.y = mix(0.75, -2.0, r);
		lean = mix(0.55, -0.10, r);
		stand = true;
	} else if (act == 5) {
		// The axe swings from the side.
		float r = smoothstep(0.05, 0.55, beat) - smoothstep(0.58, 0.68, beat);
		arm = vec2(mix(-1.25, -1.6, r));
		elbow = vec2(mix(-0.10, -0.9, r));
		inward = vec2(0.55, -0.35);
		held.y = mix(0.15, -0.9, r);
		twist = mix(-0.55, 0.95, r);
		lean = mix(0.28, 0.0, r);
		stand = true;
	} else if (act == 6) {
		float k = fract(t * 1.7 + pose.x * 0.159);
		float r = smoothstep(0.0, 0.55, k) - smoothstep(0.62, 0.76, k);
		arm = vec2(-0.75, mix(-0.85, -1.75, r));
		elbow = vec2(-0.75, mix(-0.35, -1.25, r));
		inward = vec2(0.40, -0.15);
		held.y = mix(0.35, -1.7, r);
		lean = mix(0.30, 0.10, r);
		stand = true;
	} else if (act == 10) {
		// The shovel goes in, lifts and throws to the side.
		float r = smoothstep(0.25, 0.55, beat) - smoothstep(0.80, 1.0, beat);
		arm = vec2(mix(-0.75, -1.15, r), mix(-0.35, -0.75, r));
		elbow = vec2(mix(-0.15, -0.6, r), mix(-0.45, -1.0, r));
		inward = vec2(0.55, -0.30);
		held.y = mix(0.85, -0.25, r);
		lean = mix(0.62, 0.12, r);
		twist = 0.85 * smoothstep(0.50, 0.68, beat) * r;
		stand = true;
	} else if (act == 7) {
		float r = sin(t * 4.0 + pose.x);
		arm = vec2(-1.05 + 0.35 * r, -1.05 - 0.35 * r);
		elbow = vec2(-0.35 - 0.3 * r, -0.35 + 0.3 * r);
		lean = 0.80;
		nod = -0.25;
		low = 0.09;
		stand = true;
	} else if (act == 11) {
		float r = t * 4.5 + pose.x;
		arm = vec2(-1.15 + 0.35 * sin(r));
		elbow = vec2(-0.55 + 0.45 * cos(r));
		inward = vec2(0.35, -0.35);
		lean = 0.28 + 0.12 * sin(r);
		stand = true;
	} else if (act == 3) {
		arm = vec2(-0.35) + arm * 0.25;
		elbow = vec2(-1.85);
		inward = vec2(0.25, -0.25);
		lean = 0.24 + 0.05 * abs(s) * w;
	} else if (act == 4) {
		float r = sin(t * 5.0 / sqrt(h) + pose.x);
		arm = vec2(-2.35 + 0.45 * r, -2.35 - 0.45 * r);
		elbow = vec2(-0.55 - 0.35 * r, -0.55 + 0.35 * r);
		leg = vec2(-0.60 - 0.50 * r, -0.60 + 0.50 * r);
		knee = vec2(1.0 + 0.6 * r, 1.0 - 0.6 * r);
		lean = 0.08;
		nod = -0.3;
	} else if (act == 8) {
		// Hanging from a glider.
		arm = vec2(-2.85);
		elbow = vec2(-0.25);
		leg = vec2(0.25 + 0.10 * sin(t * 1.7 + pose.x), 0.25 + 0.10 * sin(t * 1.7 + pose.x + 1.0));
		knee = vec2(0.45);
		lean = 0.20;
	} else if (act == 9) {
		arm = vec2(-2.2, -1.5) * smoothstep(0.0, 0.5, b);
		elbow = vec2(-0.6);
		leg = vec2(-0.35, 0.05) * smoothstep(0.1, 0.6, b);
		knee = vec2(1.0, 0.25) * sin(3.14159 * min(b * 1.4, 1.0)) + 0.1;
		held = vec2(9.0);
	} else if (act == 2) {
		// b counts from the moment of a strike: the blow, a rest, and the next swing backwards.
		float r = (1.0 - smoothstep(0.0, 0.10, b)) + smoothstep(0.42, 0.90, b);
		lean = mix(0.22, -0.06, r);
		stand = true;
		if (magic) {
			arm = vec2(mix(-1.55, -2.05, r), lash ? 0.0 : mix(-1.65, -0.75, r));
			elbow = vec2(mix(-0.10, -0.9, r), mix(-0.10, -1.3, r));
			held.x = mix(0.75, -0.30, r);
			twist = mix(0.35, -0.20, r);
		}
		if (bow) {
			// The bow points at the target; the other hand draws the string.
			pull = b < 0.05 ? 1.0 - b / 0.05 : smoothstep(0.35, 0.85, b);
			arm.x = -1.50;
			elbow.x = -0.05;
			held.x = 0.0;
			inward.x = 0.45;
			if (!lash) {
				arm.y = mix(-1.25, -1.35, pull);
				elbow.y = mix(-0.60, -2.05, pull);
				inward.y = mix(-0.55, -0.10, pull);
				lean = 0.0;
			}
		}
		if (lash) {
			arm.y = mix(-1.35, -2.75, r);
			elbow.y = mix(-0.05, -0.95, r);
			held.y = mix(0.0, -2.2, r);
			aim = mix(0.05, -2.3, r);
			coil = mix(0.25, -2.6, r) + 2.4 * sin(3.14159 * clamp(b / 0.18, 0.0, 1.0));
			twist = mix(0.40, -0.35, r);
			if (!magic && !bow) {
				arm.x = mix(0.45, -0.75, r);
				elbow.x = -0.8;
			}
		}
	}
	if (stand) {
		leg = vec2(-0.42, 0.36);
		knee = vec2(0.45, 0.18);
		low += 0.035;
	}

	int side = 0;
	if (limb == 1 || limb == 2 || limb == 6 || limb == 7) {
		side = (limb == 2 || limb == 7) ? 1 : 0;
		if (limb > 2) {
			p = turn_x(p, 0.235 * h, knee[side]);
			n = turn_x(n, 0.0, knee[side]);
		}
		p = turn_x(p, 0.45 * h, leg[side]);
		n = turn_x(n, 0.0, leg[side]);
		if (low > 0.05) {
			// Kneeling: the knees go forward.
			p.z += low * h * 0.4 * smoothstep(0.45 * h, 0.2 * h, p.y);
		}
	} else if (limb == 16) {
		float a = th * w * 2.0;
		p.z -= uv.y;
		p = turn_x(p, uv.x, a);
		p.z += uv.y;
		n = turn_x(n, 0.0, a);
	} else if (limb != 17) {
		float hold = -1.0;
		if (limb == 3 || limb == 8 || limb == 11) {
			hold = 0.0;
		} else if (limb == 4 || limb == 9 || limb == 10 || limb == 14 || limb == 15) {
			hold = 1.0;
			side = 1;
		}
		if (limb == 15) {
			// Only the tool that the work needs is there.
			bool tool = act == 0 || act == 1 || act == 5 || act == 6 || act == 10;
			int id = int(uv.y + 0.5);
			if (!tool || (id > 0 && id != (act == 0 ? 1 : act))) {
				p = vec3(uv.x, 0.375 * h, 0.0);
			}
		}
		if (hold >= 0.0) {
			float hy = 0.375 * h;
			float a = arm[side];
			float e = elbow[side];
			if (limb >= 10) {
				// A held thing turns about the hand, and the hand goes where the arm takes it.
				vec3 at = vec3(uv.x, hy, 0.0);
				vec3 q = p - at;
				float g = held[side] > 8.0 ? a + e : held[side];
				if (limb == 14) {
					// The whip is an arc: its direction changes evenly along its length.
					float len = 1.15 * h;
					float k = abs(coil) < 0.02 ? 0.02 : coil;
					float f = aim + k * uv.y;
					vec3 d = vec3(0.0, cos(f) - cos(aim), sin(f) - sin(aim)) * len / k;
					q = vec3(q.x, q.y * cos(f), q.y * sin(f)) + d;
					q.x += uv.y * uv.y * 0.12 * h * sin(t * 2.0 + pose.x) * (act == 2 ? 0.3 : 1.0);
					n = vec3(n.x, n.y * cos(f), n.y * sin(f));
				} else {
					if (limb == 11 && uv.y > 0.5) {
						q.z -= pull * 0.20 * h;
						if (uv.y > 1.5 && pull < 0.05) {
							q = vec3(0.0);
						}
					}
					q = turn_x(q, 0.0, g);
					n = turn_x(n, 0.0, g);
				}
				at = turn_x(at, 0.55 * h, e);
				at = turn_x(at, 0.715 * h, a);
				at = turn_y(at, uv.x, inward[side]);
				q = limb == 11 && act == 2 ? q : turn_y(q, 0.0, inward[side]);
				p = at + q;
			} else {
				if (limb > 7) {
					p = turn_x(p, 0.55 * h, e);
					n = turn_x(n, 0.0, e);
				}
				p = turn_x(p, 0.715 * h, a);
				n = turn_x(n, 0.0, a);
				p = turn_y(p, uv.x, inward[side]);
				n = turn_y(n, 0.0, inward[side]);
			}
		} else if (limb == 13) {
			p = turn_y(p, 0.0, gaze - twist * 0.6);
			n = turn_y(n, 0.0, gaze - twist * 0.6);
			p = turn_x(p, 0.77 * h, nod - lean * 0.6);
			n = turn_x(n, 0.0, nod - lean * 0.6);
		} else if (limb == 12) {
			// Cloth trails behind a walker and moves with the wind.
			float g = 0.42 * w + 0.05 * sin(t * 1.9 + pose.x + p.x * 5.0 / h) + 0.10 * w * sin(th * 2.0);
			g *= smoothstep(0.76 * h, 0.2 * h, p.y);
			p = turn_x(p, 0.62 * h, g);
		}
		// The body turns and leans about the hips.
		p = turn_y(p, 0.0, twist);
		n = turn_y(n, 0.0, twist);
		p = turn_x(p, 0.45 * h, lean);
		n = turn_x(n, 0.0, lean);
		p.y += act == 9 ? 0.0 : 0.005 * h * sin(t * 2.1 + pose.x);
	}
	if (limb != 16 && limb != 17) {
		p.y += (abs(c) * w * 0.045 - low) * h;
	}
	if (act == 9) {
		// The figure falls on its back and bounces once.
		float f = clamp(b * 2.2, 0.0, 1.0);
		float a = -1.52 * f * f - 0.06 * sin(3.14159 * clamp(b * 2.2 - 1.0, 0.0, 1.0));
		p = turn_x(p, 0.0, a);
		n = turn_x(n, 0.0, a);
		p.y += 0.085 * h * f - 0.24 * h * smoothstep(0.80, 1.0, b);
	}
	// A hit throws the body back a little.
	p = turn_x(p, 0.0, -0.16 * max(0.0, pose.w - 1.0));
}

// Skin and hair differ from figure to figure.
vec3 person(vec4 col, float id) {
	if (col.a > 0.85 && col.a < 0.95) {
		return col.rgb * mix(vec3(0.62, 0.52, 0.46), vec3(1.10, 1.08, 1.06), fract(id * 0.371));
	}
	if (col.a > 0.76 && col.a < 0.85) {
		return col.rgb * mix(vec3(0.45, 0.42, 0.42), vec3(1.9, 1.55, 1.10), fract(id * 0.713));
	}
	return col.rgb;
}

#else

void bend(inout vec3 p, inout vec3 n, vec2 uv, vec2 uv2, vec4 pose, float t) {
	int limb = int(uv2.x + 0.5);
	if (limb == 5) {
		float a = t * 0.8;
		p = turn_y(p, 0.0, a);
		n = turn_y(n, 0.0, a);
	} else if (limb == 20) {
		// Cloth in the wind: UV.x is the distance from the pole.
		float k = t * 5.0 - uv.x * 7.0;
		float amp = uv.x * 0.16;
		p.z += sin(k) * amp + uv.x * 0.10;
		p.y -= uv.x * uv.x * 0.12 + 0.03 * uv.x * sin(k * 0.6);
		n = normalize(vec3(-cos(k) * 0.7 * n.z, 0.15, n.z));
	} else if (limb == 21) {
		float a = look.z > 0.5 ? t * 2.2 : 0.4;
		p.z -= uv.y;
		p = turn_x(p, uv.x, a);
		p.z += uv.y;
		n = turn_x(n, 0.0, a);
	} else if (limb == 22) {
		p.y += 0.07 * sin(t * 1.6 + uv.x);
	} else if (limb == 23) {
		float k = p.z * 2.2 - t * 5.0;
		p.x += 0.16 * sin(k);
		p.y += 0.10 * sin(k * 0.7);
	}
	// What is not built yet lies flat on the part that stands.
	if (p.y > look.w) {
		p.y = look.w + (p.y - look.w) * 0.02;
	}
}

#endif

bool hidden(vec4 frag) {
	if (wy > cut_y) {
		return true;
	}
	if (seem.x < 0.99) {
		ivec2 p = ivec2(frag.xy) & ivec2(3);
		int k = ((p.x ^ p.y) & 1) * 8 + (p.y & 1) * 4 + (((p.x >> 1) ^ (p.y >> 1)) & 1) * 2 + ((p.y >> 1) & 1);
		return (float(k) + 0.5) / 16.0 > seem.x;
	}
	return false;
}
