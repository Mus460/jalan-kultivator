shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://render/light_dither.gdshaderinc"
#include "res://render/vfx/distorsi.gdshaderinc"
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 lp[64]; // xy dunia, z radius, w energi
uniform vec4 lc[64]; // rgb, a = panas (udara bergetar)
uniform int count = 0;
uniform vec3 ambient = vec3(1.0);
uniform float strength = 1.0; // cahaya titik memudar di siang hari
uniform float haze = 0.05;    // lingkar cahaya, menebal saat kabut/hujan
uniform float saturation = 1.0;
uniform float flash = 0.0;
uniform float vignette = 0.3;
uniform float gaya = 0.0;      // 1 = 2,5D: teduh kebiruan, terang hangat, jauh berkabut
uniform bool tiga = false;     // latar 3D sudah bercahaya sendiri: hanya yang berbeda dari latar (tokoh) yang disinari di sini
uniform sampler2D dunia : repeat_disable, filter_linear;
varying vec2 w;

void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	vec2 p = floor(w);
	float b = bayer4(p);
	vec3 sum = vec3(0.0);
	float heat = 0.0;
	float tokoh = 1.0;
	if (tiga) {
		vec2 g = SCREEN_UV + (vfx_n > 0 ? vfx_geser(p) * SCREEN_PIXEL_SIZE * 4.0 : vec2(0.0));
		vec3 d = abs(texture(screen, g).rgb - texture(dunia, g).rgb);
		tokoh = clamp(max(d.r, max(d.g, d.b)) * 12.0 - 0.1, 0.0, 1.0);
	}
	int n = tokoh > 0.0 ? count : 0;      // latar 3D tidak perlu menghitung lampu
	for (int i = 0; i < n; i++) {
		vec2 d = p - lp[i].xy;
		d.y *= 1.3; // bidang tanah dilihat miring
		float a = 1.0 - length(d) / lp[i].z;
		if (a > 0.0) {
			a = a * a * (2.0 - a);
			sum += lc[i].rgb * a * lp[i].w;
			heat += lc[i].a * a;
		}
	}
	float m = max(sum.r, max(sum.g, sum.b));
	sum *= pita(m, 7.0, b) / max(m, 0.001);
	float over = max(m - 0.6, 0.0);   // cahaya bertumpuk melandai, tidak memutihkan tanah
	sum *= (min(m, 0.6) + over / (1.0 + 4.0 * over)) / max(m, 0.001);
	vec2 uv = SCREEN_UV;
	uv.x += step(0.22, heat) * step(0.75, sin(p.y * 0.8 + TIME * 9.0)) * SCREEN_PIXEL_SIZE.x;
	if (tiga) uv = SCREEN_UV;
	if (vfx_n > 0) uv += vfx_geser(p) * SCREEN_PIXEL_SIZE * (tiga ? 4.0 : 1.0);
	vec3 c = texture(screen, uv).rgb, asli = c;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, min(1.0, saturation + m));
	float raw = max(0.80, max(c.r, max(c.g, c.b)) * max(ambient.r, max(ambient.g, ambient.b)));
	c *= (tiga ? ambient * 1.15 + 0.10 : ambient) + sum * strength + flash * vec3(0.95, 1.0, 1.35);
	c += sum * haze * strength * (1.0 + 0.25 * gaya);
	float hot = max(max(c.r, max(c.g, c.b)) - raw, 0.0) * (1.0 - min(flash * 4.0, 1.0));   // lampu di atas salju melandai, tidak jadi putih rata
	c *= (raw + hot / (1.0 + 4.0 * hot)) / (raw + hot);
	if (gaya > 0.5) {
		float g = dot(c, vec3(0.3, 0.59, 0.11));
		c = mix(c, c * mix(vec3(0.72, 0.92, 1.12), vec3(1.08, 1.02, 0.90), smoothstep(0.08, 0.62, g)), 0.85);
		c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), 0.12);
		c = mix(c, ambient * vec3(0.62, 0.74, 0.84), pita(smoothstep(0.42, 0.0, SCREEN_UV.y), 8.0, b) * 0.16);
	}
	if (tiga) c = mix(asli * (1.0 + flash * vec3(0.5, 0.55, 0.8)), c, tokoh);
	vec2 q = SCREEN_UV - 0.5;
	float v = smoothstep(0.2, 0.62, dot(q, q) * 1.35);
	c *= 1.0 - vignette * (tiga ? v * 0.7 : pita(v, 8.0, b));
	COLOR = vec4(c, 1.0);
}
