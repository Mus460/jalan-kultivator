extends "res://logic/sekte/urus/bidang.gd"
## aksi = {j: tugas | promosi | angkat | pil | alat, isi: [[no murid, tugas / pangkat / barang]]}; satu tindakan boleh mengurus banyak murid.
const M := preload("res://logic/sekte/murid.gd")
const NAMA := "Pelatih"
const IKON := "p_latih"
const KET := "Membagi murid antara kerja, latihan, dan jaga, lalu mengurus pangkat, pil, dan alat mereka."
const KHUSUS := {"n": "Tugas murid", "b": "bebas", "p": [["bebas", "Terserah pelatih"], ["tetap", "Jangan dipindah"], ["latih", "Selalu berlatih"], ["kerja", "Selalu bekerja"]]}
const SETEL := [
	{"id": "latih", "n": "Bagian yang berlatih", "t": "Sekian persen murid di rumah dibebaskan dari kerja supaya cepat naik ranah. Sisanya mengisi bangunan.", "j": "angka", "b": 20, "min": 0, "maks": 100, "l": 10},
	{"id": "siapa", "n": "Yang berlatih dulu", "t": "Siapa yang dibebaskan dari kerja lebih dulu.", "j": "pilih", "b": "bakat", "p": [["bakat", "Paling berbakat"], ["kuat", "Paling kuat"], ["tertinggal", "Paling tertinggal"]]},
	{"id": "gilir", "n": "Tukar giliran", "t": "Tiap sekian hari, pekerja yang lebih pantas berlatih ditukar dengan yang sedang berlatih. 0 berarti tidak pernah.", "j": "angka", "b": 6, "min": 0, "maks": 24, "l": 1},
	{"id": "jaga", "n": "Penjaga pinggiran", "t": "Paling sedikit sekian murid dewasa siap mengusir siluman di sekitar sekte. Mereka tetap berlatih.", "j": "angka", "b": 3, "min": 0, "maks": M.PENJAGA, "l": 1},
	{"id": "promosi", "n": "Naik pangkat sampai", "t": "Murid yang sudah pantas dinaikkan sampai pangkat ini. Gajinya ikut naik.", "j": "pilih", "b": "inti", "p": [["luar", "Jangan dinaikkan"], ["dalam", "Murid Dalam"], ["inti", "Murid Inti"], ["tetua", "Tetua"], ["wakil", "Wakil Ketua"]]},
	{"id": "pil", "n": "Pil untuk siapa", "t": "Pil dari gudang sekte. Yang terluka selalu diobati dulu.", "j": "pilih", "b": "bakat", "p": [["tidak", "Jangan dibagi"], ["bakat", "Paling berbakat"], ["kuat", "Paling kuat"], ["tertinggal", "Merata, yang tertinggal dulu"]]},
	{"id": "sisa", "n": "Pil yang disisakan", "t": "Sekian buah dari tiap jenis pil selalu ditinggal di gudang untukmu.", "j": "angka", "b": 2, "min": 0, "maks": 20, "l": 1},
	{"id": "alat", "n": "Alat untuk siapa", "t": "Senjata, jubah, dan jimat dari gudang sekte. Alat lama kembali ke gudang untuk murid lain.", "j": "pilih", "b": "tempur", "p": [["tidak", "Jangan dibagi"], ["tempur", "Yang bertempur dulu"], ["kuat", "Paling kuat"], ["bakat", "Paling berbakat"]]},
]
const PINDAH_MAKS := 20        # genap: pertukaran selalu berpasangan
const BERI_MAKS := 8
const NAIK_MAKS := 8
const HARI_GAJI := 6           # kenaikan gaji harus terbayar dana bidang untuk sekian hari
const SATUAN := 1_000_000      # kunci urut = nilai x SATUAN + nomor murid: mengurutkan angka jauh lebih murah dari sort_custom
const OBAT := ["p_luka", "p_heal2", "p_heal"]
const PIL := ["p_akar", "p_latih2", "p_latih"]
const AWALAN := {"senjata": "ped", "jubah": "jub", "jimat": "jim"}

func sasaran() -> Array: return Sekte.murid.semua().map(func(m: Dictionary) -> Dictionary: return {"id": str(m.no), "nama": m.nama, "ket": "%s, %s" % [M.PANGKAT_NAMA[m.pangkat], M.Ranah.nama_tahap(m.tahap)]})

