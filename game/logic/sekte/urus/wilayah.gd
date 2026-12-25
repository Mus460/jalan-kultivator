extends "res://logic/sekte/urus/bidang.gd"
## aksi: {j: "pajak"|"jaga"|"kemajuan"|"benteng"|"kepala", id: daerah, n: pajak atau isi garnisun, no: murid}
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const NAMA := "Pengurus Daerah"
const IKON := "b_s_menara"
const KET := "Mengatur pajak, garnisun, kemajuan, dan benteng semua daerah di luar rumah sekte."
const KHUSUS := {"n": "Peran daerah", "b": "otomatis", "p": [["otomatis", "Otomatis"], ["penghasil", "Penghasil"], ["benteng", "Benteng"], ["tenang", "Tenang"]]}
const SETEL := [
	{"id": "resah", "n": "Resah tertinggi", "t": "Pajak naik turun sendiri supaya resah penduduk tidak melewati angka ini.", "j": "angka", "b": 30, "min": 10, "maks": 60, "l": 5},
	{"id": "pajak", "n": "Pajak tertinggi", "t": "Pajak Berat menghentikan kemajuan alami. Memeras malah membuat daerahnya mundur.", "j": "pilih", "b": 2, "p": [[1, "Ringan"], [2, "Berat"], [3, "Memeras"]]},
	{"id": "kemajuan", "n": "Sasaran kemajuan", "t": "Daerah dibangun sampai tingkat ini. Yang paling tertinggal didahulukan.", "j": "angka", "b": 6, "min": 0, "maks": 10, "l": 1},
	{"id": "benteng", "n": "Sasaran benteng", "t": "Hanya untuk daerah berperan Benteng. Makin tinggi, makin mahal ongkos hariannya.", "j": "angka", "b": 3, "min": 0, "maks": 5, "l": 1},
	{"id": "perbatasan", "n": "Garnisun perbatasan", "t": "Prajurit di tiap daerah Benteng dan daerah yang akan diserang.", "j": "angka", "b": 30, "min": 0, "maks": 300, "l": 10},
	{"id": "dalam", "n": "Garnisun daerah aman", "t": "Prajurit di daerah lainnya. Penjaga membuat penduduk tertib, jadi pajaknya bisa lebih tinggi.", "j": "angka", "b": 10, "min": 0, "maks": 60, "l": 5},
	{"id": "rumah", "n": "Prajurit tinggal di rumah", "t": "Sebanyak ini tidak pernah dikirim ke daerah.", "j": "angka", "b": 20, "min": 0, "maks": 500, "l": 10},
	{"id": "kepala", "n": "Murid jadi kepala daerah", "t": "Murid menganggur dikirim memimpin daerah yang belum punya kepala. Perbatasan dapat yang terkuat, daerah aman yang bakatnya paling kecil.", "j": "pilih", "b": "semua", "p": [["tidak", "Tidak"], ["benteng", "Perbatasan saja"], ["semua", "Semua daerah"]]},
]
const BERMUSUHAN := -40        # di bawah ini faksi boleh menyatakan perang
const RESAH_TENANG := 10
const RESAH_BANGUN := 50.0     # daerah semarah ini ditenangkan dulu, baru dibangun
const JEDA := 5                # selisih resah atau prajurit yang diabaikan supaya tidak bolak-balik tiap hari
const SEHARI := 5              # daerah yang pajak dan pembangunannya ditinjau sehari; kalau lebih, bergiliran

var _tetangga := {}            # daerah -> tetangganya, tidak pernah berubah

func _luar() -> Array: return Sekte.wilayah.milik("kita").filter(func(w: String) -> bool: return w != Wil.RUMAH)
## Semua daerah milik faksi yang berperang atau bermusuhan dengan kita: {daerah: true}
func _musuh() -> Dictionary:
	var out := {}
	for f: String in Sekte.faksi.s.f:
		if Sekte.faksi.s.f[f].hub <= BERMUSUHAN or Sekte.faksi.s.f[f].status == "perang": for w: String in Sekte.wilayah.milik(f): out[w] = true
	return out
