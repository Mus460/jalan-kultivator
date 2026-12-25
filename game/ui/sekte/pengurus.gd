extends "res://ui/sekte/sekte.gd"
## Layar pengurus: arah, bidang, usulan, aturan, laporan. arg = nama bagian atau "bidang:<id>".
## Pengaturan dibangkitkan dari SETEL dan KHUSUS tiap bidang; layar ini tidak mengenal satu pun namanya.
const BAGIAN := {"arah": "Arah", "bidang": "Bidang", "usulan": "Usulan", "aturan": "Aturan", "laporan": "Laporan"}
const NYALA := Color("1c4a45")
const ISI_TOMBOL := Vector2(16, 8)
const ARTI := {"dahulukan": "Bidang ini boleh mengerjakan dua kali lebih banyak dengan anggaran tiga kali lipat.", "henti": "Bidang ini libur dulu.", "arah": "Sekte memakai arah ini, termasuk semua pengaturannya."}
const PER := 15                    # sasaran atau murid yang ditampilkan sekaligus
var P: RefCounted = Sekte.pengurus
var bagian := "arah"
var gulung: ScrollContainer
var tab_ := {}
var _di := ""
var _yakin := ""                   # tombol yang menunggu ditekan sekali lagi
var _memilih := false              # sedang memilih kepala bidang
var _batas := PER
var _draf := {}                    # aturan yang sedang ditulis: {ke, jika, nilai, maka, isi}

func _pengurus() -> void:
	_frame(Vector2(1760, 1010), "Pengurus", "管")
	var h := K.hbox(10)
	body.add_child(h)
	var g := ButtonGroup.new()
	var mau: PackedStringArray = str(arg).split(":") if arg is String else PackedStringArray(["arah"])
	if BAGIAN.has(mau[0]): bagian = mau[0]
	for t: String in BAGIAN:
		tab_[t] = _tab(BAGIAN[t], g, t == bagian, func() -> void: _buka_bagian(t), 210.0)
		h.add_child(tab_[t])
	if mau.size() > 1: sel = maxi(0, P.BIDANG.find(mau[1]))
	_buka_bagian(bagian)
	if bagian == "arah": K.focus(detail.find_child("nyala", true, false))
	elif list == null: K.focus(tab_[bagian])

func _tempat_kini() -> Variant: return "bidang:" + P.BIDANG[sel] if bagian == "bidang" else bagian

## Esc di tengah memilih kepala atau menulis aturan hanya membatalkan itu. Panah kiri dari rincian kembali ke baris terpilih, bukan ke bidang lain yang kebetulan sejajar.
func _input(e: InputEvent) -> void:
	if list and e.is_action_pressed("ui_left", true):
		var f := get_viewport().gui_get_focus_owner()
		if f and detail.is_ancestor_of(f) and not _tombol_rincian().any(func(b: Button) -> bool: return b.global_position.x < f.global_position.x and absf(b.get_global_rect().get_center().y - f.get_global_rect().get_center().y) < 28.0):
			list.get_child(sel).grab_focus()
			get_viewport().set_input_as_handled()
			return
	if not e.is_action_pressed("menu") or not _memilih and _draf.is_empty(): return
	_memilih = false
	_draf = {}
	_ulang("kepala" if bagian == "bidang" else "tambah")
	get_viewport().set_input_as_handled()

func _buka_bagian(t: String) -> void:
	if t != bagian: sel = 0
	bagian = t
	_di = ""; _yakin = ""; _memilih = false; _draf = {}
	for c in body.get_children().slice(2): body.remove_child(c); c.queue_free()
	list = null
	rows = []
	if t in ["bidang", "laporan"]:
		_split()
		scroll.custom_minimum_size.x = 540
		var p := detail.get_parent()
		detail.free()
		_bungkus(p)
		_fill(call("_baris_" + t), "")
		for i in rows.size(): if t == "bidang" and P.s.macet.has(rows[i].id): list.get_child(i).get_child(0).get_child(1).get_child(1).add_theme_color_override("font_color", MERAH)
	else:
		_bungkus(body)
		call("_isi_" + t)
	_segar_tab()

func _bungkus(wadah: Node) -> void:
	gulung = ScrollContainer.new()
	gulung.size_flags_vertical = SIZE_EXPAND_FILL
	gulung.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gulung.follow_focus = true
	wadah.add_child(gulung)
	var m := MarginContainer.new()      # ruang untuk garis fokus dan batang gulir
	for x: Array in [["left", 7], ["right", 18], ["top", 7], ["bottom", 7]]: m.add_theme_constant_override("margin_" + x[0], x[1])
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	gulung.add_child(m)
	detail = K.vbox(14)
	m.add_child(detail)

