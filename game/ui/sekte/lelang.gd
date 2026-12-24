extends "res://ui/sekte/pasar.gd"
## Balai lelang: kursi (menawar) dan titip (menitipkan barang langka). Sekte.lapak langsung memutuskan balasan; layar ini menahannya beberapa detak palu supaya terasa tegang.
const RAUT := {"biasa": 0, "senyum": 1, "sedih": 2, "marah": 3, "kaget": 4}
const DETAK := 0.75                     # detik antara satu dan dua kali ketukan
var kursi := true
var _ruang: Control                     # semua di bawah tab, dibangun ulang
var _tab_: HBoxContainer
var _antri: Array = []                  # [[detik, Callable]] langkah yang sedang diputar
var _tunda := 0.0
var _aksi := Callable()                # tawaran yang sudah diucapkan tetapi belum dijalankan
var _seru := ""                         # ucapan juru lelang
var _kejut := {}                        # id peserta -> sisa gerak melonjak
var _t := 0.0

func _lelang() -> void:
	kota = arg if arg is String and Wil.ada(arg) else World.peta
	if not Sekte.lapak.LELANG.has(kota): kota = Sekte.lapak.jadwal_lelang()[0].kota
	_frame(Vector2(1700, 1010), "Balai lelang " + Wil.nama(kota), "拍")
	_tab_ = K.hbox(10)
	var g := ButtonGroup.new()
	kursi = _hidup()
	_tab_.add_child(_tab("Ruang lelang", g, kursi, _ganti.bind(true)))
	_tab_.add_child(_tab("Titip barang", g, not kursi, _ganti.bind(false)))
	if Sekte.berdiri:
		_tab_.add_child(K.gap())
		var g2 := ButtonGroup.new()
		dompet = K.hbox(10)
		dompet.add_child(_tab("Tas sendiri", g2, true, func() -> void: sekte_bayar = false; _ganti(false)))
		dompet.add_child(_tab("Gudang sekte", g2, false, func() -> void: sekte_bayar = true; _ganti(false)))
		_tab_.add_child(dompet)
	body.add_child(_tab_)
	var l: Dictionary = Sekte.lapak.lelang()
	if l and l.i >= 0: _seru = _buka_lot(l)
	_ganti(kursi)

func _hidup() -> bool: return Sekte.lapak.boleh_lelang(kota).ok and Sekte.lapak.lelang().get("kota", "") == kota
func _buka_lot(l: Dictionary) -> String: return "%d %s, dibuka %s. Siapa mau?" % [l.lot[l.i].n, _nama(l.lot[l.i].barang), K.num(l.lot[l.i].dasar)]

func _ganti(ke: bool) -> void:
	if not _antri.is_empty(): _habiskan()
	kursi = ke
	if dompet: dompet.visible = not kursi
	while body.get_child_count() > 2:
		var c := body.get_child(-1)
		body.remove_child(c); c.queue_free()
	_purse.text = K.num(GS.stones)
	if kursi: _ruangan()
	else: _titipan()

# ---------- ruang lelang ----------
func _ruangan() -> void:
	_ruang = K.vbox(16)
	_ruang.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(_ruang)
	if not _hidup():
		var c: Dictionary = Sekte.lapak.boleh_lelang(kota)
		if not c.ok: _ruang.add_child(K.para(c.why + ".", 28, MERAH))
		for j: Dictionary in Sekte.lapak.jadwal_lelang():
			var n_: int = j.hari - Sekte.hari
			_ruang.add_child(K.label("Lelang %s: %s" % [Wil.nama(j.kota), "hari ini" if n_ == 0 else "besok" if n_ == 1 else "%d hari lagi" % n_], 28, K.GOLD))
		_ruang.add_child(K.para("Di sini orang berebut barang langka. Siapa yang berani menawar paling tinggi sampai palu diketuk, dia yang membawa pulang. Barang langkamu juga bisa dititipkan untuk diperebutkan.", 25, K.MUTED))
		return
	_isi_ruang(Sekte.lapak.lelang())

