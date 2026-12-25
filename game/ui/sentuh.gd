extends Control
## Kendali layar sentuh (Android, atau PC dengan -- --sentuh): tongkat jalan di kiri, serangan dan jurus di kanan.
## Sentuhan di luar itu diteruskan sebagai tetikus, jadi semua panel bekerja tanpa diubah.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const TONGKAT := 120.0       # jari-jari tongkat jalan
const GESER := 34.0          # sejauh ini jari dianggap menggeser, bukan mengetuk
## [aksi, tulisan, letak dari sudut kanan bawah, jari-jari]
const TOMBOL := [["attack", "", Vector2(-170, -170), 105.0], ["interact", "", Vector2(-600, -66), 60.0], ["sapa", "Sapa", Vector2(-720, -296), 44.0],
	["meditate", "Semedi", Vector2(-732, -60), 52.0], ["fly", "Terbang", Vector2(-852, -60), 52.0], ["ganti", "Ganti", Vector2(-964, -60), 48.0]]

var ui: Node
var hud: Control
var tombol: Array[Dictionary] = []      # {aksi, teks, letak, r, slot, ada}
var k := 1.0                            # tombol mengecil di tablet supaya besarnya di jari sama
var _jari := {}                         # nomor jari -> {t: tombol atau {} untuk tongkat, awal, kini}
var _tetikus := -1                      # jari yang sedang berperan sebagai tetikus
var _awal := Vector2.ZERO
var _kini := Vector2.ZERO
var _gulung: ScrollContainer
var _gulung_dari := 0.0
var _menggulung := false
var _laju := 0.0                        # sisa luncuran gulungan, px per detik
var _aktif := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	Input.emulate_mouse_from_touch = false
	for x: Array in TOMBOL: tombol.append({"aksi": x[0], "teks": x[1], "letak": x[2], "r": x[3], "slot": null})
	_busur("dash", null, 0)
	for i in hud.slots.size(): _busur("skill%d" % (i + 1), hud.slots[i], i + 1)
	for i in hud.agung.size(): tombol.append({"aksi": "agung%d" % (i + 1), "teks": "", "letak": Vector2(-170, -170) + Vector2.from_angle(deg_to_rad(182.0 + 14.3 * i)) * 415.0, "r": 42.0, "slot": hud.agung[i]})
	tombol.append({"aksi": "heal", "teks": "", "letak": Vector2(-720, -186), "r": 46.0, "slot": hud.heal_slot})
	tombol.append({"aksi": "qi", "teks": "", "letak": Vector2(-830, -186), "r": 46.0, "slot": hud.qi_slot})
	for t in tombol:
		if t.slot: t.slot.reparent(self, false)
	for b: Control in [hud.heal, hud.qipill]: b.hide()
	resized.connect(_tata)
	_tata()

func _busur(aksi: String, slot: Control, i: int) -> void:
	tombol.append({"aksi": aksi, "teks": "Hindar" if slot == null else "", "letak": Vector2(-170, -170) + Vector2.from_angle(deg_to_rad(161.0 + 26.0 * i)) * 300.0, "r": 56.0 if slot == null else 48.0, "slot": slot})      # kotak 96 px bersebelahan tanpa sudutnya bertumpuk

## Tablet: layarnya besar, jadi tombol diperkecil sampai kira-kira sebesar di HP. Poni layar tidak boleh menutupi tombol.
func _tata() -> void:
	var layar := get_viewport_rect().size
	if OS.has_feature("mobile"):
		var jendela := Vector2(DisplayServer.window_get_size())
		k = clampf(0.063 / (jendela.y / maxf(DisplayServer.screen_get_dpi(), 72.0) * 25.4 / layar.y), 0.7, 1.0)
		var aman := DisplayServer.get_display_safe_area()
		for c: Control in [self, hud]:
			c.offset_left = clampf(aman.position.x / jendela.x, 0.0, 0.1) * layar.x
			c.offset_right = -clampf(1.0 - aman.end.x / jendela.x, 0.0, 0.1) * layar.x
	for t in tombol:
		if t.slot == null: continue
		t.slot.set_anchors_preset(PRESET_TOP_LEFT)
		t.slot.size = Vector2.ONE * t.r * 2.0 * k
		t.slot.position = _pusat(t) - t.slot.size * 0.5

func _pusat(t: Dictionary) -> Vector2: return size + t.letak * k

func _ada(t: Dictionary) -> bool:
	match t.aksi:
		"interact": return hud.prompt.visible or _orang() != null
		"sapa": return hud.prompt.visible and not (hud.gedung.is_empty() and hud.titik.is_empty()) and _orang() != null
		"fly": return GS.realm() >= 1
		"ganti": return GS.boleh_siaga() and GS.alat.senjata != GS.alat.siaga
		"heal", "qi": return true
	if t.aksi.begins_with("skill"): return t.slot.id != "" and not t.slot.locked
	if t.aksi.begins_with("agung"): return GS.agung_terbuka(t.slot.id)
	return true

