extends "res://logic/sekte/urus/bidang.gd"
## Diplomat: tiap sekte lain punya satu sikap, dan sikap itu menentukan langkah berikutnya (hadiah, dagang, sekutu, bawahan, lebur, perang).
## Peluang, biaya, dan syaratnya selalu dari tawaran faksi.gd. Aksi: {"j": jenis, "f": id sekte}.
const Data := preload("res://logic/sekte/data/wilayah.gd")
const NAMA := "Diplomat"
const IKON := "b_s_tamu"
const KET := "Mengirim utusan dan hadiah, mencari kawan, dan menjaga supaya musuhmu tidak bertambah."
const KHUSUS := {"n": "Sikap", "b": "otomatis", "p": [["otomatis", "Otomatis"], ["rangkul", "Rangkul sampai jadi sekutu"], ["dagang", "Dagang saja"], ["jauhi", "Jauhi, asal damai"], ["tundukkan", "Tundukkan lalu lebur"], ["musuhi", "Musuhi"]]}
const SETEL := [
	{"id": "gaya", "n": "Sikap otomatis", "t": "Yang dicari dari sekte yang sikapnya otomatis. Yang tidak terpilih diajak dagang atau dijauhi.", "j": "pilih", "b": "kawan", "p": [["kawan", "Cari sekutu"], ["tunduk", "Cari bawahan"], ["lawan", "Cari lawan lemah"]]},
	{"id": "sekutu", "n": "Jumlah kawan", "t": "Berhenti mencari sekutu dan bawahan baru kalau kawanmu sudah sebanyak ini. Sekte yang sikapnya kamu pilih sendiri tetap didekati.", "j": "angka", "b": 3, "min": 0, "maks": 19, "l": 1},
	{"id": "hadiah", "n": "Hadiah paling mahal", "t": "Makin kaya sektenya, makin mahal hadiah yang pantas. Yang melebihi batas ini tidak dikirim.", "j": "pilih", "b": 3000, "p": [[0, "Tanpa hadiah"], [500, "500"], [1000, "1.000"], [3000, "3.000"], [10000, "10.000"], [30000, "30.000"], [1000000, "Berapa pun"]]},
	{"id": "hemat", "n": "Hadiah menurut pemasukan", "t": "Hadiah untuk mencari kawan baru seharga paling banyak sekian hari pemasukan sekte. Hadiah pencegah perang tidak dibatasi. 0 = tidak dihitung.", "j": "angka", "b": 3, "min": 0, "maks": 30, "l": 1},
	{"id": "peluang", "n": "Peluang minimum", "t": "Utusan baru berangkat kalau peluang diterimanya sekian persen. Tidak berlaku saat minta damai dalam perang yang memburuk.", "j": "angka", "b": 60, "min": 10, "maks": 95, "l": 5},
	{"id": "damai", "n": "Minta damai", "t": "Terdesak artinya musuhmu lebih kuat, atau kamu lebih sering kalah daripada menang di perang itu.", "j": "pilih", "b": 1, "p": [[0, "Tidak pernah"], [1, "Kalau terdesak"], [2, "Secepatnya"]]},
	{"id": "perang", "n": "Perang sekaligus", "t": "Tidak menyatakan perang baru kalau perangmu sudah sebanyak ini. Nol berarti tidak pernah memulai perang.", "j": "angka", "b": 1, "min": 0, "maks": 4, "l": 1},
	{"id": "unggul", "n": "Kekuatan sebelum perang", "t": "Kekuatanmu harus sekian persen dari kekuatan calon lawan ditambah semua musuhmu sekarang.", "j": "angka", "b": 175, "min": 100, "maks": 400, "l": 25},
	{"id": "imbang", "n": "Jaga keseimbangan", "t": "Mendahulukan musuh dari sekte terkuat di benua sebagai kawan, dan tidak merangkul yang terkuat itu.", "j": "ya", "b": true},
]
const STATUS := {"netral": "Netral", "perang": "Perang", "gencatan": "Gencatan senjata", "dagang": "Mitra dagang", "sekutu": "Sekutu", "bawahan": "Bawahan"}
const TEKS := {"hadiah": "Mengirim hadiah ke %s", "dagang": "Mengajak %s berdagang", "gencatan": "Meminta gencatan senjata ke %s", "damai": "Meminta damai ke %s",
	"sekutu": "Mengajak %s bersekutu", "bawahan": "Meminta %s tunduk padamu", "lebur": "Mengajak %s melebur ke sektemu", "perang": "Menyatakan perang pada %s"}
