extends SceneTree
## ./run.sh headless -s res://tests/uji_model.gd      Model uang sehari tiap bab dengan modul sungguhan: tidak ada sumber yang menenggelamkan yang lain, dan sekte wajar tidak seret.
## Anggapan: sehari = 12 menit; 30 siluman; dua sesi lapak barang sendiri; satu daerah satu tingkat di bawah tahapnya.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Bangun := preload("res://logic/sekte/data/bangunan.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const BURU := 30
const MENIT := {9: 39.0, 10: 170.0, 11: 235.0, 12: 340.0, 13: 200.0, 14: 63.0, 15: 170.0, 16: 50.0, 17: 250.0, 18: 85.0, 19: 260.0, 20: 40.0}      # lama main menurut kemajuan/g3_main_*.md
## bab -> tahap, daerah tempat berburu, murid [banyak, tahap], daerah luar, kemajuannya, prajurit, bangunan {id: [banyak, tingkat]}
const SEKTE := {
	9: [24, "w82", [3, 2], [], 0, 0, {"aula": [1, 1], "asrama": [1, 1]}],
	12: [33, "w74", [12, 8], ["w73", "w82"], 5, 25, {"aula": [1, 3], "asrama": [2, 2], "sawah": [1, 2], "kebun": [1, 2], "pasar": [1, 2], "gudang": [1, 2], "penggergajian": [1, 1], "aula_misi": [1, 1], "klinik": [1, 1], "leluhur": [1, 1], "barak": [1, 1], "dermaga": [1, 1], "dapur": [1, 1]}],
	15: [48, "w81", [30, 18], ["w73", "w83", "w82", "w72", "w74", "w62"], 5, 80, {"aula": [1, 5], "asrama": [3, 3], "sawah": [2, 3], "kebun": [2, 3], "pasar": [2, 3], "gudang": [2, 3], "penggergajian": [1, 2], "tambang": [1, 2], "alkimia": [1, 3], "tenun": [1, 3], "aula_misi": [1, 3], "klinik": [1, 3], "leluhur": [1, 3], "barak": [1, 3], "dermaga": [1, 3], "dapur": [1, 3], "sekolah": [1, 1], "rumah_ketua": [1, 3], "meditasi": [2, 3], "arena": [1, 3], "tembok": [1, 4], "kedai_teh": [1, 2], "pustaka": [1, 2]}],
	17: [60, "w34", [45, 26], ["w73", "w83", "w82", "w72", "w74", "w62", "w53", "w81", "w76"], 6, 150, {"aula": [1, 6], "asrama": [4, 4], "sawah": [3, 4], "kebun": [2, 4], "pasar": [2, 4], "gudang": [3, 4], "penggergajian": [1, 3], "tambang": [1, 3], "alkimia": [1, 5], "tempa": [1, 5], "tenun": [1, 4], "aula_misi": [1, 4], "klinik": [1, 4], "leluhur": [1, 4], "barak": [2, 4], "dermaga": [1, 4], "dapur": [1, 4], "sekolah": [1, 2], "rumah_ketua": [1, 3], "meditasi": [3, 4], "arena": [1, 4], "tembok": [1, 5], "kedai_teh": [2, 3], "penginapan": [1, 4], "pustaka": [1, 4], "menara": [2, 3], "perbendaharaan": [1, 4]}],
	20: [81, "w06", [80, 40], ["w73", "w83", "w82", "w72", "w74", "w62", "w53", "w81", "w76", "w75", "w65", "w43", "w71", "w61"], 8, 300, {"aula": [1, 8], "asrama": [6, 6], "sawah": [5, 5], "kebun": [3, 6], "pasar": [3, 6], "gudang": [4, 6], "penggergajian": [2, 5], "tambang": [2, 5], "alkimia": [2, 7], "tempa": [2, 7], "tenun": [1, 6], "aula_misi": [1, 6], "klinik": [1, 6], "leluhur": [1, 6], "barak": [3, 6], "dermaga": [1, 6], "dapur": [2, 6], "sekolah": [1, 4], "rumah_ketua": [1, 5], "meditasi": [4, 6], "arena": [2, 6], "tembok": [1, 7], "kedai_teh": [3, 5], "penginapan": [2, 6], "pustaka": [2, 6], "menara": [4, 5], "perbendaharaan": [1, 6], "urat_roh": [1, 6], "formasi": [1, 5], "kuil_dewa": [1, 3], "paviliun_tamu": [1, 5], "kandang": [2, 5], "patung": [1, 2]}],
}
var D: GDScript
var gs: Node
var sek: Node
var fails := 0
func ok(c: bool, what: String) -> void:
	if c: return
	fails += 1
	printerr("GAGAL: ", what)

