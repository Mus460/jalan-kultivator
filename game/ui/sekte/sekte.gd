extends "res://ui/panels.gd"
## Halaman utama sekte: keadaan sekarang, saran langkah, kabar, dan pintu ke semua layar lain. Potongan bersama layar rumah (bangun, bengkel, gudang) juga di sini.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const MERAH := Color("ff8a70")
const WARNA_KABAR := {"baik": K.JADE, "buruk": MERAH, "perang": Color("ff6a4a"), "dagang": K.GOLD, "keluarga": Color("ff9fc4"), "dunia": K.MUTED}
## layar -> [nama, gambar]
const PINTU := {
	"bangun": ["Bangunan", "b_s_aula"], "bengkel": ["Bengkel", "b_s_alkimia"], "gudang": ["Kas & gudang", "b_s_gudang"], "murid": ["Murid", "b_s_asrama"], "misi": ["Misi murid", "b_s_misi"],
	"pasar": ["Pasar", "b_s_pasar"], "lapak": ["Lapak", "b_k_lapak"], "buku": ["Buku dagang", "ikon_kertas"], "benua": ["Peta benua", "b_s_menara"], "faksi": ["Sekte lain", "b_s_tamu"],
	"perang": ["Perang", "b_s_barak"], "leluhur": ["Leluhur", "b_s_leluhur"], "keluarga": ["Keluarga", "b_s_rumah"], "samar": ["Menyamar", "ikon_jub1"], "dewa": ["Kuil dewa", "b_s_kuil"],
}
static var _akhir := "bangun"      # pintu yang terakhir dibuka, supaya kembali dari sana fokusnya di tempat yang sama
var _nama_: LineEdit

func _sekte() -> void:
	_frame(Vector2(1760, 980), Sekte.nama, "宗")
	_purse.text = K.num(GS.stones)
	if Sekte.berdiri: _kepala_nama()
	_keadaan()
	var h := K.hbox(28)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(h)
	var kiri := K.vbox(12)
	kiri.custom_minimum_size.x = 540
	h.add_child(kiri)
	kiri.add_child(K.label("Langkah berikutnya", 28, K.GOLD, "judul"))
	for x: Dictionary in saran().slice(0, 3): kiri.add_child(_baris_saran(x))
	kiri.add_child(K.label("Kabar terakhir", 28, K.GOLD, "judul"))
	kiri.add_child(_kabar())
	var g := GridContainer.new()
	g.columns = 5
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.size_flags_vertical = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	h.add_child(g)
	K.focus(head.get_child(-1))
	for p: String in PINTU:
		var b := _pintu(p)
		g.add_child(b)
		if p == _akhir and not b.disabled: K.focus(b)

# ---------- nama ----------
func _kepala_nama() -> void:
	var l: Label = head.get_child(1)
	_nama_ = LineEdit.new()
	_nama_.max_length = 28
	_nama_.custom_minimum_size = Vector2(620, 56)
	_nama_.add_theme_font_size_override("font_size", 34)
	_nama_.add_theme_stylebox_override("normal", K.box(K.INK2, K.GOLD, 2))
	_nama_.visible = false
	head.add_child(_nama_)
	head.move_child(_nama_, 2)
	var b := K.button("Ganti nama", func() -> void:
		if _nama_.visible: _simpan_nama()
		else: _ganti_nama(true))
	b.name = "ganti_nama"
	head.add_child(b)
	head.move_child(b, 3)
	l.clip_text = false

func _ganti_nama(buka: bool) -> void:
	_nama_.visible = buka
	head.get_child(1).visible = not buka
	(head.get_node("ganti_nama") as Button).text = "Simpan" if buka else "Ganti nama"
	if buka:
		_nama_.text = Sekte.nama
		_nama_.select_all()
		_nama_.grab_focus()
		_nama_.edit()
	else: K.focus(head.get_node("ganti_nama"))

func _simpan_nama() -> void:
	var t := _nama_.text.strip_edges()
	if t != "" and t != Sekte.nama:
		Sekte.nama = t
		head.get_child(1).text = t
		Bus.sekte_berubah.emit()
	_ganti_nama(false)