const BESAR := ["sekutu", "bawahan", "lebur", "perang"]
const HUB := {"dagang": 10, "sekutu": 50, "bawahan": 30, "lebur": 70}      # hubungan minimal di faksi.gd; di sini supaya tidak bertanya (mahal) sebelum waktunya
const HUB_CUKUP := 95        # di atas ini hadiah hampir tidak terasa
const RAWAN := -15           # mereka mulai berani menyatakan perang di -40
## Dipakai cerita sampai misi ini selesai: tidak diperangi, ditundukkan, atau dilebur oleh pengurus.
const CERITA_LARANG := ["perang", "bawahan", "lebur"]
const CERITA := {"willow": "tetangga_baru", "zhao": "emas_dan_beras", "ledger": "emas_dan_beras", "nether": "gelap_terang", "crow": "matahari_terbenam"}

func _dijaga(f: String) -> bool: return CERITA.has(f) and not GS.syarat("sesudah:" + CERITA[f])
## Perang yang dinyatakan cerita juga hanya diakhiri cerita.
func _beku(f: String) -> bool: return f == "crow" and _dijaga(f) and GS.syarat("sesudah:tiga_panji")
func _nama(f: String) -> String: return Sekte.faksi.F[f].nama
## Yang paling mendesak datang lebih dulu, sisanya tidak ditulis.
func _macet(teks: String, isi := []) -> void: if not P().s.macet.has(id): P().macet(id, teks % isi)
func _musuh() -> Array: return Sekte.faksi.daftar().filter(func(f: String) -> bool: return Sekte.faksi.status(f) == "perang")
func _lawan(f: String, di: Array) -> String:
	for x: String in di: if x != f and Sekte.faksi.antar(f, x) <= -40: return x
	return ""

# ---------- memilih sikap ----------
## {sekte: [sikap, sekte yang membuatnya bentrok atau ""]}, yang didahulukan di depan.
func _sikap() -> Dictionary:
	var A: RefCounted = Sekte.faksi
	var U: RefCounted = P()
	var sf: Dictionary = A.s.f
	var gaya: String = U.nilai(id, "gaya")
	var hidup: Array = A.daftar()
	var kawan := hidup.filter(func(f: String) -> bool: return sf[f].status in ["sekutu", "bawahan"])
	var dekat := kawan.duplicate()      # kawan sekarang dan calon kawan: tidak boleh saling bermusuhan
	var out := {}
	var sisa := []
	for f: String in hidup:
		var k: String = U.khusus(id, f)
		if k == "otomatis":
			if f in kawan: out[f] = ["tundukkan" if gaya == "tunduk" and sf[f].status == "bawahan" else "rangkul", ""]
			else: sisa.append(f)
			continue
		var b := _lawan(f, dekat) if k in ["rangkul", "tundukkan"] and not f in kawan else ""
		out[f] = ["jauhi" if b != "" else k, b]
		if k in ["rangkul", "tundukkan"] and b == "" and not f in kawan: dekat.append(f)
	var tempat: int = atur("sekutu") - dekat.size()
	if tempat <= 0 and gaya != "lawan":      # hampir tiap hari begini: tidak ada yang perlu dinilai
		for f: String in sisa:
			var b := "" if sf[f].status == "dagang" else _lawan(f, dekat)      # yang sudah berdagang tidak ditinggal
			out[f] = ["jauhi" if b != "" or A.F[f].watak == "perang" else "dagang", b]
		return out
	var musuh := _musuh()
	var kuat := ""
	if atur("imbang"):
		var paling := 0.0
		for f: String in hidup:
			var d: float = A.daya(f)
			if d > paling: paling = d; kuat = f
	var calon := []
	for f: String in sisa:
		if f in musuh or A.F[f].watak == "perang": out[f] = ["jauhi", ""]
		else: calon.append([_cocok(f, kawan, musuh, kuat), f])
	calon.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var kita: float = A.daya_kita() if gaya == "tunduk" else 0.0
	var incar := _incaran(calon, dekat) if gaya == "lawan" else ""
	for c: Array in calon:
		var f: String = c[1]
		var b := _lawan(f, dekat)
		if f == incar: out[f] = ["musuhi", ""]
		elif b != "": out[f] = ["jauhi", b]
		elif tempat > 0 and (gaya == "kawan" and f != kuat or gaya == "tunduk" and not _dijaga(f) and A.daya(f) * 1.5 <= kita):
			out[f] = ["rangkul" if gaya == "kawan" else "tundukkan", ""]
			dekat.append(f)
			tempat -= 1
		else: out[f] = ["dagang", ""]
	return out

