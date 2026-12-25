extends SceneTree
## Perjalanan lewat main.tscn: Cloud Boat dipanggil dari peta, pulang ke sekte, jalan otomatis, lari.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_jalan.gd -- --bagian=perahu|layar|jalan|seberang|lari|misi [--dari=0 --sampai=4]
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var gagal := 0
var GS: Node
var W: Node
var Sekte: Node
var main: Node
var J: Node
var pesan: Array[String] = []
func _init() -> void: _mulai.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok: gagal += 1
	print("  ok   " if ok else "GAGAL: ", s)
func arg(k: String, def: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def
func pl() -> Node2D: return get_first_node_in_group("player")
func bingkai(n: int) -> void:
	for k in n:
		paused = false
		await process_frame
func sepi() -> void:
	var m: Node = main.root.get_node("Entities/Enemies")
	m.auto = false
	for e in get_nodes_in_group("enemies"): e.queue_free()
func ke(id: String) -> void:
	main.pergi(id)
	sepi()
	await bingkai(5)
	pl()._calm = 99.0

func _mulai() -> void:
	await process_frame
	GS = root.get_node("GS")
	W = root.get_node("World")
	Sekte = root.get_node("Sekte")
	GS.save_path = "user://save_uji_jalan_%d.json" % OS.get_process_id()
	root.get_node("Bus").toast.connect(func(t: String) -> void: pesan.append(t))
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.ui.pembuka = false
	main.start("api", false)
	J = main.jalan
	GS.stage = 60
	GS.hp = GS.max_hp()
	GS.bendera["benua"] = true
	GS.quest = GS.D.misi("tiga_orang")
	Sekte.berdiri = true
	var b := arg("bagian", "")
	if b == "semua": await _semua()
	for x: String in ["perahu", "layar", "jalan", "seberang", "lari", "misi"]: if b in ["", x]: await call("_layar_peta" if x == "layar" else "_" + x)
	main.queue_free()
	await process_frame
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

func dermaga(lv: int) -> void:
	Sekte.bangunan.s.b = Sekte.bangunan.s.b.filter(func(x: Dictionary) -> bool: return x.id != "dermaga")
	if lv > 0: Sekte.bangunan.s.b.append({"no": 92, "id": "dermaga", "x": 134, "y": 134, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	Sekte.bangunan._lupa()

func layar(id: String) -> void:
	main.ui.berlayar(id)
	await bingkai(12)
	sepi()
	pl()._calm = 99.0

func _perahu() -> void:
	print("sebelum Cloud Dock")
	GS.stones = 5000
	Sekte.bangunan.s.b.append({"no": 91, "id": "aula", "x": 118, "y": 108, "lv": 3, "sisa": 0, "rusak": 0.0, "pindah": false})
	await ke("w72")
	cek("Cloud Dock" in J.tolak_layar("w83"), "tanpa dermaga: " + J.tolak_layar("w83"))
	cek(J.tolak_pulang() == "", "boleh pulang ke sekte")
	main.ui.pulang()
	await bingkai(12)
	sepi()
	cek(W.peta == Wil.RUMAH and GS.stones == 5000, "pulang gratis sampai di rumah")
	cek("rumah" in J.tolak_pulang(), "sudah di rumah: " + J.tolak_pulang())
	await ke("w72")
	cek("besok" in J.tolak_pulang(), "sekali sehari: " + J.tolak_pulang())
	W.day += 1
	cek(J.tolak_pulang() == "", "besoknya bisa lagi")
	print("larangan")
	dermaga(1)
	cek(J.tolak_layar("w83") == "", "dermaga berdiri: bisa ke pelabuhan dari mana saja")
	cek("Kamu sudah di sini" in J.tolak_layar("w72"), "tujuan = tempat sekarang")
	cek("belum pernah" in J.tolak_layar("w06"), "belum pernah: " + J.tolak_layar("w06"))
	GS.tribulation = true
	cek("petir" in J.tolak_layar("w83") and "petir" in J.tolak_pulang(), "tidak saat tribulation")
	GS.tribulation = false
	pl()._calm = 0.0
	cek("bertarung" in J.tolak_layar("w83") and "bertarung" in J.tolak_pulang(), "tidak saat bertarung")
	pl()._calm = 99.0
	Sekte.perang.s.p.append({"no": 1, "wilayah": "w63", "menyerang": false, "faksi": "redkite", "berangkat": 1, "tiba": 1, "tempur": 1, "kita": {"prajurit": 0, "murid": []}, "lawan": {"prajurit": 5, "jago": [], "dp": 20.0}, "cerita": false, "ulang": 0, "panji": false, "bekal": 0, "balik": {}})
	cek("pertempuran" in J.tolak_layar("w83") and "pertempuran" in J.tolak_pulang(), "tidak saat perang")
	Sekte.perang.s.p.clear()
	GS.counts["kunjung_w45"] = 1
	Sekte.samar.s.topeng = "kuli"
	cek(J.tolak_layar("w45") == "", "menyamar ke kota yang tidak memusuhi: boleh")
	Sekte.faksi.s.f[Sekte.wilayah.pemilik("w45")].status = "perang"
	cek("penyamaran" in J.tolak_layar("w45"), "menyamar ke kota musuh: " + J.tolak_layar("w45"))
	Sekte.samar.s.topeng = ""
	GS.stones = 3
	cek("Ongkos" in J.tolak_layar("w83"), "uang kurang: " + J.tolak_layar("w83"))
	GS.stones = 5000
	print("ongkos dan waktu")
	var dekat: Dictionary = J.biaya("w63", "w73")
	var jauh: Dictionary = J.biaya("w63", "w03")
	cek(dekat.batu > 0 and jauh.batu > dekat.batu and jauh.jam > dekat.jam, "makin jauh makin mahal dan lama: %s %s" % [dekat, jauh])
	cek(J.biaya("embun", "w83").batu == 0 and J.biaya("w83", "embun").batu == 0, "pulau lama dan pelabuhan gratis")
	cek(J.biaya("embun", "w63") == J.biaya("w83", "w63"), "lewat pulau lama tidak lebih murah")
	dermaga(6)
	cek(J.biaya("w63", "w03").batu < jauh.batu and J.biaya("w63", "w03").jam < jauh.jam, "tingkat 6: %s" % J.biaya("w63", "w03"))
	dermaga(1)
	print("ke tiap macam tujuan")
	Sekte.wilayah.s.w["w53"].pemilik = "kita"
	for t: Array in [["w83", "pelabuhan"], ["w63", "rumah"], ["w53", "daerah sendiri"], ["w45", "kota yang pernah didatangi"], ["w72", "daerah yang pernah didatangi"]]:
		var uang: int = GS.stones
		var jam: float = W.day * 24.0 + W.tod * 24.0
		var b: Dictionary = J.biaya(W.peta, t[0])
		cek(J.tolak_layar(t[0]) == "", "%s boleh dituju %s" % [t[1], J.tolak_layar(t[0])])
		await layar(t[0])
		cek(W.peta == t[0] and GS.stones == uang - b.batu, "sampai di %s, bayar %d" % [t[1], b.batu])
		cek(absf(W.day * 24.0 + W.tod * 24.0 - jam - b.jam) < 0.5, "waktu maju %.1f jam" % b.jam)
	W.tod = 0.95
	var hari: int = W.day
	await layar("w83")
	cek(W.day == hari + 1 and W.tod < 0.5, "lewat tengah malam: hari bertambah")
	await layar("w83")
	print("pulau lama dan surga")
	await ke("embun")
	pl().position = W.lapang(W.spawn)
	if pl().position.distance_to(W.gerbang) > 60.0: cek("dekat Cloud Boat" in J.tolak_layar("w63"), "pulau lama: lewat perahunya")
	pl().position = W.gerbang
	cek(J.tolak_layar("w63") == "", "di dekat perahu boleh " + J.tolak_layar("w63"))
	GS.quest = GS.D.QUESTS.size()
	await ke("surga")
	cek("Heavenly Court" in J.tolak_layar("w63") and "Heavenly Court" in J.tolak_pulang(), "tidak dari surga")
	GS.quest = GS.D.misi("tiga_orang")
	print("simpanan lama")
	GS.counts = {"base": 0}
	cek(J.pernah("w83") and not J.pernah("w33") and not J.pernah("w06"), "bab 9: hanya yang sudah dilewati cerita")
	GS.quest = GS.D.misi("lebih_kuat")
	cek(J.pernah("w33") and J.pernah("w73") and J.pernah("w82") and not J.pernah("w06"), "bab 14: ibu kota, pasar, dan pantai kabut dikenali")
	GS.quest = GS.D.misi("tiga_orang")
	await ke("w62")
	GS.save_game()
	GS.counts = {}
	GS.load_game()
	cek(J.pernah("w62"), "kunjungan ikut tersimpan")

func tekan(k: Key) -> void:
	for t: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k; e.keycode = k; e.pressed = t
		Input.parse_input_event(e)
		await process_frame
		await process_frame
func klik(c: Control, di: Vector2) -> void:
	var p := root.get_final_transform() * c.get_global_transform_with_canvas() * di      # layarnya bisa tertutup sebelum tombolnya dilepas
	for t: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = t
		e.position = p
		e.global_position = p
		Input.parse_input_event(e)
		await process_frame
		await process_frame

## Papan ketik saja dan tetikus saja, lewat masukan sungguhan.
func _layar_peta() -> void:
	print("papan ketik dan tetikus")
	root.size = Vector2i(1600, 900)
	GS.bendera["kenalan_peta_benua"] = true
	await ke("w62")
	await tekan(KEY_O)
	cek(J.sedang(), "O berangkat")
	await tekan(KEY_O)
	cek(not J.sedang(), "O berhenti")
	await klik(main.ui.hud.quest_box, main.ui.hud.quest_box.size * 0.5)
	cek(J.sedang(), "klik kotak misi berangkat")
	J.henti()
	main.ui.open("map", "daerah")
	await bingkai(4)
	await tekan(KEY_D)
	await tekan(KEY_ENTER)
	cek(main.ui.kind == "" and J.sedang(), "peta daerah: panah lalu Enter")
	J.henti()
	main.ui.open("map", "daerah")
	await create_timer(0.3, true).timeout
	var peta: Control = main.ui.panel.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c.has_method("titik"))[0]
	var di := Vector2(0.25, 0.5)
	while peta.name_at(peta.size * di) != "": di.y += 0.02      # letak warga berganti tiap benih; klik di dekat tandanya memang menuju tanda itu
	await klik(peta, peta.size * di)
	cek(J.sedang() and J._tuju.distance_to(di * 4096.0) < 40.0, "peta daerah: klik satu titik %s" % J._tuju)
	J.henti()
	main.ui.open("map", "benua")
	await create_timer(0.3, true).timeout
	await tekan(KEY_ENTER)
	cek(W.peta == "w62" and main.ui.kind == "map", "Enter pertama hanya memilih tombol")
	await tekan(KEY_ENTER)
	await bingkai(12)
	cek(W.peta == Wil.RUMAH, "Enter kedua pulang ke sekte")

## Menunggu sampai berhenti sendiri; -> detik. Tidak pernah berdiri di petak terlarang.
func tunggu(batas: float, id := "") -> float:
	var t := 0.0
	while J.sedang() and t < batas and (id == "" or W.peta != id):
		await bingkai(1)
		t += 1.0 / 60.0
		var i: int = W.idx(pl().position)
		if W.solid[i] or W.cliff[i] or W.depth_at(pl().position) > W.DEEP and t > 4.0: salah += 1
	return t
var salah := 0

func _daerah(id: String) -> void:
	await ke(id)
	pl().position = W.lapang(W.masuk.values()[0])
	await bingkai(3)
	var tuju: Vector2 = W.lapang(W.spawn)
	salah = 0
	pesan.clear()
	var jauh := pl().position.distance_to(tuju)
	J.ke_titik(tuju)
	var t := await tunggu(110.0)
	cek(pl().position.distance_to(tuju) < 20.0 and salah == 0, "%s: berjalan %d px dalam %d detik (sisa %d, salah %d) %s" % [id, jauh, t, pl().position.distance_to(tuju), salah, pesan])

func _seberang() -> void:
	print("menyeberang dua daerah menuju misi")
	W.day = 5
	GS.quest = GS.D.misi("dewmarket")      # go w73
	await ke("w62")
	pesan.clear()
	J.saklar()
	cek(J.sedang(), "berangkat ke misi di w73")
	var t := 0.0
	for n in 2:
		var dari: String = W.peta
		while J.sedang() and W.peta == dari and t < 200.0:
			sepi()
			await bingkai(1)
			t += 1.0 / 60.0
		cek(W.peta != dari, "%s ke %s, %d detik %s" % [dari, W.peta, t, pesan])
	cek(W.peta == "w73", "sampai di w73")
	await bingkai(90)
	cek(not J.sedang(), "berhenti sesudah misinya tercapai")
	print("berhenti")
	main.ui.close()
	GS.quest = GS.D.misi("dewmarket")
	await ke("w62")
	J.saklar()
	await bingkai(90)
	cek(pl().vel.length() > 50.0, "sedang berjalan")
	pl().hurt(5.0, "phys", pl().position + Vector2(30, 0))
	await bingkai(3)
	cek(not J.sedang() and "Kamu diserang, jalan otomatis berhenti" in pesan, "berhenti saat diserang")
	J.saklar()
	await bingkai(90)
	Input.action_press("left")
	await bingkai(2)
	Input.action_release("left")
	cek(not J.sedang(), "berhenti saat tombol gerak ditekan")
	J.saklar()
	cek(J.sedang(), "tombol menyalakan")
	J.saklar()
	cek(not J.sedang(), "tombol yang sama menghentikan")
	print("daerah berbahaya")
	GS.stage = 5
	J.saklar()
	W.sambung = true
	J._dunia_baru()
	W.sambung = false
	cek(not J.sedang(), "berhenti di daerah yang jauh lebih kuat")
	GS.stage = 60

const DAERAH := ["w63", "w73", "w33", "w40", "w13", "w65", "w45", "w26", "w83", "w10"]
func _jalan() -> void:
	print("jalan otomatis ke tengah daerah")
	for id: String in DAERAH.slice(int(arg("dari", "0")), int(arg("sampai", "8"))): await _daerah(id)

## Bagian "semua" (tidak ikut dijalankan sekaligus, ±2 menit per tiga baris): dari jalan masuk mana pun ke alun-alun, bos, tempat misi, dan jalan masuk lain. --baris=0-2, pulau lama 7-7
func _semua() -> void:
	var batas := arg("baris", "0-6").split("-")
	var lama := 0
	var n := 0
	main.root.free()
	main.root = null
	for id: String in GS.D.PETA:
		var baris := Wil.sel(id).y if Wil.ada(id) else 7      # baris 7 = pulau lama
		if baris < int(batas[0]) or baris > int(batas[1]): continue
		W.reset(); W.peta = id
		load(GS.D.PETA[id].gen).new().generate(7)
		var w := {}
		for a: String in ["cliff", "solid", "obj", "ground", "water", "wall", "burn", "ice"]: w[a] = W.get(a)
		for x: Array in W.masuk.values().map(func(m: Vector2) -> Array: return [m, W.spawn]) + ([W.gerbang] if W.gerbang != Vector2.ZERO else []).map(func(b: Vector2) -> Array: return [W.spawn, b]) + W.warga.map(func(o: Dictionary) -> Array: return [W.spawn, o.pos]) + (W.bos.values() + W.tempat.values() + W.masuk.values()).map(func(b: Vector2) -> Array: return [W.spawn, b]):
			var t := Time.get_ticks_msec()
			var j: PackedVector2Array = J.cari(w, [], x[0], x[1])
			lama = maxi(lama, Time.get_ticks_msec() - t)
			n += 1
			if j.is_empty() or j[-1].distance_to(x[1]) > (210.0 if x[1] in W.bos.values() else 40.0): cek(false, "%s: %s ke %s berhenti di %s" % [id, x[0], x[1], j[-1] if j else null])
		await process_frame
	cek(n > 0, "%d jalan, paling lama %d ms di utas lain" % [n, lama])

## Penunjuk bahan misi, dan kisah sampingan yang diikuti dari Jurnal.
func _misi() -> void:
	print("bahan misi")
	var asal: int = GS.quest
	GS.quest = GS.D.misi("tempa")
	GS.sword = 0
	GS.inv = {"ore": 2}
	await ke("embun")
	pl().position = W.lapang(W.spawn)
	var bijih: Variant = J.sasaran()
	cek(bijih != null and W.obj[W.idx(bijih)] == W.O.ORE, "bijih kurang satu: bijih terdekat yang ditunjuk")
	main.ui.hud._slow(pl())
	cek(main.ui.hud.minimap.target == bijih, "peta kecil dan jalan otomatis menunjuk tempat yang sama")
	J.saklar()
	await tunggu(90.0)
	cek(pl().position.distance_to(bijih) < 26.0, "diantar sampai bisa ditambang, sisa %d px %s" % [pl().position.distance_to(bijih), pesan.slice(-1)])
	GS.inv.ore = 3
	cek(J.sasaran() == GS._npc_pos("pedagang"), "bijih cukup: ke Boss Qian")
	print("kisah sampingan")
	GS.quest = asal
	GS.sampingan = {"kuah": 0, "kisah_tengah": 0, "kisah_lampu_jendela": 0}
	GS.inv = {}
	cek(J.sasaran("kuah") == W.gerbang, "kisah di pulau lain: ke Cloud Boat dulu")
	await ke("lentera")
	cek(W.obj[W.idx(J.sasaran("kuah"))] == W.O.HERB, "di pulaunya: rumput terdekat")
	GS.inv = {"herb": 6}
	cek(J.sasaran("kuah") == GS._npc_pos("lodra"), "lengkap: ke pemintanya")
	await ke("w63")
	for i in W.obj.size(): if W.obj[i] == W.O.FLAMEFLOWER: W.obj[i] = W.O.NONE      # sebagian benih menumbuhkan beberapa kuntum di sini
	cek(J.sasaran("kisah_lampu_jendela") == null and "tidak tumbuh di sini" in J.tanpa_tujuan("kisah_lampu_jendela"), J.tanpa_tujuan("kisah_lampu_jendela"))
	main.ui.open("jurnal")
	for x: Array in [["kisah_lampu_jendela", true], ["kisah_tengah", false]]:
		var i: int = main.ui.panel.rows.find_custom(func(r: Dictionary) -> bool: return r.id == "kisah:" + x[0])
		main.ui.panel._select(i)
		cek(main.ui.panel.action.disabled == x[1], "tombol jurnal %s %s" % [x[0], "mati dengan alasannya" if x[1] else "menyala"])
	main.ui.panel.action.pressed.emit()
	await bingkai(3)
	cek(main.ui.kind == "" and J.sedang() and J._kisah == "kisah_tengah", "dari jurnal langsung berjalan")
	var t := 0.0
	while J.sedang() and t < 250.0:
		sepi()
		await bingkai(1)
		t += 1.0 / 60.0
	await bingkai(20)      # penemuan dicek tiap seperempat detik
	cek(W.peta == "w53" and GS.sampingan_status("kisah_tengah") == "siap", "menyeberang daerah sampai ke tempat kisahnya, %d detik %s" % [t, pesan.slice(-3)])
	cek(GS.quest == asal, "misi utama tidak tersentuh")
	J.saklar()
	cek(J._kisah == "", "tombol O tetap untuk misi utama")
	J.henti()

func _lari() -> void:
	print("lari")
	await ke("w73")
	pl().position = W.masuk.values()[0]
	J.ke_titik(W.lapang(W.spawn))
	var puncak := 0.0
	for k in 60 * 12:
		await bingkai(1)
		puncak = maxf(puncak, pl().vel.length())
	cek(puncak > 125.0 and puncak < 150.0, "laju puncak %d px/detik" % puncak)
	pl().hurt(1.0, "phys", Vector2.INF)
	await bingkai(20)
	cek(pl()._lari == 0.0, "terluka: laju biasa lagi")
	J.henti()
	pl()._calm = 99.0
	pl()._lari = 1.0
	pl().attack()
	await bingkai(20)
	cek(pl()._lari < 0.05, "menyerang: laju biasa lagi")
