extends "res://ui/panels.gd"
## Daftar murid dan calon di gerbang. arg = nomor murid, "gerbang", atau kosong. Aturannya ada di Sekte.murid.
## Alat bantu di bagian akhir dipakai juga oleh misi.gd, leluhur.gd, dan keluarga.gd.
const Data := preload("res://logic/sekte/data/nama_murid.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const MERAH := Color("ff8a70")
const PER := 25                   # murid per halaman, supaya 300 orang tetap ringan
const SARING := {"semua": "Semua", "nganggur": "Menganggur", "kerja": "Bekerja", "luar": "Di luar", "sakit": "Terluka", "goyah": "Kurang betah", "inti": "Inti ke atas"}
const URUT := {"daya": "Terkuat", "bakat": "Paling berbakat", "goyah": "Paling tidak betah", "tua": "Tertua", "pangkat": "Pangkat", "baru": "Terbaru"}
const RINCI := {"diri": "Diri", "tugas": "Tugas", "barang": "Barang", "riwayat": "Riwayat"}
## Baju calon menurut asalnya: [laki-laki, perempuan].
const RUPA := {"petani": ["warga1", "warga2"], "gembala": ["warga1", "warga2"], "kuli": ["warga1", "warga2"], "juru_tulis": ["warga7", "warga6"], "penjudi": ["warga7", "warga6"],
	"saudagar": ["pedagang1", "pedagang2"], "pengembara": ["pemanah", "pedagang2"], "buangan": ["murid_l3", "murid_p3"], "juru_masak": ["warga8", "warga8"], "tabib": ["warga7", "warga8"],
	"serdadu": ["prajurit", "pemanah"], "penyanyi": ["warga7", "bangsawan2"], "bangsawan": ["bangsawan1", "bangsawan2"], "sepuh": ["warga3", "warga4"]}
static var _kain: ShaderMaterial

var bagian := "murid"             # murid | gerbang
var saring := "semua"
var urut := "daya"
var rinci := "diri"
var hal := 0
var tabs_ := {}
var info: Label
var auto_: Button
var saring_: HBoxContainer
var pager_: HBoxContainer
var _yakin := 0                   # nomor murid yang sedang ditanyakan apakah jadi dilepas

func _murid() -> void:
	if arg is String and arg == "gerbang": bagian = "gerbang"
	_frame(Vector2(1720, 1030), "Murid " + Sekte.nama, "徒")
	var h := K.hbox(10)
	var grp := ButtonGroup.new()
	for t: String in ["murid", "gerbang"]: tabs_[t] = _tab(h, t, grp, t == bagian, func() -> void: bagian = t; sel = 0; hal = 0; _segar())
	info = K.label("", 22, K.MUTED)
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(info)
	auto_ = K.button("Isi tugas otomatis", func() -> void: Sekte.murid.isi_otomatis(); _segar())
	h.add_child(auto_)
	body.add_child(h)
	saring_ = K.hbox(8)
	body.add_child(saring_)
	var g2 := ButtonGroup.new()
	for f: String in SARING: _tab(saring_, f, g2, f == saring, func() -> void: saring = f; sel = 0; hal = 0; _segar(f))
	saring_.add_child(K.gap())
	var u := K.button("", func() -> void: urut = URUT.keys()[(URUT.keys().find(urut) + 1) % URUT.size()]; sel = 0; hal = 0; _segar("urut"))
	u.name = "urut"
	saring_.add_child(u)
	for b: Button in saring_.find_children("*", "Button", false, false): b.custom_minimum_size = Vector2(0, 46); b.add_theme_font_size_override("font_size", 20)
	_kiri(680)
	_segar("", arg if arg is int else -1)

## Isi ulang semuanya. fokus = nama tombol yang harus tetap terpegang; no = murid yang harus terpilih.
func _segar(fokus := "", no := -1) -> void:
	var semua: Array = Sekte.murid.semua()
	tabs_.murid.text = "Murid %d/%d" % [semua.size(), Sekte.murid.tempat()]
	tabs_.gerbang.text = "Di gerbang %d" % Sekte.murid.calon().size()
	var butuh := _butuh_petugas()
	var ada := semua.any(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0)
	auto_.disabled = butuh == 0 or not ada
	auto_.focus_mode = FOCUS_NONE if auto_.disabled else FOCUS_ALL
	var b: Dictionary = Sekte.murid.biaya_harian()
	info.text = "Gaji %s, makan %s beras sehari.   %s" % [K.num(b.gaji), K.num(b.porsi), "Bangunan cukup petugas" if butuh == 0 else "Bangunan kurang %d petugas" % butuh + ("" if ada else ", tidak ada yang menganggur")] if semua else ""
	saring_.visible = bagian == "murid" and not semua.is_empty()
	var r := []
	if bagian == "gerbang":
		for m: Dictionary in Sekte.murid.calon():
			r.append({"id": m.no, "icon": tekstur(m, false), "name": m.nama, "sub": "%s, %d tahun" % [Sekte.murid.nama_asal(m), Sekte.murid.umur(m)], "right": "%d hari lagi" % maxi(0, m.sampai - Sekte.hari)})
		_halaman(1, func(_h: int) -> void: pass)
	else: r = _baris_murid(semua, no)
	_fill(r, _kosong(semua))
	scroll.queue_sort()      # daftar yang memendek tidak selalu mengatur ulang batang gulirnya
	if bagian == "murid": _kainkan()
	if fokus != "": _pegang(fokus)

func _kosong(semua: Array) -> String:
	if bagian == "gerbang":
		if not Sekte.berdiri: return "Sektemu belum berdiri, jadi belum ada yang mengetuk gerbang."
		if Sekte.murid.tempat() == 0: return "Belum ada yang datang. Bangun Disciple Dormitory dulu supaya calon murid punya tempat tidur."
		return "Gerbang sedang sepi. Orang datang hampir tiap hari, dan paling ramai di hari pertama tiap musim."
	if semua: return "Tidak ada murid yang cocok dengan pilihan ini."
	return "Belum ada satu pun murid. " + ("%d orang sedang menunggu di gerbang, temui mereka." % Sekte.murid.calon().size() if Sekte.murid.calon() else "Halamannya masih sepi, dan cuma sapu Old Gu yang kedengaran." if Sekte.berdiri else "Sektemu belum berdiri.")

func _butuh_petugas() -> int:
	var isi := _isi_tugas()
	var n := 0
	for b: Dictionary in Sekte.bangunan.daftar(): n += maxi(0, Sekte.murid.kebutuhan(b.no) - isi.get("b:%d" % b.no, 0))
	return n

func _isi_tugas() -> Dictionary:
	var isi := {}
	for m: Dictionary in Sekte.murid.semua(): isi[m.tugas] = isi.get(m.tugas, 0) + 1
	return isi

func _cocok(m: Dictionary, f: String) -> bool:
	match f:
		"nganggur": return m.tugas == ""
		"kerja": return m.tugas.begins_with("b:")
		"luar": return m.tugas != "" and not m.tugas.begins_with("b:")
		"sakit": return m.luka > 0
		"goyah": return m.setia < 40.0
		"inti": return Sekte.murid.PANGKAT.find(m.pangkat) >= 2
	return true

func _nilai(m: Dictionary) -> float:
	match urut:
		"daya": return Sekte.murid.daya(m.no)
		"bakat": return Sekte.murid.bakat_tampak(m)
		"goyah": return -m.setia
		"tua": return -m.lahir
		"pangkat": return Sekte.murid.PANGKAT.find(m.pangkat) * 1000 + m.tahap
	return m.no

func _baris_murid(semua: Array, no: int) -> Array:
	for f: String in SARING: saring_.find_child(f, false, false).text = "%s %d" % [SARING[f], semua.filter(_cocok.bind(f)).size()]
	saring_.find_child("urut", false, false).text = "Urutan: " + URUT[urut]
	# nilai dihitung sekali per orang, bukan sekali per perbandingan
	var pilih := semua.filter(_cocok.bind(saring)).map(func(m: Dictionary) -> Array: return [_nilai(m), m])
	pilih.sort_custom(func(a: Array, b: Array) -> bool: return a[1].no < b[1].no if a[0] == b[0] else a[0] > b[0])
	for i in pilih.size(): if pilih[i][1].no == no: hal = i / PER; sel = i % PER
	_halaman(pilih.size(), func(h: int) -> void: hal = h; sel = 0; _segar())
	return pilih.slice(hal * PER, (hal + 1) * PER).map(func(x: Array) -> Dictionary:
		var m: Dictionary = x[1]
		return {"id": m.no, "icon": tekstur(m, false), "name": m.nama, "sub": "%s. %s" % [Ranah.nama_tahap(m.tahap), _tugas_singkat(m)],
			"right": {"daya": K.num(x[0]), "bakat": str(int(x[0])), "goyah": _persen(m.setia / 100.0), "tua": "%d tahun" % Sekte.murid.umur(m), "pangkat": Sekte.murid.PANGKAT_NAMA[m.pangkat]}.get(urut, ""),
			"right_col": MERAH if m.luka > 0 or m.setia < 20.0 else K.GOLD})

func _tugas_singkat(m: Dictionary) -> String:
	if m.luka > 0: return "Terluka"
	return {"": "Berlatih", "b": "Bekerja", "misi": "Misi", "perang": "Berperang", "karavan": "Karavan", "garnisun": "Menjaga daerah", "ikut": "Ikut kamu"}[Sekte.murid.jenis_tugas(m.tugas)]

func _tugas_lengkap(m: Dictionary) -> String:
	var isi: String = m.tugas.get_slice(":", 1)
	match Sekte.murid.jenis_tugas(m.tugas):
		"b": for b: Dictionary in Sekte.bangunan.daftar(): if b.no == int(isi): return "Bekerja di " + Bgn.B[b.id][0]
		"misi": for j: Dictionary in Sekte.murid.misi_jalan(): if j.no == int(isi): return "Sedang menjalankan misi \"%s\", pulang %d hari lagi" % [j.nama, maxi(0, j.pulang - Sekte.hari)]
		"garnisun": return "Menjaga " + Wil.nama(isi)
		"ikut": return "Ikut denganmu"
		"karavan": return "Mengawal karavan"
		"perang": return "Sedang berperang"
	return "Berlatih penuh, tanpa tugas"

# ---------- rincian ----------
func _detail_murid(no: int) -> void:
	if bagian == "gerbang": _calon(no)
	else: _orang(no)

func _kepala(m: Dictionary, bawah: String) -> void:
	var h := K.hbox(22)
	h.add_child(_potret(m, Vector2(104, 124)))
	var v := K.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(m.nama, 36, K.PAPER, "judul"))
	v.add_child(K.label("%s. %s" % [Sekte.murid.PANGKAT_NAMA[m.pangkat] if not m.has("sampai") else "Calon murid", Ranah.nama_tahap(m.tahap)], 23, K.JADE))
	var h2 := K.hbox(8)
	h2.add_child(K.label("%d tahun. %sAkar" % [Sekte.murid.umur(m), "" if m.tokoh != "" else Sekte.murid.nama_asal(m) + ". "], 22, K.MUTED))
	h2.add_child(K.label(EL_NAME[m.akar], 22, K.EL_COLOR[m.akar]))
	v.add_child(h2)
	if bawah != "": v.add_child(K.label(bawah, 21, K.GOLD))
	h.add_child(v)
	detail.add_child(h)