func _segar_tab() -> void:
	_purse.text = "Kas %s" % K.num(Sekte.kas.isi())
	var n: int = P.usulan().size()
	tab_.usulan.text = "Usulan (%d)" % n if n > 0 else "Usulan"

## Isi ulang rincian. Tingginya ditahan sebingkai dan fokus tidak menggulung, jadi letak gulungan tidak berubah.
func _ulang(tombol: String) -> void:
	if tombol != _yakin: _yakin = ""
	var wadah := detail
	var g := gulung
	wadah.custom_minimum_size.y = wadah.size.y
	g.follow_focus = false
	if list:
		var r: Dictionary = call("_baris_" + bagian)[sel]
		var baris := list.get_child(sel).get_child(0)
		(baris.get_child(2) as Label).text = r.right
		(baris.get_child(2) as Label).add_theme_color_override("font_color", r.right_col)
		_select(sel)
	else:
		_clear_detail()
		call("_isi_" + bagian)
	_segar_tab()
	(func() -> void:
		var b := detail.find_child(tombol, true, false) as Button
		if b == null or b.disabled: b = (_tombol_rincian() + [tab_[bagian]])[0]
		b.grab_focus()).call_deferred()
	for i in 2: await get_tree().process_frame
	if not is_instance_valid(wadah) or not is_instance_valid(g): return
	wadah.custom_minimum_size.y = 0
	g.follow_focus = true

## Yang menghapus sesuatu perlu ditekan dua kali.
func _pasti(tombol: String, perlu: bool, cb: Callable) -> void:
	if perlu and _yakin != tombol: _yakin = tombol
	else:
		_yakin = ""
		cb.call()
	_ulang(tombol)

# ---------- potongan ----------
func _tombol(nama_: String, teks: String, nyala: bool, cb: Callable) -> Button:
	var b := K.button(teks, cb)
	b.name = nama_
	b.custom_minimum_size.x = 96
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 21)
	_polos(b)
	if nyala: for x: String in ["normal", "hover"]: b.add_theme_stylebox_override(x, K.box(NYALA, K.JADE, 3, ISI_TOMBOL))
	return b

## Hijau hanya untuk yang sedang terpilih.
func _polos(b: Button) -> void:
	for x: Array in [["normal", K.INK3, K.LINE], ["hover", K.INK3, K.JADE], ["pressed", NYALA, K.JADE], ["disabled", K.INK2, K.INK3]]: b.add_theme_stylebox_override(x[0], K.box(x[1], x[2], 2, ISI_TOMBOL))

## Pengatur angka: tombol besar untuk jari, yang sudah mentok diredupkan tapi tetap bisa difokus.
func _angka(h: Node, v: int, bawah: int, atas: int) -> void:
	for t: Button in h.find_children("*", "Button", false, false):
		t.custom_minimum_size = Vector2(76, 56)
		_polos(t)
		if v == (bawah if t.text.begins_with("-") else atas): t.add_theme_color_override("font_color", K.LINE)

func _mati(b: Button, mati: bool) -> Button:
	b.disabled = mati
	b.focus_mode = FOCUS_NONE if mati else FOCUS_ALL
	return b

## Kartu lebar berisi judul dan penjelasan.
func _kartu(wadah: Container, nama_: String, judul: String, isi: String, nyala: bool, cb: Callable, tinggi := 108.0) -> Button:
	var b := K.button("", cb)
	b.name = nama_
	b.custom_minimum_size.y = tinggi
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	var v := K.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(judul, 25, K.JADE if nyala else K.PAPER))
	if isi != "": v.add_child(K.para(isi, 20, K.GOLD if _yakin == nama_ else K.MUTED))
	_kotak(b, v, K.JADE if nyala else K.LINE)
	if nyala: b.add_theme_stylebox_override("normal", K.box(NYALA, K.JADE, 3))
	wadah.add_child(b)
	return b