## Makin besar makin pantas didekati: wataknya ramah, dekat, terjangkau, berteman dengan kawan kita, bermusuhan dengan musuh kita.
static var _jauh := {}
func _cocok(f: String, kawan: Array, musuh: Array, kuat: String) -> float:
	var A: RefCounted = Sekte.faksi
	if not _jauh.has(f): _jauh[f] = Data.jarak(Data.markas(f), Data.RUMAH)
	var n: float = A.WATAK[A.F[f].watak].ramah * 100.0 + A.hubungan(f) * 0.5 - _jauh[f] * 5.0 - A.UKURAN[A.F[f].besar] * 3.0
	for x: String in kawan: if A.antar(f, x) >= 40: n += 15.0
	for x: String in musuh: if A.antar(f, x) <= -40: n += 25.0
	return n + (30.0 if kuat != "" and f != kuat and A.antar(f, kuat) <= -40 else 0.0)

## Lawan paling lemah yang berbatasan, netral, tidak akrab, bukan sekte cinta damai, dan tidak punya hubungan baik dengan kawan kita.
func _incaran(calon: Array, dekat: Array) -> String:
	var A: RefCounted = Sekte.faksi
	var out := ""
	for c: Array in calon:
		var f: String = c[1]
		if A.status(f) != "netral" or A.F[f].watak == "damai" or A.hubungan(f) >= 30 or _dijaga(f) or not _batas(f) or dekat.any(func(x: String) -> bool: return A.antar(f, x) >= 40): continue
		if out == "" or A.daya(f) < A.daya(out): out = f
	return out
func _batas(f: String) -> bool: return Sekte.wilayah.milik(f).any(func(w: String) -> bool: return Sekte.wilayah.bertetangga_kita(w))

func sasaran() -> Array:
	var s := _sikap()
	return Sekte.faksi.daftar().map(func(f: String) -> Dictionary:
		var ket := "%s, hubungan %d" % [STATUS[Sekte.faksi.status(f)], Sekte.faksi.hubungan(f)]
		if s[f][1] != "": ket += ". Bermusuhan dengan %s" % _nama(s[f][1])
		elif P().khusus(id, f) == "otomatis": ket += ". Sekarang: %s" % KHUSUS.p.filter(func(p: Array) -> bool: return p[0] == s[f][0])[0][1].to_lower()
		return {"id": f, "nama": _nama(f), "ket": ket + (". Urusan cerita, tidak diganggu" if _beku(f) else "")})

# ---------- sehari ----------
var _dana := 0
func kerja() -> void:
	_dana = P().dana(id)
	var s := _sikap()
	var antre := []
	var A: RefCounted = Sekte.faksi
	for f: String in s:
		if s[f][1] != "" and P().khusus(id, f) != "otomatis": _macet("%s bermusuhan dengan %s. Kamu cuma bisa merangkul salah satu.", [_nama(f), _nama(s[f][1])])
		var x := _langkah(s[f][0], A.s.f[f].status, A.s.f[f].hub, A.WATAK[A.F[f].watak].perang > 0.0)
		if x[1] and not _beku(f): antre.append([x[0] * 100 + antre.size(), f, x[1], s[f][0]])
	antre.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for x: Array in antre:
		if P().sisa(id) <= 0: return
		if x[2][0] == "damai": _akhiri(x[1], x[3])
		else: _coba(x[1], x[2], x[0] >= 200)

