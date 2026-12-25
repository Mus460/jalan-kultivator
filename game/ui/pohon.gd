extends "res://ui/panels.gd"
## Pohon jurus "Dao Tree". Kanvas satu _draw di kiri, uraian di kanan, petak jurus dan senjata di bawah. Aturannya di GS.dao. arg = id simpul atau id cabang.
const AKTIF := "res://logic/jurus/aktif.gd"
const SENJATA := "res://logic/jurus/senjata.gd"
const MERAH := Color("ff8a70")
const SEBUT := {"api": "Api", "es": "Es", "petir": "Petir", "angin": "Angin", "tanah": "Tanah", "pedang": "Pedang", "golok": "Golok", "tombak": "Tombak", "palu": "Palu", "kipas": "Kipas",
	"busur": "Busur", "belati": "Belati", "kecapi": "Kecapi", "tubuh": "Tubuh", "langkah": "Langkah", "qi": "Qi", "sukma": "Sukma", "ikatan": "Ikatan", "gabungan": "Gabungan"}
const JENIS := {"kecil": "Simpul kecil", "besar": "Simpul besar", "jurus": "Jurus baru", "dao": "Dao", "inti": "Awal"}
const JARI := {"kecil": 19.0, "besar": 26.0, "jurus": 31.0, "dao": 40.0, "inti": 0.0}
const PANGKAL := 290.0        # gelang pertama di 410: delapan belas pangkal cabang muat sekali lihat
const RENGGANG := 60.0        # jarak terkecil antar simpul segelang
const LATAR := Color("0b0d17")
const SISA := 260.0           # pohon digambar selebar ini di luar layar, supaya geseran pendek tidak menggambar ulang
const ZOOM_MIN := 0.15
const ZOOM_MAX := 1.8
## Aksara di dalam simpul: aksi pemicunya, atau angka yang dinaikkannya.
const AKSARA := {"ledak": "爆", "peluru": "矢", "petir": "雷", "medan": "域", "status": "咒", "sebar": "散", "pulih": "癒", "perisai": "盾", "tumpuk": "疊", "habiskan": "放", "kuat": "強", "kebal": "金", "kurangi_jeda": "速", "rapal": "訣",
	"tarik": "引", "dorong": "推", "bayangan": "影", "panggil": "召", "teleport": "閃", "lompat_waktu": "時", "eksekusi": "斬", "kutuk": "毒", "tukar": "換", "pantulkan": "反", "jatuhkan": "寶", "ulang_tebas": "連",
	"serang": "攻", "darah": "血", "qi": "氣", "tahan": "守", "laju": "疾", "krit": "銳", "krit_daya": "銳", "pulih_darah": "生", "pulih_qi": "泉", "serap": "吸", "jeda": "速", "ongkos": "省", "hindar_jeda": "避", "hindar_jauh": "避", "lari": "行",
	"terbang_ongkos": "飛", "xp": "悟", "untung_jatuhan": "福", "murid_daya": "徒", "pendamping_daya": "友", "semedi": "禪", "bentuk": "形", "larang": "禁", "jurus": "術", "dao": "道",
	"daya": "攻", "luas": "廣", "lama": "久", "jangkau": "長", "ke": "破", "dari": "背"}

var dao: Object
var simpul: Dictionary
var cabang: Dictionary
var at := {}                  # id -> letak di dunia pohon
var kanvas: Control
var gbr: Node2D              # pohonnya; menggeser dan memperbesar cukup memindahkan gambar yang sudah jadi
var nyala: Control            # lapisan yang berdenyut dan nama cabang, digambar tiap bingkai
var _kotor := true
var _lihat0 := Vector2.ZERO   # pandangan saat gbr terakhir digambar
var _zoom0 := 1.0
var kaki: VBoxContainer
var bilah: HBoxContainer
var alat: VBoxContainer
var poin_: Label
var mode := "ikhtisar"        # ikhtisar | simpul | cabang | cari | susunan | ulang | petak | senjata
var pilih := ""
var saring := ""              # cabang yang disorot
var cocok := {}               # hasil pencarian
var lihat := Vector2.ZERO     # titik dunia di tengah kanvas
var zoom := 0.8
var petak_ := 0
var _ke := Vector2.ZERO
var _ke_zoom := 0.8
var _terbang := false
var _harga := {}              # id -> poin sampai ke sana, INF bila tertutup
var _asal := {}               # id -> simpul yang harus dibuka lebih dulu
var _langkah := {}            # id -> berapa simpul lagi
var _bisa := {}               # simpul yang bisa dibuka sekarang
var _saran: Array = []
var _jalur := {}
var _tunjuk := ""             # simpul di bawah tetikus
var _dari := Vector2.INF      # titik tekan terakhir
var _seret := false
var _jari := {}
var _cubit := false
var _aks := {}
var _ikon := {}
var _awal := true             # belum disentuh: pandangan ikut ukuran kanvas

func _tempat_kini() -> Variant: return pilih if pilih != "" else saring

func _pohon() -> void:
	if dao == null: dao = GS.get("dao")
	simpul = dao.simpul()
	cabang = dao.cabang()
	_letakkan()
	_frame(Vector2(1800, 1000), "Dao Tree", "道")
	frame.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 22)
	body.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 32)
	body.add_theme_constant_override("separation", 14)
	for i in [2, 3, 4]: head.get_child(i).hide()
	poin_ = K.label("", 27, K.GOLD)
	head.add_child(poin_)
	kotak_cari = LineEdit.new()
	kotak_cari.placeholder_text = "Cari: racun, perisai, petir"
	kotak_cari.max_length = 24
	kotak_cari.clear_button_enabled = true
	kotak_cari.custom_minimum_size = Vector2(200, 50)
	kotak_cari.size_flags_horizontal = SIZE_EXPAND_FILL
	kotak_cari.size_flags_vertical = SIZE_SHRINK_CENTER
	kotak_cari.add_theme_color_override("font_color", K.PAPER)
	kotak_cari.add_theme_color_override("font_placeholder_color", K.MUTED)
	kotak_cari.add_theme_stylebox_override("normal", K.box(K.INK, K.LINE, 2, Vector2(12, 4)))
	kotak_cari.add_theme_stylebox_override("focus", K.box(Color.TRANSPARENT, K.PAPER, 3, Vector2(12, 4)))
	kotak_cari.text_changed.connect(_cari)
	kotak_cari.text_submitted.connect(func(_t: String) -> void: if not cocok.is_empty(): _pilih(cocok.keys()[0], true); K.focus(kanvas))
	head.add_child(kotak_cari)
	head.add_child(K.button("Cabang", func() -> void: _ganti("cabang")))
	head.move_child(head.get_child(5), -1)      # tombol tutup tetap di ujung
	var h := K.hbox(18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(h)
	var kiri := K.vbox(10)
	kiri.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(kiri)
	kanvas = Control.new()
	kanvas.size_flags_vertical = SIZE_EXPAND_FILL
	kanvas.clip_contents = true
	kanvas.focus_mode = FOCUS_ALL
	kanvas.draw.connect(func() -> void:
		kanvas.draw_rect(Rect2(Vector2.ZERO, kanvas.size), LATAR)
		if Art.has("dao_latar"): kanvas.draw_texture_rect(Art.tex("dao_latar"), Rect2(Vector2.ZERO, kanvas.size), true, Color(0.4, 0.4, 0.45)))
	kanvas.gui_input.connect(_di_kanvas)
	kanvas.resized.connect(func() -> void:
		if _awal: _pusat(); lihat = _ke; zoom = _ke_zoom
		_kotor = true)
	kanvas.mouse_exited.connect(func() -> void: _tunjuk = "")
	kiri.add_child(kanvas)
	gbr = Node2D.new()      # bukan Control: mengubah scale-nya akan menggambar ulang semuanya
	gbr.draw.connect(_gambar)
	kanvas.add_child(gbr)
	nyala = Control.new()
	nyala.set_anchors_preset(PRESET_FULL_RECT)
	nyala.mouse_filter = MOUSE_FILTER_IGNORE
	nyala.draw.connect(_gambar_nyala)
	kanvas.add_child(nyala)
	alat = K.vbox(8)
	alat.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 12)
	alat.grow_horizontal = GROW_DIRECTION_BEGIN
	for x: Array in [["+", func() -> void: _perbesar(1.35)], ["-", func() -> void: _perbesar(1.0 / 1.35)], ["Pusat", _pusat]]:
		var b := K.button(x[0], x[1])
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = Vector2(92, 52)
		b.focus_mode = FOCUS_NONE      # papan tik memakai + - Home
		alat.add_child(b)
	kanvas.add_child(alat)
	bilah = K.hbox(10)
	kiri.add_child(bilah)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = 500 if size.x > 1700.0 else 430
	p.add_theme_stylebox_override("panel", K.box(K.INK2, K.JADE_DK, 2, Vector2(20, 18)))
	h.add_child(p)
	var v := K.vbox(12)
	p.add_child(v)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_right", 14)
	for s: String in ["left", "top", "bottom"]: m.add_theme_constant_override("margin_" + s, 6)
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(m)
	detail = K.vbox(12)
	m.add_child(detail)
	kaki = K.vbox(10)
	v.add_child(kaki)
	_hitung()
	_awal = not (arg is String and arg != "")
	if arg is String and simpul.has(arg) and arg != "inti":
		_pilih(arg, true)
	elif arg is String and cabang.has(arg): _sorot(arg)
	else:
		_segar()
		_pusat()
	lihat = _ke; zoom = _ke_zoom; _terbang = false
	K.focus(kanvas)

