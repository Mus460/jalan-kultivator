extends Node
## Sfx.play("nama", posisi_dunia, dB, nada): efek dengan peredaman jarak, kiri-kanan, variasi, prioritas, dan batas suara.
## Suasana, dengung tubuh (terbang, meditasi, jantung), dan musik mengikuti World serta pemain dengan sendirinya.
## Bus: Master > Music, Sfx > (Hits > Pan0..4, Ambience > Fire, River, Cue > Cue0..4). Cue = isyarat bahaya; menekan tiga bus lain.
## Berkas: QOA dari audio_v2/ dan lagu OGG dari tools/pasang_lagu.py, dipasang tools/kompres_audio.gd. "nama.res" + "nama_2.res" dst = variasi. Peta bunyi: audio_v2/SFX.md.
const DIR := "res://audio/"
const VOICES := 32
const NEAR := 48.0       # px, belum teredam
const FAR := 420.0       # px, tak terdengar
const FAR_BY := {"thunder": 1600.0, "thunder_far": 6000.0, "roar": 800.0, "howl": 800.0, "quake": 600.0, "golem_slam": 600.0,
	"gunung_jatuh": 1200.0, "pedang_agung": 800.0, "dharma_telapak": 800.0, "agung_aura": 800.0, "agung_dharma": 800.0, "agung_domain": 800.0, "terompet": 900.0, "sorak": 800.0, "gong_perang": 900.0}   # king_* dan naga_* 800
const JITTER := {"bolt_charge": 0.02, "swing_1": 0.03, "swing_2": 0.03, "swing_3": 0.03, "parry": 0.03, "ice_cast": 0.03, "dash": 0.04, "hit_heavy": 0.04, "quake": 0.04, "bolt_water": 0.04,
	"trib_bolt": 0.04, "hurt": 0.04, "hit": 0.06, "hit_stone": 0.06, "hit_water": 0.06, "hit_wood": 0.06, "ice": 0.06, "water_shot": 0.06, "splash": 0.06, "splash_big": 0.06, "step": 0.06,
	"thunder": 0.06, "thunder_far": 0.06, "pickup": 0.02, "coin": 0.02, "click": 0.02, "ui_hover": 0.02, "page": 0.02, "denied": 0.02, "talk": 0.02, "bird": 0.04, "tawar": 0.02}   # musuh 0.05, ancang-ancang & bos 0.02
const FIXED := ["hati", "perahu_naik", "death", "respawn", "gong", "breakthrough", "levelup", "learn", "quest_done", "quest_new", "heal", "craft", "forge", "save", "ui_close", "fly_start", "fly_end", "meditate_start", "meditate_end", "trib_start", "trib_charge", "trib_fail",
	"aura_1", "aura_2", "aura_3", "aura_4", "aura_5", "aura_6", "aura_7", "aura_8", "aura_9", "terobosan_abadi", "terobosan_suci", "terobosan_dao", "terobosan_dewa", "agung_aura", "agung_pedang", "agung_dharma", "agung_domain", "domain_tutup", "musim_dingin",
	"matahari_jatuh", "titah_petir", "sayat_hampa", "gunung_jatuh", "pedang_agung", "dharma_telapak", "bangun_selesai", "koin_banyak", "gong_perang", "perang_kalah", "papan_leluhur", "lonceng_subuh", "murid_baru", "kelahiran", "pakai_topeng", "buka_topeng", "mukjizat", "doa", "panel_sekte"]   # nada tetap, satu suara
const GAP := {"thunder": 0.6, "thunder_far": 0.6, "hurt": 0.12, "pickup": 0.06, "roar": 0.4, "howl": 6.0, "breakthrough": 1.0, "levelup": 0.5, "page": 0.15, "ice": 0.35, "trib_bolt": 0.2,
	"pedang_jatuh": 0.04, "terobosan_abadi": 1.0, "terobosan_suci": 1.0, "terobosan_dao": 1.0, "terobosan_dewa": 1.0, "sorak": 4.0, "perang_kalah": 4.0, "gong_perang": 6.0, "terompet": 2.0, "pasukan": 0.4, "palu": 1.2, "tawar": 0.2, "papan_leluhur": 8.0, "ketuk_gerbang": 4.0, "doa": 8.0}   # *_hurt 0.25, selain ini 0.05 detik
const MAX_SAME := {"hit": 3, "hit_stone": 3, "hit_water": 3, "fire_hit": 3, "orb": 3, "orb_hit": 3, "water_shot": 3, "splash": 3, "hurt": 1, "swim": 1, "harvest": 1, "mine": 1, "ice_cast": 1,
	"bolt_water": 1, "quake": 1, "wall_crumble": 1, "thunder": 1, "thunder_far": 1, "click": 1, "ui_hover": 1, "page": 1, "denied": 1, "talk": 1, "bird": 1,
	"pedang_jatuh": 4, "palu": 1, "tawar": 1, "sorak": 1, "terompet": 1, "burung_api": 1, "naga_es": 1}   # selain ini 2; bos & FIXED 1
