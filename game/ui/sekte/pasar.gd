extends "res://ui/panels.gd"
## Pasar kota (beli, jual) dan dagang sekte (kios, karavan). arg = id kota; kosong = daerah tempat pemain berdiri. Semua aturan ada di Sekte.pasar.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const MERAH := Color("ff8a70")
var kota := ""
var bagian := ""              # beli | jual | kios | karavan
var sekte_bayar := false      # true = kas dan gudang sekte, false = uang dan tas pemain
var n := 1
var strip: HBoxContainer
var berita_: Label
var jalan_: HBoxContainer      # tombol ke urusan dagang lain, hanya di Beli dan Jual
var dompet: HBoxContainer      # pilihan tas atau gudang
var muat_: ScrollContainer     # muatan karavan, di bawah daftar kiri
var muatan_: VBoxContainer
var _di := ""                 # baris yang sedang diatur; ganti baris = setelan diulang
var _isi := {}                # kios: {barang, n, harga}; karavan: {tujuan, muatan, jaga}

func _pasar() -> void:
	kota = arg if arg is String else World.peta
	var ada: bool = Wil.kota(kota)
	if kota == World.peta: Sekte.lapak.catat(kota)
	_frame(Vector2(1600, 1010), "Pasar " + _tempat(kota) if ada else "Dagang Sekte", "市")
	strip = K.hbox(34)
	body.add_child(strip)
	berita_ = K.para("", 22, K.GOLD)
	body.add_child(berita_)
	var pilihan := (["beli", "jual"] if ada else []) + (["kios", "karavan"] if Sekte.berdiri else [])
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	for p: String in pilihan: tabs.add_child(_tab({"beli": "Beli", "jual": "Jual", "kios": "Kios sekte", "karavan": "Karavan"}[p], grp, p == pilihan[0], func() -> void: bagian = p; sel = 0; _di = ""; _segar()))
	tabs.add_child(K.gap())
	if ada and Sekte.berdiri:
		var g2 := ButtonGroup.new()
		dompet = K.hbox(10)
		tabs.add_child(dompet)
		dompet.add_child(_tab("Tas sendiri", g2, true, func() -> void: sekte_bayar = false; _di = ""; _segar()))
		dompet.add_child(_tab("Gudang sekte", g2, false, func() -> void: sekte_bayar = true; _di = ""; _segar()))
	body.add_child(tabs)
	_split(true)
	muat_ = ScrollContainer.new()
	muat_.size_flags_vertical = SIZE_EXPAND_FILL
	muat_.size_flags_stretch_ratio = 2.2
	muat_.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	muat_.follow_focus = true
	scroll.get_parent().add_child(muat_)
	muatan_ = K.vbox(8)
	muatan_.size_flags_horizontal = SIZE_EXPAND_FILL
	muat_.add_child(muatan_)
	if ada: _jalan_lain()
	bagian = pilihan[0] if pilihan else "kios"
	_segar()

## Urusan dagang lain di kota ini; Esc dari sana kembali ke pasar.
func _jalan_lain() -> void:
	var h := K.hbox(10)
	jalan_ = h
	for x: Array in [["Gelar lapak", "lapak", "", true], ["Papan pesanan", "pesanan", "pasar", true], ["Balai lelang", "lelang", "pasar", Sekte.lapak.LELANG.has(kota)], ["Buku dagang", "buku", "pasar", true]]:
		if not x[3]: continue
		var b := K.button(x[0], func() -> void: ui.open(x[1], kota, x[2]))
		b.name = "ke_" + x[1]
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(b)
	body.add_child(h)

func _tab(t: String, grp: ButtonGroup, nyala: bool, cb: Callable) -> Button:
	var b := K.button(t, cb)
	b.toggle_mode = true
	b.button_group = grp
	b.custom_minimum_size.x = 170
	b.button_pressed = nyala
	b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2, Vector2(22, 8)))
	b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
	return b

static func _tempat(id: String) -> String: return D.PETA[id].nama      # pulau dan daerah benua
static func _persen(v: float) -> String: return "%d%%" % roundi(v * 100.0)
func _nama(id: String) -> String: return D.ITEMS[id].name
func _punya(id: String) -> int: return Sekte.kas.gudang(id) if sekte_bayar else GS.item_count(id)
func _uang() -> int: return Sekte.kas.isi() if sekte_bayar else GS.stones
## Harga di sini dibanding harga umum benua, belum termasuk bagian pedagang.
func _banding(id: String) -> float: return Sekte.pasar.harga_beli(kota, id, 1) / (Barang.harga(id) * Sekte.pasar.BELI)