func _kisi(wadah: Container, kolom: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = kolom
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	for x: String in ["h_separation", "v_separation"]: g.add_theme_constant_override(x, 10)
	wadah.add_child(g)
	return g

func _bingkai(wadah: Container, warna := K.LINE) -> HBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", K.box(K.INK2, warna, 2, Vector2(18, 12)))
	var h := K.hbox(14)
	p.add_child(h)
	wadah.add_child(p)
	return h

func _judul(t: String, wadah: Container = detail) -> void:
	var l := K.label(t, 28, K.GOLD, "judul")
	l.custom_minimum_size.y = 52      # jarak dari bagian di atasnya
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	wadah.add_child(l)

## Nama di kiri, tombol pilihan [[nilai, teks]] di kanan yang turun baris bila tidak muat.
func _opsi(wadah: Container, kunci_: String, nama_: Control, p: Array, kini: Variant, pilih: Callable) -> void:
	var h := K.hbox(12)
	nama_.size_flags_horizontal = SIZE_FILL
	nama_.custom_minimum_size.x = 270      # empat pilihan tugas murid muat sebaris
	h.add_child(nama_)
	var f := HFlowContainer.new()
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	for x: String in ["h_separation", "v_separation"]: f.add_theme_constant_override(x, 6)
	for i in p.size(): f.add_child(_tombol("%s_%d" % [kunci_, i], p[i][1], is_same(p[i][0], kini), func() -> void: pilih.call(p[i][0]); _ulang("%s_%d" % [kunci_, i])))
	h.add_child(f)
	wadah.add_child(h)

## Baris bacaan yang bisa difokus supaya daftar panjang tergulung dengan papan tombol.
func _baca(kiri: String, isi: String, kanan := "") -> void:
	var h := K.hbox(14)
	h.focus_mode = FOCUS_ALL
	h.focus_entered.connect(h.queue_redraw)
	h.focus_exited.connect(h.queue_redraw)
	h.draw.connect(func() -> void: if h.has_focus(): h.draw_rect(Rect2(Vector2.ZERO, h.size), K.INK3))
	if kiri != "":
		var l := K.label(kiri, 20, K.JADE)
		l.custom_minimum_size.x = 164
		h.add_child(l)
	h.add_child(K.para(isi, 21))
	if kanan != "": h.add_child(K.label(kanan, 21, K.GOLD))
	detail.add_child(h)

func _nama_b(b: String) -> String: return P.bidang(b).NAMA
func _ikon_b(b: String) -> Texture2D: return Art.tex(P.bidang(b).IKON) if Art.has(P.bidang(b).IKON) else K.icon(P.bidang(b).IKON)
func _biaya(n: int) -> String: return "%s spirit stone" % K.num(n) if n > 0 else "Tanpa biaya"

# ---------- arah ----------
func _isi_arah() -> void:
	var s: Dictionary = P.s
	var atas := K.hbox(14)
	detail.add_child(atas)
	_kartu(atas, "nyala", "Pengurus: %s" % ("NYALA" if s.nyala else "MATI"), "%d dari %d bidang bekerja tiap pagi. Tekan untuk mematikan." % [P.hitung("pengurus"), P.BIDANG.size()] if s.nyala else "Pilih satu arah, lalu tekan di sini. Sisanya jalan sendiri mulai besok pagi.", s.nyala, func() -> void:
		P.nyalakan(not s.nyala)
		_ulang("nyala"), 124.0)
	if not s.nyala: atas.get_child(0).add_theme_stylebox_override("normal", K.box(K.INK3, K.GOLD, 3))
	var kanan := _bingkai(atas)
	kanan.get_parent().size_flags_horizontal = SIZE_EXPAND_FILL
	var v := K.vbox(6)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	kanan.add_child(v)
	_opsi(v, "besar", K.para("Keputusan besar", 24), [[false, "Tanya aku dulu"], [true, "Serahkan"]], s.besar, func(x: bool) -> void: s.besar = x)
	v.add_child(K.para("Hal yang susah ditarik kembali, misalnya menyatakan perang.", 20, K.MUTED))
	_judul("Mau dibawa ke mana sektemu?")
	var g := _kisi(detail, 3)
	for a: String in P.Arah.ARAH:
		var x: Dictionary = P.Arah.ARAH[a]
		var nama_ := "arah_" + a
		_kartu(g, nama_, x.n, "%d pengaturanmu sendiri akan hilang. Tekan sekali lagi kalau yakin." % s.setel.size() if _yakin == nama_ else x.t, s.arah == a, func() -> void:
			_pasti(nama_, not s.setel.is_empty() and not _tersimpan(), func() -> void: P.pilih_arah(a)), 116.0)
	if P.arah() != s.arah: detail.add_child(K.para("Hari ini memakai arah %s karena ada aturan yang berlaku." % P.Arah.ARAH[P.arah()].n, 21, K.GOLD))
	var bawah := K.hbox(28)
	detail.add_child(bawah)
	var kiri := K.vbox(8)
	kiri.size_flags_horizontal = SIZE_EXPAND_FILL
	bawah.add_child(kiri)
	_judul("Racikanmu", kiri)
	kiri.add_child(K.para("Simpan semua pengaturanmu yang sekarang, lalu pakai lagi kapan saja.", 20, K.MUTED))
	for i in range(1, P.RACIKAN_MAKS + 1): _baris_racikan(kiri, i)
	var kerja := K.vbox(6)
	kerja.size_flags_horizontal = SIZE_EXPAND_FILL
	bawah.add_child(kerja)
	_judul("Yang baru dikerjakan", kerja)
	var baru: Array = P.laporan(Sekte.hari - 1)
	baru.reverse()
	if baru.is_empty(): kerja.add_child(K.para("Belum ada. Hasil kerja pengurus muncul di sini tiap pagi." if s.nyala else "Pengurus sedang mati.", 21, K.MUTED))
	else: kerja.add_child(K.para("%d pekerjaan sejak kemarin, habis %s spirit stone." % [baru.size(), K.num(baru.reduce(func(n: int, x: Dictionary) -> int: return n + x.biaya, 0))], 21, K.JADE))
	for x: Dictionary in baru.slice(0, 3): kerja.add_child(K.para("%s: %s" % [_nama_b(x.b), x.t], 20))
	if baru.size() > 3: kerja.add_child(_tombol("ke_laporan", "Lihat semuanya", false, func() -> void: _ke("laporan")))

func _ke(t: String) -> void:
	tab_[t].button_pressed = true
	_buka_bagian(t)
	if list == null: K.focus(tab_[t])

func _kini() -> Dictionary: return {"arah": P.s.arah, "besar": P.s.besar, "setel": P.s.setel, "aturan": P.s.aturan}
func _tersimpan() -> bool: return P.s.racikan.values().any(func(r: Dictionary) -> bool: return r == _kini())

func _baris_racikan(wadah: Container, i: int) -> void:
	var r: Dictionary = P.s.racikan.get(str(i), {})
	var h := K.hbox(10)
	var v := K.vbox(-2)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label("Racikan %d" % i, 23))
	var simpan := "simpan_%d" % i
	var pakai := "pakai_%d" % i
	v.add_child(K.para("Isi lamanya akan hilang." if _yakin == simpan else "Pengaturan sekarang akan hilang." if _yakin == pakai else "Masih kosong" if r.is_empty() else "Sedang dipakai" if r == _kini() else
		"%s, %d pengaturan sendiri, %d aturan" % [P.Arah.ARAH[r.arah].n, r.setel.size(), r.aturan.size()], 20, K.GOLD if _yakin in [simpan, pakai] else K.MUTED))
	h.add_child(v)
	h.add_child(_mati(_tombol(simpan, "Yakin?" if _yakin == simpan else "Simpan", false, func() -> void: _pasti(simpan, not r.is_empty(), func() -> void: P.simpan_racikan(i))), r == _kini()))
	h.add_child(_mati(_tombol(pakai, "Yakin?" if _yakin == pakai else "Pakai", false, func() -> void: _pasti(pakai, not _tersimpan(), func() -> void: P.pakai_racikan(i))), r.is_empty() or r == _kini()))
	wadah.add_child(h)

