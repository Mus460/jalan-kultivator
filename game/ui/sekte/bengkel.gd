extends "res://ui/sekte/sekte.gd"
## Pesanan bengkel sekte: racik (pil), tempa (senjata, jimat), tenun (jubah). arg = jalur yang dibuka dulu. Aturan ada di Sekte.bangunan.
const JALUR := {"racik": "Racik pil", "tempa": "Tempa", "tenun": "Tenun"}
var jalur := "racik"          # atau "pesan"
var n := 1
var _di := ""
var tab_pesan: Button
var ket_: Label

func _bengkel() -> void:
	_frame(Vector2(1600, 940), "Bengkel", "工")
	var B: RefCounted = Sekte.bangunan
	if arg is String and (JALUR.has(arg) or arg in B.JALUR.values()): jalur = arg if JALUR.has(arg) else B.JALUR.find_key(arg)      # nama jalur atau nama gedungnya
	else: for j: String in JALUR: if B.lv(B.JALUR[j]) > 0: jalur = j; break
	var h := K.hbox(10)
	var g := ButtonGroup.new()
	for j: String in JALUR: h.add_child(_tab(JALUR[j], g, j == jalur, func() -> void: jalur = j; sel = 0; _segar()))
	tab_pesan = _tab("", g, false, func() -> void: jalur = "pesan"; sel = 0; _segar(), 230.0)
	h.add_child(tab_pesan)
	h.add_child(K.gap())
	if B.lv("alkimia") > 0 and B.di_rumah(): h.add_child(K.button("Racik sendiri", func() -> void: ui.open("craft", null, "bengkel")))
	body.add_child(h)
	ket_ = K.para("", 22, K.GOLD)
	body.add_child(ket_)
	_split()
	_segar()

func _segar(to_action := false) -> void:
	var B: RefCounted = Sekte.bangunan
	tab_pesan.text = "Pesanan (%d)" % B.pesanan().size()
	if jalur == "pesan":
		ket_.text = "Dikerjakan dari atas. Yang bahannya belum ada dilewati dulu."
		_fill(_daftar_pesan(), "Belum ada pesanan. Pilih barang di bagian racik, tempa, atau tenun.", to_action)
		return
	var tempat: String = B.JALUR[jalur]
	var ini: Array = B.daftar().filter(func(b: Dictionary) -> bool: return b.id == tempat and b.lv > 0)
	var orang: int = ini.reduce(func(a: int, b: Dictionary) -> int: return a + B.petugas(b.no), 0)
	var butuh: int = ini.reduce(func(a: int, b: Dictionary) -> int: return a + B.butuh_petugas(b.no), 0)
	ket_.text = "%s tingkat %d, petugas %d dari %d, tenaga %s sehari." % [Bgn.B[tempat][0], B.lv(tempat), orang, butuh, _satuan(B.efek(jalur))] if ini else "%s belum dibangun, jadi belum bisa menerima pesanan." % Bgn.B[tempat][0]
	ket_.add_theme_color_override("font_color", K.GOLD if ini and orang > 0 else MERAH)
	_fill(_daftar_resep(), "", to_action)

func _daftar_resep() -> Array:
	var B: RefCounted = Sekte.bangunan
	var r := []
	for id: String in B.RESEP:
		if B.RESEP[id][0] != jalur: continue
		var c: Dictionary = B.boleh_pesan(id)
		r.append({"id": id, "icon": id, "name": _nama(id), "sub": c.why if not c.ok else "Bahan cukup untuk %d" % _bahan_maks(id) if _bahan_maks(id) > 0 else "Bahan di gudang kurang", "right": "×%d" % Sekte.kas.gudang(id), "dim": not c.ok, "lv": B.butuh_lv(id)})
	r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Barang.harga(a.id) < Barang.harga(b.id) if a.lv == b.lv else a.lv < b.lv)
	return r

func _bahan_maks(id: String) -> int:
	var m := 999
	for k: String in Sekte.bangunan.RESEP[id][1]: m = mini(m, Sekte.kas.gudang(k) / Sekte.bangunan.RESEP[id][1][k])
	return m

func _daftar_pesan() -> Array:
	var B: RefCounted = Sekte.bangunan
	var r := []
	for i in B.pesanan().size():
		var p: Dictionary = B.pesanan()[i]
		r.append({"id": i, "icon": p.id, "name": "%s ×%d" % [_nama(p.id), p.n], "sub": p.tunggu if p.tunggu != "" else JALUR[B.RESEP[p.id][0]], "right": "%d%%" % roundi(100.0 * p.maju / B.tenaga(p.id)), "right_col": MERAH if p.tunggu != "" else K.GOLD})
	return r

