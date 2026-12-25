extends "res://tests/bot_jujur.gd"
## Bot pemain babak dua: bab 9 sampai 14 lewat main.tscn, dari simpanan tamat babak satu. Berjalan antar daerah, bicara dengan E, menekan tombol panel yang sama dengan pemain.
## WAKTU=170 ./run.sh headless --fixed-fps 60 -s res://tests/main_babak2.gd -- --lanjut=nama [--bab=9] [--sampai=14] [--pasangan=laras|bayu|kirana|lian|shuo] [--pilihan=...] [--uang=25000] [--jatah=300]
## Keluar 9 = belum selesai, jalankan lagi dengan argumen sama. 1 = buntu, galat, atau periksa() mengeluh. 0 = selesai.
## --pilihan (boleh digabung koma): nikah_dulu, taklukkan_dulu, bangkrut, murid_habis, simpan_adegan, sendiri, angkat, tanpa_anak, tolak (jawaban terakhir di tiap pilihan)
## Yang dipercepat, dan hanya ini: menunggu hari sebelum ada gedung semedi. Satu hari = 12 menit meditasi di kristal, dilompati sekaligus dengan rumus xp yang sama, dan 12 menitnya tetap dihitung.
## shortcut: bot tahu harga semua kota di sekitarnya saat berdagang; pemain harus mampir dulu.
class Watch extends Logger:
	var found: Array[String] = []
	func _log_error(fn: String, file: String, line: int, code: String, why: String, _n: bool, kind: int, bt: Array[ScriptBacktrace]) -> void:
		var s := "%s:%d %s %s %s" % [file, line, fn, code, why]
		for b in bt: s += " <- " + b.format().replace("\n", " ").left(300)
		if not (kind == ERROR_TYPE_WARNING and why.contains("leaked")) and not s in found: found.append(s)

const HARI := 720.0
const TARGET := {9: 24, 10: 27, 11: 30, 12: 33, 13: 39, 14: 45}      # RANCANGAN bagian 7
const CATAT := ["clock", "deaths", "pills", "stuck", "talk_sec", "lompat", "semedi_n", "sudah", "gagal", "catatan", "stat", "urus_hari", "jejak", "macet", "dao_n"]
var log_ := Watch.new()
var Wil: GDScript
var Bgn: GDScript
var Ranah: GDScript
var pilihan: PackedStringArray
var pacar := ""
var gagal := 0
var macet := 0                 # langkah berturut-turut tanpa kemajuan
var jejak := ""
var urus_hari := 0
var semedi_n := 0
var sudah := {}                # kejutan yang sudah dilakukan
var buntu := false
var selesai := false
var dao_n := 0                 # poin pohon terpakai saat terakhir disimpan
var poin_sisa := 0             # poin yang tidak cukup untuk saran mana pun: jangan buka panelnya berulang-ulang
var catatan := {}

func lapor(t: String) -> void:
	gagal += 1
	print("  GAGAL ", t)

func _run() -> void:
	OS.add_logger(log_)
	await process_frame
	D = load("res://logic/data.gd")
	W = root.get_node("World"); GS = root.get_node("GS"); S = root.get_node("Sekte")
	Wil = load("res://logic/sekte/data/wilayah.gd"); Bgn = load("res://logic/sekte/data/bangunan.gd"); Ranah = load("res://logic/sekte/data/ranah.gd")
	var bus: Node = root.get_node("Bus")
	var id := "awal_" + arg("lanjut", str(OS.get_process_id()))
	GS.save_path = "user://save_uji_main_%s.json" % id
	var note := "user://save_uji_main_%s.catatan" % id
	var resume := FileAccess.file_exists(note)
	limit = float(arg("jatah", "400")) * 60.0
	pilihan = arg("pilihan", "").split(",", false)
	pacar = arg("pasangan", "")
	seed(int(arg("seed", "7")))
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	ui = main.ui
	ui.cfg_path = "user://settings_uji_main_%s.cfg" % id
	ui.pembuka = true
	var old := {}
	if resume:
		old = str_to_var(FileAccess.get_file_as_string(note))
		for k in CATAT: set(k, old[k])
		seed(int(arg("seed", "7")) + int(clock))
	else:
		ui.begin(arg("root", "api"))
		while not ui.playing: await process_frame
		_tamat_babak_satu()
		isi_rintis(GS)
	await _muat()
	if resume and GS.dao.terpakai() != dao_n: lapor("pohon berubah sesudah dimuat: %d jadi %d poin" % [dao_n, GS.dao.terpakai()])
	bus.player_died.connect(func() -> void:
		deaths += 1
		print("    MATI %.1f mnt %s tahap %d di %s, %s dari %d darah, lawan %s" % [clock / 60.0, D.QUESTS[GS.quest].id if GS.quest < D.QUESTS.size() else "-", GS.stage, W.peta, last_hit, GS.max_hp(), threats().filter(func(e: Node2D) -> bool: return e.position.distance_to(pl.position) < 200.0).map(func(e: Node2D) -> String: return "%s%d" % [e.kind, e.level])]))
	bus.damage_popup.connect(func(_p: Vector2, n: int, el: String, me: bool) -> void:
		if me: last_hit = "%s %d (%s) + %s" % [el, n, mode, last_hit.get_slice(" +", 0)])
	bus.toast.connect(func(t: String) -> void: if "--ribut" in OS.get_cmdline_user_args(): print("      . ", t))
	bus.pertempuran_usai.connect(func(_h: Dictionary) -> void: (func() -> void: print("    pertempuran nyata %s" % [S.perang.laporan().slice(-1)])).call_deferred())
	var akhir := int(arg("sampai", "14"))
	while not over and not buntu and GS.quest < D.QUESTS.size() and D.QUESTS[GS.quest].bab <= akhir:
		var q: int = GS.quest
		stat = {"t": clock, "d": deaths, "s": GS.stage, "h": W.day, "u": uang(), "l": lompat}
		if not old.is_empty(): stat = old.stat; old = {}
		modes = {}
		while GS.quest == q and not over and not buntu:
			var tanda := "%d %d %d %s %d %d %d" % [GS.quest_progress(), GS.stage, S.pasar.s.laba + uang() / 40, W.peta, S.bangunan.hitung("bangunan_total"), S.murid.jumlah(), S.hari]
			macet = 0 if tanda != jejak else macet + 1
			jejak = tanda
			if macet > 25 or W.day - stat.h > 90:
				buntu = true
				lapor("BUNTU di %s: %s" % [D.QUESTS[q].id, keadaan()])
				break
			await kejutan()
			if GS.quest == q: await step_quest()
			for x: String in S.periksa(): lapor("periksa " + x); buntu = true
		var d: Dictionary = D.QUESTS[q]
		print("%-18s %5.1f mnt (lompat %3.0f, sampai %5.1f) hari %d->%d tahap %d->%d uang %d->%d mati %d murid %d | %s" % [d.id, (clock - stat.t) / 60.0, (lompat - stat.l) / 60.0, clock / 60.0, stat.h, W.day, stat.s, GS.stage, stat.u, uang(), deaths - stat.d, S.murid.jumlah(), bulat()])
		if not buntu: print("    pohon %d dari %d poin, petak %s, senjata %s siaga %s" % [GS.dao.terpakai(), GS.dao.jatah(), GS.petak, GS.alat.senjata, GS.alat.siaga])
		if not buntu and (GS.quest >= D.QUESTS.size() or D.QUESTS[GS.quest].bab != d.bab): print("== BAB %d TAMAT: %.0f mnt main (%.0f menunggu), hari %d, tahap %d, dompet %d kas %d, murid %d, prajurit %d, daerah %d, mati %d, bangunan %s" % [d.bab, clock / 60.0, lompat / 60.0, W.day, GS.stage, GS.stones, S.kas.isi(), S.murid.jumlah(), S.perang.prajurit(), S.wilayah.milik("kita").size(), deaths, S.bangunan.daftar().map(func(b: Dictionary) -> String: return "%s%d" % [b.id, b.lv])])
	if over: print("JATAH HABIS di ", keadaan())
	_galat()
	print("SELESAI gagal=%d buntu=%s, %.0f mnt, hati %s, pasangan %s, jam semedi %d hari, tas %s" % [gagal, buntu, clock / 60.0, GS.hati, GS.pasangan, semedi_n, GS.inv])
	GS.playing = false
	if not buntu:
		for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
		DirAccess.remove_absolute(GS.save_path.trim_suffix(".json") + "_v3.3.json")      # cadangan yang dibuat isi_rintis
		DirAccess.remove_absolute(note)
	DirAccess.remove_absolute(ui.cfg_path)
	quit(1 if gagal or over else 0)