func _isi_ruang(l: Dictionary, palu := "") -> void:
	for c in _ruang.get_children(): _ruang.remove_child(c); c.queue_free()
	_purse.text = K.num(GS.stones)
	var baris := K.hbox(14)
	for i in l.lot.size():
		var x: Dictionary = l.lot[i]
		var p := PanelContainer.new()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", K.box(Color("4a3a2c") if i == l.i else K.INK2, K.GOLD if i == l.i else K.LINE, 2, Vector2(12, 6)))
		var h := K.hbox(10)
		h.add_child(K.pic(K.icon(x.barang), Vector2(46, 46)))
		var v := K.vbox(-6)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		v.add_child(K.label("%d %s" % [x.n, _nama(x.barang)], 20))
		v.add_child(K.label("%s, %s" % [x.nama_juara, K.num(x.harga)] if x.usai and x.juara != "" else "Tidak laku" if x.usai else "Titipanmu" if x.titipan else "Sedang ditawar" if i == l.i else "Menunggu", 19, K.JADE if x.juara == "kita" and x.usai else K.GOLD if i == l.i else K.MUTED))
		for q: Label in v.get_children(): q.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		h.add_child(v)
		p.add_child(h)
		baris.add_child(p)
	_ruang.add_child(baris)
	var orang := K.hbox(14)
	var juara: String = l.lot[l.i].juara if l.i >= 0 else ""
	for o: Dictionary in l.peserta: orang.add_child(_kursi(o, o.id == juara, l.i < 0))
	_ruang.add_child(orang)
	_ruang.add_child(K.gap())
	var tengah := K.hbox(40)
	tengah.alignment = BoxContainer.ALIGNMENT_CENTER
	_ruang.add_child(tengah)
	if l.i >= 0: tengah.add_child(K.pic(K.icon(l.lot[l.i].barang), Vector2(144, 144)))
	var kata := K.vbox(14)
	kata.custom_minimum_size.x = 860
	kata.alignment = BoxContainer.ALIGNMENT_CENTER
	var s := K.para(_seru, 36)
	s.add_theme_font_override("font", K.font("judul"))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kata.add_child(s)
	var ketuk := Control.new()
	ketuk.custom_minimum_size.y = 40
	var nyala: int = {"": 0, "satu": 1, "dua": 2, "tiga": 3}[palu]
	ketuk.draw.connect(func() -> void:
		for i in 3:
			var q := Vector2(ketuk.size.x * 0.5 + (i - 1) * 56, 20)
			ketuk.draw_circle(q, 15, K.INK3)
			ketuk.draw_circle(q, 11, (MERAH if nyala == 3 else K.GOLD) if i < nyala else K.LINE))
	kata.add_child(ketuk)
	tengah.add_child(kata)
	if l.i >= 0:
		var kini: Dictionary = l.lot[l.i]
		var angka := K.vbox(0)
		angka.custom_minimum_size.x = 260
		angka.alignment = BoxContainer.ALIGNMENT_CENTER
		for q: Label in [K.label("Tertinggi" if kini.harga > 0 else "Dibuka", 22, K.MUTED), K.label(K.num(kini.harga if kini.harga > 0 else kini.dasar), 64, K.GOLD, "judul"), K.label(kini.nama_juara, 24, K.JADE if kini.juara == "kita" else K.PAPER)]:
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			angka.add_child(q)
		tengah.add_child(angka)
	_ruang.add_child(K.gap())
	if l.i < 0:
		var menang: int = l.lot.filter(func(x: Dictionary) -> bool: return x.juara == "kita").size()
		_ruang.add_child(_tengah("Lelang hari ini selesai. %s" % ("Kamu membawa pulang %d barang." % menang if menang > 0 else "Kamu pulang dengan tangan kosong, tapi uangmu utuh."), 26, K.JADE))
		_tombol_bawah([["selesai", "Selesai", ui.close, {"ok": true}]])
		return
	var x: Dictionary = l.lot[l.i]
	_ruang.add_child(_tengah("Harga umum %s. Uangmu %s." % [K.num(roundi(Sekte.pasar.umum(kota, x.barang) * x.n)), K.num(GS.stones)], 24, K.MUTED))
	var sibuk := not _antri.is_empty()
	var lompat: int = l.berikut + 2 * maxi(1, int(0.05 * Sekte.pasar.umum(kota, x.barang) * x.n))
	var tunggu := {"ok": false, "why": "Dengarkan palunya"}
	if x.titipan: _tombol_bawah([["diam", "Tunggu tawaran", _diam, tunggu if sibuk else {"ok": true}], ["lepas", "Langsung ke palu", _lepas, tunggu if sibuk else {"ok": true}]])
	else: _tombol_bawah([["tawar", "Tawar %s" % K.num(l.berikut), _tawar.bind(l.berikut), tunggu if sibuk else Sekte.lapak.boleh_tawar_lelang(l.berikut)], ["lompat", "Lompat ke %s" % K.num(lompat), _tawar.bind(lompat), tunggu if sibuk else Sekte.lapak.boleh_tawar_lelang(lompat)],
		["diam", "Diam dulu", _diam, tunggu if sibuk else {"ok": true}], ["lepas", "Lepaskan barang ini", _lepas, tunggu if sibuk else {"ok": true}]])