func _peran(w: String, musuh: Dictionary) -> String:
	var p: String = P().khusus(id, w)
	if p != "otomatis": return p
	if not _tetangga.has(w): _tetangga[w] = Wil.tetangga(w)
	for t: String in _tetangga[w]: if musuh.has(t): return "benteng"
	return "penghasil"
func sasaran() -> Array:
	var musuh := _musuh()
	return _luar().map(func(w: String) -> Dictionary:
		var d: Dictionary = Sekte.wilayah.s.w[w]
		return {"id": w, "nama": Wil.nama(w), "ket": "%s, pajak %s, resah %d, %d prajurit" % [_peran(w, musuh).capitalize(), Sekte.wilayah.PAJAK[d.pajak], d.resah, d.prajurit]})

func kerja() -> void:
	var data: Dictionary = Sekte.wilayah.s.w
	var usul := {}             # usulan yang menunggu atau baru ditolak tidak diajukan lagi dengan angka lain
	var tunggu := 0
	for u: Dictionary in P().s.usul: if u.b == id: usul[_kunci(u.aksi)] = true; tunggu += 1
	for u: Dictionary in P().s.tolak: if u.b == id: usul[_kunci(u.aksi)] = true
	if tunggu >= P().langkah(id): return      # kotak usulan dipakai bersama bidang lain
	var terancam := {}
	for a: Dictionary in Sekte.perang.ancaman(): terancam[a.id] = true
	var musuh := _musuh()
	var luar := _luar()
	var regu := ceili(luar.size() / float(SEHARI))
	var daftar := []           # [0 garis depan | 1, kemajuan, daerah, peran, kebagian hari ini]; urutan ini dipakai semua urusan
	for i in luar.size():
		var w: String = luar[i]
		var peran := _peran(w, musuh)
		daftar.append([0 if peran == "benteng" or terancam.has(w) else 1, data[w].kemajuan, w, peran, i % regu == Sekte.hari % regu])
	daftar.sort()
	var giliran := daftar.filter(func(x: Array) -> bool: return x[4])
	var macet := _pajak(giliran, usul)
	for bagian: Callable in [_garnisun.bind(daftar, usul, terancam), _bangun.bind(giliran, usul), _kepala.bind(daftar, usul)]:
		if P().sisa(id) <= 0: break
		var m: String = bagian.call()
		if macet == "": macet = m
	if macet != "": P().macet(id, macet)

func _kunci(a: Dictionary) -> String: return "%s:%s:%s" % [a.j, a.id, a.n if a.j == "pajak" else ""]
func _coba(usul: Dictionary, aksi: Dictionary, teks: String, biaya := 0) -> bool: return not usul.has(_kunci(aksi)) and P().laksana(id, aksi, teks, biaya)

func _tuju(w: String, pajak: int, lebih: int) -> float:
	var W: RefCounted = Sekte.wilayah
	var d: Dictionary = W.s.w[w]
	var dulu: int = d.pajak
	d.pajak = pajak            # dipinjam sebentar supaya rumus resah tidak disalin ke sini
	var n: float = W.tuju_resah(w, lebih)
	d.pajak = dulu
	return n
