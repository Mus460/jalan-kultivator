extends SceneTree
## Penyerang ekonomi: semua modul sungguhan sekaligus, dimainkan serakah dan licik; lalu sebaliknya, pemain ceroboh harus selalu bisa bangkit dan tidak ada barang yatim.
## ./run.sh headless -s res://tests/test_curang.gd      satu uji saja: tambahkan -- --uji=<nama>
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const DB := preload("res://logic/sekte/data/bangunan.gd")
const GILA := [0, -1, -999999, 10000, 1 << 31, 1 << 58, 1 << 60, (1 << 62) + 1]

var D: GDScript      # memuat peta yang memakai autoload, jadi baru bisa sesudah satu bingkai
var gs: Node
var sek: Node
var world: Node
var acak := RandomNumberGenerator.new()
var fails := 0

func ok(c: bool, what: String) -> void:
	if c: return
	fails += 1
	if fails <= 40: printerr("GAGAL: ", what)
func sehat(apa: String) -> void:
	for x: String in sek.periksa(): ok(false, "%s: %s" % [apa, x])
	ok(gs.stones >= 0 and gs.inv.values().all(func(n: int) -> bool: return n > 0), apa + ": uang atau tas negatif")

## Galat skrip hanya menghentikan fungsinya, jadi tanpa ini ujinya tetap lulus.
class Galat extends Logger:
	var n := 0
	func _log_error(_f: String, _b: String, _l: int, _k: String, _r: String, _e: bool, jenis: int, _s: Array) -> void: if jenis == ERROR_TYPE_SCRIPT: n += 1
var galat := Galat.new()

func _initialize() -> void:
	OS.add_logger(galat)
	run.call_deferred()
