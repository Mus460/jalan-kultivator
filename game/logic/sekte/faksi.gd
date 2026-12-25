extends "res://logic/sekte/modul.gd"
## 19 kekuatan benua: ekonomi, hubungan, ekspansi, perang antar mereka, dan diplomasi dengan sekte pemain ("kita").
## AI membayar prajurit dan upahnya, dibatasi luas wilayah yang sama rumusnya, dan bertempur dengan rumus perang.gd.
## s.f[id] = {kas, murid, prajurit, tahap, hub, status, sejak, sampai, jeda {jenis: hari}, oleh, lelah, kelana, hasil}; s.antar["a|b"]; s.perang = perang antar AI.
const F := preload("res://logic/sekte/data/faksi.gd").F
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const Perang := preload("res://logic/sekte/perang.gd")
const STATUS := ["netral", "perang", "gencatan", "dagang", "sekutu", "bawahan", "lebur", "runtuh"]
const JENIS := ["hadiah", "dagang", "gencatan", "damai", "sekutu", "bawahan", "lebur", "perang"]
const UKURAN := {"kecil": 1, "besar": 3, "raja": 6, "iblis": 5}
## Peluang tiap giliran (3 hari sekali): meluas ke tanah kosong, menyatakan perang; geser = arah hubungan dengan tetangga; berani = perbandingan daya minimum.
const WATAK := {
	"dagang": {"luas": 0.03, "perang": 0.01, "geser": 1, "berani": 2.0, "awal": 5, "ramah": 0.20},
	"damai": {"luas": 0.01, "perang": 0.0, "geser": 1, "berani": 9.0, "awal": 10, "ramah": 0.15},
	"bangga": {"luas": 0.03, "perang": 0.04, "geser": 0, "berani": 1.3, "awal": 0, "ramah": -0.10},
	"rakus": {"luas": 0.08, "perang": 0.07, "geser": -1, "berani": 1.1, "awal": -15, "ramah": 0.0},
	"licik": {"luas": 0.05, "perang": 0.05, "geser": -1, "berani": 1.2, "awal": -10, "ramah": -0.05},
	"tertutup": {"luas": 0.01, "perang": 0.01, "geser": 0, "berani": 1.6, "awal": 0, "ramah": -0.15},
	"perang": {"luas": 0.07, "perang": 0.12, "geser": -1, "berani": 0.9, "awal": -20, "ramah": -0.20},
}
const TOKOH := ["zhao", "ledger", "willow", "crow", "nether"]      # dipakai cerita: AI lain tidak boleh meruntuhkannya
const BERDIRI_MIN := 15              # supaya syarat cerita "bersatu 8" selalu masih bisa dicapai
const HARI_AMAN := 100               # AI tidak merebut markas sebelum benua berumur segini, supaya pemain sempat mengenal semua ketua
const LUAS_KOTA := ["w73", "w83"]    # kota cerita awal, hanya pemain atau cerita yang bisa mengambilnya
const NAMA := ["Bai Song", "Cao Ren", "Deng Yi", "Fang Ruo", "Guo Shan", "Hua Ling", "Jiang Mu", "Kong Yan", "Liang Bo", "Meng Tian", "Ning Shuang", "Pei Zhao", "Qiu Feng", "Rong Hai", "Shen Yao", "Tao Jing", "Wei Kang", "Xu Lan", "Yu Heng", "Zhong Li"]

func baru() -> void:
	s = {"f": {}, "antar": {}, "perang": [], "mulai": 0}
	for id: String in F: s.f[id] = _awal(id)

func _awal(id: String) -> Dictionary:
	var d: Dictionary = F[id]
	return {"kas": int(d.prajurit) * 30, "murid": d.murid, "prajurit": d.prajurit, "tahap": d.tahap, "hub": WATAK[d.watak].awal, "status": "netral",
		"sejak": 0, "sampai": 0, "jeda": {}, "oleh": "", "lelah": 0, "kelana": false, "hasil": 0}

func siap() -> void:
	for id: String in F:
		var f := _awal(id)
		if s.f.get(id) is Dictionary: f.merge(s.f[id], true)
		s.f[id] = f

# ---------- Baca ----------
## Ketua yang digantikan cerita: faksi -> [syarat, ketua barunya].
const PENERUS := {"crow": [["sesudah:matahari_terbenam", "Yan Shuo"]],
	"zhao": [["takhta_lian", "Emperor Zhao Lian"], ["takhta_kun", "Emperor Zhao Kun"], ["takhta_kosong", "Dewan Dua Belas Orang"]]}
func ketua(id: String) -> String:
	for p: Array in PENERUS.get(id, []): if GS.syarat(p[0]): return p[1]
	return F[id].ketua