const BOSS_CUE := ["king_howl", "king_growl", "king_snarl", "king_crouch", "naga_rush_up", "naga_inhale", "naga_flood_up", "naga_storm", "trib_charge", "trib_start", "bolt_charge"]   # tidak pernah direbut
const FOE_CUE := ["wolf_growl", "icewolf_growl", "boar_charge", "boar_snort", "fox_charge", "snake_hiss", "snake_gurgle", "golem_raise", "spirit_charge", "spirit_flare", "rogue_draw", "rogue_ready", "rogue_focus", "rogue_pill"]
const LOUD_CUE := ["thunder", "thunder_far", "trib_bolt", "king_slam", "naga_flood", "gunung_jatuh", "dharma_telapak", "pedang_agung", "agung_aura", "gong_perang"]   # bukan isyarat, tetapi ikut lewat bus Cue
const PRIO := {"step": 0, "swim": 0, "bird": 0, "wolf": 1, "icewolf": 1, "boar": 1, "fox": 1, "snake": 1, "golem": 1, "spirit": 1, "rogue": 1, "swing": 2, "slash": 2, "dash": 2,
	"fire": 3, "ice": 3, "wind": 3, "quake": 3, "orb": 3, "water": 3, "bolt": 3, "splash": 1, "pedang": 3, "pasukan": 2, "palu": 2, "ketuk": 2}   # menurut kata pertama; kena 4, terluka & isyarat kecil 5, isyarat bos 6
const MASK := {   # bunyi kedua dari kejadian yang sama tidak diputar selama sekian detik sesudah yang utama
	"pickup": {"craft": 0.3, "quest_done": 0.3, "coin": 0.3}, "coin": {"quest_done": 0.3, "koin_banyak": 0.6}, "hit": {"hit_heavy": 0.05}, "fire_hit": {"spirit_die": 0.1}, "wind_hit": {"king_die": 0.2},
	"splash_big": {"naga_flood": 0.6, "naga_rush": 0.2, "naga_die": 2.6}, "splash": {"naga_flood": 0.6, "naga_die": 2.6, "splash_big": 0.05}}
const BUS_ALIAS := {"Musik": "Music", "Efek": "Sfx"}   # layar pengaturan memakai Music/Sfx
const AMB := {"rain": "Ambience", "wind": "Ambience", "snow": "Ambience", "night": "Ambience", "fire": "Fire", "lava": "Fire", "river": "River", "sea": "River", "fly": "Sfx", "meditate": "Sfx", "lowhp": "Sfx",
	"kota": "Ambience", "pasar": "Ambience", "sekte": "Ambience", "perang": "Ambience", "surga": "Ambience"}
const BODY := ["fly", "meditate", "lowhp"]   # dengung tubuh: 0 dB, mulai dari awal berkas, diam saat dijeda
const AMB_DB := -5.0
var adegan := ""                 # lagu yang diminta adegan cerita; "" = ikuti suasana
var MUSIC_DB := {"title": -6.0, "day": -8.0, "night": -9.0, "meditate": -9.0, "battle": -7.0, "boss": -6.0, "arga": -6.0}   # lagu lain di berkas music_*.res: -8
const STING_DB := {"victory": -10.0, "breakthrough_major": -10.0, "defeat": -80.0, "ending": -80.0}   # turunnya lagu latar selama stinger
const SCAN := 12         # radius pindai api & air, tile
const COAST := 64        # air tenang sedekat ini ke tepi peta = laut
const ELEM := {"api": "fire_hit", "es": "ice", "petir": "orb_hit", "angin": "wind_hit"}   # tanah, air, phys: pemanggilnya sudah berbunyi sendiri
# Babak dua. Lagu jelajah benua: [siang, malam] menurut provinsi; pulau lama memakai INFO.musik petanya, lalu day/night.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const LAGU := {"awan": ["day", "night"], "sungai": ["lentera", "night"], "pusat": ["day", "night"], "bintang": ["night", "langit"], "gunung": ["kabut", "night"],
	"salju": ["puncak", "puncak"], "pasir": ["pasir", "night"], "api": ["pasir", "kabut"], "rimba": ["kabut", "kabut"]}
const LAGU_KOTA := ["lentera", "lentera"]
const LAGU_IBUKOTA := ["title", "lentera"]
const LAGU_PERANG := "boss"
const LAGU_BOS := {"wuming": "arga", "yuncang": "arga"}   # bos lain: lagu bernama sama dengan jenisnya, atau "boss"
const KOTA := ["ibukota", "kota", "pelabuhan"]
const LUAR_KOTA := 160.0   # px; lagu kota baru berhenti sejauh ini dari temboknya supaya tidak bolak-balik di gerbang
const DENGAR := 240.0      # px dari tepi permukiman, keramaiannya masih terdengar
const HENING := 3.4        # detik dunia terdiam saat papan nama dipasang
const URUT := ["gong_perang", "sorak", "perang_kalah", "kelahiran", "mukjizat", "buka_topeng", "bangun_selesai", "murid_baru", "terompet", "palu", "ketuk_gerbang", "doa"]   # yang lebih dulu lebih penting
const ANTRE_MAKS := 3

signal played(n: String, v: AudioStreamPlayer)   # untuk alat uji keselarasan