## Hari sampai pesanan ini selesai, termasuk yang mengantre lebih dulu di jalur yang sama; -1 = tidak ada yang mengerjakan.
func _lama(id: String, banyak: int, sebelum: int) -> int:
	var B: RefCounted = Sekte.bangunan
	var j: String = B.RESEP[id][0]
	if B.efek(j) <= 0.0: return -1
	var kerja: float = B.tenaga(id) * banyak
	for p: Dictionary in B.pesanan().slice(0, sebelum): if B.RESEP[p.id][0] == j: kerja += B.tenaga(p.id) * p.n - p.maju
	return maxi(1, ceili(kerja / B.efek(j) - 0.0001))

func _detail_bengkel(id: Variant) -> void:
	if id is int:
		_rinci_pesan(id)
		return
	var B: RefCounted = Sekte.bangunan
	if _di != id: _di = id; n = 1
	var resep: Dictionary = B.RESEP[id][1]
	_title_block(id, _nama(id), "Di gudang %d" % Sekte.kas.gudang(id), D.ITEMS[id].desc)
	_setel("n", "Jumlah", str(n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Pas bahan", 0]], func(d: int) -> void: n = clampi(n + d if d else _bahan_maks(id), 1, 999))
	var modal := 0
	var kurang := {}
	for k: String in resep:
		modal += Barang.harga(k) * resep[k] * n
		if Sekte.kas.gudang(k) < resep[k] * n: kurang[k] = resep[k] * n - Sekte.kas.gudang(k)
	var total := {}
	for k: String in resep: total[k] = resep[k] * n
	_bahan(total, false)
	var lama := _lama(id, n, B.pesanan().size())
	_stat("Kira-kira selesai", "Belum ada petugas" if lama < 0 else "%d hari" % lama)
	_stat("Harga umum bahan  →  barang jadi", "%s  →  %s" % [K.num(modal), K.num(Barang.harga(id) * n)])
	var titip := {}
	for k: String in kurang: if GS.item_count(k) > 0: titip[k] = mini(kurang[k], GS.item_count(k))
	if titip:
		var b := K.button("Titip bahan dari tasmu: " + ", ".join(titip.keys().map(func(k: String) -> String: return "%d %s" % [titip[k], _nama(k)])), func() -> void:
			for k: String in titip: Sekte.kas.titip(k, titip[k])
			_segar(true))
		b.add_theme_font_size_override("font_size", 21)
		b.clip_text = true
		detail.add_child(b)
	elif kurang: detail.add_child(K.para("Boleh dipesan dulu, dikerjakan begitu bahannya ada.", 21, K.GOLD))
	var c: Dictionary = B.boleh_pesan(id, n)
	if c.ok: _pesan_bahan(id, n)
	_act("Pesan %d" % n, c.ok, c.why + "." if c.why else "", func() -> void:
		if B.pesan(id, n).ok: Sfx.play("craft"); n = 1
		_segar(true))

func _pesan_bahan(id: String, banyak: int) -> void:
	var ongkos: int = GS.harga_pesan(Sekte.bangunan.kurang(id, banyak)) if banyak > 0 else 0
	if ongkos > 0: _tombol_pesan("Pesan bahan yang kurang: %s dari kas" % K.num(ongkos), Sekte.kas.isi() >= ongkos, "Kas sekte belum cukup untuk memesannya." if Sekte.kas.isi() < ongkos else "", func() -> void:
		if Sekte.bangunan.pesan_bahan(id, banyak).ok: Sfx.play("coin")
		_segar(true))

func _rinci_pesan(ke: int) -> void:
	var B: RefCounted = Sekte.bangunan
	var p: Dictionary = B.pesanan()[ke]
	_title_block(p.id, _nama(p.id), "Sisa %d buah" % p.n, D.ITEMS[p.id].desc)
	var c := Control.new()
	c.custom_minimum_size.y = 14
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), K.INK3)
		c.draw_rect(Rect2(0, 0, c.size.x * p.maju / B.tenaga(p.id), c.size.y), K.JADE))
	_stat("Buah yang sedang dikerjakan", "%d%%" % roundi(100.0 * p.maju / B.tenaga(p.id)))
	detail.add_child(c)
	var lama := _lama(p.id, p.n, ke) if B.efek(B.RESEP[p.id][0]) > 0.0 else -1
	_stat("Kira-kira semua selesai", "Belum ada petugas" if lama < 0 else "%d hari, kalau bahannya ada" % lama)
	if p.tunggu != "": detail.add_child(K.para(p.tunggu + ".", 24, MERAH))
	detail.add_child(K.para("Untuk satu buah:", 22, K.MUTED))
	_bahan(B.RESEP[p.id][1], false)
	_pesan_bahan(p.id, p.n - int(p.maju > 0.0))
	if p.maju > 0.0: detail.add_child(K.para("Kalau dibatalkan, bahan yang sedang dikerjakan kembali ke gudang.", 21, K.MUTED))
	_act("Batalkan pesanan", true, "", func() -> void:
		B.batal(ke)
		_segar())