func kerja() -> void:
	var isi := {}                 # tugas -> jumlah orang
	var luka := []                # [hari luka, nomor]
	var tua := false
	for m: Dictionary in Sekte.murid.semua():      # sekali jalan untuk semua urusan: 300 murid
		isi[m.tugas] = isi.get(m.tugas, 0) + 1
		if m.luka > 0: luka.append([m.luka, m.no])
		if m.waris == 1: tua = true
	_bagi_tugas(isi)
	var ingat := {}               # urutan murid yang sudah dihitung hari ini
	# Bergantian duluan supaya tidak ada yang selalu kehabisan tindakan; pangkat cukup dilihat tiap tiga hari.
	match Sekte.hari % 3:
		0:
			_naikkan()
			_bagi_pil(ingat, luka, tua)
			_bagi_alat(ingat)
		1:
			_bagi_pil(ingat, luka, tua)
			_bagi_alat(ingat)
		2:
			_bagi_alat(ingat)
			_bagi_pil(ingat, luka, tua)

## Nomor semua murid, yang didahulukan di depan. Isi loop ditulis di tempat: panggilan fungsi untuk 300 murid tiga kali lebih mahal.
func _urut(cara: String, ingat: Dictionary) -> PackedInt64Array:
	if not ingat.has(cara):
		var out := PackedInt64Array()
		var apa := "bakat" if cara == "bakat" else "tahap"
		var arah := -1 if cara == "tertinggal" else 1
		if cara == "tempur":
			for m: Dictionary in Sekte.murid.semua():
				var t: String = m.tugas
				out.append((m.tahap + (0 if t == "" or t.begins_with("b:") else 100)) * SATUAN + m.no)
		else: for m: Dictionary in Sekte.murid.semua(): out.append((100 + arah * m[apa]) * SATUAN + m.no)
		out.sort()
		out.reverse()
		ingat[cara] = out
	return ingat[cara]

## Murid yang tidak boleh diusulkan lagi karena usulannya ditolak; kunci -1 = masih ada usulan sejenis yang menunggu.
func _tunda(j: String) -> Dictionary:
	var out := {}
	for u: Dictionary in P().s.usul: if u.b == id and u.aksi.j == j: out[-1] = true
	for u: Dictionary in P().s.tolak: if u.b == id and u.aksi.j == j: for x: Array in u.aksi.isi: out[x[0]] = true
	return out
func _siapa(isi: Array) -> String: return Sekte.murid.satu(isi[0][0]).nama if isi.size() == 1 else "%d murid" % isi.size()

