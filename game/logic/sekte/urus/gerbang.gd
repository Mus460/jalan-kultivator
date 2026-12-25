extends "res://logic/sekte/urus/bidang.gd"
const Data := preload("res://logic/sekte/data/nama_murid.gd")
const NAMA := "Penjaga Gerbang"
const IKON := "b_s_asrama"
const KET := "Menyaring calon murid di gerbang, lalu menerima yang cocok selama ranjang dan kas cukup."
const KHUSUS := {"n": "Akar dan watak calon", "b": "biasa", "p": [["biasa", "Biasa saja"], ["suka", "Disukai"], ["tolak", "Jangan diterima"]]}
const SETEL := [
	{"id": "bakat", "n": "Bakat minimum", "t": "Calon di bawah angka ini tidak diterima. Tiap akar atau watak yang kamu sukai dihitung seperti tambahan 10 bakat.", "j": "angka", "b": 30, "min": 0, "maks": 90, "l": 5},
	{"id": "umur", "n": "Umur tertua", "t": "Calon yang lebih tua dari ini tidak diterima. Murid tua lebih cepat habis umurnya.", "j": "angka", "b": 40, "min": 20, "maks": 120, "l": 5},
	{"id": "longgar", "n": "Boleh melewati saringan", "t": "Sangat berbakat: bakat 80 ke atas lolos walau umur, akar, atau wataknya tidak cocok, dan boleh memakai ranjang cadangan. Kurang petugas: bakat minimum diabaikan selama bangunan masih butuh orang.", "j": "pilih", "b": "dua",
		"p": [["tidak", "Tidak ada"], ["bakat", "Yang sangat berbakat"], ["kerja", "Saat kurang petugas"], ["dua", "Keduanya"]]},
	{"id": "ranjang", "n": "Ranjang cadangan", "t": "Ranjang yang selalu dibiarkan kosong, misalnya untuk anakmu atau tamu penting.", "j": "angka", "b": 1, "min": 0, "maks": 30, "l": 1},
	{"id": "maks", "n": "Batas jumlah murid", "t": "Berhenti menerima kalau muridmu sudah sebanyak ini, walau masih ada ranjang.", "j": "angka", "b": 300, "min": 5, "maks": 300, "l": 5},
	{"id": "gaji", "n": "Jaga uang gaji", "t": "Calon baru diterima kalau kas cukup untuk pengeluaran sekian hari, sudah termasuk gaji dan makannya, dan kas tidak sedang menuju habis. 0 = tidak dijaga.", "j": "angka", "b": 10, "min": 0, "maks": 60, "l": 5},
	{"id": "gagal", "n": "Yang tidak lolos", "t": "Dibiarkan: menunggu di gerbang sampai pulang sendiri, jadi kamu masih bisa memilihnya. Ditolak: langsung disuruh pulang.", "j": "pilih", "b": "biarkan", "p": [["biarkan", "Dibiarkan"], ["tolak", "Ditolak"]]},
	{"id": "usir", "n": "Keluarkan yang tidak setia", "t": "Murid yang setianya di bawah angka ini diminta pergi, paling banyak satu sehari. Tetua, anakmu, tokoh cerita, kepala bidang, dan murid yang sedang ikut kamu tidak pernah dikeluarkan. 0 = tidak pernah.", "j": "angka", "b": 0, "min": 0, "maks": 30, "l": 5},
]
const ISTIMEWA := 80
const SUKA := 10
const CUKUP := 12
const AKAR := {"api": "Fire", "es": "Ice", "petir": "Thunder", "angin": "Wind", "tanah": "Earth"}

func sasaran() -> Array:
	return Data.ELEMEN.map(func(a: String) -> Dictionary: return {"id": a, "nama": "Akar " + AKAR[a], "ket": "Unsur akar calon"}) \
		+ Data.WATAK.keys().map(func(w: String) -> Dictionary: return {"id": w, "nama": Data.WATAK[w].nama, "ket": Data.WATAK[w].ket})

