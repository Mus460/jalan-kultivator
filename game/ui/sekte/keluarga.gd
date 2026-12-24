extends "res://ui/sekte/murid.gd"
## Pasangan, kencan, lamaran, Soul Lotus, dan anak-anak. arg = id orang atau nomor anak. Aturannya ada di Sekte.keluarga; teks balasannya ditampilkan di sini.
var _balas := {}                 # id baris -> teks balasan terakhir selama layar terbuka
var _jadi := 0                   # nomor anak yang sedang ditanyakan apakah jadi murid

func _keluarga() -> void:
	_frame(Vector2(1720, 1030), "Rumah dan Keluarga", "家")
	info = K.label("", 22, K.MUTED)
	body.add_child(info)
	_kiri(600)
	pager_.hide()
	_segar()
	for i in rows.size(): if typeof(rows[i].id) == typeof(arg) and rows[i].id == arg: sel = i; _select(i); K.focus(list.get_child(i))

func _input(e: InputEvent) -> void:
	# Huruf B, M, dan L adalah tombol pintas ui.gd; saat nama diketik, huruf itu harus masuk ke kotaknya.
	var f := get_viewport().gui_get_focus_owner()
	if f is LineEdit and e is InputEventKey and e.pressed and e.unicode >= 32 and e.unicode != 127 and not e.is_command_or_control_pressed():
		if f.has_selection(): f.delete_text(f.get_selection_from_column(), f.get_selection_to_column()); f.deselect()
		f.insert_text_at_caret(char(e.unicode))
		get_viewport().set_input_as_handled()

func _segar(fokus := "", _no := -1) -> void:
	var u: RefCounted = Sekte.keluarga
	info.text = "%s   Kamar anak terpakai %d dari %d." % ["Kamu menikah dengan %s sejak hari ke-%d." % [u.nama_orang(u.pasangan()), u.s.sejak] if u.menikah() else "Kamu dekat dengan %s." % u.nama_orang(GS.pasangan) if u.nama_orang(GS.pasangan) != "" else "Kamu belum punya pasangan.", u._di_rumah(), u.kamar()]
	var r := []
	for id: String in ([u.pasangan()] if u.menikah() else u.calon()):
		r.append({"id": id, "icon": K.wajah(id), "name": u.nama_orang(id), "sub": "Pasanganmu" if u.menikah() else "Kekasihmu" if GS.pasangan == id else "Sedang dekat", "right": "%d hati" % int(GS.hati.get(id, 0)), "right_col": Color("ff9fc0")})
	r.append({"id": "rumah", "icon": "benih_jiwa", "name": "Beranda rumah", "sub": "Soul Lotus dan anak angkat", "right": ""})
	for a: Dictionary in u.anak():
		r.append({"id": a.no, "icon": "lotus" if a.tahap_umur == "benih" else tekstur(_sosok(a), false), "name": "Soul Lotus" if a.tahap_umur == "benih" else a.nama,
			"sub": "Mekar %d hari lagi" % maxi(1, a.lahir - Sekte.hari) if a.tahap_umur == "benih" else "%s, %s" % [{"bayi": "Bayi", "kecil": "Masih kecil", "remaja": "Remaja", "dewasa": "Sudah dewasa"}[a.tahap_umur], _umur(a)],
			"right": "Murid" if a.murid > 0 else "" if a.asuh >= maxi(1, Sekte.hari) or a.tahap_umur == "dewasa" else "Belum ditemani", "right_col": K.JADE if a.murid > 0 else K.GOLD})
	_fill(r, "")
	if fokus != "": _pegang(fokus)

func _umur(a: Dictionary) -> String:
	var n: int = Sekte.keluarga.umur(a.no)
	return "%d tahun" % n if n > 0 else "%d hari" % (Sekte.hari - a.lahir)
func _sosok(a: Dictionary) -> Dictionary: return {"no": a.no, "jk": a.jk, "umur": Sekte.keluarga.umur(a.no), "pangkat": "luar", "asal": "anak", "sampai": 0}

func _detail_keluarga(id: Variant) -> void:
	detail.add_theme_constant_override("separation", 12)
	if id is int: _anak(Sekte.keluarga.satu(id))
	elif id == "rumah": _rumah()
	else: _pasangan(id)

## Balasan modul, dalam kotak supaya terasa seperti sesuatu yang baru saja terjadi.
func _kotak_balas(id: Variant) -> void:
	if not _balas.has(id): return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", K.box(Color("2b2440"), Color("a7638f"), 2, Vector2(20, 14)))
	p.add_child(K.para(_balas[id], 25))
	detail.add_child(p)

