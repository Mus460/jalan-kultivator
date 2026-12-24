extends "res://ui/sekte/pasar.gd"
## Perang sekte: menyusun serangan, ancaman yang datang, prajurit, dan 10 laporan terakhir. arg = daerah yang mau diserang, atau nama bagian. Aturannya di Sekte.perang.
## Pemilih murid dan ubin di berkas ini juga dipakai layar benua dan faksi.
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const BARIS := 6               # murid per halaman
const JINGGA := Color("ffb25c")
const HUB := {"netral": ["Netral", K.MUTED], "perang": ["Perang", MERAH], "gencatan": ["Gencatan senjata", JINGGA], "dagang": ["Mitra dagang", K.QI],
	"sekutu": ["Sekutu", K.JADE], "bawahan": ["Bawahan", K.JADE], "lebur": ["Menyatu denganmu", K.GOLD], "runtuh": ["Sudah runtuh", K.LINE]}
var regu: Array = []           # nomor murid yang dipilih
var hal := 0
var bawah: VBoxContainer       # pemilih murid, di bawah daftar kiri
var tab_ := {}

func _perang() -> void:
	_frame(Vector2(1680, 1044), "Perang", "戰")
	strip = K.hbox(34)
	body.add_child(strip)
	var ada: int = Sekte.perang.jalan().size()
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	bagian = arg if arg in ["ancaman", "prajurit", "laporan"] else "ancaman" if ada > 0 and arg == null else "serang"
	for p: Array in [["serang", "Serang"], ["ancaman", "Sedang berjalan (%d)" % ada], ["prajurit", "Prajurit"], ["laporan", "Laporan"]]:
		tab_[p[0]] = _tab(p[1], grp, p[0] == bagian, func() -> void: _ke(p[0]))
		tabs.add_child(tab_[p[0]])
	tab_.ancaman.custom_minimum_size.x = 270
	body.add_child(tabs)
	_split()
	detail.add_theme_constant_override("separation", 10)
	var induk := scroll.get_parent()
	induk.remove_child(scroll)
	var kiri := K.vbox(12)
	induk.add_child(kiri)
	induk.move_child(kiri, 0)
	kiri.add_child(scroll)
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	bawah = K.vbox(6)
	kiri.add_child(bawah)
	_segar()
	if bagian == "serang" and arg is String:
		for i in rows.size(): if rows[i].id == arg: _select(i); K.focus(list.get_child(i))

func _tempat_kini() -> Variant: return bagian if bagian != "serang" else rows[sel].id if sel < rows.size() else "serang"

func _ke(b: String) -> void:
	bagian = b
	sel = 0
	_di = ""
	tab_[b].button_pressed = true
	_segar()

func _pita(isi: Array) -> void:
	for c in strip.get_children(): strip.remove_child(c); c.queue_free()
	for x: Array in isi:
		var h := K.hbox(10)
		h.add_child(K.label(x[0], 22, K.MUTED)); h.add_child(K.label(x[1], 24, x[2] if x.size() > 2 else K.JADE))
		strip.add_child(h)

func _segar(to_action := false) -> void:
	var P: RefCounted = Sekte.perang
	_pita([["Kas sekte", K.num(Sekte.kas.isi())], ["Prajurit di rumah", "%d dari %d" % [P.prajurit(), P.kapasitas()]], ["Kekuatan sekte", K.num(P.daya_total())],
		["Daerah luar", "%d dari %d" % [Sekte.wilayah.luar(), Sekte.wilayah.batas()], MERAH if Sekte.wilayah.luar() > Sekte.wilayah.batas() else K.JADE]])
	bawah.visible = false
	tab_.ancaman.text = "Sedang berjalan (%d)" % P.jalan().size()
	_fill(call("_baris_" + bagian), "Sektemu belum berdiri. Dirikan dulu di Cloudrest Peak." if not Sekte.berdiri else
		{"serang": "Tidak ada daerah orang lain di sebelah daerahmu.", "ancaman": "Tidak ada pasukan yang sedang bergerak. Kalau ada yang menuju daerahmu, kabarnya muncul di sini 1 sampai 3 hari sebelumnya. Watch Tower membuat kabar itu datang lebih awal.", "laporan": "Sektemu belum pernah berperang. Semoga lama begitu.", "prajurit": ""}[bagian], to_action)

func _petak(w: String) -> Texture2D:
	var a := AtlasTexture.new()
	a.atlas = Art.tex("benua_dunia", Vector2i(864, 672))
	a.region = Rect2(Wil.sel(w) * 96, Vector2(96, 96)).grow(-10)
	return a

