// Fungsi bersama terrain.gdshader & water.gdshader. Semua posisi = px dunia (bilangan bulat).
uniform sampler2D noise_tex : filter_linear, repeat_enable;   // simpleks mulus 256, fitur +-16 texel
uniform sampler2D atlas : filter_nearest, repeat_disable;     // ground.png
uniform sampler2D ground_map : filter_nearest, repeat_disable;
uniform sampler2D height_map : filter_linear, repeat_disable;
uniform sampler2D water_a : filter_nearest, repeat_disable;
uniform sampler2D water_b : filter_nearest, repeat_disable;
uniform sampler2D ice_map : filter_nearest, repeat_disable;
uniform sampler2D shadow_tex : filter_nearest, repeat_disable;
uniform sampler2D paving : filter_nearest, repeat_enable;     // batu hampar 256 px
uniform sampler2D emblem : filter_nearest, repeat_disable;    // tatahan pelataran sekte
uniform vec2 emblem_at = vec2(-999.0);
uniform bool miring;          // gaya 2,5D: tatahan dibulatkan dan dihadapkan ke layar, karena gambarnya sudah pipih
uniform float w_mix = 1.0;
uniform vec2 win_origin;
uniform vec2 win_size = vec2(512.0, 302.0);
uniform float t;
uniform float wet;          // 0..1 tanah basah
uniform float snow;         // 0..1 salju menutup tanah
uniform float rain;
uniform vec3 sky = vec3(0.55, 0.78, 0.92);
uniform vec4 shadow_col = vec4(0.10, 0.10, 0.28, 0.42);

const int SAND=0; const int GRASS=1; const int FOREST=2; const int SNOW=3; const int STONE=4; const int ASH=5;
const int PATH=6; const int SEABED=7; const int BURNT=8; const int BRIDGE=9; const int LAVA=10; const int BAMBOO=11;
// siapa yang menutupi siapa di tepian (lebih besar = di atas)
const float PRIO[12] = float[12](1.0, 6.0, 7.0, 9.0, 3.0, 4.0, 2.0, 0.0, 5.0, 10.0, -1.0, 8.0);
const float BAYER[16] = float[16](0.0,8.0,2.0,10.0,12.0,4.0,14.0,6.0,3.0,11.0,1.0,9.0,15.0,7.0,13.0,5.0);

float bayer(vec2 p) { ivec2 i = ivec2(p) & ivec2(3); return (BAYER[i.y * 4 + i.x] + 0.5) / 16.0; }
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// noise 0..1 dengan ukuran fitur kira-kira s px
float ns(vec2 p, float s) { return texture(noise_tex, p / (s * 16.0)).r; }
int gtile(ivec2 c) { return int(texelFetch(ground_map, clamp(c, ivec2(0), ivec2(255)), 0).r * 255.0 + 0.5); }
vec3 spl(float f) { return vec3(0.5 * (1.0 - f) * (1.0 - f), 0.75 - (f - 0.5) * (f - 0.5), 0.5 * f * f); }
vec3 dspl(float f) { return vec3(f - 1.0, 1.0 - 2.0 * f, f); }

// Pelengkungan domain: batas petak yang bertangga jadi berkelok (maks +-6 px)
vec2 warp(vec2 p) { return p + (vec2(ns(p, 26.0), ns(p.yx + 410.0, 26.0)) - 0.5) * 15.0 + (vec2(ns(p + 90.0, 8.0), ns(p.yx + 33.0, 8.0)) - 0.5) * 4.0; }

// Air halus dari petak 3x3. x = kedalaman, y = topeng (garis pantai di 0.5), z = es 0..1, w = taksiran jarak ke pantai (px, + = di air)
vec4 water_at(vec2 p) {
	vec2 u = warp(p) / 16.0; ivec2 c = ivec2(floor(u)); vec2 f = fract(u);
	vec3 wx = spl(f.x), wy = spl(f.y), dx = dspl(f.x), dy = dspl(f.y);
	float d = 0.0, m = 0.0, ic = 0.0; vec2 g = vec2(0.0);
	for (int j = 0; j < 3; j++) for (int i = 0; i < 3; i++) {
		ivec2 q = clamp(c + ivec2(i - 1, j - 1), ivec2(0), ivec2(255));
		float v = mix(texelFetch(water_a, q, 0).r, texelFetch(water_b, q, 0).r, w_mix);
		float w = wx[i] * wy[j], k = clamp(v * 5.0, 0.0, 1.0);   // 0.10 m -> 0.5
		d += v * w; m += k * w;
		g += k * vec2(dx[i] * wy[j], wx[i] * dy[j]);
		ic += clamp(texelFetch(ice_map, q, 0).r * 0.8, 0.0, 1.0) * w;
	}
	return vec4(d, m, ic, (m - 0.5) / max(length(g), 0.12) * 16.0);
}