# ---------- kerja, latihan, jaga ----------
func _bagi_tugas(isi: Dictionary) -> void:
	var tunda := _tunda("tugas")
	if tunda.has(-1) or P().sisa(id) <= 0 or Sekte.perang.bertempur(): return
	var pilihan := {}
	for k: String in P().s.khusus: if k.begins_with(id + ":"): pilihan[k.get_slice(":", 1).to_int()] = P().s.khusus[k]
	var ada_pilihan := not pilihan.is_empty()
	var apa := "bakat" if atur("siapa") == "bakat" else "tahap"
	var arah := -1 if atur("siapa") == "tertinggal" else 1
	var jaga: int = atur("jaga")
	var pergi := 0                # yang sedang misi dihitung tetap menganggur; tanpa ini tempatnya diisi orang lain, lalu ditukar lagi saat ia pulang
	for j: Dictionary in Sekte.murid.misi_jalan(): pergi += j.anggota.size()
	if P().nilai("misi", "_tingkat") > 0: jaga += maxi(0, clampi(Sekte.murid.regu() - int(P().nilai("misi", "sisa")), 0, Sekte.murid.jumlah() / 8) - pergi)      # orang untuk regu yang masih kosong
	var gilir: int = atur("gilir")
	var waktu_tukar := gilir > 0 and Sekte.hari % gilir == 0
	var butuh := {}               # "b:<no>" -> petugas yang masih kurang
	var benteng := {}
	var latih: int = isi.get("", 0) + pergi
	var total := latih
	var kosong := 0
	for b: Dictionary in Sekte.bangunan.daftar():
		var d: Array = M.Bgn.B[b.id]
		var t := "b:%d" % b.no
		total += isi.get(t, 0)
		if d[8] * b.lv > 0:
			butuh[t] = d[8] * b.lv - isi.get(t, 0)
			kosong += maxi(0, butuh[t])
		if d[1] == "pertahanan": benteng[t] = true
	var sasaran_latih := ceili(total * int(atur("latih")) / 100.0)
	var longgar := 1 + total / 20      # yang terluka dan pulang misi mengubah hitungan tiap hari; tanpa ini orang yang sama bolak-balik
	# Hari biasa tidak ada yang perlu dipindah: cukup dihitung, tidak perlu mengurutkan 300 murid.
	if not ada_pilihan and not waktu_tukar and (latih >= sasaran_latih and latih <= sasaran_latih + longgar or latih > sasaran_latih and kosong == 0) and _cukup_penjaga(jaga, benteng):
		if kosong > latih - sasaran_latih: _kurang_orang(kosong)
		return
	var santai := PackedInt64Array()
	var sibuk := PackedInt64Array()
	var pindah := []
	var wajib := []               # harus bekerja tapi menganggur
	for m: Dictionary in Sekte.murid.semua():
		var t: String = m.tugas
		if t != "" and not t.begins_with("b:"): continue
		var no: int = m.no
		var p: String = pilihan.get(no, "bebas") if ada_pilihan else "bebas"
		var diam: bool = p == "tetap" or m.luka > 0 or tunda.has(no)
		if jaga > 0 and (benteng.has(t) or t == "" and (diam or p == "latih")) and _bisa_jaga(m): jaga -= 1
		if diam: continue
		if p == "bebas":
			if t == "": santai.append((100 + arah * m[apa]) * SATUAN + no)
			else: sibuk.append((100 + arah * m[apa]) * SATUAN + no)
		elif t == "" and p == "kerja": wajib.append(no)
		elif t != "" and p == "latih": _lepas(pindah, butuh, m)
	santai.sort()
	sibuk.sort()
	var tahan := {}               # penjaga: tidak dikirim bekerja
	for i in range(santai.size() - 1, -1, -1):
		if jaga <= 0: break
		if _bisa_jaga(Sekte.murid.satu(santai[i] % SATUAN)): tahan[santai[i]] = true; jaga -= 1
	for i in range(sibuk.size() - 1, -1, -1):
		if jaga <= 0: break
		if _bisa_jaga(Sekte.murid.satu(sibuk[i] % SATUAN)):
			_lepas(pindah, butuh, Sekte.murid.satu(sibuk[i] % SATUAN))
			sibuk.remove_at(i)
			jaga -= 1
	while not sibuk.is_empty() and latih + pindah.size() - wajib.size() < sasaran_latih:
		_lepas(pindah, butuh, Sekte.murid.satu(sibuk[-1] % SATUAN))
		sibuk.remove_at(sibuk.size() - 1)
	kosong = 0
	for t: String in butuh: kosong += maxi(0, butuh[t])
	var lebih: int = latih + pindah.size() - wajib.size() - sasaran_latih
	for k: int in santai:
		if lebih <= 0 or wajib.size() >= kosong: break
		if tahan.has(k): continue
		wajib.append(k % SATUAN)
		lebih -= 1
	if kosong > wajib.size(): _kurang_orang(kosong - wajib.size())
	if kosong > 0 and not wajib.is_empty(): _isi_kosong(pindah, butuh, wajib)
	if pindah.is_empty() and waktu_tukar:
		for k: int in santai:
			if tahan.has(k): continue
			if sibuk.is_empty() or pindah.size() >= PINDAH_MAKS or sibuk[-1] / SATUAN <= k / SATUAN: break
			var m: Dictionary = Sekte.murid.satu(sibuk[-1] % SATUAN)
			pindah.append([m.no, ""])
			pindah.append([k % SATUAN, m.tugas])
			sibuk.remove_at(sibuk.size() - 1)
	if pindah.is_empty(): return
	pindah = pindah.slice(0, PINDAH_MAKS)
	var teks := ""
	if pindah.size() == 1: teks = "Meminta %s berlatih" % _siapa(pindah) if pindah[0][1] == "" else "Menugaskan %s ke %s" % [_siapa(pindah), Sekte.bangunan.nama(Sekte.bangunan.satu(int(pindah[0][1].substr(2))))]
	else:
		var n := pindah.filter(func(x: Array) -> bool: return x[1] == "").size()
		teks = "Mengirim %s bekerja" % _siapa(pindah) if n == 0 else "Meminta %s berlatih" % _siapa(pindah) if n == pindah.size() else "Mengatur ulang tugas: %d murid bekerja, %d berlatih" % [pindah.size() - n, n]
	P().laksana(id, {"j": "tugas", "isi": pindah}, teks)

