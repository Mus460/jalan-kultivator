shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sentuhan akhir gaya 2,5D di 480x270: pendar, berkas sinar, kabut tipis, rona. Semua berpita dan ber-dither supaya tetap pixel art.
#include "res://render/light_dither.gdshaderinc"
uniform sampler2D layar : hint_screen_texture, repeat_disable, filter_nearest;
uniform float hari;
uniform float senja;
uniform float mendung;
uniform float t;
uniform vec2 asal;      // pojok layar di bidang miring: pola menempel ke dunia, tidak ikut kamera
const vec3 L = vec3(0.3, 0.59, 0.11);
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }

void fragment() {
	vec2 p = floor(FRAGCOORD.xy), d = p + asal;
	float b = bayer4(d);
	vec3 c = texture(layar, SCREEN_UV).rgb;
	// pendar dari yang terang dan berwarna; batu putih di siang hari tidak ikut
	vec3 s = vec3(0.0);
	float am = mix(0.60, 0.86, hari);
	for (int i = 0; i < 56; i++) {
		float r = sqrt((float(i) + 0.5) / 56.0), a = float(i) * 2.39996;
		vec3 k = texture(layar, SCREEN_UV + vec2(cos(a), sin(a)) * r * 17.0 * SCREEN_PIXEL_SIZE).rgb;
		float m = max(k.r, max(k.g, k.b));
		s += k * smoothstep(am, 1.0, m) * (0.35 + (m - min(k.r, min(k.g, k.b))) * 1.5) * (1.0 - r * 0.75);
	}
	s *= 1.47 / 56.0;
	float m = max(s.r, max(s.g, s.b));
	s *= pita(min(m, 1.0), 9.0, b) / max(m, 0.001);
	c = 1.0 - (1.0 - min(c, vec3(1.0))) * (1.0 - min(s, vec3(0.85)));
	// berkas sinar
	float terang = smoothstep(0.1, 0.5, hari + senja) * (1.0 - smoothstep(0.2, 0.6, mendung));
	if (terang > 0.0) {
		float x = dot(d, normalize(vec2(1.0, -0.62)));
		float n = smoothstep(0.52, 0.82, ns(vec2(x / 26.0 + t * 0.05, 3.0)) * 0.7 + ns(vec2(x / 9.0 - t * 0.04, 9.0)) * 0.3);
		float jauh = 1.0 - smoothstep(0.1, 1.15, length(SCREEN_UV * vec2(0.8, 1.0)));
		c = 1.0 - (1.0 - c) * (1.0 - mix(vec3(1.0, 0.95, 0.74), vec3(1.0, 0.66, 0.34), min(senja, 1.0)) * pita(n * (0.25 + jauh), 6.0, b) * (0.11 + senja * 0.15) * terang);
	}
	// kabut tipis, menebal ke atas layar
	float n = ns((d + vec2(t * 7.0, 0.0)) * vec2(0.013, 0.034)) * 0.6 + ns((d - vec2(t * 4.0, 0.0)) * vec2(0.034, 0.08)) * 0.4;
	vec3 w = mix(vec3(0.24, 0.32, 0.52), mix(vec3(0.80, 0.90, 0.93), vec3(1.0, 0.76, 0.58), min(senja, 1.0)), smoothstep(0.1, 0.6, hari + senja * 0.5));
	c = mix(c, w, pita(smoothstep(0.42, 0.9, n + (1.0 - SCREEN_UV.y) * 0.34), 6.0, b) * 0.147);
	// rona: teduh dingin, terang hangat
	vec3 g = mix(c, c * c * (3.0 - 2.0 * c), 0.42);
	float l = dot(g, L);
	g = mix(vec3(l), g, 1.0 + 0.16 * (1.0 - max(g.r, max(g.g, g.b)) + min(g.r, min(g.g, g.b))));
	g *= mix(mix(vec3(0.88, 0.97, 1.04), vec3(0.92, 0.99, 1.05), hari), mix(vec3(1.10, 1.02, 0.90), vec3(1.03, 1.01, 0.97), hari), smoothstep(0.10, 0.60, l));
	COLOR = vec4(mix(c, g * mix(1.02, 1.0, hari), 0.8), 1.0);
}
