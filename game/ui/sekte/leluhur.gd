extends "res://ui/sekte/murid.gd"
## Papan nama murid yang sudah meninggal: rak kayu, satu lilin menyala di depan nama yang sedang dikenang, dan kisah hidupnya di samping.
const PER_RAK := 6
const PER_PAPAN := 18
const LILIN := Color("ffc56e")
var mati: Array = []
var rak: VBoxContainer
var pg: HBoxContainer
var _t := 0.0

func _leluhur() -> void:
	mati = Sekte.murid.almarhum().duplicate()
	mati.reverse()
	_frame(Vector2(1720, 1030), "Ancestral Hall", "靈")
	frame.draw.connect(func() -> void:      # ruangan gelap, sedikit hangat di dekat rak
		frame.draw_rect(Rect2(Vector2(18, 18), frame.size - Vector2(36, 36)), Color(0.055, 0.035, 0.045, 0.82))
		for i in 6: frame.draw_circle(Vector2(530, 540), 180.0 + i * 62.0, Color(0.9, 0.5, 0.2, 0.012)))
	for i in [3, 4]: head.get_child(i).hide()      # uang tidak pantas disebut di ruangan ini
	var ada: bool = Sekte.bangunan.lv("leluhur") > 0
	body.add_child(K.para(("%d nama. Tidak ada yang dihapus dari sini." % mati.size() if mati else "Rak-rak ini masih kosong. Semoga lama sekali tetap begini.") if ada else "Ancestral Hall belum dibangun%s. Kalau aulanya ada, murid yang ditinggalkan tidak terlalu larut dalam duka." % (", jadi namanya baru ditulis di papan sementara" if mati else ""), 23, K.MUTED))
	var h := K.hbox(36)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(h)
	var kiri := K.vbox(6)
	kiri.custom_minimum_size.x = 980
	h.add_child(kiri)
	rak = K.vbox(6)
	rak.size_flags_vertical = SIZE_EXPAND_FILL
	kiri.add_child(rak)
	pg = K.hbox(12)
	pg.alignment = BoxContainer.ALIGNMENT_CENTER
	kiri.add_child(pg)
	detail = K.vbox(14)
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(detail)
	_susun(0)

func _process(dt: float) -> void:
	_t += dt
	if Engine.get_meta("kurangi_efek", false): return
	var f := get_viewport().gui_get_focus_owner()
	if f and rak.is_ancestor_of(f): f.queue_redraw()

func _susun(h: int) -> void:
	hal = h
	for c in rak.get_children(): rak.remove_child(c); c.queue_free()
	var isi := mati.slice(h * PER_PAPAN, (h + 1) * PER_PAPAN)
	for r in 3:
		var b := K.hbox(18)
		b.custom_minimum_size.y = 214
		b.size_flags_vertical = SIZE_EXPAND_FILL
		b.alignment = BoxContainer.ALIGNMENT_CENTER
		rak.add_child(b)
		for m: Dictionary in isi.slice(r * PER_RAK, (r + 1) * PER_RAK): b.add_child(_papan(m))
		var kayu := Control.new()
		kayu.custom_minimum_size.y = 16
		kayu.draw.connect(func() -> void:
			kayu.draw_rect(Rect2(0, 0, kayu.size.x, 9), Color("5a3a28"))
			kayu.draw_rect(Rect2(0, 0, kayu.size.x, 3), Color("8a5d3c"))
			kayu.draw_rect(Rect2(0, 9, kayu.size.x, 5), Color("2c1b16")))
		rak.add_child(kayu)
	_isi_pager(pg, "h", h, mati.size(), PER_PAPAN, _susun)
	if isi: K.focus(rak.get_child(0).get_child(0))
	else:
		_kenang({})
		K.focus(head.get_child(-1))

