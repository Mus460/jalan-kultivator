shader_type canvas_item;
#include "medan.gdshaderinc"
uniform sampler2D flow_x : filter_linear, repeat_disable;
uniform sampler2D flow_y : filter_linear, repeat_disable;
uniform sampler2D ripple_tex : filter_nearest, repeat_disable;
uniform sampler2D refl_tex : filter_nearest, repeat_disable;
uniform vec2 rip_origin;
uniform float night;
uniform float cloud;
uniform vec2 wind = vec2(12.0, 0.0);
varying vec2 wp;
const vec3 PAL[6] = vec3[6](vec3(0.55, 0.83, 0.74), vec3(0.33, 0.70, 0.70), vec3(0.20, 0.55, 0.66), vec3(0.15, 0.41, 0.58), vec3(0.13, 0.30, 0.49), vec3(0.11, 0.21, 0.39));
const float OPA[6] = float[6](0.22, 0.42, 0.62, 0.80, 0.92, 1.0);

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

float rip(vec2 p) { return texture(ripple_tex, (p + 0.5 - rip_origin) / win_size).r; }
// noise yang hanyut mengikuti arus tanpa meregang: dua fase bergantian
float drift(vec2 p, vec2 v, float s) {
	float T = 2.4, a = fract(t / T), b = fract(t / T + 0.5);
	float n1 = ns(p - v * a * T + floor(t / T) * 53.0, s), n2 = ns(p - v * b * T + floor(t / T + 0.5) * 53.0 + 170.0, s);
	return mix(n1, n2, abs(a * 2.0 - 1.0));
}
float cell_edge(vec2 p, float s) {   // jarak antar dua inti voronoi terdekat: retakan
	vec2 q = p / s, c = floor(q); float a = 9.0, b = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 o = c + vec2(float(i), float(j));
		float d = length(q - o - vec2(hash(o), hash(o + 31.0)));
		if (d < a) { b = a; a = d; } else if (d < b) b = d;
	}
	return (b - a) * s;
}

