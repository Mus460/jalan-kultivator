extends "res://ui/sekte/perang.gd"
## Penyamaran: memilih topeng, nama baik tiap provinsi, dan membuka topeng di depan orang yang meremehkan. Aturannya di Sekte.samar.
const ORANG := {"pengemis": "o_warga3", "kuli": "o_warga5", "murid": "o_murid_l1", "pedagang": "o_warga1", "tabib": "o_warga7", "bangsawan": "o_bangsawan1"}
var panggung: Control          # adegan buka topeng, menutupi panel

func _samar() -> void:
	_frame(Vector2(1640, 1044), "Menyamar", "面")
	strip = K.hbox(34)
	body.add_child(strip)
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	bagian = "topeng"
	for p: Array in [["topeng", "Topeng"], ["nama", "Nama baik"]]: tabs.add_child(_tab(p[1], grp, p[0] == bagian, func() -> void: bagian = p[0]; sel = 0; _segar()))
	body.add_child(tabs)
	_split()
	detail.add_theme_constant_override("separation", 10)
	if Sekte.samar.topeng(): sel = Sekte.samar.TOPENG.keys().find(Sekte.samar.s.topeng)
	_segar(true)

func _rupa(id: String) -> Texture2D:
	var a := AtlasTexture.new()
	a.atlas = Art.tex(ORANG[id], Vector2i(192, 96))
	a.region = Rect2(0, 0, 24, 32)
	return a

func _segar(to_action := false) -> void:
	var S: RefCounted = Sekte.samar
	var t: Dictionary = S.topeng()
	_pita([["Dikenal sebagai", S.gelar(), K.GOLD], ["Nama baik", K.num(S.nama_baik())], ["Sekarang", t.nama if t else "Tidak menyamar", K.JADE if t else K.MUTED]] + ([["Peluang ketahuan besok", _persen(t.peluang), MERAH if t.peluang > 0.15 else K.JADE]] if t else []))
	var r := []
	if bagian == "topeng":
		for x: Dictionary in S.daftar():
			var pakai: bool = S.s.topeng == x.id
			r.append({"id": x.id, "icon": _rupa(x.id), "name": x.nama, "sub": "Sedang dipakai" if pakai else "Tampak seperti " + Ranah.nama_tahap(mini(GS.stage, x.tampak)), "right": "Dipakai" if pakai else "", "right_col": K.JADE, "dim": not x.ok and not pakai})
	else:
		for p: String in Wil.PROVINSI: r.append({"id": p, "icon": Wil.PROVINSI[p].khas, "name": Wil.PROVINSI[p].nama, "sub": "Kamu di sini" if p == S._prov() else "", "right": str(S.nama_di(p))})
	_fill(r, "", to_action)

