// Derau murah bersama shader VFX. Semua dihitung di titik tengah piksel dunia, jadi tidak ada piksel halus.
const float PUTAR = 6.2831853;
float h1(float n) { return fract(sin(n * 91.3458) * 47453.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0)), f.x), f.y);
}
// gumpalan bulat: 1 di inti sel, 0 di sela
float puf(vec2 p) {
	vec2 c = floor(p);
	float a = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 o = c + vec2(float(i), float(j));
		vec2 d = p - o - vec2(h2(o), h2(o + 31.0));
		a = min(a, dot(d, d));
	}
	return 1.0 - sqrt(a);
}
float cepat(float x) { x = clamp(x, 0.0, 1.0); return 1.0 - (1.0 - x) * (1.0 - x) * (1.0 - x); }   // meletup lalu melambat
vec2 rot(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x - s * p.y, s * p.x + c * p.y); }
