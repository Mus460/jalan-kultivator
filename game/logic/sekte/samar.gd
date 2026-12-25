extends "res://logic/sekte/modul.gd"
## Nama baik per provinsi dan penyamaran. Membuka topeng dengan dramatis hanya berhadiah bila sedang ada kejadian "diremehkan",
## dan tiap kejadian hanya berhadiah sekali per provinsi seumur permainan, jadi tidak bisa dipanen.
## s: nama {provinsi: n} | topeng id | sejak hari | curiga 0..1 | dikenal {provinsi: hari} | kisah kejadian yang terbuka | sudah {kejadian@provinsi: true} | undi dan hitung hari terakhir diundi dan dihitung | menyamar (hari), terbongkar | tabib {provinsi: n}
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const INGAT := 6            # hari orang satu provinsi masih mengingat wajah yang baru terbongkar
const PELUANG_KISAH := 0.5
const TABIB_MAKS := 30
## tampak = tahap yang terlihat orang; risiko = peluang terbongkar dasar per hari; hadiah = nama baik tambahan saat dibuka dramatis; sesudah = berapa hari pernah menyamar dulu.
## efek dibaca modul lain lewat efek(nama): beli dan jual = geseran harga kota, bakat = bakat orang terlihat, kisah = peluang tambahan diremehkan.
const TOPENG := {
	"pengemis": {"nama": "Pengemis Berkaleng Penyok", "ciri": "Baju tambalan, rambut kusut, dan kaleng yang isinya selalu satu keping.", "lebih": "Paling sering diremehkan, dan paling heboh waktu dibuka. Orang tidak menutupi bakatnya di depanmu.",
		"kurang": "Pedagang menaikkan harga supaya kamu cepat pergi.", "tampak": 0, "risiko": 0.03, "hadiah": 8, "sesudah": 0, "efek": {"beli": 0.10, "jual": -0.05, "bakat": 1.0, "kisah": 0.25}},
	"kuli": {"nama": "Kuli Panggul", "ciri": "Handuk di leher, bahu miring sebelah, dan bau karung beras.", "lebih": "Paling sulit dikenali. Tiap hari di kota atau desa dapat upah kecil.",
		"kurang": "Kalau menjual barang bagus, kamu dikira mencuri.", "tampak": 2, "risiko": 0.01, "hadiah": 4, "sesudah": 0, "efek": {"jual": -0.05}},
	"murid": {"nama": "Murid Gagal Ujian", "ciri": "Jubah kepanjangan, buku catatan basah, dan muka kurang tidur.", "lebih": "Calon murid mau bercerita jujur, jadi bakat mereka terlihat.",
		"kurang": "Murid sekte lain gampang curiga pada gerakanmu.", "tampak": 5, "risiko": 0.04, "hadiah": 6, "sesudah": 0, "efek": {"bakat": 1.0, "kisah": 0.15}},
	"pedagang": {"nama": "Pedagang Garam Keliling", "ciri": "Pikulan berderit, topi lebar, dan suara yang sudah serak menawar.", "lebih": "Harga beli lebih murah dan harga jual lebih baik di semua kota.",
		"kurang": "Jarang ada yang repot-repot meremehkan pedagang.", "tampak": 7, "risiko": 0.03, "hadiah": 3, "sesudah": 1, "efek": {"beli": -0.05, "jual": 0.05, "kisah": -0.2}},
	"tabib": {"nama": "Tabib Kampung", "ciri": "Kotak obat berbunyi klotak-klotak dan jari yang selalu bau jahe.", "lebih": "Tiap hari di kota atau desa menolong orang sakit, dan nama baik di provinsi itu naik sedikit.",
		"kurang": "Banyak pasien, banyak yang mengingat wajahmu.", "tampak": 10, "risiko": 0.05, "hadiah": 5, "sesudah": 2, "efek": {}},
	"bangsawan": {"nama": "Bangsawan Jatuh Miskin", "ciri": "Sutra pudar, kipas robek, dan sopan santun yang mahal.", "lebih": "Kalau dibuka dramatis, penguasa daerah itu ikut segan dan hubungan kalian membaik.",
		"kurang": "Harga beli naik karena kamu dikira masih kaya, dan mata-mata suka memperhatikanmu.", "tampak": 12, "risiko": 0.08, "hadiah": 6, "sesudah": 4, "efek": {"beli": 0.05, "jual": 0.05}},
}
## Kejadian buatan modul ini: [hinaan, sesudah topeng dibuka]. Modul lain menambah lewat diremehkan(id, teks).
const KISAH := {
	"meja_kedai": ["Pelayan kedai menyuruhmu pindah ke meja dekat jamban, soalnya mejamu mau dipakai tamu penting.", "Tamu penting itu ternyata datang untuk mencari kamu. Pelayannya mengelap kursimu tiga kali dengan lengan bajunya sendiri."],
	"antre_beras": ["Seorang murid sekte menyerobot antrean beras dan mendorongmu ke lumpur.", "Murid itu mengenali auramu, lalu pelan-pelan mundur ke ujung antrean. Semua orang di antrean itu maju satu langkah sambil tersenyum."],
	"batu_uji": ["Penjaga batu uji tertawa. \"Kamu mau coba juga? Nanti batunya malah sedih.\"", "Kamu menyentuh batu uji itu dengan satu jari. Batunya menyala sampai atap, lalu retak dua. Penjaganya lupa menutup mulut."],
	"kereta": ["Kusir kereta mewah menyuruhmu minggir, padahal jalannya lebar sekali.", "Kudanya yang duluan berlutut. Kusirnya menyusul sesudah melihat awan ikut berhenti di atas kepalamu."],
	"tuan_muda": ["Seorang tuan muda melempar sekeping uang ke kakimu. \"Ambil. Hari ini aku sedang baik hati.\"", "Kamu mengembalikan uangnya lewat udara, pelan, sampai menempel di dahinya. Ayahnya datang berlari sambil minta maaf dari ujung jalan."],
	"tabib_palsu": ["Penjual obat palsu menuduhmu mengusir pelanggannya dan memanggil enam tukang pukul.", "Enam tukang pukul itu merasa lututnya lemas bersamaan. Penjualnya mengembalikan uang semua pelanggan hari itu, dan hari-hari sebelumnya."],
	"gerbang": ["Penjaga gerbang meminta pajak kaki. \"Kaki dua, bayarnya dua kali.\"", "Kamu melayang supaya kakimu tidak kena pajak. Sejak hari itu pajak kaki dihapus, dan penjaganya jadi sangat ramah pada semua orang."],
	"nenek_kue": ["Seorang preman menendang gerobak kue milik nenek tua, lalu menantang siapa saja yang berani protes. Dia menatapmu paling lama.", "Preman itu akhirnya mendorong gerobak si nenek pulang, sambil menjajakan kuenya. Suaranya ternyata bagus."],
	"lelang_kecil": ["Juru lelang melewati tanganmu tiga kali. \"Yang serius saja, ya, yang punya uang.\"", "Juru lelang menjatuhkan palunya ke kaki sendiri. Pemilik balai menawarkan kursi paling depan, dan kamu memilih duduk di bangku belakang."],
	"kapal": ["Awak perahu menyuruhmu ikut mendayung kalau mau duduk, padahal kamu sudah bayar.", "Sekali kamu mendayung, perahunya sampai sebelum tehnya dingin. Awaknya sekarang bercerita soal itu ke semua penumpang."],
	"guru_silat": ["Seorang guru silat mengajakmu ke depan untuk jadi contoh orang yang tidak berbakat.", "Kamu berdiri diam, dan dia tidak sanggup menggesermu sejengkal pun. Akhirnya dia memberi hormat, dan pelajaran hari itu jadi soal rendah hati."],
	"dukun": ["Peramal di pinggir jalan menolak membaca tanganmu. \"Nasib orang begini isinya cuma hujan.\"", "Peramal itu melihat tanganmu sekali lagi, menutup lapaknya, lalu mengejar kamu untuk mengembalikan uang semua orang yang pernah dia tipu."],
}
const GELAR := [[0, "Orang Baru"], [40, "Tetangga yang Dikenal"], [120, "Nama Baik di Kedai Teh"], [300, "Pelindung Desa"], [600, "Kebanggaan Provinsi"], [1200, "Legenda yang Masih Hidup"], [2500, "Nama yang Diajarkan di Sekolah"], [5000, "Sage of Nine Provinces"]]

