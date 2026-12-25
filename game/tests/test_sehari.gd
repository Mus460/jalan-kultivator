extends SceneTree
## Satu hari Sekte gabungan dengan 300 murid, sekte besar, dan sepertiga benua. ./run.sh headless -s res://tests/test_sehari.gd [-- --pengurus]
const BATAS := 8.0      # ms, nilai tengah sehari: proses lain di laptop hanya bisa memperlambat
var GS: Node
var S: Node
func _init() -> void: _jalan.call_deferred()

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_sehari.json"
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	GS.quest = GS.D.QUESTS.size()
	GS.stage = 60
	S.berdiri = true
	S.hari = 100
	root.get_node("World").day = 100
	var DB: Dictionary = S.bangunan.D.B
	for id: String in DB: S.bangunan.s.b.append({"no": S.bangunan.s.b.size() + 1, "id": id, "x": 0, "y": 0, "lv": mini(8, DB[id][4]) if DB[id][4] is int else 5, "sisa": 0, "rusak": 0.0, "pindah": false})
	S.bangunan.s.no = 900
	S.bangunan._lupa()
	S.kas.masuk(50_000_000, "cerita")
	S.kas.simpan_barang("beras", 5000)
	var luar: Array = S.wilayah.milik("").slice(0, 15)
	for w: String in luar: S.wilayah.ganti_pemilik(w, "kita", "cerita")
	_isi()
	S.murid.isi_otomatis()
	S.perang.tambah(500)
	S.dewa.s.pengikut = 5000
	if "--pengurus" in OS.get_cmdline_user_args():
		S.pengurus.s.besar = true
		S.pengurus.nyalakan(true)
	await create_timer(8.0).timeout      # suara disusun di belakang layar sesudah permainan dibuka dan ikut memakan waktu
	var lama := {}
	var total := []
	const HARI := 96
	const PANAS := 40
	for i in HARI + PANAS:
		S.hari += 1
		root.get_node("World").day = S.hari
		if i == PANAS:      # sebelum itu hampir semua murid sedang mengejar ranah gurunya; hari biasa sesudahnya
			total.sort()
			print("masa mengejar ranah: nilai tengah %.2f ms" % total[PANAS / 2])
			lama.clear()
			total.clear()
		_isi()
		for w: String in luar:
			if S.wilayah.pemilik(w) != "kita": S.wilayah.ganti_pemilik(w, "kita", "cerita")
			S.wilayah.s.w[w].resah = minf(30.0, S.wilayah.s.w[w].resah)      # daerah yang terurus; kalau tidak, semuanya memberontak tiap hari
		var sehari := 0.0
		for k: String in S.URUTAN:
			var t := Time.get_ticks_usec()
			S.get(k).harian(S.hari)
			var u := (Time.get_ticks_usec() - t) / 1000.0
			lama.get_or_add(k, []).append(u)
			sehari += u
		total.append(sehari)
	for k: String in lama:
		lama[k].sort()
		print("  %-10s %.3f ms, terberat %.2f" % [k, lama[k][HARI / 2], lama[k][-1]])
	if "--rinci" in OS.get_cmdline_user_args(): _rinci()
	total.sort()
	var r: float = total[HARI / 2]
	print("%d murid, %d daerah: nilai tengah %.2f ms sehari, terberat %.2f ms" % [S.murid.jumlah(), S.wilayah.milik("kita").size(), r, total[-1]])
	var batas := BATAS * 5 if "--pengurus" in OS.get_cmdline_user_args() else BATAS      # kerja pengurus dicicil satu bidang per bingkai
	print("LULUS" if r < batas else "GAGAL: lebih dari %.0f ms" % batas)
	quit(0 if r < batas else 1)

## Yang pergi atau gugur diganti di luar hitungan waktu, supaya bebannya tetap 300 murid.
func _isi() -> void:
	for i in 300 - S.murid.jumlah(): S.murid.masukkan(S.murid.buat({"tahap": 5 + i % 45, "lahir": S.hari - 24 * (18 + i % 30), "asal": "petani"}))

## Bagian terberat faksi dan murid satu per satu, dalam mikrodetik.
func _rinci() -> void:
	var fk: RefCounted = S.faksi
	var peta := {}
	for w: String in S.wilayah.s.w: peta.get_or_add(S.wilayah.pemilik(w), []).append(w)
	var ids: Array = fk.daftar()
	var uji := {"ekonomi": func() -> void: for x: String in ids: fk._ekonomi(x, peta.get(x, [])),
		"giliran": func() -> void: for x: String in ids: fk._giliran(x, peta.get(x, []), peta),
		"dekat": func() -> void: for x: String in ids: fk._dekat(peta.get(x, []), peta.get(ids[0], [])),
		"ke_kita": func() -> void: for x: String in ids: fk._ke_kita(x, peta.get(x, []), ["w63"]),
		"daya_kita": func() -> void: fk.daya_kita(),
		"jaga": func() -> void: for x: String in ids: if peta.has(x): fk.jaga(peta[x][0]),
		"perang_ai": func() -> void: fk._perang_ai(S.hari)}
	for n: String in ["_rapikan_tugas", "_konteks", "_kejadian_kecil", "_isi_papan"]: uji[n] = Callable(S.murid, n)
	uji["murid.harian"] = func() -> void: S.murid.harian(S.hari)
	uji["_makan"] = S.murid._makan_dan_gaji
	uji["_laju"] = func() -> void:
		var k: Dictionary = S.murid._konteks()
		for m: Dictionary in S.murid.s.murid: S.murid._laju(m, S.murid._wk[m.no], k, "b")
	uji["emit"] = func() -> void: root.get_node("Bus").sekte_berubah.emit()
	for n: String in ["_rawat", "_panen"]: uji[n] = Callable(S.bangunan, n)
	uji["janji"] = func() -> void: for x: String in ids: fk._janji(x, S.hari)
	uji["_gerbang"] = func() -> void: S.murid._gerbang(S.hari)
	uji["wilayah._terima_hasil"] = S.wilayah._terima_hasil
	var kita: Array = S.wilayah.milik("kita")
	uji["wilayah.harian"] = func() -> void: S.wilayah.harian(S.hari)
	uji["murid_di"] = func() -> void:
		S.wilayah._jaga.clear()
		S.wilayah.murid_di(kita[1])
	uji["_suasana kita"] = func() -> void: for x: String in kita: if x != "w63": S.wilayah._suasana(x, 0)
	uji["batas"] = func() -> void: for x: String in kita: S.wilayah.batas()
	uji["ketertiban"] = func() -> void: for x: String in kita: S.wilayah.ketertiban(x)
	for n: String in uji:
		var c := 1e9
		for i in 9:
			S.murid._lupa()
			var t := Time.get_ticks_usec()
			uji[n].call()
			c = minf(c, Time.get_ticks_usec() - t)
		print("    %s %d us" % [n, c])