var music := ""                  # title | day | night | meditate | battle | boss | "" (jeda hening)
var amb := {}                    # nama -> kenyaringan sekarang 0..1
var _streams := {}               # nama -> Array[AudioStreamWAV]
var _voices: Array[AudioStreamPlayer] = []
var _meta: Array[Dictionary] = []   # sejajar _voices: {n, t (detik mulai), db, prio, world, tw}
var _last := {}                  # nama -> variasi terakhir
var _at := {}                    # nama -> detik terakhir diputar
var _serial := 0
var _amb_p := {}
var _mus_p := {}
var _mus_v := {}                 # nama -> 0..1
var _mus_at := {}                # posisi lagu jelajah saat terputus
var _want := {}
var _pan := {"fire": 0.0, "river": 0.0}
var _pan_fx := {}
var _sting: AudioStreamPlayer
var _sting_db := 0.0
var _sting_id := 0
var _sting_tw: Tween
var _duck := 0.0                 # dB yang sedang dikurangkan dari lagu
var _hush := 0.0                 # sisa detik suasana ditahan
var _snow := false
var _scan_t := 0.0
var _mood_t := 0.0
var _fight := 0.0                # sisa detik musik tarung
var _boss := 0.0
var _lagu_bos := "boss"
var _heard := 0.0                # lama lagu jelajah berjalan
var _rest := 0.0                 # sisa detik jeda antar lagu jelajah
var _bird := 5.0
var _rumble := 15.0
var _paused := false
var _peta := ""                  # peta yang sisi lautnya sudah dihitung
var _laut := [true, true, true, true]   # barat, utara, timur, selatan: tepi peta ini berbatasan dengan laut
var _kota := ""                  # "" | kota | ibukota: pemain di dalam temboknya
var _jelajah := {}               # lagu yang pernah jadi lagu jelajah; posisinya diingat
var _hening := 0.0               # sisa detik musik dan suasana dibungkam
var _antre: Array[String] = []   # kabar sekte yang menunggu giliran berbunyi
var _antre_t := 0.0
var _lama := {}                  # keadaan sekte yang terakhir dilihat; kosong = catat saja, jangan berbunyi
var _lihat := false
var _perang := ""                # peta tempat pertempuran nyata berlangsung
var _tod := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_buses()
	var files := {}
	for f in ResourceLoader.list_directory(DIR):
		if f.get_extension() == "res": files[f.get_basename()] = true
	for n: String in files:
		if n.ends_with("_loop") or n.begins_with("music_") or n.begins_with("stinger_"): continue
		var base := n.substr(0, n.rfind("_")) if n.get_slice("_", n.count("_")).is_valid_int() else n
		if base == n or not files.has(base): _streams[n] = [load(DIR + n + ".res")]
	for n: String in _streams:
		var k := 2
		while files.has("%s_%d" % [n, k]):
			_streams[n].append(load("%s%s_%d.res" % [DIR, n, k]))
			k += 1
	for i in VOICES:
		_voices.append(_player("Pan2"))
		_meta.append({"n": "", "t": -9.0, "db": -80.0, "prio": 0, "world": false, "tw": null})
	for n: String in AMB:
		_amb_p[n] = _player(AMB[n], load(DIR + n + "_loop.res"))
		amb[n] = 0.0
		_want[n] = 0.0
	for f: String in files:      # lagu peta dan adegan: cukup taruh music_<nama>.res
		if f.begins_with("music_") and not MUSIC_DB.has(f.substr(6)): MUSIC_DB[f.substr(6)] = -8.0
	for n: String in MUSIC_DB:
		_mus_p[n] = _player("Music", load(DIR + "music_" + n + ".res"))
		_mus_v[n] = 0.0
	_sting = _player("Music")
	Bus.explosion.connect(_on_explosion)
	Bus.lightning.connect(_on_lightning)
	Bus.splash.connect(func(p: Vector2, s: float) -> void:
		if s >= 0.2: play("splash_big" if s >= 1.0 else "splash", p, clampf(linear_to_db(s) - 2.0, -16.0, 2.0)))   # di bawah itu hanya tetes hujan
	Bus.item_gained.connect(func(id: String, _n: int) -> void: play("coin" if id == "stone" else "pickup"))
	Bus.player_died.connect(func() -> void:
		play("death")
		stinger("defeat", 0.7))
	Bus.player_respawned.connect(func() -> void:
		play("respawn")
		stop_stinger(0.8))
	Bus.stage_up.connect(_on_stage_up)
	Bus.enemy_killed.connect(func(kind: String, _lv: int, _p: Vector2) -> void:
		if GS.D.ENEMIES.get(kind, {}).get("boss", false):
			_boss = 0.0
			stinger("victory", 2.8 if kind == "naga" else 1.8))
	Bus.tribulation_started.connect(func(_n: int) -> void:
		play("gong")
		play("trib_start"))
	Bus.tribulation_ended.connect(func(good: bool) -> void:
		if not good: play("trib_fail"))
	Bus.talk.connect(func(_id: String) -> void: play("talk"))
	Bus.game_started.connect(_dunia_baru)
	Bus.sekte_berubah.connect(func() -> void: _lihat = true)
	Bus.murid_gugur.connect(func(_no: int) -> void: _antrekan("papan_leluhur"))
	Bus.kabar.connect(func(t: String, _j: String) -> void: if t in preload("res://logic/sekte/dewa.gd").DOA: _antrekan("doa"))
	Bus.topeng_berubah.connect(_on_topeng)
	Bus.pertempuran.connect(func(i: Dictionary) -> void:
		if i.is_empty(): return
		_perang = i.wilayah
		play("gong_perang")
		_antrekan("terompet"))
	Bus.pertempuran_usai.connect(func(i: Dictionary) -> void:
		_perang = ""
		_antrekan("sorak" if i.get("menang") == true else "perang_kalah")
		if i.get("menang") == true and i.get("pemain_ikut", true): stinger("victory", 1.6))

## Pemutaran yang masih berjalan saat keluar tercatat bocor; hentikan lalu beri mikser waktu melepasnya.
func _exit_tree() -> void:
	for p: AudioStreamPlayer in _voices + _amb_p.values() + _mus_p.values() + [_sting]:
		p.stop()
		p.stream = null
	OS.delay_msec(200)

