extends "res://ui/sekte/sekte.gd"
## Kas dan gudang sekte: setor, tarik, titip, ambil, dan laporan 24 hari. arg = bagian yang dibuka dulu.
const SEBAB := {"hasil": "Hasil rumah", "dagang": "Dagang", "pajak": "Pajak daerah", "upeti": "Upeti", "misi": "Misi murid", "karavan": "Karavan", "gaji": "Gaji murid", "pangan": "Beli makan", "bangun": "Bangunan",
	"rawat": "Perawatan", "perang": "Perang", "hadiah": "Hadiah", "cerita": "Peristiwa", "setor": "Setoranmu", "tarik": "Kamu tarik", "curi": "Dicuri"}
const JENIS_BARANG := {"pangan": "Bahan makan", "bahan": "Bahan", "khas": "Bahan khas daerah", "inti": "Inti siluman", "pil": "Pil", "terobosan": "Pil terobosan", "senjata": "Senjata", "jubah": "Jubah", "jimat": "Jimat", "mewah": "Barang mewah", "khusus": "Barang khusus"}
const KELUAR := Color("ff8a70")
## urusan otomatis -> [gambar, nama, kapan, keterangan]
const URUS := {
	"setor": ["b_s_gudang", "Setor bahan saat pulang", "Tiap tiba di Cloudrest Peak", "Begitu kamu sampai di rumah, semua bahan di tasmu langsung masuk gudang. Pil, alat, bahan pil terobosanmu, dan barang yang diminta misi tetap di tas."],
	"petugas": ["b_s_asrama", "Old Gu mengatur petugas", "Tiap pagi", "Old Gu mengisi bangunan yang kurang petugas dengan murid yang menganggur, mulai dari yang bakatnya kecil. Yang sudah punya tugas tidak dipindah."],
	"beras": ["b_s_sawah", "Old Gu membeli beras", "Tiap pagi, bila kurang dari 5 hari", "Kalau makanan di gudang kurang dari 5 hari, Old Gu membeli beras di kota dekat rumah yang paling murah, dibayar dari kas. Harganya harga pasar ditambah sedikit upah angkut."],
}
var bagian := "kas"
var n := 0
var _di := ""
var strip: HBoxContainer
var setor_: Button
var masuk := {}               # yang baru saja disetor sekaligus

func _gudang() -> void:
	_frame(Vector2(1600, 940), "Kas & Gudang", "庫")
	if arg in ["kas", "titip", "ambil", "laporan", "urus"]: bagian = arg
	strip = K.hbox(40)
	body.add_child(strip)
	var h := K.hbox(10)
	var g := ButtonGroup.new()
	for x: Array in [["kas", "Kas"], ["titip", "Titip barang"], ["ambil", "Ambil barang"], ["laporan", "Laporan"], ["urus", "Urusan harian"]]:
		h.add_child(_tab(x[1], g, x[0] == bagian, func() -> void: bagian = x[0]; sel = 0; _segar(), 200.0))
	h.add_child(K.gap())
	setor_ = K.button("", func() -> void:
		masuk = Sekte.kas.setor_bahan()
		Sfx.play("pickup")
		for t: Button in g.get_buttons(): t.set_pressed_no_signal(false)
		bagian = "masuk"; sel = 0; _segar())
	h.add_child(setor_)
	body.add_child(h)
	_split()
	_segar()

func _segar(to_action := false) -> void:
	for c in strip.get_children(): strip.remove_child(c); c.queue_free()
	var muat_n: int = Sekte.kas.muat_gudang()
	var sehari := _pengeluaran()
	for x: Array in [["Kas sekte", K.num(Sekte.kas.isi())], ["Uangmu", K.num(GS.stones)], ["Isi gudang", "%s dari %s" % [K.num(muat_n - Sekte.kas.ruang()), K.num(muat_n)]], ["Pengeluaran sehari", K.num(sehari)]]:
		var h := K.hbox(10)
		h.add_child(K.label(x[0], 22, K.MUTED)); h.add_child(K.label(x[1], 24, K.JADE))
		strip.add_child(h)
	_di = ""
	_tombol_setor(setor_)
	_fill(call("_daftar_" + bagian), {"kas": "", "masuk": "", "urus": "", "titip": "Tasmu kosong.", "ambil": "Gudang sekte masih kosong. Hasil sawah, tambang, dan bengkel masuk ke sini.", "laporan": "Belum ada uang masuk atau keluar."}[bagian], to_action)

