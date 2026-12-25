extends Control
## Dialog dan adegan cerita. arg = {id, lines}; bentuk baris: CERITA.md. Dibuka ui.gd dengan kind "talk".
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const RAUT := ["biasa", "senyum", "sedih", "marah", "kaget"]
const LAYANAN := {"racik": ["Racik pil", "craft"], "toko": ["Lihat dagangan", "shop"], "jurus": ["Buka rak kitab", "learn"]}

var ui: Node
var kind := ""
var arg: Variant
var frame: Control
var _id := ""
var _antre: Array = []          # baris yang belum dimainkan; cabang disisipkan di depan
var _baris := {}                # baris yang sedang tampil
var _shown := 0.0
var _memilih := false
var _selesai := false
var _nama: Label
var _gelar: Label
var _text: Label
var _more: Label
var _choices: VBoxContainer
var _aksi: HBoxContainer
var _cg: TextureRect
var _fokus: Control              # tombol terakhir yang dipegang, untuk dikembalikan bila fokus lepas
var _tirai: ColorRect            # kilat dan gelap
var _lihat: Button               # pembuka riwayat
var _riwayat: ScrollContainer    # null = tertutup
const RIWAYAT := 60

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	_id = str(arg.id)
	_antre = (arg.lines as Array).duplicate()
	if _antre.is_empty(): _antre = ["..."]
	_cg = TextureRect.new()
	_cg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_cg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cg.mouse_filter = MOUSE_FILTER_IGNORE
	_cg.modulate.a = 0.0
	add_child(_cg)
	_tirai = ColorRect.new()
	_tirai.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_tirai.mouse_filter = MOUSE_FILTER_IGNORE
	_tirai.color = Color.TRANSPARENT
	add_child(_tirai)
	frame = Control.new()
	add_child(frame)
	frame.set_anchors_preset(PRESET_CENTER_BOTTOM)
	frame.offset_left = -780; frame.offset_right = 780; frame.offset_top = -390; frame.offset_bottom = -50
	frame.mouse_filter = MOUSE_FILTER_PASS
	frame.draw.connect(_gambar_bingkai)
	var v := K.vbox(8)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.offset_left = 336; v.offset_right = -44; v.offset_top = 34; v.offset_bottom = -34
	frame.add_child(v)
	var h := K.hbox(16)
	_nama = K.label("", 36, K.GOLD, "judul")
	_gelar = K.label("", 22, K.MUTED)
	_gelar.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(_nama); h.add_child(_gelar); h.add_child(K.gap())
	_lihat = K.button(Bus.awalan("jurnal") + "Riwayat", _buka_riwayat)
	_lihat.focus_mode = FOCUS_NONE
	_lihat.add_theme_font_size_override("font_size", 20)
	h.add_child(_lihat)
	v.add_child(h)
	_text = K.para("", 28)
	_text.size_flags_vertical = SIZE_EXPAND_FILL
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	v.add_child(_text)
	_more = K.label("", 22, K.JADE)
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_more)
	_aksi = K.hbox(14)
	_aksi.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(_aksi)
	_choices = K.vbox(12)
	add_child(_choices)
	_choices.set_anchors_preset(PRESET_CENTER_BOTTOM)
	_choices.offset_left = -444; _choices.offset_right = 736; _choices.offset_top = -420; _choices.offset_bottom = -410
	_choices.grow_vertical = GROW_DIRECTION_BEGIN
	_maju()

func _exit_tree() -> void: Sfx.adegan = ""

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.05, 0.35))

func _gambar_bingkai() -> void:
	K.draw_frame(frame, Rect2(Vector2.ZERO, frame.size))
	var w: String = _baris.get("w", "")
	if w == "": return
	var r := Rect2(36, 36, 268, 268)
	frame.draw_rect(r, Color("2f5148"))
	frame.draw_circle(r.get_center() + Vector2(0, -10), 104, Color("55806f"))
	var into := Rect2(r.position + Vector2(6, 6), Vector2(256, 256))
	if Art.has("wajah_" + w):
		frame.draw_texture_rect_region(Art.tex("wajah_" + w), into, Rect2(maxi(0, RAUT.find(_baris.get("r", "biasa"))) * 64, 0, 64, 64))
	else:      # setengah badan atas dari sprite 24x32
		frame.draw_texture_rect_region(Art.tex("player" if w == "kau" else D.NPCS.get(w, {}).get("art", "npc_" + w), Vector2i(48, 32)), into, Rect2(0, 0, 24, 24))
	frame.draw_rect(r, K.JADE, false, 3.0)