func _hidup(id: String) -> bool: return s.f.has(id) and not s.f[id].status in ["lebur", "runtuh"]
func daftar() -> Array: return F.keys().filter(_hidup)
func info(id: String) -> Dictionary:
	if not s.f.has(id): return {}
	var f: Dictionary = s.f[id]
	return {"nama": F[id].nama, "ketua": ketua(id), "warna": F[id].warna, "kuat": daya(id), "murid": f.murid, "prajurit": f.prajurit, "tahap": f.tahap,
		"kas": f.kas, "status": f.status, "hubungan": f.hub}
func hubungan(id: String) -> int: return s.f[id].hub if s.f.has(id) else 0
func status(id: String) -> String: return s.f[id].status if s.f.has(id) else "netral"
func kawan_kita() -> Array: return daftar().filter(func(id: String) -> bool: return s.f[id].status in ["sekutu", "bawahan"])
func bersatu() -> int:
	return s.f.values().filter(func(f: Dictionary) -> bool: return f.status in ["sekutu", "bawahan", "lebur"] or f.status == "runtuh" and f.oleh == "kita").size()

func ubah_hubungan(id: String, n: int, _sebab := "") -> void:
	if not _hidup(id): return
	s.f[id].hub = clampi(s.f[id].hub + n, -100, 100)
	Bus.sekte_berubah.emit()

static func _kunci(a: String, b: String) -> String: return a + "|" + b if a < b else b + "|" + a
static func _dasar(a: String, b: String) -> int:
	if b in F[a].musuh or a in F[b].musuh: return -60
	return 50 if b in F[a].kawan or a in F[b].kawan else 0
func antar(a: String, b: String) -> int:
	if a == b: return 100
	if a == "kita": return hubungan(b)
	if b == "kita": return hubungan(a)
	return s.antar.get(_kunci(a, b), _dasar(a, b)) if F.has(a) and F.has(b) else 0
func _ubah_antar(a: String, b: String, n: int) -> void: s.antar[_kunci(a, b)] = clampi(antar(a, b) + n, -100, 100)

func daya_prajurit(id: String) -> float: return (25.0 + 5.0 * mini(4, UKURAN[F[id].besar])) * _tajam(id)
## Mutu prajurit dari tingkat markasnya; tidak pernah berubah, dan mencari markas berarti menyisir seluruh benua.
static var _ingat_tajam := {}
static func _tajam(id: String) -> float:
	if not _ingat_tajam.has(id): _ingat_tajam[id] = pow(1.04, Wil.tingkat(Wil.markas(id)))
	return _ingat_tajam[id]
func daya(id: String) -> float:
	if not _hidup(id): return 0.0
	var f: Dictionary = s.f[id]
	return f.prajurit * daya_prajurit(id) + f.murid * Ranah.daya(int(f.tahap * 0.5)) + Ranah.daya(f.tahap)

func _milik(id: String) -> Array: return Sekte.wilayah.milik(id)
func _umur() -> int: return maxi(0, Sekte.hari - s.mulai)
## Rumus yang sama dengan pemain: rumah + 2 + 3 x tingkat aula. Aula mereka naik satu tingkat tiap 60 hari.
func batas(id: String) -> int: return 3 + 3 * (1 + UKURAN[F[id].besar] / 3 + mini(4, _umur() / 60))
func _maks_prajurit(id: String, luas: int) -> int:
	return int(F[id].prajurit * (0.5 + 0.5 * minf(3.0, float(luas) / _luas_awal(id))) * (1.0 + minf(1.0, _umur() / 300.0)))
static var _ingat_luas := {}
static func _luas_awal(id: String) -> int:
	if not _ingat_luas.has(id): _ingat_luas[id] = maxi(1, Wil.W.values().filter(func(w: Array) -> bool: return w[3] == id).size())
	return _ingat_luas[id]

## Pasukan yang menjaga satu daerah: {prajurit, jago, dp}, dayanya sama dengan wilayah.daya_tahan(w). Tanpa undian, supaya ramalan di UI tidak berkedip.
func jaga(w: String) -> Dictionary:
	var id: String = Sekte.wilayah.pemilik(w)
	var tk := Wil.tingkat(w)
	var total: float = Sekte.wilayah.daya_tahan(w)
	var ada := _hidup(id)
	var dp := daya_prajurit(id) if ada else 25.0 * pow(1.04, tk)
	var n: int = Sekte.wilayah.info(w).garnisun.prajurit if ada else 4 + 4 * tk      # tanah kosong dijaga perampok setempat
	n = mini(n, int(total * 0.8 / dp))
	return {"prajurit": n, "jago": jago(id if ada else "", w, total - n * dp, ada and Wil.markas(id) == w), "dp": dp}

