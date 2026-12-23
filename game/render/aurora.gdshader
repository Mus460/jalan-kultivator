shader_type canvas_item;
render_mode blend_add, unshaded;
uniform sampler2D es : filter_nearest;
uniform float kuat = 0.0;
varying vec2 w;

void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

// Satu tirai: garis meliuk, terang di bawah, memudar ke atas, berjalur tegak.
float tirai(vec2 p, float n) {
	float t = TIME * 0.11;
	float y0 = sin(p.x * 0.0075 + t * 1.7 + n * 2.1) * 26.0 + sin(p.x * 0.019 - t * 2.3 + n) * 9.0;
	float d = y0 - p.y;
	float jalur = 0.62 + 0.38 * sin(p.x * 0.11 + sin(p.x * 0.031 + t * 3.0) * 4.0 + n);
	return smoothstep(-7.0, 2.0, d) * exp(-max(d, 0.0) / 48.0) * jalur;
}

void fragment() {
	vec2 p = floor(w);
	vec2 q = vec2(p.x, mod(p.y + 60.0, 190.0) - 60.0);
	float n = floor((p.y + 60.0) / 190.0);
	float a = tirai(vec2(q.x, q.y - 40.0), n);
	float b = tirai(vec2(q.x * 1.2 + 300.0, q.y - 92.0), n + 4.0);
	float di_es = step(0.01, texture(es, p / 4096.0).r);
	float bayer = mod(p.x + 2.0 * mod(p.y, 2.0), 4.0) / 4.0 - 0.375;
	a = floor(a * 6.0 + 0.5 + bayer) / 6.0;
	b = floor(b * 6.0 + 0.5 + bayer) / 6.0;
	vec3 c = mix(vec3(0.16, 0.95, 0.62), vec3(0.25, 0.65, 1.0), smoothstep(10.0, -40.0, q.y - 40.0)) * a + mix(vec3(0.75, 0.35, 0.95), vec3(0.2, 0.8, 0.8), a) * b * 0.7;
	COLOR = vec4(c * kuat * mix(0.2, 0.8, di_es), 1.0);
}
