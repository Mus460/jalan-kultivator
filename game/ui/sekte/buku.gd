extends "res://ui/sekte/pasar.gd"
## Buku dagang: untung harian, barang terbaik, ingatan harga, langganan, dan nama dagang tiap kota. Hanya membaca Sekte.lapak.
const Data := preload("res://logic/sekte/data/pembeli.gd")
const JALUR := {"lapak": "Lapak", "eceran": "Pasar", "pasar": "Pasar", "kios": "Kios", "karavan": "Karavan", "pesanan": "Pesanan", "lelang": "Lelang"}
var _hari_: Label
var _tunjuk := -1

func _buku() -> void:
	kota = World.peta
	if not Sekte.lapak.s.buku.has(kota): Sekte.lapak.catat(kota)
	_frame(Vector2(1600, 980), "Buku dagang", "帳")
	var tabs := K.hbox(10)
	var g := ButtonGroup.new()
	for x: Array in [["untung", "Untung rugi"], ["harga", "Ingatan harga"], ["langganan", "Langganan"], ["nama", "Nama dagang"]]:
		tabs.add_child(_tab(x[1], g, x[0] == "untung", func() -> void: bagian = x[0]; sel = 0; _segar()))
	body.add_child(tabs)
	bagian = "untung"
	_segar()
	K.focus(tabs.get_child(0))

func _segar(_a := false) -> void:
	while body.get_child_count() > 2:
		var c := body.get_child(-1)
		body.remove_child(c); c.queue_free()
	_purse.text = K.num(GS.stones)
	if bagian == "untung": return _untung()
	_split()
	var r: Array = call("_daftar_" + bagian)
	_fill(r, {"harga": "Kamu belum mencatat harga apa pun. Buka pasar di kota mana saja, harganya langsung ikut tertulis di sini.", "langganan": "Belum ada pembeli yang kamu kenal. Gelar lapakmu, nanti wajah yang sama akan datang lagi.", "nama": ""}[bagian])

# ---------- untung rugi ----------
func _untung() -> void:
	var L: RefCounted = Sekte.lapak
	var g: Array = L.grafik()
	var jumlah := 0
	var masuk := 0
	for x: Dictionary in g: jumlah += x.laba; masuk += x.uang
	var atas := K.hbox(16)
	for x: Array in [["%s %d hari ini" % ["Untung" if jumlah >= 0 else "Rugi", g.size()], K.num(absi(jumlah)), K.GOLD if jumlah >= 0 else MERAH], ["Uang masuk", K.num(masuk), K.PAPER], ["Untung selama ini", K.num(Sekte.pasar.s.laba), K.PAPER], ["Dikenal sebagai", L.gelar(), K.JADE]]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", K.box(K.INK2, K.JADE_DK, 2, Vector2(22, 8)))
		var v := K.vbox(4)
		v.add_child(K.label(x[0], 21, K.MUTED)); v.add_child(K.label(x[1], 38, x[2], "judul"))
		p.add_child(v)
		atas.add_child(p)
	body.add_child(atas)
	_hari_ = K.label("", 23, K.PAPER)
	body.add_child(_hari_)
	var c := Control.new()
	c.custom_minimum_size.y = 300
	c.focus_mode = FOCUS_ALL
	c.name = "grafik"
	c.draw.connect(_gambar_grafik.bind(c, g))
	c.gui_input.connect(func(e: InputEvent) -> void:
		var i := _tunjuk
		if e is InputEventMouseMotion: i = int((e.position.x - 90.0) / ((c.size.x - 90.0) / g.size()))
		elif e.is_action_pressed("ui_left", true) and i > 0: i -= 1; c.accept_event()
		elif e.is_action_pressed("ui_right", true) and i < g.size() - 1: i += 1; c.accept_event()
		_tunjuk_hari(c, g, i))
	for x: Signal in [c.focus_entered, c.focus_exited]: x.connect(c.queue_redraw)
	body.add_child(c)
	_tunjuk_hari(c, g, g.size() - 1)
	var h := K.hbox(40)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(h)
	var kiri := K.vbox(8)
	kiri.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(kiri)
	kiri.add_child(K.label("Barang paling untung", 24, K.GOLD))
	detail = kiri
	var laris: Array = L.terlaris().filter(func(x: Dictionary) -> bool: return x.laba > 0)
	for x: Dictionary in laris.slice(0, 4): _baris_barang(x.id, "%s, %d terjual" % [_nama(x.id), x.n], "+" + K.num(x.laba), K.PAPER)
	if laris.is_empty(): kiri.add_child(K.para("Belum ada yang terjual dengan untung.", 23, K.MUTED))
	detail = K.vbox(8)
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(detail)
	detail.add_child(K.label("Penjualan paling rugi", 24, K.GOLD))
	var r: Dictionary = L.s.rugi
	if r:
		_baris_barang(r.id, "%d %s" % [r.n, _nama(r.id)], K.num(r.laba), MERAH)
		detail.add_child(K.para("Di %s, %s. Harga belinya waktu itu lebih mahal." % [_tempat(r.kota), L.kapan(r.hari)], 22, K.MUTED))
	else: detail.add_child(K.para("Belum pernah rugi. Semoga begini terus.", 23, K.MUTED))
	var ingat: Array = L.sanggupan()
	if ingat: detail.add_child(K.para("Jangan lupa: %d %s untuk %s di %s." % [ingat[0].n, _nama(ingat[0].barang), ingat[0].pemesan, _tempat(ingat[0].kota)], 22, K.QI))

