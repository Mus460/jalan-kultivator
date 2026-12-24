extends SceneTree
## Mainkan setiap adegan misi dan kisah sampingan lewat antarmuka sungguhan, dengan setiap cabang pilihan.
## Tiap adegan wajib berakhir, menutup diri, dan melepas jeda. ./run.sh headless --fixed-fps 60 -s res://tests/uji_adegan.gd [-- --only=janji] [--bagian=1/4]
var gagal := 0
var ui: Node
var GS: Node
var D: GDScript
var mainan := 0            # adegan yang dimainkan
var baris := {}            # teks yang sempat tampil

func _init() -> void: _jalan.call_deferred()

func cek(ok: bool, s: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL: ", s)

func _jalan() -> void:
	create_timer(150.0, true, false, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	GS = root.get_node("GS")
	D = load("res://logic/data.gd")
	GS.save_path = "user://save_uji_adegan_%d.json" % OS.get_process_id()
	var hanya := ""
	var bagian := PackedStringArray(["1", "1"])      # supaya satu jalan selesai dalam semenit
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): hanya = a.substr(7)
		if a.begins_with("--bagian="): bagian = a.substr(9).split("/")
	var giliran := func(i: int) -> bool: return i % int(bagian[1]) == int(bagian[0]) - 1
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	ui = main.ui
	ui.cfg_path = "user://settings_uji_adegan.cfg"
	main.start("api", false)
	await process_frame
	GS.set_process(false)          # tidak ada misi otomatis di sela-sela
	for i in D.QUESTS.size():
		var q: Dictionary = D.QUESTS[i]
		if hanya != "" and q.id != hanya or not giliran.call(i): continue
		for orang in ["", "laras", "bayu", "kirana"] + (["lian", "shuo"] if i >= D.awal_babak_dua() else []):      # syarat dalam adegan bergantung pada pasangan dan kedekatan
			await _cabang(q.id, q.npc, q.done, i + 1, orang, true)
		for n in q.say: await _cabang("%s say %s" % [q.id, n], n, q.say[n], i, "", false)
	var ke := 0
	for id in D.SIDE:
		var s: Dictionary = D.SIDE[id]
		ke += 1
		if hanya != "" and id != hanya or not giliran.call(ke): continue
		for b in [["tawar", s.dari], ["say", s.dari], ["done", s.npc]]:
			if not s.get(b[0], []).is_empty(): await _cabang("%s %s" % [id, b[0]], b[1], s[b[0]], D.QUESTS.size() - 1, "", false)
	var luput := 0
	if hanya == "":
		if bagian[0] == "1": await _tawaran()
		for i in D.QUESTS.size(): if giliran.call(i): luput += _luput(D.QUESTS[i].id, D.QUESTS[i].done)      # tiap kalimat terbaca di salah satu jalan
	print("%d adegan dimainkan, %d kalimat tampil, %d tidak pernah tampil" % [mainan, baris.size(), luput])
	print("GAGAL %d" % gagal if gagal else "LULUS")
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(mini(gagal, 1))

func _luput(id: String, l: Array) -> int:
	var n := 0
	for b in l:
		if b is String: b = {"t": b}
		if b.has("t") and not baris.has(b.t):
			n += 1
			print("  tidak tampil di %s: %s" % [id, b.t.left(70)])
		for k in ["isi", "lain"]: if b.has(k): n += _luput(id, b[k])
		for o in b.get("pilih", []): n += _luput(id, o.get("isi", []))
	return n

func _keadaan(misi: int, orang: String, tunda: String) -> void:
	GS.quest = misi
	GS.tunda = tunda
	GS.bendera = {"kenal_laras": true, "kenal_bayu": true, "kenal_kirana": true, "punya_cermin": true, "tamat_dilihat": true, "tamat2_dilihat": true}
	if orang != "": GS.bendera.merge({"maaf_laras": true, "laras_pulang": true, "janji_nadira": true, "akhir_damai": true, "pesan_melati": true})
	var h := 8 if orang != "" else 0
	for k: String in GS.hati: GS.hati[k] = h
	GS.pasangan = orang
	GS.teman = orang

## Telusuri semua urutan pilihan: tiap putaran memilih jalur yang belum pernah diambil.
func _cabang(nama: String, npc: String, lines: Array, misi: int, orang: String, cerita: bool) -> void:
	var antre: Array = [[]]
	while not antre.is_empty():
		var jalur: Array = antre.pop_back()
		_keadaan(misi, orang, nama if cerita else "")
		ui.open("talk", {"id": npc, "lines": lines})
		mainan += 1
		var ke := 0
		var n := 0
		while ui.kind == "talk" and n < 600:
			n += 1
			var p: Control = ui.panel
			if p._memilih:
				var bisa: Array = p._choices.get_children().filter(func(b: Button) -> bool: return not b.disabled)
				cek(not bisa.is_empty(), nama + ": pilihan tanpa jalan keluar")
				if bisa.is_empty(): break
				if ke >= jalur.size():
					for k in range(1, bisa.size()): antre.append(jalur.slice(0, ke) + [k])
					jalur.append(0)
				bisa[jalur[ke]].pressed.emit()
				ke += 1
			elif p._selesai:
				cek(not cerita, nama + ": adegan cerita berhenti di layanan warga")
				p._aksi.get_child(-1).pressed.emit()      # Pamit
			else:
				baris[p._text.text] = true
				p.advance()
		cek(ui.kind == "", "%s [%s] %s: tidak berakhir (kind %s)" % [nama, orang, jalur, ui.kind])
		if cerita: cek(GS.tunda == "", nama + ": tunda tidak dilepas")
		var t := 0
		while paused and t < 60:
			await process_frame
			t += 1
		cek(not paused, "%s %s: permainan tetap terjeda" % [nama, jalur])
		if ui.kind != "":
			ui._drop()
			paused = false

## Tawaran kisah sampingan: menerima mencatatnya, menolak tidak.
func _tawaran() -> void:
	for id in D.SIDE:
		for ambil in [false, true]:
			_keadaan(0, "", "")
			GS.sampingan = {}
			ui.open("talk", {"id": D.SIDE[id].dari, "lines": [{"pilih": [{"t": "Serahkan padaku.", "ambil": id}, {"t": "Nanti dulu."}]}]})
			ui.panel._choices.get_child(0 if ambil else 1).pressed.emit()
			cek(GS.sampingan.has(id) == ambil, "%s: tawaran %s" % [id, "diterima" if ambil else "ditolak"])
			cek(ui.panel._selesai, id + ": tawaran tidak sampai ke pamit")
			ui.close()
			for i in 10: await process_frame
			cek(not paused, id + ": tawaran menjeda permainan")
