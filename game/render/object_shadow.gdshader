shader_type canvas_item;
render_mode unshaded;
// Siluet direbahkan menjauhi matahari; di gaya 2,5D malam hari menjauhi lampu terdekat. Alfa siang 1 semua, jadi bayangan tumpang tindih tidak makin gelap.
#include "object.gdshaderinc"
uniform vec2 sun = vec2(0.5, 0.35);
uniform float malam;      // tetap 0 di gaya klasik
uniform vec4 lampu_p[64];
uniform int n_lp = 0;
varying flat float kuat;
void vertex() {
	int k = int(COLOR.g * 16.0 + 0.5);
	vec2 s = sway(MODEL_MATRIX[3].xy, -VERTEX.y, COLOR.r * 8.0, k);
	vec2 sn = sun;
	kuat = 1.0;
	if (malam > 0.0) {
		vec2 arah = normalize(sun) * 0.015;      // bulan: penentu arah selama tidak ada lampu, supaya bayangan berputar dan tidak melompat
		float dekat = 0.0;
		for (int i = 0; i < n_lp; i++) {
			vec2 d = mat2(vec2(1.0, 0.5), vec2(-1.0, 0.5)) * (MODEL_MATRIX[3].xy - lampu_p[i].xy) - vec2(0.0, 14.0);
			float j = length(d);
			float a = max(1.0 - j / (lampu_p[i].z * 1.25), 0.0) * lampu_p[i].w * smoothstep(16.0, 26.0, j);      // lampu yang dibawanya sendiri tidak ikut
			arah += d / max(j, 0.01) * a * a;
			dekat = max(dekat, a);
		}
		sn = mix(sun, normalize(arah + 0.0001) * vec2(0.95, 0.62), malam);
		if (abs(sn.y) < 0.16) sn.y = sn.y < 0.0 ? -0.16 : 0.16;
		kuat = mix(1.0, clamp(0.25 + dekat * 1.9, 0.0, 1.0), malam);
	}
	VERTEX = vec2(VERTEX.x + s.x - VERTEX.y * sn.x, VERTEX.y * -sn.y - 2.0);
}
void fragment() {
	if (texture(TEXTURE, UV).a < 0.5) discard;
	COLOR = vec4(0.0, 0.0, 0.0, kuat);
}