# ---------- memutar baris ----------
func _maju() -> void:
	while not _antre.is_empty():
		var b: Variant = _antre.pop_front()
		if b is String: b = {"w": _id, "t": b}
		if b.has("jika"):
			var ya := GS.syarat(b.jika)
			if b.has("isi"):
				_antre = (b.isi if ya else b.get("lain", [])) + _antre
				continue
			if not ya: continue
		if b.has("pilih"):
			if _tawarkan(b.pilih): return
			continue
		_terap(b)
		if b.has("gambar"): _ganti_gambar(b.gambar)
		if b.has("musik"): Sfx.adegan = b.musik
		if b.has("efek"): _efek(b.efek)
		if b.has("t"): return _tampil(b)
	_tutup()

## GS.terap ditambah tanda hati di potret bila perasaan seseorang bergeser.
func _terap(e: Dictionary) -> void:
	var was: Dictionary = GS.hati.duplicate()
	GS.terap(e)
	for k: String in was:
		var d: int = GS.hati[k] - was[k]
		if d == 0: continue
		if d > 0 and Sfx._streams.has("hati"): Sfx.play("hati")
		for i in absi(d): _hati_naik(i, d > 0)

func _hati_naik(i: int, naik: bool) -> void:
	var c := K.hati(1 if naik else 0, 1, 6.0)
	c.position = Vector2(120 + i * 62, 60)
	c.modulate.a = 0.0
	frame.add_child(c)
	var t := c.create_tween()
	t.tween_interval(i * 0.12)
	t.tween_property(c, "modulate:a", 1.0, 0.1)
	t.parallel().tween_property(c, "position:y", -50.0 if naik else 130.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "modulate:a", 0.0, 0.35)
	t.tween_callback(c.queue_free)

func _tampil(b: Dictionary) -> void:
	var w: String = b.get("w", _id)
	_baris = {"w": w, "r": b.get("r", "biasa")}
	var n: Dictionary = {"name": "Kamu", "title": GS.stage_name()} if w == "kau" else D.NPCS.get(w, D.ENEMIES.get(w, {}))
	_nama.text = str(n.get("name", w.capitalize())).get_slice(",", 0)
	_gelar.text = n.get("title", "")
	_text.add_theme_color_override("font_color", K.PAPER if w != "" else Color("b9d6c8"))
	_text.get_parent().offset_left = 336 if w != "" else 90
	_text.text = Bus.isi_tombol(b.t)
	_catat(_nama.text if w != "" else "", _text.text, false)
	_text.visible_characters = 0
	_shown = 0.0
	_more.text = ""
	frame.queue_redraw()

func _process(dt: float) -> void:
	if _riwayat: return
	if _memilih or _selesai:
		var f := get_viewport().gui_get_focus_owner()
		if f and is_ancestor_of(f): _fokus = f
		elif is_instance_valid(_fokus) and _fokus.is_inside_tree(): _fokus.grab_focus()
	if _text.visible_characters < 0: return
	_shown += dt * 55.0
	_text.visible_characters = int(_shown)
	if _shown >= _text.text.length(): _line_done()

func _line_done() -> void:
	_text.visible_characters = -1
	if not _antre.is_empty() and _antre[0] is Dictionary and _antre[0].has("pilih"): _maju()
	elif not _antre.is_empty() or GS.tunda != "" or _id == "": _more.text = "Ketuk untuk lanjut" if Bus.sentuh else "%s  lanjut      %s  percepat" % [Bus.tombol("interact"), Bus.tombol("menu")]
	else: _tutup()

## Pilihan jawaban. Yang syaratnya belum terpenuhi tetap terlihat bila punya "hati", supaya pemain tahu jalan itu ada.
## false = tidak satu pun bisa dipilih; adegan diteruskan supaya tidak buntu.
func _tawarkan(opsi: Array) -> bool:
	if not opsi.any(func(o: Dictionary) -> bool: return GS.syarat(o.get("jika", ""))): return false
	_memilih = true
	_more.text = ""
	if _text.visible_characters >= 0: _text.visible_characters = -1
	for o: Dictionary in opsi:
		var ya := GS.syarat(o.get("jika", ""))
		if not ya and not "hati:" in o.jika: continue
		var t: String = o.t if ya else o.t + _kurang_hati(o.jika)
		var b := K.button(t, func() -> void: _pilih(o))
		_choices.add_child(b)      # sebelum gaya dibaca: tema diwariskan dari induk
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for k in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:      # ruang untuk nomor
			var st: StyleBox = b.get_theme_stylebox(k).duplicate()
			st.content_margin_left = 64
			b.add_theme_stylebox_override(k, st)
		var no := K.label(str(_choices.get_child_count()), 22, K.GOLD if ya else K.MUTED)
		no.add_theme_color_override("font_outline_color", K.INK)
		no.add_theme_constant_override("outline_size", 8)
		no.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE)
		no.offset_left = 26
		no.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(no)
		b.disabled = not ya
		b.focus_mode = FOCUS_ALL if ya else FOCUS_NONE
		var baris := ceili(K.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x / 1030.0)      # lebar isi 1094, sisakan untuk pemenggalan kata
		b.custom_minimum_size.y = 28 + 34 * baris
		b.mouse_entered.connect(func() -> void: if not b.disabled: b.grab_focus())
	for b in _choices.get_children():
		if not b.disabled:
			b.grab_focus()
			break
	return true

