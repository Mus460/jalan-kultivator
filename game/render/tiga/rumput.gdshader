shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// Helai rumput menempel ke dunia: kisi tetap yang membungkus di sekitar kamera, tanpa kerja CPU.
#include "umum.gdshaderinc"
uniform sampler2D medan : filter_linear, repeat_disable;
uniform sampler2D jenis : filter_nearest, repeat_disable;
uniform sampler2D halang : filter_nearest, repeat_disable;
uniform vec2 pusat;
uniform float luas = 32.0;
uniform vec4 dorong[14];          // xz petak, jari-jari
uniform int n_dorong = 0;
global uniform vec4 tiga_angin;
varying vec3 c;
void vertex() {
	vec2 o = MODEL_MATRIX[3].xz;
	vec2 g = o + luas * floor((pusat - o) / luas + 0.5);
	float r = hash1(g * 7.3), r2 = hash1(g * 3.1 + 50.0);
	ivec2 t = ivec2(floor(g));
	int k = int(texelFetch(jenis, clamp(t, ivec2(0), ivec2(255)), 0).r * 255.0 + 0.5);
	vec4 m = textureLod(medan, g / 256.0, 0.0);
	float besar = ns(g * 0.11), rimbun = smoothstep(0.25, 0.7, ns(g * 0.45 + 11.0));
	float ada = k == 1 ? 0.45 + 0.6 * rimbun : (k == 2 || k == 11 ? 0.12 + 0.5 * rimbun * (1.0 - besar) : 0.0);
	bool hidup = r < ada && texelFetch(halang, clamp(t, ivec2(0), ivec2(255)), 0).r < 0.5 && length(m.gb) < 0.45 && m.a < 0.08;
	float tg = (0.55 + 0.75 * r2) * (0.6 + 0.6 * rimbun);
	vec3 v = VERTEX;
	float a = r * 6.283, y = v.y;
	v.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.xz;
	v.y *= tg;
	float h = sin(tiga_angin.z * 1.3 + g.x * 0.55 + g.y * 0.4) * 0.6 + sin(tiga_angin.z * 2.9 + g.x * 1.7) * 0.25 + 0.35;
	v.xz += tiga_angin.xy * h * (0.25 + tiga_angin.w) * y * y * 1.6;
	for (int i = 0; i < n_dorong; i++) { vec2 d = g - dorong[i].xy; float q = 1.0 - length(d) / dorong[i].z; if (q > 0.0) { v.xz += normalize(d + 0.001) * q * y * 0.9; v.y *= 1.0 - q * 0.6; } }
	bool bunga = r2 > 0.955 && k == 1;
	vec3 dasar = mix(vec3(0.035, 0.075, 0.018), vec3(0.060, 0.088, 0.020), besar), ujung = mix(vec3(0.17, 0.27, 0.07), vec3(0.30, 0.31, 0.10), besar * 0.7 + r2 * 0.4);
	c = mix(dasar, ujung, smoothstep(0.0, 0.34, y));
	if (bunga) { v.y *= 1.25; if (y > 0.25) c = r < 0.3 ? vec3(0.85, 0.80, 0.70) : (r < 0.55 ? vec3(0.75, 0.55, 0.12) : vec3(0.55, 0.30, 0.62)); }
	c = mix(c, vec3(0.8, 0.85, 0.92), smoothstep(0.1, 0.8, tiga_cuaca.y) * smoothstep(0.05, 0.3, y));
	if (!hidup) v = vec3(0.0);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(g.x + GESER * m.r + v.x, m.r + v.y - 0.01, g.y + GESER * m.r + v.z, 1.0)).xyz;
	NORMAL = normalize(vec3(-m.g, 1.0, -m.b) + vec3(v.x, 0.0, v.z) * 0.8);
}
void fragment() { ALBEDO = c; ROUGHNESS = mix(0.85, 0.45, tiga_cuaca.x); BACKLIGHT = c * 0.7; if (!FRONT_FACING) NORMAL = -NORMAL; }
