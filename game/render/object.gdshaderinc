// Data per benda dititipkan lewat warna gambar (tetap satu batch): r = goyang px/8, g = jenis/16, b = parameter/255, a = alfa.
// Titik kaki benda = (0,0) lokal, jadi -VERTEX.y = tinggi dari tanah.
const int RIGID=0; const int LEAF=1; const int GRASS=2; const int GLINT=3; const int CRYSTAL=4; const int FLOAT=6; const int LAMP=7;
uniform float t;
uniform vec2 wind = vec2(12.0, 0.0);
uniform float hembus;       // jumlah kuat angin x waktu. Jangan pakai t * wind: angin berubah sedikit, gerak meloncat makin jauh seiring lama bermain
uniform vec4 push[20];      // xy dunia, z jari-jari, w kekuatan px
uniform int n_push;

vec2 sway(vec2 base, float up, float amp, int kind) {
	if (amp <= 0.0) return vec2(0.0);
	float gust = 0.65 + 0.45 * sin(base.x * 0.017 + base.y * 0.011 - t * 1.7) + 0.15 * sin(t * 5.3 + base.x * 0.05);
	float ws = length(wind);
	float ph = base.x * 0.71 + base.y * 1.37;
	float lean = clamp(wind.x * gust / 30.0, -1.6, 1.6);
	float osc = sin(t * 1.6 + hembus * 0.03 + ph) * clamp(0.22 + ws / 70.0, 0.0, 1.0);
	vec2 o = vec2((lean + osc) * amp, 0.0);
	for (int i = 0; i < n_push; i++) {
		vec2 d = base - push[i].xy; float l = length(d);
		if (l < push[i].z) {
			float k = 1.0 - l / push[i].z;
			vec2 dir = l > 0.5 ? d / l : vec2(1.0, 0.0);
			o += dir * vec2(1.0, 0.5) * k * push[i].w * (kind == GRASS ? 1.0 : 0.25);
		}
	}
	return o * step(0.5, up);
}