func _kurang_hati(jika: String) -> String:
	for s: String in jika.split(" & "):
		var b := s.split(":")
		if b[0] == "hati" and not GS.syarat(s): return "   (kalian belum cukup dekat: %d dari %s hati)" % [GS.hati.get(b[1], 0), b[2]]
	return "   (belum bisa sekarang)"

# ---------- riwayat ----------
func _catat(n: String, t: String, pilihan: bool) -> void:
	ui.riwayat.append([n, t, pilihan])
	if ui.riwayat.size() > RIWAYAT: ui.riwayat.pop_front()

func _buka_riwayat() -> void:
	Sfx.play("page")
	var latar := ColorRect.new()
	latar.color = Color(0.02, 0.04, 0.05, 0.6)
	latar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(latar)
	ui.hud.toasts.hide()      # pesan HUD melayang di atas panel dan menutupi tulisannya
	latar.tree_exited.connect(ui.hud.toasts.show)
	var f := Control.new()
	latar.add_child(f)
	f.set_anchors_preset(PRESET_CENTER)
	f.offset_left = -700; f.offset_right = 700; f.offset_top = -460; f.offset_bottom = 460
	f.draw.connect(func() -> void: K.draw_frame(f, Rect2(Vector2.ZERO, f.size)))
	var v := K.vbox(16)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 44)
	f.add_child(v)
	var h := K.hbox(18)
	h.add_child(K.label("Riwayat", 40, K.PAPER, "judul"))
	h.add_child(K.gap())
	var x := K.button(Bus.awalan("menu") + "Tutup", _tutup_riwayat)
	x.focus_mode = FOCUS_NONE
	h.add_child(x)
	v.add_child(h)
	_riwayat = ScrollContainer.new()
	_riwayat.size_flags_vertical = SIZE_EXPAND_FILL
	_riwayat.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_riwayat)
	var isi := K.vbox(14)
	isi.size_flags_horizontal = SIZE_EXPAND_FILL
	_riwayat.add_child(isi)
	for b: Array in ui.riwayat:
		var r := K.hbox(20)
		var n := K.para(b[0], 23, K.JADE if b[2] else K.GOLD)
		n.size_flags_horizontal = SIZE_FILL
		n.size_flags_vertical = SIZE_SHRINK_BEGIN
		n.custom_minimum_size.x = 220
		r.add_child(n)
		r.add_child(K.para(b[1], 24, K.JADE if b[2] else K.PAPER if b[0] != "" else Color("b9d6c8")))
		isi.add_child(r)
	v.add_child(K.label("Geser ke atas atau bawah untuk menggulir" if Bus.sentuh else "%s %s atau roda tetikus untuk menggulir" % [Bus.tombol("up"), Bus.tombol("down")], 20, K.MUTED))
	var bilah := _riwayat.get_v_scroll_bar()
	bilah.changed.connect(func() -> void: bilah.value = bilah.max_value)      # tinggi teks baru diketahui sesudah ditata; mulai dari yang terbaru

func _tutup_riwayat() -> void:
	Sfx.play("ui_close")
	_riwayat.get_parent().get_parent().get_parent().queue_free()
	_riwayat = null

## true = peristiwa ini milik riwayat dan tidak boleh sampai ke dialog di belakangnya.
func _input_riwayat(e: InputEvent) -> bool:
	if not e.is_pressed(): return false
	if e is InputEventMouseButton: return _klik_lihat(e)
	if _riwayat == null:
		if e.is_echo() or not e.is_action("jurnal"): return false
		_buka_riwayat()
		return true
	if e.is_action("ui_up"): _riwayat.scroll_vertical -= 120
	elif e.is_action("ui_down"): _riwayat.scroll_vertical += 120
	elif e.is_action("ui_page_up"): _riwayat.scroll_vertical -= 600
	elif e.is_action("ui_page_down"): _riwayat.scroll_vertical += 600
	elif not e.is_echo() and ["menu", "jurnal", "ui_accept", "interact"].any(func(a: String) -> bool: return e.is_action(a)): _tutup_riwayat()
	return not (e is InputEventKey and e.keycode == KEY_F11)

