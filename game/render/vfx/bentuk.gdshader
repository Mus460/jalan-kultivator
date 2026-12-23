shader_type canvas_item;
render_mode unshaded, skip_vertex_transform;
// Semua bentuk VFX besar. Satu MultiMesh per lapisan; setelah muat() CPU tidak menyentuhnya lagi.
// Warna selalu dari tangga palet (indeks 0 gelap .. 5 kilat), tepi selalu tegas atau dither Bayer.
// basis x = (R, sudut), basis y = (p1, p2); custom = (mulai, lama, jenis, palet); color = (benih, a, b, 1 = boleh menutupi pemain)
#include "res://render/light_dither.gdshaderinc"
#include "res://render/vfx/derau.gdshaderinc"
uniform sampler2D ramp : filter_nearest, repeat_disable;
uniform float now;
uniform sampler2D pl_tex : filter_nearest, repeat_disable;
uniform mat2 proyeksi = mat2(1.0);   // dunia -> layar untuk bentuk yang berdiri tegak
uniform mat2 lubang = mat2(1.0);      // w -> layar, untuk lubang siluet pemain
uniform vec4 pl_at;                 // pojok kiri atas sprite pemain (dunia), kolom px, baris px
uniform vec2 pl_cut = vec2(0.0);    // tinggi terlihat (0 = mati), 1 = dicerminkan
varying vec2 w;
varying flat vec2 o;
varying flat vec4 P;
varying flat vec4 K;                // umur, u, jenis, palet
varying flat vec4 S;

const int BUSUR = 1, BINTANG = 2, GELOMBANG = 3, LEDAK = 4, KRISTAL = 5, PETIR = 6, PUSAR = 7, BILAH = 8, KOMET = 9, RETAK = 10, NODA = 11, KUMPUL = 12,
	AURA = 13, PILAR = 14, ASAP = 15, MAHKOTA = 16, SEMBUR = 17, TANDA = 18, KILAP = 19, FORMASI = 20, GARIS = 21, URAT = 22, TERATAI = 23, SURYA = 24, NAGA = 25, TOPAN = 26, SEGEL = 27,
	BURUNG = 28, LILIT = 29, MEDAN = 30, GUNUNG = 31, PEDANG = 32, DHARMA = 33, TELAPAK = 34, PAGODA = 35, SAYAT = 36;

void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	o = proyeksi * MODEL_MATRIX[3].xy;
	P = vec4(MODEL_MATRIX[0].xy, MODEL_MATRIX[1].xy);
	K = vec4(age, age / max(INSTANCE_CUSTOM.y, 0.001), INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w);
	S = COLOR;
	int k = int(K.z + 0.5);
	vec2 h = vec2(P.x + 3.0), c = vec2(0.0);
	if (k == BUSUR) { h *= 1.05; }
	else if (k == BINTANG) h = vec2(P.x * (1.3 + P.z) + 3.0);
	else if (k == GELOMBANG || k == FORMASI || k == RETAK || k == NODA || k == MEDAN) h.y = P.x * (lubang[0][1] == 0.0 ? 0.75 : 1.0) + 3.0;
	else if (k == LEDAK || k == ASAP) { h = vec2(P.x * 1.35 + 3.0); c.y = -P.x * 0.2; }
	else if (k == KRISTAL || k == MAHKOTA) { h = vec2(P.x * 1.3 + 4.0, P.x * 1.1 + 4.0); c.y = -P.x * 0.6; }
	else if (k == PETIR) { vec2 d = vec2(cos(P.y), sin(P.y)) * P.x; h = abs(d) * 0.5 + vec2(26.0 + P.x * 0.12); c = d * 0.5; }
	else if (k == BILAH) h = vec2(P.x * 2.6 + 3.0);
	else if (k == KOMET) h = vec2(max(P.z, P.x) + P.x + 4.0);
	else if (k == KUMPUL) h = vec2(P.x + 4.0);
	else if (k == AURA) { h = vec2(P.z * 1.7 + 6.0, P.x * 0.65 + 6.0); c.y = -P.x * 0.45; }
	else if (k == PILAR) { h = vec2(P.x * 1.9 + 4.0, 170.0); c.y = -160.0; }
	else if (k == TERATAI) { h = vec2(P.x + 5.0, P.x * 0.85 + 5.0); c.y = -P.x * 0.25; }
	else if (k == SURYA) { h = vec2(P.z * 0.25 + P.x * 2.5, P.z * 0.5 + P.x * 2.5); c = vec2(P.z * 0.22, -P.z * 0.5); }
	else if (k == NAGA) { h = vec2(72.0, P.x * 0.5 + 30.0); c.y = -P.x * 0.5; }
	else if (k == TOPAN) { h = vec2(P.z * 1.35 + 8.0, P.x * 0.55 + 8.0); c.y = -P.x * 0.48; }
	else if (k == SEGEL) { h = vec2(P.x * 1.5 + 4.0, P.z * 0.5 + P.x * 1.6); c.y = -P.z * 0.5 - P.x * 0.8; }
	else if (k == BURUNG) h = vec2(P.x * 1.7 + 4.0);
	else if (k == LILIT) { h = vec2(P.x * 1.5 + 30.0, P.x * 0.8 + 34.0); c.y = -10.0; }
	else if (k == GUNUNG) { h = vec2(P.x * 1.15 + 4.0, max(P.z, 0.0) * 0.5 + P.x * 0.85 + 4.0); c.y = -max(P.z, 0.0) * 0.5 - P.x * 0.75; }
	else if (k == PEDANG) { h = vec2(P.x * 0.2 + 7.0 + (P.x + P.z) * 0.12, (P.x * 1.6 + P.z) * 0.5 + 4.0); c.y = 4.0 - h.y; }
	else if (k == DHARMA) { h = vec2(P.x * 0.86 + 4.0, P.x * 0.68 + 4.0); c.y = -P.x * 0.6; }
	else if (k == TELAPAK) { h = vec2(P.x * 1.15 + 4.0, P.z * 0.5 + P.x * 1.15 + 4.0); c.y = -P.z * 0.5 - P.x * 0.1; }
	else if (k == PAGODA) { h = vec2(P.x * 0.7 + 6.0, P.x * 0.66 + 6.0); c.y = -P.x * 0.5; }
	else if (k == SAYAT) h = abs(vec2(cos(P.y), sin(P.y))) * P.x + P.z + 5.0;
	if (age < 0.0 || age >= INSTANCE_CUSTOM.y || k == 0) h = vec2(0.0);
	w = o + c + VERTEX * h;
	VERTEX = inverse(proyeksi) * w;
}

// lingkaran di lapisan tanah sudah dipipihkan oleh kanvas gaya 2,5D; jangan dua kali
float pipih(float k) { return lubang[0][1] == 0.0 ? k : 1.0; }

// jarak ke kapsul a-b berjari r
float kaps(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a, g = b - a; return length(q - g * clamp(dot(q, g) / dot(g, g), 0.0, 1.0)) - r; }
float lereng(float x, float sd) { return max(1.0 - abs(x + 0.06) * 1.2, max(0.66 - abs(x - 0.46) * 1.25, 0.58 - abs(x + 0.56) * 1.35)) + (vn(vec2(x * 11.0 + sd * 20.0, 3.0)) - 0.5) * 0.17; }

float serong(vec2 q) { return (-q.x - q.y) * 0.7; }    // > 0 = sisi kiri atas, arah cahaya dunia

