shader_type canvas_item;
uniform vec2 center = vec2(0.5);
uniform float span = 0.28;
uniform bool circle = true;
uniform mat2 putar = mat2(1.0);      // layar -> dunia: peta mini searah dengan pandangan
void fragment() {
	vec2 d = UV - 0.5;
	vec2 uv = center + putar * d * span;
	vec4 c = texture(TEXTURE, clamp(uv, 0.0, 1.0));
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) c = vec4(0.07, 0.17, 0.24, 1.0);
	float r = length(d) * 2.0;
	if (circle) {
		c.rgb *= mix(1.0, 0.55, smoothstep(0.7, 1.0, r));
		c.a = 1.0 - smoothstep(0.985, 1.0, r);
	}
	COLOR = c;
}
