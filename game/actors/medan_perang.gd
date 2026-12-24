extends Node2D
## Pertempuran nyata (Bus.pertempuran, RANCANGAN bagian 3): dua barisan bertemu di jalan, semangat turun, yang patah lari, hasilnya dikirim sekali.
## Keadaan dicatat tiap detik ke Sekte.perang (p.nyata), jadi menutup permainan atau berganti gaya melanjutkan pertempuran yang sama,
## dan meninggalkan daerah atau barisan menyerahkannya ke undian dengan pasukan yang masih tersisa.
## Serbuan di Morning Dew (Bus.serbuan_pulau) memakai barisan yang sama tanpa Sekte.perang: diulang dari awal sampai menang, juga sesudah dimuat atau pulang dari peta lain.
const Prajurit := preload("res://actors/prajurit.gd")
const Perang := preload("res://logic/sekte/perang.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const K := preload("res://ui/kit.gd")
const KITA := 0
const LAWAN := 1
const MAKS := 120                # petarung di layar
const MAKS_MURID := 28
const LAJU_LUKA := 0.0105         # bagian dayanya sendiri yang ditimpakan satu petarung tiap detik
const TAHAN_PEMAIN := 7.0        # pukulan dasar pemain per detik; makin besar makin tebal lawan baginya
const JAUH := 620.0              # lebih jauh dari ini pemain dianggap meninggalkan barisan
const TUNGGU := 45.0
const LAMA := 150.0              # sesudah ini kedua pihak mulai kelelahan
const SERBU := 6.0
const JEDA_SERBU := 24.0
const JATUH := 35.0              # semangat hilang saat ketua roboh
const PULAU := -7                # nomor pertempuran pulau; perang.gd tidak mengenalnya
const JEDA_ULANG := 25.0
## tingkat -> [misi terakhir yang masih menunggunya, nama lawan, nama jago, prajurit, daya lawan dibanding daya pemain, warga yang ikut]
const SERBUAN := [[], ["obor_di_pantai", "Perompak Laut Timur", ["Captain Salt Beard"], 18, 1.6, 3], ["serbuan", "Void Robes", ["Hollow Bell", "Grey Candle"], 44, 3.0, 5]]
const SEKUTU := {"lentera": ["Pelaut Lantern Harbor", "o_pedagang1"], "kabut": ["Murid Moon Sword", "o_inti_l"], "pasir": ["Pengawal kafilah", "o_pemanah"], "puncak": ["Penjaga Nine Snows", "o_inti_p"]}
const TINT := "shader_type canvas_item; uniform vec3 warna; varying vec4 v; void vertex(){ v = COLOR; } void fragment(){ vec4 c = texture(TEXTURE, UV); if (c.r == c.g && c.g == c.b && c.r < 0.98 && c.r > 0.1) c.rgb *= warna; COLOR = c * v; }"
const UCAP := {"rajin": "Halaman belum kusapu...", "malas": "Akhirnya... boleh tidur.", "polos": "Kita menang, kan?", "ceroboh": "Maaf. Aku kurang lihat.", "berani": "Jangan mundur karena aku.",
	"nekat": "Rencanaku... hampir berhasil.", "penakut": "Aku tidak lari. Lihat, kan?", "setiakawan": "Jaga yang lain, ya.", "sombong": "Bilang ke mereka aku hebat.", "rakus": "Jatah makanku buat yang lain saja.",
	"hemat": "Lilinku di laci. Pakai saja.", "jujur": "Sakit. Aku tidak mau bohong.", "periang": "Jangan ada yang nangis, ya.", "pendiam": "Permisi.", "tenang": "Tidak apa-apa. Sungguh.",
	"gigih": "Boleh... coba sekali lagi?", "pemimpi": "Awannya bagus hari ini.", "jahil": "Gula di dapur... itu garam."}

var fase := ""                   # "" | siap | tempur | usai
var info := {}
var pasukan := [[], []]          # petarung yang masih berdiri, KITA dan LAWAN
var warna: Array[Color] = [Color("6fd3a8"), Color("b5493c")]
var perintah := ["maju", "maju"] # maju | bertahan
var semangat := [100.0, 100.0]
var serbu := [0.0, 0.0]          # sisa detik serbuan
var jeda_serbu := [0.0, 0.0]
var tengah := Vector2.ZERO
var arah := Vector2.RIGHT        # dari barisan kita ke lawan
var tunggu := 0.0                # lama pemain jauh dari barisan
var pesan := ""
var ragu := 0.0                  # sisa detik untuk menegaskan perintah mundur
var papan: Control
var hasil := {}                  # yang dikirim, dibaca papan sesudah usai
var ukur := {"mati": [0, 0], "oleh_pemain": 0}

var _semua: Array = []           # termasuk yang roboh
var _awal := [1.0, 1.0]          # daya mula-mula; dasar hitungan semangat
var _pulang := [0, 0]            # prajurit yang selamat karena lari keluar medan
var _nasib := 1.0
var _hp := 1.0                   # darah per daya
var tumpul := 1.0                # pengali luka dari pemain, lihat _susun()
var _lantai := {}
var _waktu := 0.0
var _catat := 0.0
var _hitung := 0.0
var _incar := 0
var _jatuh := 0
var _gugur: Array = []
var _luka: Array = []
var _murid_awal := 0
var _kirim := false
var _panah: Array = []           # [dari, sasaran, t, lama, luka, petarung]
var _nanti: Array = []           # [detik, Callable]
var _bunyi := 0.0
var _derap := 0.0
var _momen_t := 0.0
var _jalur_sisa := 0
var _udara: Node2D
var _pl: Node2D
static var _pulau_beradu := false      # serbuan pulau yang ditinggal bersama dunianya masih harus dinyatakan bubar
var _ulang := 0.0                # detik sampai penyerang pulau yang tadi menang datang lagi

func _ready() -> void:
	y_sort_enabled = true
	add_to_group("medan_perang")
	_udara = Node2D.new()
	_udara.z_index = 14
	_udara.draw.connect(_gambar_panah)
	get_parent().get_parent().add_child.call_deferred(_udara)
	Bus.pertempuran.connect(_mulai)
	Bus.pertempuran_usai.connect(_diputuskan)
	Bus.serbuan_pulau.connect(func(tingkat: int) -> void:
		GS.counts["serbuan_pulau"] = tingkat
		_serbuan())
	Bus.player_died.connect(_ketua_jatuh)
	Bus.hari_baru.connect(func(_h: int) -> void: if Sekte.sedang_semedi() and fase in ["siap", "tempur"]: _tinggalkan())
	_lanjutkan.call_deferred()

func _exit_tree() -> void:
	if fase in ["siap", "tempur"]: _simpan()
	if is_instance_valid(papan):      # dunia dibongkar seketika; papan tidak boleh sempat membaca medan yang sudah hilang
		papan.set_process(false)
		papan.hide()
		papan.queue_free()
	if is_instance_valid(_udara) and not _udara.is_inside_tree(): _udara.queue_free()

## Dunia baru dibangun: pertempuran di daerah ini diteruskan, yang ditinggal di daerah lain diputuskan.
func _lanjutkan() -> void:
	if not GS.playing: return
	if _pulau_beradu:
		_pulau_beradu = false
		Bus.pertempuran_usai.emit({"no": PULAU, "pemain_ikut": false})
	for p: Dictionary in Sekte.perang.jalan():
		if p.tempur <= 0 or fase != "" and info.no == p.no: continue
		if p.wilayah == World.peta and fase == "": _mulai(Sekte.perang.nyata(p.no))
		else: _undi(p)
	_serbuan()

## Serbuan pulau yang belum dimenangkan. Yang misinya sudah lewat dianggap selesai.
func _serbuan() -> void:
	var k := clampi(GS.counts.get("serbuan_pulau", 0), 0, 2)
	var q: Dictionary = GS.D.QUESTS[GS.quest] if GS.quest < GS.D.QUESTS.size() else {}
	if k == 0 and q.get("what", "") == "rintis:bertahan" and not GS.quest_ready(): k = clampi(q.goal, 1, 2)      # simpanan yang kehilangan tandanya
	if k == 0 or World.peta != "embun" or fase != "": return
	var s: Array = SERBUAN[k]
	if GS.D.misi(s[0]) >= 0 and GS.quest > GS.D.misi(s[0]):
		GS.counts.erase("serbuan_pulau")
		return
	_mulai({"no": PULAU, "tingkat": k, "wilayah": "embun", "menyerang": false, "faksi": "", "kita": {"prajurit": 0, "murid": []}, "tujuan": "Pertahankan Morning Dew Isle dari " + s[1], "nama": ["Morning Dew Sect", s[1]],
		"lawan": {"prajurit": s[3], "jago": s[2].map(func(n: String) -> Dictionary: return {"nama": n, "tahap": GS.stage + 1, "elemen": "phys" if k == 1 else "angin"})}})

func pemain() -> Node2D:
	if not is_instance_valid(_pl): _pl = get_tree().get_first_node_in_group("player") as Node2D
	return _pl
func bertempur() -> bool: return fase == "tempur"
func maju(s: int) -> bool: return fase == "tempur" and perintah[s] == "maju"
func gesa(s: int) -> float: return 1.5 if serbu[s] > 0.0 else 1.0
func hadap(s: int) -> Vector2: return arah if s == KITA else -arah
func pulang(s: int) -> Vector2: return tengah - hadap(s) * 420.0
func sendiri() -> bool: return fase == "tempur" and pasukan[KITA].all(func(u: Prajurit) -> bool: return u.lari)
func orang(s: int) -> int: return pasukan[s].reduce(func(n: int, u: Prajurit) -> int: return n + u.sisa(), 0)
func murid_tegak() -> int: return pasukan[KITA].reduce(func(n: int, u: Prajurit) -> int: return n + u.orang.size(), 0)
func jago_tegak() -> int: return pasukan[LAWAN].filter(func(u: Prajurit) -> bool: return u.kelas == "jago").size()

# ---------------------------------------------------------------- mulai
func _mulai(i: Dictionary) -> void:
	if i.is_empty() or i.wilayah != World.peta or not World.ready_data() or pemain() == null or i.no == PULAU and fase != "": return
	_bersih()
	info = i
	fase = "siap"
	hasil = {}
	_waktu = 0.0
	tunggu = 0.0
	_jatuh = 0
	_kirim = false
	_gugur = []
	_luka = []
	_pulang = [0, 0]
	_incar = 0
	semangat = [100.0, 100.0]
	serbu = [0.0, 0.0]
	jeda_serbu = [0.0, 0.0]
	ukur = {"mati": [0, 0], "oleh_pemain": 0}
	perintah = ["maju", "bertahan"] if info.menyerang else ["bertahan", "maju"]
	warna[LAWAN] = Color(Sekte.faksi.F[info.faksi].warna) if Sekte.faksi.F.has(info.faksi) else Color("b5493c")
	if absf(warna[LAWAN].h - warna[KITA].h) < 0.08 and warna[LAWAN].s > 0.25: warna[LAWAN] = warna[LAWAN].darkened(0.45)      # dua sekte hijau tetap bisa dibedakan
	_pilih_medan()
	if info.no == PULAU: _susun_pulau()
	else:
		_susun()
		_usir_liar()
	_pasang_papan()
	kata("%s. Pergilah ke barisan." % info.tujuan, 6.0)
	_simpan()

func _usir_liar() -> void:
	var en := _musuh_liar()
	if en == null: return
	en.auto = false
	for e: Node2D in en.list.duplicate(): if is_instance_valid(e) and not e.is_boss and e.position.distance_to(tengah) < 520.0: e.queue_free()
func _musuh_liar() -> Node2D: return get_node_or_null("../Enemies") as Node2D
func _ui() -> Node:
	var c := get_viewport().get_parent()
	return c.get_parent().get("ui") if c and c.get_parent() else null
func _pasang_papan() -> void:
	var ui := _ui()
	if ui == null or ui.get("hud") == null: return
	papan = Papan.new()
	papan.medan = self
	ui.hud.add_child(papan)
func kata(t: String, sec := 4.0) -> void:
	pesan = t
	if is_instance_valid(papan): papan.pesan_t = sec

## Tanah paling lapang di jalan antara tepi peta dan yang dipertahankan, di sisi yang paling dekat dengan pemain.
func _pilih_medan() -> void:
	var pusat: Vector2 = World.medan.get("pusat", World.spawn)
	var dari: Array = World.medan.get("serang", []).duplicate()
	if dari.is_empty(): dari = World.masuk.values()
	if info.no == PULAU: dari = [World.tempat.get("pantai_timur", World.lapang(pusat + Vector2(560, 0)))]
	if dari.is_empty(): dari = [World.lapang(pusat + Vector2(560, 0))]
	var pp := pemain().position
	dari.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(pp) < b.distance_to(pp))
	var en := _musuh_liar()
	var best := -INF
	tengah = World.lapang(dari[0])
	var ke_luar := pusat.direction_to(tengah)
	for s: Vector2 in dari.slice(0, 2):
		var jauh := s
		for m: Vector2 in World.masuk.values(): if jauh == s or m.distance_to(s) < jauh.distance_to(s): jauh = m
		var j: Array = en.path(pusat, jauh) if en else []
		var dekat: Vector2 = pusat if info.get("tingkat", 0) == 2 else s
		for k in range(12, j.size() - 6 if info.no == PULAU else mini(j.size() - 6, 90), 3):
			var c := World.center(j[k])
			if c.distance_to(pusat) < 200.0 or info.no == PULAU and c.distance_to(dekat) > 300.0: continue      # di pulau: di tempat ceritanya menyuruh pemain pergi
			var n := 0
			for y in range(-9, 10, 2): for x in range(-9, 10, 2): n += int(_pijak(j[k] + Vector2i(x, y)))
			var nilai := n - c.distance_to(dekat) * 0.045 - (25.0 if _di_tembok(c) else 0.0)
			if nilai <= best: continue
			best = nilai
			tengah = c
			ke_luar = World.center(j[k - 6]).direction_to(World.center(j[k + 6]))
	arah = -ke_luar if info.menyerang else ke_luar
	if info.no == PULAU: World.tempat["serbuan"] = tengah
	_lantai = {World.tile(tengah): true}
	var antre: Array[Vector2i] = [World.tile(tengah)]
	var a := 0
	while a < antre.size():
		var t := antre[a]
		a += 1
		for l: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := t + l
			if _lantai.has(q) or World.center(q).distance_to(tengah) > 26 * 16.0 or not _pijak(q): continue
			_lantai[q] = true
			antre.append(q)