## Batas waktu nyata: simpan, catat, keluar 9. Dijalankan lagi dengan argumen sama = pemain memuat simpanannya di tempat itu.
func _potong() -> void:
	selesai = true
	GS.save_game()
	dao_n = GS.dao.terpakai()
	var isi := {}
	for k in CATAT: isi[k] = get(k)
	var f := FileAccess.open(GS.save_path.trim_suffix(".json") + ".catatan", FileAccess.WRITE)
	f.store_string(var_to_str(isi)); f.close()
	print("  ... %.0f mnt hari %d %s laba %d: %s" % [clock / 60.0, W.day, D.QUESTS[GS.quest].id, S.pasar.s.laba, keadaan()])
	_galat()
	GS.playing = false
	quit(1 if gagal else 9)
	while true: await process_frame

func _galat() -> void:
	for m in log_.found: lapor("LOG " + m)
	log_.found.clear()

func ada(p: String) -> bool: return p in pilihan
func uang() -> int: return GS.stones + S.kas.isi()
func keadaan() -> String:
	return "%s (%d/%d) di %s hari %d tahap %d dompet %d kas %d murid %d prajurit %d bangunan %s gudang %s tas %s" % [GS.quest_info().desc, GS.quest_progress(), GS.quest_info().goal, W.peta, W.day, GS.stage, GS.stones, S.kas.isi(), S.murid.jumlah(), S.perang.prajurit(), S.bangunan.daftar().map(func(b: Dictionary) -> String: return "%s%d%s" % [b.id, b.lv, "+" if b.sisa else ""]), S.kas.isi_gudang(), GS.inv]

## Keadaan wajar sesudah bab 8: tahap 24, pedang dan jurus menurut bot babak satu.
func _tamat_babak_satu() -> void:
	GS.stage = 24
	GS.sword = 10
	for s in D.SKILLS: GS.skills[s] = 4
	GS.skills[GS.root_element] = 8
	GS.stones = int(arg("uang", "10000" if ada("bangkrut") else "25000"))
	GS.inv = {"p_heal": 8, "p_qi": 5, "herb": 20, "lotus": 8, "core": 12, "scale": 4, "tom2": 1}
	GS.alat.senjata = "ped2"      # keduanya hadiah cerita bab 3
	for b in ["kenal_laras", "kenal_bayu", "kenal_kirana", "punya_cermin", "laras_pulang", "teman_laras", "teman_bayu", "teman_kirana", "tamat", "tamat_dilihat"]: GS.bendera[b] = true
	for b in range(1, 9): GS.bendera["bab_%d" % b] = true
	if pacar in ["laras", "bayu", "kirana"]: GS.pasangan = pacar; GS.hati[pacar] = 7
	GS.quest = D.awal_babak_dua()
	if arg("bab", "9") != "9": _loncat_bab(int(arg("bab", "9")))
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()

## --bab=n: sekte sewajarnya di awal bab itu, untuk mengulang satu bab tanpa memainkan yang sebelumnya.
func _loncat_bab(n: int) -> void:
	while D.QUESTS[GS.quest].bab < n:
		var q: Dictionary = D.QUESTS[GS.quest]
		if q.type == "stage": GS.stage = maxi(GS.stage, q.goal)
		for b: Variant in q.done: if b is Dictionary and not b.has("pilih"): GS.terap(b)
		for k: String in q.get("reward", {}): if _senjata(k): GS.inv[k] = GS.item_count(k) + 1
		GS.quest += 1
	GS.stage = maxi(GS.stage, TARGET.get(n - 1, 24))
	GS.sword = GS.stage / 2 - 2
	S.hari = 6 * (n - 8); W.day = S.hari
	GS.peta = Wil.RUMAH
	main.pergi(Wil.RUMAH)
	S.berdiri = true
	S.kas.masuk(6000 * (n - 9), "cerita")
	var no := 0
	for id: String in ["aula", "asrama", "sawah", "meditasi", "alkimia", "pasar", "barak", "leluhur"].slice(0, [0, 0, 2, 5, 6, 8, 8, 8][n - 8] if n < 16 else 8): _dirikan(id, 1 if n < 11 else 2 if n < 12 else 3 if id == "aula" else 2)
	while S.murid.jumlah() < [0, 0, 3, 6, 9, 11, 13][n - 8]: S.murid.masukkan(S.murid.buat({"lahir": S.hari - 24 * 20}))
	GS.counts["base"] = 0

