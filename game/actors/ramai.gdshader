shader_type canvas_item;
render_mode unshaded;
// Kain seragam digambar abu-abu netral (r = g = b < 250/255); hanya itu yang diwarnai. Warnanya dititipkan lewat COLOR, jadi semua orang tetap satu batch.
varying flat vec4 kain;
void vertex() { kain = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.r == c.g && c.g == c.b && c.r < 0.98) c.rgb *= kain.rgb;
	COLOR = vec4(c.rgb, c.a * kain.a);
}