## Selama mengetik, huruf harus sampai ke kotak nama sebelum ui.gd membacanya sebagai tombol (I tas, M peta, E pilih, Esc tutup).
func _input(e: InputEvent) -> void:
	if _nama_ == null or not _nama_.has_focus() or not e is InputEventKey or not e.pressed: return
	if e.keycode == KEY_ESCAPE: _ganti_nama(false)
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER]: _simpan_nama()
	elif e.unicode >= 32 and not e.ctrl_pressed:
		if _nama_.has_selection(): _nama_.delete_text(_nama_.get_selection_from_column(), _nama_.get_selection_to_column()); _nama_.deselect()
		_nama_.insert_text_at_caret(char(e.unicode))
	else: return
	get_viewport().set_input_as_handled()

# ---------- keadaan ----------
func _keadaan() -> void:
	var h := K.hbox(12)
	body.add_child(h)
	var kemarin := Vector2i.ZERO
	for x: Dictionary in Sekte.kas.laporan(): if x.hari == Sekte.hari - 1: kemarin = Vector2i(_jumlahkan(x.masuk), _jumlahkan(x.keluar))
	var bersih := kemarin.x - kemarin.y
	var penuh: bool = Sekte.murid.jumlah() >= Sekte.murid.tempat()
	var ancam := _ancaman_dekat()
	h.add_child(_petak("Kas", K.num(Sekte.kas.isi()), "Kemarin %s%s" % ["+" if bersih >= 0 else "-", K.num(absi(bersih))], K.GOLD, bersih < 0))
	h.add_child(_petak("Murid", "%d / %d" % [Sekte.murid.jumlah(), Sekte.murid.tempat()], "%d menunggu di gerbang" % Sekte.murid.calon().size() if not Sekte.murid.calon().is_empty() else "Belum ada asrama" if Sekte.murid.tempat() < 1 else "Tempat tidur penuh" if penuh else "Masih ada tempat tidur", K.JADE, penuh))
	h.add_child(_petak("Daerah", str(Sekte.wilayah.milik("kita").size()), "Boleh tambah %d lagi" % maxi(0, Sekte.wilayah.batas() - Sekte.wilayah.luar()), K.JADE))
	h.add_child(_petak("Prajurit", "%d / %d" % [Sekte.perang.prajurit(), Sekte.perang.kapasitas()], "Siaga di barak", K.JADE))
	h.add_child(_petak("Ancaman", "Tidak ada" if ancam.is_empty() else _hari(ancam.tiba - Sekte.hari), "Tenang untuk sekarang" if ancam.is_empty() else Sekte.perang.nama_faksi(ancam.faksi), K.JADE if ancam.is_empty() else MERAH, not ancam.is_empty()))

static func _jumlahkan(d: Dictionary) -> int: return d.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
static func _hari(n: int) -> String: return "Hari ini" if n <= 0 else "Besok" if n == 1 else "%d hari lagi" % n
func _ancaman_dekat() -> Dictionary:
	var a: Array = Sekte.perang.ancaman()
	a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.tiba < y.tiba)
	return a[0] if a else {}

func _petak(judul: String, isi: String, ket: String, warna: Color, awas := false) -> Control:
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = 1.0
	p.add_theme_stylebox_override("panel", K.box(K.INK2, MERAH if awas else K.JADE_DK, 2, Vector2(18, 8)))
	var v := K.vbox(0)
	v.add_child(K.label(judul, 20, K.MUTED))
	v.add_child(K.label(isi, 32, warna, "judul"))
	var k := K.label(ket, 20, MERAH if awas else K.MUTED)
	k.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	k.tooltip_text = ket
	v.add_child(k)
	p.add_child(v)
	return p

