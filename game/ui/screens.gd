extends Control
## Layar penuh: title, roots, settings, menu (jeda), loading, dead, ascend, ending, bab. ui.gd membuat satu contoh tiap kali dibuka.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const ROOTS := {
	"api": ["火", "Fire Root", "Mulai dengan Fireball. Ledakannya menyulut rumput dan hutan, dan api menjalar mengikuti angin.", "Terkuat di padang kering. Lemah saat hujan."],
	"es": ["冰", "Ice Root", "Mulai dengan Frost Palm. Musuh membeku di tempat, permukaan air berubah jadi jalan licin.", "Mengendalikan medan. Cocok bila suka bertarung tenang."],
	"petir": ["雷", "Thunder Root", "Mulai dengan Heavenly Thunder. Kerusakan terbesar, dan merambat lewat air ke semua yang ada di dalamnya.", "Sangat kuat, boros Qi. Jangan berdiri di air."],
	"angin": ["風", "Wind Root", "Mulai dengan Gale Slash. Menembus barisan, mendorong musuh, dan membesarkan api.", "Cepat dan murah. Jaga jarak, terus bergerak."],
	"tanah": ["土", "Earth Root", "Mulai dengan Earth Wall. Batu yang menahan musuh dan membelokkan arus banjir.", "Paling aman bertahan. Lebih sabar saat menyerang."],
}
## Ranah sesudah ini kalimatnya di logic/sekte/data/ranah.gd.
const REALM_TEXT := [
	"",
	"Fondasi di tubuhmu sudah kokoh. Mulai sekarang Qi-mu punya tempat menetap.",
	"Inti emas menyala di bawah pusarmu, hangat seperti matahari kecil.",
	"Jiwamu lahir untuk kedua kalinya. Sekarang kamu bisa melihat yang dulu tidak kelihatan.",
	"Langit mengujimu sembilan kali, dan kamu lulus semuanya.",
	"Kamu sudah berdamai dengan kekosongan. Tidak ada lagi yang perlu kamu takuti.",
	"Umurmu tidak ada batasnya lagi. Tapi orang rumah tetap tanya kamu pulang jam berapa.",
]
var ui: Node
var kind := ""
var arg: Variant
var first: Control
var armed := ""   # akar yang menunggu tekan kedua
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	call("_" + kind)
	if first: K.focus(first)

func _process(dt: float) -> void:
	_t += dt
	if kind in ["ascend", "title", "roots", "settings", "bab"]: queue_redraw()
	if kind == "bab" and _t > 5.0: _tutup_bab()

func _draw() -> void:
	match kind:
		"title", "roots": _draw_title()
		"settings" when not ui.playing: _draw_title()
		"loading": draw_rect(Rect2(Vector2.ZERO, size), K.INK)
		"dead": draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.02, 0.02, 0.78))
		"ascend": _draw_ascend()
		"bab": _draw_bab()
		"ending": draw_rect(Rect2(Vector2.ZERO, size), Color(K.INK, 0.90))
		_: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.05, 0.66))

func _col(at: Rect2, gap := 12) -> VBoxContainer:
	var v := K.vbox(gap)
	add_child(v)
	v.set_anchors_preset(PRESET_CENTER)
	v.offset_left = at.position.x; v.offset_top = at.position.y
	v.offset_right = at.end.x; v.offset_bottom = at.end.y
	return v

# ---------- judul ----------
func _draw_title() -> void:
	var t := Art.tex("title", Vector2i(480, 270))
	var s := maxf(size.x / 480.0, size.y / 270.0)
	draw_texture_rect(t, Rect2((size - Vector2(480, 270) * s) * 0.5, Vector2(480, 270) * s), false)
	if kind != "title":
		draw_rect(Rect2(Vector2.ZERO, size), Color(K.INK, 0.72))
		return
	for i in 26:   # kelopak persik hanyut
		var sp := 26.0 + (i * 37 % 40)
		var x := fposmod(i * 173.0 + _t * sp * 1.6, size.x + 80) - 40
		var y := fposmod(i * 97.0 + _t * sp + sin(_t * 0.9 + i) * 26.0, size.y + 40) - 20
		draw_rect(Rect2((Vector2(x, y) / 4).floor() * 4, Vector2(8, 4) if fposmod(_t * 1.3 + i, 2.0) < 1.0 else Vector2(4, 8)), Color(0.95, 0.68, 0.74, 0.85))