func kerja() -> void:
	var M: RefCounted = Sekte.murid
	if M.tempat() == 0: return P().macet(id, "Belum ada asrama. Bangun Disciple Dormitory dulu supaya calon murid mau datang.")
	_keluarkan()
	if M.calon().is_empty(): return
	var longgar: String = atur("longgar")
	var minimum: int = atur("bakat")
	var umur: int = atur("umur")
	var lolos := []
	var gagal := []
	var datang: int = M.calon().size()
	for m: Dictionary in M.calon():
		var bakat: int = M.bakat_tampak(m)      # yang terpendam tidak dibocorkan
		var x := {"m": m, "n": bakat, "hebat": bakat >= ISTIMEWA and longgar in ["bakat", "dua"], "kerja": false}
		var cocok: bool = M.umur(m) <= umur
		for k: String in [m.akar] + m.watak:
			match P().khusus(id, k):
				"suka": x.n += SUKA
				"tolak": cocok = false
		x.kerja = cocok and not x.hebat and x.n < minimum
		if x.hebat or cocok and (x.n >= minimum or longgar in ["kerja", "dua"]): lolos.append(x)
		else: gagal.append(m)
	lolos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.n > b.n if a.n != b.n else a.m.no < b.m.no)
	var ruang: int = M.tempat() - M.jumlah()
	var jatah: int = atur("maks") - M.jumlah()
	var cadangan: int = atur("ranjang")
	var kurang := _kurang_petugas() if ruang > cadangan and lolos.any(func(x: Dictionary) -> bool: return x.kerja) else 0
	var hari: int = atur("gaji")
	var merosot := hari > 0 and _merosot()
	var keluar: float = P().pengeluaran()
	var sebab := ""
	for x: Dictionary in lolos:
		var m: Dictionary = x.m
		var beban: float = M.gaji(m) + M.porsi(m) * M.HARGA_PORSI
		if jatah <= 0: sebab = "Murid sudah sebanyak batasmu. Naikkan batas jumlah murid kalau mau menerima lagi."
		elif ruang <= (0 if x.hebat else cadangan): sebab = "Ranjang asrama habis. Naikkan Disciple Dormitory atau kurangi ranjang cadangan."
		elif x.kerja and kurang <= 0: gagal.append(m)
		elif merosot or Sekte.kas.isi() < (keluar + beban) * hari: sebab = "Kas belum cukup untuk menggaji murid baru. Isi kas atau turunkan jaga uang gaji."
		elif _ajukan({"j": "terima", "no": m.no}, "Menerima %s jadi murid (bakat %d, akar %s)" % [m.nama, M.bakat_tampak(m), AKAR[m.akar]]):
			ruang -= 1
			jatah -= 1
			kurang -= 1
			keluar += beban
	if atur("gagal") == "tolak":
		for m: Dictionary in gagal: if not _cerita(m): _ajukan({"j": "tolak", "no": m.no}, "Menolak %s di gerbang (bakat %d)" % [m.nama, M.bakat_tampak(m)])
	elif gagal.size() == datang: sebab = "Tidak ada calon yang lolos saringan. Turunkan bakat minimum atau longgarkan syarat lain."
	if sebab != "": P().macet(id, sebab)

## true = sudah dikerjakan atau sudah menunggu persetujuan, jadi ranjangnya terpakai.
func _ajukan(aksi: Dictionary, teks: String, besar := false) -> bool:
	return P().laksana(id, aksi, teks, 0, besar) or P().usulan().any(func(u: Dictionary) -> bool: return u.b == id and u.aksi == aksi)

## Kas yang terus berkurang tidak ditambah beban gaji baru. Sekte yang orangnya belum selusin cuma dihitung dari biaya rutinnya, bukan belanja
## bahan bangunannya: pasar dan dermaga tanpa petugas tidak menghasilkan apa-apa.
func _merosot() -> bool:
	if Sekte.murid.jumlah() < CUKUP: return Sekte.kas.isi() < P()._rugi * 24
	return P().bidang("bendahara").perkiraan().hari < 120
func _kurang_petugas() -> int:
	var n := 0
	for butuh: int in Sekte.murid._slot().values(): n += butuh
	for m: Dictionary in Sekte.murid.semua(): if m.tugas == "" or m.tugas.begins_with("b:"): n -= 1
	return n

func _keluarkan() -> void:
	var batas: int = atur("usir")
	if batas == 0 or P().usulan().any(func(u: Dictionary) -> bool: return u.b == id and u.aksi.j == "usir"): return
	var pilih := {}
	for m: Dictionary in Sekte.murid.semua(): if m.setia < batas and (pilih.is_empty() or m.setia < pilih.setia) and _boleh_usir(m): pilih = m
	if not pilih.is_empty(): _ajukan({"j": "usir", "no": pilih.no}, "Mengeluarkan %s dari sekte (setia tinggal %d)" % [pilih.nama, int(pilih.setia)], true)

static func _cerita(m: Dictionary) -> bool: return m.tokoh != "" or m.asal in ["cerita", "anak"]
func _boleh_usir(m: Dictionary) -> bool:
	return not (_cerita(m) or m.pangkat in ["tetua", "wakil"] or m.tugas == "ikut" or m.no in P().s.kepala.values() or Sekte.murid.jenis_tugas(m.tugas) in Sekte.murid.JAUH or Sekte.murid._di_medan(m.no))

func boleh(aksi: Dictionary) -> Dictionary:
	if aksi.j == "usir":
		var m: Dictionary = Sekte.murid.satu(aksi.no)
		return {"ok": true, "why": ""} if not m.is_empty() and m.setia < atur("usir") and _boleh_usir(m) else {"ok": false, "why": "Murid ini tidak perlu dikeluarkan lagi"}
	if not Sekte.murid.calon().any(func(x: Dictionary) -> bool: return x.no == aksi.no): return {"ok": false, "why": "Calon itu sudah pergi"}
	return Sekte.murid.boleh_terima() if aksi.j == "terima" else {"ok": true, "why": ""}

func lakukan(aksi: Dictionary) -> Dictionary:
	match aksi.j:
		"terima": return {"ok": Sekte.murid.terima(aksi.no), "why": ""}
		"usir": return {"ok": Sekte.murid.usir(aksi.no), "why": ""}
	Sekte.murid.tolak(aksi.no)
	return {"ok": true, "why": ""}
