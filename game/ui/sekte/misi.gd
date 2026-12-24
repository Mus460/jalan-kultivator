extends "res://ui/sekte/murid.gd"
## Papan misi luar: memilih misi, menyusun regu, melihat regu yang jalan, dan hasilnya. Aturannya ada di Sekte.murid.
const PER_REGU := 12
const BAHAYA := [[0.25, "Aman"], [0.55, "Agak berbahaya"], [0.85, "Berbahaya"], [9.0, "Sangat berbahaya"]]
var _regu: Array = []            # nomor murid yang dipilih untuk misi _untuk
var _untuk := 0
var _hal_regu := 0

func _misi() -> void:
	bagian = "papan"
	_frame(Vector2(1720, 1030), "Misi Luar", "令")
	var h := K.hbox(10)
	var grp := ButtonGroup.new()
	for t: String in ["papan", "jalan", "hasil"]: tabs_[t] = _tab(h, t, grp, t == bagian, func() -> void: bagian = t; sel = 0; _segar())
	info = K.label("", 22, K.MUTED)
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(info)
	body.add_child(h)
	_kiri(640)
	pager_.hide()
	_segar()

func _segar(fokus := "", _no := -1) -> void:
	var u: RefCounted = Sekte.murid
	tabs_.papan.text = "Papan misi %d" % u.papan_misi().size()
	tabs_.jalan.text = "Sedang jalan %d/%d" % [u.misi_jalan().size(), u.regu()]
	tabs_.hasil.text = "Kabar regu"
	info.text = "Misi selesai sejauh ini: %d" % u.hitung("misi_selesai")
	var r: Array = call("_daftar_" + bagian)
	_fill(r, {"papan": "Papan misi masih kosong." if Sekte.berdiri else "Sektemu belum berdiri, jadi belum ada yang menitipkan misi.", "jalan": "Tidak ada regu yang sedang keluar. Pilih misi di papan, lalu susun regunya.",
		"hasil": "Belum ada kabar dari misi mana pun."}[bagian])
	scroll.queue_sort()
	if fokus != "": _pegang(fokus)

func _daftar_papan() -> Array:
	return Sekte.murid.papan_misi().map(func(p: Dictionary) -> Dictionary:
		return {"id": p.no, "icon": p.barang.keys()[0] if p.barang else "stone", "name": p.nama, "sub": "Tingkat %d. %s, %d hari" % [p.tingkat, Wil.nama(p.wilayah), p.lama], "right": K.num(p.stone)})

func _daftar_jalan() -> Array:
	return Sekte.murid.misi_jalan().map(func(j: Dictionary) -> Dictionary:
		return {"id": j.no, "icon": j.barang.keys()[0] if j.barang else "stone", "name": j.nama, "sub": "%d orang di %s" % [j.anggota.size(), Wil.nama(j.wilayah)], "right": "%d hari lagi" % maxi(0, j.pulang - Sekte.hari)})

## Hasil misi hanya tercatat sebagai kabar sekte; yang terbaru di atas.
func _daftar_hasil() -> Array:
	var r := []
	for i in range(Sekte.log_kabar.size() - 1, -1, -1):
		var k: Dictionary = Sekte.log_kabar[i]
		if not (k.t.begins_with("Misi \"") or k.t.begins_with("Tidak ada yang pulang dari misi")): continue
		r.append({"id": i, "icon": "token", "dim": k.j != "baik", "name": k.t.get_slice("\"", 1), "sub": "Berhasil" if k.j == "baik" else "Gagal", "right": "Hari %d" % k.hari, "right_col": K.MUTED})
	return r

func _detail_misi(id: int) -> void:
	detail.add_theme_constant_override("separation", 10)
	call("_rinci_" + bagian, id)

