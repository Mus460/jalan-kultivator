extends SceneTree
## Rantai sebelas bidang menyala bersama selama 96 hari: tiap arah dibanding sekte tanpa pengurus. ./run.sh headless -s res://tests/test_pengurus_rantai.gd -- --awal=baru|sedang [--arah=makmur] [--rinci]
const HARI := 96
const RUTIN_MASUK := ["hasil", "dagang", "pajak", "upeti", "misi", "karavan"]
const RUTIN_KELUAR := ["gaji", "pangan", "rawat", "karavan"]
var GS: Node
var S: Node
var bad := 0
var rinci := false
var hasil := {}      # arah -> angka akhir
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)
func _arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.get_slice("=", 1)
	return d

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_rantai_%d.json" % OS.get_process_id()
	rinci = "--rinci" in OS.get_cmdline_user_args()
	var awal := _arg("awal", "baru")
	var pilih := _arg("arah", "")
	for a: String in ["mati"] + S.pengurus.Arah.ARAH.keys(): if pilih in ["", a]: _simulasi(awal, a)
	if hasil.size() == 7:
		ok("Persahabatan lebih akrab dari Penaklukan", hasil.damai.hub > hasil.perang.hub or awal == "baru", hasil)      # sekte baru belum punya uang untuk hadiah
		ok("Penaklukan berprajurit paling sedikit sama dengan Makmur", hasil.perang.prajurit >= hasil.makmur.prajurit, hasil)
		ok("murid Kultivasi lebih kuat dari murid Makmur", hasil.kultivasi.daya / hasil.kultivasi.murid > hasil.makmur.daya / hasil.makmur.murid, hasil)      # muridnya memang lebih sedikit
		ok("Makmur berpenghasilan di atas Persahabatan", hasil.makmur.bersih >= hasil.damai.bersih or awal == "baru", hasil)
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _bangun(id: String, lv: int) -> void:
	var p: Vector2i = S.bangunan.letak(id).petak
	S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": id, "x": p.x, "y": p.y, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	S.bangunan.s.no += 1
	S.bangunan._lupa()
func _quest(id: String) -> int:
	for i: int in GS.D.QUESTS.size(): if GS.D.QUESTS[i].id == id: return i
	return -1
func _mulai(awal: String) -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	S.berdiri = true
	S.hari = 100
	root.get_node("World").day = 100
	if awal == "baru":      # awal bab 10: aula, asrama, tiga murid cerita, dan uang yang dibawa dari pulau
		GS.stage = 27
		GS.quest = _quest("dapur_kosong")
		S.kas.masuk(20000, "cerita")
		_bangun("aula", 1)
		_bangun("asrama", 1)
		for t: String in ["heshi", "yuze", "xiaoman"]: S.murid.terap("murid_tokoh", t)
		for i in 2: S.murid.masukkan(S.murid.buat({"asal": "petani"}))
	else:      # tengah bab 13
		GS.stage = 39
		GS.quest = _quest("sekutu_pertama")
		S.kas.masuk(60000, "cerita")
		for x: Array in [["aula", 4], ["asrama", 3], ["asrama", 3], ["gudang", 3], ["gudang", 3], ["sawah", 3], ["sawah", 3], ["kebun", 2], ["penggergajian", 2], ["tambang", 2], ["meditasi", 2], ["arena", 2], ["pasar", 2], ["dermaga", 1], ["barak", 2], ["tembok", 2], ["aula_misi", 2], ["klinik", 1], ["leluhur", 1], ["alkimia", 2], ["tempa", 2]]: _bangun(x[0], x[1])
		for t: String in ["heshi", "yuze", "xiaoman"]: S.murid.terap("murid_tokoh", t)
		for i in 30: S.murid.masukkan(S.murid.buat({"tahap": 4 + i % 14, "asal": "petani"}))
		S.murid.isi_otomatis()
		for w: String in ["w53", "w62", "w64"]: S.wilayah.ganti_pemilik(w, "kita", "cerita")
		S.perang.tambah(40)
		for b: String in ["kayu", "batu", "beras"]: S.kas.simpan_barang(b, 200)

func _bersih(c: Dictionary) -> int:
	var n := 0
	for k: String in RUTIN_MASUK: n += c.masuk.get(k, 0)
	for k: String in RUTIN_KELUAR: n -= c.keluar.get(k, 0)
	return n
func _rata(a: Array) -> int: return a.reduce(func(x: int, y: int) -> int: return x + y, 0) / maxi(1, a.size())