func _lakukan(id: Variant, c: Dictionary, fokus: String) -> void:
	if c.ok and c.has("teks"): _balas[id] = c.teks
	elif not c.ok: Bus.toast.emit(c.why)
	_segar(fokus)

func _gambar(n: String, tinggi: float) -> void:
	var g := K.pic(Art.tex(n), Vector2(0, tinggi))
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	detail.add_child(g)

func _pasangan(id: String) -> void:
	var u: RefCounted = Sekte.keluarga
	var nikah: bool = u.pasangan() == id
	if nikah: _gambar("cg_p_lamaran", 190)
	var h := K.hbox(22)
	h.add_child(K.pic(K.wajah(id), Vector2(160, 160)))
	var v := K.vbox(4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(u.nama_orang(id), 38, K.PAPER, "judul"))
	v.add_child(K.label(D.NPCS[id].title if D.NPCS.has(id) else "", 22, K.JADE))
	v.add_child(K.hati(int(GS.hati.get(id, 0)), GS.HATI_MAX, 5.0))
	v.add_child(K.label("Sudah %d kali jalan berdua" % u.s.jalan.get(id, 0), 21, K.MUTED))
	h.add_child(v)
	detail.add_child(h)
	if nikah: _batang(detail, "Kemesraan", u.mesra() / 100.0, "Hangat sekali" if u.mesra() >= 80 else "Hangat" if u.mesra() >= u.MESRA_BENIH else "Rindu ditemani", Color("ff7fae"))
	_kotak_balas(id)
	if not nikah:
		var l: Dictionary = u.boleh_lamar(id)
		_need_line("cincin", D.ITEMS.cincin.name, Sekte.kas.gudang("cincin") + GS.item_count("cincin"), 1)
		_baris(detail, "lamar", K.icon("cincin"), "Melamar %s" % u.nama_orang(id), "Kalian berdua sudah siap. Cincinnya akan dipakai.", "Lamar", l.why, func() -> void:
			var c: Dictionary = u.lamar(id)
			if not c.ok: _lakukan(id, c, "lamar")
			elif ui.kind == "keluarga": _balas[id] = c.teks; _segar())      # adegan lamaran biasanya sudah menggantikan layar ini
	var k: Dictionary = u.boleh_kencan(id)
	_act("Ajak jalan-jalan", k.ok, k.why, func() -> void: _lakukan(id, u.kencan(id), "jalan"))
	action.name = "jalan"

func _rumah() -> void:
	var u: RefCounted = Sekte.keluarga
	detail.add_child(K.label("Beranda rumah", 36, K.PAPER, "judul"))
	if not u.menikah() and u.calon().is_empty(): detail.add_child(K.para("Belum ada orang yang dekat denganmu. Temui orang yang kamu suka dan bawakan hadiah kesukaannya, satu sehari. Teman lama dari perjalananmu bisa diajak jalan-jalan dari sini kalau hatinya sudah %d." % u.HATI_DEKAT, 24, K.MUTED))
	detail.add_child(K.para("Soul Lotus ditanam berdua, lalu mekar menjadi seorang anak. Kalau kamu ingin membuka rumah untuk anak yatim, tanyakan ke Little School. Tidak punya anak juga tidak apa-apa.", 24))
	_kotak_balas("rumah")
	detail.add_child(K.gap())
	_need_line("benih_jiwa", D.ITEMS.benih_jiwa.name, Sekte.kas.gudang("benih_jiwa") + GS.item_count("benih_jiwa"), 1)
	_baris(detail, "tanam", K.icon("lotus"), "Tanam Soul Lotus", "Mekar dalam %d hari, lebih cepat kalau disiram tiap hari." % u.BENIH_HARI, "Tanam", u.boleh_tanam().why, func() -> void: _lakukan("rumah", u.tanam_benih(), "tanam"))
	_baris(detail, "adopsi", tekstur({"no": 0, "jk": "p", "umur": 6}, false), "Angkat anak dari Little School", "Seorang anak berumur 4 sampai 9 tahun akan tinggal bersamamu.", "Angkat", u.boleh_angkat().why, func() -> void: _lakukan("rumah", u.angkat_anak(), "adopsi"))