func _di_tembok(p: Vector2) -> bool: return World.situs.any(func(t: Dictionary) -> bool: return t.jenis in World.AMAN and t.kotak.has_point(p))
func _pijak(t: Vector2i) -> bool:
	if not World.inside(t): return false
	var c := World.center(t)
	return not World.blocked(c) and World.depth_at(c) < 0.3 and World.ground[World.idx(c)] != World.G.LAVA

## Pijakan terdekat yang tersambung ke tengah medan.
func _titik(p: Vector2) -> Vector2:
	if _lantai.has(World.tile(p)): return p
	for r in range(1, 14):
		for k in r * 8:
			var t := World.tile(p + Vector2.from_angle(k * TAU / (r * 8)) * r * 16.0)
			if _lantai.has(t): return World.center(t)
	return tengah

# ---------------------------------------------------------------- menyusun barisan
func _bahan(c: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = TINT
	m.set_shader_parameter("warna", Vector3(c.r, c.g, c.b) * 1.25)
	return m

func _ukuran_luka(pemain_daya: float) -> void:
	_hp = 10.0 * pow(1.2, GS.stage) * TAHAN_PEMAIN / (pemain_daya * LAJU_LUKA)
	# Ukuran di atas untuk pemain tanpa pedang berjurus tingkat 3. Pedang, senjata, dan jurus tinggi melipatkan luka 5 sampai 10 kali, jadi tanpa ini
	# satu orang menghabisi 157 lawan dalam sedetik; sebagian kelebihannya disisakan supaya tetap terasa menolong.
	tumpul = pow(maxf(1.0, GS.atk() / (10.0 * pow(1.2, GS.stage)) * (1.0 + 0.2 * (GS.skills.values().reduce(func(a: int, b: int) -> int: return maxi(a, b), 1) - 1)) / 1.4), -0.8)

## Murid pulau, warga, dan sekutu melawan serbuan. Tiap kekalahan membuat serbuan berikutnya sedikit lebih ringan, supaya ceritanya tidak pernah buntu.
func _susun_pulau() -> void:
	var s: Array = SERBUAN[info.tingkat]
	var pemain_daya := Ranah.daya(GS.stage) * Perang.PEMAIN
	_ukuran_luka(pemain_daya)
	_nasib = 1.0
	var bahan := [_bahan(warna[KITA]), _bahan(warna[LAWAN])]
	var regu: Array = []
	for m: Dictionary in Sekte.rintis.murid():
		regu.append({"kelas": "murid", "tex": "laku_" + m.id if Art.has("laku_" + m.id) else "o_murid_p2" if m.id == "qiaoqiao" else "o_murid_l1", "level": maxi(0, GS.stage - 3), "elemen": "tanah" if m.id == "qiaoqiao" else "angin", "nama": m.nama, "orang": [-1], "bahan": bahan[KITA]})
	_murid_awal = regu.size()
	for id: String in SEKUTU:
		if Sekte.rintis.sekutu(id): for k in 3: regu.append({"kelas": "panah" if id == "pasir" else "tombak", "tex": SEKUTU[id][1], "level": maxi(0, GS.stage - 5), "nama": SEKUTU[id][0] if k == 0 else "", "bahan": bahan[KITA]})
	for k: int in s[5]: regu.append({"kelas": "warga", "tex": "o_warga%d" % (k + 1), "level": 3})
	var kita := pemain_daya * (0.25 + clampf(Sekte.rintis.kekuatan() / 100.0, 0.0, 1.0))
	var berat := {"murid": 2.5, "warga": 0.6}
	var jumlah: float = regu.reduce(func(n: float, x: Dictionary) -> float: return n + berat.get(x.kelas, 1.0), 0.0)
	for x: Dictionary in regu: x.daya = kita * berat.get(x.kelas, 1.0) / jumlah
	var lawan_daya: float = pemain_daya * s[4] * pow(0.85, GS.counts.get("kalah_pulau", 0))
	var jago: Array = info.lawan.jago
	var lawan: Array = _regu_prajurit(info.lawan.prajurit, 1, lawan_daya * 0.7 / s[3], "rogue", "rogue", null)
	for k in jago.size(): lawan.append({"kelas": "jago", "tex": "rogue", "daya": lawan_daya * 0.3 / jago.size(), "level": jago[k].tahap, "elemen": jago[k].elemen if jago[k].elemen != "phys" else "", "nama": jago[k].nama, "orang": [k]})
	_awal = [_jumlah_daya(regu), _jumlah_daya(lawan)]
	_tempatkan(KITA, regu)
	_tempatkan(LAWAN, lawan)

func _susun() -> void:
	var P: RefCounted = Sekte.perang
	var asli: Dictionary = P._satu(info.no)
	var lama: Dictionary = asli.get("nyata", {})
	var pemain_daya := Ranah.daya(GS.stage) * Perang.PEMAIN
	var dua: Array = P._daya_dua(asli)
	_ukuran_luka(pemain_daya)
	_murid_awal = info.kita.murid.size()
	if lama.is_empty():
		var u := clampf(Sekte.rng.randf(), 0.02, 0.98)
		_nasib = clampf(0.87 * pow(1.0 / u - 1.0, 0.75 / 2.2), 0.4, 2.0)      # undian yang sama dengan perang.gd, dilunakkan supaya tangan pemain ikut menentukan
	else:
		_nasib = lama.nasib
		_jatuh = lama.jatuh
		semangat = lama.semangat.map(func(x: Variant) -> float: return float(x))
		_gugur = lama.gugur
		_luka = lama.luka
	var bahan := [_bahan(warna[KITA]), _bahan(warna[LAWAN])]
	# kita
	var regu: Array = []
	var ada: Array = info.kita.murid.filter(func(no: int) -> bool: return not no in _gugur + _luka and not Sekte.murid.satu(no).is_empty())
	ada.sort_custom(func(a: int, b: int) -> bool: return Sekte.murid.daya(a) > Sekte.murid.daya(b))
	var tampil := mini(MAKS_MURID, ada.size())
	for i in tampil:
		var m: Dictionary = Sekte.murid.satu(ada[i])
		var isi := range(i, ada.size(), tampil).map(func(k: int) -> int: return ada[k])
		var daya: float = isi.reduce(func(n: float, no: int) -> float: return n + Sekte.murid.daya(no), 0.0)
		regu.append({"kelas": "murid", "tex": _rupa(m), "daya": daya, "level": m.tahap, "elemen": m.akar, "nama": m.nama + ("" if isi.size() == 1 else " +%d" % (isi.size() - 1)), "orang": isi, "bahan": bahan[KITA]})
	var prajurit_kita: int = lama.get("kita", info.kita.prajurit)
	var prajurit_lawan: int = lama.get("lawan", info.lawan.prajurit)
	var jago: Array = info.lawan.jago
	var bobot := maxi(1, ceili((prajurit_kita + prajurit_lawan) / float(MAKS - tampil - jago.size() - 14)))
	var dp: float = P.daya_satu()
	var penuh: float = dua[0] - pemain_daya      # sudah termasuk panji, penduduk, bangunan, dan kawan yang menolong
	var orang_: float = info.kita.prajurit * dp + P._daya_murid(info.kita.murid)
	var kali := maxf(1.0, penuh / orang_) if info.menyerang and orang_ > 0.0 else 1.0
	for x: Dictionary in regu: x.daya *= kali
	regu.append_array(_regu_prajurit(prajurit_kita, bobot, dp * kali, "o_prajurit", "o_pemanah", bahan[KITA]))
	var sisa_warga: float = 0.0 if info.menyerang else lama.get("warga", maxf(0.0, penuh - orang_))
	if sisa_warga > 4.0:
		var n := clampi(roundi(sisa_warga / dp), 1, 12)
		for k in n: regu.append({"kelas": "warga", "tex": "o_warga%d" % (k % 8 + 1), "daya": sisa_warga / n, "level": 3})
	# lawan
	var lawan: Array = []
	var langit: bool = info.faksi == "langit"
	var liar: bool = info.faksi == ""
	for k in jago.size():
		if lama.has("jago") and not k in lama.jago: continue
		var g: Dictionary = jago[k]
		var rupa := "o_langit" if langit else "rogue" if liar else "o_tetua_%s" % ["l", "p"][k % 2] if k == 0 else "o_inti_%s" % ["l", "p"][k % 2]
		lawan.append({"kelas": "jago", "tex": rupa, "daya": Ranah.daya(g.tahap), "level": g.tahap, "elemen": g.elemen if g.elemen != "phys" else "", "nama": g.nama, "bahan": null if langit or liar else bahan[LAWAN], "orang": [k]})
	var dl: float = asli.lawan.get("dp", 25.0)
	lawan.append_array(_regu_prajurit(prajurit_lawan, bobot, dl, "o_langit" if langit else "rogue" if liar else "o_prajurit", "o_langit" if langit else "o_pemanah", null if langit or liar else bahan[LAWAN]))
	_awal = lama.get("awal", [maxf(1.0, _jumlah_daya(regu)), maxf(1.0, _jumlah_daya(lawan))])
	_tempatkan(KITA, regu)
	_tempatkan(LAWAN, lawan)

func _jumlah_daya(a: Array) -> float: return a.reduce(func(n: float, x: Variant) -> float: return n + x.daya, 0.0)

func _rupa(m: Dictionary) -> String:
	if m.tokoh != "" and Art.has("laku_" + m.tokoh): return "laku_" + m.tokoh
	if m.pangkat in ["tetua", "wakil"]: return "o_tetua_" + m.jk
	return "o_inti_" + m.jk if m.pangkat == "inti" else "o_murid_%s%d" % [m.jk, m.no % 3 + 1]

func _regu_prajurit(n: int, bobot: int, dp: float, tex: String, tex_panah: String, bahan: Variant) -> Array:
	var out: Array = []
	var k := 0
	while n > 0:
		var j := mini(bobot, n)
		n -= j
		var panah := k % 4 == 3
		out.append({"kelas": "panah" if panah else "tombak", "tex": tex_panah if panah else tex, "daya": j * dp, "jumlah": j, "level": clampi(roundi(log(maxf(1.0, dp / 10.0)) / log(1.13)), 0, Ranah.PUNCAK), "bahan": bahan, "panji": k in [2, 6]})
		k += 1
	return out

## Jago dan murid terkuat di depan, tombak menyusul, pemanah di belakang.
func _tempatkan(s: int, regu: Array) -> void:
	var urut := {"jago": 0, "murid": 0, "tombak": 1, "warga": 2, "panah": 3}
	for k in regu.size(): regu[k].no = k
	regu.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.no < b.no if urut[a.kelas] == urut[b.kelas] else urut[a.kelas] < urut[b.kelas])
	var depan := hadap(s)
	var lebar := clampi(ceili(sqrt(regu.size() * 2.6)), 3, 13)
	var isi := {}
	for k in regu.size():
		var brs := k / lebar
		var n := mini(lebar, regu.size() - brs * lebar)
		var kol := (k % lebar + 1) / 2 * (1 if k % 2 else -1) + (0.5 if n % 2 == 0 else 0.0)
		var p := _titik(tengah - depan * (74.0 + brs * 17.0) + depan.orthogonal() * kol * 17.0)
		while isi.has(p): p += Vector2(randf_range(-7, 7), randf_range(-7, 7))
		isi[p] = true
		var o: Dictionary = regu[k]
		o.sisi = s
		o.petak = p
		o.hp = maxf(1.0, o.daya * _hp)
		var u := Prajurit.new()
		u.siapkan(self, o, _titik(p - depan * 95.0))
		add_child(u)
		pasukan[s].append(u)
		_semua.append(u)
		var undak := mini(5, Ranah.undak_aura(u.level))
		if undak > 0 and k == 0 and o.kelas in ["jago", "murid"]:      # hanya yang terkuat di tiap pihak, supaya barisannya tetap terbaca
			preload("res://render/aura.gd").pasang(u, undak, u.ELEM_COL.get(u.elemen, Color("b9a2ff")))