## Lajur dan gelang dari data; simpul segelang yang terlalu rapat dijarangkan di dalam sektornya sendiri. Gabungan di dua gelang terluar, sudutnya dari mesin.
func _letakkan() -> void:
	var gelang := {}
	var luar := []
	for id: String in simpul:
		var s: Dictionary = simpul[id]
		at[id] = Vector2.ZERO
		if s.cabang == "gabungan": luar.append([s.pos.angle(), id])
		elif id != "inti":
			at[id] = Vector2.from_angle(cabang[s.cabang].sudut + s.at.x * PI / 86.4) * (PANGKAL + 120.0 * s.at.y)
			gelang.get_or_add("%s/%d" % [s.cabang, s.at.y], []).append(id)
	luar.sort()
	for i in luar.size(): at[luar[i][1]] = Vector2.from_angle(luar[i][0]) * (2200.0 + 130.0 * (i % 2))
	for g: Array in gelang.values():
		g.sort_custom(func(a: String, b: String) -> bool: return simpul[a].at.x < simpul[b].at.x)
		var r: float = at[g[0]].length()
		var tengah: float = cabang[simpul[g[0]].cabang].sudut
		var tepi := PI / 18.0 * 0.97 - 22.0 / r
		var jarak := minf(RENGGANG / r, tepi * 2.0 / maxf(1.0, g.size() - 1.0))
		var sudut: Array = g.map(func(id: String) -> float: return clampf(angle_difference(tengah, at[id].angle()), -tepi, tepi))
		for i in range(1, g.size()): sudut[i] = maxf(sudut[i], sudut[i - 1] + jarak)
		var lebih: float = maxf(0.0, sudut[-1] - tepi)
		var pinggir := tepi
		for i in range(g.size() - 1, -1, -1):
			if lebih > 0.0: sudut[i] = minf(sudut[i], pinggir)
			pinggir = sudut[i] - jarak
			at[g[i]] = Vector2.from_angle(tengah + sudut[i]) * (r + (0.0 if jarak * r > 50.0 else 27.0 if i % 2 else -27.0))      # masih sesak: dua lapis berselang-seling

# ---------- keadaan pohon ----------
## Poin termurah ke tiap simpul dari yang sudah terbuka, untuk jalan yang disorot dan peredupan.
func _hitung() -> void:
	_harga = {"inti": 0}
	_asal = {}
	_langkah = {"inti": 0}
	_bisa = {}
	var grup := {}
	for id: String in dao.semua_punya():
		_harga[id] = 0
		_langkah[id] = 0
		if simpul[id].grup != "": grup[simpul[id].grup] = id
	var berubah := true
	while berubah:
		berubah = false
		for id: String in simpul:
			var s: Dictionary = simpul[id]
			if _langkah.get(id, 1) == 0 or grup.has(s.grup): continue
			var murah := {}      # gabungan meminta satu simpul dari tiap cabang asalnya, yang lain cukup satu
			for d: String in s.dari:
				var k: String = simpul[d].cabang if s.cabang == "gabungan" and simpul.has(d) else ""
				if not murah.has(k) or _harga.get(d, INF) < _harga.get(murah[k], INF): murah[k] = d
			var n := 0.0
			var l := 0
			for d: String in murah.values(): n += _harga.get(d, INF); l = maxi(l, _langkah.get(d, 99))
			if murah.is_empty() or n + dao.harga(id) >= _harga.get(id, INF): continue
			_harga[id] = n + dao.harga(id)
			_langkah[id] = l + 1
			_asal[id] = murah.values()
			berubah = true
	for id: String in simpul: if id != "inti" and dao.boleh(id).ok: _bisa[id] = true
	_saran = dao.saran()

## Simpul yang masih harus dibuka sampai ke id, termasuk id.
func jalan(id: String) -> Dictionary:
	var out := {}
	if _harga.get(id, INF) == INF: return out
	var antre := [id]
	while antre:
		var x: String = antre.pop_back()
		if out.has(x) or _langkah.get(x, 0) == 0: continue
		out[x] = true
		antre.append_array(_asal[x])
	return out

func biaya(j: Dictionary) -> int: return j.keys().reduce(func(n: int, id: String) -> int: return n + dao.harga(id), 0)

func _segar() -> void:
	_hitung()
	_jalur = jalan(pilih) if pilih != "" else {}
	poin_.text = "%d poin" % dao.poin()
	poin_.add_theme_color_override("font_color", K.GOLD if dao.poin() > 0 else K.MUTED)
	_isi_bilah()
	_ganti(mode)

func _pilih(id: String, terbang := false) -> void:
	pilih = id
	_awal = false
	_jalur = jalan(id)
	if terbang:      # seluruh jalannya masuk bingkai, tapi tidak sampai terlalu kecil untuk dibaca
		var r := Rect2(at[id], Vector2.ZERO)
		for x: String in _jalur: r = r.expand(at[x])
		var z := minf(kanvas.size.x / (r.size.x + 260.0), kanvas.size.y / (r.size.y + 260.0))
		if z < 0.4: _terbangkan(at[id].move_toward(r.get_center(), kanvas.size.y * 0.25 / 0.75), 0.75)
		else: _terbangkan(r.get_center(), minf(z, 1.0))
	_ganti("simpul")

func _sorot(c: String) -> void:
	saring = c
	_awal = false
	pilih = ""
	_jalur = {}
	if c == "": _pusat()
	elif c == "gabungan": _terbangkan(Vector2.ZERO, ZOOM_MIN)
	else: _terbangkan(Vector2.from_angle(cabang[c].sudut) * 700.0, 0.8)
	_ganti("ikhtisar" if c == "" else "cabang")