# ---------- API ----------
## Mengembalikan pemutarnya, atau null bila tidak berbunyi. Pemutar dipakai bergiliran: simpan get_meta("id") untuk fade() dan follow().
func play(n: String, pos := Vector2.INF, vol := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	if not _streams.has(n):
		push_warning("suara tidak dikenal: " + n)
		return null
	var big := n.begins_with("king_") or n.begins_with("naga_")
	var db := vol
	var bus := 2
	if pos != Vector2.INF:
		var ear := _ear()
		if ear != Vector2.INF:
			var far: float = FAR_BY.get(n, 800.0 if big else FAR)
			var a := 1.0 - clampf((pos.distance_to(ear) - NEAR) / (far - NEAR), 0.0, 1.0)
			if a <= 0.02: return null
			db += linear_to_db(a * a)
			bus = clampi(2 + roundi((pos.x - ear.x) / 90.0), 0, 4)
	if db < -50.0: return null
	var now := Time.get_ticks_msec() * 0.001
	for m: String in MASK.get(n, {}):
		if now - float(_at.get(m, -99.0)) < float(MASK[n][m]): return null
	var key := _surface(pos) if n == "step" else n
	var gap: float = GAP.get(n, 0.25 if n.ends_with("_hurt") else 0.05)
	var pick := -1
	var same := 0
	var oldest := -1
	for i in VOICES:
		var m := _meta[i]
		if not _voices[i].playing and not _voices[i].stream_paused:
			pick = i
			continue
		if m.n != key or m.tw != null: continue
		if now - m.t < minf(gap, 1.0):   # kejadian yang sama dilaporkan dua modul: satu suara, ambil yang lebih keras
			if db > m.db:
				m.db = db
				_voices[i].volume_db = db
			return null
		same += 1
		if oldest < 0 or m.t < _meta[oldest].t: oldest = i
	if now - float(_at.get(key, -99.0)) < gap: return null
	var prio := _prio(n)
	if same >= int(MAX_SAME.get(n, 1 if big or n in FIXED else 2)):
		if pick < 0: pick = oldest
		else: fade(_voices[oldest], _voices[oldest].get_meta("id"), 0.06)
	elif pick < 0:   # penuh: rebut prioritas terendah, lalu yang paling pelan & lama
		var low := INF
		for i in VOICES:
			var m := _meta[i]
			if m.prio >= 6 or m.prio > prio: continue
			var worth: float = m.prio * 100.0 + m.db - (now - m.t) * 12.0
			if worth < low:
				low = worth
				pick = i
		if pick < 0: return null
	var v := _voices[pick]
	if _meta[pick].tw: _meta[pick].tw.kill()
	var set_: Array = _streams[key]
	var k := randi() % set_.size()
	if set_.size() > 1 and k == int(_last.get(key, -1)): k = (k + 1 + randi() % (set_.size() - 1)) % set_.size()
	_last[key] = k
	var j: float = 0.0 if n in FIXED else JITTER.get(n, 0.02 if big or n in FOE_CUE else 0.05)
	v.stream_paused = false
	v.stream = set_[k]
	v.volume_db = db
	v.pitch_scale = pitch * (1.0 + randf_range(-j, j))
	v.bus = ("Cue%d" if n in BOSS_CUE or n in LOUD_CUE else "Pan%d") % bus
	_serial += 1
	v.set_meta("id", _serial)
	v.play()
	_meta[pick] = {"n": key, "t": now, "db": db, "prio": prio, "world": pos != Vector2.INF, "tw": null}
	_at[key] = now
	if n == "trib_start" or n == "king_howl": _hush = 2.3 if n == "trib_start" else 1.3
	played.emit(key, v)
	return v

## Pudarkan suara yang batal. id = get_meta("id") saat dimulai, supaya pemutar yang sudah dipakai bunyi lain tidak ikut mati.
func fade(v: AudioStreamPlayer, id: int, sec := 0.06) -> void:
	if v == null or not v.playing or v.get_meta("id") != id: return
	var tw := create_tween().set_ignore_time_scale()
	tw.tween_property(v, "volume_db", -60.0, sec)
	tw.tween_callback(v.stop)
	_meta[_voices.find(v)].tw = tw

## Waktu henti menahan ancang-ancang tetapi tidak menahan bunyi: ubah laju sedikit sampai bunyi kembali ke detik `t` gerakannya.
func follow(v: AudioStreamPlayer, id: int, t: float, pitch := 1.0) -> void:
	if v == null or not v.playing or v.get_meta("id") != id: return
	var ahead := v.get_playback_position() / pitch - t
	v.pitch_scale = pitch * (1.0 if absf(ahead) < 0.02 else 1.0 - clampf(ahead * 8.0, -0.25, 0.25))

## Potongan musik sekali putar; lagu latar turun menurut STING_DB selama ia berbunyi.
func stinger(n: String, delay := 0.0) -> void:
	_sting_id += 1
	var id := _sting_id
	if delay > 0.0: await get_tree().create_timer(delay, true, false, true).timeout
	if id != _sting_id: return
	if _sting_tw: _sting_tw.kill()
	_sting.stream = load(DIR + "stinger_" + n + ".res")
	_sting.volume_db = MUSIC_DB.boss
	_sting_db = STING_DB[n]
	_sting.play()

func stop_stinger(sec := 1.0) -> void:
	_sting_id += 1
	if not _sting.playing or _sting_tw and _sting_tw.is_running(): return
	_sting_tw = create_tween().set_ignore_time_scale()
	_sting_tw.tween_property(_sting, "volume_db", -60.0, sec)
	_sting_tw.tween_callback(_sting.stop)

## bus = Master | Musik | Efek (juga Music | Sfx), v = 0..1
func set_volume(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(BUS_ALIAS.get(bus, bus))
	if i < 0:
		push_warning("bus tidak dikenal: " + bus)
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(i, v <= 0.0)

func get_volume(bus: String) -> float:
	var i := AudioServer.get_bus_index(BUS_ALIAS.get(bus, bus))
	return 0.0 if i < 0 or AudioServer.is_bus_mute(i) else db_to_linear(AudioServer.get_bus_volume_db(i))

# ---------- persiapan ----------
func _make_buses() -> void:   # induk selalu di kiri anaknya, dan Cue di kanan semua bus yang ditekannya
	for b: Array in [["Music", "Master"], ["Sfx", "Master"], ["Hits", "Sfx"], ["Ambience", "Sfx"], ["Fire", "Ambience"], ["River", "Ambience"], ["Cue", "Sfx"],
			["Pan0", "Hits"], ["Pan1", "Hits"], ["Pan2", "Hits"], ["Pan3", "Hits"], ["Pan4", "Hits"], ["Cue0", "Cue"], ["Cue1", "Cue"], ["Cue2", "Cue"], ["Cue3", "Cue"], ["Cue4", "Cue"]]:
		if AudioServer.get_bus_index(b[0]) >= 0: continue
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b[0])
		AudioServer.set_bus_send(i, b[1])
	for i in 5:
		if i == 2: continue
		_panner("Pan%d" % i).pan = (i - 2) * 0.35
		_panner("Cue%d" % i).pan = (i - 2) * 0.35
	_pan_fx = {"fire": _panner("Fire"), "river": _panner("River")}
	# Rasio dipilih dari pengukuran di test_suara.gd: musik turun 4-6 dB, suasana 4-7, kena 2-4; guntur kira-kira dua kalinya.
	_ducker("Music", "Hits", -20.0, 1.5, 3.0, 350.0)
	_ducker("Music", "Cue", -20.0, 1.5, 3.0, 350.0)
	_ducker("Ambience", "Cue", -22.0, 1.5, 10.0, 500.0)
	_ducker("Hits", "Cue", -18.0, 1.4, 5.0, 200.0)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.5
	AudioServer.add_bus_effect(0, lim)

func _ducker(bus: String, by: String, threshold: float, ratio: float, attack_ms: float, release_ms: float) -> void:
	var c := AudioEffectCompressor.new()
	c.sidechain = by
	c.threshold = threshold
	c.ratio = ratio
	c.attack_us = attack_ms * 1000.0
	c.release_ms = release_ms
	AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), c)