func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	sek = root.get_node("/root/Sekte")
	world = root.get_node("/root/World")
	D = load("res://logic/data.gd")
	sek.set_process(false)
	gs.save_path = "user://save_test_curang_%d.json" % OS.get_process_id()
	var pilih := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--uji="): pilih = a.trim_prefix("--uji=")
	for t: Callable in [uji_angka, uji_nama_denda, uji_jarah, uji_nama_dagang, uji_racik, uji_pesan_bahan, uji_pulau, uji_muat_ulang, uji_beku, uji_upah, uji_murid, uji_bangunan, uji_petir, uji_semedi, uji_aksi, uji_santai, uji_jatuh, uji_barang, uji_guna, uji_pohon, uji_senjata, uji_obrolan]:
		if pilih != "" and t.get_method() != "uji_" + pilih: continue
		var t0 := Time.get_ticks_msec()
		awal()
		t.call()
		sehat(t.get_method())
		print("%s %d ms" % [t.get_method(), Time.get_ticks_msec() - t0])
	for f in ["", ".bak", ".tmp"]: if FileAccess.file_exists(gs.save_path + f): DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.save_path + f))
	ok(galat.n == 0, "%d galat skrip" % galat.n)
	print("LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func awal(tahap := 40, benih := 11) -> void:
	gs.new_game("api", benih)
	gs.playing = false
	gs.stage = tahap
	gs.stones = 100000
	gs.inv = {}
	gs.bendera.benua = true
	gs.quest = D.QUESTS.size()
	gs.peta = "w73"
	sek.berdiri = true
	sek.hari = 1
	sek.rintis.siap()      # misinya diloncati, seperti memuat simpanan lama
	world.day = 1
	acak.seed = 7
func esok(n := 1) -> void:
	for i in n:
		sek.hari += 1
		world.day = sek.hari
		sek._satu_hari()
func gedung(id: String, lv: int) -> int:
	var b: RefCounted = sek.bangunan
	if id != "aula" and b.lv("aula") < maxi(lv, DB.B[id][4]):
		var a: Array = b.s.b.filter(func(x: Dictionary) -> bool: return x.id == "aula")
		if a.is_empty(): gedung("aula", maxi(lv, DB.B[id][4]))
		else: a[0].lv = maxi(lv, DB.B[id][4])
	b.s.b.append({"no": b.s.no, "id": id, "x": 2 + b.s.no % 18 * 13, "y": 2 + b.s.no / 18 * 9, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	b.s.no += 1
	b._lupa()
	return b.s.no - 1
func orang(n: int, tahap := 20) -> Array:
	return range(n).map(func(_i: int) -> int: return sek.murid.masukkan(sek.murid.buat({"tahap": tahap, "lahir": sek.hari - 24 * 20, "asal": "petani"})))
func foto() -> String: return JSON.stringify(sek.bulat({"sekte": sek.simpan(), "stones": gs.stones, "inv": gs.inv}.duplicate(true)))
func pulihkan(f: String) -> void:
	var d: Dictionary = JSON.parse_string(f)
	gs.stones = int(d.stones)
	gs.inv = sek.bulat(d.inv)
	sek.muat(d.sekte)

# ---------- Penyerang ----------
func uji_angka() -> void:
	gs.stones = 1000
	var toko: Array = D.ITEMS.keys().filter(func(id: String) -> bool: return D.ITEMS[id].buy > 0)
	for id: String in toko: for n: int in GILA:
		gs.buy(id, n)
		ok(gs.stones == 1000 and gs.item_count(id) == 0, "beli %d %s: uang %d, dapat %d" % [n, id, gs.stones, gs.item_count(id)])
		gs.stones = 1000; gs.inv = {}
	gs.add_item("herb", 5)
	sek.kas.masuk(1000, "cerita"); sek.kas.simpan_barang("herb", 5)
	var f := JSON.stringify([gs.stones, gs.inv, sek.kas.isi(), sek.kas.isi_gudang(), sek.perang.prajurit()])
	gedung("barak", 3); gedung("pasar", 3)
	for n: int in GILA:
		gs.sell("herb", n); sek.kas.setor(n); sek.kas.tarik(n); sek.kas.titip("herb", n); sek.kas.ambil("herb", n)
		for g: bool in [false, true]: sek.pasar.beli("w73", "herb", n, g); sek.pasar.jual("w73", "herb", n, g)
		sek.perang.rekrut(n); sek.pasar.atur_kios(1, "herb", n, 1); sek.pasar.kirim_karavan("w73", {"herb": n}, [])
		sek.lapak.buka("w73", [{"id": "herb", "n": n, "harga": 4}])
		sek.lapak.titip_lelang("w73", "herb", n, 1)
		sek.perang.serang("w72", n, []); sek.bangunan.pesan("p_heal", n)
	ok(JSON.stringify([gs.stones, gs.inv, sek.kas.isi(), sek.kas.isi_gudang(), sek.perang.prajurit()]) == f, "jumlah yang tidak masuk akal mengubah sesuatu")

## Berdiri di provinsi yang belum mengenalmu tidak membuat ingkar janji jadi gratis.
func uji_nama_denda() -> void:
	sek.samar.ubah_nama(50, "uji", "awan")
	sek.samar.ubah_nama(10, "uji", "sungai")
	gs.peta = "w33"
	sek.samar.ubah_nama(-20, "ingkar janji")
	ok(sek.samar.nama_baik() == 40, "denda 20 di provinsi asing: nama baik %d dari 60" % sek.samar.nama_baik())
	sek.samar.ubah_nama(-999, "uji")
	ok(sek.samar.nama_baik() == 0, "nama baik habis, tidak minus")

## Menarik kas begitu serangan diumumkan lalu menyetorkannya lagi tidak boleh lebih murah daripada membiarkannya.
func uji_jarah() -> void:
	var sisa := []
	for licik: bool in [false, true]:
		awal()
		gs.stones = 0
		sek.kas.masuk(100000, "cerita")
		sek.perang._ancam({"faksi": "", "hari": 2, "daya": 50.0})
		if licik: ok(sek.kas.tarik(100000), "menarik kas tetap boleh")
		sek.perang.s.p[0].tiba = sek.hari
		sek.rng.seed = 3
		var h: Dictionary = sek.perang.selesaikan(sek.perang.s.p[0].no)
		ok(not h.menang, "serangan sebesar ini harus kalah")
		sisa.append(gs.stones + sek.kas.isi())
	ok(sisa[0] == 75000 and sisa[1] <= sisa[0], "dijarah: dibiarkan sisa %d, ditarik dulu sisa %d" % sisa)

## Memberi barang receh kepada semua orang bukan jalan pintas menjadi Raja Pasar.
func uji_nama_dagang() -> void:
	var l: RefCounted = sek.lapak
	var modal := 0
	for h in 10:
		for sesi in 2:
			var isi := []
			for id: String in ["herb", "beras", "garam", "batu", "kayu", "ikan"].slice(0, l.meja()):
				gs.add_item(id, 1)
				modal += Barang.harga(id)
				isi.append({"id": id, "n": 1, "harga": 1})
			if not l.buka("w73", isi, true).ok: continue
			for i in 400:
				if l.habis(): break
				l.maju(5.0)
			l.tutup()
			gs.inv = {}
		esok()
	print("  receh: nama dagang %d dengan modal %d" % [l.nama_dagang(), modal])
	ok(l.nama_dagang() <= 10, "nama dagang %d dari barang receh seharga %d" % [l.nama_dagang(), modal])

## Kota tidak boleh membayar lebih dari ongkos racikan tangan yang bahannya tak terbatas di toko lama.
func uji_racik() -> void:
	var p: RefCounted = sek.pasar
	var kota: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))
	for k: String in kota: for j: String in p.BERITA: p.s.berita.append({"kota": k, "jenis": j, "sampai": 99})
	for id: String in D.RECIPES:
		if not Barang.dagang(id) or not D.RECIPES[id].need.keys().all(func(b: String) -> bool: return D.ITEMS[b].buy > 0): continue
		var ongkos := 0
		for b: String in D.RECIPES[id].need: ongkos += D.ITEMS[b].buy * D.RECIPES[id].need[b]
		for k: String in kota: ok(p.harga_jual(k, id, 1) <= ongkos, "%s dibayar %d di %s, bahannya %d di toko lama" % [id, p.harga_jual(k, id, 1), Wil.nama(k), ongkos])

## Bahan yang dicarikan kurir tak terbatas, jadi tidak ada kota yang boleh membayar bahan itu atau racikan tangan di atas ongkosnya, juga saat semua berita datang bersamaan. Buatan bengkel boleh untung: dibatasi tenaga murid, dan bahannya di pasar lebih murah.
func uji_pesan_bahan() -> void:
	var p: RefCounted = sek.pasar
	var B: RefCounted = sek.bangunan
	var kota: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))
	var resep := {}
	for id: String in B.RESEP: resep["b:" + id] = B.RESEP[id][1]
	for id: String in D.RECIPES: resep["r:" + id] = D.RECIPES[id].need
	var sempit := 99.0
	p.s.berita = []
	for k: String in kota: for j: String in p.BERITA: p.s.berita.append({"kota": k, "jenis": j, "sampai": 99})
	for r: String in resep:
		var ongkos: int = gs.harga_pesan(resep[r])
		var id := r.substr(2)
		for k: String in kota:
			var laku := maxf(p.harga_jual(k, id, 1), p.eceran(k, id) if Barang.dagang(id) else 0.0)
			if laku > 0.0 and r[0] == "r": sempit = minf(sempit, ongkos / laku)
			ok(laku <= ongkos or r[0] == "b", "%s laku %d di %s, ongkos bahannya %d" % [r, laku, k, ongkos])
			for b: String in resep[r]: ok(maxf(p.harga_jual(k, b, 1), p.eceran(k, b)) <= gs.harga_pesan({b: 1}), "%s laku di %s di atas ongkos pesannya" % [b, k])
	print("  pesan bahan: ongkos paling sedikit %.2f x harga laku tertinggi" % sempit)
	p.s.berita = []
	gedung("aula", 3); gedung("gudang", 3); gedung("alkimia", 3)
	sek.kas.masuk(10_000, "cerita")
	var isi: int = sek.kas.isi()
	var sudah: int = sek.kas.gudang("herb")
	var beli: Dictionary = B.pesan_bahan("p_heal", 10)
	ok(beli.ok and sek.kas.gudang("herb") == 30 and sek.kas.isi() == isi - (30 - sudah) * 12 and not B.pesan_bahan("p_heal", 10).ok, "bahan bengkel masuk gudang, dibayar kas: %s" % beli.why)
	gs.inv = {"herb": 1}
	gs.stones = 1000
	ok(gs.harga_pesan({"herb": 3}) == 36 and not gs.craft("p_heal", 2) and gs.craft("p_heal", 2, true), "bahan kurang hanya dilengkapi bila diminta")
	ok(gs.stones == 964 and gs.item_count("herb") == 0 and gs.item_count("p_heal") == 2, "membayar yang kurang saja, sisanya dari tas")
	ok(not gs.craft("p_heal", 9999, true) and gs.stones == 964 and not gs.craft("p_r26", 1, true), "uang kurang atau resep terkunci: tidak ada yang berubah")