func _orang(no: int) -> void:
	var m: Dictionary = Sekte.murid.satu(no)
	detail.add_theme_constant_override("separation", 10)
	_kepala(m, "Terluka, sembuh kira-kira %d hari lagi" % m.luka if m.luka > 0 else _tugas_lengkap(m))
	var h := K.hbox(8)
	var grp := ButtonGroup.new()
	for r: String in RINCI:
		var b := _tab(h, "r_" + r, grp, r == rinci, func() -> void: rinci = r; _ulang("r_" + r))
		b.text = RINCI[r]
		b.custom_minimum_size = Vector2(150, 46)
	detail.add_child(h)
	call("_rinci_" + rinci, m)

func _rinci_diri(m: Dictionary) -> void:
	_watak(m.watak)
	var dua := K.hbox(36)
	var a := K.vbox(8)
	var c := K.vbox(8)
	for v: VBoxContainer in [a, c]: v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_stretch_ratio = 1.0; v.custom_minimum_size.x = 380; dua.add_child(v)
	detail.add_child(dua)
	var bakat: int = Sekte.murid.bakat_tampak(m)
	_batang(a, "Bakat %d" % bakat, bakat / 100.0, _kata_bakat(bakat))
	var butuh: float = Sekte.murid.butuh_xp(m.tahap)
	var laju: float = Sekte.murid.latih_hari(m.no)
	_batang(a, "Latihan", m.xp / butuh, "Naik %d hari lagi" % maxi(1, ceili((butuh - m.xp) / laju)) if laju > 0.0 else "Istirahat dulu" if m.luka > 0 else "Menunggu kamu naik tahap" if m.tahap >= Sekte.murid.batas_tahap() else "Sedang tidak berlatih", K.QI)
	_batang(a, "Setia", m.setia / 100.0, _kata_setia(m.setia), MERAH if m.setia < 30.0 else K.GOLD if m.setia < 50.0 else K.JADE)
	_batang(a, "Badan", m.sehat, "Bugar" if m.sehat >= 1.0 else "Belum pulih", MERAH if m.sehat < 0.5 else K.JADE)
	_dua(c, "Daya tempur", K.num(Sekte.murid.daya(m.no)))
	_dua(c, "Jasa", str(int(m.jasa)))
	_dua(c, "Gaji sehari", ("%.1f" % Sekte.murid.gaji(m)).replace(".", ","))
	if Sekte.murid.terobosan_besar(m.tahap): _dua(c, "Peluang menerobos", _persen(Sekte.murid.peluang_terobos(m.no)))
	_dua(c, "Sahabat", Sekte.murid.satu(m.sahabat).get("nama", "Belum ada"))
	detail.add_child(K.gap())
	if _yakin == m.no: _tanya_lepas(m)
	else: _kaki(m)

