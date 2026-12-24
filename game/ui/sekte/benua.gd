extends "res://ui/sekte/perang.gd"
## Peta benua: 63 daerah, warna pemilik, dan mengurus daerah sendiri. arg = daerah yang dibuka dulu ("w53"), boleh dengan bagiannya ("w53:jaga"). Aturannya di Sekte.wilayah.
const F := preload("res://logic/sekte/data/faksi.gd").F
const PETAK := 115.0
const PUTIH := Color("ffffff")
const SITUS := {"ibukota": "ibu kota", "kota": "kota", "pelabuhan": "pelabuhan", "desa": "desa", "benteng": "benteng", "markas": "markas sekte", "tambang": "tambang", "kuil": "kuil", "reruntuhan": "reruntuhan", "rumah": "rumah sektemu"}
const LAJU := ["Kota berkembang cepat", "Kota berkembang pelan", "Kota berhenti berkembang", "Kota mundur"]
static var _akhir := ""        # daerah terakhir, supaya kembali dari layar lain tidak meloncat
var peta: Control
var di := ""                   # daerah terpilih
var lewat := ""                # daerah di bawah kursor
var mode := "pemilik"          # pemilik | hubungan

## Bukan _benua(): nama itu dipakai variabel di panels.gd.
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	_frame(Vector2(1850, 1044), "Nine Provinces", "州")
	var atas := K.hbox(10)
	var grp := ButtonGroup.new()
	for p: Array in [["pemilik", "Pemilik"], ["hubungan", "Hubungan"]]: atas.add_child(_tab(p[1], grp, p[0] == mode, func() -> void: mode = p[0]; _segar()))
	strip = K.hbox(26)
	strip.size_flags_horizontal = SIZE_EXPAND_FILL
	strip.alignment = BoxContainer.ALIGNMENT_END
	atas.add_child(strip)
	body.add_theme_constant_override("separation", 12)
	body.add_child(atas)
	var h := K.hbox(26)
	body.add_child(h)
	peta = Control.new()
	peta.custom_minimum_size = Vector2(Wil.LEBAR, Wil.TINGGI) * PETAK
	peta.focus_mode = FOCUS_ALL
	peta.size_flags_vertical = SIZE_SHRINK_BEGIN
	peta.draw.connect(_gambar)
	peta.gui_input.connect(_sentuh)
	peta.focus_entered.connect(peta.queue_redraw)
	peta.focus_exited.connect(peta.queue_redraw)
	h.add_child(peta)
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", K.box(K.INK2, K.JADE_DK, 2, Vector2(24, 20)))
	h.add_child(p)
	detail = K.vbox(10)
	p.add_child(detail)
	var minta: String = arg if arg is String else ""
	di = minta.get_slice(":", 0)
	if not Wil.ada(di): di = _akhir
	if not Wil.ada(di): di = GS.peta if Wil.ada(GS.peta) else Wil.RUMAH
	_ganti(di, minta.get_slice(":", 1) if ":" in minta else "daerah")
	_segar()
	K.focus(peta)

func _tempat_kini() -> Variant: return di

func _segar(_to_action := false) -> void:
	_purse.text = K.num(GS.stones)
	var lebih: bool = Sekte.wilayah.luar() > Sekte.wilayah.batas()
	_pita([["Kas sekte", K.num(Sekte.kas.isi())], ["Daerah luar", "%d dari %d" % [Sekte.wilayah.luar(), Sekte.wilayah.batas()], MERAH if lebih else K.JADE]] if mode == "pemilik" else
		[["Sektemu", "", K.PAPER], ["", "Kawan", K.JADE], ["", "Mitra dagang", K.QI], ["", "Netral", K.MUTED], ["", "Gencatan", JINGGA], ["", "Perang", MERAH]])
	if mode == "hubungan": strip.get_child(0).get_child(0).add_theme_color_override("font_color", PUTIH)
	_rinci()
	peta.queue_redraw()

func _ganti(w: String, b := "") -> void:
	di = w
	_akhir = w
	if b != "": bagian = b
	n = Sekte.wilayah.s.w[w].prajurit
	regu = Sekte.wilayah.murid_di(w)
	hal = 0
	_rinci()
	peta.queue_redraw()

## Rincian di sini tidak punya daftar, jadi cukup dibangun ulang.
func _ulang(tombol: String) -> void:
	_rinci()
	var b := body.find_child(tombol, true, false) as Button
	if b: K.focus(b)

