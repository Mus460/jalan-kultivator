uniform float lentur = 0.0;       // 0 = kaku (bangunan, batu)
global uniform vec4 tiga_angin;   // arah xz, hembusan yang terus bertambah, kencang
vec3 goyang(vec3 v, mat4 m, float daun) {
	if (lentur <= 0.0) return v;
	vec2 o = m[3].xz; float y = max(v.y, 0.0), k = tiga_angin.w * lentur;
	float s = sin(tiga_angin.z * 0.9 + o.x * 0.35 + o.y * 0.27) * 0.6 + sin(tiga_angin.z * 1.7 + o.x) * 0.25 + 0.5;
	vec2 g = tiga_angin.xy * s * k * y * y * 0.012;
	if (daun > 0.0) g += vec2(sin(tiga_angin.z * 3.1 + v.x * 5.0 + v.y * 3.0 + o.x), cos(tiga_angin.z * 2.6 + v.z * 5.0 + o.y)) * daun * (0.4 + k) * 0.022;
	return v + (inverse(mat3(m)) * vec3(g.x, 0.0, g.y));
}