## Jagoan bernama yang dayanya berjumlah `total`; ketua sekte berdiri paling depan di markasnya.
func jago(id: String, w: String, total: float, ketua := false) -> Array:
	var h := absi(hash(id + w))
	var out := []
	if ketua:
		var t := mini(s.f[id].tahap, tahap_senilai(total * 0.8))
		out.append({"nama": ketua(id), "tahap": t, "elemen": F[id].elemen})
		total -= Ranah.daya(t)
	var n := clampi(1 + int(log(maxf(1.0, total / 200.0)) / log(2.5)), 1, 8)
	for i in n:
		out.append({"nama": NAMA[(h + i * 7) % NAMA.size()], "tahap": tahap_senilai(total / n),
			"elemen": F[id].elemen if F.has(id) else ["phys", "api", "angin", "tanah"][(h + i) % 4]})
	return out
static func tahap_senilai(d: float) -> int: return clampi(roundi(log(maxf(1.0, d / 10.0)) / log(1.13)), 0, Ranah.PUNCAK)

## Korban perang pihak AI; dipanggil perang.gd dan pertempuran antar AI.
func rugi(id: String, prajurit: int, jago: int) -> void:
	if not s.f.has(id): return
	s.f[id].prajurit = maxi(0, s.f[id].prajurit - prajurit)
	s.f[id].murid = maxi(0, s.f[id].murid - jago)

# ---------- Diplomasi pemain ----------
func daya_kita() -> float: return Sekte.perang.daya_total()

## Sekte kaya tidak tergerak oleh hadiah kecil: patokannya pendapatan sehari mereka.
func _harga(id: String, jenis: String) -> int:
	var h := maxi(300 * UKURAN[F[id].besar], s.f[id].hasil)
	match jenis:
		"hadiah": return h
		"dagang": return h * 3 / 2
		"gencatan": return h * 2
		"damai": return h * 3
		"sekutu": return h * 5
		"bawahan": return h * 4
		"lebur": return h * 8 + int(s.f[id].kas * 0.3)      # sebanyak kas yang ikut pindah, jadi melebur tidak pernah jadi pompa uang
	return 0

func tawaran(id: String) -> Array: return JENIS.map(func(j: String) -> Dictionary: return _tawar(id, j)) if s.f.has(id) else []

func _tawar(id: String, j: String) -> Dictionary:
	var out := {"jenis": j, "ok": false, "why": "", "peluang": 0.0, "biaya": _harga(id, j)}
	var f: Dictionary = s.f[id]
	var st: String = f.status
	var hub: int = f.hub
	var banding := 0.0 if j in ["hadiah", "dagang", "perang"] else daya_kita() / maxf(1.0, daya(id))      # menyapu semua murid
	var watak: Dictionary = WATAK[F[id].watak]
	var p := 0.0
	if not Sekte.berdiri: out.why = "Sektemu belum berdiri"
	elif st == "lebur": out.why = "Mereka sudah menyatu dengan sektemu"
	elif st == "runtuh": out.why = "Sekte ini sudah tidak ada"
	elif f.jeda.get(j, 0) > Sekte.hari: out.why = "Utusanmu baru saja dari sana. Coba lagi %d hari lagi" % (f.jeda[j] - Sekte.hari)
	else:
		match j:
			"hadiah":
				p = 1.0
				if st == "perang": out.why = "Kalian sedang berperang. Minta gencatan dulu"
				elif hub >= 100: out.why = "Hubungan kalian sudah sebaik mungkin"
			"dagang":
				p = 0.35 + hub / 100.0 + watak.ramah
				if st != "netral": out.why = "Hanya bisa saat hubungan kalian netral"
				elif hub < 10: out.why = "Hubungan minimal 10"
			"gencatan":
				p = 0.25 + (banding - 0.6) * 0.3 + f.lelah * 0.15
				if st != "perang": out.why = "Kalian tidak sedang berperang"
			"damai":
				p = 0.2 + (banding - 0.6) * 0.25 + f.lelah * 0.12 + (0.3 if st == "gencatan" else 0.0) + watak.ramah
				if not st in ["perang", "gencatan"]: out.why = "Kalian memang sudah damai"
			"sekutu":
				p = (hub - 25) / 60.0 + watak.ramah + clampf((banding - 0.3) * 0.2, 0.0, 0.3)
				if not st in ["netral", "dagang"]: out.why = "Berdamai dulu dengan mereka" if st in ["perang", "gencatan"] else "Mereka sudah berdiri di pihakmu"
				elif hub < 50: out.why = "Hubungan minimal 50"
				elif not _lawan_kawan(id).is_empty(): out.why = "Mereka bermusuhan dengan %s, kawanmu" % F[_lawan_kawan(id)[0]].nama
			"bawahan":
				p = (banding - 1.2) * 0.35 + hub / 250.0 + watak.ramah + (0.2 if st == "perang" else 0.0) + f.lelah * 0.1
				if st == "bawahan": out.why = "Mereka sudah tunduk padamu"
				elif banding < 1.5: out.why = "Kekuatanmu harus 1,5 kali kekuatan mereka"
				elif st != "perang" and hub < 30: out.why = "Hubungan minimal 30, atau tundukkan lewat perang"
			"lebur":
				p = (hub - 40) / 60.0 + (banding - 2.0) * 0.1 + watak.ramah
				if not st in ["bawahan", "sekutu"]: out.why = "Harus sekutu atau bawahanmu dulu"
				elif Sekte.hari - f.sejak < 10: out.why = "Ikatan kalian belum genap 10 hari"
				elif hub < 70: out.why = "Hubungan minimal 70"
				elif banding < 2.0: out.why = "Kekuatanmu harus 2 kali kekuatan mereka"
				elif not Sekte.perang.muat_wilayah(_milik(id).size()): out.why = "Main Hall belum sanggup mengurus daerah sebanyak itu"
			"perang":
				p = 1.0
				if st == "perang": out.why = "Kalian sudah berperang"
				elif st == "gencatan": out.why = "Gencatan senjata masih berlaku %d hari" % maxi(1, f.sampai - Sekte.hari)
		if not j in ["hadiah", "perang"]: p = clampf(p + minf(0.25, Sekte.bangunan.efek("diplomasi") * 0.04) + minf(0.1, Sekte.samar.nama_baik() / 5000.0), 0.05, 0.95)
	if out.why == "" and Sekte.kas.isi() < out.biaya: out.why = "Kas sekte kurang %d spirit stone" % (out.biaya - Sekte.kas.isi())
	out.ok = out.why == ""
	out.peluang = p if out.ok else 0.0
	return out

