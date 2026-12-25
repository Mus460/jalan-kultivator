shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Semua bangunan, batang, dan batu: lapis tekstur di UV2.x, UV2.y > 0 lumut, < 0 menyala.
#include "umum.gdshaderinc"
#include "goyang.gdshaderinc"
uniform sampler2DArray warna_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray normal_b : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	VERTEX = goyang(VERTEX, MODEL_MATRIX, 0.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float l = floor(UV2.x + 0.5);
	bool air = l > 11.5;      // 12: air kolam, tanpa tekstur
	if (air) l = 0.0;
	vec4 a = texture(warna_b, vec3(UV, l)), n = texture(normal_b, vec3(UV, l));
	vec3 c = COLOR.rgb * a.rgb * 1.35;
	vec2 q = n.xy * 2.0 - 1.0;
	float kasar = n.z, logam = l == 8.0 ? 0.85 : 0.0;
	float lumut = max(UV2.y, 0.0);
	if (lumut > 0.0) {
		float r = ns(wp.xz * 3.0 + wp.y * 2.0) * 0.6 + ns(wp.xz * 9.0 - wp.y * 7.0) * 0.4;
		float k = smoothstep(0.50, 0.66, r + lumut * 0.22 + wn.y * 0.14 - 0.12);
		c = mix(c, vec3(0.055, 0.085, 0.022) * (0.6 + r), k); kasar = mix(kasar, 0.95, k);
	}
	c *= mix(1.0, 0.7, tiga_cuaca.x * 0.8); kasar = mix(kasar, 0.28, tiga_cuaca.x * 0.65);
	float s = smoothstep(0.45, 0.75, wn.y + (ns(wp.xz * 5.0) - 0.5) * 0.35) * smoothstep(0.05, 0.6, tiga_cuaca.y);
	c = mix(c, vec3(0.86, 0.90, 0.96), s); kasar = mix(kasar, 0.6, s); q *= 1.0 - s * 0.8; logam *= 1.0 - s;
	if (air) {
		float t = tiga_cuaca.w;
		q = (vec2(ns(wp.xz * 3.0 + vec2(t * 0.3, t * 0.2)), ns(wp.xz * 4.0 - vec2(t * 0.25, -t * 0.3))) - 0.5) * 0.3;
		c = COLOR.rgb * vec3(0.30, 0.42, 0.45); kasar = 0.05;
	}
	ALBEDO = c; ROUGHNESS = clamp(kasar, 0.05, 1.0); METALLIC = logam; AO = n.w; AO_LIGHT_AFFECT = 0.4; SPECULAR = 0.4;
	NORMAL = normalize(NORMAL + TANGENT * q.x - BINORMAL * q.y);
	if (UV2.y < -0.01) EMISSION = COLOR.rgb * -UV2.y * mix(0.25, 2.6, tiga_cuaca.z);
}