func _cari(t: String) -> void:
	cocok = {}
	t = t.strip_edges().to_lower()
	if t != "":
		for id: String in simpul:
			var s: Dictionary = simpul[id]
			if id != "inti" and t in ("%s %s %s %s" % [s.n, s.t, SEBUT.get(s.cabang, ""), cabang[s.cabang].n]).to_lower(): cocok[id] = true
	pilih = ""
	_jalur = {}
	_awal = false
	if cocok:      # semua yang cocok masuk bingkai
		var r := Rect2(at[cocok.keys()[0]], Vector2.ZERO)
		for id: String in cocok: r = r.expand(at[id])
		_terbangkan(r.get_center(), minf(1.0, minf(kanvas.size.x / (r.size.x + 300.0), kanvas.size.y / (r.size.y + 300.0))))
	_ganti("ikhtisar" if t == "" else "cari")

func _pusat() -> void:
	saring = ""
	if dao.semua_punya().is_empty() or _saran.is_empty(): _terbangkan(Vector2.ZERO, clampf((kanvas.size.y if kanvas.size.y > 10.0 else size.y - 260.0) / 900.0, 0.45, 1.1))
	else: _terbangkan(at[_saran[0]], 1.0)

func _buka_jalan(id: String) -> void:
	var j := jalan(id)
	if j.is_empty(): j[id] = true
	var n := 0
	var maju := true
	while maju and j:
		maju = false
		for x: String in j.keys(): if dao.buka(x): j.erase(x); n += 1; maju = true
	Sfx.play("quest_done" if n > 1 or simpul[id].j in ["dao", "jurus"] else "pickup" if n else "denied")
	if j: Bus.toast.emit("Sebagian jalannya bentrok dengan pilihan lain")
	_segar()

# ---------- kolom kanan ----------
func _ganti(m: String) -> void:
	mode = m
	action = null
	var fokus := get_viewport().gui_get_focus_owner()
	var di_kolom := fokus != null and (scroll.is_ancestor_of(fokus) or kaki.is_ancestor_of(fokus))
	for w: Node in [detail, kaki]: for c in w.get_children(): w.remove_child(c); c.queue_free()
	call("_isi_" + m)
	scroll.scroll_vertical = 0
	_kaitkan()
	_kotor = true
	if di_kolom:
		var t: Array = [action] if action and not action.disabled else (kaki.get_children() + detail.get_children()).filter(func(c: Node) -> bool: return c is Button and not c.disabled)
		K.focus(t[0] if t else kanvas)

## Panah antar kolom ditentukan sendiri: bidang kanvas terlalu besar untuk pencarian tetangga bawaan.
func _kaitkan() -> void:
	var kolom := (_tombol_rincian() + kaki.get_children()).filter(func(c: Node) -> bool: return c is Button and not c.disabled)
	var bawah := bilah.get_children().filter(func(c: Node) -> bool: return c is Button)
	for deret: Array in [[kolom, SIDE_TOP, SIDE_BOTTOM], [bawah, SIDE_LEFT, SIDE_RIGHT]]:
		for i in deret[0].size():
			var b: Button = deret[0][i]
			if i > 0: b.set_focus_neighbor(deret[1], b.get_path_to(deret[0][i - 1]))
			if i < deret[0].size() - 1: b.set_focus_neighbor(deret[2], b.get_path_to(deret[0][i + 1]))
			b.set_focus_neighbor(SIDE_LEFT if deret[0] == kolom else SIDE_TOP, b.get_path_to(kanvas))
	var atas := head.get_children().filter(func(c: Node) -> bool: return c is Button)
	kotak_cari.focus_neighbor_bottom = kotak_cari.get_path_to(kanvas)
	kanvas.focus_neighbor_top = kanvas.get_path_to(kotak_cari)
	kanvas.focus_neighbor_bottom = kanvas.get_path_to(bawah[0]) if bawah else NodePath()
	if kolom.is_empty(): return
	kanvas.focus_neighbor_right = kanvas.get_path_to(kolom[0])
	kolom[0].focus_neighbor_top = kolom[0].get_path_to(atas[0])
	for b: Button in atas: b.focus_neighbor_bottom = b.get_path_to(kolom[0])
	if bawah: bawah[-1].focus_neighbor_right = bawah[-1].get_path_to(kolom[-1])

func _judul(t: String, sub := "", warna := K.JADE) -> void:
	var l := K.para(t, 32)
	l.add_theme_font_override("font", K.font("judul"))
	detail.add_child(l)
	if sub != "": detail.add_child(K.para(sub, 21, warna))

func _tombol(t: String, cb: Callable, utama := false) -> Button:
	var b := K.button(t, cb, utama)
	b.clip_text = true
	kaki.add_child(b)
	if utama: action = b
	return b

func _kembali() -> void: _tombol("Kembali", func() -> void: pilih = ""; _jalur = {}; _ganti("ikhtisar"))

## Baris yang bisa ditekan: titik warna, judul, dan satu keterangan yang boleh berlipat.
func _baris(judul: String, isi: String, warna: Color, cb: Callable, kanan := "", gambar: Texture2D = null) -> void:
	var b := Button.new()
	b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
	b.add_theme_stylebox_override("hover", K.box(K.INK3, K.JADE, 2))
	b.pressed.connect(func() -> void: Sfx.play("click"); cb.call())
	var v := K.vbox(2)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.offset_left = 18 if gambar == null else 74; v.offset_right = -14; v.offset_top = 8; v.offset_bottom = -8
	var h := K.hbox(10)
	h.add_child(K.para(judul, 24, warna))
	if kanan != "": h.add_child(K.label(kanan, 21, K.GOLD))
	v.add_child(h)
	if isi != "": v.add_child(K.para(isi, 20, K.MUTED))
	b.add_child(v)
	b.draw.connect(func() -> void:
		b.draw_rect(Rect2(0, 0, 7, b.size.y), warna)
		if gambar: b.draw_texture_rect(gambar, Rect2(16, 8, 48, 48), false))
	var ukur := func() -> void: b.custom_minimum_size.y = maxf(56.0 if gambar == null else 64.0, v.get_combined_minimum_size().y + 16.0)
	v.minimum_size_changed.connect(ukur)
	ukur.call()
	detail.add_child(b)

func _warna(id: String) -> Color: return cabang[simpul[id].cabang].warna.lightened(0.25) if id != "inti" else K.PAPER