## Kawan kita yang bermusuhan dengan id. Tidak ada yang bisa bersahabat dengan dua orang yang saling membunuh.
func _lawan_kawan(id: String) -> Array: return kawan_kita().filter(func(x: String) -> bool: return x != id and antar(x, id) <= -40)

func ajukan(id: String, jenis: String) -> Dictionary:
	if not s.f.has(id) or not jenis in JENIS: return {"ok": false, "teks": "Tidak ada yang bisa ditemui"}
	var t := _tawar(id, jenis)
	if not t.ok: return {"ok": false, "teks": t.why}
	var f: Dictionary = s.f[id]
	var n: String = F[id].nama
	f.jeda[jenis] = Sekte.hari + (4 if jenis == "hadiah" else 2)
	Sekte.kocok("utusan:%s:%s" % [id, jenis])
	if Sekte.rng.randf() > t.peluang:
		ubah_hubungan(id, -1)
		return {"ok": false, "teks": "%s menolak dengan sopan. Biayanya tidak jadi keluar, coba lagi dua hari lagi." % n}
	if t.biaya > 0 and not Sekte.kas.bayar(t.biaya, "hadiah"): return {"ok": false, "teks": "Kas sekte tidak cukup"}
	if jenis != "lebur": f.kas += t.biaya      # biaya melebur habis untuk pesta dan pindahan, tidak kembali lewat kas yang ikut
	var teks := ""
	match jenis:
		"hadiah":
			f.hub = clampi(f.hub + maxi(1, int((9 - maxi(0, f.hub) / 12) * (1.0 + minf(0.6, Sekte.bangunan.efek("diplomasi") * 0.1)))), -100, 100)
			teks = "%s menerima hadiahmu. Hubungan kalian membaik." % n
		"dagang": teks = "%s setuju berdagang. Mulai besok hasilnya masuk kas tiap hari." % n
		"gencatan": teks = "%s setuju menahan pedang selama 10 hari." % n
		"damai": teks = "Perang dengan %s selesai. Semua orang bisa tidur lagi." % n
		"sekutu": teks = "%s sekarang sekutumu. Kalau kita diserang, mereka ikut datang." % n
		"bawahan": teks = "%s mengakui sektemu di atas mereka dan akan mengirim upeti tiap hari." % n
		"perang": teks = "Kamu menyatakan perang pada %s." % n
	if jenis == "lebur":
		_lebur(id)
		teks = "%s menurunkan papan namanya sendiri, lalu memasangnya di sebelah papan sektemu." % n
	elif jenis != "hadiah":
		var dulu: String = f.status
		_ubah_status(id, "netral" if jenis == "damai" else jenis)
		if jenis == "perang": _akibat_perang(id, dulu)
		elif jenis == "sekutu":
			for m: String in F[id].musuh: ubah_hubungan(m, -8)
			for m: String in F[id].kawan: ubah_hubungan(m, 5)
	if jenis != "hadiah": Sekte.kabar(teks, "perang" if jenis == "perang" else "baik")
	Bus.sekte_berubah.emit()
	return {"ok": true, "teks": teks}

