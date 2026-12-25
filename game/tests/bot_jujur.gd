extends SceneTree
## Bot jujur: bermain dari awal tanpa mengubah stat, barang, posisi, atau musuh. Mengukur waktu, kematian, dan pil tiap quest.
## ./run.sh headless --fixed-fps 60 -s res://tests/bot_jujur.gd -- --root=api --seed=7 --menit=35
## Sesi panjang: --lanjut=nama menyimpan sebelum batas waktu run.sh (kode keluar 9); jalankan lagi dengan argumen sama sampai "SELESAI".
## Sesi berjendela: WAKTU=400 ./run.sh win -s res://tests/bot_jujur.gd -- --pantau --menit=5   (gambar hidup; fps dan memori dicetak tiap 15 detik)
## Mulai di tengah cerita: --dari=<id misi> [--sampai=<id misi>] memberi ranah, pedang, dan jurus yang wajar untuk titik itu.
## Satu bab saja: --bab=1..8, dari keadaan wajar di awal bab itu; bab yang berbeda boleh berjalan bersamaan. Bab 9: main_babak2.gd -- --bab=9 --sampai=9.
## Misi rintis (dapur, lapak, tugas, serbuan, topeng, karavan, sekutu) dijalankan rintis() lewat API Sekte yang sama dengan layarnya.
## Dao Point dibuka menurut GS.dao.saran() dan senjata diganti menurut lawannya; --polos = tanpa pohon dan hanya Jian, untuk membandingkan.
## Kemampuannya sengaja sedang: bidikan digoyang, ada waktu reaksi, sebagian serangan tidak dihindari (--elak=0.6).
var D: GDScript      # bukan preload: data.gd menarik skrip yang memakai autoload, yang belum ada saat skrip utama disusun
const HABITAT := {"wolf": [1, 2], "boar": [1, 2], "snake": [], "rogue": [2, 4, 11, 5], "icewolf": [3], "firespirit": [5], "golem": [4, 3]}
const Aktif := preload("res://logic/jurus/aktif.gd")
const DEEP_HUNT := 260.0
var W: Node
var GS: Node
var S: Node
var main: Node
var ui: Node
var pl: Node2D
var mgr: Node2D
var cb: Node2D
var T0 := 0.0
var clock := 0.0
var limit := 2100.0
var dodge := 0.6
var over := false
var lompat := 0.0              # detik yang dilompati menunggu hari berganti
var deaths := 0
var pills := 0
var hits := {}
var last_hit := ""
var rolled := {}
var stat := {}
var rows: Array[String] = []
var aim_t := 0.0
var aim_j := Vector2.ZERO
var idle_t := 0.0
var still := Vector2.ZERO
var stuck := 0
var talk_sec := 0.0
var mode := ""
var modes := {}
var kills := {}
var pakai := {}                # jenis senjata -> berapa kali dipilih
var foe_at := {}               # id musuh -> [posisi, detik diam] saat mengejar
var jam := {}                  # jenis -> kejadian macet