func _kurang_orang(n: int) -> void: P().macet(id, "%d tempat kerja kosong karena muridnya kurang. Terima murid baru atau kecilkan bagian yang berlatih." % n)
func _cukup_penjaga(n: int, benteng: Dictionary) -> bool:
	for m: Dictionary in Sekte.murid.semua():
		if n <= 0: break
		if (m.tugas == "" or benteng.has(m.tugas)) and _bisa_jaga(m): n -= 1
	return n <= 0
func _lepas(pindah: Array, butuh: Dictionary, m: Dictionary) -> void:
	pindah.append([m.no, ""])
	if butuh.has(m.tugas): butuh[m.tugas] += 1
func _bisa_jaga(m: Dictionary) -> bool: return m.tokoh == "" and Sekte.murid.boleh_tempur(m)

## Urutan yang sama dengan tombol isi otomatis: satu orang untuk tiap bangunan kosong dulu, lalu dipenuhi.
func _isi_kosong(pindah: Array, butuh: Dictionary, orang: Array) -> void:
	var ke := 0
	for penuh: bool in [false, true]:
		for kel: String in M.URUT_TUGAS:
			for b: Dictionary in Sekte.bangunan.daftar():
				var d: Array = M.Bgn.B[b.id]
				var t := "b:%d" % b.no
				if d[1] != kel or not penuh and butuh.get(t, 0) < d[8] * b.lv: continue
				for i in butuh.get(t, 0) if penuh else mini(1, butuh.get(t, 0)):
					if ke >= orang.size(): return
					pindah.append([orang[ke], t])
					butuh[t] -= 1
					ke += 1

# ---------- pangkat ----------
func _naikkan() -> void:
	var batas := M.PANGKAT.find(atur("promosi"))
	if batas < 1 or P().sisa(id) <= 0: return
	var pantas := [[], [], [], [], []]
	var syarat := {}              # pangkat sekarang -> [tahap, jasa, pangkat berikutnya]
	for i in range(1, batas + 1): syarat[M.PANGKAT[i - 1]] = M.SYARAT_PANGKAT[M.PANGKAT[i]] + [i]
	for m: Dictionary in Sekte.murid.semua():
		var x: Array = syarat.get(m.pangkat, [])
		if x and m.tahap >= x[0] and m.jasa >= x[1]: pantas[x[2]].append(m.jasa * SATUAN + m.no)
	for i in range(batas, 0, -1):
		if pantas[i].is_empty(): continue
		var besar := i >= 3      # tidak ada turun pangkat, dan kursinya terbatas
		var j := "angkat" if besar else "promosi"
		var tunda := _tunda(j)
		if tunda.has(-1): continue
		pantas[i].sort()
		pantas[i].reverse()
		var p: String = M.PANGKAT[i]
		var uang: float = P().dana(id)
		var isi := []
		for k: int in pantas[i]:
			var m: Dictionary = Sekte.murid.satu(k % SATUAN)
			if tunda.has(m.no): continue
			uang -= HARI_GAJI * Sekte.murid.gaji(m) * (M.PANGKAT_GAJI[p] / M.PANGKAT_GAJI[m.pangkat] - 1.0)
			if uang < 0.0:
				if isi.is_empty() and not P().s.macet.has(id): P().macet(id, "Uang bagian pelatih belum cukup untuk gaji %s. Tambah pemasukan atau besarkan bagian anggarannya." % M.PANGKAT_NAMA[p])
				break
			if besar and not Sekte.murid.boleh_promosi(m.no).ok: break      # syarat orangnya sudah lolos, jadi yang habis kursinya
			isi.append([m.no, p])
			if besar or isi.size() >= NAIK_MAKS: break
		if isi.is_empty(): continue
		P().laksana(id, {"j": j, "isi": isi}, "Menaikkan %s jadi %s" % [_siapa(isi), M.PANGKAT_NAMA[p]], 0, besar)
		return

