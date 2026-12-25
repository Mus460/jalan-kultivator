extends SceneTree
## Simpanan: ukuran dan lamanya dengan sekte besar, berkas rusak pulih dari .bak, dan simpanan buatan kode v2.5.0 (simpanan_v25.json, 55 buah: tiap misi bab 1 sampai 8 dan sesudah tamat) serta v3.3.0 (simpanan_v33.json, 30 buah: awal dan akhir tiap bab 1 sampai 9, awal bab 10 sampai 20, tamat) tetap jalan, dengan bekal 4.0 yang wajar.
## ./run.sh headless -s res://tests/uji_simpan.gd
class Watch extends Logger:
	var found: Array[String] = []
	func _log_error(fn: String, file: String, line: int, code: String, why: String, _n: bool, kind: int, _bt: Array[ScriptBacktrace]) -> void:
		if kind != ERROR_TYPE_WARNING: found.append("%s:%d %s %s %s" % [file, line, fn, code, why])
var log_ := Watch.new()
var gagal := 0
var GS: Node
var S: Node
var W: Node
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)
func tulis(path: String, isi: String) -> void: FileAccess.open(path, FileAccess.WRITE).store_string(isi)
func ms(t: int) -> float: return (Time.get_ticks_usec() - t) / 1000.0

func _initialize() -> void:
	OS.add_logger(log_)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	GS.save_path = "user://save_uji_simpan_%d.json" % OS.get_process_id()
	_besar()
	for v in ["25", "33"]: await _lama(v)
	_bersih()
	ok(log_.found.is_empty(), "tanpa galat skrip %s" % [log_.found.slice(0, 5)])
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))
func _bersih() -> void: for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
func _salinan(v: String) -> String: return GS.save_path.trim_suffix(".json") + "_v%s.%s.json" % [v[0], v[1]]

func _besar() -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	GS.quest = GS.D.QUESTS.size() - 1
	GS.stage = 60
	S.berdiri = true
	S.hari = 100
	W.day = 100
	S.kas.masuk(50_000_000, "cerita")
	S.murid.s.murid.clear()
	for i in 300: S.murid.masukkan(S.murid.buat({"tahap": 5 + i % 45, "asal": "petani"}))
	S.perang.tambah(500)
	for h in 60: W.day += 1; S.hari += 1; S._satu_hari()
	for i in 300 - S.murid.jumlah(): S.murid.masukkan(S.murid.buat({"tahap": 5 + i % 45, "asal": "petani"}))
	for m: Dictionary in S.murid.semua(): while m.riwayat.size() < 24: S.murid.tulis(m.no, "Pulang dari misi dengan sepatu yang tinggal sebelah.")      # hidup lama: riwayatnya penuh
	# hari yang baru separuh dihitung harus tuntas di simpanan
	W.day += 1
	S._process(0.0)
	ok(S._antre.size() == S.URUTAN.size() - 1, "satu modul per bingkai")
	GS.save_game()
	ok(S._antre.is_empty() and S.hari == W.day, "menyimpan menuntaskan hari")
	var simpan := []
	for i in 5:
		var t := Time.get_ticks_usec()
		ok(GS.save_game(), "menyimpan")
		simpan.append(ms(t))
	simpan.sort()
	var data: Dictionary = S.simpan()
	var t0 := Time.get_ticks_usec()
	JSON.stringify(data)
	print("  JSON.stringify %.1f ms" % ms(t0))
	t0 = Time.get_ticks_usec()
	GS._read(GS.save_path)
	print("  baca balik %.1f ms" % ms(t0))
	t0 = Time.get_ticks_usec()
	GS.save_nanti()
	var mulai := ms(t0)
	GS.stones += 7      # yang berubah sesudahnya tidak ikut tertulis dan tidak merusaknya
	GS._tunggu_tulis()
	ok(mulai < 16.0, "simpan otomatis menahan layar %.1f ms" % mulai)
	ok(int(GS._read(GS.save_path).stones) == GS.stones - 7 and not FileAccess.file_exists(GS.save_path + ".tmp"), "simpan otomatis utuh")
	var isi := FileAccess.get_file_as_string(GS.save_path)
	var t := Time.get_ticks_usec()
	ok(GS.load_game(), "memuat")
	print("%d murid hidup, %d almarhum, hari %d: %.0f KB, menyimpan %.1f ms (terlama %.1f), memuat %.1f ms" % [S.murid.jumlah(), S.murid.almarhum().size(), S.hari, isi.length() / 1024.0, simpan[2], simpan[-1], ms(t)])
	var foto := JSON.stringify(S.simpan(), "", true, true)
	ok(S.periksa().filter(func(x: String) -> bool: return not x.begins_with("bangunan")).is_empty(), "sekte utuh sesudah dimuat")
	# terpotong di mana pun (listrik mati), kosong, sampah: kembali ke .bak
	for rusak: String in [isi.left(isi.length() / 2), isi.left(isi.length() - 1), isi.left(10), "", "null", "[]", "{}", isi.replace("\"stage\":", "\"stagx\":")]:
		tulis(GS.save_path + ".bak", isi)
		tulis(GS.save_path, rusak)
		GS.new_game("api", 1)
		if not (GS.has_save() and GS.load_game() and GS.stage == 60 and JSON.stringify(S.simpan(), "", true, true) == foto): ok(false, "tidak pulih dari .bak: %d huruf" % rusak.length())
		# menyimpan lagi tidak menimpa cadangan baik dengan yang rusak
		GS.save_game()
		if GS._read(GS.save_path).is_empty() or GS._read(GS.save_path + ".bak").is_empty(): ok(false, "cadangan ikut rusak")
	DirAccess.remove_absolute(GS.save_path)
	ok(GS.has_save() and GS.load_game(), "berkas utama hilang di antara dua penggantian nama")
	tulis(GS.save_path, "{"); tulis(GS.save_path + ".bak", "{")
	ok(not GS.has_save() and not GS.load_game(), "dua-duanya rusak: tidak ada tombol Lanjutkan, tidak macet")

