shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "umum.gdshaderinc"
uniform sampler2D medan : filter_linear, repeat_disable;       // tinggi, dh/dx, dh/dy, air
uniform sampler2D jenis : filter_nearest, repeat_disable;
uniform sampler2DArray warna_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray normal_t : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 asal;
varying vec2 g;
const int LAPIS[12] = int[12](4, 0, 1, 5, 6, 7, 2, 4, 7, 2, 7, 1);
const float SKALA = 0.27;

uniform vec2 alun = vec2(-99.0);      // petak pusat lambang alun-alun
const int TRIGRAM[8] = int[8](7, 6, 2, 4, 0, 1, 5, 3);
float isi(float d) { return smoothstep(0.004, -0.004, d); }
// Yin-Yang dan delapan trigram dari batu dua warna; a = seberapa penuh menutup hamparan jalan.
vec4 lambang(vec2 e) {
	vec2 q = vec2(e.x - e.y, e.x + e.y) * 0.7071 / 4.6;      // tegak dilihat dari layar
	float r = length(q);
	if (r > 1.0) return vec4(0.0);
	const vec3 PASIR = vec3(0.42, 0.29, 0.15), GELAP = vec3(0.025, 0.055, 0.075), TERANG = vec3(0.62, 0.53, 0.38), EMAS = vec3(0.50, 0.30, 0.07);
	vec3 c = mix(PASIR, GELAP, isi(abs(r - 0.97) - 0.022));
	c = mix(c, EMAS, isi(abs(r - 0.925) - 0.012));
	float z = atan(q.x, -q.y) / 6.2831853 * 8.0 + 8.5, k = floor(z), t = (fract(z) - 0.5) * 0.785398 * r;
	float baris = (r - 0.63) / 0.085;
	if (baris > 0.0 && baris < 3.0) {
		float utuh = float((TRIGRAM[int(k) % 8] >> int(baris)) & 1);
		c = mix(c, GELAP, isi(abs(t) - 0.15) * isi(abs(fract(baris) - 0.5) * 0.085 - 0.025) * max(utuh, isi(0.022 - abs(t))));
	}
	c = mix(c, EMAS, isi(abs(r - 0.555) - 0.02));
	float R = 0.53, h = R * 0.5, a = length(q - vec2(0.0, -h)), b = length(q - vec2(0.0, h));
	float s = q.x > 0.0 ? 1.0 : 0.0;
	s = a < h ? 0.0 : (b < h ? 1.0 : s);
	s = a < R * 0.15 ? 1.0 : (b < R * 0.15 ? 0.0 : s);
	c = mix(c, mix(TERANG, GELAP, s), isi(r - R));
	return vec4(c, isi(r - 0.995));
}

void vertex() {
	g = VERTEX.xz + asal;
	vec4 m = textureLod(medan, g / 256.0, 0.0);
	VERTEX = vec3(VERTEX.x + GESER * m.r, m.r, VERTEX.z + GESER * m.r);
}