var _tempur := false

func _init() -> void:
	Bus.pertempuran.connect(func(_i: Dictionary) -> void:
		_tempur = true
		_paksa_lepas("Topengmu kamu simpan. Pertempuran bukan tempat bersandiwara."))
	Bus.pertempuran_usai.connect(func(_i: Dictionary) -> void: _tempur = false)
	Bus.tribulation_started.connect(func(_n: int) -> void: _paksa_lepas("Petir langit tidak bisa dibohongi. Topengmu terlepas."))
	Bus.game_started.connect(func() -> void: if s.topeng != "": _undi_kisah())      # tiba di kota sambil menyamar
	Bus.enemy_killed.connect(func(_k: String, lv: int, _p: Vector2) -> void:
		if s.topeng != "" and lv > TOPENG[s.topeng].tampak: s.curiga = minf(0.3, s.curiga + 0.01))

func baru() -> void:
	_tempur = false
	s = {"nama": {}, "topeng": "", "sejak": 0, "curiga": 0.0, "dikenal": {}, "kisah": {}, "sudah": {}, "undi": 0, "hitung": 0, "menyamar": 0, "terbongkar": 0, "tabib": {}}

func siap() -> void:
	if not TOPENG.has(s.topeng): s.topeng = ""

# ---------- Nama baik ----------
func _prov() -> String: return Wil.provinsi(GS.peta) if Wil.ada(GS.peta) else "awan"
func _ramai() -> bool: return Wil.ada(GS.peta) and (Wil.kota(GS.peta) or Wil.punya(GS.peta, "desa"))

