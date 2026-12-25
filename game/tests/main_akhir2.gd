extends SceneTree
## Bab 15 sampai 20 lewat aturan sungguhan, dari simpanan akhir bab 14 yang wajar.
## Bos dengan bot yang bidikannya digoyang, elakannya 60%, dan pilnya terbatas:
##   ./run.sh headless --fixed-fps 60 -s res://tests/main_akhir2.gd -- --bos=wuming --tahap=51 [--kali=3] [--elak=0.6] [--sumber] [--susun=phoenix|winter|thunder|gale|mountain|nether|tanpa]
## Cerita: ... -- --cerita --nama=a [--pasangan=laras|bayu|kirana|lian|shuo] [--anak] [--qian] [--besar] [--takhta=lian|kun|kosong] [--bulan=damai|bubar] [--heshi=gugur]
##   [--sidang=persekutuan|satu_panji] [--papan=semua|kita] [--yanzhuo=turun|gugur] [--akhir=takhta|bangku|pilar] [--sampai=<id misi>] [--mulai=<id misi> --tahap=N] [--diam] [--kalah] [--susun=...]
##   Berhenti sesudah 140 detik (kode keluar 9) dan dilanjutkan bila dijalankan lagi dengan --nama yang sama.
var D: GDScript      # bukan preload: data.gd menarik skrip yang memakai autoload
var GS: Node
var S: Node
var Aktif: GDScript
var W: Node
var B: Node
var main: Node
var ui: Node
var gagal := 0
var luka := {}      # --sumber: "jurus unsur" -> [luka, pukulan, terbesar]