## Mengingkari janji merusak nama baik; kawan mereka marah, musuh mereka senang.
func _akibat_perang(id: String, dulu: String) -> void:
	if dulu in ["dagang", "sekutu", "bawahan"]:
		Sekte.samar.ubah_nama(-20, "ingkar janji")
		for x: String in daftar(): if x != id: ubah_hubungan(x, -6)
	for x: String in daftar():
		if x != id: ubah_hubungan(x, -10 if antar(x, id) >= 40 else 6 if antar(x, id) <= -40 else 0)

## Status baru selalu membawa hubungan yang masuk akal, supaya janji yang baru dibuat (atau dipaksa cerita) tidak batal esoknya.
func _ubah_status(id: String, st: String) -> void:
	var f: Dictionary = s.f[id]
	f.status = st
	f.sejak = Sekte.hari
	f.sampai = Sekte.hari + 10 if st == "gencatan" else 0
	f.oleh = ""
	match st:
		"perang": f.hub = mini(f.hub, -50)
		"netral", "gencatan": f.hub = maxi(f.hub, -25)
		"dagang": f.hub = maxi(f.hub, 20)
		"sekutu": f.hub = maxi(f.hub, 55)
		"bawahan": f.hub = maxi(f.hub, 35)
	if st != "perang": f.lelah = 0

func _lebur(id: String) -> void:
	var f: Dictionary = s.f[id]
	for w: String in _milik(id): Sekte.wilayah.ganti_pemilik(w, "kita", "lebur")
	Sekte.perang.tambah(int(f.prajurit * 0.5))
	if f.kas > 0: Sekte.kas.masuk(int(f.kas * 0.3), "upeti")
	for i in clampi(Sekte.murid.tempat() - Sekte.murid.jumlah(), 0, 3):
		Sekte.murid.masukkan(Sekte.murid.buat({"tahap": int(f.tahap * 0.35), "bakat": Sekte.rng.randi_range(45, 75), "asal": F[id].nama}))
	_tutup(id, "lebur", "kita")

func _tutup(id: String, st: String, oleh: String) -> void:
	var f: Dictionary = s.f[id]
	f.status = st; f.oleh = oleh; f.sejak = Sekte.hari
	f.kas = 0; f.prajurit = 0; f.murid = 0; f.lelah = 0; f.kelana = false
	s.perang = s.perang.filter(func(p: Dictionary) -> bool: return p.a != id and p.b != id)

## Sekte runtuh: daerah yang tersisa jadi tanah tak bertuan. Dipanggil saat markas direbut.
func runtuhkan(id: String, oleh: String) -> void:
	if not _hidup(id): return
	for w: String in _milik(id): Sekte.wilayah.ganti_pemilik(w, "", "runtuh")
	_tutup(id, "runtuh", oleh)
	Sekte.kabar("%s runtuh. Papan namanya diturunkan malam itu juga." % F[id].nama, "perang", true)

# ---------- Hari demi hari ----------
func harian(hari: int) -> void:
	if s.mulai == 0: s.mulai = hari
	var peta := {}
	for w: String in Wil.W:
		var p: String = Sekte.wilayah.pemilik(w)
		if not peta.has(p): peta[p] = []
		peta[p].append(w)
	var i := 0
	for id: String in F:
		i += 1
		if not _hidup(id): continue
		var tanah: Array = peta.get(id, [])
		if tanah.is_empty() and not s.f[id].kelana:      # semua daerahnya lepas, lewat perang atau cerita
			runtuhkan(id, Sekte.wilayah.pemilik(Wil.markas(id)))
			continue
		if not tanah.is_empty(): s.f[id].kelana = false
		_ekonomi(id, tanah)
		_janji(id, hari)
		if (hari + i) % 3 == 0: _giliran(id, tanah, peta)
	_perang_ai(hari)

