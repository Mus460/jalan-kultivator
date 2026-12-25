extends "res://logic/sekte/urus/bidang.gd"
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const NAMA := "Panglima"
const IKON := "b_s_barak"
const KET := "Mengisi barak, menyiapkan bekal, dan merebut daerah baru. Perang baru tidak pernah dimulai olehnya."
const KHUSUS := {}
const REGU := 10               # murid paling banyak dalam satu pasukan
const SETEL := [
	{"id": "sikap", "n": "Sikap pasukan", "t": "Daerah musuh cuma diserang kalau perangnya sudah dinyatakan, dan tetap menunggu izinmu kecuali keputusan besar sudah kamu serahkan.", "j": "pilih", "b": 1, "p": [[0, "Bertahan saja"], [1, "Ambil tanah kosong"], [2, "Ikut perang juga"]]},
	{"id": "isi", "n": "Isi barak", "t": "Merekrut sampai barak terisi sekian persen. Tiap prajurit minta upah setiap hari.", "j": "angka", "b": 80, "min": 0, "maks": 100, "l": 10},
	{"id": "rumah", "n": "Penjaga rumah", "t": "Sekian persen dari isi penuh barak tidak pernah ikut menyerang.", "j": "angka", "b": 30, "min": 0, "maks": 100, "l": 10},
	{"id": "peluang", "n": "Peluang menang", "t": "Pasukan baru berangkat kalau peluang menangnya paling sedikit sekian persen.", "j": "angka", "b": 75, "min": 50, "maks": 95, "l": 5},
	{"id": "murid", "n": "Murid ikut menyerang", "t": "Murid cuma berangkat kalau prajurit saja tidak cukup. Tokoh cerita, kepala bidang, dan yang tugasnya kamu tandai selalu tinggal.", "j": "pilih", "b": 0, "p": [[0, "Tidak pernah"], [1, "Yang menganggur"], [2, "Yang bekerja juga"]]},
	{"id": "gugur", "n": "Bahaya gugur", "t": "Murid yang peluang gugurnya di atas sekian persen tidak diajak. Jimat, jubah, dan Healing Hall menurunkannya.", "j": "angka", "b": 5, "min": 1, "maks": 10, "l": 1},
	{"id": "seminggu", "n": "Serangan seminggu", "t": "Paling banyak sekian serangan dalam tujuh hari, menang atau kalah. Seranganmu sendiri ikut dihitung.", "j": "angka", "b": 2, "min": 1, "maks": 7, "l": 1},
	{"id": "sasaran", "n": "Sasaran pertama", "t": "Yang didahulukan kalau ada beberapa daerah yang bisa direbut.", "j": "pilih", "b": "mudah", "p": [["mudah", "Termudah"], ["kaya", "Terkaya"], ["dekat", "Terdekat"]]},
]

func kerja() -> void:
	if _serang(): _rekrut()      # belakangan: bekal didahulukan, dan barak kosong adalah sebab macet yang lebih pokok

func _rekrut() -> void:
	var kurang: int = Sekte.perang.kapasitas() * atur("isi") / 100 - Sekte.perang.prajurit()
	if kurang <= 0 or _pernah("rekrut"): return
	var n := mini(kurang, P().dana(id) / Sekte.perang.HARGA)
	if n < 1: return P().macet(id, "Barak kurang %d prajurit, tapi uang untuk Panglima habis. Isi kas atau naikkan bagian anggarannya." % kurang)
	P().laksana(id, {"j": "rekrut", "n": n}, "Merekrut %d prajurit" % n, n * Sekte.perang.HARGA)

## false = sedang menabung bekal, jadi uangnya jangan dipakai merekrut.
func _serang() -> bool:
	if atur("sikap") == 0: return true
	var baru: int = Sekte.perang.s.usai.filter(func(x: Dictionary) -> bool: return x.menyerang and x.hari > Sekte.hari - 7).size()
	if baru + _dituju().size() + P().usulan().filter(func(u: Dictionary) -> bool: return u.b == id and u.aksi.j == "serang").size() >= atur("seminggu"): return true
	var calon := _calon()
	if calon.is_empty(): return _buntu("Tidak ada daerah di sebelah kita yang boleh direbut dengan sikap pasukan sekarang.")
	P().minta(id, "panji", 1)
	var why := _tahan()
	if why != "": return _buntu(why)
	var mudah: Array = calon.reduce(func(a: Array, b: Array) -> Array: return a if a[1] <= b[1] else b)
	var ikut := []
	if _pasukan(mudah[2], []).is_empty():
		ikut = _murid() if Sekte.hari % 3 == 1 else []      # menyisir 300 murid mahal, dan sasaran yang belum terjangkau jarang berubah dalam semalam
		if ikut.is_empty() or _pasukan(mudah[2], ikut).is_empty():
			return _buntu("Pasukan belum cukup kuat untuk %s. Tambah prajurit, naikkan Guard Barracks, atau turunkan syarat peluang." % Wil.nama(mudah[2]))
	var mahal := 0
	for c: Array in calon:
		var w: String = c[2]
		var p := _pasukan(w, ikut)
		if p.is_empty(): continue
		var biaya: int = Sekte.perang.bekal(p[0], p[1].size())
		if biaya > P().dana(id):
			mahal = biaya if mahal == 0 else mini(mahal, biaya)
			continue
		var f: String = Sekte.wilayah.pemilik(w)
		P().laksana(id, {"j": "serang", "w": w, "f": f}, "Merebut %s%s" % [Wil.nama(w), "" if f == "" else " dari " + Sekte.perang.nama_faksi(f)], biaya, f != "")
		return true
	P().tabung(id, mahal)
	P().macet(id, "Bekal menyerang butuh %d spirit stone, lebih dari bagian Panglima hari ini. Isi kas atau naikkan bagian anggarannya." % mahal)
	return false
