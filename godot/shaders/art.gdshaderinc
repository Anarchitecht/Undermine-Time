// Figures and structures: vertex colours, limbs that swing about their joint, cuts of the level
// views. UV2.x is the limb (0 none, 1 and 2 legs, 3 and 4 arms, 5 a turning part), UV holds the
// height and the side of its joint; the alpha of a vertex colour of 0.5 marks a plain colour.
uniform float cut_y = 1000.0;
uniform vec4 look = vec4(1.0, 0.0, 0.0, 1.0);   // solidity, damage, flash, height built
// Figures are drawn many at a time; each brings phase, walk, act (plus 10 when frozen) and
// solidity in INSTANCE_CUSTOM.

varying flat vec3 seem;   // solidity, damage, flash
varying float wy;

vec3 turn_x(vec3 p, float y, float a) {
	p.y -= y;
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x, c * p.y - s * p.z + y, s * p.y + c * p.z);
}

void bend(inout vec3 p, inout vec3 n, int limb, float joint, vec4 pose, float t) {
	float a = 0.0;
	if (pose.z > 9.5) {
		pose.z -= 10.0;
		t = 0.0;
	}
	float swing = sin(t * 9.0 + pose.x) * pose.y;
	int act = int(pose.z + 0.5);
	float beat = fract(t * (act == 2 ? 1.0 : 1.4) + pose.x * 0.159);
	if (limb == 1) {
		a = swing;
	} else if (limb == 2) {
		a = -swing;
	} else if (limb == 3) {
		a = -swing * 0.8;
		if (act == 1) {
			a = -0.7 - 1.3 * abs(sin(3.14159 * beat));
		} else if (act == 3) {
			a = -1.15;
		} else if (act == 4) {
			a = -2.5 + 0.5 * sin(t * 6.0 + pose.x);
		}
	} else if (limb == 4) {
		a = swing * 0.8;
		if (act == 1) {
			a = -0.7 - 1.3 * abs(sin(3.14159 * beat));
		} else if (act == 2) {
			a = beat < 0.55 ? -2.7 * smoothstep(0.0, 0.5, beat) : mix(-2.7, -0.5, smoothstep(0.55, 0.7, beat));
		} else if (act == 3) {
			a = -1.15;
		} else if (act == 4) {
			a = -2.5 - 0.5 * sin(t * 6.0 + pose.x);
		}
	}
	if (limb == 5) {
		float w = t * 1.2;
		p.xz = mat2(vec2(cos(w), sin(w)), vec2(-sin(w), cos(w))) * p.xz;
		n.xz = mat2(vec2(cos(w), sin(w)), vec2(-sin(w), cos(w))) * n.xz;
	} else if (limb > 0) {
		p = turn_x(p, joint, a);
		n = turn_x(n, 0.0, a);
	}
	// A breath while standing, a bob while walking.
	if (act < 5) {
		p.y += abs(sin(t * 9.0 + pose.x)) * pose.y * 0.03;
	}
	p.y *= look.w;
}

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
