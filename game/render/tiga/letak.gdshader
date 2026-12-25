shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Pas kedua beresolusi rendah: seberapa depan benda ini berdiri (x + z petak). Dibaca penutup.gdshader.
#include "umum.gdshaderinc"
#include "goyang.gdshaderinc"
uniform sampler2DArray warna_d : filter_linear, repeat_disable;
uniform float s0;
uniform bool titik = false;       // pohon: satu nilai dari kakinya; bangunan: tiap bagian sendiri
varying float s;
void vertex() {
	VERTEX = goyang(VERTEX, MODEL_MATRIX, 0.0);
	vec3 w = titik ? MODEL_MATRIX[3].xyz : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	s = w.x + w.z - 2.0 * GESER * MODEL_MATRIX[3].y;
}
void fragment() {
	if (UV2.x > 19.0 && texture(warna_d, vec3(UV, floor(UV2.x + 0.5) - 20.0)).a < 0.42) discard;
	ALBEDO = vec3(clamp((s - s0) / 128.0 + 0.5, 0.02, 1.0));
}
