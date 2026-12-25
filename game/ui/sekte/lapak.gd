extends "res://ui/sekte/pasar.gd"
## Berjualan sendiri. Empat tahap: siap (memilih barang), jaga (menunggu pembeli), tawar (tawar-menawar), usai (ringkasan). Semua aturan ada di Sekte.lapak; gambar di dunia di actors/lapak.gd.
## Selama jaga dan tawar dunia tetap berjalan: kota yang membeku tidak terasa seperti pasar.
const Lapak := preload("res://actors/lapak.gd")
const RAUT := {"biasa": 0, "senyum": 1, "sedih": 2, "marah": 3, "kaget": 4}      # kolom wajah_*.png
const MINAT := [["Cepat laku, jarang ditawar", K.JADE], ["Pas untuk tawar-menawar", K.GOLD], ["Banyak yang akan mengeluh", Color("ffb070")], ["Kebanyakan cuma lewat", MERAH]]
const HASIL := 1.9                      # detik hasil satu pembeli tampil; tombol apa saja mempercepat
const DURASI := 150_000.0               # sama dengan lapak.gd: sesudahnya tidak ada pembeli baru
const TINTA := Color("33251f")

var fase := "siap"
var taruh := {}                         # id barang -> {n, harga, gudang}
var pas := false
var dunia: Node2D                       # actors/lapak.gd
var harga := 0                          # total yang akan disebut
var _bawah: Control                     # panel rendah
var _wajah: Control
var _antre: HBoxContainer
var _rak: HBoxContainer
var _uang_: Label
var _tanya_: Control
var _pilih_bonus := false
var _naik := 0                          # kenaikan tawarannya sesudah aksi terakhir
var _jeda := 0.0
var _lama := 0.0                        # detik lapak sepi sebelum ditutup sendiri
var _orang := {}                        # no -> tampak() terakhir, dengan "tunggu" detik menunggu
var _tamu: Array = []                   # {nama, wajah, uang, puas} yang sudah selesai; untuk ringkasan
var _awal := {}                         # nama dagang dan langganan sebelum lapak dibuka
var _darah := 0.0
var _t := 0.0
var _raut := ""
var _goyang := 0.0
var _gelar_lama := 0

func _lapak() -> void:
	kota = arg if arg is String and D.PETA.has(arg) else World.peta
	if Sekte.lapak.s.sesi:
		if Sekte.lapak.s.sesi.kota == World.peta: return _buka_dunia()
		Sekte.lapak.tutup()              # ditinggal pergi: barangnya kembali
		return _usai(Sekte.lapak.s.terakhir)
	_siap()

func _draw() -> void: if fase in ["siap", "usai"]: super()

func _exit_tree() -> void:
	if is_instance_valid(dunia): dunia.queue_free()
	if fase in ["jaga", "tawar"] and not Sekte.lapak.s.sesi.is_empty(): Sekte.lapak.tutup()

var muat := Vector2.ZERO      # luas yang dibutuhkan panel bawah; layar berbingkai diukur ui._perbesar sendiri
func _bersih() -> void:
	muat = Vector2.ZERO
	if Bus.sentuh: ui._perbesar.call_deferred()
	for c in get_children(): remove_child(c); c.queue_free()
	_tanya_ = null
	queue_redraw()

# ---------- siap ----------
func _siap() -> void:
	fase = "siap"
	_bersih()
	_frame(Vector2(1640, 1030), "Gelar lapak di " + _tempat(kota), "攤")
	body.add_theme_constant_override("separation", 14)
	var L: RefCounted = Sekte.lapak
	strip = K.hbox(34)
	var isi := [["Namamu di sini", L.gelar(kota)], ["Uang belanja orang kota", K.num(L.sisa_jatah(kota))], ["Dibuka hari ini", "%d dari %d kali" % [L.s.buka, L.SESI_HARI]]]
	if Sekte.berdiri: isi.append(["Ruang gudang", K.num(Sekte.kas.ruang())])
	for x: Array in isi:
		var h := K.hbox(10)
		h.add_child(K.label(x[0], 22, K.MUTED)); h.add_child(K.label(x[1], 24, K.JADE))
		strip.add_child(h)
	body.add_child(strip)
	var g: Dictionary = L.saingan(kota)
	var kabar := ""
	if g: kabar = "%s juga berjualan %s seharga %d di sini. Kumpulkan %d sekali buka dengan pembeli yang senang untuk mengalahkannya. Skor %d lawan %d." % [g.nama, _nama(g.barang), g.harga, g.target, g.kita, g.dia]
	elif L.suasana(kota) == "curiga": kabar = "Orang di sini masih curiga gara-gara bualanmu. Sabar mereka lebih pendek."
	elif L.suasana(kota) == "ramai": kabar = "Lapakmu sedang jadi bahan obrolan yang bagus. Hari ini lebih ramai."
	if kabar != "": body.add_child(K.para(kabar, 22, MERAH if g or L.suasana(kota) == "curiga" else K.GOLD))
	if Sekte.berdiri:
		var tabs := K.hbox(10)
		var g2 := ButtonGroup.new()
		tabs.add_child(_tab("Tas sendiri", g2, not sekte_bayar, func() -> void: sekte_bayar = false; sel = 0; _isi_siap()))
		tabs.add_child(_tab("Gudang sekte", g2, sekte_bayar, func() -> void: sekte_bayar = true; sel = 0; _isi_siap()))
		body.add_child(tabs)
	_split()
	_rak = K.hbox(10)
	_rak.custom_minimum_size.y = 84
	body.add_child(_rak)
	_isi_siap()

func _isi_siap(to_action := false) -> void:
	var r := []
	for id: String in D.ITEMS:
		if not Barang.dagang(id) or _punya(id) < 1 or not Sekte.lapak.boleh_barang(kota, id, 1, 1, sekte_bayar).ok and not GS.kunci.has(id): continue
		var t: Dictionary = taruh.get(id, {})
		r.append({"id": id, "icon": id, "name": _nama(id), "sub": "Punya %d. Harga umum %d" % [_punya(id), Sekte.lapak.pantas(kota, id)], "right": "%d x %d" % [t.n, t.harga] if t else "", "right_col": K.GOLD, "nilai": Sekte.lapak.pantas(kota, id) * mini(_punya(id), 20), "dim": GS.kunci.has(id)})
	r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.nilai > b.nilai)
	_fill(r, "Tidak ada barang yang bisa dijual di %s. Beli dulu di pasar, atau bawa hasil bumi dari daerah lain." % ("gudang sekte" if sekte_bayar else "tasmu"), to_action)
	_isi_rak()

