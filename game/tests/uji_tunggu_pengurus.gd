extends SceneTree
## Hasil kerja pengurus di layar Tunggu, dan petunjuk sekali tampil bahwa Pengurus ada.
## WAKTU=115 ./run.sh headless -s res://tests/uji_tunggu_pengurus.gd ; dengan `win` dan `-- --dir=C:/x` juga menyimpan gambar.
var gagal := 0
var dir := ""

func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func foto(nama: String) -> void:
	for i in 4: await process_frame
	if dir != "": root.get_texture().get_image().save_png("%s/%s.png" % [dir, nama])

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	await process_frame
	var GS := root.get_node("GS")
	var W := root.get_node("World")
	var S := root.get_node("Sekte")
	var P: RefCounted = S.pengurus
	GS.save_path = "user://save_uji_tunggu_pengurus.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.quest = GS.D.QUESTS.size(); GS.stage = 32
	GS.bendera.merge({"benua": true, "tamat": true, "tamat_dilihat": true, "tamat2": true, "tamat2_dilihat": true, "kenalan_pohon": true, "kenalan_siaga": true, "kenalan_agung": true, "kenalan_peta_benua": true, "kenalan_sekte": true, "kenalan_dermaga": true})
	GS.bendera.erase("kenalan_pengurus")
	S.set_process(false)
	S.berdiri = true
	S.hari = 12; W.day = 12; W.tod = 0.42
	main.pergi("w63")
	for i in 20: await process_frame
	var ui: Node = main.ui
	ui.playing = true
	ui.cfg.petunjuk = true
	ui.open("sekte")
	ui.close()
	var pl: Node2D = get_first_node_in_group("player")
	var liar: Node = main.root.get_node_or_null("Entities/Enemies")
	if liar: liar.auto = false
	for e in get_nodes_in_group("enemies"): e.free()
	var H: Control = ui.hud.hint
	var pilih := func() -> String: pl._calm = 99.0; GS.hp = GS.max_hp(); return H._pick(pl)

	S.murid.s.murid.clear()
	for i in 4: S.murid.masukkan(S.murid.buat({"tahap": 6, "lahir": S.hari - 24 * 25}))
	ok(pilih.call() != "pengurus", "empat murid: belum ada petunjuk (%s)" % pilih.call())
	S.murid.masukkan(S.murid.buat({"tahap": 6, "lahir": S.hari - 24 * 25}))
	ok(pilih.call() == "pengurus", "lima murid: petunjuk pengurus (%s)" % pilih.call())
	H._show("pengurus", pl)
	await process_frame
	ok(H.box.visible and H.box.get_global_rect().size.x < root.get_visible_rect().size.x, "petunjuk muat di layar")
	await foto("petunjuk")
	P.s.nyala = true
	ok(pilih.call() != "pengurus", "sudah menyala: tidak perlu petunjuk")
	P.s.nyala = false
	ui.open("pengurus", null, "sekte")
	for i in 3: await process_frame
	ui.back = ""; ui.close()
	ok(pilih.call() != "pengurus", "sekali dibuka, petunjuknya tidak kembali")
	GS.bendera.erase("kenalan_pengurus")
	H._lama.clear()
	var kali := 0
	while pilih.call() == "pengurus" and kali < 999: kali += 1
	ok(kali > 100 and kali < 999, "diabaikan: hilang sendiri (%d kali)" % kali)

	# mati: layar hasil tidak menyebut pengurus
	var teks := func() -> String: return "\n".join(ui.panel.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	var tombol := func(awal: String) -> Button:
		for b: Button in ui.panel.find_children("*", "Button", true, false): if b.text.begins_with(awal): return b
		return null
	S.kas.masuk(50000, "cerita"); S.kas.simpan_barang("beras", 200)
	var hasil := func(n: int) -> Dictionary:
		var h := {"awal": W.day, "kas": S.kas.isi(), "bekal": S.kas.bekal()}
		return S.tunggu(n).merged(h)
	ui.open("tunggu", hasil.call(1), "sekte")
	ok(not "Pengurus" in teks.call() and tombol.call("Laporan") == null and tombol.call("Lihat") == null, "pengurus mati: tidak disebut")
	# menyala dan sungguh bekerja
	P.nyalakan(true)
	var h: Dictionary = hasil.call(2)
	var L: Array = P.laporan(h.awal + 1)
	ui.open("tunggu", h, "sekte")
	ok(not L.is_empty() and L.size() == P.laporan().size(), "pengurus bekerja selama menunggu (%d)" % L.size())
	ok("%d pekerjaan" % L.size() in teks.call(), "jumlah pekerjaan tampil")
	ok(P.bidang(L[0].b).NAMA + " %d" % L.filter(func(x: Dictionary) -> bool: return x.b == L[0].b).size() in teks.call(), "jumlah tiap bidang tampil")
	await foto("hasil")
	# usulan
	P.s.usul = [{"no": 99, "b": "gerbang", "aksi": {"j": "terima", "no": 1}, "t": "Terima calon", "biaya": 0, "hari": S.hari}]
	ui.open("tunggu", h, "sekte")
	ok("1 usulan menunggu jawabanmu" in teks.call(), "jumlah usulan tampil")
	await foto("hasil_usulan")
	var layar := root.get_visible_rect()
	for b: Button in ui.panel.find_children("*", "Button", true, false): ok(layar.encloses(b.get_global_rect()), "tombol '%s' di dalam layar" % b.text)
	tombol.call("Lihat 1 usulan").pressed.emit()
	ok(ui.kind == "pengurus" and ui.panel.bagian == "usulan", "tombolnya membuka daftar usulan")
	ui.close()
	ok(ui.kind == "tunggu" and ui.panel.arg is Dictionary, "Esc kembali ke hasil menunggu")
	for f: String in ["", ".bak", ".tmp"]: if FileAccess.file_exists(GS.save_path + f): DirAccess.remove_absolute(GS.save_path + f)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(1 if gagal else 0)