func _kaki(m: Dictionary) -> void:
	var i: int = Sekte.murid.PANGKAT.find(m.pangkat) + 1
	var naik: String = Sekte.murid.PANGKAT_NAMA[Sekte.murid.PANGKAT[i]] if i < Sekte.murid.PANGKAT.size() else ""
	var why := _why_promosi(m)
	var tetap: String = "%s tidak akan mau pergi." % m.nama if m.tokoh != "" or m.asal == "anak" else "Tidak bisa dilepas sebelum pulang." if _jauh(m) else ""
	for t: String in [why, tetap]: if t != "": detail.add_child(K.para(t, 21, MERAH if t == why and naik != "" else K.MUTED))
	var h := K.hbox(12)
	var l := K.button("Lepaskan", func() -> void: _yakin = m.no; _ulang("batal"))
	l.name = "lepas"
	_mati(l, tetap != "")
	h.add_child(l)
	action = K.button("Angkat jadi " + naik if naik != "" else "Pangkat tertinggi", func() -> void:
		var r: Dictionary = Sekte.murid.promosikan(m.no)
		if not r.ok: Bus.toast.emit(r.why)
		_segar("angkat", m.no), true)
	action.name = "angkat"
	action.size_flags_horizontal = SIZE_EXPAND_FILL
	_mati(action, why != "")
	h.add_child(action)
	detail.add_child(h)