func _ekonomi(id: String, tanah: Array) -> void:
	var f: Dictionary = s.f[id]
	var hasil: int = 100 if tanah.is_empty() else 0      # yang mengembara hidup dari upah mengawal
	for w: String in tanah: hasil += Sekte.wilayah.hasil_batu(w) - Sekte.wilayah.ongkos(w)
	f.hasil = hasil
	f.kas = maxi(0, f.kas + hasil - f.kas / 100)      # 1% kas habis untuk istana, pesta, dan perawatan
	var upah: int = f.prajurit * Perang.UPAH + f.murid * (2 + f.tahap / 10)
	if f.kas >= upah: f.kas -= upah
	else:
		f.kas = 0
		f.prajurit -= ceili(f.prajurit * 0.1)
		f.murid -= f.murid / 20      # tanpa ini sekte yang tinggal sedaerah bangkrut selamanya: upah muridnya melebihi seluruh pendapatannya
	var maks := _maks_prajurit(id, tanah.size())
	var n := clampi(mini(maks - f.prajurit, f.kas / 2 / Perang.HARGA), 0, 1 + maks / 40)
	f.prajurit += n
	f.kas -= n * Perang.HARGA
	if f.prajurit > maks: f.prajurit -= ceili((f.prajurit - maks) * 0.05)
	if f.murid < int(F[id].murid * (1.0 + minf(1.0, _umur() / 200.0))) and f.kas > 1500 and Sekte.rng.randf() < 0.25:
		f.murid += 1
		f.kas -= 500
	var tuju := mini(Ranah.PUNCAK, F[id].tahap + mini(6, _umur() / 40) + int(maxi(0, GS.stage - F[id].tahap) * (0.35 if F[id].besar == "kecil" else 0.6)))
	if f.tahap < tuju and Sekte.rng.randf() < 0.15: f.tahap += 1

## Perjanjian dengan pemain yang berjalan sendiri: hasil dagang, upeti, gencatan habis, sekutu yang kecewa.
func _janji(id: String, hari: int) -> void:
	var f: Dictionary = s.f[id]
	var u: int = UKURAN[F[id].besar]
	match f.status:
		"dagang", "sekutu":
			Sekte.kas.masuk(maxi(10 * u, f.hasil / 40), "dagang")
			if hari % 3 == 0 and f.hub < (30 if f.status == "dagang" else 70): f.hub += 1
			elif hari % 5 == 0 and f.hub > 70: f.hub -= 1
			if f.status == "sekutu" and f.hub < 20 or f.hub < -10:
				_ubah_status(id, "netral")
				Sekte.kabar("%s membatalkan perjanjian dengan kita." % F[id].nama, "buruk", true)
		"bawahan":
			var upeti := mini(f.kas, maxi(20 * u, f.hasil / 12))
			f.kas -= upeti
			if upeti > 0: Sekte.kas.masuk(upeti, "upeti")
			if f.hub < 0 and hari % 3 == 0 and Sekte.rng.randf() < 0.1 and daya(id) > daya_kita():
				_ubah_status(id, "netral")
				Sekte.kabar("%s berhenti mengirim upeti. Mereka merasa sudah lebih kuat dari kita." % F[id].nama, "buruk", true)
		"gencatan":
			if hari >= f.sampai:
				_ubah_status(id, "netral")
				Sekte.kabar("Gencatan senjata dengan %s sudah habis. Untuk sekarang kalian netral." % F[id].nama, "perang")
		"perang":
			if hari - f.sejak > 40 and f.lelah == 0: f.lelah = 1      # perang yang menggantung lama-lama membosankan
			var dikejar: bool = Sekte.perang.s.p.any(func(p: Dictionary) -> bool: return p.menyerang and p.faksi == id)      # pasukan kita sudah di jalan: gencatan sekarang membuang bekalnya
			if (f.lelah >= 4 or f.prajurit < F[id].prajurit / 5) and hari - f.sejak >= 3 and not dikejar:
				_ubah_status(id, "gencatan")
				Sekte.kabar("%s kehabisan tenaga dan menarik pasukannya. Gencatan senjata 10 hari." % F[id].nama, "baik", true)
		"netral":
			if hari % 5 == 0 and f.hub > 30: f.hub -= 1

func _dekat(tanah: Array, lain: Array, jauh := 2) -> bool:
	for a: String in tanah: for b: String in lain: if Wil.jarak(a, b) <= jauh: return true
	return false

func _giliran(id: String, tanah: Array, peta: Dictionary) -> void:
	var w: Dictionary = WATAK[F[id].watak]
	var f: Dictionary = s.f[id]
	var lain: Array = daftar().filter(func(x: String) -> bool: return x != id)
	if lain.is_empty(): return
	# Hubungan antar AI: kembali pelan ke watak lama, digeser sifat, dan yang terlalu besar dicurigai semua orang.
	var x: String = lain[Sekte.rng.randi() % lain.size()]
	var geser: int = w.geser + signi(_dasar(id, x) - antar(id, x)) * 2
	if peta.get(x, []).size() > 12: geser -= 3
	if _dekat(tanah, peta.get(x, [])): geser -= 1
	_ubah_antar(id, x, geser)
	if w.geser > 0 and f.kas > 3000 and antar(id, x) > -30:      # pedagang dan biara mengirim hadiah
		f.kas -= 400
		s.f[x].kas += 400
		_ubah_antar(id, x, 4)
	elif F[id].watak == "licik" and Sekte.rng.randf() < 0.2:      # mencuri dan mengadu domba
		var curi: int = mini(300, s.f[x].kas / 10)
		s.f[x].kas -= curi
		f.kas += curi
		var y: String = lain[Sekte.rng.randi() % lain.size()]
		if y != x: _ubah_antar(x, y, -5)
	if tanah.is_empty(): return
	if Sekte.rng.randf() < w.luas and tanah.size() < batas(id): _meluas(id, tanah)
	if w.perang > 0.0 and Sekte.rng.randf() < w.perang * 2.0: _cari_perang(id, tanah, peta, lain)
	_ke_kita(id, tanah, peta.get("kita", [Wil.RUMAH]))