## Perahu ke pulau gratis, jadi pulau dan benua tidak boleh saling memompa lewat pasar, ke arah mana pun, juga dengan topeng dagang dan segala berita.
func uji_pulau() -> void:
	var p: RefCounted = sek.pasar
	var benua: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))
	for topeng: String in ["", "pedagang"]: for heboh: bool in [false, true]:
		sek.samar.s.topeng = topeng
		p.s.berita = []
		if heboh: for k: String in benua: for j: String in p.BERITA: p.s.berita.append({"kota": k, "jenis": j, "sampai": 99})
		for a: String in Wil.PULAU:
			ok(p.barang(a).all(func(id: String) -> bool: return D.ITEMS[id].buy > 0), a + " menjual barang yang tidak ada di pulau")
			for id: String in p.barang(a): for n: int in [1, 7]:
				ok(p.harga_jual(a, id, n) <= D.ITEMS[id].buy * n and p.harga_jual(a, id, n) >= D.ITEMS[id].sell * n, "%s di %s dibayar %d" % [id, a, p.harga_jual(a, id, n)])
				for k: String in benua:
					ok(p.harga_beli(a, id, n) >= p.harga_jual(k, id, n), "%d %s: beli %d di %s, jual %d di %s" % [n, id, p.harga_beli(a, id, n), a, p.harga_jual(k, id, n), k])
					if p.barang(k).has(id): ok(p.harga_beli(k, id, n) >= p.harga_jual(a, id, n), "%d %s: beli %d di %s, jual %d di %s" % [n, id, p.harga_beli(k, id, n), k, p.harga_jual(a, id, n), a])
	sek.samar.s.topeng = ""

## Memuat ulang lalu menyelipkan undian lain tidak boleh mengganti nasib.
func uji_muat_ulang() -> void:
	gedung("aula", 4); gedung("asrama", 3)
	sek.kas.masuk(5_000_000, "cerita")
	sek.kas.simpan_barang("beras", 300)
	orang(6)
	gs.add_item("herb", 50)
	esok(3)
	for id: String in sek.faksi.F: sek.faksi.s.f[id].hub = 12
	var f := foto()
	var selip := func(n: int) -> void: for i in n: sek.rng.randf()
	var beda := {"dagang": {}, "lapak": {}, "besok": {}}
	for n in 12:
		pulihkan(f); selip.call(n)
		beda.dagang[str(["willow", "azure", "lotus", "redkite"].map(func(id: String) -> bool: return sek.faksi.ajukan(id, "dagang").ok))] = 1
		pulihkan(f); selip.call(n)
		sek.lapak.buka("w73", [{"id": "herb", "n": 50, "harga": 4}])
		beda.lapak[JSON.stringify(sek.lapak.s.sesi.get("orang", []))] = 1
		pulihkan(f); selip.call(n)
		esok(2)
		beda.besok[JSON.stringify([sek.pasar.s.berita, sek.faksi.s, sek.murid.s.papan, sek.wilayah.s])] = 1
	for k: String in beda: ok(beda[k].size() == 1, "%s: memuat ulang memberi %d nasib berbeda" % [k, beda[k].size()])
	pulihkan(f)
	# undiannya tetap undian: hari dan sekte yang berbeda memberi jawaban berbeda
	var ya := 0
	for h in 40:
		pulihkan(f)
		sek.hari += h
		ya += int(sek.faksi.ajukan("azure", "dagang").ok)
	pulihkan(f)
	ok(ya > 3 and ya < 40, "azure setuju %d dari 40 hari" % ya)

## Prajurit dan murid yang sedang bertempur tidak bisa dipakai di tempat lain.
func uji_beku() -> void:
	sek.perang.tambah(50)
	sek.kas.masuk(100000, "cerita")
	sek.wilayah.ganti_pemilik("w73", "kita", "cerita")
	var a: int = orang(2)[0]
	sek.perang._ancam({"faksi": "", "hari": 1, "daya": 1.0})
	var p: Dictionary = sek.perang.s.p[0]
	sek.perang._susun(p)
	p.tempur = sek.hari
	ok(p.kita.prajurit == 50 and a in p.kita.murid, "semua yang di rumah ikut bertahan")
	ok(not sek.wilayah.tempatkan("w73", 50, []).ok, "prajurit yang sedang bertempur dikirim jadi garnisun")
	ok(not sek.wilayah.tempatkan("w73", 0, [a]).ok, "murid yang sedang bertempur dikirim jadi garnisun")
	ok(not sek.perang.serang("w83", 50, []).ok, "prajurit yang sedang bertempur dikirim menyerang")
	ok(not sek.murid.kirim(sek.murid.papan_misi().filter(func(q: Dictionary) -> bool: return q.min == 1)[0].no, [a]).ok, "murid yang sedang bertempur dikirim misi")
	ok(not sek.murid.usir(a), "murid yang sedang bertempur diusir")
	sek.perang.selesaikan(p.no, {"menang": true, "sisa_kita": 10, "sisa_lawan": 0})
	ok(sek.perang.prajurit() + int(sek.wilayah.info("w73").garnisun.prajurit) == 10, "yang gugur tetap gugur, tersisa %d" % sek.perang.prajurit())
	ok(sek.wilayah.tempatkan("w73", 5, [a]).ok, "sesudah usai boleh lagi")

## Mengosongkan kas tidak membuat garnisun bekerja gratis.
func uji_upah() -> void:
	sek.wilayah.ganti_pemilik("w73", "kita", "cerita")
	sek.wilayah.s.w.w73.prajurit = 40
	for i in 10: sek.perang._upah()
	ok(sek.wilayah.info("w73").garnisun.prajurit < 20, "garnisun tanpa upah masih %d dari 40" % sek.wilayah.info("w73").garnisun.prajurit)

