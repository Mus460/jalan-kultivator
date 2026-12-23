shader_type canvas_item;
render_mode unshaded;
// Bayangan sosok: kilat kena (mode 0), jejak dash (1), kematian terkikis (2). COLOR = (kemajuan, palet / 32, mode / 4, benih)
#include "res://render/light_dither.gdshaderinc"
#include "res://render/vfx/derau.gdshaderinc"
uniform sampler2D ramp : filter_nearest, repeat_disable;
varying vec2 w;
varying flat vec4 C;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; C = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) discard;
	vec2 p = floor(w);
	float u = C.r, l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	int pal = int(C.g * 32.0 + 0.5), m = int(C.b * 4.0 + 0.5);
	float n = vn(p / 3.2 + C.a * 60.0) * 0.6 + bayer4(p) * 0.4;
	if (m == 0) {
		if (u > 0.5 && bayer4(p) < u * 1.4 - 0.7) discard;
		c.rgb = texelFetch(ramp, ivec2(u < 0.5 ? 5 : 4, pal), 0).rgb;
	} else if (m == 1) {
		if (n < u * 1.15 + 0.12) discard;
		c.rgb = texelFetch(ramp, ivec2(clamp(int(4.4 - u * 3.0 + l * 1.4 - 0.4), 0, 5), pal), 0).rgb;
	} else {
		float e = n - u * 1.12 + 0.06;
		if (e < 0.0) discard;
		if (e < 0.16) c.rgb = texelFetch(ramp, ivec2(e < 0.07 ? 5 : 3, pal), 0).rgb;
		else if (u < 0.12) c.rgb = texelFetch(ramp, ivec2(5, pal), 0).rgb;
		else c.rgb = mix(c.rgb, texelFetch(ramp, ivec2(clamp(int(l * 6.0), 0, 4), pal), 0).rgb, 0.45);
	}
	COLOR = vec4(c.rgb, 1.0);
}