## Yang diraih di semua provinsi ditambah kemegahan bangunan (tidak menumpuk tiap hari).
func nama_baik() -> int:
	var n := int(Sekte.bangunan.efek("nama"))
	for p: String in s.nama: n += s.nama[p]
	return n
func nama_di(prov: String) -> int: return s.nama.get(prov, 0)
## prov kosong = provinsi tempat pemain berada.
func ubah_nama(n: int, sebab: String, prov := "") -> void:
	if n == 0: return
	if not Wil.PROVINSI.has(prov): prov = _prov()
	var lebih := mini(0, n + nama_di(prov))
	n -= lebih
	s.nama[prov] = nama_di(prov) + n
	if lebih < 0:      # aibmu terdengar sampai ke tempat kamu dikenal; kalau tidak, ingkar janji di negeri asing jadi gratis
		var lain: Array = s.nama.keys().filter(func(p: String) -> bool: return s.nama[p] > 0)
		lain.sort_custom(func(a: String, b: String) -> bool: return s.nama[a] > s.nama[b] or s.nama[a] == s.nama[b] and a < b)
		if not lain.is_empty(): ubah_nama(lebih, sebab, lain[0])
	if absi(n) >= 5: Sekte.kabar("Nama baikmu di %s %s (%s)." % [Wil.PROVINSI[prov].nama, "naik %d" % n if n > 0 else "turun %d" % -n, sebab], "baik" if n > 0 else "buruk")
	Bus.sekte_berubah.emit()
func gelar() -> String:
	var n := nama_baik()
	var out: String = GELAR[0][1]
	for g: Array in GELAR: if n >= g[0]: out = g[1]
	return out

# ---------- Topeng ----------
func topeng() -> Dictionary:
	if s.topeng == "": return {}
	return TOPENG[s.topeng].merged({"id": s.topeng, "sejak": s.sejak, "peluang": peluang(), "kisah": s.kisah.get("teks", "") if _kisah_sah() else ""})
func tahap_tampak() -> int: return GS.stage if s.topeng == "" else mini(GS.stage, TOPENG[s.topeng].tampak)
## 0 bila tidak menyamar. Nama efek: lihat TOPENG.
func efek(nama: String) -> float: return 0.0 if s.topeng == "" else float(TOPENG[s.topeng].efek.get(nama, 0.0))