func _tengah(t: String, uk: int, warna: Color) -> Label:
	var l := K.para(t, uk, warna)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _tombol_bawah(isi: Array) -> void:
	var h := K.hbox(14)
	var fokus: Button
	for x: Array in isi:
		var v := K.vbox(2)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		var b := K.button(x[1], x[2], isi.find(x) == 0)
		b.name = x[0]
		b.disabled = not x[3].ok
		b.focus_mode = FOCUS_ALL if x[3].ok else FOCUS_NONE
		b.custom_minimum_size.y = 64
		v.add_child(b)
		v.add_child(_tengah(x[3].get("why", ""), 19, MERAH if x[3].get("why", "") != "Dengarkan palunya" else K.MUTED))
		h.add_child(v)
		if fokus == null and x[3].ok: fokus = b
	_ruang.add_child(h)
	if fokus: K.focus(fokus)

func _kursi(o: Dictionary, juara: bool, usai: bool) -> Control:
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.custom_minimum_size = Vector2(380, 0)
	p.add_theme_stylebox_override("panel", K.box(Color("4a3a2c") if juara else K.INK2, K.GOLD if juara else K.LINE, 3 if juara else 2, Vector2(16, 10)))
	var v := K.vbox(4)
	var c := Control.new()
	c.custom_minimum_size = Vector2(192, 192)
	c.size_flags_horizontal = SIZE_SHRINK_CENTER
	var t := K.wajah(o.wajah if o.wajah != "" else o.rupa) as AtlasTexture
	if t.region.size.x == 64: t.region.position.x = 64 * RAUT["biasa" if usai else "senyum" if juara and o.raut == "biasa" else o.raut]
	c.draw.connect(func() -> void: c.draw_texture_rect(t, Rect2(Vector2(0, roundf(-absf(sin(_kejut.get(o.id, 0.0) * PI)) * 7.0) * 3.0), Vector2(192, 192)), false, Color(0.55, 0.55, 0.62) if o.mundur and not usai else Color.WHITE))
	c.add_to_group("kursi")
	v.add_child(c)
	var nama_ := _tengah(o.nama, 26, K.GOLD if juara else K.PAPER)
	v.add_child(nama_)
	var g := _tengah(o.ciri if usai else o.gerak, 20, K.MUTED)
	g.custom_minimum_size.y = 84
	v.add_child(g)
	p.add_child(v)
	return p

