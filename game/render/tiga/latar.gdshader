shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D dunia : repeat_disable, filter_linear;
void fragment() { COLOR = vec4(texture(dunia, SCREEN_UV).rgb, 1.0); }
