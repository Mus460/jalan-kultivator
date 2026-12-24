shader_type canvas_item;

#include "medan.gdshaderinc"
uniform sampler2D cliff_map : filter_linear, repeat_disable;  // r = dataran tinggi, g = ada tebing, b = dekat tebing (lihat _bake_cliff)
uniform sampler2D cliff_tex : filter_nearest, repeat_disable; // muka batu 128 x 32 per bahan
uniform vec2 sun = vec2(0.5, 0.35);
uniform float malam;         // 0 siang .. 1 malam
uniform sampler2D refl_tex : filter_nearest, repeat_disable;
uniform vec4 lampu_p[64];
uniform vec4 lampu_c[64];
uniform int n_lp = 0;
const mat2 KE_LAYAR = mat2(vec2(1.0, 0.5), vec2(-1.0, 0.5));
const float TALL = 24.0;    // tinggi muka batu di layar
varying vec2 wp;

vec3 plateau(vec2 p) {
	vec2 o = (vec2(ns(p, 20.0), ns(p.yx + 410.0, 20.0)) - 0.5) * 11.0;
	o += (ns(p + 90.0, 5.0) - 0.5) * 4.0;
	return texture(cliff_map, (p + o + 0.5) / 4096.0).rgb;
}
int rock_row(vec2 p) { int k = gtile(ivec2(p / 16.0)); return k == SNOW ? 1 : (k == ASH || k == LAVA || k == BURNT ? 2 : 0); }
float grown(vec3 m) { return smoothstep(0.16, 0.42, m.g); }   // tebing merendah di ujung barisannya

// Tebing sebagai satu garis kontur menyambung: bibir di atas, muka batu di selatan, sisi tipis di barat/timur, bayangan di dataran rendah.
vec3 cliffs(vec2 p, vec3 c, inout float shade) {
	if (texture(cliff_map, p / 4096.0).b < 0.02) return c;
	vec3 m = plateau(p);
	if (m.r > 0.5) {
		float g = grown(m);
		if (g < 0.15) return c;
		if (plateau(p + vec2(0.0, 1.0)).r <= 0.5) return c * 0.60;          // garis bibir
		if (plateau(p + vec2(0.0, 3.0)).r <= 0.5) return min(c * 1.32 + 0.03, vec3(1.0));
		// sisi lain dilihat dari atas: lereng batu di dalam petak yang menghalangi, makin lebar makin tinggi tebingnya
		float w = 10.0 * g - floor(hash(vec2(3.0, floor(p.y / 4.0))) * 2.5);
		for (int i = 1; i <= 5; i++) {
			float d = float(i) * 2.0;
			bool e = plateau(p + vec2(d, 0.0)).r <= 0.5, l = plateau(p - vec2(d, 0.0)).r <= 0.5, n = plateau(p - vec2(0.0, d)).r <= 0.5;
			if (!e && !l && !n) continue;
			float lim = n && !e && !l ? w * 0.6 : w;
			if (d > lim) return d > lim + 2.0 ? c : min(c * 1.22 + 0.02, vec3(1.0));       // rumput bibir
			vec3 r = texelFetch(cliff_tex, ivec2(int(mod(n && !e && !l ? p.x : p.y + (e ? 40.0 : 0.0), 128.0)), rock_row(p) * 32 + 14 - i * 2), 0).rgb;
			r *= (e ? 0.72 : (l ? 1.10 : 0.90)) * mix(0.62, 1.22, d / lim);   // kaki gelap, bahu terang
			if (d >= lim - 1.0) r *= 0.62;
			return mix(r, r * vec3(0.70, 0.74, 0.84), wet * 0.8);
		}
		return c;
	}
	// cari bibir di atas piksel ini: langkah 4 px lalu dihaluskan
	float k = 0.0; vec3 s = m;
	for (int i = 1; i <= 7; i++) {
		s = plateau(p - vec2(0.0, float(i) * 4.0));
		if (s.r > 0.5) { k = float(i) * 4.0; break; }
	}
	if (k > 0.0) {
		for (int i = 0; i < 3; i++) { vec3 q = plateau(p - vec2(0.0, k - 1.0)); if (q.r <= 0.5) break; k -= 1.0; s = q; }
		float g = grown(s);
		float foot = floor(TALL * g + (hash(vec2(floor(p.x / 4.0), 7.0)) - 0.5) * 5.0 * g);
		vec2 up = p - vec2(0.0, k);
		if (k <= foot && foot > 3.0) {
			int kind = gtile(ivec2((up - vec2(0.0, 5.0)) / 16.0)), row = rock_row(up - vec2(0.0, 5.0));
			// arah hadap: bibir yang turun ke kanan membelakangi cahaya
			float turn = plateau(up + vec2(4.0, 3.0)).r - plateau(up + vec2(-4.0, 3.0)).r;
			vec3 r = texelFetch(cliff_tex, ivec2(int(mod(p.x, 128.0)), row * 32 + int(min(k - 1.0 + TALL - min(foot, TALL), 31.0))), 0).rgb;
			r *= turn < -0.10 ? 0.70 : (turn > 0.10 ? 1.14 : 1.0);
			r *= k > foot - 4.0 ? 0.62 : (k > foot - 9.0 ? 0.84 : 1.0);
			float hang = 1.0 + floor(hash(vec2(floor(p.x / 2.0), 3.0)) * 4.0 + 1.5 * sin(p.x * 0.35));
			if ((kind == GRASS || kind == FOREST || kind == BAMBOO) && k <= hang) {      // warnanya dari rumput di atas bibir: tiap provinsi beda
				vec3 rumput = ground_color(up - vec2(0.0, 5.0), -99.0);
				r = k > hang - 1.0 ? rumput * vec3(0.42, 0.44, 0.58) : (k < 2.0 ? min(rumput * 1.24, vec3(1.0)) : rumput * vec3(0.68, 0.72, 0.76));
			}
			else if (kind == SNOW && k <= hang + 1.0) r = k > hang ? vec3(0.45, 0.56, 0.78) : vec3(0.93, 0.97, 1.0);
			else if (k < 2.0) r *= 1.35;
			else if (k < 4.0) r *= 0.72;
			shade *= 0.35;                        // siluet pohon tidak direbahkan ke dinding tegak
			return mix(r, r * vec3(0.70, 0.74, 0.84), wet * 0.8);
		}
		if (foot > 3.0 && k <= foot + 5.0) c *= k <= foot + 2.0 ? 0.62 : 0.80;             // celah gelap di kaki
	}
	vec3 kl = plateau(p - vec2(2.0, 0.0)), kr = plateau(p + vec2(2.0, 0.0));
	if ((kl.r > 0.5 && grown(kl) > 0.4) || (kr.r > 0.5 && grown(kr) > 0.4)) c *= 0.70;   // celah di kaki lereng
	// bayangan dataran tinggi di tanah rendah, searah matahari
	for (int i = 1; i <= 3; i++) {
		vec3 q = plateau(p - vec2(0.0, TALL * 0.6) - sun * TALL * float(i) * 0.36);
		if (q.r > 0.5 && grown(q) > 0.5) { shade = 1.0; break; }
	}
	return c;
}