func _tanya_lepas(m: Dictionary) -> void:
	detail.add_child(K.para("Yakin melepas %s? Ia tidak akan kembali. Perlengkapannya masuk gudang, dan murid lain ikut sedih melihatnya pergi." % m.nama, 23, K.GOLD))
	var h := K.hbox(12)
	action = K.button("Tidak jadi", func() -> void: _yakin = 0; _ulang("lepas"))
	action.name = "batal"
	action.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(action)
	var ya := K.button("Ya, lepaskan", func() -> void: _yakin = 0; Sekte.murid.usir(m.no); _segar(), true)
	ya.name = "ya"
	h.add_child(ya)
	detail.add_child(h)

## Cermin syarat Sekte.murid.promosikan(), supaya alasannya terbaca sebelum tombol ditekan.
func _why_promosi(m: Dictionary) -> String:
	var u: RefCounted = Sekte.murid
	var i: int = u.PANGKAT.find(m.pangkat) + 1
	if i >= u.PANGKAT.size(): return ""
	var p: String = u.PANGKAT[i]
	var out := []
	if m.tahap < u.SYARAT_PANGKAT[p][0]: out.append("capai %s" % Ranah.nama_tahap(u.SYARAT_PANGKAT[p][0]))
	if m.jasa < u.SYARAT_PANGKAT[p][1]: out.append("kumpulkan jasa %d lagi" % (u.SYARAT_PANGKAT[p][1] - int(m.jasa)))
	if out: return "Untuk jadi %s: %s." % [u.PANGKAT_NAMA[p], ", ".join(out)]
	var ada: int = u.semua().filter(func(x: Dictionary) -> bool: return x.pangkat == p).size()
	if p == "wakil" and ada >= 1: return "Wakil ketua cukup satu orang."
	if p == "tetua" and ada >= 1 + u.jumlah() / 10: return "Tetua sudah cukup untuk jumlah murid sekarang."
	return ""