# ---------- bidang ----------
## Pilihan pemain atau arah sekte; P.nilai() bisa sedang ditimpa aturan darurat.
func _pilihan(b: String, x: Dictionary) -> Variant:
	var k: String = b + ":" + x.id
	return P.s.setel.get(k, P.Arah.ARAH[P.s.arah].setel.get(k, x.b))

func _baris_bidang() -> Array:
	return P.BIDANG.map(func(b: String) -> Dictionary:
		var t: int = _pilihan(b, P.UMUM[0])
		var tahan: bool = t > 0 and P.nilai(b, "_tingkat") == 0
		return {"id": b, "icon": _ikon_b(b), "name": _nama_b(b), "sub": P.s.macet.get(b, P.bidang(b).KET), "right": "Ditahan" if tahan else ["Mati", "Usul", "Jalan"][t], "right_col": MERAH if tahan else [K.MUTED, K.GOLD, K.JADE][t], "dim": t == 0})

func _detail_pengurus(id: String) -> void:
	if _di != bagian + id:
		_di = bagian + id
		_yakin = ""; _memilih = false; _batas = PER
		gulung.scroll_vertical = 0
	call("_rinci_" + bagian, id)

func _rinci_bidang(b: String) -> void:
	var B: RefCounted = P.bidang(b)
	if _memilih: return _pilih_kepala(b)
	var h := K.hbox(20)
	h.add_child(K.pic(_ikon_b(b), Vector2(96, 96)))
	var v := K.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(B.NAMA, 34, K.PAPER, "judul"))
	if B.KET != "": v.add_child(K.para(B.KET, 22, K.MUTED))
	h.add_child(v)
	detail.add_child(h)
	if P.s.macet.has(b): detail.add_child(K.para("Kendala: " + P.s.macet[b], 22, MERAH))
	if P.aktif(): _stat("Sisa jatah hari ini", "Mulai bekerja besok pagi" if P._sisa.is_empty() else "%d pekerjaan" % maxi(0, P.sisa(b)) + ("" if b in P.GRATIS else ", %s spirit stone" % K.num(P.dana(b))))
	if P.s.tabung.has(b): _stat("Ditabung untuk belanja yang lebih mahal", "%s spirit stone" % K.num(P.s.tabung[b]))
	var m: Dictionary = P.kepala(b)
	var k := K.hbox(12)
	k.add_child(K.para("Kepala bidang: %s. Sanggup %d pekerjaan sehari." % ["belum ada" if m.is_empty() else "%s, %s" % [m.nama, Sekte.murid.PANGKAT_NAMA[m.pangkat]], P.langkah(b)], 22))
	k.add_child(_mati(_tombol("kepala", "Pilih kepala" if m.is_empty() else "Ganti", false, func() -> void: _memilih = true; _batas = PER; gulung.scroll_vertical = 0; _ulang("batal")), Sekte.murid.jumlah() == 0))
	detail.add_child(k)
	_judul("Pengaturan")
	var ubah := false
	for x: Dictionary in P.setelan(b):
		_satu_setelan(b, x)
		ubah = ubah or P.diubah(b, x.id)
	if ubah: detail.add_child(_tombol("pulihkan", "Pulihkan semua ke bawaan arah %s" % P.Arah.ARAH[P.s.arah].n, false, func() -> void: P.pulihkan(b); _ulang("pulihkan")))
	if not B.KHUSUS.is_empty(): _khusus(b, B)

