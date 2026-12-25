shader_type canvas_item;
render_mode unshaded;
// Benda 3D yang berdiri di depan tokoh dilukis ulang di atasnya, sedikit tembus supaya tokohnya tetap ketahuan.
uniform sampler2D letak : repeat_disable, filter_nearest;
uniform sampler2D dunia : repeat_disable, filter_linear;
uniform float s0;
varying flat float batas;
void vertex() { batas = dot(MODEL_MATRIX[3].xy, vec2(1.0)) / 16.0 - COLOR.r * 16.0; }
void fragment() {
	float v = texture(letak, SCREEN_UV).r;
	if (v < 0.01 || (v - 0.5) * 128.0 + s0 < batas) discard;
	COLOR = vec4(texture(dunia, SCREEN_UV).rgb, 0.76);
}