func _buntu(why: String) -> bool:
	P().macet(id, why)
	return true

## Sebab pasukan tidak boleh keluar rumah sekarang; "" = boleh.
func _tahan() -> String:
	if not Sekte.perang.ancaman().is_empty(): return "Ada musuh menuju daerah kita. Pasukan tinggal dulu sampai mereka pergi."
	if Sekte.kas.isi() < Sekte.perang.upah_harian() * 2: return "Kas tidak cukup untuk upah prajurit besok. Isi kas dulu."
	if not Sekte.perang.muat_wilayah(): return "Main Hall belum sanggup mengurus daerah lagi. Naikkan tingkatnya dulu."
	# panji di gudang selalu terbawa serang(), jadi titipan bidang lain ditunggu dulu
	return "War Banner di gudang sedang ditunggu bidang lain. Buat satu lagi." if Sekte.kas.gudang("panji") > 0 and P().bebas(id, "panji") == 0 else ""

## [[urutan, daya tahan, daerah]], sasaran terbaik di depan.
func _calon() -> Array:
	var perang: bool = atur("sikap") == 2
	var cara: String = atur("sasaran")
	var lewati := _dituju() + [GS.peta]
	var out := []
	for k: String in Sekte.wilayah.milik("kita"):      # dari daerah kita ke luar: jauh lebih sedikit daripada menyisir seluruh benua
		for w: String in Wil.tetangga(k):
			if w in lewati: continue
			lewati.append(w)
			var f: String = Sekte.wilayah.pemilik(w)
			if f == "kita" or f != "" and not (perang and Sekte.faksi.status(f) == "perang") or _pernah("serang", w): continue
			var t: float = Sekte.wilayah.daya_tahan(w)
			out.append([t if cara == "mudah" else float(Wil.jarak(w, Wil.RUMAH)) if cara == "dekat" else -Sekte.wilayah.dasar_pajak(w, Sekte.wilayah.s.w[w].kemajuan), t, w])
	out.sort()
	return out
func _dituju() -> Array: return Sekte.perang.s.p.filter(func(p: Dictionary) -> bool: return p.menyerang).map(func(p: Dictionary) -> String: return p.wilayah)
## Sudah diusulkan, atau baru saja ditolak pemain.
func _pernah(j: String, w := "") -> bool:
	return (P().usulan() + P().s.tolak).any(func(u: Dictionary) -> bool: return u.b == id and u.aksi.j == j and u.aksi.get("w", "") == w)

## Murid yang boleh diajak, terkuat di depan.
func _murid() -> Array:
	var cara: int = atur("murid")
	if cara == 0: return []
	var urut := []
	for m: Dictionary in Sekte.murid.semua(): if m.tokoh == "" and (m.tugas == "" or cara == 2 and m.tugas.begins_with("b:")): urut.append([-m.tahap, m.no])
	urut.sort()
	var kepala: Array = P().s.kepala.values()
	var r: float = atur("peluang") / 100.0
	var out := []
	for x: Array in urut.slice(0, REGU * 4):      # yang lebih lemah dari ini tidak menentukan perang
		var m: Dictionary = Sekte.murid.satu(x[1])
		# bahaya undi_maut() di perang.selesaikan(): 0,35 bila menang, 1 bila kalah
		if m.no in kepala or P().khusus("pelatih", str(m.no)) != "bebas" or not Sekte.murid.boleh_tempur(m) or 10.0 * (1.0 - Sekte.murid.selamat(m)) * (1.0 - 0.65 * r) > atur("gugur"): continue
		out.append(m.no)
		if out.size() == REGU: break
	return out

## Pasukan terkecil yang memenuhi syarat peluang: [prajurit, [no murid]]; kosong = tidak sanggup.
func _pasukan(w: String, ikut: Array) -> Array:
	var r: float = atur("peluang") / 100.0
	var n := maxi(0, Sekte.perang.prajurit() - ceili(Sekte.perang.kapasitas() * atur("rumah") / 100.0))
	if Sekte.perang.taksir(w, n, ikut) < r: return []
	var murid := []
	for no: int in ikut:
		if Sekte.perang.taksir(w, n, murid) >= r: break
		murid.append(no)
	var kecil := 0
	while kecil < n:
		var t := (kecil + n) / 2
		if Sekte.perang.taksir(w, t, murid) >= r: n = t
		else: kecil = t + 1
	return [n, murid]

func boleh(a: Dictionary) -> Dictionary:
	var why := ""
	match a.j:
		"rekrut":
			if Sekte.perang.prajurit() + a.n > Sekte.perang.kapasitas(): why = "Barak cuma muat %d prajurit" % Sekte.perang.kapasitas()
			elif Sekte.kas.isi() < a.n * Sekte.perang.HARGA: why = "Kas sekte kurang untuk merekrut %d prajurit" % a.n
		"serang":
			why = _tahan()
			if a.w == GS.peta: why = "Kamu sedang berada di sana"
			elif Sekte.wilayah.pemilik(a.w) != a.f: why = "Daerah itu sudah berganti pemilik"
			if why == "":
				var p := _pasukan(a.w, _murid())
				return Sekte.perang.boleh_serang(a.w, p[0], p[1]) if not p.is_empty() else {"ok": false, "why": "Peluang menangnya sekarang di bawah %d%%" % atur("peluang")}
		_: return super(a)
	return {"ok": why == "", "why": why}

func lakukan(a: Dictionary) -> Dictionary:
	if a.j == "rekrut": return Sekte.perang.rekrut(a.n)
	var p := _pasukan(a.w, _murid())
	return Sekte.perang.serang(a.w, p[0], p[1])
