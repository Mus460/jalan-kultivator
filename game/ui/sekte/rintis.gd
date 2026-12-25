extends "res://ui/sekte/pasar.gd"
## Morning Dew sebelum dan sesudah benua terbuka: bangunan pulau, dua murid, karavan pulau, sahabat pulau. Aturannya di Sekte.rintis. arg = nama tab atau id bangunan.
const TAB := [["bangun", "Bangunan"], ["murid", "Murid"], ["buru", "Perburuan"], ["karavan", "Karavan"], ["sekutu", "Sekutu"]]

func _rintis() -> void:
	var R: RefCounted = Sekte.rintis
	_frame(Vector2(1600, 940), "Morning Dew Sect", "露")
	strip = K.hbox(34)
	body.add_child(strip)
	var ada := TAB.filter(func(t: Array) -> bool: return R.terbuka(t[0]))
	bagian = "bangun"
	if arg is String:
		if R.BANGUNAN.has(arg): sel = R.BANGUNAN.keys().find(arg)
		elif ada.any(func(t: Array) -> bool: return t[0] == arg): bagian = arg
	var tabs := K.hbox(10)
	var g := ButtonGroup.new()
	for t: Array in ada: tabs.add_child(_tab(t[1], g, t[0] == bagian, func() -> void: bagian = t[0]; sel = 0; _di = ""; _segar()))
	tabs.add_child(K.gap())
	if R.terbuka("menyamar"):
		GS.bendera["kenalan_rintis_menyamar"] = true
		var b := K.button("", func() -> void:
			var c: Dictionary = R.samar_pulau(not R.menyamar())
			if not c.ok: Bus.toast.emit(c.why)
			_segar()
			K.focus(tabs.get_node("topeng")))
		b.name = "topeng"
		tabs.add_child(b)
	var tolak: String = ui.hud.tolak_tidur()
	var tidur := K.button("Tidur sampai pagi", func() -> void:
		if tolak != "": Bus.toast.emit(tolak); return
		ui.close()
		ui.tidur())
	tidur.name = "tidur"
	tabs.add_child(tidur)
	body.add_child(tabs)
	_split()
	_segar()

func _tempat_kini() -> Variant: return bagian

func _segar(to_action := false) -> void:
	var R: RefCounted = Sekte.rintis
	GS.bendera["kenalan_rintis_" + bagian] = true
	for c in strip.get_children(): strip.remove_child(c); c.queue_free()
	for x: Array in [["Pertahanan", str(R.kekuatan())], ["Nadi yang sembuh", "%d dari 6" % R.nadi()]] + ([["Penampilan", "Bertopeng" if R.menyamar() else "Apa adanya"]] if R.terbuka("menyamar") else []):
		var h := K.hbox(10)
		h.add_child(K.label(x[0], 22, K.MUTED)); h.add_child(K.label(x[1], 24, K.JADE))
		strip.add_child(h)
	var topeng := body.find_child("topeng", true, false) as Button
	if topeng:
		topeng.text = "Lepas topeng" if R.menyamar() else "Pasang topeng"
		topeng.disabled = not R.menyamar() and not R.boleh_samar().ok
		topeng.focus_mode = FOCUS_NONE if topeng.disabled else FOCUS_ALL
	_fill(call("_baris_" + bagian), "", to_action)

func _detail_rintis(id: String) -> void:
	if _di != bagian + id:
		_di = bagian + id
		_isi = {"n": 10, "pilih": 0}
	call("_urus_" + bagian, id)
	var baris := list.get_child(sel) as Button
	var t := _tombol_rincian()
	baris.focus_neighbor_right = baris.get_path_to(t[0]) if t else NodePath()      # panah kanan masuk ke rincian, bukan ke tombol Tidur

## Jalankan aksi: gagal = alasannya, berhasil = bunyi. Mengembalikan hasilnya.
func _jalan(c: Dictionary, bunyi := "pickup") -> Dictionary:
	Sfx.play(bunyi if c.ok else "denied")
	if not c.ok: Bus.toast.emit(c.why)
	_segar(true)
	return c