func arg(k: String, def: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def

func _initialize() -> void: _run()

func _run() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	W = root.get_node("World"); GS = root.get_node("GS"); S = root.get_node("Sekte")
	var bus: Node = root.get_node("Bus")
	var bab := int(arg("bab", "0"))
	var isi: Array = D.QUESTS.filter(func(q: Dictionary) -> bool: return q.bab == bab).map(func(q: Dictionary) -> String: return q.id)
	var dari: String = arg("dari", isi[0] if bab > 1 else "")
	var id: String = arg("lanjut", str(OS.get_process_id())) + ("_bab%d" % bab if bab else "")
	GS.save_path = "user://save_uji_jujur_%s.json" % id
	var note := "user://save_uji_jujur_%s.catatan" % id
	var resume: bool = FileAccess.file_exists(note)
	limit = float(arg("menit", "35")) * 60.0
	dodge = float(arg("elak", "0.6"))
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	ui = main.ui
	ui.cfg_path = "user://settings_uji_jujur_%s.cfg" % id
	seed(int(arg("seed", "7")))
	var old: Dictionary = {}
	if resume:
		old = str_to_var(FileAccess.get_file_as_string(note))
		for k in ["clock", "deaths", "pills", "hits", "stuck", "talk_sec", "jam", "lompat", "pakai"]: set(k, old[k])
		seed(int(arg("seed", "7")) + int(clock))
		ui.continue_game()
	else: ui.begin(arg("root", "api"))
	while not ui.playing: await process_frame
	if "--pantau" in OS.get_cmdline_user_args(): process_frame.connect(_ukur)
	else: ui.hud.process_mode = Node.PROCESS_MODE_DISABLED
	if not resume and dari != "": _loncat(dari)
	_ikat()
	bus.player_died.connect(func() -> void:
		deaths += 1
		var near := []
		for e in foes(): if e.position.distance_to(pl.position) < 200.0: near.append("%s%d" % [e.kind, e.level])
		print("    MATI %.1f mnt %s lapis %d, %s, jarak %d petak, lawan %s" % [clock / 60.0, GS.quest_info().title, GS.stage + 1, last_hit, pl.position.distance_to(W.spawn) / 16.0, near]))
	bus.damage_popup.connect(func(_p: Vector2, n: int, el: String, me: bool) -> void:
		if me: hits[el] = hits.get(el, 0) + n; last_hit = "%s %d" % [el, n])
	bus.enemy_killed.connect(func(k: String, _l: int, _p: Vector2) -> void: kills[k] = kills.get(k, 0) + 1)
	if not resume: print("benih %d akar %s elak %.1f" % [GS.world_seed, GS.root_element, dodge])
	var akhir: int = D.misi(arg("sampai", "")) if arg("sampai", "") != "" else D.misi(isi[-1]) if bab else D.awal_babak_dua() - 1
	while not over and GS.quest <= akhir:
		var q: int = GS.quest
		stat = {"t": clock, "d": deaths, "p": pills, "s": GS.stage, "talk": talk_sec}
		kills = {}; modes = {}
		if not old.is_empty(): stat = old.stat; kills = old.kills; modes = old.modes; old = {}
		while GS.quest == q and not over:
			await step_quest()
			if arg("lanjut", "") != "" and Time.get_ticks_msec() > 150000 and not pl.dead and threats().is_empty():
				while paused: await process_frame
				GS.save_game()
				var f := FileAccess.open(note, FileAccess.WRITE)
				f.store_string(var_to_str({"clock": clock, "deaths": deaths, "pills": pills, "hits": hits, "stuck": stuck, "talk_sec": talk_sec, "jam": jam, "lompat": lompat, "pakai": pakai, "stat": stat, "kills": kills, "modes": modes}))
				f.close()
				GS.playing = false
				quit(9)
				return
		var line := "%-26s %5.1f mnt (sampai %4.1f) mati %d pil %d lapis %d->%d batu %d pedang %d bunuh %s waktu %s" % [D.QUESTS[q].title, (clock - stat.t) / 60.0, clock / 60.0, deaths - stat.d, pills - stat.p, stat.s + 1, GS.stage + 1, GS.stones, GS.sword, kills, bulat()]
		if over: line = "BELUM  " + line
		print(line)
	if not _semua.is_empty():
		_semua.sort()
		print("PANTAU total %d bingkai: median %.1f ms, p99 %.1f, p99,9 %.1f, terburuk %.1f" % [_semua.size(), _semua[_semua.size() / 2], _semua[int(_semua.size() * 0.99)], _semua[int(_semua.size() * 0.999)], _semua[-1]])
	print("SELESAI misi %d, %.1f mnt (menunggu %.1f), mati %d, tertahan %d, baca %.0f dtk, macet %s, luka %s, tas %s jurus %s, senjata %s, Dao %d dari %d, petak %s" % [GS.quest, clock / 60.0, lompat / 60.0, deaths, stuck, talk_sec, jam, hits, GS.inv, GS.skills, pakai, GS.dao.terpakai(), GS.dao.jatah(), GS.petak])
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	DirAccess.remove_absolute(GS.save_path.get_basename() + "_v3.3.json")      # salinan yang dibuat isi_rintis
	DirAccess.remove_absolute(ui.cfg_path)
	DirAccess.remove_absolute(note)
	GS.playing = false
	main.queue_free()
	await process_frame
	quit(int(over))

# ---------------------------------------------------------------- waktu
## Dunia baru (mulai atau pindah peta): simpan simpul-simpulnya dan matikan yang hanya menggambar.
func _ikat() -> void:
	pl = get_first_node_in_group("player"); cb = get_first_node_in_group("combat")
	mgr = main.root.get_node("Entities/Enemies")
	main.root.get_node("Vfx").set("pl", pl)
	if process_frame.is_connected(_ukur): return
	for n in ["Terrain", "WaterView", "Fx", "Vfx", "Lighting", "WeatherView", "Entities/Objects"]: main.root.get_node(n).process_mode = Node.PROCESS_MODE_DISABLED

func _loncat(id: String) -> void:
	GS.quest = D.misi(id)
	var q0: Dictionary = D.QUESTS[GS.quest]
	for q in D.QUESTS.slice(0, GS.quest): if q.type == "stage": GS.stage = maxi(GS.stage, q.goal)
	GS.stage = int(arg("tingkat", str(GS.stage)))
	GS.sword = mini(D.SWORD_MAX, GS.stage / 2)
	for s in D.SKILLS: GS.skills[s] = 1
	GS.skills[GS.root_element] = clampi(GS.stage / 3, 1, D.SKILL_MAX)
	GS.stones = 400 + GS.stage * 60
	GS.inv = {"p_heal": 5, "p_qi": 3}
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	for b in ["kenal_laras", "kenal_bayu", "kenal_kirana", "punya_cermin", "laras_pulang", "teman_laras", "teman_bayu"]: GS.bendera[b] = true
	isi_rintis(GS)
	main.pergi("embun" if q0.type == "go" else q0.peta)

## Hasil rintisan dari misi yang diloncati diisi dengan cara yang sama seperti simpanan versi lama, termasuk senjata hadiahnya.
static func isi_rintis(GS: Node) -> void:
	GS.save_game()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GS.save_path))
	d.babak2.erase("rintis")
	d.versi = "3.3"
	FileAccess.open(GS.save_path, FileAccess.WRITE).store_string(JSON.stringify(d))
	GS.load_game()

func berlayar(id: String) -> void:
	if W.peta == id: return
	mode = "jalan"
	if not await path_to(W.gerbang, 40.0, 120.0): return
	ui.berlayar(id)
	for k in 600:
		if W.peta == id and ui.kind != "loading": break
		await process_frame
	_ikat()
	foe_at.clear()

