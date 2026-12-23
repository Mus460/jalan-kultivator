extends Node2D
## Tirai aurora malam di atas Puncak Sembilan Salju, paling terang di permukaan es. Dipasang gen_puncak.gd lewat Bus.game_started.
var _mat := ShaderMaterial.new()

static func pasang() -> void:
	var cahaya := (Engine.get_main_loop() as SceneTree).get_first_node_in_group("lighting") as Node2D
	if not cahaya or World.peta != "puncak": return
	for b in World.buildings:      # [geser, jari-jari, warna, energi] cahaya bangunan peta ini
		var es := Color(0.45, 0.8, 1.0)
		var api := Color(1.0, 0.62, 0.3)
		for c: Array in {"b_istana": [[Vector2(0, -32), 90.0, es, 0.8], [Vector2(-52, -34), 60.0, es, 0.6], [Vector2(52, -34), 60.0, es, 0.6], [Vector2(0, -92), 70.0, es, 0.6]], "b_tenda_kulit": [[Vector2(0, -12), 50.0, api, 0.6]],
				"b_unggun": [[Vector2(0, -12), 96.0, api, 0.7]], "b_peti_es": [[Vector2(0, -34), 84.0, es, 0.9]], "b_takhta": [[Vector2(0, -50), 110.0, es, 0.8]]}.get(b.art, []):
			cahaya._statics.append([b.pos + c[0], c[1], c[2], c[3], 3, randf() * TAU])      # 3 = jendela
	var a: Node2D = (load("res://render/aurora.gd") as GDScript).new()
	a.z_index = 105
	cahaya.get_parent().add_child(a)

func _ready() -> void:
	_mat.shader = preload("res://render/aurora.gdshader")
	_mat.set_shader_parameter("es", get_node("../WaterView")._ice)
	material = _mat

func _process(_dt: float) -> void:
	var gelap := 1.0 - smoothstep(0.17, 0.24, World.tod) * (1.0 - smoothstep(0.78, 0.86, World.tod))
	_mat.set_shader_parameter("kuat", gelap * (1.0 - 0.75 * World.cloud))
	visible = gelap > 0.01
	position = (get_viewport().canvas_transform.affine_inverse().origin).floor()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2(-2, -2), get_viewport_rect().size + Vector2(4, 4)), Color.WHITE)
