extends "res://tests/uji_vfx.gd"
## Keselarasan bunyi, gambar, dan benturan, diukur dari log waktu permainan sungguhan (bukan dari tabel).
## ./run.sh win -s res://tests/uji_selaras.gd -- --cek     (jendela kecil, bunyi dibisukan di ujung, sekitar 60 detik)
## Tiap baris: bingkai benturan, selisih bingkai panggilan bunyi dan gambar, serta selisih dalam md (+ = bunyi lebih lambat):
## NAIK (benturan) = saat bunyi mencapai separuh puncaknya; PUNCAK (ayunan, petik, bangkit: ada tarikan dulu) = 10 md terkeras; GESER (ancang-ancang) = posisi bunyi terhadap umur gerakan saat serangan lepas. Dinilai +-34 md = 2 bingkai.
## Ancang-ancang bunyi panjang yang putus di ujung (TIMING.md), jadi "keras habis" yang berarti di situ, bukan "terkeras".
const NAMA_J := ["KOSONG", "BUSUR", "BINTANG", "GELOMBANG", "LEDAK", "KRISTAL", "PETIR", "PUSAR", "BILAH", "KOMET", "RETAK", "NODA", "KUMPUL", "AURA", "PILAR", "ASAP", "MAHKOTA", "SEMBUR", "TANDA", "KILAP", "FORMASI", "GARIS", "URAT"]

class Catat extends Node:
	var vx: Node
	var foe: Node2D
	var ev: Array[Dictionary] = []      # {k, f, t}
	var tunda: Array[Vector2] = []      # mulai, jenis
	var lama: Array = []
	var st := -1
	var jejak := ""
	var bunyi: Array[Dictionary] = []   # pemutar yang diikuti: {n, v, id, f, t, pos: [[t, posisi]]}
	func _ready() -> void:
		process_priority = 100
		for d in vx._data: lama.append(d.duplicate())
	func tulis(k: String) -> void: ev.append({"k": k, "f": Engine.get_process_frames(), "t": Time.get_ticks_usec() / 1000.0})
	func dengar(n: String, v: AudioStreamPlayer) -> void:
		bunyi.append({"n": n, "v": v, "s": v.stream, "id": v.get_meta("id"), "f": Engine.get_process_frames(), "t": Time.get_ticks_usec() / 1000.0, "pos": []})
	func _process(_dt: float) -> void:
		for l in vx._data.size():
			for i in vx._data[l].size():
				var c: Vector4 = vx._data[l][i]
				if c != lama[l][i]:
					lama[l][i] = c
					tunda.append(Vector2(c.x, c.z))
		for i in range(tunda.size() - 1, -1, -1):
			if tunda[i].x <= vx.now + 0.001:
				tulis(NAMA_J[int(tunda[i].y)])
				tunda.remove_at(i)
		if is_instance_valid(foe) and foe.state != st:
			st = foe.state
			jejak += " %d(%s, takut %.1f, beku %.1f, pingsan %.1f)" % [st, foe.atk, foe.fear_t, foe.freeze_t, foe.stun_t]
			if st == 4: tulis("serang")
		for b in bunyi:
			if b.v.playing and b.v.get_meta("id") == b.id: b.pos.append([Time.get_ticks_usec() / 1000.0, b.v.get_playback_position() * 1000.0])

var c: Catat
var S: Node
var puncak := {}
var buruk := 0
var baris := 0

## Bentuk keras satu berkas, md: {naik: pertama kali mencapai separuh puncak, puncak: 10 md terkeras, habis: terakhir kali di atas separuh puncak}.
func _bentuk(s: AudioStreamWAV) -> Dictionary:
	if puncak.has(s): return puncak[s]
	var pb := s.instantiate_playback()
	pb.start(0.0)
	var a := pb.mix_audio(1.0, int(s.get_length() * 44100.0))
	var e: Array[float] = []
	for w in range(0, a.size() - 441, 110):
		var x := 0.0
		for i in range(w, w + 441, 3): x += a[i].length_squared()
		e.append(sqrt(x))
	var top: float = e.max()
	var r := {"naik": 0.0, "puncak": (e.find(top) * 110 + 220) / 44.1, "habis": 0.0}
	for i in e.size():
		if e[i] >= top * 0.5:
			if r.habis == 0.0: r.naik = (i * 110 + 220) / 44.1
			r.habis = (i * 110 + 220) / 44.1
	puncak[s] = r
	return r