## Baca adegan sampai habis. Jawaban pilihan acak, waktu bacanya dihitung.
func baca() -> void:
	for k in 4000:
		if ui.kind != "talk": break
		var p: Node = ui.panel
		if p._memilih:
			var b: Array = p._choices.get_children().filter(func(x: Button) -> bool: return not x.disabled)
			b[randi() % b.size()].pressed.emit()
		elif p._selesai: ui.close()
		else:
			if p._text.visible_characters >= 0: talk_sec += p._text.text.split(" ").size() / 3.3
			p.advance()
		await process_frame
	while paused and ui.kind == "": await process_frame

func tick() -> void:
	if "--bos" in OS.get_cmdline_user_args() and Engine.get_process_frames() % 600 == 0:
		for e in foes(): if e.is_boss: print("BOS %.1f mnt %s hp %d%% keadaan %d %s jarak %d, pemain hp %d%% qi %d, cara %s" % [clock / 60.0, e.kind, e.hp * 100 / e.max_hp, e.state, e.atk, e.position.distance_to(pl.position), GS.hp * 100 / GS.max_hp(), GS.qi, mode])
	await physics_frame
	if ui.kind == "talk": await baca()
	if paused:                     # panel terbuka (naik ranah): tutup
		if ui.kind != "": ui.close()
		return
	clock += 1.0 / 60.0
	modes[mode] = modes.get(mode, 0.0) + 1.0 / 60.0
	if clock > limit: over = true
	if int(clock * 60.0) % 60 == 0: _watch_foes()
	aim_t -= 1.0 / 60.0
	if aim_t <= 0.0: aim_t = 0.15; aim_j = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 9.0)
	if GS.hp < GS.max_hp() * 0.42 and not pl.dead and GS.item_count("p_heal") > 0:
		if GS.use_pill("p_heal"): pills += 1
	if GS.can_breakthrough().ok and not GS.can_breakthrough().major and threats().is_empty(): GS.try_breakthrough()

func bulat() -> String:
	var a := []
	for k in modes: if modes[k] >= 1.0: a.append("%s %d" % [k, modes[k]])
	return ", ".join(a)

## Pengejar yang tidak bergerak 4 detik padahal jauh dari pemain = macet.
func _watch_foes() -> void:
	var now := {}
	for e in threats():
		var id: int = e.get_instance_id()
		var was: Array = foe_at.get(id, [Vector2.INF, 0])
		var idle: bool = e.state == 2 and e.position.distance_to(was[0]) < 3.0 and e.position.distance_to(pl.position) > 90.0 and e.freeze_t <= 0.0 and e.stun_t <= 0.0
		now[id] = [e.position, was[1] + 1 if idle else 0]
		if now[id][1] == 4:
			jam[e.kind] = jam.get(e.kind, 0) + 1
			print("    MACET %s%d di %s, pemain %s, jalur %d, api %.1f takut %.1f terlihat %s" % [e.kind, e.level, e.position, pl.position, e._path.size(), W.burn[W.idx(e.position)], e.fear_t, e.los(pl.position)])
	foe_at = now

var _ms := PackedFloat32Array()
var _semua := PackedFloat32Array()
var _us := 0
var _lap := 0
func _ukur() -> void:
	var t := Time.get_ticks_usec()
	if _us > 0: _ms.append((t - _us) / 1000.0)
	_us = t
	if _lap == 0: _lap = t
	if t - _lap < 15000000: return
	var n := _ms.size()
	var sum := 0.0
	for x in _ms: sum += x
	_semua.append_array(_ms)
	_ms.sort()
	print("PANTAU %4.0f dtk  %.1f fps  p99 %.1f ms  terburuk %.1f ms  >33ms: %d  memori %.1f MB  video %.1f MB  objek %d  simpul %d  yatim %d  %s %s" % [clock, n * 1000.0 / sum, _ms[int(n * 0.99)], _ms[n - 1],
		Array(_ms).filter(func(x: float) -> bool: return x > 33.4).size(), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), GS.quest_info().title, W.tile(pl.position)])
	_ms.clear()
	_lap = t
	_us = Time.get_ticks_usec()

func rest_sec(s: float) -> void:
	for k in int(s * 60.0): await tick()

func foes() -> Array: return get_nodes_in_group("enemies")
func threats() -> Array:
	return foes().filter(func(e: Node2D) -> bool: return e.state >= 2 and e.state != 6 and e.position.distance_to(pl.position) < 230.0)