func _tuan(w: String) -> String:
	var p: String = Sekte.wilayah.pemilik(w)
	return "Tak bertuan" if p == "" else Sekte.nama if p == "kita" else Sekte.faksi.F[p].nama

func _peluang_warna(p: float) -> Color: return K.JADE if p >= 0.6 else K.GOLD if p >= 0.35 else MERAH

func _baris_serang() -> Array:
	var r := []
	if not Sekte.berdiri: return r
	for w: String in Wil.W:
		var p: String = Sekte.wilayah.pemilik(w)
		if p == "kita" or w == Wil.RUMAH or not Sekte.wilayah.bertetangga_kita(w): continue
		var bisa: bool = p == "" or Sekte.faksi.status(p) == "perang"
		r.append({"id": w, "icon": _petak(w), "name": Wil.nama(w), "sub": _tuan(w) + ("" if p == "" else ", " + HUB[Sekte.faksi.status(p)][0].to_lower()), "right": "Kuat " + K.num(Sekte.wilayah.daya_tahan(w)), "dim": not bisa, "d": Sekte.wilayah.daya_tahan(w) + (0.0 if bisa else 1e9)})
	r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.d < b.d)
	return r

func _baris_ancaman() -> Array:
	return Sekte.perang.jalan().map(func(p: Dictionary) -> Dictionary:
		return {"id": p.no, "icon": _petak(p.wilayah), "name": Wil.nama(p.wilayah), "sub": "Pasukanmu menyerang" if p.menyerang else "Diserang " + Sekte.perang.nama_faksi(p.faksi),
			"right": "Bertempur" if p.tempur > 0 else "%d hari" % maxi(0, p.tiba - Sekte.hari), "right_col": K.JADE if p.menyerang else MERAH})

func _baris_prajurit() -> Array:
	if not Sekte.berdiri: return []
	var r := [{"id": "rekrut", "icon": "panji", "name": "Rekrut prajurit", "sub": "Menunggu di rumah sekte", "right": str(Sekte.perang.prajurit())}]
	for w: String in Sekte.wilayah.milik("kita"):
		if w == Wil.RUMAH: continue
		var g: Dictionary = Sekte.wilayah.info(w).garnisun
		r.append({"id": w, "icon": _petak(w), "name": Wil.nama(w), "sub": "%d murid berjaga" % g.murid.size() if g.murid else "Tanpa murid penjaga", "right": str(g.prajurit)})
	return r

func _baris_laporan() -> Array:
	var r: Array = Sekte.perang.laporan().map(func(h: Dictionary) -> Dictionary:
		return {"id": h.no, "icon": _petak(h.wilayah), "name": Wil.nama(h.wilayah), "sub": "%s, hari ke-%d" % ["Kita menyerang" if h.menyerang else "Kita bertahan", h.hari], "right": "Menang" if h.menang else "Kalah", "right_col": K.JADE if h.menang else MERAH})
	r.reverse()
	return r

# ---------- potongan bersama ----------
## Tombol dua atau tiga baris. baris = [[teks, warna]].
func _ubin(wadah: Container, kunci: String, judul: String, baris: Array, nyala: bool, cb: Callable, tinggi := 62.0) -> Button:
	var b := K.button("", cb)
	b.name = kunci
	b.custom_minimum_size.y = tinggi
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.add_theme_stylebox_override("normal", K.box(Color("1c4a45") if nyala else K.INK3, K.JADE if nyala else K.LINE, 3 if nyala else 2))
	b.add_theme_stylebox_override("hover", K.box(Color("1c4a45") if nyala else K.INK3, K.JADE, 3))
	var v := K.vbox(-3)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.offset_left = 14; v.offset_right = -12
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(judul, 22))
	for x: Array in baris: v.add_child(K.label(x[0], 20, x[1]))
	b.add_child(v)
	wadah.add_child(b)
	return b

func _kisi(wadah: Container, kolom: int, jarak := 8) -> GridContainer:
	var g := GridContainer.new()
	g.columns = kolom
	g.add_theme_constant_override("h_separation", jarak)
	g.add_theme_constant_override("v_separation", jarak)
	wadah.add_child(g)
	return g

func _kerja(m: Dictionary) -> String:
	match Sekte.murid.jenis_tugas(m.tugas):
		"": return "menganggur"
		"ikut": return "ikut denganmu"
		"garnisun": return "sudah menjaga"
		"b":
			var b: Dictionary = Sekte.bangunan.satu(int(m.tugas.get_slice(":", 1)))
			return "di " + Sekte.bangunan.nama(b) if not b.is_empty() else "bekerja"
	return "sedang pergi"