func _title() -> void:
	var v := K.vbox(0)
	add_child(v)
	v.set_anchors_preset(PRESET_TOP_LEFT)
	v.offset_left = 96; v.offset_top = 64
	var h := K.hbox(26)
	h.add_child(K.seal("修", 96))
	var l := K.label("Jalan Kultivator", 100, K.PAPER, "judul")
	h.add_child(l)
	v.add_child(h)
	var sub := K.label("Laut terus naik, sekte tinggal berlima, dan kamu murid barunya.", 26)
	v.add_child(sub)
	for x in [l, sub]:
		x.add_theme_color_override("font_outline_color", K.INK)
		x.add_theme_constant_override("outline_size", 20 if x == l else 10)
	var row := K.hbox(22)
	add_child(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_preset(PRESET_BOTTOM_WIDE)
	row.offset_left = 0; row.offset_right = 0; row.offset_top = -112; row.offset_bottom = -40
	var saved: bool = GS.has_save()
	if saved: row.add_child(K.button("Lanjutkan", ui.continue_game, true))
	row.add_child(K.button("Perjalanan baru", func(): ui.open("roots"), not saved))
	row.add_child(K.button("Pengaturan", func(): ui.open("settings", null, "title")))
	row.add_child(K.button("Keluar", func(): get_tree().quit()))
	first = row.get_child(0)
	for b in row.get_children():
		b.custom_minimum_size = Vector2(300, 72)
		b.add_theme_font_override("font", K.font("judul"))
		b.add_theme_font_size_override("font_size", 32)

# ---------- akar roh ----------
func _roots() -> void:
	var v := _col(Rect2(-860, -470, 1720, 940), 22)
	var t := K.label("Pilih akar rohmu", 60, K.PAPER, "judul")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var warn := "Akar menentukan jurus pertamamu dan jurus mana yang paling kuat. Empat jurus lain tetap bisa dipelajari."
	var saved: bool = GS.has_save()
	if saved: warn += "\nSimpanan lama akan tertimpa."
	var s := K.para(warn, 24)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var row := K.hbox(20)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(row)
	for id in ROOTS:
		var r: Array = ROOTS[id]
		var col: Color = K.EL_COLOR[id]
		var b := K.button("", func():
			if saved and armed != id:      # simpanan lama hilang: minta tekan dua kali
				armed = id
				s.text = "Tekan %s sekali lagi untuk memulai.\nSimpanan lamamu akan hilang." % r[1]
				s.add_theme_color_override("font_color", Color("ff8a70"))
				Sfx.play("denied")
				return
			ui.begin(id))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.size_flags_vertical = SIZE_EXPAND_FILL
		b.tooltip_text = ""
		b.add_theme_stylebox_override("normal", K.box(Color(K.INK, 0.94), Color(col, 0.55), 3))
		b.add_theme_stylebox_override("hover", K.box(K.INK2, col, 5))
		b.mouse_entered.connect(b.grab_focus)
		var c := K.vbox(14)
		c.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 24)
		var han := K.label(r[0], 128, col, "segel")
		han.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(han)
		var n := K.label(r[1], 36, K.PAPER, "judul")
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(n)
		c.add_child(K.pic(K.icon(id), Vector2(72, 72)))
		c.add_child(K.para(r[2], 23))
		c.add_child(K.gap())
		c.add_child(K.para(r[3], 21, col))
		b.add_child(c)
		b.focus_entered.connect(func(): b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover")))
		b.focus_exited.connect(func(): b.add_theme_stylebox_override("normal", K.box(Color(K.INK, 0.94), Color(col, 0.55), 3)))
		row.add_child(b)
		if first == null: first = b
	var foot := K.hbox(20)
	foot.add_child(K.button("Kembali", ui.close))
	foot.add_child(K.gap())
	var hint := K.label("Panah kiri/kanan memilih, Enter memulai", 22, K.MUTED)
	foot.add_child(hint)
	v.add_child(foot)

func _loading() -> void:
	var v := _col(Rect2(-500, -120, 1000, 240), 16)
	var t := K.label(str(arg), 48, K.PAPER, "judul")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var tip: String = ["Petir merambat di air. Lihat dulu kakimu berdiri di mana.", "Bermeditasi di dekat spirit vein jauh lebih cepat, apalagi malam hari.",
		"Hujan memadamkan api. Angin membesarkannya.", "Air yang dibekukan bisa diseberangi, asal tidak buru-buru.",
		"Earth Wall bisa membelokkan sungai."].pick_random()
	var l := K.para(tip, 26, K.JADE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)

# ---------- jeda & pengaturan ----------
func _framed(sz: Vector2, title: String, ch: String) -> VBoxContainer:
	var f := Control.new()
	f.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(f)
	f.set_anchors_preset(PRESET_CENTER)
	f.offset_left = -sz.x / 2; f.offset_right = sz.x / 2; f.offset_top = -sz.y / 2; f.offset_bottom = sz.y / 2
	f.draw.connect(func(): K.draw_frame(f, Rect2(Vector2.ZERO, f.size)))
	var v := K.vbox(14)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 48)
	f.add_child(v)
	var h := K.hbox(18)
	h.add_child(K.seal(ch))
	h.add_child(K.label(title, 44, K.PAPER, "judul"))
	v.add_child(h)
	return v