# ---------- saran ----------
## Yang paling mendesak di depan. -> [{t, ke, arg}]
func saran() -> Array:
	var out := []
	var tambah := func(t: String, ke: String, arg_: Variant = null) -> void: out.append({"t": t, "ke": ke, "arg": arg_})
	if not Sekte.berdiri:
		tambah.call("Sektemu belum berdiri. " + GS.quest_info().desc, "")
		return out
	var B: RefCounted = Sekte.bangunan
	var M: RefCounted = Sekte.murid
	var ancam := _ancaman_dekat()
	if ancam: tambah.call("%s menyerang %s. Peluang bertahan %d%%." % [Sekte.perang.nama_faksi(ancam.faksi), Wil.nama(ancam.id), roundi(Sekte.perang.ramalan(ancam.no) * 100.0)], "perang")
	var ada := func(id: String) -> bool: return B.daftar().any(func(b: Dictionary) -> bool: return b.id == id)
	if not ada.call("aula"):
		tambah.call("Bangun Main Hall. Semua bangunan lain menunggu ini.", "bangun", "aula")
		return out
	var makan: int = M.biaya_harian().porsi
	var bekal := 0
	for id: String in M.PORSI: bekal += Sekte.kas.gudang(id) * M.PORSI[id]
	if makan > 0 and bekal < makan * 3: tambah.call(("Makanan di gudang tidak cukup untuk sehari" if bekal < makan else "Makanan di gudang cuma cukup %d hari" % (bekal / makan)) + ". Tambah sawah atau beli beras.", "pasar" if ada.call("sawah") else "bangun", null if ada.call("sawah") else "sawah")
	var sehari := _pengeluaran()
	if sehari > 0 and Sekte.kas.isi() < sehari * 3: tambah.call(("Kas tidak cukup untuk gaji dan perawatan besok" if Sekte.kas.isi() < sehari else "Kas cuma cukup %d hari untuk gaji dan perawatan" % (Sekte.kas.isi() / sehari)) + ".", "gudang")
	if not ada.call("asrama"): tambah.call("Bangun Disciple Dormitory supaya ada tempat tidur murid.", "bangun", "asrama")
	elif not M.calon().is_empty() and M.jumlah() < M.tempat(): tambah.call("%d orang menunggu di gerbang, ingin jadi murid." % M.calon().size(), "murid", "gerbang")
	elif M.tempat() > 0 and M.jumlah() >= M.tempat(): tambah.call("Tempat tidur murid penuh. Tambah atau naikkan asrama.", "bangun", "asrama")
	if not ada.call("sawah"): tambah.call("Bangun Spirit Rice Field supaya murid tidak perlu beli makan.", "bangun", "sawah")
	var rusak: Array = B.daftar().filter(func(b: Dictionary) -> bool: return b.rusak > 0.3)
	if rusak: tambah.call("%d bangunan rusak. Isi kas supaya tukang bisa memperbaikinya." % rusak.size(), "bangun", rusak[0].no)
	var kurang: Array = B.daftar().filter(func(b: Dictionary) -> bool: return b.lv > 0 and M.petugas(b.no).size() < B.butuh_petugas(b.no))
	if kurang and M.semua().any(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0): tambah.call("%s kurang petugas, padahal ada murid menganggur." % B.nama(kurang[0]), "bangun", kurang[0].no)
	if B.s.antre.is_empty():
		var au: Dictionary = B.daftar().filter(func(b: Dictionary) -> bool: return b.id == "aula")[0]
		var c: Dictionary = B.boleh_naik(au.no)
		if c.ok: tambah.call("Tukang menganggur dan Main Hall sudah bisa dinaikkan.", "bangun", au.no)
	if out.size() < 3: tambah.call(GS.quest_info().desc, "")
	return out

## Gaji, makan yang tidak tertutup gudang, dan perawatan bangunan untuk satu hari.
func _pengeluaran() -> int:
	var b: Dictionary = Sekte.murid.biaya_harian()
	var bekal := 0
	for id: String in Sekte.murid.PORSI: bekal += Sekte.kas.gudang(id) * Sekte.murid.PORSI[id]
	return b.gaji + maxi(0, b.porsi - bekal) * Sekte.murid.HARGA_PORSI + Sekte.bangunan.perawatan()

func _kotak(b: Button, isi: Control, warna := K.LINE) -> void:
	b.add_theme_stylebox_override("normal", K.box(K.INK3, warna, 2))
	b.add_theme_stylebox_override("hover", K.box(K.INK3, K.JADE, 2))
	b.add_theme_stylebox_override("disabled", K.box(K.INK, K.INK3, 2))
	isi.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
	b.add_child(isi)

