extends Node2D
## Warga sekte: animasi diam, menoleh ke pemain, tanda quest di atas kepala.
const D := preload("res://logic/data.gd")

class Npc extends Node2D:
	var bayang := []
	var id := ""
	var tex: Texture2D
	var flip := false
	var mark := ""       # "" | "tuju" (tujuan quest) | "siap" (bisa dilaporkan)
	var near := false
	var kisah: Array      # SIDE yang ditawarkan atau dilaporkan kepadanya
	var ph := randf() * 10.0
	func _draw() -> void:
		var t := Time.get_ticks_msec() * 0.001 + ph
		if not World.miring: draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(-11, -4, 22, 9), false, Color(1, 1, 1, 0.85))
		var uk := Vector2(16, 24) if tex.get_height() == 72 else Vector2(24, 32)      # lembar o_*: anak lebih kecil
		var f := 1 if tex.get_height() < 72 and fposmod(t, 1.8) > 0.9 else 0      # bingkai kedua lembar o_* itu langkah kaki
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
		bayang = [tex, Rect2(Vector2(f * uk.x, 0), uk), flip, 0.0]
		draw_texture_rect_region(tex, Rect2(Vector2(-uk.x * 0.5, -uk.y), uk), Rect2(Vector2(f * uk.x, 0), uk))
		draw_set_transform(Vector2.ZERO)
		if mark == "" or near: return         # saat dekat, petunjuk HUD menempati ruang yang sama
		var y := roundf(-44.0 + sin(t * 3.0) * 1.5)
		var c: Color = {"siap": Color("ffd84a"), "tuju": Color("bfe6ff"), "kisah": Color("ff9fc4")}[mark]
		draw_rect(Rect2(-3, y - 1, 5, 11), Color("2a1c28"))
		draw_rect(Rect2(-2, y, 3, 5), c)
		draw_rect(Rect2(-2, y + 7, 3, 2), c)

var _list: Array[Npc] = []
var _t := 0.0

func _ready() -> void:
	y_sort_enabled = true
	_isi()
	Bus.warga_berubah.connect(_isi)
	Bus.quest_changed.connect(func() -> void: _t = 0.0)

func _isi() -> void:
	for a in _list: a.queue_free()
	_list.clear()
	_t = 0.0
	for n in World.npcs:
		if n.get("ikut", false): continue      # digambar actors/pendamping.gd
		var a := Npc.new()
		a.add_to_group("bayang")
		a.id = n.id
		a.transform = World.tegak(n.pos)
		a.tex = Art.tex(D.NPCS.get(n.id, {}).get("art", "npc_" + str(n.id)), Vector2i(48, 32))
		a.kisah = D.SIDE.keys().filter(func(id: String) -> bool: return D.SIDE[id].dari == a.id or D.SIDE[id].npc == a.id)
		add_child(a)
		_list.append(a)

func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = 0.1
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if pl == null: return
	var q: Dictionary = D.QUESTS[GS.quest] if GS.quest < D.QUESTS.size() else {}
	for a in _list:
		var dx := pl.position.x - a.position.x
		var d := pl.position.distance_to(a.position)
		a.near = d < 34.0
		if d < 90.0 and absf(dx) > 4.0: a.flip = dx < 0.0
		a.mark = ""
		for id: String in a.kisah:
			var st := GS.sampingan_status(id)
			if st == "tawar" and D.SIDE[id].dari == a.id and a.mark == "": a.mark = "kisah"
			elif st == "siap" and D.SIDE[id].npc == a.id: a.mark = "siap"
		if q.get("npc", "") == a.id and q.lapor == World.peta:
			if GS.quest_ready(): a.mark = "siap"
			elif q.type in ["sword", "learn", "talk"]: a.mark = "tuju"
		a.queue_redraw()