func arg(k: String, def := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def
func ada(k: String) -> bool: return "--" + k in OS.get_cmdline_user_args()
func ok(c: bool, t: String) -> bool:
	if not c:
		gagal += 1
		print("  GAGAL ", t)
	return c
func pl() -> Node2D: return get_first_node_in_group("player")
func mgr() -> Node2D: return main.root.get_node("Entities/Enemies")

func _initialize() -> void: _run()
func _run() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	Aktif = load("res://logic/jurus/aktif.gd")
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World"); B = root.get_node("Bus")
	GS.save_path = "user://save_uji_main_akhir_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	ui = main.ui
	ui.cfg_path = "user://settings_uji_main_akhir_%d.cfg" % OS.get_process_id()
	ui.pembuka = false
	if ada("sumber"): B.damage_popup.connect(func(_p: Vector2, n: int, el: String, ke_pemain: bool) -> void:
		if ke_pemain: return
		var k := "%s %s" % [get_first_node_in_group("combat").sumber.get("jurus", get_first_node_in_group("combat").sumber.keys()), el]
		var x: Array = luka.get_or_add(k, [0, 0, 0])
		x[0] += n; x[1] += 1; x[2] = maxi(x[2], n))
	await process_frame
	if ada("cerita"): if await _cerita(): return
	if arg("bos") != "": await _bos(arg("bos"), int(arg("tahap", "51")), int(arg("kali", "3")))
	main.free()      # keluar dunia menyimpan sekali lagi
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	DirAccess.remove_absolute(ui.cfg_path if is_instance_valid(ui) else "user://settings_uji_main_akhir_%d.cfg" % OS.get_process_id())
	print("SELESAI gagal=%d" % gagal)
	quit(mini(gagal, 1))

## Perlengkapan yang wajar untuk tahap itu: pedang dan jurus sama dengan patokan test_ranah.gd.
func _bekal(tahap: int) -> void:
	GS.stage = tahap
	GS.sword = 10 + (tahap - 24) / 3
	for id: String in D.SKILLS:
		GS.skills[id] = 6
		if id == GS.root_element:
			GS.skills[id] = 8
			while not GS.skill_price(id).is_empty() and GS.skill_price(id).stage <= tahap: GS.skills[id] += 1
	var tk := clampi(1 + (tahap - 24) / 12, 1, 5)
	GS.alat = {"senjata": "%s%d" % [_awalan(), tk], "siaga": "", "jubah": "jub%d" % tk, "jimat": "jim%d" % mini(4, tk)}
	if S.berdiri:      # Dao Point yang sudah didapat pemain di titik ini: bos dan Dao Fruit bab sebelumnya
		for q: Dictionary in D.QUESTS.slice(0, GS.quest):
			if q.type == "kill" and D.ENEMIES[q.what].get("boss", false): GS.counts[q.what] = maxi(1, GS.counts.get(q.what, 0))
			for m in RegEx.create_from_string("buah_dao_\\d+").search_all(str(q.done)): GS.bendera[m.get_string()] = true
	_pohon()
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()

## Susunan siap pakai yang dimainkan bot: akar roh, senjata, dan jurus barunya ikut.
func _susunan() -> Dictionary:
	for x: Dictionary in GS.dao.susunan(): if x.id == arg("susun", "phoenix"): return x
	return {"bobot": {"api": 1, "pedang": 1}}
func _akar() -> String: return _susunan().bobot.keys().filter(func(k: String) -> bool: return k in GS.dao.UNSUR)[0]
func _awalan() -> String:
	var j: String = _susunan().bobot.keys().filter(func(k: String) -> bool: return k in GS.dao.SENJATA)[0]
	var a: Variant = GS.dao.AWALAN.find_key(j)
	return a if a else "ped"
func _pohon() -> void:
	if not _susunan().has("id"): return
	GS.dao.terapkan(_susunan().id)
	ok(GS.dao.terpakai() <= GS.dao.jatah(), "Dao Point terpakai %d dari %d" % [GS.dao.terpakai(), GS.dao.jatah()])
func _jurus() -> Array: return GS.dao.jurus_terbuka().filter(func(id: String) -> bool: return Aktif.senjata(id) in ["", GS.jenis_senjata()]) + GS.skills.keys().filter(func(id: String) -> bool: return id != "tanah")
## Jarak dan tahan-lepas tali busur ikut senjatanya.
func _tebas(jarak: float) -> bool:
	var p := pl()
	var j: float = D.Senjata.SENJATA[GS.jenis_senjata()].combo[0][3]
	if jarak > minf(150.0, j - 2.0): p._hold_attack = false; return false
	if GS.jenis_senjata() == "busur": p._hold_attack = p._tarik < 0.92
	else: p.attack()
	return true
func _rapal() -> void:
	for id: String in _jurus():
		if pl().cooldowns.get(id, 0.0) <= 0.0 and not GS.dao.dilarang(id) and GS.qi >= (Aktif.AKTIF[id] if Aktif.AKTIF.has(id) else D.SKILLS[id]).qi: pl().cast(id); return

# ---------------------------------------------------------------- bos
func _bos(kind: String, tahap: int, kali: int) -> void:
	var elak := float(arg("elak", "0.6"))
	var menang := 0
	for ke in kali:
		seed(ke + int(arg("seed", "7")))
		main.start(arg("root", _akar()), false)
		GS.bendera["benua"] = true
		S.berdiri = true
		S.perang.s.tenang = 9999
		GS.quest = D.misi({"yanzhuo": "matahari_terbenam", "shuo_duel": "final"}.get(kind, kind))
		_bekal(tahap)
		GS.inv = {"p_heal2": int(arg("pil", "8")), "p_qi2": 4}
		main.pergi(D.QUESTS[GS.quest].peta)
		ui.hud.process_mode = Node.PROCESS_MODE_DISABLED
		for i in 5: await process_frame
		for n in ["Terrain", "WaterView", "Fx", "Lighting", "WeatherView"]: main.root.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED
		pl().position = W.lapang(W.bos[kind] + W.bos[kind].direction_to(W.spawn) * 150.0)
		var e: Node2D
		for i in 400:
			await physics_frame
			for x in get_nodes_in_group("enemies"): if x.kind == kind: e = x
			if e: break
		if not ok(e != null, "%s tidak muncul" % kind): return
		var h := await _duel(e, kind, elak)
		menang += int(h.menang)
		if h.menang: ok(h.t > 12.0, "%s tumbang %.0f dtk: babak ceritanya terlompati" % [kind, h.t])
		if ada("sumber"):
			var semua: float = luka.values().reduce(func(a: int, x: Array) -> int: return a + x[0], 1)
			var urut := luka.keys()
			urut.sort_custom(func(a: String, b: String) -> bool: return luka[a][0] > luka[b][0])
			for k: String in urut.slice(0, 10): print("   %4.1f%% %s: %d pukulan, terbesar %.1f%%" % [100.0 * luka[k][0] / semua, k, luka[k][1], 100.0 * luka[k][2] / semua])
			luka.clear()
		print("%s lv%d lawan tahap %d: %s %.0f dtk, pil %d, kena %d kali, pukulan terberat %.0f%% darah, sisa bos %d%%" % [kind, e.level if is_instance_valid(e) else 0, tahap, "MENANG" if h.menang else "kalah", h.t, h.pil, h.kena, h.berat * 100.0, h.sisa])
	print("%s %s dao %d: %d dari %d" % [kind, arg("susun", "phoenix"), GS.dao.terpakai(), menang, kali])

func dekat_(e: Node2D) -> int: return int(e.hit_dist(pl().position))
func _duel(e: Node2D, kind: String, elak: float) -> Dictionary:
	var h := {"menang": false, "t": 0.0, "pil": 0, "kena": 0, "berat": 0.0, "sisa": 100}
	var p := pl()
	var hp: float = GS.hp
	var sudah := {}
	var goyang := Vector2.ZERO
	var sisi := 1.0
	while h.t < 420.0:
		if GS.counts.get(kind, 0) > 0: h.menang = true; break
		if p.dead: break
		h.t += 1.0 / 60.0
		if GS.hp < hp - 0.5:
			var b: float = (hp - GS.hp) / GS.max_hp()
			if b > 0.02: h.kena += 1
			h.berat = maxf(h.berat, b)
		hp = GS.hp
		if ui.kind != "": ui.close()
		if paused: await process_frame; continue
		if not is_instance_valid(e): await physics_frame; continue
		h.sisa = int(e.hp * 100 / e.max_hp)
		if ada("rinci") and int(h.t * 60) % 300 == 0: print("   %.0f dtk bos %s %s hp %d%% jarak %d dari sarang %d, sarang-spawn %d, pemain hp %d%% qi %d jaga %s" % [h.t, e.state, e.atk, h.sisa, dekat_(e), e.position.distance_to(e.home), e.home.distance_to(W.spawn), GS.hp * 100 / GS.max_hp(), GS.qi, mgr().player_ok()])
		if int(h.t * 60) % 9 == 0: goyang = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 9.0)
		var to: Vector2 = e.position - p.position
		var dekat: float = e.hit_dist(p.position)
		p.aim_override = e.position + goyang
		var mv := to.normalized() if dekat > 20.0 else to.orthogonal().normalized() * 0.35 * sisi
		for x: Node2D in get_nodes_in_group("enemies"):      # hindari serangan yang hampir lepas
			if x.state != 3 or x.t > 0.2: continue
			var k := "%d %d" % [x.get_instance_id(), int((h.t + x.t) * 4.0)]
			if sudah.has(k): continue
			sudah[k] = true
			if randf() < elak and p.position.distance_to(x.position) < 200.0:
				sisi = -sisi
				p.move_override = (p.position - x.position).normalized().rotated(1.3 * sisi)
				p.dash()
		var c := get_first_node_in_group("combat")
		for m in c.marks:
			if m.c.g > 0.9: mv = p.position.direction_to(m.p) if m.p.distance_to(p.position) > m.r * 0.6 else Vector2.ZERO      # lingkaran hijau = tempat aman
			elif m.p.distance_to(p.position) < m.r + 6.0: mv = (p.position - m.p).normalized()
		if int(h.t * 60.0) % (90 if _tebas(dekat) else 20) == 0 and dekat < 190.0: _rapal()
		p.move_override = mv
		if GS.jeda_pil <= 0.0 and GS.hp < GS.max_hp() * 0.4 and GS.item_count("p_heal2") > 0:
			if GS.use_pill("p_heal2"): h.pil += 1; hp = GS.hp
		if GS.qi < 25.0 and GS.item_count("p_qi2") > 0: GS.use_pill("p_qi2")
		await physics_frame
	p.move_override = Vector2.ZERO
	return h

# ---------------------------------------------------------------- cerita
var c := {"menit": 0.0, "mulai": {}, "bab": {}, "kalah_bos": 0, "perang": [0, 0], "galat": []}      # catatan yang ikut tersimpan
var fokus := ""
var target := 99      # tahap di akhir bab ini

func _pilihan() -> Array:
	return [("ingat_qian" if ada("qian") else "?"), "takhta_" + arg("takhta", "lian"), "bulan_" + arg("bulan", "damai"), "papan_" + arg("papan", "semua"), "yanzhuo_" + arg("yanzhuo", "turun"),
		arg("sidang", "persekutuan"), "akhir_" + arg("akhir", "bangku"), ("niat_nikah" if arg("pasangan") != "" else "sendiri"), ("angkat_dou" if ada("anak") else "tanpa_anak")]
func _nilai(o: Dictionary) -> int:
	if o.get("set", "") in _pilihan(): return 2
	return -1 if o.get("set", "") in ["ingat_qian", "tanpa_anak", "sendiri", "angkat_dou"] else 0