func _judul(gambar: Texture2D, px: Vector2, nama_: String, sub: String) -> void:
	var h := K.hbox(22)
	h.add_child(K.pic(gambar, px))
	var v := K.vbox(4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(nama_, 36, K.PAPER, "judul"))
	v.add_child(K.label(sub, 23, K.JADE))
	h.add_child(v)
	detail.add_child(h)

# ---------- bangunan ----------
func _gambar(id: String) -> Texture2D: return Art.tex("rintis_%s_%d" % [id, Sekte.rintis.lv(id)])
func _baris_bangun() -> Array:
	var R: RefCounted = Sekte.rintis
	return R.BANGUNAN.keys().map(func(id: String) -> Dictionary:
		var c: Dictionary = R.boleh_bangun(id)
		return {"id": id, "icon": _gambar(id), "name": R.nama(id), "sub": "Sudah sempurna" if R.lv(id) >= R.LV_MAKS else "Bahan lengkap" if c.ok else c.why, "right": "Rusak" if R.lv(id) == 0 else "Tingkat %d" % R.lv(id), "right_col": MERAH if R.lv(id) == 0 else K.GOLD})

func _urus_bangun(id: String) -> void:
	var R: RefCounted = Sekte.rintis
	var lv: int = R.lv(id)
	_judul(_gambar(id), Vector2(192, 192), R.nama(id), "Rusak, belum dipakai" if lv == 0 else "Tingkat %d dari %d" % [lv, R.LV_MAKS])
	detail.add_child(K.para(R.manfaat(id, lv), 25))
	if lv >= R.LV_MAKS: return
	detail.add_child(K.label("Sesudah diperbaiki" if lv == 0 else "Di tingkat %d" % (lv + 1), 22, K.GOLD))
	detail.add_child(K.para(R.manfaat(id, lv + 1), 25, K.JADE))
	var c: Dictionary = R.ongkos(id)
	for b: String in c: _need_line(b, _nama(b), GS.item_count(b), c[b])
	var boleh: Dictionary = R.boleh_bangun(id)
	_act("Perbaiki" if lv == 0 else "Naikkan ke tingkat %d" % (lv + 1), boleh.ok, boleh.why + ".", func() -> void: _jalan(R.bangun(id), "quest_done"))

# ---------- murid ----------
func _baris_murid() -> Array:
	return Sekte.rintis.murid().map(func(m: Dictionary) -> Dictionary:
		var pulang: bool = m.tugas != "" and m.sisa == 0
		return {"id": m.id, "icon": K.wajah(m.id), "name": m.nama, "sub": "Menunggu tugas" if m.tugas == "" else Sekte.rintis.nama_tugas(m.tugas), "right": "Sudah pulang" if pulang else D.Ranah.nama_tahap(m.tahap).trim_prefix("Qi Condensation ") if m.tugas == "" else "%d hari" % m.sisa, "right_col": K.JADE if pulang else K.GOLD})

func _isi_hasil(h: Dictionary) -> String: return ", ".join(h.keys().map(func(b: String) -> String: return "%d %s" % [h[b], _nama(b)]))