func _segar(to_action := false) -> void:
	for c in strip.get_children(): strip.remove_child(c); c.queue_free()
	var isi := []
	if bagian in ["beli", "jual"]:
		var p: String = "" if Wil.PULAU.has(kota) else Sekte.wilayah.pemilik(kota)
		if not Wil.PULAU.has(kota): isi.append(["Dikuasai", "Sektemu" if p == "kita" else Sekte.faksi.F[p].nama if p != "" else "Tidak ada"])
		if p != "": isi.append(["Pajak", Sekte.wilayah.PAJAK[Sekte.wilayah.info(kota).pajak]])
		isi.append(["Uang pedagang hari ini", K.num(Sekte.pasar.kas_kota(kota))])
	else: isi.append(["Untung dagang selama ini", K.num(Sekte.pasar.s.laba)])
	if Sekte.berdiri: isi.append_array([["Kas sekte", K.num(Sekte.kas.isi())], ["Ruang gudang", K.num(Sekte.kas.ruang())]])
	for x: Array in isi:
		var h := K.hbox(10)
		h.add_child(K.label(x[0], 22, K.MUTED)); h.add_child(K.label(x[1], 24, K.JADE))
		strip.add_child(h)
	for w: HBoxContainer in [dompet, jalan_, alat_cari]: if w: w.visible = bagian in ["beli", "jual"]
	var kabar: Array = Sekte.pasar.berita(kota) if bagian in ["beli", "jual"] else []
	var tutup: bool = bagian in ["beli", "jual"] and Sekte.pasar.tertutup(kota)
	berita_.visible = tutup or not kabar.is_empty()
	berita_.text = "Pedagang di sini dilarang melayani sektemu. Datanglah dengan menyamar." if tutup else "Kabar: " + kabar[0].teks if kabar else ""
	berita_.add_theme_color_override("font_color", MERAH if tutup else K.GOLD)
	var r: Array = call("_daftar_" + bagian)
	var kosong: String = {"beli": "Tidak ada barang di pasar ini.", "jual": "Tidak ada barangmu yang dibeli di kota ini.", "kios": "Sektemu belum punya kios. Bangun Market Street dulu.", "karavan": ""}[bagian]
	if alat_cari.visible: _sajikan(r, kosong, to_action)
	else: _fill(r, kosong, to_action)
func _saring_ulang() -> void: _segar()

func _daftar_beli() -> Array:
	var r := []
	for id: String in Sekte.pasar.barang(kota):
		if Sekte.pasar.stok(kota, id) < 1: continue
		var b := _banding(id)
		r.append({"id": id, "icon": id, "name": _nama(id), "sub": "Stok %d. %s" % [Sekte.pasar.stok(kota, id), _kata(b)], "right": K.num(Sekte.pasar.harga_beli(kota, id, 1)), "right_col": K.JADE if b < 0.85 else MERAH if b > 1.25 else K.GOLD, "b": b, "n": Sekte.pasar.stok(kota, id), "h": Sekte.pasar.harga_beli(kota, id, 1)})
	r.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return a.b < c.b)
	return r

func _kata(b: float) -> String: return "Lebih murah %s" % _persen(1.0 - b) if b < 0.97 else "Lebih mahal %s" % _persen(b - 1.0) if b > 1.03 else "Harga biasa"

func _daftar_jual() -> Array:
	var r := []
	for id: String in Sekte.pasar.barang(kota):
		if _punya(id) < 1: continue
		var b := _banding(id) if Sekte.pasar.stok(kota, id) > 0 else 2.5
		r.append({"id": id, "icon": id, "name": _nama(id), "sub": "Punya %d. %s" % [_punya(id), _kata(b)], "right": K.num(Sekte.pasar.harga_jual(kota, id, 1)), "right_col": K.JADE if b > 1.25 else MERAH if b < 0.85 else K.GOLD, "b": b, "n": _punya(id), "h": Sekte.pasar.harga_jual(kota, id, 1)})
	r.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return a.b > c.b)
	return r