func _menu() -> void:
	var v := _framed(Vector2(1120, 730), "Jeda", "止")
	var h := K.hbox(48)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var l := K.vbox(12)
	l.custom_minimum_size.x = 400
	h.add_child(l)
	first = K.button("Lanjutkan", ui.close, true)
	l.add_child(first)
	var save := K.button("Simpan permainan", func():
		if not GS.save_game(): return
		Sfx.play("save")
		get_viewport().gui_get_focus_owner().text = "Tersimpan")
	save.disabled = GS.tribulation
	l.add_child(save)
	l.add_child(K.button("Pengaturan", func(): ui.open("settings", null, "menu")))
	l.add_child(K.button("Simpan, lalu ke layar judul", ui.to_title))
	l.add_child(K.button("Simpan, lalu keluar", ui.save_quit))
	l.add_child(K.gap())
	l.add_child(K.para("Waktu bermain %d jam %02d menit" % [int(GS.play_time / 3600.0), int(fmod(GS.play_time, 3600.0) / 60.0)], 20, K.MUTED))
	l.add_child(K.para("Musik: Kevin MacLeod (incompetech.com) dan Shane Ivers (silvermansound.com), CC BY 4.0", 18, K.MUTED))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 28)
	g.add_theme_constant_override("v_separation", 6)
	h.add_child(g)
	for p in [["W A S D", "Berjalan"], ["J / klik kiri", "Menebas"], ["1 sampai 5", "Jurus, ke arah kursor"], ["Spasi", "Menghindar"], ["Q", "Bermeditasi (ketuk atau tahan)"],
			["B", "Menerobos ranah"], ["F", "Terbang (dari Foundation)"], ["E", "Bicara, petik, tambang"], ["H / R", "Healing Pill / Qi Pill"], ["I / M / L", "Tas / Peta / Jurnal"], ["Esc", "Jeda, tutup panel"]] + ([["G / N", "Sekte / Kabar"], [" ".join(ui.cfg.agung.map(func(k: int) -> String: return OS.get_keycode_string(k))), "Jurus agung"]] if Sekte.berdiri else []):
		g.add_child(K.label(p[0], 23, K.GOLD))
		g.add_child(K.label(p[1], 23))

