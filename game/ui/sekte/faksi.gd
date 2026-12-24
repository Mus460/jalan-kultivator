extends "res://ui/sekte/perang.gd"
## Diplomasi dengan 19 sekte: ketua, watak, kekuatan, hubungan mereka, dan semua tawaran. arg = id sekte. Peluang, biaya, dan alasan penolakan dari Sekte.faksi.tawaran().
const KETUA := {"zhao": "zhaoheng", "azure": "jianwuchen", "crimson": "huomei", "iron": "tieshan", "ledger": "fugui", "beast": "manqiu", "lotus": "miaoyin", "nether": "wuming", "thunder": "leiyin", "star": "xinglan",
	"frost": "hanyuxi", "sand": "shalang", "crow": "yanzhuo", "willow": "liusan", "redkite": "fengbaobao", "ninecrane": "hebairong", "mudlotus": "ou", "blackreed": "luheizi", "stonefrog": "shidadan"}
const WATAK := {
	"dagang": "Suka berdagang. Mudah diajak kerja sama dan malas berperang.", "damai": "Cinta damai. Tidak pernah memulai perang.", "bangga": "Tinggi hati. Agak sulit dibujuk, dan berperang kalau merasa menang.",
	"rakus": "Rakus. Pelan-pelan memusuhi tetangga dan mengincar tanahnya.", "licik": "Licik. Suka mencuri dan mengadu domba dari belakang.", "tertutup": "Tertutup. Jarang mengganggu orang, tapi susah juga didekati.",
	"perang": "Haus perang. Menyerang siapa saja yang tampak lemah."}
const TAWAR := {"hadiah": "Kirim hadiah", "dagang": "Perjanjian dagang", "gencatan": "Gencatan senjata", "damai": "Berdamai", "sekutu": "Bersekutu", "bawahan": "Minta tunduk", "lebur": "Satukan sekte", "perang": "Nyatakan perang"}
var jenis := "hadiah"
var yakin := ""                # tawaran yang tidak bisa ditarik lagi perlu ditekan dua kali
var jawab := ""                # balasan terakhir mereka

func _faksi() -> void:
	_frame(Vector2(1680, 1044), "Sekte di Nine Provinces", "盟")
	strip = K.hbox(34)
	body.add_child(strip)
	_split()
	scroll.custom_minimum_size.x = 580
	detail.add_theme_constant_override("separation", 10)
	bagian = "tawaran"
	_segar()
	for i in rows.size(): if rows[i].id == arg: _select(i); K.focus(list.get_child(i))

func _tempat_kini() -> Variant: return rows[sel].id if sel < rows.size() else null

func _segar(to_action := false) -> void:
	var A: RefCounted = Sekte.faksi
	_pita([["Kas sekte", K.num(Sekte.kas.isi())], ["Kekuatan sektemu", K.num(A.daya_kita())], ["Berpihak padamu", "%d dari %d sekte" % [A.bersatu(), A.F.size()]], ["Sedang berperang", str(A.hitung("perang_aktif")), MERAH if A.hitung("perang_aktif") > 0 else K.JADE]])
	var r := []
	for id: String in A.F:
		var st: String = A.status(id)
		var mati := st in ["lebur", "runtuh"]
		var luas: int = Sekte.wilayah.milik(id).size()
		r.append({"id": id, "icon": K.wajah(KETUA[id]), "name": A.F[id].nama, "sub": HUB[st][0] + ("" if mati else ", %d daerah" % luas), "right": "" if mati else ("+%d" if A.hubungan(id) > 0 else "%d") % A.hubungan(id),
			"right_col": K.JADE if A.hubungan(id) >= 30 else MERAH if A.hubungan(id) <= -30 else K.GOLD, "dim": mati, "u": 99 if mati else -1 if st == "perang" else Wil.jarak(Wil.markas(id), Wil.RUMAH)})
	r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.u < b.u if a.u != b.u else a.name < b.name)
	if _di != "":      # urutan bisa berubah sesudah perang dinyatakan; tetap di sekte yang sama
		for i in r.size(): if r[i].id == _di: sel = i
	_fill(r, "", to_action)