func _detail_samar(id: String) -> void:
	if bagian == "nama": return _provinsi(id)
	var S: RefCounted = Sekte.samar
	var t: Dictionary = S.TOPENG[id]
	var h := K.hbox(22)
	h.add_child(K.pic(_rupa(id), Vector2(96, 128)))
	var v := K.vbox(6)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(t.nama, 34, K.PAPER, "judul"))
	v.add_child(K.para(t.ciri, 23))
	h.add_child(v)
	detail.add_child(h)
	detail.add_child(K.para("Untung: " + t.lebih, 23, K.JADE))
	detail.add_child(K.para("Risiko: " + t.kurang, 23, JINGGA))
	var e: Dictionary = t.efek
	if e.get("beli", 0.0) != 0.0: _stat("Harga beli di kota", "%s %s" % ["naik" if e.beli > 0 else "turun", _persen(absf(e.beli))])
	if e.get("jual", 0.0) != 0.0: _stat("Harga jual di kota", "%s %s" % ["naik" if e.jual > 0 else "turun", _persen(absf(e.jual))])
	_stat("Orang mengira kamu", Ranah.nama_tahap(mini(GS.stage, t.tampak)))
	if S.s.topeng != id: _stat("Nama baik kalau dibuka dramatis", "+%d sampai +%d" % [7 + t.hadiah, 15 + t.hadiah])
	if S.s.topeng != id:
		_ketahuan("Peluang ketahuan sehari", _bahaya(id))
		detail.add_child(K.para("Diundi tiap hari kalau kamu berada di kota atau desa. Makin lama menyamar, makin besar. Ketahuan berarti nama baik turun 3.", 21, K.MUTED))
		var c: Dictionary = S.boleh_pakai(id)
		_act("Pakai penyamaran ini", c.ok, c.why + ".", func() -> void:
			var x: Dictionary = S.pakai(id)
			if not x.ok: Bus.toast.emit(x.why); Sfx.play("denied")
			_segar(true))
		return
	var kini: Dictionary = S.topeng()
	_ketahuan("Peluang ketahuan besok", kini.peluang)
	if kini.kisah == "":
		detail.add_child(K.para("Topeng ini paling seru dibuka saat ada yang meremehkanmu. Datanglah ke kota atau desa. Tiap hari ada kemungkinan kejadiannya, paling banyak satu.", 23, K.MUTED))
		_act("Lepas diam-diam", true, "", func() -> void:
			Bus.toast.emit(S.lepas().teks)
			_segar())
		return
	detail.add_child(K.para(kini.kisah, 24, K.GOLD))
	detail.add_child(K.gap())
	var dua := K.hbox(12)
	detail.add_child(dua)
	dua.add_child(K.button("Lepas diam-diam", func() -> void:
		Bus.toast.emit(S.lepas().teks)
		_segar()))
	action = K.button("Buka topeng di depan mereka", _adegan, true)
	action.custom_minimum_size.y = 64
	action.size_flags_horizontal = SIZE_EXPAND_FILL
	dua.add_child(action)

func _ketahuan(nama_: String, p: float) -> void: _batang_warna(nama_, p, _persen(p), K.JADE if p < 0.1 else K.GOLD if p < 0.2 else MERAH)

## Peluang hari pertama topeng yang belum dipakai: rumus Sekte.samar.peluang() dengan topeng itu.
func _bahaya(id: String) -> float:
	var S: RefCounted = Sekte.samar
	var asli := [S.s.topeng, S.s.sejak, S.s.curiga]
	S.s.topeng = id; S.s.sejak = Sekte.hari; S.s.curiga = 0.0
	var p: float = S.peluang()
	S.s.topeng = asli[0]; S.s.sejak = asli[1]; S.s.curiga = asli[2]
	return p

func _provinsi(p: String) -> void:
	var S: RefCounted = Sekte.samar
	_title_block(Wil.PROVINSI[p].khas, Wil.PROVINSI[p].nama, "Nama baik %d" % S.nama_di(p), "Nama baik datang dari menolong orang, menang perang, dan membuka topeng di saat yang tepat. Calon murid, sekte lain, dan pengikutmu semua melihatnya.")
	_stat("Peluang ketahuan bertambah", "%s di sini" % ("%.1f%%" % (minf(0.15, 0.0005 * S.nama_di(p)) * 100.0)).replace(".", ","))
	var sisa: int = S.s.dikenal.get(p, 0) - Sekte.hari
	_stat("Wajahmu", "masih diingat %d hari lagi" % sisa if sisa > 0 else "tidak ada yang curiga")
	var kota_ := Wil.W.keys().filter(func(w: String) -> bool: return Wil.provinsi(w) == p and (Wil.kota(w) or Wil.punya(w, "desa")))
	detail.add_child(K.para("Kota dan desa di sini: %s." % ", ".join(kota_.map(func(w: String) -> String: return Wil.nama(w))), 22, K.MUTED))
	detail.add_child(K.gap())
	var n_: int = S.nama_baik()
	_stat("Dari kemegahan sekte", str(int(Sekte.bangunan.efek("nama"))))
	_stat("Sebutanmu di benua", S.gelar())
	for g: Array in S.GELAR:
		if n_ >= g[0]: continue
		_batang_warna("Sebutan berikutnya: " + g[1], float(n_) / g[0], "%d dari %d" % [n_, g[0]], K.GOLD)
		break