# ---------------------------------------------------------------- putaran utama
func _physics_process(dt: float) -> void:
	if fase == "" and _ulang > 0.0:
		_ulang -= dt
		if _ulang <= 0.0: _serbuan()
	if fase == "" or pemain() == null: return
	_waktu += dt
	_jalur_sisa = 1
	_momen_t -= dt
	_bunyi -= dt
	ragu -= dt
	for k in 2:
		serbu[k] = maxf(0.0, serbu[k] - dt)
		jeda_serbu[k] = maxf(0.0, jeda_serbu[k] - dt)
	for k in range(_nanti.size() - 1, -1, -1):
		_nanti[k][0] -= dt
		if _nanti[k][0] <= 0.0:
			var f: Callable = _nanti[k][1]
			_nanti.remove_at(k)
			f.call()
	_hitung -= dt
	if _hitung <= 0.0:
		_hitung = 0.25
		_hitung_incaran()
	for u: Variant in _semua: if is_instance_valid(u): u.step(dt)
	_terbangkan(dt)
	_derap -= dt
	if _derap <= 0.0:
		_derap = 2.0
		_semua = _semua.filter(func(u: Variant) -> bool: return is_instance_valid(u))
		if _semua.any(func(u: Prajurit) -> bool: return not u.dead and u.vel.length() > 25.0): Sfx.play("pasukan", tengah, -3.0)
	match fase:
		"siap": _siap(dt)
		"tempur": _tempur(dt)
		"usai": if _waktu > 9.0: _bersih()
	if fase in ["siap", "tempur"]:
		_catat -= dt
		if _catat <= 0.0:
			_catat = 1.0
			_simpan()

