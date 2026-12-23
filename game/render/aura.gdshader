shader_type canvas_item;
render_mode unshaded;
// Aura tubuh sembilan undak. Dua lembar per pemilik: belakang (di balik tubuh) dan depan. Titik 0,0 = kaki, satuan px layar.
#include "res://render/light_dither.gdshaderinc"
#include "res://render/vfx/derau.gdshaderinc"
uniform int undak = 1;
uniform float depan = 0.0;
uniform float sk = 1.0;          // besar pemilik dibanding tokoh 32 px
uniform float kuat = 0.7;
uniform float benih = 0.0;
uniform float tumbuh = 1.0;      // 0..1, mekar saat undak baru dipasang
uniform vec3 tangga[6];
uniform vec3 aksen[6];
varying vec2 w;
void vertex() { w = VERTEX; }

const float GEPENG = 0.42;
bool sisi(float dalam) { return (dalam > 0.0) == (depan > 0.5); }      // dalam > 0 = lebih dekat ke kamera

void fragment() {
	vec2 pp = floor(w);
	float bay = bayer4(pp);
	vec2 d = (pp + 0.5) / sk / max(tumbuh, 0.05);
	float y = -d.y, ix = -1.0, al = 1.0, t = floor((TIME + benih * 9.0) * 14.0) / 14.0;
	bool emas = false, blk = depan < 0.5;
	int U = undak;

	if (U == 9 && blk) {        // langit sendiri: lingkar sinar luas di belakang kepala
		vec2 q = d + vec2(0.0, 25.0);
		float r = length(q), a = atan(q.y, q.x) + t * 0.10, z = a / PUTAR * 28.0 + 28.0, f = abs(fract(z) - 0.5), pj = mod(floor(z), 2.0) < 0.5 ? 62.0 : 51.0;
		if (r > 42.0 && r < pj && f * PUTAR / 28.0 * r < 2.2 * (1.0 - (r - 42.0) / (pj - 42.0)) + 0.35) { ix = 4.6 - (r - 42.0) / 20.0 * 3.0; emas = true; }
		if (abs(r - 39.5) < 0.9) { ix = 5.0; emas = true; }
		else if (abs(r - 36.0) < 0.55) ix = 3.0;
	}
	if ((U == 7 || U == 8) && blk) {        // roda dharma; di undak 8 tinggal lingkar tipis
		vec2 q = d + vec2(0.0, 23.0);
		float r = length(q), a = atan(q.y, q.x) + t * 0.22, z = a / PUTAR * 8.0 + 8.0, f = abs(fract(z) - 0.5) * PUTAR / 8.0 * r;
		if (abs(r - 30.0) < (U == 7 ? 1.2 : 0.6)) { ix = 4.6; emas = true; }
		else if (U == 7) {
			if (abs(r - 25.5) < 0.6) { ix = 3.2; emas = true; }
			else if (r > 6.0 && r < 25.0 && f < 0.75) { ix = 3.6; emas = true; }
			else if (r > 26.0 && r < 29.0 && fract(z * 3.0) < 0.35) ix = 4.0;
			else if (r > 31.0 && r < 37.0 && f < 2.2 * (1.0 - (r - 31.0) / 6.0)) { ix = 5.0 - (r - 31.0) * 0.4; emas = true; }
			else if (abs(r - 6.0) < 0.8) { ix = 4.4; emas = true; }
		}
	}
	if ((U == 5 || U == 9) && blk) {        // sayap cahaya
		float kep = sin(t * 1.7) * 0.07;
		vec2 q = vec2(abs(d.x) - 3.0, y - 17.0);
		for (int i = 0; i < 8; i++) {
			float g = float(i) / 7.0, a = mix(-0.42, 1.12, g) + kep * (0.4 + g), L = mix(23.0, 46.0, sin(g * 2.5));
			vec2 l = rot(q, -a);
			l.y -= l.x * l.x * 0.006;
			float s = l.x / L;
			if (s <= 0.0 || s >= 1.0) continue;
			float hw = 3.3 * pow(sin(3.1416 * pow(s, 0.65)), 0.7), e = hw - abs(l.y);
			if (e < 0.0) continue;
			ix = e < 0.85 ? 4.7 : 2.4 + s * 1.6;
			al = e < 0.85 ? 1.0 : 0.62;
		}
	}
	if (U == 2 || U == 3) {     // api Qi berongga
		if (blk) {
			float R = U == 2 ? 44.0 : 30.0, yy = y / R;
			if (yy > -0.1 && yy < 1.25) {
				float n = vn(vec2(d.x * 0.24, d.y * 0.13 + t * 3.2)) * 0.7 + vn(vec2(d.x * 0.5, d.y * 0.3 + t * 5.0)) * 0.3;
				float lebar = 12.0 * (yy < 0.25 ? 0.8 + yy * 0.8 : 1.0 - (yy - 0.25) * 0.72), v = lebar + (n - 0.42) * (6.0 + yy * 13.0) - abs(d.x);
				if (yy > 0.7) v -= (yy - 0.7) * 26.0 * (1.0 - n);
				if (v > 0.0 && v < 3.0) ix = 1.8 + v;
				else if (v >= 3.0 && bay < 0.35) { ix = 2.0; al = 0.7; }
			}
		}
	}
	if (U <= 2 || U == 4) {     // kabut di kaki
		float m = 1.0 - length(vec2(d.x / (U == 1 ? 27.0 : 32.0), (y - (blk ? 5.0 : -1.0)) / (blk ? 11.0 : 5.0)));
		float n = puf(vec2(d.x / 8.0 + t * 0.35, y / 5.0 - t * 0.22) + benih * 20.0);
		if (m > 0.0 && n * 0.75 + m * 0.7 > 0.72 && ix < 0.0) { ix = 1.6 + n * 2.6 + m; al = 0.5 + 0.3 * m; if (bay > 0.35 + m * 1.3) ix = -1.0; }
	}
	if (U == 3 || U == 6) {     // dua pita Qi melilit tubuh
		float T = U == 3 ? 42.0 : 34.0;
		for (int i = 0; i < 2; i++) {
			float f = y * 0.15 - t * (U == 3 ? 3.0 : 1.4) + float(i) * 3.1416, s = y / T;
			if (s < 0.0 || s > 1.0 || !sisi(sin(f))) continue;
			float A = U == 3 ? 14.0 + 5.0 * sin(s * 3.1416) : 22.0 - 9.0 * s, x = d.x - cos(f) * A, k = sqrt(1.0 + pow(sin(f) * 0.15 * A, 2.0));
			float hw = 1.9 * sin(3.1416 * s) + 0.4;
			if (abs(x) / k < hw) { ix = 4.8 - abs(x) / k / hw * 1.6 - (blk ? 1.3 : 0.0); al = 1.0; }
		}
	}
	if (U == 4 || U == 5) {     // cincin mengitari pinggang; di undak 4 ada dua, berlawanan arah
		for (int i = 0; i < (U == 4 ? 2 : 1); i++) {
			float R = i == 0 ? 23.0 : 30.0, tg = (U == 5 ? 1.0 : (i == 0 ? 17.0 : 9.0)) + sin(t * 1.3 + float(i) * 2.0) * 1.2;
			vec2 q = vec2(d.x, (d.y + tg) / GEPENG);
			if (!sisi(q.y)) continue;
			float r = length(q), g = length(vec2(q.x, q.y / GEPENG)) / max(r, 0.01), a = atan(q.y, q.x) * (i == 0 ? 1.0 : -1.0) + t * 0.9, z = fract(a / PUTAR * 9.0 + 9.0);
			float e = abs(r - R) / g;
			if (e < 0.8) { ix = 4.6 - (blk ? 1.2 : 0.0); al = 1.0; }
			else if (e < 2.1 && z < 0.34) { ix = 3.4; al = 1.0; }       // aksara di sepanjang cincin
		}
	}
	if (U >= 6 && U <= 8) {     // teratai di bawah kaki
		float R = (U == 6 ? 34.0 : 27.0) + sin(t * 1.1) * 0.8;
		for (int j = 0; j < 12; j++) {
			float a = (float(j) + 0.5) * PUTAR / 12.0 + 0.1;
			if (!sisi(sin(a) + 0.02)) continue;
			vec2 tip = vec2(cos(a) * R, sin(a) * R * GEPENG - (U == 6 ? 11.0 : 7.0) * (1.0 - max(sin(a), 0.0) * 0.55));
			float L = length(tip);
			vec2 ax = tip / L, q = d - vec2(0.0, 2.0);
			float s = dot(q, ax) / L, x = q.x * -ax.y + q.y * ax.x;
			if (s <= 0.35 || s >= 1.0) continue;
			float hw = (U == 6 ? 7.4 : 6.0) * pow(sin(3.1416 * pow(s, 0.9)), 0.8) * (0.55 + 0.45 * abs(ax.y));
			if (abs(x) > hw) continue;
			ix = hw - abs(x) < 0.95 ? 5.0 : 1.4 + s * 2.4;
			al = 0.92;
		}
	}
	if (U >= 8) {               // bintang mengorbit dengan ekor; di undak 8 garis edarnya tampak seperti bola langit
		for (int i = 0; i < 3 && U == 8; i++) {
			float R = i == 0 ? 37.0 : (i == 1 ? 46.0 : 41.0), tl = i == 0 ? 0.34 : (i == 1 ? -0.30 : 0.0), v = (d.y + 20.0 - d.x * tl) / 0.30;
			if (!sisi(v)) continue;
			float r = length(vec2(d.x, v)), g = length(vec2(d.x - v * tl / 0.30, v / 0.30)) / max(r, 0.01);
			if (abs(r - R) / g < 0.6) { ix = blk ? 2.4 : 3.8; al = 0.9; emas = i == 2; }
		}
		for (int i = 0; i < 7; i++) {
			float f = float(i), lj = i < 4 ? 0.75 : -0.55, tl = i < 4 ? 0.34 : -0.30, R = i < 4 ? 37.0 : 46.0, a = t * lj + f * (i < 4 ? 1.5708 : 2.0944);
			for (int k = 0; k < 7; k++) {
				float b = a - float(k) * 0.085 * sign(lj);
				if (!sisi(sin(b))) continue;
				vec2 q = d - vec2(cos(b) * R, sin(b) * R * 0.30 - 20.0 + cos(b) * R * tl);
				if (k == 0) {
					float v = 1.0 - (sqrt(abs(q.x) / 7.0) + sqrt(abs(q.y) / 7.0));
					if (v > 0.0) { ix = 3.6 + v * 5.0; al = 1.0; emas = false; }
				}
				else if ((ix < 0.0 || U == 8) && length(q) < 1.35 - float(k) * 0.09) { ix = 4.0 - float(k) * 0.45; al = 1.0; emas = false; }
			}
		}
	}
	if (U == 9 && !blk) {       // mahkota melayang di atas kepala
		float yb = y - 39.0 - sin(t * 1.4) * 1.2, x = abs(d.x);
		if (x < 11.0) {
			float dasar = x * x * 0.018, pk = x < 2.6 ? 11.0 * (1.0 - x / 2.6) : (x < 6.8 ? 8.0 * (1.0 - abs(x - 4.8) / 2.1) : 9.5 * (1.0 - abs(x - 9.2) / 2.2));
			float e = yb - dasar;
			if (e > 0.0 && e < 2.2) { ix = e < 1.0 ? 3.0 : 5.0; emas = true; al = 1.0; }
			else if (e >= 2.2 && e < 2.2 + pk) { ix = 5.0 - (e - 2.2) * 0.16; emas = true; al = 1.0; }
			if (length(vec2(x, e - 4.2)) < 1.3) { ix = 4.0; emas = false; }
		}
	}
	if (U >= 7 && blk && ix < 0.0) {        // riak tenang di tanah, melebar pelan
		vec2 q = vec2(d.x, d.y / GEPENG);
		float r = length(q), g = length(vec2(q.x, q.y / GEPENG)) / max(r, 0.01);
		for (int i = 0; i < 2; i++) {
			float f = fract(t * 0.22 + float(i) * 0.5), R = mix(26.0, 34.0 + 5.0 * float(U), f);
			if (abs(r - R) / g < 0.7 && bay < 1.0 - f) { ix = 3.6 - f * 1.5; al = 0.8; }
		}
	}
	if (ix < 0.0) discard;
	int k = clamp(int(ix), 0, 5);
	COLOR = vec4(emas ? aksen[k] : tangga[k], al * kuat * min(1.0, tumbuh * 1.5));
}
