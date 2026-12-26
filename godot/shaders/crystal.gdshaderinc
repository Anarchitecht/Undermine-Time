// The colours of time crystals: three hues a third of the colour circle apart, which move round the
// circle together, once in 180 seconds. Made in the OKLab colour space, where a hue keeps its strength.
// rules.gd computes the same in R.crystal.
vec3 crystal(float k, float t) {
	float a = 6.2831853 * (k / 3.0 + 0.55 + t / 180.0);
	float l = 0.77 + 0.07 * cos(a - 1.9);   // yellow is bright, or it looks brown
	vec2 q = 0.165 * vec2(cos(a), sin(a));
	vec3 m = vec3(l + 0.3963378 * q.x + 0.2158038 * q.y, l - 0.1055613 * q.x - 0.0638542 * q.y, l - 0.0894842 * q.x - 1.2914855 * q.y);
	m = m * m * m;
	vec3 c = vec3(dot(m, vec3(4.0767417, -3.3077116, 0.2309699)), dot(m, vec3(-1.2684380, 2.6097574, -0.3413194)), dot(m, vec3(-0.0041961, -0.7034186, 1.7076147)));
	return pow(clamp(c, 0.0, 1.0), vec3(0.4545));
}