## Klik di mana pun meneruskan dialog lewat ui.gd, jadi tombol ini harus ditangkap lebih dulu.
func _klik_lihat(e: InputEventMouseButton) -> bool:
	if _riwayat or e.button_index != MOUSE_BUTTON_LEFT or not Rect2(Vector2.ZERO, _lihat.size).has_point(_lihat.make_input_local(e).position): return false
	_buka_riwayat()
	return true

## Angka memilih langsung.
func _input(e: InputEvent) -> void:
	if _input_riwayat(e): return get_viewport().set_input_as_handled()
	if not _memilih or not e is InputEventKey or not e.pressed or e.echo: return
	var i: int = e.physical_keycode - KEY_1
	if i < 0 or i >= _choices.get_child_count() or _choices.get_child(i).disabled: return
	get_viewport().set_input_as_handled()
	_choices.get_child(i).pressed.emit()

func _pilih(o: Dictionary) -> void:
	_memilih = false
	_catat("Pilihanmu", o.t, true)
	for c in _choices.get_children(): _choices.remove_child(c); c.queue_free()
	_terap(o)
	_antre = o.get("isi", []) + _antre
	_maju()

## Habis: layanan warga, hadiah, ajakan; atau langsung tutup bila ini adegan cerita.
func _tutup() -> void:
	if _selesai: return
	_selesai = true
	if GS.tunda != "" or _id == "":
		GS.adegan_habis()
		ui.close()
		return
	_more.hide()
	var n: Dictionary = D.NPCS.get(_id, {})
	for s: Array in _layanan(n.get("role", "")): _aksi.add_child(K.button(s[0], func() -> void: ui.open(s[1], s[2]), _aksi.get_child_count() == 0))
	if GS.hati.has(_id) and GS.hadiah.get(_id, 0) != World.day: _aksi.add_child(K.button("Beri hadiah", func() -> void: ui.open("hadiah", _id)))
	if GS.boleh_ajak(_id):
		var ikut: bool = GS.teman == _id
		_aksi.add_child(K.button("Tunggu di sini" if ikut else "Ikut aku", func() -> void:
			GS.ajak("" if ikut else _id)
			ui.close()))
	_aksi.add_child(K.button("Pamit", ui.close))
	for b in _aksi.get_children(): b.custom_minimum_size.x = 220
	_aksi.get_child(0).grab_focus()

## [[tulisan tombol, layar, arg]]. Pedagang kota benua melayani pasar kotanya, perajinnya juga menempa.
func _layanan(role: String) -> Array:
	if not LAYANAN.has(role): return []
	if role == "toko" and D.Wil.ada(World.peta) and D.Wil.kota(World.peta): return [["Lihat pasar", "pasar", World.peta], ["Gelar lapak", "lapak", World.peta]]
	var out := [LAYANAN[role] + [_id]]
	if role == "toko" and D.Wil.PULAU.has(World.peta) and Sekte.dagang(): out = [["Lihat pasar", "pasar", World.peta], ["Gelar lapak", "lapak", World.peta]] + out
	if role == "racik" and D.Wil.ada(World.peta): out.append(["Tempa senjata", "shop", _id])
	return out

## Dipanggil ui.gd untuk E/Enter/Spasi/klik selama belum sampai pilihan. true = dipakai.
func advance() -> bool:
	if _memilih or _selesai or _riwayat: return false
	Sfx.play("click")
	if _text.visible_characters >= 0: _line_done()
	else: _maju()
	return true

## Esc: percepat sampai pilihan berikutnya atau akhir. false = sudah di akhir, boleh ditutup.
func lewati() -> bool:
	if _selesai: return false
	if _memilih: return GS.tunda != ""      # adegan cerita harus dijawab; obrolan biasa boleh ditinggal
	var n := 0
	while not _memilih and not _selesai and n < 500:
		_text.visible_characters = -1
		_maju()
		n += 1
	return true

func _ganti_gambar(n: String) -> void:
	var ada := n != "" and Art.has(n)
	if ada: _cg.texture = Art.tex(n)
	create_tween().tween_property(_cg, "modulate:a", 1.0 if ada else 0.0, 0.7)

func _efek(e: String) -> void:
	var lembut: bool = Engine.get_meta("kurangi_efek", false)
	match e:
		"kilat":
			Sfx.play("thunder")
			_tirai.color = Color(1, 1, 1, 0.25 if lembut else 0.9)
			create_tween().tween_property(_tirai, "color:a", 0.0, 0.8)
		"gelap":
			_tirai.color = Color(0, 0, 0, 1)
			create_tween().tween_property(_tirai, "color:a", 0.0, 1.6)
		"guncang":
			Sfx.play("quake")
			if lembut: return
			var t := create_tween()
			for i in 12: t.tween_property(self, "position", Vector2(randf_range(-10, 10), randf_range(-8, 8)) * (1.0 - i / 12.0), 0.05)
			t.tween_property(self, "position", Vector2.ZERO, 0.05)