func _panner(bus: String) -> AudioEffectPanner:
	var p := AudioEffectPanner.new()
	AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), p)
	return p

func _player(bus: String, s: AudioStream = null) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.stream = s
	p.volume_db = -80.0
	add_child(p)
	return p

func _prio(n: String) -> int:
	if n in BOSS_CUE: return 6
	if n in FOE_CUE or n == "hurt" or n == "death": return 5
	if n.ends_with("_hit"): return 4
	return PRIO.get(n.get_slice("_", 0), 4)

func _hero() -> Node2D: return get_tree().get_first_node_in_group("player") as Node2D
func _ear() -> Vector2:
	var h := _hero()
	return h.global_position if h else Vector2.INF

func _surface(pos: Vector2) -> String:
	if pos == Vector2.INF or not World.ready_data(): return "step"
	if World.on_ice(pos): return "step_ice"
	if World.depth_at(pos) > World.SHALLOW: return "step_water"
	var h := _hero()
	match World.ground[World.idx(pos)]:
		World.G.SNOW: return "step_snow"
		World.G.STONE, World.G.PATH: return "step_stone"
		World.G.BRIDGE: return {"langit": "step_stone", "surga": "step_stone", "puncak": "step_ice"}.get(World.peta, "step_wood")
		World.G.SAND: return "step_sand"
		World.G.ASH when not (h and h.has_method("is_mud") and h.is_mud(pos)): return "step_sand"
	return "step_mud" if h and h.has_method("is_mud") and h.is_mud(pos) else "step"

func _on_explosion(p: Vector2, r: float, el: String) -> void:
	if ELEM.has(el): play(ELEM[el], p, -4.0 if el == "es" else clampf(remap(r, 8.0, 34.0, -8.0, 0.0), -8.0, 0.0) if el == "api" else 0.0)

func _on_lightning(p: Vector2, power: float) -> void:
	if GS.get("tribulation") == true and power >= 1.0:   # sambaran kesengsaraan membawa gemuruhnya sendiri
		play("trib_bolt", p)
		return
	play("bolt", p, clampf(remap(power, 0.0, 0.6, -8.0, 0.0), -8.0, 0.0))
	var ear := _ear()
	if power <= 0.6 or ear == Vector2.INF: return   # 0.6 = jurus, tanpa guntur
	await get_tree().create_timer(p.distance_to(ear) / 700.0).timeout   # guntur menyusul kilat
	play("thunder" if p.distance_to(ear) < 700.0 else "thunder_far", p, lerpf(-8.0, 0.0, power))

# ---------- sekte ----------
func _on_stage_up(s: int, major: bool) -> void:
	if not major:
		play("levelup")
		return
	var r: int = GS.D.Ranah.ranah(s)
	play("breakthrough" if r < 7 else "terobosan_abadi" if r < 13 else "terobosan_suci" if r < 18 else "terobosan_dao" if r < 22 else "terobosan_dewa")
	stinger("breakthrough_major", 1.2)   # efek sudah turun 10 dB saat nada pertama stinger masuk
	var u: int = GS.D.Ranah.undak_aura(s)
	if u == GS.D.Ranah.undak_aura(s - 1): return
	await get_tree().create_timer(3.2).timeout   # aura baru mengembang di ekor terobosan
	if _hero(): play("aura_%d" % u)

## Dunia dimuat ulang (pindah peta, muat simpanan): keadaan sekte dicatat lagi tanpa bunyi.
func _dunia_baru() -> void:
	_lama = {}
	_lihat = true
	_antre.clear()
	_perang = World.peta if Sekte.perang.jalan().any(func(p: Dictionary) -> bool: return p.tempur > 0 and p.wilayah == World.peta) else ""      # dilanjutkan medan_perang.gd tanpa sinyal baru
	for i in VOICES: if _meta[i].world and _voices[i].stream_paused: _voices[i].stop()      # tertahan panel saat dunianya dibuang: jangan lanjut di dunia baru
	_kota = ""
	_tod = World.tod

