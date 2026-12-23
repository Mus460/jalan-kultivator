shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Persamaan gelombang 2D. r = tinggi, g = tinggi langkah sebelumnya. 1 texel = 1 px dunia.
uniform sampler2D prev : filter_linear, repeat_disable;
uniform sampler2D water_b : filter_nearest, repeat_disable;
uniform sampler2D ice_map : filter_nearest, repeat_disable;
uniform sampler2D flow_x : filter_linear, repeat_disable;
uniform sampler2D flow_y : filter_linear, repeat_disable;
uniform vec2 origin;        // sudut kiri atas jendela ini
uniform vec2 prev_origin;
uniform vec2 size;
uniform float seed;
uniform float rain;
uniform int n_drops;
uniform vec4 drops[24];     // xy dunia, z jari-jari, w kekuatan
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
bool is_wet(vec2 p) { ivec2 c = ivec2(floor(p / 16.0)); return texelFetch(water_b, c, 0).r > 0.05 && texelFetch(ice_map, c, 0).r <= 0.0; }
vec2 at(vec2 p) {
	vec2 uv = (p - prev_origin) / size;
	return (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) ? vec2(0.0) : texture(prev, uv).rg;
}
void fragment() {
	vec2 w = floor(UV * size) + 0.5 + origin;
	float r = 0.0, g = 0.0;
	if (is_wet(w)) {
		vec2 fu = w / 4096.0;
		vec2 fl = vec2(texture(flow_x, fu).r, texture(flow_y, fu).r) / 60.0;
		vec2 b = dot(fl, fl) > 0.01 ? w - fl : w;   // riak ikut hanyut
		vec2 c = at(b);
		float s = 0.0;
		vec2 dir[4] = vec2[4](vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0));
		for (int i = 0; i < 4; i++) s += is_wet(w + dir[i]) ? at(b + dir[i]).r : c.r;   // tepi memantulkan
		r = (2.0 * c.r - c.g + 0.30 * (s - 4.0 * c.r)) * 0.978;
		g = c.r * 0.985;
		for (int i = 0; i < n_drops; i++) {
			float d = length((w - drops[i].xy) * vec2(1.0, 1.35)) / drops[i].z;
			if (d < 1.0) r -= drops[i].w * (1.0 - d * d) * (1.0 - d * d);
		}
		if (rain > 0.02) {
			vec2 q = floor(w / 26.0);
			if (hash(q + seed) < rain * 0.022) {
				vec2 cp = (q + 0.15 + 0.7 * vec2(hash(q + seed + 5.0), hash(q + seed + 9.0))) * 26.0;
				float d = length(w - cp) / 2.2;
				if (d < 1.0) r -= 0.9 * (1.0 - d * d);
			}
		}
		r = clamp(r, -4.0, 4.0); g = clamp(g, -4.0, 4.0);
	}
	COLOR = vec4(r, g, 0.0, 1.0);
}