# ---------------------------------------------------------------- bertarung
func fight(prey: Node2D = null) -> void:
	var was := mode
	mode = "tarung"
	var t := 0.0
	var side := 1.0
	var awal: Node2D = prey if prey != null else seen_foe("")
	if awal != null: _bersiap(awal.kind, awal.laku)
	while not over and not pl.dead:
		var th := threats()
		if prey != null and (not is_instance_valid(prey) or prey.hp <= 0.0): prey = null
		if prey != null and not th.has(prey): th.append(prey)
		if th.is_empty(): break
		th.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.distance_squared_to(pl.position) < b.position.distance_squared_to(pl.position))
		var e: Node2D = th[0]
		var to: Vector2 = e.position - pl.position
		var near: float = e.hit_dist(pl.position)
		t += 1.0 / 60.0
		if t > 60.0 and prey != null and prey.state == 0: break
		if t > 150.0: print("    tarung terlalu lama lawan %s%d di %s, pemain %s" % [e.kind, e.level, e.position, pl.position]); break
		pl.aim_override = e.position + aim_j
		var jangkau: float = D.Senjata.SENJATA[GS.jenis_senjata()].combo[0][3]
		var jauh := jangkau > 100.0
		var mv := to.normalized() if near > (120.0 if jauh else jangkau * 0.65) else -to.normalized() if jauh and near < 55.0 else to.orthogonal().normalized() * 0.35 * side
		if near > 70.0 and int(t * 60.0) % 60 == 59 and not e.los(pl.position):
			await path_to(e.position, 60.0, 3.0, false)
			continue
		if GS.hp < GS.max_hp() * 0.3 and GS.item_count("p_heal") == 0:      # mundur ke sekte
			mv = pl.position.direction_to(W.spawn)
			var p: Array[Vector2i] = mgr.path(pl.position, W.spawn)
			if p.size() > 2: mv = pl.position.direction_to(W.center(p[2]))
			if pl.cooldowns.get("dash", 0.0) <= 0.0: pl.move_override = mv; pl.dash()
		else:
			for x: Node2D in th:      # hindari serangan yang hampir lepas
				if x.state != 3 or x.t > 0.2: continue
				var key := "%d %d" % [x.get_instance_id(), int((clock + x.t) * 4.0)]
				if rolled.has(key): continue
				rolled[key] = true
				if randf() < dodge and pl.position.distance_to(x.position) < 200.0:
					side = -side
					pl.move_override = (pl.position - x.position).normalized().rotated(1.3 * side)
					pl.dash()
			for m in cb.marks:
				if m.p.distance_to(pl.position) < m.r + 6.0: mv = (pl.position - m.p).normalized()
			if near < 190.0 and e.los(pl.position) and _cast(near): pass
			elif near < (170.0 if jauh else jangkau - 1.0):
				if jauh and near > 55.0 and mv.length() < 0.5: mv = Vector2.ZERO      # berdiri: busur lebih lemah sambil jalan
				pl._hold_attack = pl._jenis == "busur" and pl._tarik < 0.9      # tali ditarik penuh, lalu dilepas
				if pl._tarik < 0.0: pl.attack()
		pl.move_override = mv
		if W.burn[W.idx(pl.position + mv * 18.0)] > 0.0: pl.move_override = mv.rotated(1.6 * side)
		await tick()
	pl.move_override = Vector2.ZERO
	pl._hold_attack = false
	if pl.dead: await until_alive()
	else: await recover()
	mode = was

## Jurus siap pertama di petak yang sampai ke sasaran. Jurus lama hanya dari jauh, seperti pemain yang menebas begitu dekat.
func _cast(near: float) -> bool:
	if int(clock * 60.0) % 20 or pl._atk_t > 0.0 or pl._tarik >= 0.0: return false
	for id: String in GS.petak:
		if id == "" or id == "tanah" and GS.root_element != "tanah" or pl.cooldowns.get(id, 0.0) > 0.0 or GS.dao.dilarang(id): continue
		var a: Dictionary = Aktif.AKTIF.get(id, {})
		if a.is_empty():
			if not GS.skills.has(id) or near < 30.0 and D.Senjata.SENJATA[GS.jenis_senjata()].combo[0][3] < 100.0: continue
			a = D.SKILLS[id]
		elif not Aktif.senjata(id) in ["", GS.jenis_senjata()]: continue
		elif near > (float(a.p.get("jauh", 210.0)) if not a.pola in ["kerucut", "perisai"] else float(a.p.get("r", 60.0))) * 0.8: continue
		if GS.qi >= a.qi: pl.cast(id); return true
	return false

# ---------------------------------------------------------------- pohon jurus dan senjata
func _bersiap(kind := "", laku := "") -> void:
	if "--polos" in OS.get_cmdline_user_args() or pl.dead: return
	var was: String = GS.alat.senjata
	if kind != "": pilih_senjata(GS, kind, laku)
	if GS.alat.senjata != was: pakai[GS.jenis_senjata()] = pakai.get(GS.jenis_senjata(), 0) + 1
	var n := tata_diri(GS)
	if n: print("    Dao %d/%d (%s): %s" % [GS.dao.terpakai(), GS.dao.jatah(), GS.jenis_senjata(), ", ".join(n)])

## Seperti pemain wajar: poin dihabiskan menurut saran(), jurus baru masuk petak, jubah dan jimat terbaik dipakai. -> nama simpul yang dibuka. Dipakai juga tamat.gd dan playthrough.gd.
static func tata_diri(GS: Node) -> Array:
	var baru := []
	while GS.dao.poin() > 0:      # berhenti saat semua saran masih kurang poin: menabung untuk dao
		var bisa: Array = GS.dao.saran().filter(func(id: String) -> bool: return GS.dao.boleh(id).ok and not GS.dao.simpul()[id].e.any(func(e: Variant) -> bool: return e is Array and e[0] == "larang"))
		if bisa.is_empty(): break
		var id: String = bisa[1 if GS.dao.terpakai() % 3 == 2 and bisa.size() > 1 else 0]      # tiap poin ketiga mencicipi cabang lain
		GS.dao.buka(id)
		baru.append(GS.dao.simpul()[id].n)
	for slot: String in ["jubah", "jimat"]:
		for id: String in GS.inv.keys(): if GS._jenis(id) == slot and int(id.right(1)) > int(GS.alat[slot].right(1)): GS.pakai_alat(id)
	var buka: Array = GS.dao.jurus_terbuka().filter(func(id: String) -> bool: return Aktif.senjata(id) in ["", GS.jenis_senjata()])
	if buka:
		var lama: Array = GS.D.SKILLS.keys().filter(func(id: String) -> bool: return GS.skills.has(id) and id != GS.root_element and id != "tanah")
		var isi: Array = ([GS.root_element] + buka + lama).slice(0, 5)
		while isi.size() < 5: isi.append("")
		GS.petak.assign(isi)
	return baru