float shadow_px(vec2 p) { return texture(shadow_tex, (p + 0.5 - win_origin) / win_size).a; }
// Gaya 2,5D: tepi bayangan melebar jadi pita ber-dither, ditambah teduh tipis di sekeliling benda.
float shadow_at(vec2 p) {
	float a = shadow_px(p);
	if (!miring) return a;
	float s = a * 2.0, o = 0.0;
	for (int i = 0; i < 14; i++) {
		vec2 d = vec2(cos(float(i) * 2.39996), sin(float(i) * 2.39996)) * sqrt((float(i) + 0.5) / 14.0) * 2.6;
		s += shadow_px(p + d);
		o += shadow_px(p + d * 3.2);
	}
	s = max(clamp((s / 16.0 - 0.12) * 1.32, 0.0, 1.0), o / 14.0 * 0.55) * 5.0;
	return min((floor(s) + step(bayer(p), fract(s))) / 5.0, 1.0);
}

vec3 atlas_px(int k, vec2 p) {
	if (k == PATH) return texelFetch(paving, ivec2(mod(p, 256.0)), 0).rgb;
	vec2 q = mod(p, 64.0);
	return texelFetch(atlas, ivec2(k * 64 + int(q.x), int(q.y)), 0).rgb;
}

vec3 lava(vec2 p, float edge) {
	vec2 w = vec2(ns(p + vec2(t * 5.0, 0.0), 40.0), ns(p.yx - vec2(t * 4.0, 90.0), 40.0)) * 26.0;
	float a = ns(p + w + vec2(t * 2.5, t * 1.6), 22.0), b = ns(p * 1.0 - w * 0.6 + vec2(40.0, -t * 3.0), 9.0);
	float vein = 1.0 - abs(a - 0.5) * 3.4;             // urat panas di antara kerak
	float h = vein * 0.75 + b * 0.35 + 0.08 * sin(t * 1.3 + a * 9.0);
	h = min(h, 0.25 + edge * 5.0) + (bayer(p) - 0.5) * 0.10;
	if (h < 0.34) return vec3(0.17, 0.07, 0.10);
	if (h < 0.48) return vec3(0.40, 0.09, 0.09);
	if (h < 0.64) return vec3(0.76, 0.18, 0.07);
	if (h < 0.82) return vec3(0.96, 0.43, 0.08);
	if (h < 0.97) return vec3(1.0, 0.72, 0.18);
	return vec3(1.0, 0.95, 0.58);
}