func _isi_ikhtisar() -> void:
	var baru: bool = dao.semua_punya().is_empty()
	var n: int = dao.poin()
	if baru and n > 0:
		_judul("Pilih jalan pertamamu")
		detail.add_child(K.para("Tiap naik tahap kamu dapat satu poin. Tekan satu simpul yang berdenyut, lalu buka. Belum yakin? Ambil saja salah satu saran ini. Atur ulang gratis sampai bab 3.", 22))
	elif dao.jatah() == 0:
		_judul("Poin pertamamu sebentar lagi")
		detail.add_child(K.para(Bus.isi_tombol("Naik tahap pertama kali memberimu 1 poin. Tekan [meditate] dan tunggu sampai Qi penuh, lalu tekan [breakthrough]. Sambil menunggu, lihat-lihat dulu jalan yang kamu suka."), 22))
	else:
		_judul("%d poin belum dipakai" % n if n > 0 else "Poinmu sudah terpakai semua")
		detail.add_child(K.para("%d dari %d poin sudah jadi jurus. Poin baru datang dari naik tahap, bos besar, dan akhir bab." % [dao.jatah() - n, dao.jatah()], 21, K.MUTED))
	if _saran:
		detail.add_child(K.label("Saran berikutnya", 23, K.GOLD))
		for id: String in _saran: _baris(simpul[id].n, simpul[id].t, _warna(id), func() -> void: _pilih(id, true), SEBUT.get(simpul[id].cabang, ""))
	detail.add_child(K.label("Bentuk simpul", 23, K.GOLD))
	for x: Array in [["kecil", "Kecil, 1 poin. Sebagian bisa dinaikkan sampai tingkat 3"], ["besar", "Besar, 1 poin. Mengubah cara bertarungmu"], ["jurus", "Jurus baru, 1 poin. Bisa dipasang di petak bawah"], ["dao", "Dao, 3 poin. Sangat kuat, tapi ada bayarannya"]]:
		var h := K.hbox(12)
		var c := Control.new()
		c.custom_minimum_size = Vector2(46, 46)
		c.draw.connect(func() -> void: _bentuk(c, x[0], Vector2(23, 23), minf(JARI[x[0]] * 0.62, 21.0), K.INK, K.GOLD, 2.0))
		h.add_child(c)
		var l := K.para(x[1], 20, K.MUTED)
		l.size_flags_vertical = SIZE_SHRINK_CENTER
		h.add_child(l)
		detail.add_child(h)
	_tombol("Susunan siap pakai", func() -> void: _ganti("susunan"))
	if not baru: _tombol("Atur ulang", func() -> void: _ganti("ulang"))

func _isi_simpul() -> void:
	var s: Dictionary = simpul[pilih]
	var id := pilih
	var ada: int = dao.punya(id)
	_judul(s.n, "%s, %s" % [JENIS[s.j], cabang[s.cabang].n], _warna(id))
	if s.maks > 1: _stat("Tingkat", "%d dari %d" % [ada, s.maks], K.GOLD if ada else K.PAPER)
	elif ada: detail.add_child(K.label("Sudah terbuka", 23, K.GOLD))
	detail.add_child(K.para(s.t, 25))
	if s.has("jurus") and ada: _baris("Pasang di petak", "Pilih petak yang mau diisi jurus ini", K.QI, func() -> void: _ganti("petak"))
	var lawan: Array = simpul.keys().filter(func(x: String) -> bool: return s.grup != "" and x != id and simpul[x].get("grup", "") == s.grup)
	if lawan: detail.add_child(K.para("Hanya boleh satu: memilih ini menutup %s." % " dan ".join(lawan.map(func(x: String) -> String: return simpul[x].n)), 21, MERAH))
	var c: Dictionary = dao.boleh(id)
	var butuh := biaya(_jalur)
	if _jalur.size() > 1:
		detail.add_child(K.label("Jalan ke sini: %d simpul, %d poin" % [_jalur.size(), butuh], 23, K.GOLD))
		var urut := _jalur.keys()
		urut.sort_custom(func(a: String, b: String) -> bool: return _harga[a] < _harga[b])
		for x: String in urut: if x != id: _baris(simpul[x].n, "", _warna(x), func() -> void: _pilih(x, true), "%d poin" % dao.harga(x))
	if c.ok: _tombol(("Naikkan ke tingkat %d" % (ada + 1) if ada else "Buka") + " (%d poin)" % dao.harga(id), func() -> void: _buka_jalan(id), true)
	elif ada >= s.maks: pass
	elif _jalur.size() > 1 and butuh <= dao.poin(): _tombol("Buka semuanya (%d poin)" % butuh, func() -> void: _buka_jalan(id), true)
	else:
		kaki.add_child(K.para("Butuh %d poin, kamu punya %d." % [butuh, dao.poin()] if _jalur else c.why + ".", 21, MERAH))
		var awal := _jalur.keys().filter(func(x: String) -> bool: return _bisa.has(x) and x != id)
		if awal: _tombol("Buka dulu %s" % simpul[awal[0]].n, func() -> void: dao.buka(awal[0]); Sfx.play("pickup"); _segar(), true)
	if ada:
		var l: Dictionary = dao.boleh_lepas(id)
		var harga: int = dao.ongkos_lepas(id)
		if l.ok: _tombol("Lepas" + (" (%s batu)" % K.num(harga) if harga else ""), func() -> void: Sfx.play("ui_close" if dao.lepas(id) else "denied"); _segar())
		else: kaki.add_child(K.para("Belum bisa dilepas. %s." % l.why, 20, K.MUTED))
	_kembali()

func _isi_cabang() -> void:
	if saring != "":
		var isi := simpul.keys().filter(func(id: String) -> bool: return simpul[id].cabang == saring)
		_judul(cabang[saring].n, "%s, %d dari %d simpul terbuka" % [SEBUT.get(saring, saring), isi.filter(func(id: String) -> bool: return dao.punya(id) > 0).size(), isi.size()], cabang[saring].warna.lightened(0.25))
		for j: String in ["jurus", "dao"]:
			if not isi.any(func(id: String) -> bool: return simpul[id].j == j): continue      # Confluence tidak punya jurus sendiri
			detail.add_child(K.label({"jurus": "Jurus di cabang ini", "dao": "Ujung jalannya, pilih satu"}[j] if saring != "gabungan" or j == "jurus" else "Dao gabungan", 23, K.GOLD))
			for id: String in isi: if simpul[id].j == j: _baris(simpul[id].n, simpul[id].t, _warna(id), func() -> void: _pilih(id, true), "terbuka" if dao.punya(id) else "%d poin" % biaya(jalan(id)) if _harga.get(id, INF) < INF else "tertutup", _gambar_ikon(id))
		_tombol("Lihat semua cabang", func() -> void: saring = ""; _pusat(); _ganti("cabang"))
		_kembali()
		return
	_judul("Sorot satu cabang", "Cabang lain diredupkan supaya kamu bisa melihatnya dengan tenang.", K.MUTED)
	for c: String in SEBUT:
		if not cabang.has(c): continue
		var n: int = dao.semua_punya().keys().filter(func(id: String) -> bool: return simpul[id].cabang == c).size()
		_baris(SEBUT[c], cabang[c].n, cabang[c].warna.lightened(0.25), func() -> void: _sorot(c), "%d terbuka" % n if n else "", Art.tex("dao_c_" + c) if Art.has("dao_c_" + c) else null)
	_kembali()

func _isi_cari() -> void:
	_judul("%d simpul cocok" % cocok.size() if cocok else "Tidak ada yang cocok", "Coba kata yang ada di keterangannya, misalnya beku, darah, atau hindar." if cocok.is_empty() else "", K.MUTED)
	for id: String in cocok.keys().slice(0, 30): _baris(simpul[id].n, simpul[id].t, _warna(id), func() -> void: _pilih(id, true), SEBUT.get(simpul[id].cabang, ""))
	if cocok.size() > 30: detail.add_child(K.para("Masih ada %d lagi. Tambah katanya supaya lebih sempit." % (cocok.size() - 30), 20, K.MUTED))
	_tombol("Hapus pencarian", func() -> void: kotak_cari.text = ""; _cari(""); K.focus(kanvas))