func _on_topeng() -> void:
	if _lama.is_empty(): return
	if Sekte.samar.topeng().is_empty() and Sekte.samar.nama_baik() > int(_lama.nama): _antrekan("buka_topeng")   # dibuka di depan yang meremehkan: nama baik naik lebih dulu
	else: play("pakai_topeng")

## Kabar sekte berbunyi bergiliran menurut URUT; semedi sebulan tidak menumpahkan semuanya sekaligus.
func _antrekan(n: String) -> void:
	if n in _antre: return
	_antre.append(n)
	_antre.sort_custom(func(a: String, b: String) -> bool: return URUT.find(a) < URUT.find(b) if a in URUT and b in URUT else a in URUT and not b in URUT)   # papan_leluhur selalu terakhir
	if _antre.size() > ANTRE_MAKS: _antre.remove_at(ANTRE_MAKS - 1 if _antre[-1] == "papan_leluhur" else ANTRE_MAKS)

func _giliran(dt: float) -> void:
	_antre_t -= dt
	if _antre.is_empty() or _antre_t > 0.0 or _hening > 0.0: return
	var n: String = _antre.pop_front()
	if n == "papan_leluhur":
		_hening = HENING
		await get_tree().create_timer(1.1, true, false, true).timeout
		play(n)
		return
	var v := play(n)
	_antre_t = clampf(v.stream.get_length() * 0.6, 0.6, 2.4) if v else 0.0

func _catat() -> Dictionary:
	var lv := 0
	for b: Dictionary in Sekte.bangunan.s.b: lv += b.lv
	return {"berdiri": int(Sekte.berdiri), "murid": Sekte.murid.jumlah(), "calon": Sekte.murid.calon().size(), "lv": lv, "kerja": Sekte.bangunan.s.antre.size(),
		"anak": Sekte.keluarga.anak().filter(func(a: Dictionary) -> bool: return a.tahap_umur != "benih").size(), "mukjizat": Sekte.dewa.s.jumlah,
		"ancaman": Sekte.perang.s.p.filter(func(p: Dictionary) -> bool: return not p.menyerang).size(), "serang": Sekte.perang.s.p.filter(func(p: Dictionary) -> bool: return p.menyerang).size(),
		"menang": Sekte.perang.s.menang, "kalah": Sekte.perang.s.kalah, "nama": Sekte.samar.nama_baik(), "uang": GS.stones + Sekte.kas.isi()}

## Bus.sekte_berubah tidak bilang apa yang berubah, jadi dibandingkan dengan keadaan sebelumnya. Sekali per bingkai.
func _periksa_sekte() -> void:
	_lihat = false
	if not GS.playing: return
	var k := _catat()
	var l := _lama
	_lama = k
	if l.is_empty(): return
	var di_rumah: bool = World.peta == Wil.RUMAH
	if k.berdiri > l.berdiri: play("gong")
	for q: Array in [["ancaman", "gong_perang"], ["menang", "sorak"], ["kalah", "perang_kalah"], ["anak", "kelahiran"], ["mukjizat", "mukjizat"], ["lv", "bangun_selesai"], ["murid", "murid_baru"], ["serang", "terompet"], ["kerja", "palu"]]:
		if k[q[0]] > l[q[0]]: _antrekan(q[1])
	if k.calon > l.calon and di_rumah: _antrekan("ketuk_gerbang")
	if get_tree().paused and k.uang != l.uang and k.kerja <= l.kerja: play("koin_banyak" if absi(k.uang - l.uang) >= 1000 else "tawar")   # belanja di panel; hasil harian datang saat dunia berjalan

## Lonceng subuh: menara sendiri terdengar penuh, lonceng gerbang rumah dan permukiman lain lebih jauh.
func _subuh(h: Node2D) -> void:
	var lewat := _tod < 0.25 and World.tod >= 0.25 and World.tod - _tod < 0.05
	_tod = World.tod
	if not lewat or not h or _perang == World.peta: return
	if World.peta == Wil.RUMAH and Sekte.berdiri: play("lonceng_subuh", Vector2.INF, 0.0 if Sekte.bangunan.lv("menara_lonceng") > 0 else -7.0)
	elif World.aman(h.global_position): play("lonceng_subuh", Vector2.INF, -9.0)

# ---------- suasana & musik ----------
func _process(dt: float) -> void:
	var h := _hero()
	if get_tree().paused != _paused: _pause_world(h)
	_scan_t -= dt
	if _scan_t <= 0.0:
		_scan_t = 0.25
		_scan(h)
	if _lihat: _periksa_sekte()
	_giliran(dt)
	_subuh(h)
	_hush = maxf(0.0, _hush - dt)
	_hening = maxf(0.0, _hening - dt)
	var calm := 0.05 if _hening > 0.0 else 0.35 if _paused else (0.63 if _hush > 0.0 else 1.0)   # 0.63 = -4 dB
	for n: String in _want:
		var body := n in BODY
		amb[n] = lerpf(amb[n], _want[n] * ((0.0 if _paused else 1.0) if body else calm), 1.0 - exp(-dt * (6.0 if body or _hening > 0.0 else 1.8)))
		_apply(n)
	for n: String in _pan_fx: _pan_fx[n].pan = lerpf(_pan_fx[n].pan, _pan[n], 1.0 - exp(-dt * 3.0))
	_chirp(dt, h)
	_mood_t -= dt
	if _mood_t <= 0.0:
		_mood_t = 0.3
		_mood(h)
	_fade_music(dt)

