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
var _tirai: ColorRect            # kilat dan gelap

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
	h.add_child(_nama); h.add_child(_gelar)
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
		if b.has("pilih"): return _tawarkan(b.pilih)
		GS.terap(b)
		if b.has("gambar"): _ganti_gambar(b.gambar)
		if b.has("musik"): Sfx.adegan = b.musik
		if b.has("efek"): _efek(b.efek)
		if b.has("t"): return _tampil(b)
	_tutup()

func _tampil(b: Dictionary) -> void:
	b = b.duplicate()      # naskah const hanya bisa dibaca
	_baris = b
	var w: String = b.get("w", _id)
	b.w = w
	var n: Dictionary = {"name": "Kau", "title": GS.stage_name()} if w == "kau" else D.NPCS.get(w, D.ENEMIES.get(w, {}))
	_nama.text = str(n.get("name", w.capitalize())).get_slice(",", 0)
	_gelar.text = n.get("title", "")
	_text.add_theme_color_override("font_color", K.PAPER if w != "" else Color("b9d6c8"))
	_text.get_parent().offset_left = 336 if w != "" else 90
	_text.text = b.t
	_text.visible_characters = 0
	_shown = 0.0
	_more.text = ""
	frame.queue_redraw()

func _process(dt: float) -> void:
	if _text.visible_characters < 0: return
	_shown += dt * 55.0
	_text.visible_characters = int(_shown)
	if _shown >= _text.text.length(): _line_done()

func _line_done() -> void:
	_text.visible_characters = -1
	if not _antre.is_empty() and _antre[0] is Dictionary and _antre[0].has("pilih"): _maju()
	elif not _antre.is_empty() or GS.tunda != "" or _id == "": _more.text = "Lanjut (E)"
	else: _tutup()

## Pilihan jawaban. Yang syaratnya belum terpenuhi tetap terlihat bila punya "hati", supaya pemain tahu jalan itu ada.
func _tawarkan(opsi: Array) -> void:
	_memilih = true
	_more.text = ""
	if _text.visible_characters >= 0: _text.visible_characters = -1
	for o: Dictionary in opsi:
		var ya := GS.syarat(o.get("jika", ""))
		if not ya and not "hati:" in o.jika: continue
		var b := K.button(o.t if ya else o.t + "   (belum cukup dekat)", func() -> void: _pilih(o))
		b.disabled = not ya
		b.focus_mode = FOCUS_ALL if ya else FOCUS_NONE
		b.custom_minimum_size.y = 60
		b.mouse_entered.connect(func() -> void: if not b.disabled: b.grab_focus())
		_choices.add_child(b)
	for b in _choices.get_children():
		if not b.disabled:
			b.grab_focus()
			break

func _pilih(o: Dictionary) -> void:
	_memilih = false
	for c in _choices.get_children(): _choices.remove_child(c); c.queue_free()
	Sfx.play("click")
	GS.terap(o)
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
	if LAYANAN.has(n.get("role", "")):
		var s: Array = LAYANAN[n.role]
		_aksi.add_child(K.button(s[0], func() -> void: ui.open(s[1], _id), true))
	if GS.hati.has(_id) and GS.hadiah.get(_id, 0) != World.day: _aksi.add_child(K.button("Beri hadiah", func() -> void: ui.open("hadiah", _id)))
	if GS.boleh_ajak(_id):
		var ikut: bool = GS.teman == _id
		_aksi.add_child(K.button("Tunggu di sini" if ikut else "Ikut aku", func() -> void:
			GS.ajak("" if ikut else _id)
			ui.close()))
	_aksi.add_child(K.button("Pamit", ui.close))
	for b in _aksi.get_children(): b.custom_minimum_size.x = 220
	_aksi.get_child(0).grab_focus()

## Dipanggil ui.gd untuk E/Enter/Spasi/klik selama belum sampai pilihan. true = dipakai.
func advance() -> bool:
	if _memilih or _selesai: return false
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