# ---------- pil dan alat ----------
func _boleh_ambil(barang: String) -> int: return 0 if GS.kunci.has(barang) else P().bebas(id, barang)

func _bagi_pil(ingat: Dictionary, luka: Array, tua: bool) -> void:
	var cara: String = atur("pil")
	if cara == "tidak": return
	var tunda := _tunda("pil")
	var sisa: int = atur("sisa")
	var batas: int = Sekte.murid.batas_tahap()
	if not luka.is_empty(): P().minta(id, "p_luka", mini(BERI_MAKS, luka.size()) + sisa)
	P().minta(id, "p_latih", 3 + sisa)
	if tua: P().minta(id, "p_umur", 1 + sisa)      # pil terobosan tidak dijual dan tidak bisa diracik murid, jadi tidak dipesan
	if tunda.has(-1) or P().sisa(id) <= 0: return
	var ada := {}
	for pil: String in Sekte.kas.isi_gudang():
		if not (pil in PIL or pil in OBAT and not luka.is_empty() or pil == "p_umur" and tua or GS.D.ITEMS[pil].get("kind", "") == "terobosan"): continue
		var n: int = _boleh_ambil(pil) - sisa
		if n > 0: ada[pil] = n
	if ada.is_empty(): return
	var isi := []
	luka.sort()
	luka.reverse()
	for x: Array in luka: if not tunda.has(x[1]): _ambilkan(isi, ada, x[1], OBAT)
	for pil: String in OBAT: ada.erase(pil)
	if not ada.is_empty():
		for k: int in _urut(cara, ingat):
			if isi.size() >= BERI_MAKS or ada.is_empty(): break
			var m: Dictionary = Sekte.murid.satu(k % SATUAN)
			if m.luka > 0 or tunda.has(m.no): continue
			var cocok := ["p_akar"]
			if m.waris == 1: cocok.push_front("p_umur")
			if m.tahap < batas:
				if m.pil == 0 and M.terobosan_besar(m.tahap): cocok.append(M.Ranah.R[M.Ranah.ranah(m.tahap) + 1][3])
				cocok.append_array(["p_latih2", "p_latih"])
			_ambilkan(isi, ada, m.no, cocok)
	_serahkan("pil", isi)

func _ambilkan(isi: Array, ada: Dictionary, no: int, cocok: Array) -> void:
	if isi.size() >= BERI_MAKS: return
	for pil: String in cocok:
		if not ada.has(pil) or not Sekte.murid.boleh_barang(no, pil).ok: continue
		isi.append([no, pil])
		ada[pil] -= 1
		if ada[pil] <= 0: ada.erase(pil)
		return

func _bagi_alat(ingat: Dictionary) -> void:
	var cara: String = atur("alat")
	if cara == "tidak": return
	var tunda := _tunda("alat")
	var urut := _urut(cara, ingat)
	for k: int in urut.slice(0, 3):      # tiga terdepan memesan alat setingkat lebih baik, sebatas ranahnya
		var m: Dictionary = Sekte.murid.satu(k % SATUAN)
		for jenis: String in AWALAN:
			var tk := M._tk_alat(m.alat[jenis]) + 1
			if tk < M.ALAT[jenis].size() and tk <= 1 + m.tahap / 9: P().minta(id, AWALAN[jenis] + str(tk), 1 + P().s.minta.get(id, {}).get(AWALAN[jenis] + str(tk), 0))
	if tunda.has(-1) or P().sisa(id) <= 0: return
	var rak := {}                 # jenis -> [[tingkat, barang]], terbaik di belakang
	for barang: String in Sekte.kas.isi_gudang():
		var jenis: String = GS.D.ITEMS[barang].get("kind", "")
		if AWALAN.has(jenis): for i in mini(BERI_MAKS, _boleh_ambil(barang)): rak.get_or_add(jenis, []).append([M._tk_alat(barang), barang])
	if rak.is_empty(): return
	for jenis: String in rak: rak[jenis].sort()
	var isi := []
	for k: int in urut:
		if isi.size() >= BERI_MAKS or rak.is_empty(): break
		var m: Dictionary = Sekte.murid.satu(k % SATUAN)
		if tunda.has(m.no): continue
		for jenis: String in rak.keys():
			if rak[jenis][-1][0] <= M._tk_alat(m.alat[jenis]): continue
			isi.append([m.no, rak[jenis].pop_back()[1]])
			if rak[jenis].is_empty(): rak.erase(jenis)
			if isi.size() >= BERI_MAKS: break
	_serahkan("alat", isi)

