extends "res://logic/sekte/urus/bidang.gd"
## aksi = {j: "kirim", no: nomor misi, murid: [no]}
const M := preload("res://logic/sekte/murid.gd")
const NAMA := "Pengatur Misi"
const IKON := "b_s_misi"
const KET := "Mengirim regu murid ke misi luar dan mendahulukan misi yang hadiahnya sedang dibutuhkan sekte."
const KHUSUS := {}
const SETEL := [
	{"id": "peluang", "n": "Peluang berhasil", "t": "Regu baru berangkat kalau peluang berhasilnya paling sedikit sekian persen.", "j": "angka", "b": 75, "min": 40, "maks": 95, "l": 5},
	{"id": "bahaya", "n": "Bahaya tertinggi", "t": "Misi yang lebih berbahaya dari ini dilewati. Yang sangat berbahaya tetap minta izinmu, kecuali keputusan besar sudah kamu serahkan.", "j": "pilih", "b": 1, "p": [[0, "Aman saja"], [1, "Agak berbahaya"], [2, "Berbahaya"], [3, "Sangat berbahaya"]]},
	{"id": "cari", "n": "Yang dicari", "t": "Misi mana yang diambil lebih dulu.", "j": "pilih", "b": "bahan", "p": [["bahan", "Bahan yang dibutuhkan"], ["uang", "Hadiah termahal"], ["jasa", "Jasa untuk naik pangkat"], ["nama", "Nama baik"]]},
	{"id": "sisa", "n": "Regu yang disisakan", "t": "Sekian regu tidak dipakai supaya kamu bisa mengirim misi sendiri.", "j": "angka", "b": 0, "min": 0, "maks": 5, "l": 1},
	{"id": "siapa", "n": "Yang boleh pergi", "t": "Yang menganggur selalu didahulukan. Tokoh cerita, anakmu, kepala bidang, petugas Mission Hall, dan murid yang kamu tandai tetap atau selalu bekerja tidak pernah dikirim.", "j": "pilih", "b": 0, "p": [[0, "Yang menganggur saja"], [1, "Juga yang selalu berlatih"], [2, "Juga yang sedang bekerja"]]},
	{"id": "dulu", "n": "Yang dipilih dulu", "t": "Yang terkuat paling aman. Yang pas-pasan membuat murid terkuat tetap menjaga rumah.", "j": "pilih", "b": "kuat", "p": [["kuat", "Paling kuat"], ["pas", "Yang pas-pasan"]]},
	{"id": "besar", "n": "Besar regu", "t": "Regu besar lebih sering berhasil dan semua anggotanya dapat jasa, tapi lebih banyak murid yang pergi.", "j": "pilih", "b": 0, "p": [[0, "Sesedikit mungkin"], [1, "Lebihkan satu orang"], [2, "Sebanyak yang boleh"]]},
	{"id": "rumah", "n": "Tinggal di rumah", "t": "Paling sedikit sekian murid dewasa yang menganggur dan sehat tetap di rumah untuk mengusir siluman.", "j": "angka", "b": 3, "min": 0, "maks": 50, "l": 1},
]
const BAHAYA := [0.25, 0.55, 0.85, 9.0]      # batas yang sama dengan sebutan di layar misi
const SATUAN := 1_000_000                    # kunci urut = tahap x SATUAN + nomor murid