func _daftar_kas() -> Array:
	return [{"id": "setor", "icon": "stone", "name": "Setor ke kas", "sub": "Dari uangmu ke sekte", "right": K.num(GS.stones)},
		{"id": "tarik", "icon": "stone", "name": "Tarik dari kas", "sub": "Dari sekte ke uangmu", "right": K.num(Sekte.kas.isi())}]

func _baris_barang(isi: Dictionary) -> Array:
	return D.ITEMS.keys().filter(func(id: String) -> bool: return id != "stone" and isi.get(id, 0) > 0).map(func(id: String) -> Dictionary:
		return {"id": id, "icon": id, "name": _nama(id), "sub": JENIS_BARANG.get(D.ITEMS[id].kind, "Barang"), "right": "×%s" % K.num(isi[id])})
func _daftar_titip() -> Array: return _baris_barang(GS.inv)
func _daftar_ambil() -> Array: return _baris_barang(Sekte.kas.isi_gudang())

func _daftar_masuk() -> Array:
	return [{"id": "", "icon": Art.tex("b_s_gudang"), "name": "Baru disetor", "sub": "%d macam bahan" % masuk.size(), "right": "×%s" % K.num(_jumlahkan(masuk))}] + _baris_barang(masuk)

func _daftar_urus() -> Array:
	return ["setor", "petugas", "beras"].map(func(id: String) -> Dictionary:
		return {"id": id, "icon": Art.tex(URUS[id][0]), "name": URUS[id][1], "sub": URUS[id][2], "right": "Nyala" if Sekte.kas.s.auto[id] else "Mati", "right_col": K.JADE if Sekte.kas.s.auto[id] else K.MUTED})

func _daftar_laporan() -> Array:
	var masuk := {}
	var keluar := {}
	for x: Dictionary in Sekte.kas.laporan():
		for k: String in x.masuk: masuk[k] = masuk.get(k, 0) + x.masuk[k]
		for k: String in x.keluar: keluar[k] = keluar.get(k, 0) + x.keluar[k]
	if masuk.is_empty() and keluar.is_empty(): return []
	var r := [{"id": "", "icon": "stone", "name": "Semua", "sub": "Selisih 24 hari", "right": _tanda(_jumlahkan(masuk) - _jumlahkan(keluar)), "right_col": K.JADE if _jumlahkan(masuk) >= _jumlahkan(keluar) else KELUAR}]
	for arah: Array in [[masuk, "masuk", K.JADE, "+"], [keluar, "keluar", KELUAR, "-"]]:
		var kunci_: Array = arah[0].keys()
		kunci_.sort_custom(func(a: String, b: String) -> bool: return arah[0][a] > arah[0][b])
		for k: String in kunci_: r.append({"id": arah[1] + ":" + k, "icon": "stone", "name": SEBAB.get(k, k), "sub": "Uang " + arah[1], "right": arah[3] + K.num(arah[0][k]), "right_col": arah[2]})
	return r

static func _tanda(v: int) -> String: return ("+" if v >= 0 else "-") + K.num(absi(v))

# ---------- rincian ----------
func _detail_gudang(id: String) -> void:
	if _di != bagian + id:
		_di = bagian + id
		n = 0
	call("_rinci_" + bagian, id)

func _banyak(maks: int, langkah: Array) -> void:
	n = clampi(maxi(n, 1), mini(1, maks), maxi(0, maks))
	_setel("n", "Jumlah", K.num(n), langkah, func(d: int) -> void: n = clampi(n + d, mini(1, maks), maxi(0, maks)))

func _rinci_kas(id: String) -> void:
	var setor := id == "setor"
	var maks: int = GS.stones if setor else Sekte.kas.isi()
	_title_block("stone", "Setor ke kas" if setor else "Tarik dari kas", "Tidak ada potongan", "Kas dipakai untuk gaji, membangun, dan perang." if setor else "Sisakan cukup untuk gaji. Murid yang tidak digaji lama-lama pergi.")
	if n == 0: n = mini(100, maks)
	_banyak(maks, [["-1000", -1000], ["-100", -100], ["+100", 100], ["+1000", 1000], ["Semua", 1 << 40]])
	var jadi: int = Sekte.kas.isi() + (n if setor else -n)
	_stat("Uangmu sesudahnya", K.num(GS.stones + (-n if setor else n)))
	_stat("Kas sesudahnya", K.num(jadi))
	var sehari := _pengeluaran()
	if sehari > 0: _stat("Cukup untuk pengeluaran", "%s hari" % K.num(jadi / sehari))
	if not setor and sehari > 0 and jadi < sehari * 3: detail.add_child(K.para("Kasnya jadi tipis. Kalau tidak ada pemasukan, gaji bisa telat.", 22, K.GOLD))
	_act("Setor %s" % K.num(n) if setor else "Tarik %s" % K.num(n), maks > 0, "Uangmu habis." if setor else "Kas sekte kosong.", func() -> void:
		if Sekte.kas.setor(n) if setor else Sekte.kas.tarik(n): Sfx.play("coin")
		_segar(true))