func _settings() -> void:
	var v := _framed(Vector2(960, 890), "Pengaturan", "調")
	for p in [["master", "Volume utama"], ["music", "Musik"], ["sfx", "Efek suara"]]:
		var h := K.hbox(20)
		var l := K.label(p[1], 25); l.custom_minimum_size.x = 260
		h.add_child(l)
		var s := HSlider.new()
		s.max_value = 100; s.step = 5
		s.value = ui.cfg[p[0]] * 100.0
		s.size_flags_horizontal = SIZE_EXPAND_FILL
		s.custom_minimum_size = Vector2(0, 48)
		s.add_theme_stylebox_override("focus", K.box(Color.TRANSPARENT, K.GOLD, 3))
		var n := K.label("%d%%" % int(s.value), 24, K.JADE); n.custom_minimum_size.x = 80
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		s.value_changed.connect(func(x: float): n.text = "%d%%" % int(x); ui.set_cfg(p[0], x / 100.0); Sfx.play("click"))
		s.focus_entered.connect(func(): l.add_theme_color_override("font_color", K.GOLD))
		s.focus_exited.connect(func(): l.add_theme_color_override("font_color", K.PAPER))
		h.add_child(s); h.add_child(n)
		v.add_child(h)
		if first == null: first = s
	_choice(v, "Gaya gambar", "gaya", [[1, "2,5D"], [0, "Klasik (ringan)"]])
	_choice(v, "Tampilan", "full", [[false, "Jendela"], [true, "Layar penuh"]])
	_choice(v, "Kilat & guncangan", "kurangi", [[false, "Penuh"], [true, "Dikurangi"]])
	_choice(v, "Petunjuk pemula", "petunjuk", [[true, "Tampil"], [false, "Sembunyi"]])
	_choice(v, "Skala mutu", "quality", [[0, "Hemat"], [1, "Sedang"], [2, "Tinggi"]])
	_tombol_agung(v)
	v.add_child(K.para("Hemat: 30 bingkai per detik, pakai bila laptop panas. Sedang: 60. Tinggi: mengikuti layar.", 20, K.MUTED))
	v.add_child(K.gap())
	v.add_child(K.button("Selesai", ui.close, true))

const TERPAKAI := [KEY_L, KEY_R, KEY_TAB, KEY_ENTER, KEY_F11, KEY_CTRL, KEY_ALT, KEY_SHIFT, KEY_META]      # dibaca langsung, tidak ada di Bus.KEYS
var _tunggu := -1            # tombol agung yang sedang diganti
var _agung: Array[Button] = []
func _tombol_agung(v: Control) -> void:
	var h := K.hbox(12)
	var l := K.label("Tombol jurus agung", 25); l.custom_minimum_size.x = 260
	h.add_child(l)
	for i in 4:
		var b := K.button(OS.get_keycode_string(ui.cfg.agung[i]), func() -> void:
			_batal_tunggu()
			_tunggu = i
			_agung[i].text = "Tekan...")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.tooltip_text = D.AGUNG.values()[i].name
		b.focus_exited.connect(_batal_tunggu)
		_agung.append(b)
		h.add_child(b)
	v.add_child(h)

func _batal_tunggu() -> void:
	_tunggu = -1
	for i in _agung.size(): _agung[i].text = OS.get_keycode_string(ui.cfg.agung[i])

## Tombol jurus agung lain yang diminta ditukar tempat; tombol lain ditolak.
func _ganti_tombol(k: int) -> void:
	var baru: Array = ui.cfg.agung.duplicate()
	var lama := baru.find(k)
	if lama < 0 and (k in TERPAKAI or Bus.KEYS.keys().any(func(a: String) -> bool: return not a.begins_with("agung") and k in Bus.KEYS[a])):
		Sfx.play("denied")
		Bus.toast.emit("Tombol %s sudah dipakai untuk hal lain" % OS.get_keycode_string(k))
		return
	if lama >= 0: baru[lama] = baru[_tunggu]
	baru[_tunggu] = k
	ui.set_cfg("agung", baru)
	Sfx.play("click")
	_batal_tunggu()

func _choice(v: Control, title: String, key: String, opts: Array) -> void:
	var h := K.hbox(12)
	var l := K.label(title, 25); l.custom_minimum_size.x = 260
	h.add_child(l)
	var grp := ButtonGroup.new()
	for o in opts:
		var b := K.button(o[1], func(): ui.set_cfg(key, o[0]))
		b.toggle_mode = true
		b.button_group = grp
		b.button_pressed = ui.cfg[key] == o[0]
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
		b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
		b.add_theme_stylebox_override("hover_pressed", K.btn_box(Color(1.35, 1.35, 1.35)))
		h.add_child(b)
	v.add_child(h)