func _daftar_kios() -> Array:
	return Sekte.pasar.kios().map(func(k: Dictionary) -> Dictionary:
		var ada: bool = k.sisa > 0
		return {"id": k.no, "icon": k.barang if ada else "stone", "dim": not ada or not k.buka, "name": "Kios %d: %s" % [k.no, _nama(k.barang) if ada else "kosong"],
			"sub": "Tutup, kurang petugas" if not k.buka else "Sisa %d. Kemarin laku %d" % [k.sisa, k.laku] if ada else "Isi dari gudang sekte", "right": K.num(k.harga) if ada else ""})

func _daftar_karavan() -> Array:
	var jalan: Array = Sekte.pasar.karavan()
	var r := [{"id": 0, "icon": "token", "name": "Kirim karavan", "sub": "%d dari %d sedang jalan" % [jalan.size(), Sekte.pasar.karavan_maks()], "right": ""}]
	for k: Dictionary in jalan:
		var sisa: int = maxi(0, (k.pulang if k.sampai else k.tiba) - Sekte.hari)
		r.append({"id": k.no, "icon": k.muatan.keys()[0] if k.muatan else "stone", "name": "Ke " + _tempat(k.tujuan), "sub": "Menunggu gudang kosong" if k.tunggu else "Perjalanan pulang" if k.sampai else "Sedang berangkat", "right": "%d hari" % sisa})
	return r

# ---------- rincian ----------
func _detail_pasar(id: Variant) -> void:
	var kunci := bagian + str(id)
	if _di != kunci:
		_di = kunci
		n = 1
		_isi = {}
	muat_.visible = bagian == "karavan" and id is int and id == 0
	call("_rinci_" + bagian, id)

## Ulang rincian tanpa melepas fokus dari tombol yang barusan ditekan.
func _ulang(tombol: String) -> void:
	_select(sel)
	var b := body.find_child(tombol, true, false) as Button
	if b: K.focus(b)

## Baris pengatur: nama, tombol-tombol langkah, nilai di tengah. langkah = [[teks, perubahan]], separuh pertama di kiri nilai.
func _setel(wadah: Container, kunci: String, nama_: String, nilai: String, langkah: Array, ubah: Callable, icon := "") -> void:
	_setel_di(wadah, kunci, nama_, nilai, langkah, func(d: int, tombol: String) -> void: ubah.call(d); _ulang(tombol), icon)

func _jumlah(maks: int) -> void:
	n = clampi(n, 1, maxi(1, maks))
	_setel(detail, "n", "Jumlah", str(n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Maks", 1 << 30]], func(d: int) -> void: n = clampi(n + d, 1, maxi(1, maks)))

func _batang(nama_: String, isi: float, teks: String, warna := Color.TRANSPARENT) -> void:
	_stat(nama_, teks)
	var c := Control.new()
	c.custom_minimum_size.y = 12
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), K.INK3)
		c.draw_rect(Rect2(0, 0, c.size.x * clampf(isi, 0.0, 1.0), c.size.y), warna if warna.a > 0.0 else K.JADE if isi > 0.3 else MERAH))
	detail.add_child(c)

var asal_ := false             # rincian menampilkan asal dan guna barang, bukan harga kota lain; keduanya sekaligus tidak muat
func _kepala(id: String, sub: String) -> void:
	_title_block(id, _nama(id), sub, D.ITEMS[id].desc)
	var b := K.button("Lihat harga" if asal_ else "Asal dan guna", func() -> void: asal_ = not asal_; _ulang("asal"))
	b.name = "asal"
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	var atas := detail.get_child(detail.get_child_count() - 2)
	atas.add_child(K.gap())
	atas.add_child(b)
	if asal_: return
	var st: int = Sekte.pasar.stok(kota, id)
	var tg: int = Sekte.pasar.target(kota, id)
	_batang("Stok kota", float(st) / tg / 1.5, "%d, biasanya %d" % [st, tg])

