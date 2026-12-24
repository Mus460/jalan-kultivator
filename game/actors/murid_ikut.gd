extends "res://actors/pendamping.gd"
## Seorang murid yang ikut: gerak dan caranya bertarung meminjam pendamping cerita menurut akarnya, tenaganya menurut tahapnya sendiri.
const CARA := {"api": "laras", "es": "kirana", "tanah": "lian", "angin": "bayu", "petir": "bayu"}
const KITA := Color("4fc3b0")
var no := 0

func _ready() -> void:
	add_to_group("bayang")
	var m: Dictionary = Sekte.murid.satu(no)
	id = CARA[m.akar]
	_tex = Art.tex({"inti": "o_inti_", "tetua": "o_tetua_", "wakil": "o_tetua_"}.get(m.pangkat, "o_murid_") + m.jk + ("" if m.pangkat in ["inti", "tetua", "wakil"] else str(1 + no % 3)))
	var b := ShaderMaterial.new()
	b.shader = preload("res://actors/ramai.gdshader")
	material = b
	kain = KITA
	_muncul()

func _tenaga() -> float:
	var m: Dictionary = Sekte.murid.satu(no)
	return 0.12 * (1.0 + GS.dao.n("murid_daya")) * clampf((m.get("tahap", 0) + 6.0) / (GS.stage + 6.0), 0.3, 1.3)

func _bicara(_dt: float) -> void: pass

func _gerak(dt: float, jarak: float, terbang: bool) -> void:
	super(dt, jarak, terbang)
	for o: Node2D in get_parent().get_children() + get_tree().get_nodes_in_group("pendamping"):      # tidak berdiri bertumpuk
		var d := position - o.position
		if o == self or not o.visible or d.length() > 18.0: continue
		position = World.move(position, (d if d.length() > 0.5 else Vector2.from_angle(no * 2.4)).normalized() * 45.0 * dt, 4.0, terbang)
