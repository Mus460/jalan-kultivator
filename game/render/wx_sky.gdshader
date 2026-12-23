shader_type canvas_item;
render_mode unshaded;
// Bayangan awan di tanah + kabut bergulung, satu lintasan.
#include "res://render/light_dither.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec2 cloud_off;
uniform vec2 fog_off;
uniform float cloud = 0.0;
uniform float fog = 0.0;
uniform float sun = 1.0;
uniform vec3 kabut = vec3(0.80, 0.86, 0.90);
uniform float rain = 0.0;     // tirai hujan yang disapu angin
uniform vec2 slant = vec2(0.0, 1.0);
uniform float t = 0.0;
uniform vec2 clear_at;
varying vec2 w;

void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	vec2 p = floor(w);
	float b = bayer4(p);
	vec2 c = p - cloud_off;
	float n = texture(noise, c / 1100.0).r * 0.7 + texture(noise, c / 370.0 + 0.37).r * 0.3;
	float th = mix(0.74, 0.40, cloud);
	float s = smoothstep(th, th + 0.10, n);
	s = pita(s, 3.0, b) * 0.27 * sun;
	vec2 f = p - fog_off;
	f.y *= 1.9; // gulungan pipih mendatar
	vec2 warp = vec2(texture(noise, f / 700.0 + 0.6).r, texture(noise, f / 640.0).r) - 0.5;
	float k = texture(noise, f / 820.0 + warp * 0.25).r * 0.65 + texture(noise, (f + fog_off * 0.45) / 300.0).r * 0.35;
	float a = smoothstep(0.72 - fog * 0.62, 1.08 - fog * 0.36, k) * min(fog * 1.5, 1.0);
	a *= mix(0.5, 1.0, smoothstep(24.0, 110.0, length((p - clear_at) * vec2(1.0, 1.3))));
	a = pita(a, 9.0, b) * 0.86;
	// tirai: garis hujan jauh, hanya di dalam gelombang yang lewat
	if (rain > 0.05) {
		vec2 dir = normalize(slant), side = vec2(-dir.y, dir.x);
		vec2 q = vec2(dot(p, side), dot(p, dir));
		float gust = texture(noise, vec2(q.x / 420.0 + t * 0.10, q.y / 1500.0 - t * 0.05)).r;
		float col = floor(q.x), h = fract(sin(col * 12.9898) * 43758.5453);
		float run = fract(q.y / (70.0 + 50.0 * h) - t * (6.5 + 2.0 * h) + h * 17.0);
		a = max(a, step(h, 0.55) * step(0.80, run) * smoothstep(0.46, 0.66, gust) * rain * 0.34);
	}
	float outa = a + s * (1.0 - a);
	COLOR = vec4(kabut * mix(0.9, 1.06, k) * a / max(outa, 0.001) + vec3(0.05, 0.09, 0.26) * (1.0 - a / max(outa, 0.001)), outa);
}