func _baris_barang(id: String, t: String, kanan: String, warna: Color) -> void:
	var h := K.hbox(12)
	h.add_child(K.pic(K.icon(id), Vector2(40, 40)))
	var l := K.label(t, 23)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(K.label(kanan, 24, warna))
	detail.add_child(h)

func _tunjuk_hari(c: Control, g: Array, i: int) -> void:
	if i < 0 or i >= g.size(): return
	_tunjuk = i
	var x: Dictionary = g[i]
	var dari: Array = x.jalur.keys().filter(func(k: String) -> bool: return x.jalur[k] != 0).map(func(k: String) -> String: return "%s %s" % [JALUR.get(k, k.capitalize()), K.num(x.jalur[k])])
	_hari_.text = "%s: %s" % ["Hari ini" if x.hari == Sekte.hari else "Hari ke-%d" % x.hari, "tidak ada penjualan" if x.uang == 0 else "uang masuk %s, %s %s%s" % [K.num(x.uang), "untung" if x.laba >= 0 else "rugi", K.num(absi(x.laba)), " (%s)" % ", ".join(dari) if dari else ""]]
	c.queue_redraw()

## Satu batang tiap hari: untung ke atas (hijau), rugi ke bawah (merah).
func _gambar_grafik(c: Control, g: Array) -> void:
	var naik := 1
	var turun := 0
	for x: Dictionary in g: naik = maxi(naik, x.laba); turun = maxi(turun, -x.laba)
	var kiri := 90.0
	var tinggi := c.size.y - 56.0
	var nol := 16.0 + tinggi * naik / (naik + turun)
	var skala := tinggi / (naik + turun)
	c.draw_style_box(K.box(K.INK2, K.JADE if c.has_focus() else K.LINE, 2), Rect2(Vector2.ZERO, c.size))
	var lebar := (c.size.x - kiri - 14.0) / g.size()
	for x: Array in [[naik, nol - naik * skala], [0, nol]] + ([[-turun, nol + turun * skala]] if turun * skala > 24.0 else []):
		if x[0] != 0 and naik == 1 and turun == 0: continue
		c.draw_rect(Rect2(kiri, x[1] - 1, c.size.x - kiri - 14.0, 2), Color(K.LINE, 1.0 if x[0] == 0 else 0.5))
		var t := K.num(x[0])
		K.text_at(c, "isi", t, Vector2(kiri - 12 - K.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x, x[1] + 7), 19, K.MUTED)
	for i in g.size():
		var x: Dictionary = g[i]
		var p := kiri + i * lebar
		if i == _tunjuk: c.draw_rect(Rect2(p, 10, lebar, c.size.y - 20), Color(1, 1, 1, 0.07))
		var t: float = maxf(3.0, absf(x.laba) * skala)
		if x.laba != 0: c.draw_rect(Rect2(p + lebar * 0.2, nol - t if x.laba > 0 else nol, minf(lebar * 0.6, 40.0), t), K.JADE if x.laba > 0 else MERAH)
		if i == g.size() - 1 or g.size() - 1 - i >= 3 and (g.size() - 1 - i) % 4 == 0: K.text_mid(c, "isi", "Kini" if x.hari == Sekte.hari else str(x.hari), Vector2(p + lebar * 0.5, c.size.y - 18), 19, K.MUTED)

# ---------- ingatan harga ----------
func _daftar_harga() -> Array:
	var r := []
	for id: String in D.ITEMS:
		var h: Array = Sekte.lapak.ingat_harga(id)
		if h.is_empty(): continue
		var murah: Array = h.filter(func(x: Dictionary) -> bool: return x.beli > 0)
		var beli: int = murah.map(func(x: Dictionary) -> int: return x.beli).min() if murah else 0
		r.append({"id": id, "icon": id, "name": _nama(id), "sub": "Ingat %d kota" % h.size(), "right": "+%d" % (h[0].jual - beli) if beli > 0 and h[0].jual > beli else "", "right_col": K.JADE, "u": float(h[0].jual - beli) / beli if beli > 0 else -9.0})
	r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.u > b.u)
	return r
