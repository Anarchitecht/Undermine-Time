// Patterns computed once at the start (crates/godot-bridge/src/look.rs), read instead of computed
// for every pixel. Layer 0 is soil: soft noise, fine noise, slope in x and y (0.5 is level).
// Layer 1 is rock: distance to the border of a plate, number of the plate, slope in x and y.
uniform sampler2DArray pat : filter_linear_mipmap, repeat_enable;
const float SOIL = 0.0;
const float ROCK = 1.0;
// Plates in one repetition of a pattern.
const float PLATES = 16.0;

vec4 pattern(vec2 p, float layer) {
	return texture(pat, vec3(p / PLATES, layer));
}

// The two neighbours of a cell across the side with number 0 to 5.
const ivec2 STEP_E[6] = { ivec2(1, 0), ivec2(0, 1), ivec2(-1, 1), ivec2(-1, 0), ivec2(-1, -1), ivec2(0, -1) };
const ivec2 STEP_O[6] = { ivec2(1, 0), ivec2(1, 1), ivec2(0, 1), ivec2(-1, 0), ivec2(0, -1), ivec2(1, -1) };

// The side of a cell that is nearest to the point q (from the middle), and in d the distance to the
// middle measured towards that side: 0.5 at the side.
int side_of(vec2 q, out float d) {
	float a = q.x;
	float b = q.x * 0.5 + q.y * 0.8660254;
	float c = -q.x * 0.5 + q.y * 0.8660254;
	float e0 = abs(a);
	float e1 = abs(b);
	float e2 = abs(c);
	d = max(e0, max(e1, e2));
	if (e0 >= e1 && e0 >= e2) {
		return a > 0.0 ? 0 : 3;
	}
	if (e1 >= e2) {
		return b > 0.0 ? 1 : 4;
	}
	return c > 0.0 ? 2 : 5;
}

vec2 middle_of(ivec2 cell) {
	return vec2(float(cell.x) + 0.5 + 0.5 * float(cell.y & 1), float(cell.y) * 0.8660254 + 0.57735);
}
