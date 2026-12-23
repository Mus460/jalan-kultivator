extends Node
## Keadaan permainan: kultivasi, barang, jurus, quest, simpanan. Data di logic/data.gd.
## GS sendiri menangani Bus.enemy_killed (xp, hitungan), Bus.talk (on_talk), dan Bus.player_died (hukuman, gagal kesengsaraan).
const D := preload("res://logic/data.gd")
const MAX_STAGE := 18
const REALMS := ["Pemurnian Qi", "Pembangunan Fondasi", "Inti Emas", "Jiwa Baru Lahir", "Transformasi Dewa"]
const PHASES := ["Awal", "Tengah", "Akhir"]
const MAJOR := {9: ["p_fondasi", 3], 12: ["p_inti", 5], 15: ["p_jiwa", 7], 18: ["p_dewa", 9]} # tahap tujuan: [pil, jumlah petir]
const AUTOSAVE := 20.0

var world_seed := 1
var root_element := "api"
var stage := 0
var xp := 0.0
var hp := 100.0
var qi := 60.0
var stones := 0
var inv := {}
var skills := {}
var sword := 0
var quest := 0
var counts := {}            # jenis musuh -> jumlah dibunuh; "craft_<id>" -> jumlah diracik; "base" -> hitungan saat quest mulai
var tribulation := false
var pos := Vector2.ZERO     # ZERO = belum pernah disimpan, pakai World.spawn
var play_time := 0.0

var playing := false
var save_path := "user://save.json"
var _autosave := 0.0
var _said := {}             # npc -> ucapan percakapan terakhir
var _talk_key := []         # [npc, frame], supaya on_talk ganda dalam satu frame tidak menyelesaikan dua quest

func _ready() -> void:
	# Uji otomatis tidak boleh menimpa simpanan pengguna.
	if "--auto" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless" or get_tree().get_script() != null:
		save_path = "user://save_uji.json"
	Bus.enemy_killed.connect(_on_kill)
	Bus.talk.connect(on_talk)
	Bus.player_died.connect(_on_died)
	Bus.player_respawned.connect(func(): if hp <= 0.0: hp = max_hp())

func _process(dt: float) -> void:
	if not playing: return
	play_time += dt
	_autosave += dt
	if _autosave >= AUTOSAVE: save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and playing: save_game()

# ---------- Mulai, simpan, muat ----------
func new_game(el: String, s: int) -> void:
	world_seed = s
	root_element = el if D.SKILLS.has(el) else "api"
	stage = 0; xp = 0.0; stones = 0; sword = 0; quest = 0; play_time = 0.0
	inv = {"p_heal": 2}
	skills = {root_element: 1}
	counts = {"base": 0}
	tribulation = false
	pos = Vector2.ZERO
	World.tod = 0.35
	World.day = 1
	_begin()

func _begin() -> void:
	if hp <= 0.0 or stage == 0 and play_time == 0.0:
		hp = max_hp()
		qi = max_qi()
	_said.clear()
	_talk_key = []
	_autosave = 0.0
	playing = true
	Bus.quest_changed.emit()

func save_game() -> bool:
	_autosave = 0.0
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p: pos = p.position
	var bag := inv.duplicate()
	if tribulation: # keluar di tengah petir: pil dikembalikan
		var pill: String = MAJOR[stage + 1][0]
		bag[pill] = bag.get(pill, 0) + 1
	var data := {"v": 1, "seed": world_seed, "root": root_element, "stage": stage, "xp": xp, "hp": hp, "qi": qi,
		"stones": stones, "inv": bag, "skills": skills, "sword": sword, "quest": quest, "counts": counts,
		"pos": [pos.x, pos.y], "play_time": play_time, "tod": World.tod, "day": World.day}
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return _save_failed()
	f.store_string(JSON.stringify(data))
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK: return _save_failed()
	# Simpanan lama yang rusak tidak boleh menggantikan cadangan yang masih baik.
	if not _read(save_path).is_empty(): DirAccess.rename_absolute(save_path, save_path + ".bak")
	if DirAccess.rename_absolute(tmp, save_path) != OK: return _save_failed()
	return true