func _cerita() -> bool:
	var nama := arg("nama", "a")
	GS.save_path = "user://save_uji_main_akhir_%s.json" % nama
	var nota := "user://save_uji_main_akhir_%s.catatan" % nama
	B.pertempuran_usai.connect(func(h: Dictionary) -> void:
		c.usai = h
		if ada("rinci"): print("      tempur ", h))
	if FileAccess.file_exists(nota):
		c = str_to_var(FileAccess.get_file_as_string(nota))
		seed(int(c.menit))
		main.start("", true)
	else: await _awal()
	for i in 5: await process_frame
	mgr().auto = false
	var habis: int = D.misi(arg("sampai", "pulang_lagi"))
	while GS.quest <= habis:
		await _misi()
		if gagal > 12: break
		if Time.get_ticks_msec() > 140000 and GS.quest <= habis: return _tahan(nota)
	if GS.quest >= D.QUESTS.size() and gagal <= 12: await _bebas()
	print("bendera ", GS.bendera.keys().filter(func(k: String) -> bool: return D.misi("surat_istana") >= 0 and (k.begins_with("takhta") or k.begins_with("bulan") or k.begins_with("heshi") or k.begins_with("qian") or k.begins_with("yanzhuo") or k.begins_with("akhir_") or k.begins_with("papan_") or k in ["persekutuan", "satu_panji", "tamat2"])))
	print("perang cerita kalah %d, bos kalah %d, kejadian %d" % [c.perang[1], c.kalah_bos, S.peristiwa.s.sudah.size()])
	DirAccess.remove_absolute(nota)
	return false
func _tahan(nota: String) -> bool:
	GS.save_game()
	var f := FileAccess.open(nota, FileAccess.WRITE)
	f.store_string(var_to_str(c))
	f.close()
	GS.playing = false
	print("BERSAMBUNG gagal=%d" % gagal)
	quit(9)
	return true

## Akhir bab 14: bendera dan tokoh diambil dari adegan bab 9 sampai 14 sendiri, sektenya kecil atau besar.
func _awal() -> void:
	seed(int(arg("seed", "7")))
	main.start(_akar(), false)
	var besar := ada("besar")
	for b in ["kenal_laras", "kenal_bayu", "kenal_kirana", "punya_cermin", "laras_pulang", "teman_laras", "teman_bayu", "teman_kirana", "tamat", "benua"]: GS.bendera[b] = true
	W.day = 120; S.hari = 120
	S.berdiri = true
	S.perang.s.mulai = 20
	S.faksi.s.mulai = 20
	S.kas.masuk(60000 if besar else 15000, "cerita")
	main.pergi("w63")
	S.bangunan.pasang()
	var bgn: Array = [["aula", 6 if besar else 4], ["rumah_ketua", 2], ["leluhur", 1], ["sekolah", 1], ["klinik", 2], ["alkimia", 3], ["pasar", 3], ["dermaga", 2], ["barak", 3 if not besar else 5], ["tembok", 3], ["aula_misi", 1], ["sawah", 3], ["sawah", 3], ["gudang", 3], ["gudang", 2], ["meditasi", 3], ["asrama", 3], ["asrama", 3], ["kedai_teh", 1], ["tambang", 2], ["penggergajian", 2]]
	if besar: bgn += [["asrama", 4], ["asrama", 4], ["asrama", 4], ["sawah", 4], ["paviliun_tamu", 2], ["barak", 4], ["menara", 3], ["gudang", 4], ["pustaka", 3], ["tempa", 3], ["arena", 3]]
	for b: Array in bgn: _berdirikan(b[0], b[1])
	var niat := _pilihan()
	for i in range(D.misi("papan_nama"), D.misi(arg("mulai", "surat_istana"))):
		GS.quest = i
		_jalani(D.QUESTS[i].done)
	S.perang.s.p.clear()
	if arg("pasangan") != "":
		GS.hati[arg("pasangan")] = 9
		S.keluarga._nikahkan(arg("pasangan"))
	if ada("anak") and S.keluarga.anak().is_empty(): S.keluarga._angkat({})
	for i in 32 if besar else 22: S.murid.masukkan(S.murid.buat({"tahap": 42 - i % (18 if besar else 14), "lahir": S.hari - 24 * (19 + i % 20), "pangkat": "inti" if i < 4 else "dalam" if i < 12 else "luar"}))
	for m: Dictionary in S.murid.semua(): if m.tokoh != "": m.tahap = 38
	S.perang.s.prajurit = S.perang.kapasitas() * 2 / 3
	for w: String in ["w73", "w83"] + (["w82", "w74", "w52", "w81"] if besar else []): S.wilayah.ganti_pemilik(w, "kita", "cerita")
	for f: String in ["redkite", "ninecrane"] if besar else ["redkite"]:
		S.faksi.s.f[f].hub = 60
		S.faksi.s.f[f].status = "sekutu"
	S.kas.simpan_barang("beras", 300)
	for b: String in ["kayu", "batu"]: S.kas.simpan_barang(b, 100)
	S.pasar.s.laba = 25000 if besar else 9000
	_bekal(int(arg("tahap", "45")))
	GS.stones = 50000 if besar else 15000
	GS.inv = {"p_heal": 10, "p_heal2": 4, "p_qi": 6}
	GS.quest = D.misi(arg("mulai", "surat_istana"))
	GS.tunda = ""
	GS.segarkan_peta()
	print("AWAL %s: aula %d, murid %d, prajurit %d, daerah %d, pasangan '%s', anak %d, bendera %s" % ["besar" if besar else "kecil", S.bangunan.lv("aula"), S.murid.jumlah(), S.perang.prajurit(), S.hitung("wilayah"), GS.pasangan, S.keluarga.anak().size(), niat])
	ok(S.periksa().is_empty(), "simpanan awal sah %s" % str(S.periksa()))

func _jalani(l: Array) -> void:
	for b: Variant in l:
		if not b is Dictionary: continue
		if b.has("jika") and b.has("isi"): _jalani(b.isi if GS.syarat(b.jika) else b.get("lain", [])); continue
		if b.has("jika") and not GS.syarat(b.jika): continue
		if b.has("pilih"):
			var bisa: Array = b.pilih.filter(func(o: Dictionary) -> bool: return GS.syarat(o.get("jika", "")))
			if bisa.is_empty(): continue
			bisa.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return _nilai(x) > _nilai(y))
			GS.terap(bisa[0])
			_jalani(bisa[0].get("isi", []))
		else: GS.terap(b)

func _cari_petak(id: String) -> Vector2i:
	var sp: Vector2i = W.tile(W.spawn)
	var u: Array = S.bangunan.D.B[id][2]
	for r in range(5, S.bangunan.jari(), 2):
		for k in r * 3:
			var p := sp + Vector2i((Vector2.from_angle(k * TAU / (r * 3)) * r).round()) - Vector2i(u[0] / 2, u[1] / 2)
			if S.bangunan.boleh_tempat(id, p).ok: return p
	return Vector2i(-1, -1)
func _berdirikan(id: String, lv: int) -> void:
	if id == "aula" and S.bangunan.lv("aula") == 0 or id != "aula":
		var p := _cari_petak(id)
		if not ok(p.x >= 0, "tidak ada tempat untuk " + id): return
		S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": id, "x": p.x, "y": p.y, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
		S.bangunan.s.no += 1
	else: for b: Dictionary in S.bangunan.s.b: if b.id == "aula": b.lv = lv
	S.bangunan._lupa()
	S.bangunan.pasang()