func _isi_susunan() -> void:
	var n: int = dao.poin()
	_judul("Susunan siap pakai", "%d poinmu dibelanjakan menurut susunan yang kamu pilih. Simpul yang sudah terbuka tidak diubah." % n if n > 0 else "Poinmu habis. Atur ulang dulu kalau mau ganti susunan.", K.MUTED)
	for s: Dictionary in dao.susunan():
		_baris(s.n, "%s\nCabang: %s" % [s.t, ", ".join(s.bobot.keys().map(func(c: String) -> String: return SEBUT.get(c, c)))], cabang[s.bobot.keys()[0]].warna.lightened(0.25) if cabang.has(s.bobot.keys()[0]) else K.PAPER, func() -> void:
			var k: int = dao.terapkan(s.id)
			Sfx.play("quest_done" if k else "denied")
			Bus.toast.emit("%s: %d simpul dibuka" % [s.n, k] if k else "Tidak ada poin yang bisa dipakai")
			mode = "ikhtisar" if k else mode
			_segar()
			if k: _pusat())
	_kembali()

func _isi_ulang() -> void:
	var o: int = dao.ongkos_ulang()
	_judul("Atur ulang semua?")
	detail.add_child(K.para("Semua simpul dilepas dan %d poin kembali. Tingkat jurusmu tidak berkurang. Jurus dari pohon ikut tertutup sampai simpulnya dibuka lagi." % (dao.jatah() - dao.poin()), 23))
	if o: _need_line("stone", "Spirit stone", GS.stones, o)
	else: detail.add_child(K.para("Gratis sampai bab 3.", 23, K.JADE))
	var b := _tombol("Ya, atur ulang" + (" (%s batu)" % K.num(o) if o else ""), func() -> void:
		var ok: bool = dao.atur_ulang()
		Sfx.play("ui_close" if ok else "denied")
		mode = "ikhtisar"
		_segar()
		_rapikan_petak()
		if ok: _pusat(), true)
	b.disabled = GS.stones < o
	b.focus_mode = FOCUS_NONE if b.disabled else FOCUS_ALL
	_tombol("Batal", func() -> void: _ganti("ikhtisar"))

# ---------- petak jurus dan senjata ----------
static func _tetap(jalur: String, nama_: String) -> Dictionary: return load(jalur).get_script_constant_map().get(nama_, {}) if ResourceLoader.exists(jalur) else {}

func _nama_jurus(id: String) -> String: return GS.skill_name(id) if D.SKILLS.has(id) else _data_jurus(id).get("n", id)
func _data_jurus(id: String) -> Dictionary:
	if _aks.is_empty(): _aks = _tetap(AKTIF, "AKTIF")
	return _aks.get(id, {})
func _petak() -> Array: return GS.get("petak") if GS.get("petak") is Array else SKILL_ORDER
func _jurus_punya() -> Array: return SKILL_ORDER.filter(func(id: String) -> bool: return GS.skills.has(id)) + dao.jurus_terbuka()

## Jurus yang simpulnya sudah dilepas tidak boleh tertinggal di petak.
func _rapikan_petak() -> void:
	if not GS.get("petak") is Array: return
	var p := _petak()
	for i in p.size():
		if p[i] == "" or D.SKILLS.has(p[i]) or p[i] in dao.jurus_terbuka(): continue
		p[i] = "" if SKILL_ORDER[i] in p else SKILL_ORDER[i]
	_isi_bilah()

func _isi_bilah() -> void:
	var fokus := -1
	for i in bilah.get_child_count(): if bilah.get_child(i).has_focus(): fokus = i
	for c in bilah.get_children(): bilah.remove_child(c); c.queue_free()
	var p := _petak()
	for i in p.size():
		var id: String = p[i]
		var punya: bool = id in _jurus_punya()
		var b := _petak_tombol(K.icon(id) if id != "" else null, str(i + 1) if Bus.sentuh else Bus.tombol("skill%d" % (i + 1)), punya, func() -> void: petak_ = i; _ganti("petak"))
		b.tooltip_text = _nama_jurus(id) if punya else "Petak %d masih kosong" % (i + 1)
		bilah.add_child(b)
	var g := K.gap()
	g.size_flags_vertical = SIZE_FILL
	bilah.add_child(g)
	var s: String = GS.alat.senjata
	var b := K.button("", func() -> void: _ganti("senjata"))
	b.custom_minimum_size = Vector2(290, 76)
	var h := K.hbox(12)
	h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	h.offset_left = 14; h.offset_right = -10
	h.add_child(K.pic(K.icon(s if s != "" else "sword"), Vector2(52, 52)))
	var v := K.vbox(-4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label("Senjata", 19, K.MUTED))
	var l := K.label(D.ITEMS[s].name if s != "" else "Training Jian", 22)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(l)
	h.add_child(v)
	b.add_child(h)
	bilah.add_child(b)
	if fokus >= 0: K.focus(bilah.get_child(fokus))
	_kaitkan()

func _petak_tombol(t: Texture2D, tanda: String, terang: bool, cb: Callable) -> Button:
	var b := K.button("", cb)
	b.custom_minimum_size = Vector2(76, 76)
	b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
	b.add_theme_stylebox_override("hover", K.box(K.INK3, K.JADE, 3))
	b.draw.connect(func() -> void:
		if t: b.draw_texture_rect(t, Rect2(14, 14, 48, 48), false, Color.WHITE if terang else Color(0.4, 0.4, 0.48))
		K.text_at(b, "isi", tanda, Vector2(6, 21), 18, K.GOLD, 5))
	return b

func _isi_petak() -> void:
	var p := _petak()
	_judul("Petak %d" % (petak_ + 1), "Pilih jurus untuk petak ini. Yang sudah terpasang di petak lain akan bertukar tempat.", K.MUTED)
	for id: String in _jurus_punya():
		var a := _data_jurus(id)
		var isi: String = a.get("t", GS.skill_desc(id) if D.SKILLS.has(id) else "")
		if a.get("senjata", "") != "": isi += " Butuh %s." % SEBUT[a.senjata].to_lower()
		var k := p.find(id)
		_baris(_nama_jurus(id), isi, _warna_jurus(id), func() -> void: _pasang(id), "petak %d" % (k + 1) if k >= 0 else "", K.icon(id))
	if _jurus_punya().is_empty(): detail.add_child(K.para("Kamu belum punya jurus. Wen Yu mengajarkan lima jurus pertama, sisanya dari simpul jurus di pohon ini.", 23, K.MUTED))
	_kembali()

func _warna_jurus(id: String) -> Color:
	var c := id.get_slice("_", 0)
	return cabang[c].warna.lightened(0.25) if cabang.has(c) else K.PAPER

func _pasang(id: String) -> void:
	if not GS.get("petak") is Array: return
	var p := _petak()
	var lama: int = p.find(id)
	if lama >= 0: p[lama] = p[petak_]
	p[petak_] = id
	Sfx.play("pickup")
	_isi_bilah()
	_ganti("petak")

func _isi_senjata() -> void:
	var data := _tetap(SENJATA, "SENJATA")
	_judul("Senjata", "Tiap jenis punya cara main sendiri. Coba dulu sebelum menghabiskan poin di cabangnya.", K.MUTED)
	var punya: Array = D.ITEMS.keys().filter(func(id: String) -> bool: return D.ITEMS[id].kind == "senjata" and (GS.item_count(id) > 0 or GS.alat.senjata == id))
	for id: String in punya:
		var jenis: String = {"gol": "golok", "tom": "tombak", "pal": "palu", "kip": "kipas", "bus": "busur", "bel": "belati", "kec": "kecapi"}.get(id.left(3), "pedang")
		var s: Dictionary = data.get(jenis, {})
		var pakai: bool = GS.alat.senjata == id
		_baris(D.ITEMS[id].name, "%s. Lemahnya: %s." % [str(s.sifat).trim_suffix("."), str(s.lemah).trim_suffix(".").left(1).to_lower() + str(s.lemah).trim_suffix(".").substr(1)] if s else D.ITEMS[id].desc, cabang[jenis].warna.lightened(0.25) if cabang.has(jenis) else K.PAPER, func() -> void:
			if not pakai: GS.pakai_alat(id)
			_segar(), "dipakai" if pakai else _bonus_alat(id), K.icon(id))
	if punya.is_empty(): detail.add_child(K.para("Baru ada Jian latihan di tanganmu. Senjata lain bisa dibeli di pasar, ditempa, atau didapat dari cerita.", 23, K.MUTED))
	_kembali()

