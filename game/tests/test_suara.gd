extends SceneTree
## ./run.sh headless -s res://tests/test_suara.gd [-- --rec=C:/abs/awalan] [--bagian=1|2|3]   (campuran Master direkam lalu diukur)
## Bagian 1 = mesin, 2 = suasana dan musik, 3 = babak dua; tanpa pilihan ketiganya (sekitar 2 menit).
var W: Node
var S: Node
var B: Node
var bad := 0
var rec := AudioEffectRecord.new()
var hero: Hero
var pre := ""
var buka := 0.0

class Hero extends Node2D:
	var flying := false
	var meditating := false
	var _med_t := 9.0
	var mud := false
	func is_mud(_p: Vector2) -> bool: return mud
class Foe extends Node2D:
	var kind := "wolfking"
	var hp := 10.0
	var is_boss := false
	var state := 2

func _initialize() -> void: _run()
func ok(n: String, cond: bool, info: Variant = "") -> void:
	if not cond: bad += 1
	print("%s  %s  %s" % ["OK   " if cond else "GAGAL", n, info])
func wait(s: float) -> void: await create_timer(s, true).timeout
func playing() -> int: return S._voices.filter(func(v: AudioStreamPlayer) -> bool: return v.playing).size()
func clear() -> void:
	for v in S._voices: v.stop()
func count(n: String) -> int:
	var c := 0
	for i in S.VOICES: if S._voices[i].playing and S._meta[i].n == n: c += 1
	return c
func last(n: String) -> int:
	for i in S.VOICES: if S._voices[i].playing and S._meta[i].n == n: return i
	return -1
func take(name: String) -> Dictionary:   # hentikan rekaman, ukur puncak/rms kiri-kanan
	var w := rec.get_recording()
	rec.set_recording_active(false)
	if pre != "": w.save_to_wav(pre + name + ".wav")
	var d := w.data
	var pk := 0; var l := 0.0; var r := 0.0
	for i in range(0, d.size() - 3, 4):
		var a := d.decode_s16(i); var b := d.decode_s16(i + 2)
		pk = maxi(pk, maxi(absi(a), absi(b)))
		l += a * a; r += b * b
	var n := maxf(1.0, d.size() / 4.0)
	return {"puncak": snappedf(pk / 32768.0, 0.001), "kiri": snappedf(sqrt(l / n) / 32768.0, 0.0001), "kanan": snappedf(sqrt(r / n) / 32768.0, 0.0001), "dtk": snappedf(n / w.mix_rate, 0.01)}

## Lompatan terbesar di sambungan dibagi lompatan terbesar di sekitarnya; > 1 berarti berdetik.
func _seam(s: AudioStreamWAV) -> float:
	var pb := s.instantiate_playback()
	pb.start(s.loop_end / 44100.0 - 0.1)
	var a := pb.mix_audio(1.0, 8820)
	var di := 0.0; var luar := 0.0001
	for i in range(100, 8820):
		var j := absf(a[i].x - a[i - 1].x)
		if absi(i - 4410) < 40: di = maxf(di, j)
		else: luar = maxf(luar, j)
	return di / luar

## Nama di Sfx.play("...") pada seluruh kode yang tidak punya berkas.
func _names() -> Array:
	var bad_ := []
	var re := RegEx.create_from_string("(?:Sfx\\.play|_hold|_antrekan)\\(\"([a-z_0-9%]+)\"(?! [%+])")
	for d in ["actors", "logic", "ui", "render", "world", "audio"]:
		for f in DirAccess.get_files_at("res://" + d):
			if f.ends_with(".gd"):
				for m in re.search_all(FileAccess.get_file_as_string("res://%s/%s" % [d, f])): if m.get_string(1) != "nama" and not S._streams.has(m.get_string(1)): bad_.append(m.get_string(1))
	for n: String in S.MAX_SAME.keys() + S.BOSS_CUE + S.FOE_CUE + S.LOUD_CUE + S.FIXED + S.MASK.keys() + S.ELEM.values() + S.JITTER.keys() + S.FAR_BY.keys() + S.GAP.keys() + S.URUT + range(1, 10).map(func(k: int) -> String: return "aura_%d" % k) + load("res://actors/enemy_base.gd").CUE.values(): if not S._streams.has(n): bad_.append(n)
	for k: String in load("res://actors/enemy_base.gd").K:
		var v: String = load("res://actors/enemy_base.gd").VOICE.get(k, k)
		for x in ["_hurt", "_die"]: if not (k == "golem" and x == "_hurt") and not S._streams.has(v + x): bad_.append(v + x)
	return bad_