# ---------- mati, naik ranah, tamat ----------
func _dead() -> void:
	var v := _col(Rect2(-500, -230, 1000, 460), 20)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var s := K.seal("死", 96); s.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(s)
	var t := K.label("Ragamu tumbang", 72, K.PAPER, "judul")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var p := K.para(str(arg), 26)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(p)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6)

func _ascend() -> void:
	var r: int = clampi(int(arg), 0, D.Ranah.R.size() - 1)
	var v := _col(Rect2(-560, 90, 1120, 420), 12)
	var t := K.label(D.Ranah.R[r][0], 78, K.PAPER, "judul")
	var s := K.para(REALM_TEXT[r] if r < REALM_TEXT.size() else D.Ranah.R[r][2], 28, K.GOLD)
	var gains := "Darah %s     Qi %s     Serangan %s" % [K.num(GS.max_hp()), K.num(GS.max_qi()), K.num(GS.atk())]
	var g := K.label(gains, 26, K.JADE)
	for l in [t, s, g]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	if r == 1:
		var f := K.label("Tekan F untuk terbang di atas pedang", 24)
		f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(f)
	first = K.button("Buka mata", ui.close, true)
	first.size_flags_horizontal = SIZE_SHRINK_CENTER
	first.custom_minimum_size = Vector2(280, 60)
	v.add_child(first)
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.8).set_delay(0.7)

func _draw_ascend() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(K.INK, minf(_t * 1.6, 0.88)))
	var c := size * 0.5 + Vector2(0, -170)
	var r: int = clampi(int(arg), 0, D.Ranah.R.size() - 1)
	for i in 36:   # sinar tinta
		var a := TAU * i / 36.0 + _t * 0.05
		var l := (330.0 + 110.0 * sin(i * 2.7 + _t)) * clampf(_t - 0.3, 0.0, 1.0)
		if l > 215.0: draw_line(c + Vector2.from_angle(a) * 215.0, c + Vector2.from_angle(a) * l, Color(K.GOLD, 0.22), 6.0)
	var end := clampf(_t / 0.9, 0.0, 1.0) * TAU * 0.94   # enso: satu sapuan kuas
	var n := int(end / TAU * 90.0)
	var prev := PackedVector2Array()
	for i in n:
		var d := Vector2.from_angle(-PI * 0.65 + TAU * i / 90.0)
		var w := 14.0 * (1.0 - 0.75 * i / 90.0) + 1.6 * sin(i * 0.9)
		var now := PackedVector2Array([c + d * (180.0 + w), c + d * (180.0 - w)])
		if prev: draw_colored_polygon(PackedVector2Array([prev[0], now[0], now[1], prev[1]]), K.CIN)
		prev = now
	var z := clampf((_t - 0.5) * 3.0, 0.0, 1.0)
	if z > 0.0: K.text_mid(self, "segel", D.Ranah.R[r][1], c, int(lerpf(320, 200, z)), Color(K.PAPER, z))

# ---------- judul bab ----------
func _bab() -> void:
	var v := _col(Rect2(-760, 60, 1520, 260), 6)
	for p in [["Bab %d" % arg, 30, K.GOLD], [D.BAB[arg - 1].JUDUL, 64, K.PAPER]]:
		var l := K.para(p[0], p[1], p[2])
		l.add_theme_font_override("font", K.font("judul"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.8).set_delay(0.5)
	Sfx.play("gong", Vector2.INF, -8.0)

## 1..39 dalam aksara Han.
static func _angka(n: int) -> String:
	var s := "" if n % 10 == 0 else "一二三四五六七八九"[n % 10 - 1]
	return s if n < 10 else ("" if n < 20 else "一二三"[n / 10 - 1]) + "十" + s

## Goresan kuas di bawah angka bab, seperti sampul gulungan.
func _draw_bab() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), K.INK)
	var c := size * 0.5 + Vector2(0, -90)
	K.text_mid(self, "segel", _angka(int(arg)), c + Vector2(0, -60), 230 if int(arg) <= 10 else 180, Color(K.PAPER, clampf(_t * 1.4, 0.0, 1.0)))
	var n := int(clampf(_t / 0.7, 0.0, 1.0) * 120.0)
	for i in n:
		var u := i / 119.0
		var h := 13.0 * sin(PI * pow(u, 0.55)) + 1.5 * sin(i * 1.7) + 2.0
		draw_rect(Rect2(c.x - 330 + u * 660, c.y + 112 - h * 0.5 - 10.0 * sin(PI * u), 6.0, h), K.CIN if (i * 7) % 11 or u < 0.6 else K.CIN_DK)