## Bunyi milik dunia ikut berhenti saat panel terbuka, lalu lanjut bersama gerakannya. Dunia yang sudah dibuang dibungkam.
func _pause_world(h: Node2D) -> void:
	_paused = get_tree().paused
	for i in VOICES:
		var v := _voices[i]
		if not _meta[i].world or not (v.playing or v.stream_paused): continue
		v.stream_paused = _paused
		if not h: v.stop()

func _apply(n: String) -> void:
	var p: AudioStreamPlayer = _amb_p[n]
	var body := n in BODY
	if amb[n] < 0.004:
		if body: p.stop()
		elif p.playing: p.stream_paused = true
		return
	if not p.playing and not p.stream_paused: p.play(0.0 if body else randf() * p.stream.get_length())
	p.stream_paused = false
	p.volume_db = (0.0 if body else AMB_DB) + linear_to_db(amb[n])

func _scan(h: Node2D) -> void:
	if not h or not World.ready_data():
		for n: String in _want: _want[n] = 0.0
		return
	_batas()
	_ramai(h.global_position)
	var c := World.tile(h.global_position)
	var water := World.water; var ice := World.ice; var burn := World.burn; var ground := World.ground
	var fx := World.flow_x; var fy := World.flow_y
	var fire := 0.0; var lava := 0.0; var fire_x := 0.0; var wet := 0.0; var sea := 0.0; var wet_x := 0.0; var snow := 0
	for y in range(maxi(0, c.y - SCAN), mini(World.N, c.y + SCAN + 1)):
		var dy := y - c.y
		for x in range(maxi(0, c.x - SCAN), mini(World.N, c.x + SCAN + 1)):
			var i := y * World.N + x
			var g := ground[i]
			if g == World.G.SNOW: snow += 1
			var hot := burn[i] > 0.0
			if not hot and g != World.G.LAVA and water[i] <= World.SHALLOW: continue
			var dx := x - c.x
			var w := 1.0 - (dx * dx + dy * dy) / float(SCAN * SCAN)
			if w <= 0.0: continue
			w *= w
			if hot:
				fire += w; fire_x += w * dx
			elif g == World.G.LAVA:
				w *= 0.12
				lava += w; fire_x += w * dx
			elif ice[i] <= 0.0:
				var run := absf(fx[i]) + absf(fy[i])
				if run < 3.0 and (_laut[0] and x < COAST or _laut[1] and y < COAST or _laut[2] and World.N - 1 - x < COAST or _laut[3] and World.N - 1 - y < COAST):
					sea += w * 0.1; wet_x += w * 0.1 * dx
					continue
				w *= 0.1 + minf(run * 0.03, 1.0)   # danau pelan, arus deras keras
				wet += w; wet_x += w * dx
	if World.peta == "surga": wet = 0.0; sea = 0.0   # laut awan tidak berombak
	_snow = snow > 180
	_want.fire = 1.0 - exp(-fire * 0.28)
	_want.lava = 1.0 - exp(-lava * 0.28)
	_want.river = (1.0 - exp(-wet * 0.10)) * 0.9
	_want.sea = 1.0 - exp(-sea * 0.18)
	_pan.fire = clampf(fire_x / maxf(fire + lava, 0.01) / SCAN * 1.4, -0.7, 0.7)
	_pan.river = clampf(wet_x / maxf(wet + sea, 0.01) / SCAN * 1.4, -0.7, 0.7)
	_want.fly = 1.0 if h.get("flying") == true else 0.0
	_want.meditate = 1.0 if h.get("meditating") == true and h.get("_med_t") > 0.5 else 0.0
	_want.lowhp = 1.0 if GS.hp > 0.0 and GS.hp < GS.max_hp() * 0.25 else 0.0
	_want.rain = 0.0 if World.rain < 0.02 else sqrt(World.rain)
	var gale := clampf(World.wind.length() / 65.0 * 0.75 + World.storm * 0.25 + (0.2 if _snow else 0.0) + 0.25 * _want.fly, 0.0, 1.0)
	_want.wind = 0.0 if _snow else gale
	_want.snow = gale if _snow else 0.0
	_want.night = 0.0 if not World.is_night() or _snow else 1.0 - clampf(World.rain * 1.6, 0.0, 1.0)

## Daerah benua yang punya tetangga di suatu sisi tidak berbatasan dengan laut di sana; pulau lama dikelilingi laut.
func _batas() -> void:
	if _peta == World.peta: return
	_peta = World.peta
	_laut = [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN].map(func(d: Vector2i) -> bool: return not Wil.ada(_peta) or Wil.di(Wil.sel(_peta) + d) == "")