void fragment() {
	vec2 p = floor(wp);
	vec4 w = water_at(p);
	ivec2 tc = ivec2(floor(p / 16.0));
	if (gtile(tc) == BRIDGE) discard;
	float wob = (ns(p + t * 3.0, 9.0) - 0.5) * 0.16;
	if (w.y + wob < 0.5) discard;
	float bay = bayer(p);
	float d = w.x, shore = w.w + wob * 14.0;
	vec2 fu = (p + 0.5) / 4096.0;
	vec2 fl = vec2(texture(flow_x, fu).r, texture(flow_y, fu).r);
	float sp = length(fl);
	vec2 mv = fl + wind * 0.22 * clamp(d, 0.0, 1.0);
	float sh = shadow_at(p);
	vec3 c;

	// lereng permukaan: riak fisik + gelombang kecil
	float h = rip(p);
	vec2 g = vec2(rip(p + vec2(1.0, 0.0)) - rip(p - vec2(1.0, 0.0)), rip(p + vec2(0.0, 1.0)) - rip(p - vec2(0.0, 1.0)));
	float w0 = drift(p, mv, 12.0);
	vec2 wv = vec2(drift(p + vec2(2.0, 0.0), mv, 12.0), drift(p + vec2(0.0, 2.0), mv, 12.0)) - w0;
	vec2 n = g * 1.6 + wv * 5.0 * smoothstep(0.0, 0.5, d);

	// dasar yang terbias
	vec2 rp = p + floor(clamp(n * 3.0 * min(d * 2.0, 1.0), -4.0, 4.0) + 0.5);
	vec3 bed = ground_color(rp, 1.0);
	// kaustik: jaring cahaya di air dangkal
	float ca = abs(ns(p + mv * t * 0.3 + vec2(t * 4.0, 0.0), 15.0) - 0.5) + abs(ns(p.yx * 1.1 - vec2(t * 3.0, 40.0), 15.0) - 0.5);
	if (ca < 0.075 && d < 1.3 && night < 0.6) bed += vec3(0.16, 0.18, 0.12) * (1.0 - night) * (1.0 - sh) * (1.0 - cloud * 0.6);

	// gradasi kedalaman berpita, batasnya dithering
	float lv = clamp(sqrt(max(d - 0.06, 0.0) / 3.0) * 5.4 + (ns(p, 60.0) - 0.5) * 0.7 + (w0 - 0.5) * 0.5 + h * 0.25, 0.0, 5.0);
	int k = int(floor(lv)); float fr = lv - float(k);
	k = min(k + (smoothstep(0.3, 0.7, fr) > bay ? 1 : 0), 5);
	c = mix(bed, PAL[k], OPA[k]);

	// langit: gumpalan awan terpantul
	float cl = ns(p * vec2(1.0, 1.7) + n * 9.0 + vec2(t * 3.0, t), 80.0);
	float sk = 0.10 + 0.16 * smoothstep(0.45, 0.72, cl + (bay - 0.5) * 0.12);
	c = mix(c, sky, sk * smoothstep(0.05, 0.6, d));
	// pantulan pohon, tebing & bangunan
	vec2 ro = p + vec2(floor(n.x * 5.0 + sin(p.y * 0.55 + t * 2.2) * 0.8 + 0.5), floor(n.y * 3.0 + 0.5));
	vec4 rf = texture(refl_tex, (ro + 0.5 - win_origin) / win_size);
	c = mix(c, rf.rgb * vec3(0.60, 0.78, 0.86), rf.a * 0.55 * smoothstep(0.0, 0.25, d));

	// kerlip & punggung ombak
	float lit = dot(g * 1.6 + wv * 2.0, vec2(0.6, 0.8));
	if (h * 0.8 + lit > 0.42 && length(g) > 0.10) c = mix(c, vec3(0.90, 0.98, 1.0), 0.65);
	else if (lit < -0.38 && length(g) > 0.10) c *= vec3(0.78, 0.84, 0.92);
	vec2 cq = p + (vec2(ns(p, 130.0), ns(p.yx + 700.0, 130.0)) - 0.5) * 60.0;   // samarkan pengulangan
	float cr = drift(cq * vec2(0.45, 1.6), mv * vec2(0.45, 1.6), 9.0) + (ns(p + 50.0, 60.0) - 0.5) * 0.14;
	if (d > 0.5 && cr > 0.77 && cr < 0.82) c = mix(c, sky + 0.18, 0.42);
	if (hash(p + floor(t * 5.0)) > 0.9975 && cl > 0.52 && d > 0.3) c = mix(c, vec3(1.0, 0.98, 0.88), 0.85 * (1.0 - cloud * 0.8));

	// arus deras berbuih memanjang searah alir
	if (sp > 6.0) {
		vec2 dir = fl / sp;
		float T = 1.6, a = fract(t / T), b = fract(t / T + 0.5), s1 = 0.0, s2 = 0.0;
		vec2 oa = vec2(floor(t / T) * 37.0), ob = vec2(floor(t / T + 0.5) * 37.0 + 90.0);
		for (int i = -3; i <= 3; i++) {   // rata-rata sepanjang arus: garis ikut berbelok bersama sungai
			vec2 q = p + dir * float(i) * 2.5;
			s1 += ns(q - fl * a * T + oa, 2.6); s2 += ns(q - fl * b * T + ob, 2.6);
		}
		float st = 0.5 + (mix(s1, s2, abs(a * 2.0 - 1.0)) / 7.0 - 0.5) * 2.4;
		float th = 0.80 - clamp((sp - 6.0) / 70.0, 0.0, 1.0) * 0.26;
		if (st > th) c = mix(c, vec3(0.88, 0.97, 0.98), st > th + 0.07 ? 0.85 : 0.40);
	}

	// busa pantai: bibir + ombak yang datang
	float nz = ns(p + vec2(t * 2.0, 0.0), 8.0);
	float lap = 1.6 + 1.1 * sin(t * 0.9 + p.x * 0.02 + p.y * 0.03) + (nz - 0.5) * 3.0;
	if (shore < lap) c = mix(c, vec3(0.93, 0.99, 0.98), 0.88);
	else if (shore < lap + 2.0) c = mix(c, vec3(0.75, 0.93, 0.92), bay > 0.45 ? 0.6 : 0.25);
	else if (shore < 26.0) {
		float ph = fract(shore / 13.0 + t * 0.16 + ns(p, 45.0) * 1.2);
		float wd = 0.13 * (1.0 - shore / 26.0);
		if (ph < wd && nz > 0.40) c = mix(c, vec3(0.86, 0.97, 0.96), 0.62);
	}
	// kaki & bayangan jembatan
	if (gtile(tc - ivec2(0, 1)) == BRIDGE) {
		float y = p.y - float(tc.y) * 16.0;
		if (y < 4.0) c = mod(p.x, 16.0) < 3.0 || y < 3.0 ? vec3(0.27, 0.16, 0.13) * (y < 1.0 ? 1.4 : 1.0) : c * 0.5;
		else if (y < 10.0 + n.x * 3.0) c *= vec3(0.55, 0.60, 0.70);
	}

	// es: lempeng pucat, retak, kilau miring
	float ice = w.z + (ns(p, 7.0) - 0.5) * 0.35;
	if (ice > 0.42) {
		float ce = cell_edge(p + (ns(p, 10.0) - 0.5) * 8.0, 27.0);
		vec3 ic = mix(vec3(0.60, 0.82, 0.92), c, 0.22);
		float gl = fract((p.x + p.y * 1.0) / 46.0 + ns(p, 60.0) * 0.6);
		if (gl < 0.10 || (gl > 0.14 && gl < 0.17)) ic = mix(ic, vec3(0.93, 0.99, 1.0), 0.55);
		if (ns(p + 200.0, 14.0) > 0.66) ic = mix(ic, vec3(0.86, 0.94, 0.99), 0.5);
		if (ce < 0.9) ic = vec3(0.92, 0.98, 1.0); else if (ce < 2.0) ic *= 0.86;
		ic = mix(ic, rf.rgb, rf.a * 0.25);
		if (ice < 0.50) ic = vec3(0.95, 0.99, 1.0); else if (ice < 0.56) ic = vec3(0.45, 0.68, 0.84);
		c = ic;
	}
	c = mix(c, c * shadow_col.rgb * 2.0, sh * shadow_col.a * 0.8);
	COLOR = vec4(c, 1.0);
}