## Senjata yang paling mempan ke lawan ini, dihitung dengan mutu barang dan simpul cabangnya. Yang di tangan tetap dipakai bila bedanya tipis.
static func pilih_senjata(GS: Node, kind: String, laku := "") -> void:
	var L: GDScript = GS.D.Senjata
	var nilai := func(id: String) -> float: return L.lawan(kind, laku, L.jenis(id)) * (1.0 + GS.D.ALAT.senjata.bonus * int(id.right(1))) * (1.0 + GS.dao.n(L.jenis(id) + "_daya"))
	var baik: String = GS.alat.senjata
	for id: String in [GS.alat.siaga, ""] + GS.inv.keys().filter(func(x: String) -> bool: return GS._jenis(x) == "senjata"):
		if nilai.call(id) > nilai.call(baik) * (1.05 if baik == GS.alat.senjata else 1.0): baik = id
	if baik == GS.alat.senjata: return
	if baik == GS.alat.siaga and GS.boleh_siaga(): GS.tukar_senjata()
	elif baik == "": GS.lepas_alat("senjata")
	else: GS.pakai_alat(baik)

func until_alive() -> void:
	var t := 0.0
	while pl.dead and t < 10.0:
		await tick()
		t += 1.0 / 60.0
	await rest_sec(0.5)

## Pulih dengan duduk bila aman.
func recover() -> void:
	if GS.hp > GS.max_hp() * 0.6 or not threats().is_empty(): return
	var was := mode
	mode = "pulih"
	pl.move_override = Vector2.ZERO
	await rest_sec(1.2)
	var t := 0.0
	while GS.hp < GS.max_hp() * 0.92 and not over and not pl.dead and t < 40.0:
		if not threats().is_empty(): break
		if not pl.meditating: pl.meditate()
		await tick()
		t += 1.0 / 60.0
	pl._stop_meditation()
	mode = was

# ---------------------------------------------------------------- berjalan
func path_to(to: Vector2, near: float, sec: float, wary := true, stop := Callable()) -> bool:
	var p: Array[Vector2i] = mgr.path(pl.position, to)
	var k := 0
	var t := 0.0
	var seen: Vector2 = pl.position
	var slow := 0
	while not over and t < sec:
		if pl.dead: await until_alive(); return false
		if pl.position.distance_to(to) < near: break
		if stop.is_valid() and stop.call(): break
		if wary and threats().any(func(e: Node2D) -> bool: return e.position.distance_to(pl.position) < 150.0):
			await fight()
			p = mgr.path(pl.position, to); k = 0
			continue
		if k >= p.size():
			p = mgr.path(pl.position, to); k = 0
			if p.size() <= 1: break
		# potong sudut: langsung ke titik terjauh yang lurus
		var at: Vector2 = W.center(p[k])
		if pl.position.distance_to(at) < 7.0: k += 1; continue
		pl.move_override = pl.position.direction_to(at)
		pl.aim_override = pl.position + pl.move_override * 60.0
		await tick()
		t += 1.0 / 60.0
		slow = slow + 1 if pl.position.distance_to(seen) < 0.3 else 0
		seen = pl.position
		if slow >= 45:
			slow = 0
			stuck += 1
			print("    tertahan di petak %s %s menuju %s titik %s air %.2f arus %s api %.1f duduk %s pusing %.1f laju %s jeda %s benda %s" % [W.tile(pl.position), pl.position - W.center(W.tile(pl.position)), W.tile(to), p[k] - W.tile(pl.position) if k < p.size() else "-", W.depth_at(pl.position), W.flow_at(pl.position), W.burn[W.idx(pl.position)], pl.meditating, pl._stun, pl.vel, paused, foes().filter(func(e: Node2D) -> bool: return e.position.distance_to(pl.position) < 40.0).map(func(e: Node2D) -> String: return "%s:%d" % [e.kind, e.state])])
			pl.move_override = Vector2.from_angle(randf() * TAU); pl.dash()
			await rest_sec(0.4)
			p = mgr.path(pl.position, to); k = 0
	pl.move_override = Vector2.ZERO
	return pl.position.distance_to(to) < near + 4.0

func npc(id: String) -> Vector2:
	for n in W.npcs: if n.id == id: return n.pos
	return W.spawn

func visit(id: String) -> bool:
	if pl.position.distance_to(npc(id)) > 30.0 and not await path_to(npc(id) + Vector2(0, 18), 14.0, 120.0): return false
	return true

func talk(id: String) -> void:
	mode = "jalan"
	if not await visit(id): return
	pl.interact()
	await process_frame
	await baca()
	for k in 200:
		if not paused and ui.kind == "": break
		if ui.kind != "": ui.close()
		await process_frame

# ---------------------------------------------------------------- mencari
func nearest_obj(o: int, avoid := {}) -> Vector2i:
	var best := INF
	var out := Vector2i(-1, -1)
	for j in 65536:
		if W.obj[j] != o or avoid.has(j): continue
		var t := Vector2i(j & 255, j >> 8)
		var d: float = W.center(t).distance_to(pl.position) + (W.center(t).distance_to(W.spawn) * 0.3)
		if d < best: best = d; out = t
	return out