func _siap(dt: float) -> void:
	if info.no == PULAU:      # menunggu pemain, selama apa pun; siluman tetap ada sampai barisan beradu
		if _waktu < 5.0 or pemain().dead or pemain().position.distance_to(tengah) > 330.0: return
		_usir_liar()
		_pulau_beradu = true
		Bus.pertempuran.emit(info)
	elif _menghilang(dt): return
	elif pemain().position.distance_to(tengah) > 330.0 and _waktu < 60.0 or _waktu < 7.0: return
	fase = "tempur"
	_waktu = 0.0
	serbukan(KITA if info.menyerang else LAWAN)
	kata("Barisan beradu. Beri perintah dengan %s, %s, %s." % [Bus.tombol("perintah1"), Bus.tombol("perintah2"), Bus.tombol("perintah3")], 5.0)

## Pemain tidak ada di dekat barisan. Dihitung mundur, lalu pasukannya bertempur tanpa dia.
func _menghilang(dt: float) -> bool:
	if pemain().dead: return false
	tunggu = tunggu + dt if pemain().position.distance_to(tengah) > JAUH else maxf(0.0, tunggu - dt * 3.0)
	if tunggu < TUNGGU: return false
	_tinggalkan()
	return true

func _tempur(dt: float) -> void:
	if _menghilang(dt): return
	# lawan: yang menyerang selalu maju, yang diserang menunggu dulu di barisannya
	if perintah[LAWAN] == "bertahan" and _waktu > 20.0: perintah[LAWAN] = "maju"
	if perintah[LAWAN] == "maju" and jeda_serbu[LAWAN] <= 0.0 and semangat[LAWAN] > 45.0: serbukan(LAWAN)
	for k in 2:
		if perintah[k] == "bertahan": semangat[k] = minf(100.0, semangat[k] + 0.35 * dt)
		if _waktu > LAMA: semangat[k] -= 0.9 * dt
		if semangat[k] < 30.0:
			for u: Prajurit in pasukan[k]: if not u.lari and u.kelas != "jago" and randf() < (30.0 - semangat[k]) * 0.004 * dt: _buat_lari(u)
	if sendiri():
		if _murid_awal + info.kita.prajurit > 0: semangat[LAWAN] = minf(100.0, semangat[LAWAN] + 0.8 * dt)
		if pemain().dead: return _putus(false)
	elif semangat[KITA] <= 0.0:
		for u: Prajurit in pasukan[KITA]: _buat_lari(u)
		if pemain().dead: return _putus(false)
		kata("Barisanmu patah dan lari. Tinggal kamu yang berdiri.", 6.0)
	if semangat[LAWAN] <= 0.0 or pasukan[LAWAN].all(func(u: Prajurit) -> bool: return u.lari): _putus(true)

func _hitung_incaran() -> void:
	for k in 2: for u: Prajurit in pasukan[k]: u.dikeroyok = 0
	_incar = 0
	for k in 2:
		for u: Prajurit in pasukan[k].duplicate():
			if u.lari and u.position.distance_to(pulang(k)) < 60.0 or u.lari and u.position.distance_to(tengah) > 400.0:
				_keluar(u)
			elif is_instance_valid(u.sasaran):
				if u.sasaran is Prajurit: u.sasaran.dikeroyok += 1
				else: _incar += 1

func _keluar(u: Prajurit) -> void:
	_pulang[u.sisi] += u.sisa()
	pasukan[u.sisi].erase(u)
	u.remove_from_group("enemies")
	u.lari = true
	var t := u.create_tween()
	t.tween_property(u, "modulate:a", 0.0, 0.5)
	t.tween_callback(u.queue_free)