func _meluas(id: String, tanah: Array) -> void:
	var calon := []
	for w: String in tanah:
		for t: String in Wil.tetangga(w):
			if Sekte.wilayah.pemilik(t) != "" or t in calon or t == Wil.RUMAH or t in LUAS_KOTA: continue
			if Wil.provinsi(t) == "awan" and GS.stage < 36: continue      # halaman depan pemain dibiarkan sampai ia sempat berdiri
			calon.append(t)
	if calon.is_empty(): return
	_tempur_ai(id, calon[Sekte.rng.randi() % calon.size()])

func _perang_dengan(id: String) -> int: return s.perang.filter(func(p: Dictionary) -> bool: return p.a == id or p.b == id).size()

func _cari_perang(id: String, tanah: Array, peta: Dictionary, lain: Array) -> void:
	if _perang_dengan(id) > 0 or s.f[id].prajurit < _maks_prajurit(id, tanah.size()) / 2: return
	for x: String in lain:
		if antar(id, x) > -35 or _perang_dengan(x) > 1 or not _dekat(tanah, peta.get(x, [])): continue
		if daya(id) < daya(x) * WATAK[F[id].watak].berani: continue
		s.perang.append({"a": id, "b": x, "mulai": Sekte.hari, "lanjut": Sekte.hari + 3})
		Sekte.kabar("%s menyatakan perang pada %s." % [F[id].nama, F[x].nama], "dunia")
		return

func _perang_ai(hari: int) -> void:
	for p: Dictionary in s.perang.duplicate():
		if hari < p.lanjut or not s.perang.has(p): continue
		p.lanjut = hari + Sekte.rng.randi_range(4, 7)
		var a: String = p.a
		var b: String = p.b
		var habis := func(id: String) -> bool: return s.f[id].prajurit < F[id].prajurit / 3
		if hari - p.mulai > 30 or habis.call(a) or habis.call(b):
			s.perang.erase(p)
			s.antar[_kunci(a, b)] = -10
			Sekte.kabar("%s dan %s berhenti berperang. Sama-sama kehabisan orang." % [F[a].nama, F[b].nama], "dunia")
			continue
		if Sekte.rng.randf() < daya(b) / (daya(a) + daya(b)): var t := a; a = b; b = t
		var milik_b := _milik(b)
		var sasaran := []
		for w: String in milik_b:
			if w == Wil.markas(b) and (milik_b.size() > 1 or b in TOKOH or _umur() < HARI_AMAN or daftar().size() <= BERDIRI_MIN): continue
			if _dekat(_milik(a), [w]): sasaran.append(w)
		if not sasaran.is_empty(): _tempur_ai(a, sasaran[Sekte.rng.randi() % sasaran.size()])

## Pertempuran AI merebut daerah w: rumus peluang dan korban sama dengan perang pemain.
func _tempur_ai(id: String, w: String) -> void:
	var f: Dictionary = s.f[id]
	var lawan: String = Sekte.wilayah.pemilik(w)
	var bela := jaga(w)
	var n := int(f.prajurit * 0.45)
	var ongkos := n * Perang.BEKAL
	var p := Perang.peluang(daya(id) * 0.45, Sekte.wilayah.daya_tahan(w))
	if f.kas < ongkos or p < 0.4: return
	f.kas -= ongkos
	var menang: bool = Sekte.rng.randf() < p
	rugi(id, Perang.korban(n, menang, p), 0 if menang else 1)
	rugi(lawan, Perang.korban(bela.prajurit, not menang, 1.0 - p), 1 if menang else 0)
	if not menang: return
	if lawan != "" and _milik(id).size() >= batas(id):      # sudah kewalahan mengurus tanah sendiri: menjarah saja
		var jarah: int = mini(s.f[lawan].kas / 5, ongkos * 2)
		s.f[lawan].kas -= jarah
		f.kas += jarah
		return
	var pusat: bool = lawan != "" and Wil.markas(lawan) == w
	Sekte.wilayah.ganti_pemilik(w, id, "perang")
	if pusat: runtuhkan(lawan, id)