# ---------- membuka topeng ----------
func _adegan() -> void:
	var t: Dictionary = Sekte.samar.topeng()
	panggung = ColorRect.new()
	panggung.color = Color(0.02, 0.02, 0.05, 0.94)
	panggung.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(panggung)
	frame.hide()      # tombol panel di baliknya tidak boleh terjangkau panah
	var v := K.vbox(26)
	v.set_anchors_and_offsets_preset(PRESET_CENTER)
	v.offset_left = -560; v.offset_right = 560; v.offset_top = -330; v.offset_bottom = 330
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panggung.add_child(v)
	v.add_child(K.pic(_rupa(t.id), Vector2(192, 256)))
	var l := K.para(t.kisah, 32)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var m := K.para("Semua orang melihat ke arahmu. Mereka belum tahu siapa kamu.", 24, K.MUTED)
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(m)
	var h := K.hbox(20)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var ya := K.button("Buka topengmu", _terbuka.bind(t), true)
	h.add_child(ya)
	h.add_child(K.button("Tahan dulu", func() -> void: panggung.queue_free(); frame.show(); K.focus(action)))
	v.add_child(h)
	v.modulate.a = 0.0
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.5)
	K.focus(ya)

func _terbuka(t: Dictionary) -> void:
	var h: Dictionary = Sekte.samar.lepas(true)
	for c in panggung.get_children(): panggung.remove_child(c); c.queue_free()
	var tenang: bool = Engine.get_meta("kurangi_efek", false)
	var g := K.pic(Art.tex("cg_p_topeng", Vector2i(480, 270)), Vector2.ZERO)
	g.texture_filter = TEXTURE_FILTER_NEAREST
	g.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	panggung.add_child(g)
	var kotak := PanelContainer.new()
	kotak.add_theme_stylebox_override("panel", K.box(Color(K.INK, 0.9), K.GOLD, 3, Vector2(44, 26)))
	kotak.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	kotak.offset_left = -760; kotak.offset_right = 760; kotak.offset_top = -480; kotak.offset_bottom = -120
	panggung.add_child(kotak)
	var v := K.vbox(10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	kotak.add_child(v)
	for x: Array in [["%s itu ternyata" % t.nama, 26, K.MUTED, "isi"], ["Ketua " + Sekte.nama, 56, K.GOLD, "judul"], [GS.stage_name(), 28, K.JADE, "isi"]]:
		var l := K.label(x[0], x[1], x[2], x[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var b := K.para(h.teks, 25)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var kaki := K.hbox(30)
	kaki.alignment = BoxContainer.ALIGNMENT_CENTER
	if h.get("nama", 0) > 0: kaki.add_child(K.label("Nama baik +%d" % h.nama, 28, K.GOLD))
	var tutup := K.button("Lanjut", func() -> void: panggung.queue_free(); frame.show(); _segar(), true)
	kaki.add_child(tutup)
	v.add_child(kaki)
	K.focus(tutup)
	if tenang: return
	var putih := ColorRect.new()
	putih.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	putih.mouse_filter = MOUSE_FILTER_IGNORE
	panggung.add_child(putih)
	kotak.modulate.a = 0.0
	g.pivot_offset = size * 0.5
	g.scale = Vector2(1.25, 1.25)
	var tw := panggung.create_tween().set_parallel()
	tw.tween_property(putih, "color:a", 0.0, 0.8)
	tw.tween_property(g, "scale", Vector2.ONE, 1.6).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(kotak, "modulate:a", 1.0, 0.5).set_delay(0.7)
	tw.chain().tween_callback(putih.queue_free)