func boleh_pakai(id: String) -> Dictionary:
	if not TOPENG.has(id): return _tidak("Topeng itu tidak ada")
	if s.topeng != "": return _tidak("Lepas dulu topeng yang sekarang")
	if GS.tribulation: return _tidak("Petir langit tidak bisa dibohongi")
	if _tempur or Sekte.perang.bertempur(): return _tidak("Tidak sempat berdandan di tengah pertempuran")
	var latihan: int = s.menyamar + Sekte.rintis.hitung("rintis:menyamar")      # menyusup ke perkemahan Void Robes juga latihan
	if latihan < TOPENG[id].sesudah: return _tidak("Berlatih dulu. Menyamar %d hari lagi" % (TOPENG[id].sesudah - latihan))
	var sisa: int = s.dikenal.get(_prov(), 0) - Sekte.hari
	if sisa > 0: return _tidak("Orang %s masih ingat wajahmu. Tunggu %d hari" % [Wil.PROVINSI[_prov()].nama, sisa])
	return {"ok": true, "why": ""}

## Semua topeng untuk layar pilihan.
func daftar() -> Array: return TOPENG.keys().map(func(id: String) -> Dictionary: return TOPENG[id].merged({"id": id}).merged(boleh_pakai(id)))

func pakai(id: String) -> Dictionary:
	var c := boleh_pakai(id)
	if not c.ok: return c
	s.topeng = id
	s.sejak = Sekte.hari
	s.curiga = 0.0
	s.kisah = {}
	if s.hitung < maxi(1, Sekte.hari): s.menyamar += 1      # sekali sehari, supaya bongkar pasang topeng bukan latihan
	s.hitung = maxi(1, Sekte.hari)
	_undi_kisah()
	_umumkan()
	return {"ok": true, "why": "", "teks": TOPENG[id].ciri}

## Dramatis hanya berhasil bila sedang diremehkan di provinsi ini; kalau tidak, topeng dilepas biasa. -> {ok, why, nama, teks}
func lepas(dramatis := false) -> Dictionary:
	if s.topeng == "": return _tidak("Kamu tidak sedang menyamar")
	var t: Dictionary = TOPENG[s.topeng]
	var n := 0
	var teks := "Topengmu kamu lipat dan simpan. Tidak ada yang memperhatikan."
	if dramatis and _kisah_sah():
		var k: Dictionary = s.kisah
		s.sudah["%s@%s" % [k.id, k.prov]] = true
		n = 6 + int(t.hadiah) + (Wil.tingkat(GS.peta) if Wil.ada(GS.peta) else 1)
		teks = k.balik
		s.dikenal[k.prov] = Sekte.hari + INGAT
		ubah_nama(n, "topeng dibuka", k.prov)
		var tuan: String = Sekte.wilayah.pemilik(GS.peta) if s.topeng == "bangsawan" and Wil.ada(GS.peta) else ""
		if not tuan in ["", "kita"]: Sekte.faksi.ubah_hubungan(tuan, 3, "segan padamu")
		Sekte.kabar("Kabar menyebar: %s itu ternyata ketua %s!" % [t.nama, Sekte.nama], "baik", true)
	_copot()
	return {"ok": true, "why": "", "nama": n, "teks": teks}

func _copot() -> void:
	s.topeng = ""
	s.curiga = 0.0
	s.kisah = {}
	_umumkan()
func _paksa_lepas(teks: String) -> void:
	if s.topeng == "": return
	_copot()
	Sekte.kabar(teks, "dunia", true)
func _umumkan() -> void:
	Bus.topeng_berubah.emit()
	Bus.sekte_berubah.emit()