func _pajak(daftar: Array, usul: Dictionary) -> String:
	var data: Dictionary = Sekte.wilayah.s.w
	var macet := ""
	var lebih: int = maxi(0, Sekte.wilayah.luar() - Sekte.wilayah.batas())
	var batas: int = atur("resah")
	var tertinggi: int = atur("pajak")
	var naik := []
	for x: Array in daftar:
		var w: String = x[2]
		var d: Dictionary = data[w]
		var tenang: bool = x[3] == "tenang"
		var b := mini(batas, RESAH_TENANG) if tenang else batas
		var maks := 1 if tenang else tertinggi
		if d.pajak > maks or _tuju(w, d.pajak, lebih) > b:
			if d.pajak > 0: _coba(usul, {"j": "pajak", "id": w, "n": d.pajak - 1}, "Menurunkan pajak %s jadi %s" % [Wil.nama(w), Sekte.wilayah.PAJAK[d.pajak - 1]])
			elif macet == "": macet = "Penduduk %s tetap resah walau bebas pajak. %s." % [Wil.nama(w), "Daerahmu kebanyakan, jadi naikkan Main Hall" if lebih > 0 else "Tambah garnisun di sana"]
		elif d.pajak < maks and d.resah <= b and _tuju(w, d.pajak + 1, lebih) <= b - JEDA: naik.append(w)
	for w: String in naik:     # yang marah ditenangkan dulu
		var n: int = data[w].pajak + 1
		_coba(usul, {"j": "pajak", "id": w, "n": n}, "Menaikkan pajak %s jadi %s" % [Wil.nama(w), Sekte.wilayah.PAJAK[n]])
	return macet

func _garnisun(daftar: Array, usul: Dictionary, terancam: Dictionary) -> String:
	var data: Dictionary = Sekte.wilayah.s.w
	if Sekte.perang.bertempur(): return ""
	var depan: int = atur("perbatasan")
	var dalam: int = atur("dalam")
	var kurang := []
	for x: Array in daftar:
		var ada: int = data[x[2]].prajurit
		var perlu := depan if x[0] == 0 else dalam
		if perlu > ada: kurang.append([x[2], perlu, ada])
		elif ada > perlu and ada - perlu >= mini(JEDA, ada) and not terancam.has(x[2]):
			_coba(usul, {"j": "jaga", "id": x[2], "n": perlu}, "Memulangkan %d prajurit dari %s" % [ada - perlu, Wil.nama(x[2])])
	if terancam.has(Wil.RUMAH): return ""      # rumah sendiri mau diserang, jangan dikosongkan
	for x: Array in kurang:
		var n := mini(x[1] - x[2], Sekte.perang.prajurit() - atur("rumah"))
		if n < mini(JEDA, x[1] - x[2]): return "%s kurang %d prajurit. Rekrut lagi di Guard Barracks atau kurangi yang tinggal di rumah." % [Wil.nama(x[0]), x[1] - x[2]]
		_coba(usul, {"j": "jaga", "id": x[0], "n": x[2] + n}, "Mengirim %d prajurit ke %s" % [n, Wil.nama(x[0])])
	return ""

func _bangun(daftar: Array, usul: Dictionary) -> String:
	var data: Dictionary = Sekte.wilayah.s.w
	var macet := ""
	var tahan := {}            # bahan untuk pekerjaan pertama yang belum cukup, jangan dimakan pekerjaan di belakangnya
	var sasaran_maju: int = atur("kemajuan")
	var sasaran_benteng: int = atur("benteng")
	for x: Array in daftar:
		if P().sisa(id) <= 0: break
		var w: String = x[2]
		var d: Dictionary = data[w]
		if not d.kerja.is_empty(): continue
		var jenis := "benteng" if x[3] == "benteng" and d.benteng < sasaran_benteng else "kemajuan"
		if jenis == "kemajuan" and (d.kemajuan >= sasaran_maju or d.resah >= RESAH_BANGUN) or not usul.is_empty() and usul.has("%s:%s:" % [jenis, w]): continue
		var biaya: Dictionary = Sekte.wilayah.boleh_bangun(w, jenis).biaya
		# _dana dibaca langsung: dana() menyapu semua murid dan daerah, dan laksana() toh memanggilnya lagi sebelum membayar
		if biaya.stone > P()._dana.get(id, 0):
			if macet == "":
				P().tabung(id, biaya.stone)
				macet = "Menaikkan %s %s butuh %d spirit stone, jatah hari ini tinggal %d. Tunggu kas terisi atau besarkan bagian anggarannya." % [jenis, Wil.nama(w), biaya.stone, P()._dana.get(id, 0)]
			continue
		var perlu := biaya.duplicate()
		for k: String in tahan: if perlu.has(k): perlu[k] += tahan[k]
		perlu.erase("stone")
		if P().sanggup(id, perlu):
			_coba(usul, {"j": jenis, "id": w}, "Menaikkan %s %s ke tingkat %d" % [jenis, Wil.nama(w), d[jenis] + 1], biaya.stone)
		elif tahan.is_empty():
			tahan = biaya
			var kurang := {}
			for k: String in biaya:
				if k == "stone": continue
				P().minta(id, k, biaya[k])
				if P().bebas(id, k) < biaya[k]: kurang[k] = biaya[k] - P().bebas(id, k)
			if macet == "": macet = "Menaikkan %s %s kurang %s. Beli di kota atau setor ke gudang." % [jenis, Wil.nama(w), Sekte.kas.daftar_teks(kurang)]
	return macet