func semua_barang() -> int:
	var n := 0
	for d: Dictionary in [gs.inv, sek.kas.s.gudang]: for id: String in d: n += d[id]
	for m: Dictionary in sek.murid.semua(): for a: String in m.alat: n += int(m.alat[a] != "")
	return n
## Memberi alat, menggantinya, lalu mengusir pemakainya: barangnya kembali persis satu.
func uji_murid() -> void:
	for id in ["ped1", "ped2", "jub1", "jim1"]: gs.add_item(id, 2); sek.kas.simpan_barang(id, 1)
	var n := semua_barang()
	for no: int in orang(5):
		for id in ["ped1", "ped2", "ped1", "jub1", "jim1"]:
			sek.murid.beri_barang(no, id)
			ok(semua_barang() == n, "memberi %s: barang %d jadi %d" % [id, n, semua_barang()])
		ok(sek.murid.usir(no) and not sek.murid.usir(no), "usir")
		ok(semua_barang() == n, "mengusir: barang %d jadi %d" % [n, semua_barang()])

## Bangun, naikkan, batalkan, bongkar; pesan lalu batalkan di bengkel: tidak pernah untung.
func uji_bangunan() -> void:
	for id: String in DB.B:
		if id == "aula": continue
		awal()
		gedung("aula", 10)
		gedung("gudang", 8); gedung("gudang", 8); gedung("gudang", 8)
		sek.kas.masuk(100_000_000, "cerita")
		for b: String in DB.B[id][6]: if b != "stone": sek.kas.simpan_barang(b, 3 * DB.B[id][6][b])
		var isi: Dictionary = sek.kas.isi_gudang()
		var uang: int = sek.kas.isi()
		ok(sek.kas.bayar_bahan(DB.biaya(id, 1), "bangun"), "bahan " + id)
		var no := gedung(id, 1)
		sek.bangunan.naik(no)
		sek.bangunan.bongkar(no)
		ok(sek.kas.isi() < uang and isi.keys().all(func(b: String) -> bool: return sek.kas.gudang(b) <= isi[b]), "bongkar %s untung" % id)
		sehat("bongkar " + id)
	awal()
	gedung("alkimia", 9)
	sek.kas.simpan_barang("herb", 100)
	sek.bangunan.pesan("p_heal", 20)
	esok(2)
	while not sek.bangunan.pesanan().is_empty(): sek.bangunan.batal(0)
	ok(sek.kas.gudang("herb") + 3 * sek.kas.gudang("p_heal") <= 100 + 40, "membatalkan pesanan menggandakan bahan")

func uji_petir() -> void:
	var dulu: float = gs.petir_hp()
	gedung("altar_petir", 6)
	ok(gs.petir_hp() < dulu * 0.75 and gs.petir_hp() > 0.0, "Tribulation Altar juga untuk pemain: %.1f jadi %.1f" % [dulu, gs.petir_hp()])

## Semedi tidak lebih menguntungkan per hari daripada hari biasa, dan tidak ada yang bertambah tanpa hari berlalu.
func uji_semedi() -> void:
	var r := [0, 0]
	for benih in 6: for semedi: bool in [false, true]:
		awal(40, 200 + benih)
		gedung("asrama", 3); gedung("sawah", 3)
		sek.kas.masuk(20000, "cerita")
		orang(8)
		sek.murid.isi_otomatis()
		var uang: int = sek.kas.isi()
		if semedi:
			var lewat := 0
			while lewat < 20: lewat += sek.semedi(20 - lewat).hari
		else: for h in 20:
			esok()
			for e: Dictionary in sek.peristiwa.s.antre.duplicate(): sek.peristiwa._sendiri(e)      # pemain yang hadir menjawab tamunya dengan cara yang sama
			sek.peristiwa.s.antre.clear()
		r[int(semedi)] += (sek.kas.isi() - uang) / 6
	print("  20 hari: biasa %d, semedi %d" % r)
	ok(r[1] <= r[0] + 600, "semedi lebih untung: %d lawan %d" % [r[1], r[0]])
	var xp_semedi: float = gs.meditation_rate(1.0) * gs.SEMEDI_DETIK
	ok(xp_semedi < gs.meditation_rate(1.0) * 720.0, "sehari semedi memberi lebih dari sehari meditasi")
	gs.xp = 0.0
	_uji_tunggu()
	for n: int in [0, -1, -30]: ok(sek.semedi(n).hari == 0 and gs.xp == 0.0, "semedi %d hari" % n)

## Menunggu melewati hari yang persis sama dengan hari biasa: tanpa Cultivation, tanpa untung tambahan, dan tidak bisa dipakai di luar rumah.
func _uji_tunggu() -> void:
	var r := []
	for cara: String in ["biasa", "tunggu", "pagi"]:
		awal(40, 300)
		gs.peta = "w63"
		gedung("asrama", 3); gedung("sawah", 3)
		sek.kas.masuk(20000, "cerita")
		orang(8)
		sek.murid.isi_otomatis()
		for id: String in sek.peristiwa.P: if sek.peristiwa.P[id].get("sekali", false) and not sek.peristiwa.P[id].get("genting", false): sek.peristiwa.s.sudah[id] = 0      # yang cuma sekali memang menunggu pemain hadir, jadi hanya datang di hari biasa
		gs.xp = 0.0
		gs.hp = 5.0
		var batu: int = gs.stones
		while world.day < 13:
			if cara == "tunggu": sek.tunggu(13 - world.day)
			elif cara == "pagi": sek.tunggu(0)
			else:
				esok()
				for e: Dictionary in sek.peristiwa.s.antre.duplicate():
					if sek.peristiwa.P[e.id].get("genting", false): continue      # yang genting tetap menunggu jawaban pemain
					sek.peristiwa.s.antre.erase(e)
					sek.peristiwa._sendiri(e)
		ok(gs.xp == 0.0 and gs.hp == 5.0 and gs.stones == batu, cara + ": menunggu memberi sesuatu kepada pemain")
		r.append([sek.kas.isi(), sek.kas.s.gudang, sek.murid.jumlah(), sek.murid.semua().map(func(m: Dictionary) -> int: return m.tahap)])
	ok(str(r[0]) == str(r[1]) and str(r[0]) == str(r[2]), "menunggu berbeda dari hari biasa: %s" % [r])
	# fajar hari yang sama tidak dihitung sehari, dan tidak bisa diulang
	world.tod = 0.1
	var h: int = world.day
	var kas: int = sek.kas.isi()
	ok(sek.tunggu(0).hari == 0 and world.day == h and world.tod == 0.25 and sek.kas.isi() == kas, "menunggu fajar")
	ok(sek.tunggu(0).hari == 1 and world.day == h + 1, "fajar berikutnya sehari penuh")
	ok(sek.tunggu(30).hari <= 3, "paling lama tiga hari")
	h = world.day
	for x: Array in [["peta", "w73"], ["tribulation", true]]:
		var was: Variant = gs.get(x[0])
		gs.set(x[0], x[1])
		var y: Dictionary = sek.tunggu(2)
		ok(y.hari == 0 and y.sebab != "" and world.day == h, "menunggu dilarang: %s" % x[0])
		gs.set(x[0], was)
	ok(sek.tunggu(-1).hari == 0, "menunggu mundur")
	sek.berdiri = false
	ok(sek.tunggu(1).hari == 0, "menunggu tanpa sekte")