## Keramaian orang menurut permukiman terdekat; sepi di malam hari, saat hujan, dan saat orang mengungsi dari perang.
func _ramai(p: Vector2) -> void:
	for n: String in ["kota", "pasar", "sekte"]: _want[n] = 0.0
	_want.surga = 0.8 if World.peta == "surga" else 0.0
	_want.perang = 1.0 if _perang != "" and _perang == World.peta else 0.0
	if _kota != "" and not World.situs.any(func(t: Dictionary) -> bool: return t.jenis == _kota and t.kotak.grow(LUAR_KOTA).has_point(p)): _kota = ""
	var hidup := (0.4 if World.is_night() else 1.0) * (1.0 - 0.6 * World.rain) * (0.15 if _want.perang > 0.0 else 1.0)
	for t in World.situs:
		var k: Rect2 = t.kotak
		if t.jenis in KOTA and k.has_point(p): _kota = t.jenis
		var dekat := (1.0 - clampf(p.distance_to(p.clamp(k.position, k.end)) / DENGAR, 0.0, 1.0)) * hidup
		if dekat <= 0.0: continue
		if t.jenis in KOTA or t.jenis == "desa":
			_want.kota = maxf(_want.kota, dekat * {"ibukota": 0.9, "kota": 0.75, "pelabuhan": 0.65}.get(t.jenis, 0.4))
		elif t.jenis == "markas": _want.sekte = maxf(_want.sekte, dekat * 0.6)
		elif t.jenis == "rumah" and Sekte.berdiri: _want.sekte = maxf(_want.sekte, dekat * clampf(Sekte.murid.jumlah() / 25.0, 0.15, 0.85))
		else: continue
		for b in World.buildings:
			if b.art.begins_with("b_k_lapak") or b.art == "b_k_toko" or b.art.begins_with("b_s_pasar"):
				_want.pasar = maxf(_want.pasar, 0.8 * hidup * (1.0 - clampf((p.distance_to(b.pos) - 60.0) / 200.0, 0.0, 1.0)))
	_want.kota *= 1.0 - 0.5 * _want.pasar   # di tengah pasar, celoteh dekat menutupi keramaian jauh

## Lagu jelajah untuk tempat ini.
func _lagu() -> String:
	var daftar := ["day", "night"]
	if Wil.ada(World.peta): daftar = LAGU_IBUKOTA if _kota == "ibukota" else LAGU_KOTA if _kota != "" else LAGU[Wil.provinsi(World.peta)]
	var t: String = daftar[int(World.is_night())]
	var khas: String = GS.D.PETA.get(World.peta, {}).get("musik", "")   # satu lagu untuk siang dan malam
	return khas if _mus_p.has(khas) else t

func _chirp(dt: float, h: Node2D) -> void:
	if h and World.storm > 0.6 and not _paused:
		_rumble -= dt
		if _rumble <= 0.0:
			_rumble = randf_range(12.0, 25.0)
			play("thunder_far", h.global_position + Vector2.from_angle(randf() * TAU) * randf_range(700, 1400))
	_bird -= dt
	if _bird > 0.0: return
	_bird = randf_range(4.0, 13.0)
	if not h or not World.ready_data() or World.is_night() or World.rain > 0.1 or _snow or get_tree().paused: return
	var p := h.global_position + Vector2.from_angle(randf() * TAU) * randf_range(90, 240)
	if World.obj[World.idx(p)] in World.TREES or World.ground[World.idx(p)] in [World.G.FOREST, World.G.BAMBOO, World.G.GRASS]: play("bird", p, -4.0)

func _mood(h: Node2D) -> void:
	_fight -= 0.3
	_boss -= 0.3
	if not h:   # layar judul
		_fight = 0.0; _boss = 0.0; _rest = 0.0; _heard = 0.0; _perang = ""
		_mus_at.clear()
		music = "title"
		stop_stinger()
		return
	if GS.get("tribulation") == true:
		_boss = 2.0
		_lagu_bos = "boss"
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e is Node2D or e.get("dead") == true or e.get("hp") == null or e.hp <= 0.0: continue
		var d: float = e.global_position.distance_to(h.global_position)
		if d > 420.0: continue
		var st: Variant = e.get("state")   # 2..4 = mengejar/menyerang (enemy_base.gd)
		if st != null and (int(st) < 2 or int(st) > 4):
			continue
		if e.get("is_boss") == true:
			_boss = 6.0
			_lagu_bos = LAGU_BOS.get(e.kind, e.kind if _mus_p.has(e.kind) else "boss")
		elif d < 230.0: _fight = 5.0
	if adegan != "" and _mus_p.has(adegan): music = adegan
	elif _boss > 0.0: music = _lagu_bos
	elif _perang != "" and _perang == World.peta: music = LAGU_PERANG
	elif _fight > 0.0: music = "battle"
	elif h.get("meditating") == true and h.get("_med_t") > 1.5: music = "meditate"
	else:
		var t := _lagu()
		_jelajah[t] = true
		if _rest > 0.0:
			_rest -= 0.3
			music = ""
		else:
			if music != t: _heard = 0.0
			music = t
			_heard += 0.3
			if _heard > _mus_p[t].stream.get_length() * 2.0 - 3.0:   # dua putaran lalu biarkan alam terdengar
				_heard = 0.0
				_mus_at.clear()
				_rest = randf_range(30.0, 60.0)

func _fade_music(dt: float) -> void:
	var sec := 1.2 if music in ["battle", "boss", _lagu_bos] else 3.5
	if _sting.playing and music in ["battle", "boss", _lagu_bos] and _sting_db < -40.0 and GS.hp > 0.0: stop_stinger()   # penutup cerita mengalah pada bahaya
	var turun := minf(_sting_db if _sting.playing else 0.0, -60.0 if _hening > 0.0 else 0.0)
	_duck = move_toward(_duck, turun, dt * (60.0 if turun < 0.0 else 12.0))
	for n: String in _mus_p:
		var p: AudioStreamPlayer = _mus_p[n]
		_mus_v[n] = move_toward(_mus_v[n], 1.0 if n == music else 0.0, dt / sec)
		if _mus_v[n] <= 0.0:
			if p.playing:
				if _jelajah.has(n): _mus_at[n] = p.get_playback_position()
				p.stop()
			continue
		if not p.playing: p.play(_mus_at.get(n, 0.0))   # lagu jelajah melanjutkan, yang lain dari awal
		p.volume_db = MUSIC_DB[n] + linear_to_db(maxf(sin(_mus_v[n] * PI * 0.5), 0.0001)) + _duck - (6.0 if _paused else 0.0)
