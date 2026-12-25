extends Node2D
## Storm Wall di tepi timur Morning Dew dan dilihat dari kota langit. Satu bidang bershader yang hanya digambar bila tepinya masuk layar; tebalnya Sekte.rintis.badai().
const LEBAR := [110.0, 230.0]      # px saat hampir pulih dan saat utuh
const UJUNG := {"embun": ["dermaga_timur", 265.0, 225.0], "langit": ["tepi_timur", 185.0, 185.0]}      # tempat berdiri orang yang memandangnya, dan jarak inti badai dari sana di gaya klasik dan miring (di sana timur jatuh ke pojok layar)
var _ujung := 0.0
var _mat := ShaderMaterial.new()
var _tebal := -1.0
var _nanti := 3.0
var _kilat := 0.0

func _ready() -> void:
	if not World.peta in ["embun", "langit"]:
		queue_free()
		return
	z_index = 45      # di atas hujan, di bawah cahaya malam
	_mat.shader = preload("res://render/badai.gdshader")
	_mat.set_shader_parameter("noise", get_node("../WeatherView")._mat.get_shader_parameter("noise"))
	_ujung = World.tempat[UJUNG[World.peta][0]].x + UJUNG[World.peta][2 if World.miring else 1]
	_mat.set_shader_parameter("ujung", _ujung)
	if World.peta == "langit": _mat.set_shader_parameter("api_y", World.tempat.get("tepi_timur", World.spawn).y)
	material = _mat
	Bus.quest_changed.connect(_ukur)
	_ukur()

func _ukur() -> void:
	var b: float = Sekte.rintis.badai()
	if b == _tebal: return
	_tebal = b
	visible = b > 0.0
	_mat.set_shader_parameter("tebal", b)
	_mat.set_shader_parameter("lebar", _lebar())
	queue_redraw()
func _lebar() -> float: return lerpf(LEBAR[0], LEBAR[1], _tebal)

func _draw() -> void:
	var x := _ujung - _lebar() * 1.3      # di kiri ini awannya selalu habis
	draw_rect(Rect2(x, -64, World.N * World.T + 64 - x, World.N * World.T + 128), Color.WHITE)

func _process(dt: float) -> void:
	if not visible: return
	if _kilat > 0.0:
		_kilat = maxf(0.0, _kilat - dt * 3.5)
		_mat.set_shader_parameter("kilat", _kilat * (0.4 if fmod(_kilat, 0.3) < 0.1 else 1.0))      # berkedip dua kali
	_nanti -= dt
	if _nanti > 0.0: return
	_nanti = randf_range(4.0, 9.0) / maxf(0.25, _tebal)
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if pl == null or _ujung - pl.position.x > 1100.0: return
	var p := Vector2(_ujung - _lebar() * 0.5, pl.position.y + randf_range(-220.0, 220.0))
	_kilat = 1.0
	_mat.set_shader_parameter("kilat_y", p.y)
	get_tree().call_group("lighting", "add_light", p, 200.0, Color(0.7, 0.72, 1.0), 0.8, 0.3)
	Sfx.play("thunder_far", p, -10.0)