func _save_failed() -> bool:
	Bus.toast.emit("Gagal menyimpan permainan")
	return false

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not j.data is Dictionary: return {}
	var d: Dictionary = j.data
	for k in ["v", "seed", "stage", "xp", "hp", "qi", "stones", "sword", "quest"]:
		if not d.get(k) is float: return {}
	for k in ["inv", "skills", "counts"]:
		if not d.get(k) is Dictionary: return {}
	return d if D.SKILLS.has(d.get("root")) else {}

func _read_any() -> Dictionary:
	var d := _read(save_path)
	return d if not d.is_empty() else _read(save_path + ".bak")

func has_save() -> bool: return not _read_any().is_empty()

func load_game() -> bool:
	var d := _read_any()
	if d.is_empty(): return false
	world_seed = int(d.seed)
	root_element = d.root
	stage = clampi(int(d.stage), 0, MAX_STAGE)
	sword = clampi(int(d.sword), 0, D.SWORD_MAX)
	quest = clampi(int(d.quest), 0, D.QUESTS.size())
	stones = maxi(0, int(d.stones))
	inv = _ints(d.inv, D.ITEMS, 1 << 30)
	skills = _ints(d.skills, D.SKILLS, D.SKILL_MAX)
	if not skills.has(root_element): skills[root_element] = 1
	counts = _ints(d.counts, {}, 1 << 30)
	tribulation = false
	xp = clampf(d.xp, 0.0, xp_need() * 2.0)
	hp = clampf(d.hp, 0.0, max_hp())
	qi = clampf(d.qi, 0.0, max_qi())
	play_time = _num(d, "play_time", 0.0)
	World.tod = fposmod(_num(d, "tod", 0.35), 1.0)
	World.day = maxi(1, int(_num(d, "day", 1.0)))
	var a: Variant = d.get("pos")
	pos = Vector2(a[0], a[1]) if a is Array and a.size() == 2 and a[0] is float and a[1] is float else Vector2.ZERO
	if hp <= 0.0: pos = Vector2.ZERO
	_begin()
	return true

func _num(d: Dictionary, k: String, def: float) -> float:
	return d[k] if d.get(k) is float else def

func _ints(src: Dictionary, known: Dictionary, top: int) -> Dictionary:
	var out := {}
	for k in src:
		if (known.is_empty() or known.has(k)) and src[k] is float and src[k] > 0.0: out[k] = mini(int(src[k]), top)
	return out

# ---------- Angka ----------
func max_hp() -> float: return 100.0 * pow(1.2, stage)
func max_qi() -> float: return 60.0 + 12.0 * stage
func atk() -> float: return 10.0 * pow(1.2, stage) * (1.0 + 0.1 * sword)
func xp_need() -> float: return 80.0 * pow(1.33, stage)
func realm() -> int: return 0 if stage < 9 else (stage - 9) / 3 + 1
func realm_name() -> String: return REALMS[realm()]
func stage_name() -> String:
	if stage < 9: return "%s Lapis %d" % [realm_name(), stage + 1]
	return realm_name() if stage >= MAX_STAGE else "%s %s" % [realm_name(), PHASES[stage % 3]]

## Laju meditasi per detik pada kepadatan Qi tertentu (World.qi_density).
func meditation_rate(density: float) -> float: return 1.5 * pow(1.18, stage) * density

## Pengali atk() untuk jurus: daya dasar x tingkat x bonus akar roh. 0 bila belum dipelajari.
func skill_mult(id: String) -> float:
	var lv: int = skills.get(id, 0)
	if lv == 0: return 0.0
	return D.SKILLS[id].power * (1.0 + 0.2 * (lv - 1)) * (1.5 if id == root_element else 1.0)

func spend_qi(n: float) -> bool:
	if qi < n: return false
	qi -= n
	return true

# ---------- Kultivasi ----------
## Xp boleh menumpuk sampai dua kali kebutuhan; sisanya terbawa saat menerobos.
func gain_xp(n: float) -> void:
	if n <= 0.0 or stage >= MAX_STAGE: return
	var was := xp
	xp = maxf(xp, minf(xp + n, xp_need() * 2.0))
	if was < xp_need() and xp >= xp_need(): Bus.toast.emit("Qi-mu penuh. Tekan B untuk menerobos")