func _baris_saran(x: Dictionary) -> Control:
	var l := K.para(x.t, 21)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if x.ke == "":
		l.add_theme_color_override("font_color", K.MUTED)
		return l
	var b := K.button("", func() -> void: _buka(x.ke, x.arg))
	b.custom_minimum_size.y = 78
	_kotak(b, l, K.GOLD)
	return b

func _kabar() -> Control:
	var s := ScrollContainer.new()
	s.size_flags_vertical = SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	var v := K.vbox(4)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	s.add_child(v)
	var isi: Array = Sekte.log_kabar.slice(-30)
	isi.reverse()
	if isi.is_empty(): v.add_child(K.para("Belum ada kabar.", 21, K.MUTED))
	for x: Dictionary in isi:
		var h := K.hbox(10)
		h.focus_mode = FOCUS_ALL      # daftar bisa digulung dengan papan tombol
		h.focus_entered.connect(h.queue_redraw)
		h.focus_exited.connect(h.queue_redraw)
		h.draw.connect(func() -> void: if h.has_focus(): h.draw_rect(Rect2(Vector2.ZERO, h.size), K.INK3))
		var t := K.label("Hari %d" % x.hari, 20, WARNA_KABAR.get(x.j, K.MUTED))
		t.custom_minimum_size.x = 92
		h.add_child(t)
		h.add_child(K.para(x.t, 20))
		v.add_child(h)
	return s

# ---------- pintu ----------
func _buka(k: String, arg_: Variant = null) -> void:
	_akhir = k
	ui.open(k, arg_, "sekte")