func gather(id: String, n: int) -> void:
	var o: int = {"herb": W.O.HERB, "lotus": W.O.LOTUS, "flame": W.O.FLAMEFLOWER, "ore": W.O.ORE}[id]
	var bad := {}
	mode = "petik"
	var tries := 0
	while GS.item_count(id) < n and not over and tries < 60:
		tries += 1
		var t := nearest_obj(o, bad)
		if t.x < 0: await rest_sec(5.0); return
		if not await path_to(W.center(t), 20.0 if id == "ore" else 14.0, 60.0) and W.obj[t.y * 256 + t.x] == o:
			if pl.position.distance_to(W.center(t)) > 26.0: bad[t.y * 256 + t.x] = true; continue
		pl.interact()
		await rest_sec(1.0)
		if W.obj[t.y * 256 + t.x] == o and W.burn[t.y * 256 + t.x] <= 0.0: bad[t.y * 256 + t.x] = true

func seen_foe(kind: String) -> Node2D:
	var best: Node2D = null
	for e in foes():
		if kind != "" and e.kind != kind: continue
		if e.position.distance_to(pl.position) < DEEP_HUNT and (best == null or e.position.distance_to(pl.position) < best.position.distance_to(pl.position)): best = e
	return best

func hunt(kind: String) -> void:
	mode = "buru"
	var e := seen_foe(kind)
	if e != null:
		await path_to(e.position, 120.0, 8.0, true, func() -> bool: return seen_foe(kind) == null or seen_foe(kind).position.distance_to(pl.position) < 130.0)
		if is_instance_valid(e) and e.hp > 0.0 and e.position.distance_to(pl.position) < DEEP_HUNT and not pl.dead: await fight(e)
		await rest_sec(0.8)        # memungut
		return
	var to := pl.position
	var hint: Variant = GS.quest_info().target
	if kind != "" and kind in GS.buruan() and hint is Vector2: to = hint
	else:
		var want: Array = HABITAT.get(kind, [1, 2])
		for k in 4000:
			var t := Vector2i(randi_range(20, 235), randi_range(20, 235))
			var i := t.y * 256 + t.x
			var d: float = W.center(t).distance_to(pl.position) / 16.0
			var far: float = W.center(t).distance_to(W.spawn) / 16.0
			if far < 22.0 or d > 20.0 + k * 0.02 or W.cliff[i] or W.solid[i] or W.obj[i]: continue
			if kind == "snake" and W.center(t).distance_to(W.boss_naga) < 45 * 16.0: continue
			if kind == "snake" and not (W.water[i] > 0.25 and W.water[i] < 0.9): continue
			if kind != "snake" and (W.water[i] > 0.3 or not W.ground[i] in want): continue
			to = W.center(t); break
	await path_to(to, 24.0, 25.0, true, func() -> bool: return seen_foe(kind) != null)

func buy_up() -> void:
	mode = "toko"
	for id: String in ["kip1", "bus1"]:      # senjata baru di toko sejak bab 2: dibeli sekali bila uangnya longgar
		if "--polos" in OS.get_cmdline_user_args() or GS.item_count(id) > 0 or id in GS.alat.values() or GS.stones < D.ITEMS[id].buy + 200: continue
		if GS.buy(id): print("    membeli ", D.ITEMS[id].name)
	while GS.item_count("p_heal") < 5 and GS.stones >= 20 + 40: GS.buy("p_heal"); await rest_sec(0.3)
	# tempa dan jurus akar, sisakan sedikit
	var c: Dictionary = GS.sword_price()
	if not c.is_empty() and GS.stones >= c.stone + D.ITEMS.ore.buy * maxi(0, c.ore - GS.item_count("ore")) + 80:
		if GS.item_count("ore") < c.ore: GS.buy("ore", c.ore - GS.item_count("ore"))
		GS.upgrade_sword(); await rest_sec(1.0)
	c = GS.skill_price(GS.root_element)
	if not c.is_empty() and GS.stage >= c.stage and GS.stones >= c.stone + 100 and await visit("kitab"): GS.learn(GS.root_element); await rest_sec(1.0)

func cultivate(to_xp: float) -> void:
	mode = "jalan"
	var best := Vector2.INF
	for c in W.crystals: if best == Vector2.INF or pl.position.distance_to(c) < pl.position.distance_to(best): best = c
	if pl.position.distance_to(best) > 24.0: await path_to(best, 22.0, 90.0)
	mode = "meditasi"
	var s: int = GS.stage
	while GS.xp < to_xp and GS.stage == s and not over and not pl.dead:
		if not threats().is_empty(): await fight(); return
		if not pl.meditating: pl.meditate()
		await tick()
	pl._stop_meditation()