func _urus_murid(id: String) -> void:
	var R: RefCounted = Sekte.rintis
	var m: Dictionary = R.murid().filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	_judul(K.wajah(id), Vector2(100, 100), m.nama, "%s. Kedekatan %d dari 100" % [D.Ranah.nama_tahap(m.tahap), m.akrab])
	_batang("Kultivasi", m.maju, "Setara gurunya" if m.tahap >= Sekte.murid.batas_tahap() else "%d%%" % int(m.maju * 100), K.QI)
	if m.tugas != "":
		_stat("Tugas", R.nama_tugas(m.tugas))
		if m.tugas in ["pulih", "latih"]:
			_stat("Selesai", K.hari(m.sisa))
			return
		_stat("Hasil", _isi_hasil(R.hasil(m.tugas)))
		_act("Terima hasil", R.boleh_ambil(id).ok, "Pulang %s." % K.hari(m.sisa), func() -> void: _jalan(R.ambil(id)))
		return
	detail.add_child(K.label("Beri tugas", 22, K.GOLD))
	var dua := GridContainer.new()      # dua kolom: empat tugas ke bawah tidak muat di tablet
	dua.columns = 2
	dua.add_theme_constant_override("h_separation", 16)
	dua.add_theme_constant_override("v_separation", 10)
	detail.add_child(dua)
	for t: String in R.TUGAS:
		var v := K.vbox(6)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(K.button("%s, %d hari" % R.TUGAS[t].slice(0, 2), func() -> void: _jalan(R.suruh(id, t), "page")))
		v.add_child(K.para("Membawa pulang %s." % _isi_hasil(R.hasil(t)) if R.hasil(t) else "Naik tahap jauh lebih cepat.", 21, K.MUTED))
		dua.add_child(v)

# ---------- perburuan ----------
func _baris_buru() -> Array:
	return Sekte.rintis.buruan().map(func(b: Dictionary) -> Dictionary:
		return {"id": b.id, "icon": "core", "name": b.nama, "sub": _tempat(b.peta), "right": "Sedang dilawan" if b.oleh != "" else "%d hari lagi" % b.sisa if b.sisa > 0 else "Ada", "right_col": K.GOLD if b.oleh != "" or b.sisa > 0 else K.JADE})

func _urus_buru(id: String) -> void:
	var R: RefCounted = Sekte.rintis
	var b: Dictionary = R.buruan().filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	detail.add_child(K.label(b.nama, 36, K.PAPER, "judul"))
	detail.add_child(K.para(b.ket, 24))
	_stat("Seimbang untuk", D.Ranah.nama_tahap(b.tahap))
	_stat("Lama", "%d hari" % R.LAMA_BOS)
	detail.add_child(K.para("Hadiah: %s." % _isi_hasil(b.hasil), 23, K.GOLD))
	detail.add_child(K.para("Kalau kalah, muridmu pulang terluka dan butuh %d hari untuk sembuh." % R.PULIH_BOS, 22, K.MUTED))
	var c: Dictionary = R.boleh_buru(id)
	if not c.ok:
		detail.add_child(K.para(c.why + ".", 24, K.GOLD))
		return
	detail.add_child(K.label("Siapa yang berangkat?", 22, K.GOLD))
	for m: Dictionary in R.murid():
		var boleh: Dictionary = R.boleh_suruh(m.id, "bos:" + id)
		var t := K.button("%s, peluang menang %d%%" % [m.nama, roundi(R.peluang(m.id, id) * 100)], func() -> void: _jalan(R.suruh(m.id, "bos:" + id), "page"))
		t.disabled = not boleh.ok
		if t.disabled: t.focus_mode = FOCUS_NONE
		detail.add_child(t)
		detail.add_child(K.para(D.Ranah.nama_tahap(m.tahap) + "." if boleh.ok else boleh.why + ".", 21, K.MUTED))

# ---------- karavan ----------
func _baris_karavan() -> Array:
	var jalan: Array = Sekte.rintis.karavan()
	return Sekte.rintis.rute().map(func(r: Dictionary) -> Dictionary:
		var k: Array = jalan.filter(func(x: Dictionary) -> bool: return x.rute == r.id)
		return {"id": r.id, "icon": "stone", "name": r.nama, "sub": "%d hari jalan, ongkos %d" % [r.hari, r.ongkos], "right": "Tiba %d hari" % k[0].sisa if k else ""})