# ---------- Diremehkan ----------
func _kisah_sah() -> bool: return not s.kisah.is_empty() and s.kisah.prov == _prov() and Sekte.hari - s.kisah.hari <= 1
## Mendaftarkan kejadian yang boleh dibalas dengan membuka topeng. false bila tidak menyamar atau kejadian ini sudah pernah berhadiah di sini.
func diremehkan(id: String, teks := "", balik := "") -> bool:
	if s.topeng == "" or s.sudah.has("%s@%s" % [id, _prov()]): return false
	var k: Array = KISAH.get(id, ["Ada yang memandangmu rendah di depan orang banyak.", "Semua orang terdiam. Orang yang tadi menertawakanmu tidak tahu harus melihat ke mana."])
	s.kisah = {"id": id, "prov": _prov(), "hari": Sekte.hari, "teks": teks if teks != "" else k[0], "balik": balik if balik != "" else k[1]}
	Sekte.kabar(s.kisah.teks, "dunia", true)
	Bus.sekte_berubah.emit()
	return true

## Paling banyak satu undian sehari, juga bila topeng dipasang dan dilepas berulang kali.
func _undi_kisah() -> void:
	if s.undi >= maxi(1, Sekte.hari) or not _ramai() or _kisah_sah(): return
	s.undi = maxi(1, Sekte.hari)
	Sekte.kocok("diremehkan:" + _prov())
	var sisa: Array = KISAH.keys().filter(func(id: String) -> bool: return not s.sudah.has("%s@%s" % [id, _prov()]))
	if sisa.is_empty() or Sekte.rng.randf() >= PELUANG_KISAH + efek("kisah"): return
	diremehkan(sisa[Sekte.rng.randi() % sisa.size()])

# ---------- Hari berganti ----------
## Peluang terbongkar hari ini: makin kuat, makin terkenal, dan makin lama menyamar, makin sulit disembunyikan.
func peluang() -> float:
	if s.topeng == "": return 0.0
	var t: Dictionary = TOPENG[s.topeng]
	var p: float = t.risiko + 0.002 * maxi(0, GS.stage - int(t.tampak)) + minf(0.15, 0.0005 * nama_di(_prov())) + 0.02 * mini(10, Sekte.hari - s.sejak) + s.curiga
	if s.dikenal.get(_prov(), 0) > Sekte.hari: p += 0.3
	return clampf(p, 0.01, 0.6)

func harian(hari: int) -> void:
	for p: String in s.dikenal.keys(): if s.dikenal[p] <= hari: s.dikenal.erase(p)
	if s.topeng == "" or not _ramai(): return
	if Sekte.rng.randf() < peluang():
		s.terbongkar += 1
		s.dikenal[_prov()] = hari + INGAT
		Sekte.kabar("Penyamaranmu sebagai %s terbongkar. Seorang anak kecil menunjukmu sambil berteriak, \"Itu kan ketua sekte!\" Nama baikmu turun 3, dan wajahmu diingat orang %d hari." % [TOPENG[s.topeng].nama, INGAT], "buruk", true)
		_copot()
		ubah_nama(-3, "ketahuan menyamar")
		return
	if s.topeng == "tabib" and s.tabib.get(_prov(), 0) < TABIB_MAKS:
		s.tabib[_prov()] = s.tabib.get(_prov(), 0) + 1
		ubah_nama(1, "menolong orang sakit")
	elif s.topeng == "kuli" and not Sekte.sedang_semedi(): GS.add_item("stone", 15 * Wil.tingkat(GS.peta))
	_undi_kisah()

func terap(kunci: String, nilai: Variant) -> bool:
	match kunci:
		"nama": ubah_nama(int(nilai), "cerita")
		"diremehkan": diremehkan(str(nilai))
		"buka_topeng": if s.topeng != "":
			s.dikenal[_prov()] = Sekte.hari + INGAT
			_copot()
		_: return false
	return true

func hitung(apa: String) -> int:
	match apa:
		"nama": return nama_baik()
		"menyamar", "terbongkar": return s[apa]
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	for p: String in s.nama: if not Wil.PROVINSI.has(p) or s.nama[p] < 0: out.append("nama baik rusak di " + p)
	if s.topeng != "" and not TOPENG.has(s.topeng): out.append("topeng asing " + s.topeng)
	if GS.tribulation and s.topeng != "": out.append("menyamar saat tribulation")
	if s.sudah.size() > 0 and s.menyamar == 0: out.append("topeng dibuka tanpa pernah dipakai")
	return out

func _tidak(why: String) -> Dictionary: return {"ok": false, "why": why}