# ---------------------------------------------------------------- quest
func step_quest() -> void:
	if pl.dead: await until_alive()
	var q: Dictionary = D.QUESTS[GS.quest]
	var tujuan: String = GS.tujuan_peta()
	if q.type == "stage" and not GS.quest_ready(): tujuan = "embun"
	if tujuan != "" and tujuan != W.peta: await berlayar(tujuan); return
	if q.type == "sekte" and not GS.quest_ready() or q.get("serbu", false) and _medan() != null and _medan().fase in ["siap", "tempur"]: await _rintis(q); return
	_bersiap()
	if GS.quest_ready():
		if q.npc == "": await rest_sec(0.5); return
		await talk(q.npc)
		if GS.quest > 3 and GS.stones > 80 and W.peta == "embun": await visit("pedagang"); await buy_up()
		return
	match q.type:
		"collect":
			if q.what in ["herb", "lotus", "flame", "ore"]: await gather(q.what, q.goal)
			else: await hunt(GS.buruan()[0])
		"tempat": await path_to(W.tempat[q.what], 30.0, 120.0)
		"kill":
			if D.ENEMIES[q.what].get("boss", false): await boss(q.what)
			else: await hunt(q.what)
		"sword":
			var c: Dictionary = GS.sword_price()
			if GS.item_count("ore") < c.ore: await gather("ore", c.ore)
			elif GS.stones < c.stone: await hunt("wolf")
			elif await visit("pedagang"): GS.upgrade_sword(); await tick()
		"learn":
			var id := ""
			for s in D.SKILLS:
				if not GS.skills.has(s) and s != "tanah" and (id == "" or GS.skill_price(s).stone < GS.skill_price(id).stone): id = s
			var c: Dictionary = GS.skill_price(id)
			if GS.stage < c.stage: await cultivate(GS.xp_need())
			elif GS.stones < c.stone: await hunt("wolf")
			elif await visit("kitab"): GS.learn(id); await tick()
		"stage":
			if not GS.MAJOR.has(GS.stage + 1): await cultivate(GS.xp_need()); return
			var pill: String = GS.MAJOR[GS.stage + 1][0]
			if GS.item_count(pill) == 0:
				var need: Dictionary = D.RECIPES[pill].need
				for k in need:
					if GS.item_count(k) >= need[k]: continue
					if GS.stones > D.ITEMS[k].buy * (need[k] - GS.item_count(k)) + 60 and await visit("pedagang"):
						GS.buy(k, need[k] - GS.item_count(k)); return
					if k == "core" or k == "scale": await hunt("")
					else: await gather(k, need[k])
					return
				if await visit("alkemis"): GS.craft(pill); await tick()
			elif GS.xp < GS.xp_need(): await cultivate(GS.xp_need())
			else: await tribulation()

func tribulation() -> void:
	mode = "petir"
	await path_to(W.spawn + Vector2(0, 30), 20.0, 120.0)
	if pl.dead or not GS.try_breakthrough(): return
	var t := 0
	var h: float = GS.hp
	while GS.tribulation and not pl.dead and not over:
		pl.move_override = Vector2.from_angle(t * 0.03)
		await tick()
		t += 1
	pl.move_override = Vector2.ZERO
	print("    tribulation: hp %.0f%% -> %.0f%%, lapis %d" % [h / GS.max_hp() * 100.0, GS.hp / GS.max_hp() * 100.0, GS.stage + 1])
	await rest_sec(3.0)

func boss(kind: String) -> void:
	mode = "jalan"
	if GS.item_count("p_heal") == 0 and GS.stones > 200 and D.PETA_SKRIP.has(W.peta) and W.peta != "embun": await berlayar("embun")      # pil habis: pulang membeli dulu
	if GS.item_count("p_heal") < 5 and GS.stones > 100 and W.peta == "embun" and await visit("pedagang"): await buy_up()
	if GS.hp < GS.max_hp() * 0.9: await recover()
	var at: Vector2 = GS.quest_info().target
	await path_to(at, 100.0, 120.0)
	for e in foes(): if e.kind == kind and e.position.distance_to(pl.position) < 400.0: await fight(e); return

# ---------------------------------------------------------------- rintis: Morning Dew sebelum benua terbuka
## Satu langkah misi "sekte rintis:*". Dipakai juga tamat.gd, playthrough.gd, dan test_logic.gd. -> [apa yang harus terjadi dulu, ...]:
## ok | tunggu (tiga menit) | hari (tunggu sehari) | barang, id, n (kumpulkan) | serbuan (menangkan) | tempat (datangi rintis_di) | tolak, alasan
const RINTIS_BANGUN := ["dapur", "kebun", "bale", "gerbang"]
static func rintis_di(q: Dictionary, S: Node) -> Array: return S.rintis.tujuan(q.what.get_slice(":", 1), q.peta)      # [peta, tempat]; "" = di mana saja