func _rinci_titip(id: String) -> void:
	_title_block(id, _nama(id), "Di tas %d, di gudang %d" % [GS.item_count(id), Sekte.kas.gudang(id)], D.ITEMS[id].desc)
	var ruang: int = Sekte.kas.ruang()
	var maks := mini(GS.item_count(id), ruang)
	_banyak(maks, [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Semua", 1 << 40]])
	_stat("Sisa ruang gudang", K.num(ruang))
	_act("Titip %d" % n, maks > 0, "Gudang sekte penuh. Bangun atau naikkan Storehouse.", func() -> void:
		if Sekte.kas.titip(id, n): Sfx.play("pickup")
		_segar(true))

func _rinci_masuk(id: String) -> void:
	if id != "":
		_title_block(id, _nama(id), "Baru disetor %d" % masuk[id], D.ITEMS[id].desc)
		_stat("Sekarang di gudang", K.num(Sekte.kas.gudang(id)))
		_stat("Masih di tas", K.num(GS.item_count(id)))
		return
	detail.add_child(K.label("Bahan sudah masuk gudang", 34, K.PAPER, "judul"))
	detail.add_child(K.para("Bahan di gudang dipakai membangun dan membuat pesanan bengkel. Kalau perlu lagi, ambil lewat Ambil barang.", 23, K.MUTED))
	var tinggal: Dictionary = Sekte.kas.bahan_di_tas()
	if tinggal: detail.add_child(K.para("Gudang penuh. Masih di tas: %s. Bangun atau naikkan Storehouse." % Sekte.kas.daftar_teks(tinggal), 23, KELUAR))
	var simpan := {}
	var perlu: Dictionary = Sekte.kas.disisakan()
	for x: String in perlu: if GS.item_count(x) > 0: simpan[x] = mini(perlu[x], GS.item_count(x))
	if simpan: detail.add_child(K.para("Sengaja ditinggal di tas (terkunci, untuk misi, atau pil terobosanmu): %s." % Sekte.kas.daftar_teks(simpan), 23, K.GOLD))

func _rinci_urus(id: String) -> void:
	var nyala: bool = Sekte.kas.s.auto[id]
	detail.add_child(K.label(URUS[id][1], 34, K.PAPER, "judul"))
	detail.add_child(K.para(URUS[id][3], 24))
	if id == "beras":
		var makan := int(Sekte.murid.biaya_harian().porsi)
		if makan > 0: _stat("Makanan di gudang", "%d hari" % (Sekte.kas.bekal() / makan))
		_setel("batas", "Belanja paling banyak sehari", K.num(Sekte.kas.s.auto.batas), [["-500", -500], ["-50", -50], ["+50", 50], ["+500", 500]], func(d: int) -> void: Sekte.kas.atur("batas", Sekte.kas.s.auto.batas + d))
		detail.add_child(K.para("Uang gaji dan perawatan besok selalu disisihkan dulu.", 21, K.MUTED))
		if Sekte.kas.s.auto.ket != "": detail.add_child(K.para("Terakhir: " + Sekte.kas.s.auto.ket, 22, K.GOLD))
	_act("Matikan" if nyala else "Nyalakan", true, "", func() -> void:
		Sekte.kas.atur(id, not nyala)
		_segar(true))

func _rinci_ambil(id: String) -> void:
	var maks: int = Sekte.kas.gudang(id)
	_title_block(id, _nama(id), "Di gudang %d, di tas %d" % [maks, GS.item_count(id)], D.ITEMS[id].desc)
	_banyak(maks, [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Semua", 1 << 40]])
	if Sekte.murid.PORSI.has(id): detail.add_child(K.para("Ini makanan murid. Kalau habis, kas dipakai membeli makan.", 22, K.GOLD))
	_act("Ambil %d" % n, maks > 0, "", func() -> void:
		Sekte.kas.ambil(id, n)
		_segar(true))

## Batang ke atas = masuk, ke bawah = keluar; sebab yang dipilih menyala, sisanya redup.
func _rinci_laporan(id: String) -> void:
	var arah := id.get_slice(":", 0)
	var sebab := id.get_slice(":", 1) if id != "" else ""
	var hari := {}
	for x: Dictionary in Sekte.kas.laporan(): hari[int(x.hari)] = x
	var kunci_ := []
	var puncak := 1
	for h in range(Sekte.hari - 23, Sekte.hari + 1):
		kunci_.append(h)
		if hari.has(h): puncak = maxi(puncak, maxi(_jumlahkan(hari[h].masuk), _jumlahkan(hari[h].keluar)))
	detail.add_child(K.label(SEBAB.get(sebab, "Masuk dan keluar") if id else "Masuk dan keluar", 34, K.PAPER, "judul"))
	var g := Control.new()
	g.size_flags_vertical = SIZE_EXPAND_FILL
	g.custom_minimum_size.y = 360
	g.mouse_filter = MOUSE_FILTER_PASS
	g.draw.connect(func() -> void:
		var kiri := 92.0
		var bawah := 34.0
		var tengah := (g.size.y - bawah) * 0.5
		var tinggi := tengah - 8.0
		var lebar := (g.size.x - kiri) / 24.0
		for v: float in [1.0, 0.5, -0.5, -1.0]:
			g.draw_line(Vector2(kiri, tengah - v * tinggi), Vector2(g.size.x, tengah - v * tinggi), Color(K.LINE, 0.3), 1.0)
			K.text_at(g, "isi", ("+" if v > 0 else "-") + K.num(absf(v) * puncak), Vector2(0, tengah - v * tinggi + (18 if v == 1.0 else 7)), 20, K.MUTED)
		for i in 24:
			var h: int = kunci_[i]
			if i % 6 == 5 or i == 0: K.text_mid(g, "isi", "Hari %d" % h if h > 0 else "", Vector2(clampf(kiri + (i + 0.5) * lebar, kiri + 34, g.size.x - 40), g.size.y - 14), 20, K.MUTED)
			if not hari.has(h): continue
			for a: Array in [["masuk", K.JADE, -1.0], ["keluar", KELUAR, 1.0]]:
				var total := float(_jumlahkan(hari[h][a[0]])) / puncak * tinggi
				var pilih := total if id == "" else float(hari[h][a[0]].get(sebab, 0)) / puncak * tinggi if arah == a[0] else 0.0
				for q: Array in [[total, Color(a[1], 0.22)], [pilih, a[1]]]:
					if q[0] <= 0.0: continue
					var t := maxf(2.0, q[0])
					g.draw_rect(Rect2(kiri + i * lebar + 2, tengah - t if a[2] < 0 else tengah, lebar - 4, t), q[1])
		g.draw_line(Vector2(kiri, tengah), Vector2(g.size.x, tengah), K.PAPER, 2.0))
	g.gui_input.connect(func(e: InputEvent) -> void:
		if not e is InputEventMouseMotion: return
		var i := floori((e.position.x - 92.0) / ((g.size.x - 92.0) / 24.0))
		var x: Dictionary = hari.get(kunci_[clampi(i, 0, 23)], {})
		g.tooltip_text = "" if x.is_empty() else "Hari %d: masuk %s, keluar %s" % [x.hari, K.num(_jumlahkan(x.masuk)), K.num(_jumlahkan(x.keluar))])
	detail.add_child(g)
	var kini: Dictionary = hari.get(Sekte.hari - 1, {"masuk": {}, "keluar": {}})
	if id == "":
		var m := 0
		var k := 0
		for x: Dictionary in hari.values(): m += _jumlahkan(x.masuk); k += _jumlahkan(x.keluar)
		_stat("Masuk", "+" + K.num(m))
		_stat("Keluar", "-" + K.num(k))
		_stat("Kemarin", _tanda(_jumlahkan(kini.masuk) - _jumlahkan(kini.keluar)))
	else:
		var t: int = hari.values().reduce(func(a: int, x: Dictionary) -> int: return a + int(x[arah].get(sebab, 0)), 0)
		_stat("Jumlah 24 hari", K.num(t))
		_stat("Rata-rata sehari", K.num(float(t) / maxi(1, mini(24, Sekte.hari - hari.keys().min() + 1))))
		_stat("Kemarin", K.num(kini[arah].get(sebab, 0)))