func _dirikan(id: String, lv: int) -> void:
	for r in range(5, S.bangunan.jari(), 1):
		for k in 24:
			var p: Vector2i = W.tile(W.spawn) + Vector2i(Vector2.from_angle(TAU * k / 24.0) * r)
			if not S.bangunan.boleh_tempat(id, p).ok: continue
			S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": id, "x": p.x, "y": p.y, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
			S.bangunan.s.no += 1
			S.bangunan._ubah()
			return
	lapor("tidak ada tempat untuk " + id)

func _muat() -> void:
	GS.playing = false
	ui.playing = false
	ui.continue_game()
	while not ui.playing: await process_frame
	_ikat()
	await process_frame

# ---------------------------------------------------------------- pohon dan senjata
func _senjata(id: String) -> bool: return D.ITEMS.has(id) and D.ITEMS[id].kind == "senjata"

## Menghabiskan Dao Point lewat panelnya: saran teratas yang terbayar, tanpa dao yang melarang sesuatu. Petak dan senjata diurus _bersiap() di bot_jujur.
func _pohon() -> void:
	await tutup()
	ui.open("pohon")
	await process_frame
	var p: Control = ui.panel
	for k in 200:
		var s: Array = GS.dao.saran().filter(func(x: String) -> bool: return GS.dao.boleh(x).ok and not GS.dao.simpul()[x].e.any(func(e: Variant) -> bool: return e is Array and e[0] == "larang"))
		if s.is_empty(): break
		var n: int = GS.dao.terpakai()
		p._pilih(s[0], true)
		if not await aksi(p) or GS.dao.terpakai() == n: lapor("saran %s tidak bisa dibuka dari panel" % s[0]); break
		var d: Dictionary = GS.dao.simpul()[s[0]]
		if d.j in ["dao", "jurus"]: print("    pohon: %s %s" % [d.j, d.n])
	poin_sisa = GS.dao.poin()
	await tutup()

# ---------------------------------------------------------------- waktu
func tick() -> void:
	await physics_frame
	if not is_instance_valid(pl) or not pl.is_inside_tree(): _ikat(); foe_at.clear()
	if ui.kind == "talk": await baca()
	if paused:
		if ui.kind != "": ui.close()
		return
	clock += 1.0 / 60.0
	modes[mode] = modes.get(mode, 0.0) + 1.0 / 60.0
	if clock > limit: over = true
	if arg("lanjut", "") != "" and not selesai and stat.has("h") and ui.kind == "" and Time.get_ticks_msec() > int(arg("potong", "125")) * 1000 and not pl.dead and not GS.tribulation and GS.tunda == "" and threats().is_empty(): await _potong()
	aim_t -= 1.0 / 60.0
	if aim_t <= 0.0: aim_t = 0.15; aim_j = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 9.0)
	if GS.hp < GS.max_hp() * 0.42 and not pl.dead and GS.item_count("p_heal") > 0:
		if GS.use_pill("p_heal"): pills += 1
	if GS.can_breakthrough().ok and not GS.can_breakthrough().major and threats().is_empty(): GS.try_breakthrough()

## Jawaban: kata kunci menurut varian, selain itu acak. simpan_adegan = keluar dan muat lagi di tengah adegan misi, sekali tiap misi.
func baca() -> void:
	var n := 0
	for k in 6000:
		if ui.kind != "talk": break
		var p: Node = ui.panel
		if ada("simpan_adegan") and GS.tunda != "" and n == 3 and not sudah.has("sm_" + GS.tunda):
			sudah["sm_" + GS.tunda] = true
			GS.save_game()
			await _muat()
			n = 0
			continue
		if p._memilih:
			var b: Array = p._choices.get_children().filter(func(x: Button) -> bool: return not x.disabled)
			var t: Array = b.map(func(x: Button) -> String: return x.text)
			var i := _jawab(t)
			catatan[t[i]] = catatan.get(t[i], 0) + 1
			if "--ribut" in OS.get_cmdline_user_args(): print("      ? ", t, " -> ", i)
			b[i].pressed.emit()
		elif p._selesai: ui.close()
		else:
			if p._text.visible_characters >= 0:
				var s: float = p._text.text.split(" ").size() / 3.3
				talk_sec += s; clock += s
			p.advance()
			n += 1
		await process_frame
	while paused and ui.kind == "": await process_frame

func _jawab(t: Array) -> int:
	for i in t.size():
		var s: String = t[i].to_lower()
		if s.begins_with("serahkan padaku"): return i if randf() < 0.3 else t.size() - 1
		if ada("sendiri") and ["suka hidup sendiri", "begini saja sudah rumah", "sudah lengkap begini"].any(func(x: String) -> bool: return x in s): return i
		if ada("angkat") and "xiao dou jadi anakku" in s: return i
		if ada("tanpa_anak") and "tidak mau punya anak" in s: return i
		if pacar != "" and ["suka hidup sendiri", "sudah lengkap begini", "begini saja sudah rumah"].any(func(x: String) -> bool: return x in s):
			t = t.duplicate(); t.remove_at(i)      # yang punya pacar tidak memilih sendiri; pilihan ini selalu yang terakhir
			break
	return t.size() - 1 if ada("tolak") and not t[-1].begins_with("Beri aku waktu") else randi() % t.size()

func _ikat() -> void:
	super()
	var g: AStarGrid2D = mgr._grid      # berjalan di jalur tepi = menyeberang; hanya di gerbang boleh
	for i in 256: for k in 5: for t: Vector2i in [Vector2i(i, k), Vector2i(i, 255 - k), Vector2i(k, i), Vector2i(255 - k, i)]: g.set_point_solid(t, g.is_point_solid(t) or not W.masuk.values().any(func(m: Vector2) -> bool: return m.distance_to(W.center(t)) < 80.0))
func rest(n: int) -> void: for i in n: await process_frame

# ---------------------------------------------------------------- panel
func tutup() -> void:
	for k in 200:
		if ui.kind == "talk": await baca()
		elif ui.kind != "": ui.close()
		elif not paused: return
		await process_frame