func _isi_rak() -> void:
	for c in _rak.get_children(): _rak.remove_child(c); c.queue_free()
	var L: RefCounted = Sekte.lapak
	for i in L.meja():
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(76, 76)
		p.add_theme_stylebox_override("panel", K.box(Color("4a3a2c") if i < taruh.size() else K.INK3, K.GOLD if i < taruh.size() else K.LINE, 2, Vector2(6, 6)))
		if i < taruh.size(): p.add_child(K.pic(K.icon(taruh.keys()[i]), Vector2(56, 56)))
		_rak.add_child(p)
	var c: Dictionary = L.boleh_buka(kota)
	var why: String = c.why if not c.ok else "Taruh barang di tikar dulu" if taruh.is_empty() else ""
	var t := K.para(why if why != "" else "Pembeli mengambil atau pergi, tanpa menawar. Aman, tapi untungnya lebih kecil." if pas else "%d dari %d tempat terisi. Harga yang agak tinggi memberi ruang untuk ditawar." % [taruh.size(), L.meja()], 22, MERAH if why != "" and not c.ok else K.MUTED)
	t.size_flags_vertical = SIZE_SHRINK_CENTER
	_rak.add_child(t)
	for x: Array in [["Pilihkan", func() -> void: _pilihkan(), not L.boleh_buka(kota).ok or rows.is_empty()], ["Harga pas: " + ("ya" if pas else "tidak"), func() -> void: pas = not pas; _isi_rak(); K.focus(_rak.find_child("mode", false, false)), false], ["Buka lapak", _mulai, why != ""]]:
		var b := K.button(x[0], x[1], x[0] == "Buka lapak")
		b.name = {"Pilihkan": "pilihkan", "Buka lapak": "buka"}.get(x[0], "mode")
		b.disabled = x[2]
		b.focus_mode = FOCUS_NONE if x[2] else FOCUS_ALL
		b.custom_minimum_size = Vector2(210, 64)
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		_rak.add_child(b)

## Mengisi tikar dengan barang paling bernilai, sedikit di atas harga umum.
func _pilihkan() -> void:
	taruh = {}
	for r: Dictionary in rows.filter(func(x: Dictionary) -> bool: return not GS.kunci.has(x.id)).slice(0, Sekte.lapak.meja()): taruh[r.id] = {"n": mini(_punya(r.id), _wajar(r.id)), "harga": _harga_awal(r.id), "gudang": sekte_bayar}
	Sfx.play("pickup")
	_isi_siap()
	K.focus(_rak.find_child("buka", false, false))
func _harga_awal(id: String) -> int: return mini(Sekte.lapak.harga_atas(kota, id), ceili(Sekte.lapak.pantas(kota, id) * 1.12))
func _wajar(id: String) -> int: return maxi(1, ceili(0.5 * Sekte.lapak.sisa_jatah(kota) / Sekte.lapak.pantas(kota, id)))

func _detail_lapak(id: String) -> void:
	var L: RefCounted = Sekte.lapak
	if _di != id:
		_di = id
		_isi = {"n": mini(_punya(id), _wajar(id)), "harga": _harga_awal(id)}
	var t: Dictionary = taruh.get(id, {})
	if t and t.gudang == sekte_bayar: _isi = t
	var ada: bool = t and t.gudang == sekte_bayar
	_title_block(id, _nama(id), "Sudah di tikar" if ada else "Punya %d" % _punya(id), D.ITEMS[id].desc)
	_setel(detail, "n", "Jumlah", str(_isi.n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["Semua", 1 << 30]], func(d: int) -> void: _isi.n = clampi(_isi.n + d, 1, _punya(id)); _baris(id))
	var lompat := maxi(2, L.pantas(kota, id) / 10)
	_setel(detail, "harga", "Harga satuan", str(_isi.harga), [["-%d" % lompat, -lompat], ["-1", -1], ["+1", 1], ["+%d" % lompat, lompat]], func(d: int) -> void:
		_isi.harga = clampi(_isi.harga + d, 1, L.harga_atas(kota, id))
		Sfx.play("tawar")
		_baris(id))
	var m: int = L.minat(kota, id, _isi.harga)
	var h := K.hbox(8)
	for i in 4:
		var kotak := ColorRect.new()
		kotak.custom_minimum_size = Vector2(44, 14)
		kotak.size_flags_vertical = SIZE_SHRINK_CENTER
		kotak.color = MINAT[i][1] if i == m else K.INK3
		h.add_child(kotak)
	h.add_child(K.label(" " + MINAT[m][0], 23, MINAT[m][1]))
	detail.add_child(h)
	_stat("Harga umum di sini", str(L.pantas(kota, id)))
	var modal: int = Sekte.pasar.modal(id, 1)
	if modal > 0: _stat("Kamu dulu beli", "%d sebuah" % modal)
	_ingat(id, 2)
	_act("Angkat dari tikar" if ada else "Taruh di tikar", ada or not GS.kunci.has(id) and (taruh.has(id) or taruh.size() < L.meja()), GS.tolak_jual(id) + "." if GS.kunci.has(id) else "Tikarmu sudah penuh. Angkat satu barang dulu.", func() -> void:
		if ada: taruh.erase(id)
		else: taruh[id] = {"n": _isi.n, "harga": _isi.harga, "gudang": sekte_bayar}
		_isi = _isi.duplicate()
		Sfx.play("pickup")
		_isi_siap(true))

## Angka di baris daftar ikut berubah tanpa mengulang daftar.
func _baris(id: String) -> void:
	if not taruh.has(id): return
	var l := list.get_child(sel).get_child(0).get_child(-1) as Label
	l.text = "%d x %d" % [taruh[id].n, taruh[id].harga]