static func rintis(q: Dictionary, GS: Node, S: Node) -> Array:
	var R: RefCounted = S.rintis
	var L: RefCounted = S.lapak
	var apa: String = q.what.get_slice(":", 1)
	var kota: String = rintis_di(q, S)[0]
	if apa in RINTIS_BANGUN:
		var o: Dictionary = R.ongkos(apa)
		for id: String in o: if GS.item_count(id) < o[id]: return ["barang", id, o[id]]
		return _hasil(R.bangun(apa))
	match apa:
		"laku":
			var c: Dictionary = L.boleh_buka(kota)
			if not c.ok: return ["hari", c.why]
			var isi := []
			var n := 0
			for id: String in GS.inv:
				var m: int = GS.item_count(id)
				if isi.size() >= L.meja() or not L.boleh_barang(kota, id, m, L.pantas(kota, id)).ok: continue
				isi.append({"id": id, "n": m, "harga": maxi(1, roundi(L.pantas(kota, id) * 0.8)), "gudang": false})
				n += m
			if n < q.goal: return ["barang", "herb", q.goal * 2]
			c = L.buka(kota, isi)
			if not c.ok: return ["tolak", c.why]
			for i in 400:
				if L.habis() or L.s.sesi.is_empty(): break
				for no: int in L.antrean():
					if not L.layani(no).ok: continue
					for k in 12:      # menerima tawaran yang wajar, selain itu bertemu di tengah
						var x: Dictionary = L.tampak(no)
						if x.get("st", "") != "bicara": break
						if k > 3 or x.tawar >= x.minta * 0.8 or not L.tawar(maxi(x.tawar + 1, (x.tawar + x.minta) / 2)).ok: L.setuju()
				L.maju(2.0)
			L.tutup()
			return ["ok"]
		"pesanan":
			for p: Dictionary in L.sanggupan():
				if p.kota == kota: return _hasil(L.antar(p.no)) if GS.item_count(p.barang) >= p.n else ["barang", p.barang, p.n]
			var papan: Array = L.papan(kota).filter(func(p: Dictionary) -> bool: return L.boleh_sanggupi(p.no).ok)
			papan.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.bayar < b.bayar)
			return ["hari", "papan kosong"] if papan.is_empty() else _hasil(L.sanggupi(papan[0].no))
		"tugas":
			var gerak := false
			for m: Dictionary in R.murid(): gerak = R.ambil(m.id).ok or gerak
			for m: Dictionary in R.murid(): gerak = R.suruh(m.id, "ronda" if m.id == "fangyu" else "kebun").ok or gerak
			return ["ok"] if gerak else ["tunggu"]
		"bertahan": return ["serbuan"]
		"menyamar":
			R.samar_pulau(true)
			return ["tempat"]
		"karavan":
			if R.karavan().size() >= 2: return ["tunggu"]
			for r: Dictionary in R.rute():
				if GS.item_count("herb") < 10: return ["barang", "herb", 10]
				if R.kirim(r.id, "herb", 10).ok: return ["ok"]
			return ["tunggu"]
		"sekutu":
			var dekat: Array = R.SUKA.keys().filter(func(f: String) -> bool: return not R.sekutu(f))
			dekat.sort_custom(func(a: String, b: String) -> bool: return R.hubungan(a) > R.hubungan(b))
			for f: String in dekat.slice(0, 2):
				if GS.item_count(R.SUKA[f]) < 1: return ["barang", R.SUKA[f], 1]
				if R.hadiah(f, R.SUKA[f]).ok: return ["ok"]
			return ["hari", "hadiah hari ini sudah dikirim"]
	return ["tolak", "misi rintis tidak dikenal " + q.what]
static func _hasil(h: Dictionary) -> Array: return ["ok"] if h.ok else ["tolak", h.why]

func _medan() -> Node: return main.root.get_node_or_null("Entities/Medan")

func _rintis(q: Dictionary) -> void:
	var di := rintis_di(q, S) if q.type == "sekte" else ["embun", ""]
	if di[0] != "" and di[0] != W.peta: await berlayar(di[0]); return
	if di[1] != "" and pl.position.distance_to(W.tempat[di[1]]) > 60.0:
		mode = "jalan"
		await path_to(W.tempat[di[1]], 30.0, 120.0)
		return
	var h: Array = rintis(q, GS, S) if q.type == "sekte" else ["serbuan"]
	match h[0]:
		"barang": await _cari_barang(h[1], h[2])
		"hari", "tolak":
			if h.size() > 1: print("    menunggu sehari: ", h[1])
			mode = "tunggu"
			GS.gain_xp(GS.meditation_rate(1.8) * 720.0 * (1.0 - W.tod))      # sisa hari dihabiskan semedi
			lompat += 720.0 * (1.0 - W.tod); clock += 720.0 * (1.0 - W.tod)
			W.day += 1; W.tod = 0.26
			await rest_sec(1.0)
		"tunggu":
			mode = "tunggu"
			GS.gain_xp(GS.meditation_rate(1.8) * 180.0)
			lompat += 180.0; clock += 180.0
			W.tod += 0.25
			if W.tod >= 1.0: W.tod -= 1.0; W.day += 1
			await rest_sec(1.0)
		"serbuan":
			mode = "perang"
			var m := _medan()
			if m == null or not m.fase in ["siap", "tempur"]: await rest_sec(1.0); return
			await path_to(m.tengah, 120.0, 60.0, true, func() -> bool: return not threats().is_empty())
			if threats().is_empty(): await rest_sec(1.0)
			else: await fight()
	await rest_sec(0.5)

func _cari_barang(id: String, n: int) -> void:
	if id in ["herb", "lotus", "flame", "ore"]:
		if W.peta != "embun": await berlayar("embun")
		await gather(id, n)
	elif id == "stone": await hunt("wolf" if W.peta == "embun" else "")
	elif D.ITEMS[id].get("buy", 0) > 0 and W.peta == "embun" and await visit("pedagang"): GS.buy(id, n - GS.item_count(id))
	else:
		for kota: String in ["lentera", "kabut", "pasir"]:
			if S.pasar.stok(kota, id) < 1 or not GS.peta_terbuka(kota): continue
			await berlayar(kota)
			if await path_to(W.tempat.pasar, 30.0, 120.0): S.pasar.beli(kota, id, mini(n - GS.item_count(id), S.pasar.stok(kota, id)))
			return
		if W.peta != "embun": await berlayar("embun")
		else: await hunt("")