func _detail_faksi(id: String) -> void:
	if _di != id:
		_di = id
		jawab = ""
		yakin = ""
	var A: RefCounted = Sekte.faksi
	var i: Dictionary = A.info(id)
	var h := K.hbox(20)
	h.add_child(K.pic(K.wajah(KETUA[id]), Vector2(128, 128)))
	var v := K.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(i.nama, 34, Color(i.warna).lerp(K.PAPER, 0.35), "judul"))
	v.add_child(K.label("Ketua %s, %s" % [i.ketua, Ranah.nama_tahap(i.tahap)], 22, K.JADE))
	v.add_child(K.para(WATAK[A.F[id].watak], 21, K.MUTED))
	h.add_child(v)
	detail.add_child(h)
	if i.status in ["lebur", "runtuh"]:
		detail.add_child(K.para("Sekte ini sudah menyatu denganmu. Papan namanya tergantung di sebelah papan sektemu." if i.status == "lebur" else "Sekte ini sudah runtuh. Yang tersisa cuma papan nama dan orang-orang yang masih menceritakannya.", 25))
		if jawab != "": detail.add_child(K.para(jawab, 25, K.GOLD))
		return
	var tabs := K.hbox(8)
	for p: Array in [["tawaran", "Tawaran"], ["kenalan", "Kawan dan lawan mereka"]]:
		var b := K.button(p[1], func() -> void: bagian = p[0]; _ulang("t_" + p[0]))
		b.name = "t_" + p[0]
		b.add_theme_font_size_override("font_size", 21)
		if p[0] != bagian: b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
		tabs.add_child(b)
	tabs.add_child(K.gap())
	tabs.add_child(K.button("Lihat di peta", func() -> void: ui.open("benua", Sekte.wilayah.milik(id)[0] if Sekte.wilayah.milik(id) else Wil.markas(id), "faksi")))
	detail.add_child(tabs)
	call("_" + bagian, id, i)

func _timbang(id: String, i: Dictionary) -> void:
	var kita: float = Sekte.faksi.daya_kita()
	var g := _kisi(detail, 2, 26)
	g.add_theme_constant_override("v_separation", 2)
	for x: Array in [["Kekuatan mereka", K.num(i.kuat)], ["Kekuatanmu", "%s kali mereka" % ("%.1f" % (kita / maxf(1.0, i.kuat))).replace(".", ",")], ["Orang", "%d murid, %s prajurit" % [i.murid, K.num(i.prajurit)]],
			["Kas mereka", K.num(i.kas)], ["Hubungan", "%s, %d" % [HUB[i.status][0], i.hubungan]], ["Markas", Wil.nama(Wil.markas(id))]]:
		var h := K.hbox(10)
		h.size_flags_horizontal = SIZE_EXPAND_FILL
		var l := K.label(x[0], 21, K.MUTED)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(K.label(x[1], 21))
		g.add_child(h)

func _tawaran(id: String, i: Dictionary) -> void:
	_timbang(id, i)
	var g := _kisi(detail, 2)
	var t := {}
	for x: Dictionary in Sekte.faksi.tawaran(id):
		if x.jenis == jenis: t = x
		var b := _ubin(g, "j_" + x.jenis, TAWAR[x.jenis], [["Peluang %s, biaya %s" % [_persen(x.peluang), K.num(x.biaya)] if x.ok else "Belum bisa", _peluang_warna(x.peluang) if x.ok else K.MUTED]], x.jenis == jenis, func() -> void: _pilih_tawaran(x.jenis), 60)
		b.focus_entered.connect(func() -> void: if jenis != x.jenis: _pilih_tawaran(x.jenis, false))
	detail.add_child(K.para(_akibat(id, i), 22))
	if jawab != "": detail.add_child(K.para(jawab, 23, K.GOLD))
	elif t.ok and t.peluang < 1.0: detail.add_child(K.para("Kalau ditolak, biayanya tidak keluar, tapi hubungan turun 1 dan utusanmu baru bisa kembali 2 hari lagi.", 20, K.MUTED))
	var ulang: bool = jenis in ["perang", "lebur"] and yakin != jenis
	_act(TAWAR[jenis] if ulang or not jenis in ["perang", "lebur"] else "Yakin? Tekan sekali lagi", t.ok, t.why + ".", func() -> void:
		if ulang:
			yakin = jenis
			_select(sel)
			K.focus(action)
			return
		yakin = ""
		var h: Dictionary = Sekte.faksi.ajukan(id, jenis)
		Sfx.play("quest_done" if h.ok else "denied")
		jawab = h.teks
		_segar(true)
		if action == null or action.disabled: _ke_ubin("j_" + jenis))

## Memilih tawaran tanpa membangun ulang daftar kiri. langsung = tombolnya ditekan, jadi lanjut ke tombol ajukan bila bisa.
func _pilih_tawaran(j: String, langsung := true) -> void:
	jenis = j
	jawab = ""
	yakin = ""
	_select(sel)
	if langsung and action and not action.disabled: K.focus(action)
	else: _ke_ubin("j_" + j)