# ---------- gerak pandangan ----------
func _kelayar(p: Vector2) -> Vector2: return (p - lihat) * zoom + kanvas.size * 0.5
func _dunia(q: Vector2) -> Vector2: return (q - kanvas.size * 0.5) / zoom + lihat

func _terbangkan(p: Vector2, z: float) -> void:
	_ke = p
	_ke_zoom = clampf(z, ZOOM_MIN, ZOOM_MAX)
	_terbang = true

## Perbesar dengan titik q di kanvas tetap di tempatnya.
func _perbesar(k: float, q := Vector2.INF) -> void:
	if q == Vector2.INF: q = kanvas.size * 0.5
	var tetap := _dunia(q)
	zoom = clampf(zoom * k, ZOOM_MIN, ZOOM_MAX)
	_geser_ke(tetap - (q - kanvas.size * 0.5) / zoom)

func _geser_ke(p: Vector2) -> void:
	_awal = false
	lihat = p.limit_length(2350.0)
	_ke = lihat
	_ke_zoom = zoom
	_terbang = false

func _process(dt: float) -> void:
	if _terbang:
		var k := 1.0 if ui.cfg.kurangi else 1.0 - exp(-9.0 * dt)
		lihat = lihat.lerp(_ke, k)
		zoom = lerpf(zoom, _ke_zoom, k)
		if lihat.distance_to(_ke) * zoom < 0.5 and absf(zoom - _ke_zoom) < 0.002: lihat = _ke; zoom = _ke_zoom; _terbang = false
	_susun_gambar()
	nyala.queue_redraw()

func _susun_gambar() -> void:
	var k := zoom / _zoom0
	var diam := not _terbang and _dari == Vector2.INF and not _cubit
	if _kotor or k < 0.8 or k > 1.25 or diam and k != 1.0 or (lihat - _lihat0).abs()[(lihat - _lihat0).abs().max_axis_index()] * zoom > SISA * 0.9:
		_kotor = false
		_lihat0 = lihat
		_zoom0 = zoom
		k = 1.0
		gbr.queue_redraw()
	gbr.scale = Vector2.ONE * k
	gbr.position = _kelayar(_lihat0 - kanvas.size * 0.5 / _zoom0)

func _kena(q: Vector2) -> String:
	var p := _dunia(q)
	var hasil := ""
	var dekat := 14.0 / zoom
	for id: String in at:
		var d: float = p.distance_to(at[id]) - JARI[simpul[id].j]
		if d < dekat and id != "inti": dekat = d; hasil = id
	return hasil