func _serahkan(j: String, isi: Array) -> void:
	if isi.is_empty(): return
	var jumlah := {}
	var orang := {}
	for x: Array in isi:
		jumlah[x[1]] = jumlah.get(x[1], 0) + 1
		orang[x[0]] = true
	P().laksana(id, {"j": j, "isi": isi}, "Memberi %s ke %s" % [Sekte.kas.daftar_teks(jumlah), _siapa(orang.keys().map(func(no: int) -> Array: return [no]))])

# ---------- pelaksanaan ----------
func _tolak(why: String) -> Dictionary: return {"ok": false, "why": why}
## Halangan menurut pelatih sendiri; aturan modulnya diperiksa terpisah.
func _halangan(j: String, m: Dictionary, x: String) -> String:
	if m.is_empty(): return "Murid itu sudah tidak ada"
	match j:
		"tugas":
			if m.luka > 0 or m.tugas != "" and not m.tugas.begins_with("b:"): return "%s sedang tidak bisa dipindahkan" % m.nama
			if P().khusus(id, str(m.no)) == "tetap": return "Kamu meminta %s jangan dipindah" % m.nama
		"promosi", "angkat": if M.PANGKAT.find(m.pangkat) + 1 != M.PANGKAT.find(x): return "Pangkat %s sudah berubah" % m.nama
		"pil", "alat":
			# beri_barang mengambil dari tas pemain kalau gudang kosong, jadi gudangnya harus pasti ada isinya
			if _boleh_ambil(x) < 1: return "Barangnya sudah tidak tersedia di gudang"
			if j == "pil": return ""
			var lama: String = m.alat[GS.D.ITEMS[x].kind]
			if M._tk_alat(lama) >= M._tk_alat(x): return "%s sudah punya yang sama baiknya" % m.nama
			if lama != "" and Sekte.kas.ruang() < 1: return "Gudang penuh, alat lama %s tidak bisa disimpan" % m.nama
		_: return "Tidak dikenal"
	return ""
func _boleh(j: String, no: int, x: String) -> Dictionary:
	var why := _halangan(j, Sekte.murid.satu(no), x)
	if why != "": return _tolak(why)
	return Sekte.murid.boleh_tugas(no, x) if j == "tugas" else Sekte.murid.boleh_promosi(no) if j in ["promosi", "angkat"] else Sekte.murid.boleh_barang(no, x)

## Cukup satu orang yang masih bisa; sisanya dilewati saat dikerjakan.
func boleh(aksi: Dictionary) -> Dictionary:
	var c := _tolak("Tidak dikenal")
	for x: Array in aksi.get("isi", []):
		c = _boleh(aksi.j, x[0], x[1])
		if c.ok: break
	return c

func lakukan(aksi: Dictionary) -> Dictionary:
	var jadi := false
	var gagal := _tolak("Tidak dikenal")
	for x: Array in aksi.isi:
		var c := {}
		if aksi.j in ["pil", "alat"]:      # beri_barang memunculkan toast saat gagal
			c = _boleh(aksi.j, x[0], x[1])
			if c.ok: c.ok = Sekte.murid.beri_barang(x[0], x[1])
		else:
			var why := _halangan(aksi.j, Sekte.murid.satu(x[0]), x[1])
			c = _tolak(why) if why != "" else Sekte.murid.beri_tugas(x[0], x[1], true) if aksi.j == "tugas" else Sekte.murid.promosikan(x[0])
		if c.ok: jadi = true
		else: gagal = c
	if aksi.j == "tugas" and jadi: Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""} if jadi else gagal