func can_breakthrough() -> Dictionary:
	var r := {"ok": false, "major": MAJOR.has(stage + 1), "need_item": "", "why": ""}
	if r.major: r.need_item = MAJOR[stage + 1][0]
	if stage >= MAX_STAGE: r.why = "Kau sudah di puncak"
	elif tribulation: r.why = "Petir kesengsaraan sedang turun"
	elif hp <= 0.0: r.why = "Kau sedang tumbang"
	elif xp < xp_need(): r.why = "Qi belum penuh"
	elif r.major and item_count(r.need_item) < 1: r.why = "Butuh " + D.ITEMS[r.need_item].name
	else: r.ok = true
	return r

func try_breakthrough() -> bool:
	var c := can_breakthrough()
	if not c.ok: return _deny(c.why)
	if not c.major:
		_advance(false)
		return true
	take_item(c.need_item, 1)
	tribulation = true
	Bus.tribulation_started.emit(MAJOR[stage + 1][1])
	return true

func finish_tribulation(ok: bool) -> void:
	if not tribulation: return
	tribulation = false
	if ok:
		_advance(true)
	else:
		xp = minf(xp, xp_need()) * 0.7
		Bus.toast.emit("Terobosan gagal. Pil hancur, tetapi jalannya masih ada")
	Bus.tribulation_ended.emit(ok)

func _advance(major: bool) -> void:
	xp = maxf(0.0, xp - xp_need())
	stage += 1
	if stage >= MAX_STAGE: xp = 0.0
	hp = max_hp()
	qi = max_qi()
	Bus.stage_up.emit(stage, major)
	Bus.quest_changed.emit()

func _on_died() -> void:
	if tribulation: finish_tribulation(false)
	else: xp = maxf(0.0, xp - xp_need() * 0.1)

func _deny(why: String) -> bool:
	Bus.toast.emit(why)
	Sfx.play("denied")
	return false

# ---------- Barang & ekonomi ----------
## "stone" masuk ke batu roh, lainnya ke tas.
func add_item(id: String, n := 1) -> void:
	if n <= 0 or not D.ITEMS.has(id): return
	if id == "stone": stones += n
	else: inv[id] = inv.get(id, 0) + n
	Bus.item_gained.emit(id, n)
	_quest_touch("collect", id)

func item_count(id: String) -> int: return stones if id == "stone" else inv.get(id, 0)

func take_item(id: String, n := 1) -> bool:
	if n < 0 or item_count(id) < n: return false
	if id == "stone": stones -= n
	else:
		inv[id] = inv.get(id, 0) - n
		if inv[id] <= 0: inv.erase(id)
	_quest_touch("collect", id)
	return true

func use_pill(id: String) -> bool:
	if hp <= 0.0: return false
	match id:
		"p_heal":
			if hp >= max_hp(): return _deny("Darahmu masih penuh")
			if not take_item(id, 1): return _deny("Pil Pemulih habis")
			hp = minf(max_hp(), hp + max_hp() * 0.5)
		"p_qi":
			if qi >= max_qi(): return _deny("Qi-mu masih penuh")
			if not take_item(id, 1): return _deny("Pil Qi habis")
			qi = minf(max_qi(), qi + max_qi() * 0.6)
		_:
			return _deny("Pil ini ditelan saat menerobos (B)" if D.RECIPES.has(id) else "Tidak bisa ditelan")
	Sfx.play("heal")
	return true

func recipe_open(id: String) -> bool: return D.RECIPES.has(id) and quest >= D.RECIPES[id].quest

func craft(id: String) -> bool:
	if not D.RECIPES.has(id): return false
	if not recipe_open(id): return _deny("Nyai Sekar belum mau membagi resep ini")
	var need: Dictionary = D.RECIPES[id].need
	for k in need:
		if item_count(k) < need[k]: return _deny("Kurang %d %s" % [need[k] - item_count(k), D.ITEMS[k].name])
	for k in need: take_item(k, need[k])
	counts["craft_" + id] = counts.get("craft_" + id, 0) + 1
	Sfx.play("craft")
	add_item(id, 1)
	return true

func buy(id: String, n := 1) -> bool:
	if n < 1 or not D.ITEMS.has(id) or D.ITEMS[id].buy <= 0: return false
	if not take_item("stone", D.ITEMS[id].buy * n): return _deny("Batu roh tidak cukup")
	Sfx.play("coin")
	add_item(id, n)
	return true