# ---------------------------------------------------------------- satu misi
func until(f: Callable, detik: float) -> bool:
	for k in ceili(detik * 60.0):
		if f.call(): return true
		await process_frame
	return f.call()
func place(p: Vector2) -> void:
	pl().position = W.lapang(p)
	pl().vel = Vector2.ZERO
func pergi(id: String) -> void:
	if W.peta == id: return
	if not ok(GS.peta_terbuka(id), "%s masih terkunci" % id): return
	c.menit += 2.0
	main.pergi(id)
	for i in 4: await process_frame
	mgr().auto = false
func baca() -> void:
	for n in 6000:
		if ui.kind in ["ascend", "bab", "dead"]: ui.close(); paused = false
		if ui.kind == "ending": ui.close()
		if ui.kind != "talk": break
		var p: Node = ui.panel
		if p._memilih:
			var b: Array = p._choices.get_children()
			var bisa := b.filter(func(x: Button) -> bool: return not x.disabled)
			if not ok(not bisa.is_empty(), "pilihan tanpa jawaban"): break
			var ke := _jawab(bisa)
			bisa[ke].pressed.emit()
		elif p._selesai: ui.close()
		else: p.advance()
		await process_frame
	await until(func() -> bool: return not paused or ui.kind != "", 1.0)
## Pilihan yang teksnya milik bendera yang dituju; selain itu acak seperti pemain.
func _jawab(b: Array) -> int:
	if _teks.is_empty(): for q: Dictionary in D.QUESTS: _kumpul(q.done)
	for i in b.size(): if _teks.get(b[i].text.split("\n")[0], "") in _pilihan(): return i
	return randi() % b.size()
var _teks := {}
func _kumpul(l: Array) -> void:
	for b: Variant in l:
		if not b is Dictionary: continue
		for o: Dictionary in b.get("pilih", []):
			if o.has("set"): _teks[o.t] = o.set
			else: for x: Variant in o.get("isi", []): if x is Dictionary and x.has("set"): _teks[o.t] = x.set
			_kumpul(o.get("isi", []))
		_kumpul(b.get("isi", [])); _kumpul(b.get("lain", []))

func bicara(id: String) -> void:
	var at := Vector2.ZERO
	for n in W.npcs: if n.id == id: at = n.pos
	if not ok(at != Vector2.ZERO, "%s tidak ada di %s (misi %s)" % [id, W.peta, GS._q().get("id", "tamat")]): return
	place(at + Vector2(0, 16))
	await process_frame
	await baca()      # layar naik ranah bisa menyusul 1,8 detik sesudah terobosan
	B.talk.emit(id)
	await process_frame
	await baca()

func _misi() -> void:
	var i: int = GS.quest
	var q: Dictionary = D.QUESTS[i]
	target = 84
	for x: Dictionary in D.QUESTS.slice(i): if x.type == "stage": target = x.goal; break
	var hari0: int = S.hari
	var m0: float = c.menit
	var t0: int = GS.stage
	if not c.bab.has(q.bab): c.bab[q.bab] = {"hari": S.hari, "menit": c.menit, "tahap": GS.stage, "uang": _harta()}
	fokus = str(q.get("what", ""))
	match q.type:
		"go": await pergi(q.what)
		"talk": pass
		"stage", "sekte", "collect":
			await pergi("w63")
			var n := 0
			while not GS.quest_ready() and GS.quest == i and n < 160:
				await _hari()
				n += 1
				if Time.get_ticks_msec() > 150000: return      # disambung di proses berikutnya, misi yang sama
			if not ok(GS.quest_ready() or GS.quest > i, "%s belum selesai sesudah %d hari: %d/%d" % [q.id, n, GS.quest_progress(), q.goal]):
				_lapor(); gagal = 99; return
		"tempat":
			await pergi(q.peta)
			place(W.tempat[q.what])
			c.menit += 4.0
		"kill": await _buru(q)
	if q.npc == "":
		await until(func() -> bool:
			if ui.kind in ["ascend", "bab"]: ui.close()
			return GS.quest > i, 8.0)
		for k in 3: await process_frame
		await baca()
	else:
		if q.id == "heshi_di_gerbang":      # pemain yang menuruti Old Gu menaikkan Healing Hall dulu
			fokus = "bangunan:klinik"
			for n in 60:
				if arg("heshi") == "gugur" or S.bangunan.lv("klinik") >= 4: break
				await _hari()
			if arg("heshi") == "gugur": for b: Dictionary in S.bangunan.s.b: if b.id == "klinik": b.lv = mini(b.lv, 3)
			S.bangunan._lupa()
		await pergi(q.lapor)
		await bicara(q.npc)
	if not ok(GS.quest == i + 1, "%s tidak selesai (%s %d/%d di %s, panel %s, darah %d, jeda %s, petir %s, sesi %s)" % [q.id, q.type, GS.quest_progress(), q.goal, W.peta, ui.kind, GS.hp, paused, GS.tribulation, S.lapak.s.sesi.is_empty()]): gagal = 99; return
	ok(GS.tunda == "" and not paused, "%s: tertahan sesudah adegan (tunda '%s', panel '%s')" % [q.id, GS.tunda, ui.kind])
	for x: String in S.periksa(): ok(false, "%s: %s" % [q.id, x])
	print("%-17s hari %3d (+%d) %5.0f mnt (+%.0f)  tahap %d->%d (patokan %d)  batu %d kas %d  bersih %d  daerah %d/%d murid %d prajurit %d/%d bersatu %d dao %d/%d" % [q.id, S.hari, S.hari - hari0, c.menit, c.menit - m0, t0, GS.stage, target, GS.stones, S.kas.isi(), _bersih(), S.hitung("wilayah"), S.wilayah.batas() + 1, S.murid.jumlah(), S.perang.prajurit(), S.perang.kapasitas(), S.hitung("bersatu"), GS.dao.terpakai(), GS.dao.jatah()])
	var nanti: int = D.QUESTS[GS.quest].bab if GS.quest < D.QUESTS.size() else 99
	if nanti != q.bab:
		var b: Dictionary = c.bab[q.bab]
		print("== BAB %d: %d hari, %.1f jam main, tahap %d->%d, harta %d->%d, bersih sehari %d" % [q.bab, S.hari - b.hari, (c.menit - b.menit) / 60.0, b.tahap, GS.stage, b.uang, _harta(), _bersih()])
		_lapor()
		_muat_ulang()