func _initialize() -> void: run.call_deferred()
func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	sek = root.get_node("/root/Sekte")
	D = load("res://logic/data.gd")
	sek.set_process(false)
	gs.save_path = "user://save_uji_model_%d.json" % OS.get_process_id()
	for bab: int in SEKTE: _bab(bab)
	print("LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

## Batu dan nilai jual jarahan satu siluman biasa di daerah ini, rumus actors/enemies.gd drop_loot.
func _buru(w: String, lv: int) -> Array:
	var tk := Wil.tingkat(w)
	var inti: String = "core%d" % load("res://actors/enemies.gd").INTI[tk]
	return [5.0 * (1.0 + lv * 0.22), 0.1 * 180 + 0.08 * Barang.harga(inti) + minf(0.8, 0.15 + lv * 0.012) * 40]

func _bab(bab: int) -> void:
	var x: Array = SEKTE[bab]
	gs.new_game("api", 11)
	gs.playing = false
	gs.stage = x[0]
	gs.bendera.benua = true
	gs.quest = range(D.QUESTS.size()).filter(func(i: int) -> bool: return D.QUESTS[i].bab == bab)[0]
	sek.berdiri = true
	sek.hari = 40
	var b: RefCounted = sek.bangunan
	for id: String in x[6]: for i in x[6][id][0]:
		b.s.b.append({"no": b.s.no, "id": id, "x": 2 + b.s.no % 18 * 13, "y": 2 + b.s.no / 18 * 9, "lv": x[6][id][1], "sisa": 0, "rusak": 0.0, "pindah": false})
		b.s.no += 1
	b._lupa()
	for i in x[2][0]: sek.murid.masukkan(sek.murid.buat({"tahap": x[2][1], "lahir": sek.hari - 480, "asal": "petani", "pangkat": "inti" if i < x[2][0] / 12 else "dalam" if i < x[2][0] / 3 else "luar"}))
	for w: String in x[3]:
		sek.wilayah.ganti_pemilik(w, "kita", "cerita")
		sek.wilayah.s.w[w].merge({"kemajuan": x[4], "resah": 5.0, "pajak": 1}, true)
	sek.perang.s.prajurit = x[5]
	b._lupa()
	var tugas: int = sek.murid.isi_otomatis()
	b._lupa()
	var m := {}
	var buru := _buru(x[1], x[0])
	m["buru batu"] = buru[0] * BURU
	m["buru barang"] = buru[1] * BURU
	var hadiah := 0.0
	for q: Dictionary in D.QUESTS: if q.bab == bab: hadiah += q.reward.get("stone", 0)
	m["cerita"] = hadiah / maxf(1.0, MENIT[bab] / 12.0)
	# lapak: dua sesi di kota terbaik yang terjangkau, nama dagang sedang; batasnya uang pembeli
	var kota: Array = sek.lapak.KOTA.filter(func(k: String) -> bool: return Wil.TK_LV[Wil.tingkat(k)] <= x[0] + 3)
	kota.sort_custom(func(a: String, c: String) -> bool: return sek.lapak.jatah(a) > sek.lapak.jatah(c))
	m["lapak penuh"] = 0.8 * 0.6 * (sek.lapak.jatah(kota[0]) + sek.lapak.jatah(kota[mini(1, kota.size() - 1)]))
	m["grosir penuh"] = float(sek.pasar.kas_penuh(kota[0]) + sek.pasar.kas_penuh(kota[mini(1, kota.size() - 1)]))
	m["kios"] = sek.bangunan.efek("pendatang") * 8.0 * sek.pasar._skala() * 0.9 if b.efek("kios") >= 1.0 else 0.0
	var daerah := 0.0
	var urus := 0.0
	for w: String in sek.wilayah.milik("kita"):
		daerah += sek.wilayah.hasil_batu(w)
		urus += sek.wilayah.ongkos(w)
	m["daerah"] = daerah
	var panen := 0.0
	for e: String in b._efek(): if e.begins_with("hasil:"): panen += b._efek()[e] * Barang.harga(e.substr(6)) * 0.8
	for w: String in sek.wilayah.milik("kita"): for h: String in sek.wilayah.hasil_harian(w).barang: panen += sek.wilayah.hasil_harian(w).barang[h] * Barang.harga(h) * 0.8
	m["panen"] = panen
	var tenaga: float = b.efek("racik") + b.efek("tempa") + b.efek("tenun")
	m["bengkel"] = tenaga * 60.0 * 4.0 * 0.35      # tenaga 60 x (tk+1) nilai jual, sepertiganya untung
	var misi := 0.0
	for i in 40:
		sek.murid.s.papan = []
		var p: Array = sek.murid.papan_misi()
		var nilai: Array = p.map(func(q: Dictionary) -> float: return (q.stone + q.barang.keys().reduce(func(n: float, id: String) -> float: return n + 0.8 * Barang.harga(id) * q.barang[id], 0.0)) / q.lama)
		nilai.sort()
		misi += nilai[nilai.size() / 2] * 0.7 / 40.0
	m["misi murid"] = misi * sek.murid.regu()
	var kar := {"untung": 0, "hari": 1}
	for k: String in sek.lapak.KOTA:
		var t := _karavan(k)
		if float(t.untung) / t.hari > float(kar.untung) / kar.hari: kar = t
	m["karavan"] = float(kar.untung) / kar.hari * sek.pasar.karavan_maks()
	var k := {"gaji": float(sek.murid.biaya_harian().gaji), "pangan": sek.murid.biaya_harian().porsi * 4.0, "rawat": float(b.perawatan()), "urus": urus, "prajurit": float(sek.perang.upah_harian())}
	print("bab %d tahap %d, %d petugas, murid %d/%d" % [bab, x[0], tugas, sek.murid.jumlah(), sek.murid.tempat()])
	for d: Dictionary in [m, k]: print("   ", ", ".join(d.keys().map(func(a: String) -> String: return "%s %d" % [a, d[a]])), "  = %d" % d.values().reduce(func(a: float, c: float) -> float: return a + c, 0.0))
	# aktif = berburu dan berjualan hasilnya; batas lapak hanya tercapai kalau barangnya ada, jadi yang dihitung bukan itu
	var diam: float = m.kios + m.daerah + m.panen + m.bengkel + m["misi murid"] + m.karavan
	var ongkos: float = k.values().reduce(func(a: float, c: float) -> float: return a + c, 0.0)
	var bersih: float = diam - ongkos + m["buru batu"] + m["buru barang"]
	var naik := 0      # bab 20 sengaja panjang: uang sesudah tamat tetap ada tujuannya
	for id: String in x[6]: naik += Bangun.biaya(id, x[6][id][1] + 1).stone * x[6][id][0]
	print("    sekte tanpa dijaga %d, bersih dengan berburu %d sehari; menaikkan semua bangunan setingkat %d = %.1f hari" % [diam - ongkos, bersih, naik, naik / bersih])
	ok(bersih > 0.0 and (bab == 9 or diam > ongkos), "bab %d: sekte wajar malah nombok %d sehari" % [bab, diam - ongkos])
	ok(naik / bersih > 0.5 and naik / bersih < 90.0, "bab %d: uang %s" % [bab, "tidak ada gunanya" if naik < bersih else "terlalu seret"])
	for a: String in ["kios", "daerah", "panen", "misi murid", "karavan"]: ok(m[a] < 0.6 * (diam + m["buru batu"] + m["buru barang"]), "bab %d: %s mengalahkan semua yang lain" % [bab, a])

## Muatan campuran yang diisi lima puluh sekali dengan barang yang paling menambah untung.
func _karavan(kota: String) -> Dictionary:
	var isi := {}
	var baik := {"untung": -99999, "hari": 1, "hasil": 0, "biaya": 0, "risiko": 0.0}
	for langkah in 4:
		var pilih := ""
		for id: String in sek.pasar.barang(kota):
			var coba := isi.duplicate()
			coba[id] = coba.get(id, 0) + (50 if Barang.harga(id) < 400 else 3)
			var t: Dictionary = sek.pasar.perkiraan(kota, coba)
			if t.why == "" and t.untung > baik.untung:
				baik = t.merged({"kota": kota})
				pilih = id
		if pilih == "": break
		isi[pilih] = isi.get(pilih, 0) + (50 if Barang.harga(pilih) < 400 else 3)
	return baik.merged({"isi": isi})