func sell(id: String, n := 1) -> bool:
	if n < 1 or not D.ITEMS.has(id) or D.ITEMS[id].sell <= 0: return false
	if not take_item(id, n): return _deny("Barangnya tidak ada")
	add_item("stone", D.ITEMS[id].sell * n)
	return true

## Biaya tempa berikutnya {stone, ore}; kosong bila sudah puncak.
func sword_price() -> Dictionary:
	return {} if sword >= D.SWORD_MAX else {"stone": 40 * (sword + 1) * (sword + 1), "ore": 3 + 2 * sword}

func upgrade_sword() -> bool:
	var c := sword_price()
	if c.is_empty(): return _deny("Pedangmu sudah sempurna")
	if item_count("ore") < c.ore: return _deny("Butuh %d Bijih Besi Roh" % c.ore)
	if not take_item("stone", c.stone): return _deny("Butuh %d batu roh" % c.stone)
	take_item("ore", c.ore)
	sword += 1
	Sfx.play("forge")
	Bus.toast.emit("Pedang ditempa: tingkat %d" % sword)
	_quest_touch("sword")
	return true

## Syarat tingkat jurus berikutnya {stone, stage}; kosong bila sudah puncak.
func skill_price(id: String) -> Dictionary:
	var lv: int = skills.get(id, 0)
	if lv >= D.SKILL_MAX: return {}
	return {"stone": D.SKILLS[id].cost * (lv + 1) * (lv + 1), "stage": mini(MAX_STAGE - 1, D.SKILLS[id].stage + lv * 3 / 2)}

## Pelajari jurus baru, atau naikkan tingkatnya bila sudah dikuasai.
func learn(id: String) -> bool:
	if not D.SKILLS.has(id): return false
	var c := skill_price(id)
	if c.is_empty(): return _deny("Jurus ini sudah sempurna")
	if stage < c.stage: return _deny("Ranahmu belum cukup untuk jurus ini")
	if not take_item("stone", c.stone): return _deny("Butuh %d batu roh" % c.stone)
	skills[id] = skills.get(id, 0) + 1
	Sfx.play("learn")
	Bus.toast.emit("%s tingkat %d" % [D.SKILLS[id].name, skills[id]])
	_quest_touch("learn")
	return true

# ---------- Musuh ----------
func kill_xp(kind: String, level: int) -> float:
	return 6.0 * pow(1.22, level) * D.ENEMIES[kind].xp if D.ENEMIES.has(kind) else 0.0

func _on_kill(kind: String, level: int, _at: Vector2) -> void:
	counts[kind] = counts.get(kind, 0) + 1
	gain_xp(kill_xp(kind, level))
	_quest_touch("kill", kind)

# ---------- Quest & dialog ----------
func _q() -> Dictionary: return D.QUESTS[quest] if quest < D.QUESTS.size() else {}

func quest_progress() -> int:
	var q := _q()
	if q.is_empty(): return 0
	var n := 0
	match q.type:
		"talk": n = 1
		"stage": n = stage
		"collect": n = item_count(q.what)
		"sword": n = sword
		"learn": n = skills.size()
		"kill": # bos dihitung sejak awal, supaya tidak buntu bila sudah dikalahkan lebih dulu
			n = counts.get(q.what, 0) - (0 if D.ENEMIES[q.what].get("boss", false) else counts.get("base", 0))
	return clampi(n, 0, q.goal)

func quest_ready() -> bool: return quest < D.QUESTS.size() and quest_progress() >= D.QUESTS[quest].goal

func quest_info() -> Dictionary:
	var q := _q()
	if q.is_empty():
		return {"title": "Jalan Tanpa Ujung", "desc": "Kisah sekte telah selesai. Dunia tetap terbuka.", "progress": 1, "goal": 1, "target": null, "ready": false}
	var ready := quest_ready()
	var desc: String = q.desc
	if ready and q.type != "talk": desc = "Selesai. Temui %s." % D.NPCS[q.npc].name
	return {"title": q.title, "desc": desc, "progress": quest_progress(), "goal": q.goal, "target": _target(q, ready), "ready": ready}