func _judul(p: Dictionary) -> void:
	detail.add_child(K.label(p.nama, 34, K.PAPER, "judul"))
	detail.add_child(K.para(p.ket, 23))
	var h := K.hbox(14)
	h.add_child(K.label("Hadiah", 22, K.MUTED))
	for x: Array in [["stone", p.stone]] + p.barang.keys().map(func(b: String) -> Array: return [b, p.barang[b]]):
		h.add_child(K.pic(K.icon(x[0]), Vector2(36, 36)))
		h.add_child(K.label(K.num(x[1]) if x[0] == "stone" else "%s ×%d" % [D.ITEMS[x[0]].name, x[1]], 23, K.GOLD))
	h.add_child(K.gap())
	h.add_child(K.label("Jasa +%d per orang" % p.jasa, 22, K.MUTED))
	detail.add_child(h)

func _rinci_papan(no: int) -> void:
	var u: RefCounted = Sekte.murid
	if _untuk != no: _untuk = no; _regu = []; _hal_regu = 0
	var p: Dictionary = u._di_papan(no)
	_judul(p)
	var kata := ""
	for x: Array in BAHAYA: if kata == "" and p.bahaya <= x[0]: kata = x[1]
	detail.add_child(K.para("%s. %s Butuh %s orang selama %d hari. Tawaran ini hilang %d hari lagi." % [kata, "Paling parah cuma terluka." if p.tingkat <= 1 else "Kalau gagal, bisa ada yang tidak pulang.", str(p.min) if p.min == p.maks else "%d sampai %d" % [p.min, p.maks], p.lama, maxi(1, p.sampai - Sekte.hari)], 22, K.MUTED))
	var bisa: Array = u.semua().filter(func(m: Dictionary) -> bool: return u.boleh_tempur(m) and not u._di_medan(m.no)).map(func(m: Dictionary) -> Array: return [u.daya(m.no), m])
	# yang menganggur dulu, lalu yang terkuat
	bisa.sort_custom(func(a: Array, b: Array) -> bool: return a[1].tugas == "" if (a[1].tugas == "") != (b[1].tugas == "") else a[1].no < b[1].no if a[0] == b[0] else a[0] > b[0])
	var peluang: float = u.peluang_misi(no, _regu)
	_batang(detail, "Regu %d orang" % _regu.size() if _regu else "Pilih regunya", peluang, "Peluang berhasil %s" % _persen(peluang) if _regu else "", MERAH if peluang < 0.4 else K.GOLD if peluang < 0.7 else K.JADE)
	var penuh: bool = _regu.size() >= p.maks
	if bisa:
		var v := _gulung()
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 10)
		g.add_theme_constant_override("v_separation", 8)
		v.add_child(g)
		_hal_regu = clampi(_hal_regu, 0, (bisa.size() - 1) / PER_REGU)
		for x: Array in bisa.slice(_hal_regu * PER_REGU, (_hal_regu + 1) * PER_REGU): _orang_regu(g, x[1], x[0], penuh)
		var pg := K.hbox(12)
		pg.alignment = BoxContainer.ALIGNMENT_CENTER
		detail.add_child(pg)
		_isi_pager(pg, "r", _hal_regu, bisa.size(), PER_REGU, func(h: int) -> void: _hal_regu = h; _ulang(""))
	else: detail.add_child(K.gap())
	var why: String = "Tidak ada murid yang bisa berangkat. Mereka harus cukup umur, sehat, dan ada di rumah." if bisa.is_empty() else "Semua regu sedang keluar. %s Mission Hall untuk menambah regu." % ("Naikkan" if Sekte.bangunan.lv("aula_misi") > 0 else "Bangun") if u.misi_jalan().size() >= u.regu() else "Pilih paling sedikit %d orang." % p.min if _regu.size() < p.min else ""
	if why != "": detail.add_child(K.para(why, 22, MERAH))
	var h := K.hbox(12)
	var auto := K.button("Pilihkan", func() -> void: _pilihkan(p, bisa); _ulang("pilihkan"))
	auto.name = "pilihkan"
	_mati(auto, bisa.is_empty())
	h.add_child(auto)
	action = K.button("Berangkatkan", func() -> void:
		var c: Dictionary = u.kirim(no, _regu)
		if c.ok:
			_untuk = 0
			bagian = "jalan"
			tabs_.jalan.button_pressed = true
			sel = 1 << 20      # yang baru berangkat ada di paling bawah
		else: Bus.toast.emit(c.why); Sfx.play("denied")
		_segar(), true)
	action.name = "berangkat"
	action.size_flags_horizontal = SIZE_EXPAND_FILL
	_mati(action, why != "")
	h.add_child(action)
	detail.add_child(h)