## Lewat pintu di layar sekte (tombol G) bila ada; pintu terkunci = tidak terbuka.
func buka(k: String, a: Variant = null) -> Control:
	await tutup()
	pl.move_override = Vector2.ZERO
	clock += 1.5
	ui.open("sekte")
	var b := ui.panel.body.find_child("pintu_" + k, true, false) as Button
	if b and b.disabled:
		if "--ribut" in OS.get_cmdline_user_args(): print("      pintu %s tertutup: %s" % [k, ui.panel.kunci(k)])
		await tutup()
		return null
	ui.open(k, a, "sekte")
	await process_frame
	return ui.panel

func pilih(p: Control, id: Variant) -> bool:
	for i in p.rows.size(): if typeof(p.rows[i].id) == typeof(id) and p.rows[i].id == id: p._select(i); await process_frame; return true
	return false
func tekan(p: Control, t: String) -> bool:
	if not is_instance_valid(p): return false
	var b := p.find_child(t, true, false) as Button
	if b == null or b.disabled: return false
	b.pressed.emit()
	clock += 0.4
	await process_frame
	return true
func klik(p: Control, t: String) -> bool:
	for b: Button in p.find_children("*", "Button", true, false):
		if not b.text.begins_with(t) or b.disabled: continue
		if b.toggle_mode: b.button_pressed = true
		b.pressed.emit()
		clock += 0.6
		await process_frame
		return true
	return false
func aksi(p: Control) -> bool:
	if not is_instance_valid(p) or p.action == null or not is_instance_valid(p.action) or p.action.disabled: return false
	p.action.pressed.emit()
	clock += 1.0
	await process_frame
	return true
## Tekan tombol jumlah sampai p.n = n. langkah = [nama tombol, besarnya] dari yang besar.
func setel(p: Control, n: int, langkah: Array) -> void:
	for x: Array in langkah:
		for i in 60:
			if absi(n - p.n) < absi(x[1]) or signi(n - p.n) != signi(x[1]): break
			var was: int = p.n
			if not await tekan(p, x[0]) or p.n == was: break
const PULUH := [["n_3", 10], ["n_2", 1], ["n_0", -10], ["n_1", -1]]

func setor(n: int) -> bool:
	n = mini(n, GS.stones)
	if n < 1: return false
	var p := await buka("gudang", "kas")
	if p == null: return false
	await pilih(p, "setor")
	if n >= GS.stones: await tekan(p, "n_4")
	else: await setel(p, ceili(n / 100.0) * 100, [["n_3", 1000], ["n_2", 100], ["n_1", -100]])
	var y := await aksi(p)
	await tutup()
	return y
## Kas sekte paling sedikit n; dompet dipakai lebih dulu.
func isi_kas(n: int) -> bool:
	if S.kas.isi() < n: await setor(n - S.kas.isi())
	return S.kas.isi() >= n

func beli(id: String, n: int) -> int:
	var p := await buka("pasar", W.peta)
	if p == null: return 0
	var was: int = GS.item_count(id)
	if await pilih(p, id):
		await setel(p, n, PULUH)
		await aksi(p)
	await tutup()
	return GS.item_count(id) - was
func jual(id: String, n: int, gudang := false) -> int:
	var p := await buka("pasar", W.peta)
	if p == null: return 0
	var was := uang()
	await klik(p, "Jual")
	if gudang: await klik(p, "Gudang sekte")
	if await pilih(p, id):
		await setel(p, n, PULUH)
		await aksi(p)
	await tutup()
	return uang() - was

## Menjual kelebihan di tas dan gudang ke kota ini, selama untung. Bahan bangunan, bekal, dan bahan pil disisakan.
const SISA := {"kayu": 60, "batu": 60, "kertas": 20, "beras": 80, "herb": 40, "lotus": 40, "teh": 6, "arak": 5}
func jual_stok() -> void:
	if not Wil.ada(W.peta) or not Wil.kota(W.peta) or S.pasar.tertutup(W.peta): return
	for gudang in [true, false]:
		var punya: Dictionary = S.kas.isi_gudang() if gudang else GS.inv
		for id: String in punya.keys():
			if _senjata(id) or not S.pasar._dijual(W.peta, id) or id.begins_with("core") and id != "core" or id in ["embun_awan", "cincin", "benih_jiwa", "p_heal"] : continue
			var n: int = punya.get(id, 0) - (SISA.get(id, 0) if gudang or not S.berdiri else 0)
			if n < 1: continue
			n = S.pasar.serap(W.peta, id, n, S.pasar.kas_kota(W.peta)).x
			var h: int = S.pasar.harga_jual(W.peta, id, n) if n > 0 else 0
			if h < 15 or not gudang and h < S.pasar.modal(id, n): continue
			await jual(id, n, gudang)

# ---------------------------------------------------------------- berjalan
func path_to(to: Vector2, near: float, sec: float, wary := true, stop := Callable()) -> bool:
	var di: String = W.peta
	for i in 120:      # terdorong ke jalur tepi yang ditutup di _ikat: menjauh dulu
		if not mgr._grid.is_point_solid(W.tile(pl.position)) or W.tile(pl.position).clamp(Vector2i(5, 5), Vector2i(250, 250)) == W.tile(pl.position): break
		pl.move_override = pl.position.direction_to(W.spawn)
		await tick()
	pl.move_override = Vector2.ZERO
	return await super(to, near, sec, wary, func() -> bool: return W.peta != di or stop.is_valid() and stop.call()) and W.peta == di

## Lebih dari 3 tingkat di atas pemain sudah berat: siluman liar sampai 6 tingkat di atas angka daerahnya.
func bahaya(w: String) -> float: return maxf(0.0, GS.tingkat_liar(w)[1] - GS.stage - 3.0) if S.wilayah.pemilik(w) != "kita" else 0.0
## Sisi menuju id, memutari daerah yang musuhnya jauh lebih kuat, seperti pemain yang membaca tingkat bahaya di peta benua.
func rute(id: String) -> String:
	var nilai := {id: 0.0}
	var antre := [id]
	while not antre.is_empty():
		var a: String = antre.pop_front()
		for b: String in Wil.W:
			if Wil.jarak(a, b) != 1: continue
			var v: float = nilai[a] + 1.0 + bahaya(a) * 0.5
			if v < nilai.get(b, INF): nilai[b] = v; antre.append(b)
	var best := ""
	for sisi: String in main.SISI:
		var c: Vector2i = Wil.sel(W.peta) + Vector2i(main.SISI[sisi])
		var b := "w%d%d" % [c.x, c.y]
		if Wil.ada(b) and W.masuk.has(sisi) and (best == "" or nilai[b] + bahaya(b) * 0.5 < best.to_float()): best = "%f %s" % [nilai[b] + bahaya(b) * 0.5, sisi]
	return best.get_slice(" ", 1)

