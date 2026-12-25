shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, depth_prepass_alpha;
#include "umum.gdshaderinc"
#include "goyang.gdshaderinc"
uniform sampler2DArray warna_d : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 wn;
varying float rona;
void vertex() {
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	VERTEX = goyang(VERTEX, MODEL_MATRIX, 1.0);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	rona = hash1(MODEL_MATRIX[3].xz);
}
void fragment() {
	vec4 a = texture(warna_d, vec3(UV, floor(UV2.x + 0.5) - 20.0));
	ALPHA = a.a; ALPHA_SCISSOR_THRESHOLD = 0.42;
	vec3 c = COLOR.rgb * a.rgb * 1.5;
	c *= mix(vec3(0.82, 0.92, 0.95), vec3(1.22, 1.08, 0.80), rona);
	float s = max(max(UV2.y, 0.0), smoothstep(0.05, 0.6, tiga_cuaca.y)) * smoothstep(0.15, 0.7, wn.y);
	ALBEDO = mix(c, vec3(0.84, 0.89, 0.96), s); ROUGHNESS = mix(0.72, 0.4, tiga_cuaca.x); SPECULAR = 0.18;
	BACKLIGHT = c * 0.55;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