void fragment() {
	vec4 m = texture(medan, g / 256.0);
	vec2 dx = dFdx(g) * SKALA, dy = dFdy(g) * SKALA;
	vec2 uv = g * SKALA;
	float besar = ns(g * 0.11), sedang = ns(g * 0.7 + 7.0);
	vec2 p = g - 0.5 + (vec2(ns(g * 1.7), ns(g * 1.7 + 40.0)) - 0.5) * 0.9 + (vec2(ns(g * 6.0), ns(g * 6.0 + 40.0)) - 0.5) * 0.25;
	vec2 f = fract(p);
	ivec2 b = ivec2(floor(p));
	float w[8];
	for (int i = 0; i < 8; i++) w[i] = 0.0;
	for (int i = 0; i < 4; i++) {
		ivec2 o = ivec2(i & 1, i >> 1);
		int k = int(texelFetch(jenis, clamp(b + o, ivec2(0), ivec2(255)), 0).r * 255.0 + 0.5);
		float q = (o.x == 1 ? f.x : 1.0 - f.x) * (o.y == 1 ? f.y : 1.0 - f.y);
		int l = LAPIS[clamp(k, 0, 11)];
		if (l == 1) { float r = smoothstep(0.35, 0.62, besar * 0.6 + sedang * 0.4 + 0.08); w[1] += q * r; w[0] += q * (1.0 - r); }
		else w[l] += q;
	}
	float gr = length(m.gb);
	float tebing = smoothstep(0.34, 0.5, gr + (sedang - 0.5) * 0.22);
	for (int i = 0; i < 8; i++) w[i] *= 1.0 - tebing;
	w[6] += tebing;
	vec3 c = vec3(0.0); vec4 n = vec4(0.0); float jml = 0.0;
	for (int i = 0; i < 8; i++) {
		if (w[i] < 0.02) continue;
		vec2 u = uv, ux = dx, uy = dy;
		if (i == 6) { vec2 s = vec2(g.x - g.y, m.r * 1.9 + (g.x + g.y) * 0.25) * SKALA; u = s; ux = dFdx(s); uy = dFdy(s); }
		vec4 a = textureGrad(warna_t, vec3(u, float(i)), ux, uy);
		if (i == 1) a.rgb = mix(vec3(dot(a.rgb, vec3(0.3, 0.59, 0.11))), a.rgb, 0.55) * vec3(0.92, 0.95, 0.85);
		float q = w[i] * w[i] * (0.25 + a.a);
		c += a.rgb * q; n += textureGrad(normal_t, vec3(u, float(i)), ux, uy) * q; jml += q;
	}
	c /= jml; n /= jml;
	c *= mix(vec3(0.80, 0.86, 0.84), vec3(1.16, 1.10, 0.98), besar) * (0.9 + 0.2 * ns(g * 0.31 + 90.0));
	float muka = smoothstep(-0.1, 0.35, -(m.g + m.b));      // sisi tebing yang menghadap pemain: batu teduh; bibir atasnya tetap terang
	c *= mix(1.0, mix(0.85, 0.42 + 0.3 * n.w, muka), tebing);
	vec2 lereng = m.gb * (1.0 + 2.2 * tebing);
	float a = GESER;
	vec3 tx = vec3(1.0 + a * m.g, lereng.x, a * m.g), tz = vec3(a * m.b, lereng.y, 1.0 + a * m.b);
	vec3 N = normalize(cross(tz, tx)), T = normalize(tx), B = normalize(tz);
	vec2 q = n.xy * 2.0 - 1.0;
	float kasar = n.z, celah = n.w;
	vec4 lam = distance(g, alun) < 4.7 ? lambang(g - alun) : vec4(0.0);
	if (lam.a > 0.0) { c = mix(c, lam.rgb * (0.55 + 1.1 * dot(c, vec3(0.8))), lam.a); kasar = mix(kasar, 0.55, lam.a); q *= 1.0 - 0.55 * lam.a; }
	float basah = tiga_cuaca.x;
	float genang = basah * smoothstep(0.62, 0.8, ns(g * 0.55 + 20.0)) * (1.0 - tebing) * (1.0 - smoothstep(0.05, 0.2, gr));
	c *= mix(1.0, 0.62, basah * 0.8); kasar = mix(kasar, 0.35, basah * 0.7);
	kasar = mix(kasar, 0.04, genang); q *= 1.0 - genang * 0.9;
	float sal = tiga_cuaca.y * smoothstep(0.25, 0.75, tiga_cuaca.y + (besar - 0.5) * 0.5 + (celah - 0.8));
	c = mix(c, vec3(0.86, 0.90, 0.96), sal * (1.0 - tebing * 0.7)); kasar = mix(kasar, 0.6, sal); q *= 1.0 - sal * 0.7;
	if (m.a > 0.08) {      // air: dasar meredup menurut dalamnya, permukaan beriak, buih di tepi
		float d = smoothstep(0.08, 1.0, m.a), t = tiga_cuaca.w;
		float r1 = ns(g * 2.2 + vec2(t * 0.35, t * 0.2)), r2 = ns(g * 3.7 - vec2(t * 0.28, -t * 0.33));
		q = (vec2(r1, r2) - 0.5) * 0.35;
		c = mix(c * 0.7, mix(vec3(0.05, 0.22, 0.24), vec3(0.01, 0.07, 0.13), d), smoothstep(0.0, 0.45, d));
		c = mix(c, vec3(0.8, 0.88, 0.9), smoothstep(0.62, 0.8, r1 * r2 * 2.0 + 0.5 - m.a * 3.0) * 0.7);
		kasar = 0.06; celah = 1.0;
	}
	ALBEDO = c; ROUGHNESS = clamp(kasar, 0.04, 1.0); AO = celah; AO_LIGHT_AFFECT = 0.35; SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(N + T * q.x - B * q.y), 0.0)).xyz);
}