func _satu_setelan(b: String, x: Dictionary) -> void:
	var v: Variant = _pilihan(b, x)
	var beda: bool = P.diubah(b, x.id)
	var nama_: String = x.n + (" (diubah)" if beda else "")
	var warna: Color = K.GOLD if beda else K.PAPER
	var awal := detail.get_child_count()
	if x.j == "angka":
		var l: int = x.get("l", 1)
		var langkah := [["-%d" % l, -l], ["+%d" % l, l]]
		if x.maks - x.min >= l * 12: langkah = [["-%d" % (l * 5), -l * 5]] + langkah + [["+%d" % (l * 5), l * 5]]
		_setel("set_" + x.id, nama_, K.num(v), langkah, func(d: int) -> void: P.atur(b, x.id, clampi(v + d, x.min, x.maks)))
		var h := detail.get_child(-1)
		h.get_child(0).add_theme_color_override("font_color", warna)
		_angka(h, v, x.min, x.maks)
	else: _opsi(detail, "set_" + x.id, K.para(nama_, 23, warna), x.p if x.j == "pilih" else [[true, "Ya"], [false, "Tidak"]], v, func(n: Variant) -> void: P.atur(b, x.id, n))
	if x.get("t", "") != "": detail.add_child(K.para(x.t.replacen("sekian", K.num(v)) if x.j == "angka" else x.t, 20, K.MUTED))
	if not is_same(P.nilai(b, x.id), v): detail.add_child(K.para("Hari ini diganti sementara karena ada aturan yang berlaku.", 20, K.GOLD))
	var grup := K.vbox(2)      # penjelasan menempel ke pengaturannya
	for c in detail.get_children().slice(awal): c.reparent(grup, false)
	detail.add_child(grup)

func _khusus(b: String, B: RefCounted) -> void:
	var X: Dictionary = B.KHUSUS
	var semua: Array = B.sasaran()
	_judul(X.n + ", satu per satu")
	if semua.is_empty():
		detail.add_child(K.para("Belum ada yang bisa diatur satu per satu.", 21, K.MUTED))
		return
	var beda: int = semua.filter(func(x: Dictionary) -> bool: return not is_same(P.khusus(b, x.id), X.b)).size()
	var h := _bingkai(detail, K.JADE_DK)
	var f := K.vbox(4)
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(f)
	_opsi(f, "samakan", K.para("Samakan semua", 23), range(X.p.size()).map(func(i: int) -> Array: return [i, "Yakin?" if _yakin == "samakan_%d" % i else X.p[i][1]]), null, func(i: int) -> void:
		if beda > 0 and _yakin != "samakan_%d" % i: _yakin = "samakan_%d" % i
		else: _yakin = ""; P.samakan(b, X.p[i][0]))
	f.add_child(K.para("%d dari %d kamu ubah sendiri." % [beda, semua.size()] if beda > 0 else "Boleh dilewati. Belum ada yang kamu ubah.", 20, K.MUTED))
	for i in mini(_batas, semua.size()):
		var x: Dictionary = semua[i]
		var v := K.vbox(0)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(K.para(x.nama, 22))
		if x.get("ket", "") != "": v.add_child(K.para(x.ket, 20, K.MUTED))
		_opsi(detail, "khusus_%d" % i, v, X.p, P.khusus(b, x.id), func(n: Variant) -> void: P.atur_khusus(b, x.id, n))
	_lagi(semua.size())

## Ratusan baris tidak dibuat sekaligus supaya tiap tekan tetap ringan.
func _lagi(n: int) -> void: if n > _batas: detail.add_child(_tombol("lagi", "Tampilkan %d lagi" % mini(PER, n - _batas), false, func() -> void: _batas += PER; _ulang("lagi")))