func _harta() -> int: return GS.stones + S.kas.isi()
## Rata-rata kas bersih sehari dari kegiatan rutin, tanpa bangunan, setoran, dan perang.
func _bersih() -> int:
	var n := 0
	var hari := {}
	for x: Dictionary in S.kas.laporan().slice(-8, -1):
		hari[x.hari] = true
		for k: String in x.masuk: if not k in ["setor", "cerita", "perang"]: n += x.masuk[k]
		for k: String in x.keluar: if not k in ["tarik", "bangun", "perang", "hadiah", "curi", "dagang"]: n -= x.keluar[k]
	return n / maxi(1, hari.size())
func _lapor() -> void:
	var b := {}
	for x: Dictionary in S.bangunan.s.b: b.get_or_add(x.id, []).append(x.lv)
	print("   bangunan ", b)
	print("   faksi ", S.faksi.daftar().map(func(f: String) -> String: return "%s %s %d" % [f, S.faksi.status(f), S.faksi.hubungan(f)]))
	for x: Dictionary in S.kas.laporan().slice(-4, -1): print("   kas ", x)
	print("   gudang ", S.kas.isi_gudang(), " ruang ", S.kas.ruang(), " murid ", S.murid.jumlah(), "/", S.murid.tempat(), " tugas ", S.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas != "").size(), " karavan ", S.pasar.karavan().size(), "/", S.pasar.karavan_maks())
	print("   daerah ", S.wilayah.milik("kita"), " jalan ", S.perang.jalan().map(func(p: Dictionary) -> Array: return [p.wilayah, p.faksi, p.menyerang, p.tiba]), " dari kas: ", S.kas.laporan()[-1] if S.kas.laporan() else "")

func _muat_ulang() -> void:
	var lama := [GS.quest, GS.stage, GS.stones, S.kas.isi(), S.hitung("wilayah"), S.murid.jumlah(), S.perang.prajurit(), GS.bendera.size(), S.keluarga.anak().size(), S.bangunan.s.b.size(), GS.dao.simpan(), GS.alat.duplicate()]
	GS.save_game()
	main.start("", true)
	ok(lama == [GS.quest, GS.stage, GS.stones, S.kas.isi(), S.hitung("wilayah"), S.murid.jumlah(), S.perang.prajurit(), GS.bendera.size(), S.keluarga.anak().size(), S.bangunan.s.b.size(), GS.dao.simpan(), GS.alat.duplicate()], "muat ulang mengubah isi")
	mgr().auto = false

func _buru(q: Dictionary) -> void:
	await pergi(q.peta)
	for ke in 4:
		_beli("p_heal2", 8 - GS.item_count("p_heal2"))
		GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
		mgr().auto = true
		pl().position = W.lapang(W.bos[q.what] + W.bos[q.what].direction_to(W.gerbang) * 160.0)
		var e: Node2D
		for i in 600:
			await physics_frame
			for x in get_nodes_in_group("enemies"): if x.kind == q.what: e = x
			if e: break
		if not ok(e != null, "%s tidak muncul" % q.what): return
		var lv: int = e.level
		var h := await _duel(e, q.what, 0.6)
		c.menit += h.t / 60.0 + 3.0
		print("   %s lv%d lawan tahap %d: %s %.0f dtk, pil %d, terberat %.0f%%, sisa %d%%" % [q.what, lv, GS.stage, "MENANG" if h.menang else "kalah", h.t, h.pil, h.berat * 100.0, h.sisa])
		if h.menang: mgr().auto = false; return
		c.kalah_bos += 1
		await until(func() -> bool: return not pl().dead, 8.0)
		if ui.kind != "": ui.close()
		paused = false
	mgr().auto = false
	ok(false, "%s tidak terkalahkan dalam 4 kali" % q.what)

# ---------------------------------------------------------------- satu hari pemain
## xp per detik main wajar, patokan test_ranah.gd: 40% bertarung dengan musuh setingkat, 30% meditasi.
func _laju() -> float:
	var hp: float = 35.0 * load("res://actors/enemy_base.gd").tumbuh(GS.stage) * 1.7
	var satu: float = hp / (GS.atk() * (0.9 + 0.25 * GS.skill_mult(GS.root_element))) + 12.0
	return 0.4 * GS.kill_xp("boar", GS.stage) / satu + 0.3 * GS.meditation_rate(1.8)

func _hari() -> void:
	if ada("rinci"): print("   h%d tahap %d batu %d kas %d murid %d/%d(slot %d) karavan %d/%d sampai %d laba %d gudang %d barang ruang %d, kota %d" % [S.hari, GS.stage, GS.stones, S.kas.isi(), S.murid.jumlah(), S.murid.tempat(), _slot(), S.pasar.karavan().size(), S.pasar.karavan_maks(), S.pasar.s.sampai, S.pasar.s.laba, S.kas.isi_gudang().size(), S.kas.ruang(), _kota().size()])
	_urus()
	_diplomasi()
	_serbu()
	_dagang()
	if GS.stage < target or S.perang.ancaman().any(func(p: Dictionary) -> bool: return p.tiba <= S.hari + 1):      # semedi sampai lewat hari serangan berarti diundi
		c.menit += 12.0
		GS.gain_xp(12.0 * 60.0 * _laju())
		GS.stones += int(12.0 * 60.0 * 0.4 / 16.0 * 5.0 * (1.0 + GS.stage * 0.22))      # keping dari siluman
		_naik()
		W.day += 1
	else:      # tinggal menunggu: bersemedi
		c.menit += 3.0
		S.semedi(1)
		_naik()
	for i in 60:
		await process_frame
		if ui.kind != "": await baca()
		if S.hari >= W.day and S._antre.is_empty(): break
	await baca()
	for p: Dictionary in S.perang.s.p.duplicate():
		if p.tempur > 0: await _perang(p)

func _naik() -> void:
	for k in 4:
		var x: Dictionary = GS.can_breakthrough()
		if x.need_item != "" and GS.xp >= GS.xp_need() and GS.item_count(x.need_item) == 0: _racik(x.need_item)
		if not GS.can_breakthrough().ok or not GS.try_breakthrough(): return
		if GS.tribulation: GS.finish_tribulation(true)
		GS.sword = maxi(GS.sword, 10 + (GS.stage - 24) / 3)
		while not GS.skill_price(GS.root_element).is_empty() and GS.skill_price(GS.root_element).stage <= GS.stage and GS.stones > GS.skill_price(GS.root_element).stone * 3: if not GS.learn(GS.root_element): break
		_pohon()
		var tk := clampi(1 + (GS.stage - 24) / 12, 1, 5)
		for a: Array in [["senjata", _awalan()], ["jubah", "jub"]]:
			var id := "%s%d" % [a[1], tk]
			if GS.alat[a[0]] != id and _ongkos_beli(id) * 3 < GS.stones and _beli(id, 1): GS.pakai_alat(id)