func ke(id: String) -> bool:
	for k in 24:
		if W.peta == id or over: break
		if pl.dead: await until_alive()
		mode = "jalan"
		if not Wil.ada(W.peta) or not Wil.ada(id) and W.gerbang != Vector2.ZERO:
			var tuju: String = id if not Wil.ada(id) else Wil.PELABUHAN
			await path_to(W.gerbang, 40.0, 180.0)
			if pl.position.distance_to(W.gerbang) > 60.0: continue
			ui.open("layar")
			await process_frame
			ui.berlayar(tuju)
			for i in 900:
				if W.peta == tuju and ui.kind != "loading": break
				await process_frame
			_ikat()
			await tutup()
			continue
		var sisi: String = rute(id if Wil.ada(id) else Wil.PELABUHAN)
		var di: String = W.peta
		var at: Vector2 = W.masuk[sisi]
		await path_to(at, 26.0, 240.0)
		if k > 4: print("    ke %s langkah %d: %s petak %s -> %s jalur %d ancaman %s darah %.0f%% mati %s jeda %s panel %s" % [id, k, W.peta, W.tile(pl.position), W.tile(at), mgr.path(pl.position, at).size(), threats().map(func(e: Node2D) -> String: return "%s%d %d %s" % [e.kind, e.level, e.state, W.tile(e.position)]), GS.hp / GS.max_hp() * 100.0, pl.dead, paused, ui.kind])
		if W.peta != di or pl.position.distance_to(at) > 40.0: continue
		for i in 240:
			if W.peta != di or pl.dead: break
			pl.move_override = Vector2(main.SISI[sisi])
			await tick()
		pl.move_override = Vector2.ZERO
		if W.peta != di: await path_to(W.lapang(pl.position + Vector2(main.SISI[sisi]) * 240.0), 24.0, 12.0)      # menjauh dari tepi dulu, supaya jalur di pinggir tidak menyeberang balik
	if W.peta != id and not over: print("    tidak sampai ke %s, masih di %s petak %s" % [id, W.peta, W.tile(pl.position)])
	return W.peta == id

# ---------------------------------------------------------------- hari
func gedung_semedi() -> bool: return ["meditasi", "rumah_ketua", "urat_roh"].any(func(b: String) -> bool: return S.bangunan.lv(b) > 0)
func lewati(n: int) -> void:
	await tutup()
	if S.perang.jalan().any(func(x: Dictionary) -> bool: return x.wilayah == W.peta and x.tempur > 0): await perang_di_sini(); return
	if GS.hp <= 0.0: await until_alive()
	if W.peta == Wil.RUMAH and gedung_semedi():
		ui.open("semedi")
		await process_frame
		var p: Control = ui.panel
		await pilih(p, 1 if n < 3 else 3 if n < 7 else 7 if n < 14 else 14)
		var h: int = W.day
		await aksi(p)
		semedi_n += W.day - h
		clock += 5.0
	else:
		if not W.crystals.is_empty() and W.peta != Wil.RUMAH or not S.berdiri: pass
		var r: float = GS.meditation_rate(W.qi_density(W.crystals[0]) if W.crystals else 1.0)
		GS.gain_xp(r * HARI)
		W.day += 1
		clock += HARI; lompat += HARI
	mode = "tunggu"
	GS.hp = maxf(GS.hp, minf(GS.max_hp(), GS.hp + GS.max_hp()))
	await rest_sec(4.6)      # cukup senggang untuk kejadian harian
	await tutup()

# ---------------------------------------------------------------- uang dan bahan
func kota_dekat() -> Array: return Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w) and Wil.jarak(w, Wil.RUMAH) <= 5 and bahaya(w) <= 0.0 and not S.pasar.tertutup(w))

## Barang yang layak dibawa dari a ke b: [{id, n, laba}] paling banyak 6 jenis, menurut jual borongan ditambah lapak.
func muatan(a: String, b: String, modal: int) -> Array:
	var out := []
	for id: String in S.pasar.barang(a):
		if not S.pasar._dijual(b, id): continue
		var best := {"laba": 0.0}
		for n in [3, 6, 10, 20, 40, 80, 140]:
			if n > S.pasar.stok(a, id): break
			var h: int = S.pasar.harga_beli(a, id, n)
			if h < 1 or h > modal: break
			var eceran: int = mini(n, int(0.35 * S.lapak.sisa_jatah(b) / S.lapak.pantas(b, id)))
			var j: Vector2i = S.pasar.serap(b, id, n - eceran, S.pasar.kas_kota(b)) if n > eceran else Vector2i.ZERO
			if j.x < n - eceran: break
			var l: float = j.y + eceran * S.lapak.pantas(b, id) - h
			if l > best.laba: best = {"id": id, "n": n, "laba": l, "h": h}
		if best.laba > 0.0: out.append(best)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.laba > y.laba)
	var isi := []
	for x: Dictionary in out:
		if isi.size() < S.lapak.meja() and x.h <= modal: isi.append(x); modal -= x.h
	return isi