void fragment() {
	vec2 pp = floor(w);
	if (pl_cut.x > 0.0 && S.w < 0.5) {      // pemain selalu terlihat: siluetnya dilubangi dari semua efek
		vec2 m = floor(lubang * pp) - pl_at.xy;
		if (m.x >= 0.0 && m.x < 24.0 && m.y >= 0.0 && m.y < pl_cut.x) {
			float mx = pl_cut.y > 0.5 ? 23.0 - m.x : m.x;
			if (texelFetch(pl_tex, ivec2(int(pl_at.z + mx), int(pl_at.w + m.y)), 0).a > 0.5) discard;
		}
	}
	vec2 d = pp + 0.5 - o;
	float bay = bayer4(pp);
	float R = P.x, ang = P.y, p1 = P.z, p2 = P.w, sd = S.x;
	float t = floor(K.x * 30.0) / 30.0;                 // bentuk bergerak 30 langkah/detik
	float tn = floor(K.x * 15.0) / 15.0;                // isi (derau) 15 langkah/detik, seperti digambar tangan
	float u = clamp(K.y, 0.0, 1.0);
	int k = int(K.z + 0.5), pal = int(K.w + 0.5);
	float ix = -1.0, al = 1.0;

	if (k == BUSUR) {       // p1 = gaya 0 tegak, 1 mendatar, 2 berat; p2 = arah putar
		int g = int(p1 + 0.5);
		vec2 q = d;
		float an = ang;
		if (g == 1) { q.y /= 0.6; an = atan(sin(ang) / 0.6, cos(ang)); }
		vec2 l = rot(q, -an);
		l.y *= p2;
		float A = g == 2 ? 2.35 : (g == 1 ? 1.75 : 1.35);
		float W = R * (g == 2 ? 0.50 : (g == 1 ? 0.30 : 0.40));
		float h = mix(-A, A, cepat(u * 3.2 + 0.42));
		float tl = mix(-A, A * 0.98, smoothstep(0.08, 0.92, u));
		float r = length(l), a = atan(l.y, l.x), s = (a - tl) / max(h - tl, 0.02);
		if (s > 0.0 && s < 1.0 && r < R) {
			float wd = max(1.0, W * pow(s, 0.75) * min(1.0, (1.0 - s) * 7.0 + 0.12) * (1.0 - u * 0.55));
			float e = (R - r) / wd;
			float n = vn(vec2(r * 0.75 + sd * 40.0, a * 2.2 - tn * 6.0));       // garis lapisan searah tebasan
			if (e < 1.0 && n > e * 0.42 + (1.0 - s) * 0.30 + smoothstep(0.3, 1.0, u) * 0.95 - 0.12) ix = 5.4 - e * 3.4 - (1.0 - s) * 1.5 - u * 1.6;
		}
		if (g == 2 && ix < 0.0 && s > 0.12 && s < 0.86 && abs(r - R * 0.46) < 1.2 * s && u < 0.6) ix = 3.0;       // garis dalam: berat
	}
	else if (k == BINTANG) {        // kena: p1 = lonjong searah pukulan, p2 = jumlah serpih cahaya
		vec2 l = rot(d, -ang), l2 = rot(d, -ang - 0.7854);
		float r = length(d), g = 1.0 - smoothstep(0.10, 0.62, u);
		float v = 1.0 - (sqrt(abs(l.x) / (R * (1.0 + p1) * (0.35 + 0.65 * g))) + sqrt(abs(l.y) / (R * 0.75 * g + 0.4)));
		v = max(v, 1.0 - (sqrt(abs(l2.x)) + sqrt(abs(l2.y))) / sqrt(R * 0.55 * g + 0.2));
		v = max(v, (1.0 - r / (R * 0.36 * g + 0.1)) * 0.8);
		if (g > 0.0 && v > 0.0) ix = 2.6 + v * 9.0;
		if (u > 0.22 && r < R * 0.7 * (u - 0.1)) ix = -1.0;      // berlubang dari tengah
		float c = PUTAR / max(p2, 1.0), a = atan(l.y, l.x) + PUTAR;
		float id = floor(a / c), ca = (id + 0.3 + 0.4 * h1(id + sd * 77.0)) * c;
		float reach = R * (0.55 + 0.6 * h1(id * 3.0 + sd * 31.0)) * (1.0 + p1 * max(0.0, cos(ca)));
		float tip = reach * cepat(u * 1.5 + 0.18) * 1.25, back = reach * cepat(u * 1.2 - 0.12) * 1.2;
		if (r > back && r < tip && abs(a - ca) * r < 0.75) ix = max(ix, 5.0 - u * 3.5);
	}
	else if (k == GELOMBANG) {      // p1 = pipih, p2 = tebal
		vec2 q = vec2(d.x, d.y / p1);
		float r = length(q), gr = length(vec2(q.x, q.y / p1)) / max(r, 0.01);
		float e = (R * (0.42 + 0.58 * cepat(u * 1.15)) - r) / gr, th = max(1.0, p2 * (1.0 - u));
		if (e > 0.0 && e < th && vn(vec2(atan(q.y, q.x) * 4.0 + sd * 9.0, sd)) > u * 1.25 - 0.35) ix = 5.0 - e / th * 2.0 - u * 3.0;
		else if (e >= th && e < th * 2.0 && bay < 0.3 * (1.0 - u) * (1.0 - e / th / 3.0)) ix = 2.0;
	}
	else if (k == LEDAK) {      // p1 = panas tambahan per tingkat jurus
		float Rr = R * (0.5 + 0.5 * cepat(u * 4.5));
		vec2 q = d + vec2(0.0, u * R * 0.35);
		float r = length(q), a = atan(q.y, q.x);
		if (u < 0.085) { if (r < Rr * (0.72 + 0.34 * pow(abs(cos(a * 3.0 + sd * 6.0)), 5.0))) ix = r < Rr * 0.62 ? 5.0 : 4.0; }
		else {
			float n = puf(q / (R * 0.36) * (1.0 - 0.18 * u) + sd * 50.0) * 0.75 + vn(q / 3.4 + vec2(sd * 9.0, tn * 5.0)) * 0.25;
			float v = 1.0 - r / Rr + (n - 0.55) * 0.75;
			float hole = smoothstep(0.30, 1.0, u) * 1.12;
			v = min(v, (r / Rr - hole) * 1.5 + (n - 0.35) * 0.95 + (u < 0.35 ? 1.0 : 0.0));
			float heat = v * 1.9 + 0.62 + p1 * 0.25 - u * 2.1;
			if (v > 0.0) {
				if (heat > 0.0) ix = 1.6 + heat * 3.4 + (n - 0.5);
				else { pal = 8; ix = 1.2 + n * 2.0 + serong(q / Rr) * 1.3; if (v < 0.13) ix = 0.8; }
			}
		}
	}
	else if (k == KRISTAL) {        // bongkah es tumbuh dari tanah; p1 = jumlah tambahan
		int N = 6 + int(p1);
		for (int i = 0; i < N; i++) {
			float f = float(i), h = h1(f * 7.0 + sd * 113.0), h3 = h1(f * 3.0 + sd * 57.0);
			float side = (mod(f, 2.0) * 2.0 - 1.0) * (0.15 + 0.75 * h);
			vec2 b = vec2(side * R * 0.62, (f / float(N - 1) - 0.5) * R * 0.5);
			float g = (K.x - h3 * 0.045) / 0.075;
			g = g < 1.0 ? clamp(g, 0.0, 1.0) * 1.18 : 1.0 + 0.18 * max(0.0, 1.0 - (g - 1.0));
			float L = R * (1.05 - abs(side) * 0.55 + 0.25 * h3) * g;
			vec2 ax = normalize(vec2(side * 0.85, -1.0));
			vec2 q = d - b;
			float s = dot(q, ax) / max(L, 0.1), x = q.x * -ax.y + q.y * ax.x;
			float hw = R * (0.13 + 0.07 * h3) * (s < 0.3 ? 0.75 + s : (1.0 - s) / 0.7 * 1.05);
			if (s > 0.0 && s < 1.0 && abs(x) < hw) {
				float c = 3.6 - x / hw * 0.6 + (x < hw * -0.15 ? 1.0 : (x > hw * 0.35 ? -1.6 : 0.0)) + s * 0.6;
				if (hw - abs(x) < 1.0) c = x < 0.0 ? 5.0 : 1.0;
				float pecah = smoothstep(0.55, 1.0, u + h * 0.12);
				vec2 cel = floor(q / 3.0);
				if (h2(cel + f) > pecah * 1.1) ix = c;
			}
		}
	}
	else if (k == PETIR) {      // R = panjang, sudut = arah ke sumber; p1 = tebal, p2 = cabang
		vec2 l = rot(d, -ang);
		float s = l.x, seed = sd * 91.0;
		float env = min(1.0, s / 26.0) * min(1.0, (R - s) / 14.0 + 0.3) * min(1.0, R / 90.0);
		float jt = floor(min(K.x, 0.14) * 21.0) * 13.0;       // bentuk berganti beberapa kali di awal, lalu diam
		float x0 = 0.0, x1 = 0.0;
		for (int i = 0; i < 4; i++) {
			float fr = 46.0 / pow(2.1, float(i)), am = 17.0 / pow(1.9, float(i));
			float c = s / fr, i0 = floor(c), f = c - i0;
			float a0 = h1(i0 + seed + float(i) * 17.0 + jt) - 0.5, a1 = h1(i0 + 1.0 + seed + float(i) * 17.0 + jt) - 0.5;
			x0 += mix(a0, a1, f) * am * 2.0;
			x1 += (a1 - a0) / fr * am * 2.0;
		}
		x0 *= env; x1 *= env;
		float slope = sqrt(1.0 + x1 * x1);
		float hidup = 1.0 - smoothstep(0.25, 1.0, u);
		float hw = max(0.55, p1 * (u < 0.12 ? 1.0 : hidup * 0.7));
		float e = abs(l.y - x0) / slope;
		bool putus = vn(vec2(s * 0.09, seed)) < smoothstep(0.35, 1.0, u) * 1.1;
		if (s >= 0.0 && s <= R && !putus) {
			if (e < hw) ix = e < hw * 0.55 ? 5.0 : 4.0;
			else if (e < hw + 1.2) ix = 2.6;
			else if (e < hw * 2.0 + 6.0 && bay < 0.42 * hidup * (1.0 - (e - hw) / (hw + 6.0))) ix = 1.0;
		}
		for (int j = 0; j < int(p2 + 0.5); j++) {       // cabang turun menjauh, makin pendek ke dekat sasaran
			float f = float(j), h = h1(f + seed), sb = R * (0.22 + 0.74 * fract(h + f * 0.37)), lb = min(sb * 0.6, 26.0 + 60.0 * h1(f * 5.0 + seed));
			float v = (sb - s) / lb;
			if (v < 0.0 || v > 1.0) continue;
			float sg = mod(f, 2.0) * 2.0 - 1.0;
			float base = x0 + sg * (sb - s) * (0.45 + 0.35 * h) * min(1.0, v * 6.0);
			float zz = (abs(fract(s / 9.0 + h) - 0.5) - 0.25) * 9.0 * min(1.0, v * 4.0);
			float eb = abs(l.y - base - zz) / 1.6;
			if (eb < 0.75 * (1.2 - v * 0.6) && v < 1.25 - u * 1.5) ix = max(ix, v < 0.4 ? 4.0 : 3.0);
		}
	}
	else if (k == PUSAR) {      // garis angin melingkar; p1 = pipih, p2 = arah
		vec2 q = vec2(d.x, d.y / p1);
		float r = length(q), a = atan(q.y, q.x) * p2;
		for (int i = 0; i < 6; i++) {
			float f = float(i), h = h1(f + sd * 61.0);
			float rk = R * (0.25 + 0.75 * h1(f * 3.0 + sd * 17.0)) * (0.45 + 0.55 * cepat(u * 1.6));
			float hd = h * PUTAR + cepat(u) * (3.0 + 2.0 * h), len = 1.9 * (1.0 - u) + 0.2;
			float s = mod(hd - a, PUTAR) / len;
			if (s < 1.0 && abs(r - rk - s * 2.5) < (1.0 - s) * (1.0 - u) * 2.1 + 0.35) ix = max(ix, 5.0 - s * 2.6 - u * 1.6);
		}
	}
	else if (k == BILAH) {      // bilah angin terbang: sabit + garis udara
		vec2 l = rot(d, -ang);
		float r1 = length(l + vec2(R * 0.35, 0.0)), r2 = length(l + vec2(R * 0.92, 0.0));
		if (r1 < R && r2 > R * 1.02) {
			float v = min((R - r1) / (R * 0.22), (r2 - R * 1.02) / (R * 0.42));
			ix = 5.2 - (R - r1) / R * 5.5 + (vn(vec2(l.y * 0.6, l.x * 0.3 + tn * 14.0)) - 0.5) * 1.4;
			if (v < 0.12) ix = 2.0;
		} else if (l.x < R * 0.2) {
			float row = floor(l.y / 3.0), h = h1(row + sd * 13.0), x = fract((-l.x) / (R * 2.4) + h - tn * 3.4);
			if (abs(l.y) < R * 0.92 && abs(l.y - (row + 0.5) * 3.0) < 0.7 && x < 0.30 && -l.x < R * (1.1 + h)) ix = 3.8 - x * 6.0 + l.x / R;
		}
	}
	else if (k == KOMET) {      // peluru. p1 = panjang ekor, p2 = 0 api, 1 es, 2 bola qi, 3 air, 4 ekor pedang
		vec2 l = rot(d, -ang);
		int m = int(p2 + 0.5);
		float r = length(l), b = -l.x / max(p1, 1.0);
		if (m == 0) {
			float n = vn(vec2(l.x * 0.22 + tn * 13.0, l.y * 0.42 + sd * 20.0)) - 0.5;
			float v = 1.0 - r / R + n * 0.25;
			if (l.x < 0.0 && b < 1.0) v = max(v, (1.0 - abs(l.y + sin(b * 7.0 + tn * 24.0) * b * 2.0) / (R * (1.05 - b) + 0.6)) * (1.0 - b * 0.45) + n * (0.5 + b * 1.5) - b * 0.25);
			if (v > 0.0) ix = 1.3 + v * 5.8;
		} else if (m == 1) {
			float hw = l.x > 0.0 ? R * 0.62 * (1.0 - l.x / (R * 1.9)) : R * 0.62 * (1.0 + l.x / (R * 1.5));
			if (hw > 0.0 && abs(l.y) < max(hw, 0.6)) ix = abs(l.y) > hw - 1.0 ? 1.0 : (l.y < 0.0 ? 5.0 : 3.0);
			else if (l.x < 0.0 && b < 1.0 && abs(l.y) < R * 0.7 * (1.0 - b) && h2(floor(l * 0.5) + floor(tn * 15.0)) > 0.72 + b * 0.2) ix = 4.0 - b * 2.0;
		} else if (m == 2) {
			if (r < R) ix = 5.6 - r / R * 3.6;
			else if (l.x < 0.0 && b < 1.0 && abs(l.y - sin(b * 9.0 - tn * 20.0) * 2.0) < R * 0.55 * (1.0 - b)) ix = 3.0 - b * 2.5;
			float a = tn * 9.0;
			if (length(d - vec2(cos(a), sin(a) * 0.6) * (R + 2.0)) < 0.9) ix = 5.0;
		} else if (m == 3) {
			float n = vn(vec2(l.x * 0.3 + tn * 15.0, l.y * 0.6 + sd * 9.0)) - 0.5;
			float v = 1.0 - r / R;
			if (l.x < 0.0 && b < 1.0) v = max(v, 1.0 - abs(l.y) / (R * (1.0 - b) + 0.3) + n * 1.4 - b * 0.5);
			if (v > 0.0) ix = v < 0.22 ? 4.2 : 2.2 + v;
			if (length(d + vec2(R * 0.3, R * 0.35)) < 1.3) ix = 5.0;
		} else if (l.x < 0.0 && b < 1.0) {      // pita cahaya sejajar di belakang pedang
			float row = floor(l.y / 2.0), h = h1(row + 3.0 + sd * 7.0), lebar = R * smoothstep(-0.05, 0.3, b) * (1.0 - b * 0.5) + 0.6;
			if (abs(l.y) < lebar && abs(l.y - (row + 0.5) * 2.0) < 0.6 && b < 0.45 + 0.55 * h && vn(vec2(l.x * 0.12 + tn * 16.0, row * 5.0)) > 0.28 + b * 0.55) ix = 5.0 - b * 3.6 - abs(l.y) / R;
		}
	}
	else if (k == RETAK) {      // retakan tanah menyala lalu padam; p1 = cabang, p2 = 1 bekas petir (lebih rapat)
		vec2 q = vec2(d.x, d.y / pipih(0.62));
		float r = length(q), N = p1, c = PUTAR / N;
		float a = atan(q.y, q.x) + PUTAR + (vn(vec2(r * 0.17, sd * 30.0)) - 0.5) * (p2 > 0.5 ? 1.0 : 0.75) + (vn(vec2(r * 0.6, sd * 80.0)) - 0.5) * 3.0 / (r + 4.0);
		float id = floor(a / c), ca = (id + 0.25 + 0.5 * h1(mod(id, N) + sd * 23.0)) * c, len = R * (0.55 + 0.45 * h1(mod(id, N) * 5.0 + sd * 41.0));
		float f = r / (len * cepat(K.x * 9.0 + 0.3)), e = abs(a - ca) * r;
		float hw = (p2 > 0.5 ? 1.1 : 2.4) * (1.0 - f) + 0.35;
		float glow = clamp(1.0 - K.x * 2.2 - f * 0.4, 0.0, 1.0);
		if (f < 1.0 && e < hw && h2(pp + sd) > smoothstep(0.45, 1.0, u)) {
			if (glow > 0.03) ix = 2.0 + glow * 3.2;
			else { pal = 9; ix = 0.6; al = 0.7; }
		}
		else if (f < 1.0 && e < hw + 1.2 && e > hw && serong(vec2(cos(ca), sin(ca)).yx * vec2(1.0, -1.0)) > 0.0 && u < 0.8 && p2 < 0.5) { ix = 4.0; al = 0.6; }
	}
	else if (k == NODA) {       // sisa di tanah. p1: 0 hangus, 1 beku, 2 basah, 3 tersapu angin
		vec2 q = vec2(d.x, d.y / pipih(0.62));
		float r = length(q) / R, n = vn(d / 5.0 + sd * 70.0) * 0.65 + vn(d / 2.2 + sd * 30.0) * 0.35;
		float v = (1.0 - r + (n - 0.5) * 0.8) * min(1.0, 0.4 + K.x * 12.0) - smoothstep(0.55, 1.0, u) * 1.1;
		int m = int(p1 + 0.5);
		if (v > 0.0) {
			if (m == 0) {
				if (bay < v * 3.2) { ix = v > 0.42 ? 0.0 : 1.0; al = 0.62; }
				float bara = 1.0 - K.x * 0.55;
				if (h2(pp + sd * 9.0) > 0.93 && v > 0.12 && h2(pp + floor(tn * 5.0)) < bara) { ix = h2(pp) > 0.5 ? 5.0 : 4.0; al = 1.0; }
			} else if (m == 1) {
				float cr = puf(d / 7.0 + sd * 20.0);
				if (cr < 0.36) { ix = 5.0; al = 0.9; }
				else if (bay < v * 2.6) { ix = 3.0 + step(0.62, cr); al = 0.7; }
			} else if (m == 2) { if (bay < v * 5.0) { ix = 0.6; al = 0.38; } if (v > 0.1 && v < 0.22 && serong(d) > 0.0) { ix = 5.0; al = 0.5; } }
			else {
				vec2 l = rot(q, -ang);
				if (h1(floor(l.y / 2.0) + sd * 5.0) > 0.45 && v > 0.12 && fract(l.x / R * 0.8 + h1(floor(l.y / 2.0))) < 0.6) { ix = 4.0; al = 0.45; }
			}
		}
	}
	else if (k == KUMPUL) {     // Qi tertarik ke pusat dan mempercepat; p1 = jari inti akhir, p2 = jumlah
		for (int i = 0; i < int(p2 + 0.5); i++) {
			float f = float(i), h = h1(f * 3.0 + sd * 19.0), a = (f + h * 0.8) * PUTAR / p2;
			float ph = clamp((u - h * 0.45) / 0.55, 0.0, 1.0);
			float rr = R * (0.5 + 0.5 * h1(f + sd * 7.0)) * (1.0 - ph * ph);
			vec2 dr = vec2(cos(a + ph * 0.9), sin(a + ph * 0.9) * 0.8);
			vec2 a0 = dr * rr, b0 = dr * min(rr * (1.12 + ph * 0.5) + 2.0, R);
			vec2 ab = b0 - a0;
			float s = clamp(dot(d - a0, ab) / dot(ab, ab), 0.0, 1.0);
			if (ph > 0.0 && ph < 0.98 && length(d - a0 - ab * s) < 0.85 - s * 0.35) ix = max(ix, 5.0 - s * 3.0);
		}
		float r = length(d), c = p1 * u * u * (0.85 + 0.15 * sin(tn * 40.0));
		if (r < c) ix = 5.6 - r / c * 3.4;
	}
	else if (k == AURA) {       // nyala Qi berongga; R = tinggi, p1 = setengah lebar, p2 = kuat 0..1
		float y = -d.y / R;
		if (y > -0.12 && y < 1.25) {
			float n = vn(vec2(d.x * 0.24 + sd * 9.0, d.y * 0.13 + tn * 4.2)) * 0.7 + vn(vec2(d.x * 0.5, d.y * 0.3 + tn * 7.0)) * 0.3;
			float lebar = p1 * (y < 0.25 ? 0.8 + y * 0.8 : 1.0 - (y - 0.25) * 0.72);
			float v = lebar + (n - 0.42) * (5.0 + y * 12.0) - abs(d.x);
			if (y > 0.75) v -= (y - 0.75) * 26.0 * (1.0 - n);
			float tebal = 1.6 + 2.6 * p2, kuat = p2 * min(1.0, K.x * 6.0) * min(1.0, (1.0 - u) * 5.0);
			if (v > 0.0 && v < tebal) ix = 1.6 + v / tebal * 3.2;
			else if (v >= tebal && v < tebal + 5.0 && bay < 0.3) ix = 2.0;
			if (bay > kuat + 0.05) ix = -1.0;
		}
	}
	else if (k == PILAR) {      // tiang cahaya ke langit
		float W = R * cepat(u * 6.0) * (1.0 - smoothstep(0.45, 1.0, u) * 0.96), y = -d.y;
		W *= 1.0 + 0.8 * exp(-max(y, 0.0) / 9.0);
		float bawah = y < 0.0 ? sqrt(max(0.0, 1.0 - y * y / (R * R * 0.16))) : 1.0;
		float v = 1.0 - abs(d.x) / max(W * bawah, 0.6);
		if (v > 0.0 && y > -R * 0.4) {
			float n = vn(vec2(d.x * 0.55 + sd * 7.0, d.y * 0.035 + tn * 9.0));
			ix = 1.4 + v * 3.4 + (n - 0.5) * 2.4;
			if (v < 0.22 && bay > v * 4.0) ix = -1.0;
			if (u > 0.5 && n < (u - 0.5) * 1.3) ix = -1.0;
			if (v > 0.35 && ix < 3.0 && bay > 0.6) ix = -1.0;      // serat tembus: adegan di belakang tetap terbaca
		}
	}
	else if (k == ASAP) {       // p1 = arah naik px
		vec2 q = d + vec2(0.0, p1 * u);
		float Rr = R * (0.55 + 0.45 * cepat(u * 2.0)), n = puf(q / (R * 0.45) + sd * 40.0);
		float v = 1.0 - length(q / vec2(1.0, 0.82)) / Rr + (n - 0.5) * 0.9 - smoothstep(0.25, 1.0, u) * 1.15;
		if (v > 0.0) { ix = S.y + n * 1.6 + serong(q / Rr) * 1.4 - (v < 0.12 ? 1.0 : 0.0); al = S.z; }
	}
	else if (k == MAHKOTA) {    // percik air mekar; p1 = tinggi relatif
		float rr = R * (0.32 + 0.55 * cepat(u * 1.4)), up = 4.0 * (u * 0.9 + 0.08) * (1.0 - u * 0.95);
		for (int i = 0; i < 11; i++) {
			float f = float(i), h = h1(f + sd * 37.0), a = (f + 0.5 * h) * PUTAR / 11.0;
			vec2 b = vec2(cos(a), sin(a) * 0.45) * rr;
			float H = R * p1 * (0.55 + 0.6 * h) * up;
			float s = (b.y - d.y) / max(H, 0.5);
			float x = d.x - b.x - cos(a) * s * s * R * 0.28;
			if (s > 0.0 && s < 1.0 && abs(x) < (1.0 - s) * R * 0.09 * (1.0 - u) + 0.6 && s < 1.25 - u * 0.6 * h) ix = max(ix, s > 0.72 ? 5.0 : (x < 0.0 ? 4.0 : 2.4));
			if (length(d - b - vec2(cos(a) * R * 0.34, -H * 1.12)) < 1.1) ix = 5.0;
		}
		vec2 q = vec2(d.x, d.y / 0.45);
		if (abs(length(q) - rr) < 2.0 * (1.0 - u) + 0.5 && bay > u * 0.9) ix = max(ix, 4.0);
	}
	else if (k == SEMBUR) {     // aliran kerucut; p1 = setengah sudut
		vec2 l = rot(d, -ang);
		float s = l.x / R, hw = 2.0 + l.x * tan(p1), n = vn(vec2(l.x * 0.07 - tn * 11.0, l.y * 0.34 + sd * 5.0));
		float v = 1.0 - abs(l.y) / max(hw, 0.5);
		if (s > 0.0 && l.x < R * min(1.0, K.x * 5.0) && l.x > R * smoothstep(0.9, 1.0, u) && v > 0.0 && n > s * 0.55 - v * 0.25) {
			ix = 1.8 + n * 2.6;
			if (v < 0.25 || n > 0.80) ix = 5.0;
			if (s > 0.55 && bay > 1.55 - s) ix = -1.0;
		}
	}
	else if (k == TANDA) {      // peringatan serangan, bentuk = daerah kena yang sebenarnya. p2: 0 garis, 1 kerucut, 2 lingkaran; S.y > 0 = pola dari luar ke dalam
		int m = int(p2 + 0.5);
		vec2 l = rot(d, -ang);
		float r = length(d), e, f;
		if (m == 0) { e = min(min(l.x, R - l.x), p1 - abs(l.y)); f = l.x / R; }
		else if (m == 1) { e = min(R - r, (p1 - abs(atan(l.y, l.x))) * r); f = r / R; }
		else { e = R - r; f = S.y > 0.5 ? 1.0 - r / R : r / R; }
		if (e > 0.0) {
			bool akhir = K.y > 0.84;
			if (e < 1.05) ix = akhir ? 5.0 : 4.0;
			else if (e < 2.1) { ix = 0.0; al = 0.45; }
			else if (abs(f - u) * R < 1.0) ix = 4.0;
			else if (bay < (f < u ? 0.30 : 0.10) + (akhir ? 0.12 : 0.0)) ix = f < u ? 3.0 : 2.0;
		}
	}
	else if (k == KILAP) {      // kilau empat ujung
		float g = R * sin(min(u * 1.6 + 0.12, 1.0) * 3.14159) + 0.6;
		float v = 1.0 - (sqrt(abs(d.x) / g) + sqrt(abs(d.y) / g));
		if (v > 0.0) ix = 3.0 + v * 7.0;
	}
	else if (k == FORMASI) {    // lingkaran formasi: dua cincin + delapan trigram berputar; p1 = pipih, p2 = kuat 0..1
		vec2 q = vec2(d.x, d.y / pipih(p1));
		float r = length(q), gr = length(vec2(q.x, q.y / pipih(p1))) / max(r, 0.01), a = atan(q.y, q.x);
		float tulis = cepat(K.x * 2.4) * PUTAR, aa = mod(a + 1.5708, PUTAR);
		float c1 = abs(r - R) / gr, c2 = abs(r - R * 0.70) / gr, kuat = p2 * min(1.0, (1.0 - u) * 5.0);
		if (aa < tulis) {
			if (c1 < 0.75) ix = 4.0;
			else if (c2 < 0.6) ix = 3.0;
			else if (r > R * 0.74 && r < R * 0.96) {
				float z = (a + tn * 0.5) / PUTAR * 8.0 + 8.0, id = mod(floor(z), 8.0), f = fract(z) - 0.5;
				float bar = (r / R - 0.75) / 0.07;
				int b = int(floor(bar));
				if (b >= 0 && b < 3 && fract(bar) < 0.55 && abs(f) < 0.27) {
					bool utuh = mod(floor(id / pow(2.0, float(b))), 2.0) > 0.5;
					if (utuh || abs(f) > 0.06) ix = 4.4;
				}
			} else if (r < R * 0.68) {
				vec2 z = rot(q, tn * -0.35);
				float sq = abs(max(abs(z.x), abs(z.y)) - R * 0.47), sr = abs((abs(z.x) + abs(z.y)) * 0.7071 - R * 0.47);
				if (min(sq, sr) / gr < 0.55) ix = 2.4;
			}
		}
		if (bay > kuat) ix = -1.0;
	}
	else if (k == GARIS) {      // garis laju di belakang gerak; p1 = setengah lebar
		vec2 l = rot(d, -ang);
		float row = floor(l.y / 2.5), h = h1(row + sd * 29.0), len = R * (0.4 + 0.6 * h1(row * 3.0 + sd * 3.0));
		float x = -l.x - h * R * 0.35 - u * R * 0.25;
		if (abs(l.y) < p1 && abs(l.y - (row + 0.5) * 2.5) < 0.6 && x > len * smoothstep(0.2, 1.0, u) && x < len) ix = 5.0 - x / len * 3.0 - u * 1.5;
	}
	else if (k == URAT) {       // aliran Qi dari urat roh; dasar = tubuh, sudut = arah ke kristal
		vec2 l = rot(d, -ang);
		float s = l.x / R;
		if (s > 0.08 && s < 1.0) {
			for (int i = 0; i < 3; i++) {
				float f = float(i), y = sin(s * 8.0 + tn * 2.6 + f * 2.1) * 6.0 * sin(s * 3.1416);
				float pk = fract(s * R / 26.0 + tn * 1.5 + f * 0.5);
				if (abs(l.y - y) < 2.2 * (1.0 - pk) + 0.3 && pk < 0.7) ix = max(ix, 5.0 - pk * 4.5);
			}
			if (bay > min(1.0, (1.0 - u) * 5.0) * min(1.0, K.x * 3.0)) ix = -1.0;
		}
	}
	else if (k == TERATAI) {    // bunga teratai mekar: delapan kelopak luar, lima dalam, digambar dari belakang ke depan
		float b = cepat(u * 2.4), layu = smoothstep(0.55, 1.0, u);
		for (int i = 0; i < 13; i++) {
			bool luar = i < 8;
			float j = float(luar ? i : i - 8), n = luar ? 8.0 : 5.0;
			float a = -1.5708 + (mod(j, 2.0) * 2.0 - 1.0) * floor((j + 1.0) * 0.5) * PUTAR / n + (luar ? 0.2 : 0.0);
			vec2 tip = vec2(cos(a), sin(a) * 0.5) * R * (luar ? 0.98 : 0.55) * b + vec2(0.0, -R * (luar ? 0.20 : 0.55) * b);
			float L = max(length(tip), 1.0);
			vec2 ax = tip / L;
			float s = dot(d, ax) / L, x = d.x * -ax.y + d.y * ax.x;
			if (s <= 0.0 || s >= 1.0) continue;
			float hw = R * (luar ? 0.21 : 0.19) * sin(3.1416 * pow(s, 0.75)) * (0.6 + 0.4 * abs(ax.x));
			if (abs(x) > hw) continue;
			ix = 1.6 + s * 2.8 - abs(x) / hw * 0.7;
			if (hw - abs(x) < 1.1) ix = x < 0.0 || s > 0.7 ? 5.0 : 0.8;
			else if (abs(x) < 0.6 && s < 0.75) ix += 1.2;
		}
		if (length(d + vec2(0.0, R * 0.06)) < R * 0.13 * b) ix = 5.0;
		if (h2(floor(d / 2.0) + sd * 50.0) < layu * 1.05) ix = -1.0;
	}
	else if (k == SURYA) {      // matahari kecil: muncul di langit, lalu jatuh ke titik dasar; p1 = tinggi
		float f = 1.0 - pow(clamp((u - 0.25) / 0.75, 0.0, 1.0), 2.0);
		vec2 q = d - vec2(p1 * 0.42, -p1) * f, ekor = normalize(vec2(0.42, -1.0));
		float r = length(q), Rb = R * min(1.0, u * 6.0), s = dot(q, ekor), x = abs(q.x * -ekor.y + q.y * ekor.x);
		float n = vn(vec2(s * 0.2 - tn * 14.0, x * 0.5 + sd * 20.0)), pj = R * 3.0 * (1.0 - f) + R;
		if (s > 0.0 && s < pj && x < Rb * (1.0 - s / pj) * (0.6 + n * 0.7)) ix = 4.0 - s / pj * 3.0 + n;
		float a = atan(q.y, q.x);
		if (r < Rb * (1.0 + 0.45 * pow(abs(cos(a * 4.0 + tn * 5.0)), 6.0))) ix = 3.0;
		if (r < Rb) ix = r < Rb * 0.7 ? 5.0 : 4.0;
	}
	else if (k == NAGA) {       // naga petir bangkit dari tanah dan meliuk ke langit; R = tinggi
		float H = R * cepat(u * 1.25), Lb = R * 0.72, y = -d.y;
		float A = 24.0 * smoothstep(0.0, 40.0, y), f = y * 0.052 - t * 7.0;
		float x0 = sin(f) * A, x1 = cos(f) * A * 0.052;
		float q = (H - y) / Lb, x = (d.x - x0) / sqrt(1.0 + x1 * x1), sisi = x1 >= 0.0 ? 1.0 : -1.0;
		if (y > 0.0 && q > 0.0 && q < 1.0) {
			float hw = 9.5 * sqrt(1.0 - q) * min(1.0, 0.6 + q * 5.0), sirip = fract((H - y) / 9.0);
			if (abs(x) < hw) {
				ix = 3.4 - x * sisi / hw * 1.2 + (abs(fract((H - y) * 0.16 + abs(x) * 0.08) - 0.5) < 0.16 ? -1.6 : 0.0);
				if (hw - abs(x) < 1.2) ix = 5.0;
			}
			else if (x * sisi < 0.0 && abs(x) < hw + (1.0 - sirip) * 5.0) ix = 4.0;      // sirip punggung
			else if (abs(x) < hw + 7.0 && bay < 0.3) ix = 1.0;
			float kaki = abs(q - 0.3) * Lb, kaki2 = abs(q - 0.62) * Lb;
			if (min(kaki, kaki2) < 1.6 && abs(x) < hw + 9.0 && abs(x) > hw) ix = 4.0;
		}
		float fh = H * 0.052 - t * 7.0, muka = cos(fh) >= 0.0 ? 1.0 : -1.0;
		vec2 l = d - vec2(sin(fh) * 24.0 * smoothstep(0.0, 40.0, H), -H);      // kepala: menoleh ke arah liukan, l.x maju, l.y turun
		l.x *= muka;
		l = rot(l, 0.45);
		float hd = -1.0;
		for (int i = 0; i < 5; i++) {       // surai menyala ke belakang
			float g = float(i), m = -l.x + 2.0, ln = 24.0 - g * 2.5;
			if (m > 0.0 && m < ln && abs(l.y + 7.0 - g * 4.0 + m * (0.35 - g * 0.16) - sin(m * 0.3 + g + tn * 14.0) * 2.0) < 2.4 * (1.0 - m / ln)) hd = 2.6 + mod(g, 2.0) * 1.4;
		}
		for (int i = 0; i < 2; i++) {       // tanduk
			float g = float(i), m = -l.x + 3.0 - g * 5.0;
			if (m > 0.0 && m < 20.0 && abs(l.y + 9.0 + m * 0.55 - m * m * 0.012) < 2.1 * (1.0 - m / 23.0)) hd = 5.0;
		}
		vec2 e1 = l / vec2(12.0, 9.5);
		if (length(e1) < 1.0) hd = length(e1) > 0.86 ? 1.0 : 3.6 - e1.y * 0.8;
		if (l.x > 5.0 && l.x < 25.0 && l.y > -5.5 + max(0.0, l.x - 20.0) * 0.5 && l.y < 1.5) hd = l.y < -4.0 ? 5.0 : (l.y > 0.4 ? 1.0 : 3.6);      // moncong
		if (l.x > 4.0 && l.x < 20.0 && abs(l.y - 5.0 - (l.x - 4.0) * 0.32) < 2.0) hd = 3.0;                                                    // rahang terbuka
		if (l.x > 10.0 && l.x < 23.0 && l.y > 1.4 && l.y < 4.4 && fract(l.x * 0.25) < 0.4 - (l.y - 1.4) * 0.1) hd = 5.0;                         // taring
		if (l.x > 22.0 && l.x < 40.0 && abs(l.y - sin(l.x * 0.3 + tn * 12.0) * 3.5) < 0.8) hd = 4.0;                                             // sungut
		if (length(l - vec2(5.0, -3.5)) < 3.0) hd = length(l - vec2(5.8, -3.3)) < 1.5 ? 0.0 : 5.0;
		if (hd >= 0.0) ix = hd;
		if (h2(floor(d / 2.0) + sd * 50.0) < smoothstep(0.72, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == TOPAN) {      // corong topan; R = tinggi, p1 = jari mulut atas
		float y = -d.y / R, buka = min(1.0, u * 7.0) * (1.0 - smoothstep(0.88, 1.0, u));
		if (y > -0.05 && y < 1.0) {
			float W = p1 * (0.20 + 0.80 * pow(max(y, 0.0), 1.2)) * buka, x = d.x - sin(y * 4.5 - t * 8.0) * 5.0 * y;
			float v = x / max(W, 0.5);
			if (abs(v) < 1.0) {
				float a = asin(v), n = vn(vec2(a * 1.3 - tn * 12.0, y * 13.0 - a * 1.1 + sd * 9.0));
				float g = fract(y * 5.5 - a * 0.34 + tn * 2.4);
				if (g < 0.34) ix = 5.0 - g * 7.0 - abs(v) * 0.8;
				else if (n > 0.5) ix = 1.2 + n * 2.6;
				else if (bay < 0.45) ix = 1.0;
				if (abs(v) > 0.93 && bay < 0.7) ix = 4.0;
			}
			else if (abs(v) < 1.3 && h2(floor(vec2(x * 0.3 - tn * 40.0, d.y))) > 0.93) ix = 4.0;
		}
	}
	else if (k == SEGEL) {      // segel batu raksasa jatuh, mendarat, lalu runtuh; R = setengah lebar, p1 = tinggi jatuh, p2 = detik jatuh
		float f = clamp(K.x / p2, 0.0, 1.0), y = -d.y - (1.0 - f * f) * p1;
		float T = R * 1.35, x = d.x;
		bool tiba = f >= 1.0;
		if (y > 0.0 && y < T && abs(x) < R) {
			ix = 2.2 + (vn(d / 5.0 + sd * 40.0) - 0.5) * 1.2 - x / R * 0.6;
			if (R - abs(x) < 1.5 || y < 1.5) ix = 0.6;
			else if (R - abs(x) < 4.0 || y < 4.0 || T - y < 3.0) ix = 3.6;
			vec2 z = vec2(x, y - T * 0.24) / R;      // aksara gunung
			bool gores = z.y > 0.0 && ((abs(z.x) < 0.09 && z.y < 0.82) || (abs(abs(z.x) - 0.52) < 0.09 && z.y < 0.52) || (abs(z.x) < 0.61 && z.y < 0.16));
			if (gores) { pal = 6; ix = tiba ? 5.0 - fract(K.x * 1.5) * 1.2 : 4.0; }
		}
		else if (y >= T && y < T + R * 0.42 && abs(x) < R * (1.0 - (y - T) / R * 0.7)) ix = y - T < 1.2 ? 5.0 : 4.0 - (y - T) / R * 1.5;      // sisi atas
		else if (y >= T + R * 0.42 && y < T + R * 0.95 && abs(x) < R * 0.34 + sin((y - T) * 0.25) * 2.0) ix = x < 0.0 ? 4.4 : 2.4;                    // gagang
		else if (!tiba && y > T && abs(x) < R * 0.9 && fract(x * 0.17 + sd) < 0.2 && bay < 0.6) ix = 3.0;                                               // garis jatuh
		if (h2(floor(vec2(x, y) / 3.0) + sd * 50.0) < smoothstep(0.72, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == BURUNG) {     // burung api: sayap mengepak, tiga bulu ekor panjang; sudut = arah terbang, R = setengah bentang
		vec2 l = rot(d, -ang) / R;
		float s = abs(l.y), kp = sin(t * 13.0) * 0.20, n = vn(d / 4.0 + vec2(tn * 9.0, sd * 20.0));
		float depan = 0.16 + 0.52 * sin(min(s * 2.4, 3.1416)) * (1.0 - s * 0.55) - 0.75 * s * s + kp * s;
		float lb = 0.40 * (1.0 - s) + 0.10 + 0.13 * fract(s * 8.0) + (n - 0.5) * 0.12;
		if (s < 1.0 && l.x < depan && l.x > depan - lb) {
			float e = (depan - l.x) / lb;
			ix = 5.4 - e * 3.6 - s * 0.6;
			if (e > 0.45 && fract(s * 8.0) < 0.22) ix = 1.6;
		}
		for (int j = 0; j < 3; j++) {
			float g = float(j) - 1.0, m = -l.x - 0.15;
			if (m < 0.0 || m > 1.4) continue;
			float yy = l.y - g * (0.07 + 0.20 * m) - sin(m * 6.0 - t * 11.0 + g) * 0.07 * m, hw = 0.055 * (1.0 - m * 0.5);
			if (abs(yy) < hw) ix = max(ix, 5.0 - m * 2.3);
			else if (abs(yy) < hw + 0.05 * n * m && fract(m * 9.0 + tn * 6.0) < 0.5) ix = max(ix, 2.4);
			if (length(vec2(m - 1.28, yy)) < 0.085) ix = length(vec2(m - 1.28, yy)) < 0.04 ? 1.0 : 5.0;
		}
		if (length(l / vec2(0.40, 0.095)) < 1.0) ix = 5.0;
		if (length(l - vec2(0.44, 0.0)) < 0.085) ix = 5.0;
		if (l.x > 0.50 && l.x < 0.66 && abs(l.y) < (0.66 - l.x) * 0.4) ix = 3.0;
		if (l.x < 0.46 && l.x > 0.18 && abs(s - (0.46 - l.x) * 0.55) < 0.018) ix = 4.0;        // jambul
		if (h2(floor(d / 2.0) + sd * 50.0) < smoothstep(0.75, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == LILIT) {      // naga melingkar di sekeliling titik; R = jari-jari di tanah
		vec2 ex = proyeksi[0][1] != 0.0 ? vec2(1.414, 0.707) : vec2(1.0, 0.62);
		vec2 dd = d + vec2(0.0, 9.0), q = dd / ex;
		float r = length(q), a = atan(q.y, q.x), Rr = R * (0.35 + 0.65 * cepat(u * 2.0)), hd = t * 5.6 + sd * PUTAR;
		float s = mod(hd - a, PUTAR) / 5.0, gr = length(vec2(q.x * ex.x, q.y * ex.y)) / max(r, 0.01), hw = 8.5 * sqrt(max(1.0 - s, 0.0)) * min(1.0, 0.65 + s * 5.0);
		float e = (r - Rr - sin(s * 19.0 - t * 9.0) * 5.0 * min(1.0, s * 7.0)) * gr;
		if (s < 1.0) {
			float sirip = fract(s * 34.0);
			if (abs(e) < hw) {
				ix = 3.3 - e / hw * 1.1 + (fract(s * 46.0 + abs(e) * 0.09) < 0.3 ? -1.5 : 0.0);
				if (hw - abs(e) < 1.2) ix = 5.0;
			}
			else if (e > 0.0 && e < hw + (1.0 - sirip) * 5.5) ix = 4.0;
			else if (abs(e) < hw + 6.0 && bay < 0.28) ix = 1.6;
		}
		vec2 hp = vec2(cos(hd), sin(hd)) * Rr * ex, th = normalize(vec2(-sin(hd) * ex.x, cos(hd) * ex.y));
		vec2 l = vec2(dot(dd - hp, th), dot(dd - hp, vec2(-th.y, th.x)));
		float ay = abs(l.y), m = -l.x, hx = -1.0;
		if (m > 0.0 && m < 26.0 && abs(ay - 5.0 - m * 0.34) < 2.6 * (1.0 - m / 27.0)) hx = 5.0;                      // tanduk
		if (m > 0.0 && m < 18.0 && abs(ay - 9.0 - m * 0.62 - sin(m * 0.4 + tn * 14.0) * 1.5) < 2.0 * (1.0 - m / 19.0)) hx = 2.8;      // surai
		if (l.x > 14.0 && l.x < 34.0 && abs(ay - 4.0 - (l.x - 14.0) * 0.35 - sin(l.x * 0.3 - tn * 12.0) * 2.0) < 0.8) hx = 4.0;         // sungut
		if (length(l / vec2(12.0, 9.5)) < 1.0) hx = length(l / vec2(12.0, 9.5)) > 0.86 ? 0.8 : 3.8;
		if (l.x > 5.0 && l.x < 23.0 && ay < 6.5 - (l.x - 5.0) * 0.16) hx = ay > 5.3 - (l.x - 5.0) * 0.16 || l.x > 21.6 ? 0.8 : (ay < 1.0 ? 5.0 : 3.6);
		if (length(vec2(l.x - 5.0, ay - 5.0)) < 2.0) hx = 5.0;
		if (hx >= 0.0) ix = hx;
		if (h2(floor(d / 2.0) + sd * 50.0) < smoothstep(0.72, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == MEDAN) {      // wilayah di tanah. p1: 0 musim dingin, 1 Cloudrest, 2 tekanan aura
		vec2 q = vec2(d.x, d.y / pipih(0.62));
		float r = length(q), a = atan(q.y, q.x), Rr = R * cepat(K.x * 1.5) * (1.0 - smoothstep(0.93, 1.0, u)), e = Rr - r;
		int m = int(p1 + 0.5);
		if (e > 0.0) {
			if (m == 0) {
				float cr = puf(q / 15.0 + sd * 20.0), tepi = smoothstep(0.0, 26.0, e + (vn(q / 6.0) - 0.5) * 22.0);
				if (cr < 0.27) { ix = 5.0; al = 0.75; }
				else if (bay < 0.62 * tepi) { ix = 2.6 + cr * 2.2; al = 0.62; }
				float z = a / PUTAR * 6.0 + 6.0, f = abs(fract(z) - 0.5) * PUTAR / 6.0 * r;      // satu kepingan salju raksasa
				if (r < R * 0.86 && (f < 0.9 || (fract(r / 26.0) < 0.5 && abs(f - fract(r / 26.0) * 20.0) < 0.9))) { ix = 5.0; al = 0.9; }
			} else if (m == 1) {
				float c = puf(q / 34.0 + vec2(tn * 0.16, sd * 9.0)) * 0.72 + puf(q / 14.0 + vec2(-tn * 0.30, tn * 0.06)) * 0.28;
				al = 0.88;
				if (c > 0.50) { pal = 5; ix = 1.0 + (c - 0.50) * 13.0; }
				else if (c > 0.42) ix = 2.0;
				else {
					ix = 0.0;
					float bt = h2(pp);
					if (bt > 0.991) ix = fract(bt * 700.0 + tn * 0.7) < 0.75 ? 5.0 : 3.0;
				}
				if (e < 13.0) {     // pagar aksara emas
					float z = fract(a / PUTAR * 40.0 - tn * 0.08), h = h1(floor(a / PUTAR * 40.0 - tn * 0.08) + 3.0);
					pal = 6; al = 1.0;
					if (e < 1.6 || (e > 11.4 && e < 12.6)) ix = 5.0;
					else if (e > 3.4 && e < 9.8 && z > 0.2 && z < 0.8 && fract(e * 0.31 + h) < 0.55) ix = 4.0;
					else ix = 0.0;
				}
			} else {
				float g = fract(r / 30.0 + t * 1.1), z = fract(a / PUTAR * 24.0 + h1(floor(r / 30.0 + t * 1.1)) * 3.0);
				if (g < 0.09) { ix = 4.0; al = 0.75 * (1.0 - r / R) + 0.2; }
				else if (z < 0.07 && bay < 0.6) { ix = 3.0; al = 0.5; }
				else if (bay < 0.5) { ix = 0.0; al = 0.42 * (1.0 - r / R * 0.6); }
				if (e < 1.4) { ix = 5.0; al = 0.9; }
			}
		}
	}
	else if (k == GUNUNG) {     // gunung utuh jatuh dari langit; p1 = tinggi jatuh (negatif = menyembul dari tanah), p2 = detik gerak
		float f = clamp(K.x / p2, 0.0, 1.0), T = R * 1.42, x = d.x / R;
		float y = p1 >= 0.0 ? -d.y - (1.0 - f * f) * p1 : -d.y - (1.0 - cepat(f)) * p1;
		float lr = lereng(x, sd), H = lr * T;
		if (abs(x) < 1.02 && y > 0.0 && y < H && (p1 >= 0.0 || -d.y > -2.0 - 3.0 * sin(d.x * 0.7))) {
			float n = vn(vec2(d.x * 0.13 + y * 0.05, y * 0.075) + sd * 30.0) * 0.65 + vn(vec2(d.x * 0.4, y * 0.22) + sd * 11.0) * 0.35;
			float hadap = lereng(x + 0.05, sd) - lr;         // lereng yang naik ke kanan menghadap cahaya
			ix = 1.1 + n * 2.0 + clamp(hadap * 20.0, -0.9, 1.0);
			if (fract(y * 0.07 + n * 1.6) < 0.13) ix -= 0.9;
			if (R > 30.0 && y > T * 0.56 + (n - 0.5) * 34.0) { pal = 1; ix = 3.3 + clamp(hadap * 16.0, -1.0, 1.4) + n * 0.5; }      // salju di puncak
			if (H - y < 1.4) ix = 5.0;
			else if (H - y < 2.6 || y < 2.0) ix = 0.6;
			if (p1 > 0.0 && f < 1.0 && y < 9.0 * n) { pal = 6; ix = 5.0 - y * 0.3; }                                                         // dasar membara menembus udara
		}
		else if (p1 > 0.0 && f < 1.0 && y > H && abs(x) < 0.95 && fract(d.x * 0.11 + sd) < 0.16 && bay < 0.5) ix = 3.0;
		if (h2(floor(vec2(d.x, y) / 3.0) + sd * 50.0) < smoothstep(0.70, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == PEDANG) {     // pedang jatuh lalu menancap; R = panjang, p1 = tinggi, p2 = detik jatuh (sangat besar = melayang di p1)
		float f = clamp(K.x / p2, 0.0, 1.0), y = -d.y - (1.0 - f * f) * p1, x = d.x - (-d.y) * (sd - 0.5) * 0.2;
		bool tiba = f >= 1.0, raya = R > 60.0;
		if (tiba) y += R * 0.13;
		float s = y / R, hw = max(1.35, R * 0.048);
		if (s > 0.0 && s < 1.0 && !(tiba && -d.y < 0.0)) {
			if (s < 0.72) {
				float ww = hw * min(1.0, s * (raya ? 7.0 : 5.0) + 0.15);
				if (abs(x) < ww) ix = x < 0.0 ? 5.0 : 3.4;
				if (raya && abs(x) < hw * 0.22 && s > 0.1) ix = fract(s * 14.0 - tn * 2.0) < 0.6 ? 5.0 : 1.4;
				if (raya && abs(x) < ww && ww - abs(x) < 1.2) ix = 5.0;
			}
			else if (s < 0.765) { if (abs(x) < hw * 2.7) { pal = 6; ix = 4.0; } }
			else if (s < 0.95) { if (abs(x) < max(1.0, hw * 0.55)) ix = fract(s * 40.0) < 0.5 ? 1.0 : 2.0; }
			else if (abs(x) < hw * 0.9) { pal = 6; ix = 4.6; }
		}
		if (ix < 0.0 && raya && s > 0.0 && s < 0.74 && abs(x) < hw + 5.0 && bay < 0.34) ix = 2.0;
		if (ix < 0.0 && !tiba && f > 0.05 && s >= 1.0 && s < 1.6 && abs(x) < hw * (1.6 - s) * 1.6 && bay < 0.7) ix = 4.0 - (s - 1.0) * 4.0;
		if (tiba && K.x - p2 < 0.1 && length(vec2(d.x, d.y / 0.5)) < R * 0.3) ix = 5.0;
		if (h2(floor(d / 2.0) + sd * 50.0) < smoothstep(0.70, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == DHARMA) {     // raksasa bersila di belakang pemain; R = tinggi, p1 = ayunan tangan 0..1
		vec2 q = vec2(d.x, -d.y) / R;
		q.y += (1.0 - cepat(K.x * 1.1)) * 0.35 - sin(t * 1.5) * 0.008;
		vec2 z = vec2(abs(q.x), q.y);
		float kuat = min(1.0, K.x * 1.6) * min(1.0, (1.0 - u) * 9.0), px = 1.0 / R, padat = mix(0.62, 0.30, smoothstep(1.6, 2.6, K.x));      // sesudah muncul ia menipis: musuh di belakangnya tetap terbaca
		// lingkar cahaya
		vec2 hq = q - vec2(0.0, 0.62);
		float hr = length(hq), ha = atan(hq.y, hq.x) + t * 0.12, hz = fract(ha / PUTAR * 20.0 + 20.0) - 0.5;
		if (abs(hr - 0.50) < 1.1 * px) ix = 4.0;
		else if (abs(hr - 0.46) < 0.6 * px) ix = 2.6;
		else if (hr > 0.51 && hr < 0.585 && abs(hz) * PUTAR / 20.0 * hr < 0.045 * (1.0 - (hr - 0.51) / 0.075)) ix = 3.6;
		else if (hr < 0.45 && bay < 0.14) ix = 1.0;
		// enam lengan belakang
		for (int i = 0; i < 3; i++) {
			float a0 = -0.05 + 0.52 * float(i) + sin(t * 1.2 + float(i)) * 0.03;
			vec2 el = vec2(0.22, 0.55) + vec2(cos(a0), sin(a0)) * 0.19, ha2 = el + vec2(cos(a0 + 0.55), sin(a0 + 0.55)) * 0.17;
			float e = min(min(kaps(z, vec2(0.19, 0.55), el, 0.030), kaps(z, el, ha2, 0.024)), length(z - ha2) - 0.036);
			if (e < 0.0) ix = e > -1.3 * px ? 4.0 : (bay < padat - 0.1 ? 1.8 : -1.0);
		}
		// badan
		float e = kaps(q, vec2(0.0, 0.26), vec2(0.0, 0.50), 0.15);
		e = min(e, kaps(z, vec2(0.0, 0.565), vec2(0.20, 0.545), 0.062));
		e = min(e, kaps(z, vec2(0.05, 0.11), vec2(0.30, 0.09), 0.095));      // bersila
		e = min(e, kaps(q, vec2(0.0, 0.62), vec2(0.0, 0.70), 0.045));
		float kp = min((length((q - vec2(0.0, 0.765)) / vec2(0.076, 0.098)) - 1.0) * 0.08, min(length(q - vec2(0.0, 0.875)) - 0.036, kaps(z, vec2(0.079, 0.765), vec2(0.084, 0.70), 0.012)));
		e = min(e, kp);
		if (e < 0.0) {
			ix = e > -1.4 * px ? 5.0 : (bay < padat ? 1.6 + smoothstep(0.15, -0.2, q.x) * 1.1 : -1.0);
			if (kp >= 0.0 && e < -2.0 * px && abs(fract(length(q - vec2(-0.26, 0.72)) * 13.0) - 0.5) < 0.07) ix = 3.4;                          // lipatan jubah
			if (kp < -2.0 * px && bay < padat + 0.25) ix = max(ix, 2.4);
			if (abs(z.x - 0.034) < 0.021 && abs(q.y - 0.768 + (z.x - 0.034) * 0.12) < 1.1 * px) ix = 5.0;                                         // mata
			if (length(q - vec2(0.0, 0.812)) < 1.7 * px) { pal = 6; ix = 5.0; }
			if (abs(q.x) < 0.018 && abs(q.y - 0.712) < 0.6 * px) ix = 4.0;
		}
		// dua lengan depan: kiri bersemadi, kanan terangkat lalu menghantam
		vec2 sk = mix(vec2(0.36, 0.40), vec2(0.40, 0.66), p1), tg = mix(vec2(0.10, 0.27), vec2(0.36, 0.93), p1);
		float l1 = min(kaps(q, vec2(-0.21, 0.52), vec2(-0.35, 0.38), 0.047), min(kaps(q, vec2(-0.35, 0.38), vec2(-0.09, 0.26), 0.040), length(q - vec2(-0.05, 0.255)) - 0.052));
		float l2 = min(kaps(q, vec2(0.21, 0.52), sk, 0.047), min(kaps(q, sk, tg, 0.040), length(q - tg) - 0.056 - 0.03 * p1));
		float le = min(l1, l2);
		if (le < 0.0) ix = le > -1.4 * px ? 5.0 : (bay < 0.62 ? 2.4 : -1.0);
		if (length(q - vec2(0.02, 0.33)) < 0.024 + 0.004 * sin(t * 5.0)) { pal = 6; ix = 5.0; }        // bola unsur di pangkuan
		if (q.y < 0.10 + (vn(vec2(d.x * 0.09 + t * 0.8, 2.0)) - 0.5) * 0.14 && bay > 0.35) ix = -1.0;   // kaki larut dalam kabut
		if (bay > kuat) ix = -1.0;
	}
	else if (k == TELAPAK) {    // tapak raksasa menghantam; R = setengah lebar, p1 = tinggi, p2 = detik jatuh
		float f = clamp(K.x / p2, 0.0, 1.0);
		bool tiba = f >= 1.0;
		vec2 q = vec2(d.x, (-d.y - (1.0 - f * f * f) * p1) / (tiba ? 0.62 : 0.86)) / R;
		float e = kaps(q, vec2(-0.16, -0.16), vec2(0.16, -0.16), 0.34);
		for (int i = 0; i < 4; i++) {
			float g = float(i), fx = -0.42 + 0.27 * g, tp = i == 0 ? 0.62 : (i == 3 ? 0.70 : 0.90);
			e = min(e, kaps(q, vec2(fx * 0.8, 0.08), vec2(fx * 1.12, tp - 0.12), 0.112));
		}
		e = min(e, kaps(q, vec2(0.30, -0.22), vec2(0.72, 0.16), 0.105));
		float px = 1.0 / R;
		if (e < 0.0) {
			ix = e > -1.8 * px ? 5.0 : (tiba ? 3.6 - u * 2.0 : 2.8) + (vn(d / 6.0 + sd * 20.0) - 0.5);
			float r = length(q + vec2(0.0, 0.14)), a = atan(q.y + 0.14, q.x);
			if (abs(fract(r * 5.0 - a / PUTAR + tn) - 0.5) < 0.11 && r < 0.30) ix = 5.0;
			if (abs(q.y - 0.09 + q.x * 0.2) < 0.7 * px && abs(q.x) < 0.38) ix = 1.6;
		}
		else if (e < 5.0 * px && bay < 0.4) ix = 2.0;
		else if (!tiba && q.y > 0.5 && abs(q.x) < 0.7 && fract(d.x * 0.13 + sd) < 0.18 && bay < 0.6) ix = 3.0;
		if (h2(floor(d / 2.0) + sd * 50.0) < smoothstep(0.55, 1.0, u) * 1.05) ix = -1.0;
	}
	else if (k == PAGODA) {     // paviliun Cloudrest di atas awan; R = tinggi
		vec2 q = vec2(d.x, -d.y - sin(t * 1.2 + sd * 6.0) * 2.0) / R;
		float kuat = min(1.0, K.x * 1.4) * min(1.0, (1.0 - u) * 10.0), px = 1.0 / R;
		for (int i = 0; i < 3; i++) {
			float g = float(i), yb = 0.14 + 0.235 * g, wd = 0.27 - 0.062 * g, x = abs(q.x);
			if (x < wd * 0.70 && q.y > yb && q.y < yb + 0.13) {
				ix = x > wd * 0.70 - 1.6 * px ? 4.0 : 1.0;
				if (fract(x / wd * 3.2) < 0.55 && q.y > yb + 0.03 && q.y < yb + 0.105) { pal = 6; ix = 4.0; }
				if (q.y < yb + 1.6 * px) ix = 3.0;
			}
			float hy = q.y - yb - 0.125 - 0.05 * pow(x / wd, 3.0) * step(x, wd * 1.18), lw = wd * 1.18 * (1.0 - hy * 5.5);
			if (hy > 0.0 && hy < 0.11 && x < lw) ix = hy < 1.6 * px ? 5.0 : (fract(x * R * 0.16) < 0.3 ? 1.2 : 2.6 - q.x * 3.0);
		}
		if (abs(q.x) < 0.012 && q.y > 0.80 && q.y < 0.95) { pal = 6; ix = 5.0; }
		float aw = puf(vec2(d.x / 11.0 + tn * 0.3, q.y * R / 8.0) + sd * 30.0), am = 1.0 - length(vec2(q.x / 0.62, (q.y - 0.09) / 0.12));
		if (am > 0.0 && aw * 0.8 + am > 0.62) { pal = 5; ix = 2.4 + aw * 2.8; }
		if (bay > kuat) ix = -1.0;
	}
	else if (k == SAYAT) {      // ruang terbelah: garis tipis dulu, hening, lalu terbuka; R = setengah panjang, p1 = setengah lebar bukaan
		vec2 l = rot(d, -ang);
		float s = l.x / R, pf = 1.0 - s * s, y = abs(l.y - (vn(vec2(l.x * 0.05, sd * 20.0)) - 0.5) * 4.0 * step(0.24, u));
		if (abs(s) < 1.0) {
			if (u < 0.24) { if (s < u / 0.13 * 2.0 - 1.0 && y < 0.9) ix = 5.0; }
			else {
				float hw = p1 * pf * cepat((u - 0.24) * 7.0) * (1.0 - smoothstep(0.55, 1.0, u)) + 0.4, v = y / hw;
				if (v < 1.0) {
					ix = v < 0.5 ? 0.0 : 1.0 + (v - 0.5) * 8.4;
					if (v < 0.5 && h2(pp) > 0.985) ix = 5.0;
				}
				else if (y < hw + 9.0 * pf && fract(l.y * 0.29 + sd) < 0.3 && vn(vec2(l.x * 0.05 - tn * 9.0, l.y)) > 0.45 + u * 0.4) ix = 3.6 - u * 2.0;
			}
		}
	}
	if (ix < 0.0) discard;
	COLOR = vec4(texelFetch(ramp, ivec2(clamp(int(ix), 0, 5), pal), 0).rgb, al);
}
