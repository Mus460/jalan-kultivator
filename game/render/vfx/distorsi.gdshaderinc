// Disisipkan ke light_screen.gdshader, yang sudah menyalin layar: gelombang kejut dan udara panas tanpa salinan layar tambahan.
uniform vec4 vfx_gel[8];        // titik dunia, jari-jari sekarang, kekuatan px (negatif = gelembung panas menetap)
uniform int vfx_n = 0;
vec2 vfx_geser(vec2 p) {
	vec2 g = vec2(0.0);
	for (int i = 0; i < vfx_n; i++) {
		vec2 d = p - vfx_gel[i].xy;
		d.y *= 1.6;
		float r = length(d), k = vfx_gel[i].w;
		if (k > 0.0) {
			float b = 1.0 - abs(r - vfx_gel[i].z) / 9.0;
			if (b > 0.0) g -= d / max(r, 1.0) * b * k;
		} else if (r < vfx_gel[i].z) g.x += sin(p.y * 0.55 + TIME * 7.0) * sin(p.y * 0.21 - TIME * 4.0) * -k * (1.0 - r / vfx_gel[i].z) * 1.6;
	}
	return floor(g + 0.5);      // selalu piksel utuh
}