func _pintu(p: String) -> Button:
	var k := kunci(p)
	var b := K.button("", func() -> void: _buka(p))
	b.name = "pintu_" + p
	b.disabled = k != ""
	b.focus_mode = FOCUS_NONE if b.disabled else FOCUS_ALL
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.size_flags_vertical = SIZE_EXPAND_FILL
	var v := K.vbox(4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var g := K.pic(Art.tex(PINTU[p][1]), Vector2(120, 80))
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	if b.disabled: g.modulate = Color(0.3, 0.3, 0.38)
	v.add_child(g)
	for t: Label in [K.label(PINTU[p][0], 25, K.MUTED if b.disabled else K.PAPER), K.para(k if b.disabled else _ket(p), 20, MERAH if b.disabled else K.JADE)]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
	_kotak(b, v)
	return b

## Kenapa pintu ini belum bisa dibuka; "" = terbuka.
func kunci(p: String) -> String:
	var B: RefCounted = Sekte.bangunan
	match p:
		"benua", "samar", "buku": return ""
		"pasar": if Wil.ada(World.peta) and Wil.kota(World.peta): return ""
		"lapak": return "" if Wil.ada(World.peta) and Wil.kota(World.peta) or B.lv("pasar") > 0 else "Buka di kota mana pun"
	if not Sekte.berdiri: return "Sektemu belum berdiri"
	match p:
		"misi": return "" if Sekte.murid.jumlah() > 0 else "Belum ada murid yang bisa dikirim"
		"leluhur": return "" if B.lv("leluhur") > 0 else "Bangun Ancestral Hall dulu"
		"keluarga": return "" if B.lv("rumah_ketua") > 0 or Sekte.keluarga.menikah() or not Sekte.keluarga.calon().is_empty() or not Sekte.keluarga.anak().is_empty() else "Bangun Sect Master's House dulu"
		"bengkel": return "" if B.JALUR.values().any(func(id: String) -> bool: return B.lv(id) > 0) else "Bangun Alchemy Pavilion dulu"
		"dewa": return "" if Sekte.dewa.terbuka() else "Capai ranah Demigod dulu" if GS.realm() < Sekte.dewa.RANAH else "Bangun Temple of the Living God"
	return ""

func _ket(p: String) -> String:
	var B: RefCounted = Sekte.bangunan
	match p:
		"bangun": return "%d sedang dikerjakan" % B.s.antre.size() if B.s.antre else "Tukang menganggur"
		"bengkel": return "%d pesanan" % B.pesanan().size() if B.pesanan() else "Belum ada pesanan"
		"gudang": return "Sisa ruang %s" % K.num(Sekte.kas.ruang())
		"murid": return "%d calon menunggu" % Sekte.murid.calon().size() if Sekte.murid.calon() else "%d orang" % Sekte.murid.jumlah()
		"misi": return "%d sedang jalan" % Sekte.murid.misi_jalan().size() if Sekte.murid.misi_jalan() else "%d tersedia" % Sekte.murid.papan_misi().size()
		"pasar": return Wil.nama(World.peta) if Wil.ada(World.peta) and Wil.kota(World.peta) else "Kios dan karavan" if Sekte.berdiri else ""
		"lapak": return "Tawar-menawar sendiri"
		"buku": return "Untung %s" % K.num(maxi(0, Sekte.pasar.s.laba))
		"benua": return "%d daerah milikmu" % Sekte.wilayah.milik("kita").size()
		"faksi": return "%d kawan" % Sekte.faksi.kawan_kita().size()
		"perang": return "%d serangan datang" % Sekte.perang.ancaman().size() if Sekte.perang.ancaman() else "%d prajurit" % Sekte.perang.prajurit()
		"leluhur": return "%d papan nama" % Sekte.murid.almarhum().size()
		"keluarga": return "%d anak" % Sekte.keluarga.anak().size() if Sekte.keluarga.anak() else "Bersama " + Sekte.keluarga.nama_orang(Sekte.keluarga.pasangan()) if Sekte.keluarga.menikah() else "Belum menikah"
		"samar": return "Kini jadi " + Sekte.samar.topeng().nama if Sekte.samar.topeng() else Sekte.samar.gelar()
		"dewa": return "Iman %s" % K.num(Sekte.dewa.iman())
	return ""

# ---------- potongan bersama ----------
func _tab(t: String, grp: ButtonGroup, nyala: bool, cb: Callable, lebar := 170.0) -> Button:
	var b := K.button(t, cb)
	b.toggle_mode = true
	b.button_group = grp
	b.custom_minimum_size.x = lebar
	b.button_pressed = nyala
	b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
	b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
	return b

## Ulang rincian tanpa melepas fokus dari tombol yang barusan ditekan. Dicari di akhir bingkai: fokus baris bisa menyusun ulang rincian sekali lagi.
func _ulang(tombol: String) -> void:
	_select(sel)
	(func() -> void:
		var b := body.find_child(tombol, true, false) as Button
		if b: b.grab_focus()).call_deferred()

## Biaya atau bahan dalam dua lajur. tas = isi tas pemain ikut dihitung.
func _bahan(perlu: Dictionary, tas: bool) -> void:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 28)
	g.add_theme_constant_override("v_separation", 6)
	for k: String in perlu:
		var ada: int = Sekte.kas.isi() if k == "stone" else Sekte.kas.gudang(k) + (GS.item_count(k) if tas else 0)
		var h := K.hbox(10)
		h.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(K.pic(K.icon(k), Vector2(34, 34)))
		var l := K.label("Kas" if k == "stone" else _nama(k), 22)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(K.label("%s / %s" % [K.num(ada), K.num(perlu[k])], 22, K.JADE if ada >= perlu[k] else MERAH))
		g.add_child(h)
	detail.add_child(g)

## Baris pengatur: nama, tombol-tombol langkah [[teks, perubahan]], nilai di tengah.
func _setel(kunci_: String, nama_: String, nilai: String, langkah: Array, ubah: Callable) -> void:
	var h := K.hbox(8)
	var l := K.label(nama_, 23, K.MUTED)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(l)
	for i in langkah.size() + 1:
		if i == langkah.size() / 2:
			var v := K.label(nilai, 25)
			v.custom_minimum_size.x = 96
			v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			h.add_child(v)
		if i == langkah.size(): break
		var x: Array = langkah[i]
		var tombol := "%s_%d" % [kunci_, i]
		var b := K.button(x[0], func() -> void: ubah.call(x[1]); _ulang(tombol))
		b.name = tombol
		b.custom_minimum_size = Vector2(58, 46)
		b.add_theme_font_size_override("font_size", 21)
		h.add_child(b)
	detail.add_child(h)

func _nama(id: String) -> String: return "Spirit stone" if id == "stone" else D.ITEMS[id].name
func _satuan(v: float) -> String: return ("%.1f" % v).trim_suffix(".0").replace(".", ",")