## Harga di kota lain yang masih kamu ingat, termahal dulu; kota ini tidak ikut.
func _ingat(id: String, maks := 3) -> void:
	var ada: Array = Sekte.lapak.ingat_harga(id).filter(func(x: Dictionary) -> bool: return x.kota != kota)
	if ada.is_empty(): return
	detail.add_child(K.label("Yang kamu ingat", 21, K.JADE))
	for x: Dictionary in ada.slice(0, maks): _stat("%s, %s" % [_tempat(x.kota), x.kapan], "jual %d%s" % [x.jual, ", beli %d" % x.beli if x.beli > 0 else ""])

func _beli_maks(id: String) -> int:
	var lo := 0
	var hi: int = mini(Sekte.pasar.stok(kota, id), Sekte.pasar.N_MAKS)
	if sekte_bayar: hi = mini(hi, Sekte.kas.ruang())
	while lo < hi:
		var m := (lo + hi + 1) / 2
		if Sekte.pasar.harga_beli(kota, id, m) <= _uang(): lo = m
		else: hi = m - 1
	return lo

func _rinci_beli(id: String) -> void:
	_kepala(id, _kata(_banding(id)))
	var maks := _beli_maks(id)
	_jumlah(maks)
	var h: int = Sekte.pasar.harga_beli(kota, id, n)
	if not asal_: _stat("Harga rata-rata", ("%.1f" % (float(h) / n)).replace(".", ","))
	_need_line("stone", "Kas sekte" if sekte_bayar else "Uangmu", _uang(), h)
	if asal_: _info_barang(id)
	else: _ingat(id)
	_act("Beli %d" % n, maks > 0 and not Sekte.pasar.tertutup(kota), "Tidak bisa beli di sini." if maks > 0 else "Gudang sekte penuh." if sekte_bayar and Sekte.kas.ruang() < 1 else "Spirit stone tidak cukup.", func() -> void:
		Sekte.pasar.beli(kota, id, n, sekte_bayar)
		_segar(true))

func _rinci_jual(id: String) -> void:
	_kepala(id, "Punya %d" % _punya(id))
	var maks: int = Sekte.pasar.serap(kota, id, mini(_punya(id), Sekte.pasar.N_MAKS), Sekte.pasar.kas_kota(kota)).x
	_jumlah(maks)
	var h: int = Sekte.pasar.harga_jual(kota, id, n)
	if not asal_: _stat("Harga rata-rata", ("%.1f" % (float(h) / n)).replace(".", ","))
	_stat("Kamu terima", K.num(h))
	var m: Array = Sekte.pasar.s.modal.get(id, [0, 0])
	if m[0] >= n and not asal_:
		var laba := h - ceili(float(m[1]) * n / m[0])
		_stat("Untung dari harga beli" if laba >= 0 else "Rugi dari harga beli", K.num(absi(laba)))
	if asal_: _info_barang(id)
	else: _ingat(id)
	_act("Jual %d" % n, not GS.kunci.has(id) and maks > 0 and h > 0 and not Sekte.pasar.tertutup(kota), GS.tolak_jual(id) + "." if GS.kunci.has(id) else "Uang pedagang sudah habis. Kembali besok." if maks < 1 else "Terlalu murah kalau dijual sedikit.", func() -> void:
		Sekte.pasar.jual(kota, id, n, sekte_bayar)
		_segar(true))