func _buat_lari(u: Prajurit) -> void:
	if u.lari: return
	u.lari = true
	u.sasaran = null
	semangat[u.sisi] -= 40.0 * _bagian(u)

## Beratnya kehilangan satu petarung: dayanya dan banyaknya orang. Barisan prajurit yang habis tetap mematahkan semangat walau para jagonya utuh.
func _bagian(u: Prajurit) -> float:
	var kepala: float = info.kita.prajurit + _murid_awal if u.sisi == KITA else info.lawan.prajurit + info.lawan.jago.size()
	return 0.65 * u.daya / _awal[u.sisi] + 0.35 * (u.jumlah + u.orang.size()) / maxf(1.0, kepala)

# ---------------------------------------------------------------- perintah
func perintahkan(p: String) -> void:
	if not fase in ["siap", "tempur"] or p != "mundur" and pasukan[KITA].is_empty(): return
	if p == "mundur":
		if ragu <= 0.0:
			ragu = 3.0
			return kata("Mundur berarti kalah%s. Tekan %s sekali lagi." % [", tapi sisa pasukan selamat" if pasukan[KITA] else "", Bus.tombol("perintah3")], 3.0)
		Sfx.play("terompet")
		return _putus(false, true)
	perintah[KITA] = p
	if p == "maju" and fase == "tempur":
		if jeda_serbu[KITA] <= 0.0: serbukan(KITA)
		kata("Maju! Pukulan lebih keras, tapi barisan lebih terbuka.", 3.0)
	elif p == "bertahan": kata("Rapatkan barisan. Lebih tahan, tapi lawan sempat bernapas.", 3.0)

func serbukan(s: int) -> void:
	serbu[s] = SERBU
	jeda_serbu[s] = JEDA_SERBU
	Sfx.play("terompet" if s == LAWAN else "sorak", tengah - hadap(s) * 60.0)

func tenaga(s: int) -> float:
	return (1.2 if perintah[s] == "maju" else 0.8) * (1.5 if serbu[s] > 0.0 else 1.0) * (0.7 + 0.003 * semangat[s]) * (_nasib if s == KITA else 1.0)
func tahan(s: int) -> float:
	return (1.35 if perintah[s] != "maju" else 0.9) * (_nasib if s == KITA else 1.0)

# ---------------------------------------------------------------- otak bersama
func jalur(a: Vector2, b: Vector2) -> Array[Vector2i]:
	var en := _musuh_liar()
	if en == null or _jalur_sisa <= 0: return []
	_jalur_sisa -= 1
	return en.path(a, b)

## Terdekat, tetapi yang sudah dikeroyok dihindari supaya barisan melebar.
func cari(u: Prajurit) -> Node2D:
	var best := INF
	var out: Node2D
	var p := u.position
	for e: Prajurit in pasukan[1 - u.sisi]:
		if e.dead or e.lari: continue
		var n := p.distance_to(e.position) + e.dikeroyok * 13.0
		if n < best: best = n; out = e
	if u.sisi == LAWAN and not _pl.dead and (_pl.z < 14.0 or u.kelas in ["panah", "jago"]):
		if p.distance_to(_pl.position) + _incar * (9.0 if sendiri() else 24.0) - (45.0 if u.kelas == "jago" else 0.0) < best: out = _pl
	return out

## Dorongan supaya petarung tidak bertumpuk.
func renggang(u: Prajurit) -> Vector2:
	var out := Vector2.ZERO
	var p := u.position
	for k in 2:
		for e: Prajurit in pasukan[k]:
			var v := p - e.position
			if absf(v.x) > 13.0 or absf(v.y) > 13.0 or e == u: continue
			var l := v.length()
			if l < 13.0: out += (v / l if l > 0.1 else Vector2.from_angle(randf() * TAU)) * (13.0 - l) * 4.5
	return out.limit_length(40.0)

# ---------------------------------------------------------------- pukulan
func ancang(u: Prajurit, p: Vector2, sec: float) -> void:
	var v := _vfx()
	if v and u._jurus: v.muat(v.L.ATAS, v.J.KUMPUL, u.position + World.naik(Vector2(0, -16)), 22.0, sec, v.resep.AKAR.get(u.elemen, v.Pal.BAJA), 0.0, 5.0, 10.0)
	if u.sisi != LAWAN or not (u._jurus or u.sasaran == _pl and u.kelas == "jago"): return
	var cb := _tempur_()
	if cb: cb.mark(p, 32.0 if u._jurus else 22.0, sec, Prajurit.TELE)

func _tempur_() -> Node: return get_tree().get_first_node_in_group("combat")
func _vfx() -> Node: return get_node_or_null("../../Vfx")

func pukul(u: Prajurit, e: Node2D, detik: float) -> void:
	if e == _pl:
		if u.kelas == "jago" and _pl.position.distance_to(u._titik) > 27.0: return      # sudah menyingkir dari tandanya
		return _pukul_pemain(u, detik, "phys")
	_lukai(u, e, detik)
	if _bunyi <= 0.0 and _pl.position.distance_to(u.position) < 330.0:
		_bunyi = randf_range(0.09, 0.2)
		Sfx.play(["hit", "parry", "slash", "hit_stone"].pick_random(), u.position, -9.0)

func _lukai(u: Prajurit, e: Prajurit, detik: float) -> void:
	if e.dead: return
	e.vel += u.position.direction_to(e.position) * 26.0
	e.kena(minf(e.max_hp * 0.4, u.daya * _hp * LAJU_LUKA * detik * tenaga(u.sisi) / tahan(e.sisi) * randf_range(0.8, 1.2)))      # sekuat apa pun, tidak merobohkan orang dengan sekali pukul

func _pukul_pemain(u: Prajurit, detik: float, el: String) -> void:
	if _pl.dead or _pl.z >= 14.0 and u.kelas in ["tombak", "warga"]: return
	var bagian := clampf(u.daya / (Ranah.daya(GS.stage) * Perang.PEMAIN) * detik * 0.13, 0.008, 0.18)
	_pl.hurt(100.0 * pow(1.2, GS.stage) * bagian, el, u.position)      # jubah pemain menebalkan darah, bukan mengecilkan luka

func memanah(u: Prajurit, e: Node2D) -> void:
	Sfx.play("swing_1", u.position, -12.0, 1.4)
	_panah.append([u.position, e, 0.0, 0.25 + u.position.distance_to(e.position) / 330.0, u])

func _terbangkan(dt: float) -> void:
	for k in range(_panah.size() - 1, -1, -1):
		var a: Array = _panah[k]
		a[2] += dt
		if not is_instance_valid(a[1]) or not is_instance_valid(a[4]): _panah.remove_at(k)
		elif a[2] >= a[3]:
			_panah.remove_at(k)
			if a[1] == _pl: _pukul_pemain(a[4], Prajurit.JEDA.panah, "phys")
			else: _lukai(a[4], a[1], Prajurit.JEDA.panah)
	if is_instance_valid(_udara): _udara.queue_redraw()

func _gambar_panah() -> void:
	for a: Array in _panah:
		if not is_instance_valid(a[1]): continue
		var f: float = a[2] / a[3]
		var di := func(x: float) -> Vector2: return (a[0] as Vector2).lerp(a[1].position, x) + World.naik(Vector2(0, -14.0 - sin(x * PI) * 26.0))
		var p: Vector2 = di.call(f)
		var q: Vector2 = di.call(maxf(0.0, f - 0.09))
		_udara.draw_line(q, p, Color("2a1f1a"), 2.0)
		_udara.draw_line(q, p, Color("f1e8d3"), 1.0)