func _pilih_kepala(b: String) -> void:
	detail.add_child(K.label("Pilih kepala bidang %s" % _nama_b(b), 34, K.PAPER, "judul"))
	detail.add_child(K.para("Makin tinggi pangkatnya, makin banyak yang selesai sehari. Satu orang cuma bisa memimpin satu bidang, dan tugasnya yang lain tetap jalan.", 22, K.MUTED))
	var pilih := func(no: int) -> void:
		if no >= 0 and P.angkat(b, no): Sfx.play("pickup")
		_memilih = false
		gulung.scroll_vertical = 0
		_ulang("kepala")
	var h := K.hbox(10)
	h.add_child(_tombol("batal", "Batal", false, pilih.bind(-1)))
	if not P.kepala(b).is_empty(): h.add_child(_tombol("kosongkan", "Tanpa kepala", false, func() -> void: P.angkat(b, -1); pilih.call(-1)))
	detail.add_child(h)
	var orang: Array = Sekte.murid.semua().duplicate()
	orang.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return P.PANGKAT.find(x.pangkat) > P.PANGKAT.find(y.pangkat) if x.pangkat != y.pangkat else x.tahap > y.tahap if x.tahap != y.tahap else x.no < y.no)
	var g := _kisi(detail, 2)
	for m: Dictionary in orang.slice(0, _batas):
		var kini: Variant = P.s.kepala.find_key(m.no)
		_kartu(g, "m_%d" % m.no, m.nama, Sekte.murid.PANGKAT_NAMA[m.pangkat] + (", sekarang memimpin %s" % _nama_b(kini) if kini != null else ""), kini == b, pilih.bind(m.no), 78.0)
	_lagi(orang.size())

# ---------- usulan ----------
func _isi_usulan() -> void:
	var semua: Array = P.usulan()
	if semua.is_empty():
		detail.add_child(K.para("Tidak ada usulan yang menunggu." if P.aktif() else "Pengurus sedang mati, jadi tidak ada usulan baru. Nyalakan di bagian Arah.", 26, K.MUTED))
		detail.add_child(K.para("Usulan datang dari bidang yang cara kerjanya \"Usul dulu\", dan dari keputusan besar kalau kamu mau ditanya dulu.", 22, K.MUTED))
		return
	var bisa: Array = semua.filter(func(u: Dictionary) -> bool: return P.bidang(u.b).boleh(u.aksi).ok)
	var h := K.hbox(14)
	h.add_child(K.para("Kas sekte %s spirit stone. Usulan yang dibiarkan %d hari gugur sendiri." % [K.num(Sekte.kas.isi()), P.USULAN_HARI], 22, K.MUTED))
	h.add_child(_mati(_tombol("semua", "Setujui semua (%d), %s" % [bisa.size(), _biaya(bisa.reduce(func(n: int, u: Dictionary) -> int: return n + u.biaya, 0)).to_lower()], false, func() -> void:
		var jadi: int = bisa.filter(func(u: Dictionary) -> bool: return P.setujui(u.no).ok).size()
		Bus.toast.emit("%d usulan dikerjakan" % jadi + ("" if jadi == bisa.size() else ", %d ternyata tidak bisa lagi" % (bisa.size() - jadi)))
		_ulang("semua")), bisa.is_empty()))
	detail.add_child(h)
	for i in semua.size():
		var u: Dictionary = semua[i]
		var c: Dictionary = P.bidang(u.b).boleh(u.aksi)
		var k := _bingkai(detail, K.GOLD if c.ok else K.LINE)
		k.add_child(K.pic(_ikon_b(u.b), Vector2(64, 64)))
		var v := K.vbox(0)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		v.add_child(K.para(u.t, 24))
		v.add_child(K.para("%s, %s. %s." % [_nama_b(u.b), "hari ini" if u.hari >= Sekte.hari else "%d hari lalu" % (Sekte.hari - u.hari), _biaya(u.biaya)], 20, K.JADE))
		if not c.ok: v.add_child(K.para("Belum bisa: %s." % str(c.why).trim_suffix("."), 20, MERAH))
		k.add_child(v)
		k.add_child(_mati(_tombol("ya_%d" % i, "Setujui", c.ok, func() -> void:
			var jadi: Dictionary = P.setujui(u.no)
			Sfx.play("quest_done" if jadi.ok else "denied")
			if not jadi.ok: Bus.toast.emit(jadi.why)
			_ulang("ya_%d" % mini(i, P.usulan().size() - 1))), not c.ok))
		k.add_child(_tombol("tidak_%d" % i, "Tolak", false, func() -> void: P.tolak(u.no); _ulang("tidak_%d" % mini(i, P.usulan().size() - 1))))

