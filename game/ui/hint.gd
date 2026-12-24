extends Control
## Petunjuk untuk pemain baru: satu baris tombol di atas jurus, muncul saat dibutuhkan dan hilang begitu dilakukan,
## ditambah tanda emas di dunia menuju tujuan misi. Berhenti sesudah misi LAST; babak dua hanya punya lima petunjuk, sekali seumur simpanan.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const LAST := 5
const NEAR := 150.0          # px dunia: musuh cukup dekat untuk mengajari bertarung
const ACTIONS := {"serang": ["attack"], "jurus": ["skill1", "skill2", "skill3", "skill4", "skill5"], "hindar": ["dash"], "sembuh": ["heal"]}

var hud: Control
var box: PanelContainer
var cur := ""
var done := {}
var _row: HBoxContainer
var _shown := ""
var _walked := 0.0
var _last := Vector2.INF
var _herb: Variant = null
var _herb_t := 0.0
var _fresh := 0.0            # detik tanda dunia tetap tampil sesudah misi berganti
var _tick := 0.0
var _dermaga_t := 0.0        # lama petunjuk Cloud Dock sudah tampil

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	draw.connect(_draw_mark)
	box = PanelContainer.new()
	box.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", K.box(Color(K.INK, 0.9), K.GOLD, 2, Vector2(14, 8)))
	add_child(box)
	box.set_anchors_preset(PRESET_CENTER_BOTTOM)
	box.grow_horizontal = GROW_DIRECTION_BOTH
	box.grow_vertical = GROW_DIRECTION_BEGIN
	box.offset_top = -144; box.offset_bottom = -144
	_row = K.hbox(8)
	box.add_child(_row)
	box.hide()
	Bus.game_started.connect(func(): done.clear(); _walked = 0.0; _last = Vector2.INF; _herb = null)
	Bus.quest_changed.connect(func(): _fresh = 6.0)

func _input(e: InputEvent) -> void:
	if e.is_echo() or not e.is_pressed() or not hud.visible or hud.ui.kind != "": return
	for id in ACTIONS:
		for a in ACTIONS[id]: if e.is_action(a): done[id] = true
	if e.is_action("agung1") and GS.agung_terbuka("aura"): GS.bendera["kenalan_agung"] = true

func _process(dt: float) -> void:
	var pl: Node2D = hud.player()
	if pl == null or not hud.visible: return
	_fresh = maxf(0.0, _fresh - dt)
	if _last != Vector2.INF and pl.position.distance_to(_last) < 20.0: _walked += pl.position.distance_to(_last)
	_last = pl.position
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.15
		_show(_pick(pl), pl)
	queue_redraw()

## Yang mendesak lebih dulu: luka, musuh, lalu langkah misi.
func _pick(pl: Node2D) -> String:
	if hud.ui.cfg.petunjuk and GS.quest > LAST: return _babak_dua()
	if not hud.ui.cfg.petunjuk or GS.quest > LAST or GS.hp <= 0.0 or hud.ui.kind != "" or GS.tribulation: return ""
	if GS.hp < GS.max_hp() * 0.5 and GS.item_count("p_heal") > 0 and not done.has("sembuh"): return "sembuh"
	for e in get_tree().get_nodes_in_group("enemies"):
		if float(e.get("hp")) > 0.0 and e.position.distance_to(pl.position) < NEAR:
			for id in ["serang", "jurus", "hindar"]: if not done.has(id): return id
			break
	if _walked < 64.0 and GS.stage == 0: return "jalan"
	if GS.stage == 0 and GS.can_breakthrough().ok: return "terobos"
	if GS.quest == 1 and GS.stage == 0: return "diam" if pl.get("meditating") else "duduk"
	if GS.quest == 1 and pl.get("meditating"): return "berdiri"
	if GS.quest == 2 and GS.item_count("herb") == 0: return "petik"
	return ""

func _babak_dua() -> String:
	if not Sekte.aktif() or not D.Wil.ada(World.peta) or hud.ui.kind != "" or hud.bertarung(): return ""
	var belum := func(k: String) -> bool: return not GS.bendera.has("kenalan_" + k)
	if belum.call("peta_benua"): return "benua"
	if Sekte.berdiri and belum.call("sekte"): return "sekte"
	if belum.call("dermaga") and Sekte.bangunan.lv("aula") >= 2 and Sekte.bangunan.lv("dermaga") == 0:
		_dermaga_t += 0.15
		if _dermaga_t > 25.0: GS.bendera["kenalan_dermaga"] = true
		return "dermaga"
	if D.Wil.kota(World.peta) and belum.call("pasar"): return "pasar"
	return "agung" if belum.call("agung") and GS.agung_terbuka("aura") else ""