func kerja() -> void:
	var u: RefCounted = Sekte.murid
	var tunda := {}      # misi yang usulannya menunggu atau baru ditolak
	var pesan := {}      # murid yang sudah masuk usulan
	var regu: int = u.regu() - atur("sisa")
	if regu < 1: return P().macet(id, "Semua regu disisakan untukmu. Kecilkan Regu yang disisakan atau naikkan Mission Hall.")
	regu -= u.misi_jalan().size()
	for x: Dictionary in P().s.tolak: if x.b == id: tunda[x.aksi.no] = true
	for x: Dictionary in P().s.usul:
		if x.b != id: continue
		regu -= 1
		tunda[x.aksi.no] = true
		for no: int in x.aksi.murid: pesan[no] = true
	regu = mini(regu, P().sisa(id))
	if regu < 1: return
	if Sekte.perang._misi_bertahan() or Sekte.perang.ancaman().any(func(a: Dictionary) -> bool: return a.id == M.Wil.RUMAH):
		return P().macet(id, "Cloudrest Peak akan diserang, jadi semua murid ditahan di rumah sampai keadaan aman.")
	var papan := _papan(tunda)
	if papan.is_empty():
		if tunda.is_empty(): P().macet(id, "Semua misi di papan lebih berbahaya dari batasmu. Naikkan Bahaya tertinggi atau tunggu misi baru.")
		return
	var orang := _orang()
	var kecuali := _kecuali(pesan)
	var tinggal: int = atur("rumah")
	for no: int in kecuali:
		if tinggal <= 0: break
		var m: Dictionary = u.satu(no)
		if not m.is_empty() and m.tugas == "" and m.tokoh == "" and not pesan.has(no) and u.boleh_tempur(m): tinggal -= 1
	var pas: bool = atur("dulu") == "pas"
	for no: int in _ambil(orang[0], kecuali, orang[0].size() - 1 if pas else 0, -1 if pas else 1, tinggal): kecuali[no] = true
	if _ambil(orang[1], kecuali, 0, 1, 1).is_empty(): return P().macet(id, "Tidak ada murid yang bisa berangkat. Terima murid baru, longgarkan Yang boleh pergi, atau kecilkan Tinggal di rumah.")
	# Semua regu disusun dulu baru dikirim: tiap kirim() membuang hitungan bangunan, dan menghitungnya lagi mahal.
	var kirim := []
	var syarat: float = atur("peluang") / 100.0
	var besar: int = atur("besar")
	for p: Dictionary in papan:
		if kirim.size() >= regu: break
		var ikut := _regu(p, orang[0], kecuali, syarat, besar, pas)
		if ikut.is_empty() and orang[1].size() > orang[0].size(): ikut = _regu(p, orang[1], kecuali, syarat, besar, pas)
		if ikut.is_empty(): continue
		for no: int in ikut: kecuali[no] = true
		kirim.append([p, ikut])
	if kirim.is_empty(): return P().macet(id, "Murid yang boleh pergi belum cukup kuat untuk misi di papan. Latih mereka, tambah orang, atau turunkan Peluang berhasil.")
	for x: Array in kirim:
		var p: Dictionary = x[0]
		P().laksana(id, {"j": "kirim", "no": p.no, "murid": x[1]}, "Mengirim %s ke misi \"%s\" di %s" % [u.satu(x[1][0]).nama if x[1].size() == 1 else "%d murid" % x[1].size(), p.nama, M.Wil.nama(p.wilayah)], 0, p.bahaya > BAHAYA[2])

## Misi yang boleh diambil, yang paling dicari di depan.
func _papan(tunda: Dictionary) -> Array:
	var batas: float = BAHAYA[atur("bahaya")]
	var cari: String = atur("cari")
	var penuh: bool = atur("besar") == 2
	var ruang: int = Sekte.kas.ruang()
	var butuh: Dictionary = P().dicari() if cari == "bahan" else {}
	for j: Dictionary in Sekte.murid.misi_jalan(): for b: String in j.barang: if butuh.has(b): butuh[b] -= j.barang[b]
	var urut := []
	for p: Dictionary in Sekte.murid.papan_misi():
		if p.bahaya > batas or tunda.has(p.no): continue
		var harga: float = p.stone
		var guna := 0.0
		for b: String in p.barang:
			var satuan: int = M.Barang.harga(b)
			harga += mini(p.barang[b], ruang) * satuan      # yang tidak muat di gudang terbuang
			guna += clampi(butuh.get(b, 0), 0, mini(p.barang[b], ruang)) * satuan
		match cari:
			"jasa": guna = p.jasa * (p.maks if penuh else p.min)
			"nama": guna = 1.0      # tiap misi yang berhasil menambah nama baik sama banyak
		urut.append([-guna / p.lama, -harga / p.lama, p.no, p])
	urut.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[1] < b[1] if a[1] != b[1] else a[2] < b[2])
	return urut.map(func(x: Array) -> Dictionary: return x[3])