## Murid menurut syarat, terkuat dulu: [{m, d}].
func _siap(syarat: Callable) -> Array:
	var out: Array = Sekte.murid.semua().filter(syarat).map(func(m: Dictionary) -> Dictionary: return {"m": m, "d": Sekte.murid.daya(m.no)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.d > b.d if a.d != b.d else a.m.no < b.m.no)
	return out

## Mengubah `regu`: tambah yang terkuat, kurangi yang terlemah, atau pilih satu per satu.
func _pilih_murid(wadah: Container, orang: Array, baris := BARIS, kolom := 1) -> void:
	var semua := orang.map(func(o: Dictionary) -> int: return o.m.no)
	regu = semua.filter(func(no: int) -> bool: return no in regu)
	if orang.is_empty():
		wadah.add_child(K.para("Tidak ada murid yang siap bertarung. Yang boleh ikut hanya murid 18 tahun ke atas yang sehat dan tidak sedang pergi.", 21, K.MUTED))
		return
	_setel(wadah, "regu", "Murid, %d siap" % orang.size(), str(regu.size()), [["Kosong", -(1 << 30)], ["-1", -1], ["+1", 1], ["+10", 10]], func(d: int) -> void:
		if d < 0: regu = regu.slice(0, maxi(0, regu.size() + d))
		else: regu.append_array(semua.filter(func(no: int) -> bool: return not no in regu).slice(0, d)))
	var tiap := baris * kolom
	var banyak := ceili(float(orang.size()) / tiap)
	hal = clampi(hal, 0, banyak - 1)
	var g := _kisi(wadah, kolom, 6)
	for o: Dictionary in orang.slice(hal * tiap, (hal + 1) * tiap):
		var no: int = o.m.no
		_ubin(g, "m_%d" % no, ("Ikut: " if no in regu else "") + o.m.nama, [["%s, kuat %s, %s" % [Ranah.nama_tahap(o.m.tahap), K.num(o.d), _kerja(o.m)], K.MUTED]], no in regu, func() -> void:
			if no in regu: regu.erase(no)
			else: regu.append(no)
			_ulang("m_%d" % no), 58)
	if banyak > 1: _setel(wadah, "hal", "Halaman", "%d/%d" % [hal + 1, banyak], [["<", -1], [">", 1]], func(d: int) -> void: hal = posmod(hal + d, banyak))

func _judul_daerah(w: String, sub: String) -> void:
	var h := K.hbox(18)
	h.add_child(K.pic(_petak(w), Vector2(84, 84)))
	var v := K.vbox(-2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(Wil.nama(w), 34, K.PAPER, "judul"))
	v.add_child(K.label(sub, 22, K.JADE))
	h.add_child(v)
	detail.add_child(h)

func _isi_lawan(l: Dictionary) -> String:
	if l.jago.is_empty(): return "%d prajurit." % l.prajurit
	var kuat: Dictionary = l.jago.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return b if b.tahap > a.tahap else a)
	return "%s%d jagoan. Yang terkuat %s, %s." % ["%d prajurit dan " % l.prajurit if l.prajurit > 0 else "", l.jago.size(), kuat.nama, Ranah.nama_tahap(kuat.tahap)]

## Batang yang warnanya dipilih pemanggil; tanda = garis batas (0 = tidak ada).
func _batang_warna(nama_: String, v: float, teks: String, warna: Color, tanda := 0.0) -> void:
	_stat(nama_, teks)
	var c := Control.new()
	c.custom_minimum_size.y = 12
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), K.INK3)
		c.draw_rect(Rect2(0, 0, c.size.x * clampf(v, 0.0, 1.0), c.size.y), warna)
		if tanda > 0.0: c.draw_rect(Rect2(c.size.x * tanda, 0, 3, c.size.y), K.PAPER))
	detail.add_child(c)

func _jalan(teks: String, cb: Callable) -> void: detail.add_child(K.button(teks, cb))

# ---------- rincian ----------
func _detail_perang(id: Variant) -> void:
	for c in bawah.get_children(): bawah.remove_child(c); c.queue_free()
	if _di != bagian + str(id):
		_di = bagian + str(id)
		n = 10 if bagian == "prajurit" else n if bagian == "serang" else 0
	call("_rinci_" + bagian, id)