func _racik(pil: String) -> void:
	if not ok(GS.recipe_open(pil), "resep %s tertutup pada tahap %d" % [pil, GS.stage]): return
	var habis := 0
	var kurang := []
	for b: String in D.RECIPES[pil].need:
		var n: int = D.RECIPES[pil].need[b] - GS.item_count(b)
		var ambil := mini(maxi(0, n), S.kas.gudang(b))
		if ambil > 0: S.kas.ambil(b, ambil); n -= ambil
		if n > 0:
			var h := GS.stones as int
			if not _beli(b, n): kurang.append([b, n, _ongkos_beli(b, n)])
			habis += h - GS.stones
	c.menit += 5.0
	if kurang.is_empty(): GS.craft(pil)
	elif c.get("kurang", "") != pil:
		c.kurang = pil
		print("   hari %d: %s belum bisa, kurang %s, batu %d" % [S.hari, pil, kurang, GS.stones])
	if habis > 0: c["pil_" + pil] = habis

func _kota() -> Array: return S.wilayah.D.W.keys().filter(func(k: String) -> bool: return S.wilayah.D.kota(k) and not S.pasar.tertutup(k) and GS.tingkat_liar(k)[1] <= GS.stage + 10)
func _termurah(id: String, n: int) -> String:
	var out := ""
	var h := 1 << 60
	for k: String in _kota():
		var x: int = S.pasar.harga_beli(k, id, n)
		if x > 0 and x < h: h = x; out = k
	return out
func _ongkos_beli(id: String, n := 1) -> int:
	var k := _termurah(id, n)
	return S.pasar.harga_beli(k, id, n) if k != "" else 1 << 50
## Sekaligus bila bisa, kalau stoknya tipis dicicil dari beberapa kota.
func _beli(id: String, n: int, gudang := false) -> bool:
	while n > 0:
		var ambil := n
		var k := _termurah(id, ambil)
		while k == "" and ambil > 1:
			ambil = (ambil + 1) / 2
			k = _termurah(id, ambil)
		if k == "" and D.ITEMS[id].buy > 0 and not gudang: return GS.buy(id, n)
		if k == "" or not S.pasar.beli(k, id, ambil, gudang): return false
		n -= ambil
	return true

func _urus() -> void:
	var simpan := 8000 + int(400.0 * pow(1.08, GS.stage - 24)) * 2
	if GS.stones > simpan: S.kas.setor(GS.stones - simpan)
	for x: Dictionary in S.murid.calon().duplicate(): if x.bakat >= 20 and S.murid.jumlah() < _slot() + 20 and S.murid.boleh_terima().ok: S.murid.terima(x.no)
	S.murid.isi_otomatis()
	_bengkel_()
	_kios()
	_misi_murid()
	for m: Dictionary in S.murid.semua().duplicate(): if S.murid.boleh_promosi(m.no).ok: S.murid.promosikan(m.no)
	var makan: int = int(S.murid.biaya_harian().porsi) * 4
	if S.kas.gudang("beras") < makan: _beli("beras", mini(makan - S.kas.gudang("beras"), S.kas.ruang()), true)
	var kosong: int = S.perang.kapasitas() - S.perang.prajurit()
	while kosong > 0 and not S.perang.rekrut(kosong).ok: kosong /= 2
	_bangun()
	for w: String in S.wilayah.milik("kita"):
		if w == "w63": continue
		var t: Dictionary = S.wilayah.boleh_bangun(w, "kemajuan")
		if t.ok and S.kas.isi() > t.biaya.stone * 5: S.wilayah.bangun_kemajuan(w)
		var i: Dictionary = S.wilayah.info(w)
		if i.garnisun.prajurit < 6 * S.wilayah.D.tingkat(w) and S.perang.prajurit() > S.perang.kapasitas() / 2: S.wilayah.tempatkan(w, 6 * S.wilayah.D.tingkat(w), i.garnisun.murid)

## Bengkel mengerjakan barang yang paling untung per tenaga, bahannya dibeli ke gudang bila kurang.
func _bengkel_() -> void:
	var bg: RefCounted = S.bangunan
	for jalur: String in bg.JALUR:
		if bg.pesanan().any(func(p: Dictionary) -> bool: return bg.RESEP[p.id][0] == jalur): continue
		var pilih := []
		for id: String in bg.RESEP:
			if bg.RESEP[id][0] != jalur or not bg.boleh_pesan(id, 1).ok: continue
			var n := maxi(1, int(bg.efek(jalur) / bg.tenaga(id)))
			var modal := 0
			for b: String in bg.RESEP[id][1]:
				var butuh: int = maxi(0, bg.RESEP[id][1][b] * n - S.kas.gudang(b))
				modal += _ongkos_beli(b, butuh) if butuh > 0 else 0
			var laku := 0
			for k: String in _kota(): laku = maxi(laku, S.pasar.harga_jual(k, id, n))
			if modal < S.kas.isi() / 4 and laku > modal * 1.1: pilih.append([laku - modal, id, n])
		if pilih.is_empty(): continue
		pilih.sort()
		var id: String = pilih[-1][1]
		var n: int = pilih[-1][2]
		var lengkap := true
		for b: String in bg.RESEP[id][1]:
			var butuh: int = bg.RESEP[id][1][b] * n - S.kas.gudang(b)
			if butuh > 0: lengkap = lengkap and S.kas.ruang() >= butuh and _beli(b, butuh, true)
		if lengkap: bg.pesan(id, n)
func _kios() -> void:
	for k: Dictionary in S.pasar.kios():
		if not k.buka or k.sisa > 0: continue
		var baik := [0.0]
		var isi: Dictionary = S.kas.isi_gudang()
		for id: String in isi:
			if id in ["beras", "kayu", "batu"] or isi[id] < 5: continue
			var h: int = mini(int(S.pasar.wajar(id) * 1.2), int(S.pasar._batas_jual(id)) if S.pasar._batas_jual(id) < INF else 1 << 30)
			if h < 1: continue
			var u: float = h * minf(isi[id] / 3.0, S.pasar.taksir_kios(k.no, id, h))
			if u > baik[0]: baik = [u, id, mini(isi[id], 40), h]
		if baik.size() > 1: S.pasar.atur_kios(k.no, baik[1], baik[2], baik[3])
func _misi_murid() -> void:
	for p: Dictionary in S.murid.papan_misi().duplicate():
		if S.murid.misi_jalan().size() >= S.murid.regu() or S.perang.ancaman().size() > 0 or fokus == "wilayah": return
		var siap_: Array = S.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0 and m.sehat > 0.8 and S.murid.umur(m) >= 15)
		siap_.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.tahap > b.tahap)
		var nos: Array = siap_.slice(0, p.maks).map(func(m: Dictionary) -> int: return m.no)
		if S.murid.boleh_kirim(p.no, nos).ok and S.murid.peluang_misi(p.no, nos) > 0.75: S.murid.kirim(p.no, nos)