func _mulai() -> void:
	var isi := taruh.keys().map(func(id: String) -> Dictionary: return {"id": id, "n": taruh[id].n, "harga": taruh[id].harga, "gudang": taruh[id].gudang})
	var c: Dictionary = Sekte.lapak.buka(kota, isi, pas)
	if not c.ok:
		Sfx.play("denied")
		Bus.toast.emit(c.why)
		return
	_buka_dunia()

# ---------- jaga ----------
func _buka_dunia() -> void:
	var L: RefCounted = Sekte.lapak
	_awal = {"nama": L.nama_dagang(kota), "tingkat": L.tingkat(kota), "total": L.tingkat(), "akrab": {}}
	for l: Dictionary in L.langganan(): _awal.akrab[l.id] = l.akrab
	_darah = GS.hp
	pas = L.s.sesi.pas
	dunia = Lapak.new()
	get_tree().get_first_node_in_group("player").get_parent().add_child(dunia)
	dunia.dibayar.connect(func(no: int, uang: int) -> void: _koin(dunia.di_layar(no), uang))
	Bus.pertempuran.connect(_ada_perang)
	get_tree().paused = false
	Sfx.play("quest_new")
	for no: int in L.antrean(): _datang(no)
	if L.s.sesi.aktif >= 0:              # permainan ditutup di tengah tawar-menawar
		_datang(L.s.sesi.aktif)
		_bicara(L.s.sesi.aktif)
	else: _jaga()

func _ada_perang(_info: Dictionary) -> void: _bahaya("Ada pertempuran! Tikarmu buru-buru digulung.")
func _bahaya(teks: String) -> void:
	if not fase in ["jaga", "tawar"]: return
	Bus.toast.emit(teks)
	_gulung()

func _panel_bawah(tinggi: float) -> VBoxContainer:
	_bersih()
	muat = Vector2(1896, 1056)
	_bawah = Control.new()
	add_child(_bawah)
	_bawah.set_anchors_preset(PRESET_BOTTOM_WIDE)
	_bawah.offset_left = 30; _bawah.offset_right = -30; _bawah.offset_top = -tinggi - 18; _bawah.offset_bottom = -18
	_bawah.mouse_filter = MOUSE_FILTER_IGNORE
	_bawah.draw.connect(func() -> void: K.draw_frame(_bawah, Rect2(Vector2.ZERO, _bawah.size)))
	var v := K.vbox(12)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 32)
	_bawah.add_child(v)
	return v

func _jaga() -> void:
	fase = "jaga"
	_jeda = 0.0
	dunia.bicara = -1
	var v := _panel_bawah(330)
	var atas := K.hbox(28)
	atas.add_child(K.label(_tempat(kota), 32, K.PAPER, "judul"))
	var waktu := Control.new()
	waktu.size_flags_horizontal = SIZE_EXPAND_FILL
	waktu.size_flags_vertical = SIZE_SHRINK_CENTER
	waktu.custom_minimum_size.y = 26
	waktu.draw.connect(func() -> void: _gambar_waktu(waktu))
	waktu.name = "waktu"
	atas.add_child(waktu)
	atas.add_child(K.pic(K.icon("stone"), Vector2(36, 36)))
	_uang_ = K.label(K.num(Sekte.lapak.s.sesi.uang), 32, K.GOLD)
	atas.add_child(_uang_)
	if pas: atas.add_child(_tombol("lewati", "Percepat sampai habis", _percepat, ""))
	atas.add_child(_tombol("gulung", "Gulung tikar", _tanya, "Esc"))
	v.add_child(atas)
	_antre = K.hbox(14)
	_antre.custom_minimum_size.y = 124
	v.add_child(_antre)
	_rak = K.hbox(14)
	v.add_child(_rak)
	_isi_jaga()

func _tombol(nama_: String, teks: String, cb: Callable, tombol: String) -> Button:
	var b := K.button((tombol + "  " if tombol != "" and not Bus.sentuh else "") + teks, cb)
	b.name = nama_
	b.focus_mode = FOCUS_NONE           # selama lapak buka semuanya punya tombol papan tik sendiri
	return b

func _gambar_waktu(c: Control) -> void:
	var f := clampf(Sekte.lapak.s.sesi.get("ms", 0) / DURASI, 0.0, 1.0)
	var y := c.size.y * 0.5
	c.draw_rect(Rect2(0, y - 4, c.size.x, 8), K.INK3)
	c.draw_rect(Rect2(0, y - 4, c.size.x * f, 8), Color("d98a3a").lerp(Color("7a4a8a"), f))
	c.draw_circle(Vector2(clampf(c.size.x * f, 12, c.size.x - 12), y), 12, Color("ffd36a").lerp(Color("ff8a5a"), f))

func _isi_jaga() -> void:
	if fase != "jaga" or not is_instance_valid(_antre): return
	_uang_.text = K.num(Sekte.lapak.s.sesi.uang)
	for w: Container in [_antre, _rak]: for c in w.get_children(): w.remove_child(c); c.queue_free()
	var no_: Array = Sekte.lapak.antrean()
	if no_.is_empty():
		var t := K.para("Harga pas: orang mengambil sendiri dan membayar." if pas else "Belum ada yang menawar. Sebentar lagi pasti ada yang mampir.", 26, K.MUTED)
		t.size_flags_vertical = SIZE_SHRINK_CENTER
		_antre.add_child(t)
	for i in mini(no_.size(), 4):
		var o: Dictionary = _orang[no_[i]]
		var b := _tombol("orang_%d" % i, "", _layani.bind(no_[i]), "")
		b.custom_minimum_size = Vector2(436, 124)
		b.clip_contents = true
		b.add_theme_stylebox_override("normal", K.box(K.INK3, K.GOLD if o.langganan != "" else K.JADE_DK, 2))
		b.add_theme_stylebox_override("hover", K.box(Color("1c4a45"), K.JADE, 3))
		var h := K.hbox(12)
		h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		h.offset_left = 8; h.offset_right = -10
		h.add_child(K.pic(_potret(o, o.raut), Vector2(112, 112)))
		var v := K.vbox(0)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		v.add_child(K.label(("" if Bus.sentuh else "%s  " % (Bus.tombol("interact") if i == 0 else str(i + 1))) + o.nama, 24, K.GOLD))
		var barang := K.hbox(6)
		barang.add_child(K.pic(K.icon(o.barang), Vector2(34, 34)))
		barang.add_child(K.label("%d %s" % [o.n, _nama(o.barang)], 21))
		v.add_child(barang)
		var s := K.label("Mulai bosan menunggu" if o.tunggu > 32.0 else "Langgananmu" if o.langganan != "" else "Baru datang" if o.tunggu < 10.0 else "Masih menunggu", 20, MERAH if o.tunggu > 32.0 else K.MUTED)
		s.name = "sabar"
		v.add_child(s)
		for l: Control in v.get_children(): if l is Label: l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		h.add_child(v)
		b.add_child(h)
		_antre.add_child(b)
	if no_.size() > 4: _antre.add_child(K.label("+%d lagi" % (no_.size() - 4), 24, K.MUTED))
	for x: Dictionary in Sekte.lapak.s.sesi.barang:
		var h := K.hbox(8)
		h.custom_minimum_size.x = 270
		var ic := K.pic(K.icon(x.id), Vector2(52, 52))
		if x.sisa < 1: ic.modulate = Color(0.45, 0.45, 0.5)
		h.add_child(ic)
		var v := K.vbox(-6)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		var l := K.label(_nama(x.id), 20, K.MUTED if x.sisa < 1 else K.PAPER)
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(l)
		v.add_child(K.label("Habis" if x.sisa < 1 else "Sisa %d, @%d" % [x.sisa, x.harga], 20, K.JADE if x.sisa < 1 else K.MUTED))
		h.add_child(v)
		_rak.add_child(h)