func _show(id: String, pl: Node2D) -> void:
	var keys := []
	var text := ""
	match id:
		"jalan": keys = ["up", "left", "down", "right"].map(Bus.tombol); text = "Berjalan. Ikuti tanda emas" if GS.quest == 0 else "Berjalan"
		"serang": keys = ["Klik kiri", Bus.tombol("attack")]; text = "Menebas ke arah kursor"
		"jurus": keys = [Bus.tombol("skill%d" % (hud.SKILL_ORDER.find(GS.root_element) + 1))]; text = "%s ke arah kursor" % GS.skill_name(GS.root_element)
		"hindar": keys = [Bus.tombol("dash")]; text = "Menghindar, kebal sesaat"
		"sembuh": keys = [Bus.tombol("heal")]; text = "Telan Healing Pill"
		"duduk": keys = [Bus.tombol("meditate")]; text = "Duduk bermeditasi di tanah kering. Dekat kristal biru jauh lebih cepat"
		"diam": text = "Tetap duduk sampai Cultivation penuh, sekitar %d detik" % hud.full_in(pl)
		"berdiri": keys = [Bus.tombol("meditate")]; text = "Berdiri, lalu temui Elder Ruan"
		"terobos": keys = [Bus.tombol("breakthrough")]; text = "Cultivation penuh. Terobos ke lapis berikutnya"
		"petik": keys = [Bus.tombol("interact")]; text = "Petik Spirit Dew Grass di padang sekitar sekte"
		"benua": keys = [Bus.tombol("map")]; text = "Lihat peta benua. Jalan terus sampai tepi untuk masuk ke daerah sebelah"
		"sekte": keys = [Bus.tombol("sekte")]; text = "Buka halaman sektemu"
		"dermaga": keys = [Bus.tombol("sekte")]; text = "Cloud Dock sudah bisa dibangun. Nanti Cloud Boat bisa dipanggil dari mana saja lewat peta (%s)" % Bus.tombol("map")
		"pasar": keys = [Bus.tombol("interact")]; text = "Bicara dengan pedagang kota untuk jual beli atau menggelar lapak"
		"agung": keys = [Bus.tombol("agung1")]; text = "Aura Pressure, jurus agung pertamamu"
	cur = id
	var sig := "%s%s" % [keys, text]
	if sig == _shown: return
	_shown = sig
	for c in _row.get_children(): _row.remove_child(c); c.queue_free()
	for k in keys:
		var cap := PanelContainer.new()
		cap.mouse_filter = MOUSE_FILTER_IGNORE
		cap.add_theme_stylebox_override("panel", K.box(K.PAPER, K.LINE, 0, Vector2(9, 0)))
		cap.add_child(K.label(k, 22, K.INK))
		_row.add_child(cap)
	_row.add_child(K.label(text, 24))
	var was := box.visible
	box.visible = id != ""
	box.offset_left = 0; box.offset_right = 0; box.offset_top = -144; box.offset_bottom = -144   # menyusut lagi ke tengah
	if box.visible != was: hud.place_toasts()

# ---------- tanda tujuan di dunia ----------
func _goal(pl: Node2D) -> Variant:
	if GS.quest != 2 or GS.quest_ready(): return hud.minimap.target
	if Time.get_ticks_msec() * 0.001 > _herb_t:   # misi memetik tidak punya tujuan tetap: tunjuk rumput terdekat
		_herb_t = Time.get_ticks_msec() * 0.001 + 1.0
		_herb = null
		var t := World.tile(pl.position)
		var bd := INF
		for y in range(maxi(0, t.y - 24), mini(World.N, t.y + 25)):
			for x in range(maxi(0, t.x - 24), mini(World.N, t.x + 25)):
				if World.obj[y * World.N + x] != World.O.HERB: continue
				var c := World.center(Vector2i(x, y))
				if c.distance_squared_to(pl.position) < bd: bd = c.distance_squared_to(pl.position); _herb = c
	return _herb

func _draw_mark() -> void:
	var pl: Node2D = hud.player()
	if pl == null or not hud.ui.cfg.petunjuk or not hud.visible or hud.ui.kind != "" or GS.tribulation or hud.prompt.visible or pl.get("meditating"): return
	if GS.quest > 2 and _fresh <= 0.0: return
	var g: Variant = _goal(pl)
	if not g is Vector2: return
	var me: Vector2 = hud.world_to_ui(pl.position) + Vector2(0, -60)
	var at: Vector2 = hud.world_to_ui(g)
	var bob := sin(Time.get_ticks_msec() * 0.006) * 8.0
	if Rect2(Vector2(60, 190), size - Vector2(120, 330)).has_point(at):
		_chevron(at + Vector2(0, (-84 if GS.quest == 2 and not GS.quest_ready() else -205) + bob), PI * 0.5)
	else: _chevron(me + me.direction_to(at) * (190.0 + bob), me.direction_to(at).angle())

func _chevron(p: Vector2, a: float) -> void:
	for s in [[1.35, K.INK], [1.0, K.GOLD]]:
		var pts := PackedVector2Array()
		for q in [Vector2(22, 0), Vector2(-14, 20), Vector2(-5, 0), Vector2(-14, -20)]: pts.append(p + (q * s[0]).rotated(a))
		draw_colored_polygon(pts, s[1])