## Warga yang bisa disapa, ditandai oleh actors/ramai.gd.
func _orang() -> Variant:
	var r := get_tree().get_first_node_in_group("ramai")
	return r._bidik if r else null

func _process(dt: float) -> void:
	var aktif: bool = ui.playing and ui.kind == "" and not get_tree().paused and hud.player() != null
	if _aktif and not aktif: lepas()
	_aktif = aktif
	visible = aktif
	if aktif:
		for t in tombol: if t.slot: t.slot.visible = _ada(t)
		queue_redraw()
	if is_instance_valid(_gulung) and _tetikus < 0 and absf(_laju) > 20.0:
		_gulung.scroll_vertical += int(_laju * dt)
		_laju *= exp(-4.0 * dt)
	# papan tik menutupi separuh layar: naikkan antarmuka sampai kotak isiannya terlihat
	var f := get_viewport().gui_get_focus_owner() as LineEdit
	var tinggi := DisplayServer.virtual_keyboard_get_height() * get_viewport_rect().size.y / maxf(1.0, DisplayServer.window_get_size().y) if f and DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0.0
	ui.root.position.y = -maxf(0.0, f.get_global_rect().end.y - ui.root.position.y + 24.0 - (get_viewport_rect().size.y - tinggi)) if tinggi > 0.0 else 0.0

func _notification(apa: int) -> void:
	if apa == NOTIFICATION_WM_GO_BACK_REQUEST: _kembali.call_deferred()      # pohon adegan terkunci selama pemberitahuan
	elif apa == NOTIFICATION_APPLICATION_PAUSED:      # Android boleh mematikan permainan kapan saja sesudah ini
		lepas()
		if ui.playing and not GS.tribulation and GS.hp > 0.0: GS.save_game()

## Tombol kembali Android = Esc.
func _kembali() -> void:
	if ui.kind == "title": return get_tree().quit()
	for turun: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = turun
		get_viewport().push_input(e)

func lepas() -> void:
	for i: int in _jari.keys(): _akhir(i, true)

# ---------------------------------------------------------------- jari
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			if _aktif and _mulai(e.index, e.position): pass
			elif _tetikus < 0: _tekan(e.index, e.position)
		elif _jari.has(e.index): _akhir(e.index, e.canceled)
		elif e.index == _tetikus: _angkat(e.position, e.canceled)
	elif e is InputEventScreenDrag:
		if _jari.has(e.index): _geser(e.index, e.position)
		elif e.index == _tetikus: _seret(e.position, e.velocity.y)
	else: return
	get_viewport().set_input_as_handled()

func _mulai(i: int, p: Vector2) -> bool:
	if _di_hud(p): return false
	var q := p - global_position
	var kena := {}
	var dekat := 14.0
	for t in tombol:
		var d: float = q.distance_to(_pusat(t)) - t.r * k
		if d < dekat and _ada(t): dekat = d; kena = t
	if kena.is_empty() and hud.prompt.visible and hud._kotak_prompt().grow(18.0).has_point(q): kena = tombol[1]
	if kena.is_empty() and (q.x > size.x * 0.42 or q.y < size.y * 0.4 or _jari.values().any(func(j: Dictionary) -> bool: return j.t.is_empty())): return false
	_jari[i] = {"t": kena, "awal": q, "kini": q}
	if kena and not _dilepas(kena): _aksi(kena.aksi, true)
	return true

## Jurus keluar saat jari diangkat, supaya arahnya bisa digeser dulu.
func _dilepas(t: Dictionary) -> bool: return t.aksi.begins_with("skill") or t.aksi.begins_with("agung")

func _geser(i: int, p: Vector2) -> void:
	var j: Dictionary = _jari[i]
	j.kini = p - global_position
	if j.t: return
	var v: Vector2 = j.kini - j.awal
	if v.length() > TONGKAT * k: j.awal = j.kini - v.limit_length(TONGKAT * k)      # pangkalnya ikut jari
	_jalan(v.normalized() if v.length() > 0.22 * TONGKAT * k else Vector2.ZERO)

func _akhir(i: int, batal: bool) -> void:
	var j: Dictionary = _jari[i]
	_jari.erase(i)
	if j.t.is_empty(): return _jalan(Vector2.ZERO)
	if not _dilepas(j.t): return _aksi(j.t.aksi, false)
	var pl: Node2D = hud.player()
	if batal or pl == null: return
	if _membidik(j): pl.aim_override = _sasaran(j, pl)
	_aksi(j.t.aksi, true)
	_aksi(j.t.aksi, false)
	pl.aim_override = Vector2.INF

func _membidik(j: Dictionary) -> bool: return j.t and _dilepas(j.t) and j.kini.distance_to(j.awal) > GESER
func _sasaran(j: Dictionary, pl: Node2D) -> Vector2:
	var v: Vector2 = (j.kini - j.awal) / k
	return pl.position + World.naik(v).normalized() * clampf(v.length(), 40.0, 170.0)

