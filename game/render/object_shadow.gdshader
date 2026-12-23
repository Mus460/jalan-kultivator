shader_type canvas_item;
render_mode unshaded;
// Siluet direbahkan menjauhi matahari. Alfa 1 semua, jadi bayangan tumpang tindih tidak makin gelap.
#include "object.gdshaderinc"
uniform vec2 sun = vec2(0.5, 0.35);
void vertex() {
	int k = int(COLOR.g * 16.0 + 0.5);
	vec2 s = sway(MODEL_MATRIX[3].xy, -VERTEX.y, COLOR.r * 8.0, k);
	VERTEX = vec2(VERTEX.x + s.x - VERTEX.y * sun.x, VERTEX.y * -sun.y - 2.0);
}
void fragment() {
	if (texture(TEXTURE, UV).a < 0.5) discard;
	COLOR = vec4(0.0, 0.0, 0.0, 1.0);
}