func _rinci_serang(w: String) -> void:
	var P: RefCounted = Sekte.perang
	var p: String = Sekte.wilayah.pemilik(w)
	_judul_daerah(w, "Tingkat %d, %s" % [Wil.tingkat(w), _tuan(w)])
	detail.add_child(K.para("Dijaga " + _isi_lawan(Sekte.faksi.jaga(w)), 22, K.MUTED))
	if p != "" and Sekte.faksi.status(p) != "perang":
		detail.add_child(K.para("%s belum jadi musuhmu. Kamu baru boleh menyerang sesudah menyatakan perang." % _tuan(w), 25))
		_act("Bicara dengan " + _tuan(w), true, "", func() -> void: ui.open("faksi", p, "perang"))
		return
	bawah.visible = true
	_pilih_murid(bawah, _siap(func(m: Dictionary) -> bool: return Sekte.murid.boleh_tempur(m) and not m.tugas.begins_with("garnisun:")))
	n = clampi(n, 0, P.prajurit())
	_setel(detail, "n", "Prajurit yang berangkat", str(n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Maks", 1 << 30]], func(d: int) -> void: n = clampi(n + d, 0, P.prajurit()))
	var kita: float = n * P.daya_satu() + P._daya_murid(regu) + (Ranah.daya(GS.stage) * P.PEMAIN if P._pemain_di(w) else 0.0)
	var tahan: float = Sekte.wilayah.daya_tahan(w)
	var panji: bool = Sekte.kas.gudang("panji") > 0
	var r: float = P.taksir(w, n, regu)
	_stat("Kekuatan kita lawan penjaga", "%s lawan %s" % [K.num(kita * (1.1 if panji else 1.0)), K.num(tahan)])
	_batang("Peluang menang", r, _persen(r))
	if not P._pemain_di(w): _stat("Kalau kamu ikut bertempur di sana", _persen(P.peluang((kita + Ranah.daya(GS.stage) * P.PEMAIN) * (1.1 if panji else 1.0), tahan)))
	if n > 0: _stat("Prajurit gugur", "%d kalau menang, %d kalau kalah" % [P.korban(n, true, r), P.korban(n, false, r)])
	_stat("Daerah luar sesudah menang", "%d dari %d" % [Sekte.wilayah.luar() + 1, Sekte.wilayah.batas()])
	if panji: detail.add_child(K.para("Satu %s dari gudang ikut dibawa, kekuatan naik 10%%." % D.ITEMS.panji.name, 21, K.GOLD))
	_need_line("stone", "Bekal", Sekte.kas.isi(), P.bekal(n, regu.size()))
	var why: String = P.boleh_serang(w, n, regu).why
	detail.add_child(K.para(("Murid yang ikut bisa terluka atau gugur. " if regu else "") + ("Kamu sudah di sana, jadi pertempuran langsung mulai." if P._pemain_di(w) else "Pasukan sampai besok. Kalau mau ikut, tunggu di sana sampai hari berganti."), 21, K.MUTED))
	_act("Berangkatkan pasukan", why == "", why, func() -> void:
		var h: Dictionary = P.serang(w, n, regu)
		if not h.ok: Bus.toast.emit(h.why); Sfx.play("denied"); return
		regu = []
		_ke("ancaman"))

func _rinci_ancaman(no: int) -> void:
	var P: RefCounted = Sekte.perang
	var p: Dictionary = P.jalan().filter(func(x: Dictionary) -> bool: return x.no == no)[0]
	var w: String = p.wilayah
	var d: Array = P._daya_dua(p)      # p salinan, jadi menyusun ulang di sini tidak mengubah perangnya
	_judul_daerah(w, "Pasukanmu datang merebut" if p.menyerang else "%s datang menyerang" % P.nama_faksi(p.faksi))
	_stat("Keadaan", "Sedang bertempur" if p.tempur > 0 else "Sampai hari ini" if p.tiba <= Sekte.hari else "Sampai %d hari lagi" % (p.tiba - Sekte.hari))
	detail.add_child(K.para("Lawan: " + _isi_lawan(p.lawan), 23))
	detail.add_child(K.para("Kita: %d prajurit dan %d murid." % [p.kita.prajurit, p.kita.murid.size()], 23))
	_stat("Kekuatan kita lawan mereka", "%s lawan %s" % [K.num(d[0]), K.num(d[1])])
	var r: float = P.ramalan(no)
	_batang("Peluang menang", r, _persen(r))
	if not P._pemain_di(w): _batang("Kalau kamu ikut bertempur di sana", P.peluang(d[0] + Ranah.daya(GS.stage) * P.PEMAIN, d[1]), _persen(P.peluang(d[0] + Ranah.daya(GS.stage) * P.PEMAIN, d[1])))
	else: detail.add_child(K.para("Kamu ada di sini, jadi kamu ikut bertempur.", 23, K.GOLD))
	if p.tempur == 0 and not P._pemain_di(w): detail.add_child(K.para("Untuk ikut, tunggu di sana sampai hari berganti. Kalau tidak, pasukanmu bertempur tanpa kamu.", 21, K.MUTED))
	if p.menyerang:
		detail.add_child(K.para("Kalau menang, daerah ini jadi milikmu. Kalau kalah, yang selamat pulang ke rumah.", 23, K.MUTED))
		return
	detail.add_child(K.para("Kalau kalah, seperempat kas di luar Treasury dijarah dan beberapa bangunan rusak. Rumahmu tetap milikmu." if w == Wil.RUMAH else "Kalau kalah, daerah ini lepas dari tanganmu.", 23, MERAH))
	if p.tempur > 0: return
	if w == Wil.RUMAH: _act("Tambah prajurit", true, "", func() -> void: _ke("prajurit"))
	else: _act("Tambah penjaga di sana", true, "", func() -> void: ui.open("benua", w + ":jaga", "perang"))

func _rinci_prajurit(id: String) -> void:
	var P: RefCounted = Sekte.perang
	if id != "rekrut":
		var g: Dictionary = Sekte.wilayah.info(id).garnisun
		_judul_daerah(id, "Dijaga %d prajurit dan %d murid" % [g.prajurit, g.murid.size()])
		_stat("Kekuatan bertahan", K.num(Sekte.wilayah.daya_tahan(id)))
		_act("Atur penjaga", true, "", func() -> void: ui.open("benua", id + ":jaga", "perang"))
		return
	_title_block("panji", "Rekrut prajurit", "Di rumah %d, tempat untuk %d" % [P.prajurit(), P.kapasitas()], "Prajurit menjaga rumah, ditempatkan di daerah, atau berangkat menyerang. Guard Barracks menambah tempat dan membuat mereka lebih kuat.")
	var luar: int = P._di_luar()
	_stat("Bertugas di luar", str(luar))
	_stat("Kekuatan tiap prajurit", K.num(P.daya_satu()))
	_stat("Upah semua prajurit sehari", "%s spirit stone" % K.num((P.prajurit() + luar) * P.UPAH))
	detail.add_child(K.para("Kalau kas tidak cukup untuk upah dua hari, sepersepuluh prajurit pergi tiap hari, juga yang berjaga di daerah.", 21, K.MUTED))
	var muat: int = P.kapasitas() - P.prajurit()
	_jumlah(mini(muat, Sekte.kas.isi() / P.HARGA))
	_need_line("stone", "Ongkos merekrut", Sekte.kas.isi(), n * P.HARGA)
	_act("Rekrut %d prajurit" % n, muat > 0 and Sekte.kas.isi() >= n * P.HARGA, "Tempat prajurit sudah penuh. Bangun atau naikkan Guard Barracks." if muat < 1 else "Kas sekte tidak cukup.", func() -> void:
		var h: Dictionary = P.rekrut(n)
		if not h.ok: Bus.toast.emit(h.why); Sfx.play("denied")
		_segar(true))

func _rinci_laporan(no: int) -> void:
	var h: Dictionary = Sekte.perang.laporan().filter(func(x: Dictionary) -> bool: return x.no == no)[0]
	_judul_daerah(h.wilayah, "%s %s, hari ke-%d" % ["Menyerang" if h.menyerang else "Bertahan dari", Sekte.perang.nama_faksi(h.faksi) if h.faksi != "" or not h.menyerang else "penghuni setempat", h.hari])
	detail.add_child(K.pic(Art.tex("cg_p_menang" if h.menang else "cg_p_kalah", Vector2i(480, 270)), Vector2(480, 270)))
	_stat("Hasil", "Menang" if h.menang else "Kalah")
	_stat("Peluang menang waktu itu", _persen(h.peluang))
	_stat("Prajurit kita yang selamat", str(h.sisa_kita))
	_stat("Prajurit lawan yang selamat", str(h.sisa_lawan))
	for x: Array in [["Gugur", h.gugur, MERAH], ["Terluka", h.luka, K.GOLD]]:
		if x[1]: detail.add_child(K.para("%s: %s." % [x[0], ", ".join(x[1].slice(0, 8).map(_nama_murid)) + (" dan %d lagi" % (x[1].size() - 8) if x[1].size() > 8 else "")], 23, x[2]))
	if h.gugur.is_empty(): detail.add_child(K.para("Tidak ada murid yang gugur.", 23, K.JADE))

func _nama_murid(no: int) -> String:
	for m: Dictionary in Sekte.murid.almarhum(): if m.get("no", 0) == no: return m.nama
	return Sekte.murid.satu(no).get("nama", "Murid yang sudah pergi")