func _jauh(m: Dictionary) -> bool: return Sekte.murid.jenis_tugas(m.tugas) in Sekte.murid.JAUH or Sekte.murid._di_medan(m.no)

func _rinci_tugas(m: Dictionary) -> void:
	if _jauh(m):
		detail.add_child(K.para("%s sedang di luar. Tugas baru bisa diberikan sesudah ia pulang." % m.nama, 24, K.MUTED))
		return
	var v := _gulung()
	var why_luar: String = "Umurnya belum %d tahun" % Sekte.murid.UMUR_TEMPUR if Sekte.murid.umur(m) < Sekte.murid.UMUR_TEMPUR else "Masih terluka" if m.luka > 0 else ""
	var beri := func(t: String, nama_: String) -> void:
		var c: Dictionary = Sekte.murid.beri_tugas(m.no, t)
		if not c.ok: Bus.toast.emit(c.why)
		_segar(nama_, m.no)
	var isi := _isi_tugas()
	var r := [["", "", K.icon("p_latih"), "Tanpa tugas", "Berlatih penuh, tapi tidak menghasilkan apa-apa", ""],
		["ikut", "ikut", K.icon("sword"), "Ikut denganmu", "Bertarung di sampingmu dan cepat berkembang. %d dari %d orang" % [isi.get("ikut", 0), Sekte.murid.REGU_IKUT], why_luar if why_luar != "" else "Sudah %d orang yang ikut" % Sekte.murid.REGU_IKUT if isi.get("ikut", 0) >= Sekte.murid.REGU_IKUT else ""]]
	var penuh := []
	for b: Dictionary in Sekte.bangunan.daftar():
		var butuh: int = Sekte.murid.kebutuhan(b.no)
		if butuh == 0: continue
		var t := "b:%d" % b.no
		var ada: int = isi.get(t, 0)
		(penuh if ada >= butuh else r).append([t, "b%d" % b.no, Art.tex(Bgn.B[b.id][9]), Bgn.B[b.id][0], "Petugas %d dari %d. %s" % [ada, butuh, Bgn.B[b.id][11].get_slice(".", 0)], "Petugasnya sudah cukup" if ada >= butuh else ""])
	for w: String in Sekte.wilayah.milik("kita"):
		if w != Wil.RUMAH: r.append(["garnisun:" + w, w, K.icon("panji"), "Jaga " + Wil.nama(w), "%d murid berjaga di sana" % isi.get("garnisun:" + w, 0), why_luar])
	for x: Array in r + penuh:
		var kini: bool = m.tugas == x[0]
		var nama_: String = "t_" + x[1]
		_baris(v, nama_, x[2], x[3], x[4], "Sekarang" if kini else "Tugaskan", "" if kini else x[5], func() -> void: beri.call(x[0], nama_), kini)