## Satu putaran dagang: beli yang murah, jalan, buka lapak, sisanya dijual borongan. -> laba tercatat
func dagang() -> int:
	var best := {"l": 0.0}
	var kota := kota_dekat()
	for a: String in kota:
		for b: String in kota:
			if a == b: continue
			var jauh: int = (Wil.jarak(W.peta, a) if Wil.ada(W.peta) else 9) + Wil.jarak(a, b)
			var isi := muatan(a, b, int(GS.stones * 0.8))
			var l := 0.0
			for i in isi.size(): l += isi[i].laba * (1.0 if i < 2 else 0.4)      # kas kota dipakai bersama
			if l / (jauh + 1.0) > best.l: best = {"l": l / (jauh + 1.0), "a": a, "b": b}
	if best.l < 1.0: return 0
	var was := uang()
	var laba0: int = S.pasar.s.laba
	var mulai := clock
	if not await ke(best.a): return 0
	var isi := muatan(best.a, best.b, int(GS.stones * 0.8))
	await buka_lapak()      # kota asal juga punya pembeli
	await jual_stok()
	for x: Dictionary in isi: await beli(x.id, x.n)
	if isi.is_empty() or not await ke(best.b): return 0
	await buka_lapak()
	var laku: int = S.pasar.s.laba - laba0
	await jual_stok()
	print("    dagang %s %s->%s: uang %+d, laba lapak %+d borongan %+d, %.1f mnt, hari %d" % [isi.map(func(x: Dictionary) -> String: return "%d %s" % [x.n, x.id]), best.a, best.b, uang() - was, laku, S.pasar.s.laba - laba0 - laku, (clock - mulai) / 60.0, S.hari])
	return S.pasar.s.laba - laba0

## Menjaga lapak lewat tombol yang sama dengan pemain: E melayani dan menyebut harga, Spasi menerima.
func buka_lapak() -> void:
	if not S.lapak.boleh_buka(W.peta).ok: return
	await tutup()
	mode = "lapak"
	ui.open("lapak")
	await process_frame
	var p: Control = ui.panel
	p._rak.find_child("pilihkan", false, false).pressed.emit()
	await process_frame
	if p.taruh.is_empty(): await tutup(); return
	var b := p._rak.find_child("buka", false, false) as Button
	if b.disabled: await tutup(); return
	b.pressed.emit()
	for i in 60000:
		if not is_instance_valid(p) or not p.fase in ["jaga", "tawar"]: break
		await process_frame
		clock += 1.0 / 60.0
		modes[mode] = modes.get(mode, 0.0) + 1.0 / 60.0
		if not is_instance_valid(p): break
		if p.fase == "tawar" and p._jeda <= 0.0 and i % 40 == 0:
			var o: Dictionary = S.lapak.tampak(p._kini)
			await tombol(KEY_SPACE if o.tawar >= o.minta * 0.88 or o.get("sabar", 9) <= 1 else KEY_E)
		elif p.fase == "jaga" and i % 40 == 0: await tombol(KEY_E)
	await tutup()

func tombol(kode: int) -> void:
	for tekan_ in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = kode; e.keycode = kode; e.pressed = tekan_
		root.push_input(e, true)
		await process_frame

func cari_uang(n: int) -> void:
	for id: String in ["scale", "core", "ore", "flame"]:      # jual sisa tas dulu
		if GS.item_count(id) > 3 and Wil.ada(W.peta) and Wil.kota(W.peta) and uang() < n: await jual(id, mini(GS.item_count(id), S.pasar.serap(W.peta, id, GS.item_count(id), S.pasar.kas_kota(W.peta)).x))
	if uang() >= n: return
	if uang() < 400:      # bangkrut: jual isi tas di Dewmarket, sisanya dari buruan
		if W.peta != "w73": await ke("w73")
		else:
			var was := uang()
			await buka_lapak()
			await jual_stok()
			if uang() - was < 30: await hunt("")
		return
	if await dagang() > 0: return
	await pulang_urus(); await lewati(1)

## Bahan (tanpa spirit stone) ada di tas atau gudang. Dibeli di kota terdekat yang menjualnya.
func bahan(perlu: Dictionary, tas_saja := false) -> bool:
	for id: String in perlu:
		if id == "stone": continue
		var kurang: int = perlu[id] - GS.item_count(id) - (0 if tas_saja else S.kas.gudang(id))
		if kurang <= 0: continue
		if tas_saja and S.kas.gudang(id) > 0:
			var p := await buka("gudang", "ambil")
			if p and await pilih(p, id): await setel(p, mini(kurang, S.kas.gudang(id)), PULUH); await aksi(p)
			await tutup()
			return false
		var best := ""
		var nilai := INF
		for w: String in Wil.W:
			if not Wil.kota(w) or S.pasar.tertutup(w) or S.pasar.stok(w, id) < 1 or not S.pasar._dijual(w, id): continue
			var n := mini(kurang, S.pasar.stok(w, id))
			var v: float = (Wil.jarak(W.peta, w) if Wil.ada(W.peta) else Wil.jarak(Wil.PELABUHAN, w) + 1) * 150.0 + S.pasar.harga_beli(w, id, n) * float(kurang) / n + (600.0 if n < kurang else 0.0) + bahaya(w) * 600.0
			if v < nilai: nilai = v; best = w
		if best == "": lapor("tidak ada kota yang menjual " + id); buntu = true; return false
		var n := mini(kurang, S.pasar.stok(best, id))
		while n > 1 and S.pasar.harga_beli(best, id, n) > GS.stones: n -= 1
		if S.pasar.harga_beli(best, id, n) > GS.stones: await cari_uang(uang() + 400); return false
		if await ke(best): await beli(id, mini(kurang, n))
		return false
	return true

# ---------------------------------------------------------------- sekte
func pulang() -> bool: return await ke(Wil.RUMAH)

## Bangunan id paling sedikit tingkat lv, lengkap dengan Main Hall yang dituntutnya. Satu langkah tiap panggilan.
func bangun(id: String, lv := 1) -> bool:
	var B: RefCounted = S.bangunan
	if B.lv(id) >= lv: return true
	var aula: int = maxi(lv if B.lv(id) > 0 or lv > 1 else 1, Bgn.B[id][4])
	if id != "aula" and B.lv("aula") < aula:
		await bangun("aula", aula); return false
	var punya: Array = B.daftar().filter(func(b: Dictionary) -> bool: return b.id == id)
	if not punya.is_empty() and punya[0].sisa > 0:
		await pulang_urus()
		if punya[0].sisa > 0: await lewati(1)
		return false
	var biaya: Dictionary = Bgn.biaya(id, B.lv(id) + 1)
	if uang() < biaya.stone: await cari_uang(biaya.stone); return false
	if not await bahan(biaya): return false
	if not await pulang(): return false
	if not await isi_kas(biaya.stone): await cari_uang(uang() + 300); return false
	var p := await buka("bangun", id if punya.is_empty() else punya[0].no)
	if p == null: lapor("layar bangunan tertutup"); return false
	if not punya.is_empty():
		if not await aksi(p): lapor("%s tidak bisa dinaikkan: %s" % [id, B.boleh_naik(punya[0].no).why])
	elif not await aksi(p): lapor("%s tidak bisa dibangun: %s" % [id, p._kenapa(id)])
	await tutup()
	return false

