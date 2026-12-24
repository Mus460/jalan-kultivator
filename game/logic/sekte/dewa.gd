extends "res://logic/sekte/modul.gd"
## Jalan dewa: terbuka di Demigod dengan Temple of the Living God. Pengikut mengejar sasaran menurut nama baik dan daerah; iman datang dari mereka dan habis untuk mukjizat.
## s: iman | masuk, keluar seumur hidup | pengikut | jumlah mukjizat | siap {mukjizat: hari boleh lagi}
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const RANAH := 22
const ANUGERAH_MAKS := 0.10
## Kolom: nama, keterangan, harga iman, jeda hari, sasaran ("" sekte sendiri | "kita" daerah kita | "asing" daerah sekte lain).
const MUKJIZAT := {
	"hujan": ["Blessed Rain", "Hujan turun tepat waktu di satu daerahmu. Berasnya masuk gudang dan warga di semua daerahmu sedikit lebih tenang.", 80, 3, "kita"],
	"panen": ["Vein Blossom", "Nadi bumi di satu daerahmu mekar semalam. Sekte mendapat 3 bahan khas provinsi itu.", 220, 12, "kita"],
	"tenang": ["Evening Bell", "Bunyi lonceng yang tidak dipukul siapa pun. Keresahan di semua daerahmu turun jauh.", 140, 6, ""],
	"sembuh": ["Healing Dawn", "Cahaya pagi menyembuhkan semua murid yang terluka.", 160, 6, ""],
	"mimpi": ["Dream Lesson", "Kamu mendatangi mimpi tiap murid dan bertanya apa mereka sudah makan. Kesetiaan mereka naik.", 120, 6, ""],
	"penjaga": ["Cloud Guards", "Empat puluh orang yang pernah kamu tolong datang membawa tombak dan minta ditempatkan.", 260, 12, ""],
	"tanda": ["Sign in the Sky", "Awan di atas satu daerah sekte lain membentuk bangku kosong. Hubungan dengan pemiliknya membaik.", 180, 6, "asing"],
	"takdir": ["Fated Meeting", "Seorang calon murid berbakat besar bermimpi tentang gerbangmu, lalu datang.", 420, 24, ""],
}
## Gelar tertinggi harus tercapai: 32 daerah penuh kemajuan + kuil tingkat 9 kira-kira 15 ribu pengikut, sisanya nama baik.
const GELAR := [[0, "Dewa Kampung"], [500, "Penjaga Sembilan Nadi"], [2000, "Living God of Cloudrest"], [6000, "Dewa yang Menjawab"], [10000, "Sovereign of Nine Provinces"], [16000, "Langit yang Duduk Bersama Orang"]]
const DOA := [
	"Seorang nelayan berdoa minta ikan. Ikannya juga berdoa. Kamu bingung harus mendengar yang mana.",
	"Seorang nenek berdoa supaya cucunya mau pulang makan malam. Kamu mengirim angin untuk mengingatkannya.",
	"Seorang anak berdoa supaya ujian besok batal. Kamu pura-pura tidak dengar.",
	"Dua petani di desa yang sama berdoa. Yang satu minta hujan, yang satu minta cerah karena sedang menjemur padi.",
	"Seseorang menaruh sepiring kue di kuil, tanpa minta apa-apa. Dia cuma bilang terima kasih, lalu pulang.",
	"Seorang pedagang berdoa minta untung, lalu menawar jumlah dupanya.",
	"Seorang prajurit berdoa supaya tidak perlu berperang lagi. Doa itu kamu simpan lama.",
	"Ada yang berdoa supaya hidung patungmu dibetulkan. Ternyata itu pematungnya."]

func baru() -> void: s = {"iman": 0, "masuk": 0, "keluar": 0, "pengikut": 0, "jumlah": 0, "siap": {}}

func terbuka() -> bool: return Ranah.ranah(GS.stage) >= RANAH and Sekte.bangunan.lv("kuil_dewa") > 0
func iman() -> int: return s.iman
func iman_maks() -> int: return 1000 + 1000 * Sekte.bangunan.lv("kuil_dewa")
func pengikut() -> int: return s.pengikut
func gelar_dewa() -> String:
	if not terbuka(): return ""
	var out: String = GELAR[0][1]
	for g: Array in GELAR: if s.pengikut >= g[0]: out = g[1]
	return out

## Jumlah pengikut yang akan dicapai bila keadaan tetap begini.
func sasaran_pengikut() -> int:
	if not terbuka(): return 0
	var n: int = 50 * Sekte.bangunan.lv("kuil_dewa") + 2 * Sekte.samar.nama_baik()
	for w: String in Sekte.wilayah.milik("kita"): n += 60 + 40 * int(Sekte.wilayah.info(w).kemajuan)
	return n
func iman_harian() -> int: return int(Sekte.bangunan.efek("iman")) + s.pengikut / 40 if terbuka() else 0

func _tambah(n: int) -> void:
	n = clampi(n, -s.iman, maxi(0, iman_maks() - s.iman))
	s.iman += n
	s["masuk" if n > 0 else "keluar"] += absi(n)