## Turunnya bus (dB) selama bunyi n, diukur dengan nada tetap supaya bedanya hanya bisa berasal dari kompresor.
func _duck(bus: String, n: String) -> float:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 44100
	var d := PackedByteArray()
	d.resize(8820)
	for i in 4410: d.encode_s16(i * 2, int(sin(i * TAU * 440.0 / 44100.0) * 20000.0))
	w.data = d
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = 4410
	var p := AudioStreamPlayer.new()
	p.stream = w
	p.bus = "Pan2" if bus == "Hits" else bus
	p.volume_db = -17.0
	root.add_child(p)
	p.play()
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 2.0
	var b := AudioServer.get_bus_index(bus)
	AudioServer.add_bus_effect(b, cap)
	var rms := func() -> float:
		var f := cap.get_buffer(cap.get_frames_available())
		var e := 0.0
		for x in f: e += x.length_squared()
		return linear_to_db(sqrt(e / f.size())) if f.size() > 1000 else 0.0      # penyangga kosong = tidak ada bacaan
	await wait(1.0)
	cap.clear_buffer()
	await wait(0.3)
	var dasar: float = rms.call()
	S._at.clear(); S.play(n)
	var low := 0.0
	for k in 14:
		await wait(0.1)
		var x: float = rms.call()
		if x != 0.0: low = minf(low, x - dasar)
	p.free(); clear()
	AudioServer.remove_bus_effect(b, AudioServer.get_bus_effect_count(b) - 1)
	return low