## Semua tombol ditekan acak dengan angka acak, dimuat ulang sesekali, selama berpuluh hari.
func uji_aksi() -> void:
	for id in ["aula", "asrama", "gudang", "pasar", "dermaga", "barak", "aula_misi", "alkimia", "tempa", "tenun", "sawah", "paviliun_tamu", "rumah_ketua", "klinik"]: gedung(id, 4)
	sek.kas.masuk(300000, "cerita")
	orang(14)
	sek.murid.isi_otomatis()
	for w: String in ["w73", "w62", "w53"]: sek.wilayah.ganti_pemilik(w, "kita", "cerita")
	for id: String in ["ped1", "jub1", "teh", "sutra", "panji", "herb", "core", "p_latih", "p_akar"]: gs.add_item(id, 30)
	for h in 60:
		for i in 30:
			_satu_aksi()
			if gs.stones < 0 or sek.kas.isi() < 0: return ok(false, "uang negatif hari %d" % h)
		if h % 7 == 3:
			var f := foto()
			pulihkan(f)
			var kini := foto()
			for i in f.length(): if i >= kini.length() or f[i] != kini[i]:
				print("    beda di ", f.substr(maxi(0, i - 150), 220), "\n    jadi    ", kini.substr(maxi(0, i - 150), 220))
				break
			ok(foto() == f, "simpan lalu muat mengubah keadaan, hari %d" % h)
		esok()
		sehat("aksi hari %d" % h)
	print("  kas %d, tas %d, murid %d, daerah %d" % [sek.kas.isi(), gs.stones, sek.murid.jumlah(), sek.wilayah.milik("kita").size()])

func _satu(a: Array) -> Variant: return a[acak.randi() % a.size()] if not a.is_empty() else null
func _satu_aksi() -> void:
	var kota: String = _satu(sek.lapak.KOTA + [Wil.RUMAH])
	var id: String = _satu(D.ITEMS.keys())
	var n := acak.randi_range(-2, 60)
	var g := acak.randf() < 0.5
	var ms: Array = sek.murid.semua().map(func(m: Dictionary) -> int: return m.no)
	var no: int = _satu(ms) if not ms.is_empty() else 1
	var kita: String = _satu(sek.wilayah.milik("kita"))
	var fk: String = _satu(sek.faksi.F.keys())
	match acak.randi() % 26:
		0: gs.peta = kota
		1: sek.pasar.beli(kota, id, n, g)
		2: sek.pasar.jual(kota, id, n, g)
		3: sek.pasar.atur_kios(acak.randi_range(0, 9), id if g else "", n, acak.randi_range(0, 200))
		4: sek.pasar.kirim_karavan(kota, {id: n}, [no] if g else [])
		5: sek.kas.titip(id, n) if g else sek.kas.ambil(id, n)
		6: sek.kas.setor(n * 50) if g else sek.kas.tarik(n * 50)
		7: gs.buy(id, n) if g else gs.sell(id, n)
		8: gs.craft(id, 1, g)
		9: sek.bangunan.pesan(id, n); if g: sek.bangunan.pesan_bahan(id, n)
		10: if not sek.bangunan.pesanan().is_empty(): sek.bangunan.batal(acak.randi_range(-1, 3))
		11: sek.murid.beri_barang(no, id)
		12: if acak.randf() < 0.1: sek.murid.usir(no)
		13: for c: Dictionary in sek.murid.calon().duplicate(): sek.murid.terima(c.no) if g else sek.murid.tolak(c.no)
		14:
			var q: Variant = _satu(sek.murid.papan_misi())
			if q != null: sek.murid.kirim(q.no, ms.slice(0, acak.randi_range(0, 4)))
		15: sek.murid.beri_tugas(no, _satu(["", "ikut", "garnisun:" + kita, "b:%d" % acak.randi_range(0, 16), "perang", "karavan:1", "ngawur"]))
		16: sek.perang.rekrut(n)
		17: sek.perang.serang(_satu(Wil.W.keys()), n, [no] if g else [])
		18: sek.wilayah.tempatkan(kita, n, [no] if g else [])
		19: sek.wilayah.atur_pajak(kita, acak.randi_range(-1, 4)); sek.wilayah.bangun_kemajuan(kita) if g else sek.wilayah.bangun_benteng(kita)
		20: sek.faksi.ajukan(fk, _satu(sek.faksi.JENIS))
		21: sek.samar.pakai(_satu(sek.samar.TOPENG.keys())) if g else sek.samar.lepas(true)
		22:
			if sek.lapak.buka(gs.peta, [{"id": id, "n": n, "harga": acak.randi_range(1, 99), "gudang": g}]).ok:
				for i in 60:
					sek.lapak.maju(5.0)
					if not sek.lapak.antrean().is_empty(): sek.lapak.layani(sek.lapak.antrean()[0]); _satu([sek.lapak.setuju, sek.lapak.relakan, sek.lapak.puji, sek.lapak.bual]).call()
				sek.lapak.tutup()
		23:
			for x: Dictionary in sek.lapak.papan(gs.peta): sek.lapak.sanggupi(x.no, g); sek.lapak.antar(x.no, g)
		24:
			sek.lapak.titip_lelang(gs.peta, id, n, acak.randi_range(-1, 500), g)
			if sek.lapak.lelang(): sek.lapak.tawar_lelang(acak.randi_range(-5, 5000)); sek.lapak.diam_lelang()
		25: sek.keluarga.kencan("lian"); sek.keluarga.angkat_anak(); sek.dewa.lakukan(_satu(sek.dewa.MUKJIZAT.keys()), kita); sek.perang.terap("prajurit", 0)