## Jurus unsur murid dan jago: satu petak luas, separuh lukanya untuk tiap orang di dalamnya.
func jurus(u: Prajurit, p: Vector2) -> void:
	var r := 32.0
	match u.elemen:
		"petir":
			var cb := _tempur_()
			if cb: cb.strike(p, 0.0, 0.0, "enemy" if u.sisi == LAWAN else "player", 0.25)      # hanya gambar dan bunyi; lukanya di bawah
		"es":
			for k in 4: _nanti.append([k * 0.06, func() -> void: Bus.explosion.emit(u_titik(u, p, 0.4 + k * 0.2), 10.0 + k * 3.0, "es")])
		"angin": Bus.explosion.emit(p, r, "angin")
		"tanah":
			Bus.jurus.emit("tombak", p, hadap(u.sisi))
			Bus.explosion.emit(p, 22.0, "tanah")
		"api":
			for k in 3: _nanti.append([k * 0.07, func() -> void: Bus.explosion.emit(p + Vector2.from_angle(k * 2.1) * 13.0, 17.0, "api")])
	var n := 0
	for e: Prajurit in pasukan[1 - u.sisi].duplicate():
		if e.position.distance_to(p) > r or n >= 5: continue
		n += 1
		e.vel += p.direction_to(e.position) * 70.0
		_lukai(u, e, 2.0)
	if u.sisi == LAWAN and _pl.position.distance_to(p) < r + 4.0: _pukul_pemain(u, 2.2, u.elemen)
func u_titik(u: Prajurit, p: Vector2, f: float) -> Vector2: return u.position.lerp(p, f) if is_instance_valid(u) else p

func terpukul(u: Prajurit, el: String) -> void:
	var v := _vfx()
	if v and v.view.grow(20.0).has_point(u.position): v.resep.kena(u, _pl.position.direction_to(u.position), el, false)

# ---------------------------------------------------------------- roboh, semangat, gugur
func roboh(u: Prajurit) -> void:
	pasukan[u.sisi].erase(u)
	if not fase in ["siap", "tempur"]: return
	ukur.mati[u.sisi] += u.jumlah + u.orang.size()
	var bagian := _bagian(u)
	semangat[u.sisi] -= 170.0 * bagian * (0.3 if u.lari else 1.0)
	semangat[1 - u.sisi] = minf(100.0, semangat[1 - u.sisi] + 20.0 * bagian)
	if u.oleh_pemain:
		ukur.oleh_pemain += 1
		GS.gain_xp(GS.kill_xp("rogue", u.level))
	if u.panji:
		semangat[u.sisi] -= 5.0
		kata("Panji %s jatuh!" % ("kita" if u.sisi == KITA else "lawan"), 3.0)
	if u.kelas == "jago":
		semangat[LAWAN] -= 9.0
		kata("%s roboh. Barisan lawan goyah!" % u.nama, 4.0)
		var v := _vfx()
		if v: v.resep.sosok(u, v.Pal.JIWA, 2, 0.8)
		Sfx.play("sorak", u.position, -4.0)
	for no: int in u.orang if u.kelas == "murid" else []: _nasib_murid(u, no)

## Peluang di sini sepadan dengan undian perang.gd; di sana yang sekarat masih diberi satu peluang selamat lagi.
func _nasib_murid(u: Prajurit, no: int) -> void:
	if info.no == PULAU:
		if is_instance_valid(papan): papan.catat("%s terluka, diseret ke belakang" % u.nama, false)
		return
	var m: Dictionary = Sekte.murid.satu(no)
	if m.is_empty(): return
	semangat[KITA] -= 3.0 / maxf(1.0, _murid_awal / 10.0)
	var x: float = Sekte.rng.randf()
	if m.tokoh == "" and x < 0.24 and _gugur.size() < ceili(_murid_awal / 4.0):
		_gugur.append(no)
		if is_instance_valid(papan): papan.catat("%s roboh dan tidak bangun lagi" % m.nama, true)
		if _momen_t > 0.0: return
		_momen_t = 8.0
		var kata_ := "Ketua... pulanglah. Ada yang menunggu."
		for w: String in m.watak: if UCAP.has(w): kata_ = UCAP[w]
		if is_instance_valid(papan): papan.momen(m.nama, kata_)
		Sfx.play("gong", u.position, -8.0, 0.7)
		var v := _vfx()
		if v:
			v.lambat(0.3, 0.8)
			v.redup(0.45, 1.6)
			v.resep.sosok(u, v.Pal.JIWA, 2, 1.4)
			for k in 10: v.butir(v.B.JIWA, u.position + Vector2(randf_range(-9, 9), 0), randf_range(4, 16), Vector2(randf_range(-14, 14), 0), randf_range(18, 40), randf_range(1.2, 2.0), v.Pal.EMAS, 2.0, 0.0)
	elif x < 0.85 or m.tokoh != "":
		_luka.append(no)
		if is_instance_valid(papan): papan.catat("%s terluka, diseret ke belakang" % m.nama, false)

func _ketua_jatuh() -> void:
	if fase != "tempur": return
	_jatuh += 1
	semangat[KITA] -= JATUH
	if _jatuh >= 2 or sendiri() or semangat[KITA] <= 0.0: return _putus(false)
	kata("Kamu roboh dan dibopong ke belakang. Barisan goyah. Kembalilah.", 6.0)

# ---------------------------------------------------------------- hasil
func _simpan() -> void:
	var p: Dictionary = Sekte.perang._satu(info.no)
	if p.is_empty(): return
	p.tempur = Sekte.hari + 1      # selama barisan masih beradu, pergantian hari tidak memotongnya
	p.nyata = {"kita": orang(KITA) + _pulang[KITA], "lawan": orang(LAWAN) + _pulang[LAWAN], "semangat": semangat.duplicate(), "awal": _awal.duplicate(), "nasib": _nasib, "jatuh": _jatuh,
		"gugur": _gugur.duplicate(), "luka": _luka.duplicate(), "warga": _jumlah_daya(pasukan[KITA].filter(func(u: Prajurit) -> bool: return u.kelas == "warga")),
		"jago": pasukan[LAWAN].filter(func(u: Prajurit) -> bool: return u.kelas == "jago").map(func(u: Prajurit) -> int: return u.orang[0]),
		"daya": range(2).map(func(k: int) -> float: return pasukan[k].reduce(func(n: float, u: Prajurit) -> float: return n + u.daya * u.hp / u.max_hp, 0.0) * (0.5 + maxf(0.0, semangat[k]) / 200.0))}

func _putus(menang: bool, mundur := false) -> void:
	var h := {"no": info.no, "menang": menang, "sisa_kita": orang(KITA) + _pulang[KITA], "sisa_lawan": orang(LAWAN) + _pulang[LAWAN], "gugur": _gugur, "luka": _luka, "pemain_ikut": true}
	var pemenang: Array = ["sisa_kita", info.kita.prajurit] if menang else ["sisa_lawan", info.lawan.prajurit]
	if not mundur: h[pemenang[0]] += int((pemenang[1] - h[pemenang[0]]) * 0.4)      # yang menguasai medan sempat mengangkut orangnya yang terluka
	if mundur: h.sisa_kita = int(h.sisa_kita * 0.92)      # barisan belakang menahan yang mengejar
	_kirimkan(h, "Mundur" if mundur else "Menang" if menang else "Kalah")

func _tinggalkan() -> void:
	if info.no == PULAU: return _putus(false)
	_simpan()
	var p: Dictionary = Sekte.perang._satu(info.no)
	if p.is_empty(): return _bersih()
	_kirimkan(_tanpa_ketua(p), "")

func _undi(p: Dictionary) -> void:
	var h: Dictionary = _tanpa_ketua(p) if p.has("nyata") else Sekte.perang.selesaikan(p.no).merged({"pemain_ikut": false})
	if h.has("menang"): Bus.pertempuran_usai.emit(h)

## Rumus undian perang.gd dengan pasukan yang masih berdiri, tanpa daya ketuanya.
func _tanpa_ketua(p: Dictionary) -> Dictionary:
	var n: Dictionary = p.nyata
	var r := Perang.peluang(n.daya[KITA], n.daya[LAWAN])
	var menang: bool = Sekte.rng.randf() < r
	var gugur: Array = n.gugur.duplicate()
	var luka: Array = n.luka.duplicate()
	for no: int in p.kita.murid:
		if no in gugur or no in luka: continue
		var x: String = Sekte.murid.undi_maut(no, 0.35 if menang else 1.0)
		if x == "luka": luka.append(no)
		elif x == "gugur" and gugur.size() < ceili(p.kita.murid.size() / 4.0): gugur.append(no)
	return {"no": p.no, "menang": menang, "sisa_kita": n.kita - Perang.korban(n.kita, menang, r), "sisa_lawan": n.lawan - Perang.korban(n.lawan, not menang, 1.0 - r), "gugur": gugur, "luka": luka, "pemain_ikut": false}