func _detail_buku(id: Variant) -> void: call("_rinci_" + bagian, id)
func _rinci_harga(id: String) -> void:
	var h: Array = Sekte.lapak.ingat_harga(id)
	_title_block(id, _nama(id), "Laku dijual paling mahal di " + _tempat(h[0].kota), D.ITEMS[id].desc)
	var murah: Array = h.filter(func(x: Dictionary) -> bool: return x.beli > 0)
	murah.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.beli < b.beli)
	if murah and h[0].jual > murah[0].beli: detail.add_child(K.para("Beli di %s seharga %d, jual di %s seharga %d. Untung %d sebuah kalau harganya belum berubah." % [_tempat(murah[0].kota), murah[0].beli, _tempat(h[0].kota), h[0].jual, h[0].jual - murah[0].beli], 24, K.JADE))
	elif h.size() == 1: detail.add_child(K.para("Baru satu kota yang kamu catat. Bandingkan dengan kota lain supaya tahu harus dijual ke mana.", 23, K.MUTED))
	for x: Dictionary in h.slice(0, 8): _stat("%s, %s" % [_tempat(x.kota), x.kapan], "beli %s   jual %d" % [str(x.beli) if x.beli > 0 else "habis", x.jual])

# ---------- langganan ----------
func _daftar_langganan() -> Array:
	return Sekte.lapak.langganan().map(func(l: Dictionary) -> Dictionary:
		return {"id": l, "icon": K.wajah(l.wajah if l.wajah != "" else l.rupa), "name": l.nama, "sub": "Membeli %d kali" % l.beli if l.beli > 0 else "Pernah mampir, belum membeli", "right": "Langganan" if l.akrab >= 30 else "", "right_col": K.JADE})
func _rinci_langganan(l: Dictionary) -> void:
	var h := K.hbox(24)
	h.add_child(K.pic(K.wajah(l.wajah if l.wajah != "" else l.rupa), Vector2(192, 192)))
	var v := K.vbox(8)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label(l.nama, 36, K.PAPER, "judul"))
	v.add_child(K.hati(roundi(l.akrab / 20.0), 5))
	v.add_child(K.para(l.ciri, 23))
	h.add_child(v)
	detail.add_child(h)
	if l.watak != "": _stat("Sifatnya", l.watak)
	if l.suka != "": _stat("Terakhir membeli", _nama(l.suka))
	_stat("Sering lewat", ", ".join(l.kota.map(func(k: String) -> String: return _tempat(k)).slice(0, 3)))
	if l.tipu > 0: detail.add_child(K.para("Dia masih ingat kamu pernah membohonginya.", 23, MERAH))
	if l.bantu > 0: detail.add_child(K.para("Dia tidak lupa kamu pernah menolongnya.", 23, K.JADE))
	var cerita: Array = Data.LANGGANAN[l.id].kabar.slice(0, l.bab)
	if cerita: detail.add_child(K.label("Yang pernah dia ceritakan", 22, K.GOLD))
	for b: Dictionary in cerita.slice(-3): detail.add_child(K.para("\"%s\"" % b.t, 23))

# ---------- nama dagang ----------
func _daftar_nama() -> Array:
	var L: RefCounted = Sekte.lapak
	var r := [{"id": "", "icon": "token", "name": "Semua kota", "sub": L.gelar(), "right": K.num(L.nama_dagang())}]
	var k_: Array = ([Wil.RUMAH] + L.KOTA + Wil.PULAU.keys()).filter(func(k: String) -> bool: return L.nama_dagang(k) > 0 or k == kota)
	k_.sort_custom(func(a: String, b: String) -> bool: return L.nama_dagang(a) > L.nama_dagang(b))
	for k: String in k_: r.append({"id": k, "icon": "stone", "name": _tempat(k), "sub": L.gelar(k), "right": K.num(L.nama_dagang(k))})
	return r
func _rinci_nama(k: String) -> void:
	var L: RefCounted = Sekte.lapak
	detail.add_child(K.label("Semua kota" if k == "" else _tempat(k), 36, K.PAPER, "judul"))
	var ke: int = L.menuju(k)
	if ke > 0: _batang("Kamu dikenal sebagai " + L.gelar(k), float(L.nama_dagang(k)) / ke, "%d dari %d" % [L.nama_dagang(k), ke], K.JADE)
	else: detail.add_child(K.para("Kamu dikenal sebagai %s. Tidak ada gelar yang lebih tinggi." % L.gelar(k), 25, K.GOLD))
	if k == "":
		_stat("Tempat di tikar", "%d macam barang" % L.meja())
		_stat("Pesanan sekaligus", str(L.pesanan_maks()))
		detail.add_child(K.para("Makin terkenal, tikarmu makin luas, orang makin percaya menitip pesanan, dan balai lelang mulai mengundangmu.", 23, K.MUTED))
	else:
		_stat("Uang belanja orang kota sehari", K.num(L.jatah(k)))
		detail.add_child(K.para({"curiga": "Mereka masih curiga gara-gara bualanmu.", "ramai": "Lapakmu sedang dibicarakan orang."}.get(L.suasana(k), "Pembeli yang pulang dengan puas akan bercerita ke tetangganya. Dari situ namamu naik, dan orang berani belanja lebih banyak. Barang receh yang tidak terasa di kantong mereka jarang diceritakan."), 23, K.MUTED))