func pulang_urus() -> void: if await pulang(): await urus()

## Urusan harian: calon murid, tugas, misi luar, kas.
func urus() -> void:
	if not S.berdiri or urus_hari == S.hari: return
	urus_hari = S.hari
	mode = "urus"
	if S.bangunan.tempat_ada() if S.bangunan.has_method("tempat_ada") else S.murid.tempat() > 0:
		if not S.murid.calon().is_empty() and S.murid.boleh_terima().ok:
			var p := await buka("murid", "gerbang")
			while p and S.murid.boleh_terima().ok and not S.murid.calon().is_empty() and await tekan(p, "terima"): pass
	if S.murid.jumlah() > 0:
		var p := await buka("murid")
		if p: await klik(p, "Atur otomatis")
		await misi_luar()
	var sehari: int = S.murid.biaya_harian().gaji + S.murid.biaya_harian().porsi * 5 + S.perang.prajurit() + S.bangunan.perawatan()
	if S.kas.isi() < sehari * 4: await setor(mini(GS.stones / 2, sehari * 8))
	await tutup()

func misi_luar() -> void:
	if S.murid.misi_jalan().size() >= S.murid.regu(): return
	var p := await buka("misi")
	if p == null: return
	for id: int in p.rows.map(func(r: Dictionary) -> int: return r.id):
		if S.murid.misi_jalan().size() >= S.murid.regu() or p.bagian != "papan": break
		if not await pilih(p, id): continue
		if not await tekan(p, "pilihkan"): break
		if S.murid.peluang_misi(id, p._regu) < 0.6 or S.murid._di_papan(id).bahaya > 0.55: continue
		await tekan(p, "berangkat")
	await tutup()

func rekrut(n: int) -> void:
	n = mini(n, S.perang.kapasitas()) - S.perang.prajurit()
	if n < 1: return
	if uang() < n * 20 + 200: await cari_uang(n * 20 + 300); return
	await isi_kas(n * 20 + 100)
	var p := await buka("perang", "prajurit")
	if p == null: return
	await setel(p, n, PULUH)
	if not await aksi(p): lapor("rekrut %d gagal" % n)
	await tutup()

## Menyerang w dengan semua yang ada; pemain ikut berdiri di sana.
func taklukkan(w: String) -> void:
	var P: RefCounted = S.perang
	if P.jalan().any(func(x: Dictionary) -> bool: return x.menyerang and x.wilayah == w):
		await ke(w)
		await perang_di_sini()
		return
	if P.prajurit() < mini(20, P.kapasitas()): await pulang(); await rekrut(20)
	await isi_kas(400)
	var p := await buka("perang", w)
	if p == null: return
	if not await pilih(p, w): lapor("daerah %s tidak ada di daftar serang" % w); return
	await tekan(p, "n_4")
	await tekan(p, "regu_3")
	var r: float = P.taksir(w, p.n, p.regu)
	if not await aksi(p): print("    serangan ditolak: ", P.boleh_serang(w, p.n, p.regu).why); await tutup(); await lewati(1); return
	print("    menyerang %s, peluang tanpa ketua %.0f%%" % [w, r * 100.0])
	await tutup()

## Menunggu dan ikut bertempur di peta ini sampai tidak ada lagi.
func perang_di_sini() -> void:
	mode = "perang"
	for k in 40:
		var ini: Array = S.perang.jalan().filter(func(x: Dictionary) -> bool: return x.wilayah == W.peta)
		if ini.is_empty() or over: return
		if ini.any(func(x: Dictionary) -> bool: return x.tempur > 0):
			if W.medan.has("pusat"): await path_to(W.medan.pusat, 120.0, 40.0, true, func() -> bool: return not threats().is_empty())
			if threats().is_empty(): await rest_sec(2.0)
			else: await fight()
			mode = "perang"
		else:
			var sisa: int = ini.map(func(x: Dictionary) -> int: return x.tiba).min() - S.hari
			if sisa > 0: await lewati(1)
			else: await rest_sec(3.0)

# ---------------------------------------------------------------- terobosan
func naik_tahap() -> void:
	if GS.MAJOR.has(GS.stage + 1) and GS.item_count(GS.MAJOR[GS.stage + 1][0]) == 0:
		var pil: String = GS.MAJOR[GS.stage + 1][0]
		if GS.recipe_open(pil):
			if S.bangunan.lv("alkimia") < 1: await bangun("alkimia"); return
			if not await bahan(D.RECIPES[pil].need, true): return
			if not await pulang(): return
			await tutup()
			ui.open("craft")
			await process_frame
			if not await pilih(ui.panel, pil) or not await aksi(ui.panel): lapor("tidak bisa meracik " + pil)
			await tutup()
			return
		lapor("resep %s belum terbuka: %s" % [pil, GS.resep_kurang(pil)]); buntu = true
		return
	if GS.xp >= GS.xp_need() and GS.can_breakthrough().ok:
		if GS.can_breakthrough().major: await tribulation()
		else: GS.try_breakthrough(); await tutup()
		return
	if not gedung_semedi() and uang() > 2500: await bangun("meditasi"); return
	await pulang_urus()
	await lewati(1)

# ---------------------------------------------------------------- hal tak terduga
func kejutan() -> void:
	var id: String = D.QUESTS[GS.quest].id
	if ada("bangkrut") and id == "ranjang" and not sudah.has("bangkrut"):
		sudah.bangkrut = true
		GS.stones = 0; S.kas.bayar(S.kas.isi(), "curi")
		print("    KEJUTAN: semua uang habis")
	if ada("murid_habis") and id == "misi_pertama" and not sudah.has("murid"):
		sudah.murid = true
		for m: Dictionary in S.murid.semua().duplicate(): S.murid._keluar(m)
		print("    KEJUTAN: semua murid pergi, sisa %d" % S.murid.jumlah())
		pilihan.remove_at(pilihan.find("murid_habis"))
	elif sudah.has("murid") and ada("murid_habis"): pilihan.remove_at(pilihan.find("murid_habis"))
	if ada("taklukkan_dulu") and id == "misi_pertama" and S.wilayah.milik("kita").size() < 3 and not sudah.has("takluk"):
		if not await bangun("barak"): return
		for w: String in ["w73"]:
			if S.wilayah.pemilik(w) != "kita": await taklukkan(w); return
		sudah.takluk = true
		print("    KEJUTAN: sudah menguasai %s sebelum disuruh" % [S.wilayah.milik("kita")])
	if ada("nikah_dulu") and id == "ke_zhaojing" and not S.keluarga.menikah() and pacar != "":
		if not await bangun("rumah_ketua"): return
		if not await bahan({"cincin": 1}): return
		await lamar()