## [mendesaknya (0 paling dulu), jenis yang dicoba berurutan]
func _langkah(sikap: String, st: String, hub: int, galak: bool) -> Array:
	if st == "perang": return [0, ["damai"]]
	if sikap == "musuhi": return [4, ["perang"]]
	if hub < RAWAN: return [1, ["hadiah"] if galak or sikap != "jauhi" else []]
	if sikap == "jauhi": return [9, []]
	if st == "gencatan": return [2, ["hadiah"] if hub < HUB.dagang else []]
	if sikap == "tundukkan": return [2, _tuju("lebur" if st in ["bawahan", "sekutu"] else "bawahan", hub)]
	if st in ["sekutu", "bawahan"]: return [1, ["hadiah"] if hub < 45 else []]      # sekutu pergi di bawah 20
	if sikap == "rangkul" and (st == "dagang" or hub >= HUB.sekutu): return [2, _tuju("sekutu", hub)]
	return [3, _tuju("dagang", hub) if st == "netral" else ["hadiah"] if hub < 5 else []]
func _tuju(j: String, hub: int) -> Array: return ["hadiah"] if hub < HUB[j] else [j, "hadiah"]

func _tawar(f: String, j: String) -> Dictionary: return Sekte.faksi._tawar(f, j)
func _jeda(f: String, j: String) -> bool: return Sekte.faksi.s.f[f].jeda.get(j, 0) > Sekte.hari
## Sisa jatah hari ini disimpan untuk langkah yang paling mendesak, jadi langkah di belakangnya menunggu.
func _nabung(n: int) -> void:
	if _dana > 0: P().tabung(id, n)
	_dana = 0
func _kirim(f: String, j: String, t: Dictionary) -> void:
	P().laksana(id, {"j": j, "f": f}, TEKS[j] % _nama(f) + ("" if j in ["hadiah", "perang"] else ", peluang %d%%" % roundi(t.peluang * 100)), t.biaya, j in BESAR)
	_dana = P().dana(id)

## Mengerjakan jenis pertama yang mungkin. Hadiah hanya jadi cadangan kalau memang kepercayaan yang kurang, bukan uang.
func _coba(f: String, jenis: Array, santai := false) -> void:
	var kurang := 0
	if jenis.size() > 1 and Sekte.faksi.s.f[f].jeda.get("hadiah", 0) - Sekte.hari in [1, 2]: return      # sudah ditanya sesudah hadiah terakhir, belum ada yang berubah
	for j: String in jenis:
		if _jeda(f, j): return
		if j in CERITA_LARANG and _dijaga(f): return _macet("%s masih punya urusan denganmu dalam cerita. Tunggu bab itu selesai.", [_nama(f)])
		var biaya: int = Sekte.faksi._harga(f, j)
		if j == "hadiah":
			if kurang > 0 and Sekte.faksi.hubungan(f) >= HUB_CUKUP: return _macet("%s baru %d%% mungkin setuju. Perkuat sektemu, naikkan Envoy Pavilion, atau turunkan peluang minimum.", [_nama(f), kurang])
			if biaya > atur("hadiah"): return _macet("Hadiah yang pantas untuk %s %d spirit stone, di atas batasmu. Naikkan batas hadiah.", [_nama(f), biaya])
			if santai and atur("hemat") > 0 and biaya > P().pemasukan() * int(atur("hemat")): return _macet("Hadiah untuk %s %d spirit stone, terlalu mahal untuk pemasukan sekte sekarang. Tambah pemasukan atau longgarkan Hadiah menurut pemasukan.", [_nama(f), biaya])
		if biaya > _dana:
			_nabung(biaya)
			return _macet("%s butuh %d spirit stone, jatah hari ini belum cukup. Isi kas atau besarkan bagian anggarannya.", [TEKS[j] % _nama(f), biaya])
		if j == "hadiah": return _kirim(f, j, {"biaya": biaya})
		if j == "perang":
			var c := _boleh_perang(f)
			if c != "": return _macet("Belum memerangi %s. %s.", [_nama(f), c])
			return _kirim(f, j, {"biaya": 0})
		var t := _tawar(f, j)
		if not t.ok: return _macet("%s belum bisa. %s.", [TEKS[j] % _nama(f), t.why])
		if t.peluang * 100.0 >= atur("peluang"): return _kirim(f, j, t)
		kurang = roundi(t.peluang * 100)