# ---------- peta ----------
func _kena(p: Vector2) -> String: return Wil.di(Vector2i((p / PETAK).floor()))

func _sentuh(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if _kena(e.position) != lewat: lewat = _kena(e.position); peta.queue_redraw()
		return
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _kena(e.position) != "":
			Sfx.play("ui_hover")
			_ganti(_kena(e.position))
		return
	for a: Array in [["ui_left", Vector2i.LEFT], ["ui_right", Vector2i.RIGHT], ["ui_up", Vector2i.UP], ["ui_down", Vector2i.DOWN]]:
		if not e.is_action_pressed(a[0], true): continue
		var t := Wil.di(Wil.sel(di) + a[1])
		if t == "": return      # di tepi peta, panah pindah ke tombol di sebelahnya
		_ganti(t)
		Sfx.play("ui_hover")
		peta.accept_event()
	if e.is_action_pressed("ui_accept"):
		for b: Button in detail.find_children("*", "Button", true, false):
			if not b.disabled: b.grab_focus(); break
		peta.accept_event()

func _warna(w: String) -> Color:
	var p: String = Sekte.wilayah.pemilik(w)
	if p == "": return Color.TRANSPARENT
	if p == "kita": return PUTIH
	return HUB[Sekte.faksi.status(p)][1] if mode == "hubungan" else Color(F[p].warna)

func _gambar() -> void:
	var u := Vector2(PETAK, PETAK)
	peta.draw_texture_rect(Art.tex("benua_dunia", Vector2i(864, 672)), Rect2(Vector2.ZERO, peta.custom_minimum_size), false)
	var tuan: String = Sekte.wilayah.pemilik(di)
	for w: String in Wil.W:
		var c := _warna(w)
		if c.a == 0.0: continue
		var p: String = Sekte.wilayah.pemilik(w)
		var o := Vector2(Wil.sel(w)) * PETAK
		peta.draw_rect(Rect2(o, u), Color(c, (0.28 if p == tuan else 0.1) if c == PUTIH else 0.46 if p == tuan else 0.26))
		for a: Array in [[Vector2i.LEFT, Vector2(3, 0), Vector2(3, PETAK)], [Vector2i.RIGHT, Vector2(PETAK - 3, 0), Vector2(PETAK - 3, PETAK)], [Vector2i.UP, Vector2(0, 3), Vector2(PETAK, 3)], [Vector2i.DOWN, Vector2(0, PETAK - 3), Vector2(PETAK, PETAK - 3)]]:
			var t := Wil.di(Wil.sel(w) + a[0])
			if t == "" or Sekte.wilayah.pemilik(t) != p: peta.draw_line(o + a[1], o + a[2], c, 6.0)
	for w: String in Wil.W:
		var baris := _pecah(Wil.nama(w))
		var o := Vector2(Wil.sel(w)) * PETAK
		for i in baris.size(): K.text_mid(peta, "isi", baris[i], o + Vector2(PETAK * 0.5, PETAK - 14 - 19 * (baris.size() - 1 - i)), 18, PUTIH.lightened(0.6) if Sekte.wilayah.pemilik(w) == "kita" else K.PAPER, 6)
	for p: Dictionary in Sekte.perang.jalan():
		var o := Vector2(Wil.sel(p.wilayah)) * PETAK + Vector2(PETAK - 40, 6)
		peta.draw_rect(Rect2(o, Vector2(34, 34)), Color(K.JADE_DK if p.menyerang else K.CIN_DK))
		peta.draw_texture_rect(K.icon("sword"), Rect2(o + Vector2(2, 2), Vector2(30, 30)), false)
	for w: String in Sekte.wilayah.milik("kita"):
		if Sekte.wilayah.info(w).resah >= 60.0: K.text_mid(peta, "judul", "!", Vector2(Wil.sel(w)) * PETAK + Vector2(20, 24), 34, MERAH, 8)
	if Wil.ada(GS.peta):
		var o := Vector2(Wil.sel(GS.peta)) * PETAK + Vector2(PETAK * 0.5, 10)
		peta.draw_colored_polygon(PackedVector2Array([o + Vector2(-13, -2), o + Vector2(13, -2), o + Vector2(0, 20)]), K.INK)
		peta.draw_colored_polygon(PackedVector2Array([o + Vector2(-9, 1), o + Vector2(9, 1), o + Vector2(0, 15)]), K.GOLD)
	if lewat != "": peta.draw_rect(Rect2(Vector2(Wil.sel(lewat)) * PETAK, u).grow(-2), Color(K.PAPER, 0.6), false, 2.0)
	peta.draw_rect(Rect2(Vector2(Wil.sel(di)) * PETAK, u).grow(-3), K.INK, false, 9.0)
	peta.draw_rect(Rect2(Vector2(Wil.sel(di)) * PETAK, u).grow(-3), Color.WHITE if peta.has_focus() else K.GOLD, false, 4.0)

## Nama daerah dipecah supaya muat di selnya.
func _pecah(t: String) -> Array[String]:
	var out: Array[String] = [""]
	for k: String in t.split(" "):
		var coba := (out[-1] + " " + k).strip_edges()
		if out[-1] != "" and K.font().get_string_size(coba, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > PETAK - 8: out.append(k)
		else: out[-1] = coba
	return out

# ---------- rincian ----------
## Menghitung sesuatu seandainya isi daerah berbeda, lalu mengembalikannya. Tidak ada sinyal yang terpancar.
func _andai(ubah: Dictionary, hitung: Callable, jaga: Variant = null) -> Variant:
	var W: RefCounted = Sekte.wilayah
	var w: Dictionary = W.s.w[di]
	var asli := w.duplicate()
	w.merge(ubah, true)
	W.murid_di(di)
	if jaga != null: W._jaga[di] = jaga
	var out: Variant = hitung.call()
	w.merge(asli, true)
	W._jaga.clear()
	return out

func _rinci() -> void:
	_clear_detail()
	var i: Dictionary = Sekte.wilayah.info(di)
	var milik: bool = i.pemilik == "kita" and di != Wil.RUMAH
	_judul_daerah(di, "%s, tingkat %d" % [Wil.PROVINSI[Wil.provinsi(di)].nama, Wil.tingkat(di)])
	if milik:
		var tabs := K.hbox(8)
		for p: Array in [["daerah", "Keadaan"], ["pajak", "Pajak"], ["bangun", "Bangun"], ["jaga", "Penjaga"]]:
			var b := K.button(p[1], func() -> void: bagian = p[0]; _ulang("t_" + p[0]))
			b.name = "t_" + p[0]
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.add_theme_font_size_override("font_size", 21)
			if p[0] != bagian: b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
			tabs.add_child(b)
		detail.add_child(tabs)
	call("_urus_" + (bagian if milik else "daerah"), i)

func _daftar_barang(h: Dictionary) -> String:
	return ", ".join(h.keys().map(func(b: String) -> String: return "%s %s" % [("%.1f" % h[b]).replace(".", ","), D.ITEMS[b].name]))

func _urus_daerah(i: Dictionary) -> void:
	var p: String = i.pemilik
	detail.add_child(K.para(Wil.W[di][6] + ".", 23))
	_stat("Yang ada di sini", ", ".join(Wil.situs(di).map(func(x: String) -> String: return SITUS[x.get_slice(":", 0)])))
	_stat("Tingkat musuh liar", "mulai %d" % GS.tingkat_liar(di)[1], MERAH if GS.tingkat_liar(di)[1] > GS.stage + 6 else K.PAPER)
	_stat("Dikuasai", _tuan(di))
	if p == "kita" and di != Wil.RUMAH:
		var h: Dictionary = Sekte.wilayah.hasil_harian(di)
		var tuju: float = Sekte.wilayah.tuju_resah(di)
		_batang("Kemajuan", i.kemajuan / 10.0, "%d dari 10" % i.kemajuan)
		_marah("Kemarahan penduduk", i.resah, "%d, menuju %d" % [roundi(i.resah), roundi(tuju)])
		_stat("Pajak masuk sehari", "%s spirit stone" % K.num(h.stone))
		_stat("Ongkos mengurus sehari", "%s spirit stone" % K.num(Sekte.wilayah.ongkos(di)))
		detail.add_child(K.para("Hasil bumi sehari: %s." % _daftar_barang(h.barang), 22, K.MUTED))
		_stat("Penjaga", "%d prajurit, %d murid" % [i.garnisun.prajurit, i.garnisun.murid.size()])
		_stat("Kekuatan bertahan", K.num(Sekte.wilayah.daya_tahan(di)))
		if tuju >= Sekte.wilayah.RESAH_BERONTAK: detail.add_child(K.para("Kalau dibiarkan, penduduknya akan memberontak dan daerah ini lepas.", 23, MERAH))
		elif Sekte.wilayah.luar() > Sekte.wilayah.batas(): detail.add_child(K.para("Daerahmu terlalu banyak untuk Main Hall sekarang, jadi semua penduduk ikut resah. Naikkan Main Hall.", 23, MERAH))
		if not i.kerja.is_empty(): detail.add_child(K.para("Sedang dibangun: %s, selesai %d hari lagi." % [i.kerja.jenis, i.kerja.sisa], 23, K.GOLD))
		return
	detail.add_child(K.para("Hasil bumi: %s. Khas provinsi ini: %s." % [", ".join(Wil.hasil(di).keys().map(func(b: String) -> String: return D.ITEMS[b].name)), D.ITEMS[Wil.PROVINSI[Wil.provinsi(di)].khas].name], 22, K.MUTED))
	if di == Wil.RUMAH:
		if p == "kita":
			var h: Dictionary = Sekte.wilayah.hasil_harian(di)
			_stat("Hasil sehari", "%d spirit stone" % h.stone)
			detail.add_child(K.para("Ditambah %s." % _daftar_barang(h.barang), 22, K.MUTED))
			_stat("Kekuatan bertahan", K.num(Sekte.perang.daya_jaga(di)))
			detail.add_child(K.para("Rumah sekte diurus lewat bangunannya. Tempat ini bisa dijarah, tapi tidak bisa direbut.", 23, K.GOLD))
		else: detail.add_child(K.para("Reruntuhan yang belum dihuni siapa pun. Di sinilah nanti sektemu berdiri.", 23, K.GOLD))
		return
	_batang("Kemajuan", i.kemajuan / 10.0, "%d dari 10" % i.kemajuan)
	_stat("Benteng", "tingkat %d" % i.benteng if i.benteng > 0 else "tidak ada")
	_stat("Kekuatan penjaga", K.num(Sekte.wilayah.daya_tahan(di)))
	detail.add_child(K.para("Dijaga " + _isi_lawan(Sekte.faksi.jaga(di)), 22, K.MUTED))
	if p != "":
		var st: Array = HUB[Sekte.faksi.status(p)]
		_stat("Hubungan dengan kita", "%s, %d" % [st[0], Sekte.faksi.hubungan(p)])
	detail.add_child(K.gap())
	if p != "": _jalan("Bicara dengan " + F[p].nama, func() -> void: ui.open("faksi", p, "benua"))
	var why := "Sektemu belum berdiri." if not Sekte.berdiri else "Terlalu jauh. Kuasai dulu daerah di sebelahnya." if not Sekte.wilayah.bertetangga_kita(di) else "Kamu belum menyatakan perang pada pemiliknya." if p != "" and Sekte.faksi.status(p) != "perang" else ""
	_act("Susun serangan", why == "", why, func() -> void: ui.open("perang", di, "benua"))

func _marah(nama_: String, v: float, teks: String) -> void:
	_batang_warna(nama_, v / 100.0, teks, K.JADE if v < 40.0 else K.GOLD if v < 65.0 else MERAH, Sekte.wilayah.RESAH_BERONTAK / 100.0)

func _urus_pajak(i: Dictionary) -> void:
	var W: RefCounted = Sekte.wilayah
	detail.add_child(K.para("Angka di bawah adalah keadaan sesudah penduduk terbiasa dengan pajaknya. Kemarahan di atas 80 berarti pemberontakan.", 21, K.MUTED))
	for x in 4:
		var tuju: float = _andai({"pajak": x}, func() -> float: return W.tuju_resah(di))
		var uang: int = _andai({"pajak": x, "resah": tuju}, func() -> int: return W.hasil_harian(di).stone)
		var gawat: bool = tuju >= W.RESAH_BERONTAK
		_ubin(detail, "pajak_%d" % x, W.PAJAK[x] + (" (sekarang)" if i.pajak == x else ""), [
			["%s spirit stone sehari. %s." % [K.num(uang), LAJU[x] if tuju < 30.0 or x == 3 else LAJU[3] if tuju > 60.0 else LAJU[2]], K.PAPER],
			["Kemarahan menuju %d. %s" % [roundi(tuju), "Mereka akan memberontak!" if gawat else "Mereka hampir memberontak." if tuju >= 60.0 else "Mereka mengeluh." if tuju >= 30.0 else "Mereka tenang."], MERAH if tuju >= 60.0 else K.GOLD if tuju >= 30.0 else K.JADE]], i.pajak == x, func() -> void:
				W.atur_pajak(di, x)
				_segar()
				_ulang("pajak_%d" % x), 96)
	_marah("Kemarahan sekarang", i.resah, str(roundi(i.resah)))
	detail.add_child(K.para("Marah datang cepat, redanya pelan.", 21, K.MUTED))

func _biaya(b: Dictionary) -> void:
	var g := _kisi(detail, 2, 6)
	for id: String in b:
		var ada: int = Sekte.kas.isi() if id == "stone" else Sekte.kas.gudang(id) + GS.item_count(id)
		var h := K.hbox(8)
		h.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(K.pic(K.icon(id), Vector2(34, 34)))
		h.add_child(K.label("%s dari %s" % [K.num(ada), K.num(b[id])], 21, K.JADE if ada >= b[id] else MERAH))
		g.add_child(h)

func _urus_bangun(i: Dictionary) -> void:
	var W: RefCounted = Sekte.wilayah
	for j: String in ["kemajuan", "benteng"]:
		var c: Dictionary = W.boleh_bangun(di, j)
		var maks: int = W.KEMAJUAN_MAKS if j == "kemajuan" else W.BENTENG_MAKS
		detail.add_child(K.label("%s %d dari %d" % [j.capitalize(), i[j], maks], 28, K.GOLD, "judul"))
		if i[j] < maks:
			var baca := func() -> Array: return [W.hasil_harian(di).stone, W.daya_tahan(di), W.ongkos(di)]
			var a: Array = baca.call()
			var b: Array = _andai({j: i[j] + 1}, baca)
			detail.add_child(K.para(("Pajak sehari %s jadi %s, dan hasil bumi ikut naik." % [K.num(a[0]), K.num(b[0])] if j == "kemajuan" else "Ongkos mengurus sehari %s jadi %s." % [K.num(a[2]), K.num(b[2])]) + " Kekuatan bertahan %s jadi %s." % [K.num(a[1]), K.num(b[1])], 22))
			_biaya(c.biaya)
		if not c.ok: detail.add_child(K.para(c.why + ".", 21, MERAH if i[j] < maks else K.GOLD))
		var tombol := K.button("Naikkan %s, %d hari" % [j, c.hari] if i[j] < maks else "Sudah penuh", func() -> void: W._bangun(di, j); _segar(); K.focus(peta), true)
		tombol.name = "naik_" + j
		tombol.disabled = not c.ok
		tombol.focus_mode = FOCUS_ALL if c.ok else FOCUS_NONE
		detail.add_child(tombol)
	if not i.kerja.is_empty(): detail.add_child(K.para("Sedang dibangun: %s, selesai %d hari lagi." % [i.kerja.jenis, i.kerja.sisa], 23, K.GOLD))

func _urus_jaga(i: Dictionary) -> void:
	var W: RefCounted = Sekte.wilayah
	var bebas: int = Sekte.perang.prajurit() + i.garnisun.prajurit
	n = clampi(n, 0, mini(bebas, W.GARNISUN_MAKS))
	_setel(detail, "n", "Prajurit, dari %d" % bebas, str(n), [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10]], func(d: int) -> void: n = clampi(n + d, 0, mini(bebas, W.GARNISUN_MAKS)))
	_pilih_murid(detail, _siap(func(m: Dictionary) -> bool: return m.tugas == "garnisun:" + di or Sekte.murid.boleh_tempur(m) and not m.tugas.begins_with("garnisun:")), 3)
	var lama: Array = i.garnisun.murid
	var baca := func() -> Array: return [W.daya_tahan(di), W.tuju_resah(di)]
	var a: Array = baca.call()
	var b: Array = _andai({"prajurit": n}, baca, regu.duplicate())
	_stat("Kekuatan bertahan", "%s jadi %s" % [K.num(a[0]), K.num(b[0])])
	_stat("Kemarahan menuju", "%d jadi %d" % [roundi(a[1]), roundi(b[1])])
	detail.add_child(K.para("Penjaga menenangkan penduduk. Kalau ada murid di sini, pajak juga naik 10%.", 21, K.MUTED))
	var sama: bool = n == i.garnisun.prajurit and regu.size() == lama.size() and regu.all(func(x: int) -> bool: return x in lama)
	_act("Tempatkan", not sama, "Belum ada yang diubah.", func() -> void:
		var h: Dictionary = W.tempatkan(di, n, regu.duplicate())
		if not h.ok: Bus.toast.emit(h.why); Sfx.play("denied")
		_segar()
		K.focus(peta))