func _potret(o: Dictionary, raut: String) -> Texture2D:
	var id: String = o.wajah if o.get("wajah", "") != "" else o.rupa
	var t := K.wajah(id) as AtlasTexture
	if t.region.size.x == 64: t.region.position.x = 64 * RAUT[raut]
	return t

func _datang(no: int) -> void:
	var o: Dictionary = Sekte.lapak.tampak(no)
	o.tunggu = 0.0
	_orang[no] = o
	dunia.datang(no, o.rupa, o.teks)

## Kejadian dari lapak.maju() dan dari tiap aksi: orang datang, langsung membeli, cuma melihat, atau bosan.
func _kejadian(daftar: Array, puas := -1) -> void:
	var ubah := false
	for e: Dictionary in daftar:
		if e.no < 0: continue
		ubah = true
		match e.jenis:
			"datang":
				_datang(e.no)
				Sfx.play("talk", Vector2.INF, -6.0)
			"beli", "lihat":
				var o: Dictionary = Sekte.lapak.tampak(e.no)
				dunia.datang(e.no, o.rupa, e.teks, e.uang, true)
				if e.jenis == "beli": _tamu.append({"nama": o.nama, "o": o, "uang": e.uang, "puas": puas})
			"pergi":
				if _orang.has(e.no): dunia.pulang(e.no, e.teks)
				else: dunia.datang(e.no, Sekte.lapak.tampak(e.no).rupa, e.teks, 0, true)
	if not ubah: return
	dunia.segar()
	_isi_jaga()

func _maju(dt: float) -> void:
	var x: Dictionary = Sekte.lapak.s.sesi
	var puas: int = x.puas
	var e: Array = Sekte.lapak.maju(dt)
	var beli := e.filter(func(k: Dictionary) -> bool: return k.jenis == "beli").size()
	_kejadian(e, (x.puas - puas) / beli if beli > 0 else -1)

func _percepat() -> void:
	while not Sekte.lapak.habis(): _maju(30.0)
	_gulung()

func _process(dt: float) -> void:
	if not fase in ["jaga", "tawar"]: return
	_t += dt
	if GS.hp < _darah - 0.5: return _bahaya("Ada yang menyerang! Tikarmu buru-buru digulung.")
	_darah = GS.hp
	if _tanya_: return
	if fase == "tawar":
		_goyang = maxf(0.0, _goyang - dt * 2.4)
		_wajah.queue_redraw()
		if _jeda > 0.0:
			_jeda -= dt
			if _jeda <= 0.0: _jaga()
		return
	var sepi: bool = Sekte.lapak.antrean().is_empty()
	for no: int in Sekte.lapak.antrean():
		var lama: float = _orang[no].tunggu
		_orang[no].tunggu += dt
		if lama < 10.0 and _orang[no].tunggu >= 10.0 or lama < 32.0 and _orang[no].tunggu >= 32.0: _isi_jaga()
	_maju(minf(dt, 0.1) * (4.0 if sepi else 1.0))      # tidak ada yang menunggu: waktu sepi dipercepat
	var w := _bawah.find_child("waktu", true, false) as Control
	if w: w.queue_redraw()
	_lama = _lama + dt if Sekte.lapak.habis() else 0.0
	if _lama > 2.8: _gulung()

func _layani(no: int) -> void:
	if fase != "jaga" or _tanya_ or not dunia.sampai(no): return
	var c: Dictionary = Sekte.lapak.layani(no)
	if not c.ok: Bus.toast.emit(c.why); return
	_bicara(no)

# ---------- tawar ----------
var _kini := -1
func _bicara(no: int) -> void:
	_kini = no
	fase = "tawar"
	_pilih_bonus = false
	_naik = 0
	dunia.bicara = no
	dunia.diam(no)
	_raut = ""
	var o: Dictionary = Sekte.lapak.tampak(no)
	harga = _saran(o)
	_layar_tawar()
static func _saran(o: Dictionary) -> int: return clampi(o.minta - (o.minta - o.tawar) / 4, mini(o.tawar + 1, o.minta), o.minta)

func _layar_tawar(hasil := {}) -> void:
	var L: RefCounted = Sekte.lapak
	var o: Dictionary = L.tampak(_kini)
	if hasil: o.raut = {"laku": "senyum", "pergi": "biasa" if hasil.aksi == "relakan" else "marah"}[hasil.hasil]
	if o.raut != _raut and _raut != "": _goyang = 1.0
	_raut = o.raut
	var luar := _panel_bawah(430)
	luar.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 28)
	luar.offset_left = 420
	_wajah = Control.new()
	_wajah.mouse_filter = MOUSE_FILTER_IGNORE
	_wajah.position = Vector2(18, -26)
	_wajah.size = Vector2(384, 448)
	_wajah.draw.connect(_gambar_wajah.bind(_potret(o, o.raut), hasil.get("hasil", "")))
	_bawah.add_child(_wajah)
	if o.cerita != "" and not hasil: _gelembung(o)
	var h := K.hbox(34)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	luar.add_child(h)
	h.add_child(_kolom_orang(o, hasil))
	if hasil: h.add_child(_kolom_hasil(o, hasil)); return
	h.add_child(_kolom_harga(o))
	h.add_child(_kolom_bonus() if _pilih_bonus else _kolom_tombol(o))