## Kapan (md nyata) pemutar melewati md `pk` berkasnya, dari posisi yang tercatat tiap bingkai.
func _saat(b: Dictionary, pk: float) -> float:
	for k in range(1, b.pos.size()):
		if b.pos[k][1] >= pk:
			var p0: Array = b.pos[k - 1]; var p1: Array = b.pos[k]
			return lerpf(p0[0], p1[0], clampf((pk - p0[1]) / maxf(0.01, p1[1] - p0[1]), 0.0, 1.0))
	return b.t + pk

func mulai(foe: Node2D = null) -> void:
	c.ev.clear(); c.bunyi.clear(); c.foe = foe; c.st = -1; c.jejak = ""

func _peristiwa(k: String, sejak := -INF) -> Dictionary:
	for e in c.ev: if e.k == k and e.t >= sejak - 0.01: return e
	return {}

## Tunggu lalu laporkan satu pasangan. impact = nama peristiwa benturan; gambar = bentuk VFX yang harus mulai di bingkai itu ("" = lewati).
func lapor(judul: String, n: String, impact: String, gambar: String, tunda_md := 0.0, toleransi := 34.0, rencana := 0.0, nada := 1.0) -> void:   # rencana = umur ancang-ancang (md) saat serangan lepas
	baris += 1
	var i := _peristiwa(impact)
	var b := {}
	for x in c.bunyi: if x.n == n: b = x; break
	if i.is_empty() or b.is_empty():
		buruk += 1
		print("GAGAL %-34s %-14s %s" % [judul, n, "tidak ada benturan " + impact + "; keadaan" + c.jejak if i.is_empty() else "tidak berbunyi; ada " + str(c.bunyi.map(func(x: Dictionary) -> String: return x.n))])
		return
	var target: float = i.t + tunda_md
	var k := _bentuk(b.s)
	var naik := _saat(b, k.naik) - target
	var terkeras := _saat(b, k.puncak) - target
	var habis := _saat(b, k.habis) - target
	var isyarat: bool = b.n in S.BOSS_CUE or b.n in S.FOE_CUE
	var geser := 0.0       # isyarat: posisi bunyi dikurangi umur gerakannya, saat serangan lepas
	if isyarat:
		var p := 0.0
		for q in b.pos: if q[0] <= i.t + 0.5: p = q[1]
		geser = p / nada - rencana
	var pembuka := tunda_md > 0.0 or n.begins_with("swing")   # TIMING.md memberi bunyi ini tarikan sebelum puncaknya
	var selisih := geser if isyarat else (terkeras if pembuka else naik)
	var g := {} if gambar == "" else _peristiwa(gambar, i.t - 60.0 if tunda_md == 0.0 else target - 40.0)
	var dg := "-" if g.is_empty() else "%+d" % (g.f - i.f - roundi(tunda_md / 16.7))
	var lulus: bool = absf(selisih) <= toleransi and (gambar == "" or not g.is_empty() and absf(g.t - target) <= 34.0)
	if not lulus: buruk += 1
	print("%s %-34s %-14s benturan f%-6d gambar %s %s f  mulai bunyi %+d f  %s | naik %+.0f terkeras %+.0f keras habis %+.0f md" % ["GAGAL" if not lulus else ("LIHAT" if toleransi == INF else "OK   "), judul, n, i.f, gambar, dg, b.f - i.f, ("GESER %+.1f" if isyarat else ("PUNCAK %+.1f" if pembuka else "NAIK %+.1f")) % selisih, naik, terkeras, habis])