func _ke_ubin(nama_: String) -> void:
	var b := body.find_child(nama_, true, false) as Button
	if b: K.focus(b)

func _sebut(daftar: Array) -> String: return ", ".join(daftar.map(func(x: String) -> String: return Sekte.faksi.F[x].nama))

func _akibat(id: String, i: Dictionary) -> String:
	var A: RefCounted = Sekte.faksi
	var u: int = A.UKURAN[A.F[id].besar]
	var hasil: int = A.s.f[id].hasil
	var hidup: Array = A.daftar().filter(func(x: String) -> bool: return x != id)
	match jenis:
		"hadiah": return "Hubungan kalian membaik. Makin akrab, makin kecil pengaruh hadiahnya. Bisa dikirim 4 hari sekali."
		"dagang": return "Tiap hari kira-kira %d spirit stone masuk ke kas, dan hubungan pelan-pelan membaik." % maxi(10 * u, hasil / 40)
		"gencatan": return "Tidak ada yang boleh menyerang selama 10 hari. Sesudah itu kalian kembali netral."
		"damai": return "Perang selesai dan kalian kembali netral. Daerah yang sudah berpindah tetap di pemilik barunya."
		"sekutu":
			var t := "Mereka ikut membela daerahmu yang dekat, dan kira-kira %d spirit stone masuk tiap hari." % maxi(10 * u, hasil / 40)
			var musuh: Array = A.F[id].musuh.filter(func(x: String) -> bool: return x in hidup)
			return t + (" Yang tidak akan senang: %s." % _sebut(musuh) if musuh else "")
		"bawahan": return "Mereka mengirim upeti kira-kira %d spirit stone sehari selama kasnya ada. Kalau hubungan memburuk dan mereka lebih kuat darimu, mereka akan melepaskan diri." % maxi(20 * u, hasil / 12)
		"lebur":
			var tambah: int = Sekte.wilayah.milik(id).size()
			var jadi: int = Sekte.wilayah.luar() + tambah
			var t := "%sSeparuh prajurit, sebagian kas, dan sampai 3 murid mereka jadi milikmu. Daerah luarmu jadi %d dari %d yang sanggup diurus." % ["%d daerah pindah ke tanganmu. " % tambah if tambah > 0 else "", jadi, Sekte.wilayah.batas()]
			return t + (" Itu melebihi batas, dan semua daerahmu akan ikut resah. Naikkan Main Hall dulu." if jadi > Sekte.wilayah.batas() else " Tidak bisa dibatalkan.")
	var kawan := hidup.filter(func(x: String) -> bool: return A.antar(x, id) >= 40)
	var lawan := hidup.filter(func(x: String) -> bool: return A.antar(x, id) <= -40)
	var t := "Kalian boleh saling merebut daerah."
	if kawan: t += " Yang marah padamu: %s." % _sebut(kawan)
	if lawan: t += " Yang senang: %s." % _sebut(lawan)
	if i.status in ["dagang", "sekutu", "bawahan"]: t += " Kamu mengingkari janji: nama baikmu turun 20 dan semua sekte lain ikut kecewa."
	return t

func _kenalan(id: String, _i: Dictionary) -> void:
	var A: RefCounted = Sekte.faksi
	var perang: Array = A.s.perang.filter(func(p: Dictionary) -> bool: return id in [p.a, p.b]).map(func(p: Dictionary) -> String: return p.b if p.a == id else p.a)
	detail.add_child(K.para("Sedang berperang dengan %s." % _sebut(perang) if perang else "Sedang tidak berperang dengan sekte lain.", 23, MERAH if perang else K.JADE))
	detail.add_child(K.para("Bersekutu dengan musuh mereka membuat mereka menjauhimu. Kawan mereka marah kalau kamu menyerang.", 21, K.MUTED))
	var lain: Array = A.daftar().filter(func(x: String) -> bool: return x != id)
	lain.sort_custom(func(a: String, b: String) -> bool: return A.antar(id, a) > A.antar(id, b))
	var g := _kisi(detail, 2, 10)
	g.add_theme_constant_override("h_separation", 30)
	for x: String in lain:
		var n_: int = A.antar(id, x)
		var h := K.hbox(10)
		h.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(K.pic(K.wajah(KETUA[x]), Vector2(36, 36)))
		var l := K.label(A.F[x].nama, 20)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(K.label("Perang" if x in perang else "Kawan" if n_ >= 40 else "Musuh" if n_ <= -40 else ("+%d" if n_ > 0 else "%d") % n_, 20, MERAH if n_ <= -40 or x in perang else K.JADE if n_ >= 40 else K.MUTED))
		g.add_child(h)