# ---------- Pemain santai ----------
## Merawat sekte seadanya: tugas otomatis, misi yang mudah, dan lima hari sekali membawa isi gudang selain makanan ke kota sebelah. Tanpa mencari harga bagus.
## 100 sehari = tiga ekor siluman biasa di tahap 30 (4 x (1 + 30 x 0,22), enemies.gd), padahal sehari itu 12 menit bermain.
func _rawat() -> void:
	sek.kas.masuk(100, "setor")
	if sek.hari % 5 == 0: for id: String in sek.kas.isi_gudang(): if not sek.murid.PORSI.has(id): sek.pasar.jual("w73", id, mini(40, sek.kas.gudang(id)), true)
	sek.murid.isi_otomatis()
	for c: Dictionary in sek.murid.calon().duplicate(): if sek.murid.jumlah() < 4: sek.murid.terima(c.no)
	for q: Dictionary in sek.murid.papan_misi().duplicate():
		var siap: Array = sek.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and sek.murid.boleh_tempur(m)).map(func(m: Dictionary) -> int: return m.no)
		if siap.size() >= q.min and sek.murid.peluang_misi(q.no, siap.slice(0, q.maks)) > 0.5: sek.murid.kirim(q.no, siap.slice(0, q.maks))

## Tidak pernah berdagang, membangun asal ada uang, menerima semua orang, merekrut dan berperang sembarangan. Sesudah itu 40 hari dirawat seadanya harus cukup untuk bangkit.
func uji_santai() -> void:
	for benih in 6:
		awal(30, 100 + benih)
		gs.stones = 0
		acak.seed = benih
		gedung("aula", 1); gedung("asrama", 1); gedung("sawah", 1)
		sek.kas.masuk(1500, "cerita")
		orang(4, 12)
		var macet := 0
		for h in 120:
			var id: String = _satu(DB.B.keys())
			if id != "aula" and DB.B[id][4] <= sek.bangunan.lv("aula") and sek.kas.bayar_bahan(DB.biaya(id, 1), "bangun"): gedung(id, 1)
			sek.bangunan.naik(1)
			for c: Dictionary in sek.murid.calon().duplicate(): sek.murid.terima(c.no)
			if acak.randf() < 0.2: sek.murid.isi_otomatis()
			sek.perang.rekrut(acak.randi_range(1, 10))
			if acak.randf() < 0.05: sek.faksi.ajukan(_satu(sek.faksi.F.keys()), "perang")
			if acak.randf() < 0.1: sek.perang.serang(_satu(Wil.tetangga(Wil.RUMAH)), sek.perang.prajurit(), [])
			var q: Variant = _satu(sek.murid.papan_misi())
			if q != null and acak.randf() < 0.3: sek.murid.kirim(q.no, sek.murid.semua().map(func(m: Dictionary) -> int: return m.no).slice(0, q.min))
			esok()
			macet += int(sek.kas.isi() < 20)
		sehat("santai %d" % benih)
		var dulu: int = sek.kas.isi()
		var n: int = sek.murid.jumlah()
		var puncak := 0
		for h in 40:
			_rawat()
			esok()
			puncak = maxi(puncak, sek.kas.isi())
		print("  benih %d: %d hari kas kosong, kas %d, %d murid, %d bangunan; 40 hari dirawat: puncak kas %d, kas %d, %d murid" % [benih, macet, dulu, n, sek.bangunan.s.b.size(), puncak, sek.kas.isi(), sek.murid.jumlah()])
		ok(puncak >= 500, "benih %d: sesudah 40 hari dirawat kas paling tinggi cuma %d" % [benih, puncak])
		sehat("santai dirawat %d" % benih)

## Keadaan paling buruk: kas dan gudang kosong, semua bangunan rusak, tidak ada murid, tas kosong.
func uji_jatuh() -> void:
	for ada_murid: int in [0, 12]:
		awal(30)
		gs.stones = 0
		for id in ["aula", "asrama", "sawah", "pasar", "barak", "alkimia", "tempa", "menara", "tembok"]: gedung(id, 3)
		for b: Dictionary in sek.bangunan.s.b: b.rusak = 0.9
		orang(ada_murid, 8)
		for m: Dictionary in sek.murid.semua(): m.setia = 25.0; m.sehat = 0.3
		sek.perang.tambah(60)
		for h in 40:
			_rawat()
			esok()
		var rusak: float = sek.bangunan.s.b.reduce(func(n: float, b: Dictionary) -> float: return n + b.rusak, 0.0) / sek.bangunan.s.b.size()
		print("  mulai dari nol dengan %d murid: kas %d, rusak rata-rata 0.90 jadi %.2f, murid %d, prajurit %d" % [ada_murid, sek.kas.isi(), rusak, sek.murid.jumlah(), sek.perang.prajurit()])
		ok(rusak <= 0.45 and sek.kas.isi() > 0 and sek.murid.jumlah() >= 3, "terpuruk tanpa jalan keluar, kas %d, rusak %.2f" % [sek.kas.isi(), rusak])

# ---------- Barang yatim ----------
## Sumber dan guna tiap barang dibaca dari data dan naskahnya, bukan dari daftar tangan.
var _naskah := ""
func naskah() -> String:
	if _naskah == "": for d: String in ["logic/cerita", "logic/peta", "logic/sekte/peristiwa", "logic/sekte", "logic"]:
		for f: String in DirAccess.get_files_at("res://" + d): if f.ends_with(".gd"): _naskah += FileAccess.get_file_as_string("res://%s/%s" % [d, f])
	return _naskah