// Warna tanah di p. shore = jarak ke pantai (px, negatif di darat).
vec3 ground_color(vec2 p, float shore) {
	ivec2 tc = ivec2(floor(p / 16.0));
	int here = gtile(tc);
	if (here == BRIDGE) {
		vec3 c = atlas_px(BRIDGE, p);
		vec2 l = p - vec2(tc) * 16.0;
		ivec2 dir[4] = ivec2[4](ivec2(-1, 0), ivec2(1, 0), ivec2(0, -1), ivec2(0, 1));
		float e[4] = float[4](l.x, 15.0 - l.x, l.y, 15.0 - l.y);
		for (int i = 0; i < 4; i++) if (e[i] < 3.0 && gtile(tc + dir[i]) != BRIDGE && texelFetch(water_b, tc + dir[i], 0).r > 0.1)
			c = e[i] < 1.0 ? c * 0.34 : (e[i] < 2.0 ? min(c * 1.25, vec3(1.0)) : c * 0.62);
		return c * mix(1.0, 0.78, wet);
	}
	// skor tiap jenis tanah = bobot spline + noise -> tepian membulat & bergerigi, tidak kotak
	vec2 u = warp(p) / 16.0; vec2 f = fract(u); vec3 wx = spl(f.x), wy = spl(f.y);
	float s[12]; for (int i = 0; i < 12; i++) s[i] = 0.0;
	for (int j = 0; j < 3; j++) for (int i = 0; i < 3; i++) {
		int k = gtile(ivec2(floor(u)) + ivec2(i - 1, j - 1));
		s[k == BRIDGE ? PATH : min(k, 11)] += wx[i] * wy[j];
	}
	int b = 0; float sb = -1.0, s2 = -1.0; int b2 = 0;
	for (int i = 0; i < 12; i++) if (s[i] > 0.0) {
		vec2 o = vec2(float(i) * 37.0, float(i) * 91.0);
		float v = s[i] + (ns(p + o, 11.0) - 0.5) * (i == PATH ? 0.42 : 0.62) + (ns(p + o.yx, 3.0) - 0.5) * 0.22;
		if (v > sb) { s2 = sb; b2 = b; sb = v; b = i; } else if (v > s2) { s2 = v; b2 = i; }
	}
	float edge = s2 < -0.5 ? 1.0 : sb - s2;
	if (b == LAVA) return lava(p, edge);
	// dua sampel berbeda offset memecah pengulangan 64 px (kecuali jalan yang bermotif)
	vec2 off = (b != PATH && ns(p + 300.0, 26.0) > 0.52) ? vec2(29.0, 43.0) : vec2(0.0);
	vec3 c = atlas_px(b, p + off);
	if (b == PATH) {
		vec2 em = p - emblem_at;
		if (miring) em = vec2(em.x - em.y, (em.x + em.y) * 0.75) * 0.7071;
		em += vec2(textureSize(emblem, 0)) * 0.5;
		vec4 ec = texelFetch(emblem, ivec2(clamp(em, vec2(0.0), vec2(textureSize(emblem, 0) - 1))), 0);
		if (ec.a > 0.5) c = ec.rgb * (dot(c, vec3(0.33)) < 0.50 ? 0.86 : 1.0);   // nat batu di bawahnya masih terbaca
	}
	// tepian: lapisan atas punya bibir terang/gelap, lapisan bawah kena bayangannya
	if (PRIO[b] < PRIO[b2]) { if (edge < 0.10) c *= vec3(0.62, 0.64, 0.74); else if (edge < 0.20) c *= vec3(0.82, 0.84, 0.90); }
	else if (edge < 0.07 && b2 != SEABED) c *= vec3(1.13, 1.13, 1.04);
	// ragam besar
	float big = ns(p + 77.0, 90.0) + (bayer(p) - 0.5) * 0.05;
	c *= big < 0.36 ? vec3(0.90, 0.93, 0.98) : (big > 0.64 ? vec3(1.07, 1.05, 0.97) : vec3(1.0));
	// lereng, cahaya kiri atas
	vec2 hu = (p + 0.5) / 4096.0; float e = 1.5 / 256.0;
	float sl = (textureLod(height_map, hu - vec2(e, e), 0.0).r - textureLod(height_map, hu + vec2(e, e), 0.0).r);
	sl = -sl / (1.2 + abs(sl)) + (bayer(p) - 0.5) * 0.08;
	c *= sl > 0.30 ? vec3(1.10, 1.09, 1.04) : (sl < -0.30 ? vec3(0.82, 0.84, 0.93) : vec3(1.0));
	if (b == SNOW) { c = min(c, vec3(0.90, 0.95, 1.0)); c.b = max(c.b, min(c.r + 0.07, 1.0)); }   // jangan sampai silau kekuningan
	if (b == BURNT) {   // bara tersisa
		float em = ns(p + vec2(0.0, 500.0), 5.0) + 0.12 * sin(t * 2.0 + hash(floor(p / 3.0)) * 30.0);
		if (em > 0.86) c = mix(c, vec3(0.95, 0.35, 0.08), 0.75);
	}
	// salju yang turun menumpuk berbercak
	if (snow > 0.0 && b != SNOW && b != SEABED) {
		float sn = ns(p + 900.0, 18.0) * 0.7 + ns(p, 5.0) * 0.3;
		float k = snow * 1.05 - sn;
		if (k > 0.0) c = k < 0.05 ? vec3(0.70, 0.78, 0.90) : atlas_px(SNOW, p);
	}
	// basah: hujan & jilatan ombak
	float w = (b == SNOW) ? 0.0 : wet;
	if (shore < 0.0 && shore > -7.0 && b != SNOW) w = max(w, 1.0 + (shore + 2.0 + 2.0 * sin(t * 0.9 + p.x * 0.02 + p.y * 0.03)) / 5.0);
	w = clamp(w, 0.0, 1.0);
	c = mix(c, c * vec3(0.66, 0.69, 0.78), floor(w * 4.0 + bayer(p) * 0.99) / 4.0);
	// genangan memantulkan langit
	if (wet > 0.35 && b != SNOW && b != BURNT) {
		float bias = (b == PATH || b == STONE) ? 0.05 : (b == SAND ? -0.09 : -0.03);
		float pd = ns(p + vec2(130.0, 710.0), 24.0) * 0.8 + ns(p, 7.0) * 0.2 + bias - (0.98 - wet * 0.26);
		if (pd > 0.0) {
			float cell = 14.0; vec2 q = floor(p / cell); float ph = fract(t * 1.6 + hash(q));
			vec2 cp = (q + 0.3 + 0.4 * vec2(hash(q + 7.0 + floor(t * 1.6 + hash(q))), hash(q + 3.0))) * cell;
			float r = length((p - cp) * vec2(1.0, 1.5));
			vec3 pc = mix(c * 0.8, sky, 0.38 + 0.12 * step(0.55, ns(p + t * 4.0, 30.0)));
			if (rain > 0.05 && hash(q + 11.0) < rain && abs(r - ph * 5.0) < 0.6) pc = mix(pc, vec3(0.9, 0.97, 1.0), 0.6 * (1.0 - ph));
			c = pd < 0.018 ? c * 0.72 : pc;
		}
	}
	c += vec3(0.55, 0.17, 0.02) * floor(s[LAVA] * 5.0 + bayer(p)) / 5.0 * (0.9 + 0.1 * sin(t * 3.0));
	return c;
}