const MAU := {"asrama": 8, "sawah": 6, "gudang": 6, "barak": 4, "klinik": 1, "pasar": 3, "penginapan": 3, "kedai_teh": 3, "alkimia": 3, "tempa": 3, "kebun": 5, "kebun_teh": 4, "kolam": 2, "menara": 3, "meditasi": 2, "paviliun_tamu": 1, "dermaga": 1, "kandang": 1, "tambang": 2, "penggergajian": 2, "perbendaharaan": 1, "tembok": 1, "formasi": 1, "arena": 1, "pustaka": 1, "dapur": 1, "tenun": 3, "taman": 1}
func _bangun() -> void:
	var bg: RefCounted = S.bangunan
	for k in 3:
		if bg.s.b.filter(func(b: Dictionary) -> bool: return b.sisa > 0).size() >= bg.tukang() + 1: return
		var mau := ""
		if fokus.begins_with("bangunan:"): mau = fokus.get_slice(":", 1)
		var butuh: int = {"kuil_dewa": 6, "klinik": 4, "paviliun_tamu": 3}.get(mau, 0)
		if mau != "" and bg.lv("aula") < butuh or fokus == "wilayah" and S.wilayah.penuh(): mau = "aula"
		if mau != "" and _garap(mau): continue
		if mau != "": return      # menabung untuk yang dituntut misi
		var pilih := []
		for id: String in MAU: if (bg.D.B[id][8] == 0 or _slot() < S.murid.jumlah()) and bg.D.B[id][4] <= bg.lv("aula") and bg.s.b.filter(func(b: Dictionary) -> bool: return b.id == id).size() < mini(MAU[id], bg.D.B[id][5]): pilih.append([bg.D.biaya(id, 1).stone, id])
		for b: Dictionary in bg.s.b: if b.sisa == 0 and (bg.D.B[b.id][8] == 0 or _slot() < S.murid.jumlah()) and (b.lv < mini(bg.lv("aula"), bg.D.B[b.id][3]) or b.id == "aula" and b.lv < 10): pilih.append([bg.D.biaya(b.id, b.lv + 1).stone, b.id])
		if pilih.is_empty(): return
		pilih.sort()
		if pilih[0][0] * 2 > S.kas.isi() or not _garap(pilih[0][1]): return
func _slot() -> int: return S.bangunan.s.b.reduce(func(n: int, b: Dictionary) -> int: return n + S.murid.kebutuhan(b.no), 0)
## Bangun baru atau naikkan yang paling rendah; bahan yang kurang dibeli ke gudang.
func _garap(id: String) -> bool:
	var bg: RefCounted = S.bangunan
	var ada_: Array = bg.s.b.filter(func(b: Dictionary) -> bool: return b.id == id)
	if ada_.any(func(b: Dictionary) -> bool: return b.sisa > 0) and (fokus.ends_with(id) or id == "aula"): return false
	ada_ = ada_.filter(func(b: Dictionary) -> bool: return b.sisa == 0 and b.lv < bg.D.B[id][3])
	var baru: bool = bg.s.b.filter(func(b: Dictionary) -> bool: return b.id == id).size() < mini(MAU.get(id, 1), bg.D.B[id][5])
	ada_.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.lv < y.lv)
	var biaya: Dictionary = bg.D.biaya(id, 1 if baru else ada_[0].lv + 1) if baru or ada_ else {}
	if biaya.is_empty() or S.kas.isi() < biaya.stone: return false
	for b: String in biaya:
		if b == "stone" or S.kas.gudang(b) >= biaya[b]: continue
		var n: int = biaya[b] - S.kas.gudang(b)
		if S.kas.ruang() < n: _lepas(n)
		if not _beli(b, n, true): return false
	if not baru: return bg.naik(ada_[0].no)
	var p := _cari_petak(id)
	return p.x >= 0 and bg.bangun(id, p)

## Gudang penuh: lepas yang paling banyak ke pasar mana pun.
func _lepas(n: int) -> void:
	for k: String in _kota():
		if S.kas.ruang() >= n: return
		_jual_di(k)
func _jual_di(k: String) -> int:
	var dapat := 0
	var isi: Dictionary = S.kas.isi_gudang()
	for id: String in isi:
		var sisa: int = {"beras": int(S.murid.biaya_harian().porsi) * 6, "kayu": 150, "batu": 200}.get(id, 0)
		if D.ITEMS[id].kind in ["khas", "inti"]: sisa = 8
		var n: int = isi[id] - sisa
		while n > 0:
			var h: int = S.pasar.harga_jual(k, id, n)
			if h > 0 and h <= S.pasar.kas_kota(k): if S.pasar.jual(k, id, n, true): dapat += h
			if h == 0 or h <= S.pasar.kas_kota(k): break
			n = n * 2 / 3
	return dapat

## Dua kota sehari: jual hasil gudang, lalu satu putaran beli murah jual mahal dari kantong sendiri. Karavan membawa sisanya.
func _dagang() -> void:
	var kota := _kota()
	kota.shuffle()
	for k: String in kota.slice(0, 2): _jual_di(k)
	if kota.size() > 1:
		var asal: String = kota[0]
		for ke: String in kota.slice(1, 4):
			for id: String in S.pasar.barang(asal):
				if D.ITEMS[id].kind == "terobosan" or not id in S.pasar.barang(ke): continue
				var n := 40
				while n > 1:
					var h: int = S.pasar.harga_beli(asal, id, n)
					var j: int = S.pasar.harga_jual(ke, id, n)
					if h > 0 and h < GS.stones / 2 and j > h * 1.08 and j <= S.pasar.kas_kota(ke):
						if S.pasar.beli(asal, id, n): S.pasar.jual(ke, id, n)
						break
					n /= 2
	if fokus == "karavan" and S.pasar.karavan().size() < S.pasar.karavan_maks():
		for b: String in ["garam", "teh", "sutra", "arak"]: if S.kas.gudang(b) < 40 and S.kas.ruang() > 40: _beli(b, 40, true)
	while S.pasar.karavan().size() < S.pasar.karavan_maks():
		var baik := {}
		for ke: String in kota:
			var muat := {}
			var isi: Dictionary = S.kas.isi_gudang()
			for id: String in isi: if id in S.pasar.barang(ke) and id != "beras" and isi[id] > 20 and not id in ["kayu", "batu"]: muat[id] = mini(60, isi[id] / 2)
			while muat.size() > 4: muat.erase(muat.keys()[0])
			if muat.is_empty(): continue
			var p: Dictionary = S.pasar.perkiraan(ke, muat)
			if p.why == "" and (fokus == "karavan" or p.untung > 0) and p.risiko < 0.35 and p.untung > baik.get("untung", -99999): baik = {"untung": p.untung, "ke": ke, "muat": muat}
		if baik.is_empty() or not S.pasar.kirim_karavan(baik.ke, baik.muat, []).ok: break