func _jalan(v: Vector2) -> void:
	for a: Array in [["left", -v.x], ["right", v.x], ["up", -v.y], ["down", v.y]]:
		if a[1] > 0.0: Input.action_press(a[0], a[1])
		else: Input.action_release(a[0])

func _aksi(a: String, turun: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = turun
	get_viewport().push_input(e)

func _di_hud(p: Vector2) -> bool:
	return (hud.find_children("*", "Button", true, false) + [hud.quest_box] + hud.kisah_box.get_child(0).get_children()).any(func(c: Control) -> bool:
		return c.is_visible_in_tree() and c.get_global_rect().has_point(p))

# ---------------------------------------------------------------- jari sebagai tetikus
func _tekan(i: int, p: Vector2) -> void:
	_tetikus = i
	_awal = p
	_kini = p
	_laju = 0.0
	_menggulung = false
	_gulung = null
	for s: ScrollContainer in ui.root.find_children("*", "ScrollContainer", true, false):
		if s.is_visible_in_tree() and s.get_global_rect().has_point(p): _gulung = s
	if _gulung: _gulung_dari = _gulung.scroll_vertical
	_gerak(p, 0)
	_klik(p, true)

func _seret(p: Vector2, laju: float) -> void:
	if is_instance_valid(_gulung) and not _menggulung and absf(p.y - _awal.y) > GESER * 0.6 and absf(p.y - _awal.y) > absf(p.x - _awal.x):
		_menggulung = true
		_batal()
	if _menggulung:
		if not is_instance_valid(_gulung): return
		var s: float = _gulung.get_global_transform().get_scale().y
		_gulung.scroll_vertical = int(_gulung_dari + (_awal.y - p.y) / s)
		_laju = -laju / s
	else: _gerak(p, MOUSE_BUTTON_MASK_LEFT)

func _angkat(p: Vector2, batal: bool) -> void:
	_tetikus = -1
	if _menggulung: return
	if batal: _batal()
	else: _klik(p, false)

## Lepas jauh di luar layar: tombol yang tadi tertekan tidak jadi dipilih.
func _batal() -> void:
	_gerak(Vector2(-9999, -9999), MOUSE_BUTTON_MASK_LEFT)
	_klik(Vector2(-9999, -9999), false)

func _gerak(p: Vector2, tombol_: int) -> void:
	var m := InputEventMouseMotion.new()
	m.position = p; m.global_position = p
	m.relative = p - _kini
	m.button_mask = tombol_
	_kini = p
	get_viewport().push_input(m, true)

func _klik(p: Vector2, turun: bool) -> void:
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_LEFT
	b.button_mask = MOUSE_BUTTON_MASK_LEFT if turun else 0
	b.pressed = turun
	b.position = p; b.global_position = p
	get_viewport().push_input(b, true)

# ---------------------------------------------------------------- gambar
func _draw() -> void:
	var pl: Node2D = hud.player()
	if pl == null: return
	var pangkal := Vector2(210, size.y - 210)
	var kepala := pangkal
	var tekan := []
	for j: Dictionary in _jari.values():
		if j.t.is_empty(): pangkal = j.awal; kepala = j.kini
		else: tekan.append(j.t.aksi)
		if not _membidik(j): continue
		var dari: Vector2 = hud.world_to_ui(pl.position)
		var ke: Vector2 = hud.world_to_ui(_sasaran(j, pl))
		draw_line(dari, ke, Color(K.GOLD, 0.7), 6.0)
		draw_arc(ke, 30.0, 0.0, TAU, 24, K.GOLD, 5.0)
	draw_circle(pangkal, TONGKAT * k, Color(K.INK, 0.35))
	draw_arc(pangkal, TONGKAT * k, 0.0, TAU, 40, Color(K.PAPER, 0.4), 4.0)
	draw_circle(kepala, 48.0 * k, Color(K.PAPER, 0.55))
	for t in tombol:
		if t.slot or not _ada(t): continue
		var c := _pusat(t)
		var r: float = t.r * k
		var utama: bool = t.aksi == "interact"
		draw_circle(c, r, Color(K.JADE_DK if utama else K.INK, 0.9 if t.aksi in tekan else 0.62))
		draw_arc(c, r, 0.0, TAU, 40, K.GOLD if utama or t.aksi in tekan else Color(K.PAPER, 0.6), 4.0)
		if t.aksi == "attack": draw_texture_rect(K.icon(GS.alat.senjata if GS.alat.senjata != "" else "sword"), Rect2(c - Vector2.ONE * r * 0.55, Vector2.ONE * r * 1.1), false)
		else: K.text_mid(self, "isi", _tulisan(t, pl), c, roundi(24 * maxf(k, 0.85)), K.PAPER, 6)

func _tulisan(t: Dictionary, pl: Node2D) -> String:
	match t.aksi:
		"interact": return hud.prompt_text.get_slice(" ", 0) if hud.prompt.visible else "Sapa"
		"meditate": return "Berdiri" if pl.meditating else t.teks
		"fly": return "Turun" if pl.flying else t.teks
		"dash": return t.teks if not pl.cooldowns.has("dash") else "..."
	return t.teks