## Bekal 4.0 di simpanan lama: petak jurus sah, poin Dao utuh, senjata dan Dao Fruit dari misi yang sudah lewat, rintis sesuai cerita, dan memuat lagi tidak menggandakannya.
func _wajar(n: String, d: Dictionary) -> void:
	var sebab: Array[String] = []
	if GS.petak.size() != 5 or GS.petak[0] == "" or not GS.petak.all(func(x: String) -> bool: return x == "" or GS.D.SKILLS.has(x)): sebab.append("petak %s" % [GS.petak])
	if GS.dao.terpakai() != 0 or GS.dao.poin() != GS.dao.jatah() or GS.dao.poin() < GS.stage: sebab.append("poin %d dari %d" % [GS.dao.poin(), GS.dao.jatah()])
	for q: Dictionary in GS.D.QUESTS.slice(0, GS.quest):
		for k: String in q.reward: if GS.D.ITEMS.get(k, {}).get("kind", "") == "senjata" and GS.D.Senjata.jenis(k) != "pedang" and not GS.inv.has(k) and not k in GS.alat.values(): sebab.append("tanpa %s" % k)
		if q.id == GS.tunda: continue
		for m in RegEx.create_from_string("buah_dao_\\d+").search_all(str(q.done)): if not GS.bendera.has(m.get_string()): sebab.append("tanpa " + m.get_string())
		if q.type == "sekte" and q.what.begins_with("rintis:") and S.rintis.hitung(q.what) < q.goal: sebab.append("%s belum %d" % [q.what, q.goal])
	sebab.append_array(S.rintis.periksa())
	var dulu := [GS.inv.duplicate(), GS.alat.duplicate(), GS.petak.duplicate(), GS.dao.poin(), S.rintis.s.lv.duplicate()]
	if not (GS.save_game() and GS.load_game()) or dulu != [GS.inv, GS.alat, GS.petak, GS.dao.poin(), S.rintis.s.lv]: sebab.append("berubah sesudah disimpan lagi")
	if not sebab.is_empty(): ok(false, "%s (tahap %d): %s" % [n, d.stage, sebab])
	for x in ["25", "33"]: DirAccess.remove_absolute(_salinan(x))

func _lama(v: String) -> void:
	var semua: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/simpanan_v%s.json" % v))
	var hilang := {}
	for n: String in semua:
		var d: Dictionary = semua[n]
		_bersih()
		tulis(GS.save_path, JSON.stringify(d))
		var c: bool = GS.load_game()
		var id: String = GS._q().get("id", "")
		var harap: String = d.misi if d.misi != "" or v == "33" else GS.D.QUESTS[GS.D.awal_babak_dua()].id
		for k: String in d.inv: if GS.inv.get(k, 0) != d.inv[k]: hilang[k] = GS.inv.get(k, 0)
		c = c and id == harap and GS.stage == d.stage and GS.stones == d.stones and GS.sword == d.sword and GS.peta == d.peta and GS.pasangan == d.pasangan and GS.tunda == d.tunda and W.day == d.day \
			and absf(GS.xp - d.xp) < 0.01 and d.sampingan.keys().all(func(q: String) -> bool: return GS.sampingan.has(q) or GS.D.SIDE[q].npc == "melati") and GS.hp > 0.0 and (v == "33" and S.berdiri == d.babak2.berdiri or v == "25" and not S.berdiri and S.murid.jumlah() == 0)
		if not c: ok(false, "%s: jadi misi %s tahap %d di %s" % [n, id, GS.stage, GS.peta])
		_wajar(n, d)
	ok(hilang.is_empty(), "tidak ada barang yang hilang %s" % hilang)
	ok(semua.size() == {"25": 55, "33": 30}[v], "%d simpanan v%s dimuat" % [semua.size(), v])
	# satu misi tiap bab dan tamat, dijalankan sungguhan
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	var bab := {}
	for n: String in semua:
		var b: int = 0 if semua[n].misi == "" else GS.D.QUESTS[GS.D.misi(semua[n].misi)].bab
		if not bab.has(b) or semua[n].tunda != "": bab[b] = n
	for n: String in bab.values():
		_bersih()
		tulis(GS.save_path, JSON.stringify(semua[n]))
		main.start("", true)
		for i in 90:
			await process_frame
		var di: String = W.peta
		var layar: String = main.ui.kind
		var lagi: bool = GS.save_game() and GS.load_game()
		lagi = lagi and (GS.VERSI == "3.3" and v == "33" or FileAccess.get_file_as_string(_salinan(v)) == JSON.stringify(semua[n]))      # aslinya disalin sebelum ditulis ulang
		DirAccess.remove_absolute(_salinan(v))
		ok(di == semua[n].peta and lagi and get_first_node_in_group("player") != null, "%s dimainkan di %s, layar '%s'" % [n, di, layar])
	main.queue_free()
	await process_frame