# ---------- Mukjizat ----------
func mukjizat() -> Array:
	return MUKJIZAT.keys().map(func(id: String) -> Dictionary:
		var m: Array = MUKJIZAT[id]
		var c := _boleh(id)
		return {"id": id, "nama": m[0], "teks": m[1], "harga": m[2], "jeda": m[3], "sasaran": m[4], "sisa": maxi(0, s.siap.get(id, 0) - Sekte.hari), "ok": c.ok, "why": c.why})

func _boleh(id: String) -> Dictionary:
	if not MUKJIZAT.has(id): return _tidak("Mukjizat itu tidak ada")
	if not terbuka(): return _tidak("Butuh ranah Demigod dan Temple of the Living God")
	var sisa: int = s.siap.get(id, 0) - Sekte.hari
	if sisa > 0: return _tidak("Tunggu %d hari lagi" % sisa)
	if s.iman < MUKJIZAT[id][2]: return _tidak("Iman kurang %d" % (MUKJIZAT[id][2] - s.iman))
	if id == "sembuh" and _terluka().is_empty(): return _tidak("Tidak ada murid yang terluka")
	if id == "tenang" and not Sekte.wilayah.milik("kita").any(func(w: String) -> bool: return Sekte.wilayah.info(w).resah >= 1.0): return _tidak("Semua daerahmu sudah tenang")
	if id == "mimpi" and not Sekte.murid.semua().any(func(m: Dictionary) -> bool: return m.setia < 100.0): return _tidak("Semua muridmu sudah setia sepenuhnya" if Sekte.murid.jumlah() > 0 else "Belum ada murid")
	return {"ok": true, "why": ""}

func boleh(id: String, wilayah := "") -> Dictionary:
	var c := _boleh(id)
	if not c.ok or MUKJIZAT[id][4] == "": return c
	if not Wil.ada(wilayah): return _tidak("Pilih daerahnya dulu")
	var p: String = Sekte.wilayah.pemilik(wilayah)
	if MUKJIZAT[id][4] == "kita" and p != "kita": return _tidak("Hanya untuk daerahmu sendiri")
	if MUKJIZAT[id][4] == "asing" and p in ["", "kita"]: return _tidak("Pilih daerah milik sekte lain")
	if id == "tanda" and Sekte.faksi.hubungan(p) >= 100: return _tidak("Hubungan dengan pemiliknya sudah sebaik mungkin")
	if id in ["hujan", "panen"] and Sekte.kas.ruang() <= 0: return _tidak("Gudang penuh")
	return c

func lakukan(id: String, wilayah := "") -> Dictionary:
	var c := boleh(id, wilayah)
	if not c.ok: return c
	var m: Array = MUKJIZAT[id]
	_tambah(-m[2])
	s.siap[id] = Sekte.hari + m[3]
	s.jumlah += 1
	Sekte.kocok("mukjizat:" + id)
	match id:
		"hujan":
			Sekte.kas.simpan_barang("beras", 60 + 20 * Wil.tingkat(wilayah))
			Sekte.wilayah.terap("resah", -8)
		"panen": Sekte.kas.simpan_barang(Wil.PROVINSI[Wil.provinsi(wilayah)].khas, 3)
		"tenang": Sekte.wilayah.terap("resah", -25)
		"sembuh": for x: Dictionary in _terluka():
			x.luka = 0
			x.sehat = 1.0
		"mimpi": Sekte.murid.terap("setia", 8)
		"penjaga": Sekte.perang.terap("prajurit", 40)
		"tanda": Sekte.faksi.ubah_hubungan(Sekte.wilayah.pemilik(wilayah), 8, "tanda di langit")
		"takdir": Sekte.murid.terap("calon", {"bakat": Sekte.rng.randi_range(80, 95)})
	Sekte.kabar("%s%s. Orang-orang keluar rumah dan menengadah." % [m[0], " di " + Wil.nama(wilayah) if m[4] != "" else ""], "baik", true)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}

func _terluka() -> Array: return Sekte.murid.semua().filter(func(m: Dictionary) -> bool: return m.luka > 0 or m.sehat < 1.0)

## Tambahan tempur pemain sebagai bagian (0.05 = 5%), tidak pernah lebih dari ANUGERAH_MAKS.
func anugerah() -> Dictionary:
	var f := 0.0
	if terbuka(): f = minf(ANUGERAH_MAKS, 0.01 * Sekte.bangunan.lv("kuil_dewa") + 0.00001 * s.pengikut)
	return {"serang": f, "darah": f, "qi": f}

# ---------- Hari berganti ----------
func harian(_hari: int) -> void:
	var beda: int = sasaran_pengikut() - s.pengikut
	if beda != 0: s.pengikut += signi(beda) * ceili(absi(beda) * 0.1)
	if not terbuka(): return
	_tambah(iman_harian())
	if Sekte.rng.randf() < 0.2: Sekte.kabar(DOA[Sekte.rng.randi() % DOA.size()], "dunia")

func terap(kunci: String, nilai: Variant) -> bool:
	if kunci != "iman": return false
	_tambah(int(nilai))
	return true

func hitung(apa: String) -> int:
	match apa:
		"iman": return s.iman
		"mukjizat": return s.jumlah
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	if s.iman < 0 or s.pengikut < 0: out.append("iman atau pengikut negatif")
	if s.masuk - s.keluar != s.iman: out.append("iman bocor: %d - %d != %d" % [s.masuk, s.keluar, s.iman])
	return out

func _tidak(why: String) -> Dictionary: return {"ok": false, "why": why}