## Satu papan nama. Yang terpegang lilinnya menyala.
func _papan(m: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(142, 206)
	b.size_flags_vertical = SIZE_SHRINK_END
	b.name = "papan_%d" % m.no
	for g in ["normal", "hover", "pressed", "hover_pressed", "focus"]: b.add_theme_stylebox_override(g, StyleBoxEmpty.new())
	b.draw.connect(func() -> void:
		var pegang := b.has_focus()
		var k := Rect2(18, 14, 106, 176)
		b.draw_rect(Rect2(8, 188, 126, 18), Color("3a241b"))
		b.draw_rect(k.grow(4), Color("c79a4b") if pegang else Color("6e4e33") if not b.is_hovered() else Color("96703f"))
		b.draw_rect(k, Color("5b2a22") if pegang else Color("3c211c"))
		b.draw_rect(Rect2(34, 4, 74, 8), Color("c79a4b") if pegang else Color("6e4e33"))
		var emas := Color("ffe2a4") if pegang else Color("bb9a68")
		K.text_mid(b, "segel", "靈", Vector2(71, 40), 30, emas)
		var kata: PackedStringArray = m.nama.split(" ")
		for i in kata.size(): K.text_mid(b, "judul", kata[i], Vector2(71, 90 + i * 30 - (kata.size() - 2) * 15), 24 if kata[i].length() <= 7 else 18, emas)
		K.text_mid(b, "isi", "%d tahun" % m.umur, Vector2(71, 168), 17, Color(emas, 0.75))
		var p := Vector2(126, 188)
		b.draw_rect(Rect2(p - Vector2(5, 26), Vector2(10, 26)), Color("d9cdb4") if pegang else Color("7d7568"))
		if pegang:
			var g := sin(_t * 7.0) * 1.5 + sin(_t * 11.3)
			for i in 7: b.draw_circle(p - Vector2(0, 34), 14.0 + i * 15.0 + g, Color(LILIN, 0.045))
			b.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -31), p + Vector2(g * 0.5, -47 - g), p + Vector2(5, -31), p + Vector2(0, -27)]), LILIN)
			b.draw_circle(p - Vector2(0, 32), 2.6, Color("fff4d6")))
	b.focus_entered.connect(func() -> void: _kenang(m); b.queue_redraw())
	b.focus_exited.connect(b.queue_redraw)
	b.mouse_entered.connect(b.queue_redraw)
	b.mouse_exited.connect(b.queue_redraw)
	b.pressed.connect(func() -> void: _go_action())
	return b

func _detail_leluhur(no: int) -> void: for m: Dictionary in mati: if m.no == no: _kenang(m)

## Mengenang: potret pudar, lalu hidupnya diceritakan berurutan sampai hari terakhir.
func _kenang(m: Dictionary) -> void:
	_clear_detail()
	if m.is_empty():
		detail.add_child(K.gap())
		var l := K.para("Belum ada yang gugur.\n\nKalau suatu hari ada, namanya akan ditulis di sini, lengkap dengan kisahnya, dan tidak akan pernah dihapus.", 26, K.MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		detail.add_child(l)
		detail.add_child(K.gap())
		return
	var g := K.pic(tekstur(m, true), Vector2(150, 176))
	g.modulate = Color(0.86, 0.84, 0.95, 0.72)
	detail.add_child(g)
	for t: Array in [[m.nama, 40, K.PAPER, "judul"], ["%s. %s" % [Sekte.murid.PANGKAT_NAMA[m.pangkat], Ranah.nama_tahap(m.tahap)], 22, K.MUTED, "isi"], ["Hidup %d tahun. Meninggal di hari ke-%d" % [m.umur, m.hari], 22, K.MUTED, "isi"]]:
		var l := K.label(t[0], t[1], t[2], t[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		detail.add_child(l)
	var v := _gulung(16)
	for i in m.riwayat.size():
		var l := _kalimat(m.riwayat[i])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i == m.riwayat.size() - 1: l.add_theme_color_override("font_color", LILIN)
		v.add_child(l)

func _go_action() -> void: for l: Label in detail.find_children("*", "Label", true, false): if l.focus_mode == FOCUS_ALL: l.grab_focus(); return