func _rinci_barang(m: Dictionary) -> void:
	var h := K.hbox(12)
	for a: String in m.alat:
		var id: String = m.alat[a]
		var p := PanelContainer.new()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", K.box(K.INK3, K.LINE, 2, Vector2(10, 6)))
		var hh := K.hbox(10)
		if id != "": hh.add_child(K.pic(K.icon(id), Vector2(44, 44)))
		var v := K.vbox(-2)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		for t: Array in [[D.ITEMS[id].name if id != "" else "Belum ada", 19, K.PAPER if id != "" else K.MUTED], ["%s +%s" % [a.capitalize(), _persen(_alat(a, id))], 18, K.MUTED]]:
			var l := K.label(t[0], t[1], t[2])
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			v.add_child(l)
		hh.add_child(v)
		p.add_child(hh)
		h.add_child(p)
	detail.add_child(h)
	if _jauh(m):
		detail.add_child(K.para("%s sedang di luar. Titipkan barangnya sesudah ia pulang." % m.nama, 24, K.MUTED))
		return
	var v := _gulung()
	for id: String in D.ITEMS:
		var n: int = Sekte.kas.gudang(id) + GS.item_count(id)
		if n < 1 or id == "stone": continue
		var jenis: String = D.ITEMS[id].kind
		var why: String = Sekte.murid._tolak_barang(m, id, jenis)
		if why.ends_with("tidak bisa memakai itu"): continue
		var ket: String = "Daya +%s, sekarang +%s" % [_persen(_alat(jenis, id)), _persen(_alat(jenis, m.alat[jenis]))] if Sekte.murid.ALAT.has(jenis) else "Hadiah, bikin ia lebih betah" if jenis in ["pangan", "mewah"] else "Disimpan untuk menerobos ranah" if jenis == "terobosan" else D.ITEMS[id].desc
		_baris(v, "g_" + id, K.icon(id), "%s  ×%d" % [D.ITEMS[id].name, n], ket, "Beri", why, func() -> void:
			Sekte.murid.beri_barang(m.no, id)
			_segar("g_" + id, m.no))
	if v.get_child_count() == 0: v.add_child(K.para("Di gudang dan tasmu tidak ada barang yang berguna untuk %s. Senjata, jubah, jimat, pil, makanan, dan barang mewah bisa kamu berikan." % m.nama, 23, K.MUTED))

func _alat(jenis: String, id: String) -> float: return Sekte.murid.ALAT[jenis][Sekte.murid._tk_alat(id)]

func _rinci_riwayat(m: Dictionary) -> void:
	var v := _gulung(14)
	var dulu := m.merged({"sampai": 0}, true)      # baju sebelum masuk sekte
	if m.tokoh == "" and m.asal != "anak":
		var h := K.hbox(16)
		h.add_child(_potret(dulu, Vector2(64, 76)))
		h.add_child(K.para(m.riwayat[0], 23) if m.riwayat else K.label(""))
		v.add_child(h)
	for i in range(1 if v.get_child_count() else 0, m.riwayat.size()): v.add_child(_kalimat(m.riwayat[i]))

## Satu baris riwayat. Bisa difokuskan supaya papan tombol dapat menggulung.
func _kalimat(t: String) -> Label:
	var l := K.para(t, 22, K.PAPER)
	l.focus_mode = FOCUS_ALL
	return l

func _calon(no: int) -> void:
	var m := {}
	for x: Dictionary in Sekte.murid.calon(): if x.no == no: m = x
	detail.add_theme_constant_override("separation", 14)
	_kepala(m, "Berlutut di depan gerbang, tidak mau pulang" if m.has("lutut") else "Menunggu %d hari lagi, lalu pergi" % maxi(0, m.sampai - Sekte.hari))
	for t: String in m.riwayat: detail.add_child(K.para(t, 25))
	_watak(m.watak)
	var bakat: int = Sekte.murid.bakat_tampak(m)
	_batang(detail, "Bakat %d" % bakat, bakat / 100.0, _kata_bakat(bakat))
	if bakat > m.bakat: detail.add_child(K.para("Dari balik penyamaranmu kelihatan jelas: orang ini menyimpan bakat besar.", 22, K.GOLD))
	detail.add_child(K.gap())
	var muat_: int = Sekte.murid.tempat()
	var why: String = "" if Sekte.murid.jumlah() < muat_ else "Belum ada asrama. Bangun Disciple Dormitory dulu." if muat_ == 0 else "Ranjang asrama penuh. Bangun atau naikkan Disciple Dormitory."
	if why != "": detail.add_child(K.para(why, 22, MERAH))
	var h := K.hbox(12)
	h.add_child(K.button("Tolak", func() -> void: Sekte.murid.tolak(no); _segar()))
	h.get_child(0).name = "tolak"
	action = K.button("Terima jadi murid", func() -> void: Sekte.murid.terima(no); _segar(), true)
	action.name = "terima"
	action.size_flags_horizontal = SIZE_EXPAND_FILL
	_mati(action, why != "")
	h.add_child(action)
	detail.add_child(h)