func _run() -> void:
	create_timer(170.0, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	W = root.get_node("World"); S = root.get_node("Sfx"); B = root.get_node("Bus")
	for a in OS.get_cmdline_user_args(): if a.begins_with("--rec="): pre = a.substr(6)
	AudioServer.add_bus_effect(0, rec)
	var pilih := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--bagian="): pilih = a.substr(9)
	if pilih in ["", "1"]: await _mesin()
	if pilih in ["", "2"]: await _suasana()
	if pilih in ["", "3"]: await _benua()
	print("SEMUA LULUS" if bad == 0 else "%d GAGAL" % bad)
	S.set_process(false); clear(); S._sting.stop()
	for p in S._mus_p.values() + S._amb_p.values(): p.stop()
	hero.free(); await wait(0.2)
	quit(1 if bad else 0)

func dunia() -> void:
	W.reset()
	W.ground.fill(W.G.GRASS); W.wind = Vector2(5, 0); W.tod = 0.5

## Ganti daerah tanpa membangun medannya.
func ke(peta: String, jenis := "") -> void:
	clear(); dunia(); W.peta = peta
	root.get_node("GS").peta = peta
	if jenis != "": W.situs.append({"jenis": jenis, "faksi": "", "kotak": Rect2(1700, 1700, 700, 700), "pusat": Vector2(2048, 2048), "gerbang": []})
	B.game_started.emit()

func _pahlawan() -> void:
	dunia()
	if is_instance_valid(hero): return
	hero = Hero.new(); hero.position = Vector2(2048, 2048); hero.add_to_group("player"); root.add_child(hero)

func _benua() -> void:
	var GS_: Node = root.get_node("GS"); var K: Node = root.get_node("Sekte")
	GS_.save_path = "user://uji_suara.json"
	var D: GDScript = GS_.D
	for p: String in D.PETA:   # tiap peta punya lagu jelajah yang benar-benar ada, siang dan malam
		W.peta = p
		for jam in [0.5, 0.9]:
			for k in ["", "kota", "ibukota"]:
				W.tod = jam; S._kota = k
				if not S._mus_p.has(S._lagu()): ok("lagu " + p, false, S._lagu())
	for prov: String in S.Wil.PROVINSI: if not S.LAGU.has(prov): ok("lagu provinsi " + prov, false)
	var lagu_ada := true
	for l: String in S.LAGU_BOS.values() + S.LAGU_KOTA + S.LAGU_IBUKOTA + [S.LAGU_PERANG]: lagu_ada = lagu_ada and S._mus_p.has(l)
	ok("lagu %d peta" % D.PETA.size(), lagu_ada and D.PETA.size() > 63)
	_pahlawan()
	S._rest = 0.0      # bagian 2 berakhir di jeda antar lagu, yang bisa semenit
	S.set_process(true); K.set_process(false)
	for bus in ["Master", "Musik", "Efek"]: S.set_volume(bus, 1.0)
	GS_.playing = true; GS_.stones = 90000; GS_.bendera["benua"] = true
	K.baru(); K.berdiri = true; K.hari = 1

	S._peta = ""; W.peta = "w63"; S._batas(); ok("rumah di pedalaman: tepi peta bukan laut", S._laut == [false, false, false, false], S._laut)
	W.peta = "w83"; S._batas(); ok("pelabuhan: laut di timur saja", S._laut == [false, false, true, false], S._laut)
	W.peta = "embun"; S._batas(); ok("pulau lama dikelilingi laut", S._laut == [true, true, true, true])

	ke("w33", "ibukota"); W.buildings.append({"art": "b_k_lapak", "pos": hero.position}); await wait(2.2)
	ok("ibu kota: ramai, pasar dekat, lagu sendiri", S.amb.kota > 0.3 and S.amb.pasar > 0.6 and S.music == "title", [S.amb.kota, S.amb.pasar, S.music])
	W.tod = 0.9; S._scan(hero); ok("malam hari lebih sepi", S._want.pasar < 0.4 and S._want.kota < 0.45, [S._want.pasar, S._want.kota])
	hero.position = Vector2(2500, 2048); S._scan(hero); ok("baru di luar gerbang: masih lagu kota", S._kota == "ibukota")
	hero.position = Vector2(3300, 2048); S._scan(hero); ok("jauh dari kota: lagu provinsi, tidak ramai", S._kota == "" and S._want.kota == 0.0 and S._lagu() == "night"); hero.position = Vector2(2048, 2048)
	ke("surga"); W.water.fill(0.5); await wait(1.2); ok("surga: suasana sendiri, laut awan diam", S.amb.surga > 0.5 and S.amb.sea < 0.05 and S.amb.river < 0.05 and S.music == "langit", S.amb.surga)

	ke("w63", "rumah"); await wait(0.3); ok("memuat dunia tidak membunyikan kabar sekte", S._antre.is_empty() and not S._lama.is_empty() and playing() == 0, playing())
	W.tod = 0.249; await wait(0.1); W.tod = 0.2505; await wait(0.1); ok("lonceng subuh sekali", count("lonceng_subuh") == 1); clear()
	await wait(0.2); ok("lonceng subuh tidak berulang", count("lonceng_subuh") == 0); W.tod = 0.5
	K.murid.masukkan({}); await wait(0.1); ok("murid baru", count("murid_baru") == 1); clear(); S._antre_t = 0.0
	K.bangunan.s.antre.append(1); B.sekte_berubah.emit(); await wait(0.1); ok("palu saat mulai membangun", count("palu") == 1); clear(); S._antre_t = 0.0; K.bangunan.s.antre.clear()
	B.sekte_berubah.emit(); await wait(0.1); ok("perubahan lain diam", playing() == 0, playing())
	paused = true; GS_.stones -= 40; B.sekte_berubah.emit(); await wait(0.1); ok("belanja kecil: sempoa", count("tawar") == 1); clear()
	GS_.stones -= 4000; B.sekte_berubah.emit(); await wait(0.1); ok("belanja besar: koin dituang", count("koin_banyak") == 1); clear(); paused = false
	GS_.stones -= 500; B.sekte_berubah.emit(); await wait(0.1); ok("uang berubah saat dunia berjalan: diam", playing() == 0); clear()
	K.samar.s.topeng = K.samar.TOPENG.keys()[0]; B.topeng_berubah.emit(); ok("topeng dipakai", count("pakai_topeng") == 1); clear(); await wait(0.1)
	S._lihat = true; await wait(0.05); K.samar.s.nama["awan"] = K.samar.s.nama.get("awan", 0) + 9; K.samar.s.topeng = ""; B.topeng_berubah.emit(); await wait(0.1); ok("topeng dibuka dramatis", count("buka_topeng") == 1); clear(); S._antre_t = 0.0; S._antre.clear()
	B.kabar.emit(K.dewa.DOA[0], "dunia"); await wait(0.1); ok("doa", count("doa") == 1); clear(); S._antre.clear(); S._antre_t = 9.0
	for n in ["palu", "doa", "murid_baru", "kelahiran", "papan_leluhur", "gong_perang", "palu"]: S._antrekan(n)
	ok("antrean dibatasi, yang genting lebih dulu, papan leluhur terakhir", S._antre == ["gong_perang", "kelahiran", "papan_leluhur"], S._antre); S._antre.clear(); S._antre_t = 0.0

	S._mood_t = 0.0; await wait(4.0); clear()      # kicau sekali lewat dari suasana
	B.murid_gugur.emit(1); B.murid_gugur.emit(2); await wait(1.0)
	ok("papan leluhur: hening dulu", S._duck <= -50.0 and playing() == 0 and S.amb.sekte < 0.05, [S._duck, S.amb.sekte])
	await wait(0.4); ok("lalu satu lonceng", count("papan_leluhur") == 1 and playing() == 1); await wait(2.6); ok("musik kembali perlahan", S._hening == 0.0 and S._duck > -60.0); clear()

	B.pertempuran.emit({"no": 1, "wilayah": "w63"}); await wait(0.1); ok("gong perang", count("gong_perang") == 1)
	await wait(3.0); ok("perang: lagu, suasana, terompet", S.music == "boss" and S.amb.perang > 0.9 and count("terompet") == 1 and S._want.sekte < 0.2, [S.music, S.amb.perang])
	rec.set_recording_active(true)
	for k in 14:
		for n in ["pedang_jatuh", "hit", "slash", "pasukan", "sorak"]: S.play(n, hero.position)
		if k % 5 == 0: for n in ["gunung_jatuh", "dharma_telapak", "agung_dharma"]: S.play(n, hero.position)
		await wait(0.1)
	var m := take("perang"); ok("perang paling ramai tidak pecah", m.puncak > 0.3 and m.puncak < 0.96, m); clear()
	B.pertempuran_usai.emit({"no": 1, "menang": true}); S._antre_t = 0.0; S._at.clear(); await wait(0.1); ok("menang: sorak", count("sorak") == 1 and S._perang == ""); clear(); S._sting_id += 1

	for q: Array in [[24, "breakthrough"], [27, "terobosan_abadi"], [45, "terobosan_suci"], [60, "terobosan_dao"], [72, "terobosan_dewa"]]:
		B.stage_up.emit(q[0], true); ok("terobosan tahap %d" % q[0], count(q[1]) == 1 and playing() == 1); clear()
	S._sting_id += 1; S.stop_stinger(0.0); await wait(3.5); ok("aura undak baru", range(1, 10).any(func(k: int) -> bool: return count("aura_%d" % k) == 1))
	K.baru(); GS_.playing = false; K.set_process(true)

func _mesin() -> void:
	for n: String in S._streams:
		for s: AudioStreamWAV in S._streams[n]: if s == null or s.get_length() < 0.04 or s.format != AudioStreamWAV.FORMAT_QOA: ok("muat " + n, false)
	var files := Array(DirAccess.get_files_at("res://audio")).filter(func(f: String) -> bool: return f.ends_with(".res"))
	var byte := 0
	var loaded: int = S._amb_p.size() + S._mus_p.size() + S.STING_DB.size()
	for n: String in S._streams: loaded += S._streams[n].size()
	for f: String in files: byte += FileAccess.open("res://audio/" + f, FileAccess.READ).get_length()
	ok("semua berkas terpakai", loaded == files.size() and files.size() == 409, "%d berkas, %.1f MB" % [files.size(), byte / 1048576.0])
	ok("variasi", S._streams.swing_1.size() == 4 and S._streams.step_ice.size() == 5 and S._streams.has("swing_3") and not S._streams.has("swing"))
	ok("semua nama di kode ada", _names().is_empty(), _names())
	for p: AudioStreamPlayer in S._amb_p.values() + S._mus_p.values():
		if p.stream is AudioStreamOggVorbis:   # lagu unduhan
			if not p.stream.loop or p.stream.get_length() < 60.0: ok("lagu %s" % p.stream.resource_path, false, p.stream.get_length())
			continue
		var s: AudioStreamWAV = p.stream
		if s.loop_mode != AudioStreamWAV.LOOP_FORWARD or s.loop_begin != 5120 or absf(s.loop_end / 44100.0 - s.get_length()) > 0.13 or _seam(s) > 1.0: ok("loop %s" % s.resource_path, false, _seam(s))
	var t0 := Time.get_ticks_usec()
	for f: String in files: ResourceLoader.load("res://audio/" + f, "", ResourceLoader.CACHE_MODE_IGNORE)
	buka = (Time.get_ticks_usec() - t0) / 1000.0
	ok("muat semua audio < 1 dtk", buka < 1000.0, "%d ms" % buka)
	await wait(0.7)
	ok("judul: musik judul, tanpa suasana", S.music == "title" and S._mus_p.title.playing and S.amb.wind == 0.0)

	_pahlawan()
	await wait(0.6)
	S.set_process(false)   # efek diuji tanpa musik/burung
	for p in S._mus_p.values() + S._amb_p.values(): p.stop()
	clear()
	S.play("hit", hero.position); var near: float = S._meta[last("hit")].db; clear(); await wait(0.1)
	S.play("hit", hero.position + Vector2(230, 0)); var i := last("hit")
	ok("redam jarak", near == 0.0 and S._meta[i].db < -8.0, S._meta[i].db)
	ok("kanan", S._voices[i].bus == &"Pan4"); clear()
	S.play("hit", hero.position + Vector2(900, 0)); ok("di luar jangkauan", playing() == 0)
	S.play("thunder", hero.position + Vector2(900, 0)); ok("guntur terdengar jauh", playing() == 1); clear()
	S.play("fire", hero.position, -10.0); S.play("fire", hero.position, -2.0)
	ok("kejadian ganda jadi satu, ambil keras", count("fire") == 1 and S._voices[last("fire")].volume_db == -2.0); clear()
	for k in 8: S.play("thunder" if k < 0 else "quake", hero.position); await wait(0.07)
	ok("batas suara sama", count("quake") == S.MAX_SAME.quake, count("quake")); clear()
	for k in 8:
		for n in ["gong", "roar", "respawn", "thunder", "quake", "breakthrough", "levelup", "heal", "craft", "death", "learn", "forge", "thunder_far", "king_die", "naga_die", "steam", "wolf_die", "boar_die", "fox_die", "golem_die", "rogue_die", "spirit_die", "snake_die", "quest_done", "quest_new", "trib_fail", "save", "trib_start", "trib_bolt", "king_howl", "meditate_start", "meditate_end", "fly_start"]: S.play(n, Vector2.INF, -12.0)
		await wait(0.06)
	ok("32 suara terisi", playing() == S.VOICES, playing())
	S.play("step"); ok("penuh: langkah mengalah", count("step") == 0)
	S.play("naga_storm"); ok("penuh: isyarat bos masuk", count("naga_storm") == 1)
	for k in 40: S.play(["hurt", "hit", "parry", "gong"][k % 4]); await wait(0.02)
	ok("isyarat bos tidak direbut", count("naga_storm") == 1)
	await wait(0.2); S.play("hurt"); ok("penuh: suara keras tetap masuk", playing() <= S.VOICES and range(S.VOICES).filter(func(q: int) -> bool: return S._voices[q].playing and S._meta[q].n == "hurt" and S._meta[q].tw == null).size() == 1, playing()); clear(); await wait(0.1)
	for g in [[W.G.SNOW, "step_snow"], [W.G.PATH, "step_stone"], [W.G.BRIDGE, "step_wood"], [W.G.SAND, "step_sand"], [W.G.ASH, "step_sand"], [W.G.GRASS, "step"], [W.G.GRASS, "step_mud"], [W.G.GRASS, "step_water"], [W.G.GRASS, "step_ice"]]:
		W.ground.fill(g[0]); hero.mud = g[1] == "step_mud"; W.water.fill(0.3 if g[1] in ["step_water", "step_ice"] else 0.0); W.ice.fill(9.0 if g[1] == "step_ice" else 0.0)
		S.play("step", hero.position); ok("langkah %s di jenis %d" % [g[1], g[0]], count(g[1]) == 1); clear(); await wait(0.07)
	W.water.fill(0.0); W.ice.fill(0.0); hero.mud = false
	var seen := []
	for k in 30:
		S._at.clear(); S.play("hit"); seen.append(S._last.hit); clear()
	ok("variasi tidak berulang", range(29).all(func(q: int) -> bool: return seen[q] != seen[q + 1]) and range(5).all(func(q: int) -> bool: return q in seen))
	var v: AudioStreamPlayer = S.play("naga_storm", hero.position, 0.0, 1.2)
	ok("nada & bus isyarat", absf(v.pitch_scale - 1.2) < 0.03 and v.bus == &"Cue2", v.pitch_scale)
	var id: int = v.get_meta("id")
	S.fade(v, id - 1); await wait(0.1); ok("pudar dengan id lama diabaikan", v.playing)
	S.fade(v, id); await wait(0.12); ok("ancang-ancang batal dipudarkan", not v.playing); clear()
	v = S.play("king_howl", hero.position); id = v.get_meta("id")
	var mulai := Time.get_ticks_usec(); var beku := 0.0
	while Time.get_ticks_usec() - mulai < 1200000:      # 0,1 detik waktu henti di tengah ancang-ancang
		await process_frame
		var kini := (Time.get_ticks_usec() - mulai) * 0.000001
		beku = clampf(kini - 0.3, 0.0, 0.1)
		S.follow(v, id, kini - beku)
	ok("bunyi mengejar waktu henti", absf(v.get_playback_position() - 1.1) < (0.1 if AudioServer.get_driver_name() == "Dummy" else 0.04), "%.3f" % v.get_playback_position()); clear()
	S._at.clear(); S.play("craft"); B.item_gained.emit("p_heal", 1); ok("racik menutup bunyi pungut", count("pickup") == 0 and count("craft") == 1); clear()
	B.explosion.emit(hero.position, 40.0, "tanah"); B.explosion.emit(hero.position, 40.0, "air"); B.explosion.emit(hero.position, 9.0, "phys"); ok("ledakan yang sudah berbunyi sendiri diam", playing() == 0)
	for m: Array in [["Music", "naga_storm", -6.5, -3.0], ["Ambience", "naga_storm", -8.0, -4.0], ["Hits", "naga_storm", -4.5, -1.5], ["Music", "hit", -7.5, -2.0], ["Ambience", "hit", -0.5, 0.5]]:
		var db: float = await _duck(m[0], m[1])
		ok("%s turun saat %s" % [m[0], m[1]], db >= m[2] and db <= m[3], "%.1f dB" % db)
	S.play("golem_raise", hero.position); paused = true; S._pause_world(hero); ok("jeda menahan bunyi dunia", playing() == 0)
	paused = false; S._pause_world(hero); ok("lanjut sesudah jeda", count("golem_raise") == 1); clear()
	B.splash.emit(hero.position, 0.06); ok("tetes hujan diabaikan", playing() == 0)
	S._at.clear(); B.explosion.emit(hero.position, 40.0, "es"); B.item_gained.emit("herb", 1); B.item_gained.emit("stone", 1); B.talk.emit("tetua"); B.player_died.emit(); B.stage_up.emit(1, false); B.tribulation_started.emit(3)
	ok("kejadian Bus", count("ice") + count("pickup") + count("talk") + count("coin") + count("death") + count("levelup") + count("gong") + count("trib_start") == 8); clear(); S.stop_stinger(0.0); S._sting_id += 1; await wait(0.1)
	B.lightning.emit(hero.position + Vector2(210, 0), 1.0); ok("kilat dulu", count("bolt") == 1 and count("thunder") == 0)
	await wait(0.45); ok("guntur menyusul", count("thunder") == 1); clear()
	root.get_node("GS").tribulation = true; B.lightning.emit(hero.position, 1.0); ok("sambaran tribulation satu bunyi", count("trib_bolt") == 1 and playing() == 1); clear(); root.get_node("GS").tribulation = false
	B.lightning.emit(hero.position, 0.6); await wait(0.2); ok("jurus petir tanpa guntur", count("bolt") == 1 and count("thunder") == 0); clear()

	await wait(0.3)
	rec.set_recording_active(true)
	S.play("fire", hero.position + Vector2(200, 0)); await wait(0.6)
	var m := take("kanan"); ok("rekaman condong kanan", m.kanan > m.kiri * 1.3 and m.puncak > 0.02, m)
	clear(); await wait(0.2)
	rec.set_recording_active(true)
	for k in 12:
		for n in ["thunder", "quake", "roar", "fire", "bolt", "slash", "hit", "gong"]: S.play(n)
		await wait(0.1)
	m = take("ramai"); ok("ramai: ada bunyi, tidak clipping", m.puncak > 0.3 and m.puncak < 0.96, m); clear()

func _suasana() -> void:
	var m: Dictionary
	_pahlawan()
	S._hush = 0.0; S.set_process(true)
	for y in 256: for x in range(131, 134): W.water[y * 256 + x] = 0.5; W.flow_y[y * 256 + x] = 40.0
	W.rain = 1.0; W.wind = Vector2(60, 0); W.storm = 1.0
	await wait(3.0)
	ok("hujan+angin+sungai", S.amb.rain > 0.9 and S.amb.wind > 0.9 and S.amb.river > 0.4 and S.amb.fire < 0.01, S.amb)
	ok("sungai di kanan", S._pan_fx.river.pan > 0.2, S._pan_fx.river.pan)
	ok("musik siang", S.music == "day" and S._mus_p.day.playing)
	W.rain = 0.0; W.storm = 0.0; W.wind = Vector2.ZERO; W.tod = 0.9
	for y in range(126, 130): for x in range(122, 126): W.burn[y * 256 + x] = 9.0
	await wait(4.5)
	ok("api di kiri, malam", S.amb.fire > 0.8 and S._pan_fx.fire.pan < -0.2 and S.amb.night > 0.9 and S.amb.rain < 0.02 and S._amb_p.rain.stream_paused, S.amb)
	ok("musik malam sudah menggantikan", S._mus_v.night == 1.0 and S._mus_v.day == 0.0 and not S._mus_p.day.playing, S._mus_v)
	W.tod = 0.5; await wait(4.2)
	var foe := Foe.new(); foe.position = hero.position + Vector2(60, 0); foe.add_to_group("enemies"); foe.state = 0; root.add_child(foe)
	await wait(1.0); ok("musuh belum menyerang: masih musik siang", S.music == "day")
	foe.state = 2
	rec.set_recording_active(true)
	await wait(2.0); ok("musik tarung", S.music == "battle" and S._mus_v.battle == 1.0)
	foe.is_boss = true; await wait(2.0); ok("musik bos", S.music == "boss" and S._mus_v.boss == 1.0 and S._mus_v.battle == 0.0, S._mus_v)
	m = take("musik"); ok("silang musik tidak clipping", m.puncak > 0.05 and m.puncak < 0.96, m)
	foe.free(); await wait(7.0); ok("kembali tenang", S.music == "day" and S._mus_v.day > 0.0)
	ok("lagu siang melanjutkan, bukan mengulang", S._mus_p.day.get_playback_position() > 3.0, S._mus_p.day.get_playback_position())
	hero._med_t = 1.0; hero.meditating = true; await wait(0.6); hero._med_t = 9.0; await wait(4.0); ok("musik meditasi", S.music == "meditate" and S.amb.meditate > 0.9 and S._mus_v.meditate == 1.0)
	S.stinger("victory"); await wait(1.0); ok("stinger menurunkan lagu", S._sting.playing and S._duck == -10.0)
	S.stop_stinger(0.2); await wait(0.4); ok("stinger berhenti", not S._sting.playing); hero.meditating = false; await wait(4.0)
	S._rest = 20.0; await wait(4.5); ok("jeda antar lagu", S.music == "" and S._mus_v.day == 0.0)
	paused = true; await wait(1.5); ok("jeda permainan: suasana mengecil", S.amb.fire < 0.5, S.amb.fire); paused = false
	S.set_volume("Musik", 0.5); S.set_volume("Efek", 0.0); S.set_volume("Master", 0.8)
	ok("set_volume", absf(S.get_volume("Musik") - 0.5) < 0.01 and S.get_volume("Efek") == 0.0 and absf(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))) - 0.5) < 0.01)
	W.water.fill(0.5)
	var t := Time.get_ticks_usec(); for k in 50: S._scan(hero)
	var us := (Time.get_ticks_usec() - t) / 50.0; ok("pindai < 1 ms (4x per detik)", us < 1000.0, "%d us" % us)
	t = Time.get_ticks_usec(); for k in 1000: S.play("hit", hero.position)
	us = (Time.get_ticks_usec() - t) / 1000.0; ok("play < 60 us", us < 60.0, "%.1f us" % us)
	clear()