## Satu murid sehari, supaya bidang lain masih kebagian orang.
func _kepala(daftar: Array, usul: Dictionary) -> String:
	var mau: String = atur("kepala")
	if mau == "tidak" or usul.keys().any(func(k: String) -> bool: return k.begins_with("kepala:")): return ""
	for x: Array in daftar:
		if mau == "benteng" and x[3] != "benteng" or not Sekte.wilayah.murid_di(x[2]).is_empty(): continue
		var pilih := {}
		for m: Dictionary in Sekte.murid.semua():
			if m.tugas != "" or m.luka > 0 or not pilih.is_empty() and (m.tahap <= pilih.tahap if x[0] == 0 else m.bakat >= pilih.bakat): continue
			if _boleh_pindah(m.no, x[2]).ok: pilih = m
		if not pilih.is_empty(): _coba(usul, {"j": "kepala", "id": x[2], "no": pilih.no}, "Mengangkat %s jadi kepala daerah %s" % [pilih.nama, Wil.nama(x[2])])
		break
	return ""
func _boleh_pindah(no: int, w: String) -> Dictionary:
	if P().khusus("pelatih", str(no)) == "tetap": return {"ok": false, "why": "Tugas murid itu kamu tandai tetap"}
	return Sekte.murid.boleh_tugas(no, "garnisun:" + w)

func boleh(aksi: Dictionary) -> Dictionary:
	var w: String = aksi.id
	if w == Wil.RUMAH or Sekte.wilayah.pemilik(w) != "kita": return {"ok": false, "why": "Daerah itu bukan milikmu"}
	match aksi.j:
		"pajak": return {"ok": true, "why": ""}
		"kemajuan", "benteng":
			var c: Dictionary = Sekte.wilayah.boleh_bangun(w, aksi.j)
			for k: String in c.biaya: if c.ok and k != "stone" and P().bebas(id, k) < c.biaya[k]: return {"ok": false, "why": "Bahan di gudang belum cukup"}      # tas pemain tidak ikut dipakai
			return c
		"jaga", "kepala":
			if Sekte.perang.bertempur(): return {"ok": false, "why": "Tunggu pertempurannya selesai dulu"}
			if aksi.j == "jaga": return {"ok": aksi.n - Sekte.wilayah.s.w[w].prajurit <= Sekte.perang.prajurit(), "why": "Prajurit di rumah tinggal %d" % Sekte.perang.prajurit()}
			return _boleh_pindah(aksi.no, w) if Sekte.murid.satu(aksi.no).get("tugas", "") == "" else {"ok": false, "why": "Murid itu sudah punya tugas lain"}
	return super(aksi)
func lakukan(aksi: Dictionary) -> Dictionary:
	var W: RefCounted = Sekte.wilayah
	match aksi.j:
		"pajak": return W.atur_pajak(aksi.id, aksi.n)
		"kemajuan": return W.bangun_kemajuan(aksi.id)
		"benteng": return W.bangun_benteng(aksi.id)
		"jaga": return W.tempatkan(aksi.id, aksi.n, W.murid_di(aksi.id))
		"kepala": return W.tempatkan(aksi.id, W.s.w[aksi.id].prajurit, W.murid_di(aksi.id) + [aksi.no])
	return super(aksi)
