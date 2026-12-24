shader_type canvas_item;
render_mode unshaded;
// Storm Wall: gulungan awan di tepi timur peta, makin tipis bila nadi pulih.
#include "res://render/light_dither.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float ujung = 4096.0;     // di timur garis ini awannya sudah penuh
uniform float lebar = 200.0;      // px dari ujung ke luar
uniform float tebal = 1.0;        // Sekte.rintis.badai()
uniform float kilat = 0.0;
uniform float kilat_y = 0.0;
uniform float api_y = -1.0;       // peta langit: benua gelap dengan satu titik api
varying vec2 w;

void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	vec2 p = floor(w);
	float b = bayer4(p);
	float x = (ujung - p.x) / lebar;
	float n = texture(noise, vec2(p.x / 340.0 + TIME * 0.012, p.y / 520.0 - TIME * 0.020)).r * 0.65
		+ texture(noise, vec2(p.x / 120.0 - TIME * 0.018, p.y / 170.0 - TIME * 0.045)).r * 0.35;
	float a = smoothstep(0.0, 0.5, 1.0 - x + (n - 0.5) * 1.3) * mix(0.55, 1.0, tebal);
	a = pita(clamp(a, 0.0, 1.0), 6.0, b);
	float gulung = pita(clamp((n - 0.28) * 1.9, 0.0, 1.0), 5.0, b);
	vec3 c = mix(vec3(0.13, 0.12, 0.24), vec3(0.50, 0.53, 0.68), gulung);
	float dekat = exp(-abs(p.y - kilat_y) / 130.0) * kilat;
	c += vec3(0.55, 0.55, 0.85) * pita(dekat * (0.35 + n), 4.0, b);
	if (api_y >= 0.0) {      // daratan di balik awan yang menipis
		float darat = step(p.x, ujung + 4.0) * step(ujung - 66.0 - 26.0 * texture(noise, vec2(0.3, p.y / 380.0)).r, p.x);
		c = mix(c, vec3(0.07, 0.07, 0.15), darat * 0.85);
		a = max(a * (1.0 - 0.5 * darat), darat * 0.8);
		vec2 d = abs(p - vec2(ujung - 44.0, api_y));
		float nyala = step(max(d.x, d.y), 1.0);
		float pendar = step(length(d), 6.0 + sin(TIME * 7.0)) * 0.35;
		c = mix(c, vec3(1.0, 0.62, 0.24), max(nyala, pendar));
		a = max(a, nyala);
	}
	COLOR = vec4(c, a);
}
