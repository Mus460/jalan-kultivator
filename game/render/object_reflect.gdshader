shader_type canvas_item;
render_mode unshaded;
#include "object.gdshaderinc"
void vertex() {
	int k = int(COLOR.g * 16.0 + 0.5);
	VERTEX += sway(MODEL_MATRIX[3].xy, -VERTEX.y, COLOR.r * 8.0, k);
	VERTEX.y = -VERTEX.y;
}
void fragment() { COLOR = vec4(texture(TEXTURE, UV).rgb, step(0.5, texture(TEXTURE, UV).a)); }