# ---------- aturan ----------
func _syarat(j: String, n: int) -> String: return P.JIKA[j][0] % n if P.JIKA[j][2] > 0 else P.JIKA[j][0]
func _akibat(maka: String, isi: String) -> String: return "%s %s" % [P.MAKA[maka], P.Arah.ARAH[isi].n if maka == "arah" else _nama_b(isi)]
func _kalimat(jika: String, n: int, maka: String, isi: String) -> String: return "Kalau %s, maka %s." % [_syarat(jika, n).to_lower(), _akibat(maka, isi).to_lower()]

func _isi_aturan() -> void:
	if not _draf.is_empty(): return _tulis()
	detail.add_child(K.para("Diperiksa tiap pagi. Selama syaratnya terpenuhi, akibatnya menimpa pengaturanmu untuk sementara. Kalau dua aturan memilih arah berbeda, yang di atas menang.", 22, K.MUTED))
	var A: Array = P.s.aturan
	for i in A.size():
		var a: Dictionary = A[i]
		var ya: bool = P.berlaku(a)
		var m: PackedStringArray = a.maka.split(":")
		var h := _bingkai(detail, K.JADE if ya else K.LINE)
		var v := K.vbox(0)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		v.add_child(K.para(_kalimat(a.jika, a.nilai, m[0], m[1]), 24))
		v.add_child(K.label("Belum terpenuhi" if not ya else "Sedang berlaku" if P.aktif() else "Syaratnya terpenuhi, tapi pengurus sedang mati", 20, K.JADE if ya else K.MUTED))
		h.add_child(v)
		for x: Array in [["naik", "Naik", -1], ["turun", "Turun", 1]]:
			var ke: int = i + x[2]
			h.add_child(_mati(_tombol("%s_%d" % [x[0], i], x[1], false, func() -> void:
				var b: Dictionary = A[ke]
				P.tulis_aturan(ke, a)
				P.tulis_aturan(i, b)
				_ulang("%s_%d" % ["turun" if ke == 0 else "naik" if ke == A.size() - 1 else x[0], ke])), ke < 0 or ke >= A.size()))
		h.add_child(_tombol("ubah_%d" % i, "Ubah", false, func() -> void: _draf = {"ke": i, "jika": a.jika, "nilai": a.nilai, "maka": m[0], "isi": m[1]}; _ulang("batal")))
		var hapus := "hapus_%d" % i
		h.add_child(_tombol(hapus, "Yakin?" if _yakin == hapus else "Hapus", false, func() -> void: _pasti(hapus, true, func() -> void: P.hapus_aturan(i))))
	var penuh: bool = A.size() >= P.ATURAN_MAKS
	detail.add_child(_mati(_tombol("tambah", "Sudah %d aturan. Hapus satu dulu kalau mau menambah" % A.size() if penuh else "Tambah aturan", false, func() -> void:
		_draf = {"ke": -1, "jika": P.JIKA.keys()[0], "nilai": P.JIKA.values()[0][1], "maka": P.MAKA.keys()[0], "isi": P.BIDANG[0]}
		_ulang("batal")), penuh))

func _tulis() -> void:
	var d := _draf
	var h := K.hbox(12)
	h.add_child(K.para(_kalimat(d.jika, d.nilai, d.maka, d.isi), 28, K.GOLD))
	h.add_child(_tombol("batal", "Batal", false, func() -> void: _draf = {}; _ulang("tambah")))
	h.add_child(K.button("Simpan", func() -> void:
		P.tulis_aturan(d.ke, {"jika": d.jika, "nilai": d.nilai, "maka": "%s:%s" % [d.maka, d.isi]})
		var ke: int = d.ke if d.ke >= 0 else P.s.aturan.size() - 1
		_draf = {}
		_ulang("ubah_%d" % ke), true))
	h.get_child(-1).name = "simpan"
	detail.add_child(h)
	_judul("Kalau")
	var g := _kisi(detail, 2)
	for j: String in P.JIKA:
		_lebar(g, _tombol("jika_" + j, _syarat(j, d.nilai if j == d.jika else P.JIKA[j][1]), j == d.jika, func() -> void:
			if j != d.jika: d.nilai = P.JIKA[j][1]
			d.jika = j
			_ulang("jika_" + j)))
	var x: Array = P.JIKA[d.jika]
	if x[2] > 0:
		_setel("angka", "Batasnya", str(d.nilai), [["-%d" % (x[2] * 5), -x[2] * 5], ["-%d" % x[2], -x[2]], ["+%d" % x[2], x[2]], ["+%d" % (x[2] * 5), x[2] * 5]], func(n: int) -> void: d.nilai = clampi(d.nilai + n, 0, x[3]))
		_angka(detail.get_child(-1), d.nilai, 0, x[3])
	_judul("Maka")
	g = _kisi(detail, 3)
	for m: String in P.MAKA:
		_lebar(g, _tombol("maka_" + m, P.MAKA[m], m == d.maka, func() -> void:
			if (m == "arah") != (d.maka == "arah"): d.isi = P.Arah.ARAH.keys()[0] if m == "arah" else P.BIDANG[0]
			d.maka = m
			_ulang("maka_" + m)))
	detail.add_child(K.para(ARTI[d.maka] + " Kembali seperti semula begitu syaratnya tidak terpenuhi lagi.", 20, K.MUTED))
	g = _kisi(detail, 6)
	for t: String in (P.Arah.ARAH.keys() if d.maka == "arah" else P.BIDANG):
		_lebar(g, _tombol("isi_" + t, P.Arah.ARAH[t].n if d.maka == "arah" else _nama_b(t), t == d.isi, func() -> void: d.isi = t; _ulang("isi_" + t)))