## Cerita langganan: gelembung lebar di atas panel, supaya kabarnya terbaca tanpa menggeser yang lain.
func _gelembung(o: Dictionary) -> void:
	var p := PanelContainer.new()
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", K.box(K.PAPER, K.INK, 3, Vector2(24, 14)))
	var l := K.para(o.cerita, 25, TINTA)
	l.custom_minimum_size.x = 1000
	p.add_child(l)
	_bawah.add_child(p)
	p.anchor_top = 0.0
	p.grow_vertical = GROW_DIRECTION_BEGIN
	p.offset_left = 420; p.offset_right = 1470
	p.offset_top = -14; p.offset_bottom = -14

func _gambar_wajah(gambar: Texture2D, hasil: String) -> void:
	var napas := roundf(sin(_t * 2.2) * 2.0) * 2.0
	var p := Vector2(0, 58 + napas)
	match _raut:
		"marah": p.x += roundf(sin(_goyang * 40.0) * _goyang * 5.0) * 2.0
		"kaget": p.y -= roundf(sin(_goyang * PI) * 9.0) * 2.0
		"senyum": p.y -= roundf(absf(sin(_goyang * TAU)) * 9.0) * 2.0
		_: p.y += roundf(sin(_goyang * PI) * 4.0) * 2.0
	var c := Color.WHITE
	if hasil == "pergi":
		var pergi := clampf((HASIL - _jeda) * 1.1 - 0.7, 0.0, 1.0)      # berbalik sesudah ucapannya terbaca
		p.x -= roundf(pergi * 30.0) * 6.0
		c.a = 1.0 - pergi
	_wajah.draw_texture_rect(gambar, Rect2(p, Vector2(384, 384)), false, c)

func _kolom_orang(o: Dictionary, hasil: Dictionary) -> Control:
	var v := K.vbox(6)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.custom_minimum_size.x = 530
	var h := K.hbox(16)
	h.add_child(K.label(o.nama, 32, K.GOLD, "judul"))
	if o.langganan != "":
		var s := K.hati(roundi(o.akrab / 20.0), 5, 3.0)
		s.size_flags_vertical = SIZE_SHRINK_CENTER
		h.add_child(s)
	if o.butuh: h.add_child(K.label("Sedang susah", 21, K.QI))
	for c: Control in h.get_children(): c.size_flags_vertical = SIZE_SHRINK_CENTER
	v.add_child(h)
	var p := PanelContainer.new()
	p.custom_minimum_size.y = 96
	p.add_theme_stylebox_override("panel", K.box(K.PAPER, K.INK, 3, Vector2(20, 10)))
	var t := K.para(o.teks, 26, TINTA)
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(t)
	v.add_child(p)
	if hasil:
		if hasil.kabar != "": v.add_child(K.para(hasil.kabar, 23, K.GOLD))
		return v
	v.add_child(_isyarat("Tangannya", o.gerak))
	v.add_child(_isyarat("Sabarnya", o.badan))
	v.add_child(K.para("%s: %s" % [o.watak, o.kiat] if o.watak != "" else o.ciri, 20, K.QI if o.watak != "" else K.MUTED))
	return v

func _isyarat(judul: String, teks: String) -> Control:
	var h := K.hbox(12)
	var j := K.label(judul, 20, K.JADE)
	j.custom_minimum_size.x = 112
	h.add_child(j)
	h.add_child(K.para(teks, 24))
	return h

func _kolom_harga(o: Dictionary) -> Control:
	var v := K.vbox(8)
	v.custom_minimum_size.x = 410
	var h := K.hbox(12)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(K.pic(K.icon(o.barang), Vector2(64, 64)))
	var l := K.label("%d %s" % [o.n, _nama(o.barang)], 25)
	l.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(l)
	v.add_child(h)
	var modal: int = Sekte.pasar.modal(o.barang, o.n)
	var umum: int = Sekte.lapak.pantas(kota, o.barang) * o.n
	var geser := Control.new()
	geser.name = "geser"
	geser.custom_minimum_size = Vector2(410, 190)
	geser.draw.connect(_gambar_geser.bind(geser, o, umum, modal))
	geser.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouse and (e.button_mask & MOUSE_BUTTON_MASK_LEFT or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			_setel_harga(roundi(remap(clampf((e.position.x - 30.0) / (geser.size.x - 60.0), 0.0, 1.0), 0.0, 1.0, o.tawar, o.minta))))
	v.add_child(geser)
	var c := K.hbox(20)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(K.label("Harga umum %d" % umum, 21, K.QI))      # warnanya sama dengan tandanya di rel
	if modal > 0: c.add_child(K.label("Modalmu %d" % modal, 21, MERAH))
	v.add_child(c)
	return v