## Ancaman pada pemain bertahap: sekte kecil dulu, yang besar sesudah pemain dikenal, kekaisaran dan iblis paling akhir.
func boleh_musuhi(id: String, luas_kita: int) -> bool:
	if not Sekte.perang.matang(): return false
	match F[id].besar:
		"kecil": return GS.stage >= 30 or luas_kita >= 3
		"besar": return GS.stage >= 42 or luas_kita >= 6
	return GS.stage >= 57 or luas_kita >= 12

func _ke_kita(id: String, tanah: Array, kita: Array) -> void:
	if not Sekte.berdiri: return
	var f: Dictionary = s.f[id]
	var w: Dictionary = WATAK[F[id].watak]
	var dekat := _dekat(tanah, kita)
	if f.status in ["netral", "dagang"] and f.hub > -40 and not _lawan_kawan(id).is_empty(): f.hub -= 1
	if f.status == "netral":
		if w.geser > 0 and f.hub < 25: f.hub += 1
		elif w.geser < 0 and dekat and f.hub > -60 and Sekte.rng.randf() < 0.6: f.hub -= 2
		if f.hub <= -40 and dekat and w.perang > 0.0 and boleh_musuhi(id, kita.size()) and _perang_dengan(id) == 0 \
				and Sekte.hari - f.sejak >= 10 and _musuh_kita() < 1 + kita.size() / 5 and Sekte.rng.randf() < w.perang * 3.0 and daya(id) > daya_kita() * 0.5:      # daya_kita() terakhir: menjumlahkan ratusan murid itu mahal
			_ubah_status(id, "perang")
			Sekte.kabar("%s menyatakan perang pada kita!" % F[id].nama, "perang", true)
			Sekte.bangunkan("%s menyatakan perang" % F[id].nama)
	elif f.status == "perang" and Sekte.hari - f.sejak >= 2 and Sekte.rng.randf() < 0.35 + w.perang:
		Sekte.perang.serbu(id, tanah, kita)

func _musuh_kita() -> int: return daftar().filter(func(id: String) -> bool: return s.f[id].status == "perang").size()

# ---------- Syarat, efek, pemeriksaan ----------
func hitung(apa: String) -> int:
	match apa:
		"sekutu": return s.f.values().filter(func(f: Dictionary) -> bool: return f.status in ["sekutu", "bawahan", "lebur"]).size()
		"bersatu": return bersatu()
		"perang_aktif": return _musuh_kita()
	if apa.begins_with("faksi_hidup:"): return int(_hidup(apa.get_slice(":", 1)))
	return maxi(0, hubungan(apa.get_slice(":", 1))) if apa.begins_with("hubungan:") else -1

func terap(k: String, v: Variant) -> bool:
	if not k in ["hubungan", "status"]: return false
	for id: String in v:
		if not s.f.has(id): push_warning("faksi tidak dikenal di efek cerita: " + id)
		elif k == "hubungan": ubah_hubungan(id, int(v[id]))
		elif v[id] in STATUS: _paksa(id, v[id])
		else: push_warning("status faksi tidak dikenal: " + str(v[id]))
	return true

## Cerita boleh menetapkan status apa pun, juga menghidupkan lagi yang sudah runtuh.
func _paksa(id: String, st: String) -> void:
	if st == status(id): return
	if st == "runtuh": runtuhkan(id, "kita")
	elif st == "lebur": _lebur(id)
	else:
		if not _hidup(id):
			var hub: int = s.f[id].hub
			s.f[id] = _awal(id)
			s.f[id].hub = hub
			if Sekte.wilayah.pemilik(Wil.markas(id)) == "": Sekte.wilayah.ganti_pemilik(Wil.markas(id), id, "cerita")
			else: s.f[id].kelana = true      # markasnya sudah milik orang: hidup mengembara sampai punya tanah lagi
		_ubah_status(id, st)

func periksa() -> Array[String]:
	var out: Array[String] = []
	for id: String in s.f:
		var f: Dictionary = s.f[id]
		for k: String in ["kas", "murid", "prajurit", "tahap"]:
			if not f[k] is int or f[k] < 0: out.append("%s.%s = %s" % [id, k, f[k]])
		if not f.status in STATUS: out.append("%s status %s" % [id, f.status])
		if absi(f.hub) > 100: out.append("%s hubungan %d" % [id, f.hub])
		if f.tahap > Ranah.PUNCAK: out.append("%s tahap %d" % [id, f.tahap])
	for p: Dictionary in s.perang:
		if not _hidup(p.a) or not _hidup(p.b): out.append("perang hantu %s lawan %s" % [p.a, p.b])
	return out