func _kirimkan(h: Dictionary, judul: String) -> void:
	if _kirim: return
	_kirim = true
	fase = "usai"
	_waktu = 0.0
	_panah.clear()
	_nanti.clear()
	var nama := {}
	for no: int in h.gugur + h.luka: nama[no] = Sekte.murid.satu(no).get("nama", "Murid")
	hasil = h.merged({"judul": judul if judul != "" else "Menang tanpamu" if h.menang else "Kalah tanpamu", "awal_kita": info.kita.prajurit, "awal_lawan": info.lawan.prajurit})
	Bus.pertempuran_usai.emit(h)
	if info.no == PULAU: _usai_pulau(h.menang)
	# yang disangka gugur kadang masih bernapas: perang.gd yang memutuskan, papan menyebut keadaan sebenarnya
	hasil.nama_gugur = h.gugur.filter(func(no: int) -> bool: return Sekte.murid.satu(no).is_empty()).map(func(no: int) -> String: return nama[no])
	hasil.selamat = h.gugur.filter(func(no: int) -> bool: return not Sekte.murid.satu(no).is_empty()).map(func(no: int) -> String: return nama[no])
	hasil.nama_luka = h.luka.map(func(no: int) -> String: return nama[no])
	var kalah := LAWAN if h.menang else KITA
	for u: Prajurit in pasukan[kalah]:
		u.lari = true
		u.sasaran = null
	for u: Prajurit in pasukan[1 - kalah]:
		u.sorak = true
		u.sasaran = null
		u._ayun = 0.0
	for u: Prajurit in pasukan[LAWAN]: u.remove_from_group("enemies")      # yang lari tidak lagi jadi buruan
	if is_instance_valid(papan): papan.usai()

func _usai_pulau(menang: bool) -> void:
	_pulau_beradu = false
	for k: String in ["serbuan_pulau", "kalah_pulau"] if menang else []: GS.counts.erase(k)
	if not menang:
		GS.counts["kalah_pulau"] = GS.counts.get("kalah_pulau", 0) + 1
		_ulang = JEDA_ULANG
		Bus.toast.emit("%s mundur dulu, tapi pasti kembali. Pulihkan dirimu, lalu datangi barisan lagi." % info.nama[1])
	Sekte.rintis.catat_bertahan(menang)

## Diputuskan pihak lain: hari berganti, semedi, atau perangnya batal.
func _diputuskan(h: Dictionary) -> void:
	if _kirim or not fase in ["siap", "tempur"] or h.get("no", -1) != info.no: return
	_kirim = true
	Bus.toast.emit("Pertempuran sudah diputuskan. Barisan bubar.")
	_bersih()

func _bersih() -> void:
	if fase != "":
		var en := _musuh_liar()
		if en: en.auto = true
	fase = ""
	for u: Variant in _semua:
		if not is_instance_valid(u): continue
		u.remove_from_group("enemies")
		u.remove_from_group("bayang")
		var t: Tween = u.create_tween()
		t.tween_property(u, "modulate:a", 0.0, 0.7)
		t.tween_callback(u.queue_free)
	_semua = []
	pasukan = [[], []]
	_panah.clear()
	_nanti.clear()
	if is_instance_valid(_udara): _udara.queue_redraw()
	if is_instance_valid(papan): papan.queue_free()
	papan = null