func _process(dt: float) -> void:
	_t += dt
	for id: String in _kejut: _kejut[id] = maxf(0.0, _kejut[id] - dt * 2.5)
	if not _kejut.is_empty(): for c in get_tree().get_nodes_in_group("kursi"): c.queue_redraw()
	if _antri.is_empty(): return
	_tunda -= dt
	if _tunda <= 0.0: _langkah()

func _langkah() -> void:
	var x: Array = _antri.pop_front()
	x[1].call()
	if not _antri.is_empty(): _tunda = _antri[0][0]
func _habiskan() -> void: while not _antri.is_empty(): _langkah()

func _input(e: InputEvent) -> void:      # tidak sabar: tombol apa saja mempercepat palu
	if _antri.is_empty() or not (e is InputEventKey and e.pressed and not e.echo) or e.is_action("menu"): return
	get_viewport().set_input_as_handled()
	_tunda = 0.0

func _tawar(h: int) -> void:
	var c: Dictionary = Sekte.lapak.boleh_tawar_lelang(h)
	if not c.ok: Sfx.play("denied"); Bus.toast.emit(c.why); return
	var l: Dictionary = Sekte.lapak.lelang()
	Sfx.play("tawar")
	l.lot[l.i].merge({"harga": h, "juara": "kita", "nama_juara": "Kamu"}, true)
	_seru = "%s dari tamu kita yang satu ini!" % K.num(h)
	_putar(l, Sekte.lapak.tawar_lelang.bind(h))
func _diam() -> void:
	_seru = "Ada lagi?"
	_putar(Sekte.lapak.lelang(), Sekte.lapak.diam_lelang)
func _lepas() -> void:
	_seru = "Kamu bersandar dan menonton saja."
	_putar(Sekte.lapak.lelang(), Sekte.lapak.lewat_lelang)
func _peserta(l: Dictionary, id: String) -> String:
	for o: Dictionary in l.peserta: if o.id == id: return o.nama
	return "Kamu" if id == "kita" else ""

## lama = keadaan yang tampak selama palu diketuk. Tawarannya baru dijalankan di ujung hitungan, supaya uang dan kabar tidak membocorkan hasilnya.
## Kalau masih ada yang santai, balasannya memotong sesudah ketukan pertama.
func _putar(lama: Dictionary, aksi: Callable) -> void:
	_aksi = aksi
	var satu := func() -> void: _seru = "Satu kali..."; Sfx.play("palu", Vector2.INF, -6.0); _isi_ruang(lama, "satu")
	var dua := func() -> void: _seru = "Dua kali..."; Sfx.play("palu", Vector2.INF, -3.0); _isi_ruang(lama, "dua")
	var santai: bool = lama.peserta.any(func(o: Dictionary) -> bool: return o.id != lama.lot[lama.i].juara and not o.mundur and o.raut == "biasa")
	_antri = [[DETAK, satu]]
	if not santai: _antri.append([DETAK, dua])
	_antri.append([DETAK * (0.7 if santai else 1.4), func() -> void:
		_aksi = Callable()
		_hasil(lama, aksi.call())])
	_tunda = DETAK
	_isi_ruang(lama)

func _exit_tree() -> void: if _aksi.is_valid(): _aksi.call()      # panel ditutup di tengah hitungan: tawaran yang sudah diucapkan tetap berlaku