func _akhiri(f: String, sikap: String) -> void:
	var A: RefCounted = Sekte.faksi
	if Sekte.perang.s.p.any(func(p: Dictionary) -> bool: return p.menyerang and p.faksi == f): return      # pasukan kita sudah di jalan
	var skor := 0
	for u: Dictionary in Sekte.perang.s.usai: if u.faksi == f and u.hari >= A.s.f[f].sejak: skor += 1 if u.menang else -1
	var desak: bool = skor < 0 or A.daya_kita() < _musuh().reduce(func(n: float, x: String) -> float: return n + A.daya(x), 0.0)
	var ajak := []
	if atur("damai") == 2 and sikap != "musuhi" or atur("damai") > 0 and desak: ajak = ["damai", "gencatan"]
	if sikap == "tundukkan" and not desak and not _dijaga(f): ajak.push_front("bawahan")
	var pilih := {"peluang": 0.0}
	var mahal := 0
	for j: String in ajak:
		if _jeda(f, j): continue
		var t := _tawar(f, j)
		if t.biaya > _dana: mahal = t.biaya if mahal == 0 else mini(mahal, t.biaya)
		elif t.ok and t.peluang > pilih.peluang and (desak or t.peluang * 100.0 >= atur("peluang")):
			pilih = t
			if j == "bawahan": break
	if pilih.has("jenis"): _kirim(f, pilih.jenis, pilih)
	elif mahal > 0:
		_nabung(mahal)
		_macet("Damai dengan %s butuh %d spirit stone, jatah hari ini belum cukup. Isi kas atau besarkan bagian anggarannya.", [_nama(f), mahal])

## "" = boleh. Yang murah diperiksa dulu.
func _boleh_perang(f: String) -> String:
	var A: RefCounted = Sekte.faksi
	var musuh := _musuh()
	if A.status(f) != "netral": return "Kalian sedang terikat perjanjian atau sudah berperang"
	if musuh.size() >= atur("perang"): return "Batas perang sekaligusmu %d" % atur("perang")
	if not Sekte.perang.ancaman().is_empty(): return "Sekte kita sendiri sedang diserang"
	if not _batas(f): return "Daerah mereka belum berbatasan dengan daerahmu"
	var lawan: float = musuh.reduce(func(n: float, x: String) -> float: return n + A.daya(x), A.daya(f))
	var kita: float = A.daya_kita()
	return "" if kita * 100.0 >= lawan * atur("unggul") else "Kekuatanmu baru %d%%, kamu minta %d%%" % [int(kita * 100.0 / lawan), atur("unggul")]

func boleh(aksi: Dictionary) -> Dictionary:
	var f: String = aksi.get("f", "")
	var j: String = aksi.get("j", "")
	if not Sekte.faksi.F.has(f) or not TEKS.has(j): return {"ok": false, "why": "Tidak dikenal"}
	if _beku(f) or j in CERITA_LARANG and _dijaga(f): return {"ok": false, "why": "%s masih punya urusan denganmu dalam cerita" % _nama(f)}
	var why := _boleh_perang(f) if j == "perang" else ""
	return {"ok": false, "why": why} if why != "" else _tawar(f, j)

func lakukan(aksi: Dictionary) -> Dictionary:
	var c: Dictionary = Sekte.faksi.ajukan(aksi.f, aksi.j)
	if not c.ok: _macet("%s", [c.teks])
	return {"ok": c.ok, "why": "" if c.ok else c.teks}