func _input(e: InputEvent) -> void:
	if _tunggu >= 0 and e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		if e.keycode == KEY_ESCAPE: _batal_tunggu()
		else: _ganti_tombol(e.physical_keycode if e.physical_keycode else e.keycode)
		return
	if kind != "bab" or not e.is_pressed() or e.is_echo() or not (e is InputEventKey or e is InputEventMouseButton): return
	get_viewport().set_input_as_handled()
	if _t > 0.5: _tutup_bab()

func _tutup_bab() -> void:
	if ui.panel == self: ui.close()

func _ending() -> void:
	var dua: bool = arg == "tamat2"
	var v := _framed(Vector2(1100, 880 if dua else 800), "Tamat" if dua else "Akhir babak pertama", "終")
	v.add_child(K.para("Langit tidak lagi menagih siapa pun. Hujan turun pelan di Cloudrest, dan di bangku yang miring itu selalu ada yang mau bergeser." if dua else "Langit yang robek sudah menutup, sembilan nadi hidup lagi, dan bangku di beranda masih saja basah.", 28))
	if dua: v.add_child(K.para("%s berdiri dengan %d murid, %d daerah, dan %d anak yang memanggilmu pulang untuk makan." % [Sekte.nama, Sekte.murid.jumlah(), Sekte.wilayah.milik("kita").size(), Sekte.keluarga.anak().size()] if not Sekte.keluarga.anak().is_empty() else "%s berdiri dengan %d murid dan %d daerah. Semua orang hafal di mana cangkirmu ditaruh." % [Sekte.nama, Sekte.murid.jumlah(), Sekte.wilayah.milik("kita").size()], 28, K.JADE))
	if not dua or GS.pasangan != "": v.add_child(K.para({"laras": "Hong Ling masih menghitung lentera setiap malam. Kalau hitungannya kebetulan benar, kalian berdua pura-pura tidak sadar.", "bayu": "Lin Feng menulis buku lelucon. Sekte tetangga memakainya untuk melatih kesabaran murid.",
		"kirana": "Bai Xue selalu bangun sebelum matahari terbit karena takut ketinggalan pagi. Sampai sekarang belum pernah ketinggalan.",
		"lian": "Zhao Lian masih mencatat semua pengeluaran rumah. Di halaman terakhir ada satu baris tanpa angka: tidak ada yang perlu dikurangi.",
		"shuo": "Yan Shuo memasak buat satu sekte setiap malam. Masakannya tetap keasinan sedikit, tapi belum pernah ada sisa."}.get(GS.pasangan, "Rumahmu selalu ramai, dan semua orang di dalamnya hafal di mana cangkirmu ditaruh."), 28))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 60)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	var kills := 0
	for k in GS.counts: if D.ENEMIES.has(k): kills += int(GS.counts[k])
	for p in [["Akar roh", ROOTS.get(GS.root_element, ["", "-"])[1]], ["Hari dilalui", str(World.day)], ["Waktu bermain", "%d jam %02d menit" % [int(GS.play_time / 3600.0), int(fmod(GS.play_time, 3600.0) / 60.0)]],
			["Musuh dikalahkan", str(kills)], ["Pedang", "Tempaan +%d" % GS.sword], ["Jurus dikuasai", "%d dari 5" % GS.skills.size()], ["Kisah sampingan", "%d dari %d" % [GS.sampingan.values().count(-1), D.SIDE.size()]]]:
		g.add_child(K.label(p[0], 25, K.GOLD)); g.add_child(K.label(p[1], 25))
	v.add_child(K.gap())
	first = K.button("Lanjut bermain", ui.close, true)
	v.add_child(first)
	v.add_child(K.button("Simpan, lalu ke layar judul", ui.to_title))
