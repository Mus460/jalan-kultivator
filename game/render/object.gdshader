shader_type canvas_item;
#include "object.gdshaderinc"
uniform float snow;
uniform float wet;
uniform float night;
// Gaya 2,5D. Benda dianggap menggembung: normal ditaksir dari jarak ke tepi siluet dan terang-gelap gambarnya.
uniform float relief = -1.0;      // terang matahari 0..1; -1 = gaya klasik
uniform float senja;
uniform float malam;
uniform vec4 lampu_p[64];
uniform vec4 lampu_c[64];
uniform int n_lp = 0;
varying flat vec2 ldir;           // arah lampu gabungan di layar
varying flat vec3 lcol;
const mat2 KE_LAYAR = mat2(vec2(1.0, 0.5), vec2(-1.0, 0.5));
varying flat vec4 data;
varying vec2 lp;
varying flat vec2 base;
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	data = COLOR; lp = VERTEX;
	base = MODEL_MATRIX[3].xy;
	ldir = vec2(0.0); lcol = vec3(0.0);
	if (relief >= 0.0) for (int i = 0; i < n_lp; i++) {
		vec2 d = lampu_p[i].xy - base;
		float a = 1.0 - length(d) / (lampu_p[i].z * 1.25);
		if (a > 0.0) { a *= a * lampu_p[i].w; ldir += normalize(KE_LAYAR * d + 0.01) * a; lcol += lampu_c[i].rgb * a; }
	}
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
		float n = sin(t * 2.2 + hembus * 0.05 + hash(cl) * 6.28 + cl.x * 0.4);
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
	if (relief >= 0.0 && k != GRASS && k != CRYSTAL && k != LAMP) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		vec2 n = vec2(0.0);
		for (int i = 1; i <= 3; i++) {
			float r = float(i * i) + 1.0;      // 2, 5, 10 px
			n.x += texture(TEXTURE, uv - vec2(px.x * r, 0.0)).a - texture(TEXTURE, uv + vec2(px.x * r, 0.0)).a;
			n.y += texture(TEXTURE, uv - vec2(0.0, px.y * r)).a - texture(TEXTURE, uv + vec2(0.0, px.y * r)).a;
		}
		n = -n / 3.0;                         // menunjuk keluar dari badan
		vec3 L = vec3(0.3, 0.6, 0.1);
		float g0 = dot(c.rgb, L);
		n += vec2(dot(texture(TEXTURE, uv - vec2(px.x, 0.0)).rgb, L) - g0, dot(texture(TEXTURE, uv - vec2(0.0, px.y)).rgb, L) - g0) * -0.8;
		float s = dot(n, normalize(vec2(-0.75, -0.66)));
		s = floor(s * 5.0 + 0.5) / 5.0;       // pita, bukan gradasi halus: tetap pixel art
		vec3 terang = mix(vec3(1.10, 1.06, 0.92), vec3(1.35, 0.95, 0.62), senja);
		c.rgb *= mix(vec3(1.0), s > 0.0 ? mix(vec3(1.0), terang * 1.16, min(s, 1.0)) : mix(vec3(1.0), vec3(0.56, 0.62, 0.84), min(-s, 1.0)), relief);
		float ll = length(ldir);
		if (ll > 0.02) {
			float q2 = floor(max(dot(n, ldir / ll), 0.0) * 4.0 + 0.5) / 4.0;
			c.rgb += (c.rgb * 0.9 + 0.06) * lcol * q2 * (1.1 - relief * 0.8);
		}
		float kaki = -q.y;
		c.rgb *= mix(0.72, 1.0, smoothstep(0.0, 7.0, kaki));      // teduh di pangkal, tempat cahaya langit terhalang
	}
	if (relief >= 0.0 && k != GRASS && c.a > 0.5) {      // garis cahaya di tepi yang menghadap matahari atau lampu
		vec2 px = TEXTURE_PIXEL_SIZE;
		if (min(texture(TEXTURE, uv - px).a, texture(TEXTURE, uv - vec2(px.x, 0.0)).a) < 0.5) c.rgb += mix(vec3(0.34, 0.31, 0.20), vec3(0.62, 0.32, 0.10), min(senja, 1.0)) * relief * 0.65 * (0.4 + c.rgb);
		if (texture(TEXTURE, uv + vec2(px.x, 0.0)).a < 0.5) c.rgb *= 1.0 - 0.18 * relief;
		float ll = length(ldir);
		if (ll > 0.02 && texture(TEXTURE, uv + px * floor(ldir / ll * 1.45 + 0.5)).a < 0.5) c.rgb += lcol * 0.62 * (1.0 - relief);
		if (c.r > 0.72 && c.g > 0.42 && c.r > c.b * 1.5) c.rgb *= 1.0 + 0.52 * smoothstep(0.4, 0.8, malam);      // jendela dan lentera menyala
	}
	COLOR = vec4(c.rgb, c.a * data.a);
}