# ---------------------------------------------------------------- papan di layar
## Menumpang HUD: semangat kedua pihak, tiga perintah, nama di atas kepala, yang gugur, dan ringkasan hasil.
class Papan extends Control:
	const PERINTAH := [["maju", "Maju", "perintah1"], ["bertahan", "Bertahan", "perintah2"], ["mundur", "Mundur", "perintah3"]]
	const W := 780.0
	var medan: Node2D
	var pesan_t := 0.0
	var tombol := {}
	var _baris: Array = []           # [teks, gugur, sisa detik]
	var _momen := {}
	var _hasil_t := 0.0
	var _hantu := [1.0, 1.0]         # semangat yang baru saja hilang

	func _ready() -> void:
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		mouse_filter = MOUSE_FILTER_IGNORE
		var h := K.hbox(12)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		add_child(h)
		h.set_anchors_preset(PRESET_CENTER_TOP)
		h.offset_left = -W * 0.5; h.offset_right = W * 0.5; h.offset_top = 124; h.offset_bottom = 172
		for p: Array in PERINTAH:
			var b := K.button(Bus.awalan(p[2]) + p[1], func() -> void: medan.perintahkan(p[0]))
			b.focus_mode = FOCUS_NONE
			b.custom_minimum_size = Vector2(190, 48)
			h.add_child(b)
			tombol[p[0]] = b

	func _input(e: InputEvent) -> void:
		if not is_visible_in_tree() or not e is InputEventKey or not e.pressed or e.echo or medan.pemain().dead: return
		for p: Array in PERINTAH:
			if not e.is_action(p[2]): continue
			medan.perintahkan(p[0])
			get_viewport().set_input_as_handled()

	func catat(t: String, gugur: bool) -> void:
		_baris.append([t, gugur, 8.0 if gugur else 5.0])
		if _baris.size() > 6: _baris.pop_front()
	func momen(nama: String, kata_: String) -> void: _momen = {"nama": nama, "kata": kata_, "t": 4.2}
	func usai() -> void: _hasil_t = 9.0
	## Barisan pulau menunggu pemain yang masih mengurus hal lain: cukup penunjuk arahnya.
	func menunggu() -> bool: return medan.info.no == medan.PULAU and medan.fase == "siap" and medan.pemain().position.distance_to(medan.tengah) > 330.0

	func _process(dt: float) -> void:
		pesan_t -= dt
		_hasil_t -= dt
		if not _momen.is_empty():
			_momen.t -= dt
			if _momen.t <= 0.0: _momen = {}
		for b: Array in _baris: b[2] -= dt
		_baris = _baris.filter(func(b: Array) -> bool: return b[2] > 0.0)
		for k in 2: _hantu[k] = maxf(medan.semangat[k] / 100.0, _hantu[k] - dt * 0.25)
		for p: String in tombol:
			var nyala: bool = medan.ragu > 0.0 if p == "mundur" else medan.perintah[0] == p
			tombol[p].visible = medan.fase in ["siap", "tempur"] and not menunggu() and (p == "mundur" or not medan.pasukan[0].is_empty())
			tombol[p].modulate = Color(1.3, 1.25, 0.95) if nyala else Color(0.72, 0.74, 0.85)
		queue_redraw()

	func _draw() -> void:
		if medan.fase in ["siap", "tempur"]:
			if not menunggu(): _nama(); _semangat()
			if medan.fase == "tempur" or medan._waktu > 4.0: _petunjuk()      # nama daerah tampil di tempat yang sama saat baru tiba
		var y := 812.0
		for b: Array in _baris:
			K.text_at(self, "isi", b[0], Vector2(36, y), 21, Color(K.GOLD if b[1] else K.PAPER, minf(1.0, b[2])), 8)
			y += 30.0
		if not _momen.is_empty():
			var a := minf(1.0, minf(_momen.t, (4.2 - _momen.t) * 4.0))
			var m := Vector2(size.x * 0.5, size.y * 0.66)
			draw_rect(Rect2(0, m.y - 62, size.x, 124), Color(K.INK, 0.62 * a))
			K.text_mid(self, "judul", _momen.nama, m - Vector2(0, 22), 42, Color(K.GOLD, a), 10)
			K.text_mid(self, "isi", "\"%s\"" % _momen.kata, m + Vector2(0, 28), 25, Color(K.PAPER, a), 8)
		if _hasil_t > 0.0: _hasil()

	func _semangat() -> void:
		var x := size.x * 0.5 - W * 0.5
		draw_rect(Rect2(x, 18, W, 98), Color(K.INK, 0.8))
		var i: Dictionary = medan.info
		var nama: Array = i.nama if i.has("nama") else [Sekte.nama, Sekte.perang.nama_faksi(i.faksi)]
		var isi := ["%d prajurit   %d murid" % [medan.orang(0), medan.murid_tegak()] if medan.orang(0) + medan.murid_tegak() > 0 else "%d penduduk membantu" % medan.pasukan[0].size() if medan.pasukan[0] else "Kamu sendirian", "%d jagoan   %d prajurit" % [medan.jago_tegak(), medan.orang(1)]]
		if i.no == medan.PULAU and medan.pasukan[0]: isi[0] = "%d orang menjaga pulau" % medan.pasukan[0].size()
		for k in 2:
			var kiri := x + 14.0 if k == 0 else size.x * 0.5 + 34.0
			var w := W * 0.5 - 48.0
			var s: float = clampf(medan.semangat[k] / 100.0, 0.0, 1.0)
			var c: Color = medan.warna[k]
			if c.get_luminance() < 0.35: c = c.lightened(0.35)
			_tulis(nama[k], k, kiri, w, 44.0, 23, K.PAPER)
			draw_rect(Rect2(kiri, 54, w, 22), K.INK)
			for q: Array in [[_hantu[k], Color(K.PAPER, 0.7)], [s, c if s > 0.3 or fmod(Time.get_ticks_msec() * 0.001, 0.5) < 0.3 else K.CIN]]:
				var pj: float = (w - 4.0) * q[0]
				draw_rect(Rect2(kiri + 2.0 + (0.0 if k == 1 else w - 4.0 - pj), 56, pj, 18), q[1])
			draw_rect(Rect2(kiri, 54, w, 22), K.LINE, false, 2.0)
			_tulis(isi[k], k, kiri, w, 102.0, 19, K.MUTED)
		K.text_mid(self, "segel", "戰", Vector2(size.x * 0.5, 62), 40, K.GOLD, 8)

	func _tulis(t: String, k: int, x: float, w: float, y: float, px: int, c: Color) -> void:
		draw_string(K.font(), Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT if k == 0 else HORIZONTAL_ALIGNMENT_RIGHT, w, px, c, TextServer.JUSTIFICATION_NONE)

	## Pesan sebentar, atau arah ke barisan bila pemain jauh.
	func _petunjuk() -> void:
		var pl: Node2D = medan.pemain()
		var ke: Vector2 = medan.tengah - pl.position
		var jauh: bool = ke.length() > medan.JAUH or medan.fase == "siap" and ke.length() > 330.0
		var t: String = medan.pesan if pesan_t > 0.0 else ""
		if jauh:
			t = "Barisan menunggumu, %d langkah lagi" % (ke.length() / 16.0)
			if medan.tunggu > 0.0: t += ". Tanpa kamu mereka bertempur dalam %d detik" % ceili(medan.TUNGGU - medan.tunggu)
		elif t == "" and medan.sendiri(): t = "Tinggal kamu yang berdiri. Kalau roboh, %s" % ("mereka menang" if medan.info.no == medan.PULAU else "daerah ini hilang")
		elif t == "" and medan.fase == "siap": t = "Barisan bersiap..."
		if t == "": return
		var w := K.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var m := Vector2(size.x * 0.5, 202)
		draw_rect(Rect2(m.x - w * 0.5 - 18, m.y - 20, w + 36, 40), Color(K.INK, 0.82))
		K.text_mid(self, "isi", t, m, 22, K.GOLD if jauh else K.PAPER)
		if not jauh: return
		var a := World.layar(ke).angle()
		var ujung := PackedVector2Array()
		for q: Vector2 in [Vector2(26, 0), Vector2(-16, 18), Vector2(-7, 0), Vector2(-16, -18)]: ujung.append(Vector2(m.x, 252) + q.rotated(a))
		draw_colored_polygon(ujung, K.GOLD)

	## Nama murid dan jago. Yang bertindihan dengan nama lebih penting tidak ditulis.
	func _nama() -> void:
		var hud := get_parent()
		if not hud.has_method("world_to_ui"): return
		var pp: Vector2 = medan.pemain().position
		var daftar: Array = (medan.pasukan[0] + medan.pasukan[1]).filter(func(u: Node2D) -> bool: return u.nama != "")
		daftar.sort_custom(func(a: Node2D, b: Node2D) -> bool: return (a.position.distance_to(pp) - 1000.0 * float(a.kelas == "jago")) < (b.position.distance_to(pp) - 1000.0 * float(b.kelas == "jago")))
		var pakai: Array[Rect2] = [Rect2(size.x * 0.5 - W * 0.5, 0, W, 226), Rect2(0, 0, 520, 540), Rect2(size.x - 420, 0, 420, 560), Rect2(size.x * 0.5 - 330, size.y - 130, 660, 130)]
		if not _momen.is_empty(): pakai.append(Rect2(0, size.y * 0.66 - 62, size.x, 124))
		var f := K.font()
		for u: Node2D in daftar:
			var p: Vector2 = hud.world_to_ui(u.position) - Vector2(0, 168)
			var w := f.get_string_size(u.nama, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
			var r := Rect2(p.x - w * 0.5 - 3, p.y - 12, w + 6, 24)
			if not Rect2(Vector2.ZERO, size).encloses(r) or pakai.any(func(q: Rect2) -> bool: return q.intersects(r)): continue
			pakai.append(r)
			K.text_mid(self, "isi", u.nama, p, 19, Color("ffb9a0") if u.kelas == "jago" else K.PAPER, 7)

	func _hasil() -> void:
		var h: Dictionary = medan.hasil
		if h.is_empty(): return
		var a := minf(1.0, _hasil_t)
		var baris: Array = [["Prajurit kita: %d dari %d pulang" % [mini(h.sisa_kita, maxi(0, h.awal_kita - 1)), h.awal_kita], K.PAPER] if h.awal_kita > 0 else ["", K.PAPER],
			["Prajurit lawan: %d dari %d roboh" % [maxi(1, h.awal_lawan - h.sisa_lawan), h.awal_lawan], K.PAPER] if h.awal_lawan > 0 else ["", K.PAPER],
			["Gugur: " + _daftar(h.nama_gugur), K.GOLD] if h.nama_gugur else ["", K.PAPER], ["Disangka gugur, ternyata masih bernapas: " + _daftar(h.selamat), K.JADE] if h.selamat else ["", K.PAPER],
			["Terluka: " + _daftar(h.nama_luka), K.MUTED] if h.nama_luka else ["", K.PAPER]].filter(func(b: Array) -> bool: return b[0] != "")
		var f := K.font()
		var tinggi := 96.0
		for b: Array in baris: tinggi += f.get_multiline_string_size(b[0], HORIZONTAL_ALIGNMENT_CENTER, 700, 23).y + 6.0
		var r := Rect2(size.x * 0.5 - 390, 210, 780, tinggi)
		draw_rect(r, Color(K.INK, 0.86 * a))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), Color(K.JADE if h.menang else K.CIN, a))
		K.text_mid(self, "judul", h.judul, Vector2(size.x * 0.5, r.position.y + 42), 44, Color(K.GOLD if h.menang else K.PAPER, a), 8)
		var y := r.position.y + 78.0
		for b: Array in baris:
			draw_multiline_string(f, Vector2(size.x * 0.5 - 350, y + f.get_ascent(23)), b[0], HORIZONTAL_ALIGNMENT_CENTER, 700, 23, -1, Color(b[1], a))
			y += f.get_multiline_string_size(b[0], HORIZONTAL_ALIGNMENT_CENTER, 700, 23).y + 6.0

	func _daftar(a: Array) -> String: return ", ".join(a.slice(0, 6)) + ("" if a.size() <= 6 else ", dan %d lagi" % (a.size() - 6))