func _rinci_kios(no: int) -> void:
	var k: Dictionary = Sekte.pasar.kios()[no - 1]
	var ada: bool = k.sisa > 0
	var pilihan: Array = Sekte.kas.isi_gudang().keys().filter(func(id: String) -> bool: return Barang.dagang(id) and (Sekte.kas.gudang(id) > 0 or id == k.barang))
	if ada and not k.barang in pilihan: pilihan.push_front(k.barang)
	if pilihan.is_empty():
		detail.add_child(K.para("Gudang sekte kosong. Taruh barang di gudang dulu, lalu isi kiosnya dari sini.", 25, K.MUTED))
		return
	if _isi.is_empty():
		var awal: String = k.barang if ada else pilihan[0]
		_isi = {"barang": awal, "n": k.sisa if ada else mini(50, Sekte.kas.gudang(awal)), "harga": k.harga if ada else _pantas(awal)}
	var id: String = _isi.barang
	var stok: int = Sekte.kas.gudang(id) + (k.sisa if k.barang == id else 0)
	_title_block(id, _nama(id), "Kios %d. Di gudang %d" % [no, Sekte.kas.gudang(id)], D.ITEMS[id].desc)
	_setel(detail, "barang", "Barang", "%d/%d" % [pilihan.find(id) + 1, pilihan.size()], [["<", -1], [">", 1]], func(d: int) -> void:
		var b: String = pilihan[posmod(pilihan.find(id) + d, pilihan.size())]
		_isi = {"barang": b, "n": mini(50, Sekte.kas.gudang(b) + (k.sisa if k.barang == b else 0)), "harga": _pantas(b)})
	_setel(detail, "n", "Jumlah", str(_isi.n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10]], func(d: int) -> void: _isi.n = clampi(_isi.n + d, 1, mini(stok, Sekte.pasar.N_MAKS)))
	var lompat := maxi(2, _pantas(id) / 10)
	_setel(detail, "harga", "Harga satuan", K.num(_isi.harga), [["-%d" % lompat, -lompat], ["-1", -1], ["+1", 1], ["+%d" % lompat, lompat]], func(d: int) -> void: _isi.harga = maxi(1, _isi.harga + d); Sfx.play("tawar"))
	_stat("Harga umum", str(roundi(Sekte.pasar.wajar(id))))
	var laku: float = Sekte.pasar.taksir_kios(no, id, _isi.harga)
	_stat("Kira-kira laku sehari", str(mini(_isi.n, roundi(laku))) if laku >= 1.0 else "1 tiap %d hari" % ceili(1.0 / laku) if laku > 0.0 else "Tidak ada, kemahalan")
	_stat("Masuk kas sehari", K.num(minf(_isi.n, laku) * _isi.harga))
	_penjaga_kios(no)
	if ada:
		var b := K.button("Kosongkan kios", func() -> void: Sekte.pasar.atur_kios(no, "", 0, 0); _di = ""; _segar())
		detail.add_child(b)
	_act("Pasang", k.buka and _isi.n > 0 and not (GS.kunci.has(id) and id != k.barang), GS.tolak_jual(id) + "." if GS.kunci.has(id) and k.buka else "Kios ini tutup. Market Street kurang petugas.", func() -> void:
		if Sekte.pasar.atur_kios(no, id, _isi.n, _isi.harga): _di = ""
		_segar(true))

## Siapa yang menjaga kios ini: watak murid ikut menentukan lakunya.
func _penjaga_kios(no: int) -> void:
	var jaga: Array = Sekte.lapak.penjaga()
	var kini: Array = jaga.filter(func(x: Dictionary) -> bool: return x.kios == no)
	if jaga.size() > 1 and kini:
		var i: int = jaga.find(kini[0])
		_setel(detail, "jaga", "Penjaga " + kini[0].nama, "%+d%%" % roundi((kini[0].laku - 1.0) * 100.0), [["<", -1], [">", 1]], func(d: int) -> void:
			var c: Dictionary = Sekte.lapak.atur_jaga(no, jaga[posmod(i + d, jaga.size())].no)
			if not c.ok: Bus.toast.emit(c.why))
	elif kini: _stat("Penjaga " + kini[0].nama, "%+d%%" % roundi((kini[0].laku - 1.0) * 100.0))
	if kini and kini[0].kabar != "": detail.add_child(K.para(kini[0].kabar, 21, K.GOLD))

func _pantas(id: String) -> int: return maxi(1, roundi(Sekte.pasar.wajar(id)))

