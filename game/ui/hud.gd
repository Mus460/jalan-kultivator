extends Control
## Tampilan saat bermain. Semua kosong terhadap mouse kecuali tombol.
const K := preload("res://ui/kit.gd")
const MapView := preload("res://ui/map_view.gd")
const D := preload("res://logic/data.gd")
const Hint := preload("res://ui/hint.gd")
const Kejar := preload("res://ui/sekte/kejar.gd")
const Aktif := preload("res://logic/jurus/aktif.gd")
const WEATHER := {"cerah": "Cerah", "berawan": "Berawan", "hujan": "Hujan", "badai": "Badai petir", "kabut": "Berkabut", "salju": "Bersalju", "debu": "Badai debu"}
const HOURS := ["Tikus", "Kerbau", "Macan", "Kelinci", "Naga", "Ular", "Kuda", "Kambing", "Monyet", "Ayam", "Anjing", "Babi"]

class Bar extends Control:
	var ratio := 1.0
	var ghost := -1.0    # negatif = belum pernah diisi
	var col := Color.WHITE
	var caption := ""
	var ticks := 0
	func set_v(v: float, m: float, text: String) -> void:
		var r := clampf(v / maxf(m, 0.001), 0.0, 1.0)
		if is_equal_approx(r, ratio) and text == caption: return
		ratio = r; caption = text
		ghost = maxf(ghost, r)
		queue_redraw()
	func _process(dt: float) -> void:
		if ghost > ratio + 0.001:
			ghost = maxf(ratio, ghost - dt * maxf(0.15, (ghost - ratio) * 2.0))
			queue_redraw()
	func _shape(a: float, inset: float) -> PackedVector2Array:
		var w := maxf((size.x - size.y * 0.5) * a, 6.0)
		var s := size.y * 0.5
		return PackedVector2Array([Vector2(inset, inset), Vector2(w + s - inset * 2.0, inset), Vector2(w + inset * 0.3, size.y - inset), Vector2(inset, size.y - inset)])
	func _draw() -> void:
		if size.y < 10.0: return   # belum ditata: bentuknya masih gepeng
		draw_colored_polygon(_shape(1.0, 0.0), K.INK)
		if ghost > ratio + 0.002: draw_colored_polygon(_shape(ghost, 4.0), Color(K.PAPER, 0.75))
		if ratio > 0.004:
			draw_colored_polygon(_shape(ratio, 4.0), col.darkened(0.38))
			var w := (size.x - size.y * 0.5) * ratio
			draw_rect(Rect2(4, 4, w - 4, 3), col.lightened(0.1))
		for i in range(1, ticks):
			var x := (size.x - size.y * 0.5) * i / ticks
			draw_line(Vector2(x, size.y - 9), Vector2(x, size.y - 4), Color(K.PAPER, 0.5), 2.0)
		var out := _shape(1.0, 1.0)
		out.append(out[0])
		draw_polyline(out, col.lerp(K.PAPER, 0.25), 2.0)
		if size.y >= 26 and caption != "":
			K.text_mid(self, "isi", caption, size * 0.5, 20, Color.WHITE, 6)