func lamar() -> void:
	var k: RefCounted = S.keluarga
	var id: String = pacar if pacar != "" else k.calon()[0] if not k.calon().is_empty() else ""
	if id == "" or not id in k.calon(): return
	var p := await buka("keluarga", id)
	if p == null: lapor("layar keluarga tertutup"); return
	await pilih(p, id)
	if k.boleh_lamar(id).ok: await tekan(p, "lamar")
	else:
		await tekan(p, "jalan")
		await tutup()
		if int(GS.hati.get(id, 0)) < 8: await pulang_urus(); await lewati(1)
	await tutup()

# ---------------------------------------------------------------- misi
func step_quest() -> void:
	if pl.dead: await until_alive()
	var q: Dictionary = D.QUESTS[GS.quest]
	if S.berdiri and W.peta == Wil.RUMAH: await urus()
	if GS.dao.poin() > poin_sisa and threats().is_empty(): await _pohon()
	_bersiap()
	if GS.quest_ready():
		if q.npc == "": await rest_sec(0.5); return
		if q.lapor != "" and not await ke(q.lapor): return
		if not GS.npc_ada(q.npc): lapor("%s tidak ada di %s" % [q.npc, W.peta]); buntu = true; return
		await talk(q.npc)
		return
	if GS.xp >= GS.xp_need() and GS.stage < TARGET.get(q.bab, 99) and q.type != "stage" and S.bangunan.lv("aula") > 1 and S.perang.ancaman().is_empty() and not GS.tribulation:
		await naik_tahap()      # Qi penuh: siapkan pil dan terobos dulu, seperti pemain
		return
	if GS.item_count("p_heal") < 4 and GS.stones > 1500 and Wil.ada(W.peta) and Wil.kota(W.peta): await beli("p_heal", 6)
	match q.type:
		"go": await ke(q.what)
		"tempat":
			if await ke(q.peta): await path_to(W.tempat[q.what], 30.0, 200.0)
		"kill":
			if await ke(q.peta):
				if D.ENEMIES[q.what].get("boss", false): await boss(q.what)
				else: await hunt(q.what)
		"collect": await bahan({q.what: q.goal}, true)
		"stage": await naik_tahap()
		"sekte": await _sekte(q)

func _sekte(q: Dictionary) -> void:
	var b: PackedStringArray = q.what.split(":")
	match b[0]:
		"bangunan": await bangun(b[1], q.goal)
		"murid":
			if S.murid.jumlah() >= S.murid.tempat() or S.murid.tempat() < q.goal:
				await bangun("asrama", S.bangunan.lv("asrama") + 1); return
			await pulang()
			if q.id == "tiga_orang" and not sudah.has("tanya_gu"): sudah.tanya_gu = true; await talk("gutao"); await talk("gutao")
			await urus()
			if S.murid.jumlah() < q.goal: await lewati(1)
		"menyamar":
			var p := await buka("samar")
			await pilih(p, "kuli")
			if not await aksi(p): print("    belum bisa menyamar: ", S.samar.boleh_pakai("kuli").why); await tutup(); await lewati(1)
			await tutup()
		"untung":
			if await dagang() <= 0:
				if S.berdiri: await pulang_urus()
				await lewati(1)
		"misi_selesai": await pulang_urus(); await lewati(1)
		"prajurit":
			if S.perang.kapasitas() < q.goal and S.bangunan.lv("barak") < 1: await bangun("barak"); return
			await pulang(); await urus()
			await rekrut(q.goal)
			if S.perang.kapasitas() < q.goal and S.perang.prajurit() < q.goal: await lewati(1)
		"bertahan_misi":
			await pulang_urus()
			if S.perang.ancaman().is_empty(): await lewati(1)
			else: await perang_di_sini()
		"wilayah": await taklukkan("w73" if S.wilayah.pemilik("w73") != "kita" else "w83")
		"sekutu": await _sekutu()
		"rumah_tangga":
			if ada("sendiri") or S.keluarga.calon().is_empty(): await pulang(); await talk("gutao")
			else:
				await lamar()
		"anak":
			if S.keluarga.menikah() and not ada("angkat") and not ada("tanpa_anak"):
				await bahan({"benih_jiwa": 1})
				var p := await buka("keluarga")
				await pilih(p, "rumah")
				if not await tekan(p, "tanam"): print("    belum bisa menanam: ", S.keluarga.boleh_tanam().why); await tutup(); await lamar_jalan()
				await tutup()
			else: await pulang(); await talk("gutao")
		_: lapor("jenis misi tidak dikenal " + q.what); buntu = true

func lamar_jalan() -> void:
	var p := await buka("keluarga", S.keluarga.pasangan())
	if p: await pilih(p, S.keluarga.pasangan()); await tekan(p, "jalan")
	await tutup()
	await lewati(1)

func _sekutu() -> void:
	var A: RefCounted = S.faksi
	var calon: Array = A.daftar().filter(func(x: String) -> bool: return A.status(x) in ["netral", "dagang"] and A._lawan_kawan(x).is_empty())
	calon.sort_custom(func(x: String, y: String) -> bool: return A.hubungan(x) > A.hubungan(y))
	var f: String = calon[0]
	for jenis in ["sekutu", "hadiah"]:
		var t: Dictionary = A.tawaran(f).filter(func(x: Dictionary) -> bool: return x.jenis == jenis)[0]
		if not t.ok or t.peluang < 0.3: continue
		if uang() < t.biaya + 200: await cari_uang(t.biaya + 300); return
		await isi_kas(t.biaya + 100)
		var p := await buka("faksi", f)
		await tekan(p, "j_" + jenis)
		await aksi(p)
		print("    %s ke %s: %s (hubungan %d)" % [jenis, f, p.jawab if is_instance_valid(p) else "?", A.hubungan(f)])
		await tutup()
		return
	await pulang_urus()
	await lewati(1)
