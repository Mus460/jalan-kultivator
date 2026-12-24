extends "res://ui/sekte/perang.gd"
## Jalan dewa: iman, pengikut, mukjizat, dan anugerah. Aturannya di Sekte.dewa.
const GAMBAR := {"hujan": "beras", "panen": "akar_giok", "tenang": "jim1", "sembuh": "p_heal2", "mimpi": "p_latih", "penjaga": "panji", "tanda": "debu_bintang", "takdir": "token"}
var tempat := ""

func _dewa() -> void:
	_frame(Vector2(1600, 1044), "Kuil Dewa", "神")
	strip = K.hbox(34)
	body.add_child(strip)
	_split()
	_segar()

func _segar(to_action := false) -> void:
	var W: RefCounted = Sekte.dewa
	_pita([["Iman", "%s dari %s" % [K.num(W.iman()), K.num(W.iman_maks())]], ["Bertambah sehari", K.num(W.iman_harian())], ["Pengikut", K.num(W.pengikut())]] + ([["Sebutanmu", W.gelar_dewa(), K.GOLD]] if W.terbuka() else []))
	var r := [{"id": "", "icon": K.wajah("kau"), "name": "Kuil dan pengikut", "sub": "Dari mana iman datang", "right": ""}]
	for m: Dictionary in W.mukjizat(): r.append({"id": m.id, "icon": GAMBAR[m.id], "name": m.nama, "sub": "Siap dilakukan" if m.ok else m.why if W.terbuka() else "Kuilnya belum ada", "right": str(m.harga), "dim": not m.ok})
	_fill(r, "", to_action)

func _detail_dewa(id: String) -> void:
	if _di != id:
		_di = id
		tempat = ""
	if id == "": _kuil()
	else: _mukjizat(Sekte.dewa.mukjizat().filter(func(m: Dictionary) -> bool: return m.id == id)[0])

func _kuil() -> void:
	var W: RefCounted = Sekte.dewa
	var lv: int = Sekte.bangunan.lv("kuil_dewa")
	var a := K.pic(Art.tex("b_s_kuil" + ("_3" if lv >= 7 else "_2" if lv >= 4 else ""), Vector2i(144, 120)), Vector2(300, 210))
	a.size_flags_horizontal = SIZE_SHRINK_CENTER
	if lv == 0: a.modulate = Color(0.35, 0.35, 0.45)
	detail.add_child(a)
	if not W.terbuka():
		detail.add_child(K.para("Belum ada yang berdoa kepadamu. Orang mulai datang kalau dua hal ini terpenuhi:", 25))
		_need_line("p_r22", "Ranah Demigod (tahap %d)" % (Ranah.awal(W.RANAH) + 1), GS.stage + 1, Ranah.awal(W.RANAH) + 1)
		_need_line("giok", "Temple of the Living God", lv, 1)
		detail.add_child(K.para("Sesudah itu pengikut berdatangan, dan iman mereka bisa kamu pakai untuk mukjizat.", 23, K.MUTED))
		return
	detail.add_child(K.para("Pengikut datang karena nama baik, daerah yang makmur, dan kuil yang besar. Mereka memberi iman tiap hari. Iman habis dipakai untuk mukjizat.", 23))
	_batang_warna("Iman", float(W.iman()) / W.iman_maks(), "%s dari %s" % [K.num(W.iman()), K.num(W.iman_maks())], K.GOLD)
	var tuju: int = W.sasaran_pengikut()
	_stat("Pengikut", "%s, menuju %s" % [K.num(W.pengikut()), K.num(tuju)])
	_stat("Iman dari bangunan sehari", K.num(int(Sekte.bangunan.efek("iman"))))
	_stat("Iman dari pengikut sehari", K.num(W.pengikut() / 40))
	var g: float = W.anugerah().serang * 100.0
	_stat("Anugerah untukmu", "serangan, darah, Qi +%s%%" % ("%.1f" % g).replace(".", ","))
	for x: Array in W.GELAR:
		if W.pengikut() < x[0]:
			_stat("Sebutan berikutnya", "%s, %s pengikut" % [x[1], K.num(x[0])])
			break

func _mukjizat(m: Dictionary) -> void:
	var W: RefCounted = Sekte.dewa
	_title_block(GAMBAR[m.id], m.nama, "Bisa dilakukan %d hari sekali" % m.jeda, m.teks)
	_need_line("token", "Iman", W.iman(), m.harga)
	var c: Dictionary = {"ok": m.ok, "why": m.why}
	if m.sasaran != "":
		var pilihan: Array = Wil.W.keys().filter(func(w: String) -> bool:
			var p: String = Sekte.wilayah.pemilik(w)
			return p == "kita" if m.sasaran == "kita" else not p in ["", "kita"])
		if pilihan.is_empty(): c = {"ok": false, "why": "Kamu belum punya daerah" if m.sasaran == "kita" else "Tidak ada sekte lain"}
		else:
			if not tempat in pilihan: tempat = pilihan[0]
			detail.add_child(K.gap(false))
			_judul_daerah(tempat, _tuan(tempat) + (", hubungan %d" % Sekte.faksi.hubungan(Sekte.wilayah.pemilik(tempat)) if m.sasaran == "asing" else ""))
			_setel(detail, "di", "Pilih daerah", "%d/%d" % [pilihan.find(tempat) + 1, pilihan.size()], [["<", -1], [">", 1]], func(d: int) -> void: tempat = pilihan[posmod(pilihan.find(tempat) + d, pilihan.size())])
			_stat("Hasilnya", {"hujan": "%d beras, kemarahan penduduk turun 8" % (60 + 20 * Wil.tingkat(tempat)), "panen": "3 " + D.ITEMS[Wil.PROVINSI[Wil.provinsi(tempat)].khas].name, "tanda": "Hubungan naik 8"}[m.id])
			c = W.boleh(m.id, tempat)
	_act("Lakukan mukjizat", c.ok, c.why + ".", func() -> void:
		var h: Dictionary = W.lakukan(m.id, tempat)
		if not h.ok: Bus.toast.emit(h.why); Sfx.play("denied")
		_kilau()
		_segar(true))

## Cahaya sebentar di atas panel.
func _kilau() -> void:
	if Engine.get_meta("kurangi_efek", false): return
	var c := ColorRect.new()
	c.color = Color(1.0, 0.93, 0.7, 0.75)
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(c)
	var t := c.create_tween()
	t.tween_property(c, "color:a", 0.0, 0.9)
	t.tween_callback(c.queue_free)