## Tujuan penunjuk arah, atau null bila pemain harus menjelajah.
func _target(q: Dictionary, ready: bool) -> Variant:
	if ready or q.type in ["sword", "learn"]: return _npc_pos(q.npc)
	if q.type == "stage":
		if MAJOR.has(stage + 1) and item_count(MAJOR[stage + 1][0]) == 0: return _npc_pos("alkemis")
		return _nearest(World.crystals)
	if q.type != "kill": return null
	if q.what == "wolfking": return World.boss_wolf
	if q.what == "naga": return World.boss_naga
	var at: Array[Vector2] = []
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.get("kind") == q.what: at.append(e.position)
	return _nearest(at) if not at.is_empty() else _habitat(q.what)

var _hab := {}      # {kind, from, at}
## Wilayah terdekat tempat buruan quest muncul; null bila pemain sudah berdiri di sana.
func _habitat(kind: String) -> Variant:
	if not World.ready_data() or not D.HABITAT.has(kind): return null
	var p := get_tree().get_first_node_in_group("player") as Node2D
	var from: Vector2 = p.position if p else World.spawn
	if _hab.is_empty() or _hab.kind != kind or from.distance_to(_hab.from) > 160.0:
		var best := INF
		var at := Vector2.INF
		var home: Dictionary = D.HABITAT[kind]
		for y in range(6, World.N - 6, 3):
			for x in range(6, World.N - 6, 3):
				var i := y * World.N + x
				if World.cliff[i] or World.solid[i] or (World.base_water[i] < 0.25 or World.base_water[i] > 1.0 if kind == "snake" else not World.ground0[i] in home.ground or World.base_water[i] > 0.0): continue
				var c := World.center(Vector2i(x, y))
				if kind == "snake" and c.distance_to(World.boss_naga) < 45 * 16.0: continue      # jangan kirim pemula ke sarang naga
				if c.distance_to(World.spawn) > home.far * 16.0 and c.distance_squared_to(from) < best:
					best = c.distance_squared_to(from)
					at = c
		_hab = {"kind": kind, "from": from, "at": at}
	return null if _hab.at == Vector2.INF or from.distance_to(_hab.at) < 130.0 else _hab.at

func _npc_pos(id: String) -> Variant:
	for n in World.npcs:
		if n.id == id: return n.pos
	return null

func _nearest(points: Array[Vector2]) -> Variant:
	var p := get_tree().get_first_node_in_group("player") as Node2D
	var from: Vector2 = p.position if p else World.spawn
	var best: Variant = null
	for c in points:
		if best == null or from.distance_squared_to(c) < from.distance_squared_to(best): best = c
	return best

func _quest_touch(type: String, what := "") -> void:
	var q := _q()
	if q.is_empty() or q.type != type or what != "" and q.what != what: return
	Bus.quest_changed.emit()

## Dipanggil otomatis oleh Bus.talk. Menyelesaikan quest bila siap, lalu menetapkan isi dialog().
func on_talk(npc_id: String) -> void:
	var key := [npc_id, Engine.get_process_frames()]
	if key == _talk_key: return
	_talk_key = key
	var q := _q()
	if q.is_empty() or q.npc != npc_id or not quest_ready():
		_said[npc_id] = _smalltalk(npc_id)
		return
	if q.type == "collect": take_item(q.what, q.goal)
	quest += 1
	var next := _q()
	counts["base"] = counts.get(next.get("what", ""), 0)
	var lines: Array[String] = []
	lines.assign(q.done)
	_said[npc_id] = lines
	Sfx.play("quest_done")      # sebelum hadiah, supaya bunyi pungutnya tertutup
	for id in q.reward:
		if id == "xp": gain_xp(q.reward.xp)
		else: add_item(id, q.reward[id])
	if not next.is_empty(): get_tree().create_timer(0.9).timeout.connect(func() -> void: Sfx.play("quest_new"))
	Bus.toast.emit("Selesai: " + q.title)
	Bus.quest_changed.emit()
	save_game()

## Ucapan NPC dari percakapan terakhir; bila belum pernah disapa, ucapan sesuai kemajuan quest. Tanpa efek samping.
func dialog(npc_id: String) -> Array[String]:
	return _said[npc_id] if _said.has(npc_id) else _smalltalk(npc_id)

func _smalltalk(npc_id: String) -> Array[String]:
	var out: Array[String] = []
	var q := _q()
	out.assign((D.EPILOGUE if q.is_empty() else q.say).get(npc_id, ["..."]))
	return out