func sumber(id: String) -> Array:
	var out := []
	if D.ITEMS[id].buy > 0: out.append("toko")
	for w: String in Wil.W:
		if Wil.kota(w) and sek.pasar.target(w, id) > 0: out.append("kota")
		if Wil.hasil(w).has(id): out.append("daerah")
	if D.RECIPES.has(id): out.append("racik")
	if sek.bangunan.RESEP.has(id): out.append("bengkel")
	if world.HARVEST.values().has(id): out.append("alam")
	if RegEx.create_from_string("\"jatuh\": \\{[^}]*\"%s\"" % id).search(naskah()): out.append("musuh")
	for k: String in DB.B: if DB.B[k][10].has("hasil:" + id): out.append("bangunan")
	var pola := RegEx.create_from_string("\"(reward|beri|barang)\": \\{[^}]*\"%s\": [0-9]" % id)
	if pola.search(naskah()): out.append("hadiah")
	return out
func guna(id: String) -> Array:
	var out := []
	for r: String in D.RECIPES: if D.RECIPES[r].need.has(id): out.append("resep")
	for r: String in sek.bangunan.RESEP: if sek.bangunan.RESEP[r][1].has(id): out.append("bengkel")
	for k: String in DB.B: if DB.B[k][6].has(id): out.append("bangunan")
	if Barang.dagang(id) or D.ITEMS[id].sell > 0: out.append("dagang")
	if D.ITEMS[id].kind in ["pil", "terobosan", "senjata", "jubah", "jimat", "uang"]: out.append("dipakai")
	for q: Dictionary in D.QUESTS + D.SIDE.values(): if q.get("what", "") == id or q.get("minta", {}).has(id): out.append("misi")
	return out

func uji_barang() -> void:
	for id: String in D.ITEMS:
		if id == "stone": continue
		ok(not sumber(id).is_empty(), "%s (%s) tidak bisa didapat" % [id, D.ITEMS[id].name])
		ok(not guna(id).is_empty(), "%s (%s) tidak ada gunanya" % [id, D.ITEMS[id].name])
	# yang cuma bisa dijual bukan guna untuk barang yang keterangannya menjanjikan sesuatu
	for id: String in Barang.B: if Barang.B[id][1] == "khusus":
		ok(naskah().contains("bayar_bahan({\"%s\"" % id) or naskah().contains("ambil_barang(\"%s\"" % id) or guna(id).any(func(g: String) -> bool: return g in ["resep", "bengkel", "bangunan"]), "%s cuma bisa dijual" % id)
	# resep: tiap bahan bisa didapat, dan tidak lewat resep itu sendiri
	for r: String in D.RECIPES: for b: String in D.RECIPES[r].need: ok(D.ITEMS.has(b) and sumber(b).any(func(x: String) -> bool: return not x in ["racik", "bengkel"]), "resep %s: bahan %s tidak bisa didapat" % [r, b])
	for r: String in sek.bangunan.RESEP: for b: String in sek.bangunan.RESEP[r][1]: ok(D.ITEMS.has(b) and sumber(b).any(func(x: String) -> bool: return not x in ["racik", "bengkel"]), "bengkel %s: bahan %s" % [r, b])
	# pil terobosan: bahannya ada di daerah yang musuhnya sanggup dihadapi pada tahap itu
	for r: String in D.RECIPES:
		if not r.begins_with("p_r"): continue
		for b: String in D.RECIPES[r].need:
			var paling := 99
			for w: String in Wil.W:
				if Wil.kota(w) and sek.pasar.target(w, b) > 0 or Wil.hasil(w).has(b): paling = mini(paling, Wil.TK_LV[Wil.tingkat(w)])
				if Wil.PROVINSI[Wil.provinsi(w)].khas == b: paling = mini(paling, Wil.TK_LV[Wil.tingkat(w)])      # dijatuhkan silumannya
			if D.ITEMS[b].buy > 0: paling = 0
			ok(paling <= D.RECIPES[r].tahap + 8, "%s dibuka di tahap %d, tapi %s paling dekat di daerah berlevel %d" % [r, D.RECIPES[r].tahap, b, paling])
	# bahan bangunan tersedia sebelum bangunannya bisa didirikan
	for k: String in DB.B: for b: String in DB.B[k][6]: ok(b == "stone" or not sumber(b).is_empty(), "bangunan %s: bahan %s" % [k, b])

## Setiap efek bangunan dan topeng dibaca oleh sesuatu; setiap bangunan punya guna.
func uji_guna() -> void:
	var baca := naskah() + FileAccess.get_file_as_string("res://core/main.gd") + FileAccess.get_file_as_string("res://actors/player.gd")
	for k: String in DB.B:
		ok(not DB.B[k][10].is_empty(), k + " tanpa efek")
		for e: String in DB.B[k][10]:
			var pola := "efek(\"%s\"" % e
			var lain := {"batas_wilayah": "lv(\"aula\")", "jurus": "lv(\"pustaka\")", "keluarga": "lv(\"rumah_ketua\")", "racik": "\"racik\": \"alkimia\"", "tempa": "\"tempa\": \"tempa\"", "tenun": "\"tenun\": \"tenun\""}
			ok(e.begins_with("hasil:") or baca.contains(pola) or baca.contains(lain.get(e, "\n\n\n\n")), "efek %s dari %s tidak dibaca siapa pun" % [e, k])
	for t: String in sek.samar.TOPENG: for e: String in sek.samar.TOPENG[t].efek: ok(baca.contains("efek(\"%s\"" % e), "efek topeng %s: %s tidak dibaca" % [t, e])
	# hasil bangunan benar-benar masuk gudang
	for k: String in DB.B: for e: String in DB.B[k][10]:
		if not e.begins_with("hasil:"): continue
		awal()
		var no := gedung(k, 1)
		for m: int in orang(DB.B[k][8]): sek.murid.beri_tugas(m, "b:%d" % no)
		var barang := e.trim_prefix("hasil:")
		var ada: int = sek.kas.gudang(barang)
		sek.bangunan.harian(sek.hari)
		ok(sek.kas.gudang(barang) > ada, "%s tidak menghasilkan %s" % [k, barang])