## Regu terkecil yang peluangnya sudah bagus; kalau tidak ada, sebanyak yang boleh.
func _pilihkan(p: Dictionary, bisa: Array) -> void:
	_regu = []
	for x: Array in bisa:
		if _regu.size() >= p.maks or _regu.size() >= p.min and Sekte.murid.peluang_misi(p.no, _regu) >= 0.85: break
		_regu.append(x[1].no)

func _orang_regu(g: Container, m: Dictionary, daya: float, penuh: bool) -> void:
	var pilih: bool = m.no in _regu
	var kunci := "o_%d" % m.no
	var b := K.button("", func() -> void:
		if pilih: _regu.erase(m.no)
		else: _regu.append(m.no)
		_ulang(kunci))
	b.name = kunci
	b.custom_minimum_size = Vector2(0, 62)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.add_theme_stylebox_override("normal", K.box(Color("1c4a45") if pilih else K.INK3, K.JADE if pilih else K.LINE, 3 if pilih else 2))
	b.add_theme_stylebox_override("hover", K.box(Color("1c4a45") if pilih else K.INK3, K.JADE, 3))
	b.add_theme_stylebox_override("disabled", K.box(K.INK2, K.INK3, 2))
	_mati(b, penuh and not pilih)
	var h := K.hbox(10)
	h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	h.offset_left = 10; h.offset_right = -14
	var w := K.pic(tekstur(m, false), Vector2(46, 46))
	if m.tokoh == "": w.material = kain()
	h.add_child(w)
	var v := K.vbox(-4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label(m.nama, 21))
	v.add_child(K.label(_tugas_singkat(m), 18, K.MUTED))
	h.add_child(v)
	var d := K.label(K.num(daya), 21, K.GOLD)
	d.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(d)
	if b.disabled: h.modulate.a = 0.5
	b.add_child(h)
	g.add_child(b)

func _rinci_jalan(no: int) -> void:
	for j: Dictionary in Sekte.murid.misi_jalan():
		if j.no != no: continue
		_judul(j)
		_batang(detail, "Pulang %d hari lagi" % maxi(0, j.pulang - Sekte.hari), 1.0 - float(j.pulang - Sekte.hari) / j.lama, "Perjalanan %d hari" % j.lama, K.QI)
		_batang(detail, "Peluang berhasil", j.peluang, _persen(j.peluang))
		var v := _gulung()
		for n: int in j.anggota:
			var m: Dictionary = Sekte.murid.satu(n)
			_baris(v, "lihat%d" % n, tekstur(m, false), m.nama, "%s, %s" % [Sekte.murid.PANGKAT_NAMA[m.pangkat], Ranah.nama_tahap(m.tahap)], "Lihat", "", func() -> void: ui.open("murid", n, "misi"))

func _rinci_hasil(i: int) -> void:
	var k: Dictionary = Sekte.log_kabar[i]
	detail.add_child(K.label(k.t.get_slice("\"", 1), 34, K.PAPER, "judul"))
	detail.add_child(K.label("Hari %d. %s" % [k.hari, "Berhasil" if k.j == "baik" else "Gagal"], 23, K.JADE if k.j == "baik" else MERAH))
	detail.add_child(K.para(k.t, 26))