func _di_kanvas(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if e.pressed: _perbesar(1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15, e.position)
			kanvas.accept_event()
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_dari = e.position
				_seret = false
				kanvas.grab_focus()
			else:
				if _dari != Vector2.INF and not _seret: _ketuk(e.position)
				_dari = Vector2.INF
	elif e is InputEventMouseMotion:
		if _dari != Vector2.INF and not _cubit:
			if not _seret and e.position.distance_to(_dari) < 14.0: return
			if _seret: _geser_ke(lihat - (e.position - _dari) / zoom)
			_seret = true
			_dari = e.position
		else:
			_tunjuk = _kena(e.position)
			kanvas.mouse_default_cursor_shape = CURSOR_POINTING_HAND if _tunjuk != "" or _nama_kena(e.position) != "" else CURSOR_ARROW
	elif e is InputEventMagnifyGesture: _perbesar(e.factor, e.position)
	elif e is InputEventPanGesture: _geser_ke(lihat + e.delta * 24.0 / zoom)
	elif e.is_action_pressed("ui_accept"):
		if pilih == "": _pilih(_saran[0] if _saran else _terdekat(lihat), true)
		elif action and not action.disabled: action.pressed.emit()
		kanvas.accept_event()
	elif e is InputEventKey and e.pressed and e.keycode in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
		_perbesar(1.0 / 1.25 if e.keycode in [KEY_MINUS, KEY_KP_SUBTRACT] else 1.25)
		kanvas.accept_event()
	elif e is InputEventKey and e.pressed and e.keycode == KEY_HOME:
		_pusat()
		kanvas.accept_event()
	else:
		for x: Array in [["ui_left", Vector2.LEFT], ["ui_right", Vector2.RIGHT], ["ui_up", Vector2.UP], ["ui_down", Vector2.DOWN]]:
			if e.is_action_pressed(x[0], true) and _melangkah(x[1]): kanvas.accept_event()

func _ketuk(q: Vector2) -> void:
	var c := _nama_kena(q)
	var id := _kena(q)
	if id != "":
		Sfx.play("click")
		_pilih(id)
	elif c != "": _sorot("" if saring == c else c)
	elif mode == "simpul":
		pilih = ""
		_jalur = {}
		_ganti("cari" if cocok else "ikhtisar")

func _terdekat(p: Vector2) -> String: return at.keys().reduce(func(a: String, b: String) -> String: return b if b != "inti" and (a == "inti" or p.distance_squared_to(at[b]) < p.distance_squared_to(at[a])) else a)

## Panah: simpul terdekat ke arah itu. Tidak ada lagi = fokus pindah ke tombol di sekitar kanvas.
func _melangkah(arah: Vector2) -> bool:
	if pilih == "":
		_pilih(_saran[0] if _saran else _terdekat(lihat), true)
		return true
	var baik := ""
	var nilai := 700.0
	for id: String in at:
		var d: Vector2 = at[id] - at[pilih]
		var maju := d.dot(arah)
		if id == "inti" or maju < 8.0 or absf(d.dot(arah.orthogonal())) > maju * 1.2: continue
		var n := maju + absf(d.dot(arah.orthogonal())) * 2.0
		if n < nilai: nilai = n; baik = id
	if baik == "": return false
	_pilih(baik)
	_terbangkan(at[baik], _ke_zoom)
	return true

## Dua jari: cubit dan geser. Jari pertama tetap diteruskan supaya ui/sentuh.gd tahu kapan ia diangkat.
func _input(e: InputEvent) -> void:
	if kanvas == null or not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	var q: Vector2 = kanvas.get_global_transform_with_canvas().affine_inverse() * e.position
	if e is InputEventScreenTouch:
		if e.pressed and Rect2(Vector2.ZERO, kanvas.size).has_point(q): _jari[e.index] = q
		elif not e.pressed:
			_jari.erase(e.index)
			if _jari.is_empty(): _cubit = false
		if e.pressed and _jari.size() == 2:
			_cubit = true
			_seret = true
			get_viewport().set_input_as_handled()
	elif _jari.has(e.index):
		var jari := _jari.values()
		var tengah: Vector2 = (jari[0] + jari[-1]) * 0.5
		var rentang: float = jari[0].distance_to(jari[-1])
		_jari[e.index] = q
		if not _cubit: return
		get_viewport().set_input_as_handled()
		if _jari.size() < 2: return
		jari = _jari.values()
		var baru: Vector2 = (jari[0] + jari[-1]) * 0.5
		_geser_ke(lihat - (baru - tengah) / zoom)
		_perbesar(jari[0].distance_to(jari[-1]) / maxf(rentang, 1.0), baru)

# ---------- gambar ----------
## Seberapa terang sebuah simpul: yang dekat jangkauan terang, yang jauh samar.
func _terang(id: String) -> float:
	if _jalur.has(id) or id == pilih: return 1.0
	if mode == "cari": return 1.0 if cocok.has(id) else 0.12
	if saring != "" and simpul[id].cabang != saring: return 0.12
	var l: int = _langkah.get(id, 99)
	if pilih != "" and simpul[id].cabang == simpul[pilih].cabang: return 1.0 if l <= 1 else 0.7
	return 1.0 if l <= 1 else maxf([0.72, 0.52, 0.4, 0.3][mini(l - 2, 3)], 0.8 if saring != "" else 0.5 if zoom < 0.4 else 0.0)

## Gambar isi simpul: lambang cabang untuk dao, jurusnya, status, atau aksinya. Simpul angka memakai aksara supaya bisa dibedakan.
func _gambar_ikon(id: String) -> Texture2D:
	if _ikon.has(id): return _ikon[id]
	var s: Dictionary = simpul[id]
	var n := ""
	if s.j == "dao": n = "c_" + s.cabang
	elif s.j == "jurus": n = "j_" + s.jurus
	elif s.e and s.e[0] is Dictionary:
		var m: Array = s.e[0].maka[0] if s.e[0].maka[0] is Array else s.e[0].maka
		n = "a_" + m[0]
		if m[0] in ["status", "sebar"] and Art.has("dao_st_%s" % m[1].get("nama", m[1].get("status", ""))): n = "st_%s" % m[1].get("nama", m[1].get("status", ""))
	elif s.e and s.e[0][0] in ["bentuk", "larang"]: n = "a_" + s.e[0][0]
	_ikon[id] = Art.tex("dao_" + n) if n != "" and Art.has("dao_" + n) else null
	return _ikon[id]

func _aksara(s: Dictionary) -> String:
	if s.j == "dao": return "道"
	if s.e.is_empty(): return "形"
	var e: Variant = s.e[0]
	if e is Dictionary: return AKSARA.get(e.maka[0][0] if e.maka[0] is Array else e.maka[0], "形")
	return AKSARA.get(e[0], AKSARA.get(e[0].get_slice("_", 1), AKSARA.get(e[0].get_slice("_", 0), "形")))

func _bentuk(o: CanvasItem, j: String, p: Vector2, r: float, isi: Color, tepi: Color, tebal: float) -> void:
	if j == "kecil" or j == "dao":
		if j == "dao": o.draw_arc(p, r + 5.0 * r / 40.0, 0.0, TAU, 32, tepi, maxf(1.0, tebal * 0.6), true)
		o.draw_circle(p, r, tepi)
		o.draw_circle(p, r - tebal, isi)
		return
	var n := 4 if j == "jurus" else 8
	for x: Array in [[r, tepi], [r - tebal * (1.4 if n == 4 else 1.05), isi]]:
		var t := PackedVector2Array()
		for i in n: t.append(p + Vector2.from_angle(TAU * i / n + (0.0 if n == 4 else PI / 8.0)) * x[0] * (1.15 if n == 4 else 1.0))
		o.draw_colored_polygon(t, x[1])

func _gambar() -> void:
	var o := gbr
	var pusat := _kelayar(Vector2.ZERO)
	for c: String in cabang:      # sektor berwarna samar
		if c == "gabungan": continue
		var a: float = cabang[c].sudut
		var t := PackedVector2Array()
		for x: Array in [[-1, 230.0], [-1, 2090.0], [0, 2090.0], [1, 2090.0], [1, 230.0]]: t.append(_kelayar(Vector2.from_angle(a + x[0] * PI / 18.6) * x[1]))
		o.draw_colored_polygon(t, Color(cabang[c].warna, 0.1 if saring == c else 0.02 if saring != "" else 0.045))
	for i in range(1, 15): if zoom > 0.3 or i % 3 == 1: o.draw_arc(pusat, (PANGKAL + 120.0 * i) * zoom, 0.0, TAU, 128, Color(K.LINE, 0.13), 1.0)
	_gambar_inti(o, pusat)
	# garis per warna sekali kirim, bukan satu perintah per garis
	var garis := {}
	var luas := Rect2(Vector2.ZERO, kanvas.size).grow(SISA + 40.0)
	for id: String in simpul:
		var s: Dictionary = simpul[id]
		if id == "inti": continue
		var b := _kelayar(at[id])
		var milik: bool = dao.punya(id) > 0
		var gelap := roundi(_terang(id) * 4.0)
		for d: String in s.dari:
			if not at.has(d) or s.cabang == "gabungan" and id != pilih and not _jalur.has(id): continue      # garis lintas cabang hanya saat ditanya
			var a := _kelayar(at[d] if d != "inti" else at[id].limit_length(236.0))
			if not luas.intersects(Rect2(a, Vector2.ZERO).expand(b).grow(1.0)): continue
			var nyambung: bool = milik and dao.punya(d) > 0
			garis.get_or_add([s.cabang, 5 if nyambung else gelap], PackedVector2Array()).append_array([a, b])
	for k: Array in garis:
		var w: Color = cabang[k[0]].warna
		o.draw_multiline(garis[k], w.lightened(0.35) if k[1] == 5 else Color(w.darkened(0.15), 0.12 + 0.11 * k[1]), maxf(1.5, (5.0 if k[1] == 5 else 2.5) * zoom))
	for id: String in simpul:
		var p := _kelayar(at[id])
		if id != "inti" and luas.has_point(p): _gambar_simpul(o, id, p)

func _gambar_simpul(o: CanvasItem, id: String, p: Vector2) -> void:
	var s: Dictionary = simpul[id]
	var r: float = maxf(JARI[s.j] * zoom, 2.5)
	var w: Color = cabang[s.cabang].warna
	var ada: int = dao.punya(id)
	var a := _terang(id)
	var tertutup: bool = _harga.get(id, INF) == INF
	var dasar := LATAR      # diredupkan ke latar, bukan tembus pandang, supaya garis tidak terlihat di dalam simpul
	var isi := w.darkened(0.2 + 0.35 * w.get_luminance()) if ada else dasar.lerp(w.darkened(0.72), a)
	var tepi := K.GOLD if ada else dasar.lerp(Color("5a5360") if tertutup else w.lightened(0.2) if _bisa.has(id) else w.darkened(0.2), a)
	if r < 6.0:
		o.draw_circle(p, r, K.GOLD if ada else tepi)
		return
	_bentuk(o, s.j, p, r, isi, tepi, maxf(1.5, 3.0 * zoom))
	if r < 11.0: return
	var g := _gambar_ikon(id)
	if g:
		var u := r * (1.7 if s.j == "dao" else 1.35)
		var redup := 0.35 if tertutup else 1.0 if ada or a > 0.95 else a * 0.85
		o.draw_texture_rect(g, Rect2(p - Vector2(u, u) * 0.5, Vector2(u, u)), false, Color(redup, redup, redup))
	else: _gambar_aksara(o, s, p, r, K.PAPER if ada else dasar.lerp(Color("8a8590") if tertutup else w.lightened(0.55), a))
	if s.maks > 1:
		for i in s.maks:
			var t := p + Vector2((i - (s.maks - 1) * 0.5) * 11.0 * zoom, r + 7.0 * zoom)
			o.draw_circle(t, 4.0 * zoom, K.GOLD if i < ada else tepi)
			if i >= ada: o.draw_circle(t, 2.6 * zoom, dasar)
	if tertutup: o.draw_line(p + Vector2(-r, r) * 0.7, p + Vector2(r, -r) * 0.7, Color(MERAH, 0.75 * maxf(a, 0.3)), maxf(2.0, 3.0 * zoom))

func _gambar_aksara(o: CanvasItem, s: Dictionary, p: Vector2, r: float, w: Color) -> void:
	var uk := clampi(roundi(r * 1.05 / 4.0) * 4, 12, 44)      # kelipatan empat: ukuran huruf baru harus dirender ulang
	var f := K.font("segel")
	o.draw_string(f, p + Vector2(-40, (f.get_ascent(uk) - f.get_descent(uk)) * 0.5), _aksara(s), HORIZONTAL_ALIGNMENT_CENTER, 80, uk, w)

## Taiji di tengah, dikelilingi delapan trigram.
func _gambar_inti(o: CanvasItem, p: Vector2) -> void:
	var r := 96.0 * zoom
	if not Rect2(Vector2.ZERO, kanvas.size).grow(r * 2.6 + SISA).has_point(p): return
	o.draw_circle(p, r + 5.0 * zoom, K.GOLD)
	o.draw_circle(p, r, K.INK)
	var t := PackedVector2Array()
	for i in 25: t.append(p + Vector2.from_angle(-PI * 0.5 + PI * i / 24.0) * r)
	o.draw_colored_polygon(t, K.PAPER)
	for x: Array in [[-0.5, K.PAPER, K.INK], [0.5, K.INK, K.PAPER]]:
		o.draw_circle(p + Vector2(0, r * x[0]), r * 0.5, x[1])
		o.draw_circle(p + Vector2(0, r * x[0]), r * 0.15, x[2])
	const BAGUA := [7, 3, 5, 1, 0, 4, 2, 6]
	for i in 8:
		o.draw_set_transform(p, TAU * i / 8.0)
		for b in 3:
			var y := -(132.0 + 16.0 * b) * zoom
			var l := 26.0 * zoom
			if BAGUA[i] >> b & 1: o.draw_rect(Rect2(-l, y, l * 2.0, 8.0 * zoom), Color(K.GOLD, 0.7))
			else: for sisi: float in [-l, l * 0.2]: o.draw_rect(Rect2(sisi, y, l * 0.8, 8.0 * zoom), Color(K.GOLD, 0.7))
	o.draw_set_transform(Vector2.ZERO)

## Nama cabang: di dalam lingkaran pangkal saat dekat, yang tegak lurus dimajukan bila sempit, dan menjauh saat diperkecil supaya jaraknya di layar tetap.
func _titik_nama(c: String) -> Vector2:
	var r := 325.0 if zoom >= 0.7 else 310.0
	if zoom < 0.5: r = clampf(minf(kanvas.size.y * 0.5 - 34.0, 345.0) / zoom, 330.0, 2080.0)
	elif zoom < 0.7 and absf(cos(cabang[c].sudut)) < 0.1: r = 240.0
	return _kelayar(Vector2.from_angle(cabang[c].sudut) * r)
func _kotak_nama(c: String) -> Rect2:
	var l := K.font().get_string_size(SEBUT.get(c, c), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 18.0
	return Rect2(_titik_nama(c) - Vector2(l * 0.5, 15), Vector2(l, 30))
func _nama_kena(q: Vector2) -> String:
	for c: String in cabang: if c != "gabungan" and _kotak_nama(c).grow(5.0).has_point(q): return c
	return ""

func _gambar_nama(o: CanvasItem) -> void:
	for c: String in cabang:
		var r := _kotak_nama(c) if c != "gabungan" else Rect2()
		if c == "gabungan" or alat.get_rect().intersects(r): continue
		var pudar := saring != "" and saring != c
		o.draw_rect(r, Color(K.INK, 0.92))
		o.draw_rect(r, Color(cabang[c].warna, 0.3 if pudar else 0.9), false, 3.0 if saring == c else 1.5)
		K.text_mid(o, "isi", SEBUT.get(c, c), r.get_center(), 21, cabang[c].warna.lightened(0.45) if not pudar else K.MUTED.darkened(0.3))
	if lihat.length() < 420.0 or zoom < 0.4: return      # sudah masuk satu cabang: sebut namanya di pojok
	var d := "gabungan" if lihat.length() > 2080.0 else ""
	for c: String in cabang: if d == "" and c != "gabungan" and absf(angle_difference(cabang[c].sudut, lihat.angle())) <= PI / 18.0: d = c
	if d == "" or not cabang.has(d): return
	var t := "%s  %s" % [SEBUT.get(d, d), cabang[d].n]
	o.draw_rect(Rect2(10, 10, K.font("judul").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 76.0, 56), Color(K.INK, 0.88))
	o.draw_rect(Rect2(10, 10, 6, 56), cabang[d].warna)
	if Art.has("dao_c_" + d): o.draw_texture_rect(Art.tex("dao_c_" + d), Rect2(22, 14, 48, 48), false)
	K.text_at(o, "judul", t, Vector2(76, 47), 27, cabang[d].warna.lightened(0.45))

func _gambar_nyala() -> void:
	var o := nyala
	var luas := Rect2(Vector2.ZERO, kanvas.size).grow(50.0)
	var denyut := 0.5 if ui.cfg.kurangi else 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.004)
	for id: String in _jalur:
		for d: String in _asal[id]: o.draw_line(_kelayar(at[d] if d != "inti" else at[id].limit_length(236.0)), _kelayar(at[id]), Color(K.GOLD, 0.55 + 0.35 * denyut), maxf(3.0, 6.0 * zoom))
	for id: String in _jalur:      # garis tadi menimpa simpulnya
		for x: String in _asal[id] + [id]: if x != "inti" and luas.has_point(_kelayar(at[x])): _gambar_simpul(o, x, _kelayar(at[x]))
	for id: String in _bisa:
		var p := _kelayar(at[id])
		if dao.punya(id) or not luas.has_point(p) or _terang(id) < 0.5: continue
		var saran_ := id in _saran
		o.draw_arc(p, (JARI[simpul[id].j] + 6.0 + 5.0 * denyut) * zoom, 0.0, TAU, 28, Color(K.GOLD if saran_ else cabang[simpul[id].cabang].warna.lightened(0.3), (0.95 if saran_ else 0.6) - 0.45 * denyut), 3.0 if saran_ else 2.0, true)
	_gambar_nama(o)
	for id: String in [pilih, _tunjuk]:
		if id == "" or not at.has(id): continue
		var p := _kelayar(at[id])
		var r: float = (JARI[simpul[id].j] + 9.0) * zoom
		o.draw_arc(p, r, 0.0, TAU, 36, K.PAPER, 3.0, true)
		if id == pilih and id != _tunjuk and mode == "simpul" and zoom > 0.9: continue      # namanya sudah ada di kolom kanan
		var l := K.font().get_string_size(simpul[id].n, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x * 0.5 + 10.0
		var c := Vector2(clampf(p.x, l + 4.0, kanvas.size.x - l - 4.0), p.y - r - 22.0 if p.y - r > 46.0 else p.y + r + 22.0)
		o.draw_rect(Rect2(c - Vector2(l, 16), Vector2(l * 2.0, 32)), Color(K.INK, 0.94))
		K.text_mid(o, "isi", simpul[id].n, c, 21, K.PAPER)
	o.draw_rect(Rect2(Vector2.ZERO, o.size).grow(-2.0 if kanvas.has_focus() else -1.0), K.PAPER if kanvas.has_focus() else K.JADE_DK, false, 3.0 if kanvas.has_focus() else 2.0)