class Slot extends Control:
	var id := ""
	var key := ""
	var count := -1      # -1 = tanpa jumlah
	var level := 0
	var locked := false
	var starved := false # Qi kurang
	var left := 0.0
	var total := 1.0
	var flash := 0.0
	var _sig := ""
	var _alas := Art.tex("slot", Vector2i(32, 32))      # dipegang sendiri: Art membuang simpanannya saat tema daerah berganti
	func upd() -> void:
		var s := "%s%s%d%d%s%s%.2f%.2f" % [id, key, count, level, locked, starved, left, flash]
		if s != _sig: _sig = s; queue_redraw()
	func _draw() -> void:
		var el: Color = K.EL_COLOR.get(id.get_slice("_", 0), K.JADE)
		var edge := el if not locked and left <= 0.0 else K.LINE
		draw_texture_rect(_alas, Rect2(Vector2.ZERO, size), false)
		var pad := size.x * 0.125
		var tint := Color.WHITE
		if locked: tint = Color(0.42, 0.42, 0.5)
		elif count == 0 or starved: tint = Color(0.5, 0.55, 0.65)
		if id != "": draw_texture_rect(K.icon(K.AGUNG_IKON.get(id, id)), Rect2(pad, pad, size.x - pad * 2, size.y - pad * 2), false, tint)
		if left > 0.0 and not locked:
			var c := size * 0.5
			var frac := clampf(left / maxf(total, 0.01), 0.0, 1.0)
			var pts := PackedVector2Array([c])
			var n := ceili(28 * frac) + 1
			for i in n + 1:
				var d := Vector2.from_angle(-PI * 0.5 - TAU * frac * i / n)
				pts.append(c + d * (size.x * 0.5 / maxf(absf(d.x), absf(d.y))))
			if frac > 0.02: draw_colored_polygon(pts, Color(K.INK, 0.78))
			K.text_mid(self, "isi", ("%.1f" % left).replace(".", ",") if left < 10 else str(ceili(left)), c, 30, Color.WHITE, 8)
		draw_rect(Rect2(1, 1, size.x - 2, size.y - 2), edge, false, 3.0)
		if flash > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, flash * 0.6))
		if locked:   # gembok
			var c := size * 0.5
			draw_arc(c + Vector2(0, -5), 9, PI, TAU, 12, K.MUTED, 4.0)
			draw_rect(Rect2(c + Vector2(-13, -5), Vector2(26, 20)), K.MUTED)
			draw_rect(Rect2(c + Vector2(-2, 1), Vector2(4, 8)), K.INK)
		var kw := maxf(30.0, K.font().get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 10.0)
		if key != "":
			draw_rect(Rect2(-4, -4, kw, 30), K.INK)
			draw_rect(Rect2(-4, -4, kw, 30), edge, false, 2.0)
		K.text_mid(self, "isi", key, Vector2(kw * 0.5 - 4.0, 11), 20, K.PAPER)
		if level > 0: K.text_at(self, "isi", str(level), Vector2(size.x - 7 - K.font().get_string_size(str(level), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x, size.y - 8), 20, K.GOLD, 8)
		if count >= 0:
			var t := str(count)
			var w := K.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			K.text_at(self, "isi", t, Vector2(size.x - w - 6, size.y - 7), 22, K.PAPER if count > 0 else K.CIN, 8)

var ui: Node
var hp: Bar
var qi: Bar
var xp: Bar
var stage: Label
var stones: Label
var brk: Button
var brk_note: Label
var slots: Array[Slot] = []
var agung: Array[Slot] = []      # Z X C V, muncul sesudah sekte berdiri
var gedung := {}                 # bangunan sekte di dekat pemain; E dibaca ui.gd
var titik := []                  # [layar, arg] di dekat pemain: bangunan pulau, pasar, papan pesanan
var g_btn: Button
var kalender: Label
var langit: Control              # bilah jam
var samar_btn: Button
var dao_btn: Button
var _dao_lihat := -1             # sisa poin saat Dao Tree terakhir ditutup
var _dao_buka := false
var siaga_btn: Button            # layar sentuh punya tombol Ganti sendiri
var ancam_btn: Button
var kabar_btn: Button
var _kabar: Array = []           # [teks, jenis] yang belum tampil
var _kabar_t := 0.0
var bottom: Array[Control] = []
var heal: Button
var qipill: Button
var heal_slot: Slot
var qi_slot: Slot
var minimap: Control
var petik := false               # sasaran misi berupa tanaman atau bijih
var clock: Label
var sky: Label
var quest_title: Label
var quest_desc: Label
var quest_bar: Label
var quest_dist: Label
var quest_jalan: Label
var quest_arrow: Control
var quest_box: Control
var toasts: VBoxContainer
var prompt: Control
var prompt_text := ""
var boss_box: Control
var boss_bar: Bar
var boss_name: Label
var vign: Control
var hint: Control
var kisah_box: PanelContainer
var teman_box: Control
var bubble: Control
var kiri: VBoxContainer          # pesan di kiri layar
var _kisah: Array[Dictionary] = []
var _kisah_t := 0.0
var _teman_sig := ""
var _bubble_t := ""
var state_lbl: Label
var _quest := {}
var _dir := 0.0
var _tick := 0.0
var _ready_brk := false
var _boss_ref: Node2D
var _banner: Control

func _ready() -> void:
	add_to_group("hud")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	vign = Control.new()
	vign.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vign.mouse_filter = MOUSE_FILTER_IGNORE
	vign.draw.connect(_draw_vign)
	add_child(vign)
	_build_vitals()
	_build_right()
	_build_bottom()
	_build_center()
	hint = Hint.new()
	hint.hud = self
	add_child(hint)
	Bus.toast.connect(add_toast)
	Bus.kabar.connect(func(t: String, j: String) -> void:
		if not Sekte.perang.ancaman().any(func(a: Dictionary) -> bool: return Sekte.perang.kalimat(a) + "." == t): _kabar.append([t, j]))      # serangan yang datang sudah punya papan sendiri
	Bus.game_started.connect(func() -> void: _kabar.clear(); _kabar_t = 0.0; kabar_btn.hide(); _dao_lihat = -1)
	Bus.item_gained.connect(func(id: String, n: int): add_toast("+%d %s" % [n, D.ITEMS.get(id, {}).get("name", id)], id))
	Bus.tribulation_started.connect(func(n: int): banner("Heavenly Tribulation", "%d sambaran. Hindari lingkaran cahaya, jauhi air." % n))
	Bus.quest_changed.connect(func():
		_quest = {}
		_kisah_t = 0.0
		var t := create_tween()
		quest_box.modulate = Color(1.8, 1.6, 1.0)
		t.tween_property(quest_box, "modulate", Color.WHITE, 0.9))

func _place(c: Control, parent: Control, preset: int, off: Vector2, sz: Vector2) -> void:
	parent.add_child(c)
	c.set_anchors_preset(preset)
	c.offset_left = off.x; c.offset_top = off.y
	c.offset_right = off.x + sz.x; c.offset_bottom = off.y + sz.y

func _hud_button(text: String, cb: Callable, tip := "") -> Button:
	var b := K.button(text, cb)
	b.focus_mode = FOCUS_NONE   # HUD memakai tombol keyboard sendiri; fokus akan mencuri Spasi
	b.tooltip_text = tip
	return b

func _build_vitals() -> void:
	var top := K.hbox(10)   # melebar sendiri untuk nama ranah yang panjang
	var back := Control.new()
	top.resized.connect(back.queue_redraw)
	back.mouse_filter = MOUSE_FILTER_IGNORE
	_place(back, self, PRESET_TOP_LEFT, Vector2(28, 24), Vector2(470, 196))
	back.draw.connect(func(): back.draw_rect(Rect2(-8, -4, top.size.x + 18, 48), Color(K.INK, 0.72)); back.draw_rect(Rect2(-8, -4, 5, 48), K.CIN))
	stage = K.label("", 28, K.PAPER, "judul")
	stage.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(stage)
	stones = K.label("", 24, K.GOLD)
	top.add_child(stones)
	top.add_child(K.pic(K.icon("stone"), Vector2(32, 32)))
	_place(top, back, PRESET_TOP_LEFT, Vector2(10, 0), Vector2(460, 40))
	hp = Bar.new(); hp.col = K.CIN
	_place(hp, back, PRESET_TOP_LEFT, Vector2(-8, 50), Vector2(486, 34))
	qi = Bar.new(); qi.col = K.QI
	_place(qi, back, PRESET_TOP_LEFT, Vector2(-8, 88), Vector2(430, 30))
	xp = Bar.new(); xp.col = K.JADE; xp.ticks = 10
	_place(xp, back, PRESET_TOP_LEFT, Vector2(-8, 122), Vector2(374, 30))
	for b in [hp, qi, xp]: b.mouse_filter = MOUSE_FILTER_IGNORE
	brk = _hud_button("", func(): ui.do_breakthrough(), "Naik ke lapis atau ranah berikutnya")
	brk.add_theme_stylebox_override("normal", K.art_box("button_red", 2, 8, Vector2(22, 8)))
	_place(brk, back, PRESET_TOP_LEFT, Vector2(-8, 162), Vector2(270, 52))
	brk.pivot_offset = Vector2(0, 26)
	brk_note = K.label("", 20, K.GOLD)
	brk_note.add_theme_stylebox_override("normal", K.box(Color(K.INK, 0.72), Color.TRANSPARENT, 0, Vector2(12, 3)))
	_place(brk_note, back, PRESET_TOP_LEFT, Vector2(-8, 162), Vector2.ZERO)
	state_lbl = K.label("", 22, K.JADE)
	state_lbl.add_theme_stylebox_override("normal", K.box(Color(K.INK, 0.72), Color.TRANSPARENT, 0, Vector2(12, 3)))
	_place(state_lbl, back, PRESET_TOP_LEFT, Vector2(-8, 226), Vector2.ZERO)

	kiri = K.vbox(8)
	_place(kiri, self, PRESET_TOP_LEFT, Vector2(20, 286), Vector2(430, 0))
	samar_btn = _pesan(kiri, "samar", Color("c9a6ff"))
	ancam_btn = _pesan(kiri, "perang", K.CIN)
	dao_btn = _pesan(kiri, "pohon", K.GOLD)
	kabar_btn = _pesan(kiri, "kabar", K.JADE)
	var kejar := Kejar.new()
	kejar.ui = ui
	kiri.add_child(kejar)

## Pesan di kiri layar, di bawah bilah darah; diklik membuka layarnya.
func _pesan(wadah: Control, layar: String, warna: Color) -> Button:
	var b := _hud_button("", func() -> void: ui.open("rintis" if layar == "samar" and Sekte.rintis.menyamar() else layar))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(430, 0)
	b.add_theme_font_size_override("font_size", 20)
	_warnai(b, warna)
	b.hide()
	wadah.add_child(b)
	return b

func _warnai(b: Button, warna: Color) -> void:
	for x: Array in [["normal", 0.78], ["hover", 0.95], ["pressed", 1.0]]:
		var s := K.box(Color(K.INK, x[1]), warna, 0, Vector2(14, 8))
		s.border_width_left = 5
		b.add_theme_stylebox_override(x[0], s)

func _build_right() -> void:
	minimap = MapView.new()
	_place(minimap, self, PRESET_TOP_RIGHT, Vector2(-268, 38), Vector2(236, 236))
	var bar := Control.new()
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	bar.draw.connect(func(): bar.draw_rect(Rect2(Vector2.ZERO, bar.size), Color(K.INK, 0.78)); bar.draw_rect(Rect2(0, bar.size.y - 3, bar.size.x, 3), K.JADE_DK))
	_place(bar, self, PRESET_TOP_RIGHT, Vector2(-300, 288), Vector2(280, 68))
	clock = K.label("", 22)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(clock, bar, PRESET_TOP_LEFT, Vector2(0, 1), Vector2(280, 32))
	sky = K.label("", 20, K.MUTED)
	sky.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(sky, bar, PRESET_TOP_LEFT, Vector2(0, 32), Vector2(280, 30))
	langit = bar
	kalender = K.label("", 18, K.GOLD)
	kalender.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(kalender, bar, PRESET_TOP_LEFT, Vector2(0, 60), Vector2(280, 28))
	quest_box = PanelContainer.new()
	quest_box.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	quest_box.gui_input.connect(func(e: InputEvent) -> void:      # klik = berjalan ke tujuan misi
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and ui.kind == "" and not get_tree().paused:
			quest_box.accept_event()
			ui.get_parent().jalan.saklar())
	var st := K.box(Color(K.INK, 0.8), K.CIN, 0, Vector2(18, 12), 0)
	st.border_width_right = 5
	quest_box.add_theme_stylebox_override("panel", st)
	_place(quest_box, self, PRESET_TOP_RIGHT, Vector2(-400, 372), Vector2(380, 0))
	var v := K.vbox(4)
	quest_box.add_child(v)
	quest_title = K.para("", 24, K.GOLD); quest_title.add_theme_font_override("font", K.font("judul"))
	quest_desc = K.para("", 22)
	if Bus.sentuh:      # di bawahnya ada ikon jurus; uraian lengkapnya di jurnal
		quest_desc.max_lines_visible = 3
		quest_desc.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
	v.add_child(quest_title); v.add_child(quest_desc)
	var h := K.hbox(10)
	quest_bar = K.label("", 22, K.JADE)
	quest_arrow = Control.new()
	quest_arrow.custom_minimum_size = Vector2(28, 28)
	quest_arrow.mouse_filter = MOUSE_FILTER_IGNORE
	quest_arrow.draw.connect(func():
		var p := PackedVector2Array()
		for q in [Vector2(13, 0), Vector2(-9, 10), Vector2(-4, 0), Vector2(-9, -10)]: p.append(Vector2(14, 14) + q.rotated(_dir))
		quest_arrow.draw_colored_polygon(p, K.GOLD))
	quest_dist = K.label("", 20, K.MUTED)
	quest_jalan = K.label("", 20, K.GOLD)
	for c in [quest_bar, quest_jalan, K.gap(), quest_arrow, quest_dist]: h.add_child(c)
	v.add_child(h)
	kisah_box = PanelContainer.new()
	kisah_box.mouse_filter = MOUSE_FILTER_IGNORE
	var sk := K.box(Color(K.INK, 0.72), Color("ff9fc4"), 0, Vector2(18, 8), 0)
	sk.border_width_right = 5
	kisah_box.add_theme_stylebox_override("panel", sk)
	_place(kisah_box, self, PRESET_TOP_RIGHT, Vector2(-400, 520), Vector2(380, 0))
	kisah_box.add_child(K.vbox(2))

func _build_bottom() -> void:
	var row := K.hbox(14)
	_place(row, self, PRESET_CENTER_BOTTOM, Vector2(-350, -118), Vector2(694, 88))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in GS.petak.size():
		var s := Slot.new()
		s.id = GS.petak[i]
		s.custom_minimum_size = Vector2(88, 88)
		s.mouse_filter = MOUSE_FILTER_IGNORE
		slots.append(s)
		row.add_child(s)
	var sp := Control.new()
	sp.custom_minimum_size.x = 12
	sp.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(sp)
	heal = _pill("p_heal", row)
	qipill = _pill("p_qi", row)
	heal_slot = heal.get_child(0)
	qi_slot = qipill.get_child(0)
	var menu: BoxContainer = K.vbox(6) if Bus.sentuh else K.hbox(8)
	if Bus.sentuh: _place(menu, self, PRESET_TOP_RIGHT, Vector2(-416, 24), Vector2(108, 0))      # kanan bawah dipakai tombol serangan
	else: _place(menu, self, PRESET_BOTTOM_RIGHT, Vector2(-586, -86), Vector2(566, 56))
	menu.alignment = BoxContainer.ALIGNMENT_END
	var besar := K.hbox(6)
	besar.alignment = BoxContainer.ALIGNMENT_END
	_place(besar, self, PRESET_CENTER_BOTTOM, Vector2(-624, -90), Vector2(258, 60))
	for i in 4:
		var s := Slot.new()
		s.id = D.AGUNG.keys()[i]
		s.custom_minimum_size = Vector2(60, 60)
		s.mouse_filter = MOUSE_FILTER_IGNORE
		agung.append(s)
		besar.add_child(s)
	var pojok: VBoxContainer
	teman_box = Control.new()
	teman_box.mouse_filter = MOUSE_FILTER_IGNORE
	if Bus.sentuh:
		teman_box.custom_minimum_size = Vector2(296, 84)
		kiri.add_child(teman_box)
		kiri.move_child(teman_box, 0)
	else:
		pojok = K.vbox(10)
		pojok.alignment = BoxContainer.ALIGNMENT_END
		_place(pojok, self, PRESET_BOTTOM_LEFT, Vector2(28, -172), Vector2(296, 144))
		siaga_btn = _hud_button("", func() -> void: GS.tukar_senjata(), "Tukar dengan senjata siaga")
		siaga_btn.size_flags_horizontal = SIZE_SHRINK_BEGIN
		siaga_btn.add_theme_font_size_override("font_size", 21)
		pojok.add_child(siaga_btn)
		teman_box.custom_minimum_size = Vector2(296, 84)
		pojok.add_child(teman_box)
	teman_box.draw.connect(_draw_teman)
	bottom.assign([row, menu, besar] if Bus.sentuh else [row, menu, pojok, besar])
	for m in ["sekte", "bag", "map", "jurnal", "menu"]: menu.add_child(_hud_button("", func(): ui.open(ui.layar_sekte() if m == "sekte" else m)))
	for b: Button in menu.get_children():      # lima tombol harus muat di kanan pil
		b.add_theme_font_size_override("font_size", 21)
		for k: String in ["normal", "hover", "pressed"]:
			var st: StyleBox = K.theme().get_stylebox(k, "Button").duplicate()
			st.content_margin_left = 13; st.content_margin_right = 13
			b.add_theme_stylebox_override(k, st)
	g_btn = menu.get_child(0)

## Tulisan tombol di layar mengikuti pilihan pemain di pengaturan.
func segar_tombol() -> void:
	for i in slots.size(): slots[i].key = "" if Bus.sentuh else Bus.tombol("skill%d" % (i + 1)).left(5)
	for i in agung.size(): agung[i].key = "" if Bus.sentuh else Bus.tombol("agung%d" % (i + 1)).left(5)
	if not Bus.sentuh:
		heal_slot.key = Bus.tombol("heal").left(5)
		qi_slot.key = Bus.tombol("qi").left(5)
	for i in 5: bottom[1].get_child(i).text = Bus.awalan(["sekte", "bag", "map", "jurnal", "menu"][i]) + ["Sekte", "Tas", "Peta", "Jurnal", "Jeda"][i]
	prompt.queue_redraw()

func _pill(id: String, row: Control) -> Button:
	var b := _hud_button("", func(): ui.quick_pill(id), "%s: %s" % [D.ITEMS.get(id, {}).get("name", id), D.ITEMS.get(id, {}).get("desc", "")])
	b.custom_minimum_size = Vector2(72, 72)
	b.size_flags_vertical = SIZE_SHRINK_END
	var s := Slot.new()
	s.id = id; s.count = 0
	s.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	s.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(s)
	row.add_child(b)
	return b

func _build_center() -> void:
	boss_box = Control.new()
	boss_box.mouse_filter = MOUSE_FILTER_IGNORE
	_place(boss_box, self, PRESET_CENTER_TOP, Vector2(-380, 26), Vector2(760, 84))
	boss_box.draw.connect(func(): boss_box.draw_rect(Rect2(90, 0, 580, 42), Color(K.INK, 0.72)))
	boss_name = K.label("", 30, K.PAPER, "judul")
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name.add_theme_color_override("font_outline_color", K.INK)
	boss_name.add_theme_constant_override("outline_size", 10)
	_place(boss_name, boss_box, PRESET_TOP_LEFT, Vector2(0, 0), Vector2(760, 40))
	boss_bar = Bar.new(); boss_bar.col = K.CIN; boss_bar.ticks = 4
	boss_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_place(boss_bar, boss_box, PRESET_TOP_LEFT, Vector2(0, 44), Vector2(760, 32))
	boss_box.hide()
	toasts = K.vbox(6)
	toasts.alignment = BoxContainer.ALIGNMENT_END
	_place(toasts, get_parent(), PRESET_CENTER_BOTTOM, Vector2(-400, -430), Vector2(800, 290))
	toasts.z_index = 1   # tetap terbaca di atas panel
	prompt = Control.new()
	prompt.mouse_filter = MOUSE_FILTER_IGNORE
	prompt.draw.connect(func():
		if prompt_text == "": return
		var kunci := Bus.tombol("interact")
		var kw := _lebar_kunci()
		var r := _kotak_prompt()
		var x := r.position.x - prompt.position.x
		prompt.draw_rect(Rect2(x, -22, r.size.x, 44), Color(K.INK, 0.88))
		prompt.draw_rect(Rect2(x, 19, r.size.x, 3), K.JADE)
		if not Bus.sentuh:
			prompt.draw_rect(Rect2(x + 7, -15, kw, 30), K.PAPER)
			K.text_mid(prompt, "isi", kunci, Vector2(x + 7 + kw * 0.5, 0), 22, K.INK)
		K.text_at(prompt, "isi", prompt_text, Vector2(x + 17 + kw, 9), 24, K.PAPER))
	add_child(prompt)
	bubble = Control.new()
	bubble.mouse_filter = MOUSE_FILTER_IGNORE
	bubble.draw.connect(_draw_bubble)
	add_child(bubble)

func _lebar_kunci() -> float: return 0.0 if Bus.sentuh else maxf(30.0, K.font().get_string_size(Bus.tombol("interact"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 14.0)
## Tempat petunjuk "E Bicara" di layar.
func _kotak_prompt() -> Rect2:
	var w := K.font().get_string_size(prompt_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + _lebar_kunci() + 28.0
	return Rect2(prompt.position - Vector2(w * 0.5, 22), Vector2(w, 44))

var _vign_a := 0.0
func _draw_vign() -> void:
	if _vign_a <= 0.01: return
	var s := vign.size
	var d := 200.0
	var c := Color(K.CIN_DK, _vign_a)
	var z := Color(K.CIN_DK, 0.0)
	var o := [Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)]
	var n := [Vector2(d, d), Vector2(s.x - d, d), s - Vector2(d, d), Vector2(d, s.y - d)]
	for i in 4:
		var j := (i + 1) % 4
		vign.draw_polygon(PackedVector2Array([o[i], o[j], n[j], n[i]]), PackedColorArray([c, c, z, z]))

func add_toast(text: String, icon_id := "") -> void:
	if text == "": return
	if not _kabar.is_empty() and _kabar[-1][0] == text:      # kabar yang sama sudah antre di kiri layar; saat panel terbuka cukup pesan ini
		if ui.kind == "": return
		_kabar.pop_back()
	for old in toasts.get_children():   # pesan sama: segarkan, jangan menumpuk
		if old.get_meta("text", "") == text:
			old.set_meta("n", old.get_meta("n") + 1)
			(old.get_meta("label") as Label).text = "%s  ×%d" % [text, old.get_meta("n")]
			_toast_life(old)
			return
	var p := PanelContainer.new()
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = SIZE_SHRINK_END if _pesan_kanan else SIZE_SHRINK_CENTER
	if ui.kind != "" and is_instance_valid(ui._tip): ui._tip.hide()      # pengenalan layar memakai tempat yang sama
	p.add_theme_stylebox_override("panel", K.box(Color(K.INK, 0.88), K.JADE_DK, 2, Vector2(18, 5)))
	var h := K.hbox(10)
	if icon_id != "": h.add_child(K.pic(K.icon(icon_id), Vector2(36, 36)))
	var l := K.label(text, 24)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	h.add_child(l)
	p.add_child(h)
	p.set_meta("text", text); p.set_meta("n", 1); p.set_meta("label", l)
	toasts.add_child(p)
	while toasts.get_child_count() > _toast_max():
		var o := toasts.get_child(0)
		toasts.remove_child(o); o.queue_free()
	_toast_life(p)

func _toast_life(p: Control) -> void:
	if p.has_meta("tw"): (p.get_meta("tw") as Tween).kill()
	p.modulate = Color(1.5, 1.5, 1.5)
	var t := p.create_tween()
	p.set_meta("tw", t)
	t.tween_property(p, "modulate", Color.WHITE, 0.25)
	t.tween_interval(2.6 + minf(2.5, String(p.get_meta("text")).length() * 0.03))
	t.tween_property(p, "modulate:a", 0.0, 0.5)
	t.tween_callback(p.queue_free)

var _pesan_kanan := false        # pesan sedang di bilah judul panel, rata kanan
## Panel terbuka: HUD menyingkir, pesan pindah ke atas bingkai panel karena tepi bawahnya penuh tombol.
func for_panel(kind: String) -> void:
	visible = ui.playing and kind in ["", "dead", "talk", "ascend"]
	if kind == "pohon": _dao_buka = true; GS.bendera["kenalan_pohon"] = true
	for c in bottom: c.visible = kind in ["", "dead"]
	_tick = 0.0
	place_toasts()
	if kind != "":   # panel butuh ruang
		for i in toasts.get_child_count() - _toast_max(): toasts.get_child(i).hide()
		if is_instance_valid(_banner): _banner.queue_free()

func _toast_max() -> int: return {"": 5, "talk": 2}.get(ui.kind, 1)

func place_toasts() -> void:
	var hp_: bool = Bus.sentuh and ui.kind == ""      # bawah layar penuh tombol
	var atas: bool = hp_ or not ui.kind in ["", "talk"] and not (ui.kind == "bangun" and is_instance_valid(ui.panel) and ui.panel.tata != null)      # saat menaruh bangunan, bagian atas dipakai alasan boleh tidaknya
	var bingkai: Control = ui.panel.get("frame") if atas and not hp_ else null
	var tepi := bingkai.get_global_rect().position.y if bingkai else (380.0 if is_instance_valid(_banner) else 240.0 if hint.box.visible else 190.0) if hp_ else 60.0
	_pesan_kanan = atas and tepi < 50.0      # bingkai setinggi layar: masuk ke bilah judulnya. Selain itu di atas bingkai, jadi tidak ada isi yang tertimpa
	var y: float = tepi + (339.0 if _pesan_kanan else 240.0) if atas else -404.0 if ui.kind == "talk" else -208.0 if hint.box.visible else -140.0
	toasts.alignment = BoxContainer.ALIGNMENT_BEGIN if atas else BoxContainer.ALIGNMENT_END
	toasts.anchor_top = 0.0 if atas else 1.0
	toasts.anchor_bottom = toasts.anchor_top
	toasts.offset_left = -390.0 if _pesan_kanan else -400.0      # berakhir sebelum hitungan spirit stone, dan judul di kiri tetap terbaca
	toasts.offset_right = toasts.offset_left + 800.0
	for p: Control in toasts.get_children(): p.size_flags_horizontal = SIZE_SHRINK_END if _pesan_kanan else SIZE_SHRINK_CENTER
	toasts.offset_top = y - 290.0
	toasts.offset_bottom = y

func player() -> Node2D: return get_tree().get_first_node_in_group("player") as Node2D

func _process(dt: float) -> void:
	if not visible or not World.ready_data(): return
	var pl := player()
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.12
		_slow(pl)
	hp.set_v(GS.hp, GS.max_hp(), "Darah  %s / %s" % [K.num(ceilf(GS.hp)), K.num(ceilf(GS.max_hp()))])
	qi.set_v(GS.qi, GS.max_qi(), "Qi  %s / %s" % [K.num(GS.qi), K.num(GS.max_qi())])
	var cds: Dictionary = pl.get("cooldowns") if pl and pl.get("cooldowns") is Dictionary else {}
	for s: Slot in slots + agung:
		var l: float = cds.get(s.id, 0.0)
		if l > s.left + 0.05: s.total = l
		if s.left > 0.0 and l <= 0.0: s.flash = 1.0
		s.left = maxf(l, 0.0)
		s.flash = maxf(0.0, s.flash - dt * 4.0)
		s.upd()
	var low := clampf(1.0 - GS.hp / GS.max_hp() / 0.35, 0.0, 1.0) * (0.55 + 0.2 * sin(Time.get_ticks_msec() * 0.006))
	if absf(low - _vign_a) > 0.004: _vign_a = low; vign.queue_redraw()
	if _ready_brk: brk.scale = Vector2.ONE * (1.0 + 0.035 * sin(Time.get_ticks_msec() * 0.006)); brk.modulate = Color.WHITE * (1.1 + 0.2 * sin(Time.get_ticks_msec() * 0.006)); brk.modulate.a = 1.0
	if is_instance_valid(_boss_ref): boss_bar.set_v(_boss_ref.get("hp"), _boss_ref.get("max_hp"), "%s / %s" % [K.num(maxf(0, _boss_ref.get("hp"))), K.num(_boss_ref.get("max_hp"))])
	_update_prompt(pl)
	_update_bubble()

func _slow(pl: Node2D) -> void:
	stage.text = GS.stage_name()
	if Bus.sentuh: place_toasts()      # judul besar dan petunjuk di atasnya datang dan pergi
	stones.text = K.num(GS.stones)
	xp.set_v(GS.xp, GS.xp_need(), "Cultivation  %d%%" % int(clampf(GS.xp / GS.xp_need(), 0, 1) * 100))
	var c: Dictionary = GS.can_breakthrough()
	var full: bool = GS.xp >= GS.xp_need()
	_ready_brk = c.get("ok", false) and not GS.tribulation
	brk.visible = _ready_brk
	brk.text = Bus.awalan("breakthrough") + ("Hadapi tribulation" if c.get("major", false) else "Terobos ranah")
	brk_note.visible = not _ready_brk and (full or GS.tribulation)
	brk_note.text = "Bertahanlah dari heavenly tribulation!" if GS.tribulation else str(c.get("why", "")) + ("" if c.need_item == "" or GS.item_count(c.need_item) > 0 else ".\nRacik di kuali %s" % ("Madam Su atau Alchemy Pavilion" if Sekte.berdiri else "Madam Su") if GS.recipe_open(c.need_item) else ".\n" + GS.resep_kurang(c.need_item))
	var terbuka: Array = GS.dao.jurus_terbuka()
	for i in slots.size():
		var s := slots[i]
		if s.id != GS.petak[i]:
			s.id = GS.petak[i]
			s.left = 0.0
			s.flash = 0.0
		var baru: bool = Aktif.AKTIF.has(s.id)
		var hemat: float = 1.0 - GS.dao.n("ongkos") - GS.dao.n(s.id.get_slice("_", 0) + "_ongkos")
		s.level = Aktif.tingkat(s.id, GS) if baru else mini(int(GS.skills.get(s.id, 0)), D.SKILL_MAX)
		s.locked = s.id != "" and not (s.id in terbuka if baru else GS.skills.has(s.id))
		s.starved = GS.qi < float((Aktif.AKTIF[s.id] if baru else D.SKILLS.get(s.id, {})).get("qi", 0)) * hemat or baru and not Aktif.senjata(s.id) in ["", GS.dao.senjata()]      # senjata lain di tangan: ikut redup
	g_btn.visible = ui.layar_sekte() != ""
	var terkunci := false
	for i in 4:      # yang sudah terbuka dan satu sasaran berikutnya
		var s := agung[i]
		s.locked = not GS.agung_terbuka(s.id)
		s.visible = Sekte.berdiri and not (s.locked and terkunci)
		terkunci = terkunci or s.locked
		s.starved = GS.qi < GS.agung_qi(s.id)
	_pesan_sekte(pl)
	if siaga_btn:
		siaga_btn.visible = GS.boleh_siaga() and GS.alat.senjata != GS.alat.siaga
		if siaga_btn.visible: siaga_btn.text = Bus.awalan("ganti") + "Ganti ke " + D.Senjata.SENJATA[D.Senjata.jenis(GS.alat.siaga)].n
	for s: Slot in [heal_slot, qi_slot]:
		s.count = GS.item_count(s.id) if GS.item_count(s.id) > 0 else GS.item_count(s.id + "2")
		if s == heal_slot:
			s.left = GS.jeda_pil
			s.total = GS.JEDA_PIL
		s.upd()
	# waktu: 12 jam ganda Tiongkok
	var hour := World.tod * 24.0
	clock.text = "Hari %d   %02d.%02d" % [World.day, int(hour), int(fmod(hour, 1.0) * 6) * 10]
	var w := get_tree().get_first_node_in_group("weather")
	var kind: String = str(w.get("kind")) if w else "cerah"
	sky.text = "Jam %s, %s" % [HOURS[int(fmod(hour + 1.0, 24.0) / 2.0)], WEATHER.get(kind, kind).to_lower()]
	var tahun: bool = Sekte.aktif()
	kalender.visible = tahun
	if langit.size.y != (92.0 if tahun else 68.0):
		langit.size.y = 92.0 if tahun else 68.0
		langit.queue_redraw()
	if tahun: kalender.text = "Tahun %d, musim %s" % [World.day / 24 + 1, ["semi", "panas", "gugur", "dingin"][World.day / 6 % 4]]
	_quest = GS.quest_info()
	quest_box.visible = str(_quest.get("title", "")) != "" and ui.kind != "talk"      # pilihan dialog butuh sisi kanan
	quest_title.text = str(_quest.get("title", ""))
	quest_desc.text = str(_quest.get("desc", ""))
	var goal: int = int(_quest.get("goal", 0))
	quest_bar.visible = goal > 1
	quest_bar.text = "%d / %d" % [int(_quest.get("progress", 0)), goal]
	var jalan: Node = ui.get_parent().jalan
	var tg: Variant = jalan.petik()
	petik = tg != null
	if not petik: tg = _quest.get("target")
	minimap.target = tg
	quest_arrow.visible = tg is Vector2 and pl != null
	quest_dist.visible = quest_arrow.visible
	var berjalan: bool = jalan.sedang()
	quest_jalan.visible = quest_arrow.visible or berjalan
	quest_jalan.text = Bus.awalan("jalan") + ("Berhenti" if berjalan else "Jalan" if quest_bar.visible else "Jalan ke sana")      # hitungan, tombol, dan jarak harus muat sebaris
	if quest_arrow.visible:
		var to: Vector2 = tg - pl.position
		_dir = World.layar(to).angle()
		quest_dist.text = "%d langkah" % int(to.length() / World.T) if to.length() > 40 else "Sudah dekat"
		quest_arrow.queue_redraw()
	if Bus.sentuh:      # uraian dipotong secukupnya supaya tidak masuk ke ikon jurus di bawahnya
		var atas := size.y
		for s: Slot in slots: if s.visible and s.position.x + s.size.x > size.x - 400: atas = minf(atas, s.position.y)
		quest_desc.max_lines_visible = clampi(int((atas - langit.position.y - langit.size.y - 85.0 - 28.0 * quest_title.get_line_count()) / 33.0), 1, 3)      # 85 = bingkai, baris bawah, dan jarak; diukur, sebab ukuran kotaknya sendiri baru benar satu bingkai kemudian
	quest_box.reset_size()
	quest_box.position = Vector2(size.x - 400, langit.position.y + langit.size.y + 16)
	quest_box.size.x = 380
	_update_kisah()
	var sig := "%s%s%s%s" % [GS.teman, GS.pasangan, GS.hati, Art.tema]      # Art membuang gambarnya saat tema berganti
	if sig != _teman_sig:
		_teman_sig = sig
		teman_box.queue_redraw()
		teman_box.visible = GS.teman + GS.pasangan != ""
	var st := ""
	if pl:
		if pl.get("meditating"):
			var sec := full_in(pl)
			st = "Bermeditasi, Qi ×%s%s" % [("%.1f" % World.qi_density(pl.position)).replace(".", ","), "" if sec <= 0 else ", penuh ±%d.%02d" % [sec / 60, sec % 60]]
			if World.tenang(pl.position) and World.tod >= Sekte.FAJAR and World.tod < 0.5 and World.peta != "langit": st += ". Bisa tidur sesudah tengah hari"
		elif pl.get("flying"): st = "Terbang di atas pedang"
		elif World.depth_at(pl.position) > World.DEEP: st = "Berenang"
		elif berjalan: st = "Berjalan sendiri. Gerak untuk berhenti"
	state_lbl.text = st
	state_lbl.visible = st != ""
	_find_boss(pl)

## Musuh dekat, baru terluka, atau petir: jangan disela kabar maupun kejadian.
func bertarung() -> bool:
	var pl := player()
	if pl == null or GS.tribulation or pl.get("_calm") < 4.0: return true
	return get_tree().get_nodes_in_group("enemies").any(func(e: Node2D) -> bool: return float(e.get("hp")) > 0.0 and e.position.distance_to(pl.position) < 150.0)

## Kenapa pemain belum bisa tidur sekarang; "" = bisa.
func tolak_tidur() -> String:
	var pl := player()
	return "Masih ada musuh di dekatmu" if pl == null or pl.dead or bertarung() else Sekte.tolak_tidur(pl.position)

func ada_spanduk() -> bool: return is_instance_valid(_banner)

func _pesan_sekte(pl: Node2D) -> void:
	var t: Dictionary = Sekte.samar.topeng()
	samar_btn.visible = not t.is_empty() or Sekte.rintis.menyamar()
	if t.is_empty(): samar_btn.text = "Memakai topeng. Orang di sini tidak mengenalimu"
	if t: samar_btn.text = "Menyamar jadi %s%s" % [t.nama, "\nMereka meremehkanmu. %s untuk membuka topeng" % ("Ketuk" if Bus.sentuh else "Klik") if t.kisah != "" else ""]
	var a: Array = Sekte.perang.ancaman().filter(func(x: Dictionary) -> bool: return not x.tempur)      # yang sudah bertempur punya papannya sendiri
	ancam_btn.visible = not a.is_empty()
	if a:
		a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.tiba < y.tiba)
		ancam_btn.text = "%s%s" % [Sekte.perang.kalimat(a[0]), "\ndan %d pasukan lain" % (a.size() - 1) if a.size() > 1 else ""]
	dao_btn.visible = pl != null and GS.dao.poin() > 0 and not bertarung()
	if _dao_buka: _dao_buka = false; _dao_lihat = GS.dao.poin()
	if dao_btn.visible: dao_btn.text = Bus.awalan("pohon") + "%d Dao Point" % GS.dao.poin() if GS.dao.poin() == _dao_lihat else "%d Dao Point belum dipakai\n%sbuka pohon jurus" % [GS.dao.poin(), "Ketuk untuk " if Bus.sentuh else Bus.awalan("pohon")]      # sengaja ditabung: cukup satu baris
	_kabar_t -= 0.12
	if _kabar_t > 0.0: return
	kabar_btn.hide()
	if _kabar.is_empty() or pl == null or bertarung(): return
	var k: Array = ["%d kabar baru%s" % [_kabar.size(), " dari sekte dan benua" if Sekte.aktif() else ""], "dagang"] if _kabar.size() > 3 else _kabar.pop_front()
	if _kabar.size() > 3: _kabar.clear()      # menumpuk selama bertarung atau semedi: cukup diringkas
	kabar_btn.text = k[0] + "\n%sbaca semua kabar" % ("Ketuk untuk " if Bus.sentuh else Bus.awalan("kabar"))
	_warnai(kabar_btn, K.KABAR.get(k[1], K.KABAR.dunia)[1])
	kabar_btn.show()
	_kabar_t = 4.5 + minf(4.0, k[0].length() * 0.04)

## Kisah sampingan yang berjalan: satu baris tiap kisah, sebanyak yang muat.
func _update_kisah() -> void:
	_kisah_t -= 0.12
	if _kisah_t <= 0.0:
		_kisah_t = 0.6
		_kisah = GS.kisah_berjalan()
		minimap.kisah.clear()
		for k in _kisah: if k.target is Vector2: minimap.kisah.append(k.target)
		var v := kisah_box.get_child(0)
		for c in v.get_children(): v.remove_child(c); c.queue_free()
		for k in _kisah.slice(0, 3):
			var h := K.hbox(10)
			h.mouse_filter = MOUSE_FILTER_STOP
			h.mouse_default_cursor_shape = CURSOR_POINTING_HAND
			h.gui_input.connect(func(e: InputEvent) -> void:      # sama dengan kotak misi di atasnya
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and ui.kind == "" and not get_tree().paused:
					h.accept_event()
					ui.get_parent().jalan.ke_misi(k.id))
			var l := K.label(k.title, 20, K.PAPER if not k.ready else K.GOLD)
			l.size_flags_horizontal = SIZE_EXPAND_FILL
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			h.add_child(l)
			h.add_child(K.label("lapor" if k.ready else "%d/%d" % [k.progress, k.goal] if k.goal > 1 else "", 20, K.GOLD if k.ready else K.JADE))
			v.add_child(h)
		if _kisah.size() > 3: v.add_child(K.label("dan %d lagi di jurnal (%s)" % [_kisah.size() - 3, Bus.tombol("jurnal")], 18, K.MUTED))
	kisah_box.visible = not _kisah.is_empty() and ui.kind != "talk" and quest_box.position.y + quest_box.size.y < size.y - (640.0 if Bus.sentuh else 260.0)
	kisah_box.reset_size()
	kisah_box.position = Vector2(size.x - 400, quest_box.position.y + quest_box.size.y + 8 if quest_box.visible else quest_box.position.y)
	kisah_box.size.x = 380

## Potret kecil orang yang sedang ikut, atau pasangan yang menunggu.
func _draw_teman() -> void:
	var id: String = GS.teman if GS.teman != "" else GS.pasangan
	if id == "": return
	var b := teman_box
	b.draw_rect(Rect2(0, 0, 296, 84), Color(K.INK, 0.72))
	b.draw_rect(Rect2(0, 0, 4, 84), Color("ff9fc4") if id == GS.pasangan else K.JADE)
	b.draw_rect(Rect2(12, 8, 68, 68), Color("2f5148"))
	b.draw_texture_rect(K.wajah(id), Rect2(14, 10, 64, 64), false)
	b.draw_rect(Rect2(12, 8, 68, 68), K.JADE_DK, false, 2.0)
	K.text_at(b, "judul", D.NPCS[id].name, Vector2(92, 30), 24, K.PAPER)
	K.text_at(b, "isi", "Ikut berjalan" if GS.teman == id else "Menunggumu", Vector2(92, 53), 18, K.JADE if GS.teman == id else K.MUTED)
	for i in GS.HATI_MAX: K.draw_hati(b, Vector2(92 + i * 19, 62), 2.0, i < GS.hati[id])

func _update_bubble() -> void:
	var p := get_tree().get_first_node_in_group("pendamping") as Node2D
	var t: String = p.ucap if p and ui.kind == "" and not is_instance_valid(_banner) else ""      # nama peta dulu, celetukan belakangan
	bubble.visible = t != ""
	if t == "": return
	if t != _bubble_t: _bubble_t = t; bubble.queue_redraw()
	bubble.position = world_to_ui(p.position + Vector2(0, -38 - p.z)).round().clamp(Vector2(230, 150), size - Vector2(230, 140))
	var r := _kotak_bubble()
	r = Rect2(r.position + bubble.position, r.size + Vector2(0, 14)).grow(4)
	if prompt.visible and r.intersects(_kotak_prompt()): bubble.position.y -= r.end.y - _kotak_prompt().position.y      # petunjuk tombol selalu terbaca

func _kotak_bubble() -> Rect2:
	var s := K.font().get_multiline_string_size(_bubble_t, HORIZONTAL_ALIGNMENT_CENTER, 400, 21)
	var w := minf(s.x, 400.0)
	return Rect2(-w * 0.5 - 16, -s.y - 26, w + 32, s.y + 16)

func _draw_bubble() -> void:
	var f := K.font()
	var r := _kotak_bubble()
	var w := r.size.x - 32.0
	bubble.draw_rect(r.grow(3), K.INK)
	bubble.draw_rect(r, K.PAPER)
	bubble.draw_colored_polygon(PackedVector2Array([Vector2(-12, -13), Vector2(12, -13), Vector2(0, 3)]), K.INK)
	bubble.draw_colored_polygon(PackedVector2Array([Vector2(-8, -14), Vector2(8, -14), Vector2(0, -3)]), K.PAPER)
	bubble.draw_multiline_string(f, Vector2(-w * 0.5, r.position.y + 8 + f.get_ascent(21)), _bubble_t, HORIZONTAL_ALIGNMENT_CENTER, w + 1, 21, -1, K.INK)

## Detik meditasi sampai kultivasi penuh di tempat ini.
func full_in(pl: Node2D) -> int:
	return 0 if GS.stage >= GS.MAX_STAGE else ceili(maxf(0.0, GS.xp_need() - GS.xp) / GS.meditation_rate(World.qi_density(pl.position)))

func _find_boss(pl: Node2D) -> void:
	var best: Node2D
	if pl:
		var bd := 420.0
		for e in get_tree().get_nodes_in_group("enemies"):
			if e.get("is_boss") and float(e.get("hp")) > 0.0 and e.position.distance_to(pl.position) < bd:
				bd = e.position.distance_to(pl.position); best = e
	if best and best != _boss_ref:
		boss_name.text = "%s  ·  Lv %d" % [D.ENEMIES.get(best.get("kind"), {}).get("name", best.get("kind")), int(best.get("level"))]
		boss_bar.ghost = 1.0
	_boss_ref = best
	boss_box.visible = best != null

## Judul besar yang lewat sebentar tanpa menghentikan permainan.
func banner(title: String, sub: String) -> void:
	if is_instance_valid(_banner): _banner.queue_free()
	var v := K.vbox(0)
	_banner = v
	_place(v, self, PRESET_CENTER_TOP, Vector2(-450, 190), Vector2(900, 130))
	for p in [[title, 58, K.GOLD, "judul"], [sub, 26, K.PAPER, "isi"]]:
		var l := K.label(p[0], p[1], p[2], p[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_outline_color", K.INK)
		l.add_theme_constant_override("outline_size", 14)
		v.add_child(l)
	v.modulate.a = 0.0
	var t := v.create_tween()
	t.tween_property(v, "modulate:a", 1.0, 0.25)
	t.tween_interval(2.2)
	t.tween_property(v, "modulate:a", 0.0, 0.7)
	t.tween_callback(v.queue_free)

const HARVEST_LABEL := {"herb": "Petik", "lotus": "Petik", "flame": "Petik", "ore": "Tambang"}
func _update_prompt(pl: Node2D) -> void:
	var txt := ""
	var at := Vector2.ZERO
	var bd := 34.0
	var kantuk: bool = pl and ui.kind == "" and not get_tree().paused and pl.meditating and tolak_tidur() == ""
	if kantuk:
		txt = "Tidur sampai pagi"
		at = pl.position + Vector2(0, -44)
	elif pl and ui.kind == "" and not get_tree().paused:
		var n: Dictionary = GS.npc_dekat(pl.position)
		if n: txt = "Bicara dengan " + str(D.NPCS.get(n.id, {}).get("name", n.id)); at = n.pos + Vector2(0, -40)
		if txt == "" and World.gerbang != Vector2.ZERO and pl.position.distance_to(World.gerbang) < 44.0:
			txt = "Naik Cloud Boat" if GS.peta_terbuka("lentera") else "Perahu Boss Qian (rusak)"
			at = World.gerbang + Vector2(0, -40)
		if txt == "":
			var t := World.tile(pl.position)
			bd = 26.0
			for y in range(t.y - 1, t.y + 2):
				for x in range(t.x - 1, t.x + 2):
					if x < 0 or y < 0 or x >= World.N or y >= World.N: continue
					var o := World.obj[y * World.N + x]
					if not World.HARVEST.has(o): continue
					var c := World.center(Vector2i(x, y))
					var d := pl.position.distance_to(c)
					if d < bd:
						bd = d; at = c + Vector2(0, -16)
						var id: String = World.HARVEST[o]
						txt = "%s %s" % [HARVEST_LABEL[id], D.ITEMS.get(id, {}).get("name", id)]
	gedung = {}
	if txt == "" and pl and ui.kind == "" and World.peta == D.Wil.RUMAH and not get_tree().paused:
		bd = 20.0
		for b: Dictionary in World.buildings:
			if not b.has("no"): continue
			var r := Rect2(b.tapak.position * World.T, b.tapak.size * World.T)
			var d := pl.position.distance_to(pl.position.clamp(r.position, r.end))
			if d >= bd: continue
			bd = d
			gedung = Sekte.bangunan.satu(b.no)
			at = pl.position + Vector2(0, -44)
		if not gedung.is_empty(): txt = ("Buka " if gedung.lv > 0 else "Lihat pembangunan ") + Sekte.bangunan.nama(gedung)
	titik = ["tidur"] if kantuk else []
	if txt == "" and pl and ui.kind == "" and not get_tree().paused:
		bd = 44.0
		for k: String in World.tempat:
			if not _titik_buka(k) or not World.tempat[k] is Vector2 or pl.position.distance_to(World.tempat[k]) >= bd: continue
			bd = pl.position.distance_to(World.tempat[k])
			at = World.tempat[k] + Vector2(0, -40)
			titik = ["rintis", k.trim_prefix("rintis_")] if k.begins_with("rintis_") else [{"papan": "pesanan"}.get(k, k), World.peta]
			txt = {"pasar": "Lihat pasar", "papan": "Baca papan pesanan"}.get(k, "Urus " + Sekte.rintis.nama(k.trim_prefix("rintis_")) if k.begins_with("rintis_") else "")
	prompt.visible = txt != ""
	if txt == "": return
	prompt.position = (world_to_ui(at) + Vector2(0, sin(Time.get_ticks_msec() * 0.005) * 3.0)).round()
	if txt != prompt_text: prompt_text = txt; prompt.queue_redraw()

## Kota benua sudah punya pedagang dan papannya sendiri, jadi hanya tempat di pulau.
func _titik_buka(k: String) -> bool:
	return Sekte.rintis.terbuka("bangun") if k.begins_with("rintis_") else k in ["pasar", "papan"] and D.Wil.PULAU.has(World.peta) and Sekte.dagang()

func world_to_ui(p: Vector2) -> Vector2:
	var vp := player().get_viewport()
	var c := vp.get_parent() as SubViewportContainer
	return vp.get_canvas_transform() * p * (float(c.stretch_shrink) if c else 1.0) - global_position