func _urus_karavan(id: String) -> void:
	var R: RefCounted = Sekte.rintis
	var r: Dictionary = R.rute().filter(func(x: Dictionary) -> bool: return x.id == id)[0]
	detail.add_child(K.label(r.nama, 36, K.PAPER, "judul"))
	for k: Dictionary in R.karavan(): detail.add_child(K.para("Di jalan: %d %s ke %s, tiba %s." % [k.n, _nama(k.barang), _tempat(k.rute), K.hari(k.sisa)], 22, K.QI))
	var bisa: Array = r.barang.filter(func(b: String) -> bool: return GS.item_count(b) > 0 and not GS.kunci.has(b))
	if bisa.is_empty():
		detail.add_child(K.para("Tidak ada barang di tasmu yang dibeli di sana. Mereka mencari %s." % ", ".join(r.barang.slice(0, 4).map(_nama)), 24, K.MUTED))
		return
	_isi.pilih = posmod(_isi.pilih, bisa.size())
	var b: String = bisa[_isi.pilih]
	var maks: int = mini(R.MUATAN, GS.item_count(b))
	_isi.n = clampi(_isi.n, 1, maks)
	_title_block(b, _nama(b), "Punya %d" % GS.item_count(b), D.ITEMS[b].desc)
	_setel(detail, "barang", "Barang", "%d/%d" % [_isi.pilih + 1, bisa.size()], [["<", -1], [">", 1]], func(d: int) -> void: _isi.pilih += d)
	_setel(detail, "n", "Jumlah", str(_isi.n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Maks", R.MUATAN]], func(d: int) -> void: _isi.n = clampi(_isi.n + d, 1, maks))
	var untung: int = R.taksir(id, b, _isi.n)
	_stat("Perkiraan bersih", K.num(untung), K.GOLD if untung > 0 else MERAH)
	var c: Dictionary = R.boleh_kirim(id, b, _isi.n)
	_act("Kirim %d" % _isi.n, c.ok, c.why + ".", func() -> void: _jalan(R.kirim(id, b, _isi.n), "page"))

# ---------- sekutu ----------
func _baris_sekutu() -> Array:
	return Sekte.rintis.SUKA.keys().map(func(id: String) -> Dictionary: return {"id": id, "icon": "token", "name": _tempat(id), "sub": "Sahabat Morning Dew" if Sekte.rintis.sekutu(id) else "Belum terlalu dekat", "right": str(Sekte.rintis.hubungan(id)), "right_col": K.JADE if Sekte.rintis.sekutu(id) else K.GOLD})

func _urus_sekutu(id: String) -> void:
	var R: RefCounted = Sekte.rintis
	detail.add_child(K.label(_tempat(id), 36, K.PAPER, "judul"))
	_batang("Hubungan", R.hubungan(id) / 100.0, "%d dari 100" % R.hubungan(id), K.JADE)
	detail.add_child(K.para("Mereka sahabat Morning Dew, dan akan datang kalau pulau ini diserang." if R.sekutu(id) else "Mulai %d mereka jadi sahabat dan ikut menahan serangan ke Morning Dew." % R.SAHABAT, 24, K.JADE if R.sekutu(id) else K.PAPER))
	detail.add_child(K.para("Hubungan naik dari menolong warganya, berjualan dengan jujur di sana, dan hadiah.", 22, K.MUTED))
	var bisa: Array = Sekte.pasar.barang("lentera").filter(func(b: String) -> bool: return GS.item_count(b) > 0 and not GS.kunci.has(b))
	if bisa.is_empty():
		detail.add_child(K.para("Tasmu tidak berisi apa pun yang pantas dihadiahkan.", 24, K.MUTED))
		return
	_isi.pilih = posmod(_isi.pilih, bisa.size())
	var b: String = bisa[_isi.pilih]
	_title_block(b, _nama(b), "Punya %d" % GS.item_count(b), D.ITEMS[b].desc)
	_setel(detail, "barang", "Hadiah", "%d/%d" % [_isi.pilih + 1, bisa.size()], [["<", -1], [">", 1]], func(d: int) -> void: _isi.pilih += d)
	var c: Dictionary = R.boleh_hadiah(id, b)
	_act("Kirim sebagai hadiah", c.ok, c.why + ".", func() -> void:
		var h := _jalan(R.hadiah(id, b))
		if h.ok: Bus.toast.emit("%s. Hubungan naik %d" % ["Itu kesukaan mereka" if h.naik > 8 else "Hadiahnya diterima dengan senang", h.naik]))