func _diplomasi() -> void:
	var kunjung := 0
	var ids: Array = S.faksi.daftar()
	ids.sort_custom(func(a: String, b: String) -> bool: return S.faksi.hubungan(a) > S.faksi.hubungan(b))
	for id: String in ids:
		if kunjung >= 5: return
		for j: String in ["lebur", "bawahan", "sekutu", "dagang", "damai", "hadiah"]:
			if j == "lebur" and fokus != "wilayah" and randf() < 0.7 or j == "damai" and fokus == "wilayah" and id == "crow": continue
			var t: Dictionary = S.faksi._tawar(id, j)
			if not t.ok or t.peluang < 0.3 or t.biaya * (2 if fokus == "bersatu" else 5) > S.kas.isi(): continue
			if j == "hadiah" and (S.faksi.hubungan(id) >= 75 or id in ["langit", "nether"] and fokus != "bersatu"): continue
			S.faksi.ajukan(id, j)
			kunjung += 1
			break

func _serbu() -> void:
	if S.wilayah.penuh() or S.perang.jalan().size() > 0 and S.perang.jalan().any(func(p: Dictionary) -> bool: return p.menyerang): return
	if fokus != "wilayah" and (S.hari % 5 != 0 or S.perang.ancaman().size() > 0): return
	var ikut: Array = S.murid.semua().filter(func(m: Dictionary) -> bool: return S.murid.boleh_tempur(m) and not m.tugas.begins_with("garnisun")).map(func(m: Dictionary) -> int: return m.no)
	var baik := ["", 0.6]
	for w: String in S.wilayah.D.W:
		if S.wilayah.pemilik(w) == "kita" or not S.wilayah.bertetangga_kita(w): continue
		var x: float = S.perang.taksir(w, S.perang.prajurit(), ikut)
		if x > baik[1] and S.perang.boleh_serang(w, S.perang.prajurit(), ikut).ok: baik = [w, x]
	if ada("rinci"): print("      serbu? prajurit %d murid %d baik %s" % [S.perang.prajurit(), ikut.size(), baik])
	if baik[0] != "": S.perang.serang(baik[0], S.perang.prajurit(), ikut)
	elif fokus == "wilayah":      # tidak ada yang kosong: nyatakan perang pada yang terlemah di sebelah
		for id: String in S.faksi.daftar():
			if S.faksi.status(id) in ["netral"] and S.faksi.daya(id) < S.faksi.daya_kita() * 0.6 and S.wilayah.milik(id).any(func(w: String) -> bool: return S.wilayah.bertetangga_kita(w)):
				S.faksi.ajukan(id, "perang")
				return

# ---------------------------------------------------------------- pertempuran di rumah
func _perang(p: Dictionary) -> void:
	var m: Node
	for x: Node in main.root.get_node("Entities").get_children(): if x.is_in_group("medan_perang"): m = x
	if not p.cerita or m == null or m.fase == "":
		B.pertempuran_usai.emit(S.perang.selesaikan(p.no).merged({"pemain_ikut": false}))
		return
	c.usai = {}
	var kira: float = S.perang.ramalan(p.no)
	var orang := [m.orang(0), m.orang(1)]
	var t := 0.0
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	var sengaja: bool = ada("kalah") and p.ulang == 0      # sekali kalah dulu: ketua berdiri di tengah lawan dengan darah tipis
	while c.usai.is_empty() and t < 300.0:
		if sengaja and m.fase == "tempur" and not pl().dead:
			pl().move_override = Vector2.ZERO
			if m.pasukan[1]: pl().position = m.pasukan[1][0].position
			GS.hp = minf(GS.hp, GS.max_hp() * 0.01)
			if ui.kind != "": ui.close()
			paused = false
			await physics_frame
			t += 1.0 / 60.0
			continue
		_langkah_medan(m)
		if ada("rinci") and m.fase == "tempur" and Engine.get_process_frames() % (10 if m._waktu < 2.0 else 60) == 0: print("      %.1f dtk orang %d/%d petarung %d/%d semangat %s ukur %s darah %d%%" % [m._waktu, m.orang(0), m.orang(1), m.pasukan[0].size(), m.pasukan[1].size(), m.semangat, m.ukur, 100 * GS.hp / GS.max_hp()])
		if ui.kind != "" and ui.kind != "talk": ui.close()
		paused = false
		await physics_frame
		t += 1.0 / 60.0
	pl().move_override = Vector2.ZERO
	var menang: bool = c.usai.get("menang", false)
	c.perang[int(not menang)] += 1
	c.menit += t / 60.0 + 1.0
	print("   perang cerita %s ke-%d (undian %.2f): %s %.0f dtk, sisa %d/%d lawan %d/%d, gugur %d, medan %.0f dtk, semangat %s, tumbang %s" % [p.faksi, p.ulang, kira, "MENANG" if menang else "KALAH", t, c.usai.get("sisa_kita", -1), orang[0], c.usai.get("sisa_lawan", -1), orang[1], c.usai.get("gugur", []).size(), m._waktu if is_instance_valid(m) else -1.0, m.semangat if is_instance_valid(m) else [], m.ukur if is_instance_valid(m) else {}])
	await until(func() -> bool: return not pl().dead, 8.0)
	if ui.kind == "dead": ui.close()
	paused = false
	for i in 30: await process_frame

func _langkah_medan(m: Node) -> void:
	var p := pl()
	p.move_override = Vector2.ZERO
	if m.fase == "siap":
		if p.position.distance_to(m.tengah) > 200.0: p.position = m._titik(m.tengah - m.arah * 40.0)
		return
	if m.fase != "tempur" or p.dead or ada("diam"): return
	var best := INF
	var e: Node2D
	for u: Node2D in m.pasukan[1]: if u.position.distance_to(p.position) < best: best = u.position.distance_to(p.position); e = u
	if e == null: return
	p.aim_override = e.position
	if best > 24.0: p.move_override = p.position.direction_to(e.position)
	_tebas(best)
	if best < 90.0 and Engine.get_process_frames() % 14 == 0: _rapal()
	if GS.hp < GS.max_hp() * 0.35 and Engine.get_process_frames() % 60 == 0:
		if GS.item_count("p_heal2") == 0: _beli("p_heal2", 4)
		GS.use_pill("p_heal2")

# ---------------------------------------------------------------- sesudah tamat
func _bebas() -> void:
	ok(GS.bendera.has("tamat2"), "tamat2 tidak terpasang")
	fokus = ""
	await pergi("w63")
	var h0: int = S.hari
	for i in 20: await _hari()
	ok(S.hari >= h0 + 20, "hari berhenti sesudah tamat")
	for x: String in S.periksa(): ok(false, "sesudah tamat: " + x)
	for n in W.npcs.duplicate(): await bicara(n.id)
	for w in ["surga", "w33", "w46", "w06"]:
		await pergi(w)
		for n in W.npcs.duplicate(): await bicara(n.id)
	GS.quest_info()
	print("sesudah tamat: 20 hari, bersih %d, kas %d" % [_bersih(), S.kas.isi()])
	_muat_ulang()
