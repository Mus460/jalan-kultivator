shader_type canvas_item;
#include "object.gdshaderinc"
uniform float snow;
uniform float wet;
uniform float night;
varying flat vec4 data;
varying vec2 lp;
varying flat vec2 base;
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	data = COLOR; lp = VERTEX;
	base = MODEL_MATRIX[3].xy;
	int k = int(data.g * 16.0 + 0.5);
	VERTEX += floor(sway(base, -VERTEX.y, data.r * 8.0, k) + 0.5);
	if (k == FLOAT) VERTEX.y += floor(sin(t * 1.4 + base.x) * 0.9 + 0.5);
}

void fragment() {
	int k = int(data.g * 16.0 + 0.5);
	int b = int(data.b * 255.0 + 0.5);
	vec2 q = floor(lp);
	vec2 uv = UV;
	if (k == LEAF && -lp.y > 14.0) {   // gumpalan daun bergeser 1 px saat angin lewat
		vec2 cl = floor((q + base) / 5.0);
		float n = sin(t * (2.2 + length(wind) * 0.05) + hash(cl) * 6.28 + cl.x * 0.4);
		if (n > 0.92 - length(wind) * 0.006) uv.x += TEXTURE_PIXEL_SIZE.x * sign(wind.x + 0.01);
	}
	vec4 c = texture(TEXTURE, uv);
	if (k == LEAF && b != 2) {   // tiap pohon sedikit berbeda rona supaya tiga varian tidak terbaca berulang
		float h = hash(base + 5.0);
		c.rgb *= h < 0.25 ? vec3(0.88, 0.93, 1.02) : (h > 0.78 ? vec3(1.08, 1.04, 0.94) : (h > 0.55 ? vec3(0.95, 1.03, 0.98) : vec3(1.0)));
	}
	if (b == 3) {      // berjelaga: lumut mati, batu menghangat gelap
		float g = dot(c.rgb, vec3(0.3, 0.45, 0.25));
		c.rgb = mix(vec3(g), c.rgb, k == GLINT ? 0.9 : 0.25) * vec3(0.80, 0.70, 0.72);
	}
	if (b == 2 && k == RIGID && c.g > c.r * 1.12 && c.g > c.b * 1.02) c.rgb = vec3(0.80, 0.88, 0.98) * (0.55 + c.g * 0.7);   // lumut di bioma salju = salju
	if (b == 1) {   // hangus & membara
		float n = hash(floor(vec2(q.x, q.y + t * 22.0) / 3.0));
		c.rgb = mix(c.rgb * vec3(0.48, 0.36, 0.34), vec3(1.0, 0.46, 0.10), n > 0.90 ? 0.8 : 0.10);
	}
	c.rgb *= mix(vec3(1.0), vec3(0.84, 0.88, 0.95), wet);
	// salju menempel di tepi atas
	float sn = b == 2 ? 0.9 : smoothstep(0.25, 0.45, snow - 0.35 * hash(base + 9.0)) * snow;   // meleleh satu per satu, seirama tanah
	if (sn > 0.05 && c.a > 0.5 && k != FLOAT && k != LAMP && k != CRYSTAL && k != GRASS) {
		float dep = 1.0 + floor(sn * 3.0 * hash(floor((q + base) / 2.0)) + 0.3);
		if (texture(TEXTURE, uv - vec2(0.0, TEXTURE_PIXEL_SIZE.y * dep)).a < 0.5) c.rgb = vec3(0.90, 0.95, 1.0);
	}
	if (k == GLINT || k == FLOAT) {   // kilau tanda bisa dipetik
		float s = fract(t * 0.35 + hash(base)) * 90.0 - 20.0;
		if (abs(q.x - q.y - s + 8.0) < 1.6) c.rgb = mix(c.rgb, vec3(1.0, 1.0, 0.92), 0.7);
	}
	if (k == CRYSTAL) c.rgb *= 1.12 + 0.18 * sin(t * 1.8 + base.x - q.y * 0.12);
	if (k == LAMP && c.r > 0.6 && c.r > c.b) c.rgb *= 1.0 + 0.35 * night * (0.9 + 0.1 * sin(t * 7.0 + base.x));
	COLOR = vec4(c.rgb, c.a * data.a);
}