func _hasil(lama: Dictionary, r: Dictionary) -> void:
	var kini: Dictionary = Sekte.lapak.lelang()
	if not r.ok: _seru = r.why; return _isi_ruang(kini)
	if not r.usai:
		_kejut = {r.juara: 1.0}
		_seru = "%s menaikkan jadi %s!" % [_peserta(lama, r.juara), K.num(r.harga)]
		Sfx.play("tawar")
		return _isi_ruang(kini)
	Sfx.play("palu", Vector2.INF, 2.0)
	var x: Dictionary = lama.lot[lama.i]
	var barang := "%d %s" % [x.n, _nama(x.barang)]
	_seru = "Terjual! %s jadi milikmu." % barang if r.juara == "kita" else "Tidak ada yang mau. Barangnya disimpan lagi." if r.juara == "" else "Terjual ke %s, %s." % [_peserta(lama, r.juara), K.num(r.harga)]
	if r.titipan and r.juara != "": _seru = "Titipanmu terjual %s ke %s!" % [K.num(r.harga), _peserta(lama, r.juara)]
	if r.juara == "kita" or r.titipan and r.juara != "": Sfx.play("sorak")
	if r.juara != "" and r.juara != "kita": _kejut = {r.juara: 1.0}
	lama.lot[lama.i].merge({"harga": r.harga, "juara": r.juara, "nama_juara": _peserta(lama, r.juara), "usai": true}, true)
	_antri = [[2.2, func() -> void:
		if kini.i >= 0: _seru = "Berikutnya: " + _buka_lot(kini); Sfx.play("gong", Vector2.INF, -8.0)
		_isi_ruang(kini)]]
	_tunda = 2.2
	_isi_ruang(lama, "tiga")

# ---------- titip ----------
func _titipan() -> void:
	_split()
	var r := []
	for t: Dictionary in Sekte.lapak.s.titip:
		if t.kota == kota: r.append({"id": "", "icon": t.barang, "dim": true, "name": "%d %s" % [t.n, _nama(t.barang)], "sub": "Menunggu lelang berikutnya", "right": K.num(t.dasar)})
	for id: String in D.ITEMS:
		if Barang.dagang(id) and Barang.tk(id) >= 3 and _punya(id) > 0: r.append({"id": id, "icon": id, "name": _nama(id), "sub": "Punya %d" % _punya(id), "right": K.num(roundi(Sekte.pasar.umum(kota, id)))})
	sel = 0
	_fill(r, "Balai lelang hanya menerima barang langka, dan kamu belum punya satu pun di %s." % ("gudang" if sekte_bayar else "tas"))

func _detail_lelang(id: String) -> void:
	if id == "": detail.add_child(K.para("Titipan ini akan ditawar orang di lelang %s berikutnya. Kamu boleh datang menonton, boleh juga tidak. Balai mengambil sepersepuluh dari harga jadinya." % Wil.nama(kota), 25)); return
	if _di != id: _di = id; _isi = {"n": 1, "dasar": maxi(1, int(Sekte.pasar.umum(kota, id) * 0.6))}
	_title_block(id, _nama(id), "Punya %d" % _punya(id), D.ITEMS[id].desc)
	var nilai := int(Sekte.pasar.umum(kota, id) * _isi.n)
	_setel(detail, "n", "Jumlah", str(_isi.n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10]], func(d: int) -> void:
		_isi.n = clampi(_isi.n + d, 1, _punya(id))
		_isi.dasar = maxi(1, int(Sekte.pasar.umum(kota, id) * _isi.n * 0.6)))
	var l := maxi(1, nilai / 20)
	_setel(detail, "dasar", "Harga pembuka", K.num(_isi.dasar), [["-%s" % K.num(l * 4), -l * 4], ["-%s" % K.num(l), -l], ["+%s" % K.num(l), l], ["+%s" % K.num(l * 4), l * 4]], func(d: int) -> void: _isi.dasar = clampi(_isi.dasar + d, 1, maxi(1, nilai)); Sfx.play("tawar"))
	_stat("Harga umum semuanya", K.num(nilai))
	detail.add_child(K.para("Harga pembuka yang rendah mengundang lebih banyak orang. Balai mengambil sepersepuluh dari harga jadinya.", 21, K.MUTED))
	var c: Dictionary = Sekte.lapak.boleh_titip(kota, id, _isi.n, _isi.dasar, sekte_bayar)
	_act("Titipkan", c.ok, c.why, func() -> void:
		Sfx.play("page" if Sekte.lapak.titip_lelang(kota, id, _isi.n, _isi.dasar, sekte_bayar).ok else "denied")
		_di = ""
		_ganti(false))
