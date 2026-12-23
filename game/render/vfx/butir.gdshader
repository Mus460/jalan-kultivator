shader_type canvas_item;
render_mode unshaded, skip_vertex_transform;
// Butir berfisika yang seluruh lintasannya dihitung GPU dari keadaan awal: CPU hanya bekerja saat butir lahir.
// basis x = laju tanah, basis y = (laju naik, ukuran); custom = (mulai, lama, jenis, palet); color = (tinggi awal, hambat, gravitasi, benih)
#include "res://render/vfx/derau.gdshaderinc"
uniform sampler2D ramp : filter_nearest, repeat_disable;
uniform float now;
uniform mat2 proyeksi = mat2(1.0);
uniform vec2 pemain;     // sudah di layar
uniform vec2 angin;
varying vec2 w;
varying flat vec4 A;     // titik layar, arah ekor
varying flat vec4 K;     // u, jenis, palet, ukuran
varying flat vec2 B;     // benih, umur
const int PIJAR = 0, KEPING = 1, BARA = 2, SERPIH = 3, JIWA = 4, KELOPAK = 5, TETES = 6, KEDIP = 7;

void vertex() {
	float t = now - INSTANCE_CUSTOM.x, life = INSTANCE_CUSTOM.y, u = t / max(life, 0.001);
	vec2 p = proyeksi * MODEL_MATRIX[3].xy, v = proyeksi * MODEL_MATRIX[0].xy;
	float vz = MODEL_MATRIX[1].x, s = MODEL_MATRIX[1].y, z = COLOR.x, drag = max(COLOR.y, 0.01), g = COLOR.z, sd = COLOR.w;
	int k = int(INSTANCE_CUSTOM.z + 0.5);
	float tt = t, vzn = vz - g * t;
	if (g > 0.0) {       // jatuh, memantul sekali, lalu diam
		float tl = (vz + sqrt(max(vz * vz + 2.0 * g * z, 0.0))) / g;
		if (t < tl) z += vz * t - 0.5 * g * t * t;
		else {
			float v2 = (g * tl - vz) * (k == KEPING || k == SERPIH ? 0.38 : 0.0), t2 = t - tl, d2 = 2.0 * v2 / g;
			z = t2 < d2 ? v2 * t2 - 0.5 * g * t2 * t2 : 0.0;
			tt = tl + min(t2, d2) * 0.5;
			vzn = t2 < d2 ? v2 - g * t2 : 0.0;
			if (k == PIJAR || k == TETES) u = 1.0;
		}
	} else z += vz * (1.0 - exp(-drag * t)) / drag;
	vec2 q = p + v * (1.0 - exp(-drag * tt)) / drag;
	vec2 sv = v * exp(-drag * tt) + vec2(0.0, -vzn);
	if (k == BARA || k == KELOPAK) { q += angin * t * 0.5 + vec2(sin(t * 5.0 + sd * 40.0), cos(t * 3.7 + sd * 30.0) * 0.4) * 5.0 * min(t * 2.0, 1.0); }
	if (k == JIWA) {     // menyebar, menggantung sesaat, lalu tersedot ke pemain
		float a = smoothstep(0.28, 1.0, u); a *= a;
		vec2 q2 = mix(q - vec2(0.0, z), pemain + vec2(0.0, -14.0), a);
		sv = (pemain + vec2(0.0, -14.0) - q) * a * 3.0 + sv * (1.0 - a);
		q = q2; z = 0.0;
	}
	A = vec4(floor(q - vec2(0.0, z)) + 0.5, sv);
	K = vec4(u, float(k), INSTANCE_CUSTOM.w, s);
	B = vec2(sd, t);
	float h = (t < 0.0 || u >= 1.0 || life <= 0.0) ? 0.0 : s + (k == PIJAR || k == JIWA ? 9.0 : 4.0);
	w = A.xy + VERTEX * h;
	VERTEX = inverse(proyeksi) * w;
}

void fragment() {
	vec2 d = floor(w) + 0.5 - A.xy;
	int k = int(K.y + 0.5);
	float u = K.x, s = K.w, ix = -1.0;
	if (k == PIJAR || k == JIWA) {
		float l = length(A.zw);
		vec2 dr = A.zw / max(l, 0.01);
		float len = min(l * (k == JIWA ? 0.05 : 0.028), 8.0) * (1.0 - u * 0.5), a = clamp(-dot(d, dr), 0.0, len);
		if (length(d + dr * a) < 0.72 * s) ix = 5.0 - a / 8.0 * 2.5 - u * u * 3.0;
		if (k == JIWA && abs(d.x) + abs(d.y) < 1.6 && ix < 0.0) ix = 3.0;
	} else if (k == KEPING) {
		vec2 q = floor(d + floor(s * 0.5));
		if (q.x >= 0.0 && q.y >= 0.0 && q.x < s && q.y < s && (u < 0.75 || fract(B.y * 12.0) < 0.6)) ix = q.y >= s - 1.0 && s > 1.0 ? 1.0 : (q.x + q.y < 1.0 ? 4.0 : 3.0);
	} else if (k == SERPIH) {
		vec2 q = rot(d, floor(B.y * 12.0 + B.x * 8.0) * 0.7854);
		if (q.x > -s && q.x < s && abs(q.y) < (s - q.x) * 0.36 && (u < 0.7 || fract(B.y * 12.0) < 0.6)) ix = q.y < 0.0 ? 5.0 : 3.0;
	} else if (k == BARA) {
		float r = max(abs(d.x), abs(d.y));
		if (r < s * 0.5 + 0.1 && fract(B.y * 7.0 + B.x * 9.0) < 1.15 - u * 0.8) ix = 5.0 - u * 3.4;
	} else if (k == KELOPAK) {
		vec2 q = rot(d, floor(B.y * 8.0 + B.x * 8.0) * 0.7854);
		if (abs(q.x) < s && abs(q.y) < 1.0 + s * 0.25 * (1.0 - abs(q.x) / s) && (u < 0.7 || fract(B.y * 10.0) < 0.6)) ix = q.x < 0.0 ? 4.0 : 2.8;
	} else if (k == TETES) {
		if (abs(d.x) < s * 0.5 + 0.1 && abs(d.y) < s * 0.5 + 0.6 + min(abs(A.w) * 0.008, 1.5)) ix = d.y < 0.0 ? 5.0 : 3.4;
	} else {
		float g = s * sin(u * 3.1416) * (0.7 + 0.3 * sin(B.y * 20.0 + B.x * 30.0));
		if (min(abs(d.x), abs(d.y)) < 0.6 && abs(d.x) + abs(d.y) < g + 0.6) ix = 5.0 - (abs(d.x) + abs(d.y)) * 0.6;
	}
	if (ix < 0.0) discard;
	COLOR = vec4(texelFetch(ramp, ivec2(clamp(int(ix), 0, 5), int(K.z + 0.5)), 0).rgb, 1.0);
}