# ---------- Pohon jurus, senjata, dan obrolan (4.0) ----------
## Buka, lepas, atur ulang, susunan, dan simpan-muat dalam urutan apa pun: poin tidak pernah melebihi jatah, dan melepas satu-satu tidak lebih murah daripada mengatur ulang.
func uji_pohon() -> void:
	var d: RefCounted = gs.dao
	gs.quest = D.misi("bara")
	var jatah: int = d.jatah()
	for i in 3: gs.terap({"set": "buah_dao_1"})
	ok(d.jatah() == jatah + 1, "Dao Fruit yang sama tiga kali memberi %d poin" % (d.jatah() - jatah))
	jatah = d.jatah()
	var semua: Array = d.simpul().keys()
	for i in 1500:
		var uang: int = gs.stones
		var pilih := acak.randi() % 40
		if pilih < 26:
			var bisa: Array = semua.filter(func(id: String) -> bool: return d.boleh(id).ok) if i % 5 == 0 else semua
			if bisa: d.buka(_satu(bisa))
		elif pilih < 34: d.lepas(_satu(semua if pilih < 28 or d.semua_punya().is_empty() else d.semua_punya().keys()))
		elif pilih < 36: d.terapkan(_satu(d.susunan()).id)
		elif pilih < 37: d.atur_ulang()
		else:
			gs.hp = 1.0
			var dulu: Dictionary = d.semua_punya().duplicate()
			ok(gs.save_game() and gs.load_game() and d.semua_punya() == dulu, "simpan-muat mengubah pohon")
			gs.playing = false
		var pakai := 0
		for id: String in d.semua_punya(): pakai += d.harga(id) * d.punya(id)
		if pakai != d.terpakai() or pakai > jatah or d.jatah() != jatah or gs.stones > uang: return ok(false, "langkah %d: terpakai %d (tercatat %d) dari %d, uang %d jadi %d" % [i, pakai, d.terpakai(), jatah, uang, gs.stones])
		if gs.stones < 50000: gs.stones = 100000
	d.atur_ulang()
	d.terapkan("mountain")
	var ongkos: int = d.ongkos_ulang()
	ok(ongkos > 0, "atur ulang sesudah bab 3 berbayar")
	gs.stones = 0
	ok(not d.atur_ulang() and d.terpakai() > 0, "atur ulang tanpa uang")
	gs.stones = 1000000
	while not d.semua_punya().is_empty():
		var ujung: Array = d.semua_punya().keys().filter(func(id: String) -> bool: return d.boleh_lepas(id).ok)
		if ujung.is_empty(): return ok(false, "tidak ada simpul yang bisa dilepas")
		d.lepas(ujung[0])
	ok(1000000 - gs.stones >= ongkos, "melepas satu-satu cuma %d, atur ulang %d" % [1000000 - gs.stones, ongkos])
	# darah dan Qi dari simpul tidak tertinggal sesudah simpulnya dilepas
	d.terapkan("mountain")
	ok(gs.max_hp() > 100.0 * pow(1.2, gs.stage), "susunan tanah menambah darah")
	gs.hp = gs.max_hp(); gs.qi = gs.max_qi()
	d.atur_ulang()
	ok(gs.hp <= gs.max_hp() and gs.qi <= gs.max_qi(), "sesudah atur ulang darah %.0f dari %.0f" % [gs.hp, gs.max_hp()])

## Memakai, menukar, melepas, memberi ke murid, dan memuat ulang: jumlah barang tetap.
func uji_senjata() -> void:
	var a: Array = D.Senjata.AWALAN.keys()
	for x: String in a: gs.add_item(x + "1", 1); gs.add_item(x + "2", 1)
	var no: int = orang(1)[0]
	var hitung := func() -> int: return semua_barang() + gs.alat.values().filter(func(x: String) -> bool: return x != "").size()
	var n: int = hitung.call()
	for i in 600:
		var id: String = _satu(a) + str(acak.randi_range(1, 2))
		match acak.randi() % 6:
			0, 1: gs.pakai_alat(id)
			2: gs.tukar_senjata()
			3: gs.lepas_alat(_satu(["senjata", "siaga"]))
			4: sek.murid.beri_barang(no, id)
			5: if i % 5 == 0: ok(gs.save_game() and gs.load_game(), "simpan-muat"); gs.playing = false
		if hitung.call() != n: return ok(false, "langkah %d (%s): %d barang jadi %d, %s" % [i, id, n, hitung.call(), gs.alat])
	# tiap jenis dijual di suatu kota, dan stok lama yang tidak lagi didagangkan dibuang saat dimuat
	var p: RefCounted = sek.pasar
	var kota: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))
	for x: String in a: ok(kota.any(func(k: String) -> bool: return p.target(k, x + "1") > 0), x + " tidak dijual di kota mana pun")
	var asing: Array = a.filter(func(x: String) -> bool: return p.target("w73", x + "1") == 0)
	ok(not asing.is_empty(), "w73 menjual semua jenis senjata")
	p.s.stok.w73 = {asing[0] + "1": 5, "herb": 3}
	pulihkan(foto())
	ok(not p.s.stok.w73.has(asing[0] + "1") and p.s.stok.w73.get("herb") == 3, "stok lama: %s" % p.s.stok.w73)

## Ucapan yang bisa diulang kapan saja tidak boleh memberi apa pun; hadiah hanya di adegan yang sekali jalan.
func uji_obrolan() -> void:
	for q: Dictionary in D.QUESTS + D.SIDE.values(): _tanpa_hadiah(q.say, "say " + q.id if q.has("id") else "say " + str(q.title))
	for id: String in D.SIDE: _tanpa_hadiah(D.SIDE[id].tawar, "tawar " + id)
	for id: String in D.NPCS: _tanpa_hadiah(D.NPCS[id].get("obrol", []), "obrol " + id)
func _tanpa_hadiah(x: Variant, di: String) -> void:
	if x is Array: for y: Variant in x: _tanpa_hadiah(y, di)
	elif x is Dictionary:
		for k: Variant in x:
			var aman: bool = k is String and k == "sekte" and x[k] is Dictionary and x[k].keys().all(func(e: String) -> bool: return e in ["serbuan_pulau", "murid_tokoh", "anak_angkat"])      # serbuan ulang memang boleh; tokoh yang sama ditolak murid.gd; mengangkat anak hilang begitu ada anak
			ok(aman or not (k is String and k in ["beri", "hati", "sekte"] and x[k] is Dictionary), "%s bisa diulang dan memberi %s" % [di, x[k]])
			_tanpa_hadiah(x[k], di)