// Permukaan tanah timbul: sisi yang menghadap matahari atau lampu lebih terang.
vec3 timbul(vec2 p, vec3 c, float shade) {
	vec3 L = vec3(0.3, 0.6, 0.1);
	vec2 g = vec2(dot(ground_color(p + vec2(1.0, 0.0), -99.0), L), dot(ground_color(p + vec2(0.0, 1.0), -99.0), L)) - dot(c, L);
	float m = clamp((g.x + g.y) * -2.6, -0.5, 0.5) * 0.5 * (1.0 - malam) * (1.0 - shade * 0.7);
	c *= 1.0 + floor(m * 6.0 + bayer(p)) / 6.0 * 0.55;
	if (malam < 0.05) return c;
	vec3 lt = vec3(0.0);
	for (int i = 0; i < n_lp; i++) {
		vec2 d = lampu_p[i].xy - p; float a = 1.0 - length(d) / lampu_p[i].z;
		if (a > 0.0) lt += lampu_c[i].rgb * max(dot(normalize(d + 0.01), -g) * 7.0, 0.0) * a * lampu_p[i].w;
	}
	return c + c * min(lt, vec3(1.4)) * 0.5 * malam;
}
// Lantai basah memantulkan bangunan dan jejak lampu.
vec3 pantul(vec2 p, vec3 c) {
	int k = gtile(ivec2(floor(p / 16.0)));
	if (wet < 0.2 || k == SNOW || k == LAVA) return c;
	float lic = ((k == PATH || k == STONE || k == BRIDGE) ? 0.55 : 0.25) * wet;
	float gen = smoothstep(0.50, 0.68, ns(p + vec2(130.0, 710.0), 24.0) * 0.8 + ns(p, 7.0) * 0.2) * 0.6 + 0.4;
	vec2 ro = p + floor((vec2(ns(p + t * 9.0, 6.0), ns(p.yx - t * 8.0, 6.0)) - 0.5) * 5.0 + 0.5);
	vec4 rf = texture(refl_tex, (ro + 0.5 - win_origin) / win_size);
	c = mix(c, rf.rgb * vec3(0.80, 0.90, 1.0) * mix(1.0, 1.9, malam), rf.a * 0.78 * gen * lic);
	vec3 kilat = vec3(0.0);
	for (int i = 0; i < n_lp; i++) {
		vec2 d = KE_LAYAR * (ro - lampu_p[i].xy);
		kilat += lampu_c[i].rgb * exp(-abs(d.x + (ns(p + t * 12.0, 5.0) - 0.5) * 7.0) / 3.2) * smoothstep(78.0, 22.0, d.y) * smoothstep(10.0, 26.0, d.y) * min(lampu_p[i].w, 1.3);
	}
	float m = max(kilat.r, max(kilat.g, kilat.b));
	c += kilat / max(m, 0.01) * min(floor(m * 5.0 + bayer(p)) / 5.0, 1.0) * lic * gen * mix(0.25, 2.6, malam);
	return c + c * 0.55 * malam * lic;
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 p = floor(wp);
	vec4 w = water_at(p);
	vec3 c = ground_color(p, w.y < 0.02 ? -99.0 : w.w);
	float shade = shadow_at(p);
	vec4 sc = vec4(shadow_col.rgb * 2.0, shadow_col.a);
	if (miring) {
		if (w.y < 0.5) c = pantul(p, timbul(p, c, shade));
		sc = mix(vec4(sc.rgb, sc.a * 1.24), vec4(0.30, 0.34, 0.50, 0.59), malam);
	}
	c = cliffs(p, c, shade);
	c = mix(c, c * sc.rgb, shade * sc.a);
	COLOR = vec4(c, 1.0);
}