## Nomor murid yang tidak dikirim: sudah masuk usulan, kepala bidang, sedang berperang, atau ditandai pemain.
func _kecuali(pesan: Dictionary) -> Dictionary:
	var out := pesan.duplicate()
	for no: int in P().s.kepala.values(): out[no] = true
	for p: Dictionary in Sekte.perang.jalan(): for no: int in p.kita.murid: out[no] = true
	for k: String in P().s.khusus: if k.begins_with("pelatih:") and _ditandai(P().s.khusus[k]): out[k.get_slice(":", 1).to_int()] = true
	return out
func _ditandai(v: String) -> bool: return v in ["tetap", "kerja"] or v == "latih" and atur("siapa") < 1

## [yang menganggur, ditambah yang bekerja], kunci urut dari yang terlemah. Syarat lain baru diperiksa _ambil(): memeriksa 300 murid tiap hari terlalu mahal.
func _orang() -> Array[PackedInt64Array]:
	var kerja_: bool = atur("siapa") == 2
	var aula := []      # petugas Mission Hall tinggal: tanpa mereka jumlah regu berkurang
	for b: Dictionary in Sekte.bangunan.daftar(): if b.id == "aula_misi": aula.append("b:%d" % b.no)
	var santai := PackedInt64Array()
	var sibuk := PackedInt64Array()
	for m: Dictionary in Sekte.murid.semua():
		var t: String = m.tugas
		if t == "": santai.append(m.tahap * SATUAN + m.no)
		elif kerja_ and t.begins_with("b:") and not t in aula: sibuk.append(m.tahap * SATUAN + m.no)
	santai.sort()
	sibuk.append_array(santai)
	sibuk.sort()
	return [santai, sibuk]

## Paling banyak n nomor murid yang boleh pergi, mulai dari urutan ke-`dari`. Yang tidak boleh diingat di kecuali.
func _ambil(orang: PackedInt64Array, kecuali: Dictionary, dari: int, arah: int, n: int) -> Array:
	var out := []
	while out.size() < n and dari >= 0 and dari < orang.size():
		var no := orang[dari] % SATUAN
		dari += arah
		if kecuali.has(no): continue
		var m: Dictionary = Sekte.murid.satu(no)
		if m.tokoh == "" and m.asal != "anak" and Sekte.murid.boleh_tempur(m): out.append(no)
		else: kecuali[no] = true
	return out

## Regu untuk misi p; [] = tidak ada yang peluangnya cukup.
func _regu(p: Dictionary, orang: PackedInt64Array, kecuali: Dictionary, syarat: float, besar: int, pas: bool) -> Array:
	var u: RefCounted = Sekte.murid
	var kuat := _ambil(orang, kecuali, orang.size() - 1, -1, p.maks)
	if kuat.size() < p.min or u.peluang_misi(p.no, kuat) < syarat: return []
	var k := kuat.size()
	if besar < 2:
		for i in range(p.min, k): if u.peluang_misi(p.no, kuat.slice(0, i)) >= syarat: k = i; break
		k = mini(k + besar, kuat.size())
	var out := kuat.slice(0, k)
	if pas:      # belah dua: makin ke depan makin lemah
		var bawah := 0
		var atas := orang.size()
		while bawah < atas:
			var tengah := (bawah + atas) / 2
			var coba := _ambil(orang, kecuali, tengah, 1, k)
			if coba.size() < k or u.peluang_misi(p.no, coba) >= syarat:
				atas = tengah
				if coba.size() == k: out = coba
			else: bawah = tengah + 1
	return out

func boleh(aksi: Dictionary) -> Dictionary:
	if aksi.j != "kirim": return super(aksi)
	for no: int in aksi.murid: if _ditandai(P().khusus("pelatih", str(no))): return {"ok": false, "why": "%s sudah kamu minta tetap di tugasnya" % Sekte.murid.satu(no).get("nama", "Murid itu")}
	return Sekte.murid.boleh_kirim(aksi.no, aksi.murid)
func lakukan(aksi: Dictionary) -> Dictionary: return Sekte.murid.kirim(aksi.no, aksi.murid)