func _lebar(wadah: Container, b: Button) -> void:
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	wadah.add_child(b)

# ---------- laporan ----------
func _baris_laporan() -> Array:
	var L: Array = P.laporan()
	var baris := func(id: String, nama_: String, ikon: Variant, isi: Array) -> Dictionary:
		return {"id": id, "icon": ikon, "name": nama_, "sub": "%d pekerjaan" % isi.size() if isi else "Belum ada catatan", "right": K.num(isi.reduce(func(n: int, x: Dictionary) -> int: return n + x.biaya, 0)) if isi else "", "right_col": K.GOLD, "dim": isi.is_empty()}
	var kurang: int = P.dicari().size()
	return [baris.call("", "Semua bidang", "kertas", L), {"id": "minta", "icon": "kayu", "name": "Permintaan bahan", "sub": "%d macam masih kurang" % kurang if kurang > 0 else "Tidak ada yang kurang", "right": "", "right_col": K.GOLD}] \
		+ P.BIDANG.map(func(b: String) -> Dictionary: return baris.call(b, _nama_b(b), _ikon_b(b), L.filter(func(x: Dictionary) -> bool: return x.b == b)))

func _rinci_laporan(id: String) -> void:
	if id == "minta": return _aliran()
	detail.add_child(K.label("Catatan %s" % ("semua bidang" if id == "" else _nama_b(id)), 34, K.PAPER, "judul"))
	if P.s.macet.has(id): detail.add_child(K.para("Kendala: " + P.s.macet[id], 22, MERAH))
	var minta: Dictionary = P.s.minta.get(id, {})
	if minta: detail.add_child(K.para("Menunggu %s." % ", ".join(minta.keys().map(func(x: String) -> String: return "%s %s" % [K.num(minta[x]), _nama(x)])), 22, K.GOLD))
	var L: Array = P.laporan().filter(func(x: Dictionary) -> bool: return id == "" or x.b == id)
	L.reverse()
	if L.is_empty(): detail.add_child(K.para("Belum ada yang dikerjakan." if P.aktif() else "Belum ada catatan. Pengurus sedang mati.", 23, K.MUTED))
	var hari := -1
	for x: Dictionary in L:
		if x.hari != hari:
			hari = x.hari
			var sehari: Array = L.filter(func(y: Dictionary) -> bool: return y.hari == hari)
			_judul("Hari %d: %d pekerjaan, %s" % [hari, sehari.size(), _biaya(sehari.reduce(func(n: int, y: Dictionary) -> int: return n + y.biaya, 0)).to_lower()])
		_baca(_nama_b(x.b) if id == "" else "", x.t, K.num(x.biaya) if x.biaya > 0 else "")

## Siapa meminta apa, yang sudah ada, dan yang masih kurang.
func _aliran() -> void:
	detail.add_child(K.label("Permintaan bahan", 34, K.PAPER, "judul"))
	detail.add_child(K.para("Bidang yang kekurangan bahan mencatatnya di sini. Bengkel, misi murid, dan pedagang lalu berusaha memenuhinya.", 22, K.MUTED))
	var butuh := {}
	for b: String in P.s.minta: for id: String in P.s.minta[b]: butuh.get_or_add(id, []).append("%s %s" % [_nama_b(b), K.num(P.s.minta[b][id])])
	if butuh.is_empty(): detail.add_child(K.para("Tidak ada yang sedang menunggu bahan.", 23, K.JADE))
	var kurang: Dictionary = P.dicari()
	for id: String in butuh:
		_baca("", "Diminta %s. Di gudang ada %s." % [", ".join(butuh[id]), K.num(Sekte.kas.gudang(id))])
		var h := detail.get_child(-1)
		var v := K.vbox(0)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		v.add_child(K.label(_nama(id), 23))
		h.get_child(0).add_theme_color_override("font_color", K.MUTED)
		h.get_child(0).reparent(v)
		h.add_child(K.pic(K.icon(id), Vector2(48, 48)))
		h.add_child(v)
		h.add_child(K.label("kurang %s" % K.num(kurang[id]) if kurang.has(id) else "cukup", 23, MERAH if kurang.has(id) else K.JADE))