## Rel harga: tawarannya di kiri, mintamu di kanan, tumpukan koin yang digeser di antaranya.
func _gambar_geser(c: Control, o: Dictionary, umum: int, modal: int) -> void:
	var y := 118.0
	var a := 30.0
	var b := c.size.x - 30.0
	if o.tawar >= o.minta:
		K.text_mid(c, "judul", str(o.tawar), Vector2(c.size.x * 0.5, 66), 60, K.GOLD, 8)
		K.text_mid(c, "isi", "Dia setuju dengan hargamu", Vector2(c.size.x * 0.5, 130), 24, K.JADE)
		return
	var letak := func(h: float) -> float: return remap(h, o.tawar, o.minta, a, b)
	c.draw_rect(Rect2(a - 4, y - 7, b - a + 8, 14), K.INK)
	c.draw_rect(Rect2(a, y - 3, b - a, 6), K.LINE)
	c.draw_rect(Rect2(a, y - 3, letak.call(harga) - a, 6), K.GOLD)
	for t: Array in [[umum, K.QI], [modal, MERAH]]:
		if t[0] <= o.tawar or t[0] >= o.minta: continue
		c.draw_rect(Rect2(letak.call(t[0]) - 2, y - 14, 4, 28), t[1])
	var x: float = letak.call(harga)
	c.draw_rect(Rect2(x - 13, y - 21, 26, 42), K.INK)
	c.draw_rect(Rect2(x - 10, y - 18, 20, 36), K.GOLD)
	c.draw_rect(Rect2(x - 10, y - 18, 20, 5), Color("fff3c0"))
	K.text_mid(c, "judul", str(harga), Vector2(clampf(x, 60, c.size.x - 60), 54), 50, K.GOLD, 8)
	var dia := "Dia %d" % o.tawar
	K.text_at(c, "isi", dia, Vector2(a - 20, 172), 24, K.PAPER)
	if _naik > 0: K.text_at(c, "isi", "naik %d" % _naik, Vector2(a - 8 + K.font().get_string_size(dia, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, 172), 24, K.JADE)
	var kamu := "Kamu %d" % o.minta
	K.text_at(c, "isi", kamu, Vector2(b + 20 - K.font().get_string_size(kamu, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, 172), 24, K.PAPER)

func _setel_harga(h: int) -> void:
	var o: Dictionary = Sekte.lapak.tampak(_kini)
	if _jeda > 0.0 or o.tawar >= o.minta: return
	h = clampi(h, o.tawar + 1, o.minta)
	if h == harga: return
	harga = h
	Sfx.play("tawar", Vector2.INF, -4.0, lerpf(0.85, 1.25, float(h - o.tawar) / (o.minta - o.tawar)))
	_bawah.find_child("geser", true, false).queue_redraw()
	var t := _bawah.find_child("sebut", true, false)
	if t: t.find_child("judul", true, false).text = _teks_sebut(o)
func _teks_sebut(o: Dictionary) -> String: return Bus.awalan("interact") + ("Bertahan di %d" % harga if harga >= o.minta else "Sebut %d" % harga)

func _kolom_tombol(o: Dictionary) -> Control:
	var L: RefCounted = Sekte.lapak
	var v := K.vbox(8)
	v.custom_minimum_size.x = 390
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(_aksi_tombol("sebut", _teks_sebut(o), "Geser koinnya untuk mengubah harga" if Bus.sentuh else "Panah kiri kanan mengubah harga", L.boleh("tawar", harga), func() -> void: _lakukan("tawar", harga), true))
	v.add_child(_aksi_tombol("setuju", ("" if Bus.sentuh else "Spasi  ") + "Jual %d" % o.tawar, "Terima tawarannya", L.boleh("setuju"), func() -> void: _lakukan("setuju")))
	var ada := _bonus_bisa()
	g.add_child(_aksi_tombol("puji", "1  Puji", "Jujur soal barangnya", L.boleh("puji"), func() -> void: _lakukan("puji")))
	g.add_child(_aksi_tombol("bonus", "2  Bonus", "Tambah sedikit gratis", {"ok": true} if ada else {"ok": false, "why": "Sudah diberi" if L.boleh("bonus", "").why.begins_with("Dia") else "Tak ada barang kecil"}, func() -> void: _pilih_bonus = true; _layar_tawar()))
	g.add_child(_aksi_tombol("bual", "3  Bual", "Manjur, tapi berisiko", L.boleh("bual"), func() -> void: _lakukan("bual")))
	g.add_child(_aksi_tombol("relakan", "4  Relakan", "Biarkan dia pergi", L.boleh("relakan"), func() -> void: _lakukan("relakan")))
	v.add_child(g)
	return v

## Tombol dua baris: tulisannya, lalu artinya atau alasan kenapa mati.
func _aksi_tombol(nama_: String, judul: String, ket: String, c: Dictionary, cb: Callable, utama := false) -> Button:
	if Bus.sentuh and judul[1] == " ": judul = judul.substr(3)      # "1  Puji"
	var b := _tombol(nama_, "", cb, "")
	if utama:
		b.add_theme_stylebox_override("normal", K.art_box("button_red", 2, 8, Vector2(22, 8)))
		b.add_theme_stylebox_override("hover", K.art_box("button_red", 2, 8, Vector2(22, 8), Color(1.3, 1.3, 1.3)))
	b.disabled = not c.ok
	b.custom_minimum_size = Vector2(196, 78)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	var v := K.vbox(-4)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	for x: Array in [[judul, 25, K.PAPER if c.ok else K.MUTED], [ket if c.ok else c.why, 17, K.MUTED if c.ok else MERAH]]:
		var l := K.para(x[0], x[1], x[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.name = "judul" if v.get_child_count() == 0 else "ket"
		v.add_child(l)
	v.offset_left = 10; v.offset_right = -10
	b.add_child(v)
	return b

func _bonus_bisa() -> Array:
	var x: Array = Sekte.lapak.s.sesi.barang.map(func(b: Dictionary) -> String: return b.id)
	for id: String in GS.inv: if not id in x and D.ITEMS.has(id) and Barang.dagang(id): x.append(id)
	return x.filter(func(id: String) -> bool: return Sekte.lapak.boleh("bonus", id).ok).slice(0, 4)

func _kolom_bonus() -> Control:
	var v := K.vbox(8)
	v.custom_minimum_size.x = 390
	v.add_child(K.label("Mau kasih apa?", 24, K.GOLD))
	var i := 0
	for id: String in _bonus_bisa():
		i += 1
		var b := _tombol("bonus_%d" % i, "%d  %d %s" % [i, Sekte.lapak.bonus_n(id), _nama(id)], func() -> void: _pilih_bonus = false; _lakukan("bonus", id), "")
		b.icon = K.icon(id)
		b.add_theme_constant_override("icon_max_width", 36)
		b.clip_text = true
		v.add_child(b)
	v.add_child(_tombol("batal", "Tidak jadi", func() -> void: _pilih_bonus = false; _layar_tawar(), "Esc"))
	return v

func _lakukan(aksi: String, nilai: Variant = null) -> void:
	if fase != "tawar" or _jeda > 0.0 or _tanya_: return
	var L: RefCounted = Sekte.lapak
	var x: Dictionary = L.s.sesi
	var puas: int = x.puas
	var dulu: int = L.tampak(_kini).tawar
	var h: Dictionary = L.callv(aksi, [nilai] if nilai != null else [])
	if not h.ok:
		Sfx.play("denied")
		Bus.toast.emit(h.why)
		return
	var o: Dictionary = L.tampak(_kini)
	dunia.segar()
	if h.hasil == "lanjut":
		harga = _saran(o)
		_naik = o.tawar - dulu
		Sfx.play({"puji": "pickup", "bonus": "pickup", "bual": "talk"}.get(aksi, "tawar"))
		_layar_tawar()
		_kejadian(h.kejadian)
		return
	h.aksi = aksi
	_orang.erase(_kini)
	dunia.bicara = -1
	dunia.pulang(_kini)
	_jeda = HASIL
	if h.hasil == "laku": _tamu.append({"nama": o.nama, "o": o, "uang": h.uang, "puas": x.puas - puas})
	_layar_tawar(h)
	_goyang = 1.0
	if h.hasil == "laku":
		_koin(_bawah.global_position + Vector2(210, 150), h.uang)
	else: Sfx.play("ui_close" if aksi == "relakan" else "denied")
	_kejadian(h.kejadian)

func _kolom_hasil(o: Dictionary, h: Dictionary) -> Control:
	var v := K.vbox(6)
	v.custom_minimum_size.x = 830
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var laku: bool = h.hasil == "laku"
	var judul := "+%s" % K.num(h.uang) if laku else "Kamu ketahuan membual" if h.aksi == "bual" else "Tidak apa-apa" if h.aksi == "relakan" else "Dia pergi"
	var a := K.label(judul, 76 if laku else 52, K.GOLD if laku else K.MUTED if h.aksi == "relakan" else MERAH, "judul")
	var ket: String
	if laku:
		var puas: int = _tamu[-1].puas
		ket = "%d %s. %s" % [o.n, _nama(o.barang), "Dia pulang dengan senyum lebar." if puas >= 75 else "Dia puas." if puas >= 55 else "Dia merasa cukup adil." if puas >= 40 else "Dia bayar sambil menggerutu."]
	else: ket = "Seisi pasar mendengarnya." if h.aksi == "bual" else "Kapan-kapan dia mungkin mampir lagi." if h.aksi == "relakan" else "Sabarnya habis. Barangnya kembali ke tikar."
	for l: Label in [a, K.label(ket, 25)]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	a.pivot_offset = Vector2(415, 50)
	a.scale = Vector2.ONE * 0.6
	a.create_tween().tween_property(a, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return v

## Koin melompat dari pembeli ke pundi-pundi di kanan bawah.
func _koin(dari: Vector2, uang: int) -> void:
	Sfx.play("koin_banyak" if uang >= 1000 else "coin")
	var tuju := Vector2(size.x - 330, size.y - 300)
	if fase == "jaga" and is_instance_valid(_uang_): tuju = _uang_.global_position + Vector2(-20, 18)
	for i in clampi(3 + uang / 25, 3, 14):
		var c := K.pic(K.icon("stone"), Vector2(36, 36))
		c.position = dari + Vector2(randf_range(-30, 30), 0)
		c.z_index = 5
		add_child(c)
		var t := c.create_tween()
		var naik := c.position + Vector2(randf_range(-70, 70), randf_range(-120, -50))
		t.tween_interval(i * 0.035)
		t.tween_property(c, "position", naik, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(c, "position", tuju, 0.34).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_callback(c.queue_free)

# ---------- papan tombol ----------
func _input(e: InputEvent) -> void:
	if not fase in ["jaga", "tawar"] or not e is InputEventKey or not e.pressed: return
	var k: int = e.physical_keycode
	if k in [KEY_F11] or e.alt_pressed: return
	get_viewport().set_input_as_handled()
	var kiri: bool = e.is_action("left")
	if fase == "tawar" and _jeda <= 0.0 and not _tanya_ and not _pilih_bonus and (kiri or e.is_action("right") or e.is_action("up") or e.is_action("down")):
		var o: Dictionary = Sekte.lapak.tampak(_kini)
		var n: int = maxi(1, (o.minta - o.tawar) / (30 if kiri or e.is_action("right") else 6))
		return _setel_harga(harga + (-n if kiri or e.is_action("down") else n))
	if e.is_echo(): return
	if _tanya_: return _tekan(_tanya_, "ya" if e.is_action("interact") or k == KEY_ENTER else "tidak" if e.is_action("menu") else "")
	if e.is_action("menu"):
		if _pilih_bonus: _tekan(_bawah, "batal")
		else: _tanya()
		return
	if _jeda > 0.0: _jeda = 0.0; return _jaga()
	var angka: int = k - KEY_0 if k > KEY_0 and k <= KEY_9 else 1 if e.is_action("interact") or k == KEY_ENTER else 0
	if fase == "jaga": return _tekan(_bawah, "orang_%d" % (angka - 1))
	if _pilih_bonus: return _tekan(_bawah, "bonus_%d" % angka)
	if e.is_action("interact") or k == KEY_ENTER: _tekan(_bawah, "sebut")
	elif k == KEY_SPACE: _tekan(_bawah, "setuju")
	elif angka in [1, 2, 3, 4]: _tekan(_bawah, ["puji", "bonus", "bual", "relakan"][angka - 1])
func _tekan(di: Node, nama_: String) -> void:
	if nama_ == "": return
	var b := di.find_child(nama_, true, false) as Button
	if b == null: return
	if b.disabled: Sfx.play("denied")
	else: b.pressed.emit()

func _tanya() -> void:
	if _tanya_: return
	_tanya_ = PanelContainer.new()
	_tanya_.add_theme_stylebox_override("panel", K.art_box("panel", 3, 12, Vector2(46, 40)))
	var v := K.vbox(18)
	v.add_child(K.label("Gulung tikar sekarang?", 36, K.PAPER, "judul"))
	v.add_child(K.label("Yang masih menunggu akan pulang. Barang sisa kembali kepadamu.", 24, K.MUTED))
	var h := K.hbox(14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(_tombol("ya", "Gulung tikar", _gulung, Bus.tombol("interact")))
	h.add_child(_tombol("tidak", "Lanjut berjualan", func() -> void: _tanya_.queue_free(); _tanya_ = null, "Esc"))
	v.add_child(h)
	_tanya_.add_child(v)
	add_child(_tanya_)
	_tanya_.set_anchors_and_offsets_preset(PRESET_CENTER)
	_tanya_.grow_horizontal = GROW_DIRECTION_BOTH
	_tanya_.grow_vertical = GROW_DIRECTION_BOTH

# ---------- usai ----------
func _gulung() -> void:
	if not fase in ["jaga", "tawar"]: return
	var r: Dictionary = Sekte.lapak.tutup()
	get_tree().paused = true
	if is_instance_valid(dunia): dunia.queue_free()
	_usai(r)

func _usai(r: Dictionary) -> void:
	fase = "usai"
	_bersih()
	var L: RefCounted = Sekte.lapak
	kota = r.kota
	_frame(Vector2(1640, 980), "Tikar digulung", "結")
	_purse.text = K.num(GS.stones)
	Sfx.play("quest_done" if r.laba > 0 else "page")
	var atas := K.hbox(20)
	for x: Array in [["Untung" if r.laba >= 0 else "Rugi", K.num(absi(r.laba)), K.GOLD if r.laba >= 0 else MERAH], ["Uang masuk", K.num(r.uang), K.PAPER], ["Pembeli", "%d dari %d" % [r.laku, r.laku + r.lewat], K.PAPER], ["Rata-rata puas", "%d%%" % r.puas if r.laku > 0 else "-", K.PAPER if r.laku == 0 or r.puas >= 40 and r.puas < 55 else K.JADE if r.puas >= 55 else MERAH]]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", K.box(K.INK2, K.JADE_DK, 2, Vector2(24, 10)))
		var v := K.vbox(2)
		v.add_child(K.label(x[0], 22, K.MUTED)); v.add_child(K.label(x[1], 44, x[2], "judul"))
		p.add_child(v)
		atas.add_child(p)
	body.add_child(atas)
	if not _tamu.is_empty():
		var w := K.hbox(10)
		for t: Dictionary in _tamu.slice(0, 11):
			var v := K.vbox(0)
			v.custom_minimum_size.x = 128
			v.add_child(K.pic(_potret(t.o, "senyum" if t.puas >= 55 else "biasa" if t.puas >= 40 else "sedih"), Vector2(96, 96)))
			var l := K.label(t.nama, 18, K.PAPER)
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			var u := K.label("+" + K.num(t.uang), 21, K.GOLD)
			for q: Label in [l, u]: q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(q)
			w.add_child(v)
		body.add_child(w)
	var h := K.hbox(40)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(h)
	var kiri := K.vbox(8)
	kiri.custom_minimum_size.x = 740
	h.add_child(kiri)
	var laris := -1
	for b: Dictionary in r.barang: laris = maxi(laris, b.laku)
	for b: Dictionary in r.barang:
		var q := K.hbox(12)
		q.add_child(K.pic(K.icon(b.id), Vector2(44, 44)))
		var l := K.label(_nama(b.id), 23)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		q.add_child(l)
		if b.laku == laris and laris > 0: q.add_child(K.label("Terlaris", 21, K.GOLD))
		q.add_child(K.label("laku %d, sisa %d%s" % [b.laku, b.sisa, ", bonus %d" % b.bonus if b.bonus > 0 else ""], 22, K.MUTED))
		kiri.add_child(q)
	detail = K.vbox(12)
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(detail)
	if r.saing != "": detail.add_child(K.para({"menang": "Hari ini lapakmu mengalahkan lapak sebelah.", "seri": "Melawan lapak sebelah, hari ini seri.", "kalah": "Hari ini lapak sebelah lebih ramai."}[r.saing], 25, {"menang": K.JADE, "seri": K.PAPER, "kalah": MERAH}[r.saing]))
	_stat("Nama dagang di " + _tempat(kota), L.gelar(kota))
	var ke: int = L.menuju(kota)
	if ke > 0: _batang("%s%d hari ini" % ["+" if r.nama >= 0 else "", r.nama], float(L.nama_dagang(kota)) / ke, "%d dari %d menuju %s" % [L.nama_dagang(kota), ke, L.TINGKAT[L.tingkat(kota) + 1]], K.JADE)
	if _awal and L.tingkat(kota) > _awal.tingkat: detail.add_child(K.para("Di sini kamu sekarang dipanggil %s." % L.gelar(kota), 25, K.GOLD))
	if _awal and L.tingkat() > _awal.total: detail.add_child(K.para("Semua kota mengenalmu sebagai %s. Tikarmu muat %d macam barang." % [L.gelar(), L.meja()], 25, K.GOLD))
	if _awal: for l: Dictionary in L.langganan():
		var dulu: int = _awal.akrab.get(l.id, -1)
		if dulu < 30 and l.akrab >= 30: detail.add_child(K.para("%s sekarang jadi langgananmu." % l.nama, 24, K.JADE))
		elif dulu < 0: detail.add_child(K.para("Kenalan baru: %s. %s" % [l.nama, l.ciri], 23, K.PAPER))
		elif l.akrab < dulu: detail.add_child(K.para("%s kecewa padamu." % l.nama, 23, MERAH))
	for t: String in L.besok(kota).slice(0, 2): detail.add_child(K.para(t, 23, K.QI))
	if _tamu.is_empty(): detail.add_child(K.para("Belum ada yang membeli. Coba turunkan harga, atau bawa barang yang dicari orang sini.", 24, K.MUTED))
	var c: Dictionary = L.boleh_buka(kota)
	var bawah := K.hbox(14)
	bawah.add_child(K.para("" if c.ok else c.why, 22, K.MUTED))
	bawah.add_child(K.button("Buku dagang", func() -> void: ui.open("buku", null, "lapak")))
	var lagi := K.button("Gelar lagi", func() -> void: taruh = {}; _tamu = []; _orang = {}; _siap())
	lagi.disabled = not c.ok
	lagi.focus_mode = FOCUS_ALL if c.ok else FOCUS_NONE
	bawah.add_child(lagi)
	var selesai := K.button("Selesai", ui.close, true)
	selesai.custom_minimum_size.x = 200
	bawah.add_child(selesai)
	body.add_child(bawah)
	K.focus(selesai)