func tunggu(sec: float) -> void: await create_timer(sec, true, false, true).timeout

func _cek() -> void:
	AudioServer.set_bus_mute(0, true)
	c = Catat.new(); c.vx = vx; main.root.add_child(c)
	S = root.get_node("Sfx")
	S.played.connect(c.dengar)
	B.damage_popup.connect(func(_p: Vector2, _a: int, _e: String, diri_: bool) -> void: c.tulis("luka" if diri_ else "kena"))
	B.explosion.connect(func(_p: Vector2, _r: float, _e: String) -> void: c.tulis("ledak"))
	B.lightning.connect(func(_p: Vector2, _w: float) -> void: c.tulis("petir"))
	B.stage_up.disconnect(main.ui._on_stage)
	print("keluaran ", AudioServer.get_driver_name(), ", latensi ", snappedf(AudioServer.get_output_latency() * 1000.0, 0.1), " md (sama untuk semua bunyi)")
	await _siap()
	var e := musuh("boar", Vector2(26, 2), 40); e.cd = 99.0
	await tunggu(0.2)
	for k in 3:
		mulai(); pl.attack(); await tunggu(0.1 if k < 2 else 0.6)
		if k < 2: await tunggu(0.16)
		lapor("combo %d, ayunan" % (k + 1), "swing_%d" % (k + 1), "kena", "BUSUR")
		lapor("combo %d, kena" % (k + 1), "hit" if k < 2 else "hit_heavy", "kena", "BINTANG")
	for j: Array in [["api", "fire_hit", "ledak", "LEDAK", 1.2], ["es", "ice", "ledak", "KRISTAL", 0.8], ["petir", "bolt", "petir", "PETIR", 0.6], ["angin", "wind_hit", "ledak", "PUSAR", 0.7], ["tanah", "quake", "ledak", "RETAK", 0.6]]:
		await _siap()
		e = musuh("golem", Vector2(70, 2), 40); e.cd = 99.0
		pl.aim_override = e.position
		await tunggu(0.1); mulai(); pl.cast(j[0]); await tunggu(j[4])
		lapor("jurus %s, kena" % j[0], j[1], j[2], j[3])
		if j[0] == "petir": lapor("jurus petir, tanda", "bolt_charge", "petir", "PETIR", 0.0, 34.0, 200.0)
	for m: Array in [["wolf", "terkam", 0.42, "wolf_growl", 66], ["icewolf", "terkam", 0.42, "icewolf_growl", 66], ["boar", "seruduk", 0.75, "boar_charge", 100], ["boar", "tanduk", 0.4, "boar_snort", 28], ["fox", "orb", 0.55, "fox_charge", 90], ["snake", "gigit", 0.34, "snake_hiss", 40],
			["snake", "semprot", 0.5, "snake_gurgle", 90], ["golem", "hantam", 0.95, "golem_raise", 30], ["firespirit", "bola", 0.55, "spirit_charge", 90], ["firespirit", "terjang", 0.45, "spirit_flare", 60], ["rogue", "tebas", 0.34, "rogue_draw", 28], ["rogue", "jurus", 0.65, "rogue_focus", 80],
			["wolfking", "cakar", 0.5, "king_growl", 46], ["wolfking", "terkam", 0.6, "king_growl", 100], ["wolfking", "auman", 1.3, "king_howl", 90], ["wolfking", "lompat", 0.7, "king_crouch", 110]]:
		await ancang(m[0], m[1], m[2], m[3], m[4])
	await ancang("golem", "hantam", 0.95, "golem_raise", 30, 2)
	await ancang("wolfking", "auman", 1.3, "king_howl", 90, 3)
	for m: Array in [["terjang", 0.85, "naga_rush_up"], ["semburan", 0.8, "naga_inhale"], ["banjir", 1.1, "naga_flood_up"], ["badai", 1.6, "naga_storm"]]:
		for f in [1, 3]:
			await _siap(16)
			await pergi(W.boss_naga.move_toward(W.spawn, 200.0))
			pl._inv = 99.0
			e = musuh("naga", (W.boss_naga - pl.position).limit_length(105.0), 12); e.provoke(); e.storm_cast = true; e.phase = f
			await tunggu(0.2); mulai(e); e._windup(m[0], m[1], pl.position - e.position); await tunggu(m[1] + 0.5)
			lapor("naga %s, fase %d" % [m[0], f], m[2], "serang", "", 0.0, 34.0, m[1] * 1000.0 / (1.2 if f == 3 else 1.0), 1.2 if f == 3 else 1.0)
			if m[0] == "banjir": lapor("naga banjir meledak", "naga_flood", "serang", "MAHKOTA", 0.0, 60.0)
	await _siap()
	pl._inv = 99.0
	e = musuh("wolfking", Vector2(100, 0)); e.provoke(); e.cd = 9.0
	await tunggu(0.1); mulai(e); e._windup("lompat", 0.7, pl.position - e.position); await tunggu(2.1)
	lapor("raja mendarat", "king_slam", "ledak", "RETAK")
	await _siap(11)
	GS.xp = GS.xp_need() * 1.1; GS.inv["p_inti"] = 1; GS.hp = GS.max_hp()
	GS.try_breakthrough()
	await tunggu(2.45); pl._inv = 99.0; mulai()
	while c.ev.filter(func(x: Dictionary) -> bool: return x.k == "petir").is_empty(): await process_frame
	await tunggu(0.4)
	lapor("tribulation, hitungan", "trib_charge", "petir", "PETIR", 0.0, 34.0, 1050.0)
	lapor("tribulation, sambaran", "trib_bolt", "petir", "PETIR")
	await _siap(4)
	mulai(); c.tulis("aksi"); GS._advance(false); await tunggu(0.8); lapor("naik lapis", "levelup", "aksi", "PILAR", 0.0, 60.0)
	await _siap(11)
	mulai(); c.tulis("aksi"); GS._advance(true); await tunggu(0.8); lapor("terobosan besar", "breakthrough", "aksi", "PILAR", 0.0, 60.0)
	await _siap()
	W.obj[W.idx(pl.position + Vector2(16, 0))] = W.O.LOTUS
	mulai(); c.tulis("aksi"); pl.interact(); await tunggu(0.5); lapor("petik", "harvest", "aksi", "GELOMBANG", 90.0)
	await _siap()
	mulai(); c.tulis("aksi"); pl._respawn(); await tunggu(1.4); lapor("bangkit", "respawn", "aksi", "GELOMBANG", 860.0, INF)      # alunan naik pelan; dentingnya (820-960 md) tidak terbaca dari keras-pelan, jadi hanya gambarnya yang dinilai
	print("%d baris, %d gagal" % [baris, buruk])
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)

func ancang(k: String, nama: String, dur: float, n: String, jauh: float, henti := 0) -> void:
	await _siap(13)
	pl._inv = 99.0
	var e := musuh(k, Vector2(jauh, 4)); e.provoke(); e.cd = 99.0
	await tunggu(0.1)
	W.burn.fill(0.0)      # api sisa baris sebelumnya membuat musuh lari dan membatalkan ancang-ancangnya
	e.fear_t = 0.0
	if k == "rogue": e._skill = "angin"
	mulai(e); e._windup(nama, dur, pl.position - e.position)
	for h in henti:
		await tunggu(0.17); vx.henti(0.084)
	await tunggu(dur + 0.45 - 0.17 * henti + 0.084 * henti)
	lapor("%s %s%s" % [k, nama, ", %d waktu henti" % henti if henti else ""], n, "serang", "", 0.0, 34.0, dur * 1000.0, 1.2 if nama == "cakar" else 1.0)
	if k == "golem" and henti == 0: lapor("golem menghantam", "golem_slam", "ledak", "RETAK")