func _anak(a: Dictionary) -> void:
	var u: RefCounted = Sekte.keluarga
	var benih: bool = a.tahap_umur == "benih"
	if a.tahap_umur == "bayi": _gambar("cg_p_anak", 230)
	var h := K.hbox(22)
	h.add_child(K.pic(K.icon("benih_jiwa"), Vector2(110, 110)) if benih else _potret(_sosok(a), Vector2(110, 130)))
	var v := K.vbox(4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	if benih:
		v.add_child(K.label("Soul Lotus", 36, K.PAPER, "judul"))
		v.add_child(K.label("Mekar %d hari lagi" % maxi(1, a.lahir - Sekte.hari), 23, K.JADE))
	else:
		v.add_child(_nama_anak(a))
		var h2 := K.hbox(8)
		h2.add_child(K.label("%s. %s. Akar" % [_umur(a), "Anak angkat" if a.asal == "angkat" else "Anak kandung"], 22, K.MUTED))
		h2.add_child(K.label(EL_NAME[a.akar], 22, K.EL_COLOR[a.akar]))
		v.add_child(h2)
	h.add_child(v)
	detail.add_child(h)
	if benih: detail.add_child(K.para("Kuncupnya masih tertutup rapat. Kalau disiram tiap hari, mekarnya lebih cepat.", 24))
	else:
		if a.tahap_umur != "bayi": _watak(a.watak)
		_batang(detail, "Kasih sayang", a.kasih / 100.0, "Lengket sekali denganmu" if a.kasih >= 80 else "Dekat denganmu" if a.kasih >= 50 else "Agak menjauh", Color("ff7fae"))
		if a.tahap_umur != "bayi": _batang(detail, "Bakat %d" % a.bakat, a.bakat / 100.0, _kata_bakat(a.bakat))
	_kotak_balas(a.no)
	detail.add_child(K.gap())
	if a.murid > 0:
		_act("Lihat sebagai murid", true, "", func() -> void: ui.open("murid", a.murid, "keluarga"))
		action.name = "lihat"
	if a.tahap_umur == "dewasa" and a.murid == 0: _jadi_murid(a)
	var why: String = u.boleh_asuh(a.no).why
	if why != "": detail.add_child(K.label(why, 22, K.MUTED))
	var g := K.hbox(10)
	for c: Dictionary in u.cara_asuh(a.no):
		var b := K.button(c.nama, func() -> void: _lakukan(a.no, u.asuh(a.no, c.id), "asuh_" + c.id), true)
		b.name = "asuh_" + c.id
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		_mati(b, why != "")
		g.add_child(b)
		if action == null: action = b
	detail.add_child(g)

func _nama_anak(a: Dictionary) -> Control:
	var h := K.hbox(10)
	var e := LineEdit.new()
	e.name = "nama"
	e.text = a.nama
	e.max_length = 20
	e.custom_minimum_size = Vector2(360, 54)
	e.add_theme_font_override("font", K.font("judul"))
	e.add_theme_font_size_override("font_size", 32)
	e.add_theme_color_override("font_color", K.PAPER)
	e.add_theme_stylebox_override("normal", K.box(K.INK, K.LINE, 2, Vector2(12, 4)))
	e.add_theme_stylebox_override("focus", K.box(Color.TRANSPARENT, K.PAPER, 3, Vector2(12, 4)))
	h.add_child(e)
	var b := K.button("Ganti nama", func() -> void: if Sekte.keluarga.namai(a.no, e.text): _segar("ganti"))
	b.name = "ganti"
	_mati(b, true)
	e.text_changed.connect(func(t: String) -> void: _mati(b, t.strip_edges() in ["", a.nama]))
	e.text_submitted.connect(func(_t: String) -> void: if not b.disabled: b.pressed.emit())
	h.add_child(b)
	return h

func _jadi_murid(a: Dictionary) -> void:
	var c: Dictionary = Sekte.keluarga.boleh_jadi_murid(a.no)
	if _jadi != a.no:
		_baris(detail, "jadi", K.icon("token"), "Jadi murid sekte", "Pikirkan dulu baik-baik.", "Tawarkan", c.why, func() -> void: _jadi = a.no; _ulang("belum"))
		return
	detail.add_child(K.para(c.teks, 23, K.GOLD))
	var h := K.hbox(12)
	var t := K.button("Biarkan di rumah", func() -> void: _jadi = 0; _ulang("jadi"))
	t.name = "belum"
	t.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(t)
	var y := K.button("Ya, jadikan murid", func() -> void: _jadi = 0; _lakukan(a.no, Sekte.keluarga.jadi_murid(a.no), "lihat"), true)
	y.name = "ya"
	h.add_child(y)
	detail.add_child(h)