func _watak(w: Array) -> void: for x: String in w: detail.add_child(K.para("%s. %s" % [Data.WATAK[x].nama, Data.WATAK[x].ket], 21, K.PAPER))
func _kata_bakat(b: int) -> String: return "Sekali dalam seratus tahun" if b >= 90 else "Luar biasa" if b >= 75 else "Berbakat" if b >= 60 else "Lumayan" if b >= 40 else "Biasa saja"
func _kata_setia(v: float) -> String: return "Sangat setia" if v >= 75.0 else "Betah" if v >= 50.0 else "Mulai ragu" if v >= 30.0 else "Tidak betah" if v >= 20.0 else "Ingin pergi"

# ---------- alat bantu bersama ----------
static func _persen(v: float) -> String: return "%d%%" % roundi(v * 100.0)

func _go_action() -> void:
	if is_instance_valid(action) and not action.disabled: action.grab_focus(); return
	for b: Button in detail.find_children("*", "Button", true, false): if not b.disabled: b.grab_focus(); return

func _mati(b: Button, mati: bool) -> void:
	b.disabled = mati
	b.focus_mode = FOCUS_NONE if mati else FOCUS_ALL

func _pegang(nama_: String) -> void:
	var b := body.find_child(nama_, true, false) as Button
	if b and not b.disabled: K.focus(b)

## Ulang rincian tanpa melepas fokus dari tombol yang barusan ditekan.
func _ulang(tombol: String) -> void:
	_select(sel)
	_pegang(tombol)

func _tab(wadah: Container, nama_: String, grp: ButtonGroup, nyala: bool, cb: Callable) -> Button:
	var b := K.button("", cb)
	b.name = nama_
	b.toggle_mode = true
	b.button_group = grp
	b.custom_minimum_size.x = 170
	b.button_pressed = nyala
	b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
	b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
	wadah.add_child(b)
	return b

## Daftar kiri selebar w dengan pengganti halaman di bawahnya.
func _kiri(w: int) -> void:
	_split()
	var v := K.vbox(10)
	var induk := scroll.get_parent()
	induk.remove_child(scroll)
	v.add_child(scroll)
	induk.add_child(v)
	induk.move_child(v, 0)
	scroll.custom_minimum_size.x = w
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	pager_ = K.hbox(12)
	pager_.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(pager_)

func _halaman(total: int, pindah: Callable) -> void:
	var akhir := maxi(0, (total - 1) / PER)
	hal = clampi(hal, 0, akhir)
	_isi_pager(pager_, "h", hal, total, PER, pindah)

func _isi_pager(p: HBoxContainer, kunci: String, h: int, total: int, per: int, pindah: Callable) -> void:
	for c in p.get_children(): p.remove_child(c); c.queue_free()
	p.visible = total > per
	if not p.visible: return
	for d: int in [-1, 0, 1]:
		if d == 0:
			var l := K.label("%d sampai %d dari %d" % [h * per + 1, mini(total, (h + 1) * per), total], 22, K.MUTED)
			l.custom_minimum_size.x = 260
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			p.add_child(l)
			continue
		var b := K.button("<" if d < 0 else ">", func() -> void: pindah.call(h + d); _pegang("%s%d" % [kunci, d]))
		b.name = "%s%d" % [kunci, d]
		b.custom_minimum_size = Vector2(80, 46)
		_mati(b, h + d < 0 or (h + d) * per >= total)
		p.add_child(b)

## Wadah bergulir yang mengisi sisa tinggi rincian.
func _gulung(jarak := 8) -> VBoxContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	var g := MarginContainer.new()   # ruang untuk garis fokus
	for x in ["left", "right", "top", "bottom"]: g.add_theme_constant_override("margin_" + x, 6)
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	var v := K.vbox(jarak)
	g.add_child(v)
	s.add_child(g)
	detail.add_child(s)
	return v