func _rinci_karavan(no: int) -> void:
	if no > 0: return _karavan_jalan(no)
	var kota_: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))
	kota_.sort_custom(func(a: String, b: String) -> bool: return a < b if Wil.jarak(a, Wil.RUMAH) == Wil.jarak(b, Wil.RUMAH) else Wil.jarak(a, Wil.RUMAH) < Wil.jarak(b, Wil.RUMAH))
	if _isi.is_empty(): _isi = {"tujuan": kota_[0], "muatan": {}, "jaga": 0}
	var ke: String = _isi.tujuan
	detail.add_child(K.label(_tempat(ke), 36, K.PAPER, "judul"))
	_setel(detail, "ke", "Provinsi " + Wil.PROVINSI[Wil.provinsi(ke)].nama, "%d/%d" % [kota_.find(ke) + 1, kota_.size()], [["<", -1], [">", 1]], func(d: int) -> void:
		_isi.tujuan = kota_[posmod(kota_.find(ke) + d, kota_.size())]
		for id: String in _isi.muatan.keys(): if not _diterima(_isi.tujuan, id): _isi.muatan.erase(id))
	var orang: Array = Sekte.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and Sekte.murid.boleh_tempur(m))
	orang.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Sekte.murid.daya(a.no) > Sekte.murid.daya(b.no))
	_isi.jaga = mini(_isi.jaga, orang.size())
	_setel(detail, "jaga", "Murid pengawal, %d menganggur" % orang.size(), str(_isi.jaga), [["-1", -1], ["+1", 1]], func(d: int) -> void: _isi.jaga = clampi(_isi.jaga + d, 0, mini(10, orang.size())))
	var regu := orang.slice(0, _isi.jaga).map(func(m: Dictionary) -> int: return m.no)
	var total := 0
	for id: String in _isi.muatan: total += _isi.muatan[id]
	var v := muatan_
	for c in v.get_children(): v.remove_child(c); c.queue_free()
	v.add_child(K.label("Muatan %d dari %d" % [total, Sekte.pasar.MUATAN], 24, K.GOLD))
	for id: String in Sekte.kas.isi_gudang():
		if Sekte.kas.gudang(id) < 1 or not _diterima(ke, id): continue
		_setel(v, "m_" + id, _nama(id), "%d/%d" % [_isi.muatan.get(id, 0), Sekte.kas.gudang(id)], [["-10", -10], ["+10", 10], ["Semua", Sekte.pasar.MUATAN]], func(d: int) -> void:
			var kini: int = _isi.muatan.get(id, 0)
			var jadi := clampi(kini + d, 0, mini(Sekte.kas.gudang(id), kini + Sekte.pasar.MUATAN - total))
			if jadi > 0: _isi.muatan[id] = jadi
			else: _isi.muatan.erase(id), id)
	if v.get_child_count() == 1: v.add_child(K.para("Tidak ada barang di gudang yang dibeli kota ini.", 23, K.MUTED))
	var kira: Dictionary = Sekte.pasar.perkiraan(ke, _isi.muatan, regu)
	if kira.why == "":
		_stat("Pulang pergi", "%d hari" % kira.hari)
		_stat("Laku", "%d dari %d" % [kira.laku, total])
		if kira.laku < total: detail.add_child(K.para("Uang pedagang di sana terbatas, sisanya dibawa pulang.", 21, K.MUTED))
		_stat("Hasil jualan", K.num(kira.hasil))
		_stat("Ongkos jalan", K.num(kira.biaya))
		_stat("Untung di atas nilai barang" if kira.untung >= 0 else "Rugi dari nilai barang", K.num(absi(kira.untung)), K.PAPER if kira.untung >= 0 else MERAH)
		_batang("Peluang selamat", 1.0 - kira.risiko, _persen(1.0 - kira.risiko))
	_act("Berangkatkan", kira.why == "", kira.why, func() -> void:
		var h: Dictionary = Sekte.pasar.kirim_karavan(ke, _isi.muatan, regu)
		if h.ok: _di = ""
		else: Bus.toast.emit(h.why); Sfx.play("denied")
		_segar(true))

## Dibeli pedagangnya, atau sudah dipesan orang di sana.
static func _diterima(ke: String, id: String) -> bool: return id in Sekte.pasar.barang(ke) or Sekte.lapak.dipesan(ke, id)

func _karavan_jalan(no: int) -> void:
	for k: Dictionary in Sekte.pasar.karavan():
		if k.no != no: continue
		detail.add_child(K.label("Karavan ke " + _tempat(k.tujuan), 36, K.PAPER, "judul"))
		_stat("Sampai di kota" if not k.sampai else "Sampai di rumah", "%d hari lagi" % maxi(0, (k.pulang if k.sampai else k.tiba) - Sekte.hari))
		if k.uang > 0: _stat("Membawa pulang", "%s spirit stone" % K.num(k.uang))
		_stat("Pengawal", ", ".join(k.murid.map(func(m: int) -> String: return Sekte.murid.satu(m).get("nama", "?"))) if k.murid else "Tidak ada")
		for id: String in k.muatan: _need_line(id, _nama(id), k.muatan[id], 0)