func _simulasi(awal: String, arah: String) -> void:
	_mulai(awal)
	var P: RefCounted = S.pengurus
	if arah != "mati":
		P.pilih_arah(arah)
		P.s.besar = true
		P.nyalakan(true)
	var tas: String = JSON.stringify([GS.stones, GS.inv])
	var bersih := []
	var termiskin := 1 << 60
	var kosong := 0      # hari tanpa uang gaji atau makanan
	var jejak := {}      # nomor murid -> tugas tiga hari terakhir
	var balik := 0
	var pindah := 0
	var minta := {}      # "bidang:barang" -> hari mulai kurang
	var lama := {}
	var penuh := 0
	var macet := {}
	var teks := {}
	var waktu := []
	var biaya := {}
	for h in HARI:
		S.hari += 1
		root.get_node("World").day = S.hari
		for n: String in S.URUTAN:
			S.kocok(n)
			var t := Time.get_ticks_usec()
			S.get(n).harian(S.hari)
			if n == "pengurus": waktu.append(Time.get_ticks_usec() - t)
		var salah: Array = S.periksa()
		if salah: ok("%s %s hari %d" % [awal, arah, h], false, salah); return
		if h == HARI / 2: S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
		var c: Array = S.kas.laporan().filter(func(x: Dictionary) -> bool: return x.hari == S.hari)
		if c:
			bersih.append(_bersih(c[0]))
			for k: String in c[0].keluar: biaya[k] = biaya.get(k, 0) + c[0].keluar[k]
			for k: String in c[0].masuk: biaya["+" + k] = biaya.get("+" + k, 0) + c[0].masuk[k]
		termiskin = mini(termiskin, S.kas.isi())
		if S.kas.isi() < P.pengeluaran(): kosong += 1
		for m: Dictionary in S.murid.semua():
			var j: Array = jejak.get_or_add(m.no, [])
			var t: String = m.tugas if S.murid.jenis_tugas(m.tugas) in ["", "b", "garnisun"] else "luar"
			if j and j[-1] != t:
				pindah += 1
				if j.size() > 1 and t in j.slice(-3, -1) and not "luar" in j.slice(-3) + [t]: balik += 1
			j.append(t)
		for b: String in P.s.minta: for id: String in P.s.minta[b]:
			var k := b + ":" + id
			if P.dicari().has(id): minta[k] = minta.get(k, S.hari)
			elif minta.has(k):
				lama.get_or_add(id, []).append(S.hari - minta[k])
				minta.erase(k)
				penuh += 1
		for k: String in minta.keys(): if not P.s.minta.get(k.get_slice(":", 0), {}).has(k.get_slice(":", 1)): minta.erase(k)
		for b: String in P.s.macet: macet[b + ": " + P.s.macet[b]] = macet.get(b + ": " + P.s.macet[b], 0) + 1
		for x: Dictionary in P.laporan(S.hari): teks[x.b + ": " + x.t] = teks.get(x.b + ": " + x.t, 0) + 1
		if rinci and h % 8 == 7: print("    h%d kas %d gudang %d/%d murid %d/%d aula %d daerah %d prajurit %d | %s" % [h + 1, S.kas.isi(), S.kas.muat_gudang() - S.kas.ruang(), S.kas.muat_gudang(), S.murid.jumlah(), S.murid.tempat(), S.bangunan.lv("aula"), S.wilayah.luar(), S.perang.prajurit(), P.s.macet])
	waktu.sort()
	var lvl := 0
	for b: Dictionary in S.bangunan.daftar(): lvl += b.lv
	var tahap := 0
	for m: Dictionary in S.murid.semua(): tahap += m.tahap
	var hub: int = _rata(S.faksi.daftar().map(func(f: String) -> int: return S.faksi.hubungan(f)))
	print("%s %-9s kas %d (min %d, seret %d hr) bersih/hr akhir %d | murid %d tahap %.1f daya %d | bangunan %d aula %d | daerah %d prajurit %d | sekutu %d dagang %d hub %d perang %d | pindah %d balik %d | %d us" % [awal, arah, S.kas.isi(), termiskin, kosong, _rata(bersih.slice(-24)), S.murid.jumlah(), float(tahap) / maxi(1, S.murid.jumlah()), S.perang.daya_total(), lvl, S.bangunan.lv("aula"),
		S.wilayah.luar(), S.perang.prajurit(), S.faksi.kawan_kita().size(), S.faksi.daftar().filter(func(f: String) -> bool: return S.faksi.status(f) == "dagang").size(), hub, S.faksi.daftar().filter(func(f: String) -> bool: return S.faksi.status(f) == "perang").size(), pindah, balik, waktu[HARI / 2]])
	ok("%s tas pemain utuh" % arah, JSON.stringify([GS.stones, GS.inv]) == tas, [tas, GS.stones, GS.inv])
	hasil[arah] = {"hub": hub, "prajurit": S.perang.prajurit() + S.perang._di_luar(), "daya": S.perang.daya_total(), "murid": maxi(1, S.murid.jumlah()), "bersih": _rata(bersih.slice(-24))}
	if arah != "mati":
		ok("%s tidak bangkrut" % arah, termiskin > 0 and kosong == 0, [termiskin, kosong])
		ok("%s kas tahan 48 hari lagi" % arah, S.kas.isi() + hasil[arah].bersih * 48 > 0, [S.kas.isi(), hasil[arah].bersih])
		ok("%s murid tidak bolak-balik" % arah, balik <= HARI / 8, balik)
		ok("%s pendapatan sewajarnya" % arah, hasil[arah].bersih <= {"baru": 300, "sedang": 2000}[awal] * 1.3, hasil[arah].bersih)      # RANCANGAN bagian 4
	if not rinci or arah == "mati": return
	print("  kas: ", biaya)
	print("  terpenuhi %d; masih kurang: %s" % [penuh, minta.keys().map(func(k: String) -> String: return "%s %d hr" % [k, S.hari - minta[k]])])
	for d: Array in [[macet, 12], [teks, 25]]:
		var u: Array = d[0].keys()
		u.sort_custom(func(x: String, y: String) -> bool: return d[0][x] > d[0][y])
		for k: String in u.slice(0, d[1]): print("  %3d %s" % [d[0][k], k])
	var per := {}
	for k: String in teks: per[k.get_slice(":", 0)] = per.get(k.get_slice(":", 0), 0) + teks[k]
	print("  tindakan: ", per)
	var bg := {}
	for b: Dictionary in S.bangunan.daftar(): bg.get_or_add(b.id, []).append(b.lv)
	print("  bangunan: ", bg)
	print("  gudang: ", S.kas.isi_gudang())