## Gambar, judul, keterangan, tombol. why terisi = tombol mati dan alasannya menggantikan keterangan.
func _baris(wadah: Container, nama_: String, gambar: Texture2D, judul: String, ket: String, tombol: String, why: String, cb: Callable, mati := false) -> Button:
	var h := K.hbox(14)
	if gambar: h.add_child(K.pic(gambar, Vector2(56, 52)))
	var v := K.vbox(-3)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(judul, 23))
	v.add_child(K.para(why if why != "" else ket, 19, MERAH if why != "" else K.MUTED))
	h.add_child(v)
	var b := K.button(tombol, cb)
	b.name = nama_
	b.custom_minimum_size = Vector2(140, 48)
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 21)
	_mati(b, mati or why != "")
	h.add_child(b)
	wadah.add_child(h)
	return b

func _dua(wadah: Container, nama_: String, nilai: String) -> void:
	var h := K.hbox(10)
	var l := K.label(nama_, 22, K.MUTED)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(K.label(nilai, 22))
	wadah.add_child(h)

func _batang(wadah: Container, nama_: String, isi: float, teks: String, warna := K.JADE) -> void:
	_dua(wadah, nama_, teks)
	var c := Control.new()
	c.custom_minimum_size.y = 10
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), K.INK3)
		c.draw_rect(Rect2(0, 0, c.size.x * clampf(isi, 0.0, 1.0), c.size.y), warna))
	wadah.add_child(c)

# ---------- potret ----------
## Lembar gambar seseorang: tokoh, anak, baju asal untuk yang belum masuk (punya "sampai"), selain itu seragam menurut pangkat dan umur.
static func rupa(m: Dictionary) -> String:
	var u: int = m.umur if m.has("umur") else Sekte.murid.umur(m)
	var jk: String = m.jk
	if u < 18: return "o_%s_%s" % ["anak" if u < 11 else "remaja", jk]
	if m.has("sampai"): return "o_" + RUPA.get(m.asal, ["warga5", "warga6"])[int(jk == "p")]
	if m.pangkat in ["tetua", "wakil"] or u >= 60: return "o_tetua_" + jk
	return "o_inti_" + jk if m.pangkat == "inti" else "o_murid_%s%d" % [jk, m.no % 3 + 1]

## utuh = seluruh badan, selain itu setengah badan untuk baris daftar.
static func tekstur(m: Dictionary, utuh: bool) -> Texture2D:
	if m.get("tokoh", "") != "": return K.wajah(m.tokoh)
	var t := AtlasTexture.new()
	t.atlas = Art.tex(rupa(m))
	var kecil := t.atlas.get_width() < 192      # anak dan remaja 16x24, dewasa 24x32
	t.region = Rect2(0, 0, 16, 24 if utuh else 16) if kecil else Rect2(0, 0, 24, 32 if utuh else 24)
	return t

## Kain seragam (abu-abu persis) jadi hijau giok; kulit dan rambut tetap.
static func kain() -> ShaderMaterial:
	if _kain: return _kain
	_kain = ShaderMaterial.new()
	_kain.shader = Shader.new()
	_kain.shader.code = "shader_type canvas_item;\nvoid fragment() { if (abs(COLOR.r - COLOR.g) + abs(COLOR.g - COLOR.b) < 0.002 && COLOR.r < 0.985) COLOR.rgb *= vec3(0.62, 1.05, 0.92); }"
	return _kain

func _potret(m: Dictionary, px: Vector2) -> Control:
	var p := PanelContainer.new()
	p.size_flags_vertical = SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", K.box(K.INK3, K.LINE, 2, Vector2(4, 4)))
	var g := K.pic(tekstur(m, true), px)
	if not m.has("sampai") and m.get("tokoh", "") == "": g.material = kain()
	p.add_child(g)
	return p

func _kainkan() -> void:
	for i in rows.size(): if Sekte.murid.satu(rows[i].id).tokoh == "": list.get_child(i).get_child(0).get_child(0).material = kain()
